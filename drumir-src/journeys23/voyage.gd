extends "res://journeys23/streets.gd"
# One persistent checkpoint per action and a separate receipt per conversation.
# A retry rebuilds only the current encounter, never the chapter or its choices.
const Land=preload("res://journeys23/land.gd")
const Scenes=preload("res://journeys23/scenarios.gd")
const Resident=preload("res://folk/npc.gd")
const Mark=preload("res://signs/marker.gd")
const Crossing=preload("res://journeys23/crossing.gd")
const SIZE=12
const ROWS=7
const COUNT=6
const LIMIT=ROWS*COUNT
const PAGE="trail_voyage"
const BOONS=["","Следопыт","Лекарь","Оружейник"]
const LABEL={
	"brief":"Поговорить","report":"Слушать","battle":"Осмотреть","ward":"Укрепить","shadow":"Коснуться",
	"escort":"Проводить","stealth":"Проскользнуть","trace":"Прочесть след","hunt":"Выследить",
	"rescue":"Открыть клетку","search":"Обыскать","question":"Расспросить","gears":"Повернуть",
	"pipes":"Соединить","signal":"Передать знак","seal":"Подобрать узор","trap":"Обезвредить",
	"forge":"Ковать","bridge":"Проложить путь",
}
const SALT=Color("a8efe3")
var doors=preload("res://listen33/doors.gd").new()
var classic:=false
var active:=false
var replay:=false
var cursor:=[]
var methods:=[]
var reports:=[]
var promises:=[]
var crossing:=false
var board=preload("res://journeys23/trials.gd").new()
var ui=preload("res://journeys23/board.gd").new()
var highlight:=-1
var chapter:=0
var row:=0
var col:=0
var method:=0
var token:=0
var _repeat:=false
var _origin:="trail_map"
var screen:=""
var plan:=[]
var kind:=""
var here:=Vector2.ZERO
var goal:=Vector2.ZERO
var target:=Vector2.ZERO
var land
var props:=[]
var nodes:=[]
var phase:=0
var _axis:Vector2
var _side:Vector2
var _clock:=0.
var _person
var _following:=false
var _guarded:=false
var _wave:=0
var _start:=Vector2.ZERO
var _search:=-1
var _cache:=0
var _searched:=false
var _ward:=1.

func _init():fresh()

func fresh():
	clear()
	doors.result=0
	classic=false
	cursor.resize(SIZE)
	methods.resize(SIZE)
	reports.resize(SIZE)
	promises.resize(SIZE)
	promises.fill(0)
	cursor.fill(0)
	methods.fill(0)
	reports.fill(0)

func complete(i:int)->bool:return i>=0 and i<SIZE and cursor[i]>=LIMIT and reports[i]==(1<<ROWS)-1

func _int(cfg:ConfigFile,name:String,maximum:int)->int:
	var k=cfg.get_value("chronicle",name,0)
	return clampi(k,0,maximum) if k is int else 0

func read_save(cfg:ConfigFile):
	fresh()
	doors.read_save(cfg)
	for i in SIZE:
		promises[i]=_int(cfg,"crossing23_"+str(i),4)
		cursor[i]=_int(cfg,"voyage23_"+str(i),LIMIT)
		methods[i]=_int(cfg,"tactics23_"+str(i),(1<<(ROWS*2))-1)
		var count:int=cursor[i]/COUNT
		# Older or truncated files may miss the receipt for the last district.
		var required:int=maxi(0,count-int(cursor[i]%COUNT==0))
		reports[i]=(_int(cfg,"report23_"+str(i),(1<<count)-1) | ((1<<required)-1))

func write(cfg:ConfigFile):
	doors.write(cfg)
	for i in SIZE:
		cfg.set_value("chronicle","voyage23_"+str(i),cursor[i])
		cfg.set_value("chronicle","tactics23_"+str(i),methods[i])
		cfg.set_value("chronicle","report23_"+str(i),reports[i])
		cfg.set_value("chronicle","crossing23_"+str(i),promises[i])

