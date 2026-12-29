extends "threshold34.gd"

# Prior books are fixtures. From the cover of 025 onward both city entrances,
# the grate, two storeys, the fight, the altar and the next task use touch.
const Q=preload("res://saga/lilim34.gd")
var path_id:=0
var views:=0
var echoes:=[]
var souvenirs:=[]
var blades:=0
var guards:=0

func shot(id:String):
	if not failed.is_empty():return
	views+=1
	await take("lilim-%d-"%path_id+id)

func action25(id:String):
	if not failed.is_empty():return
	var key:="saga_field_"+id
	await process_frame
	if not ok(g.hud.zones.has(key),"missing "+key+" "+str(g.hud.zones.keys())):return
	var hit:Rect2=g.hud.zones[key]
	if not ok(hit.size.y>=63.,"touch target "+key):return
	for k in g.hud.zones:
		if k!=key:ok(not hit.intersects(g.hud.zones[k]),"collision "+key+" "+k)
	await press(key)

func guide25(id:String):
	if not failed.is_empty():return
	await press("guide_open")
	for j in 6:
		if g.hud.zones.has(id) or not g.hud.zones.has("guide_next"):break
		await press("guide_next")
	await press(id)

func state25()->Array:
	var q=g.saga.field.lilim
	return [q.vow,q.cuts,q.tension,q.beat,q.knot,q.first,g.saga.paid,g.saga.active,g.saga.receipt]

func restart25(pause_book:=false):
	if not failed.is_empty():return
	var snapshot:=state25()
	var where:String=l.kind
	var at:Vector2=l._pos()
	var markers:Dictionary=l.marks.duplicate()
	var target:String=l.saga_site()
	if pause_book:
		if g.page=="":await guide25("guide_saga")
		for key in ["saga_shelf","saga_pause","saga_close"]:await press(key)
		if not ok(not g.saga.active,"inactive saga"):return
	elif g.page=="saga":await press("saga_close")
	var purse:int=g.town.data.silver
	await press("pause")
	await press("title")
	await retire()
	await launch()
	await press("continue")
	if not failed.is_empty():return
	restored+=1
	if not ok(l.active and l.kind==where and l._pos().distance_to(at)<.055 and l.marks==markers and g.town.data.silver==purse,"position and receipts "+where+" "+str(l._pos())+" "+str(at)):return
	if pause_book:
		if not ok(not g.saga.active,"book paused"):return
		await guide25("guide_saga")
		await press("saga_play")
		await action25("resume")
	ok(state25()==snapshot and l.saga_site()==target,"work restored "+str([snapshot,state25(),target,l.saga_site()]))

func inspect25(key:String,keep:=false):
	if not failed.is_empty():return
	if not ok(l.sites.has(key) and l.valid(l.sites[key].pos,.36),"walkable "+key):return
	var node:MeshInstance3D=l.root.get_node(key)
	ok(node.mesh.get_surface_count()==1 and node.mesh.surface_get_array_index_len(0)<4500,"one surface "+key)
	for turn in 15:
		if not failed.is_empty():return
		engage()
		await guide25("guide_walk:"+key)
		if not failed.is_empty():return
		for tick in 1600:
			if g.page!="" or l.danger() or l.trail.is_empty() or not failed.is_empty():break
			room_frame()
		if g.page!="" or (keep and l.near(key) and g.notice==Q.LORE[path_id]):break
	g.update_camera(1.)
	await process_frame
	print("LILIM34 local ",key," ",l._pos()," hp ",g.hp," page ",g.page," target ",l.saga_site())
	ok(l.near(key) and (g.page=="" if keep else g.page=="saga"),"use "+key+" "+g.notice)

func begin25():
	save="user://lilim_%d_%d.cfg"%[path_id,Time.get_ticks_usec()]
	await launch()
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(key)
	if not failed.is_empty():return
	for j in 25:g.saga.answers.append(path_id if g.saga.scene(j)[0]=="vow" else -1)
	g.saga.paid=25
	g.saga.traces={1:path_id,5:path_id,24:path_id}
	g.saga.field.choice={1:path_id,5:path_id,22:path_id,23:path_id}
	g.saga._prepare()
	await press("quarter")
	await guide25("guide_saga")
	await press("saga_play")
	await action25("begin")
	if not ok(l.saga_site()=="temple","cloth, not automatic combat"):return
	await venue("temple")
	if not ok(l.saga_site()==Q.CLOTH and l.root.has_node("Lilim34_actor") and not g.saga.ready(),"witness"):return
	await shot("altar-cloth")
	await inspect25(Q.CLOTH)
	await shot("vow")
	await action25("trace" if path_id else "heal")
	if not ok(l.saga_site()=="exit" and g.saga.field.lilim.vow==path_id and not l.sites.has(Q.CLOTH),"cloth taken"):return
	await restart25()
	await venue("exit")
	await venue("dungeon")
	if not ok(l.kind=="dungeon" and l.level==0 and not l.annex and not l.vault,"first floor"):return
	await shot("cistern")

