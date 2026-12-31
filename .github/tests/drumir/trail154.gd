extends "road154.gd"

const Trail154=preload("res://saga/trail154.gd")

func sample154(j:int):
	await road(w.center(3)+Trail154.OFFSETS[j],"terrace "+str(j),Trail154.SITES[j])

func journey153(side:int):
	await super.journey153(side)
	if not failed.is_empty():return
	var entry:=length_m
	await sample154(2+side)
	if not ok(Trail154.stage(g.saga)==0,"need both tracks"):return
	await sample154(side)
	await carry154(side)
	if not ok(Trail154.stage(g.saga)==1<<side,"first impression saved"):return
	await sample154(1-side)
	if not ok(Trail154.stage(g.saga)==3 and not g.saga.ready(),"clues alone do not resolve the hunt"):return
	await sample154(3-side)
	await road(w.center(3)+Vector2(-12,9),"wind")
	if not ok(Trail154.stage(g.saga)==3 and not g.saga.ready(),"strip torn, clues retained"):return
	await sample154(2+side)
	await road(w.center(3)+Vector2(-11,18),"taut")
	await carry154(side)
	if not ok(Trail154.stage(g.saga)==7+4*side,"same strip on resume"):return
	var due:int=g.town.data.silver+g.saga.silver(154)
	await sample154(3-side)
	if not ok(g.saga.ready() and g.saga.witness.history.get(616)==[3,"city",side] and g.saga.encounter()[0]=="read","route settles verdict"):return
	var spot:Vector2=w.pos()
	for cmd in ["saga_pick0","saga_next","saga_close"]:await press(cmd)
	if not ok(g.saga.current()==155 and g.saga.paid==155 and g.saga.answers[154]==-1 and g.town.data.silver==due and w.pos().distance_to(spot)<.4 and w.travel_target==null,"payment without travel"):return
	await sample154(2+side)
	if not ok(g.notice==Trail154.AFTER[side] and g.saga.echo(155).contains(g.notice) and g.town.data.silver==due,"persistent result and no duplicate payment"):return
	print("TRAIL154 side ",side," m ",length_m-entry," next ",g.saga.current()," payment ",g.saga.silver(154))
