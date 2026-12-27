extends RefCounted
## Лёнька держит первую ласточку за ножку. Если ему вернули вторую,
## он носит её поверх куртки. Открытый тайник сам по себе этого не даёт.
const NINA=Vector2(-231.28,7.09)
const SPOT=Vector2(-232.22,7.08)
const Atelier=preload("res://sculpt24/atelier.gd")
const FIBRE=preload("res://sculpt24/fibre.gdshader")
const BONES=["feet","chest","head","eyes","mouth","armR","handR","armL","handL"]
const PARENTS=[-1,0,1,2,2,1,5,1,7]
const REST=[
	Vector3.ZERO,Vector3(0,788,0),Vector3(0,505,0),Vector3(0,103,0),Vector3(0,40,100),
	Vector3(-165,366,0),Vector3(-42,-238,0),Vector3(165,366,0),Vector3(42,-238,0)
]
static var cloth:={}
var actor:Node3D
var _rig:Skeleton3D
var _coat:MeshInstance3D
var nina:Node3D
var _sister:Skeleton3D
var _badge:MeshInstance3D
var _dowel:MeshInstance3D
var _rise:=0
var _stool:MeshInstance3D
var _brooch:MeshInstance3D
var _elapsed:=0.
var _phase:=0.
var _voice:=0.
var _level:=1
var _paired:=false
var _touch:=0.

