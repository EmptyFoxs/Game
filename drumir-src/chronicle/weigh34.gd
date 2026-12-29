extends RefCounted

# Side by side with the original indoor encounter. The inventory of clues,
# the six outcomes and the next chapter's opening remain shared.
const Set34=preload("res://chronicle/weighset34.gd")
const Testimony=preload("res://voices23/testimony.gd")
const MERCHANT=Testimony.SCENES[1]
const EVENTS=[
	"Под досками голос мастера. Сам он рядом, губы сжаты. Снять пломбу или звать дозор?",
	"За решёткой девушка шепчет «Я Мира». Из телеги ей вторит тот же голос. Брат ждёт её у моста.",
	"Из щели выпал ключ на синей нитке. В подвале кто-то зовёт. Телега уже тронулась!"]
const SITE=["Ящик под навесом","Караульная будка","Девушка у решётки","Двойная тень","Колея у кузницы","Подвал весовщика"]
const END_POINT=["passage0","passage3","passage0","passage0","passage2","passage3"]
const TASK=[
	["Две половины воска держатся на нитке.","Если тронуть медь, голос умолкнет.","Подведи лезвие под воск, сохрани оттиск.","Поддеть пломбу","Перерезать нить"],
	["Мастер без пропуска прячется под навесом.","Дозор требует назвать, чей голос внутри.","Кого назовёшь, того уведут.","Назвать мастера","Обвинить торговку"],
	["Мира протягивает левую руку за решётку.","«Брат давно не сгибает локоть после раны.","Помоги мне выбраться. Успеть бы к лодке».","Открыть решётку","Позвать дозорного"],
	["Направь свет поперёк решётки.","У тебя под ногами проступят силуэты.","Сколько теней начинается у её ног?","Один","Ни одного"],
	["Подвода развернулась. У кузницы две колеи.","На правой спице была бечёвка. От неё зубец","в сырой глине. На левой пыль не тронута.","К левой колее","По правой колее"],
	["В замке две скважины. Медь на ключе стёрта","сверху. Нижнюю прорезь залили оловом.","В какую вставишь ключ с синего шнурка?","В нижнюю","В верхнюю"]]
const WRONG=["Кромка гудит. Голос идёт через медь.","У неё в руке только платок. Чей голос слышен?",
	"«Он меня сдаст. Ты обещал довести меня».","За решёткой тени нет. Смотри под ноги.",
	"Сухая пыль. Здесь не было колёс.","Олово не поддаётся."]
const EPILOGUE=[
	"У кузницы осталась вскрытая пломба.",
	"К кузнице приставили часового. В пыли цепь.",
	"У кузницы Мира оставила ленту для брата.",
	"У ног кузнеца лежат два тёмных силуэта.",
	"На земле свежая колея. Из кошеля сыплется медь.",
	"У двери подвала висит синий шнурок."]
enum {OFF, AXLE, PIPE, TALK, FORK, SITE_ACTION, REPORT}
const PHASES=["open","tell","no","aside","yes","trick"]
var stage:=OFF
var weight:=0
var valves:=0
var light:=0
var phase:="open"
var notice:=""
var trace:=false
var scenery:=Set34.new()

func fresh():
	stage=OFF
	weight=0
	valves=0
	light=0
	phase="open"
	notice=""
	trace=false

func active(t)->bool:
	return stage!=OFF and t.index==1 and t.road.agreed and not t.active and not t.resume_trail

func offered(t)->bool:
	return stage==OFF and t.index==1 and t.step==0 and t.road.agreed and not t.resume_trail and not t.active and t.choice(1)<0 and t.living.new_path(1) and t.parent_page!="title" and t.road.near()

func write(cfg:ConfigFile):
	# The portable hero format accepts only scalar chronicle values.
	cfg.set_value("chronicle","weigh34",stage)
	cfg.set_value("chronicle","dial34",weight)
	cfg.set_value("chronicle","valves34",valves)
	cfg.set_value("chronicle","light34",light)
	cfg.set_value("chronicle","talk34",PHASES.find(phase))
	cfg.set_value("chronicle","scale_trace34",trace)

