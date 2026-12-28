extends "res://abbey/trees.gd"

# A fixed riparian strip. Worn shelves stop before the bridge and wheel.
# Share the hill's mesh builder, wind texture and imported surface maps.
const ROCK = preload("res://bank34/ledge.gdshader")
const AUTUMN = preload("res://bank34/foliage.gdshader")
const CANOPY = [Color("de932b"),Color("c14f16"),Color("dea534"),Color("899236")]
const RUSH = [Color("566b22"),Color("858b27"),Color("497043"),Color("586120")]
var _crown:ShaderMaterial
var _grade:=-1

func _ready()->void:
	name="Riverbank34"
	add_to_group(&"sculpt24")
	refit_sculpt24()

func refit_sculpt24()->void:
	var grade:int=get_tree().get_meta(&"sculpt24",1)
	if grade==_grade:return
	_grade=grade
	visible=grade>=2
	if not visible:return
	if not _crown:_make_bank()
	# One cache, with another layer of fine stems and litter at Ultra.
	get_node("Osmunda").visible=grade==3

func _make_bank()->void:
	rng.seed=341307
	var cloud:Texture2D=get_parent().cloud
	material.shader=ROCK
	material.set_shader_parameter("grain",cloud)
	material.set_shader_parameter("rock",preload("res://abbey/stone/mossy_rock_diff.webp"))
	material.set_shader_parameter("relief",preload("res://abbey/stone/mossy_rock_nor_gl.webp"))
	material.set_shader_parameter("lichen",preload("res://abbey/wild/aerial_grass_rock_diff.webp"))
	for s:float in [-1.,1.]:
		for i in 9:
			var x:=4.48+.967*i
			var foot:=Vector3(s*x,-2.61,-_f(4.72,5.25))
			var span:=_f(.67,1.08)
			_shelf(foot,span,_f(1.71,2.52))
			if s<0. or x>8.68:
				_shelf(foot+Vector3(_f(-.42,.34),0.,_f(.57,1.23)),span*.72,_f(.61,1.4))
			_shelf(Vector3(s*(x-.027),-.9,-5.61),span*.81,_f(.98,1.39))
			# Below the balustrade of the near shore, keep the view open.
			if i<6:_shelf(Vector3(s*x,-2.62,_f(4.23,5.17)),span,_f(1.44,2.21))
	_finish("Rift")
	material=ShaderMaterial.new()
	material.shader=AUTUMN
	material.set_shader_parameter("grain",cloud)
	material.set_shader_parameter("bark",preload("res://abbey/wild/bark_brown_01_diff.webp"))
	_crown=material
	# Anchors on the non-walkable strip. Reach over water, never across
	# the navigable span or the approach to the far shore.
	_alder(Vector3(-7.12,-.41,-5.58),Vector3(-3.56,4.38,-3.15),0)
	_alder(Vector3(9.46,-.47,-5.52),Vector3(8.67,5.19,-3.03),1)
	_alder(Vector3(-11.86,-.37,5.48),Vector3(-10.31,2.64,1.75),2)
	_finish("Alders")
	for side:float in [-1.,1.]:
		for i in 15:
			var x:=side*(4.04+.48*i)
			var p:=Vector3(x,.007,-_f(6.11,6.8))
			_rosette(p,_f(.52,.96))
			if i%2==0:_tuft(p+_disk(.23),_f(.39,.65),false)
		# Low plant colonies stay soft, below the knee on walkable paths.
		for i in 18:
			var z:=_f(-14.,-6.46)
			var x:=side*_f(2.42,5.83)-sin((z-6.)*.46)*1.14
			_rosette(Vector3(x,0.,z),_f(.34,.64))
	_finish("Bracken")
	for side:float in [-1.,1.]:
		for i in 14:
			var z:=_f(-13.7,-6.76)
			var x:=side*_f(1.93,5.65)-sin((z-6.)*.46)*1.14
			var p:=Vector3(x,.012,z)
			_litter(p,_f(.42,.75),rng.randi_range(7,15))
			_fern(p,_f(.41,.72))
		for i in 10:
			var p:=Vector3(side*_f(3.21,3.43),.022,_f(-5.71,5.71))
			_litter(p,.27,rng.randi_range(4,8))
	_finish("Osmunda",false)
	for batch:MeshInstance3D in get_children():
		batch.visibility_range_end=39.
		if batch.cast_shadow!=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED

