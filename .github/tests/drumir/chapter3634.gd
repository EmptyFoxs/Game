extends "chapter3234.gd"
var towns:=[]
var moments36:=0
func photo32(_label:String):await process_frame
func snap36(label:String):
	await super.photo32(label+str(branch))
	moments36+=1
func scene5(n:int):
	if t.index<32:
		await super.scene5(n)
		return
	if failed:return
	for i in 2:await process_frame
	require(t.mines.close_up(t) and t.mines.room.stage==n and t.mines.present(t) and game.wild.region(game.wild.pos())==8,"forest stage "+str(n))
	for cmd in game.hud.zones:
		if not cmd.begins_with("mines34_"):continue
		var b:Rect2=game.hud.zones[cmd]
		require(b.size.y>=50. and Rect2(Vector2.ZERO,game.hud.size).encloses(b),"screen "+cmd)
		for key in game.hud.zones:
			if key!=cmd:require(not b.intersects(game.hud.zones[key]),cmd+" overlaps "+key)
func next36(i:int,mark:String):
	var silver:int=game.town.data.silver+t.silver_reward()
	await tap("mines34_finish")
	await tap("trail_claim")
	game.command("trail_claim")
	if not require(t.index==i+1 and t.mines.remember(t,i) and game.town.data.silver==silver,"single payout"):return
	await restart4()
	if not require(game.wild.objs["passage"+str(i)].mine_trace34.has_node(mark) and not t.name27.signed_name and not t.name27.heard,"trace"):return
	await tap("track16_open")
	await tap("track16_go")
	advance(1300)
func move36(r):await turn9([r.handle(),r.goal()])
func woods():
	var b:=bool(branch)
	await entrance6(32)
	if failed:return
	var r=t.mines.room
	await move36(r)
	await press5("what",r.ASK)
	await reboot()
	r=t.mines.room
	await snap36("sister")
	if b:
		await press5("pine",r.PINES)
		await press5("path0",r.PINES)
		await press5("path2",r.END)
	else:
		await press5("tar",r.BOARD)
		await move36(r)
	await next36(32,"Tracks" if b else "Skiff")
	await entrance6(33)
	if failed:return
	r=t.mines.room
	if b:
		await press5("walk",r.LANE)
		await tap("mines34_escort")
		advance(21)
		if not require(r.data.trip>0 and r.data.trip<10000,"walking"):return
		game.save_game()
		await reboot()
		r=t.mines.room
		await press5("hands",r.VOICE)
	else:
		await press5("match",r.PAIRS)
		await turn9([r.SOURCE[0],r.GOAL[2]])
		if not require(not r.data.linked,"wrong pairing"):return
		await turn9([r.SOURCE[2],r.GOAL[2]])
		await reboot()
		r=t.mines.room
		if not require(r.data.linked==4,"one pair"):return
		for i in [1,0]:await turn9([r.SOURCE[i],r.GOAL[i]])
	await press5("listen",r.VOICE)
	await snap36("adult")
	await press5("iva",r.END)
	await next36(33,"Pupil1" if b else "Tag2")
	if failed:return
	if b:
		for key in ["talents","talent_path0","talent_back"]:await tap(key)
	await entrance6(34)
	if failed:return
	r=t.mines.room
	if b:
		await press5("way4",r.SEAL)
		await reboot()
		r=t.mines.room
		await scene5(r.SEAL)
		if not require(r.data.aid==4,"specialization checkpoint"):return
		await move36(r)
	else:
		await press5("way0",r.SEAL)
		await press5("pick0",r.SEAL)
		await press5("pick2",r.ROLL)
	for i in 7:
		if b and t.name27.available(t)&(1<<i):await press5("invite",r.ROLL)
		await press5("next",r.ROLL)
	await reboot()
	r=t.mines.room
	await snap36("roll")
	await press5("assemble",r.READ)
	await press5("speak" if b else "copy",r.END)
	await next36(34,"Reader")
	await entrance6(35)
	if failed:return
	r=t.mines.room
	await press5("collector",r.WISH)
	await press5("lantern" if b else "chalk",r.GIVE)
	await move36(r)
	await scene5(r.ACT)
	if not require(not t.name27.signed_name and t.choice(35)<0 and t.name27.proof==127,"no premature signature"):return
	for i in 1200:
		if r.stage==r.END:break
		await process_frame
	if not require(t.name27.signed_name and t.choice(35)==int(b) and t.ending()<0,"Iva signed"):return
	await snap36("autograph")
	await reboot()
	await tap("mines34_finish")
	await tap("trail_claim")
	await snap36("vote")
	for i in 4:
		if not require(game.hud.zones.has("trail_verdict"+str(i))==(b or i==3),"eligible statutes"):return
	await tap("trail_verdict1" if b else "trail_verdict3")
	if not require(t.index==36 and t.name27.heard==(t.name27.available(t) if b else 0) and game.page=="trail_final","contract"):return
	towns.append(t.name27.agreement(t))
	for key in ["trail_memories","trail_epilogue","trail_return27"]:await tap(key)
	var gate:Vector2=game.wild.center(0)
	if not require(game.wild.travel_target==gate and game.wild.auto_interact=="v0_3" and game.page=="","return marker"):return
	await hike(game.wild.pos().lerp(gate,.5))
	if failed:return
	await hike(gate+Vector2(26,0))
	if failed:return
	# Follow the south avenue between the gatehouses instead of cutting across a courtyard.
	for offset in [Vector2(22,16),Vector2(0,16)]:
		await hike(gate+offset)
		if failed:return
	await hike(gate)
	if failed:return
	if not require(game.wild.focus=="v0_3","at town gate"):return
	await tap("world_use")
	if not require(game.in_city,"through main gate"):return
	await restart4()
	advance(12)
	var scene=game.watch.streets.root
	if not require(scene.has_node("NewCharter/TwinKeys" if b else "NewCharter/Shutters") and scene.has_node("CharterWitness")==b,"street props"):return
	await tap("charter34_read")
	advance(210)
	if not require(game.town.charter.shown(game) and game.xz(game.hero.position).distance_to(game.town.charter.STAND)<.48,"approach charter"):return
	await snap36("charter")
	await tap("charter34_1")
	if not require(game.town.charter.lines(game)[1]==towns.back(),"read contract"):return
	await tap("charter34_2")
	if not require(("Вдова" in game.town.charter.lines(game)[1])==b,"true roll"):return
	await snap36("signatures")
	await tap("resume")
	advance(12)
	require(game.in_city and game.page=="","street after charter")

