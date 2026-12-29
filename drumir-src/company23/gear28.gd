extends RefCounted
## One skinned surface replaces each head badge. Work in the same local
## millimetres as the face workshop. Both skeletons look along local +Z,
## even though the actor carrying the gnoll is turned through half a turn.
const FIBRE=preload("res://sculpt24/fibre.gdshader")
const Voices=preload("res://company23/voices.gd")
const NAME:=&"TrailGear28"
static var clothes:={}
static var fabric:={}

class Kit extends MeshInstance3D:
	var trade:int
	var wardrobe
	var source:MeshInstance3D

	func _enter_tree():
		add_to_group(&"sculpt24")

	func refit_sculpt24():
		refit(get_tree().get_meta(&"sculpt24",1))

	func refit(level:int):
		# The gnoll gains three facial joints on High. Follow the currently
		# installed skin without assigning extra bones to any other archer.
		skin=source.skin
		mesh=wardrobe.cut(skin,trade,level)
		material_override=wardrobe.finish_for(level)

func dress(n,i:int,quality:int)->MeshInstance3D:
	if i not in [0,1]:return null
	var source:MeshInstance3D=n._parts[0] if i else n._attire24
	var rig:Node=source.get_parent()
	var kit:Kit=rig.get_node_or_null(NodePath(String(NAME)))
	if not kit:
		kit=Kit.new()
		kit.name=NAME
		kit.trade=i
		kit.wardrobe=self
		kit.source=source
		kit.transform=source.transform
		kit.skeleton=source.skeleton
		rig.add_child(kit)
		if i==1:
			# The crossbow has its own joint under the hand. Stow it as for
			# a rider. Never shrink the grip that carries the stick of chalk.
			n._rig.set_bone_pose_scale(n._sword,Vector3.ONE*.0001)
			# Mark this instance, never the shared imported harness or skin.
			# Dress can occur after an Ultra archer is already fully fitted.
			source.set_meta(&"guide34",true)
			n.sculpt24.actor(n,quality)
	kit.refit(quality)
	return kit

func finish_for(level:int)->Material:
	if not fabric.has(level):
		if level<2:
			var mat:=StandardMaterial3D.new()
			mat.vertex_color_use_as_albedo=true
			mat.roughness=.74
			mat.metallic=.09
			mat.cull_mode=BaseMaterial3D.CULL_DISABLED
			fabric[level]=mat
		else:
			var mat:=ShaderMaterial.new()
			mat.shader=FIBRE
			mat.set_shader_parameter("precise",level==3)
			fabric[level]=mat
	return fabric[level]

func cut(source:Skin,i:int,level:int)->ArrayMesh:
	var key:=i*4+level
	if not clothes.has(key):
		var maker:=Maker.new()
		maker.skin=source
		maker.level=level
		maker.fine=level==3
		if i==0:maker.foreman()
		else:maker.guide()
		var result:=maker.final_mesh()
		result.surface_set_name(0,"PitProps" if i==0 else "Waymark")
		clothes[key]=result
	return clothes[key]

