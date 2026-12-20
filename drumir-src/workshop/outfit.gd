extends RefCounted

# Small joint-local meshes for the four equipment slots. One colored surface per
# joint, no processing callbacks. Decorations never change sword reach or sockets.
const BONES := ["weapon", "chest", "head", "mantle"]
const SOCKET := "EquippedPiece"
const GILT := [Color("ffcc78"), Color("dcecf2"), Color("e6b15e")]
const STEEL := [Color("be6234"), Color("407f9f"), Color("158b85")]
const ENAMEL := [Color("702826"), Color("1f355a"), Color("063846")]
const JEWEL := [Color("ff8e45"), Color("65fff8"), Color("9bffca")]
const WOOL := [[Color("cc522d"), Color("a82a24"), Color("9b1530")],
	[Color("337ca0"), Color("2747a0"), Color("262163")],
	[Color("0c837b"), Color("075f60"), Color("003d4a")]]
var light:Color
var mid:Color
var shade:Color
var gem:Color
var cold:bool
var tide:bool
var rank:int
var vertices:=PackedVector3Array()
var colors:=PackedColorArray()
var normals:=PackedVector3Array()
var cache:Dictionary={}

func _line(value:int)->int:return int(value>3)+int(value>6)

func dress(body,items:Array):
	if not is_instance_valid(body) or not is_instance_valid(body._rig) or body._job<0:return
	var rig:Skeleton3D=body._rig
	for i in BONES.size():
		var marker:String=SOCKET+str(i)
		var prev=rig.get_node_or_null(marker)
		var val:int=items[i]
		var key:=Vector3i(i,val,body._job if i==0 else 0)
		if prev:
			if val>0 and prev.get_meta("design")==key:continue
			prev.free()
		if val<=0:continue
		var side:=_line(val)
		cold=side==1
		tide=side==2
		rank=val-side*3
		light=GILT[side]
		mid=STEEL[side].lightened(.065*(rank-1))
		shade=ENAMEL[side]
		gem=JEWEL[side]
		if not cache.has(key):
			match i:
				0:_weapon(body._job)
				1:_pauldrons()
				2:_diadem()
				3:_mantle()
			cache[key]=_finish()
		var mount:=BoneAttachment3D.new()
		mount.name=marker
		mount.set_meta("design",key)
		rig.add_child(mount)
		mount.bone_name=BONES[i]
		var mesh:=MeshInstance3D.new()
		mesh.mesh=cache[key]
		mount.add_child(mesh)
	# Actor.outfit restores the original colors first. These materials are local
	# to the actor, so this never changes NPCs or the player's summoned echo.
	if items[0]:
		var color:Color=JEWEL[_line(items[0])]
		body._garb["Edge"].albedo_color=color.lerp(Color.WHITE,.43)
		body._garb["Rune"].albedo_color=color
		body._garb["Rune"].emission=color
		if is_instance_valid(body._stave_light):body._stave_light.light_color=color
	elif is_instance_valid(body._stave_light):
		body._stave_light.light_color=Color("6cdbea")
	var leather:StandardMaterial3D=body._garb["Leather"]
	if not leather.has_meta("unworked"):
		leather.set_meta("unworked",leather.albedo_color)
	else:
		leather.albedo_color=leather.get_meta("unworked")
	if items[1]:
		var side:=_line(items[1])
		var tier:=int(items[1])-side*3
		body._garb["Plate"].albedo_color=STEEL[side].lightened(.10*(tier-1))
		body._garb["Inlay"].albedo_color=GILT[side]
		body._garb["Plate"].roughness=.54-.045*tier
		leather.albedo_color*=[Color("ffd19a"),Color("87adc7"),Color("5eb6a1")][side]
	if items[3]:
		var side:=_line(items[3])
		body._garb["Cloth"].albedo_color=WOOL[side][items[3]-1-side*3]

func _finish()->ArrayMesh:
	var a:=[]
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX]=vertices
	a[Mesh.ARRAY_COLOR]=colors
	a[Mesh.ARRAY_NORMAL]=normals
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=false
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.roughness=.4
	mat.metallic=.63
	mesh.surface_set_material(0,mat)
	vertices=PackedVector3Array()
	normals=PackedVector3Array()
	colors=PackedColorArray()
	return mesh

