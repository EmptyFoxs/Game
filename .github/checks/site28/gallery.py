"""Build the public slider with real Godot captures and lazy-loaded WebP."""
import base64
import hashlib
import json
import re
import shutil
from pathlib import Path
import sys

root = Path(sys.argv[1])
site = Path("drumir")
assets = site / "v28"
assets.mkdir(exist_ok=True)
original = (root / "preview" / "Drumir-0.28-preview.html").read_bytes()
assert hashlib.sha256(original).hexdigest() == "b670d02cbb5fe593ebabb398adda79a61536356ade8b465ee555aa778dd57381"
html = original.decode()
seen = set()


def external(match):
    data = base64.b64decode(match[1], validate=True)
    assert data[8:12] == b"WEBP"
    key = hashlib.sha256(data).hexdigest()[:14] + ".webp"
    assert key not in seen
    seen.add(key)
    (assets/key).write_bytes(data)
    return "v28/" + key


html = re.sub(r"data:image/webp;base64,([a-zA-Z0-9+/=]+)", external, html)
assert len(seen) == 80
html = html.replace("img-src data:", "img-src 'self'").replace("0.27 → 0.28", '<a href="./">В игру →</a>')
html = html.replace('</style>', """
header a,footer a,.more a{color:var(--gold);text-underline-offset:4px}
header a{display:inline-block;padding:10px 0;font-size:15px}
.more{display:flex;gap:8px 22px;flex-wrap:wrap;margin:6px 0 15px}
.more a{padding:7px 0}
#places button{overflow-wrap:break-word}
#places button:last-child{grid-column:auto}
#places{grid-template-columns:repeat(5,minmax(0,1fr))}
@media(max-width:720px){
 #places{display:flex;overflow-x:auto;scroll-snap-type:x proximity;scrollbar-color:var(--line) transparent;padding:0 0 8px}
 #places button{flex:none;min-width:86px;padding:6px 12px;scroll-snap-align:start}
}
@media(min-width:721px) and (max-width:970px){.row h2{font-size:22px}}
</style>""")
html = html.replace('<nav id="places"', '<div class="more"><a href="#mage">Плечо Чернокнижника</a><a href="#bank">Переправа</a><a href="#spring">Путь к письму ↓</a></div>\n<nav id="places"')
html = html.replace('<footer><span>Эхо Друмира · EmptyFoxs</span>', '<footer><a href="look.html">Сравнить режимы графики</a>')
html = html.replace('Слева версия 0.27.0, справа 0.28.0.', 'Слева версия 0.27.0, справа 0.28.0. Последние три сравнения показывают правку плеча между dev12 и выпуском 0.28.0.')
html = html.replace('Все семнадцать пар сняты', 'Первые семнадцать пар сняты')
shots = json.loads(re.search(r"const shots=(\[.*?\]);\n", html)[1])
assert len(shots) == 17
for tick, label, title, tip in [
        (107, "Замах", "Чернокнижник на мосту", "Проведи границу по правому плечу. Локоть опустился, а пальцы по-прежнему обхватывают древко."),
        (111, "Выстрел", "Выпуск заклинания", "Смотри на сгиб локтя и манжету. В обеих версиях маг выпускает заклинание в один и тот же момент."),
        (126, "Отдача", "После удара", "Проследи, как рука возвращается к корпусу. Кисть остаётся на посохе до конца движения.")]:
    item = dict(title=title, tip=tip, cost=f"Кадр {tick} одной и той же атаки. Боковая камера, человек, полные тени.", old="0.28 dev12")
    for rev in ("before", "after"):
        filename = f"human-{tick}-side.webp"
        target = assets/(rev+"-"+filename)
        shutil.copyfile(root/"armshots"/rev/filename, target)
        item[rev] = "v28/" + target.name
    shots.append(item)
    html = html.replace("</nav>", f'<button aria-pressed="false">{label}</button>\n</nav>', 1)
html = re.sub(r"const shots=\[.*?\];\n", lambda _: 'const shots=' + json.dumps(shots, ensure_ascii=False).replace("<",r"\u003c")+';\n', html, count=1)
html = html.replace('  const item=shots[i];', '''  const item=shots[i];
  $('.b').textContent='Было · '+(item.old||'0.27');
  if(b.offsetLeft<places[0].parentNode.scrollLeft||b.getBoundingClientRect().right>innerWidth-10)
    b.scrollIntoView({block:'nearest',inline:'center'});''').replace("id==='before'?'0.27':'0.28'", "id==='before'?(item.old||'0.27'):'0.28'")
html = html.replace("slide(50);\n</script>", """function byHash(){
  const i=({mage:17,bank:16,cast:18})[location.hash.slice(1)];
  if(i===undefined)return;
  places[i].click();
  places[i].scrollIntoView({block:'start',inline:'center'});
  slide(50);
}
window.addEventListener('hashchange',byHash);
for(const link of document.querySelectorAll('.more a')){
  link.addEventListener('click',()=>{if(location.hash===link.hash)byHash()});
}
slide(50);
byHash();
</script>""")
assert 'function byHash()' in html and html.count('aria-pressed="false"') >= 19
(site / "trail28.html").write_text(html)
print(len(shots), "pairs, 46 route photos,", len(list(assets.glob('*.webp'))), "files")
