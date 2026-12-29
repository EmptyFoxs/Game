extends "chapter534.gd"
var resolved6:=[]

func photo5(_label:String):
	await process_frame

func photo6(label:String):
	await super.photo5(label)

func entrance6(index:int):
	if not require(t.index==index and t.road.near() and game.page=="trail_map","at witness "+str(index)):return
	await tap("trail_begin")
	if not require(game.page=="" and t.road.agreed,"accepted "+str(index)):return
	await tap("track16_open")
	await tap("track16_go")
	advance(1300)
	if not require(t.mines.offered(t) and game.page=="trail_map","at entrance "+str(index)):return
	await process_frame
	await process_frame
	var ledge=game.wild.objs[t.road.marker()]
	if not require(ledge.title==t.road.views.LANDMARKS[index] and ledge.node.has_node("Approach34") and ledge.node.get_node("Approach34").visible,"real place at "+str(index)):return
	if not require(game.hud.zones.has("trail_begin"),"classic path stays open"):return
	await tap("trail_mines34")
	advance(1300)

func move6(side:int,pull:bool,cancel:=false):
	if failed:return
	var r=t.mines.room
	var center:Vector2=r.point(t,r.place(side))
	var dir:Vector2=r.point(t,Vector3(r.GAP,1.07,.21))-r.point(t,Vector3(0,1.07,.21))
	await hand5([center,center+dir*(1 if side==0 else -1)] if pull else [center],cancel)

func walk6():
	var side:int=t.choice(4)
	await entrance6(5)
	if failed:return
	var r=t.mines.room
	await scene5(r.JOIN)
	if failed:return
	if not require(r.data.turn==1<<side and r.data.lock==0,"inherited orientation"):return
	await move6(side,true)
	if not require(r.note!="" and r.data.lock==0,"reject unmatched fracture"):return
	if not side:await photo6("shards")
	await move6(side,false)
	require(r.data.turn==0 and r.site(t).get_node("Resonance").aligned,"resonant")
	await move6(side,true,true)
	require(r.data.lock==0,"cancelled pull")
	await move6(side,true)
	if not require(r.data.lock==1<<side and t.choice(5)<0,"seated first half"):return
	if not side:await photo6("half")
	await reboot()
	r=t.mines.room
	await scene5(r.JOIN)
	if failed:return
	if not require(r.data.lock==1<<side and r.data.turn==0,"fracture saved"):return
	var half=r.site(t).get_node("Resonance").get_child(side)
	if not require(is_zero_approx(half.position.x) and is_zero_approx(half.rotation.x),"physical alignment"):return
	await move6(1-side,true)
	await scene5(r.LISTEN)
	if failed:return
	require(r.site(t).has_node("Firefly")==bool(side),"firefly follows Mel")
	await press5("sing",r.LISTEN)
	require(t.evidence(5)==0 and not r.note.is_empty(),"wrong interpretation")
	await press5("trick" if side else "water",r.GIFT)
	require(t.evidence(5)==side+1,"sluice clue")
	await press5("memory",r.GIFT)
	require(r.data.cue==1,"Mira's song")
	if side:await photo6("memory")
	await press5("memory",r.GIFT)
	await press5("cry" if side else "song",r.END)
	if failed:return
	var sign:="Cry" if side else "Song"
	require(t.choice(5)==side and r.site(t).has_node(sign),"voice")
	await photo6(sign.to_lower())
	await collect5(5)
	if failed:return
	require(game.wild.objs["passage5"].mine_trace34.has_node(sign),"voice on return")
	resolved6.append(t.choice(5))

func start():
	root.disable_3d=true
	for i in [0,3]:
		branch=i
		job=floori(branch*.5)
		mask=0 if job==0 else 3
		answer=int(branch>=2)
		profile="user://qa_chapter634_"+str(branch)+".cfg"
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
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		if failed:break
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("CHAPTER634 ","FAIL" if failed else "PASS"," exports=",exports," touches=",buttons," walked=",snappedf(walked,.1)," road=",m5," arrived=",arrived," outcomes=",resolved6)
	quit(int(failed or arrived!=2 or resolved6!=[0,1]))
