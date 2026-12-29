extends "chapter334.gd"

# Six real touchscreen trips from the first guard to the bottom of the stairs.
# Exercise the sparse record separately using a copy of a real slot.
var resolutions:=[]
var oath_meters:=0.
var strokes:=0
var returns4:=0
var sparse:=false

func grab3(_label:String):
	await process_frame

func photo(label:String):
	var folder:=OS.get_environment("TALES34_SHOTS")
	if failed or folder.is_empty() or DisplayServer.get_name()=="headless":return
	root.disable_3d=false
	game.update_camera(1.)
	game.hud.queue_redraw()
	for i in 2:
		await process_frame
		await RenderingServer.frame_post_draw
	require(root.get_texture().get_image().save_webp(folder.path_join(label+".webp"),false,.92)==OK,"save "+label)
	root.disable_3d=true

func check4(n:int):
	if failed:return
	await process_frame
	await process_frame
	var c=t.court
	if not require(game.page=="trail_map" and game.wild.active and not t.active and not t.resume_trail and c.stage==n and c.on_site(t),"court stage "+str(n)):return
	var it=game.wild.objs[c.TOLL]
	require(it.has("prop34") and it.prop34.has_node("Till") and it.prop34.has_node("Bill"),"court props")
	for cmd in game.hud.zones:
		if not cmd.begins_with("court34_"):continue
		var box:Rect2=game.hud.zones[cmd]
		require(box.size.y>=52 and Rect2(Vector2.ZERO,game.hud.size).encloses(box),"touchable "+cmd)
		for other in game.hud.zones:
			if cmd!=other:require(not box.intersects(game.hud.zones[other]),cmd+" overlaps "+other)

func press4(key:String,n:int):
	if failed:return
	var p:Vector2=game.wild.pos()
	var hero:int=game.hero.get_instance_id()
	await tap("court34_"+key)
	if failed:return
	await check4(n)
	require(game.hero.get_instance_id()==hero and game.wild.pos()==p,"continuous field scene "+key)

func stroke(amount:float,cancel:bool=false):
	if failed:return
	var c=t.court
	var h=game.hud
	var ring:Vector2=c.art.grip(t)
	var center:Vector2=c.art.axle(t)
	var it=game.wild.objs[c.TOLL].prop34
	var wheel:bool=c.stage==c.WINCH
	var part=it.get_node("Wheel" if wheel else "Bill")
	var last:Transform3D=part.transform
	var old:int=c.teeth
	var press:=InputEventScreenTouch.new()
	press.pressed=true
	press.position=ring
	press.index=6
	h._input(press)
	if not require(c.pointer==6,"projected grip "+str(ring)):return
	var p:=ring
	for i in range(1,13):
		var d:=InputEventScreenDrag.new()
		d.index=6
		var k:=amount*float(i)/12.
		p=center+(ring-center).rotated(k) if wheel else ring+c.art.rail(t)*k
		if not require(p.x>15 and p.x<h.size.x-t.rescue.width34(h.size)-24 and p.y>22 and p.y<h.size.y-115,"gesture on screen "+str(p)):return
		d.position=p
		h._input(d)
	if amount>.5:require(part.transform!=last,"finger moves 3D mechanism")
	var end:=InputEventScreenTouch.new()
	end.index=6
	end.position=p
	end.canceled=cancel
	end.pressed=false
	h._input(end)
	strokes+=1
	require(c.pointer==-20,"released")
	if cancel:require(old==c.teeth and part.transform.is_equal_approx(last),"cancel returns to detent")
	await process_frame

func restart4():
	var cfg:=ConfigFile.new()
	if not require(cfg.load(profile)==OK,"read profile"):return
	var portable:=Portable.new()
	var copy=portable.decode(portable.encode(cfg))
	if not require(copy!=null and copy.save(profile)==OK,"roundtrip"):return
	exports+=1
	game.queue_free()
	await process_frame
	await process_frame
	await boot(false)

