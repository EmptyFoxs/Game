extends "shift224.gd"

# An unfinished lock or thread may be left upstairs. Cross the actual floor
# boundary without taking a station or a reward into the next hall.
var descents:=0

func stairs224(key:String):
	var level:int=l.level
	for attempt in 8:
		fight_inside()
		if not failed.is_empty():return
		await menu_action("guide_walk:"+key)
		for j in 1500:
			if not l.active or l.level!=level or l.danger() or g.page!="" or (l.trail.is_empty() and l.target==""):break
			frame_inside()
		if not l.active or l.level!=level or g.page!="":break
	ok(l.active and l.level!=level,"walk to "+key+" "+str([l._pos(),g.notice,g.page]))

func swap224(tracing:bool):
	await super.swap224(tracing)
	if not failed.is_empty():return
	if tracing and Deal224.stage(g.saga,897)>0:
		await venue("dungeon")
		if not failed.is_empty():return
		var before:=Deal224.stage(g.saga,897)
		if not l.done("secret"):await use130("secret")
		fight_inside()
		if not ok(l.done("secret") and l.done("chest") and Deal224.stage(g.saga,897)==before,"unlock the descent without touching the ransom"):return
		await stairs224("down")
		if not failed.is_empty():return
		for reload in 2:
			fight_inside()
			if reload:await super.portable67()
			if not failed.is_empty():return
			if not ok(l.active and l.kind=="dungeon" and l.level==1 and l.region==34 and l.saga_site()=="exit" and Deal224.stage(g.saga,897)==before and not g.saga.ready(),"keep the evidence upstairs "+str([l.kind,l.level,l.saga_site()])):return
			for k in Deal224.SITES+Door222.SITES:
				if not ok(not l.sites.has(k),"no copied fittings below "+k):return
		fight_inside()
		await stairs224("exit")
		if not ok(Deal224.room(l) and l.done("secret") and l.done("chest") and Deal224.stage(g.saga,897)==before and l.sites.has_all(Deal224.SITES.slice(3)),"same chest and lock after returning"):return
		fight_inside()
		await venue("exit")
		if not ok(g.saga.paid==224 and not g.saga.ready() and g.saga.tracing and not g.saga.main_count and not g.saga.trace_count,"no mission credit for fighting below"):return
		descents+=1

func shift224(side:int):
	var prior:=descents
	await super.shift224(side)
	if not failed.is_empty():return
	if not ok(descents==prior+1,"one trip downstairs per solution"):return
	print("DEPTH224 ",side," ",descents," descents ",reloads," DR34 ",underground," attacks")
