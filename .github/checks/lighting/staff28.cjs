'use strict';
const fs=require('node:fs'),assert=require('node:assert/strict'), {execFileSync}=require('node:child_process')
const path=require('node:path')
const [base,out]=process.argv.slice(2)
assert(base && out,'node staff28.cjs captureFolder outputFolder')
const sets=['wrist-dev7','heroes28-after'].map(n=>path.join(base,n))
const entries = [
 ['profile','Сбоку','Проследи линию от локтя через край синей манжеты к костяшкам.'],
 ['grip','У ворот','Тот же ракурс, что в разделе «Хват». Переключай кадры, чтобы увидеть, как изменилась посадка перчатки.'],
 ['above','Сверху','Сверху видно, с какой стороны запястье входит в перчатку.'],
 ['release','Заклинание','Момент, когда маг выпускает заклинание. Следи за запястьем и локтем.'],
 ['gate','В полный рост','Положение посоха относительно правой ноги и плеча.']
]
const meta=sets.map(s=>fs.readFileSync(s+'/metrics.txt','utf8').split(/\r?\n/))
const views=entries.map(([code,title,caption])=>{
 const id='mage-'+code
 const lens=meta.map(m=>m.find(x=>x.includes('28 '+id+' ')))
 assert(lens[0] && lens[0]===lens[1],id+' camera or light mismatch')
 const pair=sets.map(set=>{
  const a=execFileSync('convert',[set+'/'+id+'.png','-quality','95','webp:-'],{maxBuffer:3500000});
  assert.equal(a.toString('ascii',8,12),'WEBP')
  return 'data:image/webp;base64,'+a.toString('base64')
 })
 assert.notEqual(pair[0],pair[1])
 return {title,caption,pair}
})
const html=fs.readFileSync(path.join(__dirname,'staff28.html'),'utf8').replace('/*CAPTURES*/',JSON.stringify(views))
const file=path.join(out,'Drumir-0.28-dev7-Grip.html')
fs.writeFileSync(file,html)
console.log(views.length+' matched lenses, '+Buffer.byteLength(html)+' bytes')
if(!process.env.CHROME_BIN)throw Error('Set CHROME_BIN for the offline touch check')
const {chromium}=require('playwright-core'),{pathToFileURL}=require('node:url')
;(async()=>{
 const b=await chromium.launch({executablePath:process.env.CHROME_BIN,args:['--no-sandbox']})
 try{
 for(const [width,height] of [[393,852],[844,390],[360,780],[1280,800]]){
 const c=await b.newContext({viewport:{width,height},hasTouch:true,offline:true})
 const p=await c.newPage()
 const errors=[]
 p.on('pageerror',e=>errors.push(e.message));p.on('request',r=>{if(!r.url().startsWith('file:')&&!r.url().startsWith('data:'))errors.push('network')})
 await p.goto(pathToFileURL(file).href)
 const buttons=await p.locator('nav button').all()
 assert.equal(buttons.length,5)
 for(let k=0;k<5;k++){
  await buttons[k].tap()
  const info=await p.evaluate(async()=>{
   await Promise.all([...document.images].map(im=>im.decode()))
   const box=document.querySelector('img').getBoundingClientRect()
   return [document.documentElement.scrollWidth,document.documentElement.scrollHeight,box.width/box.height,Array.from(document.images,i=>i.naturalWidth),[...document.querySelectorAll('button')].filter(b=>b.scrollWidth>b.clientWidth+2).map(b=>b.textContent)]
  })
  assert(info[0]<=width && Math.abs(info[2]-16/9)<.02,JSON.stringify(info))
  assert.deepEqual(info[3],[1152,1152]);assert.deepEqual(info[4],[])
  if(!k)await p.screenshot({path:path.join(out,'wrist-'+width+'.png'),fullPage:true})
  for (const n of [100,0,50]){
   await p.locator('[data-p="'+n+'"]').tap()
   assert.equal(+await p.locator('input').inputValue(),n)
   assert.equal(await p.locator('.line').isVisible(),n===50)
  }
  const pos=await p.locator('input').boundingBox()
  await p.touchscreen.tap(pos.x+pos.width*.28,pos.y+pos.height*.6)
  const v=+await p.locator('input').inputValue();assert(Math.abs(28-v)<2)
  await p.locator('input').focus();await p.keyboard.press('ArrowRight')
  assert.equal(+await p.locator('input').inputValue(),v+1)
 }
 console.log(width,height,'5 views, touch, keyboard, 3 presets',errors);assert.deepEqual(errors,[]);await c.close()
 }
 }finally{await b.close()}
})().catch(e=>{console.error(e);process.exit(1)})
