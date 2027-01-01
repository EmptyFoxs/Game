extends "quick189.gd"

# Visit the grating BEFORE consenting to the attack. Interrupt the work by
# going into the sleeping pantheon and transfer the hero on that floor.
var below189:=0

func portable67():
	if not failed.is_empty():return
	if g.saga.tracing and g.saga.current()==189 and Chain189.stage(g.saga,757)>0:
		var before:=Chain189.stage(g.saga,757)
		if not ok(l.under_city and not g.siege.active and not Chain189.stage(g.saga),"the attackers wait outside"):return
		fight_inside()
		await venue("down")
		if not ok(l.kind=="dungeon" and l.level==1 and l.saga_site()=="exit" and not g.saga.ready(),"descend to sleeping pantheon"):return
		for key in Chain189.SITES:
			if not ok(not l.sites.has(key),"no copied chain station in the lower hall"):return
		fight_inside()
		await super.portable67()
		if not failed.is_empty():return
		if not ok(l.level==1 and l.kind=="dungeon" and Chain189.stage(g.saga,757)==before and not g.saga.ready(),"partial work restored below"):return
		fight_inside()
		await venue("exit")
		if not ok(l.level==0 and l.kind=="dungeon" and l.done("secret") and Chain189.stage(g.saga,757)==before,"same links and open grating"):return
		below189+=1
		if before==4:
			# Approach without taking another turn at the ring.
			var point:Vector2=l.sites[Chain189.SITES[4]].pos
			for attempt in 10:
				fight_inside()
				if not failed.is_empty():return
				await menu_action("guide_saga")
				await press("saga_go")
				for frame in 1600:
					if l.danger() or g.page!="" or l.trail.is_empty():break
					frame_inside()
				if not l.danger():break
			if not ok(l.near(Chain189.SITES[4],1.34),"return to dogs on foot "+str([l._pos(),point])):return
			return
	await super.portable67()

func chain189(side:int):
	if not ok(l.siege_briefing(),"turn back from Lilim before giving the order"):return
	await press("guide_back")
	await under189(side)
	if not failed.is_empty():return
	if not ok(below189==side+1 and l.active and l.kind=="city" and l.saga_site()=="companion" and not g.siege.active and not g.saga.ready() and not Chain189.stage(g.saga),"still need to take the flag"):return
	await portable67()
	if not failed.is_empty():return
	await venue("companion")
	await assault189(side)
	if not failed.is_empty():return
	await march189(1-side)
	if not failed.is_empty():return
	var due:int=g.town.data.silver+g.saga.silver(189)
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","both physical stories resolved"):return
	for cmd in ["saga_pick0","saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==190 and g.saga.paid==190 and g.town.data.silver==due and g.saga.traces.get(189)==1-side and g.saga.witness.history.get(757)==[35,"dungeon",side] and g.saga.witness.history.get(756)==[35,"city",1-side],"the charge preserves the earlier operation"):return
	print("EARLY189 ",side," ",below189," lower visits ",taps," taps ",reloads," DR34")
