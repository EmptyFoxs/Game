extends SceneTree
# Automated player. Counts only unpaused simulation of successful encounters.
# Field journeys are covered in road18. Start each arena at its checkpoint.
var game
var HZ:=1./60.
var fails:=0
var job:=0
var race:=0
var best_gear:=false
var solved:=false
var frames:=0
var actions:=0
var route:=0
var sprint:=false
var guard_run:=false
var moving:=0
var fighting:=0
var transitions:=0
var walk_anchor:=Vector2.INF
var blocked_for:=0.
var forge_choice:=-1
var frost_choice:=-1
var final_kills:=0
var memory_films:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("start")

func start():
	var args=OS.get_cmdline_user_args()
	if args.size()>0:job=int(args[0])
	if args.size()>1:race=int(args[1])
	if args.size()>2:HZ=1./int(args[2])
	best_gear="gear" in args
	solved="solve" in args
	sprint="sprint" in args
	guard_run="guard" in args
	var fellowship:bool="party30" in args
	for entry in args:
		if entry.begins_with("route"):route=entry.right(1).to_int()
		if entry.begins_with("forge"):forge_choice=entry.right(1).to_int()
		if entry.begins_with("frost"):frost_choice=entry.right(1).to_int()
	root.disable_3d=true
	game=load("res://world.tscn").instantiate()
	game.save_path="user://duration%d%d%s-%d.cfg"%[job,race,str(best_gear),route]
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	root.add_child(game)
	await process_frame
	game.sound.set_enabled(false)
	game.set_process(false)
	game.set_physics_process(false)
	game.hud.set_process(false)
	game.draft.job=job
	game.draft.race=race
	game.draft.preset()
	game.command("enter")
	if best_gear:
		game.town.data.weapon=3
		game.town.data.armor=3
		game.town.data.oath=1
		game.town.data.bag=2
		game.town.data.xp=game.town.Growth.threshold(10)
		if sprint:game.town.data.prayer=1
	game.command("trail_map")
	var t=game.trail
	if route>0:t.restore(route)
	if "branch" in args:
		game.command("talents")
		game.command("talent_path"+str((route+job)%2))
		game.command("talent_back")
	t.voyage.classic=true # Measures the short encounters only.
	var total:int=t.limit()-t.first()
	print("class ",job," race ",race," hz ",1/HZ," gear ",best_gear," solve ",solved," sprint ",sprint)
	var count:=0
	var scheduled:=0
	var seals:=0
	for mission in range(t.first(),t.limit()):
		if t.index!=mission:
			print("MAP ERROR ",game.page," ",t.index)
			quit(1)
			return
		if fellowship and mission==6:
			game.command("trail_map")
			game.command("company23")
			for ally in [1,2]:
				game.command("company23_view"+str(ally))
				game.command("company23_add"+str(ally))
			game.command("company23_order2")
			game.command("company23_back")
			if t.company.party!=[1,2] or t.company.tactics.order!=2:
				print("FAIL fellowship recruitment ",t.company.party," ",game.page)
				quit(1)
				return
		t.road.ingress=game.wild.center(mission/4)+t.road.ENTRY[mission%4]
		t.begin()
		await process_frame
		if mission==t.frost32.LAST:final_kills=t.kills
		var splits:=[]
		var initial:=frames
		scheduled+=t.parts()
		if t.has_seal():seals+=1
		for part in t.parts():
			walk_anchor=Vector2.INF
			blocked_for=0.
			var start_frames:=frames
			var max_frames:=int(105./HZ)
			var tick:=0
			while game.page=="" and t.step==part and tick<max_frames:
				if game.hp>0:
					drive(t)
					if t.done:transitions+=1
					elif game.alive_count()>0 and t.kind!="escape":fighting+=1
					else:moving+=1
					frames+=1
				game.step(HZ)
				if t.can_touch():game.command("trail_use")
				if game.page=="trail_device":
					for action in {"weigh":["1","2","check"],"knock":["short","short","long","send"],"trial":["fight"],"sluice":["01","12","20","clear"],"oath":["release"]}[t.kind]:
						game.command("device23_"+action)
						actions+=1
				if game.page=="trail_film23":
					if mission>=36 and not t.cinema.cues.is_empty():
						t.cinema.tick(t,1.5)
						if t.cinema.place>=0:memory_films+=1
					game.command("film23_skip")
				if game.page=="trail_imprint24":
					var script:Array={
						12:["up","left","left","left","find","push","left","left","left","left","find","hall"],
						13:["wax","turn","edge"],14:["heel"],
						15:[["lift"],["right","right","right","beam"],["porter"],["tap","tap","beat"]][t.living.ending(t)+1]
					}[mission]
					for key in script:game.command("ink24_"+key)
					game.command("ink24_"+("a" if (mission+job)%2==0 else "b"))
					actions+=script.size()+1
				if game.page=="trail_ford25":
					var key:String={16:"mark",17:"witness",18:"letter_b",19:"defend"}[mission]
					if mission==19 and guard_run:
						game.command("ford25_arm")
						t.ford.tick(t,.8)
						game.command("ford25_parry")
						game.command("ford25_a")
					else:
						game.command("ford25_"+key)
						game.command("ford25_"+("a" if (mission+job)%2==0 else "b"))
					actions+=2
				if game.page==t.house.PAGE:
					if mission==21:
						for i in 2:game.command("house26_a")
					if mission<=22:game.command("house26_a")
					game.command("house26_"+("b" if mission<=22 or (mission+job)%2!=0 else "a"))
					actions+=1
				if game.page==t.name27.PAGE:
					if mission==34 and not "empty" in OS.get_cmdline_user_args():
						for i in 7:game.command("name27_call%d"%i)
					game.command("name27_inspect")
					game.command("name27_"+("a" if (mission+job)%2==0 else "b"))
					if mission==35:game.command("name27_signed")
				if game.page=="trail_case":
					var pick:int=forge_choice if mission==t.forge32.LAST and forge_choice>=0 else (mission+job)%2
					if mission==t.frost32.LAST and frost_choice>=0:pick=frost_choice
					game.command("trail_decide"+str(pick))
				tick+=1
				if tick%240==0:await process_frame
			if game.page=="dead" or tick>=max_frames or t.step!=part+1:
				print("FAIL quest ",mission+1," part ",part+1," ",t.kind," hp ",game.hp," page ",game.page," p ",game.xz(game.hero.position)," target ",t.next_goal()," alive ",game.alive_count()," tick ",tick)
				quit(1)
				return
			count+=1
			splits.append(snappedf((frames-start_frames)*HZ,.01))
			await process_frame
		if t.has_seal() and game.page!="trail_lock":
			print("FAIL lock")
			quit(1)
			return
		var commands=(t.lock.solution_commands() if solved else ["lock_skip","lock_confirm"]) if t.has_seal() else []
		for cmd in commands:
			game.command(cmd)
			actions+=1
		if game.page!="trail_reward" or (t.has_seal() and t.skipped==solved):
			print("FAIL claim ",game.page," ",commands)
			quit(1)
			return
		game.command("trail_claim")
		if game.page=="trail_council":
			var options:Array=t.name27.council_modes(t)
			game.command("trail_verdict"+str(1 if 1 in options else options[0]))
			print("CHARTER ",t.name27.charter," witnesses ",t.name27.heard," · ",t.name27.agreement(t))
		print("%02d  %-25s  %6.2f s  total %7.2f s  hp %d  kills %3d  split "%[mission+1,t.Story.JOURNEYS[mission].name,(frames-initial)*HZ,frames*HZ,game.hp,t.kills],splits)
		await process_frame
	print("Seconds by phase, hostile ",fighting*HZ," traverse ",moving*HZ," transition ",transitions*HZ," total without transitions ",(moving+fighting)*HZ)
	print("DONE ",game.page," encounters ",count," wins ",t.index," puzzles ",t.solved," inputs ",actions," kills ",t.kills," simulation ",frames*HZ," s = ",floori(frames*HZ/60)," min ",snappedf(fmod(frames*HZ,60.),.01)," s  diff ",absf(t.seconds-frames*HZ))
	var journey_complete:bool=game.page=="trail_final"
	var aftermath:=true
	if route==0 and ("guard" in args or "empty" in args):
		aftermath=t.name27.charter==(1 if guard_run else 3) and (t.name27.heard&4!=0 if guard_run else t.name27.heard==0)
		game.town.go_home()
		game.watch.streets.tick(game.watch,.1)
		var city:Node3D=game.watch.streets.root.get_node_or_null("NewCharter")
		aftermath=aftermath and city!=null and city.get_meta("contract")==("Второй ключ" if guard_run else "Сигналы без голоса")
		check_city(aftermath,city,guard_run)
	var party_ok:bool=t.company.party==[1,2] and t.company.tactics.order==2 if fellowship else t.company.party.is_empty()
	if not party_ok:print("FAIL final party ",t.company.party)
	var forge_ok:=true
	if route==2 and forge_choice>=0:
		var saved:=ConfigFile.new()
		var load_ok:=saved.load(game.save_path)==OK
		var copied=game.profiles.transfer.decode(game.profiles.transfer.encode(saved)) if load_ok else null
		var memory=preload("res://chronicle/forge32.gd").new()
		if copied!=null:memory.read_save(copied)
		var supply:int=game.realm.supply(t.forge32.REGION)
		forge_ok=t.forge32.outcome==forge_choice and memory.outcome==forge_choice and not memory.pending
		forge_ok=forge_ok and supply==[-2,-1,2][forge_choice] and game.realm.fee(t.forge32.REGION)==[16,8,-6][forge_choice]
		forge_ok=forge_ok and game.politics.rumor(t.forge32.REGION)==t.forge32.afterward()
		forge_ok=forge_ok and t.forge32.wall_bonus(t.forge32.REGION)==[-18.,0.,18.][forge_choice]
		if not forge_ok:print("FAIL forge ",t.forge32.outcome," transfer ",memory.outcome," supply ",supply)
	var frost_ok:=true
	if route==3 and frost_choice>=0:
		var saved:=ConfigFile.new()
		var load_ok:=saved.load(game.save_path)==OK
		var copied=game.profiles.transfer.decode(game.profiles.transfer.encode(saved)) if load_ok else null
		var memory=preload("res://chronicle/frost32.gd").new()
		if copied!=null:memory.read_save(copied)
		frost_ok=t.frost32.outcome==frost_choice and memory.outcome==frost_choice and not memory.pending
		frost_ok=frost_ok and (t.kills==final_kills if frost_choice==1 else t.kills>final_kills)
		frost_ok=frost_ok and memory.combo==t.frost32.combo and game.politics.rumor(t.frost32.REGION)==t.frost32.afterward()
		if not frost_ok:print("FAIL frost ",t.frost32.outcome," transfer ",memory.outcome," kills ",t.kills-final_kills)
	var films_ok:=route==0 or memory_films==4
	if not films_ok:print("FAIL films ",memory_films)
	var ok:bool=films_ok and frost_ok and forge_ok and journey_complete and aftermath and party_ok and count==scheduled and t.index==t.limit() and t.solved==(seals if solved else 0) and absf(t.seconds-frames*HZ)<.001
	game.queue_free()
	await process_frame
	quit(0 if ok else 1)

