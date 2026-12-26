extends SceneTree
# Fast run: one district on foot, replay, checkpoint, controls and puzzle checks.
# Full run: -- 0 12 [job] [boon] [variant]. No teleports, waiting time or simulated reading.
const Voyage=preload("res://journeys23/voyage.gd")
const DT=1./30.
var game
var t
var v
var job:=0
var boon:=2
var variant:=0
var frames:=0
var battles:=0
var actions:=0
var touches:=0
var distance:=0.
var failed:=false
var allies:=0
var helps:=0
var furthest:=0.
var quick:=true

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("start")

func check(ok:bool,why:String)->bool:
	if not ok:
		print("FAIL ",why," chapter ",v.chapter+1," district ",v.row+1," scene ",v.col," kind ",v.kind," phase ",v.phase," screen ",v.screen," here ",v.here," target ",v.target," hp ",game.hp," page ",game.page," foes ",game.alive_count()," destination ",game.destination," key ",v.board.mode)
		failed=true
	return ok

func panel(cmd:String):
	game.hud.queue_redraw()
	await process_frame
	await process_frame
	if not check(cmd in game.hud.zones,"missing touch zone "+cmd+" in "+str(game.hud.zones.keys())):return
	var box:Rect2=game.hud.zones[cmd]
	if not check(Rect2(Vector2.ZERO,game.hud.size).encloses(box),"zone outside screen "+cmd):return
	game.hud.press(7,box.get_center())
	game.hud.lift(7)

func start():
	var args:=OS.get_cmdline_user_args()
	quick=args.is_empty()
	var first:=int(args[0]) if not quick else 0
	var end:=int(args[1]) if args.size()>1 else first+1
	if args.size()>2:job=int(args[2])
	if args.size()>3:boon=int(args[3])
	if args.size()>4:variant=int(args[4])
	root.disable_3d=true
	game=load("res://world.tscn").instantiate()
	game.save_path="user://test_journeys_%d_%d_%d.cfg"%[first,job,boon]
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	root.add_child(game)
	await process_frame
	game.sound.set_enabled(false)
	game.set_process(false)
	game.set_physics_process(false)
	game.hud.set_process(false)
	game.hud.touch=true
	game.draft.job=job
	game.draft.preset()
	game.command("enter")
	t=game.trail
	v=t.voyage
	if quick:
		validate_plans()
		validate_physics()
		validate_trials()
	for i in range(first,end):
		if failed:break
		t.fresh()
		t.index=i
		t.living.lead=1+(i+variant)%3
		for j in i+1:t.decisions[j]=(i+j+variant)%2
		if variant>0:
			t.living.drainage=1+variant%2
			t.living.oath=1
			if i==11:t.decisions[10]=1
		t.step=t.parts()
		t.begin()
		await process_frame
		if not check(v.active and not v.replay and game.page=="","entry"):break
		if quick:
			await panel("voy_map")
			await panel("voy_back")
			await panel("voy_use")
			await panel("voy_boon_2")
			check(v.method==2 and game.page=="","no guide")
			game.command("voy_use")
			check(v.cursor[i]==0 and game.page=="","remote use")
			await checkpoint(i)
		var mark:=frames
		var initial_silver:int=game.town.data.silver
		await travel(1 if quick else 7)
		if failed:break
		if quick:
			check(v.cursor[i]==6 and v.reports[i]==1 and game.town.data.silver==initial_silver+2,"district not finished")
			await checkpoint(i)
			await archive()
			await final_checkpoint()
		else:
			if game.page=="trail_film23":game.command("film23_skip")
			check(v.complete(i) and not v.active and game.page==("trail_lock" if t.has_seal() else "trail_reward"),"handover")
			check(game.town.data.silver==initial_silver+14,"district reward")
			check(absf(t.seconds-(frames-mark)*DT)<.01,"clock mismatch "+str(t.seconds))
			print("CHAPTER ",i+1," seconds ",snappedf((frames-mark)*DT,.01)," kills ",t.kills," page ",game.page)
	print("JOURNEYS ",("FAIL" if failed else "OK")," start ",first," end ",end," job ",job," boon ",boon," variant ",variant," actions ",actions," touches ",touches," active_seconds ",snappedf(frames*DT,.01)," battle_seconds ",snappedf(battles*DT,.01)," metres ",snappedf(distance,.1))
	game.queue_free()
	await process_frame
	quit(1 if failed else 0)

