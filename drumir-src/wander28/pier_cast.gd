extends RefCounted
## Лёнька держит первую ласточку за ножку. Если ему вернули вторую,
## он носит её поверх куртки. Открытый тайник сам по себе этого не даёт.
const NINA=Vector2(-231.28,7.09)
const SPOT=Vector2(-232.22,7.08)
const Atelier=preload("res://sculpt24/atelier.gd")
const FIBRE=preload("res://sculpt24/fibre.gdshader")
const BONES=["feet","chest","head","eyes","mouth","armR","handR","armL","handL","palmR","palmL","finger0","finger1","finger2","finger3","brows"]
const PARENTS=[-1,0,1,2,2,1,5,1,7,6,8,10,10,10,10,2]
const REST=[
	Vector3.ZERO,Vector3(0,788,0),Vector3(0,505,0),Vector3(0,103,0),Vector3(0,40,100),
	Vector3(-165,366,0),Vector3(-42,-238,0),Vector3(165,366,0),Vector3(42,-238,0),
	Vector3(0,-199,0),Vector3(0,-199,0),Vector3(0,-40,30),Vector3(0,-40,10),
	Vector3(0,-40,-10),Vector3(0,-40,-30),Vector3(0,132,0)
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
var _delivered:=false
var _cue:=0.
var _far:=false
var _speaking:=false
var _child_coat:MeshInstance3D
var _binding:Skin

class Carver extends Atelier:
	static var outfits:={}
	const LINEN=Color("ffe4b2")
	var blue:=Color("155473")
	const SKY=Color("41bcbc")
	var rust:=Color("d45929")
	const FLESH=Color("e2a178")
	const LOCK=Color("82391c")
	const BIRCH=Color("f2c681")

	# Lenka wears a patched oilskin cap. Nina has a tied kerchief,
	# double plait and smaller button nose, with a broader cheek line.
	func _face28(sister:bool):
		_use("head")
		var skin_tone:=Color("f5ba91") if sister else Color("df9970")
		var hair:=Color("603028") if sister else Color("8d4626")
		var brow:=hair.darkened(.24)
		var eye:=Color("419c96") if sister else Color("6294ab")
		var w:=1.045 if sister else .971
		lathe(Vector3.ZERO,[Vector4(-2,11,18,61),Vector4(6,38*w,45,50),Vector4(17,58*w,61,38),
			Vector4(31,73*w,74,27),Vector4(51,86*w,86,16),Vector4(76,98*w,94,10),
			Vector4(93,101*w,99,4),Vector4(105,103*w,102,2),Vector4(118,105*w,106,0),
			Vector4(139,108,109,-1),Vector4(165,108,113,-3),Vector4(196,103,108,-9),
			Vector4(226,77,93,-11),Vector4(246,2,2,0)],skin_tone,SKIN,38,true)
		var tip:=108 if sister else 112
		lathe(Vector3.ZERO,[Vector4(56,4,7,99),Vector4(61,12,13,107),Vector4(67,14,14,tip),
			Vector4(74,11,12,tip),Vector4(92,8,9,103),Vector4(112,3,4,100)],skin_tone,SKIN,16)
		for s:float in S:
			oval(Vector3(101*s,87,0),Vector3(17,26,18),skin_tone,SKIN,12,s*.26)
			if fine:
				oval(Vector3(111*s,88,9),Vector3(7,17,7),Color("c47760"),SKIN,8,s*.26)
				oval(Vector3(10*s,62,116),Vector3(4,2.5,4),Color("974837"),SKIN,7)
				for f in [Vector3(36,76,102),Vector3(54,80,94),Vector3(49,71,96),Vector3(61,72,87)]:
					oval(Vector3(f.x*s,f.y,f.z),Vector3(2.1,1.8,3.0),Color("ac6444"),SKIN,6)
			_use("brows")
			tube(Vector3(19*s,-3,108),Vector3(44*s,9 if sister else 6,103),Vector3(80*s,-9,74),4.,1.45,brow,HAIR,7)
			_use("head")
			if sister and fine:
				oval(Vector3(111*s,60,11),Vector3(6,10,7),TRIM24,METAL24,8)
		oval(Vector3(0,102,-79),Vector3(108,99,62),hair,HAIR,16)
		for s:float in S:
			for i in (4 if fine else 2):
				var z:=32.-i*36.
				tube(Vector3(s*91,169,z),Vector3(s*116,108,z+16),Vector3(s*99,72-i*16,z-2),21.,4.,hair.lightened(.04*(i%2)),HAIR,8)
		if sister:
			lathe(Vector3.ZERO,[Vector4(117,113,114,-26),Vector4(168,122,129,-12),
				Vector4(211,115,123,-21),Vector4(249,89,100,-34),Vector4(265,62,81,-45),Vector4(274,3,6,-65)],rust,WEAVE,28)
			# Bias the lower rim away from her eyes.
			for s:float in S:
				tube(Vector3(0,182,96),Vector3(s*99,172,118),Vector3(s*117,122,-5),19.,20.,LINEN,WEAVE,12)
				tube(Vector3(0,182,115),Vector3(s*105,174,139),Vector3(s*141,128,-9),6.,6.,SKY,WEAVE,12)
				tube(Vector3(-8*s,177,94),Vector3(60*s,133,136),Vector3(97*s,132,38),23.,9.,hair,HAIR,9)
				for j in 7:
					var q:=Vector3((115+7*cos(j*PI))*s,65-j*24.,-41+j*13)
					oval(q,Vector3(21,29,22),hair.lightened(.11*(j%2)),HAIR,10,s*(.22+.3*cos(PI*j)))
				oval(Vector3(111*s,-90,42),Vector3(24,13,25),TRIM24,WEAVE)
				tube(Vector3(112*s,-91,43),Vector3(133*s,-113,46),Vector3(127*s,-136,70),17.,4.,hair,HAIR)
				tube(Vector3(115*s,-90,42),Vector3(173*s,-76,41),Vector3(160*s,-105,51),7.,5.,SKY,WEAVE)
			oval(Vector3(0,183,118),Vector3(14,16,10),BRASS,METAL24)
			oval(Vector3(0,183,125),Vector3(9,10,6),blue,WEAVE)
			oval(Vector3(-98,189,-75),Vector3(37,41,54),rust,WEAVE,14)
			for i in 2:
				tube(Vector3(-101,189,-81),Vector3(-150,150,-89),Vector3(-140-i*18,40+i*40,-72),25.,14.,rust.lightened(.08*i),WEAVE,8,.65)
		else:
			lathe(Vector3.ZERO,[Vector4(151,115,132,-8),Vector4(203,126,140,-14),
				Vector4(226,120,136,-24),Vector4(248,109,132,-34),Vector4(262,92,125,-45),Vector4(279,63,93,-62),Vector4(284,5,6,-82)],rust,WEAVE,28)
			lathe(Vector3.ZERO,[Vector4(153,117,127,-8),Vector4(158,129,141,-9),
				Vector4(174,132,143,-10),Vector4(191,130,144,-11),Vector4(198,124,141,-10)],rust.lightened(.1),WEAVE,28)
			for h in [164,184]:
				lathe(Vector3.ZERO,[Vector4(h,133,146,-9),Vector4(h+5,133,146,-10)],LINEN,WEAVE,28)
			if fine:
				for j in 13:
					var a:=j*.18-1.06
					var p:=Vector3(sin(a)*133,170,cos(a)*146-10.)
					strap(p,p+Vector3(6,11,0),2.,BIRCH,WEAVE)
				for j in 8:
					var a:=j*TAU/8.
					tube(Vector3(sin(a)*127,194,cos(a)*141-14.),Vector3(sin(a)*127,277,cos(a)*147-34.),Vector3(0,285,-81),3.7,1.8,rust.lightened(.18),WEAVE,10)
			oval(Vector3(80,175,110),Vector3(26,26,11),BELT,SUEDE,14)
			oval(Vector3(80,175,115),Vector3(18,18,9),BRASS,METAL24,12)
			tube(Vector3(-57,166,88),Vector3(-75,136,132),Vector3(-24,120,107),18.,2.,hair,HAIR,8)
			tube(Vector3(-47,158,86),Vector3(-27,133,125),Vector3(12,140,110),13.,2.,hair.lightened(.09),HAIR,8)
			tube(Vector3(64,152,87),Vector3(83,140,105),Vector3(85,109,66),14.,2.,hair,HAIR,8)
		_use("eyes")
		for s:float in S:
			var p:=Vector3(42*s,0,90)
			oval(p,Vector3(23,11.8,12),Color("fff4dc"),EYE,16)
			oval(p+Z*10.,Vector3(10.7,10.2,5),brow,EYE,12)
			oval(p+Z*12.,Vector3(9.,9.,4.),eye,EYE,12)
			oval(p+Z*14.,Vector3(6,7.3,3.5),SHADOW,EYE,10)
			oval(p+Z*17.-X*2.6+Y*4.,Vector3.ONE*2.6,Color.WHITE,EYE,7)
			tube(Vector3(19*s,-1,100),Vector3(42*s,23,112),Vector3(70*s,4,82),3.5,1.6,brow,HAIR)
			if sister:tube(Vector3(55*s,9,98),Vector3(67*s,12,93),Vector3(74*s,16,84),2.6,.7,brow,HAIR)
		_use("mouth")
		oval(Vector3(0,-1,5),Vector3(21,7.7,5),Color("532620"),SKIN,15)
		for s:float in S:
			tube(Vector3(0,-8,9),Vector3(15*s,-7,9),Vector3(26*s,5,1),3.7,.8,Color("c46556"),SKIN)
			tube(Vector3(0,6,7),Vector3(12*s,5,8),Vector3(25*s,4,2),2.6,1.3,Color("a14d3a"),SKIN)

	func _arms(s:float,sister:bool):
		_use("armL" if s>0. else "armR")
		tube(Vector3.ZERO,Vector3(32*s,-123,0),Vector3(42*s,-241,0),77.,59.,blue,WEAVE)
		oval(Vector3.ZERO,Vector3(79,58,76),blue,WEAVE)
		tube(Vector3(29*s,-84,0),Vector3(34*s,-105,0),Vector3(35*s,-119,0),76.,74.,rust if sister else blue.lightened(.15),WEAVE)
		_use("handL" if s>0. else "handR")
		lathe(Vector3.ZERO,[Vector4(-211,37,38,0),Vector4(-169,44,46,0),Vector4(-82,53,59,0),Vector4(-41,61,61,0),Vector4(6,51,48,1)],LINEN,WEAVE,16)
		oval(Vector3.ZERO,Vector3(63,54,62),blue,WEAVE)
		lathe(Vector3.ZERO,[Vector4(-198,44,47,0),Vector4(-191,48,49,0),Vector4(-163,49,52,0),Vector4(-155,45,50,0)],rust,WEAVE,14)
		if fine:
			lathe(Vector3.ZERO,[Vector4(-175,50,53,0),Vector4(-169,50,53,0)],BIRCH,WEAVE,16)
			tube(Vector3(-16,-130,46),Vector3(14,-107,57),Vector3(47,-105,29),4.,1.,Color("c6a572"),WEAVE)
		_use("palmL" if s>0. else "palmR")
		var flesh:=Color("f5ba91") if sister else FLESH
		# Grip runs along Z through a channel centred in a curled hand.
		if s<0. and not sister:
			oval(Vector3(-19,-24,0),Vector3(23,38,43),flesh,SKIN)
			for j in 4:
				var z:=-30.+20.*j
				tube(Vector3(-23,-43,z),Vector3(2,-66,z),Vector3(19,-39,z),10.,9.,flesh,SKIN)
				tube(Vector3(18,-41,z),Vector3(27,-25,z),Vector3(14,-19,z),10.,8.,flesh,SKIN)
			tube(Vector3(-18,-17,30),Vector3(6,7,48),Vector3(20,-25,25),14.,11.,flesh,SKIN)
			return
		oval(Vector3(0,-23,0),Vector3(22,36,41),flesh,SKIN)
		tube(Vector3(-5*s,-9,22),Vector3(-22*s,-15,54),Vector3(-26*s,-40,52),13.,9.,flesh,SKIN)
		for j in 4:
			var z:=30.-20.*j
			var length:float=[51.,57.,52.,41.][j]
			if s>0.:_use("finger"+str(j))
			var start:=Vector3.ZERO if s>0. else Vector3(0,-40,z)
			var end:=start+Vector3(-7*s,-length,(1.5-j)*3.)
			tube(start,start+Vector3(1,-length*.6,0),end,10.,7.,flesh,SKIN,5)
			oval(end,Vector3.ONE*7.15,flesh,SKIN,7)
			if fine:oval(end+Vector3(7*s,5,0),Vector3(1.4,6.,4.),Color("f8c4a6"),SKIN,6)

	func _jacket(sister:bool):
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
			if fine:
				for k in 4:
					var p:=Vector3(s*(16.+k*17.),-71.+12.*k,155.-k*5.)
					strap(p,p+Vector3(7*s,6,0),3.,BIRCH,WEAVE)
			_arms(s,sister)
			_use("chest")
		oval(Vector3(0,265,155),Vector3(24,26,14),rust,WEAVE)

		if sister:
			# A short green shoulder cape, round clasps and contrasting lining.
			lathe(Vector3.ZERO,[Vector4(277,221,154,0),Vector4(293,225,156,0),Vector4(359,238,153,-2),
				Vector4(398,204,141,0),Vector4(430,119,98,0),Vector4(454,78,86,0)],rust,WEAVE,28)
			lathe(Vector3.ZERO,[Vector4(279,223,156,0),Vector4(292,228,158,0)],LINEN,WEAVE,28)
			for s:float in S:
				oval(Vector3(52*s,357,148),Vector3(14,13,9),BRASS,METAL24)
				tube(Vector3(51*s,355,153),Vector3(29*s,327,180),Vector3(0,326,172),4.,4.,TRIM24,WEAVE)
			for j in 5:
				oval(Vector3(0,79+j*36,126),Vector3(9,8,9),TRIM24,METAL24,8)
		else:
			# Linen drawstring and a toggle seam down the oilskin.
			for k in 3:
				var y:=88.+64.*k
				strap(Vector3(-18,y,129),Vector3(18,y,129),7.,BRASS,SUEDE)
				oval(Vector3(-18,y,130),Vector3(7,8,7),LINEN,WEAVE,8)
				oval(Vector3(18,y,129),Vector3(7,8,7),LINEN,WEAVE,8)
			for s:float in S:
				strap(Vector3(13*s,250,137),Vector3(24*s,182,146),4.,LINEN,WEAVE)
				oval(Vector3(24*s,179,145),Vector3(7,10,6),TRIM24,SUEDE,8)
			oval(Vector3(-121,0,99),Vector3(55,62,37),BELT,SUEDE,16)
			oval(Vector3(-123,14,121),Vector3(53,35,20),Color("ac653a"),SUEDE,14)
			oval(Vector3(-120,5,141),Vector3(10,10,6),BRASS,METAL24,9)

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

	# A recognisable silhouette still follows all major pivots out on the water.
	# No individual stitches, fingers, locks, or facial details past 14 metres.
	func _silhouette(sister:bool):
		_use("feet")
		for s:float in S:
			lathe(Vector3(97*s,0,0),[Vector4(0,74,129,38),Vector4(83,69,101,25),
				Vector4(325,82,91,0),Vector4(755,81,87,0)],BELT,SUEDE,10)
		_use("chest")
		lathe(Vector3.ZERO,[Vector4(-121,213,161,0),Vector4(32,164,124,0),
			Vector4(362,202,127,0),Vector4(437,79,66,0),Vector4(542,54,62,0)],blue,WEAVE,14)
		if sister:lathe(Vector3.ZERO,[Vector4(276,219,151,0),Vector4(367,226,151,0),Vector4(447,79,81,0)],rust,WEAVE,14)
		lathe(Vector3.ZERO,[Vector4(8,177,132,0),Vector4(61,174,131,0)],BELT,SUEDE,12)
		for s:float in S:
			_use("armL" if s>0 else "armR")
			tube(Vector3.ZERO,Vector3(27*s,-116,0),Vector3(42*s,-245,0),81.,57.,blue,WEAVE,7)
			oval(Vector3.ZERO,Vector3(79,59,75),blue,WEAVE,8)
			_use("handL" if s>0 else "handR")
			lathe(Vector3.ZERO,[Vector4(-206,41,44,0),Vector4(-40,62,61,0),Vector4(32,49,52,0)],LINEN,WEAVE,10)
			_use("palmL" if s>0 else "palmR")
			oval(Vector3(0,-29,0),Vector3(28,52,43),FLESH,SKIN,8)
		_use("head")
		oval(Vector3(0,111,0),Vector3(103,121,109),FLESH,SKIN,12)
		oval(Vector3(0,106,-67),Vector3(112,119,77),LOCK,HAIR,10)
		lathe(Vector3.ZERO,[Vector4(142,122,139,-13),Vector4(212,124,139,-18),Vector4(272,79,101,-52),Vector4(279,2,2,-73)],rust,WEAVE,14)
		lathe(Vector3.ZERO,[Vector4(160,126,143,-12),Vector4(181,126,142,-12)],LINEN,WEAVE,14)

	func carve(source:Skin,part:String,level:int)->ArrayMesh:
		skin=source
		var key:=part+str(0 if not level else 2 if level==3 else 1)
		if outfits.has(key):return outfits[key]
		if part=="Reel":
			outfits[key]=reel_form()
			return outfits[key]
		if part in ["SecondSwallow","FirstSwallow"]:
			_use("chest")
			offset24=Vector3(88,253,143)
			scale24=Vector3(.57,.57,.57)
			if part=="FirstSwallow":rust=SKY
			bird()
		elif part=="Dowel":
			_use("palmR")
			strap(Vector3(0,-32,-78),Vector3(0,-32,121),11.,BIRCH,SUEDE)
			# In the carrying hand local +Z is up and -Y points out.
			bind=bind*Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3(0,-.032,.137))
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
			if level==0:_silhouette(sister)
			else:
				_jacket(sister)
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
	_far=false
	actor=Node3D.new()
	actor.name="Lenka"
	parent.add_child(actor)
	actor.global_position=Vector3(SPOT.x,w.scenery.elevation(SPOT),SPOT.y)
	_rig=_skeleton(actor)
	var binding:=Skin.new()
	_binding=binding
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
		_child_coat=_dress(_sister,"Lookout",_coat.skin)
		if _far:_child_coat.mesh=Carver.new().carve(_binding,"Lookout",0)
		_badge=_dress(_sister,"FirstSwallow",_coat.skin)
	_badge.visible=result==2