func see4(answer4:int,trial:int):
	if failed:return
	if not require(t.court.after and t.choice(3)==answer4 and t.index==4 and t.living.trial==trial,"chapter 5 remembers"):return
	require(t.parts()==(3 if trial==1 else 5),"short or long chapter 5")
	require(t.journal.introduction(t)==t.court.next_story(t),"journal")
	var it=game.wild.objs[t.court.TOLL]
	if not require(it.has("toll34") and it.toll34.is_visible_in_tree(),"revisited court"):return
	require(it.toll34.has_node("Mother")==(answer4==0) and it.toll34.has_node("Posted")==(answer4==1),"world follows tags")
	require(it.toll34.get_node("Bill").position.z>.5 if answer4 else it.toll34.get_node("Bill").position.z<0,"drawer position")
	var gate=game.wild.objs["passage2"]
	require(gate.has("square34") and gate.square34.has_node("Locked" if branch%2==0 else "Key"),"arsenal persists")

func missing_records():
	# All six ordinary trips preserve their earned clues. This extra profile
	# intentionally drops the old notes, as in a record predating testimony.
	var original:=profile
	var old:=ConfigFile.new()
	if not require(old.load(original)==OK,"read full slot"):return
	game.queue_free()
	await process_frame
	await process_frame
	profile="user://qa_chapter434_sparse.cfg"
	for i in 3:old.erase_section_key("chronicle","clue23_"+str(i))
	old.set_value("chronicle","court34_proof",7)
	if not require(old.save(profile)==OK,"write sparse slot"):return
	await boot(false)
	await tap("track16_open")
	await tap("track16_read" if t.road.near() else "track16_go")
	advance(1100)
	var c=t.court
	await check4(c.HEARING)
	require(t.living.count_clues(3)==0 and not c.verified(),"absent notes invalidate stale seals")
	await press4("claim0",c.HEARING)
	game.command("court34_evidence0")
	game.command("court34_verdict")
	require(c.record==0 and t.living.trial==0,"no soft verdict at zero")
	await press4("return",c.HEARING)
	await press4("force",c.WINCH)
	await stroke(1.06)
	await stroke(1.06)
	await stroke(1.06)
	await check4(c.TAGS)
	await press4("tooth",c.TAGS)
	await press4("redeem",c.END)
	await tap("court34_finish")
	await tap("trail_claim")
	see4(0,2)
	if failed:return
	sparse=true
	game.queue_free()
	await process_frame
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	profile=original
	await boot(false)
	await tap("track16_open")
	await tap("track16_read" if t.road.near() else "track16_go")
	advance(1100)
	await check4(t.court.HEARING)
	require(t.living.count_clues(3)==3 and t.choice(3)<0,"ordinary slot intact")

