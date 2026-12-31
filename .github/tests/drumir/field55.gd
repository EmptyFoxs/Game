extends "range34.gd"

# Rasterise actual wind-bearing triangles in a 24 m window on the two
# DEV54 field cameras. One owner per 8 cm square. No wind, shader scaling, occlusion or lighting.
# Ignore rigid ribs and stones even when they also have a colour UV.
const SPOTS:={1:Vector2(352.5854,51.),2:Vector2(418.6299,-111.)}
# Counts on 9d60abc: roots, triangles, covered samples, overlapping plants.
const BASELINE:={
	1:[[0,0,0,0],[191,4422,2101,7],[382,14812,6195,35],[500,27572,10592,80]],
	2:[[0,0,0,0],[139,3554,1206,0],[264,10436,3832,3],[360,21100,6707,19]]
}
const WIDTH:=300
var cover55:=PackedInt32Array()
var layers55:=0
var roots55:=0
var links55:=0
var triangles55:=0

func draw55(batch:MultiMesh,items:Array,offset:Vector2,entry:Dictionary,under:bool):
	var data:=batch.mesh.surface_get_arrays(0)
	var vertices:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var ids:PackedInt32Array=data[Mesh.ARRAY_INDEX]
	var winds:PackedVector2Array=data[Mesh.ARRAY_TEX_UV]
	var pieces=data[Mesh.ARRAY_TEX_UV2]
	verify(items.size()==batch.instance_count,"draw count")
	for j in batch.visible_instance_count:
		var pose:Transform3D=items[j]
		var pos:=offset+Vector2(pose.origin.x,pose.origin.z)
		if maxf(absf(pos.x),absf(pos.y))>13.5:continue
		var local:=Vector2(pose.origin.x,pose.origin.z)
		var road:=Road.distance(local,entry.key[7],entry.key[8],entry.key[5])
		var width:=pose.basis.x.length()
		verify(width<=2.181,"finite foliage spread")
		verify(road-width*(.57 if under else .46)>=.919,"position clear of the track")
		verify(width<=1.521 or road>=2.55,"wide undergrowth only beyond the shoulder")
		roots55+=1
		triangles55+=ids.size()/3
		var points:=PackedVector2Array()
		for v in vertices:
			var p:=pose.basis*v
			points.append((pos+Vector2(p.x,p.z))*12.5+Vector2.ONE*(WIDTH/2))
		var touching:=false
		for i in range(0,ids.size(),3):
			if winds[ids[i]].x<9.5 or (pieces!=null and pieces[ids[i]].y>.5):continue
			var a:=points[ids[i]]
			var b:=points[ids[i+1]]
			var c:=points[ids[i+2]]
			if absf((b-a).cross(c-a))<.00001:continue
			var lo:=a.min(b).min(c).floor()
			var hi:=a.max(b).max(c).ceil()
			for y in range(maxi(0,int(lo.y)),mini(WIDTH,int(hi.y))):
				for x in range(maxi(0,int(lo.x)),mini(WIDTH,int(hi.x))):
					if Geometry2D.point_is_inside_triangle(Vector2(x+.5,y+.5),a,b,c):
						var k:=y*WIDTH+x
						if not cover55[k]:layers55+=1
						elif cover55[k]!=roots55:touching=true
						cover55[k]=roots55
		if touching:links55+=1

func survey55(id:int,q:int):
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
				draw55(row.multimesh,items,entry.key[2]-SPOTS[id],entry,key=="Outwash34")
	var baseline:Array=BASELINE[id][q]
	verify(roots55==baseline[0] and triangles55==baseline[1],"unchanged instances and triangles")
	if q==0:
		verify(not layers55 and not links55,"hidden at Retro")
	else:
		verify(layers55>baseline[2]*1.6 and links55>baseline[3]*1.5,"larger and connected patches")
	print("FIELD55 ",id," q",q," roots ",roots55," triangles ",triangles55," samples ",layers55," touching ",links55)

func run():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://field55_%d.cfg"%Time.get_ticks_usec()
	await start()
	for key in ["class0","next","next","enter","world_open"]:await press(key)
	g.muted=true
	g.display16.adaptive=false
	for id in SPOTS:
		w.enter(SPOTS[id])
		await process_frame
		verify(w.region(w.pos())==id,"camera region")
		for q in [0,1,2,3]:survey55(id,q)
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("FIELD55 ",checks," checks ",failures.size()," failures")
	quit(int(not failures.is_empty()))