func clear():
	active=false
	crossing=false
	replay=false
	_repeat=false
	screen=""
	land=null
	props.clear()
	nodes.clear()
	_person=null
	init_streets([])

func enter(t)->bool:
	if classic or active or not t.living.new_path(t.index) or t.step!=t.parts() or t.reward or complete(t.index):return false
	_launch(t,t.index,false)
	return true

func point(r:int,c:int)->Vector2:
	return Vector2((c-3)*(32 if r%2==0 else -32),96-32*r)

func location(r:int,c:int)->Vector2:
	var p:=point(r,c)
	if c==0:return p
	var activity:String=plan[r].actions[c-1]
	# Forges, workshops and witnesses are found inside the side streets.
	# Each junction is clear for actors, arrows and a retreat in both directions.
	if activity in board.INPUTS:
		var n:=(chapter*17+c*5+r*7+activity.length())%11
		p.y=clampf(p.y+float(13+n%9)*(1. if n%2==0 else -1.),-106.,106.)
	return p

func _launch(t,i:int,optional:bool,district:=0):
	var g=t.g
	if optional:
		t.resume_trail=false
		g.wild.saved=false
		g.locals.saved=false
		g.town.last_home=true
	else:g.gift=t.gift
	g.spawn_stage(0,false,true)
	t.realm.hide()
	t.realm.queue_free()
	chapter=i
	active=true
	replay=optional
	_repeat=complete(i)
	var branch:int=maxi(0,t.living.trail_id(t) if i==2 else t.choice(i))
	plan=Scenes.plan(t,i,branch)
	land=Land.new()
	g.add_child(land)
	t.realm=land
	land.build(t,i,branch)
	init_streets(land.blocks)
	t.kind="voyage"
	t.done=false
	t.guided=false
	t.cleared=true
	g.destination=null
	row=district if _repeat else cursor[i]/COUNT
	col=0 if _repeat else cursor[i]%COUNT
	var awaiting_report:bool=row>0 and col==0 and not _repeat and not (reports[i]&(1<<(row-1)))
	if awaiting_report:
		row-=1
		col=COUNT
	method=0 if _repeat else (methods[i]>>(2*row))&3
	crossing=not _repeat and row==3 and col==0 and promises[i]<3
	here=location(row,col) if not crossing else location(2,COUNT)
	if col==0 and method==0 and not crossing:here.y+=2.
	g.hero.position=g.floor_pos(here)
	g.camera_target=g.hero.position
	g.panel("")
	g.update_camera(1.)
	if awaiting_report and doors.result and doors.available(self,t):doors.show(self,t)
	elif awaiting_report:_speak(t,true)
	elif crossing:_crossing(t)
	else:_prepare(t)
	land.focus(here)
	g.save_game()

func _home(t):
	t.g.gift=t.g.saved_gift
	t.g.town.go_home()

func _finish(t):
	if replay:
		_home(t)
		return
	# The chapter's own set supplies the final scene and the rune lock.
	var g=t.g
	g.spawn_stage(0,false,true)
	g.panel("")
	g.update_camera(1.)
	t.seal()

func _clean(t):
	var g=t.g
	for obj in props:
		obj.hide()
		obj.queue_free()
	props.clear()
	nodes.clear()
	_person=null
	g.destination=null
	g.watch.set_sneak(false)
	t.kind="voyage"
	if not replay:t.kills+=g.foes.size()-g.alive_count()
	for f in g.foes:
		f.node.hide()
		f.node.queue_free()
	g.foes.clear()
	g.arrows.clear()
	g.bolts.clear()
	g.history.clear()
	g.dismiss()
	g.reset_combat()
	g.state="idle"
	g.phase=0.
	g.boss_enraged=false
	t.cleared=true

func _place(key:String,at:Vector2):
	var obj=land.prop(key,at)
	if obj==null:
		if key in ["question","brief","report"]:
			obj=Resident.new()
			land.add_child(obj)
			obj.setup(plan[row].speaker)
			obj.rotation.y=.48
		else:
			obj=Mark.new()
			land.add_child(obj)
			obj.setup(key)
		obj.position=Vector3(at.x,0.,at.y)
	props.append(obj)
	return obj

