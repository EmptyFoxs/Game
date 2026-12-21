"use strict";
const routesData=[
 [
  "tournament",
  "На городской площади выбери специализацию. Испытай наборы I и II против щитоносца, стража ворот и Ловчего. На бой даётся минута. Судья снимает временные усиления, а при выходе возвращает состояние героя.",
  "Когда Ловчий исчезнет, иди к голубым следам и зажги факел. Если он окажется в круге света, у тебя будет 1,8 секунды для удара.",
  "Турнир Ветеранов",
  "Восточный замок",
  "«Срыв»  ·  главы 23–24",
  "score",
  "Сравнение двух попыток"
 ],
 [
  "worm",
  "Нажми «К опоре моста». Когда вал песка подойдёт к золотому кругу, уходи перекатом. Подбеги к показавшемуся червю. Теперь можно его добить или поставить метку.",
  "За убийство дают клык. Чтобы добыть кристалл миража, следуй за меткой к фонтану и зайди в логово. Можно вернуться за вторым трофеем. Награду за каждый трофей дают один раз на героя.",
  "Песчаный червь",
  "Фронтир",
  "«Дорога домой»  ·  главы 10–11",
  "trail",
  "След червя"
 ],
 [
  "stone",
  "При 3% здоровья король окаменеет, даже если последний удар был смертельным. Пока держится панцирь, прицел переключится на двух молодых василисков.",
  "Сбей обе атаки до конца отсчёта, и панцирь треснет раньше. Через шесть секунд защита исчезнет в любом случае. Возвращайся к королю за Короной Арха.",
  "Король василисков",
  "Пещеры Арха",
  "«Война»  ·  глава 4"
 ],
 [
  "stash",
  "Открой один из обычных сундуков и проверь план этажа. «Сквозняк» укажет на лаз. В мире 120 таких тайников. Руны и сюжетные сундуки по-прежнему открываются бесплатно.",
  "Отмычкой поймай три штифта в подсвеченном секторе. Первый свиток бесплатен, следующие требуют по одной эссенции. Три удара по петлям поднимут двух сторожей. Добыча одинакова при любом способе.",
  "Тайник Клопа",
  "Подземелья",
  "«Срыв»  ·  глава 10    /    «Битва»  ·  глава 6",
  "lock",
  "Механизм замка"
 ],
 [
  "heart",
  "В области «Склеп Хроноса» выбери большой зал «Часы без стрелок». Подними решётку рычагом и найди «Сердце Хроноса» на плане. Запусти испытание у сердца.",
  "За три такта забери кристаллы слева, в глубине и справа. На каждый такт даётся четыре секунды. Шипы ускоряются. Нажимай на цель сверху для движения. Собранные кристаллы сохранятся между попытками, за все три дадут жемчуг.",
  "Сердце Хроноса",
  "Часы без стрелок",
  "«Инферно»  ·  глава 15"
 ],
 [
  "tide",
  "В начале осады или обороны у ворот нажми «Водяной портал». Сначала посмотри, сколько целей окажется в голубой полосе. Выбери левое или правое русло и нажми «Открыть».",
  "Поток смывает сапёров и десять секунд перекрывает дорогу обеим сторонам. Пользоваться порталом можно один раз за битву. В книге действие происходит в каньоне, в игре приём доступен и в других крепостях.",
  "Водяной портал",
  "Осада замка",
  "«Война»  ·  глава 5"
 ],
 [
  "bids",
  "Подойди к кристаллу или эссенции в открытом мире. Выйди из боя. Если по пути началась добыча, отмени её. Нажми «Аукцион координат» и сравни две ставки.",
  "Продавая координаты, ты получаешь серебро и меняешь соотношение сил кланов. Месторождение будет занято до восстановления. Если нужны материалы и опыт, выбери «Добыть самому».",
  "Аукцион координат",
  "Открытый мир",
  "«Срыв»  ·  глава 20"
 ]
];
const names=[
 "Бастион",
 "Крушитель",
 "Грозовед",
 "Теневик",
 "Алый клинок",
 "Подрывник",
 "Воевода",
 "Охотник",
 "Криомант",
 "Чародей",
 "Фехтовальщик",
 "Алхимик"
];
const skills=[
 [
  "Отражение",
  1,
  9,
  13.0,
  0.0,
  "Невредимость на 1,4 с. Блок снова готов."
 ],
 [
  "Разлом",
  0,
  16,
  11.0,
  3.8,
  "55 урона вокруг. Оглушение на 1,4 с."
 ],
 [
  "Цепь молний",
  6,
  22,
  10.0,
  7.0,
  "До 3 целей по 52 урона. Даёт заряд на 3 с."
 ],
 [
  "Печать Тени",
  3,
  16,
  12.0,
  7.0,
  "+40% урона по цели на 6 с. Сброс отката Тени."
 ],
 [
  "Укус",
  7,
  11,
  11.0,
  3.6,
  "48 урона. Верни 15% от запаса здоровья."
 ],
 [
  "Картечь",
  8,
  15,
  12.0,
  4.0,
  "37 урона по кругу. Сброс отката пороха."
 ],
 [
  "Клятва",
  4,
  12,
  16.0,
  0.0,
  "Восстанови 24% здоровья за 6 с."
 ],
 [
  "Казнь",
  0,
  14,
  9.0,
  4.0,
  "60 урона. Вдвое больше ниже 40% здоровья цели."
 ],
 [
  "Ледостав",
  6,
  19,
  12.0,
  4.7,
  "28 урона по кругу. Заморозка на 2,4 с."
 ],
 [
  "Перелив",
  5,
  0,
  15.0,
  0.0,
  "Верни 40% маны. +30% урона на 5 с."
 ],
 [
  "Финт",
  7,
  10,
  9.0,
  0.0,
  "Перекат готов. Следующий удар за 2,2 с сильнее на 50%."
 ],
 [
  "Ядовитая игла",
  3,
  13,
  9.0,
  6.0,
  "Пять порций яда по 18 урона за 4,25 с."
 ],
 [
  "Живая броня",
  2,
  10,
  13.0,
  0.0,
  "Получай на 45% меньше урона в течение 5 с."
 ],
 [
  "Стяжка",
  8,
  12,
  8.0,
  5.0,
  "Притяни обычных врагов. Всем по 30 урона."
 ],
 [
  "Боевой клич",
  5,
  18,
  16.0,
  0.0,
  "Удары быстрее на 30% и сильнее на 20% на 6 с."
 ],
 [
  "Звёздный луч",
  0,
  14,
  6.0,
  8.0,
  "64 урона по одной цели. По цели с зарядом — 80."
 ],
 [
  "Пепел",
  8,
  24,
  13.0,
  5.0,
  "Огненный круг наносит 72 урона всем рядом."
 ],
 [
  "Двойник",
  2,
  18,
  18.0,
  0.0,
  "Сброс отката Тени. Невредимость на 2 с."
 ],
 [
  "Выпад",
  5,
  8,
  6.0,
  4.2,
  "52 урона. По оглушённой цели на 50% больше."
 ],
 [
  "Дымовая завеса",
  2,
  13,
  14.0,
  0.0,
  "Невредимость на 1,8 с. Откат пороха −4 с."
 ],
 [
  "Веер клинков",
  0,
  16,
  12.0,
  5.3,
  "По 47 урона всем рядом. Лечение по 4 за цель."
 ],
 [
  "Таран",
  1,
  10,
  8.0,
  4.4,
  "40 урона. Отбрасывает и оглушает на 1,1 с. Блок готов."
 ],
 [
  "Серп стали",
  0,
  14,
  10.0,
  5.7,
  "До 3 целей в ряд по 45 урона. Оглушённым — по 68."
 ],
 [
  "Последний рубеж",
  2,
  17,
  20.0,
  0.0,
  "−45% урона на 4 с. Если здоровья меньше 50%, верни 20%."
 ],
 [
  "Ледяное копьё",
  6,
  13,
  8.0,
  7.5,
  "45 урона. Заморозка на 1,4 с, по оглушённым — на 2,4 с."
 ],
 [
  "Орбита",
  5,
  18,
  12.0,
  0.0,
  "Три сферы по 26 урона. Ищут цель в 6 м в течение 6 с."
 ],
 [
  "Сверхновая",
  8,
  24,
  14.0,
  7.0,
  "Взрыв в радиусе 2,6 м. 58 урона, с зарядом молнии — 82."
 ],
 [
  "Крюк",
  7,
  11,
  10.0,
  5.6,
  "32 урона и притяжение. Следующий удар за 2,4 с сильнее на 50%."
 ],
 [
  "Пороховая мина",
  8,
  14,
  12.0,
  0.0,
  "Мина на 5 с. Взрыв при сближении, 58 урона и оглушение на 1,2 с."
 ],
 [
  "Приговор",
  3,
  16,
  11.0,
  5.8,
  "Цель с наименьшей долей здоровья. 72 урона, с ядом — 105."
 ]
];
const $=id=>document.getElementById(id);
const jobs=['Страж','Чернокнижник','Дуэлянт'];
const classPaths=[[0,1,6,7],[2,3,8,9],[4,5,10,11]];
const classArts=classPaths.map((p,j)=>p.concat([12,13,14,21,22,23].map(id=>id+j*3)));
const num=(n,d=2)=>n.toLocaleString('ru-RU',{minimumFractionDigits:d,maximumFractionDigits:d});
function options(id,items){
  $(id).replaceChildren(...items.map(([v,title])=>new Option(title,v)));
}
function route(i){
  const [img,how,tip,title,place,source,extra,caption]=routesData[i];
  $('place').value=i;
  [...$('routes').children].forEach((el,n)=>el.setAttribute('aria-pressed',n===i));
  $('placeTitle').textContent=title;
  $('lore').textContent=place+'   ·   '+source;
  $('how').textContent=how;
  $('tip').textContent=tip;
  $('scene').alt=title+' в игре';
  $('still').href=$('scene').src='v14/'+img+'.webp';
  if(extra){
    const a=document.createElement('a');
    a.textContent=caption+' ↗';
    a.href='v14/'+extra+'.webp';
    $('tip').append(document.createElement('br'),a);
  }
}
routesData.forEach((record,i)=>{
  const el=document.createElement('button');
  const no=document.createElement('span');
  no.textContent=String(i+1).padStart(2,'0');
  el.append(no,record[3]);
  el.onclick=()=>route(i);
  $('routes').append(el);
});
options('place',routesData.map((r,i)=>[i,r[3]]));
$('place').onchange=()=>route(+$('place').value);
route(0);
for(const k of ['artClass','job']){
  options(k,jobs.map((j,i)=>[i,j]));
  $(k).value=1;
}
function show(){
  const i=+$('move').value;
  const [title,,cost,delay,meters,description]=skills[i];
  $('skillName').textContent=title;
  $('shotLink').href=$('shot').src='v14/spell'+String(i).padStart(2,'0')+'.webp';
  $('shot').alt='Кадр применения умения «'+title+'»';
  $('meters').textContent=cost+' маны  ·  откат '+delay+' с  ·  '+(meters?meters.toLocaleString('ru-RU')+' м':'на себя');
  $('desc').textContent=description;
  $('slide').textContent=($('move').selectedIndex+1)+' / 10';
}
function loadArts(){
  options('move',classArts[+$('artClass').value].map(i=>[i,skills[i][0]]));
  show();
}
$('artClass').onchange=loadArts;
$('move').onchange=show;
for(const k of ['prev','next'])$(k).onclick=()=>{
  $('move').selectedIndex=($('move').selectedIndex+(k==='next'?1:9))%10;
  show();
};
loadArts();

