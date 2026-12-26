// Run with Node 20+ from a checkout including drumir/packs and drumir/android.
// All fetches below read local release files. No live server is required.
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { createHash, webcrypto } from 'node:crypto';
import { runInNewContext } from 'node:vm';
import { test } from 'node:test';

const root=new URL('../../../drumir/',import.meta.url);
const js=await readFile(new URL('files.js',root),'utf8');

function checkout(secure=true) {
  const calls=new Map(), samples=[];
  let corrupt='', remaining=0;
  async function fetch(url,{cache,signal}) {
    const path=new URL(url,'https://example.test/Game/drumir/').pathname.slice('/Game/drumir/'.length);
    assert.match(path,/^(packs|android)\/\d+\.\d+(?:\.\d+)?b?-\d\d$/);
    const list=calls.get(path) || [];
    list.push(cache);
    calls.set(path,list);
    const bytes=await readFile(new URL(path,root),{signal});
    if(path===corrupt && remaining-->0) bytes[bytes.length-1]^=1;
    return {ok:true,arrayBuffer:()=>bytes};
  }
  const download=runInNewContext(js+'\ndownloadParts',{
    fetch, crypto: secure?webcrypto:undefined, AbortController, setTimeout, clearTimeout
  });
  return {calls,samples,damage(path,n){corrupt=path;remaining=n;},
    load:(folder,length,checksum)=>download(folder,length,checksum,n=>samples.push(n))};
}

const web=['packs',70776808,'baff227715e4de925816455db8cf54d0933dd9290cb5bdc711b341644c0302ca'];
const apk=['https://example.test/Game/drumir/android',113318653,'e45c1e95d113291931bcd4aed269d5fd50e9745609e18854578a7623d4b75190'];
for(const [spec,bad,parts] of [[web,'packs/0.23.0-15',16],[apk,'android/0.23.0-25',26]]) {
  test('reload only '+bad+' after one bit changes',async()=>{
    const page=checkout();
    page.damage(bad,1);
    const data=await page.load(...spec);
    assert.equal(createHash('sha256').update(data).digest('hex'),spec[2]);
    assert.equal(page.calls.size,parts);
    assert.deepEqual(page.calls.get(bad),['default','reload']);
    for(const [path,attempts] of page.calls) {
      assert.deepEqual(attempts,path===bad?['default','reload']:['default']);
    }
    assert.equal(page.samples.length,parts);
    assert.ok(page.samples.every((v,i,a)=>v>(a[i-1]??0)));
    assert.equal(page.samples.at(-1),1);
  });
}
test('stop on persistent damage and do not report completion',async()=>{
  const page=checkout();
  page.damage('packs/0.23.0-00',Infinity);
  await assert.rejects(page.load(...web),/Повреждён файл packs\/0\.23\.0\-00/);
  assert.deepEqual(page.calls.get('packs/0.23.0-00'),['default','reload','reload']);
  assert.ok(!page.samples.includes(1));
});
test('reject mixed builds before fetching',async()=>{
  const page=checkout();
  await assert.rejects(page.load(web[0],web[1],apk[2]),/Обнови страницу/);
  assert.equal(page.calls.size,0);
});
test('load Web over local HTTP without Web Crypto',async()=>{
  const page=checkout(false);
  const data=await page.load(...web);
  assert.equal(createHash('sha256').update(data).digest('hex'),web[2]);
});
