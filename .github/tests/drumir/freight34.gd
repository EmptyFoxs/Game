extends "durin34.gd"

# Only history through 052 is prepared. The old keep choice and the black
# key are independent. FREIGHT34_BARE=1 also plays without either marker.
const F53=preload("res://saga/freight34.gd")
var photos53:=0
var workers53:=[]
var drivers53:=[]
var reports53:=[]
var bare53:=OS.get_environment("FREIGHT34_BARE")=="1"

func still52(_what:String,_side:int):pass
func shot53(label:String,side:int):
	if not failed.is_empty():return
	photos53+=1
	await take("memory-lun-freight-"+label+"-"+str(side))

func press53(key:String):
	await press("saga_sign_"+key)

func depart53(side:int):
	if OS.get_environment("FREIGHT34_LONG")=="1":
		await depart52(side)
		await road52(side)
		return
	save="user://freight34_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
	for i in 53:g.saga.answers.append(side if g.saga.scene(i)[0]=="vow" else -1)
	g.saga.paid=53
	if not bare53:
		g.saga.field.choice[48]=side
		g.saga.traces[48]=1-side
	g.saga._prepare()
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await press("world_open")
	if not g.muted:await press("sound")
	await menu_action("guide_saga")
	var p:Vector2=w.pos()
	await press("saga_play")
	if not ok(g.saga.active and w.pos()==p and g.saga.current()==53 and g.saga.goal()==["room",17,"cellar"],"start on foot"):return
	await press("saga_close")
	await road(Vector2(79,-58),"turn")
	await road(Vector2(256,-147),"east")
	await road(w.center(17)+Vector2(-12,11),"basin")
	await road(w.center(17)+l.DOOR,"gates","door17")

func restore53():
	if not failed.is_empty():return
	var before:=ConfigFile.new()
	g.saga.witness.write(before)
	if g.page=="saga":await press("saga_close")
	var pos:Vector2=l._pos()
	var region:int=l.region
	var kind:String=l.kind
	await press("pause")
	await press("title")
	var disk:=ConfigFile.new()
	if not ok(disk.load(save)==OK,"disk"):return
	var codec=g.profiles.transfer
	var code:String=codec.encode(disk)
	var copy=codec.decode(code)
	if not ok(code.begins_with("DR34") and copy!=null,"DR34 transfer"):return
	for tag in ["work34","ledger34"]:
		if not ok(copy.get_value("saga",tag)==before.get_value("saga",tag),"DR34 "+tag):return
	await retire()
	await launch()
	await press("continue")
	if not ok(l.active and l.region==region and l.kind==kind and l._pos().distance_to(pos)<.51,"same room and position"):return
	var after:=ConfigFile.new()
	g.saga.witness.write(after)
	ok(after.encode_to_text()==before.encode_to_text(),"preserved ledger")
	indoor_loads+=1

func scent53(side:int):
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	if not ok(g.saga.tracing and l.saga_site()=="market" and not g.saga.ready(),"uncredited market"):return
	await venue("market")
	if not ok(l.saga_site()=="witness34" and not g.saga.ready() and l.sites.witness34.case_id==213,"real delivery"):return
	await venue("witness34")
	await press53("print")
	await press53(str(F53.package(g.saga)))
	if not ok(not g.saga.ready() and g.saga.witness.notice!="","second clue required"):return
	await restore53()
	if not ok(g.saga.witness.progress.get(213)==56 and g.saga.tracing,"print retained"):return
	await venue("witness34")
	await press53("scent")
	await press53(str((F53.package(g.saga)+1)%3))
	if not ok(not g.saga.ready() and g.saga.witness.notice!="","wrong crate"):return
	await shot53("scent",side)
	await press53(str(F53.package(g.saga)))
	if not ok(g.saga.ready() and g.saga.tracing and g.saga.main_count==0,"found only unnumbered crate"):return
	await press("saga_care" if side else "saga_watch")
	await press("saga_close")
	if not ok(g.saga.decision==1-side and not g.saga.ready() and l.sites.witness34.result==1-side,"driver or watch"):return
	await shot53("evidence",side)
	await venue("exit")

func rails53():
	await press53("rail")
	if not ok(F53.phase(g.saga.witness)==F53.CART and g.page=="","release brake"):return
	await venue("witness34")
	await press53("brake")
	if not ok(g.saga.witness.notice!="" and not g.saga.ready(),"cannot brake halfway"):return
	await press("saga_close")
	var x:=F53.rail(g.saga)
	await pace46(Vector2(x,4.36))
	if not ok(F53.phase(g.saga.witness)==F53.CART,"no motion from behind"):return
	await pace46(Vector2(x,2.29))
	var phase:int=F53.phase(g.saga.witness)
	var gate:Vector2=l.sites.witness34.pos
	if not ok(phase>F53.CART and phase<F53.CART+F53.RUN and gate.y<3.1,"cart on rail "+str([l._pos(),phase,gate])):return
	await shot53("rail",0)
	await restore53()
	if not ok(F53.phase(g.saga.witness)==phase and gate.distance_to(l.sites.witness34.pos)<.02,"brake latched"):return
	await pace46(Vector2(x,-.44))
	if not ok(F53.phase(g.saga.witness)==F53.CART+F53.RUN and not g.saga.ready(),"cart stopped "+str([l._pos(),F53.phase(g.saga.witness)])):return
	await venue("witness34")
	await press53("brake")