class Carver extends Atelier:
	static var outfits:={}
	const LINEN=Color("ffe4b2")
	var blue:=Color("155473")
	const SKY=Color("41bcbc")
	var rust:=Color("d45929")
	const FLESH=Color("e2a178")
	const LOCK=Color("82391c")
	const BIRCH=Color("f2c681")

	func _face28(sister:bool):
		_use("head")
		lathe(Vector3.ZERO,[Vector4(-3,6,8,65),Vector4(7,47,40,49),
			Vector4(26,70,66,33),Vector4(51,88,82,23),Vector4(74,98,95,9),
			Vector4(100,102,102,1),Vector4(122,105,108,-1),Vector4(153,108,111,-4),
			Vector4(196,103,108,-9),Vector4(226,77,93,-11),Vector4(246,2,2,0)],FLESH,SKIN,32,true)
		lathe(Vector3.ZERO,[Vector4(57,3,5,105),Vector4(63,15,14,112),
			Vector4(72,13,15,114),Vector4(95,8,9,103),Vector4(112,3,4,100)],FLESH,SKIN,14)
		for s:float in S:
			oval(Vector3(100*s,83,-6),Vector3(18,30,16),FLESH,SKIN,10)
			tube(Vector3(21*s,131,106),Vector3(44*s,142,95),Vector3(80*s,126,70),6.,2.,LOCK,HAIR)
			if fine:
				for f in [Vector3(39,76,99),Vector3(54,80,93),Vector3(49,71,96),Vector3(61,72,88)]:
					oval(Vector3(f.x*s,f.y,f.z),Vector3(2.4,2.2,2.4),Color("965033"),SKIN,6)
		# A salt-faded watch cap with a turned-up edge and one loose curl.
		lathe(Vector3.ZERO,[Vector4(148,118,131,-6),Vector4(198,126,143,-14),
			Vector4(247,106,129,-29),Vector4(289,62,84,-66),Vector4(295,2,3,-91)],rust,WEAVE,23)
		lathe(Vector3.ZERO,[Vector4(143,116,129,-6),Vector4(152,128,141,-7),
			Vector4(182,133,147,-10),Vector4(193,124,141,-10)],rust.lightened(.08),WEAVE,24)
		lathe(Vector3.ZERO,[Vector4(164,132,146,-8),Vector4(172,133,147,-9)],LINEN,WEAVE,24)
		oval(Vector3(0,102,-79),Vector3(108,99,62),LOCK,HAIR,16)
		for s:float in S:
			for i in (4 if fine else 2):
				var z:=35.-i*39.
				tube(Vector3(s*90,169,z),Vector3(s*112,102,z+15),Vector3(s*101,61-i*14,z-2),23.,4.,LOCK.lightened(.04*(i%2)),HAIR,8)
		if sister:
			for s:float in S:
				for j in 7:
					var q:=Vector3((114+6*cos(j*PI))*s,84-j*26.,-40+j*13)
					oval(q,Vector3(23,30,26),LOCK.lightened(.09*(j%2)),HAIR,10,s*.28)
				oval(Vector3(114*s,-89,40),Vector3(27,13,27),LINEN,WEAVE)
				tube(Vector3(114*s,-95,40),Vector3(131*s,-114,46),Vector3(127*s,-136,72),20.,4.,LOCK,HAIR)
		tube(Vector3(-57,168,85),Vector3(-53,130,126),Vector3(-15,120,113),21.,2.,LOCK,HAIR,8)
		_use("eyes")
		for s:float in S:
			var p:=Vector3(42*s,0,91)
			oval(p,Vector3(24,12,11),Color("f5e5cb"),EYE,14)
			oval(p+Z*9.,Vector3(10,10,5),Color("1e6464"),EYE,12)
			oval(p+Z*13.,Vector3(5.6,7,3),SHADOW,EYE,10)
			oval(p+Z*16.-X*2.+Y*4.,Vector3.ONE*2.6,Color.WHITE,EYE,7)
			tube(Vector3(19*s,-1,101),Vector3(42*s,22,108),Vector3(67*s,3,80),3.3,2.2,SHADOW,HAIR)
		_use("mouth")
		oval(Vector3(0,-3,3),Vector3(24,6.5,5),Color("562820"),SKIN,14)
		for s:float in S:
			tube(Vector3(0,-8,6),Vector3(16*s,-9,9),Vector3(29*s,3,-2),3.7,.9,Color("ae5441"),SKIN)

	func _jacket():
		_use("feet")
		for s:float in S:
			var leg:=Vector3(103*s,0,0)
			lathe(leg,[Vector4(302,60,70,3),Vector4(346,80,85,9),Vector4(451,73,77,17),
				Vector4(600,85,97,0),Vector4(685,75,87,0),Vector4(799,52,75,0)],Color("303952"),WEAVE,14)
			lathe(leg,[Vector4(0,68,129,54),Vector4(23,73,137,54),Vector4(77,67,122,55),
				Vector4(131,59,72,0),Vector4(296,76,87,0),Vector4(317,84,90,0)],BELT,SUEDE,16)
			lathe(leg,[Vector4(287,85,94,0),Vector4(323,86,95,0),Vector4(332,58,61,0)],BRASS,SUEDE,15)
		_use("chest")
		oval(Vector3(0,470,0),Vector3(61,108,63),FLESH,SKIN)
		lathe(Vector3.ZERO,[Vector4(-127,211,163,0),Vector4(-99,212,164,0),
			Vector4(30,163,116,0),Vector4(224,181,125,0),Vector4(338,210,132,0),
			Vector4(393,184,109,0),Vector4(436,80,67,0),Vector4(439,4,6,0)],blue,WEAVE,22)
		lathe(Vector3.ZERO,[Vector4(-114,214,165,0),Vector4(-95,213,166,0)],SKY,WEAVE,22)
		lathe(Vector3.ZERO,[Vector4(7,176,130,0),Vector4(58,172,125,0)],BELT,SUEDE,21)
		oval(Vector3(0,34,128),Vector3(33,27,9),BRASS,METAL24)
		# Crossed collar, with a pair of stitched wings on the lower panel.
		for s:float in S:
			tube(Vector3(72*s,436,7),Vector3(171*s,407,170),Vector3(0,270,133),27.,15.,LINEN,WEAVE,9)
			tube(Vector3(70*s,431,24),Vector3(161*s,399,197),Vector3(0,270,148),7.,4.,SKY,WEAVE,9)
			for i in (3 if fine else 2):
				tube(Vector3(0,110+i*10,125),Vector3(52*s,127+i*24,134),
					Vector3(s*(116-i*15),168+i*18,96+i*9),6.,4.,LINEN,WEAVE,8)
			_use("armL" if s>0. else "armR")
			tube(Vector3(0,0,0),Vector3(32*s,-123,0),Vector3(42*s,-241,0),81.,59.,blue,WEAVE)
			oval(Vector3.ZERO,Vector3(84,64,84),blue,WEAVE)
			_use("handL" if s>0. else "handR")
			tube(Vector3.ZERO,Vector3(0,-98,0),Vector3(0,-209,0),58.,43.,LINEN,WEAVE)
			oval(Vector3.ZERO,Vector3(68,67,65),blue,WEAVE)
			lathe(Vector3.ZERO,[Vector4(-197,47,47,0),Vector4(-170,51,51,0)],rust,WEAVE,14)
			oval(Vector3(0,-231,0),Vector3(42,53,49),FLESH,SKIN)
			if fine:
				for j in 4:
					var y:=-261.+19.*j
					tube(Vector3(27*s,y,8),Vector3(52*s,y,62),Vector3(-25*s,y+3,44),11.,10.,FLESH,SKIN)
			tube(Vector3(-26*s,-205,-7),Vector3(-54*s,-196,48),Vector3(-28*s,-226,42),16.,14.,FLESH,SKIN)
			_use("chest")
		oval(Vector3(0,265,155),Vector3(24,26,14),rust,WEAVE)

	# A carved swallow in profile, wings swept up, double-pointed tail.
	func bird():
		oval(Vector3.ZERO,Vector3(66,32,25),BIRCH,SUEDE,14)
		oval(Vector3(-49,16,0),Vector3(29,28,26),BIRCH,SUEDE)
		tube(Vector3(-73,17,0),Vector3(-87,15,0),Vector3(-103,12,0),10.,1.,LOCK,SUEDE)
		for s:float in S:
			oval(Vector3(-59,23,23*s),Vector3(5,5,4),SHADOW,EYE,8)
			tube(Vector3(42,0,0),Vector3(83,0,0),Vector3(128,36*s,0),15.,1.,LOCK,SUEDE,6)
			var x:=s*55.+22.
			tube(Vector3(-14,8,14*s),Vector3(x,78,s*32),Vector3(x+45,105,s*39),24.,2.,BIRCH,SUEDE,9)
			tube(Vector3(-19,6,34*s),Vector3(x,82,s*49),Vector3(x+40,101,s*41),7.,1.,rust,SUEDE,9)

	func reel_form()->ArrayMesh:
		# A spare reel of net line stands beside Lenka, even at night.
		lathe(Vector3.ZERO,[Vector4(0,289,289,0),Vector4(56,291,291,0),
			Vector4(61,238,238,0),Vector4(178,239,239,0),Vector4(180,291,291,0),
			Vector4(224,291,291,0),Vector4(224,1,1,0)],BELT,SUEDE,24)
		for j in 4:
			lathe(Vector3.ZERO,[Vector4(61+29*j,238,238,0),Vector4(75+29*j,257,257,0),
				Vector4(90+29*j,238,238,0)],BIRCH if j!=1 else SKY,WEAVE,24)
		var lines:=[]
		lines.resize(Mesh.ARRAY_MAX)
		lines[Mesh.ARRAY_VERTEX]=pos
		lines[Mesh.ARRAY_NORMAL]=normal
		lines[Mesh.ARRAY_COLOR]=colors
		lines[Mesh.ARRAY_TEX_UV]=finish
		lines[Mesh.ARRAY_TEX_UV2]=aux
		lines[Mesh.ARRAY_INDEX]=index
		var reel:=ArrayMesh.new()
		reel.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,lines)
		return reel

	func carve(source:Skin,part:String,level:int)->ArrayMesh:
		skin=source
		var key:=part+str(level==3)
		if outfits.has(key):return outfits[key]
		if part=="Reel":
			outfits[key]=reel_form()
			return outfits[key]
		if part in ["SecondSwallow","FirstSwallow"]:
			_use("chest")
			offset24=Vector3(91,261,136)
			scale24=Vector3(.57,.57,.57)
			if part=="FirstSwallow":rust=SKY
			bird()
		elif part=="Dowel":
			_use("handR")
			strap(Vector3(0,-231,-78),Vector3(0,-231,121),12.,BIRCH,SUEDE)
			# In the carrying hand local +Z is up and -Y points out.
			bind=bind*Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3(0,-.231,.137))
			rust=SKY
			bird()
		else:
			fine=level==3
			var sister:=part=="Lookout"
			if sister:
				rust=Color("257969")
				blue=Color("a03036")
				_use("feet")
				lathe(Vector3.ZERO,[Vector4(385,252,177,12),Vector4(417,249,174,12),
					Vector4(696,197,148,0)],Color("b34742"),WEAVE,20)
				lathe(Vector3.ZERO,[Vector4(399,256,181,12),Vector4(422,252,178,12)],LINEN,WEAVE,20)
			_jacket()
			_face28(sister)
		outfits[key]=final_mesh()
		return outfits[key]

