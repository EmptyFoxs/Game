extends "below34.gd"

# One fresh adventurer. Only the starting road is a fixture. No grants,
# direct inventory writes, magic keys, kill flags or scene jumps.
const Works=preload("res://belfry29/saltworks.gd")
var seen:={}
var visited:={}
var snapshots:=[]
var restarts:=0
var moves:=0
var max_tris:=0

func snapshot(label:String):
	if not failures.is_empty():return
	var works=l.bell.works
	verify(works.layer.visible and works.layer.mesh.get_surface_count()==1 and not works.layer.cast_shadow,"single inset surface")
	verify(works.triangles>0 and works.triangles<9500,"mobile budget "+str(works.triangles))
	max_tris=maxi(max_tris,works.triangles)
	if not seen.has(l.level):
		var mesh:Mesh=works.layer.mesh
		var walls:Array=l.nav.walls.duplicate()
		var count:int=l.root.get_child_count()
		for q in [0,1,2,3]:
			g.quality=q
			g.display16.shadow_mode=0 if q<3 else 2
			g.tune_rendering()
			works.tick(l,.0)
			verify(works.layer.visible==(q!=0) and g.sun.shadow_enabled==(q==3),"independent shadows and Retro")
			verify(l.nav.walls==walls and l.root.get_child_count()==count,"same blockers")
		verify(works.layer.mesh.surface_get_arrays(0)==mesh.surface_get_arrays(0),"repeatable inset")
	await shot(label)
	snapshots.append(label)
	if l.active:seen[l.level]=true

func reload_visit():
	if not failures.is_empty():return
	var pos:Vector2=l._pos()
	var flags:Dictionary=l.marks.duplicate()
	var level_id:int=l.level
	var row:bool=l.bell.river.aboard
	var coin:int=g.town.data.silver
	await button("pause")
	await button("title")
	await finish()
	await start()
	l=g.locals
	await button("continue")
	if not failures.is_empty():return
	verify(l.active and l.kind=="belfry" and l.level==level_id,"same deck")
	verify(l.marks==flags and pos.distance_to(l._pos())<.12,"same progress and position")
	verify(l.bell.river.aboard==row and g.town.data.silver==coin,"rowing state, loot")
	restarts+=1
	print("BRINE34 reload ",level_id," at ",pos," aboard ",row)

func walk_to(key:String,answer:=-1):
	if not failures.is_empty():return
	verify(l.active and l.sites.has(key),"approach "+key)
	if not failures.is_empty():return
	var floor_id:int=l.level
	var label:=str(floor_id)+"/"+key
	visited[label]=true
	await menu("guide_walk:"+key+("@" if moves%3==2 else ""))
	if not failures.is_empty():return
	for i in 1600:
		if not l.active or l.level!=floor_id or g.page!="":break
		if l.trail.is_empty() and l.target=="":break
		frame()
	if l.active and l.level==floor_id:
		verify(l.near(key),"arrive at "+label+" from "+str(l._pos()))
	if not failures.is_empty():return
	if answer>=0:
		verify(l.guide=="bell29" and g.page=="district","dialogue "+label)
		if not failures.is_empty():return
		await button("bell29:"+str(answer))
	moves+=1
	print("BRINE34 step ",label," ",answer," -> ",l.level," ",g.notice)
	if l.active and l.level!=floor_id:
		await process_frame
		await process_frame

func flag(key:String)->bool:return l.bell.has(l,key)

func outside():
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:
		await button(key)
	if not failures.is_empty():return
	w.enter(Works.ORIGIN+Vector2(0,-4.))
	await process_frame
	g.update_camera(1.)
	for i in [0,1,2,0]:
		steer(Works.POINTS[i]+Vector2(0,-.287))
		w.refresh()
		verify(w.focus==Works.KEYS[i],"approach scale "+str(i)+" "+w.focus)
		await button("world_use")
		if not failures.is_empty():return
	verify(l.active and l.level==0 and flag("spillway"),"open entrance")
	await process_frame

func early():
	await walk_to("log",0)
	await snapshot("01-bag")
	await walk_to("hatch")
	verify(l.level==0 and not flag("drain"),"flood blocks hatch")
	await snapshot("02-submerged-hatch")
	await walk_to("rope")
	await walk_to("gate",0)
	if not failures.is_empty():return
	verify(l.level==2 and flag("drain"),"drained")
	var machine=l.bell.works
	var pose:float=machine.wheel.rotation.z
	for j in 22:frame()
	var middle:float=machine.wheel.rotation.z
	verify(middle<pose and machine.boards.position.y<0. and machine.boards.position.y>-.67,"visible motion")
	await snapshot("03-wheel")
	for j in 60:frame()
	verify(machine.wheel.rotation.z<middle and is_equal_approx(machine.boards.position.y,-.681),"full stroke")
	await snapshot("04-low-water")
	await reload_visit()
	verify(is_equal_approx(l.bell.works.boards.position.y,-.681),"kept low")
	await walk_to("rope")
	await snapshot("05-open-hatch")
	await walk_to("hatch")
	verify(l.level==1,"stairs below hatch")
	await snapshot("06-rafters")
	await walk_to("wall",0)
	await walk_to("treasury",0)
	verify(flag("measure") and flag("breach"),"measurement")
	await snapshot("07-treasury")
	await walk_to("roof")
	verify(l.level==0 and flag("drain"),"return along rafters")
	await walk_to("hatch")
	await walk_to("ladder")
	verify(l.level==2,"return by ladder")
	await walk_to("river")
	await snapshot("08-ford")
	await walk_to("upstream")
	await walk_to("gate",0)
	if not failures.is_empty():return
	for j in 82:frame()
	verify(not flag("drain"),"water returned")
	await snapshot("09-high-water")
	await walk_to("river")

