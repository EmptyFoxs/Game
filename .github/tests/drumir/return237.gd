extends "passage237.gd"

func go():
	await start_eight(229,return237)

# Carry Av's actual promise out of the mine to the next briefing.
func return237(side:int):
	await cross231(side)
	if not failed.is_empty():return
	var answer:int=g.saga.answers[230]
	await passage237(side)
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.promise(239)==answer and s.path(239)[0]==("forge" if answer==0 else "inn"),"the forge or inn still follows Av's decision"):return
	for i in range(229,238):
		if not ok(s.witness.history[4*i][2]==side and s.witness.history[4*i+1][2]==1-side and s.traces.get(i)==side,"both choices at the stairs "+str(i)):return
	var balance:int=g.town.data.silver
	var desk:Array=s.witness.Door222.SITES
	if not ok(l.sites.has("companion") and not l.sites.has(desk[3]) and l.sites.has(desk[4+side]) and not g.siege.active,"only one commander left the old desk"):return
	await venue("companion")
	if not ok(l.siege_briefing() and l.visitor=="Сиреневый" and g.hud.zones.has("guide_siege"),"stand before the real commander"):return
	await press("guide_back")
	await portable67()
	if not failed.is_empty():return
	if not ok(not g.siege.active and l.near("companion") and g.saga.paid==238 and not g.saga.ready() and g.town.data.silver==balance and g.saga.promise(239)==answer,"decline and remain on the square"):return
	print("RETURN237 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks ",snappedf(length_m,.01)," m")
