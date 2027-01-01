extends "passage239.gd"

# The transfer should work even when the outgoing hero is already unloaded.
var imported239:={}

func go():
	await start_eight(235,handoff239)

func handoff239(side:int):
	imported239.clear()
	await passage239(side)
	if not failed.is_empty():return
	for id in range(235,240):
		if not ok(imported239.get(id,0)>0,"import during "+str(id)):return
	print("HANDOFF239 ",side," ",imported239," ",reloads," DR34 ",taps," taps")

func portable67():
	if not failed.is_empty():return
	if g.page=="saga":await press("saga_close")
	if not failed.is_empty():return
	var s=g.saga
	var id:int=s.current()
	var goal:Array=[s.witness.progress.duplicate(),s.witness.history.duplicate(true),s.traces.duplicate(),s.decision,s.paid,s.tracing,s.answers.duplicate()]
	var origin:Array=[l.region,l.kind,l.level,g.town.data.silver]
	var feet:Vector2=l._pos()
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"profile from the title screen"):return
	var codec=g.profiles.transfer
	var code:String=codec.encode(cfg)
	var decoded=codec.decode(code)
	if not ok(code.begins_with("DR34.") and decoded!=null,"portable checkpoint"):return
	await retire()
	if not ok(decoded.save(save)==OK,"write after shutdown"):return
	await launch()
	await press("continue")
	s=g.saga
	if not ok(l.active and not w.travel_target and origin==[l.region,l.kind,l.level,g.town.data.silver] and feet.distance_to(l._pos())<.51,"same room, floor, position and purse "+str([origin,feet,l._pos()])):return
	if not ok(goal==[s.witness.progress,s.witness.history,s.traces,s.decision,s.paid,s.tracing,s.answers],"keep both goals after importing "+str(id)):return
	imported239[id]=imported239.get(id,0)+1
	reloads+=1
