extends "lands21.gd"
const Transfer=preload("res://profiles/transfer.gd")

func prepare_town():
	g.command("enter")
	g.town.data.silver=200
	g.gear.materials.fill(12)
	c.open()
	await tap("pol_tab_2")
	await tap("pol_found")
	await tap("pol_create")
	await tap("pol_create")
	check(c.member==c.CUSTOM,"founded the clan through the council")
	# Stage a region just won in a siege. Local construction and supply use touch controls.
	c.siege_result(0,true,false)
	check(c.owner(0)==c.CUSTOM,"owns the region")
	c.damage[0]=0
	c.guard[0]=3
	open()
	await tap("land:build")
	check(s.towns.has(0),"chartered settlement")
	await tap("land:tab1")

func persistence():
	var cfg:=ConfigFile.new()
	check(cfg.load(savefile)==OK,"shipment persisted immediately")
	var tr=Transfer.new()
	var copy=tr.decode(tr.encode(cfg))
	check(copy!=null,"DR28 carries the arsenal")
	if copy==null:return
	c.read_save(copy)
	s.read_save(copy)
	check(c.arsenal.arms(0)==6 and c.arsenal.active(c,0) and c.owner(0)==c.CUSTOM,"ownership and arsenal restore")
	check(s.towns.has(0) and s.towns[0].food==6 and c.guard[0]==3,"existing granary and garrison restore")
	var valid=c.arsenal.stores.duplicate()
	copy.set_value("council","arsenal31",{0:7,1:2,999:4})
	c.read_save(copy)
	check(c.arsenal.stores.is_empty(),"invalid values and foreign stores ignored")
	copy.erase_section_key("council","arsenal31")
	c.read_save(copy)
	check(c.arsenal.stores.is_empty() and c.owner(0)==c.CUSTOM,"older profile keeps its town and old rules")
	copy.set_value("council","arsenal31",valid)
	c.read_save(copy)

func relief_convoy():
	var destination:=1
	var origin_owner:int=c.owner(0)
	c.owners[destination]=c.CUSTOM
	c.damage[destination]=0
	c.guard[destination]=3
	s.towns[destination]={"rank":[1,0,0],"homes":8,"food":0,"cash":0,"law":0,"lock":false}
	c.arsenal.stores[destination]=2
	s.towns[0].food=12
	var hungry_power:int=c.power(destination)
	var hungry_tariff:int=c.tariff(destination)
	await tap("land:tab2")
	await tap("land:hungry")
	check(s.dest==destination,"find the hungry chartered garrison")
	await tap("land:garrison")
	check(s.trip.has("owners") and s.towns[0].food==7,"five rations reserved at dispatch")
	g.command("land:garrison")
	check(s.towns[0].food==7,"repeat tap cannot send a second supply convoy")
	if s.trip.is_empty():return
	var cfg:=ConfigFile.new()
	check(cfg.load(savefile)==OK,"military convoy checkpoint saved")
	var tr=Transfer.new()
	var copy=tr.decode(tr.encode(cfg))
	check(copy!=null,"DR28 carries military convoy")
	if copy==null:return
	s.read_save(copy)
	check(s.trip.get("owners")==[origin_owner,c.CUSTOM] and s.towns[0].food==7,"cargo and parties restore")
	if s.trip.is_empty():return
	# Test the last second separately from the settlement's periodic harvest.
	s.trip.left=1
	s.elapsed=0.
	c.danger[destination]=2
	g.realm._shift(destination,-2)
	g.panel("")
	s.tick(1.)
	check(s.trip.get("left",-1)==0 and s.towns[destination].food==0,"blockade leaves paid cargo waiting")
	open()
	await tap("land:tab2")
	check(not s.convoy_blockade().is_empty(),"blocked road has a visible cause")
	var restores_before:int=g.realm.supply(destination)
	c.danger[destination]=0
	g.panel("")
	s.tick(1.)
	check(s.trip.is_empty() and s.towns[destination].food==5,"safe road delivers the full load")
	check(g.realm.supply(destination)==restores_before+1,"delivery relieves the market supply offset")
	check(c.power(destination)==hungry_power+2 and c.tariff(destination)==hungry_tariff-2,"rations restore service and prices")
	var arrived:=ConfigFile.new()
	check(arrived.load(savefile)==OK and not arrived.has_section_key("council","trip21"),"delivery persists without duplicating cargo")
	open()
	await tap("land:tab2")
	await tap("land:hungry")
	await tap("land:garrison")
	check(s.towns[0].food==2,"second load debited")
	c.owners[destination]=c.INITIAL[destination]
	g.panel("")
	s.tick(1.)
	check(s.trip.is_empty() and s.towns[0].food==6 and s.towns[destination].food==5,"captured town receives nothing and source recovers four rations")
	c.owners[destination]=c.CUSTOM
	open()
	await tap("land:tab2")
	await tap("land:hungry")
	await tap("land:garrison")
	await tap("land:recall")
	await tap("land:recall")
	check(s.trip.is_empty() and s.towns[0].food==5,"recall spends one ration and restores four")
	s.towns.erase(destination)
	c.arsenal.stores.erase(destination)
	c.owners[destination]=c.INITIAL[destination]
	c.danger[destination]=0