func covers53():
	await press53("wrap")
	if not ok(F53.phase(g.saga.witness)==F53.LOAD+1 and g.page=="" and l.sites.witness34.node.has_node("Wrap"),"shoulder pack"):return
	await pace46(Vector2(0.,3.58))
	await shot53("cover",1)
	await restore53()
	if not ok(l.sites.witness34.node.has_node("Wrap"),"pack reattached"):return
	for i in 2:
		var goal:Vector2=F53.COFFERS[F53.first(g.saga)^i]
		if not ok(l.sites.witness34.pos.distance_to(goal)<.02,"chosen shelf"):return
		await venue("witness34")
		await press53("stow")
		if not ok(not g.saga.ready() and not l.sites.witness34.node.has_node("Wrap"),"stowed"):return
		await venue("witness34")
		if i==0:await press53("lift")
	await press53("sign")

func order53(side:int):
	if not failed.is_empty():return
	if not ok(g.saga.ready() and g.saga.witness.history[212][2]==side and g.saga.paid==53 and g.saga.encounter()[0]=="runes","delivery still held"):return
	await shot53("manifest",side)
	await press("saga_pick0")
	if not ok(g.saga.state==0 and g.saga.message!="","out of order"):return
	await press("saga_pick2")
	await restore53()
	if not ok(g.saga.state==1 and g.saga.witness.history[212][2]==side and g.saga.decision==1-side,"separate outcomes"):return
	await menu_action("guide_saga")
	var balance:int=g.town.data.silver
	for i in [1,3,0]:await press("saga_pick"+str(i))
	if not ok(g.saga.paid==54 and g.saga.receipt and g.saga.traces.get(53)==1-side and g.saga.witness.history[212][2]==side and g.saga.witness.history[213][2]==1-side and g.town.data.silver==balance+g.saga.silver(53),"one reward, two records"):return
	await shot53("transfer",side)
	await press("saga_next")
	await press("saga_close")
	await restore53()
	if not ok(g.saga.current()==54 and g.saga.speaker()=="Лена" and g.saga.paid==54 and l.sites.witness34.title==F53.AFTER[212][side],"case resolved"):return
	reports53.append(g.saga.echo(54))
	await venue("exit")
	await venue("exit")
	await road(w.center(17)+l.DOOR,"return","door17")
	for room in ["market","cellar"]:
		await venue(room)
		if not failed.is_empty():return
		var k:=212 if room=="cellar" else 213
		var way:=side if k==212 else 1-side
		var site:Dictionary=l.sites.witness34
		if not ok(site.case_id==k and site.result==way and site.title==F53.AFTER[k][way] and site.node.mesh.get_surface_count()==1,"remembered "+room):return
		if k==212:
			if not ok(site.node.has_node("Herbalist" if side else "Porter1"),"people in cellar"):return
			workers53.append(hash(site.node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
		else:
			if not ok(site.node.has_node("Driver" if side else "Watch"),"people at market"):return
			drivers53.append(hash(site.node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
		await revisit("witness34")
		await shot53(room,side)
		await venue("exit")
	ok(l.kind=="city" and g.page=="" and g.town.data.silver==balance+g.saga.silver(53) and g.saga.paid==54 and g.saga.current()==54,"no double claim")

func road53(side:int):
	if not failed.is_empty():return
	if not ok(l.region==17 and l.active and l.kind=="city" and g.saga.active and g.saga.current()==53,"arrive from forge"):return
	await venue("cellar")
	if not ok(l.saga_site()=="witness34" and l.sites.witness34.case_id==212 and not g.saga.ready(),"sealed crate"):return
	await venue("witness34")
	await shot53("keeper",side)
	if side==0:
		await press53("wrap")
		await venue("witness34")
		await press53("back")
		if not ok(F53.phase(g.saga.witness)==0,"change transport"):return
	if g.page=="saga":await press("saga_close")
	await venue("exit")
	await scent53(side)
	if not failed.is_empty():return
	await venue("cellar")
	await venue("witness34")
	if side==0:await rails53()
	else:await covers53()
	await order53(side)

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	capture_dir=OS.get_environment("FREIGHT34_SHOTS")
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		if not failed.is_empty():break
		await depart53(side)
		await road53(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	if failed.is_empty():
		ok(photos53==16 and reports53[0]!=reports53[1],"distinct reports")
		ok(workers53[0]!=workers53[1] and drivers53[0]!=drivers53[1],"distinct meshes")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==16,"sixteen views")
	print("FREIGHT34 ",count," checks ",indoor_loads," restores ",length_m," m ",taps," taps ",snapshots," frames ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
