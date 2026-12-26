extends RefCounted
const Mail=preload("mail.gd")
const PAGE="trail_letters23"
const RETURN="trail_notes23"
const INK=Color("9ecfff")
const SOFT=Color("b5c4cf")
# 0 unopened, 1 decoded, 2 delivered awaiting a decision, 3/4 closed.
var status:=[0,0,0,0,0,0,0,0,0,0]
var selected:=0
var buffer:=[]
var marks:=2
var feedback:=""
var hint:=false

func _reset():
	buffer.clear()
	marks=2
	feedback=""
	hint=false

func fresh():
	status.fill(0)
	selected=0
	_reset()

func write(cfg:ConfigFile):
	for i in status.size():cfg.set_value("chronicle","post23_"+str(i),status[i])

func read_save(cfg:ConfigFile):
	fresh()
	var progress=cfg.get_value("path","quest",0)
	if not progress is int or progress<0 or progress>36:return
	for i in status.size():
		if progress<Mail.BUNDLE[i].gate:break
		var val=cfg.get_value("chronicle","post23_"+str(i),0)
		if not val is int or val<0 or val>4:break
		if val in [2,4] and not Mail.BUNDLE[i].has("choice"):break
		status[i]=val
		if val<3:break

func _next()->int:
	for i in 10:
		if status[i]<3:return i
	return 9

func available(t,i:int)->bool:
	return i>=0 and i<10 and i<=_next() and t.progress(0)>=Mail.BUNDLE[i].gate

func back(t):
	if t.g.page==PAGE:t.g.panel(RETURN)

func _commit(t,state:int):
	status[selected]=state
	_reset()
	t.g.save_game()

func _pattern(key:int,sequence:Array)->bool:
	if key!=sequence[buffer.size()]:
		feedback="Порядок нарушен. Начни сначала."
		buffer.clear()
		return false
	buffer.append(key)
	return buffer.size()==sequence.size()

func _toggle_pair(key:int,first:int,last:int)->bool:
	if key in buffer:buffer.erase(key)
	else:buffer.append(key)
	if buffer.size()<2:return false
	if first in buffer and last in buffer:return true
	feedback="Пара не подходит. Попробуй другую."
	buffer.clear()
	return false

func _play(key:int)->bool:
	feedback=""
	match selected:
		0:return _pattern(key,[0,0,1])
		1:return _toggle_pair(key,0,2)
		2:
			# Eight positions. The chip starts facing north-east.
			marks=posmod(marks+(-1 if key==0 else 1),8)
			return marks==5
		3:
			if key==2:return true
			feedback="Осталось %d. Верни монеты и проверь вес."%[3,5][key]
		4:return _toggle_pair(key,1,2)
		5:return _pattern(key,[3,2,1,0])
		6:
			marks=marks^[3,6,4][key]
			return marks==7
		7:
			if not buffer.is_empty() and buffer[-1]==key:
				if key==1:return true
				feedback="Те же слова. Даже вдох совпал. Это эхо."
			buffer.assign([key])
		8:return _pattern(key,[1,0,2])
		9:return _pattern(key,[0,0,0,1])
	return false

func _prefix()->String:return "letters23_%d_%d_"%[selected,status[selected]]

func _read_aloud(t):
	t.speech.stop()
	if available(t,selected):
		var mail:Dictionary=Mail.BUNDLE[selected]
		t.speech.say(t," ".join(mail.text),"Мира")

func command(t,cmd:String)->bool:
	if not cmd.begins_with("letters23"):return false
	var g=t.g
	if not g.has_save:return true
	if cmd=="letters23":
		if g.page==RETURN:
			selected=_next()
			_reset()
			g.panel(PAGE)
			_read_aloud(t)
		return true
	if g.page!=PAGE:return true
	if cmd=="letters23_back":
		back(t)
		return true
	for i in 10:
		if cmd=="letters23_read"+str(i):
			selected=i
			_reset()
			_read_aloud(t)
			g.hud.queue_redraw()
			return true
	if not available(t,selected) or not cmd.begins_with(_prefix()):return true
	var action:=cmd.trim_prefix(_prefix())
	var q:Dictionary=Mail.BUNDLE[selected]
	match status[selected]:
		0:
			if action=="hint":hint=not hint
			if action=="reset":_reset()
			for j in q["keys"].size():
				if action=="pick"+str(j) and _play(j):
					_commit(t,1)
					break
		1:
			for j in 3:
				if action=="send"+str(j):
					if j==q.right:_commit(t,2 if q.has("choice") else 3)
					else:feedback=q.wrong
		2:
			if action in ["vote0","vote1"]:_commit(t,3+int(action.right(1)))
		3,4:
			if action=="next" and selected<9:
				selected+=1
				_reset()
				_read_aloud(t)
	g.hud.queue_redraw()
	return true

