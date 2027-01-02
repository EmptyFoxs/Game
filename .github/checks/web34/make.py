from pathlib import Path
import base64,gzip,zipfile,sys,json,hashlib,zlib
out=Path('output')
pack=out/'index.pck'
version=(Path(__file__).resolve().parents[3]/'drumir-src/project.godot').read_text()
assert 'config/version="0.34.0-dev79"' in version, 'Mismatched project version'
template=Path("launch.in").read_text().replace('PACKSIZE',str(pack.stat().st_size))
assert '0.34 DEV79' in template
if 'single' in sys.argv:
 cover='data:image/webp;base64,'+base64.b64encode((out/'ford.webp').read_bytes()).decode()
 pre,post=template.replace("ford.webp",cover).split('<!--RUNTIME-->')
 # Keep binary data out of JS literals, stream decoded bytes to the loader.
 with open('Drumir-0.34-DEV79.html','w') as f:
  f.write(pre)
  for kind in ['wasm','pck']:
   src=(out/('index.'+kind)).read_bytes()
   data=gzip.compress(src,compresslevel=3,mtime=0)
   for i in range(0,len(data),262144):
    f.write('<script type="application/octet-stream" class="raw-'+kind+'">'+base64.b64encode(data[i:i+262144]).decode()+'</script>\n')
  f.write('<script>\n'+Path(__file__).with_name('decode.js').read_text())
  f.write('''function localResponse(file){
 const type=file.slice(6);
 const compressed=Array.from(document.querySelectorAll('.raw-'+type));
 const length=type==='pck'?'''+str(pack.stat().st_size)+''':32012415;
 const decoded=decodeStream(compressed);
 return Promise.resolve(new Response(decoded,{headers:{'content-type':type==='wasm'?'application/wasm':'application/octet-stream','content-length':String(length)}}));
}
''')
  script=(out/'index.js').read_text()
  script=script.replace('if("serviceWorker"in navigator)','if(location.protocol==="https:"&&"serviceWorker"in navigator)')
  assert script.count("return fetch(file).then(function (response)")==1
  script=script.replace("return fetch(file).then(function (response)","return localResponse(file).then(function (response)")
  for kind in ['audio.worklet.js','audio.position.worklet.js']:
   url='data:text/javascript;base64,'+base64.b64encode((out/('index.'+kind)).read_bytes()).decode()
   assert '`${loadPath}.'+kind+'`' in script
   script=script.replace('`${loadPath}.'+kind+'`',json.dumps(url))
  f.write(script+'\n</script>\n')
  f.write(post)

# Only the hosted version uses content-addressed chunks. Build the standalone
# file above from the untouched runtime, WASM, worklets and game pack.
def chunks(path, mime):
 size = 6 * 1024 * 1024
 compressed = gzip.compress(path.read_bytes(), compresslevel=6, mtime=0)
 parts = []
 verify = zlib.decompressobj(16 + zlib.MAX_WBITS)
 with path.open('rb') as original:
  for i in range(0, len(compressed), size):
   block = compressed[i:i+size]
   name = path.name + '-' + hashlib.sha256(block).hexdigest() + '.bin'
   part = out / name
   part.write_bytes(block)
   readback = part.read_bytes()
   decoded = verify.decompress(readback)
   if readback != block or decoded != original.read(len(decoded)):
    raise ValueError('Invalid compressed part ' + name)
   parts.append(name)
  if not verify.eof or verify.unused_data or original.read(1):
   raise ValueError('Incomplete gzip stream ' + path.name)
 print(path.name, path.stat().st_size, '->', len(compressed), 'bytes in', len(parts), 'parts')
 return {'size':path.stat().st_size, 'type':mime, 'parts':parts}

assets = {'index.wasm':chunks(out/'index.wasm','application/wasm'),
          'index.pck':chunks(pack,'application/octet-stream')}
