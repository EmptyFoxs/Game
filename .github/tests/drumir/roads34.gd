extends "wander28.gd"
const Road=preload("res://bank34/roads.gd")
const Map34=preload("res://wild/geo.gd")

func sample()->Dictionary:
	var counts:={}
	for batch in w.chunks[Vector2i.ZERO].root.get_children():
		if not String(batch.name).begins_with("Road34_"):continue
		verify(batch.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"mobile shadow budget")
		verify(batch.visible==(g.quality>0),"foliage on/off")
		var multi:MultiMesh=batch.multimesh
		if batch.visible:
			verify(multi.visible_instance_count==ceili(multi.instance_count*[0.,.34,.73,1.][g.quality]),"instance budget")
			verify(multi.mesh!=null,"live geometry")
		counts[batch.name]=[multi.instance_count,multi.get_instance_transform(0)]
	verify(not counts.is_empty(),"starter road verges")
	return counts

func run():
	var r=Road.new()
	for k in Map34.CELLS:verify(r.cells.has(k),"unlinked "+str(k))
	var joins:=0
	for k in r.cells:
		for pair in [[Vector2i.RIGHT,1,2],[Vector2i.LEFT,2,1],[Vector2i.DOWN,4,8],[Vector2i.UP,8,4]]:
			if not int(r.cells[k])&int(pair[1]):continue
			var next:Vector2i=k+pair[0]
			verify((int(r.cells.get(next,0))&int(pair[2]))!=0,"one way seam")
			if pair[1] in [2,8]:continue
			joins+=1
			var axis:=Vector2(pair[0])
			for i in range(-36,37):
				var cross:=axis.orthogonal()*float(i)*.25
				var left:=Road.distance(24.*axis+cross,r.cells[k],r.edges(k),k in Map34.CELLS)
				var right:=Road.distance(-24.*axis+cross,r.cells[next],r.edges(next),next in Map34.CELLS)
				verify(is_equal_approx(minf(4.,left),minf(4.,right)),"verge boundary "+str(k))
	path="user://roads34_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.draft.preset()
	g.command("enter")
	g.display16.adaptive=false
	g.quality=3
	g.tune_rendering()
	g.command("world_open")
	var before:=sample()
	for q in [0,1,2,3]:
		g.quality=q
		g.tune_rendering()
		verify(sample()==before,"stable verge layout")
	w.stream(Vector2(145,0),true)
	verify(not w.chunks.has(Vector2i.ZERO),"cell eviction")
	w.stream(w.pos(),true)
	verify(sample()==before,"repeatable regeneration")
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("ROADS34 ",joins," edges, ",checks," checks ",failures.size()," failures")
	quit(int(not failures.is_empty()))
