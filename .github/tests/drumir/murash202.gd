extends "wing201.gd"

const Murash202=preload("res://saga/murash202.gd")

func wing201(side:int):
	await super.wing201(side)
	if failed.is_empty():await murash202(side)

func cup202(side:int):
	var keys:=Murash202.SITES
	var here:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l.kind=="city" and l._pos().distance_to(here)<.2 and l.saga_site()=="inn","start in the square"):return
	await venue("inn")
	if not ok(l.kind=="inn" and not g.saga.ready(),"no trace for entering tavern"):return
	if not space185(keys.slice(3)):return
	await station151(keys[5])
	if not ok(not Murash202.stage(g.saga,809),"cannot sign for an empty cup"):return
	if side:
		await station151(keys[4])
		var p:Vector2=l.sites[keys[4]].pos
		steer180(p+Vector2(0.,.94))
		await station151(keys[4])
		if not ok(Murash202.stage(g.saga,809)==3,"wrong end of glass first"):return
		steer180(p+Vector2(0.,-.94))
		await station151(keys[4])
		await station151(keys[5])
		if not ok(Murash202.stage(g.saga,809)==4 and not g.saga.ready(),"wrong orientation rejected"):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Murash202.stage(g.saga,809)==4 and l.saga_site()==keys[4],"inverted track survives save"):return
		steer180(p+Vector2(0.,.94))
		await station151(keys[4])
		await view159("murash202-track")
	else:
		for j in 2:await station151(keys[3])
		if not ok(Murash202.stage(g.saga,809)==1 and not g.saga.ready(),"do not serve cold water"):return
		for j in 300:
			if l.sites[keys[3]].portion==2:break
			frame_inside()
		await view159("murash202-broth")
		await station151(keys[3])
		await portable67()
		if not failed.is_empty():return
		if not ok(Murash202.stage(g.saga,809)==2 and l.saga_site()==keys[5],"keep the hot broth in transit"):return
	await station151(keys[5])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(809)==[7,"inn",side],"serve broth or copy print "+str([g.page,g.notice])):return
	here=l._pos()
	await press("saga_watch" if side else "saga_care")
	if not ok(not g.saga.tracing and g.saga.decision==side and l._pos().distance_to(here)<.2,"record trace at table"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func patrol202(side:int):
	var keys:=Murash202.SITES
	if not space185(keys.slice(0,3)):return
	await station151(keys[2])
	if not ok(not g.saga.ready() and not Murash202.stage(g.saga),"no evidence before finding Murash"):return
	await station151(keys[0])
	if not ok(not g.saga.ready() and Murash202.stage(g.saga) in [1,2],"no credit just for meeting"):return
	if side:
		await station151(keys[2])
		var p:Vector2=l.sites[keys[2]].pos
		var begin:=7 if Murash202.result(g.saga,809)==1 else 6
		if not ok(Murash202.stage(g.saga)==begin,"map reveals the start"):return
		steer180(p+Murash202.TRACKS[2])
		if not ok(Murash202.stage(g.saga)==begin,"wrong track first"):return
		if begin==6:steer180(p+Murash202.TRACKS[0])
		steer180(p+Murash202.TRACKS[1])
		if not ok(Murash202.stage(g.saga)==8,"tracked as far as yoke "+str([p,l._pos()])):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Murash202.stage(g.saga)==8 and l.saga_site()==keys[2],"pick up trail after transfer"):return
		steer180(p+Murash202.TRACKS[2])
		await view159("murash202-glove")
		if not ok(Murash202.stage(g.saga)==9 and not g.saga.ready(),"reveal glove"):return
		await station151(keys[2])
	else:
		await station151(keys[1])
		if Murash202.result(g.saga,809)!=0:
			await station151(keys[1])
			if not ok(Murash202.stage(g.saga)==5 and not g.saga.ready(),"too hot to hold"):return
			await portable67()
			if not failed.is_empty():return
			if not ok(Murash202.stage(g.saga)==5 and l.saga_site()==keys[0],"restore heat level"):return
			await view159("murash202-heat")
			await station151(keys[0])
		if not ok(Murash202.stage(g.saga)==4 and not g.saga.ready(),"safe warmth"):return
		await station151(keys[0])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(808)==[7,"city",side],"scout report "+str([g.page,g.notice])):return
	if g.saga.decision<0:await press("saga_close")

func murash202(side:int):
	if not ok(l.active and l.kind=="city" and l.region==7 and Murash202.live(g.saga),"begin at the square in Frontier "+str([l.kind,g.saga.current(),g.page])):return
	for clue in [bool(side),not bool(side)]:
		if clue:await cup202(side)
		else:await patrol202(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","physical rescue decides the vow"):return
	var at:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(202)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==203 and g.town.data.silver==due and l._pos().distance_to(at)<.2,"single payment where the choice was made"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==203 and g.saga.traces.get(202)==side and g.saga.answers[202]==side and g.saga.witness.history.get(808)==[7,"city",side] and g.saga.witness.history.get(809)==[7,"inn",side],"both outcomes after transfer"):return
	if l.kind=="city":await venue("inn")
	await station151(Murash202.SITES[5])
	if not ok(g.notice==Murash202.SIGNS[side] and g.town.data.silver==due,"read scout log again "+g.notice):return
	await venue("exit")
	await station151(Murash202.SITES[2 if side else 0])
	if not ok(g.notice==Murash202.AFTER[side] and g.town.data.silver==due and l.sites[Murash202.SITES[2]].scout.visible==bool(side),"map or tracks on return "+g.notice):return
	await view159("murash202-after"+str(side))
	if not ok(l.kind=="city" and l.region==7 and g.saga.current()==203 and not g.saga.ready(),"ready for the convoy"):return
	print("MURASH202 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