func _set_target(pos:Vector2):
	target=pos
	land.selected=pos

func witness()->Array:return Crossing.STORIES[chapter]

func _crossing(t):
	crossing=true
	method=(methods[chapter]>>4)&3
	if promises[chapter]>0:
		_prepare(t)
		return
	_panel(t,"crossing")
	t.speech.say(t,witness()[1],witness()[0])

func _prepare(t):
	if crossing:kind=witness()[1+promises[chapter]][0]
	else:kind="brief" if method==0 else plan[row].actions[col]
	var g=t.g
	token=chapter*89+row*11+col+(48 if crossing else 0)
	phase=0
	_clock=0.
	_wave=0
	_ward=1.
	_guarded=false
	_following=false
	highlight=-1
	_start=point(2,COUNT) if crossing else point(row,col)
	goal=point(3,0) if crossing else location(row,col+int(kind!="brief"))
	_axis=_start.direction_to(goal)
	_side=_axis.orthogonal()*(1 if token%2==0 else -1)
	_set_target(goal)
	match kind:
		"brief","question":
			_person=_place(kind,goal)
		"stealth":
			t.kind="infiltrate"
			_place("chest",goal)
			for j in 2:
				var at:=_start+_axis*(11.+11.*j)+_side*2.9
				var f=_foe(t,"scout",at)
				f.active=false
				f.road19=true
				g.aim(f.node,-_side)
			g.watch.set_sneak(true)
			# The far curb puts the player outside both cones.
			nodes=[_start+_axis*5.-_side*4.8,goal-_axis*5.-_side*4.8,goal]
			_set_target(nodes[0])
		"escort":
			_person=_place("escort",_start+_axis*1.6)
			_place("exit",goal)
			_set_target(_start+_axis*1.6)
		"trace","hunt":
			nodes=[_start+_axis*8.+_side*4.6,_start+_axis*19.-_side*4.8,goal]
			for p in nodes:_place("relic",p)
			_set_target(nodes[0])
		"search":
			nodes=[goal+Vector2.DOWN*10.,goal,goal+Vector2.UP*10.]
			_cache=(token/3+row)%3
			_searched=false
			for p in nodes:_place("search",p)
			_set_target(nodes[_cache] if method==1 else goal)
			_search=-1
		"shadow":
			nodes=[_start+_axis*9.,goal-_axis*10.,goal]
			_person=_place("escort",nodes[0])
			_person.scale=Vector3(.87,1.,.87)
			_place("relic",nodes[0])
			_set_target(nodes[0])
		"rescue","battle","ward":
			_place({"rescue":"rescue","battle":"camp","ward":"ward"}[kind],goal)
		_:
			_place(kind,goal)
	if kind in board.INPUTS:_reset_board()
	land.focus(here)

func _foe(t,role:String,at:Vector2):
	var f=t.g.spawn_enemy("archer" if role in ["archer","shaman"] else "knight",at.x,at.y)
	t.ai.configure(f,role,chapter/4)
	f.maximum=roundi(t.HP[role]*(.94+.046*chapter)*(.76 if method==3 else 1.))
	f.hp=f.maximum
	f.active=true
	t.g.aim(f.node,at.direction_to(here))
	return f

func _attack(t):
	_wave+=1
	var party:Array=t.PARTIES[(token+_wave*3)%t.PARTIES.size()]
	match kind:
		"hunt":party=["stalker","scout"] if chapter<4 else ["stalker","shaman","guard"]
		"escort":party=["worker","scout"] if token%2==0 else ["archer","worker"]
		"ward":party=party.slice(0,2) if _wave==1 else ["stalker","worker"]
		"rescue":party=["guard","archer","scout"] if token%2==0 else ["archer","worker","guard"]
	for j in party.size():
		var at:=goal-_axis*float(4+j%2*2)+_side*(j*2.6-3.)
		if kind in ["hunt","ward"]:
			at=goal+_axis*(5.+1.7*(j%2))*(-1 if _wave==2 else 1)+_side*(3.7-j*3.3)
		_foe(t,party[j],at)
	t.cleared=false
	t.g.note({"ward":"Оборона   ·   %d / 2"%_wave,"escort":"Засада на пути","hunt":"След обрывается"}.get(kind,"Дозор у цели"),1.5)

