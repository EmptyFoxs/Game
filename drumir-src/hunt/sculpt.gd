extends RefCounted

# A set of vertex-painted cross-sections swept along a principal axis.
# Joint geometry stays in bind space. Cached surfaces are shared between instances.
static var _cache: Dictionary = {}
static var _surface: ShaderMaterial
var _tool: SurfaceTool
var _key: String
var _rand:=RandomNumberGenerator.new()

static var _coats24:={}
class MobileProp24 extends MeshInstance3D:
	# Mel is mounted directly in the hall. His modeller would otherwise
	# be destroyed when stage() returns, invalidating the refit Callable.
	var modeller:RefCounted
	func _enter_tree():
		if not is_in_group(&"sculpt24"):add_to_group(&"sculpt24")
		refit_sculpt24()

	func refit_sculpt24():
		get_meta(&"refit24").call(self,get_tree().get_meta(&"sculpt24",1))

var species24:=""
var _tier24:=0
var _count24:=0
var splay28:=Vector2.ZERO
var _trunk28:=false

func part(parent:Node3D,key:String,recipe:Callable,trunk28:=false)->MeshInstance3D:
	var piece:=MobileProp24.new() if species24=="miner" else MeshInstance3D.new()
	piece.name=key
	if trunk28:piece.set_meta(&"crest28",true)
	if piece is MobileProp24:piece.modeller=self
	var level:=1
	if species24!="":
		if parent.is_inside_tree():level=parent.get_tree().get_meta(&"sculpt24",1)
		piece.set_meta(&"refit24",_refit24.bind(key,recipe))
	_refit24(piece,level,key,recipe)
	parent.add_child(piece)
	return piece

func _coat24()->ShaderMaterial:
	if _tier24<2:
		if not _surface:
			_surface=ShaderMaterial.new()
			_surface.shader=preload("res://hunt/fauna.gdshader")
		return _surface
	var family:=0
	if species24 in ["frost","lynx","bison","owl","moth","miner"]:family=1
	if species24 in ["ember","drummer","prism","treant","tortoise"]:family=2
	var index:=10*_tier24+family
	if not _coats24.has(index):
		var shader:=ShaderMaterial.new()
		shader.shader=preload("res://sculpt24/coat.gdshader")
		shader.set_shader_parameter("family",family)
		shader.set_shader_parameter("precise",_tier24==3)
		_coats24[index]=shader
	return _coats24[index]

# A refit replaces each surface in place. No joint, planted foot, flash,
# contact socket or animation clock is reset while switching modes.
func _refit24(piece:MeshInstance3D,level:int,key:String,recipe:Callable):
	var slot:=key if level<2 else "24/"+str(level)+"/"+key
	if not _cache.has(slot):
		_tier24=level
		_count24=0
		_rand.seed=key.hash()
		_tool=SurfaceTool.new()
		_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		_tool.set_material(_coat24())
		_trunk28=level>=2 and piece.get_meta(&"crest28",false)
		if _trunk28:_tool.set_uv(Vector2.ZERO)
		recipe.call()
		if _trunk28:
			# Distance discards the moving fringe, never the underlying body.
			var base_indices:PackedInt32Array=_tool.commit_to_arrays()[Mesh.ARRAY_INDEX]
			preload("res://foe28/crest.gd").add(self,species24)
			var data:=_tool.commit_to_arrays()
			var mesh:=ArrayMesh.new()
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data,[],{.028:base_indices})
			mesh.surface_set_material(0,_coat24())
			_cache[slot]=mesh
		else:
			if level<2:_tool.index()
			_cache[slot]=_tool.commit()
		_tool=null
	piece.mesh=_cache[slot]

func _vertex(pos:Vector3,n:Vector3,c:Color):
	_tool.set_normal(n)
	_tool.set_color(c)
	_tool.add_vertex(pos)

func _face(a:Vector3,b:Vector3,c:Vector3,na:Vector3,nb:Vector3,nc:Vector3,col:Color,facets:float):
	if _tier24>=2:
		# Hand-authored membranes in the moth and drake use explicit faces.
		for j in 3:_tool.add_index(_count24+j)
		_count24+=3
	var nn:Vector3=(c-a).cross(b-a).normalized()
	var color:Color=col.darkened(_rand.randf_range(0,.18*facets))
	_vertex(a,na.lerp(nn,facets).normalized(),color)
	_vertex(b,nb.lerp(nn,facets).normalized(),color)
	_vertex(c,nc.lerp(nn,facets).normalized(),color)

