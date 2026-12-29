extends "chapter234.gd"

# Each of the six opening conditions is earned by playing from the gate.
# No direct position changes or scripted grants, even on the return visit.
var finishes:=[]
var meters:=0.
var reloads:=0

func capture2(_label:String):
	await process_frame

func grab3(label:String):
	await super.capture2(label)

func take(key:String,n:int):
	if failed:return
	var id:int=game.hero.get_instance_id()
	await tap("copper34_"+key)
	advance(1050)
	await process_frame
	await process_frame
	if not require(game.page=="trail_map" and game.wild.active and t.road.near() and t.copper.stage==n and not t.active,"at "+key+" expected "+str(n)):return
	require(game.hero.get_instance_id()==id,"world continuity")
	var target=game.wild.objs[t.road.marker()]
	require(target.node.is_visible_in_tree() and target.has("prop34"),"world prop")
	for cmd in game.hud.zones:
		if not cmd.begins_with("copper34_"):continue
		var box:Rect2=game.hud.zones[cmd]
		require(box.size.y>=50. and Rect2(Vector2.ZERO,game.hud.size).encloses(box),"touchable "+cmd)
		for other in game.hud.zones:
			if cmd!=other:require(not box.intersects(game.hud.zones[other]),cmd+" overlaps "+other)

func square(expected:int):
	var w=game.wild
	var gate=w.objs["passage2"]
	if not require(gate.has("square34") and gate.square34.is_visible_in_tree(),"square"):return
	var at:Vector2=gate.pos
	require(gate.square34.has_node("Locked" if expected==0 else "Key"),"gate appearance")
	require(gate.square34.has_node("Family0")==(expected==0),"family appearance")
	require(w.clear(at-Vector2(0,1.3),at+Vector2(0,1.8),.36)==(expected==1),"gate really changes passage")
	require(w.valid(at+Vector2(2.4,0),.36),"side route")
	require(t.choice(2)==expected and t.index==3 and t.copper.after,"chapter 4 remembers")

