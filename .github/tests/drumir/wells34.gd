extends "wander28.gd"

# One fresh character, no teleport, artificial kills or inventory grants.
# The mobile route goes through the floor plan, including the sealed lever.
const DT=1./60.
var l
var casts:=0
var taps:=0
var shots:=OS.get_environment("WELLS34_SHOTS")
var captured:=0
var town_light:Vector3
var reward:=0

func button(key:String):
	if not failures.is_empty():return
	await press(key)
	taps+=1

func menu(key:String):
	if not failures.is_empty():return
	await button("guide_open")
	for page in 4:
		if g.hud.zones.has(key) or not g.hud.zones.has("guide_next"):break
		await button("guide_next")
	await button(key)

func light()->Vector3:
	var env:Environment=g.camera.environment if g.camera.environment else g.get_world_3d().environment
	return Vector3(g.sun.light_energy,env.tonemap_white,env.tonemap_exposure)

func shot(label:String):
	if not failures.is_empty():return
	g.update_camera(1.)
	await process_frame
	var levels:=light()
	verify(levels.is_finite() and levels.x>0. and levels.y>0. and levels.z>0.,label+" light")
	verify(g.sun.shadow_enabled and g.detail_quality()==3,label+" full detail")
	await photograph(label)
	if not label.begins_with("area-") and label not in ["04-cistern","07-keeper","08-locks"]:return
	var pose:Transform3D=g.camera.global_transform
	var feet:Vector2=l._pos()
	var room=l.root
	var source:bool=g.sun.shadow_enabled
	for q in 4:
		if q in [0,1]:
			await button("pause")
			await button("settings16")
		await button("quality")
		if not failures.is_empty():return
		verify(g.detail_quality()==q and g.sun.shadow_enabled==source,label+" independent shadows")
		if q in [0,3]:
			await button("settings16_back")
			await button("resume")
			verify(room==l.root and feet==l._pos() and g.camera.global_transform==pose,label+" stable room, position and camera")
			if q==0:await photograph(label+"-q0")

func photograph(label:String):
	if shots.is_empty() or DisplayServer.get_name()=="headless":return
	root.disable_3d=false
	g.hud.queue_redraw()
	for view in 2:
		await process_frame
		await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	verify(img.save_webp(shots+"/"+label+".webp",false,.94)==OK,"capture "+label)
	root.disable_3d=true
	captured+=1

func frame():
	var at:Vector2=l._pos()
	var scene=l.root
	g.step(DT)
	steps+=1
	if l.active and l.root==scene:verify(at.distance_to(l._pos())<.53,"step without warp")

func skill(index:int,axis:=Vector2.ZERO):
	g.update_camera(1.)
	var from:Vector2=g.hud.action_center(index)
	var base:Vector2=g.camera.unproject_position(g.hero.position)
	var travel:Vector2=g.camera.unproject_position(g.hero.position+Vector3(axis.x,0,axis.y))-base
	for down in [true,false]:
		var touch=InputEventScreenTouch.new()
		touch.pressed=down
		touch.index=1
		touch.position=from if down else from+travel.normalized()*54.
		verify(Rect2(Vector2.ZERO,g.hud.size).has_point(touch.position),"on screen "+str(index))
		g.hud._input(touch)
		if down:verify(g.hud.held.get(1,-1)==index,"skill "+str(index))
	taps+=1

func fight():
	if not l.hostile() or not l.danger():return
	for i in 1500:
		if not l.danger() or g.hp<=0 or g.page!="" or not failures.is_empty():break
		var nearest:=INF
		var delta:=Vector2.ZERO
		for f in g.foes:
			if f.dead or not f.active:continue
			var p:Vector2=g.xz(f.node.position)
			if not l.clear_path(l._pos(),p,.05):continue
			var d:Vector2=p-l._pos()
			if d.length()<nearest:
				nearest=d.length()
				delta=d
		if nearest<9. and i%28==0:
			skill(0,delta)
			casts+=1
		if g.hp<g.max_hp*.49 and g.potions>0 and g.cooldown[4]<=0:skill(4)
		frame()
	verify(g.hp>0 and not l.danger(),"fight "+str(l.level)+" "+str(l._pos())+" "+g.page)

func visit(key:String):
	if not failures.is_empty():return
	verify(l.active and l.sites.has(key),"site "+key)
	if not failures.is_empty():return
	var scene=l.root
	for attempt in 12:
		fight()
		if not failures.is_empty():return
		if l.root!=scene or (l.done(key) and l.hostile()):break
		await menu("guide_walk:"+key)
		for i in 1200:
			if l.root!=scene or g.page!="" or l.danger() or (l.trail.is_empty() and l.target==""):break
			frame()
		if not failures.is_empty() or l.root!=scene:break
		if l.hostile() and l.done(key):break
		verify(g.page=="","walking "+key+" "+g.page)
	verify(l.root!=scene or l.done(key),"arrival "+key+" from "+str(l._pos())+" "+g.notice)
	g.update_camera(1.)
	print("WELLS34 ",key,"  ",l.kind,"  ",l.level,"  ",l._pos()," hp ",g.hp," live ",g.alive_count()," coins ",g.town.data.silver," ",g.notice)

