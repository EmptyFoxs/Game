extends "road153.gd"

func journey153(side:int):
	await super.journey153(side)
	if not failed.is_empty():return
	var paw=g.saga.witness.Paw
	var beast:String=paw.SITES[0]
	var screen:String=paw.SITES[1]
	var rack:String=paw.SITES[2]
	await station151(beast)
	if not ok(not g.saga.ready() and paw.stage(g.saga)==1,"a frightened animal cannot be released"):return
	await station151(screen)
	await station151(rack)
	if not ok(paw.stage(g.saga)==11,"both precautions can be taken before choosing"):return
	await transfer153(side)
	if not failed.is_empty():return
	if side:await station151(screen)
	await station151(beast)
	if not side:
		if not ok(paw.stage(g.saga)==7 and not g.saga.ready(),"tag needs delivery"):return
		await station151(rack)
	if not ok(g.saga.ready() and g.saga.witness.history.get(612)==[2,"city",side] and g.saga.encounter()[0]=="read","actual action selects the outcome"):return
	var point:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(153)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.awarded and g.saga.answers.size()==154 and g.saga.answers[153]==side and g.saga.paid==154 and g.town.data.silver==due,"single payment for chosen vow"):return
	for key in ["saga_next","saga_close"]:await press(key)
	if not ok(g.saga.current()==154 and not g.saga.ready() and l.region==2 and l.kind=="city" and l._pos().distance_to(point)<.15 and l.saga_site()=="exit","next task points out of town without moving the hero"):return
	var destination:Vector2=l.saga_world_point()
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"save after Bagira"):return
	var codec=g.profiles.transfer
	var text:String=codec.encode(cfg)
	var copy=codec.decode(text)
	if not ok(text.begins_with("DR34.") and copy!=null,"transfer after vow"):return
	await retire()
	if not ok(copy.save(save)==OK,"restore vow"):return
	await launch()
	await press("continue")
	reloads+=1
	if not ok(g.saga.current()==154 and g.saga.paid==154 and g.saga.answers[153]==side and g.town.data.silver==due and not g.saga.receipt,"no duplicate payment on return"):return
	if not ok(l.active and l.kind=="city" and l.region==2 and l._pos().distance_to(point)<.51 and l.saga_world_point()==destination and l.saga_site()=="exit","same position and route after DR34"):return
	if not ok(g.saga.witness.history.get(608)==[2,"city",side] and g.saga.accounts.told.get(153)==side,"defence and testimony survive vow"):return
	await venue("exit")
	if not ok(w.active and not l.active and w.pos().distance_to(w.center(2)+l.DOOR)<4. and g.saga.current()==154 and not g.saga.ready() and w.travel_target==null,"manual exit outside keep, no travel or credit"):return
	await road(w.center(2)+l.DOOR,"return to Bagira","door2")
	if not ok(l.sites.has_all(paw.SITES) and g.saga.echo(154).contains(paw.AFTER[side]),"lasting evidence"):return
	await station151(beast)
	if not ok(g.notice==paw.AFTER[side] and g.saga.paid==154 and g.town.data.silver==due and l.sites[beast].node.get_child_count()==1-side,"beast or tracks, no repeat payment"):return
	print("VOW153 answer ",side," exit ",w.pos()," target ",l.saga_world_point()," reward ",g.saga.silver(153))