func validate_physics():
	var wall:=Rect2(5.,-3.,2.,6.)
	v.init_streets([wall])
	check(not v.clear_path(Vector2.ZERO,Vector2(9,0),.35),"path through wall")
	check(v.slide(Vector2.ZERO,Vector2(9,0),.35).x<5.,"dash through wall")
	check(v.slide(Vector2(109,0),Vector2(6,0),.35).x<=109.65,"left the map")
	var pos:=Vector2.ZERO
	var dest:=Vector2(10,0)
	for j in 180:
		pos=v.slide(pos,v.towards(pos,dest,.35)*.13,.35)
		if pos.distance_to(dest)<.25:break
	check(pos.distance_to(dest)<.25,"route around wall")

func validate_trials():
	for key in v.board.INPUTS:
		for i in 40:
			v.board.configure(key,i*13,i%12,"Расспросить откатчика")
			for j in 80:
				if v.board.press(v.board.hint()):break
			if not check(v.board.solved,"unsolved puzzle "+key):return

func validate_plans():
	for i in v.SIZE:
		for variant in (6 if i==2 else 3 if i==11 else 2):
			var plan:Array=v.Scenes.plan(null,i,variant)
			if not check(plan.size()==7,"districts"):return
			for item in plan:
				if not check(item.names.size()==6 and item.actions.size()==6,"actions"):return
				if not check(item.speaker in v.Resident.CAST and not item.answer.is_empty() and not item.line.is_empty(),"missing dialogue"):return
				for name in item.names:
					if not check(not name.is_empty(),"missing objective"):return
				for n in item.actions.size():
					var key:String=item.actions[n]
					if key=="question" and not check(v.board.Questions.clue(item.names[n],i).size()==5,"missing clue "+item.names[n]):return
					if not check(key in v.LABEL,"unknown action "+key):return

func checkpoint(i:int):
	var cfg:=ConfigFile.new()
	var count:int=v.cursor[i]
	var tactics:int=v.methods[i]
	var receipt:int=v.reports[i]
	if not check(cfg.load(game.save_path)==OK,"missing file"):return
	game.spawn_stage(0,true)
	t.read_save(cfg)
	t.begin()
	await process_frame
	check(v.active and v.cursor[i]==count and v.methods[i]==tactics and v.reports[i]==receipt,"checkpoint")
	check(v.row==count/6 and v.col==count%6,"checkpoint position")

func archive():
	# A post-campaign player can visit a missed district, abort it, pick it
	# back up, and return to town. Repeats do not alter rewards or story.
	game.town.go_home()
	t.resume_trail=false
	t.index=12
	t.step=0
	t.reward=false
	var story:Dictionary=t.snapshot().duplicate(true)
	game.panel("trail_map")
	game.command("voy_routes")
	await panel("voy_trip_0")
	check(v.replay and v.row==1,"replay check")
	game.command("pause")
	game.command("home")
	check(not v.active and game.in_city and t.snapshot()==story,"return home")
	t.company.party=[2,4]
	v.cursor[0]=42
	v.reports[0]=127
	game.panel("trail_map")
	game.command("voy_routes")
	await panel("voy_trip_0")
	await panel("voy_district_2")
	check(v.replay and v.row==2,"district replay")
	var start_money:int=game.town.data.silver
	await travel(3)
	check(not v.active and game.in_city and game.town.data.silver==start_money and t.snapshot()==story,"replay rewards or story")

	if not check(allies==2 and helps>0 and furthest<16.,"allied assistance"):return
	print("COMPANY ",allies," support frames ",helps," max_distance ",snappedf(furthest,.1))