func test_route():
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:
		await button(key)
	if not failures.is_empty():return
	verify(g.in_city and g.build.job==1 and g.display16.effective_shadows()==2 and not g.display16.adaptive,"fresh mage, Ultra")
	await shot("01-town")
	town_light=light()
	await button("quarter")
	verify(l.active and l.kind=="city" and l.region==0,"quarter")
	await shot("02-quarter")
	await visit("inn")
	verify(l.kind=="inn","inn")
	await shot("03-inn")
	await visit("exit")
	verify(l.kind=="city" and l.near("inn"),"return to inn door")
	await visit("dungeon")
	if not failures.is_empty():return
	verify(l.kind=="dungeon" and not l.vault and l.level==0 and l.data.title.contains("Дозорная цистерна"),"cistern")
	await shot("04-cistern")
	verify(not l.usable("draft") and l.nav.walls.has(l.data.gate),"latch hidden, gate closed")
	await visit("chest2")
	verify(not l.done("chest") and l.done("chest2") and l.usable("draft"),"second chest reveals draft")
	await visit("draft")
	verify(l.annex,"annex")
	await shot("05-annex")
	await visit("backdoor")
	verify(not l.annex and l.near("draft") and l.done("chest2"),"annex return")
	await visit("secret")
	verify(l.done("secret") and not l.nav.walls.has(l.data.gate),"gate opens physically")
	await shot("06-lever")
	await visit("relic")
	verify(l.done("relic") and not l.vault_done(0),"first floor treasure separate from vault")
	await visit("down")
	if not failures.is_empty():return
	verify(l.level==1 and l.data.title.contains("Палата ключника"),"second floor")
	await shot("07-keeper")
	await visit("boss")
	verify(l.done("boss") and casts>0,"warden defeated")
	await visit("exit")
	verify(l.level==0 and l.near("down") and l.done("secret") and l.done("relic") and not l.usable("chest2"),"first floor intact")
	await visit("exit")
	verify(l.kind=="city" and l.near("dungeon"),"return to street")
	await menu("guide_vault")
	if not failures.is_empty():return
	verify(l.vault and l.data.title=="Шлюзы полудня" and not l.done("secret"),"vault separate")
	await shot("08-locks")
	await visit("chest")
	verify(l.objective()=="chest2" and l.sealed("secret") and l.vault_goal().contains("1/2"),"one seal")
	await menu("guide_walk:secret")
	verify(l.target=="chest2" and not l.done("secret") and l.nav.walls.has(l.data.gate),"sealed lever routes to second seal")
	await visit("chest2")
	verify(l.objective()=="secret" and not l.sealed("secret"),"both seals")
	await visit("secret")
	verify(l.objective()=="relic" and l.vault_goal().contains("Золотой поплавок"),"prize identified")
	var before:int=g.gear.pearls
	await visit("relic")
	if not failures.is_empty():return
	reward=g.gear.pearls
	verify(l.vault_done(0) and reward==before+1 and g.notice.contains("Золотой поплавок"),"unique prize")
	await shot("09-prize")
	await visit("exit")
	verify(l.kind=="city" and l.near("dungeon"),"leave vault")
	await visit("exit")
	verify(g.in_city and not l.active and g.hp>0,"town alive")
	await shot("10-return")
	verify(town_light.is_equal_approx(light()),"town light restored")

func reopen():
	await button("pause")
	await button("title")
	await finish()
	await start()
	l=g.locals
	await button("continue")
	verify(g.in_city and g.gear.pearls==reward and l.vault_done(0),"saved town and loot")
	await button("quarter")
	await menu("guide_vault")
	verify(l.vault and l.objective()=="exit" and not l.usable("relic"),"no repeat prize")
	await button("vault_step")
	for i in 480:
		if not l.vault or g.page!="":break
		frame()
	verify(l.kind=="city" and g.gear.pearls==reward,"repeat exit")
	await visit("exit")
	verify(g.in_city and g.gear.pearls==reward,"return home")

func run():
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://wells34_%d.cfg"%Time.get_ticks_usec()
	root.disable_3d=true
	await start()
	l=g.locals
	await test_route()
	if failures.is_empty():await reopen()
	print("WELLS34 ",checks," checks, ",steps," steps, ",casts," attacks, ",taps," taps, ",captured," shots, failures ",failures)
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	quit(int(not failures.is_empty()))
