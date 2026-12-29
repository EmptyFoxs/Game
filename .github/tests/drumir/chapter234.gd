extends "rescue34.gd"

# Reuse the first chapter's real touchscreen route. One class per pair
# of endings. No jump, decision, material or clue is injected.
var branch:=0
const Portable=preload("res://profiles/transfer.gd")
var exports:=0
var covered:=[]
var previous:=0.

func reboot():
	if t.index>=1:
		var cfg:=ConfigFile.new()
		if not require(cfg.load(profile)==OK,"save loaded"):return
		var codec:=Portable.new()
		var fresh=codec.decode(codec.encode(cfg))
		if not require(fresh!=null and fresh.save(profile)==OK,"portable profile"):return
		exports+=1
	await super.reboot()

# The shared prologue already has its own capture route. Only export
# this chapter's six unique shots, even when a branch uses the same class.
func sample(_label:String):
	await process_frame

func capture2(label:String):
	var folder:=OS.get_environment("TALES34_SHOTS")
	if failed or folder.is_empty() or DisplayServer.get_name()=="headless":return
	root.disable_3d=false
	game.update_camera(1.)
	game.hud.queue_redraw()
	for i in 2:
		await process_frame
		await RenderingServer.frame_post_draw
	var file:=folder.path_join(label+".webp")
	require(root.get_texture().get_image().save_webp(file,false,.92)==OK,"save "+label)
	root.disable_3d=true

func verify_scene(n:int):
	if failed:return
	if not require(game.wild.active and not t.active and not t.resume_trail and t.weigh.stage==n and t.road.near() and game.page=="trail_map","on site "+str(n)):return
	var item=game.wild.objs[t.road.marker()]
	require(item.node.is_visible_in_tree() and item.has("prop34"),"marker visible")
	for node in [game.hero,item.node]:
		var pt:Vector2=game.camera.unproject_position(node.position+Vector3.UP*.93)
		var size:Vector2=game.hud.size
		require(pt.x>26 and pt.x<size.x-t.rescue.width34(size)-24. and pt.y>34. and pt.y<size.y-62.,"frame "+str(pt))
	for id in game.hud.zones:
		if not id.begins_with("weigh34_"):continue
		var rect:Rect2=game.hud.zones[id]
		require(Rect2(Vector2.ZERO,game.hud.size).encloses(rect),"button inside screen "+id)
		for other in game.hud.zones:
			if id!=other and other.begins_with("weigh34_"):require(not rect.intersects(game.hud.zones[other]),"buttons overlap")

func press34(id:String,n:int):
	if failed:return
	var old:int=game.hero.get_instance_id()
	await tap("weigh34_"+id)
	advance(1250)
	if failed:return
	await process_frame
	await process_frame
	verify_scene(n)
	require(old==game.hero.get_instance_id(),"no scene replacement")

