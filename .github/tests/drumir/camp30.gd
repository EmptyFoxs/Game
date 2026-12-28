extends "wander28.gd"

# Only the earlier chapters and equipment are staged. Camp, departure,
# return to the meeting place and recruitment use the regular controls.
const MISSING=[2,1,-1]
const GROUPS=[[1],[2],[1,2]]
var supplies:=[]

func check_items():
	verify(g.gear.materials==supplies and g.gear.pearls==2,"supplies and pearls")
	verify(g.gear.owns(0,1) and g.gear.worn[0]==1,"equipped weapon retained")
	verify(g.trail.company.requests==[0,3,1,0,0],"both personal quests retained")
	verify(g.trail.choice(5)==1 and g.trail.progress(0)==12,"story retained")

func check_result(choice:int):
	var c=g.trail.company
	verify(c.embers.verdict==choice and c.embers.absent==MISSING[choice],"camp choice "+str(choice))
	verify(c.party==GROUPS[choice],"only the scout leaves "+str(c.party))
	check_items()

func check_autosave(choice:int):
	# Inspect the decision before transfer_back() explicitly saves the game.
	var cfg:=ConfigFile.new()
	verify(cfg.load(path)==OK,"decision stored immediately")
	var copy=g.trail.company.get_script().new()
	copy.read_save(cfg)
	verify(copy.embers.verdict==choice and copy.party==GROUPS[choice],"decision in autosave")
	cfg.set_value("chronicle","companion_0",1)
	cfg.set_value("chronicle","companion_1",2)
	cfg.set_value("chronicle","returned30",true)
	copy.read_save(cfg)
	verify(copy.embers.absent==MISSING[choice] and copy.party==GROUPS[choice],"stale slot cannot recall scout")
	cfg.erase_section_key("chronicle","waning30")
	cfg.erase_section_key("chronicle","returned30")
	var tr=Transfer.new()
	var legacy=tr.decode(tr.encode(cfg))
	verify(legacy!=null,"previous DR28 accepted")
	if legacy==null:return
	copy.read_save(legacy)
	verify(copy.embers.verdict==-1 and copy.embers.absent==-1,"old profile has not chosen")
	verify(copy.party==[1,2] and copy.requests==[0,3,1,0,0],"old promises and party restored")

func camp_at(id:int):
	verify(w.pos().distance_to(a.POINTS[id])<5.,"walked to camp "+str(id))
	await press("world_map")
	await press("wander28_open")
	await press("wander28_fire")
	verify(g.page=="wander28" and a.scene==3 and is_instance_valid(a.fire),"lit camp "+str(id))

func recruitment(id:int,allowed:bool):
	var c=g.trail.company
	var pos:Vector2=w.pos()
	g.command("trail_map")
	await press("company23")
	await press("company23_view"+str(id))
	verify(c.selected==id and c.unlocked(g.trail,id),"known companion in roster")
	var cmd:="company23_add"+str(id)
	if allowed:
		verify(not c.has(id),"reconciliation lets the player decide whom to take")
		await press(cmd)
		verify(c.has(1) and c.has(2) and c.party.size()==2,"both can travel together")
	else:
		# An old touch must also be rejected by the command handler.
		await process_frame
		verify(not g.hud.zones.has(cmd),"no recruit button during solo search")
		g.command(cmd)
		verify(not c.has(id) and c.party.size()==1,"no remote recruitment")
	await press("company23_back")
	g.command("trail_back")
	verify(w.active and g.page=="" and w.pos()==pos,"roster closed in place")
	check_items()

func dispute(choice:int):
	g.draft.preset()
	g.command("enter")
	g.muted=true
	await press("world_open")
	tick(5)
	await approach(0)
	await press("wander28_back")
	await approach(1)
	await press("wander28_back")
	verify(a.clues==3,"visited oar and toll booth")
	g.trail.index=12
	g.trail.decisions[5]=1
	g.trail.company.party=[1,2]
	g.trail.company.requests[1]=3
	g.trail.company.requests[2]=1
	g.gear.made[0]=1
	g.gear.worn[0]=1
	g.gear.add_pearl(2)
	supplies=g.gear.materials.duplicate()
	await camp_at(1)
	if not failures.is_empty():return
	var here:Vector2=w.pos()
	await press("wander28_debate")
	g.command("wander28_fate2")
	verify(g.trail.company.embers.verdict==-1,"cannot bypass debate")
	await press("wander28_fireline0")
	await press("wander28_fireline1")
	await process_frame
	for i in 3:verify(g.hud.zones.has("wander28_fate"+str(i)),"choice available "+str(i))
	if not failures.is_empty():return
	await press("wander28_fate"+str(choice))
	verify(g.page=="wander28" and a.scene==3 and is_instance_valid(a.fire) and w.pos()==here,"back by the fire")
	verify(a.companion in GROUPS[choice],"camp speaker stays")
	g.command("wander28_fate"+str((choice+1)%3))
	check_result(choice)
	check_autosave(choice)
	await press("wander28_talk")
	verify(a.companion in GROUPS[choice] and not a.note.is_empty(),"remaining companion answers")
	for i in 3:verify(not g.hud.zones.has("wander28_fate"+str(i)),"no repeated decision")
	await press("wander28_back")
	await transfer_back()
	check_result(choice)
	if not failures.is_empty():return
	if choice==2:
		await camp_at(1)
		await press("wander28_debate")
		await process_frame
		verify(not g.hud.zones.has("wander28_fireline0") and not g.hud.zones.has("wander28_rejoin"),"memory only")
		g.command("wander28_fate1")
		check_result(choice)
		await press("wander28_back")
		await press("wander28_back")
		return
	var id:int=MISSING[choice]
	await recruitment(id,false)
	if choice==1:
		await camp_at(1)
		await press("wander28_debate")
		await process_frame
		verify(not g.hud.zones.has("wander28_rejoin"),"Mel cannot return by the toll booth")
		g.command("wander28_rejoin")
		check_result(choice)
		await press("wander28_back")
		await press("wander28_back")
		await approach(0)
		await press("wander28_back")
	await camp_at(1-choice)
	if not failures.is_empty():return
	here=w.pos()
	await press("wander28_debate")
	await press("wander28_rejoin")
	verify(w.pos()==here and g.trail.company.embers.absent==-1,"reconciled on site")
	verify(g.trail.company.embers.verdict==choice,"reconciliation preserves the decision")
	await press("wander28_back")
	await recruitment(id,true)
	await transfer_back()
	var c=g.trail.company
	verify(c.embers.absent==-1 and c.embers.verdict==choice,"reconciliation saved")
	verify(c.party.size()==2 and c.has(1) and c.has(2),"both present after transfer")
	check_items()

func run():
	for choice in 3:
		root.size=Vector2i(2400,1080) if choice==1 else Vector2i(1280,720)
		path="user://camp30_%d_%d.cfg"%[choice,Time.get_ticks_usec()]
		await start()
		await dispute(choice)
		await finish()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		if not failures.is_empty():break
	print("CAMP30 ",checks," checks, ",steps," ticks, failures ",failures)
	quit(int(not failures.is_empty()))
