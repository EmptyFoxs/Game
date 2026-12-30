extends RefCounted

const ID:=133
const REGION:=30
const RECORD:=532
const SITES:=["order133_pin","order133_off","order133_key"]
const TITLES:=["Ключ на спине голема","Положение «Отбой»","Возврат приказа"]
const OUT:=["Голем отпустил Василька. Тот дошёл до края портала вместе с проводником.","Череп вернул ключ через обратный паз. Последний Работник сам разжал руки."]
const CLUES:=["На спине ключ держит пружинный штифт. На левой стороне голема срез почти не виден.","У крайнего голема ключ уже повернут. У замка есть обратный паз, через него можно отозвать приказ."]

static func live(s)->bool:
	return s.active and s.current()==ID and not s.tracing and not s.oath and not s.scout and not s.receipt

static func room(l)->bool:
	return l.active and l.kind=="dungeon" and l.region==REGION and l.level==0 and not l.vault and not l.annex

static func direction(s)->int:
	return s.witness.history.get(s.witness.Hearth132.RECORD,[13,"temple",0])[2]

static func decorate(l):
	if not room(l):return
	var s=l.g.saga
	var result:int=s.witness.history.get(RECORD,[REGION,"dungeon",-1])[2]
	if result<0 and (not live(s) or s.ready()):return
	var points:Array[Vector2]=[]
	for key in SITES:
		if not l.sites.has(key):continue
		var last:Dictionary=l.sites[key]
		if last.result==result:return
		points.append(last.pos)
		last.node.queue_free()
		l.sites.erase(key)
	if points.size()!=3:points=s.witness.Ring118.positions(l)
	if points.size()!=3:return
	for j in SITES.size():
		var mesh:=MeshInstance3D.new()
		mesh.name=SITES[j]
		mesh.mesh=Art.new().lock(j,result)
		mesh.material_override=l.hollows._material
		mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mesh.position=Vector3(points[j].x,0.,points[j].y)
		l.root.add_child(mesh)
		l.sites[SITES[j]]={"key":SITES[j],"pos":points[j],"node":mesh,"title":TITLES[j],"result":result}

static func route(l)->String:
	if not room(l) or not live(l.g.saga) or not l.sites.has_all(SITES):return ""
	var s=l.g.saga
	return SITES[1+direction(s)] if s.witness.progress.has(RECORD) else SITES[0]

static func use(l,key:String):
	if not room(l) or not l.near(key):return
	var s=l.g.saga
	if s.witness.history.has(RECORD):
		l.g.note(OUT[s.witness.history[RECORD][2]],5.)
		return
	if not live(s) or s.ready():return
	if key==SITES[0]:
		s.witness.progress[RECORD]=1
		l.g.note(CLUES[direction(s)],5.)
		l.g.save_game()
	elif not s.witness.progress.has(RECORD):l.g.note("Осмотри штифт, прежде чем трогать привод.",5.)
	elif key!=SITES[1+direction(s)]:l.g.note("Ключ заедает. Проверь, с какой стороны снята нагрузка.",5.)
	else:
		var side:=direction(s)
		s.witness.history[RECORD]=[REGION,"dungeon",side]
		s.witness.progress.erase(RECORD)
		s.signal_event("dungeon",REGION,"0")
		l.g.trail.speech.say(l.g.trail,OUT[side],"Череп")
		decorate(l)
		if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func lock(part:int,cleared:int)->Mesh:
		rng.seed=1330+part
		ashlar(Vector3(0.,.15,0.),Vector3(.62,.24,.43),.045,STONE_GREY,STONE)
		box(0.,.58,0.,.57,.59,.39,STONE_GREY,STONE)
		for x:float in [-.39,.39]:rod(Vector3(x,.39,0.),Vector3(x*.80,1.,0.),.073,IRON,METAL,9)
		stone(Vector3(0.,1.,0.),Vector3(.19,.21,.21),STONE_GREY,STONE,12)
		if cleared<0 or part!=1+cleared:
			rod(Vector3(0.,.65,.22),Vector3(.28,.54,.31),.045,BRASS,METAL,9)
		else:box(.08,.71,.21,.25,.045,.023,Color("78aaa0"),CLOTH)
		return finish()
