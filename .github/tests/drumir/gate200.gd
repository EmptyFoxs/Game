extends "pass199.gd"

const Gate200=preload("res://saga/gate200.gd")

func pass199(side:int):
	await super.pass199(side)
	if failed.is_empty():await gate200(side)

func list200(side:int):
	var keys:=Gate200.SITES
	var here:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l.kind=="city" and l._pos().distance_to(here)<.2 and l.saga_site()=="house","inspect list without a jump"):return
	await venue("house")
	if not ok(l.kind=="house" and not g.saga.ready() and not g.saga.trace_count,"visit alone cannot provide shelter"):return
	if not space185(keys.slice(3)):return
	await station151(keys[5])
	if not ok(not Gate200.stage(g.saga,801),"list alone cannot unlock the gate"):return
	if side:
		await station151(keys[4])
		await station151(keys[4])
		if not ok(Gate200.stage(g.saga,801)==3,"early mark refused"):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Gate200.stage(g.saga,801)==3 and l.saga_site()==keys[4],"resume at seal"):return
		for j in 240:
			if l.sites[keys[4]].lit:break
			frame_inside()
		await view159("gate200-teeth")
		await station151(keys[4])
		if not ok(Gate200.stage(g.saga,801)==4,"press all four tickets"):return
	else:
		await station151(keys[3])
		var p:Vector2=l.sites[keys[3]].pos
		steer180(p+Vector2(0.,-.55))
		steer180(p+Vector2(.9,.15))
		if not ok(not l.sites[keys[3]].lit and Gate200.stage(g.saga,801)==1,"step off the roll and try again"):return
		steer180(p+Vector2(0.,-.55))
		if not ok(l.sites[keys[3]].lit,"hold down the blanket "+str([p,l._pos()])):return
		steer180(p+Vector2(0.,1.29))
		await view159("gate200-bed")
		if not ok(Gate200.stage(g.saga,801)==2 and not g.saga.ready(),"blanket opened "+str([p,l._pos()])):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Gate200.stage(g.saga,801)==2 and l.saga_site()==keys[5],"roll stays open after transfer"):return
	await station151(keys[5])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(801)==[17,"house",side],"address list "+str([g.page,g.notice])):return
	here=l._pos()
	await press("saga_watch" if side else "saga_care")
	if not ok(not g.saga.tracing and g.saga.decision==side and l._pos().distance_to(here)<.2,"record names without moving"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func brace200(side:int):
	var keys:=Gate200.SITES
	if not space185(keys.slice(0,3)):return
	await station151(keys[2])
	if not ok(not g.saga.ready() and not Gate200.stage(g.saga),"no entry until roll call"):return
	if side:
		await station151(keys[1])
		if Gate200.result(g.saga,801)==1:
			if not ok(Gate200.stage(g.saga)==7,"stamp already gives the missing three"):return
			# The player can change the count and must repair it to open the barn.
			await station151(keys[1])
			await station151(keys[1])
		for j in 2:await station151(keys[1])
		if not ok(Gate200.stage(g.saga)==6,"two cannot account for the family"):return
		await station151(keys[2])
		if not ok(not g.saga.ready() and Gate200.stage(g.saga)==6,"wrong number does not open barn"):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Gate200.stage(g.saga)==6 and l.saga_site()==keys[1],"keep count after transfer"):return
		await station151(keys[1])
		await view159("gate200-tally")
		if not ok(Gate200.stage(g.saga)==7 and l.saga_site()==keys[2],"missing three"):return
		await station151(keys[2])
	else:
		await station151(keys[0])
		var p:Vector2=l.sites[keys[0]].pos
		steer180(p+Vector2(1.,.82))
		for j in 90:frame_inside()
		if not ok(Gate200.stage(g.saga)==1,"right brace before left cannot hold"):return
		steer180(p+Vector2(-1.,.82))
		for j in 90:frame_inside()
		if not ok(Gate200.stage(g.saga)==2,"left brace held "+str([p,l._pos()])):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Gate200.stage(g.saga)==2 and l.saga_site()==keys[0],"left brace remains on transfer"):return
		await view159("gate200-brace")
		steer180(p+Vector2(1.,.82))
		for j in 90:frame_inside()
		if not ok(Gate200.stage(g.saga)==3 and not g.saga.ready(),"child reaches gate with address "+str([p,l._pos()])):return
		await station151(keys[0])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(800)==[17,"city",side],"rescue in town "+str([g.page,g.notice])):return
	if g.saga.decision<0:await press("saga_close")

func gate200(side:int):
	if not ok(l.active and l.kind=="city" and l.region==17 and Gate200.live(g.saga),"begin at the gate in Fear Valley "+str([l.kind,g.saga.current(),g.page])):return
	for clue in [bool(side),not bool(side)]:
		if clue:await list200(side)
		else:await brace200(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","physical rescue decides the vow"):return
	var at:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(200)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==201 and g.town.data.silver==due and l._pos().distance_to(at)<.2,"single payment where the choice was made"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==201 and g.saga.traces.get(200)==side and g.saga.answers[200]==side and g.saga.witness.history.get(800)==[17,"city",side] and g.saga.witness.history.get(801)==[17,"house",side],"both outcomes after transfer"):return
	if l.kind=="city":await venue("house")
	await station151(Gate200.SITES[5])
	if not ok(g.notice==Gate200.SIGNS[side] and g.town.data.silver==due,"read family list again "+g.notice):return
	await venue("exit")
	await station151(Gate200.SITES[2 if side else 0])
	if not ok(g.notice==Gate200.AFTER[side] and g.town.data.silver==due and l.sites[Gate200.SITES[0]].people[1].visible and l.sites[Gate200.SITES[0]].people[0].visible==(side==0) and l.sites[Gate200.SITES[2]].people[2].visible==(side==1),"child or rescued family on return "+g.notice):return
	await view159("gate200-after"+str(side))
	if not ok(l.kind=="city" and l.region==17 and g.saga.current()==201 and not g.saga.ready(),"on foot to Frontier"):return
	print("GATE200 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
