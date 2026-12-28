extends "camp30.gd"

const STARTED=[1,3,4,5,2]
const ROUTE_STOP=[0,2,0]
var expected_party:=[]
var original_trust:int
var expected_pearls:=2
var trust_member:int

func camp_here():
	await press("world_map")
	await press("wander28_open")
	await press("wander28_fire")
	verify(a.scene==3 and is_instance_valid(a.fire),"road camp "+str(w.pos())+" "+a.note)

func clear_pursuit():
	for frame in 600:
		if not w.danger() or g.hp<=0:break
		var threat:Dictionary={}
		var nearest:=144.
		for foe in g.foes:
			var distance:float=w.pos().distance_squared_to(g.xz(foe.node.position))
			if not foe.dead and foe.active and distance<nearest:
				nearest=distance
				threat=foe
		if not threat.is_empty() and frame%30==0:
			g.action(0,w.pos().direction_to(g.xz(threat.node.position)))
		if g.hp<g.max_hp*.5 and g.potions>0:g.command("potion")
		tick(1)
	tick(40)
	verify(not w.danger() and g.hp>0,"road past pursuers is safe")

func possessions():
	verify(g.trail.company.party==expected_party and g.trail.company.requests==STARTED,"party and previous promises")
	verify(g.gear.materials==supplies and g.gear.worn[0]==1 and g.gear.pearls==expected_pearls,"gear and materials "+str(g.gear.materials)+" vs "+str(supplies)+" worn "+str(g.gear.worn)+" pearls "+str(g.gear.pearls))
	verify(g.trail.company.embers.verdict==2 and g.trail.choice(5)==1,"previous scene and Mel's voice")

func autosave(way:int,phase:int):
	var cfg:=ConfigFile.new()
	verify(cfg.load(path)==OK,"read autosave")
	verify(cfg.get_value("chronicle","mercy30_route")==way,"route immediately saved")
	verify(cfg.get_value("chronicle","mercy30_chapter")==phase,"chapter immediately saved")
	if phase==1:
		var tr=Transfer.new()
		var ledger=g.trail.company.get_script().new()
		for invalid in [true,-1,3]:
			cfg.set_value("chronicle","mercy30_route",invalid)
			var copy=tr.decode(tr.encode(cfg))
			verify(copy!=null,"old transport remains usable")
			ledger.read_save(copy)
			verify(ledger.mercy.chapter==0 and ledger.mercy.route==-1,"corrupt route ignored")
		cfg.erase_section_key("chronicle","mercy30_route")
		cfg.erase_section_key("chronicle","mercy30_chapter")
		ledger.read_save(cfg)
		verify(ledger.mercy.chapter==0 and ledger.party==expected_party and ledger.requests==STARTED,"older DR28 has no new decision")

func medicine(way:int):
	g.draft.preset()
	g.command("enter")
	g.muted=true
	await press("world_open")
	tick(5)
	await approach(0)
	await press("wander28_back")
	await approach(1)
	await press("wander28_back")
	g.trail.index=12
	g.trail.decisions[5]=1
	var c=g.trail.company
	expected_party=[3,2] if way==2 else []
	c.party=expected_party.duplicate()
	c.requests=STARTED.duplicate()
	c.embers.verdict=2
	g.gear.made[0]=1
	g.gear.worn[0]=1
	g.gear.add_pearl(2)
	expected_pearls=g.gear.pearls
	supplies=g.gear.materials.duplicate()
	trust_member=3 if way==2 else 2
	original_trust=c.trust(g.trail,trust_member)
	await camp_at(1)
	await press("wander28_mercy")
	verify(c.mercy.speaker==(3 if way==2 else -1),"companion or solitary account")
	if way==2:verify(c.embers.cast.members.has(3),"priest staged at camp")
	g.command("wander28_debate")
	g.command("wander28_mercy_route"+str(way))
	verify(c.embers.beat==-1 and c.mercy.chapter==0,"cannot overlap the quarrel or skip the scene")
	await press("wander28_mercy_line0")
	await press("wander28_mercy_line1")
	await process_frame
	verify(g.hud.zones.has("wander28_mercy_route2")== (way==2),"priest-only option")
	if way!=2:
		g.command("wander28_mercy_route2")
		verify(c.mercy.chapter==0,"solitary hero cannot divide the dose")
	await press("wander28_mercy_route"+str(way))
	verify(c.mercy.beat==-1 and c.embers.cast.members.is_empty(),"cast dismissed")
	autosave(way,1)
	await press("wander28_mercy")
	await process_frame
	verify(not g.hud.zones.has("wander28_mercy_next1"),"only a destination hint at wrong hearth")
	g.command("wander28_mercy_next1")
	verify(c.mercy.chapter==1,"cannot deliver remotely")
	await press("wander28_back")
	await press("wander28_back")
	await transfer_back()
	if not failures.is_empty():return
	c=g.trail.company
	verify(c.mercy.chapter==1 and c.mercy.route==way,"decision across DR28")
	possessions()
	await approach(ROUTE_STOP[way])
	await press("wander28_back")
	if way==1:
		clear_pursuit()
		for i in supplies.size():
			verify(g.gear.materials[i]>=supplies[i],"pursuit did not consume supplies")
		verify(g.gear.pearls>=expected_pearls,"pursuit did not consume pearls")
		expected_pearls=g.gear.pearls
		supplies=g.gear.materials.duplicate()
	await camp_here()
	if not failures.is_empty():return
	await press("wander28_mercy")
	await press("wander28_mercy_next1")
	autosave(way,2)
	g.command("wander28_mercy_next1")
	verify(c.mercy.chapter==2,"delivery cannot be repeated")
	await press("wander28_back")
	await transfer_back()
	if not failures.is_empty():return
	c=g.trail.company
	await approach(1)
	await press("wander28_back")
	await camp_at(1)
	await press("wander28_mercy")
	await press("wander28_mercy_next2")
	autosave(way,3)
	verify(c.trust(g.trail,trust_member)==mini(4,original_trust+int(way!=1)),"appropriate bond from the ending")
	await press("wander28_mercy")
	await process_frame
	verify(not g.hud.zones.has("wander28_mercy_next2") and c.mercy.chapter==3,"final record is read-only")
	await press("wander28_back")
	await press("wander28_debate")
	verify(c.embers.beat==0 and c.mercy.beat==-1,"previous scene remains available")
	await press("wander28_back")
	await press("wander28_back")
	await transfer_back()
	verify(g.trail.company.mercy.chapter==3 and g.trail.company.mercy.route==way,"ending after reload")
	possessions()

func run():
	for way in 3:
		root.size=[Vector2i(640,360),Vector2i(800,360),Vector2i(2400,1080)][way]
		path="user://mercy30_%d_%d.cfg"%[way,Time.get_ticks_usec()]
		await start()
		await medicine(way)
		await finish()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		if not failures.is_empty():break
	print("MERCY30 ",checks," checks, ",steps," ticks, failures ",failures)
	quit(int(not failures.is_empty()))
