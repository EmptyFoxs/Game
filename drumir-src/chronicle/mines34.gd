extends RefCounted
# Outdoor encounters share ownership of a streamed site and the close camera.
# Each chapter owns its rules, actors and save validation.
const Porch=preload("res://chronicle/porch34.gd")
var rooms={
	4:preload("res://chronicle/baskets34.gd").new(),
	5:preload("res://chronicle/shards34.gd").new(),
	6:preload("res://chronicle/flood34.gd").new(),
	7:preload("res://chronicle/breath34.gd").new(),
	8:preload("res://chronicle/watch34.gd").new(),
	9:preload("res://chronicle/vow34.gd").new(),
	10:preload("res://chronicle/drum34.gd").new(),
	11:preload("res://chronicle/standard34.gd").new(),
	12:Porch.new(12),13:Porch.new(13),14:Porch.new(14),15:Porch.new(15),
	16:preload("res://chronicle/birch34.gd").new(),
	17:preload("res://chronicle/debt34.gd").new(),
	18:preload("res://chronicle/post34.gd").new(),
	19:preload("res://chronicle/orders34.gd").new(),
	20:preload("res://chronicle/embers34.gd").new(),
	21:preload("res://chronicle/register34.gd").new(),
	22:preload("res://chronicle/key34.gd").new(),
	23:preload("res://chronicle/roof34.gd").new(),
	24:preload("res://chronicle/door34.gd").new(),
	25:preload("res://chronicle/wheels34.gd").new(),
	26:preload("res://chronicle/mats34.gd").new(),
	27:preload("res://chronicle/crypt34.gd").new(),
	28:preload("res://chronicle/foundry34.gd").new(),
	29:preload("res://chronicle/oath34.gd").new(),
	30:preload("res://chronicle/invite34.gd").new(),
	31:preload("res://chronicle/lee34.gd").new(),
	32:preload("res://chronicle/spoon34.gd").new(),
	33:preload("res://chronicle/twins34.gd").new(),
	34:preload("res://chronicle/writ34.gd").new(),
	35:preload("res://chronicle/name34.gd").new(),
	36:preload("res://chronicle/roofboat34.gd").new(),
	37:preload("res://chronicle/weights34.gd").new(),
	38:preload("res://chronicle/deepbell34.gd").new(),
	39:preload("res://chronicle/outlet34.gd").new(),
	40:preload("res://chronicle/nozzle34.gd").new(),
	41:preload("res://chronicle/gear34.gd").new(),
	42:preload("res://chronicle/joint34.gd").new(),
	43:preload("res://chronicle/shift34.gd").new(),
	44:preload("res://chronicle/ceiling34.gd").new(),
	45:preload("res://chronicle/lens34.gd").new(),
	46:preload("res://chronicle/twinsice34.gd").new(),
	47:preload("res://chronicle/mirror34.gd").new(),
}
var forest_near:=-1.
var pointer:=-20
# A hero may leave a conversation on one road, follow a different lead
# and return. Never infer this slot from index (36 is also the main ending).
var routes:=[-1,-1,-1,-1]
var cursor:=0
var smith43:=false
var chapter:int:
	get:return routes[cursor]
	set(value):routes[cursor]=value
var traces:=0
var wagon26:=0
var room:
	get:return rooms.get(chapter)

func fresh():
	pointer=-20
	cursor=0
	routes.fill(-1)
	smith43=false
	traces=0
	wagon26=0
	for area in rooms.values():area.reset()

func active(t)->bool:
	return chapter>=0 and chapter<t.limit() and t.index==chapter and t.road.agreed and not t.active and not t.resume_trail

func eligible(t,i:int)->bool:
	if i>=36:return i<t.TOTAL and rooms.has(i)
	return t.living.new_path(i) or (i>=12 and rooms.has(i) and t.living.legacy!=i)

func owner(i:int)->int:
	return 0 if i<36 else 1+(i-36)/4

func passed(t,i:int)->bool:
	var slot:=owner(i)
	return t.progress(slot)+t.STARTS[slot]>i

func offered(t)->bool:
	return t.index<t.limit() and rooms.has(t.index) and chapter<0 and t.road.agreed and t.step==0 and not t.active and not t.resume_trail and eligible(t,t.index) and t.choice(t.index)<0 and t.parent_page!="title" and t.road.near()

func remember(t,i:int)->bool:
	return rooms.has(i) and bool(traces&(1<<i)) and t.choice(i)>=0 and passed(t,i)

