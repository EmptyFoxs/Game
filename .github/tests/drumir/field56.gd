extends "field55.gd"

# Fixed approach points from fieldglass34 at c8a831c, sampled using the
# same 8 cm grid as field55. Count only wind-bearing leaves, not rock.
const SPOTS56:={
	5:Vector2(562.6299,15.),8:Vector2(586.6294,159.),
	12:Vector2(-685.3701,-303.),13:Vector2(-640.6177,-111.)
}

# DEV55. Each row is roots, triangles, covered samples, plants in contact.
const CONTROL56:={
	5:[[217,5168,2442,11],[450,18101,8211,78],[615,35952,14964,190]],
	8:[[275,6606,2396,10],[575,22996,8436,77],[805,48212,17247,212]],
	12:[[152,3014,1408,3],[326,10934,4984,25],[447,21900,8987,59]],
	13:[[150,3844,1819,0],[301,11943,4406,4],[416,22415,6737,12]]
}

# Check the real indexed vertices instead of welded faces. A leaf that
# intersects a stem at rest can still separate during a gust.
func rooted56(mesh:ArrayMesh,tag:String):
	var data:=mesh.surface_get_arrays(0)
	var points:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var winds:PackedVector2Array=data[Mesh.ARRAY_TEX_UV]
	var layers=data[Mesh.ARRAY_TEX_UV2]
	var ids:PackedInt32Array=data[Mesh.ARRAY_INDEX]
	var linked:={}
	var stems:={}
	for j in points.size():
		var v:=points[j]
		verify(Vector2(v.x,v.z).length()<=.46,tag+" within shoulder envelope")
		if winds[j].x<9.5:continue
		stems[v]=true
		verify(absf(winds[j].y-maxf(0.,v.y))<.001,tag+" wind by height")
		if layers!=null:verify(layers[j].y==0.,tag+" flexible leaf")
		if v.y<0.:linked[v]=true
	var previous:=-1
	while linked.size()!=previous:
		previous=linked.size()
		for i in range(0,ids.size(),3):
			if winds[ids[i]].x<9.5:continue
			if linked.has(points[ids[i]]) or linked.has(points[ids[i+1]]) or linked.has(points[ids[i+2]]):
				for j in 3:linked[points[ids[i+j]]]=true
	verify(not stems.is_empty() and linked.has_all(stems.keys()),tag+" rooted leaves")

func survey56(id:int,q:int):
	cover55.resize(WIDTH*WIDTH)
	cover55.fill(0)
	roots55=0
	links55=0
	layers55=0
	triangles55=0
	w.scenery.quality=q
	w.scenery.update_detail(w.chunks)
	for k in w.chunks:
		var stamp_id:int=w.SEED+(k.x+27)*901+(k.y+27)*82117
		var rows=w.chunks[k].root.find_children("Road34_*","MultiMeshInstance3D",true,false)
		rows.append_array(w.chunks[k].root.find_children("Outwash34","MultiMeshInstance3D",true,false))
		if rows.is_empty():continue
		var entry:Dictionary=w.scenery.pasture.recent[stamp_id]
		for row in rows:
			verify(row.is_visible_in_tree()==(q>0) and not row.cast_shadow,"retro and shadows")
			if q:
				var key:=String(row.name).trim_prefix("Road34_")
				var items:Array=entry.fill if key=="Outwash34" else entry.draw[key]
				draw55(row.multimesh,items,entry.key[2]-SPOTS56[id],entry,key=="Outwash34")
	if not q:
		verify(roots55==0 and triangles55==0 and layers55==0 and links55==0,"Retro hides both layers")
	else:
		var ref:Array=CONTROL56[id][q-1]
		var tag:="%d q%d"%[id,q]
		verify(roots55==ref[0] and triangles55==ref[1],tag+" same roots and triangle budget")
		verify(layers55>ref[2]*1.7 and links55>ref[3]*1.75,tag+" larger connected patches")
	print("FIELD56 ",id," q",q," roots ",roots55," triangles ",triangles55," samples ",layers55," touching ",links55)

func run():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://field56_%d.cfg"%Time.get_ticks_usec()
	var maker:=preload("res://bank34/scree34.gd").new()
	for q in [1,2,3]:
		for kind in ["hazel","bilberry"]:rooted56(maker.make(kind,q),kind)
		for kind in ["ore","chalk"]:rooted56(maker.create(kind,q),kind)
	await start()
	for key in ["class0","next","next","enter","world_open"]:await press(key)
	g.muted=true
	g.display16.adaptive=false
	for id in SPOTS56:
		w.enter(SPOTS56[id])
		await process_frame
		verify(w.region(w.pos())==id,"camera region")
		for q in [0,1,2,3]:survey56(id,q)
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("FIELD56 ",checks," checks ",failures.size()," failures ",failures.slice(0,3))
	quit(int(not failures.is_empty()))
