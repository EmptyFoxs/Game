extends "defense159.gd"

# The missing pin is later. First find Makaria in the fortress and hear
# both versions of the story about the bundle, without jumping away.
func home159(side:int,proof:String):
	await super.home159(side,proof)
	if not failed.is_empty():return
	var s=g.saga
	var cash:int=g.town.data.silver
	var at:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(s.current()==160 and s.tracing and s.accounts.live(s) and not s.ready() and l.kind=="city" and l.region==32 and l._pos().distance_to(at)<.2,"on foot in Yavanna "+str([s.current(),s.tracing,l.visitor,s.goal(),l.saga_site()])):return
	if side:
		await venue(s.accounts.witness(160))
		if not ok(g.page=="life" and s.accounts.evidence.has(160) and not s.ready(),"testimony at the guard"):return
		await press("life_back")
	await venue("companion")
	if not ok(l.visitor=="Макария" and not s.ready() and g.page=="district","Makaria at the wall"):return
	await press("talk34_read" if side else "talk34_private")
	if not ok(s.ready() and s.accounts.told.get(160)==side and g.page=="saga","the bundle"):return
	await press("saga_care" if side else "saga_watch")
	await press("saga_close")
	at=l._pos()
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"save by the rope"):return
	var codec=g.profiles.transfer
	var copy=codec.decode(codec.encode(cfg))
	if not ok(copy!=null,"DR34 by the rope"):return
	await retire()
	if not ok(copy.save(save)==OK,"write rope profile"):return
	await launch()
	await press("continue")
	reloads+=1
	s=g.saga
	if not ok(l.active and l.kind=="city" and l.region==32 and l._pos().distance_to(at)<.5 and not g.siege.active,"resume by the rope"):return
	if not ok(s.current()==160 and s.decision==1-side and s.accounts.told.get(160)==side and s.paid==160 and s.echo(158)==proof and g.town.data.silver==cash,"do not mix testimony, choice or reward"):return
	print("ROAD160 ",side," ",s.decision," ",l.saga_site()," ",l.visitor," ",taps," taps ",reloads," DR34")