func write(cfg:ConfigFile):
	cfg.set_value("chronicle","mines34_trace",traces)
	cfg.set_value("chronicle","mines34_wagon",wagon26)
	cfg.set_value("chronicle","mines34_smith",smith43)
	for slot in 4:
		var id:int=routes[slot]
		var suffix:="" if slot==0 else "_"+str(slot)
		cfg.set_value("chronicle","mines34_route"+suffix,id)
		if id<0:continue
		var r=rooms[id]
		cfg.set_value("chronicle","mines34_stage"+suffix,r.stage)
		for k in r.data:cfg.set_value("chronicle","mines34_"+str(id)+"_"+k,r.data[k])

func read_save(t,cfg:ConfigFile):
	fresh()
	cursor=t.route
	var lane=cfg.get_value("chronicle","mines34_wagon",0)
	if lane is int and lane in [1,2] and t.choice(25)>=0:wagon26=lane
	smith43=t.choice(42)>=0 and cfg.get_value("chronicle","mines34_smith",false)==true
	var m=cfg.get_value("chronicle","mines34_trace",0)
	if m is int and m>=0:
		for i in rooms:
			if passed(t,i) and t.choice(i)>=0:traces|=m&(1<<i)
	for slot in 4:
		var suffix:="" if slot==0 else "_"+str(slot)
		var id=cfg.get_value("chronicle","mines34_route"+suffix,-1)
		if not id is int or not rooms.has(id) or owner(id)!=slot or not eligible(t,id):continue
		if t.progress(slot)+t.STARTS[slot]!=id:continue
		var record:Dictionary=t.snapshot() if slot==t.route else t.records.get(slot,{})
		if not record.get("agreed",false) or record.get("continue",false):continue
		var r=rooms[id]
		var n=cfg.get_value("chronicle","mines34_stage"+suffix,0)
		if not n is int or n<1 or n>r.END:continue
		routes[slot]=id
		if t.choice(id)>=0:
			r.stage=r.END
			continue
		# Inactive routes are validated when selected. A validator can
		# inspect the current quest, location, party or oath.
		r.stage=n
		for k in r.data:
			var v=cfg.get_value("chronicle","mines34_"+str(id)+"_"+k,r.data[k])
			if v is int:r.data[k]=v
	resume(t)

func resume(t):
	cursor=t.route
	if chapter<0 or t.choice(chapter)>=0:return
	t.reward=false
	t.step=0
	room.validate(t)

func close_up(t)->bool:
	return active(t) and t.g.page=="trail_map" and t.parent_page!="title" and t.g.wild.active and t.road.near()

func present(t)->bool:
	if t.parent_page=="title" or not t.g.wild.active or not t.road.near() or t.g.tracker._danger():return false
	var item=t.g.wild.objs.get(t.road.marker())
	return item!=null and is_instance_valid(item.node) and item.node.is_visible_in_tree()

func ready(t)->bool:
	return active(t) and room.stage==room.END and t.choice(chapter)>=0 and present(t)

func claim():
	traces|=1<<chapter
	room.reset()
	chapter=-1

func start(t,n:int):
	room.stage=n
	room.note=""
	t.g.wild.refresh()
	if t.road.near():
		t.g.panel("trail_map")
		greet(t)
	else:t.road.depart()

func resolve(t,answer:int):
	if t.choice(chapter)>=0 or (answer not in [0,1] and not (chapter==t.forge32.LAST and answer==2)):return
	if chapter==42:smith43=2 in t.company.party
	if chapter==t.forge32.LAST:t.forge32.pending=true
	if chapter==t.frost32.LAST:t.frost32.pending=true
	t.decisions[chapter]=answer
	t.g.sound.play("loot")
	start(t,room.END)

func greet(t):
	if close_up(t):room.speak(t)

func command(t,cmd:String)->bool:
	if cmd!="trail_mines34" and not cmd.begins_with("mines34_"):return false
	if pointer!=-20 or t.g.page!="trail_map":return true
	if not present(t):return true
	if cmd=="trail_mines34":
		if not offered(t):return true
		chapter=t.index
		room.reset()
		start(t,room.opening(t))
	elif active(t):
		if cmd=="mines34_finish" and ready(t):
			if t.reward:
				t.g.panel("trail_reward")
			else:
				t.step=t.parts()
				t.seal(false)
		elif room.stage!=room.END:room.press(t,cmd.trim_prefix("mines34_"))
	else:return true
	t.g.save_game()
	t.g.hud.queue_redraw()
	return true

func grab(t,id:int,p:Vector2)->bool:
	if pointer!=-20:return true
	if not close_up(t) or room.stage==room.END or not present(t):return false
	if not room.grab(t,p):return false
	pointer=id
	return true

func drag(t,id:int,p:Vector2)->bool:
	if pointer!=id:return false
	if close_up(t) and present(t):room.drag(t,p)
	else:cancel(t)
	return true

