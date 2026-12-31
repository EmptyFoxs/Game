extends RefCounted

# Drum echoes decay in tenths of a second. A scout who stands still
# instead learns the location of the trapped voices without a deadline.
const ID:=166
const REGION:=16
const KEY:=664
const DRUM:=90
const HEARD:=111
const SITES:=["choir166_drum","choir166_vent"]
const SPOTS:=[Vector2(.1,-5.2),Vector2(-.55,8.3)]
const AFTER:=[
	"Руата отбивает дробь под алтарём. Дозор разбирает завал.",
	"Руата просит тишины. Ход под алтарь расчищают вручную."
]

static func valid(n:int)->bool:return n>=0 and n<=HEARD
static func stage(s)->int:return s.witness.progress.get(KEY,0)
static func live(s)->bool:
	return s.active and s.current()==ID and not s.tracing and not s.receipt and not s.oath and not s.scout and not s.ready() and not s.witness.history.has(KEY)

static func in_room(l)->bool:
	return l.active and l.region==REGION and l.kind=="city" and l.sites.has("landmark")

static func hint(s)->String:
	var n:=stage(s)
	if n==HEARD:return "Под алтарём двое! Покажи спасателям место у Плиты дроу."
	if n>DRUM:return "Стой неподвижно у воронки и слушай."
	if n>0:return "Слушай ответ у Плиты дроу. Эхо стихнет через %d с."%ceili(n*.1)
	return "Ударь в барабан на севере или замри у воронки на юге."

static func route(l)->String:
	if not in_room(l) or not live(l.g.saga) or not l.sites.has_all(SITES):return ""
	var n:=stage(l.g.saga)
	if not n:return SITES[0]
	return SITES[1] if n>DRUM and n<HEARD else "landmark"

static func install(l):
	if not in_room(l):return
	var s=l.g.saga
	var side:int=s.witness.history.get(KEY,[REGION,"city",-1])[2]
	var n:=stage(s)
	for i in SITES.size():
		var key:String=SITES[i]
		if side<0 and not live(s):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var node:=MeshInstance3D.new()
			node.name=key
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.position=Vector3(SPOTS[i].x,0.,SPOTS[i].y)
			l.root.add_child(node)
			var wave:=MeshInstance3D.new()
			wave.name="Echo"
			wave.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			wave.material_override=node.material_override
			wave.mesh=Art.new().wave_mesh()
			node.add_child(wave)
			l.sites[key]={"key":key,"node":node,"pos":SPOTS[i],"wave":wave,"elapsed":0.,"state":-2}
		var item:Dictionary=l.sites[key]
		if item.state!=side:
			item.state=side
			item.node.mesh=Art.new().build(i,side)
			item.title=["Ударить в барабан","Слуховая воронка"][i] if side<0 else ["Барабан дозора","Трещина в камне"][i]
		item.wave.visible=side<0 and (n>0 and n<=DRUM if not i else n>DRUM and n<HEARD)

static func tell(l,msg:String):
	l.g.note(msg,6.)
	l.g.trail.speech.say(l.g.trail,msg,"Эйлистри")

static func sound(l,id:String):
	if "sound" in l.g and l.g.sound!=null:l.g.sound.play(id)

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not in_room(l) or not l.near(key):return
	var s=l.g.saga
	if s.witness.history.has(KEY):
		l.g.note(AFTER[s.witness.history[KEY][2]],6.)
		return
	if not live(s):return
	if stage(s)==HEARD:
		tell(l,hint(s))
		return
	l.sites[key].elapsed=0.
	if i:l.sites[key].anchor=l._pos()
	s.witness.progress[KEY]=DRUM+1 if i else DRUM
	sound(l,"signal" if i else "heavy")
	install(l)
	tell(l,hint(s))
	l.g.save_game()

