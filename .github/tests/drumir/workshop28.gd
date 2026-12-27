extends "wander28.gd"

# Cross the choices independently. On the first visit a family's conversation,
# the lamp and the daily spring may all share the same inspection panel.
func conversation(water:int,mark:int,reply:int):
	var id=2-water
	path="user://workshop28_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.draft.preset()
	g.command("enter")
	g.muted=true
	a.result=water
	a.clues=3
	a.reunion.lit_day=1
	a.reunion.request=mark
	a.reunion.tied=true
	g.watch.elapsed=480.
	a.grotto.choice=water
	a.grotto.opened=true
	a.grotto.large=4
	var v=a.village
	v.evidence=3
	v.stitches=4
	v.die=3
	v.ending=mark
	v.day=1
	await press("world_open")
	tick(7)
	steer(Vector2(-16,8))
	steer(a.POINTS[id]+Vector2(1.76,.59))
	w.refresh()
	await press("world_use")
	verify(a.scene==id and a.reunion.audience(a),"three stories meet")
	await press("wander28_source")
	await press("wander28_listen")
	await press("wander28_listen")
	verify(a.scene==8 and not ("Ищи" in a.grotto._line(a)),"the village is already found")
	g.potions=1
	await press("wander28_water")
	await press("wander28_back")
	var used:int=a.grotto.claimed
	verify(used==g.watch.day(),"daily spring before the conversation")
	await press("world_use")
	await press("wander28_family")
	await press("wander28_kin_next")
	verify(("Савел" if water==1 else "Ярина") in v._dialogue(a)[1],"the child's way home")
	var gift:=3 if reply==1 else 1
	var before:int=g.gear.stock(gift)
	await press("wander28_stay" if reply==1 else "wander28_join")
	await press("wander28_kin_next")
	await press("wander28_kin_next")
	verify(v.paid and v.promised==reply and v.ending==mark and g.gear.stock(gift)==before+1,"independent response and signal")
	var cost:=1 if mark==1 else 3
	var gain:=3 if mark==1 else 0
	var stock:int=g.gear.stock(gain)
	g.gear.materials[cost]=2
	await press("wander28_trade")
	verify(g.gear.stock(cost)==1 and g.gear.stock(gain)==stock+2 and v.workday==used,"same day trade after water")
	await press("wander28_back")
	await transfer_back()
	v=a.village
	verify(v.ending==mark and v.promised==reply and v.paid and v.workday==used and a.grotto.claimed==used and a.reunion.tied,"coexisting saved branches")
	g.watch.elapsed+=480.
	tick(6)
	await press("world_use")
	await press("wander28_family")
	for i in 4:await press("wander28_kin_next")
	await press("wander28_trade")
	verify(g.gear.stock(cost)==0 and g.gear.stock(gain)==stock+4 and v.workday==used+1 and a.grotto.claimed==used,"workshop opens next day")
	await press("wander28_back")
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func run():
	for water in [1,2]:
		root.size=Vector2i(1280,720) if water==1 else Vector2i(2400,1080)
		for mark in [1,2]:
			for reply in [1,2]:
				await conversation(water,mark,reply)
				if not failures.is_empty():break
			if not failures.is_empty():break
		if not failures.is_empty():break
	print("WORKSHOP28 ",checks," checks, ",steps," ticks, failures ",failures)
	quit(int(not failures.is_empty()))