func read_save(t,cfg:ConfigFile):
	fresh()
	trace=cfg.get_value("chronicle","scale_trace34",false)==true and t.living.trail_id(t)>=0 and t.progress(0)>=2
	var n=cfg.get_value("chronicle","weigh34",0)
	if not n is int or n<AXLE or n>REPORT or t.index!=1 or not t.road.agreed or t.resume_trail or not t.living.new_path(1):return
	stage=n
	var dial=cfg.get_value("chronicle","dial34",0)
	var taps=cfg.get_value("chronicle","valves34",0)
	var angle=cfg.get_value("chronicle","light34",0)
	light=clampi(angle,0,3) if angle is int else 0
	weight=clampi(dial,0,5) if dial is int else 0
	valves=clampi(taps,0,3) if taps is int else 0
	if stage==PIPE and t.choice(0)!=1:stage=AXLE
	if stage>=TALK and not t.lead23:stage=AXLE
	if stage>=FORK and not t.evidence(1):stage=TALK
	if stage>=SITE_ACTION and t.choice(1)<0:stage=FORK
	if stage==FORK and t.choice(1)>=0:stage=SITE_ACTION
	if stage>AXLE:weight=3
	if stage==TALK:
		if t.evidence(1):phase="yes" if t.evidence(1)==1 else "trick"
		else:
			var previous=cfg.get_value("chronicle","talk34",0)
			if previous is int and previous in [1,2,3]:phase=PHASES[previous]
	if stage!=REPORT:
		t.reward=false
		t.step=0

func marker(t)->String:
	if stage==TALK:return "witness1"
	if stage==PIPE:return "passage0"
	if stage>=SITE_ACTION:return END_POINT[t.living.trail_id(t)]
	return "passage1"

func title(t)->String:
	match stage:
		AXLE:return "Пустая подвода"
		PIPE:return "Голос водоспуска"
		TALK:return "Платок торговки"
		FORK:return "Под бортом"
	return SITE[t.living.trail_id(t)]

func hint(t)->String:
	match stage:
		AXLE:return "Сравни осадку колёс с записью о шести пудах."
		PIPE:return "Мел ждёт ответа у водоспуска. Проверь два крана."
		TALK:return "Торговка у ворот слышала голос из телеги. Расспроси её."
		FORK:return "Вернись к подводе. Возница уже собирает вожжи."
		REPORT:return "Забери улику и покажи её мастеру клейм."
	return t.living.TRAILS[t.living.trail_id(t)][0]+" · "+title(t)

func close_up(t)->bool:
	return t.g.page=="trail_map" and active(t) and t.parent_page!="title" and t.g.wild.active and t.road.near()

func _line(t)->String:
	if stage==TALK:return MERCHANT[phase] if phase!="aside" else MERCHANT.aside[1]
	if stage==FORK:return Testimony.SCALE[t.lead23]+EVENTS[t.lead23-1]
	return ""

func greet(t):
	if close_up(t) and stage in [TALK,FORK]:t.speech.say(t,_line(t),MERCHANT.speaker)

func _advance(t,n:int):
	var g=t.g
	stage=n
	notice=""
	g.wild.refresh()
	if t.road.near():
		g.panel("trail_map")
		greet(t)
	else:t.road.depart()

func _reply(t,line:String):
	phase=line
	if line in ["yes","trick"] and not t.evidence(1):t.living.clues[1]=1 if line=="yes" else 2
	t.speech.say(t,_line(t),MERCHANT.speaker)

func _talk(t,id:String):
	if t.evidence(1):
		if id=="back":_advance(t,FORK)
		return
	match id:
		"ask","aside","trick":
			if phase in ["open","aside"]:_reply(t,"tell" if id=="ask" else id)
		"rim","wax":
			if phase in ["tell","no"]:_reply(t,"yes" if id=="wax" else "no")

