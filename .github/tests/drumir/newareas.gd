extends SceneTree
func _initialize():
	go.call_deferred()

func go():
	var start:=Time.get_ticks_msec()
	for m in 48:
		var region:=floori(m / 4.)
		var area=preload("res://lands/realm.gd").new()
		root.add_child(area)
		area.build(region,m)
		assert(area.get_child_count()>7)
		assert(area.get_child(0).mesh is PlaneMesh)
		for batch in area.get_children():
			assert(!(batch is CollisionObject3D))
			if batch is MultiMeshInstance3D:
				assert(batch.multimesh.mesh!=null)
				assert(batch.multimesh.instance_count>0)
				assert(batch.material_override!=null)
		area.free()
	print("48 areas built in ",Time.get_ticks_msec()-start,"ms")
	quit()
