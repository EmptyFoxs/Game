extends "wells34.gd"

# No inserted answers. The two slots play 000 through 002 from character creation.
var restarts:=0
var routes:=0

func click(key:String):
	if not failures.is_empty():return
	await process_frame
	await process_frame
	var id:="saga_field_"+key
	if g.hud.zones.has(id):
		verify(g.hud.zones[id].size.y>=60.,"target "+id)
		for other in g.hud.zones:
			if id!=other and not other.ends_with("@"):
				verify(not g.hud.zones[id].intersects(g.hud.zones[other]),id+" and "+other)
	await button(id)

func interact(key:String,open:=true):
	if not failures.is_empty():return
	verify(l.sites.has(key),"missing "+key+" in "+l.kind)
	await menu("guide_walk:"+key)
	for i in 700:
		if not failures.is_empty() or g.page!="":break
		frame()
		if not open and l.target=="" and l.near(key):break
	verify(l.near(key) and g.page==("saga" if open else ""),"interaction "+key+" in "+l.kind+" from "+str(l._pos()))

func reload_here():
	if not failures.is_empty():return
	var pos:Vector2=l._pos()
	var room:String=l.kind
	var decisions:Dictionary=g.saga.traces.duplicate()
	var progress:Dictionary=g.saga.field.choice.duplicate()
	if g.page=="saga":await button("saga_close")
	await button("pause")
	await button("title")
	await finish()
	await start()
	l=g.locals
	await button("continue")
	verify(l.active and l.kind==room and pos.distance_to(l._pos())<.42 and decisions==g.saga.traces and progress==g.saga.field.choice,"restore "+room)
	restarts+=1

func token(side:int):
	path="user://lait34-%d-%d.cfg"%[side,Time.get_ticks_usec()]
	await start()
	l=g.locals
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume","quarter"]:
		await button(key)
	await menu("guide_saga")
	for key in ["saga_play","saga_trace","saga_close"]:await button(key)
	await visit("house")
	await interact("runner34")
	for key in ["saga_rim34_left","saga_rim34_left","saga_rim34_press","saga_care" if side==0 else "saga_watch","saga_pick"+str(side),"saga_next"]:await button(key)
	verify(g.saga.current()==1 and g.saga.traces.get(0)==side and g.saga.token.compared,"real token")
	await click("begin")
	g.command("saga_field_family")
	verify(g.saga.field.lait.vow<0,"companion must be present")

func names(side:int):
	await visit("exit")
	await interact("companion")
	if not failures.is_empty():return
	var prior:int=g.town.data.silver
	await click("family" if side==0 else "shield")
	await menu("guide_saga")
	await click("resume")
	verify(g.saga.field.lait.vow==side and l.visitor=="Лаит","meet Lait")
	await visit("temple")
	await interact("lait34_roll")
	await click("signal" if side==0 else "cord")
	verify(not g.saga.field.lait.stamp and g.saga.field.lait.note!="","token mismatch")
	await shot("roll"+str(side))
	await reload_here()
	await menu("guide_saga")
	await click("cord" if side==0 else "signal")
	await click("write" if side==0 else "rift")
	verify(g.saga.receipt and g.saga.answers==[side,side] and g.saga.traces.get(1)==side and g.town.data.silver==prior+g.saga.silver(1),"names settled")
	if not failures.is_empty():return
	await button("saga_next")
	await click("begin")
	await visit("exit")
	await visit("temple")
	await reload_here()
	await interact("lait34_roll",false)
	verify(g.town.data.silver==prior+g.saga.silver(1) and g.saga.current()==2,"read memorial")
	await shot("temple"+str(side))

func meal(side:int):
	await visit("exit")
	await menu("guide_saga")
	await click("lead")
	for i in 1100:
		if l.kind=="market" or g.page!="" or not failures.is_empty():break
		frame()
	verify(l.kind=="market" and l.root.has_node("Lait34"),"walk from book to market")
	await interact("lait34_bread")
	if not failures.is_empty():return
	var before:int=g.town.data.silver
	await click("apple")
	await click("pack")
	verify(not g.saga.field.lait.packed and g.saga.field.lait.note!="","one apple is not six")
	await click("bread")
	await reload_here()
	verify(g.saga.field.lait.apples==1 and g.saga.field.lait.loaf,"same ingredients")
	await menu("guide_saga")
	await click("apple")
	await shot("market"+str(side))
	await click("apple")
	await click("pack")
	verify(g.saga.field.lait.packed and g.page=="","packed")
	await visit("exit")
	await visit("inn")
	await interact("lait34_soup")
	await click("cart" if side else "cook")
	if not failures.is_empty():return
	if side==0:
		await click("left")
		await click("serve")
		verify(not g.saga.receipt,"pot not ready")
		await reload_here()
		verify(g.saga.field.lait.plates==[1,0],"remember bowls")
		await menu("guide_saga")
		for key in ["right","left","right","right","left"]:await click(key)
		await shot("soup")
		await click("serve")
	else:
		await visit("exit")
		await visit("cellar")
		await interact("lait34_sacks")
		await click("wet")
		await click("west")
		verify(not g.saga.receipt,"both seams required")
		await reload_here()
		verify(g.saga.field.lait.sacks==2,"wet sack remembered")
		await menu("guide_saga")
		await click("dry")
		await click("east")
		verify(not g.saga.receipt and g.saga.field.lait.note!="","bad road")
		await shot("flour")
		await click("west")
	if not failures.is_empty():return
	verify(g.saga.receipt and g.saga.answers==[side,side,-1] and g.saga.traces.get(2)==side and g.town.data.silver==before+g.saga.silver(2),"meal settled")
	await button("saga_next")
	await button("saga_close")
	await visit("exit")
	await visit("inn")
	await reload_here()
	await interact("lait34_soup",false)
	verify(g.saga.current()==3 and g.town.data.silver==before+g.saga.silver(2) and l.root.has_node("SecondShift")==bool(not side),"return to tavern")
	await shot("return"+str(side))
	if side==1:
		await visit("exit")
		await visit("cellar")
		await interact("lait34_sacks",false)
		verify(g.town.data.silver==before+g.saga.silver(2) and l.root.has_node("Lait34"),"no payment at cellar")
	if failures.is_empty():routes+=1

func run():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	shots=OS.get_environment("LAIT34_SHOTS")
	for side in 2:
		await token(side)
		if failures.is_empty():await names(side)
		if failures.is_empty():await meal(side)
		await finish()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		if not failures.is_empty():break
	verify(routes==2 and restarts==10,"two continuous runs")
	if not shots.is_empty() and DisplayServer.get_name()!="headless":verify(captured==10,"ten frames")
	print("LAIT34 ",checks," checks ",steps," steps ",taps," taps ",restarts," reloads ",captured," shots failures ",failures.slice(0,5))
	quit(int(not failures.is_empty()))