// One row per ordered pair. Path, scenario, two move IDs, old and current
// 20-second totals, 3-second burst damage, target-seconds stunned, mana.
let data=[],expanded=false,blobURL;
const ability=id=>skills[id][0];
function compare(){
  if(!data.length)return;
  const path=+$('path').value,mode=$('mode').selectedIndex;
  const a=+$('first').value,b=+$('second').value;
  const sort=5+$('order').selectedIndex;
  const rows=data.filter(r=>r[0]===path&&r[1]===mode&&(a<0||r[2]===a)&&(b<0||r[3]===b))
    .sort((x,y)=>y[sort]-x[sort]||y[5]-x[5]||y[6]-x[6]||y[8]-x[8]);
  const j=+$('job').value;
  $('result').textContent='Вариантов по фильтру — '+rows.length+' из 90. Пассивные умения — «Связка» и «'+['Кузнечный ритм','Третий импульс','Дуэль'][j]+'».';
  const csv=[['Ветка','Ситуация','Первый','Второй','Урон/с 0.13','Урон/с 0.14','Изменение %','За 3 с','Стан, с','Мана']];
  const list=document.createDocumentFragment();
  rows.forEach(([p,m,i,k,old,now,burst,stun,mana],n)=>{
    const percent=(now/old-1)*100;
    const label=(percent>0?'+':'')+num(percent,1)+'%';
    const vals=[num(old/20),num(now/20),label,burst,num(stun),num(mana,1)];
    csv.push([names[p],$('mode').options[m].text,ability(i),ability(k),...vals]);
    if(n>=5&&!expanded)return;
    const tr=document.createElement('tr');
    [ability(i)+' → '+ability(k),...vals].forEach((value,ix)=>{
      const cell=tr.insertCell();
      cell.textContent=value;
      if(ix>=4)cell.className='bonus';
      if(ix===3&&percent)cell.className=percent>0?'up':'down';
      if(ix===0&&matchMedia('(max-width:790px)').matches){
        const sub=document.createElement('small');
        sub.style.display='block';
        sub.textContent='За 3 с — '+burst+' · Стан '+num(stun)+' с · Мана '+num(mana,1);
        cell.append(sub);
      }
    });
    list.append(tr);
  });
  $('data').replaceChildren(list);
  $('more').hidden=rows.length<=5;
  $('more').textContent=expanded?'Свернуть':'Все варианты ('+rows.length+')';
  if(blobURL)URL.revokeObjectURL(blobURL);
  blobURL=URL.createObjectURL(new Blob(['\uFEFF',csv.map(r=>r.join(';')).join('\r\n')],{type:'text/csv;charset=utf-8'}));
  $('csv').href=blobURL;
}
function filter(changed){
  const a=$('first'),b=$('second');
  if(+a.value>=0&&a.value===b.value)(changed===a?b:a).value=-1;
  expanded=false;
  compare();
}
function loadJob(){
  const j=+$('job').value;
  options('path',classPaths[j].map(i=>[i,names[i]]));
  for(const k of ['first','second'])options(k,[[-1,'Любой'],...classArts[j].map(i=>[i,ability(i)])]);
  filter();
}
$('job').onchange=loadJob;
$('more').onclick=()=>{expanded=!expanded;compare()};
$('clear').onclick=()=>{$('first').value=$('second').value=-1;$('order').selectedIndex=0;filter()};
for(const k of ['mode','order','path','first','second'])$(k).onchange=()=>filter($(k));
matchMedia('(max-width:790px)').addEventListener('change',compare);
loadJob();
fetch('pairs14.json').then(response=>response.json()).then(rows=>{
  if(rows.length!==4320)throw Error('Incomplete results');
  data=rows;
  compare();
}).catch(()=>{$('result').textContent='Не удалось загрузить таблицу. Обнови страницу.';$('csv').hidden=true});
