extends "jade143.gd"

# The fixture ends on the road outside the crypt. Both playthroughs have
# identical book choices and hot wax but opposite verdicts from the pillar.
const RUNNER150:="chrono150_runner"
const DIAL150:="chrono150_dial"
const RECORD150:="chrono150_record"
const STOPS150:=[RUNNER150,DIAL150,RECORD150]
const BUTTONS150:=["saga_sign_back150","saga_sign_ahead150","saga_sign_stop150"]
var shapes150:=[]
var offsets150:=[]

func take(label:String):
	if label.begins_with("memory-lun-chronos-"):await super.take(label)

func marks150()->int:return int(g.saga.witness.progress.get(600,0))&3

func opening150(side:int):
	save="user://chronos150_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
	for n in 150:g.saga.answers.append(0 if g.saga.scene(n)[0]=="vow" else -1)
	g.saga.paid=150
	g.saga.witness.history[596]=[33,"city",side]
	g.saga.witness.history[597]=[33,"dungeon",1]
	g.saga._prepare()
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await press("world_open")
	w.enter(w.center(20)+Vector2(-19,-31))
	var before:Vector2=w.pos()
	await menu_action("guide_saga")
	await press("saga_play")
	await press("saga_close")
	if not ok(w.active and before==w.pos() and w.travel_target==null and l.saga_world_point()==w.center(20)+l.DEPTH,"book VI opens on foot"):return
	await road(w.center(20)+l.DEPTH,"Chronos","depth20")

# Shut down first and only then restore decoded bytes, so saving on exit
# cannot accidentally repair a missing field in the transferred profile.
func transfer150():
	if not failed.is_empty():return
	var point:Vector2=l._pos()
	var work:Dictionary=g.saga.witness.progress.duplicate()
	var history:Dictionary=g.saga.witness.history.duplicate(true)
	var paid:int=g.saga.paid
	if g.page=="saga":await press("saga_close")
	for cmd in ["pause","title"]:await press(cmd)
	var src:=ConfigFile.new()
	if not ok(src.load(save)==OK,"local profile exists"):return
	var codec=g.profiles.transfer
	var encoded:String=codec.encode(src)
	var copy=codec.decode(encoded)
	if not ok(encoded.begins_with("DR34.") and copy!=null,"transfer of yesterday's imprint"):return
	await retire()
	if not ok(copy.save(save)==OK,"write decoded profile"):return
	await launch()
	await press("continue")
	reloads+=1
	if not ok(l.active and l.kind=="dungeon" and l.region==20 and l.level==0 and l._pos().distance_to(point)<.51,"same step in the crypt"):return
	ok(work==g.saga.witness.progress and history==g.saga.witness.history and paid==g.saga.paid,"clock, seal and payment survive DR34")

func wind150(side:int):
	if not failed.is_empty():return
	var low:=marks150()
	var chron=g.saga.witness.Chrono
	var lag:int=chron.lag(g.saga)
	if not ok(lag==2+2*side and chron.delay(g.saga)==0,"clock starts today with the hot wax offset"):return
	offsets150.append(lag)
	await use130(DIAL150)
	if not ok(g.page=="saga" and not g.saga.ready(),"clock opens in place"):return
	for i in 3:await process_frame
	for i in BUTTONS150.size():
		if not ok(g.hud.zones.has(BUTTONS150[i]),"clock button "+BUTTONS150[i]):return
		for j in i:
			if not ok(not g.hud.zones[BUTTONS150[i]].intersects(g.hud.zones[BUTTONS150[j]]),"separate touch zones"):return
	await press(BUTTONS150[2])
	if not ok(g.page=="saga" and marks150()==low and not g.saga.ready(),"today cannot be accepted as yesterday"):return
	await press(BUTTONS150[0])
	await press(BUTTONS150[1])
	if not ok(chron.delay(g.saga)==0 and marks150()==low,"can reverse a turn without signing"):return
	await press(BUTTONS150[0])
	if not ok(chron.delay(g.saga)==1 and marks150()==low,"one hour, not a signature"):return
	await transfer150()
	await use130(DIAL150)
	if not ok(g.page=="saga" and chron.delay(g.saga)==1 and chron.lag(g.saga)==lag,"same hand and target after transfer"):return
	for i in range(1,lag):await press(BUTTONS150[0])
	if not ok(chron.delay(g.saga)==lag and marks150()==low,"turning the clock requires confirmation"):return
	await take("memory-lun-chronos-dial-"+str(side))
	await press(BUTTONS150[2])
	ok(g.page=="" and marks150()==(low|2) and not g.saga.ready(),"only the clock was fixed")

