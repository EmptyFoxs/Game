extends SceneTree

var g
var s
var c
var count:=0
var failed:=0
var savefile:="user://lands21_%d.cfg"%Time.get_ticks_usec()

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,what:String):
	count+=1
	if not ok:
		failed+=1
		if failed<20:push_error("Lands21 "+what)
func frame():
	await process_frame
	await process_frame

func tap(key:String):
	await frame()
	var h=g.hud
	check(h.zones.has(key),"missing "+key+" on "+g.page)
	if not h.zones.has(key):return
	var b:Rect2=h.zones[key]
	check(Rect2(Vector2.ZERO,h.size).encloses(b) and b.size.y>=51.,"screen "+key)
	for cmd in h.zones:
		if cmd!=key:check(not b.intersects(h.zones[cmd]),key+" overlaps "+cmd)
	for down in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.pressed=down
		e.index=0
		e.position=b.get_center()
		h._input(e)
	await frame()
func snapshot(label:String):
	var dir:=OS.get_environment("CAPTURE")
	if dir.is_empty() or DisplayServer.get_name()=="headless":return
	await frame()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(dir+"/"+label+".png")
func open():
	g.panel("pause")
	g.command("lands21")
	check(g.page=="lands21" and paused,"paused")
func play(seconds:float):
	g.panel("")
	s.tick(seconds)
	open()

func screens():
	for size in [Vector2i(1280,720),Vector2i(1600,720),Vector2i(2400,1080)]:
		root.size=size
		open()
		for n in 4:
			g.command("land:tab"+str(n))
			await frame()
			var h=g.hud
			check(h.zones.has("land:tab"+str(n)),"tab on "+str(size))
			for id in h.zones:
				var b:Rect2=h.zones[id]
				check(Rect2(Vector2.ZERO,h.size).encloses(b) and b.size.y>=51.,"screen "+id)
				for cmd in h.zones:
					if cmd!=id:check(not b.intersects(h.zones[cmd]),id+" overlaps "+cmd)
	root.size=Vector2i(1280,720)
	await frame()
func charter():
	g.panel("pause")
	await tap("lands21")
	check(s.area==0 and s.here() and s.towns.is_empty(),"fresh hero at home")
	await snapshot("lands")
	await tap("land:next")
	await tap("land:build")
	check(s.towns.is_empty() and s.error,"cannot develop distant province")
	await tap("land:pin")
	check(g.wild.waypoint==g.wild.center(1)+g.locals.DOOR,"route pin")
	await tap("land:here")
	var purse:int=g.town.data.silver
	var ore:int=g.gear.stock(0)
	var wood:int=g.gear.stock(1)
	var old:int=c.tariff(0)
	await tap("land:site0")
	await tap("land:build")
	check(s.rank(0,0)==1 and s.state(0)=="Слобода","charter")
	if not s.towns.has(0):
		print("Charter failed ",purse," ",ore," ",wood," ",s.msg)
		return
	check(g.town.data.silver==purse-6 and g.gear.stock(0)==ore-1 and g.gear.stock(1)==wood-1,"starter cost")
	check(c.tariff(0)==old-1,"market discount")
	g.command("land:build")
	check(s.works.is_empty(),"no credit")
	g.town.data.silver=1500
	g.gear.materials.fill(99)
	await tap("land:site1")
	await tap("land:build")
	s.tick(140.)
	c.tick(140.)
	check(s.elapsed==0. and s.works.get(0)==[1,30],"paused clock")
	play(29.)
	check(s.works.get(0)==[1,1],"timed build")
	var paid:int=g.town.data.silver
	g.command("land:build")
	check(g.town.data.silver==paid,"no double charge")
	g.panel("")
	for k in 60:c.tick(1./60.)
	open()
	check(s.works.is_empty() and s.rank(0,1)==1,"market complete")
	await tap("land:site2")
	await tap("land:build")
	play(30.)
	check(s.walls(0)==16 and s.used(0)==3,"bastion walls")
	g.command("land:build")
	check(s.works.is_empty(),"no spare plot")
	play(30.)
	var t:Dictionary=s.towns[0]
	check(t.homes==10 and t.food==7 and t.cash==3 and s.slots(0)==4,"harvest and growth")
	await tap("land:tab1")
	await snapshot("decrees")
	await tap("land:law1")
	check(c.tariff(0)==old+1 and s.income(0)==7,"taxes")
	await tap("land:law0")
	check(s.error and t.law==1,"one decree per period")
	paid=g.town.data.silver
	await tap("land:take")
	g.command("land:take")
	check(t.cash==0 and g.town.data.silver==paid+3,"withdraw once")
	await tap("land:food")
	check(t.food==11,"restock")
	play(90.)
	c.change_clan(c.owner(0))
	var power:int=c.power(0)
	var delta:int=s.delta(0)
	g.command("land:law2")
	check(c.power(0)==power+1 and s.delta(0)==delta-1,"militia consumes food")
	g.command("land:site1")
	g.command("land:build")
	play(45.)
	check(s.subsidy(0)==1 and s.used(0)==4,"upgraded market")
	g.command("land:site1")
	await tap("land:remove")
	await tap("land:back")
	check(s.confirm=="" and s.rank(0,1)==2 and g.page=="lands21","cancel confirmation")
	await tap("land:alliance")
	check(g.page=="politics","council shortcut")
	await tap("lands21")
	check(g.page=="lands21","council to lands")
