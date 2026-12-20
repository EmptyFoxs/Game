'use strict';
const start=document.getElementById('start'),meter=document.getElementById('progress'),msg=document.getElementById('msg'),intro=document.getElementById('intro');
const touch=navigator.maxTouchPoints>0;
msg.textContent=touch?'Для игры поверни телефон горизонтально.':'Движение — WASD. Управление доступно в меню паузы.';
function fail(e){
  console.error(e);intro.hidden=false;meter.hidden=true;
  msg.textContent='Не удалось загрузить игру. Проверь подключение или установи APK на Android.';
  start.disabled=false;start.textContent='Повторить';start.onclick=()=>location.reload();
}
start.onclick=async()=>{
  if(typeof Engine==='undefined'){fail(Error('Web engine'));return}
  if(Engine.getMissingFeatures({threads:false}).length){
    msg.textContent='Для игры нужен WebGL 2. Открой страницу в другом браузере или скачай APK для Android.';
    start.hidden=true;return;
  }
  start.disabled=true;start.textContent='Загрузка…';meter.hidden=false;
  if(touch&&document.documentElement.requestFullscreen) {
    document.documentElement.requestFullscreen().then(()=>screen.orientation?.lock?.('landscape')).catch(()=>{});
  }
  try{
    let core=0,pack=0;
    const update=()=>{
      meter.value=Math.round(core*33+pack*67);
      msg.textContent=meter.value>=100?'Подготовка мира…':'Загрузка игры · '+meter.value+'%';
    };
    update();
    const engine=new Engine({canvas:document.getElementById('canvas'),canvasResizePolicy:2,
      fileSizes:{'index.wasm':32012415},executable:'index',args:['--main-pack','index.pck'],
      focusCanvas:true,ensureCrossOriginIsolationHeaders:false,
      onProgress:(n,total)=>{if(total)core=Math.min(1,n/total);update()},
      onExit:()=>{location.replace('../')}});
    await Promise.all([
      engine.init('index').then(()=>{core=1;update()}),
      downloadParts('packs',64178204,'5cbd603f3559940a5fd9f719e39b8ca881e555b6b3cc8aa404f695bbcc11649c',v=>{pack=v;update()}).then(b=>engine.preloadFile(b,'index.pck'))
    ]);
    await engine.start();
    intro.hidden=true;
    document.getElementById('canvas').focus();
  }catch(e){fail(e)}
};