func walk4():
	var start_at:float=walked
	var trial:int=1 if branch in [0,1,4] else 2
	var end:=branch%2
	await tap("trail_begin")
	await tap("track16_open")
	await tap("track16_go")
	advance(1100)
	if not require(t.court.offered(t) and game.page=="trail_map" and t.road.near(),"at toll"):return
	if branch==1:
		var source:=FileAccess.get_file_as_bytes(profile)
		await tap("trail_begin")
		if not require(t.active and t.kind=="infiltrate" and not t.court.active(t),"indoor alternative"):return
		game.queue_free()
		await process_frame
		await process_frame
		var stream:=FileAccess.open(profile,FileAccess.WRITE)
		stream.store_buffer(source)
		stream.close()
		await boot(false)
		await tap("track16_open")
		await tap("track16_read" if t.road.near() else "track16_go")
		advance(1100)
	await tap("trail_court34")
	var c=t.court
	await check4(c.HEARING)
	if failed:return
	if branch==2:
		await missing_records()
		if failed:return
		c=t.court
	game.command("court34_verdict")
	game.command("court34_redeem")
	require(t.living.trial==0 and t.choice(3)<0,"no unearned verdict")
	if trial==1:
		var i:=branch%3
		var j:=(i+1)%3
		await press4("claim"+str(i),c.HEARING)
		await press4("evidence"+str(j),c.HEARING)
		require(c.record==0 and c.reply!="","irrelevant evidence")
		if branch==0:await photo("testimony")
		await press4("evidence"+str(i),c.HEARING)
		game.command("court34_claim"+str(i))
		game.command("court34_evidence"+str(i))
		game.command("court34_verdict")
		require(c.record==(1<<i) and not c.verified() and t.living.trial==0,"one clue only once")
		await press4("claim"+str(j),c.HEARING)
		if branch==0:
			await reboot()
			c=t.court
			await check4(c.HEARING)
			require(c.allegation==j and c.record==1,"testimony saved")
			await tap("trail_back")
			game.command("court34_evidence"+str(j))
			require(c.record==1,"no remote evidence")
			await tap("world_use")
		await press4("evidence"+str(j),c.HEARING)
		if failed:return
		var table=game.wild.objs[c.TOLL].prop34
		require(c.verified() and table.get_node("Seal"+str(j)).visible and table.get_node("Seal"+str(i)).visible,"two physical seals")
		if branch==0:await photo("verdict")
		await press4("verdict",c.TAGS)
	else:
		await press4("force",c.WINCH)
		if failed:return
		await stroke(-.32)
		require(c.teeth==0,"reverse cannot lift")
		await stroke(1.06,true)
		await stroke(1.07)
		if not require(c.teeth==1,"first tooth"):return
		require(game.wild.objs[c.TOLL].prop34.get_node("Shutter").position.y>1.18,"raised shutter")
		if branch==2:
			await photo("winch")
			await press4("court",c.HEARING)
			await press4("force",c.WINCH)
			await reboot()
			c=t.court
			await check4(c.WINCH)
			require(c.teeth==1,"pawl saved")
		await stroke(1.06)
		await stroke(1.06)
		await check4(c.TAGS)
	if failed:return
	require(t.living.trial==trial and t.choice(3)<0,"trial distinct from outcome")
	await press4("years",c.TAGS)
	require(not t.evidence(3) and c.reply!="","guard responds")
	await press4("trick" if branch>=4 else "tooth",c.TAGS)
	if not require(t.evidence(3)==(2 if branch>=4 else 1),"guard clue"):return
	if branch==0:await photo("tags")
	var silver:int=game.town.data.silver
	if end==1:
		await press4("pry",c.DRAWER)
		await stroke(.41)
		require(t.choice(3)<0,"partial pull")
		await stroke(.94,true)
		await press4("leave",c.TAGS)
		await press4("pry",c.DRAWER)
		if branch==1:
			await reboot()
			c=t.court
			await check4(c.DRAWER)
		await stroke(.97)
		await check4(c.END)
	else:await press4("redeem",c.END)
	if failed:return
	if branch<=1:await photo("posted" if end else "family")
	game.command("court34_redeem")
	require(t.choice(3)==end and t.silver_reward()==(24 if end else 16) and silver==game.town.data.silver,"net payment reserved")
	await tap("court34_finish")
	if not require(t.reward and game.page=="trail_reward","reward pending"):return
	if branch==0:
		await reboot()
		if game.page=="trail_map":await tap("court34_finish")
		require(game.page=="trail_reward","unclaimed save")
	var pos:Vector2=game.wild.pos()
	await tap("trail_claim")
	game.command("trail_claim")
	require(game.wild.pos().distance_to(pos)<.16 and game.town.data.silver==silver+(24 if end else 16),"one payment, no jump")
	see4(end,trial)
	if branch in [0,3] and not failed:
		await restart4()
		see4(end,trial)
		returns4+=1
	if failed:return
	oath_meters+=walked-start_at
	resolutions.append(10*trial+end)
	print("CHAPTER434 branch=",branch," trial=",trial," answer=",end," distance=",walked-start_at)

func start():
	root.disable_3d=true
	for i in 6:
		branch=i
		job=floori(branch*.5)
		mask=0 if job==0 else 3
		answer=int(branch>=2)
		profile="user://qa_chapter434_"+str(branch)+".cfg"
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
		if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390) if branch%2 else Vector2i(1280,720)
		await boot(true)
		await prologue()
		if not failed:await outside()
		previous=walked
		if not failed:await walk2()
		if not failed:await walk3()
		if not failed:await walk4()
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		if failed:break
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("CHAPTER434 ","FAIL" if failed else "PASS"," outcomes=",resolutions," exports=",exports," touches=",buttons," drags=",strokes," walked=",snappedf(walked,.1)," court=",oath_meters," returns=",returns4," sparse=",sparse)
	quit(int(failed or resolutions!=[10,11,20,21,10,21] or returns4!=2 or not sparse))