func _reset_board():
	board.configure(kind,token,chapter,title())
	highlight=-1
	if method==1:highlight=board.hint()

func _panel(t,key:String):
	screen=key
	t.g.destination=null
	t.g.panel(PAGE)

func _speak(t,ending:bool):
	kind="report" if ending else "brief"
	_panel(t,kind)
	t.speech.say(t,plan[row].answer if ending else plan[row].line,plan[row].speaker)

func conclusion()->String:
	if not _repeat and row==ROWS-1 and promises[chapter]>=3:return witness()[promises[chapter]-1][2]
	return ""

func _agree(t,boon:int):
	if boon not in [1,2,3]:return
	method=boon
	if not _repeat:
		methods[chapter]=(methods[chapter]&~(3<<(2*row))) | (method<<(2*row))
		t.g.save_game()
	_clean(t)
	t.g.panel("")
	_prepare(t)

func _resolve(t):
	var g=t.g
	if g.page==PAGE:g.panel("")
	_clean(t)
	if method==2:g.hp=mini(g.max_hp,g.hp+ceili(g.max_hp*.24))
	g.ring(here,1.9,SALT,.5)
	g.sound.play("loot")
	if crossing:
		crossing=false
		promises[chapter]+=2
		method=0
		g.save_game()
		_prepare(t)
		return
	col+=1
	if not _repeat:
		cursor[chapter]=row*COUNT+col
		g.save_game()
	if col==COUNT:_speak(t,true)
	else:_prepare(t)

func _report(t):
	var g=t.g
	if not _repeat:
		if not (reports[chapter]&(1<<row)):g.town.data.silver+=2
		reports[chapter]|=1<<row
		g.save_game()
	if _repeat or row+1>=ROWS:
		_finish(t)
		return
	g.panel("")
	row+=1
	method=0
	col=0
	g.hp=g.max_hp
	g.mana=g.max_mana
	g.potions=3+g.town.data.bag
	if row==3 and promises[chapter]<3:_crossing(t)
	else:_prepare(t)

func _escort(t,dt:float):
	var g=t.g
	var p:Vector2=g.xz(_person.position)
	var walking:bool=p.distance_to(goal)>.05 and p.distance_to(here)<5.8 and g.alive_count()==0
	_person.walking(walking)
	if walking:
		var step:=slide(p,towards(p,goal,.35)*minf(p.distance_to(goal),dt*4.45),.35)
		_person.position=g.floor_pos(step)
		_person.rotation.y=atan2(step.x-p.x,step.y-p.y)
		p=step
	if _wave==0 and p.distance_to(goal)<19.:_attack(t)
	_set_target(p.move_toward(goal,1.55))
	if _following:
		if g.destination==null and here.distance_to(target)>1.:_following=false
		elif g.alive_count()==0:g.destination=target

func _shadow(t,dt:float):
	var p:Vector2=nodes[phase]+_side*4.3*sin(_clock*(.66+.1*phase)+phase*1.8)
	_person.position=t.g.floor_pos(p)
	_person.rotation.y=0. if _side.y*cos(_clock*(.66+.1*phase)+phase*1.8)>0 else PI
	_person.walking(true)
	props[1].position=_person.position+Vector3.UP*1.38
	_set_target(p)
	if _following and t.g.destination!=null:t.g.destination=target

func _defense(t,dt:float):
	if _guarded:return
	if _wave==0:
		if here.distance_to(goal)<5.7:_attack(t)
		return
	if t.g.alive_count()==0:
		if _wave==1:_attack(t)
		return
	var safe:bool=here.distance_to(goal)<=5.5
	_ward=clampf(_ward+dt*(.16 if safe else -.12),0.,1.)
	if _ward<=.0:
		# Losing the circle changes the encounter. It does not restart the fight.
		_guarded=true
		_wave=2
		_foe(t,"guard",goal+_side*4.)
		t.g.note("Печать треснула. Останови стража!",2.)

