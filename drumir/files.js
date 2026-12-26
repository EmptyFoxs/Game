'use strict';
// Parts are numbered from 00 in each directory. Regenerate for every release.
const drumirVersion = '0.23.0';
const drumirBuild = {
  "packs": {
    "bytes": 70776808,
    "sha256": "baff227715e4de925816455db8cf54d0933dd9290cb5bdc711b341644c0302ca",
    "parts": [
      "ca0c9a2c92848907f2c2a6f330a892c172dd5002796a93bb87c1d00f38053ceb",
      "45318ad63e89b17b929dc60fadf8ebfb3cbbd87dd4aad783bb878d26c605f7ef",
      "81ee2cdd39e5856259d58b87c8f4143b492fc2becb08f92be0a39164c2291de3",
      "c7fcf76dd5b3b680fd886a3720f1d9f0aa990f7df522bc0fd5d9b409f922e347",
      "8f075e87ca51c7751fcdb53bc7df083cb7b331970a2a49f27ebcc3a800b3e689",
      "a9f778a32035593bb5272bdc9b05c5f6d91911534013193b643b7e6f4260ca7b",
      "d57dd1541a823e701477ea7ef6e1c3535e112cfa849248aee13dfd96578baf25",
      "2f0fe13d15880579d86cfb1d07095b4c9af76d0f4000fddc8fad5a7b02cbfe0c",
      "00dd7dc723767c31fe47b814c86afa3278f249bd436a556f1c094adf087b2ca3",
      "6eac41936a3b5942882fbc1305cb3779df833b61dfef602793d5ea2eeb723da8",
      "0aa8c06089efabcec249507635f07b6364f7610df1915021e2a475686526b8a2",
      "e3c2d4936b18d495988e24589828f0e82eaba758fe675a6c7ece18b2a17d0733",
      "9cbc9471d24119d1f88fec7ecf5757c1a7a5e2ae5761066d9dd72caca1a3112c",
      "0e4186adf65bd95666a628f723373ac219dcd25939358bdc9de7e4f294aa2ddd",
      "626b57354e20023e2788edd0d7f1519bc892b8f55e59e27b11ed8a5ca138dd8f",
      "1cc46348ee56a1e9a187a68cd48bb47b5726779e56bee4a439e793d2a5d6b66e"
    ],
    "reuse": {
      "1": "0.9",
      "2": "0.9",
      "3": "0.9",
      "4": "0.9",
      "5": "0.9",
      "6": "0.9",
      "7": "0.9"
    }
  },
  "android": {
    "bytes": 113318653,
    "sha256": "e45c1e95d113291931bcd4aed269d5fd50e9745609e18854578a7623d4b75190",
    "parts": [
      "e27887424c884cc2054fec6c34ed9e42cab48f6826ed12f7cda20b198923dace",
      "9787064cc19974d0c81ba62384837b02e2f16e71dd274ef094dc16ecfbd3fc4a",
      "c6eb556ed603c439476e84e07587466debb315be1f15cc8a48e8cac7c208eae8",
      "6479fdb44443ea3e533f01dae33f59e7888779cfd83841fd95361e39c182a4fc",
      "143b1ea1a4b14897ffbb54923a7b6d6d8f4b0fe0f56226fd43a0ec707781b715",
      "d62518245ee6f7352bceb3bb69912a019837d1cb03b45cdcbe42d441cc7ba5e5",
      "d744e13fc786a878c0ac13e6b6a8254956e2a8540ab0f3fe550d1b850687ba2e",
      "8338bd14ab370b3352e398b774ea61b975f3a0d2430eb33efb98c96c52a03063",
      "cd6a8dae9b36709d34fed2404a7651785c3cbcaca0496d2d996118c6cdafc786",
      "6efb7a8af3e5213638d21ebcbe79919ea542881ecd3833cfa9aebf702202b2fd",
      "1a16f46ed08c520cfef92067c0327079d96dce7a4f1d6ea5421e48eb85f88645",
      "16db6b58d65e28603c7d2eac63f542c6f2d0a72ca8e0d47acd370ce92525acd2",
      "54d2c9fc759a011870e695b2485b977cd9d2d0f14a31e5366533ef3084213d01",
      "690dcdfbbf44460231b3848561af0872db5b486054f41e8d58e62f19e38d704d",
      "0552fdc512195855802eab0edac1238c7246099fdd6454bee506ff944ff6d9b7",
      "3819c25ef417e92b8dbe99478134274b238e4aeaef2cf30dfe63f2efe1efff16",
      "55c413c529fe5dd7591510109201e07f965713ac0646bd0fe3101063c5b13c49",
      "ce35bdbd9b6819771b78f07fd3a1ad1ef25afa1cc85c397f8ccc546329ded74c",
      "7706233374f633ae037fedebdc85193b11942d79a3ea4eff10e8a661a6c122ab",
      "2ec9c7144fff1a412df92a00c884e463182f4172d44dbe9543f5584dd1460f2f",
      "32bca026db89762ebf87a9873945a0cbbfb8a136fbfb50a725071891266c61fa",
      "e90cd465300f669dc295f5349f612f24ae60675bb2e85b762e09fc80f1b2c149",
      "0b05ead2a8dea043356b49c732d1983deb4bdcad999880ec563409e8d794f5de",
      "5040879ab40f0ae0508e7c478f9344d596c09e874c987bd03ab7ca4c5691f137",
      "ad38b6036edac0e49e19628d074394696a2d77265c89b683f74ce606306b4632",
      "642449f7f6262e6980e86565bc4e6a5b92ab5bc383f7da4e253c0685ab3cc854"
    ],
    "reuse": {}
  }
};