func caravan():
	var t:Dictionary=s.towns[0]
	await tap("land:tab2")
	await tap("land:best")
	check(s.dest!=0 and not s.hostile(s.dest),"trade recommendation")
	await snapshot("caravan")
	var j:int=1
	while c.owner(j)==c.member:j+=1
	s.dest=j
	var before:int=t.food
	await tap("land:trade")
	check(not s.trip.is_empty() and t.food==before-2,"shipment")
	await tap("land:alliance")
	await snapshot("convoy-map")
	check(g.page=="politics" and c.envoy==c.owner(0),"alliance map for shipping city")
	g.menu_back()
	check(g.page=="lands21" and not s.trip.is_empty(),"return to caravan")
	g.command("land:aid")
	check(t.food==before-2,"one caravan")
	c.treaties[c.owner(j)]=-1
	play(150.)
	check(not s.trip.is_empty() and s.trip.get("left")==0,"war closes border")
	var cash:int=t.cash
	var expected:int=s.proceeds(0,j)
	c.treaties[c.owner(j)]=0
	play(1.)
	check(s.trip.is_empty() and t.cash==cash+expected and g.realm.supply(j)==1,"payment after truce")
	c.damage[j]=65
	c.danger[j]=2
	var point:int=c.influence[c.member]
	var fame:int=g.life.reputation[j]
	g.command("land:need")
	s.dest=j
	g.command("land:aid")
	play(145.)
	check(c.danger[j]==1 and c.damage[j]==55 and g.realm.supply(j)==3,"relief and repair")
	check(c.influence[c.member]==point+2 and g.life.reputation[j]==fame+1,"clan and fame")
	t.food=14
	g.command("land:trade")
	g.command("land:recall")
	g.command("land:recall")
	check(t.food==13 and s.trip.is_empty(),"recall fee")

func persist():
	await tap("land:tab3")
	await tap("land:plan0")
	await snapshot("reinforcement")
	var points:int=c.influence[c.member]
	await tap("land:recruit")
	check(c.influence[c.member]==points-1 and s.order.get("id")==0,"paid order")
	g.command("land:aid")
	s.towns[0].homes=18
	g.command("land:site0")
	g.command("land:build")
	play(5.5)
	var before:Array=[s.towns,s.works,s.order,s.trip,s.elapsed].duplicate(true)
	check(not s.trip.is_empty() and s.works.get(0)==[0,40],"caravan and work coexist")
	g.save_game()
	var file:=ConfigFile.new()
	check(file.load(savefile)==OK,"load save")
	var imported=g.profiles.transfer.decode(g.profiles.transfer.encode(file))
	check(imported!=null,"transfer")
	s.fresh()
	if imported!=null:s.read_save(imported)
	check([s.towns,s.works,s.order,s.trip,s.elapsed]==before,"transfer round trip")
	g.load_profile()
	check([s.towns,s.works,s.order,s.trip,s.elapsed]==before,"profile round trip")

