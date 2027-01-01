extends "door222.gd"

const Lana223=preload("res://saga/lana223.gd")

func breath223(clue:int):
	var keys:=Lana223.SITES
	var here:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(here)<.2 and l.saga_site()=="temple","choose the temple in place "+l.saga_site()):return
	await venue("temple")
	if not space185(keys.slice(3)):return
	await station151(keys[4])
	if not ok(not Lana223.stage(g.saga,893) and not g.saga.ready(),"no echo from merely entering"):return
	await station151(keys[3])
	if not ok(Lana223.stage(g.saga,893)==1 and not g.saga.ready(),"hear the breath, decide what to do"):return
	await station151(keys[4+clue])
	await portable67()
	if not failed.is_empty():return
	if not ok(Lana223.stage(g.saga,893)==2+clue and not g.saga.ready() and l.saga_site()==keys[4+clue],"continue by the same instrument"):return
	var item:Dictionary=l.sites[keys[4+clue]]
	var p:Vector2=item.pos
	if clue:
		steer180(p+Vector2(.73,.61))
		await press("nearby")
		if not ok(not item.ready and Lana223.stage(g.saga,893)==3 and not g.saga.ready(),"wrong crack by the pew"):return
		var low:float=item.part.position.y
		steer180(p+Vector2(-.69,.61))
		if not ok(item.ready and item.part.position.y>low+.33,"feather follows an updraft "+str([p,l._pos(),low,item.part.position])):return
		await view159("lana223-feather")
		await press("nearby")
		if not ok(Lana223.stage(g.saga,893)==4 and not g.saga.ready() and l.saga_site()==keys[3],"return the feather by hand"):return
		await station151(keys[3])
	else:
		steer180(p+Vector2(-.55,.74))
		for i in 380:
			if item.age>.61 and item.age<1.28:break
			frame_inside()
		await press("nearby")
		if not ok(Lana223.stage(g.saga,893)==2 and not g.saga.ready() and not item.ready,"a short breath cannot finish the song"):return
		for i in 380:
			if item.ready:break
			frame_inside()
		if not ok(item.ready and item.part.scale.y>1.45,"long exhalation must be legible"):return
		await view159("lana223-bellows")
		await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(893)==[34,"temple",clue],"sing or find the familiar "+str([g.page,g.notice,l.nearest()])):return
	here=l._pos()
	await press("saga_care" if clue else "saga_watch")
	if not ok(g.saga.decision==1-clue and not g.saga.tracing and l._pos().distance_to(here)<.2,"independent testimony at the temple"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func flute223(side:int):
	var keys:=Lana223.SITES
	if not ok(l.saga_site()=="inn","inn on foot"):return
	await venue("inn")
	if not space185(keys.slice(0,3)):return
	if not ok(l.sites[keys[0]].person.who=="Лана" and l.sites[keys[2]].person.who=="Посыльный Джу" and l.saga_site()==keys[0],"a singer and a courier"):return
	await station151(keys[2])
	if not ok(not Lana223.stage(g.saga) and not g.saga.ready(),"no letter before speaking to Lana"):return
	await station151(keys[0])
	if not ok(Lana223.stage(g.saga)==1 and not g.saga.ready(),"Lana leaves it up to the player"):return
	await station151(keys[1+side])
	if not failed.is_empty():return
	var p:Vector2=l.sites[keys[1+side]].pos
	var seam:=Lana223.SEAM
	if side:
		var screen:Dictionary=l.sites[keys[2]]
		steer180(p+Vector2.RIGHT*.79)
		await press("nearby")
		if not ok(Lana223.stage(g.saga)==4 and not screen.ready,"the back of the letter tells half the story"):return
		steer180(p+Vector2.LEFT*.79)
		for j in 375:
			if screen.ready:break
			frame_inside()
		if not ok(screen.ready and screen.person.position.x<-.55,"the left end of the screen "+str([p,l._pos()])):return
		await press("nearby")
	else:
		var it:Dictionary=l.sites[keys[1]]
		steer180(p+seam[0])
		steer180(p+Vector2(0.,-.38))
		steer180(p+seam[1])
		await press("nearby")
		if not ok(it.drawn<0. and Lana223.stage(g.saga)==2,"cutting across the coat loses the thread"):return
		steer180(p+seam[0])
		steer180(p+seam[1])
		if not ok(it.ready,"pull from the blue loop to the corner "+str([p,l._pos(),it.drawn])):return
		await press("nearby")
	if not ok(Lana223.stage(g.saga)==3+2*side and not g.saga.ready(),"half a seam or a snatch of speech "+g.notice):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Lana223.stage(g.saga)==3+2*side and l.saga_site()==keys[1+side],"restore the chosen action"):return
	p=l.sites[keys[1+side]].pos
	if side:
		steer180(p+Vector2.RIGHT*.79)
		var screen:Dictionary=l.sites[keys[2]]
		for j in 375:
			if screen.ready:break
			frame_inside()
		if not ok(screen.ready and screen.person.position.x>.55,"read the new contract from the right"):return
		await view159("lana223-screen")
		await press("nearby")
	else:
		steer180(p+seam[1])
		steer180(p+seam[2])
		if not ok(l.sites[keys[1]].ready,"draw the second half of the seam"):return
		await view159("lana223-seam")
		await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(892)==[34,"inn",side],"take the flute or spy on the courier "+str([g.page,g.notice,l.nearest()])):return
	if g.saga.decision<0:
		await press("saga_close")
		await venue("exit")

func lana223(side:int):
	await pair223(side,side)

func pair223(side:int,clue:int):
	if not ok(l.active and l.kind=="city" and l.region==34 and Lana223.live(g.saga),"begin at the small door "+str([l.kind,l.region,g.saga.current(),g.page])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await breath223(clue)
		else:await flute223(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","the action at the inn decides the answer"):return
	var due:int=g.town.data.silver+g.saga.silver(223)
	var here:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==224 and g.town.data.silver==due and l._pos().distance_to(here)<.2,"manual payment at the last stop"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==224 and s.answers[223]==side and s.traces.get(223)==1-clue and Lana223.result(s,892)==side and Lana223.result(s,893)==clue,"keep Lana's choice, clue and help"):return
	if not ok(s.echo(224).begins_with(Lana223.AFTER[side]) and s.echo(224).ends_with(Lana223.SIGNS[clue]),"separate effects in journal"):return
	var keys:=Lana223.SITES
	await venue("exit")
	for room in ["temple","inn"]:
		var i:=3 if room=="temple" else 0
		await venue(room)
		await station151(keys[i])
		var line:String=Lana223.SIGNS[clue] if i else Lana223.AFTER[side]
		if not ok(g.notice==line and not l.sites.has(keys[i+1]) and not l.sites.has(keys[i+2]) and g.town.data.silver==due and g.saga.paid==224,"one result on return "+g.notice):return
		steer180(l.sites[keys[i]].pos+Vector2(-.82,1.23))
		await view159("lana223-"+room+str(side))
		await venue("exit")
	if not ok(l.active and l.kind=="city" and l.region==34 and g.saga.current()==224 and not g.saga.ready() and w.travel_target==null,"back at the notice board on foot"):return
	print("LANA223 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