func walk3():
	var c=t.copper
	var result:=branch%2
	var begin:float=walked
	await tap("trail_begin")
	if not require(t.road.agreed and game.page=="","accepted copper"):return
	await tap("track16_open")
	await tap("track16_go")
	advance(1100)
	await process_frame
	await process_frame
	if not require(c.offered(t) and game.hud.zones.has("trail_begin"),"both routes offered"):return
	if branch==1:
		# Start the indoor alternative from a real saved approach, then
		# return to the same unmodified profile for the outdoor playthrough.
		var bytes:=FileAccess.get_file_as_bytes(profile)
		await tap("trail_begin")
		if not require(t.active and t.kind=="rescue" and not c.active(t),"old rescue entry"):return
		game.queue_free()
		await process_frame
		await process_frame
		var file:=FileAccess.open(profile,FileAccess.WRITE)
		file.store_buffer(bytes)
		file.close()
		await boot(false)
		await tap("track16_open")
		await tap("track16_read" if t.road.near() else "track16_go")
		advance(1200)
		c=t.copper
		if not require(c.offered(t),"outdoor entrance remains"):return
	await tap("trail_copper34")
	if not require(c.stage==c.CALL and t.road.near(),"outdoor chapter 3"):return
	await take("seek",c.RESCUE)
	if failed:return
	require(game.wild.objs[t.road.marker()].prop34.has_node("Lead"+str(branch)),"branch in world")
	await take("a" if result else "b",c.RESCUE)
	require(not c.notice.is_empty() and not t.evidence(2),"failed rescue is reversible")
	await take("b" if result else "a",c.PRINT)
	if failed:return
	var at:Vector2=game.wild.pos()
	var model=game.wild.objs[t.road.marker()].prop34.get_node("CopperPlate")
	var old:Transform3D=model.transform
	await take("press",c.PRINT)
	require(not c.notice.is_empty() and t.evidence(2)==0,"cannot force imprint")
	await take("row0",c.PRINT)
	await take("turn",c.PRINT)
	require(old.basis!=model.transform.basis and old.origin.z!=model.position.z,"physical turn and row movement")
	if branch==0:
		await grab3("copper")
		await reboot()
		c=t.copper
		require(c.row==0 and c.turn==1 and c.side==-1 and t.evidence(2)==0,"plate saved")
		await tap("trail_back")
		game.command("copper34_right")
		require(c.side==-1 and game.page=="","no remote input")
		await tap("world_use")
	await take("left" if result else "right",c.PRINT)
	if failed:return
	require(c.fits() and game.wild.pos().distance_to(at)<.1,"aligned without moving hero")
	var bench=game.wild.objs[t.road.marker()].prop34
	var plate=bench.get_node("CopperPlate")
	for pin in [0,2,3]:
		var contact:Vector3=plate.transform*Vector3((pin-1.5)*.214,-.047,0)
		require(contact.distance_to(Vector3(.16+(pin-1.5)*.214,1.061,-.332))<.001,"contact over socket")
	if branch==2:
		await take("row1",c.PRINT)
		await take("press",c.PRINT)
		require(t.evidence(2)==0,"wrong strip, no evidence")
		await take("row0",c.PRINT)
	if branch==1:await grab3("registered")
	await take("press",c.CHOICE)
	if not require(t.evidence(2)==1 and t.choice(2)<0,"one wax copy"):return
	if result:
		await take("copy",c.CHOICE)
		game.command("copper34_copy")
		require(t.evidence(2)==2,"second list")
	if branch==2:await grab3("engraver")
	await take("key" if result else "kin",c.END)
	if failed:return
	require(t.choice(2)==result and t.living.count_clues(3)==3,"saved choice")
	if branch==0:await grab3("families")
	if branch==1:await grab3("arsenal")
	var pos:Vector2=game.wild.pos()
	var silver:int=game.town.data.silver
	var payment:int=t.silver_reward()
	await tap("copper34_finish")
	if not require(game.page=="trail_reward" and t.reward,"chapter 3 payment pending"):return
	if branch==1:
		await reboot()
		if game.page=="trail_map":await tap("copper34_finish")
		if not require(game.page=="trail_reward","reward restored"):return
	await tap("trail_claim")
	game.command("trail_claim")
	require(game.wild.pos().distance_to(pos)<.15 and game.town.data.silver==silver+payment,"one payment")
	square(result)
	if failed:return
	await tap("track16_open")
	await tap("track16_go")
	advance(1200)
	if not require(t.road.near() and t.road.marker()=="witness3" and game.page=="trail_map","next guard reachable"):return
	require(t.journal.introduction(t)[0]==t.Story.JOURNEYS[2].answers[result][2],"journal")
	if branch in [0,1]:
		await tap("trail_back")
		await tap("pause")
		await reboot()
		square(result)
		reloads+=1
		require(t.road.near() and t.choice(1)==result,"return to guard after restart")
	meters+=walked-begin
	finishes.append(result)
	print("CHAPTER334 lead=",branch," decision=",result," clue=",t.evidence(2)," distance=",walked-begin)

func start():
	root.disable_3d=true
	for i in 6:
		branch=i
		job=floori(branch*.5)
		mask=0 if job==0 else 3
		answer=int(branch>=2)
		profile="user://qa_chapter334_"+str(branch)+".cfg"
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
		if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390) if branch%2 else Vector2i(1280,720)
		await boot(true)
		await prologue()
		if not failed:await outside()
		previous=walked
		if not failed:await walk2()
		if not failed:await walk3()
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		if failed:break
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("CHAPTER334 ","FAIL" if failed else "PASS"," leads=",covered," outcomes=",finishes," exports=",exports," touches=",buttons," walked=",snappedf(walked,.1)," copper=",meters," returns=",reloads)
	quit(int(failed or finishes!=[0,1,0,1,0,1] or reloads!=2))
