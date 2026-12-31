extends "hearth165.gd"

func extra165(side:int):
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l.saga_site()=="market","follow the herbalist"):return
	await venue("market")
	var left:="ward164_left"
	var right:="ward164_right"
	var desk:="ward164_desk"
	if not ok(l.region==16 and l.kind=="market" and l.sites.has_all([left,right,desk]) and not g.saga.ready(),"no answer just for arriving at market"):return
	await station151(desk if side else left)
	var stage:int=g.saga.witness.progress.get(661,0)
	if not ok(stage>0 and not g.saga.ready(),"unwind yarn or take the jar "+g.notice):return
	await portable67()
	if not ok(g.saga.tracing and l.kind=="market" and g.saga.witness.progress.get(661)==stage,"keep partially prepared remedy after DR34"):return
	if not side:await station151(left)
	await station151(right)
	if not ok(not g.saga.ready() and not g.saga.witness.history.has(661),"return to the desk to finish"):return
	await view159("herb165-"+str(side))
	await station151(desk)
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(661)==[16,"market",side] and not g.saga.witness.progress.has(661),"resolve the remedy at the counter "+g.notice):return
	var p:Vector2=l._pos()
	for cmd in ["saga_care" if side else "saga_watch","saga_close"]:await press(cmd)
	if not ok(g.saga.paid==165 and not g.saga.ready() and not g.saga.tracing and l._pos().distance_to(p)<.22,"keep player and chapter in place"):return
	await portable67()
	if not ok(g.saga.witness.history.get(661)==[16,"market",side],"remember market decision"):return
	await venue("exit")
	if not ok(l.active and l.kind=="city" and l.region==16,"walk back to the square"):return
	print("HERB165 ",side," ",taps," taps ",reloads," DR34")
