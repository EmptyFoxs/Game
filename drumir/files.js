'use strict';
// Parts are numbered from 00 in each directory. Regenerate for every release.
const drumirVersion = '0.9';
const drumirBuild = {
  "packs": {
    "bytes": 64834444,
    "sha256": "735858b31b09c2eaf6bbc782cc647f2c28a7d27de8911e03d40688a18e42915b",
    "parts": [
      "c0947f630894ad19595159b472d1663c50ab7438192583f0e827275a891fb408",
      "45318ad63e89b17b929dc60fadf8ebfb3cbbd87dd4aad783bb878d26c605f7ef",
      "81ee2cdd39e5856259d58b87c8f4143b492fc2becb08f92be0a39164c2291de3",
      "c7fcf76dd5b3b680fd886a3720f1d9f0aa990f7df522bc0fd5d9b409f922e347",
      "8f075e87ca51c7751fcdb53bc7df083cb7b331970a2a49f27ebcc3a800b3e689",
      "a9f778a32035593bb5272bdc9b05c5f6d91911534013193b643b7e6f4260ca7b",
      "d57dd1541a823e701477ea7ef6e1c3535e112cfa849248aee13dfd96578baf25",
      "2f0fe13d15880579d86cfb1d07095b4c9af76d0f4000fddc8fad5a7b02cbfe0c",
      "5f70822a7cd3af88629b7990a274a1fd0a0b887d04727d21f81998aabfa362f4",
      "72bcf928e74155d97da626413fc68687e676d4c0e2f400ff315022ca0010deb4",
      "55281e52717d0d7a105a912d53d0cfe279b88873a70141fe073a1117f92d6e44",
      "9106649b4e90dbf146a5e8a94b68bc90e3d2b857b6cb8a3db5971afb77ca3eb7",
      "a1319e951205d7a607696eff5220ccb37aa38207f6fc3d5b0b6cbd2097d20715",
      "d379c8df8a30a208995b9553bbf740330756d2be3b4c10b405eeebf1bcb9b387",
      "c5fa503cbc2da7a32b3ca98fab5155450a9eb218a33bec55fcf9ce09e5a952d1"
    ]
  },
  "android": {
    "bytes": 107396027,
    "sha256": "060c94c9bf893e4798409124e6bb32120d69f0d2a0e68ecb438bd8ca5973476f",
    "parts": [
      "2c734db7c7fe1f7f2a225ddc095fd8dfb6e45dbc0e8a8f56ae4254c9ab6dc40d",
      "950bb37c47ad9a62b77e456e570d869bac196f1554b1c7e91000f4db42d8dae5",
      "c21c906e4ec6672a67526e1822d0426ae1c207abba8cbdd81c82e58e62500c83",
      "d6bdf8be1705832b60c59264605bea335c6a4dd77a1bb5970d8b0822654bbf13",
      "3b7160f568b0fe3bfaeb96a4f14f59cfbcd96b3ede557edfb0cc2c68af8fce12",
      "99b3c357b8acec52802cd21e11d51bc1310ee09f09d924e8311b63300b2d78a6",
      "b5238a6765880d1d14e468986ed5e5df1a8e9c1507edc771e13b07c91b4d7745",
      "a867bb3ed24198eb2342666b205d42bbcd166d2b21d44558018611a42545240c",
      "2309fa6c96b5d9feb0715eccdf41342e30114e1f5ffc1920542df9f37cd99af9",
      "22b4d0009b36d271535ac8d7a89b984c948169bde9c4aa28838fc2217a50a163",
      "c2646edb3702bee8a21621b4a5bcb9c59f5c80e6ecbbf4a7d30e8ad6d392c09d",
      "4dc9c68a089ba22fa6a1a75bd61528113ab89d82e6f83c4b4998b3f78517d97b",
      "ab9ee689e5c943c36b2695a0ff74756bfa97430296a0a70ae3ba6ae34c463d2e",
      "e806942b0f5ab990da4a08c2674da3cd9d22171f9dd7f90153bfaf1569551210",
      "88fad44d86a3d140d0faa052f45a78c299b3bae1a1b50f5d3d8a8a4433ebc622",
      "8bb772bbe6cdb45ea2a97490487f068496f1f20e89701e029824287259ecdc2e",
      "abc7f79f144c2b90ef602cd3b067ae9e6fb227e7be27fa0a5e5a901c8c7ae519",
      "1c2d0957cb24ae552695ee608a5608ee6e6bfce7138866774f569c29c1ab5a62",
      "eca5ac889faf0a19bb8bc991556662ca4a18d560150c24b2a9433ea1bd0eb172",
      "febba9e34533ca6bcbd95a605e8718e81dcc49facf1b3e2243d559fa800b581e",
      "ec7a86ea1ba84cc8b6329c370b847944e5b5f955fa1882ee18e1972e9ff07d2e",
      "ce9203d1277c9a55ecaa27a0e551528114ffe989569d418ccf0cb71542815e83",
      "0f4ab79883804b9bdc86e7ceccb315979b495fa83b8400c9f636c589382d5a8f",
      "143263f274342c1814e52fb607b657af4c378d70c34a50f47423cb66d8ea5475"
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