func _result()->Array:
	var public_votes:=0
	for i in [2,5,8]:
		if status[i]==3:public_votes+=1
	if status[9]==3:
		if public_votes>=2:return ["Родные встают за Миру перед судом. Сотник теряет право на её имя.","Утром она открывает почту. За доставку по-прежнему берёт сказку."]
		return ["Свидетелей мало. Мира сама идёт в суд, и Мел идёт рядом.","До слушания она под надзором. Первое письмо из суда адресовано тебе."]
	if public_votes>=2:return ["На площади её узнают даже в чужом платье. Ина отвлекает стражу.","Под именем Лиса Мира уходит за реку. Доставка теперь на тебе."]
	return ["Мира остаётся при прачечной. Соседи зовут её Лисой.","Каждое утро на верёвке сохнут шнурки тех, кто добрался домой."]

func _echo(t)->String:
	match selected:
		0:return "За спиной глухо звенит раскрытый ошейник." if t.choice(0)==1 else "С балки ещё сыплется щепа."
		1:return "Торговка узнаёт оттиск твоей пломбы." if t.evidence(1)==1 else "У колеса ещё видна дорожка из муки."
		2:return "Ина пришла с площади." if t.choice(2)==0 else "Ина говорит шёпотом. Даже здесь."
		3,4:return "На воротах висит знакомый оттиск." if status[2]==3 else "Ина распарывает потайной шов."
		5:return "Мел напевает знакомый куплет." if t.choice(5)==0 else "Мел громко зовёт смотрителя."
		6,7:return "Лестницу у лаза до сих пор держат соседи." if status[5]==3 else "В щели за левым рельсом застряла шерсть Мела."
		8:return "Бывший часовой придерживает дверь." if t.living.oath==1 else "За стеной кто-то меряет шагами караулку."
		9:return "У дверей ждут семьи пропавших." if status[8]==3 else "Дозор всё ещё на причале. Вы одни."
	return ""

func _progress_text(q:Dictionary)->String:
	match selected:
		2:return "Башня наверху    ·    Щербинка "+["слева сверху","сверху","справа сверху","справа","справа снизу","внизу","слева снизу","слева"][marks]
		6:
			var line:=[]
			for j in 3:line.append("горит" if marks&(1<<j) else "погас")
			return "     /     ".join(line)
		7:
			if not buffer.is_empty():return ["«Воды…»","«Ты там?»","«Холодно…»"][buffer[-1]]
	if buffer.is_empty():return "Коснись подходящих знаков."
	var seq:=[]
	for i in buffer:seq.append(q["keys"][i])
	return "   ·   ".join(seq)

func _line(t,h,text:String,p:Vector2,size:int,color:Color):
	t.journal.fit(h,text,p,size,730.,color,h.BODY)

func _seal(h,center:Vector2,state:int):
	# The blue cord ends at the same wax seal as the quest item. During the
	# third investigation the notch rotates with the player's actual input.
	var wax:=Color("9a4531") if state<3 else Color("35746a")
	for side in [-1.,1.]:
		var tail:=center+Vector2(22.*side,52.)
		h.draw_line(center,tail,Color("276990"),7.,true)
		h.draw_line(center,tail,INK,1.4,true)
		h.gem(tail,3.,h.GOLD)
	h.draw_circle(center,34.,wax.darkened(.45),true,-1.,true)
	for j in 13:
		var offset:=Vector2.UP.rotated(TAU*j/13.)*28.
		h.draw_circle(center+offset,6.2,wax,true,-1.,true)
	h.draw_circle(center,30.,wax,true,-1.,true)
	h.draw_arc(center,26.,0.,TAU,40,wax.lightened(.34),2.,true)
	h.draw_arc(center,23.,0.,TAU,40,wax.darkened(.32),2.,true)
	h.words("М",center,31,h.HIGHLIGHT,h.TITLE)
	if selected==2 and state==0:
		var angle:float=TAU*(marks-1)/8.
		h.gem(center+Vector2.UP.rotated(angle)*29.,6.,INK)
		h.gem(center+Vector2.UP*43.,5.,h.GOLD)

