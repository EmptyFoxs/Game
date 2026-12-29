extends "sideways34.gd"

func side_id()->int:return 1

func sailed():
	var sites:Dictionary=game.wild.objs
	var roof=sites["passage36"].mine_trace34
	var bell=sites["passage38"].mine_trace34
	require(not roof.has_node("RoofBoat") and not roof.has_node("Boatman") and not bell.has_node("Ringer"),"crew left old sites")

func venture(b:bool):
	var r=t.mines.room
	if not require(r!=null and t.index==36,"from the fourth chapter"):return
	await scene5(r.SALT)
	await turn9(r.SEAM,true)
	if not require(t.marsh32.clues==0 and r.data.line==0,"cancelled tracing"):return
	await turn9([r.SEAM[0],r.SEAM[1]])
	await reboot()
	r=t.mines.room
	if not require(r!=null and r.data.line==1 and t.marsh32.clues==1,"roof checkpoint"):return
	await scene5(r.SALT)
	await view34("salt-tiles")
	await turn9([r.SEAM[1],r.SEAM[2],r.SEAM[3]])
	await scene5(r.WORD)
	if not require(t.marsh32.clues==7 and t.marsh32.witness(game.locals.marks)!="","three clues"):return
	await press5("climb" if b else "lift",r.CLIMB if b else r.LIFT)
	await turn9([r.handle(),r.goal()])
	await scene5(r.END)
	if not require(r.site(t).has_node("Ladder" if b else "Brine"),"different rescue"):return
	await view34("salt-boat")
	await advance_story(36,int(b))
	if failed:return
	r=t.mines.room
	await scene5(r.LEFT)
	await turn9([r.handle(),r.notch(1)])
	if not require(r.stage==r.LEFT and r.note!="","underweight"):return
	await turn9([r.handle(),r.notch(3)])
	await scene5(r.RIGHT)
	await view34("salt-scale")
	await turn9([r.handle(),r.notch(3)])
	if not require(r.stage==r.RIGHT and r.note!="","the patch shifts zero"):return
	await turn9([r.handle(),r.notch(4)])
	await scene5(r.ASK)
	if not require(t.marsh32.pond and r.data.sign==r.data.tare,"equal weight, clerk's name"):return
	await press5("copy" if b else "seam",r.SWAP if b else r.CRACK)
	var mill:Vector2=game.wild.pos()
	await turn9([r.handle(),r.goal()])
	if b:
		await scene5(r.WALK)
		if not require(game.wild.pos().distance_to(mill)<.1,"no automatic departure"):return
		await press5("follow",r.TRACE)
		if not require(game.wild.pos().distance_to(mill)>2. and t.choice(37)<0,"walk to the drowned tower"):return
		await press5("sole1",r.TRACE)
		if not require(r.data.soles==0,"wrong heel"):return
		await press5("sole0",r.TRACE)
		var tower:Vector2=game.wild.pos()
		await tap("trail_routes")
		if not require(t.route==0 and t.index==4 and t.mines.chapter<0 and t.choice(37)<0,"park a lead"):return
		await restart4()
		if not require(t.route==0 and t.index==4 and t.progress(1)==1,"other road after reload"):return
		await tap("track16_open")
		await tap("track16_read")
		await tap("trail_routes")
		advance(10)
		if not require(t.route==1 and t.index==37 and game.wild.pos().distance_to(tower)<.2,"resume here"):return
		r=t.mines.room
		if not require(r!=null and r.data.soles==1 and r.marker()=="witness38","saved trail"):return
		await press5("sole1",r.TRACE)
		await view34("salt-footprints")
		await press5("sole2",r.TRACE)
		if not require(game.wild.pos().distance_to(tower)<.2,"wait for return order"):return
		await press5("return",r.RETURN)
		await press5("compare",r.END)
	else:
		await scene5(r.END)
		await view34("salt-spring")
	if not require(r.site(t).has_node("Tower" if b else "Spring"),"trace or fountain"):return
	await advance_story(37,int(b))
	if failed:return
	r=t.mines.room
	await scene5(r.RIPPLE)
	if not require(t.marsh32.pond and t.marsh32.testimony(t,game.locals.marks)!="","ringer remembers"):return
	var before:int=r.data.pulse
	for frame in 72:game._process(1./60.)
	if not require(r.data.pulse!=before,"moving water"):return
	await press5("time",r.RIPPLE)
	if r.data.pulse==2:await press5("pulse",r.RIPPLE)
	await turn9([r.handle(),r.goal()])
	if not require(r.stage==r.RIPPLE and r.note!="" and r.data.manual==1,"mistimed"):return
	for i in 4:
		if r.data.pulse==2:break
		await press5("pulse",r.RIPPLE)
	await view34("salt-ripple")
	await turn9([r.handle(),r.goal()])
	await scene5(r.SISTER)
	await press5("small" if b else "pull",r.STRIKE if b else r.PULL)
	if b:await press5("strike",r.END)
	else:await turn9([r.handle(),r.goal()])
	await scene5(r.END)
	if failed:return
	var start_y:float=r.site(t).get_node("Mirror").position.y
	for frame in 155:game._process(1./60.)
	if not require(absf(r.site(t).get_node("Mirror").position.y-start_y)>.5 and r.site(t).get_node("Mirror").visible!=b,"sister's reflection"):return
	await view34("salt-bell")
	await advance_story(38,int(b))
	if failed:return
	r=t.mines.room
	await scene5(r.CLAW)
	await press5("hit0",r.CLAW)
	await press5("hit1",r.PLAN)
	var arc:=[r.handle()]
	for i in range(1,9):arc.append(r.pivot(lerpf(-PI*.5,r.target(t)-(TAU if b else 0.),i/8.)))
	await turn9(arc,true)
	if not require(r.stage==r.PLAN and is_equal_approx(r.angle,-PI*.5),"chart cancel"):return
	await view34("salt-sluice")
	await turn9(arc)
	await scene5(r.ASK)
	if failed:return
	if b:
		await press5("canal",r.CANAL)
		await turn9([r.handle(),r.goal()])
	else:
		await press5("chains",r.CHAINS)
		await press5("chain1",r.CHAINS)
		await reboot()
		r=t.mines.room
		if not require(r!=null and r.data.chain==2 and not r.site(t).get_node("Link1").visible,"broken link retained"):return
		await press5("chain0",r.END)
	await scene5(r.END)
	if failed:return
	if not require(r.site(t).has_node("Supplies" if b else "Gap") and t.marsh32.outcome<0,"before payout"):return
	sailed()
	await view34("salt-home")
	await advance_story(39,int(b))
	if failed:return
	if not require(visits34==(16 if b else 8) and t.marsh32.outcome==int(b) and t.marsh32.afterward()!="","salt run"):return
	sailed()
	for i in 4:
		var mark:String=(["Ladder","Tower","Small","Supplies"] if b else ["Brine","Spring","Mirror","Gap"])[i]
		require(game.wild.objs["passage"+str(36+i)].mine_trace34.has_node(mark),"lasting trace "+mark)
