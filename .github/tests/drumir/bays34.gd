extends "depths34.gd"

# Every ordinary and vault layout, with the real edge ornaments, lanterns,
# furniture and plinths already placed. The twelve review views below use
# direct fixture entry and a controlled position next to a recess. The
# separate HUD run starts again on the stair, then moves through touch.
const Bays=preload("res://delves/bays34.gd")
const Rooms=preload("res://delves/landmarks.gd")
const Gallery=preload("res://delves/gallery34.gd")
const Ruins=preload("res://delves/ruins34.gd")
const Mount=preload("res://delves/terraces34.gd")
const VISITS=[[0,0],[1,0],[4,0],[9,0],[12,1],[13,2],[14,0],[16,0],[18,1],[20,0],[25,1],[30,0]]
var styles:={}
var bars:={}
var counts:=[0,0,0,0]
var thin:=0
var pools:=0
var max_cost:=0
var seen:=[[],[],[]]

# Resolve exactly the wall sockets used by the separate moving assemblies.
func pins(p)->Array:
	var mounts=Mount.new()
	var id:int=p.region_id
	var school=Gallery.school(id)
	var origin:=Vector2.ZERO
	for item in p.result.sites:
		if item.key=="secret":origin=item.pos
	var first:Transform3D=mounts._wall(p,origin,Vector3.INF) if school else mounts._mount(p,origin,Vector3.INF)
	var other:Transform3D=mounts._wall(p,p.result.start,first.origin) if school else mounts._mount(p,p.result.start,first.origin)
	var shift:=.0
	if school:shift=.195 if p.natural or p.mine else .047
	elif id in Ruins.W2:shift=.206 if p.natural else .064
	elif id in Depths.REGIONS:shift=.197 if p.natural or p.mine else .042
	return [first.translated_local(Vector3.BACK*shift),other.translated_local(Vector3.BACK*shift)]

func geometry(a:Dictionary,vs:PackedVector3Array,q:int)->bool:
	var span:Vector2i=a["span"+str(q)]
	var back:=Vector2(a.back)
	var across:=Vector2(-back.y,back.x)
	for j in range(span.x,span.x+span.y):
		var v:=vs[j]
		var d:Vector2=Vector2(v.x,v.z)-a.at
		if absf(across.dot(d))>Bays.MAX_EXTENT*a.wide+.001:return false
		var lip:=Bays.LIP
		if a.ridge:
			if v.y<Bays.HEADROOM:return false
			lip+=Bays.CORBEL
		if -d.dot(back)>lip+.001 or d.dot(back)>.455:return false
	return span.y>0

# Short rays from the same direction as the game camera. They measure
# obstruction by existing masonry only, not final visibility on the GPU.
func exposure(b,vs:PackedVector3Array,wall:TriangleMesh,label:String):
	var ray:=Vector3(.532,.875,.847)*.75
	for a in b.anchors:
		var span:Vector2i=a.span3
		var back:=Vector2(a.back)
		var shown:=0
		var total:=0
		for j in range(span.x,span.x+span.y,9):
			var v:=vs[j]
			if v.y<(2.35 if a.ridge else .60) or v.y>(3.48 if a.ridge else 2.30):continue
			if -back.dot(Vector2(v.x,v.z)-a.at)<(.11+Bays.CORBEL if a.ridge else .11):continue
			total+=1
			var hit=wall.intersect_segment(v+ray,v)
			if hit==null or hit.is_empty():shown+=1
		verify(shown>total*.51,label+" open recess "+str(a.at))
		if total:seen[2 if a.ridge else (1 if a.wet else 0)].append(shown/float(total))

func laboratory(id:int,floor_id:int,layout:int):
	var p=Plan.new(id,floor_id,layout)
	var builder=Rooms.new()
	builder.draw(p)
	var label:="%d/%d/%d "%[id,floor_id,layout]
	var before=p.result.duplicate(true)
	var cells=p.cells.duplicate()
	var seed_state:int=p.rng.state
	var points:=pins(p)
	var b=Bays.new()
	var t:=Time.get_ticks_usec()
	b.select(p,points,builder.lights)
	var cost:=Time.get_ticks_usec()-t
	verify(not b.anchors.is_empty() and b.anchors.size()<=9,label+" anchors")
	if b.anchors.is_empty():return
	verify(b.mesh_for(p,0)==null and b.cache.is_empty(),label+" original untouched")
	var taken:=[]
	for spot in b.anchors:
		var tile:Vector2i=spot.tile
		var back:Vector2i=spot.back
		var side:=Vector2i(-back.y,back.x)
		var pos:Vector2=spot.at
		var clear:=true
		for i in [-1,0,1]:
			if p.open(tile+back+side*i):clear=false
			if i<0 and spot.narrow:continue
			if not p.open(tile+side*i) or not p.open(tile+side*i-back):clear=false
		for other in taken:
			if pos.distance_to(other)<5.22:clear=false
		for fixture:Transform3D in points:
			if pos.distance_to(Vector2(fixture.origin.x,fixture.origin.z))<4.02:clear=false
		for site in p.result.sites:
			if pos.distance_to(site.pos)<2.55:clear=false
		for light_at in builder.lights:
			if light_at[3]>.69 and pos.distance_to(light_at[0])<1.59:clear=false
		verify(pos.distance_to(p.result.gate.get_center())>=4.7 and pos.distance_to(p.result.start)>=5.85 and clear,label+" edge clearance "+str(pos))
		if spot.wet:pools+=1
		if spot.narrow:thin+=1
		taken.append(pos)
	var old:=0
	for q in [1,2,3]:
		t=Time.get_ticks_usec()
		var mesh:ArrayMesh=b.mesh_for(p,q)
		if q==3:max_cost=maxi(max_cost,cost+Time.get_ticks_usec()-t)
		var tris:=inspect(mesh,label)
		verify(tris>=old and tris<=[0,2200,4600,7900][q],label+" triangles "+str(q)+" "+str(tris))
		old=tris
		peaks[q]=maxi(peaks[q],tris)
		var vs:PackedVector3Array=mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for n in mini(b.anchors.size(),Bays.LIMIT[q]):
			verify(geometry(b.anchors[n],vs,q),label+" projection "+str(q)+" "+str(n))
			counts[q]+=1
		verify(not b.mesh_for(p,0) and b.mesh_for(p,q)==mesh,label+" toggle cache")
		if q==3 and layout==0:
			var wall:=TriangleMesh.new()
			wall.create_from_faces(builder.finish().get_faces())
			exposure(b,vs,wall,label)
		if q==3 and not styles.has(p.theme):
			styles[p.theme]=true
			var replay=Bays.new()
			replay.select(p,points,builder.lights)
			verify(replay.mesh_for(p,q).surface_get_arrays(0)==mesh.surface_get_arrays(0),label+" order independent")
	verify(p.cells==cells and p.result==before and seed_state==p.rng.state,label+" plans untouched")
	maps+=1

