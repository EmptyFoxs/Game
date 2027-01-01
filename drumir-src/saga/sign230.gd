extends RefCounted

const ID:=230
const REGION:=12
const KEY:=920
const TRACE:=921
const SITES:=["sign230_slab","sign230_case"]
const RUB:=[Vector2(-.49,-.36),Vector2.ZERO,Vector2(.49,.36)]
const SIGN:=[Vector2(-.49,-.49),Vector2(-.49,.12),Vector2(.48,.12),Vector2(.48,.57)]
const AFTER:=[
	"Плита откинута. Рудокоп вышел на стук и по памяти прочёл надпись Аву.",
	"Оттиск цел. Рудокоп выбрался через обводную штольню. Копия у Ава."
]
const SIGNS:=[
	"В пенале осталась стружка. Грифелем рудокоп размечает обход обвала.",
	"На крышке пенала сошлись штрихи. Че оставил здесь знак тайного хода."
]

static func valid(k:int,n:int)->bool:return k in [KEY,TRACE] and n>=0 and n<=3
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0
static func room(l)->bool:
	return l.active and l.region==REGION and l.kind=="dungeon" and not l.level and not l.vault and not l.annex and l.sites.has_all(["exit","secret","chest"])

static func hint(s)->String:
	if s.tracing:
		if not room(s.g.locals) or not s.g.locals.done("chest"):return "Открой сундук у пенала горняка на первом ярусе."
		return [
			"Рядом с сундуком открой пенал и возьми обломок грифеля.",
			"Отнеси грифель к плите или допиши Ч на пенале.",
			"Передай грифель, когда справа покажется ладонь.",
			"Обведи недостающие штрихи буквы Ч по золотой метке."
		][stage(s,TRACE)]
	return [
		"У бокового хода осмотри плиту. За ней кто-то скребётся.",
		"Слева зацепи крюк, справа приложи лист.",
		"Отойди на два шага. Натяни трос до 100% и вернись.",
		"Веди лист по метке по диагонали слева направо."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not l.active or l.region!=REGION or not live(s):return ""
	if l.kind=="city":return "dungeon"
	if not room(l):return "exit"
	if not s.tracing:return SITES[0]
	if not l.done("chest"):return "chest"
	return SITES[0] if stage(s,TRACE) in [1,2] else SITES[1]

static func positions(l)->Array[Vector2]:
	var points:Array[Vector2]=[]
	for anchor in ["secret","chest"]:
		for k in [anchor,"relic","down","exit","draft","chest2"]:
			if not l.sites.has(k):continue
			var point:Array[Vector2]=l.g.saga.witness.Lock148.around(l,[l.sites[k].pos],SITES,points)
			if not point.is_empty():
				points.append(point[0])
				break
	return points

static func install(l):
	if not room(l):return
	var s=l.g.saga
	var now:=live(s)
	var trace:bool=now and s.tracing
	var n:=stage(s,job(s)) if now else 0
	var points:Array[Vector2]=[]
	for i in 2:
		var key:String=SITES[i]
		var side:=result(s,KEY if not i else TRACE)
		# Keep the stone in place when the owner reaches out for the pencil.
		var working:bool=now and ((trace and (i or n in [1,2])) or (not trace and not i))
		if not working and side<0:
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			if points.is_empty():points=positions(l)
			if points.size()!=2:return
			var p:Vector2=points[i]
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			var tool:=MeshInstance3D.new()
			tool.cast_shadow=node.cast_shadow
			tool.material_override=node.material_override
			node.add_child(tool)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1,"tool":tool}
		var a:Dictionary=l.sites[key]
		var mark:=10*(side+1)+(n+1+int(trace)*4 if working else 0)
		if a.state==mark:continue
		a.state=mark
		a.age=0.
		a.stroke=0
		a.ready=false
		var action:=n if working else 0
		a.node.mesh=Art.new().build(i,action,side,trace)
		a.tool.visible=working and ((n==2 and not i) or (n==3 and i==int(trace)))
		a.tool.position=Vector3.ZERO
		if a.tool.visible:a.tool.mesh=Art.new().tool(action,trace)
		if not working:a.title=(["Проход","Оттиск"] if not i else ["Стружка","Росчерк"])[side]
		elif not trace:a.title=["Прочитать","Крюк или лист","Натянуть","Притереть"][n]
		elif not i:a.title="Постучать" if n==1 else "Жди руки"
		else:a.title=["Взять грифель","Дополнить Ч","Пенал","Обвести Ч"][n]

