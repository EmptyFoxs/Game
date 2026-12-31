extends "sediment154.gd"

# Continue each physical return from the scales. No quest state or position
# injection after the original starting point outside the Lost City.
const Track154=preload("res://saga/trail154.gd")

func launch():
	if DisplayServer.get_name()=="headless":root.size=Vector2i(915,412)
	await super.launch()

func tracks154(i:int):
	await road(w.center(3)+Track154.OFFSETS[i],"track "+str(i),Track154.SITES[i])

func both154(side:int,due:int)->bool:
	var s=g.saga
	var story:String=s.echo(155)
	return ok(s.current()==155 and s.paid==155 and s.answers[154]==-1 and s.traces.get(154,-1)==(-1 if side else 1) and g.town.data.silver==due,"single payment and separate report") and ok(s.witness.history.get(616)==[3,"city",1-side] and s.witness.history.get(617)==[3,"dungeon",side] and not s.witness.progress.has(616) and not s.witness.progress.has(617),"independent choices after payment") and ok(story.contains(Sediment.AFTER[side]) and story.contains(Track154.AFTER[1-side]),"both outcomes visible in 155")

func wash154(side:int):
	await super.wash154(side)
	if not failed.is_empty():return
	await crossing_inside("exit")
	if not ok(w.active and Track154.live(g.saga) and not g.saga.ready(),"underground evidence alone cannot advance the story"):return
	var field:=1-side
	await tracks154(field)
	if not ok(Track154.stage(g.saga)==1<<field,"first print"):return
	await tracks154(side)
	if not ok(Track154.stage(g.saga)==3 and g.saga.witness.history.get(617)==[3,"dungeon",side],"tracks leave the map intact"):return
	await tracks154(2+field)
	if not ok(Track154.stage(g.saga)==7+4*field,"start at either end"):return
	var due:int=g.town.data.silver+g.saga.silver(154)
	await tracks154(3-field)
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.encounter()[0]=="read","finish in the open world"):return
	var p:Vector2=w.pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.awarded and g.town.data.silver==due,"signed and paid"):return
	await press("saga_next")
	await press("saga_close")
	if not ok(w.active and w.pos().distance_to(p)<.4 and w.travel_target==null,"no transfer after signing") or not both154(side,due):return
	await tracks154(2+field)
	if not ok(g.notice==Track154.AFTER[field],"return to the opposite post"):return
	await road(w.center(3)+l.DEPTH,"back to the scales in 155","depth3")
	if not ok(Sediment.in_room(l) and l.sites.has_all(Sediment.SITES),"all three stations after signing"):return
	await use130(Sediment.SITES[2])
	if not ok(g.notice==Sediment.AFTER[side],"balance remembers the chosen map") or not both154(side,due):return
	var at:Vector2=l._pos()
	await press("pause")
	await press("title")
	var src:=ConfigFile.new()
	if not ok(src.load(save)==OK,"signed profile on disk"):return
	var codec=g.profiles.transfer
	var restored=codec.decode(codec.encode(src))
	if not ok(restored!=null,"decode signed DR34"):return
	await retire()
	if not ok(restored.save(save)==OK,"restore signed DR34"):return
	await launch()
	await press("continue")
	reloads+=1
	if not ok(Sediment.in_room(l) and at.distance_to(l._pos())<.51,"same hall after reload") or not both154(side,due):return
	await use130(Sediment.SITES[side])
	if not ok(g.notice==Sediment.AFTER[side] and g.town.data.silver==due,"no repeated reward at the sluice"):return
	print("MIXED154 ",root.size," field ",field," scales ",side," paid ",g.saga.paid," silver ",g.saga.silver(154))
