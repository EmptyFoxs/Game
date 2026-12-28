// One outstanding chunk per stream keeps the browser responsive. Supply a
// synchronous decoder only for browsers that block file:// blob workers.
function decodeChunk(encoded){
 if(Uint8Array.fromBase64)return Uint8Array.fromBase64(encoded);
 const raw=atob(encoded),buf=new Uint8Array(raw.length);
 for(let i=0;i<raw.length;i++)buf[i]=raw.charCodeAt(i);
 return buf;
}
function decodeStream(elements){
 let worker,source,next=0;
 function done(){
  if(worker)worker.terminate();
  if(source)URL.revokeObjectURL(source);
  worker=source=null;
 }
 try{
  const script=decodeChunk.toString()+
   ';onmessage=e=>{const data=decodeChunk(e.data);postMessage(data,[data.buffer]);}';
  source=URL.createObjectURL(new Blob([script],{type:'text/javascript'}));
  worker=new Worker(source);
 }catch(_){done()}
 return new ReadableStream({
  async pull(controller){
   if(next===elements.length){done();controller.close();return}
   const element=elements[next],data=element.textContent;
   element.remove();elements[next++]=null;
   let bytes;
   if(worker){
    try{
     bytes=await new Promise((ok,fail)=>{
      worker.onmessage=e=>ok(e.data);
      worker.onerror=e=>{e.preventDefault();fail(e)};
      worker.postMessage(data);
     });
    }catch(_){done()}
   }
   if(!bytes){
    if(next%8===0)await new Promise(resolve=>setTimeout(resolve,0));
    bytes=decodeChunk(data);
   }
   controller.enqueue(bytes);
  },
  cancel:done
 }).pipeThrough(new DecompressionStream('gzip'));
}
