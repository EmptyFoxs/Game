extends RefCounted

const Front=preload("res://districts/architecture.gd")
const District=preload("res://districts/wards.gd")
const Caves=preload("res://delves/strata.gd")
const Egress=preload("res://delves/egress34.gd")
const Watchgate=preload("res://journey/watchgate34.gd")
var meshes:={}

func _city_mesh(i:int,tier:int)->ArrayMesh:
	var q:=mini(tier,Watchgate.HIGH)
	var key:="door%d/q%d"%[i,q]
	if not meshes.has(key):
		if q==0:
			var district:=Front.new()
			district.province=i
			meshes[key]=district.build(District.LIST[i][1],District.LIST[i][3],"cellar")
		else:meshes[key]=Watchgate.new().carve(i,q)
	return meshes[key]

func anchors(w,i:int,c:Vector2,spec:Array,things:Array):
	var q:Vector2=w.g.locals.DEPTH+Vector2(0,4.3)
	spec.append(q)
	things.append({"key":"vault"+str(i),"kind":"vault","area":i,"pos":c+q,"title":"Зал · "+w.g.locals.vault_name(i)})
	for cave in [false,true]:
		var entry:Vector2=w.g.locals.DEPTH if cave else w.g.locals.DOOR
		spec.append(entry)
		things.append({"kind":"depth" if cave else "door","key":("depth" if cave else "door")+str(i),
			"title":Caves.BOOK[i][0] if cave else District.LIST[i][0],"area":i,"pos":c+entry})
func build(w,item:Dictionary,holder:Node3D,blocks:Array):
	var i:int=item.area
	if item.kind in ["vault","depth"]:
		var vault:bool=item.kind=="vault"
		var mark=Egress.new().emblem(i,vault,Egress.conquered(w.g.locals,i,vault))
		item.threshold34=Egress.fix(holder,mark,w.places._material,w.g.detail_quality(),.99)
	if item.kind=="vault":
		var gate:=MeshInstance3D.new()
		if not meshes.has(item.key):meshes[item.key]=preload("res://journey/threshold.gd").new().build(i)
		gate.mesh=meshes[item.key]
		gate.material_override=w.places._material
		gate.rotation.y=.99
		gate.position=Vector3(-1.23,0,-.83)
		holder.add_child(gate)
		blocks.append(Vector3(item.pos.x-1.23,item.pos.y-.83,.84))
		return
	var cave:bool=item.kind=="depth"
	var direction:=1. if cave else -1.
	var node:=MeshInstance3D.new()
	if cave:
		if not meshes.has(item.key):
			var model:=Front.new()
			model.province=i
			meshes[item.key]=model.build(District.LIST[i][1],District.LIST[i][3],"dungeon")
		node.mesh=meshes[item.key]
	else:
		node.name="Watchgate34"
		item.gate34=node
		node.mesh=_city_mesh(i,w.g.detail_quality())
	node.material_override=w.places._material
	node.rotation.y=.99 if cave else -.71
	node.position=Vector3(-direction*2.07,0.,-1.42)
	holder.add_child(node)
	for dz in [-1.,0.,1.]:
		blocks.append(Vector3(item.pos.x+node.position.x,item.pos.y+node.position.z+dz*(1.4 if cave else 1.),1.32))
	var flame:=OmniLight3D.new()
	flame.omni_range=3.36
	flame.light_energy=1.84
	flame.light_color=Color("69cdee") if cave else Color("ffc477")
	flame.position=Vector3(-direction*.48,1.98,.16)
	holder.add_child(flame)

func detail(w,tier:int):
	for it in w.objs.values():
		if it.has("threshold34"):it.threshold34.visible=tier>0
		elif it.has("gate34"):it.gate34.mesh=_city_mesh(it.area,tier)
