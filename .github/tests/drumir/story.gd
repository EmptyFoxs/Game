extends SceneTree
# End-to-end story and persistence test on the real main scene.
# We warp to each quest location. Level balance/AI are covered in packs.gd.
# Combat goes through the actual damage_foe callback, not a direct story signal.
var g
var w
var t
var failed:=[]
var count:=0
var save=""
var scene
func _initialize():
	call_deferred("go")
func ok(flag:bool,what:String)->bool:
	count+=1
	if not flag and what not in failed:
		failed.append(what)
		printerr("TALE FAIL ",what," / act=",t.act if t else "?"," page=",g.page if g else "?"," focus=",w.focus if w else "?"," near=",w.pos() if w else Vector2.ZERO)
	return flag
func finish():
	print("ACTUAL STORY | pass=",failed.is_empty()," checks=",count," failures=",failed)
	quit(0 if failed.is_empty() else 1)
func start(resume:=false):
	if resume:
		g.queue_free()
		await process_frame
	g=scene.instantiate()
	g.save_path=save
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	if resume:
		g.command("continue")
	else:
		g.command("enter")
		g.command("world_open")
	await process_frame
	w=g.wild
	t=w.tales
	ok(w.active and not g.in_city and g.page=="","resume" if resume else "world open")
func step(n:int):
	for i in n:g.step(1./30.)
func near(id:String)->bool:
	if not ok(g.page=="","free before "+id):return false
	var p:Vector2=t.point(id)
	w.enter(p)
	await process_frame
	step(2)
	w.refresh()
	ok(w.data.land(p) and w.region(p)==t.zones[id],"region "+id)
	ok(w.pos().distance_to(p)<w.DIST,"reachable "+id)
	if not ok(w.objs.has("t_"+id),"streamed "+id):return false
	ok(w.objs["t_"+id].node.visible,"visible "+id)
	if not ok(w.focus=="t_"+id,"focus "+id):return false
	g.command("world_use")
	return true
func pick(id:String):
	var allowed=[]
	for row in t.book.options(t):allowed.append(row[0])
	if not ok(g.page=="tale" and id in allowed,"option "+id+" in "+str(allowed)):return
	g.command("tale_"+id)
func use(id:String,action:String):
	if await near(id):pick(action)
func story_foes()->Array:
	return g.foes.filter(func(f):return f.has("pack") and f.pack.story and not f.dead)