func start():
	root.disable_3d=true
	for i in [0,3]:
		branch=i
		job=floori(branch*.5)
		mask=0 if job==0 else 3
		answer=int(branch>=2)
		profile="user://qa_chapter3634_"+str(branch)+".cfg"
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
		if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390) if branch%2 else Vector2i(1280,720)
		await boot(true)
		await prologue()
		if not failed:await outside()
		previous=walked
		if not failed:await walk2()
		if not failed:await walk3()
		if not failed:await walk4()
		if not failed:await hill()
		if not failed:await walk5()
		if not failed:await walk6()
		if not failed:await walk7()
		if not failed:await walk8()
		if not failed:await walk9()
		if not failed:await walk10()
		if not failed:await walk11()
		if not failed:await walk12()
		if not failed:await hearings()
		if not failed:await birch17()
		if not failed:await debt18()
		if not failed:await post19()
		if not failed:await orders20()
		if not failed:await ember21()
		if not failed:await candle22()
		if not failed:await turn23()
		if not failed:await house24()
		if not failed:await door25()
		if not failed:await wheels26()
		if not failed:await rest27()
		if not failed:await crypt28()
		if not failed:await form29()
		if not failed:await letter30()
		if not failed:await roster31()
		if not failed:await shield32()
		if not failed:await woods()
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		if failed:break
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("CHAPTER3634 ","FAIL" if failed else "PASS"," exports=",exports," touches=",buttons," walked=",snappedf(walked,.1)," road=",m5," arrived=",arrived," outcomes=",resolved12," records=",cases," banks=",banks," families=",families," valley=",valley," guests=",front," city=",towns," frames=",moments36)
	quit(int(failed or moments36!=14 or towns.size()!=2 or towns[0]==towns[1] or cases.size()!=2 or arrived!=2 or resolved12!=[0,2,1] or banks.size()!=8 or outcomes20!=[[1,1],[3,2],[2,1]] or families.size()!=8 or deeds!=[[2,1],[1,0],[3,1]] or valley.size()!=8 or front.size()!=8))
