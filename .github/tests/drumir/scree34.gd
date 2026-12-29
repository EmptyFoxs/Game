extends "woodline34.gd"

# Real streamed batches and the current game camera. Each region starts
# separately in the field, then the hero walks by touch. The reference
# uses the same MultiMesh, swapping in the prior mesh and soil settings.
const Flakes=preload("res://bank34/scree34.gd")
const Species=preload("res://bank34/sprigs.gd")
const Geo=preload("res://wild/geo.gd")
const PLACES:=[19,26,0,16,4,9,33,35]
var source:=Species.new()
var previous:={}
var tested:={}
var pairs_seen:=0
var shown:=[0,0,0,0]
var far:=[0,0,0,0]
var old_cost:=[0,0,0,0]
var new_cost:=[0,0,0,0]

func _original(base:String,q:int)->ArrayMesh:
	var key:=base+str(q)
	if not previous.has(key):previous[key]=source.make(base,q)
	return previous[key]

func _geometry():
	var maker:=Flakes.new()
	var stamps:={}
	for group in [Flakes.ROCKS,Flakes.TURF]:
		for id in group:
			var base:="shard" if group==Flakes.ROCKS else "green"
			var local:=Flakes.local_name(id,base)
			verify(base in Pasture.FORMS[Geo.BIOMES[id]] and Species.motif(id,base)==base,"secondary batch "+local)
			var last:=0
			for q in [1,2,3]:
				var mesh:=maker.create(local,q)
				var cost:=mesh.surface_get_array_index_len(0)/3
				verify(mesh.get_surface_count()==1 and cost>last and cost<=_original(base,q).surface_get_array_index_len(0)/3,"bounded replacement "+local)
				last=cost
				var data:=mesh.surface_get_arrays(0)
				var valid:=true
				var groups:={}
				for i in data[Mesh.ARRAY_VERTEX].size():
					var v:Vector3=data[Mesh.ARRAY_VERTEX][i]
					var n:Vector3=data[Mesh.ARRAY_NORMAL][i]
					var layer:Vector2=data[Mesh.ARRAY_TEX_UV2][i]
					groups[int(layer.x)]=true
					if not v.is_finite() or Vector2(v.x,v.z).length()>.46 or v.y>.51 or not n.is_normalized():valid=false
					if layer.x<8. or layer.x>11. or layer.y not in [0.,1.,2.]:valid=false
				# Per-piece wind suppression prevents detached rigid joints.
				var idx:PackedInt32Array=data[Mesh.ARRAY_INDEX]
				for i in range(0,idx.size(),3):
					var layer:Vector2=data[Mesh.ARRAY_TEX_UV2][idx[i]]
					for j in [1,2]:
						if layer!=data[Mesh.ARRAY_TEX_UV2][idx[i+j]]:valid=false
				verify(valid and groups.size()>=2 and mesh.get_aabb().position.y<0.,"footprint, layers, normals "+local)
				if q==3:
					var signature:=hash(data[Mesh.ARRAY_VERTEX])
					verify(not stamps.has(signature),"distinct shape "+local)
					stamps[signature]=local
	verify(stamps.size()==28,"regional relief")