func tick(t,dt:float):
	var g=t.g
	here=g.xz(g.hero.position)
	land.focus(here)
	_clock+=dt
	match kind:
		"battle","rescue":
			if _wave==0 and here.distance_to(goal)<14.:_attack(t)
			if _guarded and g.alive_count()==0:
				_resolve(t)
				return
		"stealth":
			if phase<2 and (here.distance_to(target)<1.15 or g.watch.alert() or here.distance_to(goal)<3.):
				phase=2 if g.watch.alert() or here.distance_to(goal)<3. else phase+1
				_set_target(nodes[phase])
				if _following and g.destination!=null:g.destination=target
		"ward":_defense(t,dt)
		"shadow":_shadow(t,dt)
		"search":
			_search=-1
			for i in nodes.size():
				if here.distance_to(nodes[i])<2.25:_search=i
		"escort":
			if phase==1:_escort(t,dt)
		"brief","question":
			_person.rotation.y=atan2(here.x-goal.x,here.y-goal.y)
	if not t.cleared and g.alive_count()==0:
		t.cleared=true
		g.arrows.clear()
		g.ring(goal,1.8,SALT,.45)

func can_use(g)->bool:
	if not active or g.page!="" or g.hp<=0:return false
	if kind=="search":return _search>=0 and (not _searched or _search==_cache)
	if kind=="escort" and phase>0:
		return g.alive_count()==0 and g.xz(_person.position).distance_to(goal)<1. and here.distance_to(goal)<2.35
	if kind=="stealth":return not g.watch.alert() and here.distance_to(goal)<2.25
	if here.distance_to(target)>2.25:return false
	if kind in ["battle","ward"]:return g.alive_count()==0 and _wave>0 and (kind!="ward" or _wave==2)
	if kind=="rescue":return not _guarded
	if kind=="hunt" and phase==2:return g.alive_count()==0 and _wave>0
	return true

func _use(t):
	var g=t.g
	if not can_use(g):return
	g.destination=null
	_following=false
	if kind in board.INPUTS:
		_panel(t,"puzzle")
		if kind=="question":t.speech.say(t,board.prompt,plan[row].speaker)
		return
	match kind:
		"brief":
			_speak(t,false)
			return
		"escort":
			if phase==0:
				phase=1
				_set_target(_start+_axis*3.2)
				_guide(t)
				return
		"shadow","trace","hunt":
			if phase<2:
				if kind!="shadow":props[phase].hide()
				g.ring(target,1.6,SALT,.4)
				phase+=1
				_set_target(nodes[phase])
				if kind=="hunt" and phase==2:_attack(t)
				if kind=="shadow":_shadow(t,0.)
				return
		"search":
			if _search!=_cache:
				_searched=true
				g.note("След ведёт "+("на север" if _search<_cache else "на юг"),2.)
				_set_target(nodes[_cache])
				return
		"rescue":
			props[0].activate()
			_guarded=true
			if g.alive_count()>0:
				g.invulnerable=maxf(g.invulnerable,5.)
				g.ring(here,2.2,SALT,1.)
				g.note("Пленник на воле   ·   Щит на 5 с",2.)
				_set_target(goal)
				return
	_resolve(t)

func _guide(t):
	_following=true
	t.g.destination=target

func title()->String:
	if crossing and promises[chapter] in [1,2]:return witness()[1+promises[chapter]][1]
	if kind in ["brief","report"]:return plan[row].title
	return plan[row].names[col]