func draw(t,h):
	var c:Vector2=(h.size*.5).round()
	var screen:=Rect2(Vector2.ZERO,h.size)
	h.draw_leather(screen,.13)
	h.draw_texture_rect(h.vignette,screen,false)
	var l:=c+Vector2(-418,0)
	var r:=c+Vector2(185,0)
	t.journal._frame(h,Rect2(l-Vector2(174,330),Vector2(348,660)))
	t.journal._frame(h,Rect2(r-Vector2(407,330),Vector2(814,660)))
	h.words("Сумка Миры",l+Vector2(0,-285),35,h.HIGHLIGHT,h.TITLE)
	for j in 10:
		var p:=l+Vector2(0,-235+52*j)
		var b:=Rect2(p-Vector2(155,25.5),Vector2(310,51))
		var active:=j==selected
		h.zones["letters23_read"+str(j)]=b
		if active:
			h.draw_colored_polygon(h.bevel(b,6),Color("27465b"))
			h.rim(b,6,INK,h.BRASS)
		var color:Color=h.IVORY if available(t,j) else Color("93969b")
		if status[j]>=3:color=Color("92dcbf")
		h.words("%02d"%(j+1),p+Vector2(-127,0),17,color)
		var size:=19
		var text:String=Mail.BUNDLE[j].title
		while size>14 and h.BODY.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>222.:size-=1
		h.words(text,p+Vector2(-99,0),size,color,h.BODY,0.)
		if status[j]>=3:h.gem(p+Vector2(138,0),4.,color)
	h.button("letters23_back","К уликам",l+Vector2(0,291),260,false,57.)
	var i:=selected
	var q:Dictionary=Mail.BUNDLE[i]
	var state:int=status[i]
	var cmd:=_prefix()
	h.words("Письмо %02d из 10   ·   Глава %d"%[i+1,q.gate],r+Vector2(0,-281),19,INK)
	h.words(q.title,r+Vector2(0,-231),43,h.HIGHLIGHT,h.TITLE)
	_seal(h,r+Vector2(316,-255),state)
	h.linework(r+Vector2(0,-189),341.)
	if not available(t,i):
		var info:String="Заверши главу %d, чтобы получить письмо."%q.gate if t.progress(0)<q.gate else "Сначала доставь письмо № %d."%(_next()+1)
		_line(t,h,info,r,23,h.IVORY)
		if i>_next():h.button("letters23_read"+str(_next()),"К текущему письму",r+Vector2(0,100),305,true)
		return
	for j in 2:_line(t,h,q.text[j],r+Vector2(0,-144+32*j),23,h.IVORY)
	_line(t,h,"— "+q.sender,r+Vector2(0,-68),19,h.GOLD)
	_line(t,h,_echo(t),r+Vector2(0,-25),18,SOFT)
	h.draw_line(r+Vector2(-350,7),r+Vector2(350,7),Color("586371"))
	if state==0:
		_line(t,h,q.job,r+Vector2(0,44),21,h.IVORY)
		_line(t,h,_progress_text(q),r+Vector2(0,86),21,INK)
		var keys:Array=q["keys"]
		var w:=732./keys.size()
		for j in keys.size():
			h.button(cmd+"pick"+str(j),keys[j],r+Vector2(w*(j+.5)-366,145),w-12.,i in [1,4,7] and j in buffer,62.)
		_line(t,h,q.tip if hint else feedback,r+Vector2(0,208),18,h.HIGHLIGHT)
		h.button(cmd+"reset","Сначала",r+Vector2(-154,267),251,false,57.)
		h.button(cmd+"hint","Скрыть подсказку" if hint else "Подсказка",r+Vector2(154,267),251,false,57.)
	elif state==1:
		_line(t,h,q.proof,r+Vector2(0,53),21,INK)
		h.words("Кому отдать письмо?",r+Vector2(0,109),32,h.HIGHLIGHT,h.TITLE)
		for j in 3:h.button(cmd+"send"+str(j),q.to[j],r+Vector2((j-1)*245,179),232,false,65.)
		_line(t,h,feedback,r+Vector2(0,253),20,h.IVORY)
	else:
		_line(t,h,"Письмо получено   ·   "+q.to[q.right],r+Vector2(0,46),20,INK)
		for j in 2:_line(t,h,q.reply[j],r+Vector2(0,96+j*32),21,h.IVORY)
		if state==2:
			for j in 2:h.button(cmd+"vote"+str(j),q.choice[j],r+Vector2(-181+362*j,223),344,false,66.)
		elif i==9:
			var lines:=_result()
			h.words("Судьба Миры",r+Vector2(0,187),30,h.HIGHLIGHT,h.TITLE)
			for j in 2:_line(t,h,lines[j],r+Vector2(0,234+j*31),20,INK)
		else:
			if q.has("after"):_line(t,h,q.after[state-3],r+Vector2(0,189),19,h.HIGHLIGHT)
			h.button(cmd+"next","Следующее письмо",r+Vector2(0,259),350,true,62.)