func command(t,cmd:String)->bool:
	if cmd!="trail_weigh34" and not cmd.begins_with("weigh34_"):return false
	var g=t.g
	if g.page!="trail_map" or t.parent_page=="title" or not g.wild.active or not t.road.near():return true
	var item=g.wild.objs[t.road.marker()]
	if not is_instance_valid(item.node) or not item.node.is_visible_in_tree():return true
	if g.tracker._danger():
		g.panel("")
		g.note("Сначала оторвись от врагов")
		return true
	if cmd=="trail_weigh34":
		if offered(t):
			_advance(t,AXLE)
			g.save_game()
		return true
	if not active(t):return true
	var id:=cmd.trim_prefix("weigh34_")
	notice=""
	match stage:
		AXLE:
			if id in ["less","more"]:
				weight=clampi(weight+(1 if id=="more" else -1),0,5)
				scenery.adjust(item,weight)
			elif id=="compare":
				if weight!=3:notice="Указатель отклонён. Верни его к центру."
				elif t.choice(0)==1:_advance(t,PIPE)
				else:
					t.living.lead=1
					_advance(t,TALK)
		PIPE:
			if id in ["low","high"]:
				valves^=1 if id=="low" else 2
				scenery.dials(item,valves)
			elif id=="release":
				if valves==0:notice="Нет напора. Открой хотя бы один кран."
				else:
					t.living.lead=2 if valves==1 else 3
					g.sound.play("signal")
					_advance(t,TALK)
		TALK:_talk(t,id)
		FORK:
			if id in ["first","second"] and t.choice(1)<0 and t.evidence(1):
				t.decisions[1]=int(id=="second")
				_advance(t,SITE_ACTION)
		SITE_ACTION:
			var branch:int=t.living.trail_id(t)
			if branch==3 and id=="turn":
				light=(light+1)%4
				scenery.illuminate(item,light)
			elif id in ["left","right"] and (branch!=3 or light==2):
				if int(id=="right")==int(branch>=3):
					g.sound.play("loot")
					_advance(t,REPORT)
				else:notice=WRONG[branch]
		REPORT:
			if id=="report":
				t.step=t.parts()
				t.seal(false)
	g.save_game()
	g.hud.queue_redraw()
	return true

func _button(h,c:Vector2,w:float,id:String,text:String,index:=0,total:=1,y:=220,lit:=false):
	var size:=w/total
	h.button("weigh34_"+id,text,c+Vector2((index-(total-1)*.5)*size,y),size-8,lit,65)

func _pair(h,c:Vector2,w:float,ids:Array,labels:Array,y:=220):
	for i in 2:_button(h,c,w,ids[i],labels[i],i,2,y)