hook = Path(__file__).with_name('stream.js').read_text().replace('__DRUMIR_ASSETS__', json.dumps(assets))
runtime = out/'index.js'
script = runtime.read_text()
call = 'return fetch(file).then(function (response)'
if script.count(call) != 1: raise RuntimeError('Unexpected Godot HTTP loader')
script = script.replace(call, call.replace('fetch(file)', 'bridgeFetch34(file)'))
runtime.write_text(hook + '\n' + script)
(out/'index.html').write_text(template.replace('<!--RUNTIME-->','<script src="index.js"></script>'))
for key in assets: (out/key).unlink()
if 'zip' in sys.argv:
 with zipfile.ZipFile("Drumir-0.34-DEV79-Web.zip","w",compression=zipfile.ZIP_DEFLATED,compresslevel=3) as z:
  for f in sorted(out.iterdir()):
   z.write(f,f.name,compress_type=zipfile.ZIP_STORED if f.suffix=='.bin' else zipfile.ZIP_DEFLATED)

# Prove identity between the bytes in the two downloadable formats and the
# original Godot export, before launching the browser on the actual files.
if 'single' in sys.argv and 'zip' in sys.argv:
 import re
 html = Path('Drumir-0.34-DEV79.html').read_bytes()
 with zipfile.ZipFile("Drumir-0.34-DEV79-Web.zip") as archive:
  assert archive.testzip() is None
  assert archive.read('index.html') == (out/'index.html').read_bytes()
  assert archive.read('index.js') == (out/'index.js').read_bytes()
  for key,meta in assets.items():
   kind = key.split('.')[1]
   raw = re.findall(rb'class="raw-'+kind.encode()+rb'">([^<]+)</script>',html)
   assert raw
   standalone = gzip.decompress(b''.join(base64.b64decode(x,validate=True) for x in raw))
   payload = gzip.decompress(b''.join(archive.read(x) for x in meta['parts']))
   assert payload == standalone and len(payload) == meta['size']
   if kind=='pck':
    assert b'0.34.0-dev79' in payload
    for module in [b'saga/ash263', b'saga/gear264', b'saga/key265', b'saga/net266', b'saga/nut267', b'saga/line268', b'saga/window269', b'saga/cord269',
                   b'saga/map256', b'saga/shard257', b'saga/bread258', b'saga/coin259', b'saga/letter260', b'saga/tanya261', b'saga/palm262',
                   b'saga/collection251', b'saga/spark252', b'saga/pendulum253', b'saga/vow253', b'saga/wall254', b'saga/braces255',
                   b'saga/ruby246', b'saga/vow246', b'saga/gear247', b'saga/hunters248', b'saga/fairy249', b'saga/bloom250',
                   b'saga/cage240', b'saga/bear241', b'saga/bead242', b'saga/shad243', b'saga/debt244', b'saga/letter245', b'saga/vow245',
                   b'saga/bench235', b'saga/saw236', b'saga/reserve237', b'saga/evac238', b'saga/last239', b'saga/vow239',
                   b'saga/power229', b'saga/sign230', b'saga/rat231', b'saga/kids232', b'saga/hour233', b'saga/lash234',
                   b'saga/frame180', b'saga/pledge180', b'saga/durin181', b'saga/debt182',
                   b'saga/cart183', b'saga/pass184', b'saga/refuge185',
                   b'saga/kitchen168', b'saga/flood169', b'saga/bell169', b'saga/tide170',
                   b'saga/strand170', b'saga/dispatch171', b'saga/cloak172', b'saga/rescue173',
                   b'saga/star174', b'saga/crew175', b'saga/sand176', b'saga/nata177', b'saga/ray178', b'saga/call179',
                   b'saga/leash162', b'saga/glass163', b'saga/twin163', b'saga/ward164',
                   b'saga/hearth165', b'saga/choir166', b'saga/shoring167', b'saga/pin161', b'saga/acid161', b'saga/cradle160', b'saga/winch159', b'saga/smith158', b'sieges/parapet159', b'saga/exit117', b'saga/ring118', b'saga/glass119', b'saga/clock120',
                   b'saga/ember121', b'saga/ink122', b'saga/cask123', b'saga/wall124',
                   b'saga/axle125', b'saga/dome126', b'saga/shadow127', b'saga/vein128',
                   b'saga/bear129', b'saga/echo130', b'saga/ratchet131', b'saga/hearth132',
                   b'saga/order133', b'saga/captive134', b'saga/hoist135', b'saga/edge136', b'saga/quiver137', b'saga/keyring138', b'saga/ward139', b'saga/slope139', b'saga/loom140', b'saga/crutch141', b'saga/nest142', b'saga/jade143', b'saga/pass143', b'saga/reserve144', b'saga/price145', b'saga/ladder146', b'saga/tackle146', b'saga/sprout147', b'saga/prism147', b'saga/lock148', b'saga/ticket148', b'saga/pillar149', b'saga/wax149', b'saga/chrono150', b'saga/yesterday150', b'saga/relief151', b'saga/flash151', b'saga/ring152', b'saga/lower152', b'districts/stock34',
                   b'saga/tally110', b'saga/stairs112', b'saga/table113', b'saga/breach114',
                   b'saga/photo115', b'saga/seal116', b'saga/border103', b'saga/pipes104', b'saga/spiral104', b'saga/voice105',
                   b'saga/nerve106', b'saga/pact107', b'saga/tuzik108', b'saga/mirror109', b'saga/stamp90', b'saga/mould91', b'saga/fragment92', b'saga/garden93',
                   b'saga/charter94', b'saga/orcus95', b'saga/wedge96', b'saga/walls97', b'saga/courier98', b'saga/span99', b'saga/arch100', b'saga/scouts101',
                   b'saga/pledge100', b'saga/gates102', b'delves/slate.gdshader', b'abbey/wild/ground.gdshader', b'saga/well84', b'saga/rain85', b'saga/clay86', b'saga/portico87', b'saga/bell88', b'saga/heart89',
                   b'saga/jade76', b'saga/bagh77', b'saga/clutch78', b'saga/parcel79', b'saga/palms80',
                   b'saga/formation81', b'saga/dana82', b'saga/cradle83', b'wild/terrain/earth.gdshader',
                   b'saga/landing34', b'saga/gate69', b'saga/portal70', b'saga/arena71', b'saga/bianca72', b'saga/roll73', b'saga/lathe74', b'saga/mirror75', b'saga/mantle34', b'bank34/coppice34', b'saga/blade34', b'saga/satchel34', b'saga/bridle34', b'saga/sap34',
                   b'saga/agate34', b'bank34/patches34', b'bank34/meadow34',
                   b'saga/pack34', b'saga/lilim34', b'saga/circle34', b'bank34/brink34',
                   b'saga/deposition34', b'saga/older34', b'bank34/cover34', b'saga/chair34',
                   b'saga/plaza34', b'name27/charter34', b'saga/watch16', b'saga/ruata34',
                   b'journey/watchgate34', b'saga/fittings34', b'saga/ironwork34',
                   b'saga/witness34', b'saga/clasp34', b'saga/cup34', b'delves/snares34',
                   b'delves/catches34', b'bank34/meadow34', b'wild/places/outposts34',
                   b'chronicle/approach34',
                   b'chronicle/roofboat34', b'chronicle/weights34', b'chronicle/deepbell34', b'chronicle/outlet34',
                   b'chronicle/nozzle34', b'chronicle/gear34', b'chronicle/joint34', b'chronicle/shift34',
                   b'chronicle/ceiling34', b'chronicle/lens34', b'chronicle/twinsice34', b'chronicle/mirror34',
                   b'chronicle/name34', b'chronicle/writ34', b'chronicle/twins34',
                   b'chronicle/spoon34', b'saga/roar34', b'saga/beaters34', b'delves/egress34',
                   b'wild/places/lights34', b'profiles/pocket34', b'bank34/wheel34',
                   b'forge34/yoke', b'bank34/millorder34', b'delves/bays34',
                   b'saga/wardrobe34', b'saga/nest34', b'saga/silver34', b'saga/dust34',
                   b'saga/lun34', b'saga/promise34', b'saga/keep34', b'saga/makaria34',
                   b'districts/provenance34', b'portraits/stubborn34',
                   b'saga/assay34', b'saga/durin34', b'saga/freight34', b'saga/doc34',
                   b'saga/lena34', b'saga/heart34', b'saga/wing34',
                   b'saga/throne34', b'saga/loom34', b'saga/silk34', b'saga/needle34',
                   b'saga/valley34', b'saga/claw34', b'saga/fang34', b'saga/shadows34']:
     assert module in payload,module
   print('DEV79 identity',key,len(payload),hashlib.sha256(payload).hexdigest())
   del payload,standalone