class Maker extends "res://sculpt24/atelier.gd":
	const OCHRE:=Color("d57524")
	const ASH:=Color("e2ad62")
	const TANNED:=Color("9d4826")
	const JADE:=Color("109988")
	const DEEP:=Color("0c4851")
	const IVORY:=Color("fff1cb")
	const GILT:=Color("ffd181")
	var level:int

	# A revolved profile can lean across the pack or face forward as a lens.
	func turn(a:Vector3,b:Vector3,rows:Array,c:Color,slot:int,facets:=12):
		var sides:=maxi(6,roundi(facets*[.4,.51,.75,1.][level]))
		var previous:=bind
		var axis:=a.direction_to(b)
		var rot:=Basis(Quaternion(Y,axis))
		bind=previous*Transform3D(rot,a*.001)
		var rings:=[]
		for row in rows:
			rings.append(Vector4(row.x,row.y,row.y,0))
		lathe(Vector3.ZERO,rings,c,slot,sides if fine else ceili(sides/.66))
		bind=previous

	func rod(a:Vector3,b:Vector3,r:float,c:Color,slot:int,n:=12):
		var length:=a.distance_to(b)
		var bevel:=minf(r*.12,length*.25)
		if level<=1:
			turn(a,b,[Vector2(0,1),Vector2(.1,r),Vector2(length,r),
				Vector2(length+.1,1)],c,slot,n)
			return
		turn(a,b,[Vector2(0,1),Vector2(.1,r*.93),Vector2(bevel,r),
			Vector2(length-bevel,r),Vector2(length,r*.92),
			Vector2(length+.1,1)],c,slot,n)

	func foreman():
		_use("head")
		# Riveted brim over the brow, leather crown and lantern cage. The
		# lens reflects existing world light without adding another lamp.
		var h:=187. if level<2 else 209.
		var cap:=Vector3(0,h,-8)
		lathe(cap,[Vector4(0,157,184,0),Vector4(24,160,184,0),
			Vector4(72,145,157,0),Vector4(125,110,121,-5),
			Vector4(152,55,61,-11),Vector4(154,1,1,-11)],OCHRE,SUEDE,16+level*5)
		lathe(cap,[Vector4(-13,142,159,2),Vector4(-10,189,230,21),
			Vector4(1,191,230,21),Vector4(8,164,188,0),Vector4(51,163,187,0),
			Vector4(56,152,177,0)],IRON,METAL24,18+level*5)
		lathe(cap,[Vector4(-10,190,230,21),Vector4(-4,193,232,21),
			Vector4(3,190,231,21)],BRASS,METAL24,18+level*5)
		var lamp:=cap+Vector3(0,86,151)
		turn(lamp,lamp+Z,[Vector2(-19,76),Vector2(19,87),Vector2(94,89),
			Vector2(97,74)],SHADOW,SUEDE,26)
		turn(lamp,lamp+Z,[Vector2(73,91),Vector2(82,96),Vector2(100,96),
			Vector2(109,86),Vector2(109,69),Vector2(97,63)],BRASS,METAL24,28)
		turn(lamp,lamp+Z,[Vector2(101,76),Vector2(119,56),Vector2(128,1)],Voices.COLORS[0],EYE,24)
		oval(lamp+Z*119,Vector3(38,38,12),Color("fff8ce"),EYE,14)
		if level:
			tube(cap+Vector3(0,73,-156),cap+Vector3(0,241,-47),lamp,14,16,BRASS,METAL24,13)
			for s:float in S:
				var stud:=cap+Vector3(s*162,27,0)
				oval(stud,Vector3(15,26,26),BRASS,METAL24,12)
				tube(stud,cap+Vector3(202*s,67,153),lamp+Vector3(s*85,3,33),15,21,TANNED,SUEDE)
				if level>=2:
					for k in 6:
						var p:=cap+Vector3(164*s*sin(.55+k*.43),26,187*cos(.55+k*.43))
						oval(p,Vector3.ONE*7,GILT,METAL24,7)
					tube(lamp+Vector3(s*25,-73,109),lamp+Vector3(s*33,0,161),
						lamp+Vector3(s*25,73,109),4,4,IRON,METAL24,10)
		_use("body")
		# Staggered mine braces in a waxed hide carrier. The hooks rise
		# above one shoulder, leaving the other side clear of the lamp.
		lathe(Vector3.ZERO,[Vector4(437,171,156,-12),Vector4(476,200,189,-9),
			Vector4(530,171,162,-14),Vector4(564,128,121,-12)],BELT,SUEDE,18)
		var back:=Vector3(0,233,-266)
		lathe(back,[Vector4(-256,114,55,32),Vector4(-224,173,110,12),
			Vector4(70,187,116,8),Vector4(165,188,103,4),Vector4(178,152,66,8)],TANNED,SUEDE,19)
		for j in 3:
			var s:=float(j-1)
			var a:=back+Vector3(104*s-126,-369+44*j,-134)
			var b:=back+Vector3(123*s+213,573+51*j,-23)
			var d:=a.direction_to(b)
			var pine:Color=[Color("b26635"),ASH,Color("c97b39")][j]
			rod(a,b,49,pine,SUEDE,14)
			rod(b-d*135,b+d*11,55,IRON,METAL24,14)
			rod(b-d*115,b-d*88,58,BRASS,METAL24,14)
			rod(a-d*16,a+d*83,54,IRON,METAL24,14)
			if level:
				var hook:=b+Vector3(58,74,3)
				var end:=b+Vector3(105,16,0)
				tube(b-d*39,hook+Y*38,end,36,19,IRON,METAL24,9)
				oval(end,Vector3.ONE*19,BRASS,METAL24,9)
				rod(a+d*73,a+d*95,56,BRASS,METAL24,13)
				if level>=2:
					for k in 2:
						var p:=a.lerp(b,.11+k*.59)+Vector3(-19,0,-41)
						tube(p,p+d*86+Vector3(19,0,-8),p+d*191,3,2,pine.darkened(.45),SUEDE)
					oval(b-d*49-Z*53,Vector3(11,11,8),GILT,METAL24,9)
		for sign_y:float in S:
			var p:=back+Vector3(9+sign_y*50,sign_y*138,-74+sign_y*14)
			lathe(p,[Vector4(-30,163,88,0),Vector4(-26,207,117,0),
				Vector4(21,207,117,0),Vector4(27,178,91,0)],BELT,SUEDE,24)
			oval(p-Z*117,Vector3(42,31,9),BRASS,METAL24,12)
			if level>=2:
				oval(p-Z*125,Vector3(21,12,8),IRON,METAL24,10)
				for k in 2:
					var v:=p+Y*(34*k-18)
					tube(v+Vector3(-179,0,-54),v-Z*181,v+Vector3(179,0,-54),4,4,ASH,WEAVE,12)
		# The release loop and its hanging ends sit behind the poles,
		# accessible from one side of the upper buckle.
		if level:
			var start:=back+Vector3(-117,90,-131)
			var end:=back+Vector3(-176,-83,-166)
			tube(start,start+Vector3(-213,12,-95),end,11,11,ASH,WEAVE,11)
			tube(end,end+Vector3(60,106,68),start,11,11,ASH,WEAVE,10)
			oval(start,Vector3(21,27,17),BRASS,METAL24,11)
			if level>=2:
				tube(end,end+Vector3(-16,-19,-22),end-Y*87,12,8,ASH,WEAVE)
				tube(end,end+Vector3(17,-19,-22),end+Vector3(23,-47,-13),11,9,ASH,WEAVE)
		# Broad coloured apron, brass buckles and a pair of steel wedges.
		var o:=Vector3(0,208,156)
		lathe(o,[Vector4(-146,122,34,0),Vector4(-107,152,53,0),
			Vector4(94,157,64,0),Vector4(134,117,43,0)],OCHRE,SUEDE,18)
		for s:float in S:
			var p:=o+Vector3(103*s,83,47)
			tube(Vector3(156*s,481,66),Vector3(141*s,416,239),p,23,20,BELT,SUEDE,8)
			oval(p+Z*7,Vector3(28,27,16),BRASS,METAL24,10)
			if level:
				var pin:=o+Vector3(s*31,-44,67)
				rod(pin-Y*59,pin+Y*81,17,IRON,METAL24)
				rod(pin+Y*58,pin+Y*85,22,BRASS,METAL24)
		if level:
			tube(o+Vector3(-121,-62,39),o+Vector3(0,-48,118),o+Vector3(121,-62,39),25,25,TANNED,SUEDE,9)
			for s:float in S:
				var p:=o+Vector3(117*s,111,30)
				tube(p,p+Vector3(50*s,-126,14),o+Vector3(s*103,-116,45),5,6,ASH,WEAVE,12)
		# Both hands are free for the wire and the missing tooth. Cover
		# the pale original mitten under the darker jointed fingers.
		if level>=2:
			for s:float in S:
				_use("handL" if s>0 else "handR")
				var p:=Vector3(s*22,-229,123)
				oval(p,Vector3(67,77,78),BELT.darkened(.22),SUEDE,15)
				oval(p+Vector3(0,56,-36),Vector3(79,35,67),TANNED,SUEDE,14)
				if fine:
					for k in 3:
						oval(p+Vector3(66*s,43,-35*k+12),Vector3.ONE*8,GILT,METAL24,7)

	func guide():
		_use("handslot.r")
		# The tip stays 178 mm from the grip through every gesture.
		turn(Vector3.ZERO,Y,[Vector2(-83,1),Vector2(-83,19),Vector2(128,23),
			Vector2(165,18),Vector2(178,8),Vector2(178,1)],IVORY,WEAVE,14)
		rod(Y*55,Y*101,25,JADE,WEAVE)
		if level:rod(Y*89,Y*103,26,GILT,METAL24)
		_use("head")
		# A bound strip on the brow, clear of the mobile ears and jaw.
		var brow:=Vector3(0,250,222 if level>=2 else 252)
		for s:float in S:
			tube(brow,Vector3(192*s,272,236),Vector3(166*s,214,-11),25,22,JADE,WEAVE,11)
			if level:tube(brow+Y*25,Vector3(203*s,293,233),Vector3(166*s,231,-11),6,4,IVORY,WEAVE,11)
		oval(brow+Z*16,Vector3(35,42,18),GILT,METAL24,14)
		oval(brow+Z*26,Vector3(23,30,18),DEEP,EYE,11)
		_use("chest")
		# The original archer carries a leather tube. Fit three tight
		# rolls over the shafts, with exposed spiral ends above the lip.
		var a:=Vector3(56,-323,-214)
		var b:=Vector3(246,139,-269)
		var rim:=Vector3(354,398,-288)
		var axis:=b.direction_to(rim)
		rod(a,b,114,DEEP,SUEDE,18)
		for j in 3:
			var start:=b+Vector3((j-1)*79,0,35 if j==1 else -35)
			var tip:=Vector3(335+74*j,588+32*j,-244 if j==1 else -313)
			var d:=start.direction_to(tip)
			var roll:=tip+Y*43
			rod(start,roll,75,IVORY.darkened(.06*j),WEAVE,16)
			if level:
				rod(roll,roll+d*5,45,ASH,SUEDE,12)
				rod(roll+d*5,roll+d*7,33,IVORY,WEAVE,10)
				rod(roll+d*7,roll+d*8,15,SHADOW,SUEDE,9)
		var base:=b-axis*69
		turn(base,rim,[Vector2(-24,138),Vector2(0,171),Vector2(341,175),
			Vector2(359,161)],JADE,WEAVE,24)
		rod(a-axis*24,a+axis*27,127,BRASS,METAL24,19)
		rod(rim-axis*54,rim+axis*8,186,BELT,SUEDE,24)
		if level:
			rod(rim-axis*15,rim+axis*15,190,GILT,METAL24,24)
			rod(base+axis*7,base+axis*29,176,BRASS,METAL24,21)
			if level>=2:
				for s:float in S:
					var v:=rim+Vector3(153*s,-46-71*s,0)
					oval(v,Vector3(31,35,31),BRASS,METAL24,11)
					var f:=base.lerp(rim,.51)
					var u:=Vector3(.92,-.38,0)
					for side:float in S:
						var knot:=f+Vector3(0,0,s*179)
						var edge:=knot+u*(74*side)-Z*19*s
						tube(knot+axis*63,knot+u*(37*side),edge-axis*16,9,9,IVORY,WEAVE,7)
						tube(knot-axis*91,knot+u*(37*side)-axis*62,edge-axis*16,7,7,GILT,WEAVE,7)
						if fine and side>0:oval(knot+axis*87,Vector3.ONE*11,GILT,METAL24,9)
		# Layered neck wrap dropping to a triangular bib with a bright fork
		# marking. Keep the two loose tails on the unarmoured side.
		lathe(Vector3.ZERO,[Vector4(-35,163,186,81),Vector4(31,261,236,63),
			Vector4(107,273,255,36),Vector4(183,218,229,4)],DEEP,WEAVE,18+2*level)
		for s:float in S:
			var neck:=Vector3(140*s,173,128)
			tube(neck,Vector3(250*s,67,305),Vector3(0,-18,302),58,65,JADE,WEAVE,11)
			if level:
				tube(neck+Y*21,Vector3(229*s,162,340),Vector3(0,57,308),35,38,JADE.lightened(.16),WEAVE,10)
				tube(neck+Y*35,Vector3(222*s,182,368),Vector3(0,72,343),8,8,IVORY,WEAVE,11)
		var o:=Vector3(0,-107,294)
		lathe(o,[Vector4(-156,9,6,-56),Vector4(-101,73,31,-11),
			Vector4(17,145,54,-8),Vector4(109,144,63,0)],JADE,WEAVE,18)
		for s:float in S:
			var p:=o+Vector3(74*s,-41,37)
			tube(p,o+Vector3(37*s,5,55),o+Vector3(0,44,55),14,15,IVORY,WEAVE,6)
			if level:tube(p-Y*35-Z*11,o+Vector3(37*s,-31,47),o+Vector3(0,4,49),6,7,GILT,WEAVE,7)
		oval(o+Vector3(0,82,63),Vector3(33,34,12),BRASS,METAL24,12)
		# A split sash on the back flank. Make the cloth broad at its knot
		# and taper each edge independently, leaving the tail and legs free.
		for j in 2:
			var end:=Vector3(-368+103*j,-432+141*j,-488-54*j)
			var p:=Vector3(-151,149,-183)
			var q:=Vector3(-326+117*j,54,-548-37*j)
			tube(p,q,end,77,43,JADE if j==0 else DEEP,WEAVE,12,.34)
			if level:
				for s:float in S:
					var ta:=p+Vector3(s*52,0,0)
					var tb:=q+Vector3(s*55,0,-17)
					tube(ta,tb,end+Vector3(s*33,0,-7),6,4,IVORY,WEAVE,12)
			oval(end,Vector3(39,14,21),GILT if j==0 else IVORY,METAL24,11)
			if level>=2:
				for k in 5:
					var tip:=end+Vector3(k*14-28,-7,0)
					tube(tip,tip-Y*(40+3*k),tip+Vector3(3*k-6,-65-10*sin(k),-28),
						7,4,JADE if j==0 else DEEP,WEAVE,5)
