extends "spark252.gd"

# Check the handover only. The clock and its outcomes still need their own route.
func go():
	await start_eight(252,whisper253)

func select253(cmd:String,expected:String):
	var feet:Vector2=l._pos()
	await menu_action("guide_saga")
	for button in [cmd,"saga_close"]:await press(button)
	if not failed.is_empty():return
	var s=g.saga
	if not ok(l.kind=="city" and l.region==34 and feet.distance_to(l._pos())<.2 and not w.travel_target,"pin a new goal in place"):return
	if not ok(l.saga_site()==expected and l.sites.has(expected),"point to "+expected+" got "+l.saga_site()):return
	await portable67()
	if not failed.is_empty():return
	s=g.saga
	if not ok(l.saga_site()==expected and l._pos().distance_to(feet)<.2 and not s.ready() and s.paid==253 and not s.receipt,"restore the lead without paying it"):return

func whisper253(seed:int):
	var recipient:int=g.saga.promise(253)
	if not ok(recipient==seed,"the whisper is known before opening the chest"):return
	await pair252(1-seed,seed)
	if not failed.is_empty():return
	var s=g.saga
	var home:String=["house","forge"][recipient]
	var silver:int=g.town.data.silver
	var ledger:Dictionary=s.witness.history.duplicate(true)
	if not ok(s.answers[252]!=recipient and s.promise(253)==recipient and l.saga_site()=="dungeon","do not derive the keeper from the second explosion"):return
	await select253("saga_oath",home)
	if not failed.is_empty():return
	await select253("saga_fight","dungeon")
	if not failed.is_empty():return
	await select253("saga_trace","landmark")
	if not failed.is_empty():return
	await select253("saga_trace","dungeon")
	if not failed.is_empty():return
	await select253("saga_oath",home)
	if not failed.is_empty():return
	s=g.saga
	if not ok(s.oath and s.deeds.get(246)==recipient and s.promise(253)==recipient and s.current()==253 and not s.main_count and not s.trace_count and not s.oath_count and s.witness.history==ledger and g.town.data.silver==silver,"all three leads remain open"):return
	print("WHISPER253 ",home," ",taps," taps ",reloads," DR34")
