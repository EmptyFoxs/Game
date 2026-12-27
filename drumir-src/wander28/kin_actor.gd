extends Node3D

const Face=preload("res://wander28/kin_face.gd")
const Clothes=preload("res://wander28/kin_clothes.gd")
const Fibre=preload("res://wander28/kin_garb.gdshader")
const UPPER=.291
const FORE=.253
const Z=Vector3.BACK
const UP=Vector3.UP
static var garments:={}
static var fabrics:={}
var head:=Face.new()
var rig:=Skeleton3D.new()
var cloth:=MeshInstance3D.new()
var binding:=Skin.new()
var mother:=false
var side:=1
var high:=false
var greeting:=false
var exchange:=false
var distant:=true
var quality:=-1
var eyes:=1.59
var pulse:=.0
var time_left:=0.
var contact:=Vector3.ZERO
var spool:=Vector3.ZERO
var thread_tip:=Vector3.ZERO
var bend:=0.
var _solo:=0.
var _last:=-1.
var _world:WeakRef
var lean:=0.
var look:=0.
var reach:=0.
var palm_up:=0.
var salute:=0.

func dress(w,mom:bool,inward:int):
	mother=mom
	side=inward
	eyes=1.588 if mother else 1.638
	_world=weakref(w.g)
	add_child(rig)
	var joints:=["ground","yoke","arm-1","fore-1","palm-1","arm1","fore1","palm1"]
	if not mother:joints.append_array(["finger1","finger2","finger3"])
	for key in joints:
		rig.add_bone(key)
		binding.add_named_bind(key,Transform3D.IDENTITY)
	rig.reset_bone_poses()
	cloth.name="LinenAndBrooch" if mother else "ShuttleAndApron"
	cloth.skin=binding
	cloth.skeleton=NodePath("..")
	cloth.custom_aabb=AABB(Vector3(-.93,-.05,-.65),Vector3(1.86,1.98,1.55))
	rig.add_child(cloth)
	add_child(head)
	process_mode=Node.PROCESS_MODE_ALWAYS
	detail(w.g.detail_quality(),false)
	act(0.,0.,0.,0.,0.,0.,0.)

func detail(level:int,near:bool):
	var rich:=near and level>=2
	if quality==level and high==rich:return
	quality=level
	high=rich
	var key:=int(mother)*4+int(side==1)*2+int(rich)
	if not garments.has(key):
		garments[key]=Clothes.new().sew(binding,mother,side,rich)
	if not fabrics.has(rich):
		var mat:=ShaderMaterial.new()
		mat.shader=Fibre
		mat.set_shader_parameter("precise",rich)
		fabrics[rich]=mat
	cloth.mesh=garments[key]
	cloth.material_override=fabrics[rich]
	head.build(mother,rich)

func attend(_angle:float,talk:bool,listen:bool,_task:String):
	greeting=talk
	exchange=listen
	time_left=3.3 if talk or listen else 0.
	_solo=0.
	_last=0.

func _process(dt:float):
	if not is_visible_in_tree():return
	_solo+=dt
	var camera:=get_viewport().get_camera_3d()
	var far:=camera and camera.global_position.distance_squared_to(global_position)>18.*18.
	if _solo-_last<(.13 if far else .033 if distant else .0):return
	var delta:=minf(.18,_solo-_last)
	_last=_solo
	var game=_world.get_ref()
	if game:detail(game.detail_quality(),not far or not distant)
	time_left=maxf(time_left-delta,0.)
	act(delta,.3 if distant else -.48,.08 if distant else .33,0.,.0,.1,.0)

func _joint_pose(i:int,rot:Basis,p:Vector3):
	rig.set_bone_pose_position(i,p)
	rig.set_bone_pose_rotation(i,rot.get_rotation_quaternion())

func _along(d:Vector3)->Basis:
	var x:=Vector3.RIGHT.slide(d).normalized()
	if x.length_squared()<.1:x=UP.slide(d).normalized()
	return Basis(x,d,x.cross(d))