func local_service():
	s.towns[0].food=8
	s.towns[0].rank=[1,1,0]
	c.guard[0]=2
	var old_power:int=c.power(0)
	var old_duty:int=s.duty(0)
	var old_time:int=s.price(0,0)[3]
	var old_delta:int=s.delta(0)
	var purse:int=g.town.data.silver
	for size in [Vector2i(640,360),Vector2i(800,360),Vector2i(2400,1080)]:
		root.size=size
		await tap("land:tab4")
	await tap("land:hire0")
	check(g.town.data.silver==purse-s.SIGNING_PAY and s.roster(0)==[1,0,0,0],"named resident hired once")
	g.command("land:hire0")
	check(g.town.data.silver==purse-s.SIGNING_PAY,"repeat enroll is free")
	await tap("land:serve00")
	check(s.error and s.roster(0)[0]==s.IDLE,"guard needs the bastion")
	await tap("land:tab0")
	await tap("land:site2")
	await tap("land:build")
	play(31.)
	check(s.rank(0,2)==1,"real bastion construction opens guard duty")
	await tap("land:tab4")
	await tap("land:serve00")
	await tap("land:hire1")
	await tap("land:serve11")
	await tap("land:hire2")
	await tap("land:serve22")
	check(s.roster(0)==[2,3,4,0],"three different postings")
	check(c.power(0)==old_power+1 and s.delta(0)==old_delta-1,"guard service spends food")
	check(s.duty(0)==old_duty-1 and s.price(0,0)[3]==old_time-10,"trade and craft benefits")
	await tap("land:serve20")
	check(s.error and s.roster(0)==[2,3,4,0],"one resident per posting")
	await tap("land:next")
	g.command("land:hire3")
	check(s.error and not s.workers.has(1),"cannot hire residents from a remote panel")
	await tap("land:here")
	var cfg:=ConfigFile.new()
	check(cfg.load(savefile)==OK,"resident roster saved at assignment")
	var tr=Transfer.new()
	var copy=tr.decode(tr.encode(cfg))
	check(copy!=null,"DR28 carries roster")
	if copy!=null:
		s.read_save(copy)
		check(s.roster(0)==[2,3,4,0],"assigned and unlisted residents survive import")
	s.towns[0].food=2
	check(not s.on_duty(0,0) and not s.on_duty(0,1) and not s.on_duty(0,2),"hungry residents pause duties")
	s.towns[0].food=8
	var saved_roster:Array=s.roster(0).duplicate()
	c.siege_result(0,false,true)
	check(s.roster(0)==[1,1,1,0] and not s.on_duty(0,0),"captured town moves recruits to reserve")
	check(g.residents.People.who(0)==s.resident(0,0) and saved_roster[0]==2,"original resident remains available")
	check(s.resistance(0)==s.CELL_HIDDEN,"occupation opens resistance")
	await tap("land:tab4")
	var fee:int=g.town.data.silver
	await tap("land:cell_gate")
	check(s.resistance(0)==s.CELL_GATE and g.town.data.silver==fee-8,"hire a messenger in the occupied town")
	g.command("land:cell_gate")
	check(g.town.data.silver==fee-8,"choice cannot be purchased twice")
	g.panel("")
	g.start_siege(0,false)
	await frame()
	check(g.siege.active and is_equal_approx(g.siege.gate_max-g.siege.gate_hp,24.),"resistance weakens the siege gate")
	if not g.siege.active:return
	g.siege.finish(true)
	await frame()
	check(c.owner(0)==c.CUSTOM and s.resistance(0)==0 and not s.cells.has(0),"liberation restores own banner and clears cell")
	check(s.roster(0)==[1,1,1,0] and g.residents.trust.size()>=4,"previous residents remain after liberation")

