extends RefCounted
## The trail owns this ledger. No reference back to the running world is kept.
const V=preload("voices.gd")
const Aid=preload("aid28.gd")
const March=preload("march.gd")
const PAGE="trail_company"
const OPEN_FROM=["trail_map","trail_reward","trail_final","pause"]
const BASE_DELAY=[12.,7.,13.,21.,18.]
const ENTRY=[1,5,1,4,10]
var party:=[]
# Two requests per person, each advancing from offered to accepted to report.
# State 6 closes the story. An old save starts with every offer intact.
var requests:=[0,0,0,0,0]
var delay:=[0.,0.,0.,0.,0.]
var embers=preload("embers30.gd").new()
var mercy=preload("mercy30.gd").new()
var tactics=preload("orders30.gd").new()
var vows=preload("vows30.gd").new()
var march:=March.new()
var camp=preload("camp.gd").new()
var selected:=0
var previous:="trail_map"
var message:=""
var signal_step:=-1
var replies:=[]

func name_of(i:int)->String:
	return V.NAMES[i] if i>=0 and i<V.NAMES.size() else ""

func has(i:int)->bool:return i in party

func _known(i:int,progress:int,first:int,met:bool)->bool:
	if i<0 or i>=ENTRY.size():return false
	if i<2 and first==i:return true
	return met or progress>ENTRY[i]

func unlocked(t,i:int)->bool:
	return i>=0 and i<ENTRY.size() and _known(i,t.progress(0),t.choice(0),t.choice(ENTRY[i])>=0)

func absent(i:int)->bool:return i==embers.absent or vows.absent(i)

func clear():
	march.clear()
	tactics.clear()
	replies.clear()
	delay.fill(0.)
	signal_step=-1

func detach(i:int):
	party.erase(i)
	march.dismiss(i)
	replies.erase(i)
	if party.is_empty():march.clear()

func fresh():
	clear()
	embers.fresh()
	mercy.fresh()
	tactics.fresh()
	vows.fresh()
	camp.start()
	party.clear()
	requests.fill(0)
	selected=0
	message=""
	previous="trail_map"

func write(cfg:ConfigFile):
	embers.write(cfg)
	mercy.write(cfg)
	tactics.write(cfg)
	vows.write(cfg)
	for j in 2:cfg.set_value("chronicle","companion_"+str(j),party[j] if j<party.size() else -1)
	for i in requests.size():cfg.set_value("chronicle","favour_"+str(i),requests[i])

func read_save(cfg:ConfigFile):
	fresh()
	var stage=cfg.get_value("path","quest",0)
	var first=cfg.get_value("chronicle","answer_0",-1)
	if not stage is int or stage<0 or stage>36:stage=0
	if not first is int or first not in [0,1]:first=-1
	var known:=[false,false,false,false,false]
	for i in requests.size():
		var met=cfg.get_value("chronicle","answer_"+str(ENTRY[i]),-1)
		if not _known(i,stage,first,met is int and met in [0,1]):continue
		known[i]=true
		var value=cfg.get_value("chronicle","favour_"+str(i),0)
		if value is int and value>=0 and value<=6:requests[i]=value
	embers.read_save(cfg,known[1] and known[2])
	mercy.read_save(cfg,known[mercy.PRIEST])
	tactics.read_save(cfg)
	vows.read_save(cfg,known)
	for j in 2:
		var i=cfg.get_value("chronicle","companion_"+str(j),-1)
		if not i is int or i<0 or i>=ENTRY.size() or i in party or absent(i):continue
		var met=cfg.get_value("chronicle","answer_"+str(ENTRY[i]),-1)
		if _known(i,stage,first,met is int and met in [0,1]):party.append(i)

func reaction(t,i:int)->String:
	if i==2 and t.choice(2)<0 and t.living.trail_id(t)>=0:
		return ["Я слышал его голос из ящика. Как тогда голос сына.","Я звал дозор за помощью. Они и меня закуют?","Как брат отличит сестру от эха?","Две тени. Проверь, которая из них твоя.","Выходит, мы платили стражу за молчание.","Если весовщик жив, он расскажет, кто подменял пломбы."][t.living.trail_id(t)]
	for row in V.MEMORY[i]:
		var answer:int=t.choice(row[0])
		if answer in [0,1]:return row[2+answer]
	return "У старой дороги много поворотов. Наш ещё впереди."