func pair(raised:bool):
	_paired=raised
	if is_instance_valid(_brooch):_brooch.visible=raised

# Clock belongs to the line and remains independent of system speech.
func begin_line():
	_cue=0.

func _window(t:float,a:float,b:float,c:float,d:float)->float:
	return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))

func _turn(rig:Skeleton3D,i:int,x:float,y:=0.,z:=0.):
	rig.set_bone_pose_rotation(i,Quaternion.from_euler(Vector3(x,y,z)))

func _expression(rig:Skeleton3D,t:float,speech:float,alert:float,warm:float):
	var blink:=smoothstep(0.,.092,absf(fposmod(t,3.71)-1.65))
	rig.set_bone_pose_scale(3,Vector3(1.,maxf(.055,blink*(1.+.09*alert-.16*warm)),1.))
	rig.set_bone_pose_position(15,Vector3.UP*(.132+.006*alert+.0017*sin(t*4.)))
	_turn(rig,15,0.,0.,-.041*alert+.019*sin(t*2.6))
	var word:=speech*(.5+.5*sin(14.*t+sin(4.5*t)))*smoothstep(-.8,-.18,sin(2.5*t))
	rig.set_bone_pose_scale(4,Vector3(.94-.18*word+.18*warm,.4+word*1.1+.15*warm,1.))

