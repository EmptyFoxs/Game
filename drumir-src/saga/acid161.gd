extends RefCounted

# A piece of Makaria's dress can be recovered in wet clay. Alternatively
# stretch a plumb line over the tears and trace the spray back to its source.
# Keep the direction, not a world position, across floor regeneration.
const ID:=161
const REGION:=10
const KEY:=645
const SITES:=["acid161_frame","acid161_basin","acid161_press","acid161_plumb"]
const AFTER:=[
	"На слепке целый зубец зажима. Платье Макарии спасено.",
	"У нити нашли полую иглу. Брызги шли из засады."
]
const CLOTH:=1
const CLAY:=2
const BOTH:=3
const LINE:=4
const BASIN:=5
const PRESS:=6

static func valid(n:int)->bool:return n>=0 and n<=PRESS
static func stage(s)->int:return s.witness.progress.get(KEY,0)

static func live(s)->bool:
	return s.active and s.current()==ID and s.tracing and not s.receipt and not s.ready() and not s.witness.history.has(KEY)

static func in_room(l)->bool:
	return l.active and l.kind=="dungeon" and l.region==REGION and l.level==0 and not l.vault and not l.annex

static func source(s)->int:
	return BASIN if s.witness.history.get(628)==[REGION,"dungeon",0] else PRESS

static func hint(s)->String:
	match stage(s):
		CLOTH:return "Лоскут снят. Нужна влажная глина из лотка."
		CLAY:return "Глина в руках. Сними с рамы прожжённый лоскут."
		BOTH:return "Положи ткань на глину и опусти пресс."
		LINE:return "Подвесь отвес у рамы над двумя прожогами."
		BASIN:return "Нить указывает на лоток. Поищи за ним след стрелка."
		PRESS:return "Нить указывает на пресс. Поищи за ним след стрелка."
	return "Сними лоскут с рамы для слепка или возьми отвес для поиска стрелка."

static func route(l)->String:
	if not in_room(l) or not l.sites.has_all(SITES) or not live(l.g.saga):return ""
	return SITES[[0,1,0,2,0,1,2][stage(l.g.saga)]]

static func title(i:int,n:int,side:int)->String:
	if side==0:return ["Целое платье","Лоток без глины","Слепок зажима","Отвес"][i]
	if side==1:return ["Прожоги","Лоток","Пресс","Игла стрелка"][i]
	if i==3:return "Вернуть отвес" if n>=LINE else "Взять отвес"
	if i==0:
		if n==LINE:return "Сверить прожоги"
		if n>LINE:return "Проверить нить"
		return "Рама без лоскута" if n&CLOTH else "Снять лоскут"
	if n>LINE:return "Осмотреть лоток" if i==1 else "Осмотреть пресс"
	if i==1:return "Лоток без глины" if n&CLAY else "Взять глину"
	return "Снять слепок" if n==BOTH else "Гончарный пресс"

static func positions(l)->Array[Vector2]:
	var a:Vector2=l.sites.chest.pos
	var b:Vector2=l.sites.chest2.pos
	var c:Vector2=l.sites.secret.pos
	for anchors in [[a,b,c,a],[b,a,c,b],[a,b,a,b],[a,b,c,l.data.start],[c,a,b,l.sites.exit.pos]]:
		var pts:Array[Vector2]=l.g.saga.witness.Lock148.around(l,anchors,l.g.saga.witness.Pin.SITES)
		if pts.size()==4:return pts
	return []