# Strata share an oblique fracture plane. Each lip has an undercut,
# a near-vertical wet face and a broad sloped cap where moss can hold.
func _shelf(p:Vector3,w:float,h:float)->void:
	var start:=point.size()
	var tone:=Color("8b847b").darkened(_f(.0,.25))
	var phase:=_f(.0,TAU)
	var lean:=_f(-.14,.11)
	var cut:=_f(.27,.58)
	var r:=PackedFloat32Array([1.,1.06,.87,.98,.89,.65])
	var y:=PackedFloat32Array([0.,cut,cut+.021,cut+.074,.81,1.])
	var ao:=PackedFloat32Array([.45,.84,.42,.74,.92,1.])
	const N:=10
	for j in N:
		var theta:=phase+(j+_f(-.13,.13))*TAU/N
		var d:=_rad(theta)
		var scale_x:=_f(.81,1.13)
		var slope:=d.x*lean+_f(-.069,.055)
		var offset:=Vector3(d.x*w*scale_x,0.,d.z*w*.8*scale_x)
		for k in 6:
			var pos:=p+offset*r[k]+UP*(y[k]*(1.+slope)*h)
			var normal_y:float=[.04,-.11,.02,.14,.42,1.81][k]
			var v:=(d+UP*normal_y).normalized()
			_v(pos,v,tone*ao[k],STONE)
	_v(p+UP*h*1.03,UP,tone,STONE)
	for j in N:
		var a:=start+j*6
		var b:=start+((j+1)%N)*6
		for k in 5:
			_face(a+k,b+k,a+k+1)
			_face(b+k,b+k+1,a+k+1)
		_face(a+5,b+5,start+6*N)

func _alder(foot:Vector3,crown:Vector3,colour:int)->void:
	var first:=point.size()
	var line:=PackedVector3Array([foot])
	var bark:=Color("65503b")
	for j in 6:
		var t:=(j+1.)/6.
		var q:=foot.lerp(crown,t*t)
		q.y=lerpf(foot.y,crown.y,t)
		line.append(q+_disk(.19))
	_limb(line,.323,.063,10,bark)
	for j in 6:
		var u:=_rad(j*2.39)
		_limb(PackedVector3Array([line[1],foot+UP*.54+u*.36,foot+UP*.38+u*.74,foot+u*1.15]),.15,.027,6,bark,true)
	for j in 12:
		var start:=line[3+j%4]
		var dir:=_rad(j*2.39)
		var arm:=dir*_f(.88,1.73)
		var elbow:=start+arm*.57+UP*_f(.18,.71)
		var end:=elbow+arm*.5+UP*_f(.14,.66)
		_limb(PackedVector3Array([start,elbow,end]),.084,.018,6,bark)
		for i in 4:
			var a:=elbow.lerp(end,(i+.2)*.24)
			var out:=dir.rotated(UP,.79 if i%2 else -.86)
			var b:=a+out*_f(.36,.79)+UP*_f(-.18,.27)
			var c:=b+out*.59-UP*_f(.08,.47)
			_limb(PackedVector3Array([a,b,c]),.021,.006,3,bark)
			var paint:Color=CANOPY[colour].lerp(CANOPY[(colour+j)%4],_f(.08,.62))
			for l in 16:
				var p:=a.lerp(b,l/8.) if l<8 else b.lerp(c,(l-8)/8.)
				var leaf_dir:=out.rotated(UP,_f(.6,1.35)*(1 if l%2 else -1))
				_leaf(p,leaf_dir,_f(.19,.42),paint.darkened(_f(.02,.4)),.63,_f(-.78,.42))

	# Shear the far bank crowns out over the river to keep the shoulders
	# of combatants visible at the very lip of the walkable terrace.
	# Eased growth retains the width of the branches and individual leaves.
	if foot.z<0.:
		for i in range(first,point.size()):
			var v:=point[i]
			var amount:=maxf(.0,-5.58+.91*v.y-v.z)
			v.z+=amount*amount/(amount+.31)
			if v.x>0.:
				var spread:=maxf(.0,8.48-v.x)
				v.x+=spread*spread/(spread+.43)
			else:
				var spread:=maxf(.0,3.38+v.x)
				v.x-=spread*spread/(spread+.43)
			point[i]=v

func _rosette(p:Vector3,s:float)->void:
	var phase:=_f(0.,TAU)
	for j in 8:
		var out:=_rad(phase+j*2.39)
		var side:=out.cross(UP)
		var span:=_f(.57,.96)*s
		var col:=_pick(RUSH)
		var a:=p
		for k in 6:
			var t:=(k+1.)/6.
			var tip:=p+(out*t+UP*t*(1.99-1.6*t))*span
			var width:=span*(.174-.137*t*t)
			var flex:=Vector2(.0,.22*t)
			var v:=point.size()
			var n:=(UP+out*(t-.5)).normalized()
			_v(a,n,col.darkened(.47-.35*t),flex)
			_v(tip,n,col.lightened(.084*t),flex)
			for sign_x:float in [-1.,1.]:
				var normal_dir:=(n+side*sign_x*.54).normalized()
				_v(a+(side*sign_x+out*.82)*width-UP*.024,normal_dir,col.darkened(.18-.16*t),flex)
			_face(v,v+1,v+2)
			_face(v,v+3,v+1)
			a=tip
