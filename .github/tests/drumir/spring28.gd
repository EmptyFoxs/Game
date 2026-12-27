extends "wander28.gd"
# Exercise Domna with and without another conversation sharing her landmark.

func visit(water:int):
	var id:=2-water
	steer(a.POINTS[id]+Vector2(1.76,.59))
	w.refresh()
	await press("world_use")
	verify(a.scene==id and a.grotto.channel_at(a)!=null,"same site as lamp")
	var actor=a.grotto.channel_at(a).get_node("Domna")
	verify(actor.is_visible_in_tree() and actor.find_child("LinenAndBrooch",true,false)!=null,"visible linen and mother")
	await press("wander28_source")
	verify(a.scene==8 and not g.hero.visible and actor.greeting,"close-up")
	var prior:int=g.gear.stock(3)
	g.command("wander28_water")
	verify(a.grotto.claimed!=g.watch.day() and g.gear.stock(3)==prior,"no interruption")
	await press("wander28_listen")
	await press("wander28_listen")
	verify(a.grotto.dialogue==2,"three lines in silence")
	if a.result==water and a.reunion.tied:
		verify(("Савел" if water==1 else "Ярина") in a.grotto._line(a),"previous witnesses recalled")

func test_visit(water:int,light:int):
	path="user://spring_%d_%d_%d.cfg"%[water,light,Time.get_ticks_usec()]
	await start()
	g.draft.preset()
	g.command("enter")
	g.muted=true
	a.result=light
	a.clues=3 if light else 0
	if light:
		a.reunion.lit_day=1
		a.reunion.request=water
		a.reunion.tied=true
	g.watch.elapsed=480.
	a.grotto.choice=water
	a.grotto.opened=true
	a.grotto.large=4
	await press("world_open")
	tick(7)
	steer(Vector2(-16,8))
	var before:int=g.gear.stock(3)
	var cap:int=g.town.data.bag+3
	g.potions=cap
	await visit(water)
	if water==1:
		await press("wander28_water")
		verify(g.potions==cap and a.grotto.claimed<0,"full belt preserves use")
		g.potions-=1
	await press("wander28_water")
	var expected:=before+int(water==2)
	verify(a.grotto.claimed==g.watch.day() and g.gear.stock(3)==expected and g.potions==cap,"one daily benefit")
	verify(not g.hud.zones.has("wander28_water"),"no repeat control")
	if water==1:g.potions-=1
	g.command("wander28_water")
	verify(g.gear.stock(3)==expected and g.potions==cap-int(water==1),"double press")
	await press("wander28_back")
	verify(g.hero.visible and a.scene==-1,"back on foot")
	await transfer_back()
	verify(a.grotto.choice==water and a.grotto.claimed==g.watch.day(),"daily limit survives import")
	var id:=2-water
	w.refresh()
	await press("world_use")
	await press("wander28_source")
	await press("wander28_listen")
	await press("wander28_listen")
	verify(not g.hud.zones.has("wander28_water"),"same day after return")
	await press("wander28_back")
	g.watch.elapsed+=480.
	tick(6)
	await visit(water)
	await press("wander28_water")
	verify(g.gear.stock(3)==expected+int(water==2) and g.potions==cap,"daily benefit renewed")
	await press("wander28_back")
	steer(a.POINTS[1-id]+Vector2(1.7,.28))
	w.refresh()
	await press("world_use")
	g.command("wander28_source")
	verify(not g.hud.zones.has("wander28_source") and a.scene==1-id,"other branch unavailable")
	await press("wander28_back")
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func run():
	for water in [1,2]:
		root.size=Vector2i(1280,720) if water==1 else Vector2i(2400,1080)
		for lamp in [0,1,2]:
			await test_visit(water,lamp)
			if not failures.is_empty():break
		if not failures.is_empty():break
	print("DOMNA28 ",checks," checks, ",steps," ticks, failures ",failures)
	quit(int(not failures.is_empty()))