static func tick(l,dt:float):
	if not in_room(l) or not l.sites.has_all(SITES):return
	var s=l.g.saga
	var n:=stage(s)
	if n==0 or n==HEARD or not live(s):return
	var listening:=n>DRUM
	var item:Dictionary=l.sites[SITES[1 if listening else 0]]
	item.elapsed+=dt
	var ticks:=floori(item.elapsed*10.)
	item.elapsed-=ticks*.1
	var radius:=.65+1.6*((n-DRUM)/20. if listening else n/float(DRUM))
	item.wave.scale=Vector3(radius,1.,radius)
	var msg:=""
	if listening:
		var p:Vector2=l._pos()
		if not item.has("anchor"):item.anchor=p
		if not l.near(SITES[1]) or p.distance_to(item.anchor)>.35:
			n=0
			msg="Шаги заглушили шёпот. Попробуй ещё раз у воронки."
		else:
			n=mini(n+ticks*(2 if s.witness.history.get(665)==[16,"cellar",0] else 1),HEARD)
			if n==HEARD:
				sound(l,"chime")
				msg="С Руатой раненый под алтарём. Веди дозор к Плите дроу."
	else:
		var before:=n
		n=maxi(0,n-ticks)
		if n==0:msg="Эхо стихло. Бей снова или слушай у воронки на юге."
		elif before>30 and n<=30:l.g.note("Эхо слабеет! Скорее к Плите дроу.",3.)
	if n:s.witness.progress[KEY]=n
	else:s.witness.progress.erase(KEY)
	if not msg.is_empty():
		install(l)
		tell(l,msg)
		l.g.save_game()


static func listen(l)->bool:
	if not in_room(l) or not live(l.g.saga) or not l.near("landmark"):return false
	var s=l.g.saga
	var n:=stage(s)
	if not n or (n>DRUM and n<HEARD):
		tell(l,hint(s))
		return true
	var side:=1 if n==HEARD else 0
	s.witness.progress.erase(KEY)
	s.witness.history[KEY]=[REGION,"city",side]
	s.signal_event("landmark",REGION,"")
	install(l)
	tell(l,AFTER[side])
	l.g.save_game()
	if s.ready():s.open()
	return true

class Art extends "res://craft24/geometry.gd":
	func wave_mesh()->Mesh:
		for j in 24:
			var a:=TAU*j/24.
			var b:=TAU*(j+1)/24.
			rod(Vector3(cos(a),.11,sin(a)),Vector3(cos(b),.11,sin(b)),.024,Color("94e8ff"),LIGHT,4)
		return finish()

	func build(i:int,side:int)->Mesh:
		rng.seed=1660+i
		if not i:
			for d:float in S:
				rod(X*.43*d,X*.27*d+U*.52,.081,BEAM,WOOD)
			band(0.,0.,.415,.49,.68,OAK,WOOD,16)
			for y in [.44,1.04]:band(0.,0.,y,.52,.085,BRONZE,METAL,16)
			band(0.,0.,1.095,.48,.044,IVORY,CLOTH,16)
			for j in 12:
				var a:=TAU*j/12.
				rod(Vector3(cos(a)*.5,.44,sin(a)*.5),Vector3(cos(a+.44)*.5,1.04,sin(a+.44)*.5),.022,IVORY,CLOTH)
			for d:float in S:
				var tip:=Vector3(.17*d,1.22,-.18)
				rod(X*.36*d+U*1.14+Z*.41,tip,.033,BEAM,WOOD)
				rod(tip,tip+U*.08,.086,BRASS,METAL,8)
		else:
			for d:float in S:
				stone(X*.4*d+U*.13,Vector3(.38,.28,.61),STONE_GREY,STONE,7)
			rod(U*.04,U*.63,.106,BRONZE,METAL,12)
			rod(U*.63,U*1.12,.106,BRASS,METAL,12,.45)
			band(0.,0.,1.13,.47,.075,BRASS,METAL,14)
			band(0.,0.,1.215,.398,.023,DARK,STONE,14)
		if i==side:
			rod(X*.59+Z*.15,X*.59+U*1.87+Z*.15,.043,BEAM,WOOD)
			box(.85,1.65,.15,.51,.43,.037,Color("2cb997"),CLOTH)
			box(.85,1.65,.18,.24,.07,.022,IVORY,CLOTH)
			box(.85,1.65,.18,.07,.24,.022,IVORY,CLOTH)
		return finish()