func drive(t):
	var p:Vector2=game.xz(game.hero.position)
	var foe=game.nearest(100.)
	game.attack_held=false
	game.move_dir=Vector2.ZERO
	if foe==null or t.kind=="escape":
		if not t.done:
			var point:Vector2=t.next_goal()
			# A held stick can stay pinned against a barricade. After half a
			# second without progress, tap the objective like a player. The
			# normal guided walk handles the obstruction and stops on arrival.
			if t.guided:return
			if p.distance_to(walk_anchor)>.25:
				walk_anchor=p
				blocked_for=0.
			else:blocked_for+=HZ
			if blocked_for>=.5 and t.may_walk() and p.distance_to(point)>2.:
				print("TRAIL_PIN ",t.index+1,".",t.step+1," ",p," → ",point)
				game.command("trail_pin")
				blocked_for=0.
				return
			if p.distance_to(point)>.09:game.move_dir=p.direction_to(point)
			if sprint and t.convoy==null and p.distance_to(point)>3.15:game.action(2,game.move_dir)
		return
	var q:Vector2=game.xz(foe.node.position)
	var d:=p.direction_to(q)
	var dist:=p.distance_to(q)
	if dist>(4.5 if job==1 else 1.36):game.move_dir=game.direction_to(p,q)
	if sprint:
		# The close-range fighter rolls into contact. A ranged attack can be
		# held while moving towards a pickup without rotating automatically.
		if dist>5.1 and job!=1:game.action(2,d)
		if job==1 and dist<6.4 and t.convoy==null and t.completed<t.points.size():
			var target:Vector2=t.next_goal()
			game.move_dir=p.direction_to(target) if p.distance_to(target)>1.1 else Vector2.ZERO
	if dist<=(7. if job==1 else 1.96):
		game.attack_held=true
		game.hud.auto_dir=d
		if game.history.size()>=2:game.action(3,d)
	if dist<4.2 and dist>1.:game.action(5,d)
	if game.hp<game.max_hp*.55:game.action(4)
	if foe.wind>0 and foe.wind<foe.duration*.46:
		if foe.style in ["sigil","smash"] and dist<4.4:game.action(2,-d)
		if foe.style=="cleave" and dist<2.1:game.action(1,d)


func check_city(passed:bool,city,with_guard:bool):
	print("AFTERMATH ",passed," ",city.get_meta("contract","") if city!=null else "no contract"," guard ",with_guard)
