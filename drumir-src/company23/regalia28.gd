extends "res://company23/gear28.gd"
## Marching equipment. Only the three recruited specialists trade their
## town tools for field gear. Keep the imported outfits intact for passers-by.
static var coats:={}

class FieldKit extends Kit:
	var town:ArrayMesh

	func refit(level:int):
		super.refit(level)
		source.mesh=wardrobe.field_coat(town,skin,trade,level)

func dress(n,i:int,quality:int)->MeshInstance3D:
	if i<2 or i>4:return null
	var source:MeshInstance3D=n._attire24
	var rig:=source.get_parent()
	var kit:FieldKit=rig.get_node_or_null(NodePath(String(NAME)))
	if not kit:
		kit=FieldKit.new()
		kit.name=NAME
		kit.trade=i
		kit.wardrobe=self
		kit.source=source
		kit.town=n.sculpt24.original if n.sculpt24.original else source.mesh
		kit.transform=source.transform
		kit.skeleton=source.skeleton
		rig.add_child(kit)
	kit.refit(quality)
	return kit

func refresh(n,i:int,quality:int)->MeshInstance3D:
	return dress(n,i,quality)

# The original short blend lets knees through in a low stance. Reweight the
# cloth below the belt in this private copy. Blend between legs across the
# centre seam, with less movement at the back where the cloak hangs loose.
func drape(a:Array,skin:Skin,i:int):
	var slots:={}
	for j in skin.get_bind_count():slots[skin.get_bind_name(j)]=j
	var hips:int=slots[&"hips"]
	var rest:=skin.get_bind_pose(hips)
	var joints:PackedInt32Array=a[Mesh.ARRAY_BONES]
	var weights:PackedFloat32Array=a[Mesh.ARRAY_WEIGHTS]
	var pos:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
	for j in pos.size():
		var k:=j*4
		if i==3 and (joints[k]==slots[&"shinR"] or joints[k]==slots[&"shinL"]):
			var t:=skin.get_bind_pose(joints[k])
			var v:=t*pos[j]
			var r:=lerpf(.65,1.,smoothstep(.16,.28,-v.y))
			pos[j]=t.affine_inverse()*(v*Vector3(r,1.,r))
			continue
		if joints[k]==slots[&"thighR"] or joints[k]==slots[&"thighL"]:
			# Taper the upper part of the breeches where they sit under
			# the belt. The knees retain their full volume under short hems.
			var t:Transform3D=skin.get_bind_pose(joints[k])
			var v:=t*pos[j]
			var r:=.52 if i==3 else lerpf(.46,1.,smoothstep(.125,.27,-v.y))
			pos[j]=t.affine_inverse()*(v*Vector3(r,1.,r))
			continue
		if joints[k]!=hips:continue
		var p:=rest*pos[j]
		if p.y>-.02:continue
		var cape:=i!=2 and p.z<-.18
		var side:=smoothstep(-.092,.092,p.x)
		var blend:=smoothstep(.015,.21,-p.y) * (.24 if cape else 1.)
		var shin:=smoothstep(.45,.72,-p.y) if not cape else 0.
		joints[k+1]=slots[&"thighR"]
		joints[k+2]=slots[&"thighL"]
		weights[k]=1.-blend
		weights[k+1]=blend*(1.-side)*(1.-shin)
		weights[k+2]=blend*side*(1.-shin)
		if shin>0.:
			joints[k]=slots[&"shinR"]
			joints[k+3]=slots[&"shinL"]
			weights[k]=(1.-side)*shin
			weights[k+3]=side*shin
	a[Mesh.ARRAY_VERTEX]=pos
	a[Mesh.ARRAY_BONES]=joints
	a[Mesh.ARRAY_WEIGHTS]=weights

