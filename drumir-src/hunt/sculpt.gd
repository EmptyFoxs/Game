extends RefCounted

# A set of vertex-painted cross-sections swept along a principal axis.
# Joint geometry stays in bind space. Cached surfaces are shared between instances.
static var _cache: Dictionary = {}
static var _surface: ShaderMaterial
var _tool: SurfaceTool
var _key: String
var _rand:=RandomNumberGenerator.new()

func part(parent: Node3D, key:String, recipe:Callable) -> MeshInstance3D:
	if not _cache.has(key):
		if not _surface:
			_surface=ShaderMaterial.new()
			_surface.shader=preload("res://hunt/fauna.gdshader")
		_rand.seed=key.hash()
		_tool=SurfaceTool.new()
		_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		_tool.set_material(_surface)
		recipe.call()
		_tool.index()
		_cache[key]=_tool.commit()
		_tool=null
	var piece:=MeshInstance3D.new()
	piece.name=key
	piece.mesh=_cache[key]
	parent.add_child(piece)
	return piece

func _vertex(pos:Vector3,n:Vector3,c:Color):
	_tool.set_normal(n)
	_tool.set_color(c)
	_tool.add_vertex(pos)

func _face(a:Vector3,b:Vector3,c:Vector3,na:Vector3,nb:Vector3,nc:Vector3,col:Color,facets:float):
	var nn:Vector3=(c-a).cross(b-a).normalized()
	var color:Color=col.darkened(_rand.randf_range(0,.18*facets))
	_vertex(a,na.lerp(nn,facets).normalized(),color)
	_vertex(b,nb.lerp(nn,facets).normalized(),color)
	_vertex(c,nc.lerp(nn,facets).normalized(),color)

func _loft(origin:Vector3,y:Vector3,x:Vector3,z:Vector3,rings:Array,c:Color,n:int,facets:float,shine:float):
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