# The left hand is the counting hand. Keep the elbow below the line of
# sight and solve the two segments at fixed length. The same pose always
# reaches the same wrist independently of display and frame rate.
func _reach(rig:Skeleton3D,wrist:Vector3,pole:Vector3,along:Vector3,thumb:Vector3):
	var base:=REST[7]*.001
	var delta:=wrist-base
	var axis:=delta.normalized()
	var reach:=clampf(delta.length(),.08,.437)
	var upper:float=REST[8].length()*.001
	const FOREARM=.199
	var back:=(upper*upper-FOREARM*FOREARM+reach*reach)/(2.*reach)
	var elbow:Vector3=axis*back+pole.slide(axis).normalized()*sqrt(maxf(.0,upper*upper-back*back))
	var arm:=Quaternion((REST[8] as Vector3).normalized(),elbow.normalized())
	var fore:=Quaternion(Vector3.DOWN,(axis*reach-elbow).normalized())
	var line:=along.normalized()
	var z:=thumb.slide(line).normalized()
	var palm:=Basis(z.cross(line),-line,z).orthonormalized().get_rotation_quaternion()
	rig.set_bone_pose_rotation(7,arm)
	rig.set_bone_pose_rotation(8,arm.inverse()*fore)
	rig.set_bone_pose_rotation(10,fore.inverse()*palm)

