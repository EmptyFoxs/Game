extends "story.gd"
# Reuse the story fixture and warp only between quest anchors. All actions
# after arrival travel through world_use and the live game command handler.
const Smoke=preload("res://wild/tales/smoke34.gd")
const Transfer=preload("res://profiles/transfer.gd")

func tap(id:String):
	await process_frame
	await process_frame
	var key:="tale_"+id
	var hud=g.hud
	if not ok(hud.zones.has(key),"visible touch zone "+id):return
	if t.here in ["pine","ash"]:
		var body:String=t.book.text(t)
		var height:=0.
		for line in t.panel._lines(body,hud.BODY,595.,26):
			height+=26.*(.65 if line=="" else 1.35)
		ok(height<=190.,"signal readout clear of text "+t.here)
	var r:Rect2=hud.zones[key]
	ok(Rect2(Vector2.ZERO,hud.size).encloses(r),"on screen "+id)
	for other in hud.zones:
		if str(other).begins_with("tale_") and other!=key:ok(not r.intersects(hud.zones[other]),"overlap "+key+" "+str(other))
	for down in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.index=1
		e.pressed=down
		e.position=r.get_center()
		hud._input(e)
	await process_frame

func reload_story():
	var cfg:=ConfigFile.new()
	ok(cfg.load(save)==OK,"saved signal")
	var codec:=Transfer.new()
	var copy=codec.decode(codec.encode(cfg))
	if ok(copy!=null,"profile round trip"):ok(copy.save(save)==OK,"write imported slot")
	await start(true)

func play_route(children:bool):
	save="user://smoke34_"+str(Time.get_ticks_usec())+".cfg"
	await start()
	g.muted=true
	# Enter after the court with one of the two possible witnesses.
	t.act="threads"
	t.facts={"boy":true,"kept":true} if children else {"proof":true}
	t.use("t_fire")
	ok(g.page=="" and t.steps[0]==0,"remote opening rejected")
	await near("fire")
	await tap("watch34")
	if not ok(t.steps[0]==1 and Smoke.watching(t),"started watch"):return
	var xp:int=g.town.data.xp
	await near("oak")
	ok(t.steps[0]==1 and xp==g.town.data.xp and g.page=="","premature arrival")
	await near("pine")
	if children:
		w.objs.t_pine.node.hide()
		g.command("tale_left34")
		ok(g.page=="" and Smoke.slit(t)==1,"vanished anchor rejects stale action")
		w.refresh()
		g.command("world_use")
	await tap("mark34")
	ok(t.steps[0]==1 and t.hint!="" and xp==g.town.data.xp,"false signal gives no reward")
	await tap("left34" if children else "right34")
	if children:
		await reload_story()
		await near("pine")
		ok(Smoke.slit(t)==0,"aperture saved")
	await tap("mark34")
	if not ok(t.steps[0]==2 and g.page=="" and t.target()==t.point("ash"),"pine located"):return
	xp=g.town.data.xp
	await near("pine")
	ok(g.page=="" and t.steps[0]==2 and xp==g.town.data.xp,"no repeated payment")
	await near("ash")
	if not children:
		g.command("tale_close")
		t.use("t_oak")
		ok(g.page=="" and t.steps[0]==2,"remote streamed anchor rejected")
		g.command("world_use")
	g.command("tale_send34")
	ok(t.steps[0]==2 and Smoke.reply(t)=="","no empty reply")
	var expected:="212" if children else "121"
	if not ok(Smoke.code(t)==expected,"witness and book change pulse"):return
	for i in 2:await tap("short34" if expected[i]=="1" else "long34")
	if children:
		await reload_story()
		await near("ash")
		ok(Smoke.reply(t)=="21","partial reply saved")
	await tap("long34" if expected[2]=="1" else "short34")
	await tap("send34")
	ok(t.hint!="" and t.steps[0]==2,"wrong pulse")
	await tap("undo34")
	await tap("short34" if expected[2]=="1" else "long34")
	await tap("send34")
	if not ok(t.steps[0]==3 and t.target()==t.point("oak"),"reply delivered"):return
	var ore:int=g.gear.materials[0]
	await near("oak")
	var cmd:="children" if children else "wagon"
	await tap(cmd)
	if not ok(t.done(0) and t.path!=0 and t.facts.get("smoke_choice")==cmd,"one decision"):return
	xp=g.town.data.xp
	g.command("tale_"+cmd)
	t.use("t_oak")
	ok(xp==g.town.data.xp and g.gear.materials[0]==ore+(0 if children else 4),"unique reward")
	await reload_story()
	ok(t.done(0) and not t.active("t_oak") and t.facts.get("smoke_choice")==cmd,"saved choice")
	g.command("tale_log")
	ok(t.book.text(t).contains("детей" if children else "Обоз"),"decision in journal")
	g.command("tale_close")
	# Isolate the later tower encounter and test the real pacification option.
	t.act="bell"
	await near("bell")
	var can_whistle:bool=t.book.options(t).any(func(item):return item[0]=="lull")
	ok(can_whistle==children,"tower consequence")
	if children:
		await tap("lull")
		ok(t.facts.has("lull"),"calm guardian")
	g.command("tale_close")
	g.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save))

func go():
	scene=load("res://world.tscn")
	await play_route(true)
	if failed.is_empty():await play_route(false)
	print("SMOKE34 ",count," checks, failures ",failed)
	quit(int(not failed.is_empty()))
