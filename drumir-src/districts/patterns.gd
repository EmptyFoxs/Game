extends RefCounted

# Guild tradition, market-square inlay, portal frame, magical light,
# background, and airborne material for each of the 36 provinces.
const STYLES = [
	["garden","iris","leaf","55ebce","orchards","petal"],
	["camp","hide","bone","ffae52","mesas","sand"],
	["bone","spine","bone","f9c275","spines","ash"],
	["forum","broken","lintel","dca7f7","arches","sand"],
	["grove","rings","root","abe776","orchards","leaf"],
	["grove","iris","leaf","86f3bc","tallwood","leaf"],
	["spire","eclipse","claw","9de5a6","spires","wisp"],
	["caravan","kilim","lintel","ffba45","mesas","sand"],
	["lodge","hide","root","ffe399","pines","leaf"],
	["pier","deck","anchor","7af5f3","ships","mote"],
	["terrace","step","lintel","ff7841","mesas","sand"],
	["stave","flake","fang","94eeff","snow","snow"],
	["foundry","cog","anchor","ffc95b","mesas","ash"],
	["prism","quartz","shard","62e5ff","crystals","wisp"],
	["court","compass","lintel","7adaff","ships","mote"],
	["spire","eclipse","claw","d47ae7","spires","wisp"],
	["spire","vault","shard","68e6c6","arches","mote"],
	["bone","broken","bone","dfabab","spines","ash"],
	["chapel","altar","claw","f261a6","spires","wisp"],
	["bone","spine","claw","bc7bf9","spines","ash"],
	["chapel","clock","shard","a785ff","ruins","wisp"],
	["pier","compass","anchor","5de8fb","ships","mote"],
	["foundry","cog","anchor","f89a50","ships","ash"],
	["prism","quartz","shard","64e3ff","crystals","mote"],
	["pagoda","lotus","leaf","f989ac","orchards","petal"],
	["stave","flake","anchor","a6e5ff","snow","snow"],
	["foundry","fissure","claw","ff8037","basalt","ember"],
	["gaol","iron","lintel","e98c52","ruins","ash"],
	["garden","paw","leaf","8ee092","orchards","leaf"],
	["prism","rings","root","b3a5f2","spines","ash"],
	["infernal","fissure","claw","ff542e","basalt","ember"],
	["terrace","kilim","lintel","ffd466","mesas","sand"],
	["grove","lotus","root","acfc65","tallwood","petal"],
	["pagoda","step","shard","54ffc8","orchards","petal"],
	["gaol","vault","claw","b092ff","spires","wisp"],
	["forum","altar","lintel","ffde85","arches","sand"]
]
const AIR=preload("res://districts/air.gdshader")
const VEIL=preload("res://districts/veil.gdshader")
const MOTES={
	"petal":[0,"ffb1b8",.053],"leaf":[0,"c5bc47",.051],
	"snow":[1,"edf9ff",.039],"sand":[2,"dca974",.024],
	"ember":[3,"ff7935",.035],"ash":[0,"938188",.036],
	"mote":[2,"fff2aa",.029],"wisp":[3,"b1efff",.033]
}

# A single opaque batch of tiny diamonds. Wind and vertical drift live in
# the vertex shader and need no emitter, node updates or transparent sort.
static func air(parent:Node3D,n:int):
	var description:Array=MOTES[STYLES[n][5]]
	var density:=554 if description[0]==1 else 241
	var random:=RandomNumberGenerator.new()
	random.seed=16521+n*873
	var vertices:=PackedVector3Array()
	var uvs:=PackedVector2Array()
	var indices:=PackedInt32Array()
	for i in density:
		var root:=Vector3(random.randf_range(-20.,20.),random.randf_range(.1,6.1),random.randf_range(-20.,20.))
		var s:float=description[2]*random.randf_range(.61,1.12)
		for j in 4:
			vertices.append(root)
			uvs.append(Vector2(cos(j*PI*.5),sin(j*PI*.5))*s)
		for j in [0,1,2,2,3,0]:indices.append(i*4+j)
	var a:=[]
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX]=vertices
	a[Mesh.ARRAY_TEX_UV]=uvs
	a[Mesh.ARRAY_INDEX]=indices
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	mesh.custom_aabb=AABB(Vector3(-25,-1,-25),Vector3(50,9,50))
	var mat:=ShaderMaterial.new()
	mat.shader=AIR
	mat.set_shader_parameter("tint",Color(description[1]))
	mat.set_shader_parameter("motion",description[0])
	var motes:=MeshInstance3D.new()
	motes.name="Drift"
	motes.mesh=mesh
	motes.material_override=mat
	motes.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(motes)

static func veil(parent:Node3D,n:int)->ShaderMaterial:
	var mat:=ShaderMaterial.new()
	mat.shader=VEIL
	mat.set_shader_parameter("shade",Color(STYLES[n][3]))
	mat.set_shader_parameter("twist",1. if n%2==0 else -1.)
	var plane:=QuadMesh.new()
	plane.size=Vector2(2.284,2.284)
	var screen:=MeshInstance3D.new()
	screen.mesh=plane
	screen.material_override=mat
	screen.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	screen.position=Vector3(0,1.505,.016)
	parent.add_child(screen)
	return mat