func _skeleton(body:Node3D)->Skeleton3D:
	var rig:=Skeleton3D.new()
	body.add_child(rig)
	for i in BONES.size():
		rig.add_bone(BONES[i])
		if PARENTS[i]>=0:rig.set_bone_parent(i,PARENTS[i])
		rig.set_bone_rest(i,Transform3D(Basis.IDENTITY,REST[i]*.001))
	rig.reset_bone_poses()
	return rig

func build(w,parent:Node3D,quality:int):
	_elapsed=0.
	_phase=0.
	_voice=0.
	_touch=0.
	for node in [actor,_stool,nina]:
		if is_instance_valid(node):
			if node.get_parent():node.get_parent().remove_child(node)
			node.queue_free()
	nina=null
	_sister=null
	_rise=0
	_level=clampi(quality,1,3)
	actor=Node3D.new()
	actor.name="Lenka"
	parent.add_child(actor)
	actor.global_position=Vector3(SPOT.x,w.scenery.elevation(SPOT),SPOT.y)
	_rig=_skeleton(actor)
	var binding:=Skin.new()
	for i in BONES.size():binding.add_named_bind(BONES[i],_rig.get_bone_global_rest(i).affine_inverse())
	if not cloth.has(_level):
		if _level==1:
			var simple:=StandardMaterial3D.new()
			simple.vertex_color_use_as_albedo=true
			simple.cull_mode=BaseMaterial3D.CULL_DISABLED
			simple.roughness=.8
			cloth[_level]=simple
		else:
			var weave:=ShaderMaterial.new()
			weave.shader=FIBRE
			weave.set_shader_parameter("precise",_level==3)
			cloth[_level]=weave
	_stool=MeshInstance3D.new()
	_stool.name="Reel"
	_stool.mesh=Carver.new().carve(binding,"Reel",1)
	_stool.material_override=cloth[_level]
	parent.add_child(_stool)
	_stool.global_position=Vector3(NINA.x,w.scenery.elevation(NINA),NINA.y)
	_coat=_dress(_rig,"Deckhand",binding)
	_brooch=_dress(_rig,"SecondSwallow",binding)
	_dowel=_dress(_rig,"Dowel",binding)
	pair(_paired)
	tick(0.,SPOT,false,0,false)

