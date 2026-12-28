// Each of Godot's two concurrent requests (engine + pack) has one ordered
// queue. Keep backpressure through gzip, without concatenating binary blobs.
const bridgeFetch34 = (() => {
 const assets = __DRUMIR_ASSETS__;
 const stop = new AbortController();
 let failure;
 function report(reason) {
  if (!failure) {
   failure = reason;
   stop.abort();
   fail(reason);
   document.getElementById('msg').textContent = typeof DecompressionStream === 'undefined'
    ? 'Для распаковки игры обнови браузер.'
    : 'Не удалось загрузить игру. Проверь подключение и нажми «Повторить».';
  }
 }
 return async file => {
  const asset = assets[file];
  if (!asset) return fetch(file);
  let index = 0, reader, received = 0;
  try {
   const source = new ReadableStream({
    async pull(controller) {
     while (true) {
      if (!reader) {
       if (index === asset.parts.length) { controller.close(); return; }
       const name = asset.parts[index++];
       const response = await fetch(name, {signal:stop.signal});
       if (!response.ok || !response.body) throw Error(name+' HTTP '+response.status);
       reader = response.body.getReader();
      }
      const part = await reader.read();
      if (!part.done) { controller.enqueue(part.value); return; }
      reader.releaseLock();
      reader = null;
     }
    },
    cancel(reason) { return reader?.cancel(reason); }
   });
   const decoded = source.pipeThrough(new DecompressionStream('gzip')).getReader();
   const body = new ReadableStream({
    async pull(controller) {
     try {
      const chunk = await decoded.read();
      if (chunk.done) {
       if (received !== asset.size) throw Error('Incomplete '+file);
       controller.close();
      } else {
       received += chunk.value.byteLength;
       if (received > asset.size) throw Error('Oversize '+file);
       controller.enqueue(chunk.value);
      }
     } catch (e) { report(e); controller.error(e); }
    },
    cancel(reason) { return decoded.cancel(reason); }
   });
   return new Response(body, {headers:{
    'Content-Type':asset.type, 'Content-Length':String(asset.size)
   }});
  } catch(e) { report(e); throw e; }
 };
})();
