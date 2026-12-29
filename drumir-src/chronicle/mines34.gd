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
}
var forest_near:=-1.
var pointer:=-20
var chapter:=-1
var traces:=0
var wagon26:=0
var room:
	get:return rooms.get(chapter)

func fresh():
	pointer=-20
	chapter=-1
	traces=0
	wagon26=0
	for area in rooms.values():area.reset()

func active(t)->bool:
	return chapter>=0 and t.index==chapter and t.road.agreed and not t.active and not t.resume_trail

func eligible(t,i:int)->bool:
	return t.living.new_path(i) or (i>=12 and i<36 and rooms.has(i) and t.living.legacy!=i)

func offered(t)->bool:
	return rooms.has(t.index) and chapter<0 and t.road.agreed and t.step==0 and not t.active and not t.resume_trail and eligible(t,t.index) and t.choice(t.index)<0 and t.parent_page!="title" and t.road.near()

func remember(t,i:int)->bool:
	return rooms.has(i) and bool(traces&(1<<i)) and t.choice(i)>=0 and t.progress(0)>i

func write(cfg:ConfigFile):
	cfg.set_value("chronicle","mines34_route",chapter)
	cfg.set_value("chronicle","mines34_trace",traces)
	cfg.set_value("chronicle","mines34_wagon",wagon26)
	if chapter>=0:
		cfg.set_value("chronicle","mines34_stage",room.stage)
		for k in room.data:cfg.set_value("chronicle","mines34_"+str(chapter)+"_"+k,room.data[k])

func read_save(t,cfg:ConfigFile):
	fresh()
	var lane=cfg.get_value("chronicle","mines34_wagon",0)
	if lane is int and lane in [1,2] and t.choice(25)>=0:wagon26=lane
	var m=cfg.get_value("chronicle","mines34_trace",0)
	if m is int and m>=0:
		for i in rooms:
			if t.progress(0)>i and t.choice(i)>=0:traces|=m&(1<<i)
	var id=cfg.get_value("chronicle","mines34_route",-1)
	if not id is int or not rooms.has(id) or id!=t.progress(0) or not eligible(t,id):return
	if t.route==0 and (not t.road.agreed or t.resume_trail):return
	var n=cfg.get_value("chronicle","mines34_stage",0)
	if not n is int or n<1 or n>rooms[id].END:return
	chapter=id
	room.stage=n
	for k in room.data:
		var v=cfg.get_value("chronicle","mines34_"+str(chapter)+"_"+k,room.data[k])
		if v is int:room.data[k]=v
	if t.choice(chapter)>=0:
		# The outcome is built solely from the decision. Discard stale
		# controls, even when a file was interrupted during the last move.
		room.reset()
		room.stage=room.END
	else:
		if t.route==0:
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
	if answer not in [0,1] or t.choice(chapter)>=0:return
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
	if (chapter==20 and room.stage==room.SHOP) or (chapter==21 and room.stage!=room.PAGES):
		if forest_near<0.:forest_near=g.camera.near
		g.camera.near=maxf(.18,dist-(2.32 if chapter==20 else 2.52))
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
