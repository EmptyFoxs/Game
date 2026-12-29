extends "wells34.gd"

func resume_room():
	var position:Vector2=l._pos()
	await button("pause")
	await button("title")
	await finish()
	await start()
	l=g.locals
	await button("continue")
	verify(l.active and l.kind=="house" and position.distance_to(l._pos())<.45,"real resume "+str(l._pos()))

func play(side:int):
	path="user://rims%d-%d.cfg"%[side,Time.get_ticks_usec()]
	await start()
	l=g.locals
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume","quarter"]:
		await button(key)
	await menu("guide_saga")
	await button("saga_play")
	if not failures.is_empty():return
	verify(g.saga.ready() and g.saga.current()==0 and l.kind=="city","city")
	if side==0:await button("saga_trace")
	await button("saga_close")
	await visit("house")
	if not failures.is_empty():return
	verify(l.sites.has("runner34") and l.root.has_node("Token34/Coin"),"visible medal")
	await menu("guide_walk:runner34")
	for i in 400:
		if not failures.is_empty() or g.page!="":break
		frame()
	verify(l.near("runner34") and g.page=="saga" and g.saga.tracing and g.saga.ready(),"real desk")
	if not failures.is_empty():return
	await button("saga_rim34_press")
	verify(g.saga.token.missed and not g.saga.token.compared,"wrong alignment")
	await button("saga_rim34_left")
	if side==0:await shot("notches")
	await button("saga_close")
	await resume_room()
	verify(g.saga.token.angle==1 and g.saga.token.missed and not g.saga.token.compared,"angle after reload")
	await menu("guide_saga")
	await button("saga_rim34_left")
	await button("saga_rim34_press")
	verify(g.saga.token.compared,"match")
	await button("saga_care" if side==0 else "saga_watch")
	var prior:int=g.town.data.silver
	var expected:int=g.saga.silver(0)
	await button("saga_pick"+str(side))
	if not failures.is_empty():return
	verify(g.saga.receipt and g.saga.traces[0]==side and g.saga.answers==[side] and g.town.data.silver==prior+expected,"both answers")
	await button("saga_next")
	await button("saga_close")
	await visit("exit")
	await visit("house")
	await resume_room()
	verify(l.root.has_node("Token34/Cord" if side==0 else "Token34/Paper"),"changed room")
	await menu("guide_walk:runner34")
	for i in 220:
		if not failures.is_empty() or not l.active:break
		frame()
		if l.near("runner34") and l.target=="":break
	verify(g.town.data.silver==prior+expected and g.saga.answers==[side] and g.saga.traces[0]==side and g.page=="","no replay")
	await shot("cord" if side==0 else "report")
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func run():
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	root.disable_3d=true
	for side in 2:
		await play(side)
		if not failures.is_empty():break
	print("TOKEN34 ",checks," checks, ",steps," steps, ",taps," taps, ",captured," shots, failures ",failures.slice(0,4))
	quit(int(not failures.is_empty()))
