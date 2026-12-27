extends "grotto28.gd"

const Site=preload("res://wander28/log_site.gd")
const HOME=Site.HOME
const PORCH=Vector2(0,5.4)
const SIGN=Vector2(2.42,4.51)
var v
var copper_path:=[]

func trail(backwards:=false):
	var c=a.grotto
	copper_path=[Vector2(-16,8),Vector2(-19,0),c.point(1.4,2.2),c.point(5.56,2.2),c.point(5.56,-5.88),
		Vector2(-16,-20),Vector2(-22,-23),Vector2(-29,-28),Vector2(-42,-29.3),HOME+PORCH]
	if backwards:copper_path.reverse()
	for pt in copper_path:
		steer(pt)
		if not failures.is_empty():return
	for p in Site.SIGNS:
		verify(not w.valid(p,.05),"physical sign "+str(p))
	for p in Site.RUINS:verify(not w.valid(p,.2),"abandoned workshop")
	verify(w.clear(HOME+PORCH,HOME,.48),"open door")
	for x in [-1,1]:
		verify(not w.clear(HOME,HOME+Vector2(x*5,0),.34),"solid side wall")
	verify(not w.clear(HOME,HOME+Vector2(0,-5),.34),"solid back wall")

func inspect_room(id:int):
	w.refresh()
	await process_frame
	await process_frame
	for tag in Site.KEYS:verify(not g.hud.zones.has("site:"+tag),"no marker "+tag)
	verify(w.focus==Site.KEYS[id-9],"expected "+Site.KEYS[id-9]+" got "+w.focus+" at "+str(w.pos()))
	if not failures.is_empty():return
	await press("world_use")
	verify(g.page=="wander28" and a.scene==id and not g.hero.visible,"inspection "+str(id))
	verify(g.camera.position.distance_to(g.hero.position)<7.8,"close view")

func wake(recode:bool):
	var position:Vector2=w.pos()
	if recode:await transfer_back()
	else:
		g.save_game()
		await finish()
		await start()
		g.command("continue")
		g.muted=true
	outside=w.root
	v=a.village
	verify(w.active and w.pos().distance_to(position)<.09 and g.hero.visible,"return to "+str(position))
	if Site.inside(position):
		verify(v._cut and not v.house._hood.visible,"resume under roof")

func bench():
	steer(HOME+Vector2(-1.3,-.74))
	await inspect_room(Site.BENCH)
	if not failures.is_empty():return
	await press("wander28_eye1")
	verify(v.stitches==0 and a.note!="","retry seam")
	await press("wander28_eye0")
	await press("wander28_eye2")
	await press("wander28_back")
	verify(g.hero.visible and a.scene==-1,"release player")
	await wake(false)
	verify(v.stitches==2 and not v.evidence&1,"partial stitch saved")
	await inspect_room(Site.BENCH)
	if not failures.is_empty():return
	await press("wander28_eye1")
	await press("wander28_eye2")
	verify(v.stitches==4 and v.evidence&1 and "остров" in v.clue(9),"cloth message")
	await press("wander28_back")
	steer(HOME)

func kiln():
	steer(HOME+Vector2(1.28,-1.15))
	await inspect_room(Site.KILN)
	if not failures.is_empty():return
	await press("wander28_rotate")
	await press("wander28_back")
	await wake(true)
	verify(v.die==1 and not v.evidence&2,"partial mould in transfer code")
	await inspect_room(Site.KILN)
	if not failures.is_empty():return
	await press("wander28_rotate")
	await press("wander28_rotate")
	verify(v.die==3 and v.evidence&2 and "парус" in v.clue(10),"mould imprint")
	await press("wander28_back")
	steer(HOME)

func signal_road(outcome:int):
	steer(HOME+SIGN)
	await inspect_room(Site.BELL)
	if not failures.is_empty():return
	g.command("wander28_sail")
	verify(not v.ending,"must stop wheel")
	await press("wander28_brake")
	await press("wander28_sail" if outcome==1 else "wander28_cart")
	verify(v.ending==outcome and v.house._sign.visible and not v.brake and v.day==g.watch.day(),"signal chosen")
	g.command("wander28_sail" if outcome==2 else "wander28_cart")
	verify(v.ending==outcome,"permanent signal")
	await press("wander28_back")
	steer(HOME+PORCH)