# All dimensions in millimetres, relative to the rig's authored bind frames.
func _facet(a:Vector3,b:Vector3,c:Vector3,color:Color):
	var n:Vector3=(c-a).cross(b-a).normalized()
	if n.is_zero_approx():return
	for p:Vector3 in [a,b,c]:
		vertices.append(p*.001)
		normals.append(n)
		colors.append(color.srgb_to_linear())

func _quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,tint:Color):
	_facet(a,b,c,tint)
	_facet(a,c,d,tint)

func _rod(a:Vector3,b:Vector3,r1:float,r2:float,tint:Color,sides:=7):
	var e:=a.direction_to(b)
	var x:=e.cross(Vector3.BACK if absf(e.z)<.93 else Vector3.RIGHT).normalized()
	var y:=e.cross(x)
	for i in sides:
		var t:=TAU*i/sides
		var u:=TAU*(i+1)/sides
		var p:=cos(t)*x+sin(t)*y
		var q:=cos(u)*x+sin(u)*y
		_quad(a+r1*p,b+r2*p,b+r2*q,a+r1*q,tint)
		if r1>1:_facet(a,a+p*r1,a+q*r1,tint)
		if r2>1:_facet(b,b+q*r2,b+p*r2,tint)

func _arc(a:Vector3,b:Vector3,c:Vector3,r1:float,r2:float,tint:Color,segments:=6):
	var p:=a
	var r:=r1
	for i in range(1,segments+1):
		var t:=float(i)/segments
		var q:=a.bezier_interpolate(a.lerp(b,2./3.),c.lerp(b,2./3.),c,t)
		var s:=lerpf(r1,r2,t)
		_rod(p,q,r,s,tint,6)
		p=q
		r=s

func _jewel(pos:Vector3,w:float,h:float,dir:=1.):
	if tide:
		_rod(pos,pos+Vector3.BACK*dir*w*.4,w*.91,w,light,10)
		_pearl(pos+Vector3.BACK*dir*w*.62,w*.83)
		return
	for layer in 2:
		var f:=1.0 if layer==0 else .7
		var o:Vector3=pos+Vector3.BACK*dir*(0 if layer==0 else w*.39)
		var tip:=o+Vector3.BACK*dir*w*.62
		var edges:=[o+Vector3.UP*h*f,o+Vector3.RIGHT*w*f,o+Vector3.DOWN*h*f,o+Vector3.LEFT*w*f]
		for i in 4:
			_facet(edges[i],edges[(i+1)%4],tip,light if layer==0 else gem.lightened(.42 if i==0 else 0.))

# One faceted bead, batched into the same surface as the mount.
func _pearl(center:Vector3,r:float):
	for i in 8:
		var a:=TAU*i/8.
		var b:=TAU*(i+1)/8.
		var v:=Vector3(cos(a),0,sin(a))*r
		var u:=Vector3(cos(b),0,sin(b))*r
		for sign_y in [-1.,1.]:
			var up:=Vector3.UP*r*float(sign_y)
			var p:=center+up*.64+v*.74
			var q:=center+up*.64+u*.74
			var tone:=Color("fff1eb") if sign_y>0 else Color("a5c4dd")
			_quad(center+v,center+u,q,p,tone.lerp(gem,.18))
			_facet(p,q,center+up,Color.WHITE if sign_y>0 else Color("8699cb"))

# A folded leaf tapers along its axis, raised center with a contrasting vein.
func _leaf(start:Vector3,end:Vector3,w:float,normal:Vector3,tint:Color):
	var cross:=(end-start).cross(normal).normalized()
	var center:=start.lerp(end,.36)
	var ridge:=center+normal*w*.55
	var left:=center-cross*w
	var right:=center+cross*w
	_facet(start,left,ridge,tint.darkened(.24))
	_facet(left,end,ridge,tint)
	_facet(end,right,ridge,tint.lightened(.22))
	_facet(right,start,ridge,tint)
	_rod(left,end,3,1,light,4)
	_rod(right,end,3,1,light,4)