func river_trip():
	if not failures.is_empty():return
	await walk_to("boat")
	for j in 130:
		if l.bell.river.aboard:break
		frame()
		if j%24==23:await button("nearby")
	verify(l.bell.river.aboard,"board at high water")
	if not failures.is_empty():return
	drive(Vector2.RIGHT)
	for i in 360:
		frame()
		if l._pos().x>-.65:break
	drive(Vector2.ZERO)
	for i in 42:frame()
	verify(absf(l._pos().x)<1.5 and absf(l._pos().y)<1.1,"midstream")
	await snapshot("10-channel")
	await reload_visit()
	await walk_to("bank")
	if not failures.is_empty():return
	verify(not l.bell.river.aboard and flag("east"),"disembark")
	await walk_to("bank",0)
	await walk_to("keeper",0)
	verify(flag("pledge") and flag("pact"),"keeper accepts evidence")
	await snapshot("11-divers")
	await walk_to("lift")

func gaol():
	if not failures.is_empty():return
	await walk_to("trap",0)
	verify(flag("safe") and not flag("sprung"),"safely removed pressure plate")
	verify(not l.bell.works.plate_marks.visible,"safe pressure plate")
	await snapshot("12-pressure-plate")
	await walk_to("cells",2)
	verify(flag("braced") and not flag("hoisted") and not flag("rescue"),"use measured chain")
	await walk_to("trap",0)
	verify(not flag("hoisted"),"short loop slips")
	await walk_to("trap",1)
	verify(flag("hoisted") and not flag("rescue"),"basket up before opening")
	await reload_visit()
	verify(flag("hoisted") and not flag("rescue"),"hoist persists")
	await walk_to("cells",1)
	await snapshot("13-chain")
	await walk_to("cells",0)
	if not failures.is_empty():return
	verify(flag("rescue"),"empty cages")
	await snapshot("14-ribbons")
	await reload_visit()
	await walk_to("wall",0)
	await walk_to("gaoler",0)
	if not failures.is_empty():return
	verify(l.danger() and flag("fight6"),"gaoler")
	fight()
	if not failures.is_empty():return
	verify(flag("ward6"),"keeper defeated")
	await walk_to("gaoler",0)
	verify(flag("cargo6") and flag("cargo"),"lost property")
	await walk_to("steps")

func sanctuary():
	if not failures.is_empty():return
	await walk_to("seal")
	await walk_to("relic",0)
	await walk_to("steps")
	verify(l.level==5 and flag("sea") and flag("relic"),"back to cells")
	await walk_to("steps")
	await walk_to("hymn",1)
	verify(not flag("tuned"),"wrong first stroke")
	await walk_to("hymn",0)
	await reload_visit()
	await walk_to("hymn",1)
	if not failures.is_empty():return
	for i in 9:frame()
	verify(absf(l.bell.works.pointer.rotation.z)>.21,"bell rings")
	await snapshot("15-chime")
	await walk_to("arch")
	verify(flag("tuned") and flag("witness"),"heard through the grate")
	await walk_to("outlet",1)
	await walk_to("boss",1)
	if not failures.is_empty():return
	verify(l.danger() and flag("fight"),"boss entered")
	var windup:=false
	for i in 230:
		frame()
		if g.foes.size()>0 and g.foes[0].wind>0.:
			windup=true
			break
	verify(windup,"visible wind-up")
	await snapshot("16-keeper")
	fight()
	if not failures.is_empty():return
	verify(flag("paid") and flag("slain") and not flag("saved"),"boss reward")
	await reload_visit()
	var amount:int=g.town.data.silver
	await walk_to("boss",0)
	verify(amount==g.town.data.silver and not l.danger(),"one reward")
	await walk_to("skiff")
	verify(w.active and w.pos().distance_to(Works.ORIGIN)<1. and g.trail.progress(1)==0,"back to saltworks")
	await button("pause")
	await button("title")
	await finish()
	await start()
	l=g.locals
	await button("continue")
	verify(w.active and flag("paid") and flag("rescue") and amount==g.town.data.silver,"outcome stored")
	restarts+=1

func run():
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://brine34_%d.cfg"%Time.get_ticks_usec()
	root.disable_3d=true
	await start()
	l=g.locals
	await outside()
	if failures.is_empty():await early()
	if failures.is_empty():await river_trip()
	if failures.is_empty():await gaol()
	if failures.is_empty():await sanctuary()
	verify(seen.size()==8 and snapshots.size()==16 and restarts==7,"coverage")
	if not shots.is_empty() and DisplayServer.get_name()!="headless":verify(captured==16,"captures")
	print("BRINE34 ",checks," checks, ",steps," steps, ",casts," attacks, ",taps," taps, ",moves," visits, ",visited.size()," sites, ",restarts," restores, ",captured," captures, peak ",max_tris," failures ",failures)
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	quit(int(not failures.is_empty()))