func talk():
	w.refresh()
	await press("world_use")
	verify(a.scene==v.site(a),"reach family")
	await press("wander28_family")
	verify(a.scene==Site.FAMILY and not g.hero.visible,"talk without sound")
	var pair=v.family._family(a)
	verify(pair and pair.mother()!=null and pair.mother().greeting,"Domna camera")
	verify(pair.has_node("Stesha")==v.reunited(a),"correct day for daughter")
	verify(pair.has_node("EmbroideredSail" if v.ending==1 else "PinCart"),"different workshop")
	if v.reunited(a):
		verify(pair.get_node("Stesha").find_child("ShuttleAndApron",true,false)!=null,"Stesha has shuttle")

func reunion(outcome:int):
	var at:Vector2=a.POINTS[v.site(a)]+Vector2(1.55,.65)
	steer(at)
	if not v.reunited(a):
		await talk()
		if not failures.is_empty():return
		await press("wander28_news")
		verify(v.told and not v.reunited(a),"tell her early")
		await press("wander28_back")
		steer(Vector2(-16,8))
		for i in 2:
			if v.reunited(a):break
			await wait_at_camp()
		steer(at)
	verify(v.reunited(a),"meet on following day")
	await talk()
	if not failures.is_empty():return
	var coins:int=g.town.data.silver
	var gift:=3 if outcome==1 else 1
	var before:int=g.gear.stock(gift)
	await press("wander28_kin_next")
	verify(v.family._family(a).get_node("Stesha").greeting,"daughter replies")
	g.command("wander28_kin_next")
	verify(v.beat==1 and not v.promised,"cannot skip answer")
	await press("wander28_stay" if outcome==1 else "wander28_join")
	await press("wander28_back")
	await wake(true)
	verify(v.promised==outcome and not v.paid,"return midway")
	await talk()
	for i in 4:await press("wander28_kin_next")
	verify(v.paid and g.town.data.silver==coins+6,"family reward")
	verify(g.gear.stock(gift)==before+1,"craft gift")
	var spend:=1 if outcome==1 else 3
	var gain:=3 if outcome==1 else 0
	var cost:int=g.gear.stock(spend)
	var prior:int=g.gear.stock(gain)
	await press("wander28_trade")
	if cost==0:
		verify(v.workday<0,"failure does not spend the day")
		g.gear.materials[spend]+=1
		cost=1
		await press("wander28_trade")
	verify(g.gear.stock(spend)==cost-1 and g.gear.stock(gain)==prior+2,"one trade")
	await press("wander28_back")
	await wake(false)
	await talk()
	for i in 4:await press("wander28_kin_next")
	g.command("wander28_trade")
	verify(v.workday==g.watch.day() and g.gear.stock(gain)==prior+2 and g.town.data.silver==coins+6,"no duplicate")
	await press("wander28_back")
	verify(g.hero.visible and a.scene==-1,"return from epilogue")
	var girl:Vector3=v.family._family(a).get_node("Stesha").global_position
	steer(Vector2(girl.x,girl.z+.92))
	w.refresh()
	verify(w.pos().distance_to(a.POINTS[v.site(a)])>w.DIST,"outside ferry range")
	verify("семьёй" in w.action_label(),"use button near Stesha, "+w.action_label())
	if not failures.is_empty():return
	await press("world_use")
	verify(a.scene==Site.FAMILY and g.page=="wander28","speak directly to Stesha")
	await press("wander28_back")
	verify(w.tap(g.camera.unproject_position(girl+Vector3.UP)) and a.scene==Site.FAMILY,"touch actress")
	await press("wander28_back")
	steer(at)

