extends "wells34.gd"

# Geometry / collision / animation lab. Load fresh, real districts directly.
# This exercises the presentation after a switch, not play-through credit.
const Depths=preload("res://delves/depths34.gd")
const Plan=preload("res://delves/strata.gd")
const Nav=preload("res://journey/navigation.gd")
var peaks:=[0,0,0,0]
var samples:=[]
var maps:=0
var live:=0

func inspect(mesh:Mesh,label:String)->int:
	verify(mesh and mesh.get_surface_count()==1,label+" single surface")
	var arrays=mesh.surface_get_arrays(0)
	var b:=mesh.get_aabb()
	verify(b.is_finite() and b.end.y<4. and b.position.y>-.4,label+" within height")
	var valid:=true
	for n:Vector3 in arrays[Mesh.ARRAY_NORMAL]:
		if not n.is_finite() or absf(n.length_squared()-1.)>.002:valid=false
	verify(valid,label+" normals")
	var mats:={}
	for uv:Vector2 in arrays[Mesh.ARRAY_TEX_UV]:
		mats[int(uv.x)]=true
		if uv.x<0. or uv.x>8.:valid=false
	verify(valid and not mats.is_empty(),label+" shader classes")
	return arrays[Mesh.ARRAY_INDEX].size()/3

func laboratory(id:int,floor_id:int,layout:int):
	var p=Plan.new(id,floor_id,layout)
	var label:="%d/%d/%d "%[id,floor_id,layout]
	var before=p.result.duplicate(true)
	var cells=p.cells.duplicate()
	var seed_state:int=p.rng.state
	var previous:=0
	var pos:=Transform3D.IDENTITY
	var nav=Nav.new()
	nav.setup(p.result)
	nav.walls.append(p.result.gate)
	var sites:={}
	for site in p.result.sites:sites[site.key]=site.pos
	verify(not nav.plan(p.result.start,sites.secret).is_empty(),label+" switch reachable")
	verify(nav.plan(p.result.start,sites.relic).is_empty(),label+" bars closed")
	for quality in [1,2,3]:
		var d=Depths.new()
		var fixed=d.compose(p,quality)
		var action=d.moving()
		var tris:=inspect(fixed,label)+inspect(action,label)
		if quality==1:pos=d.backing
		verify(d.backing==pos,label+" pivot stable")
		verify(d.edge_count==[0,12,22,35][quality],label+" capped edge clusters")
		verify(tris>=previous and tris<11000,label+" triangle budget "+str(tris))
		peaks[quality]=maxi(peaks[quality],tris)
		previous=tris
		for point:Transform3D in [d.backing,d.entrance]:
			verify(point!=Transform3D.IDENTITY,label+" wall found")
			for x in [-1,0,1]:
				var at:=point*Vector3(x,0.,-.5)
				verify(not p.open(Vector2i(roundi(at.x),roundi(at.z))),label+" solid backing")
		verify(d.travel.length()>.3,label+" visible stroke")
		if quality==3 and layout in [0,13]:
			print("DEPTHS34 ",label,p.result.title," ",tris," triangles")
			var signature:=hash(action.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
			verify(signature not in samples,label+" unique moving silhouette")
			samples.append(signature)
			var replay=Depths.new()
			verify(replay.compose(p,quality).surface_get_arrays(0)==fixed.surface_get_arrays(0),label+" reproducible")
	verify(p.cells==cells and p.result==before and seed_state==p.rng.state,label+" routes and state")
	nav.walls.erase(p.result.gate)
	nav.grids.clear()
	verify(not nav.plan(sites.secret,sites.relic).is_empty(),label+" released route")
	maps+=1

func scene(id:int,floor_id:int,vault:bool):
	l=g.locals
	if vault:l.enter_vault(id)
	else:l.enter(id,"dungeon",floor_id)
	await process_frame
	var h=l.hollows
	var label:String=l.data.title+" "
	g.quality=3
	g.display16.shadow_mode=2
	g.tune_rendering()
	verify(is_instance_valid(h._fixed) and is_instance_valid(h._drive),label+" meshes loaded")
	if not failures.is_empty():return
	await shot("%02d-"%id+("hall" if vault else str(floor_id+1)))
	var obstacles:Array=l.nav.walls.duplicate()
	var sites:Dictionary=l.sites.duplicate(true)
	var count:int=l.root.get_child_count()
	var serial:int=h._drive.get_instance_id()
	var closed:Transform3D=h._drive.transform
	verify(h._portcullis.visible and not h._released and not h._relic.visible,label+" locked")
	h.unlock(true)
	h.tick(.42,l.data.start)
	var mid:Transform3D=h._drive.transform
	verify(mid!=closed and is_equal_approx(h._stroke,.5),label+" in motion")
	for quality in [0,1,2,3]:
		for shadows in 3:
			g.quality=quality
			g.display16.shadow_mode=shadows
			g.tune_rendering()
			verify(h._fixed.visible==(quality>0) and h._fixed.visible==h._drive.visible,label+" retro")
			verify(not h._drive.cast_shadow and not h._fixed.cast_shadow and g.sun.shadow_enabled==(shadows>0),label+" shadows")
			verify(h._drive.material_override==h._material and h._fixed.material_override==h._material,label+" occluder")
			verify(h._drive.get_instance_id()==serial and h._drive.transform.is_equal_approx(mid),label+" motion persists")
			verify(l.nav.walls==obstacles and l.sites==sites and l.root.get_child_count()==count,label+" no extra nodes or walls")
	h.tick(.42,l.data.start)
	var raised:Transform3D=h._drive.transform
	verify(raised!=mid and raised.origin.is_equal_approx(closed.origin+(mid.origin-closed.origin)*2.),label+" full stroke")
	verify(not h._portcullis.visible and h._relic.visible and is_equal_approx(h._switch.rotation.z,.66),label+" lever and gate")
	h.unlock()
	h.tick(1.,l.data.start)
	verify(raised.is_equal_approx(h._drive.transform),label+" restored endpoint")
	live+=1

# Direct test entry only. From the stairhead all movement, combat and
# interactions use the touch HUD. No enemy, player or quest flags injected.
func walk_log():
	l.enter(1,"dungeon",0)
	await process_frame
	var h=l.hollows
	var rest:Transform3D=h._drive.transform
	verify(l.nav.walls.has(l.data.gate) and not l.done("secret"),"real bars before")
	await visit("secret")
	if not failures.is_empty():return
	for i in 55:frame()
	verify(l.done("secret") and not l.nav.walls.has(l.data.gate) and h._stroke==1.,"HUD switch")
	var released:Transform3D=h._drive.transform
	verify(released!=rest,"drumstick falls")
	await shot("01-secret")
	await visit("relic")
	if not failures.is_empty():return
	verify(l.done("relic"),"log relic")
	await visit("exit")
	if not failures.is_empty():return
	l.enter(1,"dungeon",0)
	await process_frame
	verify(l.done("secret") and l.done("relic") and l.hollows._drive.transform.is_equal_approx(released),"log revisited")
	print("DEPTHS34 HUD ",steps," steps, ",taps," taps, ",casts," attacks")

func run():
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	root.disable_3d=true
	for id in Depths.REGIONS:
		for level in Plan.BOOK[id][1].split("|").size():
			for layout in range(14 if level==0 else 13):
				laboratory(id,level,layout)
	print("DEPTHS34 ",maps," x3, peaks ",peaks," unique ",samples.size())
	verify(maps==122 and samples.size()==14,"all floors, replays and vaults")
	if failures.is_empty():
		path="user://depths34_%d.cfg"%Time.get_ticks_usec()
		await start()
		for key in ["class1","next","next","enter"]:await button(key)
		g.display16.adaptive=false
		for id in Depths.REGIONS:
			for level in Plan.BOOK[id][1].split("|").size():
				await scene(id,level,false)
			await scene(id,0,true)
			g.locals.enter(id,"dungeon",0,"",false,false,true)
			verify(g.locals.annex and not g.locals.hollows._fixed,str(id)+" annex unchanged")
		if failures.is_empty():await walk_log()
		await finish()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	verify(live==14,"14 live assemblies")
	print("DEPTHS34 ",checks," checks, ",maps," plans, ",live," rooms, failures ",failures.slice(0,10))
	quit(0 if failures.is_empty() else 1)