func healing25():
	if not ok(l.saga_site()=="secret" and l.root.has_node("Lilim34_mason") and l.sites.has(Q.NICHE) and not l.done("secret") and not l.near(Q.NICHE),"wounded behind grate"):return
	if not ok(l.nav.plan(l._pos(),l.sites[Q.NICHE].pos).is_empty(),"no cross-grate shortcut"):return
	await seek("secret")
	if not ok(l.done("secret") and l.saga_site()==Q.NICHE and not l.done("relic"),"lever isn't treasure"):return
	await inspect25(Q.NICHE)
	await action25("pull")
	await action25("bind")
	if not ok(g.saga.field.note!="" and g.saga.field.lilim.cuts==0,"too loose"):return
	await shot("cloth")
	await restart25(true)
	await inspect25(Q.NICHE)
	await action25("pull")
	await action25("pull")
	await action25("bind")
	if not ok(g.saga.field.note!="" and g.saga.field.lilim.tension==3,"too tight"):return
	await action25("ease")
	await shot("joined")
	await action25("bind")
	ok(g.saga.field.lilim.cuts==3 and l.saga_site()=="down" and not l.done("relic"),"hands saved")

func tracing25():
	if not ok(l.saga_site()==Q.HIGH and l.sites.has(Q.LOW),"second exit marked in 024"):return
	# Explore in the opposite order to the suggested path.
	await inspect25(Q.LOW)
	await action25("above")
	if not ok(g.saga.field.note!="" and g.saga.field.lilim.cuts==0,"wrong edge"):return
	await shot("low")
	await action25("below")
	if not ok(g.saga.field.lilim.cuts==1 and l.saga_site()==Q.HIGH,"first measurement"):return
	await restart25(true)
	await inspect25(Q.HIGH)
	await shot("high")
	await action25("above")
	ok(g.saga.field.lilim.cuts==3 and g.saga.field.lilim.first==0 and l.saga_site()=="down" and not l.done("secret") and not l.done("chest"),"grate stays closed")

func fight25():
	if not failed.is_empty():return
	await seek("down")
	if not ok(l.level==1 and l.sites.has("boss") and not l.done("boss") and l.saga_site()=="boss" and not l.sites.has(Q.ALTAR),"no altar before boss"):return
	await shot("warden")
	var n:=fights
	await seek("boss")
	if not failed.is_empty():return
	if not ok(l.done("boss") and fights>n and g.hp>0 and not g.saga.ready() and g.saga.paid==25 and l.saga_site()==Q.ALTAR,"living fight without quest credit"):return
	guards+=1
	await inspect25(Q.ALTAR)
	if not failed.is_empty():return
	if not ok(l.root.has_node("Lilim34_actor"),"Lilim guards the edge"):return
	await shot("lilim")
	await action25("hook")
	if not ok(g.saga.field.lilim.beat==0 and g.saga.field.note!="","reject early hook"):return
	await action25("right")
	if path_id:
		for j in 2:await action25("right")
	await action25("hook")
	if not ok(g.saga.field.lilim.beat==1,"first whip"):return
	blades+=1
	await restart25(true)
	if not ok(l.done("boss") and l.saga_site()==Q.ALTAR and l.sites.has(Q.ALTAR),"no boss respawn"):return
	await inspect25(Q.ALTAR)
	await shot("second")
	for j in (2 if path_id else 3):await action25("left")
	await action25("hook")
	if not ok(g.saga.field.lilim.beat==2 and not g.saga.receipt,"both hooks"):return
	blades+=1
	await restart25()
	await inspect25(Q.ALTAR)
	var coins:int=g.town.data.silver
	await action25("lift")
	if not ok(g.saga.receipt and g.saga.paid==26 and g.saga.answers[25]==-1 and g.saga.traces.get(25)==path_id and g.saga.field.choice.get(25)==path_id and g.town.data.silver==coins+g.saga.silver(25),"credit once"):return
	await shot("receipt")
	await press("saga_next")
	await restart25()
	if not ok(g.saga.current()==26 and g.saga.echo(26)!="" and l.done("boss") and not l.root.has_node("Lilim34_actor"),"026 remembers"):return
	echoes.append(g.saga.echo(26))
	await seek("exit")
	await seek("exit")
	await venue("temple")
	if not ok(l.sites.has(Q.ASH) and l.sites.has("witness34") and not g.saga.ready(),"next trial plus real trace"):return
	var before:int=g.town.data.silver
	await inspect25(Q.ASH,true)
	if not ok(g.notice==Q.LORE[path_id] and not g.saga.ready() and g.saga.paid==26 and before==g.town.data.silver,"no double pay"):return
	souvenirs.append(hash(l.root.get_node(Q.ASH).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	await shot("ash")
	await venue("witness34")
	ok(g.saga.witness.here(g.saga) and g.saga.current()==26 and not g.saga.ready(),"026 accessible")

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("FROMGATE34_SHOTS")
	for n in 2:
		path_id=n
		await begin25()
		if failed.is_empty():
			if path_id:await tracing25()
			else:await healing25()
		await fight25()
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(blades==4 and guards==2 and views==20 and restored==10,"two complete routes")
		ok(echoes[0]!=echoes[1] and souvenirs[0]!=souvenirs[1],"distinct evidence")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==views,"all captures")
	print("LILIM34 ",count," checks ",inside_m," m dungeon ",local_steps," steps ",fights," attacks ",taps," taps ",restored," loads ",blades," hooks ",views," views ",snapshots," screenshots ",failed)
	quit(int(not failed.is_empty()))
