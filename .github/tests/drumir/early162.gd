extends "leash162.gd"

# Follow the optional objective first. Floor 1 has a normal lever. Even if
# pulled before the descent it must not award the echo or lose boss credit.
func menu_action(key:String):
	if key=="guide_walk:down" and g.saga.current()==162 and l.level==0 and not g.saga.tracing:
		var p:Vector2=l._pos()
		await super.menu_action("guide_saga")
		for cmd in ["saga_trace","saga_close"]:await press(cmd)
		if not ok(Cord162.live(g.saga) and l.saga_site()=="down" and l._pos().distance_to(p)<.25,"early trace points down, stays in kilns"):return
		if not l.done("secret"):await crossing_inside("secret")
		if not ok(l.done("secret") and not g.saga.trace_count and not g.saga.main_count,"opening the grille is not a rescue"):return
		await portable67()
		if not ok(l.done("secret") and not g.saga.ready() and l.saga_site()=="down","keep earlier lever open"):return
	await super.menu_action(key)

func crossing_inside(key:String):
	await super.crossing_inside(key)
	if key!="boss" or g.saga.current()!=162 or not failed.is_empty():return
	if not ok(Cord162.live(g.saga) and g.saga.main_count==1 and not g.saga.trace_count and l.sites.has_all(Cord162.SITES),"fight while tracing preserves both paths"):return
	await tone162(1,1)
	await portable67()
	if not ok(l.done("boss") and g.saga.main_count==1 and not g.saga.ready() and Cord162.stage(g.saga)==1,"no respawn during trace"):return
	await tone162(3,4)
	await tone162(3,0)
	await super.menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	ok(not g.saga.tracing and g.saga.ready() and not l.sites.has(Cord162.SITES[0]),"shelve echo without losing keeper")
	print("EARLY162 ",taps," taps ",reloads," DR34")
