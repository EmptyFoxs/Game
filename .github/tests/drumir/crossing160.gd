extends "cradle160.gd"

# Same travelling profile from the canyon, including the optional descent
# before the siege. Neither the winch outcome nor the rope is preloaded.
const Gear159=preload("res://saga/winch159.gd")

func go():
	OS.set_environment("CRADLE160_FULL","1")
	await super.go()

func before_defence(side:int):
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(l.saga_site()=="dungeon" and l.kind=="city" and g.saga.tracing,"choose the underground detour"):return
	await venue("dungeon")
	if not ok(Gear159.in_room(l) and not g.saga.ready(),"reach the forest halls"):return
	if not side:
		await crossing_inside("secret")
		if not ok(Gear159.mark(g.saga)==2 and not g.saga.ready(),"sight from the forge"):return
		for j in [0,1,1,0]:await use130(Gear159.SITES[j])
	else:
		for j in [3,2,3]:await use130(Gear159.SITES[j])
	if not ok(g.page=="saga" and g.saga.witness.history.get(637)==[32,"dungeon",side],"physical winch outcome"):return
	for cmd in ["saga_watch" if not side else "saga_care","saga_close"]:await press(cmd)
	await portable67()
	await crossing_inside("exit")
	if not ok(w.active and not g.siege.active and g.saga.paid==159,"leave through the forest door"):return
	await road(w.center(32)+l.DOOR,"back from the winch","door32")
	if not ok(l.active and l.kind=="city" and l.visitor=="Младкор" and not g.siege.active,"return before defence"):return
	print("CROSSING160 from winch ",side," ",taps," taps ",reloads," DR34")

func load160(side:int,_assisted:bool):
	if not ok(g.saga.witness.history.get(637)==[32,"dungeon",side] and g.saga.decision==1-side,"winch survives siege and testimony"):return
	await super.load160(side,true)
	if failed.is_empty():ok(g.saga.witness.history.get(637)==[32,"dungeon",side] and g.saga.current()==161,"ledger after crossing")
