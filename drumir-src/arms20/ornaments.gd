extends "res://workshop/outfit.gd"

# Geometry is in the existing weapon joint's reference frame. All six
# profiles stop at the old tip. Combat continues to sweep the original
# guard and point even when the inscription is changed mid-adventure.
const METAL=preload("res://arms20/damask.gdshader")
const GLASS:=[Color("ff7735"),Color("74e9ff"),Color("73ffd8")]
const TRIM:=[Color("ffcf78"),Color("dbedff"),Color("fff0bc")]
const STEEL20:=[Color("641e40"),Color("224474"),Color("195365")]

func tint(route:int,eater:bool)->Color:
	return GLASS[2 if eater else route-1]

func _inlay(c:Color)->Color:return Color(c,.12)

func _garnet(p:Vector3,w:float,h:float,dir:int):
	_jewel(p,w,h,dir)
	_leaf(p+Vector3.DOWN*h*.4+Vector3.BACK*w*dir*.74,p+Vector3.UP*h*.48+Vector3.BACK*w*dir*.74,w*.39,Vector3.BACK*dir,_inlay(gem))

# Guard's firebird or paired shields. Five stepped vanes open from the
# hilt. The defensive form is a single arch with a projecting centre rib.
func _guard(side:int,route:int,tier:int):
	var start:=Vector3(0,164,0)
	var base:=Vector3(side*132,228,0)
	var tip:=Vector3(side*333,199,0)
	if route==1:
		_arc(start,Vector3(237*side,129,0),tip,40,9,light,4)
		for j in range(2+tier):
			var q:=start.lerp(tip,.3+.13*j)
			var end:=q+Vector3(side*(60+14*j),355-j*63,0)
			_leaf(q,end,39,Vector3.BACK,mid)
			_leaf(q+Vector3.BACK*17,end,22,Vector3.BACK,_inlay(gem))
		_leaf(base,Vector3(57*side,745,0),44,Vector3.BACK,light)
	else:
		var cusp:=Vector3(118*side,426+44*tier,0)
		var shield:=Vector3(side*300,317,0)
		_arc(start,Vector3(272*side,83,0),shield,39,11,light,5)
		_rod(shield,cusp,18,6,light,6)
		_leaf(start,cusp,106,Vector3.BACK,mid)
		_leaf(shield,base,51,Vector3.BACK,mid)
		_leaf(start+Vector3.BACK*54,cusp,24,Vector3.BACK,_inlay(gem))
		for j in tier:
			var joint:=shield.lerp(cusp,.24*j)
			_leaf(joint,joint+Vector3(38*side,87+23*j,0),22,Vector3.BACK,gem)

func _staff(side:int,route:int,tier:int):
	var origin:=Vector3(0,660,0)
	var horn:=Vector3(240*side,1048,0)
	if route==1:
		_arc(origin,Vector3(288*side,769,0),horn,58,25,mid,7)
		_leaf(horn-Vector3.UP*113,Vector3(side*133,1259,0),63,Vector3.BACK,light)
		for n in tier:
			var spur:=horn-Vector3(side*n*13,91*n,0)
			_leaf(spur,spur+Vector3(116*side,108-n*23,0),34,Vector3.BACK,_inlay(gem))
		_arc(origin,Vector3(194*side,870,35),Vector3(68*side,1046,0),21,5,_inlay(gem),6)
	else:
		var center:=Vector3.UP*988
		var prev:=center+Vector3.DOWN*252
		for i in range(1,11):
			var a:=PI*i/10.
			var axis:=Vector3(side*sin(a),-cos(a),.28*sin(2.*a)*side)
			var knot:=center+axis*252.
			_rod(prev,knot,14,14,light,5)
			if i in [3,5,7]:
				_leaf(knot-axis*41,knot+axis*(47+14*tier),29,Vector3.BACK,_inlay(gem))
			prev=knot
		_arc(origin,Vector3(260*side,968,0),center+Vector3.UP*214,24,10,mid,8)
		for n in tier:
			var knot:=center+Vector3((-1+n)*89,side*(151-27*abs(n-1)),0)
			_garnet(knot,26,38,side)
	for i in tier:
		var band:=Vector3(0,664-i*108,0)
		if side==1:
			_rod(band,band+Vector3.UP*30,61,55,light,8)
			_rod(band+Vector3.UP*7,band+Vector3.UP*24,64,61,_inlay(gem),8)

