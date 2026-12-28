extends RefCounted
## A conversation lives until the player commits an actual trail decision.
## Only the trail commits the evidence and the fork to the save file.
const Text=preload("res://voices23/testimony.gd")
const Speaker=preload("res://voices23/speaker.gd")
const INK=Color("0a131d")
const JADE=Color("93e6d1")
const SILVER=Color("c2d3db")
const PREFIX="trail_voice_"
var portrait=preload("res://residents/dialogue.gd").new()
var actor:Speaker
var clue:=0
var chapter:=-1
var phase:="open"
var _serial:=0
var _cache:={}
var _story:Dictionary
var _options:Dictionary={}
var _line:=""
var _topic:=""
var _tint:=JADE

func close():
	_serial+=1
	portrait.close()
	actor=null
	chapter=-1
	_options.clear()

func enter(t):
	close()
	clue=0
	if t.index<0 or t.index>=Text.SCENES.size():return
	chapter=t.index
	_story=Text.SCENES[chapter]
	_tint=[Color("82ccf1"),Color("96e0ba"),Color("ffbf86")][chapter/4]
	_say(t,"open")
	# A restored case can first be encountered during HUD drawing.
	if DisplayServer.get_name()!="headless":
		_show_actor.call_deferred(t.g,_serial)

func _show_actor(game,request:int):
	if request!=_serial or not is_instance_valid(game) or not game.is_inside_tree():return
	if game.page!="trail_case" or not portrait.setup_view(game,_tint):return
	actor=Speaker.new()
	portrait.view.add_child(actor)
	actor.prepare(_story.role,chapter)
	actor.respond(phase)
	var camera:Camera3D=portrait.view.get_camera_3d()
	camera.size=1.46
	camera.look_at(Vector3(0,1.41,0))
	portrait.view.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE

func _offer(action:String,label:String):
	_options[PREFIX+str(chapter)+"_"+phase+"_"+action]=[action,label]

func _memory(t):
	if chapter==0:
		_offer("memory",_story.aside[0])
		return
	var m:Array=Text.MEMORY[chapter]
	var earlier:int=t.choice(m[0])
	if earlier not in [0,1]:return
	var ally:bool=t.company.has(m[1])
	var proof:int=t.evidence(m[0])
	if ally or proof or chapter in [1,6,11]:
		var tag:String=t.company.name_of(m[1])+" рядом" if ally else ["Память","Показание","Улика"][proof]
		_offer("memory",tag+"   ·   "+m[2+earlier])

func _say(t,action:String):
	_options.clear()
	phase=action
	if is_instance_valid(actor):actor.respond(action)
	var job:int=t.g.build.job
	var trick:String=t.g.build.JOBS[job]+"   ·   "+_story.tricks[job]
	match action:
		"open","memory":
			if action=="open":
				_line=_story.open
				if chapter==1:
					_line=Text.SCALE[clampi(t.lead23,0,3)]+_line
					if t.lead23==1:_line=Text.SCALE[1]+"Под досками голос мастера. Сам он рядом, губы сжаты. Снять пломбу или звать дозор?"
					if t.lead23==2:_line=Text.SCALE[2]+"За решёткой девушка шепчет «Я Мира». Из телеги ей вторит тот же голос. Брат ждёт её у моста."
					if t.lead23==3:_line=Text.SCALE[3]+"Из щели выпал ключ на синей нитке. В подвале кто-то зовёт. Телега уже тронулась!"
				_topic="Свидетель"
				if chapter==0:
					if t.g.town.data.gate33&2:_topic="Звук в трубе"
					elif t.g.town.data.gate33&1:_topic="Сын стража"
			else:
				_line=_story.aside[1] if chapter==0 else Text.MEMORY[chapter][4]
				_topic="След Миры" if chapter==0 else "Прежняя встреча"
			var question:String=_story.ask
			if chapter==0 and t.g.town.data.gate33&2:
				question="У ворот дрожала труба. И здесь тоже?"
			_offer("ask",question)
			_offer("trick",trick)
			if action=="open":
				_memory(t)
				if chapter==0 and t.g.town.data.gate33&1:_offer("lamp","Ты видел сына стража с мятым фонарём?")
			else:_offer("open","Вернёмся к тому, что здесь случилось.")
		"lamp":
			_line=t.voyage.doors.NOTE
			_topic="Ламповая"
			_offer("ask","А кто стукнул в восьмой раз?")
			_offer("trick",trick)
			_offer("open","Вернёмся к завалу.")
		"ask":
			_line=_story.tell
			_topic="Проверь догадку"
			for i in 2:
				_offer("right" if i==_story.right else "wrong",_story.guess[i])
			_offer("trick",trick)
		"wrong":
			_line=_story.no
			_topic="Что-то не сходится"
			_offer("right",_story.guess[_story.right])
			_offer("trick",trick)
			_offer("ask","Повтори, пожалуйста.")
		"right","trick","aside":
			if action=="aside":
				_line=_story.aside[1]
				_topic="Личный разговор"
				_offer("right" if clue==1 else "trick","Вернёмся к делу.")
			else:
				clue=1 if action=="right" else 2
				_topic=_story.fact if clue==1 else _story.trace
				_line=_story.yes if clue==1 else _story.trick
				_offer("aside",_story.aside[0])

