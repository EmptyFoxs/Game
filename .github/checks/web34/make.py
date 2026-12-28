from pathlib import Path
import base64,gzip,zipfile,sys,json
out=Path('output')
pack=out/'index.pck'
template=Path("launch.in").read_text().replace('PACKSIZE',str(pack.stat().st_size))
(out/'index.html').write_text(template.replace('<!--RUNTIME-->','<script src="index.js"></script>'))
if 'zip' in sys.argv:
 with zipfile.ZipFile("Drumir-0.34-DEV1-Web.zip","w",compression=zipfile.ZIP_DEFLATED,compresslevel=3) as z:
  for f in sorted(out.iterdir()):z.write(f,f.name)
if 'single' in sys.argv:
 pre,post=template.split('<!--RUNTIME-->')
 # Keep binary data out of JS literals, stream decoded bytes to the loader.
 with open('Drumir-0.34-DEV1.html','w') as f:
  f.write(pre)
  for kind in ['wasm','pck']:
   src=(out/('index.'+kind)).read_bytes()
   data=gzip.compress(src,compresslevel=3,mtime=0)
   for i in range(0,len(data),262144):
    f.write('<script type="application/octet-stream" class="raw-'+kind+'">'+base64.b64encode(data[i:i+262144]).decode()+'</script>\n')
  f.write('''<script>
function localResponse(file){
 const type=file.slice(6);
 const compressed=Array.from(document.querySelectorAll('.raw-'+type));
 const length=type==='pck'?'''+str(pack.stat().st_size)+''':32012415;
 let next=0;
 const stream=new ReadableStream({pull(c){
  if(next>=compressed.length){c.close();return}
  const elem=compressed[next++];
  const encoded=elem.textContent;elem.remove();compressed[next-1]=null;
  if(Uint8Array.fromBase64){c.enqueue(Uint8Array.fromBase64(encoded));return}
  const raw=atob(encoded),buf=new Uint8Array(raw.length);
  for(let i=0;i<raw.length;i++)buf[i]=raw.charCodeAt(i);c.enqueue(buf);
 }});
 const decoded=stream.pipeThrough(new DecompressionStream('gzip'));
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
