extends SceneTree
# Drive the book HUD and every encounter without depending on enemy AI or
# timings. Routes stop at the request. World tests cover streaming and doors.

const Saga=preload("res://saga/saga.gd")
const BOOK=preload("res://saga/volumes.gd")
const MAP=preload("res://wild/geo.gd")
var checks:=0
var failures:=0
var taps:=0
var g
var h
var s
var pictures:=OS.get_environment("CAPTURE")

class Expedition:
	var touchpad=preload("res://input/touchpad.gd").new()
	var saga=Saga.new()
	var page:=""
	var arena14:={"active":false}
	var legacy20=preload("res://legacy20/book.gd").new()
	var heirs=preload("res://heirs/hub.gd").new()
	var hunts14:={"active":false}
	var build:={"hero_name":"Константин Чернов"}
	var in_city:=true
	var locals=preload("res://journey/locations.gd").new()
	var wild:
		get:return self
	var politics:
		get:return self
	var consequences:=0
	func change(_region:int,_good:bool,_title:String):
		consequences+=1
	var logbook:=""
	var xp:=0
	var coins:=0
	var items:=[0,0,0,0,0,0]
	var route:=[]
	var latest:=""
	func _init():
		saga.setup(self)
		locals.setup(self)
	func panel(where:String):
		page=where
	func command(cmd:String):
		latest=cmd
		saga.command(cmd)
	func save_game():
		var cfg:=ConfigFile.new()
		saga.write(cfg)
		logbook=cfg.encode_to_text()
	func gain(x:int,money:int,loot:Array):
		xp+=x
		coins+=money
		for i in 6:items[i]+=loot[i]
		save_game()
	func note(_text:String,_duration:float):
		pass
	func hub_name(i:int)->String:
		return MAP.NAMES[i]
	func saga_route(kind:String,id:int,extra:String):
		page=""
		route=[kind,id,extra]

class TouchPanel:
	extends "res://hud.gd"
	func _process(_delta):
		queue_redraw()

func _initialize():
	call_deferred("begin")

func check(ok:bool,what:String):
	checks+=1
	if not ok:
		failures+=1
		if failures<=10:printerr("SAGA FAIL ",what," at ",s.current()," / ",s.view)

func reload():
	var cfg:=ConfigFile.new()
	check(cfg.parse(g.logbook)==OK,"load save")
	var prev:Array=[s.answers.duplicate(),s.active,s.paid,s.state,s.count,s.scout,s.receipt,s.awarded]
	s=Saga.new()
	s.setup(g)
	g.saga=s
	s.read_save(cfg)
	check([s.answers,s.active,s.paid,s.state,s.count,s.scout,s.receipt,s.awarded]==prev,"chapter state")
	s.open()

func draw_frame():
	await process_frame
	await process_frame

func snap(label:String):
	if pictures=="":return
	await draw_frame()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(pictures+"/books_"+label+".png")

func tap(cmd:String,render:bool):
	var key:="saga_"+cmd
	if not render:
		g.command(key)
		return
	await draw_frame()
	var boxes:=[]
	var canvas:=Rect2(Vector2.ZERO,h.size)
	for id in h.zones:
		var zone:Rect2=h.zones[id]
		check(canvas.encloses(zone) and zone.size.x>=60 and zone.size.y>=60,"target "+id)
		for other in boxes:check(not zone.intersects(other),"overlap "+id)
		boxes.append(zone)
	check(h.zones.has(key),"expected "+cmd+" among "+str(h.zones.keys()))
	if not h.zones.has(key):
		g.command(key)
		return
	g.latest=""
	for down in [true,false]:
		var evt:=InputEventScreenTouch.new()
		evt.index=0
		evt.position=h.zones[key].get_center()
		evt.pressed=down
		h._input(evt)
	check(g.latest==key,"touch "+cmd)
	taps+=1