static func tick_local(l,dt:float):
	if not room(l) or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var n:=stage(s,job(s))
	var key:String=SITES[int(s.tracing and n==3)]
	if not l.sites.has(key):return
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	if n==1 and not s.tracing:
		a.title="Зацепить" if d.x<-.27 else "Приложить" if d.x>.27 else "Крюк или лист"
	elif n==2:
		if s.tracing:
			a.age=fmod(a.age+dt,3.4)
			a.tool.position.y=clampf(1.-absf(a.age-1.55),0.,.63)
			a.ready=a.tool.position.y>.43
			a.title="Вручить!" if a.ready else "Жди руки"
		elif not a.ready:
			a.age=clampf(a.age+dt*(1. if d.length()>2.1 else -2.),0.,1.5)
			a.tool.position.y=.67*a.age
			a.ready=a.age>=1.5
			a.title="Вывести" if a.ready else "Натянуть %d%%"%int(a.age*100./1.5)
	elif n==3 and not a.ready:
		var path:=SIGN if s.tracing else RUB
		if d.distance_to(path[a.stroke])<.29:a.stroke+=1
		a.ready=a.stroke==path.size()
		if a.ready:
			a.tool.visible=false
			a.title="Подписать" if s.tracing else "Снять оттиск"
		else:
			var p:Vector2=path[a.stroke]
			a.tool.position=Vector3(p.x,.09,p.y)
			a.title=("Буква" if s.tracing else "Лист")+" %d/%d"%[a.stroke,path.size()]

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
	if k==KEY:s.signal_event("dungeon",REGION,"0")
	else:s.signal_event("chest",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Авось")
	l.g.save_game()
	if s.ready():s.open()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not room(l) or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var n:=stage(s,job(s))
	var a:Dictionary=l.sites[key]
	var d:Vector2=l._pos()-a.pos
	if live(s) and s.tracing and l.done("chest"):
		if i and not n:advance(l,1);return
		if n==1:advance(l,2+i);return
		if i==n-2:
			if a.ready:finish_job(l,i)
			else:l.g.note(hint(s),6.)
			return
	if live(s) and not s.tracing and not i:
		if not n:advance(l,1);return
		if n==1 and absf(d.x)>.27:advance(l,2+int(d.x>0.));return
		if n>=2 and a.ready:finish_job(l,n-2);return
	var prior:=result(s,TRACE if i else KEY)
	if prior>=0:l.g.note(SIGNS[prior] if i else AFTER[prior],6.)
	elif live(s):l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func tool(n:int,trace:bool)->Mesh:
		if n==3:
			band(0.,0.,.03,.22,.045,BRASS,METAL)
			jewel(0.,.11,0.,.11,SNOW,LIGHT)
		elif trace:
			rod(X*.59-Z*.25+U*.26,X*.91+U*.84,.105,BEAM,CLOTH)
			box(.91,.91,0.,.22,.24,.14,IVORY,CLOTH)
			rod(X*.81+U*.9,X*.71+U*1.01,.04,IVORY,CLOTH)
			for j in 4:box(.824+j*.057,1.095,0.,.044,.18,.08,IVORY,CLOTH)
		else:
			ashlar(U*.56-Z*.33,Vector3(.43,.54,.11),.055,STONE_GREY,STONE)
			band(0.,-.33,1.08,.13,.2,BRASS,METAL)
		return finish()

	func build(i:int,n:int,side:int,trace:bool)->Mesh:
		if not i:
			for d:float in S:box(d*.54,.64,-.4,.17,1.28,.35,BEAM,WOOD)
			box(0.,1.33,-.4,1.34,.18,.42,OAK,WOOD)
			if side!=0 and (n!=2 or trace):
				ashlar(U*.56-Z*.33,Vector3(.43,.54,.11),.055,STONE_GREY,STONE)
			if n==1 and not trace:
				band(-.51,0.,.04,.2,.06,BRASS,METAL)
				band(.51,0.,.04,.2,.06,IVORY,CLOTH)
			if side==0:box(0.,1.56,-.4,.8,.23,.12,STONE_GREY,STONE)
		else:
			box(0.,.31,-.4,.98,.62,.51,BEAM,WOOD)
			box(0.,.64,-.4,1.08,.08,.61,OAK,WOOD)
			if side==0:
				for j in 3:box(.13*j-.16,.72,-.5+j*.04,.07,.035,.21,IVORY,WOOD)
			elif side<0:rod(-X*.31+U*.73-Z*.48,X*.31+U*.73-Z*.32,.04,SOOT,STONE)
		if (n==3 and i==int(trace)) or side==1:
			var y:=.71 if i else .9
			box(0.,y,-.22,.88,.06,.65,IVORY,CLOTH)
			for j in 3:
				var p:Vector2=SIGN[j]
				var q:Vector2=SIGN[j+1]
				rod(Vector3(p.x*.58,y+.04,p.y*.44-.22),Vector3(q.x*.58,y+.04,q.y*.44-.22),.025,SOOT,STONE)
		return finish()
