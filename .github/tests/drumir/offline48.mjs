// node .github/tests/drumir/offline48.mjs <web34 build output directory>
// Exercise the *exported* journal and decoder. Does not emulate WebGL.
import assert from 'node:assert/strict';
import { readFile, readdir, stat } from 'node:fs/promises';
import { join } from 'node:path';
import { createHash } from 'node:crypto';
import { runInNewContext } from 'node:vm';
import { Worker as Thread } from 'node:worker_threads';
import { resolveObjectURL } from 'node:buffer';

const dir=process.argv[2];
assert(dir,'pass the staging directory printed by build.sh');
const files=(await readdir(dir)).filter(x=>/^Drumir-0\.34-DEV\d+\.html$/.test(x));
// Web34 retains a hard link with the earlier file name for the runner.
// Never choose between different exports just because their names match.
assert(files.length>0);
const identities=await Promise.all(files.map(async file=>{
 const {dev,ino}=await stat(join(dir,file));
 return dev+':'+ino;
}));
assert.equal(new Set(identities).size,1,'multiple independent HTML exports');
const html=await readFile(join(dir,files[0]),'utf8');
const start=html.lastIndexOf('const id=s=>document.getElementById');
assert(start>0);
const boot=html.slice(start,html.indexOf('function fail(',start));
const saved=new Map([['EmptyFoxs.Drumir.033.hero.0','old']]);
function journal(protocol,blocked=false){
 const win={}, canvas={addEventListener(){}};
 const localStorage={
  setItem(k,v){if(blocked)throw Error('full');saved.set(k,v)},
  removeItem(k){saved.delete(k)},
  getItem(k){return saved.get(k)??null}
 };
 runInNewContext(boot,{location:{protocol},window:win,localStorage,innerHeight:390,innerWidth:844,
  document:{getElementById:()=>canvas,addEventListener(){}}});
 return win.drumirFile34??win.drumirJournal34;
}
const disk=journal('file:');
for(const n of [0,1,35]){
 assert(disk.writeSlot(n,'DR34.hero'+n));
 assert(disk.selectSlot(n));
 assert.equal(journal('file:').current(),n);
}
for(const n of [-1,36,0.5,'0'])assert(!disk.writeSlot(n,'DR34.invalid'));
assert(!disk.writeSlot(0,'DR28.other'));
assert(!disk.writeSlot(0,'DR34.'+'x'.repeat(360000)));
assert(!journal('file:',true).writeSlot(0,'DR34.lost'));
assert.equal(disk.readSlot(0),'DR34.hero0');
assert.equal(disk.readSlot(1),'DR34.hero1');
assert.equal(saved.get('EmptyFoxs.Drumir.033.hero.0'),'old');
assert.equal(journal('https:').readSlot(0),'');
assert(journal('https:').writeSlot(0,'DR34.web'));
assert.equal(disk.readSlot(0),'DR34.hero0');
assert(journal('content:').writeSlot(1,'DR34.content'));
console.log('PASS journal guards, cold reads, full store, website isolation');

// Run the exact blob script on a thread, including the transfer list.
// Failure mode simulates a device losing the worker during decoding.
let transfers=0, alive=0;
function threadMode(crash){
 return class {
  constructor(url){
   const blob=resolveObjectURL(url);
   this.ready=blob.text().then(source=>{
    const prefix='const port=require("node:worker_threads").parentPort; let onmessage; const postMessage=(d,t)=>port.postMessage(d,t); port.on("message",data=>onmessage({data}));';
    const job=this.job=new Thread(prefix+source,{eval:true});
    alive++;
    job.on('error',e=>this.onerror({preventDefault(){},cause:e}));
    job.on('message',data=>{transfers++;this.onmessage({data})});
   });
  }
  async postMessage(data){
   await this.ready;
   if(crash && transfers===3)this.onerror({preventDefault(){}});
   else this.job.postMessage(data);
  }
  terminate(){alive--;this.job.terminate()}
 };
}
const first=html.indexOf('// One outstanding chunk');
const stop=html.indexOf('\n}',html.indexOf('function localResponse(file)'))+2;
assert(first>0 && stop>first);
const decoder=html.slice(first,stop)+'\nlocalResponse';
const net=()=>assert.fail('network request during standalone decode');
const js=await readFile(join(dir,'output/index.js'),'utf8');
const http=runInNewContext(js.slice(0,js.indexOf('\n})();')+6)+'\nbridgeFetch34',{
 AbortController, ReadableStream, Response, DecompressionStream,
 fetch:async name=>{
  assert.match(name,/^index\.(pck|wasm)-[a-f0-9]{64}\.bin$/);
  const data=await readFile(join(dir,'output',name));
  assert(name.includes(createHash('sha256').update(data).digest('hex')));
  return new Response(data);
 }
});
for(const kind of ['wasm','pck']){
 const name='index.'+kind;
 const expected=Buffer.from(await (await http(name)).arrayBuffer());
 if(kind==='wasm')assert(WebAssembly.validate(expected));
 for(const mode of ['thread','interrupted','no-worker']){
  transfers=0;
  const chunks=Array.from(html.matchAll(new RegExp('class="raw-'+kind+'">([^<]+)</script>','g')),m=>({
   textContent:m[1],remove(){this.textContent=null}
  }));
  const local=runInNewContext(decoder,{
   document:{querySelectorAll(s){assert.equal(s,'.raw-'+kind);return chunks}},
   fetch:net,Blob,URL,Response,ReadableStream,DecompressionStream,atob,setTimeout,
   Worker:mode==='no-worker'?undefined:threadMode(mode==='interrupted')
  });
  const response=await local(name);
  assert.equal(+response.headers.get('content-length'),expected.length);
  assert(Buffer.from(await response.arrayBuffer()).equals(expected));
  assert(chunks.every(x=>x.textContent===null));
  assert.equal(transfers,mode==='thread'?chunks.length:mode==='interrupted'?3:0);
  assert.equal(alive,0);
  console.log('PASS',name,mode,expected.length,transfers);
 }
}