func trust(t,i:int)->int:
	var score:=1
	for row in V.MEMORY[i]:
		var answer:int=t.choice(row[0])
		if answer in [0,1]:score+=1 if answer==row[1] else -1
	var value:=clampi(score,0,2)+int(requests[i]/3)
	if i==1:
		value=clampi(value+[0,1,-1,1][t.imprint.lamp.custody]-int(t.ford.witness==2),0,4)
	var broken:bool=i==4 and vows.choices[i]==1 and vows.progress[i] in [1,2]
	return clampi(value+mercy.trust(i)-int(broken),0,4)

func _seconds(t,i:int)->float:
	return BASE_DELAY[i]*(1.-.085*trust(t,i))*(.90 if vows.brisk(i) else 1.)

func _speak(t):
	t.speech.stop()
	if not unlocked(t,selected) or absent(selected):return
	if selected==1 and t.choice(5)<0:return # The shard has not returned his voice yet.
	var state:int=requests[selected]
	var task:Array=V.REQUESTS[selected][mini(1,state/3)]
	var part:String=task[4] if state in [2,5,6] else task[1]
	t.speech.say(t,reaction(t,selected)+" "+part,name_of(selected))

func back(t):
	if t.g.page==PAGE:t.g.panel(previous)

func command(t,cmd:String)->bool:
	if not cmd.begins_with("company23"):return false
	var g=t.g
	if not g.has_save:return true
	if cmd=="company23":
		if g.page not in OPEN_FROM or (g.page=="pause" and not t.active):return true
		previous=g.page
		camp.start()
		message=""
		if not unlocked(t,selected):
			for i in ENTRY.size():
				if unlocked(t,i):
					selected=i
					break
		g.panel(PAGE)
		_speak(t)
		return true
	if g.page!=PAGE:return true
	message=""
	if cmd=="company23_back":
		back(t)
		return true
	for i in ENTRY.size():
		if cmd=="company23_view"+str(i):
			selected=i
			camp.start()
			_speak(t)
			g.hud.queue_redraw()
			return true
	if cmd.begins_with("company23_order"):
		if not party.is_empty() and camp.task<0:
			for i in tactics.ORDERS.size():
				if cmd!="company23_order"+str(i):continue
				tactics.order=i
				message=tactics.HINTS[i]
				g.save_game()
				break
		g.hud.queue_redraw()
		return true
	if not unlocked(t,selected) or absent(selected):return true
	# Bind buttons to both the person and the displayed state. A late tap
	# cannot dismiss the next recruit or sign a second promise.
	var state:int=requests[selected]
	if camp.task>=0:
		if cmd=="company23_stop":camp.start()
		elif has(selected) and state in [1,4] and t.progress(0)>=36 and camp.choose(cmd):
			camp.start()
			_report(t,selected)
		g.hud.queue_redraw()
		return true
	if cmd=="company23_camp" and has(selected) and state in [1,4] and t.progress(0)>=36:
		t.speech.stop()
		camp.start(selected*2+state/3)
		g.hud.queue_redraw()
		return true
	if cmd=="company23_add"+str(selected) and not has(selected):
		if party.size()>=2:
			message="Сначала оставь одного из спутников в лагере."
		else:
			party.append(selected)
			g.save_game()
	elif cmd=="company23_drop"+str(selected) and has(selected):
		detach(selected)
		g.save_game()
	elif cmd=="company23_talk%d_%d"%[selected,state] and state in [0,2,3,5]:
		# A reply belongs to this particular exchange, once play resumes.
		# Never queue ambient lines while planning a quest from the map.
		if t.active and previous=="pause" and has(selected):
			replies.erase(selected)
			replies.append(selected)
		requests[selected]+=1
		t.speech.stop()
		if state==2:_speak(t)
		if state%3==2:message="Доверие выросло. Помощь в пути доступна чаще."
		elif not has(selected):message="Возьми спутника в отряд для этой просьбы."
		g.save_game()
	g.hud.queue_redraw()
	return true

func _report(t,i:int):
	requests[i]+=1
	t.g.note("%s   ·   Поговори со спутником в отряде"%V.REQUESTS[i][requests[i]/3][0],2.5)
	t.g.save_game()

