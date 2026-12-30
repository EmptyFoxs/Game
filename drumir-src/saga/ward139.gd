extends RefCounted

const ID:=139
const KEY:=556
const REGION:=18
const POSTS:=["ground139","return139"]
const AFTER:=[
	"Вместо воронок на насыпи остался синий круг. Под ним Дурин вывел носильщиков к стене.",
	"Осколки раскололи щиты на валу. Дурин отдал медный обод дозорному у ворот."
]
var mode:=-1
var center:=Vector2.ZERO
var charges:=0
var intercepted:=0
var stand:MeshInstance3D

func live(b)->bool:
	return b.region==REGION and b.defending and b.g.saga.active and b.g.saga.current()==ID and not b.g.saga.tracing and not b.g.saga.scout and not b.g.saga.oath and not b.g.saga.receipt

func incoming(b)->bool:
	for shot in b.shots:
		if shot.enemy:return true
	return false

func plant(b,side:int):
	if not live(b) or mode>=0 or b.phase>1:return
	if side==1 and not incoming(b):
		b.g.note("Дождись красной метки. Обод вернёт первый камень.",2.6)
		return
	mode=side
	var rescued:bool=b.g.saga.answers[138]==0
	charges=(3 if rescued else 2) if side==0 else 1
	center=b.hero_pos()
	if side==0:
		stand=MeshInstance3D.new()
		stand.mesh=Art.new().circle()
		stand.material_override=b.fort.material
		stand.position=b.g.floor_pos(center,.04)
		stand.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		b.g.locals.root.add_child(stand)
		b.g.ring(center,4.,Color("63e8f6"),.78)
		b.g.note("Держись в синем круге. Зарядов купола — %d."%charges,3.)
	else:
		b.g.ring(center,1.3,Color("ffc671"),.65)
		b.g.note("Обод взведён! Осколки ударят по ближайшей группе.",2.)

func intercept(b,shot:Dictionary)->bool:
	if charges<=0 or not live(b):return false
	var p:Vector2=shot.target
	if mode==0 and center.distance_to(p)>4.:return false
	charges-=1
	intercepted+=1
	if mode==1:
		var aim:=p
		var distance:=INF
		for f in b.g.foes:
			if f.dead or not f.active:continue
			var d:float=p.distance_to(b._pos(f))
			if d<distance:
				distance=d
				aim=b._pos(f)
		b._shot(shot.node.position,aim,false)
		b.shots.back()["watchtower"]=132.*b._scale
		b.shots.back()["radius"]=3.4
	elif charges==0 and is_instance_valid(stand):stand.queue_free()
	b.g.ring(p,shot.radius,Color("66d7fa"),.55)
	b.g.sparks(p,Color("86e7fc"))
	b.g.sound.play("heavy")
	return true

func finish(b,victory:bool):
	if victory and intercepted>0 and live(b):
		b.g.saga.witness.history[KEY]=[REGION,"city",mode]
		b.g.trail.speech.say(b.g.trail,AFTER[mode],"Дурин")

func tabs(b,h):
	if not live(b) or mode>=0 or b.phase>1:return
	for i in 2:
		var at:=Vector2(h.size.x*.5+240.*(i-.5),204.)
		h.button("siege_"+POSTS[i],["Купол под ноги","Вернуть камень"][i],at,219,i==0 or incoming(b),54)

class Art extends "res://craft24/geometry.gd":
	func circle()->Mesh:
		rng.seed=139
		for i in 32:
			var a:=TAU*i/32.
			var b:=a+TAU/32.
			var v:=Vector3(cos(a),0.,sin(a))*4.
			rod(v,Vector3(cos(b),0.,sin(b))*4.,.043,Color("58dfea"),METAL,5)
			if i%4==0:stone(v+Vector3.UP*.11,Vector3(.125,.24,.125),Color("86e4fc"),STONE,8)
		return finish()
	func token(side:int)->Mesh:
		rng.seed=139
		ashlar(Vector3(0.,.14,0.),Vector3(.66,.21,.42),.038,STONE_GREY,STONE)
		for j in 12:
			if side and j in [1,2,7]:continue
			var a:=TAU*j/12.
			var b:=a+TAU/12.
			rod(Vector3(.38*cos(a),.68+.38*sin(a),0.),Vector3(.38*cos(b),.68+.38*sin(b),0.),.048,BRASS if side else Color("58dfea"),METAL,6)
		return finish()