func _count(rig:Skeleton3D,cue:float,gesture:float,point:float):
	for i in 4:
		var loose:=.10+.067*i
		var bend:=lerpf(loose,-.01 if not i else 1.37,point)
		var k:=smoothstep(1.84+i*.241,2.025+i*.241,cue)
		var curl:=lerpf(bend,lerpf(1.37,-.04,k),gesture)
		_turn(rig,11+i,(float(i)-1.5)*.055*gesture,0.,-curl)

func _lookout(t:float,cue:float,home:float):
	var search:=_window(cue,0.,.50,.86,1.42)
	var point:=_window(cue,.73,1.26,1.7,2.40)
	var brother:=_window(cue,1.85,2.49,3.03,3.86)
	var wing:=_window(cue,2.78,3.30,3.77,4.16) if _paired else 0.
	var wave:=_window(cue,4.07,4.83,5.38,6.09)
	var sea:=maxf(point,home)
	var yaw:=-.25-.32*search-.37*sea-.55*brother
	_expression(_sister,t+.45,point+wave,search+.85*point,brother+home)
	_turn(_sister,1,.018*sin(t*2.9),yaw*.36,.033*sin(2.7*t)-.06*point)
	_turn(_sister,2,-.05-.15*search+.11*sea+.04*sin(2.9*t),yaw*.64,.07*sin(3.*t)-.11*brother)
	# Her right forearm, nearest the water, rises with the open palm.
	_turn(_sister,5,-.17-.71*point,.0,-.11-.25*point)
	_turn(_sister,6,-.46-.14*brother-.37*point)
	var pose:=Vector3(.25,.056,.204)
	var dir:=Vector3(.02,-.44,.90)
	var thumb:=Vector3(.04,.91,.45)
	var high:=search+wave
	pose=pose.lerp(Vector3(.223,.612,.17),high)
	dir=dir.lerp(Vector3(-.87,.32,.28),search).lerp(Vector3(.34*sin(7.*t),1.,.27),wave)
	thumb=thumb.lerp(Vector3(0,.75,-.68),search).lerp(Vector3(-1,.02,.08),wave)
	pose=pose.lerp(Vector3(.208,.409,.421),sea)
	dir=dir.lerp(Vector3(-.21,.11,1.),sea)
	pose=pose.lerp(Vector3(.156,.246,.218),wing)
	dir=dir.lerp(Vector3(-.89,.16,-.40),wing)
	_reach(_sister,pose,Vector3(.72,-.83,.05+1.11*wing),dir,thumb)
	_count(_sister,cue,0.,sea)