func _fulfilled(t,i:int)->bool:
	match i*10+requests[i]:
		1:return t.kind=="craft"
		4:return t.kind in ["walk","escort","ward"]
		11:return t.kind=="listen" and t.misses==0
		14:return t.kind=="trace" and t.completed==3
		24:return t.kind=="boss"
		31:return t.kind=="rescue"
		# Match all combat chests in Trail.prepare, excluding stealth.
		34:return t.kind in ["hunt","ambush","boss"] and t.g.hp>=t.g.max_hp*.8
		41:return t.kind=="beacon" and t.light_clock<=15.
		44:return t.kind=="ambush" and t.second_party and t.g.hp>=t.g.max_hp*.5
	return false

func _finish(t):
	# A checkpoint stays complete for several ticks. Record both promises
	# together before the game advances. Neither can trigger again.
	var first:=-1
	for i in party:
		if not _fulfilled(t,i):continue
		if first<0:
			first=i
			continue
		requests[first]+=1
		requests[i]+=1
		t.g.note("Ждут ответа   ·   %s и %s"%[name_of(first),name_of(i)],2.5)
		t.g.save_game()
		return
	if first>=0:_report(t,first)

func _reply(t,here:Vector2):
	var g=t.g
	if replies.is_empty() or g.notice_time>0. or g.alive_count()>0 or t.done:return
	var i:int=replies[0]
	if not has(i):
		replies.pop_front()
		return
	var m:Dictionary=march.members[i]
	if m.act>0. or m.walk or here.distance_squared_to(g.xz(m.node.position))>12.25:return
	if t.kind=="infiltrate" or t.voyage.active and t.voyage.kind=="stealth":return
	replies.pop_front()
	var spoken:bool=i!=1 or t.choice(5)>=0
	var voice:=i+1 if i>=2 else (i if spoken else 2)
	# A request can finish before a quiet spot is reached. Play the
	# accepted line until the player actually hands in the request.
	m.answer=[0,0,0,1,2,2,3][requests[i]]
	var line:String=V.ROADSIDE[voice][m.answer]
	m.spoken=spoken
	if i<2:March.Signals.cue(m,here,true)
	else:March.Relief.cue(m,here,true)
	g.note(name_of(i)+"   ·   "+line,3.8)
	if spoken:t.speech.say(t,line,name_of(i))

func tick(t,dt:float):
	var g=t.g
	if dt<=0. or party.is_empty() or not t.active or g.page!="" or g.hp<=0:return
	tactics.tick(dt)
	for i in delay.size():delay[i]=maxf(0.,delay[i]-dt)
	march.move(t,party,dt)
	if t.done:
		_finish(t)
		return
	if t.kind=="infiltrate" and not g.watch.alert():return
	var here:Vector2=g.xz(g.hero.position)
	for i in party:
		if delay[i]>0. or tactics.recovery[i]>0.:continue
		var at:Vector2=g.xz(march.members[i].node.position)
		if at.distance_squared_to(here)>(49. if vows.spare(i) else 36.):continue
		match i:
			0:
				var nearest:Dictionary={}
				var radius:=3.45*3.45
				for trap in t.traps:
					var d:=here.distance_squared_to(trap.at)
					if trap.model.visible and d<radius:
						nearest=trap
						radius=d
				if not nearest.is_empty():
					nearest.model.activate()
					_help(t,i,nearest.at,"Растяжка снята")
			1:
				if t.kind=="listen" and t.signal_id>=0 and t.signal_id<t.points.size():
					var goal:Vector2=t.points[t.signal_id].at
					if t.guided:g.destination=goal
					if signal_step!=t.step or here.distance_squared_to(goal)<60.:
						signal_step=t.step
						for n in range(1,5):g.ring(here.lerp(goal,n*.2),.43,V.COLORS[i],1.)
						_help(t,i,goal,"Знак № %d"%(t.signal_id+1))
			2:
				for f in g.foes:
					if f.dead or not f.active or f.kind=="boss" or f.stun>0. or f.wind<=f.duration*.34:continue
					var p:Vector2=g.xz(f.node.position)
					if p.distance_squared_to(here)>3.6*3.6:continue
					f.stun=1.2
					f.wind=0.
					_help(t,i,p,"Замах прерван")
					if requests[i]==1:_report(t,i)
					break
			3:
				if g.hp>=.6*g.max_hp:continue
				for f in g.foes:
					if not f.dead and f.active and here.distance_squared_to(g.xz(f.node.position))<64.:
						var hp:float=roundf(g.max_hp*.16)
						g.hp=minf(g.hp+hp,g.max_hp)
						_help(t,i,here,"+%d здоровья"%int(hp))
						break
			4:
				var near:=[]
				for f in g.foes:
					if not f.dead and f.active and here.distance_squared_to(g.xz(f.node.position))<4.5*4.5:near.append(f)
				if near.size()>=2:
					for f in near:
						if f.kind!="boss":f.shove+=here.direction_to(g.xz(f.node.position))*6.
					var before:=floori(g.mana)
					g.mana=minf(g.max_mana,g.mana+21.)
					var gained:=floori(g.mana)-before
					_help(t,i,here,"Отбой   +%d маны"%gained if gained>0 else "Отбой")

	if not replies.is_empty():_reply(t,here)

