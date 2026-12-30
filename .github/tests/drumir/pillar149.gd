extends "jade143.gd"

# The fixture stops outside the city after the First Temple. Both heroes
# answered the earlier vows alike. Go against the suggested route in both runs.
const ROOT149:="pillar149_root"
const ROOF149:="pillar149_roof"
const SHADOW149:="pillar149_shadow"
const POINTS149:=[ROOT149,ROOF149,SHADOW149]
const PINS149:=["saga_sign_left149","saga_sign_right149","saga_sign_fix149"]
var angles149:=[]
var shapes149:=[]

func take(label:String):
	if label.begins_with("memory-lun-pillar-"):await super.take(label)

func marks149()->int:return g.saga.witness.progress.get(596,0)

func opening149(side:int):
	save="user://pillar149_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
	for n in 149:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
	g.saga.paid=149
	g.saga.witness.history[592]=[18,"dungeon",1-side]
	g.saga._prepare()
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await press("world_open")
	w.enter(w.center(33)+Vector2(7,13))
	var start:Vector2=w.pos()
	await menu_action("guide_saga")
	await press("saga_play")
	await press("saga_close")
	if not ok(w.active and start==w.pos() and w.travel_target==null and l.saga_world_point()==w.center(33)+l.DOOR,"choose the city without moving"):return
	await road(w.center(33)+l.DOOR,"Jade gate","door33")

# Write the decoded file after leaving the game, so the title screen cannot
# overwrite the transferred data before the next continue.
func transfer_pillar():
	if not failed.is_empty():return
	var point:Vector2=l._pos()
	var stamp:=marks149()
	var paid:int=g.saga.paid
	var record:Dictionary=g.saga.witness.history.duplicate(true)
	if g.page=="saga":await press("saga_close")
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"profile on disk"):return
	var codec=g.profiles.transfer
	var text:String=codec.encode(cfg)
	var copy=codec.decode(text)
	if not ok(text.begins_with("DR34.") and copy!=null,"decoded the city profile"):return
	await retire()
	if not ok(copy.save(save)==OK,"apply the decoded profile"):return
	await launch()
	await press("continue")
	reloads+=1
	if not ok(l.active and l.kind=="city" and l.region==33 and l._pos().distance_to(point)<.51,"same spot on the square"):return
	ok(marks149()==stamp and g.saga.paid==paid and g.saga.witness.history==record,"dial angle, partial seal and previous decisions")

func align149(side:int):
	if not failed.is_empty():return
	var low:=marks149()
	await use130(ROOF149)
	if not ok(g.page=="saga" and not g.saga.ready(),"roof opens the dial"):return
	for frame in 3:await process_frame
	for i in PINS149.size():
		if not ok(g.hud.zones.has(PINS149[i]),"visible "+PINS149[i]):return
		for j in i:
			if not ok(not g.hud.zones[PINS149[i]].intersects(g.hud.zones[PINS149[j]]),"separate touch areas"):return
	var target:int=g.saga.witness.Pillar.target(g.saga)
	if not ok(target==(2 if side else 4),"the seal from the temple determines the notch"):return
	angles149.append(target)
	await press(PINS149[2])
	if not ok(g.page=="saga" and marks149()==low and not g.saga.ready(),"a wrong angle gives no mark"):return
	var move:String=PINS149[0 if side else 1]
	var turns:=6-target if side else target
	await press(move)
	if not ok(marks149()==(((5 if side else 1)<<2)|low),"turn either way without changing the other stamp"):return
	await transfer_pillar()
	await use130(ROOF149)
	if not ok(g.page=="saga" and g.saga.witness.Pillar.target(g.saga)==target,"return to the same dial"):return
	for i in range(1,turns):await press(move)
	if not ok(marks149()==((target<<2)|low),"turn to the matching sign"):return
	await take("memory-lun-pillar-dial-"+str(side))
	await press(PINS149[2])
	ok(g.page=="" and marks149()==(low|2|(target<<2)) and not g.saga.ready(),"the dial releases the imprint but does not choose a verdict")

func square149(side:int):
	if not failed.is_empty():return
	if not ok(l.active and l.kind=="city" and l.region==33 and l.sites.has_all(POINTS149),"actual city and all stops"):return
	if not ok(l.saga_site()==POINTS149[1-side] and not g.saga.ready() and not marks149(),"gate gives no credit"):return
	var stops:=[]
	for key in POINTS149:
		var p:Vector2=l.sites[key].pos
		for other in stops:
			if not ok(p.distance_to(other)>2.18,"separate touch approaches "+key):return
		stops.append(p)
		if not ok(l.sites[key].node.is_visible_in_tree() and l.valid(p,.42) and not l.nav.plan(l.data.start,p).is_empty(),"reachable "+key):return
	await venue("inn")
	if not ok(l.kind=="inn" and not marks149(),"the inn grants no city seal"):return
	await venue("exit")
	if not ok(l.kind=="city" and not g.saga.ready() and not marks149(),"ordinary rooms cannot solve the seal"):return
	await use130(SHADOW149)
	if not ok(not g.saga.ready() and not marks149(),"shadow cannot be used alone"):return
	if side:await align149(side)
	else:
		await use130(ROOT149)
		await use130(ROOT149)
	if not ok((marks149()&3)==1<<side and l.saga_site()==POINTS149[1-side],"the two clues are independent"):return
	await transfer_pillar()
	if side:await use130(ROOT149)
	else:await align149(side)
	if not ok((marks149()&3)==3 and not g.saga.ready() and not g.saga.witness.history.has(596),"the choice remains open"):return
	await transfer_pillar()
	if not ok(l.saga_site()==POINTS149[2*(1-side)] and (marks149()&3)==3,"choice survives the transfer"):return
	await use130(SHADOW149 if side else ROOT149)
	var result:=[33,"city",side]
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(596)==result and not g.saga.witness.progress.has(596),"the chosen site determines the report"):return
	var here:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(149)
	for cmd in ["saga_pick0","saga_next","saga_close"]:await press(cmd)
	if not ok(g.saga.current()==150 and g.saga.paid==150 and g.town.data.silver==due and l._pos().distance_to(here)<.15,"one payment, no warp"):return
	await venue("exit")
	if not ok(w.active and w.pos().distance_to(w.center(33)+l.DOOR)<4.,"leave by the gate"):return
	await road(w.center(33)+l.DOOR,"return to Jade","door33")
	await transfer_pillar()
	if not ok(l.sites.has_all(POINTS149) and g.saga.witness.history.get(596)==result,"city remembers the seal"):return
	await revisit(ROOT149)
	if not ok(g.notice==g.saga.witness.Pillar.AFTER[side] and g.saga.paid==150 and g.town.data.silver==due,"same verdict on return without a second payment"):return
	var geometry:=[]
	# Exclude the different dial angles from the comparison.
	for key in [ROOT149,SHADOW149]:geometry.append(hash(l.sites[key].node.mesh.get_faces()))
	shapes149.append(geometry)
	await take("memory-lun-pillar-return-"+str(side))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		await opening149(side)
		await square149(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(angles149.size()==2 and angles149[0]!=angles149[1],"previous outcomes change the dial")
		for i in 2:
			ok(shapes149.size()==2 and shapes149[0][i]!=shapes149[1][i],"different objects remain in the square "+str(i))
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four city captures")
	print("PILLAR149 ",count," checks ",length_m," m ",local_steps," city steps ",reloads," DR34 ",taps," taps ",angles149," angles ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