func _frontage(id:int,q:int):
	var rows:=[]
	var surfaces:=[]
	var visible:=0
	var beyond:=0
	var before:=0
	var after:=0
	var shortest:=INF
	var exposed_bone:=0
	var covered_bone:=0
	for k in w.chunks:
		var chunk=w.chunks[k]
		var earth=chunk.root.get_node_or_null("Soil")
		if earth:surfaces.append(earth.material_override)
		var key:int=w.SEED+(k.x+27)*901+(k.y+27)*82117
		if not w.scenery.pasture.recent.has(key):continue
		var entry:Dictionary=w.scenery.pasture.recent[key]
		for batch in chunk.root.get_children():
			if not str(batch.name).begins_with("Road34_"):continue
			var area:int=batch.get_meta("area34")
			var base:=String(batch.name).trim_prefix("Road34_")
			var kind:=Species.motif(area,base)
			var local:=Flakes.local_name(area,kind)
			if local==kind:continue
			var buf:MultiMesh=batch.multimesh
			if q==0:
				verify(not batch.is_visible_in_tree(),"retro "+local)
				continue
			verify(not batch.cast_shadow and batch.is_visible_in_tree(),"no extra shadows "+local)
			verify(w.scenery.pasture.meshes[local+str(q)]==buf.mesh,"live "+local)
			var original:=_original(kind,q)
			var n:=buf.visible_instance_count
			before+=n*original.surface_get_array_index_len(0)/3
			after+=n*buf.mesh.surface_get_array_index_len(0)/3
			rows.append([buf,original,buf.mesh])
			if area!=id:continue
			var layout:Array=entry.draw[base]
			verify(n==ceili(layout.size()*[0.,.34,.73,1.][q]),"unchanged count "+local)
			for i in n:
				var loc:Transform3D=layout[i]
				var at:=Vector2(loc.origin.x,loc.origin.z)
				var d:=Road.distance(at,entry.key[7],entry.key[8],entry.key[5])
				shortest=minf(shortest,d-loc.basis.x.length()*.46)
				var p:Vector3=batch.global_transform*loc.origin
				var distance:=p.distance_to(g.hero.position)
				if distance>13. or not in_shot(p):continue
				visible+=1
				if distance>=6.:beyond+=1
				if id==19:
					# Static design check for the lead rib on the CPU. No
					# readback from the dummy headless rasterizer.
					var anchor:=Vector2(p.x,p.z)
					var shade:=sin(anchor.dot(Vector2(23.161,4.117)))
					var seed:=fposmod(shade*2.643+8.*.618034+anchor.y*.082,1.)
					var scour:=sin(anchor.dot(Vector2(.59,.93))+.42*shade)
					var growth:=smoothstep(.11,.82,seed)*smoothstep(-.28,.78,scour+.24*seed)
					if growth<.08:covered_bone+=1
					if growth>.61:exposed_bone+=1
	if q==0:return
	verify(shortest>=.919 and before>=after and after>0,"clear carriageway and budget "+str([id,q,shortest,before,after]))
	if id==19:verify(covered_bone>0 and exposed_bone>0,"mixed ash drift")
	verify(visible>=2 and beyond>0,"visible field beyond 6m "+str([id,q,visible,beyond]))
	shown[q]+=visible
	far[q]+=beyond
	old_cost[q]+=before
	new_cost[q]+=after
	tested[id]=true
	if q<3 and id!=19:return
	var tag:="scree-%02d-q%d"%[id,q]
	var camera:Transform3D=g.camera.global_transform
	var foot:Vector2=w.pos()
	var moment:float=w.travel_time
	for b in rows:b[0].mesh=b[1]
	for s in surfaces:s.set_shader_parameter("drift34",false)
	await photo(tag+"-before")
	for b in rows:b[0].mesh=b[2]
	for s in surfaces:s.set_shader_parameter("drift34",true)
	await photo(tag+"-after")
	verify(g.camera.global_transform==camera and foot==w.pos() and w.travel_time==moment,"pose, camera and field clock "+tag)
	print("SCREE34 ",tag," at ",foot," visible ",visible," far ",beyond," min road ",snappedf(shortest,.001)," old/new triangles in streamed replacements ",before,"/",after," buried/exposed lead ribs ",covered_bone,"/",exposed_bone)
	pairs_seen+=1

# woodline34.field_walk uses the same 20 steps and the same zoom for
# the three original problem areas. Also inspect five other approaches.
func compare(_tag:String,id:int,_clean:bool):
	g.update_camera(2.)
	var view:Transform3D=g.camera.global_transform
	g.hud.visible=false
	for q in [0,1,2,3]:
		grade(q)
		await _frontage(id,q)
		verify(view==g.camera.global_transform and g.sun.shadow_enabled,"fixed lens and shadows")
	g.hud.visible=true

func run():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://scree34_%d.cfg"%Time.get_ticks_usec()
	_geometry()
	await start()
	for key in ["class0","next","next","enter","world_open"]:await press(key)
	g.muted=true
	g.display16.adaptive=false
	for id in PLACES:
		if not failures.is_empty():break
		await field_walk(id)
	verify(pairs_seen==10 and tested.size()==8,"eight districts and three ash profiles")
	if not OS.get_environment("TALES34_SHOTS").is_empty() and DisplayServer.get_name()!="headless":
		verify(pictures==20,"complete pairs")
	print("SCREE34 ",tested.keys()," metres ",field_metres," visible ",shown," beyond 6m ",far," prior triangles ",old_cost," current ",new_cost)
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("SCREE34 ",checks," checks ",pictures," shots ",failures.size()," failures")
	quit(int(not failures.is_empty()))