func field_coat(town:ArrayMesh,skin:Skin,i:int,level:int)->ArrayMesh:
	# Imported town tools share a joint with the forearm. Replace the entire
	# sleeve at that seam instead of squashing the elbow or drawing both tools.
	var key:=i*2+int(level>=2)
	if coats.has(key):return coats[key]
	var coat:=ArrayMesh.new()
	var remove:=[]
	for j in skin.get_bind_count():
		var bone:=skin.get_bind_name(j)
		if (level>=2 and bone==&"head") or (i!=4 and bone==&"handR") or (i==3 and bone==&"handL"):remove.append(j)
	for k in town.get_surface_count():
		var a:=town.surface_get_arrays(k)
		var faces:PackedInt32Array=a[Mesh.ARRAY_INDEX]
		var joints:PackedInt32Array=a[Mesh.ARRAY_BONES]
		var keep:=PackedInt32Array()
		for j in range(0,faces.size(),3):
			if joints[4*faces[j]] in remove:continue
			keep.append(faces[j])
			keep.append(faces[j+1])
			keep.append(faces[j+2])
		a[Mesh.ARRAY_INDEX]=keep
		drape(a,skin,i)
		coat.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
		coat.surface_set_name(k,town.surface_get_name(k))
		coat.surface_set_material(k,town.surface_get_material(k))
	coats[key]=coat
	return coat

func cut(source:Skin,i:int,level:int)->ArrayMesh:
	var key:=i*4+level
	if not clothes.has(key):
		var maker:=Artisan.new()
		maker.skin=source
		maker.level=level
		maker.fine=level==3
		match i:
			2:maker.smith()
			3:maker.priest()
			4:maker.drummer()
		var result:=maker.final_mesh()
		result.surface_set_name(0,["Hammer","Bandages","Drum"][i-2])
		clothes[key]=result
	return clothes[key]