func _weapon(job:int):
	if job==1:
		_rod(Vector3(0,582,0),Vector3(0,772,0),39,52,mid,10)
		for y in [592,628,680,734]:
			_rod(Vector3(0,y,0),Vector3(0,y+13,0),40+(y-590)*.075,43+(y-590)*.075,light,10)
		for side in [-1,1]:
			var s:=float(side)
			var width:=184.+rank*14.
			if tide:
				# Twin tines leave the staff's casting socket clear.
				var knuckle:=Vector3(width*s,990,0)
				_arc(Vector3(0,756,0),Vector3(width*s,812,0),knuckle,26,17,light)
				_leaf(knuckle,Vector3((width+12)*s,1175+rank*23,0),38,Vector3.BACK,mid)
				_pearl(knuckle,30.)
			elif cold:
				_arc(Vector3(0,740,0),Vector3(width*1.72*s,868,0),Vector3(width*s,1160+rank*34,0),21,1,light)
			else:
				_arc(Vector3(width*s,957,0),Vector3(width*s,1155,0),Vector3(80*s,1220,0),14,3,light)
				_rod(Vector3(88*s,858,0),Vector3(width*s,955,0),21,12,mid)
			for i in rank:
				_leaf(Vector3((120+18*i)*s,874+55*i,0),Vector3((240+13*i)*s,930+85*i,0),27,Vector3.BACK,mid)
			_jewel(Vector3(0,851,100*s),31,56,s)
	else:
		var y:=147. if job==0 else 180.
		var top:=984. if job==0 else 1124.
		for side in [-1,1]:
			var s:=float(side)
			var wing:=Vector3((188+rank*14)*s,y+(61 if cold else -28),0)
			if tide:
				wing.y=y+110.
				_leaf(wing-Vector3(24*s,51,0),wing+Vector3(-44*s,54,0),31,Vector3.BACK,light)
				_pearl(wing,22.)
			_arc(Vector3(0,y,0),Vector3(117*s,y+32,0),wing,21,5,light)
			_leaf(Vector3(34*s,y,0),wing+Vector3(0,47,0),30,Vector3.BACK,mid)
			_jewel(Vector3(0,y+9,27*s),37,64,s)
			for i in rank:
				_leaf(Vector3(0,y+31+i*56,0),Vector3(s*(92-i*10),y+138+61*i,0),19,Vector3.BACK,mid)
			var d:=20. if job==0 else 10.
			_rod(Vector3(0,y+90,d*s),Vector3(0,top,0),6,1,gem,5)
			if job==2:_arc(Vector3(0,y,0),Vector3(179*s,64,0),Vector3(0,-95,0),14,9,light,7)

func _shoulder(side:float,x:float,a:float)->Vector3:
	var t:float=(x-244.)/192.
	return Vector3(side*x,(166.+rank*7.-68.*t*t)*cos(a)+84.,(182.-56.*t*t)*sin(a))

