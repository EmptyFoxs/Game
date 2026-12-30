extends Node3D
# All figures face local +Z. The hero's movement collider remains independent.
const Wardrobe=preload("res://portraits/wardrobe.gd")
const Tailor=preload("res://portraits/tailor.gd")
const Fauna=preload("res://portraits/fauna.gd")
var body:Node3D
var head:Node3D
var tail:Node3D
var ring:Node3D
var ribbons:Node3D
var wings:=[]
var arms:=[]
var gems:=[]
var floating:=false
var animal:=false
var who:=""
var time:=0.
var preview:=false

func make(key:String):
	who=key
	name="Cast_"+key.validate_node_name()
	body=Node3D.new()
	body.name="Body"
	add_child(body)
	time=fposmod(float(abs(key.hash())),TAU)
	if key in Fauna.ROLES:
		animal=true
		Fauna.new().build(self,key)
	else:
		var kit:=Wardrobe.new()
		kit.select(key)
		Tailor.new().dress(self,kit)
		if key=="Ллос":Fauna.new().spider(self)
	animate(0.)
	set_process(preview)

func _process(delta:float):animate(minf(delta,.1))

func animate(dt:float):
	time+=dt
	var beat:=sin(time*2.17)
	body.position.y=.016*beat if not floating else .084*sin(time*1.65)
	if head:
		head.rotation.y=.118*sin(time*1.12)
		head.rotation.x=.021*beat+.041*sin(time*1.41)
		if animal:head.rotation.x+=.143*pow(maxf(0.,cos(time*1.33)),5.)
	for i in arms.size():
		var nod:=pow(maxf(0.,sin(time*.88)),6.) if i==0 else .0
		arms[i].rotation.x=-.042*beat-.181*nod
		arms[i].rotation.z=.023*sin(time*1.38+i*2.61)
	if who=="Вжик":
		arms[1].rotation.x-=.17+.081*sin(time*2.6)
		arms[0].rotation.z-=.07
		body.rotation.y=.126+.038*beat
	elif who=="Пуха":
		arms[0].rotation.x-=.164
		head.rotation.y-=.136*maxf(.0,beat)
		head.rotation.x+=.152*maxf(.0,beat)
	elif who=="Бомба":
		arms[1].rotation.x+=.203+.033*beat
		arms[1].rotation.z+=.12
	elif who=="Зена":
		arms[1].rotation.z-=.052*pow(maxf(.0,beat),3.)
	elif who=="Дана":
		arms[0].rotation.x=-.087-.027*beat
		arms[0].rotation.z=.08+.017*sin(time*1.6)
		head.rotation.x+=.039*pow(maxf(.0,beat),4.)
	if tail:
		tail.rotation.x=.038*sin(time*2.171)
		tail.rotation.y=(.252 if animal else .033)*sin(time*2.02)
	for i in wings.size():wings[i].rotation.y=(.19+.23*sin(time*2.5))*(1. if i%2 else -1.)
	if ring:ring.rotation.z=time*.18
	if ribbons:ribbons.rotation.y=time*.43
	for i in gems.size():
		gems[i].rotation.y=time*1.65
		gems[i].scale=Vector3.ONE*(1.+.117*sin(time*5.2+i*.55))

# Recompute after turning the display model so the wing tips, horns, and
# the whole length of a tail fit in both portrait and landscape views.
func bounds()->AABB:
	var box:=AABB()
	var first:=true
	for mesh in find_children("*","MeshInstance3D",true,false):
		var b:AABB=mesh.global_transform*mesh.get_aabb()
		box=b if first else box.merge(b)
		first=false
	return box