func _loft(origin:Vector3,y:Vector3,x:Vector3,z:Vector3,rings:Array,c:Color,n:int,facets:float,shine:float):
	if _tier24>=2:
		var large:=maxf(x.length(),z.length())>.077
		n=ceili(n*(1.48 if _tier24==3 else 1.18)) if large else n+int(_tier24==3)
		facets*=.17
	var tangent:=x.normalized()
	var bitangent:=z.normalized()
	var normal:=y.normalized()
	var points:=PackedVector3Array()
	var normals:=PackedVector3Array()
	c=c.srgb_to_linear()
	c.a=1.-shine
	var skew:=_rand.randf_range(-.23,.23)
	for i in rings.size():
		var a:Vector2=rings[maxi(i-1,0)]
		var b:Vector2=rings[mini(i+1,rings.size()-1)]
		var d:Vector2=(b-a).normalized()
		for j in n:
			var angle:=j*TAU/n+skew
			var u:=cos(angle)
			var v:=sin(angle)
			var r:float=rings[i].y*_rand.randf_range(1.-facets*.115,1.+facets*.115)
			points.append(origin+y*rings[i].x+r*(x*u+z*v))
			normals.append((tangent*(u*d.x/x.length())+bitangent*(v*d.x/z.length())-normal*(d.y/y.length())).normalized())
		if _tier24>=2:
			var col24:=c.darkened(.22*(1.-float(i)/(rings.size()-1)))
			for j in n:
				_vertex(points[i*n+j],normals[i*n+j],col24)
				if i:
					var l:=_count24-n+j
					var m:=_count24-n+(j+1)%n
					_tool.add_index(l)
					_tool.add_index(m+n)
					_tool.add_index(l+n)
					_tool.add_index(l)
					_tool.add_index(m)
					_tool.add_index(m+n)
			_count24+=n
			continue
		if i<1:continue
		var col:Color=c.darkened(.22*(1.-float(i)/(rings.size()-1)))
		for j in n:
			var l: int=(i-1)*n+j
			var m: int=(i-1)*n+(j+1)%n
			_face(points[l],points[m+n],points[l+n],normals[l],normals[m+n],normals[l+n],col,facets)
			_face(points[l],points[m],points[m+n],normals[l],normals[m],normals[m+n],col,facets)

func oval(o:Vector3,r:Vector3,c:Color,facets:=.18,glow:=0.,n:=9,angle:=0.):
	var rgs:=[Vector2(-1,.03),Vector2(-.76,.66),Vector2(-.32,.95),Vector2(.31,.96),Vector2(.76,.67),Vector2(1,.03)]
	if facets>.66:rgs=[Vector2(-1,.12),Vector2(-.72,.80),Vector2(.12,1.05),Vector2(.8,.72),Vector2(1,.04)]
	if _tier24>=2:
		var number:=5
		if r.length()>.14:number=10 if _tier24==3 else 7
		elif _tier24==3:number=6
		rgs.clear()
		for i in number+1:
			var a:=PI*i/number-PI*.5
			rgs.append(Vector2(sin(a),maxf(.002,cos(a))))
	_loft(o,Vector3.UP.rotated(Vector3.RIGHT,angle)*r.y,Vector3.RIGHT*r.x,Vector3.BACK.rotated(Vector3.RIGHT,angle)*r.z,rgs,c,n,facets,glow)

func shaft(a:Vector3,b:Vector3,r1:float,r2:float,c:Color,facets:=.4,glow:=0.,n:=7,flat:=1.):
	var y:=b-a
	var lateral:=Vector3.RIGHT if absf(y.normalized().x)<.82 else Vector3.BACK
	var z:=lateral.cross(y).normalized()
	var x:=y.cross(z).normalized()
	var thick:=maxf(r1,r2)
	var sections:=[Vector2(0,.01),Vector2(.11,r1/thick),Vector2(.76,lerpf(r1,r2,.63)/thick),Vector2(.94,r2/thick),Vector2(1,.01)]
	_loft(a,y,x*thick,z*thick*flat,sections,c,n,facets,glow)

func fang(a:Vector3,b:Vector3,r:float,c:Color,glow:=0.,facets:=.83,n:=6):
	var y:=b-a
	var lateral:=Vector3.RIGHT if absf(y.normalized().x)<.82 else Vector3.BACK
	var z:=lateral.cross(y).normalized()
	var x:=y.cross(z).normalized()
	_loft(a,y,x*r,z*r,[Vector2(-.08,.12),Vector2(.08,1.),Vector2(.57,.53),Vector2(1.,.017)],c,n,facets,glow)

# Tapered, curved structures (whiskers, antennae, horns, ridged shells).
func curl24(a:Vector3,b:Vector3,c:Vector3,r:float,t:float,color:Color,heat:=0.):
	var steps:=8 if _tier24==3 else 5
	var n:=9 if r>.042 else 5
	var axis:=a.direction_to(b)
	var x:=axis.cross(Vector3.UP if absf(axis.y)<.9 else Vector3.BACK).normalized()
	var shade:=color.srgb_to_linear()
	shade.a=1.-heat
	for i in steps+1:
		var u:=float(i)/steps
		if _trunk28:_tool.set_uv(splay28*u*u)
		var p:=a.lerp(b,u).lerp(b.lerp(c,u),u)
		axis=(b-a).lerp(c-b,u).normalized()
		x=x.slide(axis).normalized()
		var z:=x.cross(axis)
		for j in n:
			var angle:=TAU*j/n
			var normal:=x*cos(angle)+z*sin(angle)
			_vertex(p+normal*lerpf(r,t,u),normal,shade.darkened(.28*(1.-u)))
			if i:
				var l:=_count24-n+j
				var m:=_count24-n+(j+1)%n
				_tool.add_index(l)
				_tool.add_index(m+n)
				_tool.add_index(l+n)
				_tool.add_index(l)
				_tool.add_index(m)
				_tool.add_index(m+n)
		_count24+=n
