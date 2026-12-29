extends "passes34.gd"

const Voyage=preload("res://wild/tales/voyage.gd")

# Import genuine Voyage save fields through its normal validation, separately
# from the subsequent 6 fresh arrival fixtures and touch interactions.
func _aftermath(id:int,lit:int,rope:String,ending:int)->Array:
	var cfg:=ConfigFile.new()
	cfg.set_value("beacons","voyage",{"started":true,"lit":lit,"rescue":rope,"outcome":ending})
	var state:=Voyage.new()
	state.read_save(cfg)
	var street:=Streets.new()
	street.harbour(state)
	var outcome:=[]
	for indoor in [false,true]:
		var room:=Node3D.new()
		root.add_child(room)
		var data:=street.interior(room,id,"inn") if indoor else street.city(room,id)
		var decor:=room.get_node("Halls34")
		verify(decor.sea.lights==state.lit_mask and decor.sea.ending==state.outcome,"same six lamps")
		var mesh:ArrayMesh=decor.batch.mesh
		var buffers:=mesh.surface_get_arrays(0)
		var lights:=0
		for uv in buffers[Mesh.ARRAY_TEX_UV]:
			if uv.x==4.:lights+=1
		verify(mesh.get_surface_count()==1 and buffers[Mesh.ARRAY_INDEX].size()<8200*3,"one surface after voyage")
		outcome.append(lights)
		if indoor:
			for site in data.sites:
				if site.key=="citizen_tale":
					verify((site.say!=Hall.REPLY[id][1])==state.lit(id),"local consequence")
					outcome.append(site.say)
		room.free()
	verify(outcome.size()==3,"two visits and a witness")
	return outcome

func run():
	_switch(3)
	for id in range(21,27):
		var cold:=_aftermath(id,0,"",0)
		var lit:=_aftermath(id,31,"skiff",3)
		verify(lit[0]>cold[0] and lit[1]>cold[1],"new lens and bar light "+str(id))
	var rescued:=_aftermath(21,1,"skiff",0)
	var salvage:=_aftermath(21,1,"cargo",0)
	verify(rescued[0]!=salvage[0] and rescued[2]!=salvage[2],"rope decision")
	var a:=_aftermath(26,31,"cargo",1)
	var b:=_aftermath(26,31,"cargo",2)
	var c:=_aftermath(26,31,"skiff",3)
	verify(a[2]!=b[2] and a[2]!=c[2] and b[2]!=c[2] and c[0]>a[0],"three endings")
	await _suite([21,22,23,24,25,26],"PORTS34")
