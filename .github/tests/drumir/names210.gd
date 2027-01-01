extends "thread209.gd"

const Names210=preload("res://saga/names210.gd")

func stone210(side:int,reverse:=false):
	var keys:=Names210.SITES
	var here:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and l._pos().distance_to(here)<.2 and not g.saga.ready(),"open the stone clue in place"):return
	if l.kind=="temple":await venue("exit")
	if not ok(l.kind=="city" and l.saga_site()==keys[3],"walk out to the memorial "+l.saga_site()):return
	if not space185(keys.slice(3)):return
	await station151(keys[3])
	if not ok(not g.saga.ready() and not Names210.stage(g.saga,841),"stone alone cannot answer"):return
	if side:
		var pos:Vector2=l.sites[keys[3]].pos
		steer180(pos+Names210.SLAB)
		for j in 36:frame_inside()
		steer180(pos)
		for j in 94:frame_inside()
		if not ok(is_zero_approx(l.sites[keys[3]].age) and not g.saga.ready(),"lose sight on leaving the plate"):return
		steer180(pos+Names210.SLAB)
		for j in 104:frame_inside()
		if not ok(l.sites[keys[3]].age>=1.5 and not g.saga.ready() and l.nearest()==keys[3],"identify the silhouette by hand "+str([l._pos(),pos,l.nearest()])):return
		await view159("names210-sight")
		await press("nearby")
	else:
		var first:=1 if reverse else 2
		var last:String=keys[6-first]
		for j in 2:await station151(keys[first+3])
		await station151(keys[3])
		if not ok(Names210.stage(g.saga,841)==first and not g.saga.ready() and l.saga_site()==last,"one tag cannot serve twice"):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Names210.stage(g.saga,841)==first and l.saga_site()==last,"keep the first tag"):return
		await station151(last)
		if not ok(Names210.stage(g.saga,841)==3 and l.saga_site()==keys[3] and not g.saga.ready(),"take both tags to the stone"):return
		await view159("names210-tags")
		await station151(keys[3])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(841)==[19,"city",side],"city result "+str([g.page,g.notice])):return
	here=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and l._pos().distance_to(here)<.2,"separate help choice"):return
	if not g.saga.ready():await press("saga_close")

func roll210(side:int,reverse:=false):
	var keys:=Names210.SITES
	if not ok(l.saga_site()=="temple","go to the temple "+l.saga_site()):return
	await venue("temple")
	if not ok(l.kind=="temple" and Names210.live(g.saga) and not g.saga.ready() and not Names210.stage(g.saga),"no credit on entering the temple"):return
	if not space185(keys.slice(0,3)):return
	await station151(keys[2])
	if not ok(not Names210.stage(g.saga) and not g.saga.ready(),"silver cannot open the call"):return
	if side:
		await station151(keys[0])
		if not ok(Names210.stage(g.saga)==4,"get the blank roll"):return
		var first:=1 if reverse else 2
		var last:String=keys[3-first]
		for j in 2:await station151(keys[first])
		await station151(keys[0])
		if not ok(Names210.stage(g.saga)==4+first and not g.saga.ready(),"repeating a seal does not add a second signature"):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Names210.stage(g.saga)==4+first and l.saga_site()==last,"retain one impression only"):return
		await station151(last)
	else:
		await station151(keys[0])
		await station151(keys[0])
		if not ok(not Names210.stage(g.saga),"return the blank sheet to switch back to the call"):return
		await station151(keys[1])
		for j in 2:await station151(keys[2])
		if not ok(not Names210.stage(g.saga),"discord breaks the phrase"):return
		for j in [1,2]:await station151(keys[j])
		await portable67()
		if not failed.is_empty():return
		if not ok(Names210.stage(g.saga)==2 and l.saga_site()==keys[1],"resume on the last copper strike"):return
		await station151(keys[1])
	if not ok(Names210.stage(g.saga)==(7 if side else 3) and not g.saga.ready() and l.saga_site()==keys[0],"return to Orcus for the name"):return
	await view159("names210-temple"+str(side))
	await station151(keys[0])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(840)==[19,"temple",side],"temple result "+str([g.page,g.notice])):return

func names210(side:int):
	await pair210(side,side)

func pair210(side:int,clue:int):
	if not ok(l.active and l.kind=="city" and l.region==19 and Names210.live(g.saga),"start at the gates of the Dead Lands "+str([l.kind,l.region,g.saga.current(),g.page])):return
	var keys:=Names210.SITES
	for trace in [bool(side),not bool(side)]:
		if trace:await stone210(clue,clue!=side)
		else:await roll210(side,clue!=side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","physical work resolves the vow"):return
	var due:int=g.town.data.silver+g.saga.silver(210)
	var here:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==211 and g.town.data.silver==due and l._pos().distance_to(here)<.2,"one payment on site"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==211 and g.saga.answers[210]==side and g.saga.traces.get(210)==1-clue and Names210.result(g.saga,840)==side and Names210.result(g.saga,841)==clue,"both physical acts and separate decision survive DR34"):return
	if l.kind=="temple":await venue("exit")
	await venue("temple")
	await station151(keys[0])
	if not ok(g.notice==Names210.AFTER[side] and g.town.data.silver==due,"the book keeps its mark "+g.notice):return
	steer180(l.sites[keys[0]].pos+Vector2(.96,1.34))
	await view159("names210-return"+str(side))
	await venue("exit")
	await station151(keys[3])
	if not ok(g.notice==Names210.SIGNS[clue] and g.town.data.silver==due and g.saga.paid==211,"the memorial cannot pay twice "+g.notice):return
	steer180(l.sites[keys[3]].pos+Vector2(-.9,1.33))
	await view159("names210-stone"+str(clue))
	if not ok(l.active and l.kind=="city" and l.region==19 and g.saga.current()==211 and not g.saga.ready(),"stay in the city for the next task"):return
	print("NAMES210 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
