extends RefCounted

const ID:=236
const REGION:=34
const KEY:=944
const TRACE:=945
const SITES:=["saw236_vise","saw236_hatch","saw236_bin","saw236_tray"]
# Leave the crucible from 234 on the other side of the smithy.
const BENCHES:=[Vector2(2.73,.51),Vector2(0.,1.04)]
const AFTER:=[
	"Авось повесил ножовку над люком. Поперечный стержень распилен, к накопителю можно спускаться.",
	"Струна лучковой пилы прошла между прутьями. Ав сохранил щеколду для дозора. Путь к накопителю открыт."
]
const SIGNS:=[
	"На магните три целых зубца. Ав приберёг их для запасного полотна.",
	"Сквозь сито просыпалась голубая крошка. Пилка уже касалась кладки над накопителем."
]

static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=6) or (k==TRACE and n<=4))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func hint(s)->String:
	if s.tracing:return [
		"Во дворе кузницы разбери обломки из ящика.",
		"Возьми магнит слева или сито справа.",
		"Над лотком подбери магнитом три зубца. Подставляй магнит под бегунок.",
		"Покачай сито над лотком из стороны в сторону. Дай пыли осесть по центру.",
		"Сравни цвет крошки с образцом на крышке ящика."
	][stage(s,TRACE)]
	return [
		"У тисков в кузнице слева возьми пробойник, справа — струну.",
		"Разведи первый зубец. Подойди слева и ударь.",
		"Второй зубец выбей вправо.",
		"Третий зубец снова влево.",
		"Справа натягивай, слева ослабляй. В центре затяни при натяжении 50–75%.",
		"У люка поставь ножовку слева и дважды проведи вправо до упора.",
		"У люка заведи струну за штырь сверху. Протяни её вниз и верни к себе."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not l.active or l.region!=REGION or not live(s):return ""
	if s.tracing:return SITES[3 if stage(s,TRACE) in [2,3] else 2] if l.kind=="city" else "exit"
	if l.kind=="city":return "forge"
	return SITES[int(stage(s)>=5)] if l.kind=="forge" else "exit"

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["forge","city"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var k:=KEY if l.kind=="forge" else TRACE
	if k==TRACE and not l.sites.has("forge"):return
	var n:=stage(s,k)
	var side:=result(s,k)
	for i in ([0,1] if k==KEY else [2,3]):
		var key:String=SITES[i]
		var keep:bool=side>=0 and (i in [1,3] or (i==2 and side==1))
		if not keep and (side>=0 or not live(s) or k!=job(s)):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=BENCHES[i] if i<2 else s.witness.Hearth213.place(l,i+1)
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			var tool:=MeshInstance3D.new()
			tool.material_override=node.material_override
			tool.cast_shadow=node.cast_shadow
			node.add_child(tool)
			l.sites[key]={"node":node,"tool":tool,"key":key,"pos":p,"state":-1}
		var a:Dictionary=l.sites[key]
		var stamp:=n+10*(side+1)
		if a.state==stamp:continue
		a.state=stamp
		a.node.mesh=Art.new().model(i,n,side)
		a.title=["Тиски","Люк","Обломки","Лоток"][i]
		if keep:a.title="Образец" if i==2 else (["Ножовка","Лучковая"] if i==1 else ["Зубцы","Крошка"])[side]
		a.count=0
		a.age=0.
		a.ready=false
		a.tool.visible=not keep and ((i==0 and n in [1,2,3,4]) or (i==1 and n>=5) or (i==3 and n in [2,3]))
		if a.tool.visible:
			a.tool.mesh=Art.new().tool(i,n)
			a.tool.position=Vector3.ZERO
			a.tool.rotation=Vector3.ZERO

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var n:=stage(s,job(s))
	var i:=SITES.find(route(l))
	if i<0 or not l.sites.has(SITES[i]):return
	var a:Dictionary=l.sites[SITES[i]]
	var d:Vector2=l._pos()-a.pos
	var x:=clampf(d.x,-.6,.6)
	var edge:=int(signf(x)) if absf(x)>.32 else 0
	if i==0 and not n or i==2 and n==1:
		a.title=(["Пробойник","К краю","Струна"] if i==0 else ["Магнит","К краю","Сито"])[edge+1]
	elif i==0 and n<4:
		a.ready=edge==(1 if n==2 else -1)
		a.title="Удар %d/3"%n if a.ready else "Вправо" if n==2 else "Влево"
		a.tool.position=Vector3(x,1.17 if a.ready else 1.4,-.42)
	elif i==0:
		if d.length()<1.15:a.age=clampf(a.age+edge*dt*.34,0.,1.)
		a.ready=a.age>=.5 and a.age<=.75 and d.length()<.34
		a.title="Закрепить" if a.ready else "К центру" if a.age>=.5 and a.age<=.75 else ("Ослабь " if a.age>.75 else "Тяни ")+str(int(a.age*100.))+"%"
		a.tool.position=Vector3(a.age*1.2-.6,1.12,-.4)
	elif i==1:
		var bow:=n==6
		var value:=clampf(d.y,-.6,.6) if bow else x
		var dir:=1 if a.count%2 else -1
		var strokes:=3 if bow else 4
		if a.count<strokes and value*dir>.35 and d.length()<1.12:a.count+=1
		a.ready=a.count==strokes
		a.title="Открыть люк" if a.ready else (["Вверх","Вниз"] if bow else ["Влево","Вправо"])[a.count%2]
		a.tool.position=Vector3(0.,.58,value-.27) if bow else Vector3(x,.58,-.3)
		a.tool.rotation.y=PI*.5 if bow else 0.
	elif i==3 and n==2:
		a.age=fmod(a.age+dt,5.)
		var iron:=.59*cos(TAU*a.age/5.)
		a.tool.position=Vector3(iron,1.17,-.41)
		a.ready=d.length()<1. and edge!=0 and x*iron>.13 and absf(x-iron)<.27
		a.title="Снять %d/3"%(a.count+1) if a.ready else "Магнит вправо" if iron>0 else "Магнит влево"
	elif i==3:
		if a.count<4 and edge==(1 if a.count%2 else -1) and d.length()<1.:a.count+=1
		a.tool.position=Vector3(x*.68,1.09,-.46)
		a.tool.rotation.z=-x*.64
		if a.count==4:a.age=a.age+dt if d.length()<.32 else 0.
		a.ready=a.age>=1.
		a.title="Собрать пыль" if a.ready else "В центр" if a.count==4 else "Вправо" if a.count%2 else "Влево"

static func advance(l,n:int):
	var s=l.g.saga
	s.witness.progress[job(s)]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=job(s)
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	if k==KEY:s.signal_event("room",REGION,"forge")
	else:s.signal_event("landmark",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Авось")
	l.g.save_game()
	if s.ready():s.open()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or l.kind!=("forge" if i<2 else "city") or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var k:=KEY if i<2 else TRACE
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s) or route(l)!=key:return
	var a:Dictionary=l.sites[key]
	var n:=stage(s,k)
	var x:float=l._pos().x-a.pos.x
	if i==0 and not n:
		if absf(x)>.32 and l.near(key,1.):advance(l,1 if x<0. else 4)
		else:l.g.note(hint(s),6.)
	elif i==0 and a.ready:advance(l,n+1 if n<3 else 5 if n==3 else 6)
	elif i==1 and a.ready:finish_job(l,n-5)
	elif i==2 and not n:advance(l,1)
	elif i==2 and n==1 and absf(x)>.32:advance(l,2 if x<0. else 3)
	elif i==2 and n==4:finish_job(l,1)
	elif i==3 and a.ready:
		if n==3:advance(l,4)
		else:
			a.count+=1
			a.ready=false
			a.age=fmod(a.age+2.5,5.)
			if a.count==3:finish_job(l,0)
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func saw(bow:bool):
		if bow:
			stem([Vector3(-.64,0.,0.),Vector3(-.48,.43,0.),Vector3(.48,.43,0.),Vector3(.64,0.,0.)],[.052,.063,.063,.052],BRASS,METAL,5)
			rod(-X*.64,X*.64,.025,SNOW,METAL)
		else:
			box(0.,.12,0.,1.16,.15,.07,IVORY,METAL)
			for j in 7:rod(Vector3(j*.151-.53,.06,0.),Vector3(j*.151-.45,-.04,0.),.059,SNOW,METAL,4,.01)
			rod(X*.5,X*.81+U*.32,.095,OAK,WOOD)

	func tool(i:int,n:int)->Mesh:
		if i==0:
			if n==4:rod(-U*.18,U*.23,.041,BRASS,METAL)
			else:
				box(0.,0.,0.,.36,.22,.22,IRON,METAL)
				rod(Z*.02,Z*.43+U*.24,.05,OAK,WOOD)
		elif i==1:saw(n==6)
		elif n==2:
			for j in 3:rod(X*(j-1)*.11,U*.21+X*(j-1)*.11,.062,IVORY,METAL,4,.017)
		else:
			ring(0.,0.,0.,.38,.13,.41,BRASS,METAL)
			for j in 5:box(0.,.04,.11*(j-2),.6,.023,.025,IRON,METAL)
		return finish()

	func model(i:int,n:int,side:int)->Mesh:
		if i==1:
			box(0.,.09,-.32,1.45,.18,1.31,IRON,METAL)
			for j in 6:box(j*.21-.53,.23,-.32,.09,.12,1.18,BRASS,METAL)
			if side>=0:
				box(0.,.45,-.96,1.54,.91,.1,BEAM,WOOD)
				frame.origin=Vector3(0.,.51,-.82)
				saw(side==1)
			else:rod(-X*.61+U*.44-Z*.3,X*.61+U*.44-Z*.3,.08,IVORY,METAL)
			return finish()
		for d:float in S:
			for e:float in S:box(.61*d,.41,-.48+.28*e,.11,.82,.11,BEAM,WOOD)
		box(0.,.81,-.48,1.53,.11,.88,OAK,WOOD)
		if i==0:
			box(0.,.96,-.44,1.22,.16,.3,IRON,METAL)
			if n==4:box(.15,1.066,-.4,.3,.045,.31,WATER_BLUE,LIGHT)
			elif n>0:
				for j in mini(3,n-1):jewel((1 if j==1 else -1)*.48,1.08,-.3-j*.14,.073,BRASS)
		elif i==2:
			for d:float in S:
				box(.66*d,1.,-.48,.1,.33,.81,BEAM,WOOD)
				band(.55*d,-.41,.88,.14,.04,BRASS if d<0 else WATER_BLUE,LIGHT)
			for j in 6:box(j*.141-.39,.94,-.52,.072,.14,.073,IRON,METAL)
		elif side==1:
			band(0.,-.48,.88,.38,.1,IRON,METAL)
			stone(Vector3(0.,1.,-.48),Vector3(.31,.16,.29),WATER_BLUE,LIGHT,8)
		else:
			for d:float in S:box(.67*d,1.03,-.48,.09,.35,.51,BRONZE,METAL)
			rod(Vector3(-.67,1.18,-.55),Vector3(.67,1.18,-.55),.057,IRON,METAL)
			if side==0:
				for j in 3:rod(X*(j-1)*.21+U*.9-Z*.43,X*(j-1)*.21+U*1.08-Z*.43,.085,SNOW,METAL,5,.02)
		return finish()