func battle():
	var b=g.siege
	g.panel("")
	g.start_siege(0,true)
	check(b.active and b.reserve21==0 and s.order.is_empty(),"deployment")
	var gate:float=b.gate_hp
	g.command("siege_reserve21")
	check(b.reserve21==0,"save engineers until damage")
	b._gate_hit(80.)
	await tap("siege_reserve21")
	g.command("siege_reserve21")
	check(b.gate_hp==gate-15. and b.reserve21==-1,"repair once")
	var cash:int=s.towns[0].cash
	g.finish_siege(true)
	await frame()
	check(s.towns[0].cash==cash+6,"defense income")
	for id in [1,2,0]:
		open()
		s.towns[0].food=15
		g.command("land:plan"+str(id))
		g.command("land:recruit")
		check(s.order.get("id")==id,"recruit "+s.msg)
		g.panel("")
		g.start_siege(0,id!=0)
		gate=b.gate_hp
		g.hp=g.max_hp*.25
		var shots:int=b.shots.size()
		g.command("siege_reserve21")
		if id==1:check(g.hp>g.max_hp*.5,"healers")
		if id==2:check(b.shots.size()==shots+2,"barrage")
		if id==0:check(b.gate_hp==gate-65.,"demolition")
		g.finish_siege(true)
		await frame()
	var t:Dictionary=s.towns[0]
	cash=t.cash
	var houses:int=t.homes
	c.siege_result(0,false,true)
	check(t.cash==cash/2 and t.homes==houses-2 and t.law==0 and s.used(0)==4,"loss without erasing buildings")

func gate_mesh():
	var state:Dictionary=c.presentation(0)
	var shape=load("res://districts/colors.gd")
	state.buildings=Vector3i.ZERO
	var base:ArrayMesh=shape.new().banner(state,Transform3D.IDENTITY,Vector2.ZERO,false)
	var prev:=base.surface_get_array_len(0)
	for n in range(1,4):
		state.buildings=Vector3i(n,n,n)
		var mesh:ArrayMesh=shape.new().banner(state,Transform3D.IDENTITY,Vector2.ZERO,false)
		check(mesh.get_surface_count()==1 and mesh.surface_get_array_len(0)>prev,"one surface for gate upgrades")
		prev=mesh.surface_get_array_len(0)
		var points:PackedVector3Array=mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var clear:=true
		for i in range(base.surface_get_array_len(0),points.size()):
			var p:=points[i]
			if not p.is_finite() or absf(p.x)<4. or (p.y<2. and p.z<19.1):clear=false
		check(clear,"clear gate and sidewalk")
func provinces():
	var book:={}
	for i in g.wild.count():book[i]=[3,1,2,24,18,89,0,1]
	var file:=ConfigFile.new()
	file.set_value("council","towns21",book)
	s.read_save(file)
	check(s.towns.size()==36,"all settlements")
	g.save_game()
	var all_towns:=ConfigFile.new()
	check(all_towns.load(savefile)==OK,"load full map")
	var imported=g.profiles.transfer.decode(g.profiles.transfer.encode(all_towns))
	check(imported!=null,"transfer full map")
	if imported!=null:
		s.read_save(imported)
		check(s.towns.size()==36,"restore all towns")
	g.panel("")
	s.tick(90.)
	open()
	for i in 36:
		check(s.area==i and s.slots(i)==6 and s.walls(i)==32 and s.towns[i].cash<=90,"settlement "+str(i))
		g.command("land:tab"+str(i%4))
		await frame()
		g.command("land:next")
	check(s.area==0,"wrap")
	file.set_value("council","towns21",{500:[3,1,2,24,18,89,0,1],2:[9,1,2,24,18,89,0,1],0:[0,0,1,8,1,0,0,0],"x":[]})
	file.set_value("council","clock21",NAN)
	file.set_value("council","works21",{0:[1,-1]})
	file.set_value("council","trip21",[0,0,0,1])
	file.set_value("council","order21",[0,9,2])
	s.read_save(file)
	check(s.towns.keys()==[0] and s.order.is_empty() and s.works.is_empty() and s.trip.is_empty() and s.elapsed==0.,"bad keys rejected")
	c.damage[0]=100
	c.danger[0]=2
	g.realm.stores[0]=0
	play(90.)
	check(s.towns[0].food==0 and s.towns[0].homes==6 and s.towns[0].cash==0,"blockade starvation")
	s.fresh()
	s.write(file)
	s.read_save(file)
	check(s.towns.is_empty() and not file.has_section_key("council","towns21"),"per hero")
func run():
	g=load("res://world.tscn").instantiate()
	g.save_path=savefile
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.command("enter")
	s=g.lands21
	c=g.politics
	await screens()
	await charter()
	if s.towns.has(0):
		await caravan()
		await persist()
		await battle()
		gate_mesh()
		await provinces()
	g.queue_free()
	await frame()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(savefile))
	print("LANDS21 %d checks · %d errors"%[count,failed])
	quit(int(failed>0))
