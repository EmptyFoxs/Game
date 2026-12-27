'use strict';
const fs=require('node:fs'), path=require('node:path'), assert=require('node:assert/strict');
const {execFileSync}=require('node:child_process');
const [before,after,out]=process.argv.slice(2);
assert(out,'node heroes28.cjs before after result.html');
function records(folder){
 const lines=fs.readFileSync(path.join(folder,'metrics.txt'),'utf8').split(/\r?\n/);
 assert(lines.includes('HEROES28 18 errors 0'));
 const pairs=lines.filter(s=>s.startsWith('PAIR28 ')).map(s=>s.match(/^PAIR28 ([a-z-]+) (.+)$/).slice(1));
 assert.equal(pairs.length,18);
 return Object.fromEntries(pairs);
}
const metadata=records(before);
assert.deepEqual(records(after),metadata,'Lens, pose, exposure or quality changed');
function image(root,id){
 const file=path.join(root,id+'.png'), src=fs.readFileSync(file);
 assert.equal(src.readUInt32BE(16),1152);
 assert.equal(src.readUInt32BE(20),648);
 const pic=execFileSync('convert',[file,'-quality','94','webp:-'],{maxBuffer:4000000});
 assert.equal(pic.toString('ascii',8,12),'WEBP');
 return 'data:image/webp;base64,'+pic.toString('base64');
}
const classes={mage:'Чернокнижник',duelist:'Дуэлянт',guard:'Страж'};
const places={grip:'Хват',gate:'У ворот',strike:'В бою',helm:'За штурвалом',elf:'Эльф',dwarf:'Гном'};
const frames={};
for(const job in classes)for(const view in places){
 const id=job+'-'+view;
 assert.deepEqual(JSON.parse(metadata[id]).slice(-2),[3,2]);
 frames[id]=[image(before,id),image(after,id)];
 assert(frames[id][0]!==frames[id][1],id+' did not change');
}
const file=fs.readFileSync(path.join(__dirname,'heroes28.html'),'utf8')
 .replace('/*JOBS*/',JSON.stringify(classes)).replace('/*VIEWS*/',JSON.stringify(places)).replace('/*SHOTS*/',JSON.stringify(frames));
fs.writeFileSync(out,file);
console.log('HEROES28 • 18 paired views • 1152×648 •',Buffer.byteLength(file),'bytes');
