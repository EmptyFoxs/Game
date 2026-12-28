#!/usr/bin/env python3
"""Plan or apply one offline release. No credentials, network, Git or signing.

Use a clean checkout with Godot 4.8, Python 3.10+, Node 20+ and Android SDK
build-tools on PATH. Export Web and Android from the same sources first.
See drumir-src/README.md for the complete procedure.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import zipfile


ROOT = Path(__file__).resolve().parents[2]
SITE = ROOT / "drumir"
SRC = ROOT / "drumir-src"
TEST = ROOT / ".github/tests/drumir/download.mjs"
ANDROID = ROOT / ".github/checks/drumir-android.py"
CI = ROOT / ".github/workflows/drumir.yml"
AVD = ROOT / ".github/workflows/drumir-emulator.yml"
WEB = ROOT / ".github/workflows/web27.yml"
MANIFEST = SITE / "files.js"
START28 = "Создай нового героя. Прогресс из 0.27 и более ранних версий не переносится."
VERSION = r"\d+\.\d+\.\d+"
CHUNKS = r"drumir/android/\{[\w.,-]+\}"
UNIT = 4_500_000


def require(ok, message):
    if not ok:
        raise SystemExit(message)


def single(pattern, text):
    matches = re.findall(pattern, text, re.MULTILINE)
    require(len(matches) == 1, "Expected one match for " + pattern)
    return matches[0]


def replace(text, before, after):
    require(text.count(before) == 1, "Expected one instance of " + before[:80])
    return text.replace(before, after)


def text(path):
    return path.read_text(encoding="utf-8")


def android_tool(name):
    found = shutil.which(name)
    if found:
        return found
    sdk = os.getenv("ANDROID_HOME") or os.getenv("ANDROID_SDK_ROOT")
    if sdk:
        candidates = list((Path(sdk) / "build-tools").glob("*/" + name))
        if candidates:
            return max(candidates, key=lambda p: tuple(map(int, re.findall(r"\d+", p.parent.name))))
    raise SystemExit("Add Android SDK build-tools to PATH. Missing " + name)


def verify_recordings33(archive, data):
    # The signing checkout can be clean (no .godot cache). The export job
    # already checks imported audio against the build's Godot cache.
    from runpy import run_path
    packed = run_path(str(ROOT / ".github/checks/voice_export33.py"))["packed_files"](data)
    entries = archive.namelist()
    seen = set()
    for folder, count in (("dub23", 45), ("listen33", 106)):
        clips = sorted((SRC / folder).glob("*.ogg"))
        require(len(clips) == count, "Unexpected recording count in " + folder)
        for clip in clips:
            metadata = clip.relative_to(SRC).as_posix() + ".import"
            path = single(r'^path="res://([^"]+\.oggvorbisstr)"$', text(SRC / metadata))
            require(path not in seen and metadata in packed and path.encode() in bytes(packed[metadata]),
                    "Duplicate or missing voice remap " + metadata)
            seen.add(path)
            for item in (metadata, path):
                name = "assets/" + item
                require(item in packed and len(packed[item]) and entries.count(name) == 1
                        and archive.read(name) == packed[item], "Missing or mismatched voice resource " + item)
    print(len(seen), "offline recordings and remaps verified")


def verify_apk(apk, pck, version, code):
    def output(program, *args):
        return subprocess.check_output([android_tool(program), *args], text=True)

    cert = single(r"certificate SHA-256 digest: ([a-f0-9]{64})", text(CI))
    signed = output("apksigner", "verify", "--print-certs", apk)
    require("certificate SHA-256 digest: " + cert in signed, "Signing certificate differs")
    output("zipalign", "-c", "-P", "16", "4", apk)
    badge = output("aapt2", "dump", "badging", apk)
    package = "io.github.emptyfoxs.drumir"
    require(f"name='{package}' versionCode='{code}' versionName='{version}'" in badge,
            "APK package or version does not match the game")
    require("arm64-v8a" in badge and "x86_64" in badge, "Missing required ABI")
    require("android.permission.INTERNET" not in output("aapt2", "dump", "permissions", apk),
            "This tool packages the offline game only")
    data = pck.read_bytes()
    require(data.startswith(b"GDPC"), "Expected an exported Godot PCK")
    with zipfile.ZipFile(apk) as z:
        require(z.testzip() is None, "Corrupt APK")
        names = set(z.namelist())
        for name in names:
            require(not name.lower().endswith((".jks", ".p12", ".keystore", ".fb2"))
                    and "drumir-access" not in name.lower(), "Unexpected private data")
        scripts = [s for s in SRC.rglob("*.gd") if ".godot" not in s.parts]
        require(scripts, "No game scripts in checkout")
        if version == "0.33.0":
            verify_recordings33(z, data)
        else:
            clips = [n for n in names if re.search(r"/imported/v[0-9]{2}_[0-2]\.ogg-.*\.oggvorbisstr$",n)]
            require(len(clips) >= 45 and all(z.read(n) in data for n in clips), "Recorded scenes differ or are missing")
        for source in scripts:
            name = "assets/" + source.relative_to(SRC).as_posix() + "c"
            require(name in names and z.read(name) in data,
                    "Missing or mismatched Android/Web script " + name)
        print("Signature, alignment, package and", len(scripts), "compiled scripts verified")


def file_name(group, version, i):
    require(group in ("android", "packs") and re.fullmatch(r"\d+\.\d+(?:\.\d+)?b?", version),
            "Malformed manifest path")
    return f"{group}/{version}-{i:02d}"


def paths(group, version, spec):
    return [file_name(group, spec["reuse"].get(str(i), version), i)
            for i in range(len(spec["parts"]))]


def verify_parts(group, version, spec):
    digest = hashlib.sha256()
    total = 0
    for filename, want in zip(paths(group, version, spec), spec["parts"]):
        part = (SITE / filename).read_bytes()
        require(hashlib.sha256(part).hexdigest() == want and
                len(part) == min(UNIT, spec["bytes"] - total), "Invalid chunk " + filename)
        digest.update(part)
        total += len(part)
    require(total == spec["bytes"] and digest.hexdigest() == spec["sha256"],
            "Invalid manifest for " + group)


def plan_parts(group, source, old, new, previous, pending):
    digest = hashlib.sha256()
    parts, reuse = [], {}
    with source.open("rb") as stream:
        while block := stream.read(UNIT):
            i = len(parts)
            digest.update(block)
            sha = hashlib.sha256(block).hexdigest()
            parts.append(sha)
            if i < len(previous["parts"]) and previous["parts"][i] == sha:
                reuse[str(i)] = previous["reuse"].get(str(i), old)
                continue
            name = SITE / file_name(group, new, i)
            if name.exists():
                require(name.read_bytes() == block, "Refusing to replace an existing chunk " + name.name)
            else:
                pending[name] = (source, i, sha, len(block))
    require(0 < len(parts) <= 100, "Unsupported segment count")
    print(group, digest.hexdigest(), len(parts), "chunks,", len(reuse), "reused")
    return dict(bytes=source.stat().st_size, sha256=digest.hexdigest(), parts=parts, reuse=reuse)


def page28(page, html):
    """Update the public entry points only when generating the 0.28 release."""
    if page == ROOT / "index.html":
        html = replace(html, single(r"^  (<p><strong>Великая сага\.</strong>.*?</p>)$", html),
                       "<p><strong>Земли неизведанного.</strong> " + START28 + "</p>")
    elif page == SITE / "index.html":
        html = replace(html, "ВЕЛИКАЯ САГА · 0.27.0", "ЗЕМЛИ НЕИЗВЕДАННОГО · 0.28.0")
        html = replace(html, single(r"^(<p><strong>Кто ответит на восьмой удар\?</strong>.*?</p>)$", html),
                       '<p class="start28">' + START28 + '</p>')
        # Keep the notice visible even in very short landscape viewports.
        html = replace(html, "#intro main p{display:none}", "#intro main p:not(.start28){display:none}")
        html = replace(html, "Имя на корме · главы 29–36", "Как найти водопад")
        html = replace(html, "Герои из 0.24.0 остаются в своих ячейках.",
                       "В 0.28 ты начинаешь заново. Между устройствами можно перенести нового героя по коду DR28.")
    elif page == SITE / "android.html":
        html = replace(html, "Герои сохранятся.", START28)
        html = replace(html, "Для реплик «Имени на корме»", "Для новых реплик")
    elif page == SITE / "legends.html":
        html = replace(html, "Великая <br><i>сага</i>", "Земли <br><i>неизведанного</i>")
        html = replace(html, "h1 i{color:var(--gold)}",
                       "h1 i{color:var(--gold);font-size:min(1em,12vw)}")
        html = replace(html, single(r"^<p>(На корме остался контур ладони\..*?)</p>$", html), START28)
        html = replace(html, "Продолжи игру своим героем и открой", "Создай нового героя и открой")
        html = replace(html, '<h2 id="name">', '''<h2 id="falls28">Письмо за водопадом</h2>
<p>Выйди из Ясного города и открой «Карта» → «В пути». Ищи весло с синей лентой к югу от дороги. От весла иди на северо-запад через мелководье. Справа от водопада стоят три медные чаши.</p>
<p>Вернись после заката или в сильный дождь. В гроте тебя ждёт письмо Стеши. Когда пустишь воду, ищи Домну у водопоя или у поля льна.</p>
<h2 id="name">''')
    html = html.replace('href="drumir/look.html"', 'href="drumir/trail28.html"')
    html = html.replace('Сравнить графику 0.23 и 0.24', 'Сравнить графику 0.27 и 0.28')
    html = html.replace('href="look.html">Сравнить графику', 'href="trail28.html">Сравнить графику')
    if page == SITE / "index.html":
        html = replace(html, '<a href="living.html">Голоса героев</a>',
                       '<a href="trail28.html">Было и стало</a><a href="living.html">Голоса героев</a>')
    return html.replace('legends.html#name"', 'legends.html#falls28"')


def plan(old, new, code, previous, fresh, notes):
    changes = {}
    reset28 = (old, new) == ("0.27.0", "0.28.0")
    fellowship30 = (old, new) == ("0.29.0", "0.30.0")
    clans31 = (old, new) == ("0.30.0", "0.31.0")
    memory32 = (old, new) == ("0.31.0", "0.32.0")
    lantern33 = (old, new) == ("0.32.0", "0.33.0")
    download = text(TEST)
    for group, filename in (("android", "download.js"), ("packs", "launch.js")):
        client = text(SITE / filename)
        for key in ("bytes", "sha256"):
            before, after = str(previous[group][key]), str(fresh[group][key])
            client = replace(client, before, after)
            download = replace(download, before, after)
        changes[SITE / filename] = client.replace(old, new)
        a, b = paths(group, old, previous[group]), paths(group, new, fresh[group])
        download = replace(download, f"'{a[-1]}',{len(a)}", f"'{b[-1]}',{len(b)}")
        if group == "packs":
            download = download.replace(a[0], b[0])
            download = replace(download, re.escape(a[0].split("/")[1]), re.escape(b[0].split("/")[1]))
    pattern = single(r"^    assert\.match\(path,.*$", download)
    changes[TEST] = replace(download, pattern,
        r"    assert.match(path,/^(packs|android)\/\d+\.\d+(?:\.\d+)?b?-\d\d$/);")

    def android_chunks(version, spec):
        return "drumir/android/{" + ",".join(
            Path(n).name for n in paths("android", version, spec["android"])) + "}"

    before, after = android_chunks(old, previous), android_chunks(new, fresh)
    old_sum, new_sum = previous["android"]["sha256"], fresh["android"]["sha256"]
    workflow = replace(text(CI), before, "#APK_PARTS#")
    workflow = replace(workflow, single(r'--notes .*$', workflow), "#RELEASE_NOTES#")
    workflow = replace(workflow, old_sum, new_sum).replace(old, new)
    workflow = replace(workflow, "#APK_PARTS#", after)
    def sparse_parts(doc, *groups):
        # A new APK may refer to any number of earlier versions. Only include
        # files named in these APKs, even if a future release reuses 0.9.
        rows = sorted({name for collection in groups for name in collection})
        block = "\n".join("            /drumir/"+item for item in rows)
        doc, count = re.subn(r"(?m)(?:^            /drumir/android/[^\n]+\n)+", block+"\n", doc)
        require(count==1, "Missing or ambiguous sparse Android checkout")
        return doc
    workflow = sparse_parts(workflow, paths("android", new, fresh["android"]))
    if reset28:
        workflow = replace(workflow, "0.28.0 · Великая сага", "0.28.0 · Земли неизведанного")
        if START28 not in notes:
            notes += " " + START28
        web = replace(text(WEB), "feature/drumir-0.27", "feature/drumir-0.28")
        web = replace(web, " · 0.27 · ", " · 0.28 · ")
        changes[WEB] = replace(web, "--route 4 ", "--route 28 ")
    if (old, new) == ("0.28.0", "0.29.0"):
        workflow = replace(workflow, "0.29.0 · Земли неизведанного", "0.29.0 · Глубины Друмира")
        web = replace(text(WEB), "feature/drumir-0.28", "feature/drumir-0.29")
        web = replace(web, " · 0.28 · ", " · 0.29 · ")
        changes[WEB] = replace(web, "Web28-route-", "Web29-route-")
    if fellowship30:
        workflow = replace(workflow, "0.30.0 · Глубины Друмира", "0.30.0 · Братство")
        web = replace(text(WEB), "feature/drumir-0.29", "feature/drumir-0.30")
        web = replace(web, " · 0.29 · ", " · 0.30 · ")
        changes[WEB] = replace(web, "Web29-route-", "Web30-route-")
    if clans31:
        workflow = replace(workflow, "0.31.0 · Братство", "0.31.0 · Война кланов")
        web = replace(text(WEB), "feature/drumir-0.30", "feature/drumir-0.31")
        web = replace(web, " · 0.30 · ", " · 0.31 · ")
        changes[WEB] = replace(web, "Web30-route-", "Web31-route-")
    if memory32:
        workflow = replace(workflow, "0.32.0 · Война кланов", "0.32.0 · Память мира")
        web = replace(text(WEB), "feature/drumir-0.31", "feature/drumir-0.32")
        web = replace(web, " · 0.31 · ", " · 0.32 · ")
        changes[WEB] = replace(web, "Web31-route-", "Web32-route-")
    if lantern33:
        workflow = replace(workflow, "0.33.0 · Память мира", "0.33.0 · Восьмой удар")
        web = replace(text(WEB), "feature/drumir-0.32", "feature/drumir-0.33")
        web = replace(web, " · 0.32 · ", " · 0.33 · ")
        web = replace(web, "      - run: python .github/tests/drumir/web.py ",
                      "      - run: env DRUMIR_GATE_33=1 python .github/tests/drumir/web.py ")
        changes[WEB] = replace(web, "Web32-route-", "Web33-route-")
    workflow = replace(workflow, "#RELEASE_NOTES#", '--notes "' + notes + '"')
    suites = single(r"^ +for suite in ([\w ]+); do$", workflow)
    names = sorted(t.stem for t in TEST.parent.glob("*.gd") if t.stem not in ("duration", "carry33"))
    require(set(suites.split()) <= set(names), "Missing a CI test in checkout")
    extra = sorted(set(names) - set(suites.split()))
    require(all(re.fullmatch(r"\w+", name) for name in extra), "Unexpected test filename")
    changes[CI] = replace(workflow, suites, " ".join(suites.split() + extra))
    emulator = text(AVD)
    if reset28:
        emulator = replace(emulator, "feature/drumir-0.27", "feature/drumir-0.28")
    if (old, new) == ("0.28.0", "0.29.0"):
        emulator = replace(emulator, "feature/drumir-0.28", "feature/drumir-0.29")
    if fellowship30:
        emulator = replace(emulator, "feature/drumir-0.29", "feature/drumir-0.30")
    if clans31:
        emulator = replace(emulator, "feature/drumir-0.30", "feature/drumir-0.31")
    if memory32:
        emulator = replace(emulator, "feature/drumir-0.31", "feature/drumir-0.32")
    if lantern33:
        emulator = replace(emulator, "feature/drumir-0.32", "feature/drumir-0.33")
    prior, actual = re.findall(CHUNKS, emulator)
    require(actual == before, "Emulator workflow is out of sync")
    emulator = replace(replace(emulator, before, after), prior, before)
    emulator = sparse_parts(emulator, paths("android", old, previous["android"]),
                            paths("android", new, fresh["android"]))
    prior_sum = single(r'echo "([a-f0-9]{64})  previous.apk"', emulator)
    emulator = replace(emulator, old_sum + "  game.apk", new_sum + "  game.apk")
    changes[AVD] = replace(emulator, prior_sum + "  previous.apk", old_sum + "  previous.apk")
    smoke = text(ANDROID)
    if lantern33:
        # Keep the independent rehearsal pinned to the two dev2 versions.
        # The stable emulator now checks the same visible beats as the trial.
        smoke = replace(smoke, "40 if trial33 else 39", "39")
        smoke = replace(smoke, "41 if trial33 else 40", "40")
        smoke = replace(smoke, "    if trial33:", "    if current >= 41:")
        smoke = replace(smoke, '    trial33 = "--trial33" in sys.argv\n', "")
    old_code = int(single(r'install_and_launch\("game.apk", (\d+)\)', smoke))
    require(code > old_code, "Android version/code must increase")
    # The first chunk is regenerated with each APK's own manifest. Take
    # the previous version from that input, independent of test prose.
    older = single(r'^drumir/android/\{(' + VERSION + r')-00,', prior)
    smoke = smoke.replace(old, new).replace(older, old)
    smoke = re.sub(r'install_and_launch\("previous.apk", \d+\)',
                   f'install_and_launch("previous.apk", {old_code})', smoke)
    changes[ANDROID] = replace(smoke, f'install_and_launch("game.apk", {old_code})',
                               f'install_and_launch("game.apk", {code})')
    compile(changes[ANDROID], ANDROID.name, "exec")

    # Preserve historical changelog sections. Editors supply the release text.
    for page in (ROOT / "index.html", SITE / "index.html", SITE / "android.html",
                 SITE / "legends.html", SITE / "skills.html", SITE / "balance.html", SITE / "try-light.html"):
        html = text(page)
        html = html.replace("drumir-" + old + "/", "drumir-" + new + "/")
        html = html.replace("Echo-Drumir-" + old + ".apk", "Echo-Drumir-" + new + ".apk")
        html = re.sub(r"((?:launch|files|download)\.js\?v=)\w+",
                      lambda m: m[1] + new.replace(".", ""), html)
        html = html.replace(str(round(previous["android"]["bytes"] / 1e6)) + " МБ",
                            str(round(fresh["android"]["bytes"] / 1e6)) + " МБ")
        for label in ("Android ", "ЖИВОЙ ДРУМИР · ", "Живой Друмир · ", "Обновление ",
                      "Что изменилось в ", "Эхо Друмира ", "Эхо Друмира · ", "К игре · "):
            html = html.replace(label + old, label + new)
        html = html.replace("Установи поверх " + older, "Установи поверх " + old)
        html = html.replace("Прогресс " + older, "Прогресс " + old)
        if fellowship30:
            if page == SITE / "index.html":
                html = replace(html, "ГЛУБИНЫ ДРУМИРА · 0.29.0", "БРАТСТВО · 0.30.0")
                html = html.replace("Герой из 0.28 сохранится.", "Герой из 0.29 сохранится.")
                html = replace(html, "Твой герой из 0.28 продолжает путь. Вход в Звонницу ищи к югу от Сетных Дворов.",
                               "Герой из 0.29 продолжает путь. Разбей лагерь за Ясным городом и поговори со спутниками.")
                html = html.replace('legends.html#bell29', 'legends.html#fellowship30')
                html = replace(html, "Как найти Звонницу", "Как начать «Братство»")
            elif page == SITE / "android.html":
                html = replace(html, "Герой и настройки из 0.28 сохранятся.", "Герой и настройки из 0.29 сохранятся.")
                html = html.replace("legends.html#falls28", "legends.html#fellowship30")
            elif page == SITE / "legends.html":
                html = replace(html, "Глубины <br><i>Друмира</i>", "<i>Братство</i>")
                html = replace(html, "Под Соляными топями звонит колокол. В журнале экспедиции семь имён, а в книге караула — семь пустых вёдер. Кого поднимали из шахты?",
                               "У старой пошлины ждут пленный и лекарство. Выбор у костра решит, кто успеет до рассвета.")
                html = replace(html, '<nav><a href="#bell29">', '<nav><a href="#fellowship30">Братство</a><a href="#bell29">')
                html = replace(html, '<section id="bell29"', '''<section id="fellowship30" aria-labelledby="fellowship30-title">
<span class="over">Братство · 0.30.0</span>
<h2 id="fellowship30-title">У костра</h2>
<p class="entry">От Ясного города иди на запад к старой пошлине. Разбей лагерь через «Карта» → «В пути». После знакомства с Жрицей доступно «Лекарство». Для личной главы спутника выполни и сдай его первую просьбу.</p>
<p>Открой «Спутники» на карте глав или в паузе, чтобы выбрать свободную помощь, прикрытие или совместный приём. У Камней Душ открой «Память». Камень запоминает отклики на выбранный зов и открывает свой приём.</p>
</section>
<section id="bell29"''')
        if clans31:
            html = page31(page, html)
        if memory32:
            html = page32(page, html)
        if lantern33:
            html = page33(page, html)
        changes[page] = page28(page, html) if reset28 else html
    manifest = replace(text(MANIFEST), "const drumirVersion = '" + old + "';",
                       "const drumirVersion = '" + new + "';")
    start, tail = manifest.split("const drumirBuild = ", 1)
    changes[MANIFEST] = start + "const drumirBuild = " + json.dumps(fresh, indent=2) + ";\n" + tail.split(";\n", 1)[1]
    return changes


def page31(page, html):
    if page == ROOT / "index.html":
        html = replace(html, '<strong>Братство.</strong> У старой пошлины решается судьба пленного. Поговори со спутниками у костра, выбери приказы для боя и узнай, что помнит Камень Душ.',
                       '<strong>Война кланов.</strong> Собери гарнизон, проведи обоз и выбери, как штурмовать крепость. После поражения жители помогут освободить город.')
        html = replace(html, 'aria-label="Братство"><img class="scene" src="drumir/fellowship30/mercy.webp" alt="Жрица у костра в главе «До рассвета»">',
                       'aria-label="Война кланов"><img class="scene" src="drumir/cover.webp" alt="Обложка «Эхо Друмира»">')
    elif page == SITE / "index.html":
        html = replace(html, "БРАТСТВО · 0.30.0", "ВОЙНА КЛАНОВ · 0.31.0")
        html = replace(html, "Герой из 0.29 продолжает путь. Разбей лагерь за Ясным городом и поговори со спутниками.",
                       "Основывай клан в Совете, назначай жителей в поселениях и защищай город, пока идут обозы. Герой из 0.30 продолжает путь.")
        html = replace(html, "Герой из 0.29 сохранится.", "Герой из 0.30 сохранится.")
    elif page == SITE / "android.html":
        html = replace(html, "Герой и настройки из 0.29 сохранятся.", "Герой и настройки из 0.30 сохранятся.")
    elif page == SITE / "legends.html":
        html = replace(html, "<h1><i>Братство</i></h1>", "<h1>Война <br><i>кланов</i></h1>")
        html = replace(html, "У старой пошлины ждут пленный и лекарство. Выбор у костра решит, кто успеет до рассвета.",
                       "На тракте ждут обоз, а на стенах — гарнизон. Расставь людей и реши, с кем держать союз.")
        html = replace(html, '<nav><a href="#fellowship30">',
                       '<nav><a href="#clans31">Война кланов</a><a href="#fellowship30">')
        html = replace(html, '<section id="fellowship30"', '''<section id="clans31" aria-labelledby="clans31-title">
<span class="over">Война кланов · 0.31.0</span>
<h2 id="clans31-title">Служба и осада</h2>
<p class="entry">Основывай клан в Совете кланов. В своём городе получи грамоту через «Поселения» → «Стройка». Во вкладке «Служба» нанимай жителей и назначай стражу, ремесленника и торговца.</p>
<p>Пополняй оружейный склад в «Указах» и отправляй припасы через «Обозы». При блокаде отправленный груз ждёт, пока снизится угроза или восстановится подвоз.</p>
<p>В «Осаде» подготовь катапульту или осадную башню. Если город пал, в «Службе» можно обратиться к подполью. Дозор усилит отряд, а гонец поможет ослабить ворота.</p>
</section>
<section id="fellowship30"''')
    return html.replace("legends.html#fellowship30", "legends.html#clans31").replace("Как начать «Братство»", "Как начать «Войну кланов»")


def page32(page, html):
    if page == ROOT / "index.html":
        html = replace(html, 'aria-label="Война кланов"', 'aria-label="Память мира"')
        html = replace(html,
                       "<strong>Война кланов.</strong> Собери гарнизон, проведи обоз и выбери, как штурмовать крепость. После поражения жители помогут освободить город.",
                       "<strong>Память мира.</strong> Разгадай ночной прилив, реши судьбу кузни и встреть свою тень на Ледяном пределе.")
    elif page == SITE / "index.html":
        html = replace(html, "ВОЙНА КЛАНОВ · 0.31.0", "ПАМЯТЬ МИРА · 0.32.0")
        html = replace(html, "Основывай клан в Совете, назначай жителей в поселениях и защищай город, пока идут обозы. Герой из 0.30 продолжает путь.",
                       "Расследуй, откуда приходит ночная вода, и реши, кто будет распоряжаться кузней. Герой из 0.31 продолжает путь.")
        html = replace(html, "Герой из 0.30 сохранится.", "Герой из 0.31 сохранится.")
    elif page == SITE / "android.html":
        html = replace(html, "Герой и настройки из 0.30 сохранятся.", "Герой и настройки из 0.31 сохранятся.")
    elif page == SITE / "legends.html":
        html = replace(html, "<h1>Война <br><i>кланов</i></h1>", "<h1>Память <br><i>мира</i></h1>")
        html = replace(html, "На тракте ждут обоз, а на стенах — гарнизон. Расставь людей и реши, с кем держать союз.",
                       "На крыше солеварни лежит лодка. В Пепельной кузне ждут заката, а на Ледяном пределе нас помнит собственная тень.")
        html = replace(html, '<nav><a href="#clans31">', '<nav><a href="#memory32">Память мира</a><a href="#clans31">')
        html = replace(html, '<section id="clans31"', '''<section id="memory32" aria-labelledby="memory32-title">
<span class="over">Память мира · 0.32.0</span>
<h2 id="memory32-title">Главы 37–48</h2>
<p class="entry">На карте кампании открой «Другие вести». Соляные топи открываются после 4 глав «Цены имени», Пепельная кузня после 12, Ледяной предел после 20.</p>
<p>Осмотри стропила и полые гири. Заглуши горн, выпусти смену или передай рабочим ключи от цеха. В крепости Серебро можно закончить встречу с Тенью без боя. По возвращении о твоём решении расскажут городские вести.</p>
</section>
<section id="clans31"''')
    return html.replace("legends.html#clans31", "legends.html#memory32").replace("Как начать «Войну кланов»", "Как начать «Память мира»")


def page33(page, html):
    if page == ROOT / "index.html":
        html = replace(html, 'aria-label="Память мира"', 'aria-label="Восьмой удар"')
        html = replace(html, "<strong>Память мира.</strong> Разгадай ночной прилив, реши судьбу кузни и встреть свою тень на Ледяном пределе.",
                       "<strong>Восьмой удар.</strong> Под завалом семь шахтёров. Кто стучит восьмым? Начни со стража у Восточных ворот.")
    elif page == SITE / "index.html":
        html = replace(html, "ПАМЯТЬ МИРА · 0.32.0", "ВОСЬМОЙ УДАР · 0.33.0")
        html = replace(html, "Расследуй, откуда приходит ночная вода, и реши, кто будет распоряжаться кузней. Герой из 0.31 продолжает путь.",
                       "Спроси стража о помятом фонаре. В Ламповой за двумя дверями ты услышишь один голос. Герой из 0.32 продолжает путь.")
        html = replace(html, "Герой из 0.31 сохранится.", "Герой из 0.32 сохранится.")
    elif page == SITE / "android.html":
        html = replace(html, "Герой и настройки из 0.31 сохранятся.", "Герой и настройки из 0.32 сохранятся.")
    elif page == SITE / "balance.html":
        html = replace(html, 'legends.html#bell29">Что изменилось в 0.33.0', 'legends.html#lamp33">Что изменилось в 0.33.0')
    elif page == SITE / "legends.html":
        html = replace(html, "<h1>Память <br><i>мира</i></h1>", "<h1>Восьмой <br><i>удар</i></h1>")
        html = replace(html, "На крыше солеварни лежит лодка. В Пепельной кузне ждут заката, а на Ледяном пределе нас помнит собственная тень.",
                       "Страж пересчитал семь фонарей. Под землёй стукнули восемь раз. Прислушайся к трубе у ворот.")
        html = replace(html, '<nav><a href="#memory32">', '<nav><a href="#lamp33">Восьмой удар</a><a href="#memory32">')
        html = replace(html, '<section id="memory32"', '''<section id="lamp33" aria-labelledby="lamp33-title">
<span class="over">Восьмой удар · 0.33.0</span>
<h2 id="lamp33-title">Две двери</h2>
<p class="entry">В первой главе «За завалом» спроси стража о фонаре, а мастера о мальчике. В пятом районе сравни оба ответа. Вспомни, что чинил отец. Всё можно пройти по субтитрам.</p>
<p>После награды открой журнал, выбери «Кампания» и «К воротам пешком». В Ясном городе вернись к стражу. Если глава уже пройдена в прежней версии, для новой сцены можно создать ещё одного героя.</p>
<p>В бою парируй в последний миг. Когда над противником появится метка, нажми атаку ещё раз или продолжай держать защиту. Удар по отмеченному врагу вернёт Стражу выносливость, Чернокнижнику ману, а Дуэлянт нанесёт больше урона.</p>
</section>
<section id="memory32"''')
    return html.replace("legends.html#memory32", "legends.html#lamp33").replace("Как начать «Память мира»", "Как начать «Восьмой удар»")


def apply_changes(changes, pending):
    for dest, (source, i, digest, length) in pending.items():
        with source.open("rb") as f:
            f.seek(i * UNIT)
            part = f.read(length)
        require(hashlib.sha256(part).hexdigest() == digest, "Input changed during packaging")
        with dest.open("xb") as f:
            f.write(part)
    for path, value in changes.items():
        if value == text(path):
            continue
        with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", dir=path.parent, delete=False) as f:
            f.write(value)
        os.chmod(f.name, path.stat().st_mode & 0o777)
        os.replace(f.name, path)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apk", required=True, type=Path)
    parser.add_argument("--pck", required=True, type=Path)
    parser.add_argument("--notes", help="One plain text line for GitHub Releases")
    parser.add_argument("--apply", action="store_true", help="Write chunks, manifests, HTML links and CI metadata")
    args = parser.parse_args()
    project = text(SRC / "project.godot")
    preset = text(SRC / "export_presets.cfg")
    version = single(r'^config/version="(' + VERSION + ')"$', project)
    code = int(single(r'^version/code=(\d+)$', preset))
    require(single(r'^version/name="(' + VERSION + ')"$', preset) == version, "Version mismatch in export preset")
    manifest = text(MANIFEST)
    old = single(r"^const drumirVersion = '(" + VERSION + ")';$", manifest)
    require(tuple(map(int, old.split("."))) <= tuple(map(int, version.split("."))), "Refusing a downgrade")
    previous = json.loads(manifest.split("const drumirBuild = ", 1)[1].split(";\n", 1)[0])
    verify_apk(args.apk, args.pck, version, code)
    inputs = {"packs": args.pck, "android": args.apk}
    for group in inputs:
        verify_parts(group, old, previous[group])
    if old == version:
        for group, source in inputs.items():
            require(hashlib.sha256(source.read_bytes()).hexdigest() == previous[group]["sha256"],
                    "Existing release differs. Increase the version before replacing it.")
        print("Release", version, "already present. All chunks and both artifacts match.")
        return
    notes = args.notes or "Эхо Друмира " + version + ". Установи поверх " + old + " без удаления игры."
    require(not re.search(r'[\x00-\x1f"$\\\x60]|: | #', notes), "Use a single line of plain text in --notes")
    pending = {}
    fresh = {group: plan_parts(group, source, old, version, previous[group], pending)
             for group, source in inputs.items()}
    changes = plan(old, version, code, previous, fresh, notes)
    print(f"{old} -> {version}, {len(pending)} new files, {sum(d[3] for d in pending.values()):,} bytes")
    for path, value in changes.items():
        if value != text(path):
            print(path.relative_to(ROOT))
    if not args.apply:
        print("Dry run. To write the planned changes, repeat with --apply.")
        return
    apply_changes(changes, pending)
    for group in inputs:
        verify_parts(group, version, fresh[group])
    subprocess.run(["node", "--test", TEST], check=True, cwd=ROOT)
    print("Ready for review. Check descriptions, site size, old and new save tests before publishing.")


if __name__ == "__main__":
    main()
