extends "petition225.gd"

# One profile through both sides of the deal and the grant, then back to Lana.
func go():
	await start_eight(223,cross225)

func cross225(side:int):
	for task:Callable in [pair223,pair224,pair225]:
		await task.call(side,1-side)
		if not failed.is_empty():return
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.active and not s.receipt and s.current()==226 and s.paid==226 and not s.ready() and s.goal()==["room",12,"market"] and l.active and l.kind=="city" and l.region==34 and w.travel_target==null,"a permit is not a teleport to Eldorado"):return
	for id in [223,224,225]:
		if not ok(s.witness.history[4*id][2]==side and s.witness.history[4*id+1][2]==1-side and s.traces.get(id)==side,"retain the choice and evidence "+str(id)):return
	if not ok(s.answers[223]==side and s.answers[224]==-1 and s.answers[225]==-1 and s.promise(228)==side,"the permit does not overwrite the courier's decision"):return
	var due:int=g.town.data.silver
	await venue("inn")
	await station151(Lana223.SITES[0])
	if not ok(g.notice==Lana223.AFTER[side] and s.paid==226 and g.town.data.silver==due,"Lana still remembers "+g.notice):return
	await venue("exit")
	await station151(Deal224.SITES[0])
	if not ok(g.notice==Deal224.AFTER[side] and s.paid==226 and g.town.data.silver==due,"the board keeps the evidence "+g.notice):return
	await station151(Petition225.SITES[3])
	if not ok(g.notice==Petition225.SIGNS[1-side] and g.town.data.silver==due and s.paid==226,"the new number cannot be claimed twice "+g.notice):return
	print("CROSS225 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
