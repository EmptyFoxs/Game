extends "snare155.gd"

# Leave the game between the lever and rescue, including concealed stance.
func carry155(side:int):
	if not failed.is_empty():return
	var spot:Vector2=w.pos()
	var paid:int=g.town.data.silver
	var target:Vector2=l.saga_world_point()
	await press("pause")
	await press("title")
	var profile:=ConfigFile.new()
	if not ok(profile.load(save)==OK,"profile on the trail"):return
	var codec=g.profiles.transfer
	var code:String=codec.encode(profile)
	var restored=codec.decode(code)
	if not ok(code.begins_with("DR34.") and restored!=null,"decode on the trail"):return
	await retire()
	if not ok(restored.save(save)==OK,"restore profile"):return
	await launch()
	await press("continue")
	reloads+=1
	if not ok(w.active and not l.active and w.pos().distance_to(spot)<.4 and w.travel_target==null,"continue on the road"):return
	if not ok(l.saga_world_point()==target and g.town.data.silver==paid and g.saga.paid==155,"same destination, no duplicate coins"):return
	ok(g.saga.witness.history.get(616)==[3,"city",side] and g.saga.echo(155).contains(g.saga.witness.Trail154.AFTER[side]),"the decision travels with the hero")

func visit155(j:int,label:String):
	if label.ends_with("-release"):
		var stage:=Trap.stage(g.saga)
		var quiet:bool=g.watch.sneaking
		await carry155(int(not quiet))
		if not failed.is_empty():return
		for t in 8:advance()
		if not ok(g.watch.sneaking==quiet and Trap.stage(g.saga)==stage and not g.saga.ready(),"preserve stance and lever"):return
		print("RESUME155 ",stage," DR34 ",reloads," quiet ",quiet)
	await super.visit155(j,label)