func puzzles():
	var trials=s.trials
	for pos in 511:
		var state:int=pos
		for i in 9:
			if state==511:break
			var n:int=trials.next_step("lights",state)
			if n<0:break
			state=state^trials.CROSS[n]
		check(state==511,"lamps "+str(pos))
	var boat:=0
	for i in 7:
		var seat:int=trials.next_step("bridge",boat)
		check(seat>=0 and seat<=3,"passenger")
		boat=trials.sail(boat,seat)
	check(boat==15,"crossing solved in seven trips")
	check(trials.sail(0,0)==-1 and trials.sail(0,1)==10,"unsafe pairs")
	check(trials.sail(10,1)==0 and trials.sail(10,0)==-1,"return boat")

func migration():
	var cfg:=ConfigFile.new()
	var old:=[]
	for i in 54:old.append((i%2) if BOOK.LEGACY[i][4][0]=="vow" else -1)
	for end in 55:
		cfg.set_value("saga","answers",old.slice(0,end))
		cfg.set_value("saga","paid",end)
		cfg.set_value("saga","active",true)
		s.read_save(cfg)
		check(s.current()==mini(1,end) and s.active,"first unseen after import")
		for i in 54:check(s.rewarded(BOOK.expanded(i))==(i<end),"old loot")
		g.save_game()
		reload()
		for i in 270:
			if s.current()!=i or s.finished():continue
			check(not s.rewarded(i),"new mission not paid")
			s.answers.append(0 if s.scene(i)[0]=="vow" else -1)
			s._advance()
		check(s.finished(),"import finished")
		for i in end:check(s.answers[BOOK.expanded(i)]==old[i],"preserve decision")
	s.fresh()

