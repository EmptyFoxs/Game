extends "quick231.gd"

# Leave the throne unattended immediately after the real fight. Reopen the
# hero on the landing above it, then follow the same stairs back down.
var landings231:=0

func keeper231()->bool:
	for foe in g.foes:
		if not foe.dead and foe.kind=="boss":return true
	return false

# Load the decoded bytes after shutdown. Returning to the title saves the
# profile, so an import performed before that would be overwritten.
func transfer231(bottom:int):
	var prior:Array=[g.saga.witness.progress.duplicate(),g.saga.witness.history.duplicate(true),g.saga.decision]
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"save at the landing"):return
	var codec=g.profiles.transfer
	var text:String=codec.encode(cfg)
	var copy=codec.decode(text)
	if not ok(text.begins_with("DR34.") and copy!=null,"decode the landing checkpoint"):return
	if not ok(copy.get_value("district","floor",-1)==bottom-1 and copy.get_value("district","marks",{}).get("12/%d/boss"%bottom,false),"checkpoint includes the defeated keeper downstairs"):return
	await retire()
	if not ok(copy.save(save)==OK,"import the landing checkpoint after shutdown"):return
	await launch()
	await press("continue")
	reloads+=1
	ok(prior==[g.saga.witness.progress,g.saga.witness.history,g.saga.decision],"preserve the tithe and unfinished crown")

func portable67():
	if not failed.is_empty():return
	if Rat231.live(g.saga) and not g.saga.tracing and Rat231.room(l) and not Rat231.stage(g.saga):
		var bottom:int=l.level
		if not ok(bottom>=2 and l.done("boss") and not keeper231(),"defeat the keeper before leaving"):return
		await stairs231("exit")
		if not failed.is_empty():return
		fight_inside()
		var landing:Vector2=l._pos()
		for restore in 2:
			if restore:await transfer231(bottom)
			if not failed.is_empty():return
			if not ok(l.active and l.kind=="dungeon" and l.region==12 and l.level==bottom-1 and l._pos().distance_to(landing)<.35 and l.saga_site()=="down","same landing above the throne "+str([l.level,l._pos(),landing,l.saga_site()])):return
			if not ok(not g.saga.ready() and g.saga.paid==231 and Rat231.result(g.saga,924)<0 and not Rat231.stage(g.saga),"no crown or reward on the stairs"):return
			for key in Rat231.SITES:
				if not ok(not l.sites.has(key),"no duplicate on the landing "+key):return
		await stairs231("down")
		if not failed.is_empty():return
		if not ok(Rat231.room(l) and l.level==bottom and not keeper231() and l.done("boss") and l.sites.has_all(Rat231.SITES.slice(0,3)) and l.saga_site()==Rat231.SITES[0],"return to the vacant throne before choosing"):return
		landings231+=1
	await super.portable67()
	if failed.is_empty() and Rat231.room(l):
		ok(l.done("boss") and not keeper231(),"DR34 cannot create another keeper")

func rat231(side:int):
	var before:=landings231
	await super.rat231(side)
	if not failed.is_empty():return
	if not ok(landings231==before+1 and g.saga.answers[231]==side and g.saga.paid==232,"one transfer upstairs per outcome"):return
	print("DEPTH231 ",side," ",landings231," landings ",reloads," DR34 ",underground," attacks")
