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
	g.queue_free()
	await frame()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(savefile))
	print("ARSENAL31 ",count," checks, ",failed," failures")
	quit(int(failed>0))