func arm_engine(tower:bool):
	open()
	s.towns[0].food=12
	c.arsenal.stores[0]=6
	c.influence[c.CUSTOM]=10
	await tap("land:tab4")
	if s.roster(0)[1]!=3:await tap("land:serve11")
	await tap("land:tab3")
	if not s.engineering:await tap("land:machines")
	if tower:await tap("land:plan4")
	await tap("land:recruit")
	var planned:int=s.TOWER if tower else s.CATAPULT
	check(s.order.get("id")==planned and c.arsenal.arms(0)==4 and s.towns[0].food==8,"engineering consumes rations and weaponry")
	g.panel("")
	g.start_siege(1,false)
	await frame()
	var fight=g.siege
	check(fight.active and s.order.is_empty(),"assault deploys the chosen machine")
	if not fight.active:return
	var command:="siege_reserve21" if tower else "siege_engine"
	var gate:float=fight.gate_hp
	var squad:int=fight.squad.size()
	check(is_instance_valid(fight.fort.siege_tower) if tower else fight.catapult,"selected engine is visible in battlefield")
	g.command(command)
	for n in 330:
		g.step(1./30.)
		if n%10==1:g.command(command)
		if tower and fight.squad.size()>squad:break
		if not tower and fight.gate_hp<gate:break
	check(fight.squad.size()>squad and fight.gate_hp<=gate-36. if tower else fight.gate_hp<=gate-94.,"use the siege engine after walking to it")
	if fight.active and not fight._ended:fight.finish(false)
	await frame()
	g.locals.enter(0,"city",0,"castle")
	await frame()

func treaty_rupture():
	var city:=1
	var faction:int=c.owner(city)
	c.treaties[faction]=1
	c.respect[faction]=-1
	var before:int=g.realm.supply(city)
	check(c.rumor(city).contains("разорвать союз"),"warn about failing pact")
	c._relation(faction,-2)
	check(c.treaties[faction]==-1 and g.realm.supply(city)==maxi(-3,before-1),"betrayal blocks allied trade")

func run():
	root.size=Vector2i(640,360)
	g=load("res://world.tscn").instantiate()
	g.save_path=savefile
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	await frame()
	c=g.politics
	s=g.lands21
	await prepare_town()
	if failed>0:
		quit(1)
		return
	var old_power:int=c.power(0)
	var old_tariff:int=c.tariff(0)
	var old_delta:int=s.delta(0)
	var ore:int=g.gear.stock(0)
	g.gear.materials[0]=1
	await tap("land:arms")
	check(s.error and c.arsenal.stores.is_empty() and g.gear.stock(0)==1,"insufficient ore")
	g.gear.materials[0]=ore
	for j in 3:
		root.size=[Vector2i(640,360),Vector2i(800,360),Vector2i(2400,1080)][j]
		await tap("land:arms")
		check(c.arsenal.arms(0)==2*(j+1) and g.gear.stock(0)==ore-2*(j+1),"one local shipment")
	g.command("land:arms")
	check(g.gear.stock(0)==ore-6 and c.arsenal.arms(0)==6,"full arsenal cannot spend ore")
	check(c.power(0)==old_power+1 and s.delta(0)==old_delta-2,"armed ranks and shared upkeep")
	g.command("land:next")
	g.command("land:arms")
	check(c.arsenal.stores=={0:6} and g.gear.stock(0)==ore-6,"remote action rejected")
	await tap("land:here")
	persistence()
	await relief_convoy()
	s.towns[0].food=8
	check(c.tariff(0)==old_tariff-1,"supplied market discount")
	s.towns[0].food=2
	check(c.tariff(0)==old_tariff+1 and c.power(0)==old_power,"shortage affects market and ranks")
	s.towns[0].food=0
	check(c.power(0)==old_power-1,"hungry garrison")
	s.towns[0].food=8
	g.panel("")
	g.start_siege(0,true)
	await frame()
	check(g.siege.active and g.siege.defending,"entered playable defense")
	if g.siege.active:
		var extra:=18. if g.siege.fort.style in ["keep","clock","ice"] else 0.
		var expected:float=111.+16.*c.power(0)+extra+s.walls(0)+18.
		if g.domain.home==0:expected+=30.*g.domain.ranks[0]
		check(is_equal_approx(g.siege.gate_max,expected),"stock supports the gate")
		check(c.arsenal.arms(0)==6,"entering battle has no charge")
		g.siege.finish(true)
		await frame()
		check(c.owner(0)==c.CUSTOM and c.arsenal.arms(0)==5,"weapons spent once upon victory")
		check(s.towns[0].food==8,"ration charge followed by original replenishment")
		c.siege_result(0,false,true)
		check(c.owner(0)!=c.CUSTOM and not c.arsenal.stores.has(0),"loss of the town clears the store")
		c.siege_result(0,true,false)
		c.damage[0]=0
		open()
		await local_service()
		if g.locals.kind=="city" and c.owner(0)==c.CUSTOM:
			await arm_engine(false)
			await arm_engine(true)
			treaty_rupture()
	g.queue_free()
	await frame()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(savefile))
	print("ARSENAL31 ",count," checks, ",failed," failures")
	quit(int(failed>0))