func tick(dt:float,hero:Vector2,talking:bool,repair:int,found:bool,delivered:=false):
	if not is_instance_valid(actor) or actor.is_queued_for_deletion():return
	var local:=hero-SPOT
	var d:=local.length_squared()
	actor.visible=talking or d<42.*42.
	if _rise:nina.visible=actor.visible
	if not actor.visible:return
	var low:bool=not talking and d>(11.*11. if _far else 14.*14.)
	if _far!=low:
		_far=low
		var lod:=0 if low else _level
		_coat.mesh=Carver.new().carve(_binding,"Deckhand",lod)
		if _rise:_child_coat.mesh=Carver.new().carve(_binding,"Lookout",lod)
	if _speaking!=talking or delivered!=_delivered:
		_cue=0.
		_speaking=talking
		_delivered=delivered
	_elapsed+=dt
	if dt>0. and not talking and _elapsed<(.12 if d>15.*15. else .028):return
	dt=minf(_elapsed,.18)
	_elapsed=0.
	_phase+=dt
	_cue+=dt
	_voice=move_toward(_voice,float(talking),dt*3.7)
	var t:=_phase
	var cue:=fposmod(_cue,6.23)
	var gift:=_window(cue,3.75,4.15,4.98,5.55) if delivered else 0.
	if _rise:_lookout(t,cue,gift)
	var gaze:=clampf(atan2(local.x,local.y),-.77,.77) if d<24. else -.66
	var sister:=_window(cue,.37,1.0,1.36,1.98) if _rise else 0.
	var count:=_window(cue,1.36,1.91,2.61,3.16) if _rise else 0.
	var response:=_window(cue,2.84,3.26,3.72,4.18) if _rise else _voice
	var look:=lerpf(gaze,-.04,_voice)
	look=lerpf(lerpf(look,.89,sister),-.83,gift)
	var show:=.5+.5*sin(t*2.1)
	var call:=_voice*(.7+.3*show)
	var lift:=call if not _paired else .47+.5*call
	_turn(_rig,1,.026*sin(t*2.3),look*.32,.031*sin(t*1.7))
	_turn(_rig,2,.085-.16*_voice+.05*sin(t*3.9)+.17*gift+.18*count,look*.68+.18*count,.05*sin(2.6*t))
	_expression(_rig,t,_voice*(1.-sister),count+sister,.74 if _rise else .12)
	# The dowel rests in the curved fingers. Carry its axis with the forearm.
	var elbow:=-.16-.54*lift
	if _rise==2:
		_turn(_rig,5,-.13,0.,-.11)
		_turn(_rig,6,-.42-.29*show)
	else:
		_turn(_rig,5,elbow,.08,-.09)
		_turn(_rig,6,-1.42-elbow-.19*lift,.07+.11*show,.08*sin(t*3.5))
	_turn(_rig,9,0.,0.,.18*sin(t*2.6))
	_touch=move_toward(_touch,response if _paired else 0.,dt*4.5)
	var sleeve:=response if found and repair and not _paired else 0.
	var wrist:=Vector3(.25,.029,.172+.058*show)
	var dir:=Vector3(-.15,-.58,.81)
	var thumb:=Vector3(.07,.83,.56)
	wrist=wrist.lerp(Vector3(.34,.447,.251),count)
	dir=dir.lerp(Vector3(.15,.96,.28),count)
	thumb=thumb.lerp(Vector3(-1.,.1,.08),count)
	wrist=wrist.lerp(Vector3(.528,.265,.163),sleeve)
	dir=dir.lerp(Vector3(.9,.15,.25),sleeve)
	wrist=wrist.lerp(Vector3(.162,.245,.219),_touch)
	dir=dir.lerp(Vector3(-.94,.13,-.41),_touch)
	wrist=wrist.lerp(Vector3(.074,.343,.407),gift)
	dir=dir.lerp(Vector3(-.5,-.16,.85),gift)
	_reach(_rig,wrist,Vector3(.63,-1.,.07+1.40*_touch),dir,thumb)
	_count(_rig,cue,count,gift)
