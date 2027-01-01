extends "pier204.gd"

const Spirit205=preload("res://saga/spirit205.gd")

func pier204(side:int):
	await super.pier204(side)
	if failed.is_empty():await spirit205(side)

func staff205(side:int):
	var keys:=Spirit205.SITES
	var spot:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(spot)<.2 and l.saga_site()=="temple","walk to the staff"):return
	await venue("temple")
	if not ok(l.kind=="temple" and not g.saga.ready() and not g.saga.trace_count,"no voice on the threshold"):return
	if not space185(keys.slice(3)):return
	if side:
		await station151(keys[5])
		if not ok(Spirit205.stage(g.saga,821)==4 and l.sites[keys[5]].part.visible,"ring resonates at staff"):return
		var p:Vector2=l.sites[keys[5]].pos
		steer180(p+Vector2.RIGHT*1.15)
		for j in 101:frame_inside()
		if not ok(Spirit205.stage(g.saga,821)==4,"opposite side cannot hear the trapped soul"):return
		steer180(p+Vector2.LEFT*1.15)
		await view159("spirit205-listen")
		for j in 101:frame_inside()
		if not ok(Spirit205.stage(g.saga,821)==5 and not l.sites[keys[5]].part.visible,"only listen inside ring "+str([l._pos(),p])):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Spirit205.stage(g.saga,821)==5 and l.saga_site()==keys[4],"hear the echo after transfer"):return
		await station151(keys[4])
	else:
		await station151(keys[4])
		await station151(keys[4])
		if not ok(Spirit205.stage(g.saga,821)==2 and not g.saga.ready(),"same ribbon twice"):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Spirit205.stage(g.saga,821)==2 and l.saga_site()==keys[3],"white ribbon after transfer"):return
		await station151(keys[3])
		if not ok(Spirit205.stage(g.saga,821)==3 and not g.saga.ready(),"two ribbons remain untied"):return
		await station151(keys[5])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(821)==[7,"temple",side],"voice of the staff "+str([g.notice,Spirit205.stage(g.saga,821)])):return
	spot=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and l._pos().distance_to(spot)<.2,"retain distinct support choices on site"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func soul205(side:int):
	var keys:=Spirit205.SITES
	if not ok(l.saga_site()=="dungeon","enter by hand "+l.saga_site()):return
	await venue("dungeon")
	if not ok(l.under_city and Spirit205.room(l) and not g.saga.ready() and not g.saga.main_count,"first floor gives no credit"):return
	if not space185(keys.slice(0,3)):return
	await use130(keys[2])
	if not ok(not Spirit205.stage(g.saga) and not g.saga.ready(),"the guard needs a voice"):return
	await use130(keys[side])
	var helped:=Spirit205.result(g.saga,821)==side
	var first:int=(4 if side else 1)+int(helped)
	if not ok(Spirit205.stage(g.saga)==first,"trace affects work "+str([first,Spirit205.stage(g.saga)])):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Spirit205.stage(g.saga)==first and not g.saga.ready(),"keep the first step"):return
	if side:
		await use130(keys[0])
		if not ok(Spirit205.stage(g.saga)==first,"no voice on wrong facet"):return
		for i in (6-first):await use130(keys[1])
		if not ok(Spirit205.stage(g.saga)==6 and l.saga_site()==keys[0],"align with stone"):return
		await view159("spirit205-prism")
		await use130(keys[1])
		if not ok(Spirit205.stage(g.saga)==4,"missing the facet means another turn"):return
		for i in 2:await use130(keys[1])
		await use130(keys[0])
		if not ok(Spirit205.stage(g.saga)==7 and not g.saga.ready(),"copy, not the report"):return
	else:
		await use130(keys[0])
		if not ok(Spirit205.stage(g.saga)==first,"early strike on the closed chain"):return
		for n in range(first,3):
			for j in 190:
				if l.sites[keys[0]].open:break
				frame_inside()
			if not ok(l.sites[keys[0]].open and l.sites[keys[0]].title=="Ударить!","wait for the opening"):return
			if n==2:await view159("spirit205-break")
			await use130(keys[0])
			if not ok(Spirit205.stage(g.saga)==n+1,"strike through the opening"):return
		if not ok(l.sites[keys[2]].part.visible and not g.saga.ready(),"the wizard needs an escort"):return
		await view159("spirit205-free")
	await portable67()
	if not failed.is_empty():return
	if not ok(Spirit205.stage(g.saga)==(7 if side else 3) and l.saga_site()==keys[2] and l.sites[keys[2]].part.visible==not bool(side) and not g.saga.ready(),"save before speaking with the guard"):return
	await use130(keys[2])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(820)==[7,"dungeon",side],"guard remembers "+str([g.notice,g.page,Spirit205.stage(g.saga)])):return
	if g.saga.decision<0:
		await press("saga_close")
		await venue("exit")

func spirit205(side:int):
	if not ok(l.active and l.kind=="city" and l.region==7 and Spirit205.live(g.saga),"start in Frontier "+str([l.kind,l.region,g.saga.current(),g.page])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await staff205(side)
		else:await soul205(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no bridge quiz"):return
	var due:int=g.town.data.silver+g.saga.silver(205)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.passed and g.saga.encounter()[0]=="deed" and g.saga.paid==205,"the last question is a separate choice"):return
	await press("saga_pick"+str(1-side))
	if not ok(g.saga.receipt and g.saga.paid==206 and g.town.data.silver==due and l._pos().distance_to(feet)<.2,"single payment here"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==206 and g.saga.answers[205]==-1 and g.saga.promise(212)==1-side and g.saga.traces.get(205)==1-side and Spirit205.result(g.saga,820)==side and Spirit205.result(g.saga,821)==side,"name or pier survives transfer"):return
	if not ok(g.saga.echo(206)==Spirit205.AFTER[side]+" "+Spirit205.SIGNS[side],"journal retains both physical outcomes"):return
	if l.kind!="city":await venue("exit")
	await venue("temple")
	await station151(Spirit205.SITES[5])
	if not ok(g.notice==Spirit205.SIGNS[side] and g.town.data.silver==due,"return to staff "+g.notice):return
	await view159("spirit205-staff"+str(side))
	await venue("exit")
	await venue("dungeon")
	await use130(Spirit205.SITES[2])
	if not ok(g.notice==Spirit205.AFTER[side] and l.sites[Spirit205.SITES[2]].part.visible==not bool(side) and g.town.data.silver==due,"return to the guard "+g.notice):return
	await view159("spirit205-guard"+str(side))
	await venue("exit")
	if not ok(l.kind=="city" and l.region==7 and not g.saga.ready(),"depart from Frontier"):return
	print("SPIRIT205 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
