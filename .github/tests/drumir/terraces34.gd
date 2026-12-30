extends "depths34.gd"

# Reuse the real scene/preset/lighting checks from the previous group. The
# separate descent34 test exercises world controls, objectives and saves.
const Terraces=preload("res://delves/terraces34.gd")
var bases:=[]
var art_count:=0

func sculpture():return Terraces.new()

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
		var d=sculpture()
		var fixed=d.compose(p,quality)
		var action=d.moving()
		var tris:=inspect(fixed,label)+inspect(action,label)
		if quality==1:pos=d.backing
		verify(d.backing==pos,label+" pivot stable")
		verify(d.edge_count==[0,12,22,35][quality],label+" capped edge clusters")
		verify(tris>=previous and tris<11000,label+" triangle budget "+str(tris))
		verify(d.signature!=0,label+" sculpture")
		if id==12 and floor_id==1:
			verify(d.sleepers.size()>=2 and d.sleepers.size()<=4,label+" mine frames")
			for point in d.sleepers:
				var tracked:=false
				for track in p.routes:
					if point in track:tracked=true
				verify(tracked and p.open(point),label+" frame spans real track")
		peaks[quality]=maxi(peaks[quality],tris)
		previous=tris
		for point:Transform3D in [d.backing,d.entrance]:
			verify(point!=Transform3D.IDENTITY,label+" wall found")
			for x in [-1,0,1]:
				var at:=point*Vector3(x,0.,-.5)
				verify(not p.open(Vector2i(roundi(at.x),roundi(at.z))),label+" solid backing")
		var released:AABB=action.get_aabb()
		released.position+=d.travel
		verify(d.travel.length()>.3 and released.end.y<4.1 and released.position.y>.07,label+" stroke stays in niche")
		if quality==3 and layout in [0,13]:
			print("GALLERY ",label,p.result.title," ",tris," triangles")
			var signature:=hash(action.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
			verify(signature not in samples,label+" unique moving silhouette")
			samples.append(signature)
			var second:int=d.signature
			verify(second not in bases,label+" unique sculpture")
			bases.append(second)
			var replay=sculpture()
			verify(replay.compose(p,quality).surface_get_arrays(0)==fixed.surface_get_arrays(0),label+" reproducible")
		art_count+=1
	verify(p.cells==cells and p.result==before and seed_state==p.rng.state,label+" routes and state")
	nav.walls.erase(p.result.gate)
	nav.grids.clear()
	verify(not nav.plan(sites.secret,sites.relic).is_empty(),label+" released route")
	maps+=1

func scene(id:int,floor_id:int,vault:bool):
	await super.scene(id,floor_id,vault)
	if not failures.is_empty():return
	var h=l.hollows
	if id==13:
		verify(h._material.get_shader_parameter("arha34")==((floor_id==1 and not vault) or vault),l.data.title+" lake material")
		verify(h._material.get_shader_parameter("craft24")==3,l.data.title+" lake quality")
	verify(h._terrace_at!=Transform3D.IDENTITY and h._material.get_shader_parameter("terrace_art"),l.data.title+" replacement")
	g.quality=0
	g.tune_rendering()
	verify(not h._material.get_shader_parameter("terrace_art"),l.data.title+" original")
	if id==13:verify(h._material.get_shader_parameter("craft24")==0,l.data.title+" original graphics material")
	g.quality=3
	g.tune_rendering()

func catalogue(tag:String,areas:Array,expected:int):
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	root.disable_3d=true
	for id in areas:
		for level in Plan.BOOK[id][1].split("|").size():
			for layout in range(14 if level==0 else 13):
				laboratory(id,level,layout)
	print(tag," ",maps," x3, peaks ",peaks," unique ",samples.size())
	var plans:int=(expected-areas.size())*13+areas.size()
	verify(maps==plans and samples.size()==expected and bases.size()==expected and art_count==plans*3,"all floors, replays and vaults")
	if failures.is_empty():
		path="user://%s_%d.cfg"%[tag,Time.get_ticks_usec()]
		await start()
		for key in ["class1","next","next","enter"]:await button(key)
		g.display16.adaptive=false
		for id in areas:
			for level in Plan.BOOK[id][1].split("|").size():
				await scene(id,level,false)
			await scene(id,0,true)
			g.locals.enter(id,"dungeon",0,"",false,false,true)
			verify(g.locals.annex and not g.locals.hollows._fixed,str(id)+" annex unchanged")
		await finish()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	verify(live==expected,"live assemblies")
	if not shots.is_empty() and DisplayServer.get_name()!="headless":verify(captured==expected,"capture count")
	print(tag," ",checks," checks, ",maps," plans, ",live," rooms, failures ",failures.slice(0,10))
	quit(0 if failures.is_empty() else 1)

func run():
	await catalogue("TERRACES34",Terraces.W3,25)
