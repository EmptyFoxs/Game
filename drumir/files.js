'use strict';
// Load directly into the final buffer. Never combine files from different builds.
async function downloadParts(folder,bytes,digest,progress) {
  const size=4500000, count=Math.ceil(bytes/size);
  let next=0, received=0;
  const data=new Uint8Array(bytes);
  const worker=async()=>{
    while(next<count){
      const n=next++, offset=n*size, url=folder+'/0.6-'+String(n).padStart(2,'0');
      let last;
      for(let attempt=0;attempt<3;attempt++){
        try {
          const resp=await fetch(url,{cache:attempt?'reload':'default',signal:AbortSignal.timeout(90000)});
          if(!resp.ok) throw Error(url+' HTTP '+resp.status);
          const part=new Uint8Array(await resp.arrayBuffer());
          if(part.length!==Math.min(size,bytes-offset)) throw Error('Размер '+url);
          data.set(part,offset); received+=part.length; progress(received/bytes);
          last=null;break;
        }catch(e){last=e}
      }
      if(last)throw last;
    }
  };
  await Promise.all([worker(),worker(),worker()]);
  if(crypto.subtle){
    const hash=await crypto.subtle.digest('SHA-256',data);
    const hex=Array.from(new Uint8Array(hash),c=>c.toString(16).padStart(2,'0')).join('');
    if(hex!==digest)throw Error('Повторная загрузка нужна для обновления файлов');
  }
  return data;
}
