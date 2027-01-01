extends RefCounted

const ID:=245
const REGION:=35
const KEY:=980
const TRACE:=981
const SITES:=["letter245_mirror","letter245_durin","letter245_slab"]
const AFTER:=[
	"В зеркале Дурин разобрал весть Че. Дверь, мост, след, дом. Под знаком дома показалась лапа Гамми.",
	"Дурин подшил к плащу оттиск. Теперь стрелка на подкладке указывает на нижнюю галерею."
]
const SIGNS:=[
	"Под косицей пряталась буква «Д». Дурин вырезал у статуи целое слово «Дом».",
	"Две половины стрелы Че сошлись. Вымощенная рубиновой крошкой тропа уходит к галерее."
]
const RUNES:=["Дверь","Мост","След","Дом"]
static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=6) or (k==TRACE and n<=3))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and (s.tracing or (not s.oath and not s.scout))
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func hint(s)->String:
	if s.tracing:return [
		"У памятника найди начало азбуки Че.",
		"У резной плиты слева приподними косицу или справа возьмись за наконечник стрелы.",
		"Спроси у камня пропущенную букву. Подними косицу снизу вверх и удержи её.",
		"Часть стрелы осталась в пазу. Смести наконечник наискось из правого верхнего угла в левый нижний."
	][stage(s,TRACE)]
	return [
		"Дурин в таверне. Попроси его повернуться спиной.",
		"Выбери зеркало слева или сними отпечаток с плаща справа от Дурина.",
		"У зеркала справа поймай дверь. Нажми, когда она появится.",
		"Сдвинь зеркало к середине и поймай мост.",
		"Слева в отражении покажется след. Удержи его.",
		"Дай чернилам на оттиске высохнуть. Отойди от Дурина и поднеси лист к зеркалу.",
		"Покажи Дурину последнюю строку со знаком дома."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not l.active or l.region!=REGION or not live(s):return ""
	if s.tracing:
		if l.kind!="city":return "exit"
		return "landmark" if not stage(s,TRACE) else SITES[2]
	if l.kind=="city":return "inn"
	if l.kind!="inn":return "exit"
	return SITES[int(stage(s) in [0,1,6])]

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["city","inn"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var k:=KEY if l.kind=="inn" else TRACE
	var n:=stage(s,k)
	var side:=result(s,k)
	for i in ([0,1] if k==KEY else [2]):
		var key:String=SITES[i]
		if not ((side>=0 and (i!=0 or side==0)) or (live(s) and k==job(s))):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=s.witness.Ribbon190.place(l,3) if i==2 else [Vector2(2.18,.45),Vector2(-2.04,.45)][i]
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
			if i==1:l.sites[key].dwarf=l.g.castbook.spawn(node,"Дурин",Vector2(0.,-.79))
		var a:Dictionary=l.sites[key]
		var stamp:=n+10*(side+1)
		if a.state==stamp:continue
		a.state=stamp
		a.node.mesh=Art.new().model(i,side)
		a.title=["Зеркало","Дурин","Плита Че"][i] if side<0 else ["Знаки","Дурин","Дом" if not side else "Стрела"][i]
		a.age=0.
		a.started=false
		a.ready=false
		a.tool.visible=side<0 and (i==0 and n in [2,3,4,5] or i==2 and n>=2)
		if a.tool.visible:a.tool.mesh=Art.new().tool(i,n)
		if i==1:
			if a.tool.get_parent()!=a.dwarf.body:a.tool.reparent(a.dwarf.body,false)
			a.tool.mesh=Art.new().letter(side==1)
			a.tool.position=Vector3(0.,1.29,-.277)
			a.tool.visible=true
			a.dwarf.rotation.y=PI if n else 0.

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	if l.kind=="inn" and stage(s)>0 and l.sites.has(SITES[1]):
		# Keep the writing facing the mirror instead of turning to follow the player.
		l.sites[SITES[1]].dwarf.rotation.y=PI
	var key:=route(l)
	if key not in SITES or not l.sites.has(key):return
	var a:Dictionary=l.sites[key]
	var n:=stage(s,job(s))
	var d:Vector2=l._pos()-a.pos
	var x:=clampf(d.x,-.62,.62)
	var y:=clampf(d.y,-.62,.62)
	if n==1:
		a.title=(["Косица","К краю","Стрела"] if s.tracing else ["Зеркало","К краю","Оттиск"])[1+int(signf(x)) if absf(x)>.31 else 1]
	elif s.tracing:
		if d.length()>1.21:a.started=false
		var braid:=n==2
		var start:=Vector2(0.,.58) if braid else Vector2(.55,-.47)
		if d.distance_to(start)<.31:a.started=true
		a.age=a.age+dt if a.started and d.distance_to(-start)<.31 else 0.
		a.ready=a.age>(.74 if braid else .0)
		a.title=("Буква Д" if braid else "Соединить") if a.ready else ("Вверх" if braid else "Вниз-влево") if a.started else "Снизу" if braid else "Вверх-вправо"
		a.tool.position=Vector3(0. if braid else x,1.15-y*.63,-.36)
	elif n in [2,3,4]:
		a.age+=dt
		var gleam:=sin(a.age*2.)
		var gap:=x-.58*(3-n)
		a.ready=absf(gap)<.24 and absf(d.y)<.48 and gleam>.13
		a.title=RUNES[n-2] if a.ready else "К стеклу" if absf(d.y)>=.48 else "Левее" if gap>.23 else "Правее" if gap<-.23 else "Блик"
		a.tool.position=Vector3(-x,1.22+gleam*.16,-.41)
		a.tool.visible=a.ready
	elif n==5:
		a.age=minf(1.,a.age+dt) if not l.near(SITES[1],1.9) else 0.
		a.ready=a.age>=1. and d.length()<.48
		a.title="Развернуть" if a.ready else "К центру" if a.age>=1. else "Сохнет"
		a.tool.position=Vector3(0.,1.17,-.41)
		a.tool.rotation.y=PI*a.age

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
	if k==KEY:s.signal_event("room",REGION,l.kind)
	else:s.signal_event("landmark",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Дурин")
	l.g.save_game()
	if s.ready():s.open()

static func listen(l)->bool:
	if not l.active or l.region!=REGION or l.kind!="city" or not l.near("landmark") or l.danger() or l.g.hp<=0.:return false
	var s=l.g.saga
	if not live(s) or not s.tracing:return false
	if not stage(s,TRACE):advance(l,1)
	else:l.g.note(hint(s),6.)
	return true

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or l.kind!=("city" if i==2 else "inn") or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var k:=TRACE if i==2 else KEY
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or k!=job(s) or route(l)!=key:return
	var n:=stage(s,k)
	var x:float=l._pos().x-l.sites[key].pos.x
	if not n:advance(l,1)
	elif n==1 and absf(x)>.31 and l.near(key,1.):advance(l,2 if x<0. else 3 if i==2 else 5)
	elif n==6:finish_job(l,1)
	elif l.sites[key].ready:
		if i==2:finish_job(l,n-2)
		elif n==4:finish_job(l,0)
		else:advance(l,n+1)
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func letter(sewn:bool)->Mesh:
		box(0.,0.,0.,.41,.37,.038,IVORY,CLOTH)
		for j in 3:box(-.021*j,.092-.081*j,-.024,.29-.05*j,.021,.02,SOOT,CLOTH)
		jewel(.13,-.126,-.041,.048,ROSE)
		if sewn:
			for d:float in S:
				for j in 5:box(.19*d,.14-.067*j,-.026,.04,.029,.028,BRASS,CLOTH)
		return finish()

	func glyph(n:int):
		if n==1:
			for j in 5:box((j-2)*.09,.14-.023*(j-2)*(j-2),0.,.088,.067,.04,BRASS,METAL)
		elif n==2:
			jewel(0.,0.,0.,.104,ROSE)
			for j in 3:jewel(.1*(j-1),.15,0.,.041,ROSE)
		else:
			for d:float in S:
				box(.12*d,0.,0.,.041,.28,.04,BRASS,METAL)
				rod(Vector3(.12*d,.14,0.),Vector3(0.,.14+.1*int(n==3),0.),.035,BRASS,METAL)

	func tool(i:int,n:int)->Mesh:
		if i==0:
			if n==5:box(0.,0.,-.04,.51,.45,.03,IVORY,CLOTH)
			glyph(n-2)
		elif n==2:
			for j in 6:jewel(sin(j*PI*.5)*.046,.26-.094*j,0.,.086,BRONZE)
		else:
			for d:float in S:rod(Vector3(-.18,.14*d,0.),Vector3.ZERO,.044,BRASS,METAL)
		return finish()

	func model(i:int,side:int)->Mesh:
		if i==1:
			box(0.,.4,-.25,.83,.8,.31,OAK,WOOD)
			if side==1:
				box(0.,.83,-.25,.67,.055,.49,IVORY,CLOTH)
				band(.18,-.16,.86,.091,.031,ROSE,CLOTH)
			else:band(.3,-.24,.8,.087,.11,SOOT,METAL)
			return finish()
		var mirror:=i==0
		box(0.,1.,-.58,1.65,1.93,.22,BRONZE if mirror else STONE_GREY,METAL if mirror else STONE)
		box(0.,1.21,-.462,1.48,1.22,.04,WATER_BLUE if mirror else IRON,GLASS if mirror else STONE)
		for d:float in S:box(.71*d,.13,-.58,.32,.26,.7,BRASS,METAL)
		if not mirror and side!=0:
			rod(Vector3(-.6,.85,-.38),Vector3(-.26,.85,-.38),.04,BRASS,METAL)
			if side==1:
				for d:float in S:rod(Vector3(-.44,.85+d*.14,-.38),Vector3(-.24,.85,-.38),.04,BRASS,METAL)
				for j in 6:jewel(.12*j-.65,.08,.21+.12*j,.067,ROSE)
		if side==0:
			for j in range(0 if mirror else 3,4):
				frame.origin=Vector3((j-1.5)*.364 if mirror else 0.,1.21,-.398)
				glyph(j)
		return finish()
