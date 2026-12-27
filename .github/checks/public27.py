from concurrent.futures import ThreadPoolExecutor
from urllib.request import Request,urlopen
import hashlib,json,time

site="https://emptyfoxs.github.io/Game/drumir/"
release="https://github.com/EmptyFoxs/Game/releases/download/drumir-0.27.0/Echo-Drumir-0.27.0.apk"

def get(url):
 with urlopen(Request(url,headers={"User-Agent":"Drumir release QA","Cache-Control":"no-cache"}),timeout=45) as f:return f.read()

def until(check):
 for attempt in range(30):
  try:
   return check()
  except (OSError,ValueError,AssertionError):
   if attempt==29:raise
   time.sleep(12)

def pages():
 assert "ВЕЛИКАЯ САГА · 0.27.0" in get(site+"?v=0270").decode()
 assert 'id="name"' in get(site+"legends.html?v=0270").decode()
 data=get(site+"files.js?v=0270").decode()
 assert "const drumirVersion = '0.27.0'" in data
 return json.loads(data.split("const drumirBuild = ",1)[1].split(";\n",1)[0])

def apk():
 data=get(release)
 assert hashlib.sha256(data).hexdigest()=="81dea5771078db71e3f1658fbb344a0c4b661fbb2f00e2b418cd14c4256af2d6"
 print("Verified public APK",len(data))

with ThreadPoolExecutor(max_workers=8) as pool:
 done=pool.submit(until,apk)
 manifest=until(pages)
 for group, spec in manifest.items():
  digest=hashlib.sha256()
  urls=[site+f"{group}/{spec['reuse'].get(str(i),'0.27.0')}-{i:02d}" for i in range(len(spec['parts']))]
  for part,want in zip(pool.map(get,urls),spec["parts"]):
   assert hashlib.sha256(part).hexdigest()==want
   digest.update(part)
  assert digest.hexdigest()==spec["sha256"]
  print("Verified public",group,len(urls),"parts")
 done.result()