func _subtitles(t,h,at:Vector2,w:float):
	var lines:=[]
	var current:=""
	for word in _line(t).split(" "):
		var candidate:String=word if current.is_empty() else current+" "+word
		if h.BODY.get_string_size(candidate,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x>w:
			lines.append(current)
			current=word
		else:current=candidate
	if current!="":lines.append(current)
	t.journal._lines(h,lines,at+Vector2(0,-65),w,21)

func draw(t,h,at:Vector2,w:float):
	var j=t.journal
	j.fit(h,title(t),at+Vector2(0,-122),32,w,h.HIGHLIGHT,h.TITLE)
	if not close_up(t):
		t.g.wild.atlas._two_lines(h,hint(t),at,w,24,h.IVORY)
		h.button("trail_begin",t.road.label(),at+Vector2(0,222),w,true,67)
		return
	var lines:=[]
	var branch:int=t.living.trail_id(t)
	var note:=""
	match stage:
		AXLE:
			lines=["В книге возницы записано шесть пудов.","Кузов пуст, а ось просела до медной черты.","Передвинь гирю, пока чаши не сравняются."]
			var gauge:=at+Vector2(0,48)
			h.draw_line(gauge-Vector2(161,0),gauge+Vector2(161,0),h.BRASS,4.)
			for i in 6:h.gem(gauge+Vector2((i-3)*53.,0),9. if i==weight else 4.,h.GOLD if i==weight else h.IVORY)
			note=("Вровень" if weight==3 else "Тяжелее груз" if weight<3 else "Тяжелее гири")+"   ·   %d пуд."%(6+weight)
			_pair(h,at,w,["less","more"],["Убрать пуд","Добавить пуд"],142)
			_button(h,at,w,"compare","Сверить с накладной",0,1,229,true)
		PIPE:
			lines=["Три пуда спрятаны в пустой подводе.","Мел просил два коротких и длинный удар.","Нижний кран даёт два толчка и гул.","Верхний пустит гул первым. Дозор услышит."]
			note=["Оба закрыты","Два коротких, один длинный","Длинный и два коротких","Гул обеих труб"][valves]
			for i in 2:
				var on:bool=bool(valves&(1<<i))
				_button(h,at,w,"low" if i==0 else "high",("Закрыть" if on else "Открыть")+(" низ" if i==0 else " верх"),i,2,142,on)
			_button(h,at,w,"release","Спустить воду" if valves<2 else "Рискнуть и выдать себя",0,1,229,true)
		TALK:
			_subtitles(t,h,at,w)
			if t.evidence(1):
				note=MERCHANT.fact if t.evidence(1)==1 else MERCHANT.trace
				_button(h,at,w,"back","Вернуться к подводе",0,1,222,true)
			elif phase in ["tell","no"]:
				_pair(h,at,w,["wax","rim"],["Накрыть пломбу","Крутнуть колесо"])
			else:
				_pair(h,at,w,["ask","aside"],["Где источник?","Кто такая Мира?"],141)
				_button(h,at,w,"trick",MERCHANT.tricks[t.g.build.job],0,1,229)
		FORK:
			_subtitles(t,h,at,w)
			note=["Дозор заберёт мастера вместе с уликой.","Проверка может напугать девушку.","Откроешь дверь — упустишь возницу."][t.lead23-1]
			_pair(h,at,w,["first","second"],[t.living.answer(t,1,0)[0],t.living.answer(t,1,1)[0]])
		SITE_ACTION:
			lines=TASK[branch].slice(0,3)
			if branch==3:
				note=["Свет падает на прутья","Свет скользит вдоль прутьев","Две тени по эту сторону решётки","Свет упёрся в стену"][light]
				_button(h,at,w,"turn","Повернуть фонарь",0,1,142)
			if branch!=3 or light==2:_pair(h,at,w,["left","right"],TASK[branch].slice(3),230)
		REPORT:
			t.g.wild.atlas._two_lines(h,t.living.TRAILS[branch][2],at+Vector2(0,-18),w,22,h.IVORY)
			note=EPILOGUE[branch]
			_button(h,at,w,"report","Завершить расследование",0,1,222,true)
	j._lines(h,lines,at+Vector2(0,-66),w,22)
	j.fit(h,notice if notice!="" else note,at+Vector2(0,87),20,w,h.GOLD,h.BODY)

func side34(t,h):
	var w:float=t.rescue.width34(h.size)
	var c:=Vector2(h.size.x-w*.5-24.,h.size.y*.5)
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false,Color(1.,1.,1.,.42))
	t.journal._frame(h,Rect2(c-Vector2(w*.5,312),Vector2(w,624)))
	var extra:=int(t.choice(0)==1)
	var step:=stage if extra or stage==AXLE else stage-1
	h.words("НОЧЬ НА ВЕСОВОЙ   ·   %d / %d"%[step,5+extra],c+Vector2(0,-262),21,h.GOLD)
	h.linework(c+Vector2(0,-217),154)
	draw(t,h,c,w-48.)
	h.button("trail_back","Осмотреться",Vector2(164,h.size.y-66),264,false,66)

func frame34(t,ratio:float):
	var g=t.g
	var marker:Vector3=g.floor_pos(t.road.point())
	var focus:=marker.lerp(g.hero.position,.29)+Vector3.UP*(.65 if stage>=SITE_ACTION else 1.)
	var ray:=Vector3(.29,.78 if stage>=SITE_ACTION else .53,.94).normalized()
	var right:=Vector3.UP.cross(ray).normalized()
	var width:float=t.rescue.width34(g.hud.size)+36.
	var pad:=maxf(1.,736./maxf(1.,g.hud.size.x-width))
	var distance:=pad*(8.4 if stage in [AXLE,FORK] else 7.2)
	var aim:Vector3=focus+right*(width/g.hud.size.x*distance*ratio*tan(deg_to_rad(g.camera.fov*.5)))
	g.camera.position=aim+ray*distance
	g.camera.look_at(aim)
