extends "formation81.gd"

const Dana=preload("res://saga/dana82.gd")
var city_sites:=[]

func meeting(side:int):
	if not failed.is_empty():return
	if not ok(g.saga.current()==82 and l.visitor=="Дана" and not g.saga.ready(),"Dana reached after the shields"):return
	city_sites.append(l.sites.companion.pos)
	await venue("companion")
	if not ok(g.saga.accounts.line(g.saga).begins_with(Dana.BEFORE[side]),"Dana recalls the entrance actually used"):return
	await take("memory-lun-dana-talk-"+str(side))
	if not side:
		await press("guide_back")
		await press("guide_open")
		await press("guide_heroes")
		await press("castbook_book3")
		for page in 6:
			if g.castbook.gallery.items.slice(g.castbook.gallery.page*g.castbook.gallery.ROWS,(g.castbook.gallery.page+1)*g.castbook.gallery.ROWS).has("Дана"):break
			await press("castbook_next")
		var index:int=g.castbook.gallery.items.find("Дана")
		await press("castbook_pick"+str(index))
		await press("castbook_zoom")
		if not ok(g.castbook.gallery.selected=="Дана","actual gallery portrait"):return
		await take("memory-lun-dana-gallery")
		await press("castbook_back")
		await press("guide_back")
		await venue("companion")
	if side:
		await press("talk34_ask")
		for i in 1100:
			if g.page!="":break
			frame_inside()
		if not ok(g.page=="life","reached the witness"):return
		await press("life_back")
		await venue("companion")
	await press("talk34_read" if side else "talk34_private")
	if not ok(g.saga.ready() and g.saga.accounts.told.get(82)==side,"separate conversations"):return
	await press("saga_trace")
	await press("saga_close")
	await venue("castle")
	await venue("witness34")
	await press("saga_sign_compare")
	if not ok(not g.saga.ready() and g.saga.witness.notice!="","date must be read before comparing"):return
	await press("saga_sign_read")
	await portable67()
	await venue("witness34")
	await press("saga_sign_compare")
	if not ok(g.saga.ready(),"compared the date in the castle"):return
	await press("saga_watch" if side else "saga_care")
	await press("saga_pick"+str(side))
	if not ok(g.saga.receipt and g.saga.answers[82]==side,"choice returned to Dana"):return
	await press("saga_next")
	await press("saga_close")
	await portable67()
	await revisit("witness34")
	if not ok(g.notice==Dana.REPORT[side],"two different paperwork returns"):return
	await venue("exit")
	await menu_action("guide_walk:"+Dana.SITES[side])
	for i in 1500:
		if g.page!="" or (l.target=="" and l.trail.is_empty()):break
		frame_inside()
	if not ok(g.notice==Dana.WORDS[side] and not l.sites.has(Dana.SITES[1-side]),"visible outcome in the castle town"):return
	await take("memory-lun-dana-return-"+str(side))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://dana82_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		filming=false
		for n in 80:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=80
		g.saga.traces[79]=side
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(35)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await play80(side)
		await play81(side)
		filming=true
		await meeting(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		if city_sites.size()!=2 or city_sites[0].distance_to(city_sites[1])<3.:failed.append("different actual meeting places "+str(city_sites))
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless" and snapshots!=5:failed.append("five rendered frames")
	print("DANA82 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",city_sites," ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
