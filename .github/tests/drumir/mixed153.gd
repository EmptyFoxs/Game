extends "wide153.gd"

# The optional scent route may interrupt the action on the square.
# Reach it by the city's actual stairs, then return via the world entrance.
func journey153(side:int):
	if not ok(at_keep153(side) and l.visitor=="Багира","starting point"):return
	await venue("companion")
	await press("talk34_private")
	await press("saga_close")
	await station151("paw153_rack" if side else "paw153_screen")
	var before:int=g.saga.witness.progress.get(612,0)
	if not ok(before==(9 if side else 3),"uncommitted work"):return
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(l.active and l.kind=="city" and l.saga_site()=="dungeon","steps inside the city"):return
	await venue("dungeon")
	if not ok(g.saga.witness.Scent.in_room(l) and g.saga.witness.progress.get(612)==before,"descent keeps the preparations"):return
	if side:await use130("scent153_medic")
	await use130("scent153_briar")
	await use130("scent153_medic" if side else "scent153_lances")
	if not ok(g.saga.ready() and g.saga.witness.history.get(613)==[2,"dungeon",1-side],"separate outcome downstairs"):return
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	await crossing_inside("exit")
	if not failed.is_empty():return
	if w.active:await road(w.center(2)+l.DOOR,"back to the square","door2")
	if not ok(l.active and l.kind=="city" and l.saga_site()=="paw153_beast","route to the waiting beast"):return
	await transfer153(side)
	if not ok(g.saga.witness.progress.get(612)==before and g.saga.witness.history.get(613)==[2,"dungeon",1-side],"both routes survive reload"):return
	await station151("paw153_beast")
	if not side:await station151("paw153_rack")
	if not ok(g.saga.ready() and not g.saga.tracing,"finish on the square"):return
	var due:int=g.town.data.silver+g.saga.silver(153)
	for cmd in ["saga_pick0","saga_next","saga_close"]:await press(cmd)
	var echo:String=g.saga.echo(154)
	if not ok(g.saga.paid==154 and g.saga.answers[153]==side and g.town.data.silver==due and echo.contains(g.saga.witness.Paw.AFTER[side]) and echo.contains(g.saga.witness.Scent.AFTER[1-side]),"both outcomes in the next chapter"):return
	await carry_both(side)

func carry_both(side:int):
	for j in 2:
		await station151("paw153_screen")
		await transfer_done(side)
		if not failed.is_empty():return
	print("MIXED153 city ",side," moat ",1-side," paid ",g.saga.paid)

func transfer_done(side:int):
	if not failed.is_empty():return
	var at:Vector2=l._pos()
	var paid:int=g.town.data.silver
	await press("pause")
	await press("title")
	var src:=ConfigFile.new()
	if not ok(src.load(save)==OK,"receipt on disk"):return
	var codec=g.profiles.transfer
	var copy=codec.decode(codec.encode(src))
	if not ok(copy!=null,"read receipt"):return
	await retire()
	if not ok(copy.save(save)==OK,"write receipt"):return
	await launch()
	await press("continue")
	reloads+=1
	ok(g.saga.current()==154 and g.saga.paid==154 and g.town.data.silver==paid and l._pos().distance_to(at)<.51 and g.saga.witness.history.get(612)==[2,"city",side] and g.saga.witness.history.get(613)==[2,"dungeon",1-side],"both outcomes after save")
