extends "vow228.gd"

const Power229=preload("res://saga/power229.gd")

func coin229(clue:int):
	var k:String=Power229.SITES[2]
	var feet:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and not g.saga.ready() and feet.distance_to(l._pos())<.2,"choose the token without moving"):return
	if l.kind=="dungeon":
		fight_inside()
		await venue("exit")
	if not ok(l.kind=="city" and l.saga_site()=="forge","the token is at the forge"):return
	await venue("forge")
	if not space185([k]):return
	if not ok(l.saga_site()==k and not Power229.stage(g.saga,917),"entering the forge cannot consume the coin"):return
	await station151(k)
	if not ok(Power229.stage(g.saga,917)==1,"examine the copper"):return
	var p:Vector2=l.sites[k].pos
	steer180(p+Vector2.RIGHT*(.62 if clue else -.62))
	await press("nearby")
	if not ok(Power229.stage(g.saga,917)==2+2*clue,"choose between scrap wire and the press"):return
	if not clue:
		steer180(p+Vector2.RIGHT*.62)
		await press("nearby")
		if not ok(Power229.stage(g.saga,917)==2,"no wire without the first post"):return
		steer180(p+Vector2.LEFT*.62)
		await press("nearby")
	await portable67()
	if not failed.is_empty():return
	var item:Dictionary=l.sites[k]
	if not ok(Power229.stage(g.saga,917)==3+clue and not g.saga.ready() and l.saga_site()==k,"return to press or loose end"):return
	if clue:
		for j in 220:
			if item.tool.position.y>.53:break
			frame_inside()
		await press("nearby")
		if not ok(not item.ready and Power229.stage(g.saga,917)==4,"raised punch cannot cut the rim"):return
		for j in 220:
			if item.ready:break
			frame_inside()
		if not ok(item.ready and item.tool.position.y<.091,"punch touches the coin"):return
	else:
		steer180(p+Vector2.RIGHT*.62)
		if not ok(item.ready and item.tool.position.x>.39,"stretch the wire to the second post"):return
	await view159("power229-token"+str(clue))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(917)==[12,"forge",clue],"the copper is fitted "+str([g.page,l.nearest(),g.notice])):return
	feet=l._pos()
	await press("saga_care" if clue else "saga_watch")
	if not ok(g.saga.decision==1-clue and not g.saga.tracing and feet.distance_to(l._pos())<.2,"independent support stays in forge"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func rotor229(side:int):
	var keys:=Power229.SITES
	if not ok(l.kind=="city" and l.saga_site()=="dungeon","walk to the shaft"):return
	await venue("dungeon")
	if not failed.is_empty():return
	if not ok(Power229.room(l) and l.sites.has_all(keys.slice(0,2)) and not l.sites.has("fit34_work"),"distributor and race above the lower floor"):return
	if not space185(keys.slice(0,2)):return
	if not l.done("secret"):
		if not ok(l.saga_site()=="secret","reach the actual grille"):return
		await use130(keys[0])
		if not ok(not Power229.stage(g.saga),"closed grille blocks the distributor"):return
		await use130("secret")
	if not ok(l.done("secret") and not g.saga.ready() and l.saga_site()==keys[0],"open grille without credit"):return
	await use130(keys[0])
	if not ok(Power229.stage(g.saga)==1,"inspect the drive"):return
	await use130(keys[side])
	if not ok(Power229.stage(g.saga)==2+2*side,"choose a source of power"):return
	await portable67()
	if not failed.is_empty():return
	var k:String=keys[side]
	if not ok(l.done("secret") and Power229.stage(g.saga)==2+2*side and l.saga_site()==k,"remember wheel or channel"):return
	var item:Dictionary=l.sites[k]
	var p:Vector2=item.pos
	if side:
		steer180(p+Power229.PLATE)
		for j in 125:frame_inside()
		await press("nearby")
		if not ok(not item.ready and item.level>.87 and Power229.stage(g.saga)==4,"overflow is no charge"):return
		steer180(p+Vector2.UP*.48)
		for j in 90:
			if item.ready:break
			frame_inside()
		if not ok(item.ready and l.nearest()==k,"water at the brass band"):return
	else:
		for j in 8:steer180(p+Vector2.RIGHT.rotated(TAU*j/24.)*.64)
		steer180(p)
		await press("nearby")
		if not ok(not item.ready and item.turn==0. and Power229.stage(g.saga)==2,"a shortcut across the axis loses momentum"):return
		for j in 27:steer180(p+Vector2.RIGHT.rotated(TAU*j/24.)*.64)
		if not ok(item.ready and l.nearest()==k,"continuous orbit "+str([item.turn,l._pos(),p,l.nearest()])):return
	await view159("power229-drive"+str(side))
	await press("nearby")
	if not ok(Power229.stage(g.saga)==3+2*side and l.saga_site()==keys[0] and not g.saga.ready(),"ready for coupling"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Power229.stage(g.saga)==3+2*side and not g.saga.ready(),"retain the stored energy"):return
	await use130(keys[0])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(916)==[12,"dungeon",side],"shaft powers the slab "+str([g.page,g.notice,l.nearest()])):return

func power229(side:int):
	await pair229(side,side)

func pair229(side:int,clue:int):
	if not ok(l.active and l.kind=="city" and l.region==12 and Power229.live(g.saga),"begin above the mine "+str([l.kind,l.region,g.saga.current(),g.page])):return
	for trace in [bool(side),not bool(side)]:
		if trace:await coin229(clue)
		else:await rotor229(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","power replaces lamps and mirrors"):return
	var due:int=g.town.data.silver+g.saga.silver(229)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==230 and g.town.data.silver==due and feet.distance_to(l._pos())<.2,"pay once without moving"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==230 and s.answers[229]==-1 and s.traces.get(229)==1-clue and Power229.result(s,916)==side and Power229.result(s,917)==clue,"both records restored"):return
	if not ok(s.echo(230).contains(Power229.AFTER[side]) and s.echo(230).contains(Power229.SIGNS[clue]),"journal keeps outcomes "+s.echo(230)):return
	await venue("exit")
	await venue("dungeon")
	if not ok(l.done("secret") and Power229.room(l) and not l.sites.has(Power229.SITES[1]),"no second drive"):return
	var k:String=Power229.SITES[0]
	await use130(k)
	var silver:int=g.town.data.silver
	await use130(k)
	if not ok(g.notice==Power229.AFTER[side] and g.town.data.silver==silver and s.paid==230,"drive stays powered "+g.notice):return
	await view159("power229-shaft"+str(side))
	await venue("exit")
	await venue("forge")
	await station151(Power229.SITES[2])
	if not ok(g.notice==Power229.SIGNS[clue] and s.paid==230 and g.town.data.silver==silver,"coin or rim remains at forge "+g.notice):return
	await view159("power229-forge"+str(clue))
	await venue("exit")
	if not ok(l.kind=="city" and l.region==12 and not s.ready() and s.current()==230,"reach Che without teleport"):return
	print("POWER229 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