func walk2():
	await tap("trail_begin")
	if not require(t.road.agreed and not t.active and game.page=="","accepted chapter 2"):return
	await tap("track16_open")
	await tap("track16_go")
	advance(1300)
	if not require(t.road.near() and game.page=="trail_map" and t.weigh.offered(t),"at the scales"):return
	await process_frame
	await process_frame
	require(game.hud.zones.has("trail_begin"),"indoor route remains")
	if branch==1:
		# The optional old entrance is tested with the real save. Leave
		# this uninterrupted route intact by reloading the unchanged slot.
		var file:=FileAccess.get_file_as_bytes(profile)
		await tap("trail_begin")
		require(t.active and t.kind=="weigh","classic entry")
		game.queue_free()
		await process_frame
		await process_frame
		var restored:=FileAccess.open(profile,FileAccess.WRITE)
		restored.store_buffer(file)
		restored.close()
		await boot(false)
		await tap("track16_open")
		await tap("track16_read" if t.road.near() else "track16_go")
		advance(1250)
		if not require(t.weigh.offered(t),"outdoor option on original slot"):return
	await tap("trail_weigh34")
	await process_frame
	verify_scene(t.weigh.AXLE)
	if failed:return
	if branch==0:await capture2("balance")
	await press34("compare",t.weigh.AXLE)
	require(not t.weigh.notice.is_empty() and t.lead23==0,"mistake recoverable")
	await press34("more",t.weigh.AXLE)
	if branch==0:
		await reboot()
		verify_scene(t.weigh.AXLE)
		require(t.weigh.weight==1,"weight survives restart")
		await tap("trail_back")
		game.command("weigh34_more")
		require(t.weigh.weight==1,"closed journal")
		await tap("world_use")
	await press34("more",t.weigh.AXLE)
	await press34("more",t.weigh.AXLE)
	if failed:return
	var scales=game.wild.objs[t.road.marker()].prop34
	require(is_equal_approx(scales.get_node("weights").position.y,scales.get_node("goods").position.y),"physical balance")
	if answer:
		await press34("compare",t.weigh.PIPE)
		await press34("release",t.weigh.PIPE)
		require(t.lead23==0,"dry pipe")
		await press34("low" if branch<4 else "high",t.weigh.PIPE)
		if branch==4:
			await capture2("valves")
			await reboot()
			require(t.weigh.valves==2,"tap saved")
		await press34("release",t.weigh.TALK)
	else:
		await press34("compare",t.weigh.TALK)
	require(t.lead23==1+floori(branch*.5),"right lead "+str(branch))
	if branch%2:
		await press34("trick",t.weigh.TALK)
	else:
		await press34("aside",t.weigh.TALK)
		await press34("ask",t.weigh.TALK)
		if branch==2:await capture2("merchant")
		require(t.weigh._line(t)==t.weigh.MERCHANT.tell,"witness actually answers")
		await press34("rim",t.weigh.TALK)
		require(t.weigh.phase=="no" and t.evidence(1)==0,"wrong answer without clue")
		await press34("wax",t.weigh.TALK)
	if failed:return
	require(t.evidence(1)==1+branch%2,"distinct evidence")
	if branch==2:
		await reboot()
		require(t.evidence(1)==1 and t.weigh.phase=="yes","testimony saved")
	await press34("back",t.weigh.FORK)
	if branch==2:await capture2("mira")
	game.command("weigh34_report")
	require(not t.reward and t.choice(1)==-1,"cannot skip fork")
	await press34("second" if branch%2 else "first",t.weigh.SITE_ACTION)
	if failed:return
	require(t.living.trail_id(t)==branch,"real choice")
	if branch==5:
		await reboot()
		verify_scene(t.weigh.SITE_ACTION)
		require(t.living.trail_id(t)==branch,"decision saved")
	if branch==3:
		game.command("weigh34_right")
		require(t.weigh.stage==t.weigh.SITE_ACTION,"cannot skip light")
		await press34("turn",t.weigh.SITE_ACTION)
		await reboot()
		require(t.weigh.light==1,"lantern direction persisted")
		await press34("turn",t.weigh.SITE_ACTION)
		require(game.wild.objs[t.road.marker()].prop34.get_node("SecondShadow").is_visible_in_tree(),"second shadow revealed")
	await press34("right" if branch<3 else "left",t.weigh.SITE_ACTION)
	require(not t.weigh.notice.is_empty() and not t.reward,"can correct at site")
	await press34("left" if branch<3 else "right",t.weigh.REPORT)
	if failed:return
	if branch==3:await capture2("shadows")
	if branch==5:await capture2("cellar")
	var silver:int=game.town.data.silver
	var earn:int=t.silver_reward()
	await tap("weigh34_report")
	if not require(t.reward and game.page=="trail_reward","reward page"):return
	if branch==0:
		await reboot()
		if game.page=="trail_map":await tap("weigh34_report")
		if not require(t.reward and game.page=="trail_reward","pending reward"):return
	var hero_id:int=game.hero.get_instance_id()
	var before:Vector2=game.wild.pos()
	await tap("trail_claim")
	game.command("trail_claim")
	require(game.page=="" and t.index==2 and t.choice(0)==answer and t.choice(1)==branch%2 and game.town.data.silver==silver+earn,"single payment")
	require(game.wild.pos()==before and hero_id==game.hero.get_instance_id(),"same world after claim")
	if branch%2==0:await reboot()
	else:
		await tap("track16_open")
		await tap("track16_go")
		advance(1300)
	if not require(t.index==2 and t.road.near() and t.weigh.trace,"new encounter"):return
	var display=game.wild.objs[t.road.marker()]
	require(display.node.is_visible_in_tree() and display.prop34.has_node("Aftermath"+str(branch)) and display.prop34.has_node("Master"),"visible result")
	require(t.journal.introduction(t)[0]==t.living.TRAILS[branch][2],"journal flag")
	var steps:Array=t.steps23()
	var expected:String=["ward","rescue","escort","trace","infiltrate","rescue"][branch]
	require(steps[int(branch>=4)]==expected and (steps[0]=="ambush")==bool(branch>=4),"next chapter branch")
	print("CHAPTER234 result=",branch," silver=",earn," walk=",walked-previous," next=",steps)
	covered.append(branch)

func start():
	root.disable_3d=true
	for i in 6:
		branch=i
		job=floori(branch*.5)
		mask=0 if job==0 else 3
		answer=int(branch>=2)
		profile="user://qa_chapter234_"+str(branch)+".cfg"
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
		if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390) if branch%2 else Vector2i(1280,720)
		await boot(true)
		await prologue()
		if not failed:await outside()
		previous=walked
		if not failed:await walk2()
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		if failed:break
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("CHAPTER234 ","FAIL" if failed else "PASS"," cases=",covered," exported=",exports," touches=",buttons," walked=",snappedf(walked,.1))
	quit(int(failed or covered.size()!=6))