func crypt150(side:int):
	if not failed.is_empty():return
	if not ok(l.active and l.kind=="dungeon" and l.region==20 and l.level==0 and not l.vault and not l.annex,"first ordinary floor"):return
	if not ok(l.sites.has_all(STOPS150) and l.saga_site()==STOPS150[side] and not g.saga.ready() and not marks150(),"the seal suggests a route without solving it"):return
	var positions:=[]
	for key in STOPS150:
		var p:Vector2=l.sites[key].pos
		if not ok(l.sites[key].node.is_visible_in_tree() and l.valid(p,.42) and not l.nav.plan(l.data.start,p).is_empty(),"reachable "+key):return
		for q in positions:
			if not ok(p.distance_to(q)>2.18,"distinct stations "+key):return
		positions.append(p)
	if side==0:await crossing_inside("chest")
	await use130(RECORD150)
	if not ok(l.done("chest")==(side==0) and not marks150() and not g.saga.ready(),"neither loot nor early comparison completes the task"):return
	# Deliberately choose the opposite order from the recommendation.
	if side:await use130(RUNNER150)
	else:await wind150(side)
	if not ok(marks150()==(1<<(1-side)) and l.saga_site()==STOPS150[side] and not g.saga.ready(),"can start at either station"):return
	await transfer150()
	if not ok(l.saga_site()==STOPS150[side] and l.done("chest")==(side==0),"still missing the same step"):return
	if side:await wind150(side)
	else:await use130(RUNNER150)
	if not ok(marks150()==3 and not g.saga.ready() and not g.saga.witness.history.has(600),"physical choice remains open"):return
	await transfer150()
	if not ok(marks150()==3 and l.saga_site() in [RUNNER150,RECORD150],"can return to either ending"):return
	var outcome:=[20,"dungeon",side]
	await use130(RECORD150 if side else RUNNER150)
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(600)==outcome and not g.saga.witness.progress.has(600),"physical choice before the report"):return
	var point:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(150)
	for cmd in ["saga_pick0","saga_next","saga_close"]:await press(cmd)
	if not ok(g.saga.current()==151 and g.saga.paid==151 and g.saga.answers[150]==side and g.town.data.silver==due and l._pos().distance_to(point)<.15,"one payment, no warp, same vow"):return
	await crossing_inside("exit")
	if not ok(w.active and w.pos().distance_to(w.center(20)+l.DEPTH)<4.,"exit at the crypt"):return
	await road(w.center(20)+l.DEPTH,"back to the crypt","depth20")
	await transfer150()
	if not ok(l.sites.has_all(STOPS150) and l.done("chest")==(side==0) and g.saga.witness.history.get(600)==outcome and g.saga.answers[150]==side,"the past survives the return"):return
	var money:int=g.town.data.silver
	await use130(RUNNER150)
	if not ok(g.notice==g.saga.witness.Chrono.AFTER[side] and g.saga.paid==151 and g.town.data.silver==money,"no repeat payment on the changed route"):return
	var geometry:=[]
	for key in [RUNNER150,RECORD150]:geometry.append(hash(l.sites[key].node.mesh.get_faces()))
	shapes150.append(geometry)
	await take("memory-lun-chronos-return-"+str(side))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		await opening150(side)
		await crypt150(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(shapes150.size()==2 and shapes150[0]!=shapes150[1],"different objects on return, independently of the dial")
		ok(offsets150==[2,4],"previous verdict changes the clock")
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four rendered frames")
	print("CHRONOS150 ",count," checks ",length_m," m ",local_steps," indoor steps ",reloads," DR34 ",taps," taps ",offsets150," offsets ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