func _dress(rig:Skeleton3D,label:String,binding:Skin)->MeshInstance3D:
	var piece:=MeshInstance3D.new()
	piece.name=label
	piece.mesh=Carver.new().carve(binding,label,_level if label in ["Deckhand","Lookout"] else 1)
	piece.material_override=cloth[_level]
	piece.skin=binding
	piece.skeleton=NodePath("..")
	rig.add_child(piece)
	return piece

func dawn(result:int):
	if not is_instance_valid(actor) or actor.is_queued_for_deletion():return
	_rise=result
	_dowel.visible=result!=2
	if not result:
		if is_instance_valid(nina):
			nina.get_parent().remove_child(nina)
			nina.queue_free()
			nina=null
		return
	if not is_instance_valid(nina):
		nina=Node3D.new()
		nina.name="Nina"
		actor.get_parent().add_child(nina)
		nina.global_position=_stool.global_position+Vector3.UP*.224
		nina.rotation.y=-.43
		nina.scale=Vector3.ONE*.76
		_sister=_skeleton(nina)
		nina.visible=actor.visible
		_dress(_sister,"Lookout",_coat.skin)
		_badge=_dress(_sister,"FirstSwallow",_coat.skin)
	_badge.visible=result==2

func _wave(t:float):
	var up:=smoothstep(-.8,.5,sin(t*1.9))
	var sway:=.28*sin(t*7.)
	_sister.set_bone_pose_scale(4,Vector3(1.09,.46+.65*up,1.))
	_sister.set_bone_pose_rotation(1,Quaternion.from_euler(Vector3(.03,0.,.041*sin(2.7*t))))
	_sister.set_bone_pose_rotation(2,Quaternion.from_euler(Vector3(-.18*up,.28-.66*up,.08*sin(3.*t))))
	_sister.set_bone_pose_rotation(5,Quaternion.from_euler(Vector3(-.11,0.,-.09)))
	_sister.set_bone_pose_rotation(6,Quaternion.from_euler(Vector3(-.48,0.,0.)))
	_sister.set_bone_pose_rotation(7,Quaternion.from_euler(Vector3(-.12,0.,.14+1.42*up)))
	_sister.set_bone_pose_rotation(8,Quaternion.from_euler(Vector3(-.25,0.,(1.48+sway)*up)))
	var blink:=absf(fposmod(t,3.1)-1.4)
	_sister.set_bone_pose_scale(3,Vector3(1.,maxf(.06,smoothstep(0.,.097,blink)),1.))

