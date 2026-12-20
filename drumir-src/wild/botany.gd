extends RefCounted

# Small meshes shared by the entire map. UV.x selects a material in scatter;
# UV.y is stiffness, so a stalk and its entire flower move as one in a gust.
var s:SurfaceTool
var rng:=RandomNumberGenerator.new()

func _begin(kind:int):
	s=SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	s.set_uv(Vector2(kind,0))

func _tip(p:Vector3,col:Color,kind:int,flex:float):
	s.set_uv(Vector2(kind,flex))
	s.set_color(col)
	s.add_vertex(p)

func _face(a:Vector3,b:Vector3,c:Vector3,col:Color,kind:int,flex:=0.):
	var n:Vector3=(b-a).cross(c-a).normalized()
	s.set_normal(n if n.y>0. else -n)
	_tip(a,col,kind,flex)
	_tip(c,col,kind,flex)
	_tip(b,col,kind,flex)

func _dir(t:float)->Vector3:return Vector3(cos(t),0,sin(t))

func _blade(p:Vector3,tip:Vector3,side:Vector3,c:Color,kind:=10):
	var n:Vector3=side.cross(tip-p).normalized()
	s.set_normal((Vector3.UP+n*.52).normalized())
	var root:=c.darkened(.42)
	_tip(p-side,root,kind,maxf(p.y,0.))
	_tip(p+side,root,kind,maxf(p.y,0.))
	_tip(tip,c,kind,tip.y)

func _leaf(p:Vector3,t:float,len:float,c:Color,kind:=10):
	var d:=_dir(t)*len
	var w:=d.cross(Vector3.UP)*.227
	var top:=p+d+Vector3.UP*len*.66
	var mid:Vector3=p+d*.53+Vector3.UP*len*.57
	var ridge:=mid+Vector3.UP*len*.11
	for signum in [-1.,1.]:
		var edge:Vector3=mid+w*signum
		_face(p,edge,ridge,c.darkened(.31),kind,p.y)
		_face(top,ridge,edge,c,kind,p.y)

func _plant(center:Vector3,height:float,hue:float):
	var top:=center+Vector3.UP*height+_dir(hue*8.)*.096
	var stem:=Color("8da947")
	_blade(center,top+Vector3.UP*.027,Vector3.RIGHT*.016,stem)
	_blade(center,top+Vector3.UP*.027,Vector3.BACK*.015,stem)
	for i in 3:
		_leaf(center.lerp(top,.18+i*.16),hue*7.+2.4*i,.126,stem)
	# Faceted poppy bell, heart and stamens. Pale companion flowers have
	# their own tint, independent of the regional petal colour.
	var petal:=Color("fff0d5").lerp(Color("ffd1b6"),hue)
	var dye:=11 if hue>.32 else 12
	for i in 6:
		var t:=TAU*i/6.+hue
		var pet:=_dir(t)
		var side:=pet.cross(Vector3.UP)
		var tip:=top+pet*.103+Vector3.UP*(.063+.026*cos(i*4.))
		var low:=top+pet*.018
		var edge:=tip-pet*.026
		var a:=edge+side*.057
		var b:=edge-side*.057
		_face(low,a,b,petal.darkened(.17),dye,height)
		_face(tip,b,a,petal,dye,height)
		var h:=top+Vector3.UP*.041
		_face(h+pet*.043,h+_dir(t+TAU/6.)*.043,h+Vector3.UP*.031,Color("ffbb32"),12,height)

func _flowers()->Mesh:
	_begin(10)
	for i in 6:
		var p:=_dir(2.4*i)*(.23+.065*i)
		_plant(p,rng.randf_range(.27,.63),rng.randf())
		for j in 3:_leaf(p,2.1*j,.24,Color("829e3f"))
	return s.commit()

func _shrubs()->Mesh:
	_begin(10)
	for i in 5:
		var p:=_dir(i*2.4)*rng.randf_range(.09,.61)
		var color:=Color("498e56").lerp(Color("a4c647"),rng.randf())
		for j in 9:
			var size:=rng.randf_range(.21,.56)
			_leaf(p+Vector3.UP*(j*.017),2.4*j+i,size,color.darkened(.32-.04*j))
	return s.commit()

func _meadow()->Mesh:
	_begin(10)
	for i in 79:
		var p:=_dir(i*2.4)*rng.randf_range(.04,1.02)
		p.y=-.021
		var d:=_dir(rng.randf_range(0.,TAU))
		var c:=Color("a7b94b").lerp(Color("c8be69"),rng.randf())
		var height:=rng.randf_range(.14,.46)
		_blade(p,p+d*.17+Vector3.UP*height,d.cross(Vector3.UP)*.047,c)
		if i%6!=0:continue
		var ear:=p+Vector3.UP*(height+.17)+d*.091
		_blade(p,ear,Vector3.RIGHT*.018,c)
		_blade(ear-Vector3.UP*.13,ear+Vector3.UP*.094+d*.039,Vector3.RIGHT*.035,Color("ffda88"),12)
	return s.commit()

func _crag()->Mesh:
	# Sloping rock benches around the base of an existing solid. Tops and
	# fracture lines catch the sun at different angles, even with no shadows.
	_begin(1)
	for i in 8:
		var d:=_dir(i*2.4)
		var p:=Vector3(d.x*1.27,0,d.z*.67)
		var r:=rng.randf_range(.44,.922)
		var h:=rng.randf_range(.22,1.046)
		var stone:=Color("b1a289").darkened(rng.randf_range(.0,.37))
		var upper:=p+Vector3.UP*h-d*.19
		for j in 6:
			var a:=_dir(TAU*j/6.+i)
			var b:=_dir(TAU*(j+1)/6.+i)
			var foot:=p-Vector3.UP*.08
			var x:=upper+a*r*.67+Vector3.UP*a.x*.122
			var y:=upper+b*r*.67+Vector3.UP*b.x*.122
			_face(x,y,upper+Vector3.UP*.031,stone.lightened(.11),1)
			_face(foot+a*r,x,y,stone,1)
			_face(foot+a*r,y,foot+b*r,stone.darkened(.16),1)
	return s.commit()

func fill(meshes:Dictionary):
	rng.seed=82019
	meshes["Blossoms"]=_flowers()
	meshes["Brush"]=_shrubs()
	meshes["Meadow"]=_meadow()
	meshes["Bedrock"]=_crag()
