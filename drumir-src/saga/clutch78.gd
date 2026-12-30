extends RefCounted

const CHAPTER:=78
const KEY:=312
const SITE:="clutch78_nest"
const TITLE:=["Влажный мох у кладки","Раму прислали дозорные"]
const AFTER:=["Кладка под влажным мхом","Кладка на раме дозора"]
const NOTE:=[
	"Лаит уложил яйца во влажный мох. Теперь их можно вынести в низкую расщелину. Гномы отметили выход белой краской.",
	"Дозор закрепил яйца в деревянной раме. Их понесут вдоль стены. На раму повязали знак караула."
]

static func available(l)->bool:
	var s=l.g.saga
	return l.active and l.kind=="dungeon" and l.region==13 and not l.vault and not l.annex and l.level==l.hollows.floors(l.region)-1 and l.done("boss") and ((s.current()==CHAPTER and not s.tracing and not s.oath and s.targets("boss",13)) or s.witness.history.has(KEY))

static func install(l):
	if not l.active or l.kind!="dungeon" or l.region!=13 or l.vault or l.annex:return
	var s=l.g.saga
	var result:int=s.witness.history.get(KEY,[13,"dungeon",-1])[2]
	var side:int=s.witness.history.get(s.witness.Bagh77.KEY,[13,"dungeon",0])[2]
	if l.sites.has(SITE):
		var old:Dictionary=l.sites[SITE]
		if available(l) and old.result==result:return
		if l.target==SITE:l.stop()
		old.node.queue_free()
		l.sites.erase(SITE)
	if not available(l):return
	var start:Vector2=l.sites.get("boss",{"pos":l.data.start}).pos
	var at:Vector2=l.data.start
	for d:Vector2 in [Vector2(-3.,1.),Vector2(3.,1.),Vector2(2.4,-1.4),Vector2(-2.4,-1.4),Vector2(0.,2.5)]:
		var p:=start+d
		if not l.valid(p,.55) or l.nav.plan(l.data.start,p).is_empty():continue
		var room:=true
		for item in l.sites.values():
			if p.distance_squared_to(item.pos)<4.:room=false
		if not room:continue
		at=p
		break
	var mesh:=MeshInstance3D.new()
	mesh.name=SITE
	mesh.mesh=Art.new().nest(side,result>=0)
	mesh.material_override=l.hollows._material
	mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mesh.position=Vector3(at.x,0.,at.y)
	l.root.add_child(mesh)
	l.sites[SITE]={"key":SITE,"node":mesh,"pos":at,"title":TITLE[side] if result<0 else AFTER[result],"result":result}

static func work(l):
	if not l.near(SITE) or not available(l):return
	var s=l.g.saga
	var result:int=l.sites[SITE].result
	if result>=0:
		l.g.note(NOTE[result],5.)
		return
	var side:int=s.witness.history.get(s.witness.Bagh77.KEY,[13,"dungeon",0])[2]
	s.witness.history[KEY]=[13,"dungeon",side]
	s.signal_event("boss",13,"dungeon")
	install(l)
	l.g.trail.speech.say(l.g.trail,NOTE[side],"Лаит")
	l.g.note(NOTE[side],5.)
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func nest(side:int,packed:bool)->Mesh:
		rng.seed=780
		if side:
			for z:float in [-.43,.43]:box(0.,.13,z,1.5,.21,.14,BEAM,WOOD)
			for x:float in [-.63,.63]:box(x,.17,0.,.13,.18,1.01,OAK,WOOD)
			if packed:box(.54,.28,0.,.075,.055,1.03,Color("aa614e"),CLOTH)
		else:
			stone(Vector3(0.,.16,0.),Vector3(.85,.20,.66),Color("3c5750"),STONE,10)
			if packed:
				for i in 9:
					var x:=cos(i)*.60
					var z:=sin(i)*.47
					stone(Vector3(x,.29,z),Vector3(.16,.072,.15),Color("567664"),STONE,6)
		for i in 3:
			stone(Vector3((i-1)*.34,.29,-.095+.13*(i%2)),Vector3(.19,.29,.19),IVORY,STONE,12)
		return finish()