func _foil(side:int,route:int,tier:int):
	var root:=Vector3(0,194,0)
	var hilt:=Vector3(0,-108,0)
	if route==1:
		var q:=Vector3(161*side,164,0)
		_arc(hilt,Vector3(side*222,0,45*side),q,11,25,light,6)
		_rod(root,q,36,22,mid)
		_leaf(q,Vector3(side*64,692,0),45,Vector3.BACK,mid)
		for j in range(1+tier):
			var start:=q+Vector3(-j*22*side,90*j,0)
			_leaf(start,start+Vector3(side*(123-19*j),162,0),20,Vector3.BACK,_inlay(gem))
	else:
		# Spirals are offset in depth. The basket guard remains readable
		# edge-on as the wrist turns during the second attack.
		var a:=hilt
		for j in range(1,15):
			var u:=float(j)/14.
			var phi:=u*TAU*(.5+.125*tier)
			var d:=Vector3(side*cos(phi),0,side*sin(phi))*sin(PI*u)*205.
			var b:=hilt.lerp(Vector3(0,541,0),u)+d
			_rod(a,b,13,12,_inlay(gem) if j%4 else light,5)
			a=b
		_leaf(root,Vector3(side*218,339,0),61,Vector3.BACK,light)
		_arc(Vector3(side*218,339,0),Vector3(128*side,552,0),Vector3(0,392,0),17,3,mid)
		for j in tier:_pearl(Vector3(side*(90+39*j),234+j*28,0),23)

func _mask(y:float,side:int):
	var origin:=Vector3(0,y,117*side)
	var normal:=Vector3.BACK*side
	_rod(origin,origin+normal*25,103,84,light,8)
	_rod(origin+normal*23,origin+normal*36,79,71,mid,8)
	for s in [-1,1]:
		var brow:=origin+Vector3(34*s,7,side*38)
		_leaf(brow-Vector3.UP*22,brow+Vector3(19*s,17,0),18,normal,_inlay(gem))
		_arc(origin+Vector3(47*s,44,0),origin+Vector3(153*s,30,0),origin+Vector3(100*s,174,0),27,2,light,5)
	for tooth in range(-2,3):
		var p:=origin+Vector3(tooth*23,-44,34*side)
		_rod(p,p+Vector3.DOWN*(54+abs(tooth)*12),11,3,light,5)

# The study includes a grip and core because it displays the object on its
# own. On the actor the authored skinned weapon already provides both.
func _core(job:int):
	if job==1:
		_rod(Vector3(0,-921,0),Vector3(0,794,0),21,33,mid,10)
		_rod(Vector3(0,-747,0),Vector3(0,-968,0),47,4,light,8)
		_pearl(Vector3.UP*1053,98)
	else:
		_rod(Vector3(0,-148,0),Vector3(0,170,0),29,29,mid)
		for i in 6:
			var start:=Vector3.UP*(-127+43*i)
			_rod(start,start+Vector3.UP*7,31,31,light,8)
		var blade:=Vector3.UP*(1049 if job==0 else 1169)
		_leaf(Vector3.UP*130,blade,75 if job==0 else 45,Vector3.BACK,Color("dce5ec"))

func legendary(job:int,route:int,tier:int,eater:bool,study:=false)->ArrayMesh:
	var key:="legacy/%d/%d/%d/%d/%d"%[job,route,tier,int(eater),int(study)]
	if cache.has(key):return cache[key]
	var palette:=2 if eater else route-1
	gem=GLASS[palette]
	light=TRIM[palette]
	mid=STEEL20[palette]
	if study:_core(job)
	for side in [-1,1]:
		match job:
			0:_guard(side,route,tier)
			1:_staff(side,route,tier)
			2:_foil(side,route,tier)
		var h:=786 if job==1 else 185
		if eater:_mask(h,side)
		else:_garnet(Vector3(0,h,75*side),65,95,side)
		if job!=1:
			var root:=Vector3(0,277,side*64)
			var end:=Vector3(0,1024 if job==0 else 1146,side*8)
			_leaf(root,end,28 if job==0 else 19,Vector3.BACK*side,_inlay(gem))
			for j in tier:
				var p:=root.lerp(end,.39+.12*j)
				_leaf(p,p+Vector3(side*83,-71,0),17,Vector3.BACK*side,light)
	if job!=1:
		_rod(Vector3.UP*-110,Vector3.UP*-174,43,22,light,8)
		_pearl(Vector3.UP*-174,39.)
	var mesh:=_finish()
	var finish:=ShaderMaterial.new()
	finish.shader=METAL
	mesh.surface_set_material(0,finish)
	cache[key]=mesh
	return mesh