func trip(water:int,outcome:int):
	if water:
		await walk_to_falls(water,water)
	else:
		path="user://copper_%d.cfg"%Time.get_ticks_usec()
		await start()
		g.quality=outcome-1
		g.draft.preset()
		g.command("enter")
		g.muted=true
		await press("world_open")
		tick(6)
		outside=w.root
		on_bank=true
	if not failures.is_empty():return
	v=a.village
	for key in Site.KEYS:
		g.command("site:"+key)
		verify(w.travel_target==null,"no fast travel to cottage")
	trail()
	if not failures.is_empty():return
	print("LOG28 porch ",w.pos()," water ",water," mark ",outcome)
	steer(HOME+SIGN)
	await inspect_room(Site.BELL)
	if not failures.is_empty():return
	await press("wander28_brake")
	g.command("wander28_cart")
	verify(v.brake and not v.ending,"cannot skip clues")
	await press("wander28_back")
	steer(HOME+PORCH)
	steer(HOME)
	verify(v._cut and not v.house._hood.visible and not v.brake,"open roof and resumed wheel")
	verify(absf(g.hero.position.y-v._root.global_position.y-.09)<.035,"feet rest on boards")
	verify(not a.camp_reason().is_empty(),"no indoor fire")
	if outcome==1:
		await bench()
		if failures.is_empty():await kiln()
	else:
		await kiln()
		if failures.is_empty():await bench()
	if not failures.is_empty():return
	verify(v.evidence==3 and not v.ending,"both clues")
	steer(HOME+PORCH)
	verify(v.house._hood.visible,"roof restored")
	await signal_road(outcome)
	if not failures.is_empty():return
	if water==0:
		steer(HOME+Vector2(-4.84,4.76))
		steer(HOME+Vector2(-4.84,-4.52))
		steer(HOME+Vector2(1.73,-3.94))
		verify(not v._cut and not v.reaches(w,Site.KILN),"kiln behind wall")
		w.use("log28_mould")
		verify(g.page=="" and a.scene==-1 and w.focus!="log28_mould","no use through back wall")
		steer(HOME+Vector2(-4.84,-4.52))
		steer(HOME+Vector2(-4.84,4.76))
		steer(HOME+PORCH)
	trail(true)
	if not failures.is_empty():return
	on_bank=false
	await reunion(outcome)
	if not failures.is_empty():return
	verify(v.ending==outcome and a.grotto.choice==water and a.result==water,"independent decisions")
	if water==0 and outcome==1:
		steer(Vector2(-16,8))
		on_bank=true
		var coins:int=g.town.data.silver
		trail()
		if not failures.is_empty():return
		steer(HOME+SIGN)
		await inspect_room(Site.BELL)
		if not failures.is_empty():return
		verify(v.house._sign.visible and v.ending==1,"signal after return to village")
		g.command("wander28_cart")
		await press("wander28_back")
		verify(v.ending==1 and v.paid and g.town.data.silver==coins,"revisit without duplicate")
		steer(HOME+PORCH)
		trail(true)
	print("LOG28 journey ",water," signal ",outcome," day ",v.day," returned ",g.watch.day()," at ",w.pos())

func floor_clearance():
	var plants=preload("res://light22/biome_field.gd").new()
	plants.open_world=true
	for i in range(-7,8):
		for j in range(-6,7):
			var p:=HOME+Vector2(i*.5,j*.5)
			verify(Site.clip_grass(p) and not plants._clear(p,Vector2.ZERO,0,0,.11,[],[]),"no plants through boards")
	plants.free()

func run():
	floor_clearance()
	var record=preload("res://wander28/village.gd").new()
	var cfg:=ConfigFile.new()
	cfg.set_value("explore","signal28",1)
	cfg.set_value("explore","sent28",2)
	cfg.set_value("explore","pair28",true)
	record.read_save(cfg)
	verify(not record.ending and not record.paid,"orphan signals")
	for mode in [[0,1],[0,2],[1,1],[2,2]]:
		root.size=Vector2i(1280,720) if mode[1]==1 else Vector2i(2400,1080)
		await trip(mode[0],mode[1])
		on_bank=false
		outside=null
		await finish()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		if not failures.is_empty():break
	terrain.free()
	print("COPPER28 ",checks," checks, ",steps," ticks, failures ",failures)
	quit(int(not failures.is_empty()))