func _help(t,i:int,at:Vector2,text:String,link:=true):
	delay[i]=_seconds(t,i)
	var m:Dictionary=march.members[i]
	if i<2:March.Signals.cue(m,at)
	else:March.Relief.cue(m,at)
	m.caption=text
	m.remaining=Aid.HOLD
	var g=t.g
	var color:Color=V.COLORS[i]
	g.ring(at,4.4 if i==4 else 1.35,color,.85)
	g.sparks(at,color)
	if link:tactics.combine(t,i,at)

func _fit(t,h,s:String,p:Vector2,size:int,col:Color,width:=656.):
	t.journal.fit(h,s,p,size,width,col,h.BODY)

func draw(t,h):
	var c:Vector2=(h.size*.5).round()
	var screen:=Rect2(Vector2.ZERO,h.size)
	var tex:Vector2=t.journal.MAP.get_size()
	var crop:Vector2=h.size/maxf(h.size.x/tex.x,h.size.y/tex.y)
	h.draw_texture_rect_region(t.journal.MAP,screen,Rect2((tex-crop)*.5,crop))
	h.grad(screen,Color("10192195"),Color("040a12ea"),true)
	h.draw_texture_rect(h.vignette,screen,false)
	var l:=c+Vector2(-380,0)
	var r:=c+Vector2(211,0)
	t.journal._frame(h,Rect2(l-Vector2(198,278),Vector2(396,556)))
	t.journal._frame(h,Rect2(r-Vector2(367,278),Vector2(734,556)))
	h.words("Спутники",c+Vector2(0,-319),48,h.IVORY,h.TITLE)
	h.words("В походе   ·   %d / 2"%party.size(),l+Vector2(0,-233),22,h.HIGHLIGHT)
	for i in ENTRY.size():
		var pos:=l+Vector2(0,-158+91*i)
		var b:=Rect2(pos-Vector2(174,39),Vector2(348,78))
		var open:=unlocked(t,i)
		var col:Color=V.COLORS[i] if open else Color("afaba3")
		var cmd:="company23_view"+str(i)
		h.zones[cmd]=b
		h.draw_colored_polygon(h.bevel(b,9),Color(col,.16 if i==selected else (.09 if b.has_point(h.hover) else .036)))
		h.rim(b,9,col if i==selected else Color(h.BRASS,.58),h.BRASS if i==selected else Color(h.BRASS,.23))
		h.gem(pos+Vector2(-147,0),10.,col)
		if not has(i):h.gem(pos+Vector2(-147,0),7.,h.INK)
		h.words(name_of(i),pos+Vector2(-122,-12),25,h.IVORY if open else col,h.TITLE,0.)
		var label:String="В отряде" if has(i) else ("В лагере" if open else "Ещё не встречен")
		if absent(i):label="Ушёл к колоколу" if vows.absent(i) else "Вышел один"
		elif has(i) and tactics.recovery[i]>0.:label="Ранен   ·   %d с"%ceili(tactics.recovery[i])
		elif requests[i] in [2,5]:label="Ждёт ответа"
		elif requests[i] in [1,4]:label+="   ·   Есть просьба"
		h.words(label,pos+Vector2(-122,15),16,col,h.BODY,0.)
	h.button("company23_back","Назад",l+Vector2(0,318),260,false,56.)
	if not party.is_empty() and camp.task<0:tactics.draw(h,r+Vector2(0,318.))
	var i:=selected
	var accent:Color=V.COLORS[i]
	h.words(name_of(i)+"   ·   "+V.JOBS[i],r+Vector2(0,-226),36,h.IVORY,h.TITLE)
	_fit(t,h,V.HELP[i],r+Vector2(0,-176),20,accent)
	h.linework(r+Vector2(0,-139),296.)
	if not unlocked(t,i):
		var chapter:int=0 if i<2 and t.choice(0)<0 and t.progress(0)==0 else ENTRY[i]
		h.words("Знакомство",r+Vector2(0,-30),32,h.HIGHLIGHT,h.TITLE)
		_fit(t,h,"Глава %d   ·   «%s»"%[chapter+1,t.Story.JOURNEYS[chapter].name],r+Vector2(0,22),22,h.IVORY)
		if chapter==0:_fit(t,h,"Первым к тебе присоединится тот, кому поможешь у завала.",r+Vector2(0,74),19,accent)
		return
	if absent(i):
		_fit(t,h,"Ушёл один",r+Vector2(0,-30),32,h.HIGHLIGHT)
		_fit(t,h,"На запад от Ясного города. Разбей лагерь "+(vows.PLACES[2] if vows.absent(i) else embers.marker())+".",r+Vector2(0,24),19,h.IVORY)
		_fit(t,h,"У костра выбери «Личные главы»." if vows.absent(i) else "У костра выбери «Поиски».",r+Vector2(0,75),21,accent)
		return
	if camp.task>=0:
		camp.draw(t,h,r,accent)
		return
	_fit(t,h,"Доверие   %d / 4      ·      Помогает раз в %.1f с"%[trust(t,i),_seconds(t,i)],r+Vector2(0,-101),19,h.HIGHLIGHT)
	var reply:String=reaction(t,i) if vows.item(i).is_empty() else "В походе  ·  "+vows.item(i)
	_fit(t,h,reply,r+Vector2(0,-61),22,h.IVORY)
	var state:int=requests[i]
	var part:=mini(1,state/3)
	var task:Array=V.REQUESTS[i][part]
	var progress:="Обе просьбы выполнены" if state==6 else "Просьба %d / 2"%(part+1)
	h.words(progress+"   ·   "+task[0],r+Vector2(0,9),29,h.HIGHLIGHT,h.TITLE)
	_fit(t,h,task[4] if state in [2,5,6] else task[1],r+Vector2(0,54),21,h.IVORY)
	var tip:String=task[2] if state in [0,1,3,4] else "Доверие вырастет после разговора."
	if state in [0,1,3,4] and t.progress(0)>=36:tip="После финала можно выполнить просьбу в лагере со спутником."
	if state==6:tip="Вы вместе прошли оба испытания."
	_fit(t,h,tip,r+Vector2(0,96),19,accent)
	var add:=not has(i)
	h.button(("company23_add" if add else "company23_drop")+str(i),"Взять в отряд" if add else "Оставить в лагере",r+Vector2(-167,174),307,add and party.size()<2)
	if state in [0,2,3,5]:
		var answer:String=task[3] if state in [0,3] else ("Что дальше?" if state==2 else "Спасибо, друг")
		h.button("company23_talk%d_%d"%[i,state],answer,r+Vector2(167,174),307,true)
	elif state in [1,4] and t.progress(0)>=36 and has(i):
		h.button("company23_camp","Помочь в лагере",r+Vector2(167,174),307,true)
	else:
		_fit(t,h,"Просьба принята" if state!=6 else "История завершена",r+Vector2(167,174),20,accent,299.)
	var status:="Просьбы засчитываются, пока спутник в отряде."
	if tactics.order!=tactics.AUTO:status=tactics.HINTS[tactics.order]
	if add and party.size()>=2:status="Отряд полон. Сначала оставь спутника в лагере."
	if not message.is_empty():status=message
	_fit(t,h,status,r+Vector2(0,232),18,h.IVORY)