func cancel(t):
	if pointer==-20:return
	pointer=-20
	if active(t):room.cancel(t)

func drop(t,id:int,aborted:bool)->bool:
	if pointer!=id:return false
	if aborted or not close_up(t) or not present(t):
		cancel(t)
		return true
	pointer=-20
	room.release(t)
	t.g.save_game()
	t.g.hud.queue_redraw()
	return true

func mark(t,item):
	if item.brief or not remember(t,item.idx) or item.has("mine_trace34"):return
	var n:=Node3D.new()
	n.name="AfterMine"+str(item.idx)
	item.node.get_parent().add_child(n)
	n.position=item.node.position
	item.mine_trace34=n
	rooms[item.idx].outcome(t,n)
	if item.idx==19 and remember(t,23) and t.choice(23)==0:
		rooms[23].reunion(n)

func visible(t,item)->bool:
	if active(t) and item.key==room.marker():
		if item.get("mine34")!=room.stage:
			_restore(item)
			item.original34=item.title
			item.title=room.title(t)
			item.mine34=room.stage
			for old in item.node.get_children():old.hide()
			var n:=Node3D.new()
			item.node.add_child(n)
			item.prop34=n
			if room.stage==room.END:room.outcome(t,n)
			else:room.setup(t,n)
		return true
	_restore(item)
	return false

func _restore(item):
	if not item.has("mine34"):return
	item.title=item.original34
	item.erase("original34")
	item.erase("mine34")
	item.node.remove_child(item.prop34)
	item.prop34.queue_free()
	item.erase("prop34")
	for child in item.node.get_children():child.show()

func release_lens(g):
	if forest_near<0.:return
	g.camera.near=forest_near
	forest_near=-1.

func frame34(t,ratio:float):
	var g=t.g
	var view:Array=room.camera(t)
	var focus:Vector3=g.floor_pos(t.road.point())+view[0]
	var ray:Vector3=view[1].normalized()
	var w:float=t.rescue.width34(g.hud.size)+36.
	var dist:float=view[2]*maxf(1.,728./maxf(1.,g.hud.size.x-w))
	var aim:Vector3=focus+Vector3.UP.cross(ray).normalized()*(w/g.hud.size.x*dist*ratio*tan(deg_to_rad(g.camera.fov*.5)))
	# In the low views at Tim's and at the clerk's a foreground oak
	# can hide a witness. Leave clear space for the porch and people.
	# A slightly deeper volume keeps the reflecting pool in frame.
	# The foundry shares a ridge with an ore shed. Its roof used to
	# cover both nozzles and the aprons when seen from below.
	if chapter==40 or (chapter==20 and room.stage==room.SHOP) or (chapter==21 and room.stage!=room.PAGES):
		if forest_near<0.:forest_near=g.camera.near
		g.camera.near=maxf(.18,dist-(1.48 if chapter==40 else (2.32 if chapter==20 else 2.52)))
	else:release_lens(g)
	g.camera.position=aim+ray*dist
	g.camera.look_at(aim)

func side34(t,h):
	var w:float=t.rescue.width34(h.size)
	var c:=Vector2(h.size.x-w*.5-24.,h.size.y*.5)
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false,Color(1.,1.,1.,.4))
	t.journal._frame(h,Rect2(c-Vector2(w*.5,312),Vector2(w,624)))
	t.journal.fit(h,t.Story.JOURNEYS[chapter].name.to_upper()+"    ·    "+t.Story.REGIONS[chapter/4].to_upper(),c+Vector2(0,-263),20,w-53,h.GOLD,h.BODY)
	h.linework(c+Vector2(0,-224),150)
	t.journal.fit(h,room.title(t),c+Vector2(0,-178),32,w-48,h.HIGHLIGHT,h.TITLE)
	if room.stage==room.END:
		var lines:Array=room.coda(t)
		if chapter in [12,13,14,15]:lines=room.wrap34(h,lines,w-48,22)
		t.journal._lines(h,lines,c+Vector2(0,-98),w-48,22)
		h.button("mines34_finish","Завершить главу",c+Vector2(0,209),w-48,true,67)
	else:room.controls(t,h,c,w-48)
	h.button("trail_back","Осмотреться",Vector2(164,h.size.y-66),264,false,66)

func draw(t,h,c:Vector2,w:float):
	t.journal.fit(h,room.title(t),c+Vector2(0,-116),32,w,h.HIGHLIGHT,h.TITLE)
	t.g.wild.atlas._two_lines(h,room.hint(),c,w,22,h.IVORY)
	h.button("trail_begin",t.road.label(),c+Vector2(0,222),w,true,66)
