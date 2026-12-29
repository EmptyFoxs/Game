extends "terraces34.gd"
const Style=preload("res://delves/spires34.gd")

func sculpture():return Style.new()

var danger_floors:=0

func scene(id:int,floor_id:int,vault:bool):
	await super.scene(id,floor_id,vault)
	if id!=34 or not failures.is_empty():return
	var h=l.hollows
	verify(h._traps.size()==l.data.traps.size() and not h._traps.is_empty(),"danger cells")
	if not failures.is_empty():return
	danger_floors+=1
	for j in h._traps.size():
		var node:MeshInstance3D=h._traps[j]
		verify(node.visible and g.xz(node.position)==l.data.traps[j] and node.mesh==h._oath_spikes,"actual trap")
	var mesh:Mesh=h._oath_spikes
	var arrays=mesh.surface_get_arrays(0)
	var count:=0
	for v:Vector3 in arrays[Mesh.ARRAY_VERTEX]:
		if is_equal_approx(Vector2(v.x,v.z).length_squared(),.72):count+=1
	verify(count==64 and mesh.get_surface_count()==1,"hazard radius")
	h.disarm(0)
	g.quality=0
	g.tune_rendering()
	verify(h._traps[0].mesh==h._retro_spikes and not h._traps[0].visible,"disarmed retro")
	g.quality=3
	g.tune_rendering()
	verify(h._traps[0].mesh==mesh and not h._traps[0].visible,"disarmed ultra")
	if vault:verify(danger_floors==4,"three floors and vault")

func run():
	await catalogue("SPIRES34",Style.W6,20)