func go():
	scene=load("res://world.tscn")
	if not ok(scene!=null,"scene"):
		finish()
		return
	save="user://actualstory_"+str(Time.get_ticks_usec())+".cfg"
	await start()
	if not ok(w.active and w.objs.has("t_post"),"start place"):
		finish()
		return
	ok(w.objs.t_post.node.visible and t.target()==t.point("post"),"first marker")
	g.command("site:t_post")
	for i in 100:
		step(1)
		if g.page=="tale":break
	if not ok(g.page=="tale" and t.here=="post","navigate to Rada"):
		finish()
		return
	var before_xp:int=g.town.data.xp
	var before_coins:int=g.town.data.silver
	var before_ore:int=g.gear.materials[0]
	pick("vow")
	ok(t.act=="axle" and t.target()==t.point("axle"),"accept")
	ok(g.town.data.xp==before_xp+95 and g.town.data.silver==before_coins+6 and g.gear.materials[0]==before_ore+2,"first reward")
	g.command("tale_vow")
	ok(g.town.data.xp==before_xp+95,"double tap gives no duplicate")
	await start(true)
	ok(t.act=="axle" and g.town.data.xp==before_xp+95 and g.gear.materials[0]==before_ore+2,"reload after accept")
	await use("axle","rescue")
	await use("pump","fill")
	pick("pour")
	ok(t.vessels==[3,2],"pump state")
	await start(true)
	ok(t.vessels==[3,2],"reload puzzle")
	await use("pump","drain")
	for id in ["pour","fill","pour"]:pick(id)
	if not ok(t.act=="guard","open sluice"):
		finish()
		return
	await use("guard","rose")
	step(15)
	var pair=story_foes()
	if not ok(pair.size()==2,"first ambush"):
		finish()
		return
	var dead_role:String=pair[0].pack.role
	g.damage_foe(pair[0],10000.,Vector2.ZERO,true)
	ok(t.facts.riot==1 and story_foes().size()==1,"partial fight")
	await start(true)
	step(15)
	pair=story_foes()
	if not ok(t.facts.riot==1 and pair.size()==1 and pair[0].pack.role!=dead_role,"combat reload only surviving foe"):
		finish()
		return
	before_xp=g.town.data.xp
	g.damage_foe(pair[0],10000.,Vector2.ZERO,true)
	ok(t.act=="judge" and g.town.data.xp>before_xp+430,"battle rewards")
	await start(true)
	step(15)
	ok(t.act=="judge" and story_foes().is_empty(),"reload after battle")
	print("TALE | accepted + puzzle + ambush and 4 disk reloads, xp=",g.town.data.xp)
	await use("judge","keep")
	g.command("world_map")
	g.command("tale_log")
	pick("track3")
	ok(t.path==3 and g.page=="atlas" and t.target()==t.point("wharf"),"journal tracking")
	g.panel("")
	await use("wharf","wreck")
	await use("cave","hull183")
	ok(g.page=="tale" and t.steps[3]==1,"wrong answer")
	pick("hull831")
	await use("fire","start")
	await near("pine")
	var marker:int=g.town.data.xp
	await near("oak")
	await near("pine")
	ok(t.steps[0]==2 and g.town.data.xp==marker,"no XP exploit")
	await near("ash")
	await near("oak")
	ok(t.done(0),"signals done")
	await use("wind","hear")
	for i in 3:
		await near("note"+str(i))
		step(63)
		ok(t.steps[1]==2+i,"resonance "+str(i))
	await use("bark","root")
	await use("salt","fight")
	step(15)
	ok(story_foes().size()==2,"salt ambush")
	g.command("world_use")
	pick("peace")
	step(15)
	ok(story_foes().is_empty(),"pacify removes only scripted foes")
	await start(true)
	step(15)
	ok(story_foes().is_empty(),"pacification persists")
	if not ok(t.act=="metal" and t.concord(),"thread convergence"):
		finish()
		return
	print("TALE | four story threads, xp=",g.town.data.xp," level=",g.town.level()," visit count=",w.known.size())
	await near("metal")
	for i in 3:
		t.beat_started=Time.get_ticks_msec()-900
		pick("strike")
	await use("cold","start")
	await near("shelter")
	await start(true)
	ok(t.stop==1 and t.heat>0 and t.target()==t.point("iron"),"reload live coal")
	await near("iron")
	await use("bell","duel")
	step(15)
	pair=story_foes()
	if not ok(pair.size()==2,"final ambush"):
		finish()
		return
	for f in pair:g.damage_foe(f,100000.,Vector2.ZERO,true)
	if not ok(t.facts.has("won"),"final boss"):
		finish()
		return
	await start(true)
	g.command("world_use")
	pick("out3")
	ok(t.act=="home" and t.outcome==3 and t.target()==null and t.here=="end","ending")
	g.command("tale_close")
	await start(true)
	ok(t.act=="home" and t.outcome==3,"reload ending")
	await near("post")
	ok(t.here=="end","ending in town")
	g.command("tale_close")
	for id in t.EXTRAS:
		if id=="time" or id=="font":
			await use(id,"guess3" if id=="time" else "guessGive")
			ok(not t.side.has(id) and g.page=="tale","reject wrong choice "+id)
			pick("gift")
		elif id=="moon" or id=="well":
			await use(id,"deliver")
		elif id=="east" or id=="stones":
			await use(id,"gift")
		else:await use(id,"sell")
		ok(t.side.has(id),"secret "+id)
	await start(true)
	ok(t.side.size()==13,"all secrets saved")
	print("TALE | ending ",t.outcome," secrets ",t.side.size()," xp=",g.town.data.xp," level=",g.town.level())
	finish()