func command(t,cmd:String)->bool:
	if not cmd.begins_with(PREFIX):return false
	# Ignore late touches from a closed page or a previous exchange.
	if chapter==t.index and t.g.page=="trail_case" and t.kind=="meet" and t.active and _options.has(cmd):
		_say(t,_options[cmd][0])
		t.speech.say(t,_line,_story.speaker)
		t.g.hud.queue_redraw()
	return true

# Cache typesetting only. The HUD repaints while the actor is moving.
func _wrap(h,words:String,width:float)->Array:
	if _cache.has(words):return _cache[words]
	var rows:=[]
	var px:=27
	while px>=20:
		rows.clear()
		var row:=""
		for word in words.split(" "):
			var next:String=row+" "+word if not row.is_empty() else word
			if h.BODY.get_string_size(next,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width:
				rows.append(row)
				row=word
			else:row=next
		rows.append(row)
		if rows.size()<=4:break
		px-=1
	var layout:=[px,rows]
	_cache[words]=layout
	return layout

func _card(t,h,p:Vector2):
	var rect:=Rect2(p-Vector2(183,202),Vector2(366,480))
	h.grad(rect,Color(_tint,.17),Color(INK,.87),true)
	for r in [134.,148.]:h.draw_circle(p,r,Color(_tint,.41),false,1.2,true)
	for n in 40:
		var d:=Vector2.from_angle(n*TAU/40.)
		h.draw_line(p+d*137.,p+d*(158. if n%5==0 else 145.),Color(_tint,.54),1.5,true)
		if n%5==0:h.gem(p+d*161.,3.,_tint)
	if is_instance_valid(portrait.view):
		h.draw_texture_rect(portrait.view.get_texture(),Rect2(rect.position+Vector2(5,0),Vector2(356,408)),false)
	h.grad(Rect2(p+Vector2(-183,115),Vector2(366,94)),Color(INK,0.),INK,true)
	h.draw_rect(Rect2(p+Vector2(-183,209),Vector2(366,69)),INK)
	t.journal.fit(h,_story.speaker,p+Vector2(0,202),38,340,h.HIGHLIGHT,h.TITLE)
	t.journal.fit(h,_topic,p+Vector2(0,244),21,342,_tint,h.BODY)
	h.rim(rect.grow(3),9,h.BRASS,Color("63513c"))

func draw(t,h):
	if chapter!=t.index:enter(t)
	if chapter<0:return
	var q:Dictionary=t.Story.JOURNEYS[chapter]
	var c:Vector2=(h.size*.5).round()
	var x:=c+Vector2(198,0)
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("030711ac"))
	t.journal._frame(h,Rect2(c-Vector2(595,331),Vector2(1190,662)))
	_card(t,h,c+Vector2(-378,-97))
	h.words("ЦЕНА ИМЕНИ    ·    ГЛАВА %02d    ·    %s"%[chapter+1,t.Story.REGIONS[chapter/4].to_upper()],x+Vector2(0,-291),17,h.GOLD)
	t.journal.fit(h,q.name,x+Vector2(0,-247),42,714,h.IVORY,h.TITLE)
	var lines:=_wrap(h,_line,705.)
	var center_y:=-170 if _options.size()>3 else -151
	var start:=x+Vector2(-351,center_y-(lines[1].size()-1)*17)
	for j in lines[1].size():
		h.words(lines[1][j],start+Vector2(0,34*j),lines[0],h.IVORY,h.BODY,0.)
	if clue:
		var proof:="Показание записано" if clue==1 else "Улика добыта"
		var hint:="Сохранится вместе с решением."
		if chapter==9 and clue==2:hint="По книге можно будет миновать дозор."
		if chapter<3:
			var count:=1
			for i in chapter:
				if t.evidence(i)>0:count+=1
			hint="Для обвинения Сборщика   %d / 2"%mini(2,count)
			if chapter==1 and clue==2 and t.lead23!=3:hint+="     ·     Короткий путь"
		h.grad(Rect2(x+Vector2(-362,-59),Vector2(724,99)),Color(_tint,.12),Color(_tint,.03),true)
		h.words(proof,x+Vector2(0,-29),27,JADE,h.TITLE)
		h.words(hint,x+Vector2(0,9),21,SILVER)
	var spacing:=60. if _options.size()>3 else 69.
	var y:=92. if clue else 93.-(_options.size()-1)*spacing
	for id in _options:
		h.button(id,_options[id][1],x+Vector2(0,y),716,false,51 if _options.size()>3 else 57)
		y+=spacing
	var phrase:="Принять решение   ·   выбор сохранится" if clue else "Действовать сейчас   ·   без улики"
	h.words(phrase,x+Vector2(0,158),19,h.GOLD)
	for i in 2:
		var answer:Array=t.living.answer(t,chapter,i)
		var at:=x+Vector2((i-.5)*366.,221)
		h.button("trail_decide"+str(i),answer[0],at,350,true,70)
		var task:String=t.CRAFT[t.g.build.job] if answer[1]=="craft" else t.LABEL[answer[1]]
		t.journal.fit(h,task,at+Vector2(0,65),19,351,JADE,h.BODY)
	h.button("trail_back","Назад",c+Vector2(-474,247),151,false,62)
	h.button("film23_replay","Сцена",c+Vector2(-294,247),184,false,62)
