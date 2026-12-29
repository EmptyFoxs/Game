extends "sideways34.gd"

func side_id()->int:return 3
func venture(b:bool):
	if failed:return
	var r=t.mines.room
	await scene5(r.ASK)
	await press5("hook" if b else "smoke",r.HOOK if b else r.RESIN)
	if failed:return
	await turn9([r.handle(),r.goal()],true)
	if not require(not r.held and r.site(t).get_node("Gift").position.is_equal_approx(r.handle()),"cancel throw"):return
	await move36(r)
	await scene5(r.HAUL if b else r.BEND)
	await view34("resin")
	await reboot()
	r=t.mines.room
	if b:await move36(r)
	else:
		await press5("above",r.BEND)
		await press5("under",r.END)
	if failed:return
	await scene5(r.END)
	await view34("cord")
	await advance_story(44,int(b))
	if failed:return
	if not require(game.wild.objs.passage44.mine_trace34.has_node("WatchKnot" if b else "Plume"),"return under tracks"):return
	r=t.mines.room
	await press5("glass",r.GLASS)
	await press5("check",r.GLASS)
	await turn9([r.star(0),r.star(1),r.star(2)],true)
	if not require(r.data.notch==0 and not r.held,"cancel calibration"):return
	if b:
		await press5("back",r.ASK)
		var before:Vector2=game.wild.pos()
		await press5("follow",r.SNOWDRIFT)
		if not require(game.wild.pos().distance_to(before)>4.,"walk to print"):return
		await press5("paw3",r.SNOWDRIFT)
		await press5("paw0",r.SNOWDRIFT)
		await press5("paw1",r.SNOWDRIFT)
	else:
		await turn9([r.star(0),r.star(1),r.star(2)])
		await press5("check",r.GLASS)
	await view34("stars")
	await reboot()
	r=t.mines.room
	if not require(t.choice(45)<0 and r.data["tracks" if b else "notch"]==2,"two real marks"):return
	if b:
		await press5("paw2",r.SNOWDRIFT)
		await press5("paw3",r.END)
	else:
		await turn9([r.star(2),r.star(3)])
		await press5("check",r.END)
	if failed:return
	await view34("footsteps")
	await advance_story(45,int(b))
	if failed:return
	r=t.mines.room
	await press5("share",r.PACK)
	await press5("child",r.PACK)
	await press5("go",r.PACK)
	await press5("child",r.PACK)
	await view34("satchels")
	await press5("go",r.FIRST)
	await press5("right",r.FIRST)
	await press5("left",r.SECOND)
	await reboot()
	r=t.mines.room
	if not require(r.data.load==2 and r.stage==r.SECOND,"saved crossing"):return
	await press5("left",r.SECOND)
	await press5("right",r.CHOICE)
	await press5("call" if b else "step",r.END)
	await view34("farewell")
	await advance_story(46,int(b))
	if failed:return
	await final48(b)
func final48(b:bool):
	if failed:return
	var r=t.mines.room
	await scene5(r.VOICE)
	if failed:return
	await press5("show",r.WATCH)
	var strikes:=[]
	for j in r.data.length:
		for tick in 8:r.tick34(t,.067)
		var seen:=-1
		for k in 3:
			if r.site(t).get_node("Flare"+str(k)).visible:seen=k
		if not require(seen>=0 and r.site(t).get_node("Trail").visible,"read attack from moving blade"):return
		strikes.append(seen)
		if j==0:
			await view34("mirror")
			await press5("hold",r.WATCH)
			for tick in 44:r.tick34(t,.08)
			if not require(r.beat==0 and r.data.manual,"pause without time pressure"):return
			await press5("hold",r.WATCH)
		if j==1:
			for tick in 11:r.tick34(t,.067)
		else:await tap("mines34_next")
	await scene5(r.RECALL)
	await press5("ice"+str((strikes[0]+1)%3),r.RECALL)
	if not require(r.note!="" and r.data.count==0 and t.choice(47)<0,"mistake blocks pact"):return
	await press5("ice"+str(strikes[0]),r.RECALL)
	await reboot()
	r=t.mines.room
	await scene5(r.RECALL)
	if not require(r.data.count==1 and not t.frost32.pending,"first remembered"):return
	for i in range(1,strikes.size()):
		await press5("ice"+str(strikes[i]),r.PACT if i==strikes.size()-1 else r.RECALL)
	if failed:return
	await press5("duel" if b else "hand",r.DUEL if b else r.PAIR)
	await press5("back",r.PACT)
	if b:
		await press5("hand",r.PAIR)
		await turn9([r.TRACK[0],r.palm()],true)
		if not require(not r.data.hand,"hand can be withdrawn"):return
		await turn9([r.TRACK[0],r.palm()])
	else:
		await press5("duel",r.DUEL)
		await turn9([r.clasp(),r.pull()],true)
		if not require(not r.data.strikes,"withdrawn blade"):return
		await turn9([r.clasp(),r.pull()])
	await reboot()
	r=t.mines.room
	if not require(t.choice(47)<0 and not t.frost32.pending and r.data.strikes==int(not b) and r.data.hand==int(b),"saved crossing"):return
	if b:
		await turn9([r.TRACK[0],r.TRACK[-1]])
		if not require(t.choice(47)<0 and r.note!="","cannot leave shadow behind"):return
		await turn9(r.TRACK)
	else:await turn9([r.clasp(),r.pull()])
	await scene5(r.END)
	if not require(t.frost32.pending and t.frost32.outcome==-1,"consequence not yet claimed"):return
	await view34("crossing")
	await advance_story(47,int(b))
	if failed:return
	var trace=game.wild.objs["passage47"].mine_trace34
	require(trace.has_node("Wolf" if b else "Traveller") and trace.has_node("TwoTracks" if b else "BrokenChain") and not t.frost32.pending,"two banks after reload")
