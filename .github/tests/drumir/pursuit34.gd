extends SceneTree

# Use the playable bridge, attack queue, hit capsules, props and stick input.
# Only initial health is seeded. No position writes or invulnerability.
var g
var checks:=0
var failures:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	run.call_deferred()

func check(ok:bool,label:String):
	checks+=1
	if ok:return
	failures+=1
	push_error(label)

func trial(hz:int,lineup:int,route:String):
	if g.page!="bridge34":g.command("pause")
	for i in 3:
		if g.lineup34==lineup:break
		g.command("squad34")
	var tag:="%s lineup=%d @%d"%[route,lineup,hz]
	var blades:=1 if lineup==0 else 3
	var melee:=0
	for f in g.foes:
		if f.kind=="knight":melee+=1
		if route!="healthy":f.hp=floori(f.maximum*(.25 if route=="edge" else .18))
	check(melee==blades and g.foes.size()==blades+int(lineup==1),tag+" roster")
	var lead:Dictionary=g.foes[0]
	if route=="strike":lead.hp=98
	g.command("fight34")
	var turns:=PackedFloat32Array()
	turns.resize(g.foes.size())
	var last:=g.foes.map(func(f):return f.node.position) as Array
	var yaw:=g.foes.map(func(f):return f.node.rotation.y) as Array
	var in_cover:=false
	var peak:=0.
	var swung:=-1.
	var shot:=false
	var stepped_back:=false
	var contact:=false
	var barrel:=route=="barrel"
	for frame in hz*(9 if barrel else 7):
		var t:=frame/float(hz)
		g.move_dir=Vector2.ZERO
		if barrel:
			if t<.95:g.move_dir=Vector2.DOWN
			elif t<1.52:g.move_dir=Vector2.LEFT
		elif route=="strike":
			if swung<0. and g.hero.position.distance_to(lead.node.position)<1.67:
				g.action(0,Vector2.UP)
				swung=t
			if swung>=0. and t-swung>.30 and t-swung<.68:g.move_dir=Vector2.DOWN
		elif t<.35:g.move_dir=Vector2.DOWN
		g.step(1./hz)
		var h:Vector2=g.xz(g.hero.position)
		var p:Vector2=g.xz(lead.node.position)
		if barrel and not in_cover:
			var hit=g.elements.props.obstruction(p,h,.065)
			in_cover=hit!=null and hit.item.kind=="water"
		if not g.arrows.is_empty():shot=true
		if lead.get("connected",false):contact=true
		if lead.attack>0 and lead.get("stride",Vector2.ZERO).dot(h-p)<-.25:stepped_back=true
		for i in g.foes.size():
			var f:Dictionary=g.foes[i]
			if t>=2.:turns[i]+=absf(angle_difference(yaw[i],f.node.rotation.y))
			peak=maxf(peak,last[i].distance_to(f.node.position)*hz)
			yaw[i]=f.node.rotation.y
			last[i]=f.node.position
	var attacks:Array=g.foes.map(func(f):return f.attack)
	print("PURSUIT34 ",tag," attacks=",attacks," yaw=",turns," peak=%.2f hp=%d"%[peak,g.hp])
	check(g.page=="" and g.hero.position.z>2.45,tag+" player retreated")
	check(contact and g.hp<g.max_hp and lead.attack>=2,tag+" repeated pursuit and contact")
	check(g.foes.all(func(f):return f.attack>0),tag+" entire party engages")
	check(shot==(lineup==1),tag+" live arrows")
	check(peak<3.,tag+" no position jumps")
	check(turns[0]<PI and Array(turns).max()<(15. if barrel else TAU),tag+" bounded turning")
	if barrel:check(in_cover and g.hero.position.x< -2.,tag+" real cover")
	if route=="strike":check(swung>=0. and lead.hp>0 and lead.hp<=lead.maximum*.25,tag+" crossed wound threshold")
	if route=="edge":check(stepped_back,tag+" keeps recovery step")

func run():
	g=load("res://preview34/bridge.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.sound.set_enabled(false)
	await process_frame
	for hz in [30,60,120]:
		for route in ["healthy","edge","strike"]:
			trial(hz,0,route)
			await process_frame
		for lineup in [0,1,2]:
			for route in ["center","barrel"]:
				trial(hz,lineup,route)
				await process_frame
	g.queue_free()
	await process_frame
	print("PURSUIT34 ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
