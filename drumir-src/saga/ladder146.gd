extends RefCounted

const ID:=146
const KEY:=584
const REGION:=33
const POSTS:=["cut146","snare146"]
const AFTER:=[
	"Из западной лестницы сделали носилки для раненых.",
	"Сеть удержала вожака. Дозор забрал его багор."
]
var mode:=-1
var triggered:=false
var rig:MeshInstance3D

func live(b)->bool:
	if b.region!=REGION or not b.defending:return false
	var s=b.g.saga
	return s.active and s.current()==ID and not s.tracing and not s.oath and not s.scout and not s.receipt and not s.ready()

func mount(b):
	if not live(b):return
	rig=MeshInstance3D.new()
	rig.material_override=b.fort.material
	rig.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.g.locals.root.add_child(rig)
	rig.position=b.g.floor_pos(Vector2(-12.7,-10.9),.04)
	rig.mesh=Art.new().ladder(false)

func order(b,side:int):
	if not live(b) or mode>=0 or b.phase!=0 or not is_instance_valid(rig):return
	mode=side
	if side==0:
		rig.mesh=Art.new().ladder(true)
		b.g.note("Запад закрыт. Разведчик сюда не пройдёт.",2.6)
	else:
		rig.position=b.g.floor_pos(Vector2(12.7,-10.9),.04)
		rig.mesh=Art.new().net()
		b.g.note("Сеть у восточной стены. Жди вожака.",2.6)
	b.g.sound.play("heavy")
	b.g.ring(b.g.xz(rig.position),1.7,b.GREEN,.8)

# Run once after the captain is placed. Return true to bar the west scout.
func breach(b)->bool:
	if not live(b) or mode<0 or triggered:return false
	if mode==1:
		if b.captain.is_empty():return false
		b.captain.stun=maxf(b.captain.stun,5.)
		b.captain.wind=0.
		b.g.ring(b._pos(b.captain),1.65,b.AMBER,1.1)
		b.g.note("Вожак в сети! Пять секунд до разрыва.",3.)
	else:
		b.g.note("Разведчик остался за стеной. Бей вожака!",3.)
	triggered=true
	return mode==0

func finish(b,victory:bool):
	if victory and triggered and live(b):
		b.g.saga.witness.history[KEY]=[REGION,"city",mode]
		b.g.trail.speech.say(b.g.trail,AFTER[mode],"Череп")

func tabs(b,h):
	if mode>=0 or b.phase!=0 or not live(b):return
	for i in 2:
		h.button("siege_"+POSTS[i],["Сбросить лестницу","Поймать вожака"][i],Vector2(h.size.x*.5+132.*(2*i-1),204.),250,false,54)

class Art extends "res://craft24/geometry.gd":
	func ladder(fallen:bool)->Mesh:
		var rise:=Z*3.2 if fallen else U*3.1+Z*.7
		for side in S:
			var base:=Vector3(.5*side,.12,-1.58 if fallen else -.35)
			rod(base,base+rise,.078,BEAM,WOOD,7)
			rod(base+rise,base+rise-Z*.32,.078,BRASS,METAL,7)
			for j in 8:
				var pos:=base+rise*((j+.5)/8.)
				if side<0 and (j!=3 or not fallen):rod(pos,pos+X,.057,OAK,WOOD,7)
				rod(pos-rise*.013,pos+rise*.013,.093,BRONZE,METAL,7)
		return finish()
	func net()->Mesh:
		for j in 11:
			var x:=(j-5)*.24
			rod(Vector3(x,.06,-1.2),Vector3(x,.06,1.2),.022,BRASS,CLOTH,5)
			rod(Vector3(-1.2,.08,x),Vector3(1.2,.08,x),.022,IVORY,CLOTH,5)
		for a in S:
			for b in S:
				var p:=Vector3(a*1.2,0.,b*1.2)
				rod(p,p+U*.37,.081,IRON,METAL,7)
		return finish()
	func token(side:int)->Mesh:
		if side==0:
			for x in S:rod(Vector3(x*.35,.24,-.91),Vector3(x*.35,.24,.91),.05,OAK,WOOD,7)
			for y in S:rod(Vector3(-.39,.24,y*.62),Vector3(.39,.24,y*.62),.047,BEAM,WOOD,7)
			box(0.,.26,0.,.68,.07,1.2,IVORY,CLOTH)
			box(0.,.305,-.35,.66,.025,.12,ROSE,CLOTH)
		else:
			ashlar(U*.14,Vector3(.62,.28,.54),.035,STONE_GREY,STONE)
			rod(U*.21,U*1.47,.063,BEAM,WOOD,7)
			rod(U*1.47,U*1.64+X*.28,.06,BRASS,METAL,7)
			rod(U*1.64+X*.28,U*1.31+X*.38,.054,BRASS,METAL,7)
			for j in 6:rod(U*(.51+j*.09),U*(.58+j*.09),.085,IVORY,CLOTH,7)
		return finish()
