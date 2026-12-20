'use strict';
// Parts are numbered from 00 in each directory. Regenerate for every release.
const drumirVersion = '0.8';
const drumirBuild = {
  "packs": {
    "bytes": 64487852,
    "sha256": "a148ed834bca035288981f644433cab3c93b14ca70b9b752f56d563141edb74c",
    "parts": [
      "15f3d32269d67d1c3207780779ec62fcedf573a2216a83fdcb567c582335b277",
      "45318ad63e89b17b929dc60fadf8ebfb3cbbd87dd4aad783bb878d26c605f7ef",
      "81ee2cdd39e5856259d58b87c8f4143b492fc2becb08f92be0a39164c2291de3",
      "c7fcf76dd5b3b680fd886a3720f1d9f0aa990f7df522bc0fd5d9b409f922e347",
      "8f075e87ca51c7751fcdb53bc7df083cb7b331970a2a49f27ebcc3a800b3e689",
      "a9f778a32035593bb5272bdc9b05c5f6d91911534013193b643b7e6f4260ca7b",
      "d57dd1541a823e701477ea7ef6e1c3535e112cfa849248aee13dfd96578baf25",
      "2f0fe13d15880579d86cfb1d07095b4c9af76d0f4000fddc8fad5a7b02cbfe0c",
      "a1a545260eb5a578235024b508bae8f46bc9b24e3ee1343d9e1bd309d41d1cc3",
      "e2621bd74615573a86edc6c9b14039f2c6213d7c4362945b4511cf50b4f233b4",
      "51e7309b7789878e0526060b0663893f0bd43b6312556ff87f9b28d70b751d26",
      "f55e27d068f3d634aa8314cb9f9265c1ce0153df1d5e294ccdf5e403fca73038",
      "27d2ec75dc20774e56cffbc8c874fc750628124f1d4c97d45868d48236881e6f",
      "b63caa7f47572b0d1d76bfd036bb73b487beb4cae3737d63788a580225f05eba",
      "619fde974e35c6334b0b56ddce3bf3ee95f7223336113290951a87c8dff8c476"
    ]
  },
  "android": {
    "bytes": 107039124,
    "sha256": "dceadfced3ccf04a3de6f385003b6881a7aed2e7446d22f7082207a3ed606dda",
    "parts": [
      "2c9a370cc4de27c6135e1c9af40d01c86a41e487d460233ac7af7998b8aee3f1",
      "950bb37c47ad9a62b77e456e570d869bac196f1554b1c7e91000f4db42d8dae5",
      "c21c906e4ec6672a67526e1822d0426ae1c207abba8cbdd81c82e58e62500c83",
      "d6bdf8be1705832b60c59264605bea335c6a4dd77a1bb5970d8b0822654bbf13",
      "3b7160f568b0fe3bfaeb96a4f14f59cfbcd96b3ede557edfb0cc2c68af8fce12",
      "6c3d7f2354dd50596c5433e6fd27adcbdb8aac09b52c7a72dedf50395e584a05",
      "b5238a6765880d1d14e468986ed5e5df1a8e9c1507edc771e13b07c91b4d7745",
      "a867bb3ed24198eb2342666b205d42bbcd166d2b21d44558018611a42545240c",
      "2309fa6c96b5d9feb0715eccdf41342e30114e1f5ffc1920542df9f37cd99af9",
      "22b4d0009b36d271535ac8d7a89b984c948169bde9c4aa28838fc2217a50a163",
      "c2646edb3702bee8a21621b4a5bcb9c59f5c80e6ecbbf4a7d30e8ad6d392c09d",
      "6a8a458da8135a9f9995dedf83f13c98872c636bd20a9f8221886d8f916da632",
      "1906f51d6277a8d71be4fcddac34acfdcc257f7ea953d3fb2e3ba0f76a5ab21a",
      "faa5ed6e9faaa195d94cfde6032f72acbfc042747200c9f1984047e7a150169e",
      "add4bbf36d725addbf276793daa682e09ea487a9913ab3a1d6ac204fdf0e6655",
      "d42bc654af8dfa61760bc89f20c22134449ee55046f78cefa08b80886cf9f501",
      "9c16f5b02a93d39d78a42d17b471512f8f6a7f50603ab2402d16d9c73f087fbd",
      "1d13b224dc83638c5693a0c30f03866641d406cadf57dee31e839f207930c004",
      "714ed38502c8e9304bf868db9cc0a94482a31d2631ac908db735aea82add988e",
      "946e616d4f5efc2428b3db26cff145521df84c5f51929df51afade76df9a5c78",
      "99d1c08fa42ff03f6adeb7e2e95981a7c1d65ebc47be03cb9e5801ffabcf5127",
      "c21926c47d37d5b116c1aa006fc4d660d874e9020d205ee00f5110a502baefd5",
      "d39d76d67fb25819fc43886f2fb90294c9a93273a6875fead41c775104acf2a9",
      "c33a6ae22758fb4aa08fbd0e8fb44d506718c7186a2b326e7ea4e9342f455017"
    ]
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
    const url=base+'/'+drumirVersion+'-'+String(n).padStart(2,'0');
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