func motifs():
	# Fixed origin, palette and seed. Each local design must actually
	# produce a different shape, rather than a mere tint change.
	for name in Plan.PALETTE:
		var b=Bays.new()
		b._style=name
		b._tier=3
		b.rich=true
		b.rng.seed=12680
		b._inset(1)
		var key:=hash(b._vert)
		verify(b._vert.size()>32 and not bars.has(key),name+" shape")
		bars[key]=name

func review(id:int,level:int):
	l=g.locals
	l.enter(id,"dungeon",level)
	await process_frame
	g.quality=3
	g.display16.shadow_mode=2
	g.tune_rendering()
	var h=l.hollows
	var label:String="%02d-%02d-"%[id,level]+h._water_plan.theme
	verify(is_instance_valid(h._bays) and h._bays.visible,label+" live")
	if not failures.is_empty():return
	var model=h._bays.mesh
	var count:int=l.root.get_child_count()
	var walls:Array=l.nav.walls.duplicate()
	var tags:Dictionary=l.sites.duplicate(true)
	for q in [0,1,2,0,3]:
		for shadows in 3:
			g.quality=q
			g.display16.shadow_mode=shadows
			g.tune_rendering()
			verify(h._bays.visible==(q!=0) and h._bays.material_override==h._material,label+" shared occlusion")
			verify(not h._bays.cast_shadow and g.sun.shadow_enabled==(shadows>0),label+" independent shadows")
			verify(l.root.get_child_count()==count and l.nav.walls==walls and l.sites==tags,label+" static")
	verify(h._bays.mesh==model and h.bays34.cache.size()==3,label+" cached original")
	var best:Dictionary={}
	var score:=-INF
	for point in h.bays34.anchors:
		var at:Vector2=point.at-Vector2(point.back)*1.43
		if not l.valid(at,.345):continue
		var value:float=point.wide*4.+float(point.wet)+float(point.back==Vector2i.UP)
		if value>score:
			score=value
			best=point
	verify(not best.is_empty(),label+" inspection point")
	if best.is_empty():return
	var pos:Vector2=best.at-Vector2(best.back)*1.43
	g.hero.position=g.floor_pos(pos)
	g.camera_target=g.hero.position
	h.tick(.017,pos)
	await shot("bay-"+label)
	print("BAYS34 scene ",label," at ",best.at," hero ",pos," span ",best.wide)
	live+=1

func run():
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	root.disable_3d=true
	shots=OS.get_environment("TALES34_SHOTS")
	motifs()
	for id in Plan.BOOK.size():
		for level in Plan.BOOK[id][1].split("|").size():
			for layout in range(14 if level==0 else 13):
				laboratory(id,level,layout)
				if failures.size()>4:break
			if failures.size()>4:break
		if failures.size()>4:break
	verify(maps==1141 and styles.size()==20 and bars.size()==20 and thin>0 and pools>0,"all plans and styles")
	for kind in 3:
		var group:Array=seen[kind]
		if group.is_empty():continue
		var mean:float=group.reduce(func(x,y):return x+y)/group.size()
		verify(mean>.92,"baseline projection "+str(kind))
		print("BAYS34 probes ",kind," modules ",group.size()," mean ",mean," min ",group.min())
	print("BAYS34 ",maps," layouts, styles ",styles.size()," placements ",counts," narrow ",thin," pools ",pools," peaks ",peaks," max us ",max_cost)
	if failures.is_empty():
		path="user://bays34_%d.cfg"%Time.get_ticks_usec()
		await start()
		for key in ["class1","next","next","enter"]:await button(key)
		g.display16.adaptive=false
		for pair in VISITS:
			await review(pair[0],pair[1])
		verify(live==VISITS.size(),"live count")
		if not shots.is_empty() and DisplayServer.get_name()!="headless":verify(captured==VISITS.size(),"capture count")
		shots=""
		l.enter(20,"dungeon",0,"",false,false,true)
		verify(l.annex and not l.hollows._bays and not l.hollows.bays34,"annex unchanged")
		if failures.is_empty():await walk_log()
		await finish()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("BAYS34 ",checks," checks, ",live," rooms, failures ",failures.slice(0,6))
	quit(0 if failures.is_empty() else 1)
