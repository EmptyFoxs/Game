import concurrent.futures
import hashlib
import json
import time
import urllib.request

site = "https://emptyfoxs.github.io/Game/drumir/"
release = "https://github.com/EmptyFoxs/Game/releases/download/drumir-0.26.0/Echo-Drumir-0.26.0.apk"
apk_sha = "65a3c4cabfd8e2db8aa85b0bc10a392be71ba2847bcfbb110381e3a759b0c7bc"
pck_sha = "cfe7dcd0fa2a18d60d2b405593f459a26dbff8ca57b135805063fba54cd0fcb6"

def get(url):
    req=urllib.request.Request(url,headers={"User-Agent":"Drumir release smoke test","Cache-Control":"no-cache"})
    with urllib.request.urlopen(req, timeout=45) as res:
        return res.read()

def wait_for_pages():
    for i in range(26):
        try:
            home = get(site+"?release=0260").decode()
            js = get(site+"files.js?v=0260").decode()
            if "МИР БЕЗ ГЕРОЯ · 0.26.0" in home and "const drumirVersion = '0.26.0'" in js:
                assert 'id="house"' in get(site+"legends.html?release=0260").decode()
                assert "0.26.0" in get(site+"android.html?release=0260").decode()
                assert get(site+"index.wasm")[:4] == b"\0asm"
                return json.loads(js.split("const drumirBuild = ",1)[1].split(";\n",1)[0])
        except (OSError, ValueError):
            pass
        time.sleep(10)
    raise SystemExit("Public GitHub Pages did not show 0.26.0")

def verify(group, spec):
    names = [f"{group}/{spec['reuse'].get(str(i),'0.26.0')}-{i:02d}"
             for i in range(len(spec["parts"]))]
    digest = hashlib.sha256()
    with concurrent.futures.ThreadPoolExecutor(max_workers=6) as pool:
        for name, expected, data in zip(names,spec["parts"],pool.map(lambda n:get(site+n),names)):
            assert hashlib.sha256(data).hexdigest() == expected,name
            digest.update(data)
    assert digest.hexdigest() == spec["sha256"]
    assert digest.hexdigest() == (apk_sha if group=="android" else pck_sha)
    print("Verified live",group,len(names),"parts")

def github():
    for i in range(14):
        try:
            data=get(release)
        except OSError:
            time.sleep(10)
            continue
        assert len(data)==113502377 and hashlib.sha256(data).hexdigest()==apk_sha
        print("Verified live GitHub Releases APK")
        return
    raise SystemExit("Public APK URL did not respond")

with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:
    pending=pool.submit(github)
    build=wait_for_pages()
    for key,spec in build.items():verify(key,spec)
    pending.result()