func final_checkpoint():
	# Last objective already complete, player quit before reading the receipt.
	game.spawn_stage(0,true)
	t.fresh()
	t.index=11
	t.decisions[11]=0
	t.step=t.parts()
	v.cursor[11]=42
	v.promises[11]=4
	v.reports[11]=63
	t.resume_trail=true
	game.save_game()
	var cfg:=ConfigFile.new()
	if not check(cfg.load(game.save_path)==OK,"final checkpoint"):return
	t.read_save(cfg)
	t.begin()
	await process_frame
	var money:int=game.town.data.silver
	if not check(v.active and v.screen=="report" and v.row==6 and not v.complete(11),"pending report"):return
	await panel("voy_next")
	check(v.screen=="letter" and game.town.data.silver==money,"witness return")
	await panel("voy_next")
	if not check(v.complete(11) and not v.active and game.page=="trail_film23","final scene"):return
	game.command("film23_skip")
	check(game.page=="trail_reward" and game.town.data.silver==money+2,"final reward")
	if not check(cfg.load(game.save_path)==OK,"final receipt"):return
	game.spawn_stage(0,true)
	t.read_save(cfg)
	t.begin()
	check(not v.active and game.page=="trail_reward" and game.town.data.silver==money+2,"duplicate reward")

func travel(through:int):
	var inputs:=0
	var start_tick:=frames
	var previous_key:=""
	while v.active and v.row<through and not failed:
		var key:String="%d:%d:%s"%[v.row,v.col,v.kind]
		if previous_key!=key:
			previous_key=key
			start_tick=frames
			inputs=0
			await process_frame
		if not check(inputs<100 and game.hp>0 and frames-start_tick<110./DT,"lost or stuck"):return
		if game.page==v.PAGE:
			inputs+=1
			var cmd:=""
			match v.screen:
				"brief":cmd="voy_boon_"+str(boon)
				"puzzle":
					cmd="voy_key_%d_%d"%[v.board.version,v.board.hint()]
					touches+=1
				"report","letter":cmd="voy_next"
				"crossing":cmd="voy_path_"+str(1+(v.chapter+job)%2)
			if not check(not cmd.is_empty(),"unexpected panel"):return
			if quick:
				await panel(cmd)
			else:game.command(cmd)
			continue
		if not check(game.page=="","unexpected page"):return
		if v.can_use(game):
			inputs+=1
			game.command("voy_use")
			touches+=1
			continue
		game.move_dir=Vector2.ZERO
		game.attack_held=false
		if game.alive_count()>0 and (v.kind!="stealth" or game.watch.alert()):
			battles+=1
			combat()
		elif game.destination==null:
			game.command("voy_go")
		var initial:Vector2=game.xz(game.hero.position)
		game.step(DT)
		frames+=1
		var pos:Vector2=game.xz(game.hero.position)
		distance+=initial.distance_to(pos)
		if quick and v.replay:
			allies=maxi(allies,t.company.march.members.size())
			for member in t.company.march.members.values():
				var at:Vector2=game.xz(member.node.position)
				if member.act>0.:helps+=1
				furthest=maxf(furthest,at.distance_to(pos))
		if not check(v.inside(pos,.3) and initial.distance_to(pos)<=1.5,"movement outside geometry"):return
		if frames%600==0:await process_frame
	if not failed:actions+=6 if quick else 43

func combat():
	var p:Vector2=game.xz(game.hero.position)
	var foe=game.nearest(400.)
	if foe==null:return
	var q:Vector2=game.xz(foe.node.position)
	var d:=p.direction_to(q)
	var dist:=p.distance_to(q)
	if dist>(4.5 if job==1 else 1.36):game.move_dir=game.direction_to(p,q)
	if dist<=(7. if job==1 else 1.96):
		game.attack_held=true
		game.hud.auto_dir=d
		if game.history.size()>=2:game.action(3,d)
	if dist<4.2 and dist>1.:game.action(5,d)
	if game.hp<game.max_hp*.55:game.action(4)
	if foe.wind>0 and foe.wind<foe.duration*.46:
		if foe.style in ["sigil","smash"] and dist<4.4:game.action(2,-d)
		if foe.style=="cleave" and dist<2.1:game.action(1,d)