func _pauldrons():
	for side in [-1,1]:
		var s:=float(side)
		var outer:=333.+rank*29.
		for row in 4:
			var x0:=lerpf(139.,outer,row*.25)
			var x1:=lerpf(139.,outer,(row+1)*.25)
			for i in 12:
				var a:=(i-6)*.278
				var b:=a+.278
				var p:=_shoulder(s,x0,a)
				var q:=_shoulder(s,x1,a)
				var u:=_shoulder(s,x1,b)
				var v:=_shoulder(s,x0,b)
				var tone:=mid.lerp(shade,.21+.17*(row%2)).darkened(absf(a)*.12)
				_quad(p,q,u,v,tone)
				_rod(q,u,4.,4.,light.darkened(.13),5)
				if row==3:
					var f:=Vector3(-s*19,-24,0)
					_quad(q,u,u+f,q+f,shade)
					var center:=Vector3(s*(outer+12.),97,0)
					_facet(center,q,u,shade.lerp(mid,.38))
					if i%2==1:_rod(q,q+Vector3(s*11,0,0),6,4,light,6)
				if i==11:
					_rod(v,u,6.,6.,light.darkened(.16),5)
					_quad(v,u,u+Vector3(0,-29,-6),v+Vector3(0,-29,-6),shade)
				if i==0:_rod(p,q,5.,5.,light.darkened(.15),5)
		var boss:=Vector3(s*(outer+20),105,0)
		_rod(boss-Vector3(26*s,0,0),boss,64,51,light,9)
		_rod(boss,boss+Vector3(14*s,0,0),43,35,shade,9)
		_rod(boss+Vector3(14*s,0,0),boss+Vector3(37*s,0,0),30,2,gem,6)
		for n in rank:
			var root:=Vector3((201+49*n)*s,227,4)
			var tip:=Vector3((outer+25+9*n)*s,324+rank*13-39*n,-48)
			if tide:
				# Scalloped ribs on the pauldrons.
				var clasp:=_shoulder(s,outer-24-31*n,1.18)
				_pearl(clasp+Vector3(0,3,7),16.)
				tip=Vector3((outer+22-48*n)*s,300+27*n,-80-21*n)
			_leaf(root,tip,33,Vector3.BACK,mid)
			_rod(root,tip,6.,1.,light,4)
		_arc(Vector3(212*s,152,157),Vector3(91*s,92,266),Vector3(0,32,246),7,8,light)
		_leaf(Vector3(0,12,246),Vector3(133*s,83,225),24,Vector3.BACK,mid)
	_jewel(Vector3(0,32,251),37,56)

func _diadem():
	for side in [-1,1]:
		var s:=float(side)
		var ear:=Vector3(138*s,184,-3)
		_arc(Vector3(0,190,163),Vector3(152*s,171,157),ear,10,19,light)
		_arc(ear,Vector3(125*s,208,-159),Vector3(0,217,-164),15,7,mid)
		if cold:
			_arc(ear,Vector3(270*s,230,-67),Vector3((194-18*rank)*s,345+rank*40,-140),30,1,light,8)
		if tide:
			for j in 3:
				var p:=Vector3(35*s*j+18*s,185,158-j*9)
				var tip:=p+Vector3(44*s,100+21*rank-26*j,-32)
				_leaf(p,tip,24,Vector3.BACK,mid)
				_pearl(tip,14.-j)
		for i in rank:
			var start:=ear+Vector3(0,7,36-37*i)
			var end:=Vector3((222-i*12)*s,302+48*rank-45*i,-84-i*57)
			_leaf(start,end,34,Vector3.BACK,mid)
		_jewel(ear+Vector3(0,2,38),22,34)
	_leaf(Vector3(0,166,172),Vector3(0,258+rank*24,93),39,Vector3.BACK,mid)
	_jewel(Vector3(0,198,175),23,32)

func _mantle():
	var crest:=Vector3(0,-284,-262)
	for side in [-1,1]:
		var s:=float(side)
		var pin:=Vector3(s*205,-45,-116)
		_arc(pin,Vector3(145*s,-220,-296),crest,15,12,light,7)
		_rod(pin,pin+Vector3(0,0,-12),32,24,mid,8)
		if tide:
			# Anchor embroidered on the back of the cloak.
			var fluke:=Vector3(161*s,-417,-335)
			_arc(Vector3(0,-522,-337),Vector3(118*s,-498,-339),fluke,15,9,light)
			_leaf(fluke+Vector3(-16*s,-31,0),fluke+Vector3(33*s,33,0),29,Vector3.FORWARD,light)
			_pearl(Vector3(92*s,-362,-319),17.)
		for i in range(rank+1):
			var end:=Vector3(s*(295-30*i),-108-i*118,-196-i*32)
			_leaf(crest+Vector3(s*32,-20*i,-13*i),end,42,Vector3.FORWARD,mid)
	_rod(crest,Vector3(0,-533,-324),9,2,light)
	_leaf(crest,Vector3(0,-497,-319),49,Vector3.FORWARD,shade)
	_jewel(crest+Vector3(0,0,-12),62,92,-1.)
