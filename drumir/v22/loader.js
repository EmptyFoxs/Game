'use strict';
const drumirVersion='0.21.0';
const drumirBuild={
  "packs": {
    "bytes": 68793628,
    "sha256": "4df6255e9cb8c9543e9d954f25c9b497624626936c480749fd1ba987d290fd06",
    "parts": [
      "fe72ed9e12ad324e719fbee546be6c99468f0965008f4024742e4f4dba7c4196",
      "45318ad63e89b17b929dc60fadf8ebfb3cbbd87dd4aad783bb878d26c605f7ef",
      "81ee2cdd39e5856259d58b87c8f4143b492fc2becb08f92be0a39164c2291de3",
      "c7fcf76dd5b3b680fd886a3720f1d9f0aa990f7df522bc0fd5d9b409f922e347",
      "8f075e87ca51c7751fcdb53bc7df083cb7b331970a2a49f27ebcc3a800b3e689",
      "a9f778a32035593bb5272bdc9b05c5f6d91911534013193b643b7e6f4260ca7b",
      "d57dd1541a823e701477ea7ef6e1c3535e112cfa849248aee13dfd96578baf25",
      "2f0fe13d15880579d86cfb1d07095b4c9af76d0f4000fddc8fad5a7b02cbfe0c",
      "9316a4f1a1578ea1fe33b13fd58385e99b8e8053b3e643e37c0eb2797f2391f0",
      "68fbd789ad01f09a256ebf14b650094f5bd913701af649a21e869452bf0b4335",
      "dcc6f1c9fff611416131ddf82de26c586d2d6b602398b83ca42885a1e6688329",
      "9a637f53382a4bc8e7f5724d44320b2f7bd20686ad18b8d6b2ef9588cafa034d",
      "88e109add6c5a46b4e7d1a7ce2d8d8d8861334ed7cd9765a5a818307263146fe",
      "d076c4d3b8fc40ea15a6ebaf7c0ece72b208a99d1986eccc5973e283eee9be13",
      "ab7f4d80c4b679e59cb6834010ac01c620fab8afacbba6b3a716cd35b2fab735",
      "06fcb41281b8ad586584ba95f0d6850b2d2f58a7c10481fca421efee314d65e0"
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
  }
};
const previewPatch={"hash": "4e7aa60503390478ae5b55784028d0c6086d20e512308752962120520f6f50d7", "bytes": 68857280, "ops": [[1, 0, 112], [0, 112, 38401872], [1, 112, 1136], [0, 38403088, 8761920], [1, 1248, 2704], [0, 47166640, 8557840], [1, 3952, 5776], [0, 55730048, 135440], [1, 9728, 1312], [0, 55866784, 91472], [1, 11040, 14832], [0, 55972928, 5311808], [1, 25872, 54160], [0, 61284736, 84752], [1, 80032, 6032], [0, 61375248, 185616], [1, 86064, 10016], [0, 61570816, 2375888], [1, 96080, 864], [0, 63947568, 7328], [1, 96944, 10288], [0, 63962064, 130336], [1, 107232, 28624], [0, 64121168, 50960], [1, 135856, 8064], [0, 64180080, 4088656], [1, 143920, 1680], [0, 68268736, 300416], [1, 145600, 64112], [0, 68632912, 18912], [1, 209712, 432], [0, 68651824, 5680], [1, 210144, 32], [0, 68657504, 64688], [1, 210176, 73520]], "diff": "9780e2401c3aebbd4e5b62fc581d82c8feac70dde34b93170c1a85db6e6d3928"};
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