static func install(l):
	if not in_room(l):return
	var s=l.g.saga
	var side:int=s.witness.history.get(KEY,[REGION,"dungeon",-1])[2]
	if side<0 and not live(s):
		for key in SITES:
			if not l.sites.has(key):continue
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		return
	if not l.sites.has_all(SITES):
		var pts:=positions(l)
		if pts.size()!=4:return
		for i in 4:
			var k:String=SITES[i]
			var node:=MeshInstance3D.new()
			node.name=k
			node.position=Vector3(pts[i].x,0.,pts[i].y)
			node.material_override=l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[k]={"key":k,"pos":pts[i],"node":node,"state":-1}
	var n:=stage(s)
	var stamp:=n+8*(side+1)
	for i in 4:
		var item:Dictionary=l.sites[SITES[i]]
		if item.state==stamp:continue
		item.title=title(i,n,side)
		item.node.mesh=Art.new().build(i,n,side)
		if i==0:
			var dir:Vector2=l.sites[SITES[1 if n==BASIN else 2]].pos-item.pos
			item.node.rotation.y=-dir.angle() if n>LINE else 0.
		item.state=stamp

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not in_room(l) or not l.near(key) or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if s.witness.history.has(KEY):
		l.g.note(AFTER[s.witness.history[KEY][2]],5.)
		return
	if not live(s):return
	var n:=stage(s)
	var side:=-1
	var missed:=false
	if i==3:
		n=0 if n>=LINE else LINE
	elif n>=LINE:
		if i==0:n=source(s)
		elif n>LINE:
			if i==n-LINE:side=1
			else:
				missed=true
				n=LINE
	elif i==0:n|=CLOTH
	elif i==1:n|=CLAY
	elif n==BOTH:side=0
	if side>=0:
		s.witness.progress.erase(KEY)
		s.witness.history[KEY]=[REGION,"dungeon",side]
		s.signal_event("chest",REGION,"")
	elif n:s.witness.progress[KEY]=n
	else:s.witness.progress.erase(KEY)
	install(l)
	var msg:String=AFTER[side] if side>=0 else hint(s)
	if missed:msg="Только сажа. Нить соскочила, сверь прожоги заново."
	l.g.note(msg,6.)
	l.g.trail.speech.say(l.g.trail,msg,"Макария")
	l.g.save_game()
	if side>=0 and s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=1610+i
		var drop:=Color("b6dc57")
		if i==0:
			for x in S:
				ashlar(Vector3(.5*x,.78,0),Vector3(.045,.78,.06),.02,BEAM,WOOD)
				ashlar(Vector3(.5*x,.08,0),Vector3(.1,.08,.36),.02,IRON,METAL)
			rod(Vector3(-.62,1.48,0),Vector3(.62,1.48,0),.055,BRASS,METAL,6)
			if n not in [CLOTH,BOTH]:
				ashlar(U*1.04,Vector3(.42,.43,.044),.03,ROSE if side!=0 else PINE,CLOTH)
				if side!=0:
					for x in S:
						rod(Vector3(x*.23,1.+x*.13,-.07),Vector3(x*.23,1.+x*.13,.07),.075,drop,GLASS,8)
			if n>LINE:
				rod(Vector3(-.42,.78,.1),Vector3(.72,1.41,.1),.03,IVORY,CLOTH,5)
				rod(Vector3(.72,1.41,.1),Vector3(.72,.67,.1),.019,IVORY,CLOTH,4)
				rod(Vector3(.72,.68,.1),Vector3(.72,.44,.1),.1,BRASS,METAL,6,.01)
		elif i==1:
			rod(U*.04,U*.49,.39,STONE_GREY,STONE,9,.32)
			rod(U*.49,U*.81,.33,BRONZE,TILE,10,.54)
			rod(U*.81,U*.84,.49,WATER_BLUE,WATER,10)
			if side!=0 and n not in [CLAY,BOTH]:
				for x in S:stone(Vector3(x*.17,.81,0),Vector3(.21,.22,.23),OAK,TILE,7)
		elif i==2:
			ashlar(U*.36,Vector3(.54,.34,.37),.06,STONE_GREY,STONE)
			for x in S:ashlar(Vector3(.47*x,.98,0),Vector3(.058,.43,.08),.025,OAK,WOOD)
			ashlar(U*1.4,Vector3(.59,.08,.15),.03,BEAM,WOOD)
			rod(U*.94,U*1.7,.06,IRON,METAL,7)
			rod(U*1.64-X*.37,U*1.64+X*.37,.042,BRASS,METAL,5)
			ashlar(U*1.02,Vector3(.34,.07,.27),.024,BRONZE,METAL)
			if side==0:
				ashlar(U*.74,Vector3(.31,.05,.24),.03,OAK,TILE)
				for x in S:rod(U*.8+Z*.09*x,U*.8+Z*.09*x+X*.23,.025,IVORY,TILE,5)
		else:
			ashlar(U*.16,Vector3(.35,.16,.29),.04,STONE_GREY,STONE)
			rod(Vector3(-.22,.3,0),Vector3(-.22,1.6,0),.059,BEAM,WOOD,6)
			rod(Vector3(-.22,1.54,0),Vector3(.31,1.54,0),.05,OAK,WOOD,6)
			if side==1:
				rod(Vector3(-.3,.34,0),Vector3(.38,.87,0),.048,IRON,METAL,6,.01)
				rod(Vector3(.3,.79,0),Vector3(.38,.87,0),.046,drop,GLASS,6,.015)
			elif n<LINE:
				rod(Vector3(.18,1.54,0),Vector3(.18,.77,0),.02,IVORY,CLOTH,5)
				rod(Vector3(.18,.77,0),Vector3(.18,.46,0),.16,BRASS,METAL,8,.02)
		return finish()