func _arm(s:int,shoulder:Vector3,at:Vector3,roll:float):
	var axis:=shoulder.direction_to(at)
	var dist:=clampf(shoulder.distance_to(at),.14,UPPER+FORE-.003)
	var wrist:=shoulder+axis*dist
	var travel:=(dist*dist+UPPER*UPPER-FORE*FORE)/(2.*dist)
	var pole:=Vector3(.33*s,-1.,-.24).slide(axis).normalized()
	var elbow:=shoulder+axis*travel+pole*sqrt(maxf(0.,UPPER*UPPER-travel*travel))
	var fore:=elbow.direction_to(wrist)
	var hand:Vector3=fore.slerp(Vector3(.64*s if s==side else -.34*s,-.14,.83).normalized(),.22)
	var x:=UP.cross(hand).normalized()
	var palm:=Basis(x,hand.cross(x),hand)*Basis(Z,roll*s)
	var base:=2 if s<0 else 5
	_joint_pose(base,_along(shoulder.direction_to(elbow)),shoulder)
	_joint_pose(base+1,_along(fore),elbow)
	_joint_pose(base+2,palm,wrist)
	bend=maxf(bend,hand.angle_to(fore))
	if s==side:
		contact=wrist+palm*Vector3(-s*.026,-.002,.148)
		thread_tip=wrist+palm*Vector3(-s*.027,.005,.151)
		if not mother:
			for i in range(1,4):
				var knuckle:=Vector3(s*(-.029+i*.0195),.004,.072-i*.002)
				var open:=Basis(Vector3.RIGHT,-palm_up*(.32+i*.28))*Basis(UP,s*(i-1.)*.114*palm_up)
				_joint_pose(7+i,palm*open,wrist+palm*(knuckle-open*knuckle))
	elif not mother:
		spool=wrist+palm*Vector3(.099,-.001,.062)

# All parameters are continuous. A tap advances the cue, never the joints.
func act(dt:float,gaze:float,offer:float,invite:float,thank:float,warm:float,nod:float):
	pulse+=dt
	var t:=pulse+(.57 if mother else 0.)
	var speed:=1.-exp(-dt*8.6)
	look=lerpf(look,gaze,speed)
	reach=lerpf(reach,offer,speed)
	palm_up=lerpf(palm_up,invite,speed)
	salute=lerpf(salute,thank,speed)
	lean=lerpf(lean,nod,speed)
	var lift:=sin(t*2.63)
	var waist:=Vector3(0,eyes-.662,0)
	var rotation_y:=side*(.051*look+.046*reach)
	var body:=Basis(UP,rotation_y)*Basis(Vector3.RIGHT,.018*lift+.053*reach+.04*lean)
	var sway:=waist+Vector3(side*(.023*reach+.006*sin(t*1.9)),.005*lift,0)-body*waist
	_joint_pose(1,body,sway)
	head.position=body*Vector3(0,eyes,0)+sway
	head.rotation=Vector3(.063+.14*reach+.08*lean+.024*sin(t*3.5),side*(.65*look+.021*sin(t*2.2)),-.052*side*(look+.36*lift))
	var blink:=1.-smoothstep(.017,.091,absf(fposmod(t+.39,3.57)-.87))
	var speech:=0.
	if greeting and time_left>0.:
		speech=(.50+.34*sin(t*19.)+.16*sin(t*33.))*smoothstep(.0,.16,time_left)*smoothstep(-.86,-.38,sin(t*4.6))
	head.pose(blink,speech,.69*side*look,warm)
	bend=0.
	for s in [-1,1]:
		var shoulder:=body*Vector3(s*(.226 if mother else .21),eyes-.252,0)+sway
		var pos:=Vector3(s*.221,eyes-.615+.018*lift,.278)
		var roll:=.62
		if s==side:
			# Aim both inside hands just short of the shared centre line.
			var p:=Vector3(s*.352,(1.205 if mother else 1.247)+.011*lift,.482)
			pos=pos.lerp(p,reach)
			# Let the open hand face up and towards the listener.
			pos+=Vector3(-s*.11,.015,.015)*palm_up
			roll=lerpf(.55,2.86,palm_up)
		else:
			if not mother:
				pos=Vector3(s*.174,1.075+.102*reach+.02*lift,.346)
				roll=.32
			else:
				pos=pos.lerp(Vector3(s*.12,1.177,.306),salute)
			if salute>.0 and not mother:pos+=Vector3(s*.11,.14,.03)*salute
		_arm(s,shoulder,pos,roll)