func hint(g)->String:
	match kind:
		"brief":return "Поговори с проводником"
		"stealth":return "Тревога! Отбейся" if g.watch.alert() else "Иди по краю, вне лучей"
		"search":return ["Южный тайник","Средний тайник","Северный тайник"][_cache]
		"trace","shadow","hunt":
			if kind=="hunt" and g.alive_count()>0:return "Настигни стаю"
			return ("Коснись Тени" if kind=="shadow" else "Ищи следы")+"   ·   %d/3"%(phase+1)
		"escort":
			if phase==0:return "Подойди к спутнику"
			if g.alive_count()>0:return "Разбей засаду"
			return "Вернись к спутнику" if here.distance_to(target)>5. else "Не отставай от спутника"
		"rescue":
			if _guarded:return "Добейся победы"
			return "Открой клетку ради щита"
		"battle":return "Врагов в строю   ·   %d"%g.alive_count() if _wave>0 and g.alive_count()>0 else "Займи позицию"
		"ward":
			if _guarded:return "Останови подмогу"
			if _wave>0:return "Волна %d/2   ·   Печать %d%%"%[_wave,ceili(100.*_ward)]
			return "Держись у печати"
	return LABEL[kind]

func back(t):
	t.speech.stop()
	if not active:
		if screen=="districts":screen="archives"
		else:t.g.panel(_origin)
	elif screen in ["crossing",doors.PAGE]:return
	elif screen in ["report","letter"]:_close_report(t)
	else:t.g.panel("")
	t.g.hud.queue_redraw()

func _close_report(t):
	if screen=="report" and doors.available(self,t):
		doors.show(self,t)
	elif screen=="report" and conclusion()!="":
		_panel(t,"letter")
		t.speech.say(t,conclusion(),witness()[0])
	else:_report(t)

func command(t,cmd:String)->bool:
	var g=t.g
	if active and replay and g.page in ["pause","dead"]:
		if cmd=="home":
			_home(t)
			return true
		if cmd=="retry" and g.page=="dead":
			_launch(t,chapter,true,row)
			return true
	if cmd=="voy_routes":
		if g.page in ["trail_map","trail_final"] and not t.active and not t.resume_trail and t.progress(0)>0:
			_origin=g.page
			_panel(t,"archives")
		return true
	if active and cmd in ["trail_go","trail_pin","trail_use"]:cmd="voy_use" if cmd=="trail_use" else "voy_go"
	if not cmd.begins_with("voy_"):return false
	if g.page=="" and active:
		match cmd:
			"voy_use":_use(t)
			"voy_go","voy_pin":
				if can_use(g):_use(t)
				elif g.destination!=null and _following:
					g.destination=null
					_following=false
				else:_guide(t)
			"voy_map":_panel(t,"map")
		return true
	if g.page!=PAGE:return true
	if screen==doors.PAGE:
		doors.command(self,t,cmd)
		return true
	if cmd=="voy_back":
		back(t)
		return true
	if not active:
		var id:=cmd.get_slice("_",2)
		if not id.is_valid_int():return true
		var i:=int(id)
		if screen=="archives" and cmd.begins_with("voy_trip_") and i>=0 and i<mini(SIZE,t.progress(0)):
			if complete(i):
				chapter=i
				plan=Scenes.plan(t,i,maxi(0,t.living.trail_id(t) if i==2 else t.choice(i)))
				screen="districts"
			else:_launch(t,i,true)
		elif screen=="districts" and cmd.begins_with("voy_district_") and i in range(ROWS):_launch(t,chapter,true,i)
		g.hud.queue_redraw()
		return true
	match screen:
		"brief":
			if cmd.begins_with("voy_boon_"):_agree(t,cmd.get_slice("_",2).to_int())
		"crossing":
			if cmd in ["voy_path_1","voy_path_2"]:
				promises[chapter]=int(cmd.right(1))
				g.save_game()
				g.panel("")
				_prepare(t)
		"report","letter":
			if cmd=="voy_next":_close_report(t)
		"map":
			if cmd=="voy_walk":
				g.panel("")
				_guide(t)
		"puzzle":
			if cmd=="voy_hint":highlight=board.hint()
			if cmd=="voy_reset":_reset_board()
			if cmd.begins_with("voy_key_") and cmd.get_slice("_",2)==str(board.version):
				highlight=-1
				var key:=cmd.get_slice("_",3)
				if key.is_valid_int() and board.press(key.to_int()):_resolve(t)
	g.hud.queue_redraw()
	return true

func draw_task(t,h,y:int):ui.draw_task(self,t,h,y)
func draw(t,h):ui.draw(self,t,h)
