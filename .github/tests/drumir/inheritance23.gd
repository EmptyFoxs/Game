extends SceneTree
## At the doors of the throne room, reload the hero through the actual
## transfer format. Include old saves and unopened mail as distinct states.
var failures:=0
var checks:=0
func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")
func check(ok:bool, label:String):
	checks+=1
	if ok:return
	failures+=1
	if failures<10:printerr("FAIL ",label)
func run():
	var g=load("res://world.tscn").instantiate()
	g.save_path="user://inherit23-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.sound.set_enabled(false)
	g.set_process(false)
	g.set_physics_process(false)
	g.draft.preset()
	g.command("enter")
	var t=g.trail
	var codec=g.profiles.transfer
	var histories:={}
	var road=g.wild.wander
	for watch in [-1,0,1,2]:
		for post in range(-1,16):
			for companion in [false,true]:
				t.fresh()
				t.index=12
				if watch>=0:
					for i in 12:t.decisions[i]=i%2
					t.living.oath=1 if watch==2 else 2
					t.decisions[10]=1 if watch==2 else 0
					t.decisions[11]=0 if watch==0 else 1
				if post>=0:
					t.letters.status.fill(3)
					for i in 4:t.letters.status[[2,5,8,9][i]]=3+((post>>i)&1)
				if companion:
					t.company.party.append(1)
					t.company.requests[1]=6
				g.save_game()
				var cfg:=ConfigFile.new()
				check(cfg.load(g.save_path)==OK,"saved")
				var restored=codec.decode(codec.encode(cfg))
				check(restored!=null,"valid hero")
				if restored==null:continue
				var copy=t.get_script().new()
				copy.read_save(restored)
				check(copy.index==12 and copy.step==0 and copy.choice(12)<0,"untouched chapter 13")
				check(copy.living.ending(copy)==watch,"guard")
				check(copy.letters.status==t.letters.status,"letters")
				check(copy.company.has(1)==companion and copy.company.trust(copy,1)==t.company.trust(t,1),"companion and trust")
				var fate="unresolved" if post<0 else copy.letters._result()[0]
				check(post<0 or fate==t.letters._result()[0],"ending")
				histories[[copy.living.ending(copy),fate,copy.company.has(1)]]=true
				var ink=copy.imprint
				check(ink.record==0 and ink.entry==0 and ink.lamp.custody==0 and not ink.identified,"unresolved petition")
				check(ink.mel(copy)==(companion and copy.company.trust(copy,1)>=2),"can ask Mel")
				check(ink.cue(copy,15)==t.imprint.cue(t,15) and ink.post(copy)==t.imprint.post(t),"guard and letter in new scenes")
				check(ink.dialogue(copy)[2][0]==("Мел" if companion else "Смотритель"),"messenger")
				var old_trust:int=copy.company.trust(copy,1)
				var holder:=1+posmod(post+1,3)
				var leaf=ink.lamp
				leaf.turn(2)
				check(leaf.examine()==1 and not leaf.give(holder),"partial seal")
				leaf.tilt()
				leaf.turn(-5)
				check(leaf.examine()==2 and not leaf.give(holder),"chalk boat")
				leaf.turn(-4)
				leaf.slide(1)
				check(leaf.examine()==4 and leaf.give(holder),"two signatures")
				for i in range(12,16):copy.decisions[i]=(post+i)&1
				ink.coin=3
				ink.stroke=posmod(post,3)
				ink.identified=ink.stroke==1
				ink.entry=watch+2
				ink.record=15
				ink.asked=posmod(post*17,256)
				copy.index=16
				copy.cinema.seen_mask=65535
				copy.write(restored)
				var played=codec.decode(codec.encode(restored))
				check(played!=null,"new save after court")
				if played==null:continue
				var after=t.get_script().new()
				after.read_save(played)
				var mem=after.imprint
				check(after.index==16 and after.decisions==copy.decisions and after.cinema.seen_mask==65535,"four decisions and cutscenes")
				check(after.company.trust(after,1)==clampi(old_trust+(-1 if holder==2 else 1),0,4),"Mel remembers the custody")
				check(mem.lamp.slot==5 and not mem.lamp.raised and mem.lamp.fragment==1 and mem.lamp.found==7,"lamp controls")
				check(mem.lamp.custody==holder and mem.lamp.returned_ticket==(holder!=1) and mem.lamp.copied==(holder==3),"holder, ticket and copy")
				check(mem.coin==3 and mem.identified==ink.identified and mem.stroke==ink.stroke,"coin and quill")
				check(mem.entry==watch+2 and mem.asked==ink.asked and mem.record==15,"entry, interviews and petition")
				check(mem.post(after)==ink.post(copy) and after.living.ending(after)==watch,"previous history unchanged")
				check(after.ford.route==0 and after.ford.bell==0 and after.ford.guard==0,"old save leaves ford open")
				check(after.ford.living_witness(after)==(holder==3 or after.choice(13)==1),"prior witness")
				for outcome in [1,2,3]:
					after.ford.sign=1
					after.ford.witness=1 if after.ford.living_witness(after) else 2
					after.ford.letter=2
					after.ford.route=outcome
					after.ford.guard=outcome
					after.ford.bell=1+posmod(outcome+post,2)
					after.cinema.seen_mask=(1<<20)-1
					after.index=20
					after.write(played)
					var updated=codec.decode(codec.encode(played))
					check(updated!=null,"ford transfer")
					if updated==null:continue
					var loaded=t.get_script().new()
					loaded.read_save(updated)
					check(loaded.ford.route==outcome and loaded.ford.guard==outcome
						and loaded.ford.bell==after.ford.bell and loaded.ford.letter==2,"ford outcomes persist")
					check(loaded.letters.status==after.letters.status and loaded.imprint.lamp.custody==holder
						and loaded.living.ending(loaded)==watch,"prior letters, proof and watch preserved")
					check(loaded.cinema.seen_mask==(1<<20)-1,"twenty scenes")
					check(loaded.house.owner==0 and loaded.house.copy==0,"old save leaves the address open")
					loaded.house.heard=3
					loaded.house.ledger=3
					loaded.house.proof=3
					loaded.house.owner=outcome
					loaded.house.lodging=1+posmod(outcome+post,2)
					loaded.house.copy=outcome%2+1
					loaded.house.entries=255
					loaded.index=28
					loaded.cinema.seen_mask=(1<<28)-1
					loaded.write(updated)
					# The lantern by the west gate and the order at the ford
					# belong to separate locations and separate save fields.
					road.result=outcome-1
					road.clues=3
					road.reunion.lit_day=2 if road.result else 0
					road.reunion.request=(1 if companion else 2) if road.result else 0
					road.reunion.tied=road.result!=0 and post>=0
					road.grotto.opened=watch>=0
					road.grotto.large=4 if watch>=0 else 3
					road.grotto.choice=outcome%2+1 if watch>=0 else 0
					road.grotto.claimed=2 if watch>=0 else -1
					road.village.evidence=3
					road.village.stitches=4
					road.village.die=3
					road.village.ending=outcome-1
					road.village.day=2 if outcome>1 else 0
					road.village.told=outcome>1 and watch>=0
					road.village.promised=(1 if companion else 2) if outcome>1 else 0
					road.village.paid=outcome>1 and post>=0
					road.village.workday=3 if road.village.paid else -1
					road.pier.repair=3 if outcome==1 else outcome-1
					road.pier.story=1 if companion else 2
					road.pier.found=post>=0
					road.pier.answer=road.pier.story if road.pier.found else 0
					road.pier.day=4 if road.pier.found else 0
					road.pier.paid=post>=0 and watch>=0
					road.write(updated)
					var house_cfg=codec.decode(codec.encode(updated))
					check(house_cfg!=null,"house transfer")
					if house_cfg==null:continue
					var household=t.get_script().new()
					household.read_save(house_cfg)
					road.read_save(house_cfg)
					check(road.pier.repair==(3 if outcome==1 else outcome-1),"landing method")
					check(road.pier.story==(1 if companion else 2) and road.pier.found==(post>=0),"letter under the nest")
					check(road.pier.answer==(road.pier.story if post>=0 else 0) and road.pier.day==(4 if post>=0 else 0),"fourth sleeve or two birds")
					check(road.pier.paid==(post>=0 and watch>=0),"sister reward")
					check(road.result==outcome-1 and road.clues==3,"western lamp retained")
					check(road.reunion.lit_day==(2 if outcome>1 else 0),"lamp day")
					check(road.reunion.request==((1 if companion else 2) if outcome>1 else 0),"arrow or knot")
					check(road.reunion.tied==(outcome>1 and post>=0),"completed return independent of mail and bridge")
					check(road.grotto.opened==(watch>=0) and road.grotto.large==(4 if watch>=0 else 3),"spillway and measures")
					check(road.grotto.choice==(outcome%2+1 if watch>=0 else 0) and road.grotto.claimed==(2 if watch>=0 else -1),"spring, daily use and independent family outcome")
					check(road.village.evidence==3 and road.village.stitches==4 and road.village.die==3,"hidden seam and mould")
					check(road.village.ending==outcome-1 and road.village.day==(2 if outcome>1 else 0),"signal above the shutter")
					check(road.village.told==(outcome>1 and watch>=0) and road.village.promised==((1 if companion else 2) if outcome>1 else 0),"news and family reply")
					check(road.village.paid==(outcome>1 and post>=0) and road.village.workday==(3 if outcome>1 and post>=0 else -1),"daily craft and family reward")
					check(household.house.owner==outcome and household.house.address()==loaded.house.address(),"house address")
					check(household.house.copy==loaded.house.copy and household.house.lodging==loaded.house.lodging,"registry and lodging")
					check(household.ford.bell==after.ford.bell and household.ford.guard==outcome and household.imprint.lamp.custody==holder,"ford inheritance")
					check(household.letters.status==after.letters.status and household.cinema.seen_mask==(1<<28)-1,"Iva separate and films retained")
	check(histories.size()==40,"4 guard states x 5 mail outcomes x 2 parties")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.queue_free()
	await process_frame
	assert_name27()
	print("INHERIT23 ",checks," checks, ",histories.size()," conditional histories, ",failures," failures")
	quit(1 if failures else 0)


func assert_name27():
	for decision in [1,3]:
		var save:=ConfigFile.new()
		save.set_value("path","quest",36)
		save.set_value("chronicle","ending",decision)
		save.set_value("chronicle","ford25_route",1 if decision==1 else 0)
		save.set_value("chronicle","ford25_bell",1 if decision==1 else 0)
		save.set_value("chronicle","name27_proof",127)
		save.set_value("chronicle","name27_signed_name",true)
		save.set_value("chronicle","name27_called",4 if decision==1 else 0)
		save.set_value("chronicle","name27_heard",4 if decision==1 else 0)
		save.set_value("chronicle","name27_charter",decision)
		var restored=load("res://chronicle/trail.gd").new()
		restored.read_save(save)
		check(restored.ending()==decision and restored.name27.charter==decision,"restored council")
		check(restored.name27.city(restored)[3]==(decision==1),"different charter in city after transfer")
		var output:=ConfigFile.new()
		restored.write(output)
		check(output.get_value("chronicle","name27_heard")==restored.name27.heard,"charter witnesses saved")