class Artisan extends Maker:
	const R:=Vector3(-22,-229,123)
	const L:=Vector3(22,-229,123)
	const DRUM:=Vector3(0,85,333)
	const BEAT:=Vector3(0,-243,167)
	const CRIMSON:=Color("b73524")
	const SKY:=Color("4397c9")
	const PLUM:=Color("793d88")

	const SCARLET:=Color("e45330")
	const CHERRY:=Color("86281d")
	const SLATE:=Color("293343")
	const BLUE:=Color("16548c")
	const WINE:=Color("51214c")
	const LILAC:=Color("d77edc")
	const CREAM:=Color("ffecbb")
	const HONEY:=Color("d7986a")

	# Thin fittings use two rings even on Ultra. Save bevels for the shapes
	# visible at game distance, such as the hammer's face and the drumheads.
	func band(p:Vector3,d:Vector3,r:float,h:float,c:Color,slot:=METAL24,n:=16):
		turn(p,p+d,[Vector2(-h*.5,r),Vector2(h*.5,r)],c,slot,n)

	# Removable sleeves finish in a rolled cuff. Short fingers wrap around
	# the actual tool axis, including when the sticks tilt out of the palm.
	func sleeve(s:float,cloth:Color):
		_use("handR" if s<0 else "handL")
		var p:=R if s<0 else L
		var u:=p.normalized()
		turn(Vector3.ZERO,p,[Vector2(-53,5),Vector2(-34,59),Vector2(25,85),
			Vector2(101,77),Vector2(180,59),Vector2(224,51)],cloth,WEAVE,17)
		band(u*85,p,83,21,GILT)
		turn(Vector3.ZERO,p,[Vector2(107,71),Vector2(121,86),
			Vector2(183,78),Vector2(221,59)],SLATE if cloth==CRIMSON else IVORY,SUEDE,17)
		if level:
			band(u*130,p,87,9,BRASS)
			band(u*186,p,79,13,BRASS)
			if level>=2:
				for j in 3:
					var at:=u*(118+j*28)+X*(s*82)
					oval(at,Vector3(9,13,13),GILT if cloth==CRIMSON else SKY,EYE,9)

	func grip(s:float,d:Vector3,leather:Color):
		var p:=R if s<0 else L
		var a:=d.normalized()
		var b:=a.cross(X)
		var glove:=p+X*15*s
		oval(glove,Vector3(56,71,69),leather,SUEDE,14)
		if level:
			for j in 4:
				var q:=p+a*(41-27*j)
				tube(q+X*54*s-b*30,q-b*97,q-X*36*s-b*12,17,14,leather.lightened(.09),SUEDE,7)
			tube(p+a*27+b*37,p+a*89-X*79*s,p+a*13-X*42*s-b*26,20,18,leather,SUEDE,8)
			if level>=2:
				oval(glove+X*54*s,Vector3(12,45,42),BELT,SUEDE,12)
				oval(glove+X*65*s,Vector3(7,17,17),BRASS,METAL24,11)

	# Broad flat steel faces with separate corner facets and eased edges.
	# Each row gives axial position, half width and half depth.
	func swage(o:Vector3,rows:Array,c:Color):
		for j in rows.size():
			var dim:Vector3=rows[j]
			var d:Vector3=rows[mini(j+1,rows.size()-1)]-rows[maxi(0,j-1)]
			for k in 9:
				var a:=PI*.5*floorf(k*.5)+(.61 if k%2==0 else PI*.5-.61)
				var v:=Vector3(sin(a),0,cos(a))/cos(.61)
				var normal24:=Vector3(v.z*dim.y,0,-v.x*dim.z).cross(Vector3(d.y*v.x,d.x,d.z*v.z))
				var point:=o+Vector3(v.x*dim.y,dim.x,v.z*dim.z)
				_v(point,normal24.normalized(),c,METAL24,Vector2(k*.125,float(j)/(rows.size()-1)))
			if j:stitch(9)

	func hammer():
		var p:=R+Z*350
		# The face is exactly 118 mm below the socket, even in Retro.
		rod(R-Z*123,p,27,COAL,SUEDE,15)
		rod(R-Z*133,R-Z*99,39,BRASS,METAL24)
		band(R+Z*115,Z,29,86,CRIMSON,WEAVE)
		turn(R,R+Z,[Vector2(151,29),Vector2(168,41),Vector2(252,38),
			Vector2(302,67)],IRON,METAL24,17)
		swage(p,[Vector3(-118,1,1),Vector3(-118,62,66),Vector3(-110,73,74),
			Vector3(-86,73,74),Vector3(-67,58,61),Vector3(53,58,61),
			Vector3(85,68,47),Vector3(118,70,26),Vector3(118,1,1)],IRON)
		swage(p,[Vector3(-118,67,67),Vector3(-108,75,76),Vector3(-89,75,76)],SILVER)
		swage(p,[Vector3(-68,62,66),Vector3(-49,60,63),Vector3(42,60,63),
			Vector3(56,62,65)],BRASS)
		if level:
			swage(p,[Vector3(-42,61,64),Vector3(35,61,64)],SLATE)
			band(R+Z*183,Z,43,19,BRASS)
			band(R+Z*247,Z,41,11,BRASS)
			rod(p+Z*57,p+Z*78,34,BRASS,METAL24,12)
			if level>=2:
				for j in 5:
					band(R+Z*(76+j*18),Z,31,4,ASH,WEAVE)
				oval(p+Z*75,Vector3(17,17,9),CRIMSON,EYE,11)
			for s:float in S:
				oval(p+X*61*s,Vector3(14,32,32),GILT,METAL24,12)
				if level>=2:
					# Two separate stamps share one maker's punch.
					for sign_z:float in S:
						var q:=p+X*74*s+Z*11*sign_z
						tube(q-Y*14,q+X*s*3,q+Y*14,5,5,COAL,SUEDE,4)

	func smith():
		sleeve(-1,CRIMSON)
		grip(-1,Z,COAL)
		hammer()
		_use("head")
		var h:=Vector3(0,199 if level>=2 else 188,-3)
		lathe(h,[Vector4(-29,146,171,0),Vector4(-15,156,183,0),
			Vector4(31,156,183,0),Vector4(58,137,166,-9)],CRIMSON,WEAVE,18+level*5)
		# Flip-up forge goggles over the brow, with a copper bridge.
		if level:rod(h+Vector3(-77,21,185),h+Vector3(77,21,185),15,BRASS,METAL24)
		for s:float in S:
			var lens:=h+Vector3(s*64,21,158)
			var u:=Vector3(s*.23,0,.97)
			turn(lens,lens+u,[Vector2(-24,51),Vector2(3,62),Vector2(48,63),
				Vector2(53,49)],BRONZE,METAL24,19)
			oval(lens+u*51,Vector3(50,50,18),DEEP,EYE,16)
			if level:
				band(lens+u*24,u,64,25,SLATE)
				band(lens+u*47,u,65,8,GILT)
				if level>=2:
					oval(lens+u*64+Vector3(-12,17,0),Vector3(14,7,4),JADE,EYE,9,.4)
					var hinge:=h+Vector3(s*147,7,51)
					oval(hinge,Vector3(21,31,33),BRASS,METAL24,11)
					tube(hinge,hinge+Z*91,lens+u*23,14,18,COAL,SUEDE)
		if level:
			var tie:=h+Vector3(95,12,-145)
			oval(tie,Vector3(51,41,51),CHERRY,WEAVE,13)
			for j in 2:
				tube(tie,tie+Vector3(j*74,64,-129),tie+Vector3(74*j,-84,-178+j*61),
					38,19,CRIMSON,WEAVE,9,.41)
		_use("armL")
		var guard:=Vector3(42,-8,13)
		lathe(guard,[Vector4(-160,145,131,0),Vector4(-131,178,178,0),
			Vector4(-14,179,178,0),Vector4(71,156,144,2),
			Vector4(127,85,76,7),Vector4(135,1,1,7)],CRIMSON,SUEDE,22)
		band(guard-Y*112,Y,181,29,BRASS,METAL24,22)
		if level:
			lathe(guard,[Vector4(-51,179,180,0),Vector4(-37,187,186,0),
				Vector4(44,177,168,0),Vector4(125,139,118,3),
				Vector4(157,85,61,7),Vector4(162,1,1,7)],SLATE,METAL24,22+2*level)
			band(guard-Y*31,Y,189,16,BRONZE,METAL24,24)
			if level>=2:
				for j in 8:
					var v:=Vector3(sin(j*.48),0,cos(j*.48))
					oval(guard+v*180+Y*14,Vector3.ONE*13,GILT,METAL24,9)
				for s:float in S:
					tube(guard+Vector3(15,153,39*s),guard+Vector3(181,146,86*s),
						guard+Vector3(173,-12,58*s),9,10,BRASS,METAL24,10)
		_use("body")
		# A red leather apron with a raised anvil. The flat crown and horn
		# should read even at the scale of a party marching past the camera.
		var o:=Vector3(0,201,179)
		lathe(o,[Vector4(-182,141,37,-34),Vector4(-104,178,54,-14),
			Vector4(92,164,62,-5),Vector4(135,119,48,3)],CHERRY,SUEDE,22)
		for s:float in S:
			var pin:=o+Vector3(s*116,93,44)
			tube(pin,Vector3(172*s,474,215),Vector3(158*s,507,19),24,27,CRIMSON,SUEDE,7)
			oval(pin,Vector3(26,24,12),BRASS,METAL24,9)
		var seal:=o+Z*59
		lathe(seal,[Vector4(-72,69,21,-14),Vector4(-46,40,13,-5),
			Vector4(-20,37,14,2),Vector4(14,73,20,4),Vector4(38,78,18,5)],GILT,METAL24,16)
		tube(seal+Vector3(-42,17,0),seal+Vector3(-78,20,4),seal+Vector3(-114,43,0),24,2,GILT,METAL24)
		if level:
			rod(seal+Vector3(-69,42,0),seal+Vector3(88,42,0),14,BRASS,METAL24)
			# Crossed tongs carried in a thick strap across the back.
			var back:=Vector3(0,203,-224)
			for s:float in S:
				var jaw:=back+Vector3(-s*88,267,-9)
				var tip:=back+Vector3(-s*27,352,-22)
				var tail:=back+Vector3(s*142,-244,18)
				rod(tail,jaw,25,IRON,METAL24)
				tube(jaw,jaw+Vector3(-s*23,74,3),tip,26,16,SLATE,METAL24,9)
				if level>=2:
					rod(tail,tail.lerp(jaw,.29),29,CRIMSON,SUEDE)
					rod(tail,tail.lerp(jaw,.045),32,BRASS,METAL24)
			var buckle:=back+Vector3(0,63,-28)
			tube(back+Vector3(-208,173,56),buckle-Z*153,back+Vector3(208,-98,63),44,48,CRIMSON,SUEDE,10)
			oval(buckle-Z*45,Vector3(48,45,23),BRASS,METAL24,14)
			if level>=2:
				oval(buckle-Z*62,Vector3(22,21,17),IRON,METAL24,11)
				for s:float in S:
					var edge:=seal+Vector3(s*153,73,-38)
					tube(edge,edge-Y*91,edge-Y*196-Z*35,4,4,ASH,WEAVE,9)
					for j in 4:
						oval(edge-Y*(35*j)-Z*(j*4),Vector3.ONE*8,GILT,METAL24,7)

	func healer_hands():
		for s:float in S:
			sleeve(s,SKY)
			var p:=R if s<0 else L
			oval(p,Vector3(53,58,49),HONEY,SKIN,11)
			# The right fingers curl under the bandage. Leave the other
			# palm open so it supports the roll when both hands meet.
			var holding:=s<0
			if level:
				for j in 4:
					var a:=p+Vector3(j*24-36,-32,12)
					var b:=a-Y*(59-j*3)+Z*(39-absf(j-1.5)*7)
					var q:=a-Y*(17 if holding else 63)+Z*(76 if holding else 34)
					tube(a,b,q,15,11,HONEY,SKIN,6)
					if level>=2:oval(q,Vector3.ONE*11,HONEY,SKIN,6)
				tube(p+Vector3(-37*s,25,6),p+Vector3(-66*s,54,26),
					p+Vector3(-46*s,42,63),18,13,HONEY,SKIN)
			else:
				oval(p-Y*42+Z*29,Vector3(48,36,39),HONEY,SKIN,9)
		_use("handR")
		var roll:=R+Z*79
		rod(roll-X*63,roll+X*63,57,IVORY,WEAVE,21)
		band(roll,X,59,27,SKY,WEAVE)
		# The blue seam identifies the loose end even at reduced detail.
		var strand:=roll+Z*49
		tube(strand,strand+Z*58-Y*116,strand+Z*63-Y*175,43,40,IVORY,WEAVE,8,.21)
		tube(strand+Z*8,strand+Z*72-Y*116,strand+Z*71-Y*175,10,9,SKY,WEAVE,8,.42)
		if level:
			for s:float in S:
				var end:=roll+X*s*63
				rod(end,end+X*s*3,29,BELT,SUEDE,14)
				rod(end+X*s*3,end+X*s*5,18,SHADOW,SUEDE,14)
				if level>=2:
					for j in 2:
						var r:=34+j*13
						turn(end+X*s*3,end+X*s*4,[Vector2(0,r),Vector2(.1,r+4)],CREAM,WEAVE,21)
						band(roll+X*s*(23+j*27),X,58,4,CREAM,WEAVE)
					if fine:
						var pin:=strand+Z*76-Y*175+X*s*32
						tube(pin,pin-Y*17,pin-Y*37+Z*9,6,3,IVORY,WEAVE)

	func priest():
		healer_hands()
		_use("head")
		# Pleated half-veil and silver temple wings leave the jaw, eyes and
		# crown points of both the angular and rounded faces unobstructed.
		var cap:=Vector3(0,197,-86)
		lathe(cap,[Vector4(-308,173,90,-14),Vector4(-133,167,86,-5),
			Vector4(24,148,123,2),Vector4(82,124,97,19),
			Vector4(118,63,60,38),Vector4(121,1,1,45)],IVORY,WEAVE,20+level*4)
		for s:float in S:
			var ear:=Vector3(s*124,132,39)
			tube(ear,Vector3(s*214,266,-22),Vector3(s*164,381,-81),40,4,SKY,WEAVE,10,.68)
			tube(ear,Vector3(s*239,197,19),Vector3(s*254,306,-43),30,2,IVORY,WEAVE,9,.67)
			oval(ear,Vector3(34,54,36),GILT,METAL24,9)
			if level:
				oval(ear+Z*19+X*s*13,Vector3(23,34,26),SKY,EYE,10)
				tube(ear+Z*21,Vector3(s*214,266,8),Vector3(s*165,379,-81),9,4,GILT,METAL24,10)
				var edge:=Vector3(111*s,293,-57)
				tube(edge,Vector3(184*s,207,-162),Vector3(153*s,-97,-156),
					29,24,SKY,WEAVE,10,.55)
				if level>=2:
					for j in 3:
						var p:=ear+Y*(j*28)+X*(s*(19+j*18))
						tube(p,Vector3(s*(198+j*22),194+23*j,5),
							Vector3(s*(269-j*6),212+j*28,-54),16,1,CREAM,WEAVE,7)
					for j in 2:
						var p:=Vector3(s*(43+57*j),248,-160)
						var dest:=p-Y*342-Z*22
						tube(p,p-Y*142-Z*66,dest,21,31,IVORY,WEAVE,10,.49)
					oval(ear-Y*69+Z*7,Vector3(14,27,15),IVORY,EYE,9)
		_use("body")
		var sun:=Vector3(0,256,218)
		# The split blue stole falls toward the belt in front and behind.
		for s:float in S:
			var neck:=Vector3(s*144,494,71)
			var end:=Vector3(s*111,31,186)
			tube(neck,Vector3(s*174,362,296),end,45,52,BLUE,WEAVE,10,.53)
			tube(neck,Vector3(s*144,460,283),sun,29,32,SKY,WEAVE,10,.62)
			if level:
				tube(neck+Z*17,Vector3(s*144,462,309),sun+Z*22,8,9,IVORY,WEAVE,10)
				band(end+Y*17,Y,46,24,BRASS,METAL24)
				var tip:=Vector3(s*122,110,-301)
				tube(neck,Vector3(s*218,587,-319),tip,47,31,SKY,WEAVE,12,.6)
				tube(neck,Vector3(s*221,614,-362),tip-Z*21,9,8,IVORY,WEAVE,12)
				if level>=2:
					oval(tip,Vector3(33,37,22),BRASS,METAL24,12)
					for j in 3:
						var p:=tip+X*(j*19-19)
						tube(p,p-Z*22-Y*67,p-Z*16-Y*(110+18*(j%2)),10,6,IVORY,WEAVE,6)
		turn(sun,sun+Z,[Vector2(-29,49),Vector2(-4,81),Vector2(34,83),Vector2(42,63)],BRASS,METAL24,18)
		oval(sun+Z*36,Vector3(59,59,27),SKY,EYE,13)
		if level:
			oval(sun+Z*55,Vector3(41,41,14),Voices.COLORS[3],EYE,11)
			oval(sun+Z*66,Vector3(12,29,9),IVORY,EYE,9)
		for j in 8:
			var ray:=Y.rotated(Z,j*PI/4)
			var p:=sun+Z*24
			tube(p+ray*71,p+ray*93,p+ray*(123 if j%2 else 137),18,2,GILT,METAL24,4)
			if level>=2:
				var gem:=p+ray.rotated(Z,PI/8.)*72+Z*17
				oval(gem,Vector3.ONE*8,IVORY,EYE,8)

	func drum():
		_use("body")
		var p:=DRUM
		turn(p,p+Y,[Vector2(-133,189),Vector2(-19,196),Vector2(19,196),
			Vector2(133,189)],PLUM,SUEDE,32)
		# Match the felt balls at y=253 exactly when the drummer hits.
		turn(p,p+Y,[Vector2(139,194),Vector2(143,191),Vector2(143,1)],IVORY,WEAVE,36)
		for s:float in S:
			var rim:=p+Y*s*124
			turn(rim,rim+Y*s,[Vector2(-24,186),Vector2(-19,205),
				Vector2(18,205),Vector2(23,201),Vector2(23,192),Vector2(14,192)],BRASS,METAL24,32)
			if level:band(rim,Y,206,22,WINE,WEAVE,32)
		var laces:=8 if level<2 else 12
		for j in laces:
			var a:=TAU*j/laces
			var hook:=p+Z.rotated(Y,a)*204+Y*108
			for s:float in S:
				var tail:=p+Z.rotated(Y,a+s*PI/laces)*204-Y*108
				tube(hook,hook.lerp(tail,.5)+Z.rotated(Y,a)*12,tail,9,8,CREAM,WEAVE,3)
			if level>=2:
				var knot:=p+Z.rotated(Y,a)*207+Y*24
				oval(knot,Vector3(16,28,16),TANNED,SUEDE,8)
				if fine:oval(hook,Vector3.ONE*11,GILT,METAL24,7)
		if level:
			band(p,Y,197,49,WINE,WEAVE,32)
			turn(p,p+Y,[Vector2(-143,1),Vector2(-143,193)],ASH,WEAVE,32)
			if level>=2:
				for s:float in S:band(p+Y*23*s,Y,198,10,LILAC,WEAVE,32)
				for j in 2:
					var r:=119+j*27
					turn(p,p+Y,[Vector2(144,r),Vector2(144,r+7)],ASH,WEAVE,36)
		# Both ends of the shoulder sling attach to the tension hoop.
		for s:float in S:
			var link:=p+X*133*s+Y*101-Z*146
			var shoulder:=Vector3(146*s,494,13)
			tube(link,Vector3(s*155,439,245),shoulder,29,34,WINE,SUEDE,9)
			if level:
				oval(link,Vector3(32,39,21),GILT,METAL24,10)
				tube(link+Z*24,Vector3(s*155,478,268),shoulder+Y*32,9,11,LILAC,WEAVE,10)
				if level>=2:
					tube(shoulder,Vector3(189*s,534,-187),Vector3(103*s,232,-297),31,39,PLUM,WEAVE,9)
		for s:float in S:
			var palm:=R if s<0 else L
			_use("handR" if s<0 else "handL")
			var tip:=palm+BEAT
			rod(palm-BEAT*.36,tip,14,ASH,SUEDE)
			oval(tip,Vector3.ONE*25,IVORY,WEAVE,14)
			if level:
				band(tip-BEAT*.13,BEAT,16,22,PLUM,WEAVE)
				band(palm-BEAT*.32,BEAT,18,24,BRASS)
				if level>=2:
					band(tip-BEAT*.19,BEAT,16,8,GILT)
					band(tip-BEAT*.083,BEAT,18,9,GILT)
					for j in 3:
						var contact:=palm+X*s*53+Vector3(0,32-26*j,37)
						oval(contact,Vector3(15,16,21),PLUM,SUEDE,9)

	func drummer():
		drum()
		_use("head")
		# Broad tilted cap with a pinned pair of swept signal feathers.
		var h:=Vector3(0,177,-8)
		lathe(h,[Vector4(0,162,178,0),Vector4(44,169,182,0),
			Vector4(73,157,173,0)],WINE,SUEDE,19+4*level)
		lathe(h,[Vector4(16,164,183,0),Vector4(28,168,185,0)],BRASS,METAL24,19+4*level)
		oval(h+Vector3(21,111,-17),Vector3(217,84,216),PLUM,WEAVE,17+2*level,.18)
		var clasp:=h+Vector3(114,58,141)
		oval(clasp,Vector3(37,42,21),GILT,METAL24,11)
		var tip:=h+Vector3(255,291,-162)
		var spine:=h+Vector3(241,341,184)
		tube(clasp,spine,tip,31,8,LILAC,WEAVE,11)
		if level:
			oval(clasp+Z*14,Vector3(21,27,12),WINE,EYE,9)
			for s:float in S:
				var q:=spine+Vector3(38*s,16*s,35*s)
				tube(clasp,q,tip,18,14,Voices.COLORS[4],WEAVE,14,.74)
			tube(clasp,spine+Vector3(107,-178,66),tip-Y*94,31,1,IVORY,WEAVE,13)
			if level>=2:
				for j in 8:
					var t:=.14+j*.092
					var a:=clasp.lerp(spine,t).lerp(spine.lerp(tip,t),t)
					var b:=a+Vector3(84,36-6*j,-41)
					tube(a,a.lerp(b,.68)+Y*25,b,25,1,LILAC,WEAVE,5,.72)
				for j in 12:
					var a:=j*PI/6
					oval(h+Vector3(168*sin(a),39,184*cos(a)),Vector3.ONE*9,TRIM24,METAL24,6)
		_use("body")
		var nape:=Vector3(0,496,-31)
		lathe(nape,[Vector4(-72,196,204,4),Vector4(-26,222,236,0),
			Vector4(12,209,223,5),Vector4(62,129,137,-8)],PLUM,WEAVE,21+level*4)
		for s:float in S:
			var knot:=Vector3(0,364,248)
			tube(nape+Vector3(s*155,18,56),Vector3(s*254,434,241),knot,55,42,PLUM,WEAVE,10)
			if level:
				tube(nape+Vector3(s*160,72,56),Vector3(s*245,511,318),knot+Z*45,11,14,LILAC,WEAVE,12)
		oval(Vector3(0,362,282),Vector3(34,48,19),GILT,METAL24,10)
		if level:
			var fall:=nape+Vector3(-124,-21,-170)
			for j in 2:
				var tail:=fall+Vector3(-123+123*j,-422+99*j,-201-32*j)
				tube(fall,fall+Vector3(-127+j*83,-73,-221),tail,53,37,PLUM if j else WINE,WEAVE,11,.5)
				oval(tail,Vector3(40,16,22),BRASS,METAL24,9)
				if level>=2:
					tube(fall,fall+Vector3(-168+j*93,-55,-268),tail-Z*20,9,11,LILAC,WEAVE,11)
					for k in 4:
						var p:=tail+X*(k*16-24)
						tube(p,p-Y*44,p-Y*(67+12*(k%2)),7,5,CREAM,WEAVE,4)