func begin():
	root.disable_3d=true
	g=Expedition.new()
	h=TouchPanel.new()
	h.game=g
	s=g.saga
	s.open()
	root.add_child(h)
	h.size=Vector2(1280,720)
	check(BOOK.TITLES.size()==9 and BOOK.CHAPTERS.size()==s.TOTAL,"chapter count")
	check(s.view=="shelf" and s.short_goal().is_empty(),"opt in")
	s.signal_event("city",0,"")
	check(s.count==0,"no hidden start")
	puzzles()
	migration()
	s.open()
	await snap("shelf")
	await draw_frame()
	check(not h.zones.has("saga_book8"),"future books concealed")
	s.command("saga_book8")
	check(s.selected==0 and not s.active,"locked ninth book")
	await tap("play",true)
	await tap("shelf",true)
	await tap("pause",true)
	s.signal_event("city",0,"")
	check(s.count==0 and s.short_goal()=="","pause")
	reload()
	check(not s.active,"pause persisted")
	var titles:=[]
	var first:=[]
	var chapter_titles:={}
	for path in 3:
		var visible:=path==0
		var choice_no:=0
		if path>0:
			await tap("repeat",false)
			s.back()
			check(s.view=="ending","cancel before replay")
			await tap("repeat",false)
			await tap("again",false)
			check(s.view=="chapter" and s.answers.is_empty() and s.paid==270,"replay reset")
			reload()
		for i in s.TOTAL:
			if path==0:
				var record:Array=BOOK.CHAPTERS[i]
				check(not chapter_titles.has(record[0]),"duplicate "+record[0])
				chapter_titles[record[0]]=true
				check(record[3][1] in range(MAP.NAMES.size()),"location in range")
			if s.view=="shelf":await tap("play",visible)
			if not s.active or s.current()!=i:
				check(false,"start chapter "+str(i))
				return finish()
			if path==2 and BOOK.SCOUT.has(i):
				if i==10:
					s.signal_event("kill",1,"worker")
					await tap("scout",true)
					reload()
					check(s.scout==1 and not s.ready(),"scouting after first enemy")
					await tap("fight",true)
					check(s.count==1 and s.scout==0,"retain combat progress")
				await tap("scout",i==10)
				reload()
				check(s.goal()[0]=="room" and s.scout==1,"reconnaissance")
			var goal:Array=s.goal()
			var extra:String=s.detail()
			var event_detail:String=extra
			if goal[0]=="meet":event_detail=s.speaker()
			elif goal[0]=="boss":event_detail="dungeon"
			if visible and i==0:await snap("route")
			check(s.short_goal()!="" and s.short_goal().length()<=28,"tracker")
			s.command("saga_pick0")
			check(s.answers.size()==i,"no early answer")
			await tap("go",visible)
			check(g.page=="" and g.route==[goal[0],goal[1],extra],"route")
			var progress:int=s.count
			s.signal_event("none",goal[1],extra)
			s.signal_event(goal[0],-1,extra)
			if event_detail!="":s.signal_event(goal[0],goal[1],"unknown")
			check(s.count==progress and not s.ready(),"irrelevant events")
			for n in s.needed():
				if n>0:reload()
				s.signal_event(goal[0],goal[1],event_detail)
			s.signal_event(goal[0],goal[1],event_detail)
			check(s.ready() and (s.scout==2 or s.count==s.needed()),"goal")
			reload()
			if s.scout==2:
				for n in 4:
					await tap("hint",i==10)
					await tap("pick"+str(s.suggested),i==10)
					reload()
				check(s.scout==3 and not s.receipt,"reconnaissance dispatch")
			var entry:Array=s.encounter()
			if visible and i in [0,1,4,11]:await snap(entry[0])
			var before:int=g.xp
			var was_paid:bool=i<s.paid
			match entry[0]:
				"vow":
					var choice:int=path if path<2 else choice_no%2
					choice_no+=1
					await tap("pick"+str(choice),visible)
					check(s.answers.size()==i+1 and s.answers[i]==choice,"vow")
				"read":await tap("pick0",visible)
				_:
					if entry[0] in ["runes","mind","bridge"]:
						var wrong:int=(s.trials.hint(entry,s.state)+1)%3
						if entry[0]=="runes":wrong=(s.trials.hint(entry,s.state)+1)%4
						await tap("pick"+str(wrong),visible)
						check(not s.receipt and s.message!="","clue for mistakes")
					if entry[0]!="mind":await tap("reset",visible)
					for turn in 12:
						await tap("hint",visible)
						var n:int=s.suggested
						if n<0:break
						await tap("pick"+str(n),visible)
						if s.receipt or s.encounter()[0]=="deed":break
						reload()
			if not s.receipt and s.encounter()[0]=="deed":
				reload()
				await tap("pick"+str(path%2),visible)
				check(s.deeds.get(i,-1)==path%2,"deed")
			if not s.receipt:
				check(false,"puzzle stuck "+entry[0])
				return finish()
			s.command("saga_pick0")
			check(g.xp-before==(0 if was_paid else s.xp(i)) and s.answers.size()==i+1,"single grant")
			reload()
			check(s.awarded==not was_paid,"reward shown")
			if i==30:check(s.bond()==s.answers[30],"companion")
			await tap("next",visible)
			if i==29 and visible:
				check(s.view=="shelf" and s.selected==1,"book two")
				await tap("book0",true)
				await tap("history",true)
				await tap("prev",true)
				check(s.diary==28,"archive")
				await tap("forward",true)
				await tap("back",true)
				await tap("book1",true)
			if visible and i in [16,36]:h.size=Vector2(1600,720) if i==16 else Vector2(1280,960)
		check(s.view=="ending" and s.finished() and s.short_goal()=="","ending")
		if visible:await snap("ending")
		for n in 4:
			await tap("postscript",visible)
			if n<3:check(s.last_letter().length()>50,"personal ending")
		check(s.postscript==0,"ending cycle")
		titles.append(s.ending())
		if path==0:first=[g.xp,g.coins,g.items.duplicate(),g.consequences]
		check([g.xp,g.coins,g.items,g.consequences]==first,"no replay loot")
		reload()
		check(s.view=="ending","ending persists")
	check(titles[0]!=titles[1] and titles[1]!=titles[2] and titles[0]!=titles[2],"three titles")
	s.fresh()
	s.read_save(ConfigFile.new())
	check(not s.active and s.paid==0 and s.answers.is_empty(),"old saves")
	g.locals.active=true
	s.open()
	s.command("saga_play")
	check(s.ready(),"in target scene")
	s.back()
	s.back()
	check(g.page=="","exit")
	finish()

func finish():
	print("BOOKS | ",checks," checks, ",taps," taps, failures=",failures)
	h.hide()
	s.g=null
	h.queue_free()
	quit(0 if failures==0 else 1)