async function downloadParts(folder,bytes,digest,progress) {
  const size=4500000;
  const base=folder.replace(/\/+$/,'');
  const build=drumirBuild[base.split('/').pop()];
  if (!build || build.bytes!==bytes || build.sha256!==digest || build.parts.length!==Math.ceil(bytes/size)) {
    throw Error('Обнови страницу для загрузки новой версии.');
  }
  const subtle=globalThis.crypto?.subtle;
  async function sha256(data) {
    const hash=await subtle.digest('SHA-256',data);
    return Array.from(new Uint8Array(hash),c=>c.toString(16).padStart(2,'0')).join('');
  }

  // Write each verified part straight to the final buffer. Keep at most three in flight.
  const data=new Uint8Array(bytes);
  const pending=new Set();
  let next=0, received=0, stopped=false;
  async function readPart(n,offset) {
    // Immutable parts with identical hashes can stay in a previous release.
    const version=build.reuse[n] || drumirVersion;
    const url=base+'/'+version+'-'+String(n).padStart(2,'0');
    for(let attempt=0;attempt<3;attempt++){
      const request=new AbortController();
      pending.add(request);
      const timeout=setTimeout(()=>request.abort(),90000);
      try {
        const resp=await fetch(url,{cache:attempt?'reload':'default',signal:request.signal});
        if(!resp.ok) throw Error(url+' HTTP '+resp.status);
        const part=new Uint8Array(await resp.arrayBuffer());
        if(part.length!==Math.min(size,bytes-offset)) throw Error('Размер '+url);
        // Reject a bad cached response even if its length is correct.
        if(subtle && await sha256(part)!==build.parts[n]) throw Error('Повреждён файл '+url);
        return part;
      } catch(error) {
        if(stopped || attempt===2) throw error;
      } finally {
        clearTimeout(timeout);
        pending.delete(request);
      }
    }
  }
  const worker=async()=>{
    while(!stopped && next<build.parts.length){
      const n=next++, offset=n*size;
      const part=await readPart(n,offset);
      if(stopped) return;
      data.set(part,offset);
      received+=part.length;
      progress(received/bytes);
    }
  };
  try {
    await Promise.all([worker(),worker(),worker()]);
  } catch(error) {
    // Don't let old requests update a new attempt's progress.
    stopped=true;
    for(const request of pending) request.abort();
    throw error;
  }
  if(subtle && await sha256(data)!==digest) throw Error('Повторная загрузка нужна для обновления файлов');
  return data;
}