func pair(raised:bool):
	_paired=raised
	if is_instance_valid(_brooch):_brooch.visible=raised

func _turn(i:int,x:float,y:=0.,z:=0.):
	_rig.set_bone_pose_rotation(i,Quaternion.from_euler(Vector3(x,y,z)))

func tick(dt:float,hero:Vector2,talking:bool,repair:int,found:bool):
	if not is_instance_valid(actor) or actor.is_queued_for_deletion():return
	var local:=hero-SPOT
	var d:=local.length_squared()
	actor.visible=talking or d<42.*42.
	if _rise:nina.visible=actor.visible
	if not actor.visible:return
	_elapsed+=dt
	if dt>0. and not talking and _elapsed<(.12 if d>15.*15. else .028):return
	dt=minf(_elapsed,.18)
	_elapsed=0.
	_phase+=dt
	_voice=move_toward(_voice,float(talking),dt*3.7)
	var t:=_phase
	if _rise:_wave(t)
	var beat:=sin(t*3.9)
	var gaze:=clampf(atan2(local.x,local.y),-.77,.77) if d<24. else -.66
	var look:=lerpf(gaze,-.04,_voice)
	var show:=.5+.5*sin(t*2.1)
	var call:=_voice*(.7+.3*show)
	var lift:=call if not _paired else .47+.5*call
	_turn(1,.026*sin(t*2.3),look*.3,.031*sin(t*1.7))
	_turn(2,.09-.18*_voice+.065*beat+(.12 if not repair else 0.)*(1.-_voice),look*.7,.05*sin(2.6*t))
	var blink:=smoothstep(0.,.095,absf(fposmod(t+.5,3.73)-1.7))
	_rig.set_bone_pose_scale(3,Vector3(1.,maxf(.06,blink),1.))
	var word:=_voice*(.5+.5*sin(14.*t+sin(4.5*t)))*smoothstep(-.8,-.18,sin(2.5*t))
	_rig.set_bone_pose_scale(4,Vector3(1.-.21*word+.13*float(_rise>0),.37+word*1.36,1.))
	# Keep the dowel upright at the elbow as the wrist lifts the bird.
	var elbow:=-.16-.62*lift
	if _rise==2:
		_turn(5,-.13,0.,-.11)
		_turn(6,-.42-.29*show)
	else:
		_turn(5,elbow,.08,-.09)
		_turn(6,-1.34-elbow-.38*lift,.07+.18*show,.13*sin(t*3.5))
	var free:=.18+.74*call if not found else .29+.21*show
	_touch=move_toward(_touch,float(talking and _paired and not _rise),dt*4.5)
	var press:=_touch
	# Before the fourth shirt goes up he opens the sleeve toward the pier.
	var sleeve:=.72*call if found and repair and not _paired and not _rise else 0.
	_turn(7,lerpf(-.36*free,-.47,press),0.,.07+.14*free+sleeve)
	_turn(8,lerpf(-free,-1.53,press),lerpf(-.29*free,-.81,press))
