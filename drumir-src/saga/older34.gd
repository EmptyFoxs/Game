extends RefCounted

# A live alternative to 022. The scales and the receipt still belong to
# witness34. Nobody can receive a second set of quest rewards at the counter.
enum {WEIGH, NAME, RETURNED, DECIDE, VOICE, TRAIL, IDENTIFY}
const MAT="older34_mat"
const RIBBON="older34_ribbon"
const PIPE="older34_pipe"
const CLAIM="older34_claim"
const TOKEN="older34_token"
const TITLES=["Свисток без язычка","Две половины свистка"]
const LORE=[
	"Лаит вынул язычок и спрятал пустую трубку в карман. Из-за угла ещё раз свистнули. Гумунгус и ухом не повёл. Он ждал, когда друг перестанет заикаться и договорит его имя.",
	"Старый вожатый разломил дудку. «Я свистел, чтоб он не забыл меня». Он оставил половинки у Олдеров. Лаит снял с пояса флягу и молча сел рядом с ним."
]
const DIALOGUE=[
	"Эрик  ·  Свисток для Лаита лежит на весах. Если продадут фальшивый, медведь нас даже не услышит. Загляни на рынок Ясного города.",
	"Лаит  ·  У ручья я звал его одним словом. Седой продавец требует назвать его при всех. А если в камне никто меня уже не ждёт?",
	"В прилавок упираются две красные лапы. Лаит не успел снять свисток с губ, а из переулка донёсся второй, едва слышный свист. Медведь обернулся. Эрик машет с площади.",
	"Эрик  ·  Я видел, как у него дрогнули уши. Кого он услышал первым? Научи его узнавать голос Лаита или найди того, кто свистит вторым."
]
var phase:=WEIGH
var stride:=0
var clues:=0

func reset():
	phase=WEIGH
	stride=0
	clues=0

func write(cfg):
	cfg.set_value("saga","older34",[phase,stride,clues])

func read_save(s,cfg):
	reset()
	if s.current()!=22 or not s.field.step or s.receipt or s.ready() or s.tracing:return
	if s.witness.history.get(88)!=[0,"market",0]:return
	var a=cfg.get_value("saga","older34",[])
	if not a is Array or a.size()!=3 or not a.all(func(n):return n is int):return
	match a[0]:
		NAME,RETURNED,DECIDE:
			if a[1]!=0 or a[2]!=0:return
		VOICE:
			if s.decision==1 or a[1] not in [0,1,2] or a[2]!=0:return
		TRAIL,IDENTIFY:
			if s.decision==0 or a[1]!=0 or a[2] not in [0,1,2,3] or (a[0]==IDENTIFY)!=(a[2]==3):return
		_:return
	phase=a[0]
	stride=a[1]
	clues=a[2]

func expects(s)->bool:
	return s.current()==22 and s.field.playing(s) and phase==DECIDE

func weighed(s):
	if phase!=WEIGH or not s.witness.here(s) or s.witness.history.get(88)!=[0,"market",0]:return
	phase=NAME
	s.g.save_game()

func room(s)->String:
	match phase:
		DECIDE:return "city"
		VOICE:return "temple"
		TRAIL:
			if clues==0:return "forge" if s.traces.get(21)==1 else "inn"
			return "inn" if clues==2 else "forge"
	return "market"

func item(s)->String:
	match phase:
		DECIDE:return "companion"
		VOICE:return MAT
		TRAIL:return RIBBON if room(s)=="inn" else PIPE
		IDENTIFY:return CLAIM
	return "witness34"

func hint(s)->String:
	match phase:
		WEIGH:return "Рынок · весы менялы"
		NAME:return "Весы · имя у ручья"
		RETURNED:return "Второй свист у прилавка"
		DECIDE:return "Эрик на площади"
		VOICE:return "Храм · "+["дальний коврик","ближний коврик","красная лапа"][stride]
		TRAIL:return "Таверна · край ленты" if room(s)=="inn" else "Кузница · слепок мундштука"
	return "Рынок · корзина свистков"

func route(l)->String:
	if l.g.in_city:return "quarter"
	if l.w.active:return "door"
	if l.kind=="siege":return "battle"
	if l.annex:return "backdoor"
	if l.region!=0:return "exit"
	var s=l.g.saga
	if l.kind==room(s):return item(s)
	# Either clue works first; the guide starts with the more familiar one.
	if phase==TRAIL:
		for key in [RIBBON,PIPE]:
			if l.sites.has(key):return key
	if l.kind=="city":return room(s)
	return "exit"

func here(s,key:String)->bool:
	var l=s.g.locals
	if not l.active or l.region!=0 or not s.field.playing(s) or s.current()!=22 or not l.near(key):return false
	if key=="witness34":return phase<=RETURNED and s.witness.here(s)
	if key=="companion":return expects(s) and l.kind=="city" and l.visitor=="Эрик"
	if key==RIBBON:return phase==TRAIL and l.kind=="inn" and not (clues&1)
	if key==PIPE:return phase==TRAIL and l.kind=="forge" and not (clues&2)
	return key==item(s) and l.kind==room(s)

func _spot(l,key:String,title:String,p:Vector2,mesh:Mesh):
	l.g.saga.field.cup._prop(l,key,title,p,Vector2.ZERO,mesh)

func _cast(l,who:String,p:Vector2):
	var id:="older34_cast_"+who
	var actor=l.root.get_node_or_null(id)
	if not actor:
		actor=l.g.castbook.spawn(l.root,who,p)
		actor.name=id
	actor.position=Vector3(p.x,0,p.y)

func install(l):
	if not l.active or l.region!=0 or l.kind not in ["market","temple","inn","forge"]:return
	var s=l.g.saga
	var live:bool=s.current()==22 and s.field.playing(s)
	var done:int=s.field.choice.get(22,-1)
	for key in [MAT,RIBBON,PIPE,CLAIM,TOKEN]:
		if l.sites.has(key):s.field.cup._clear(l,key)
	for who in ["Лаит","Гумунгус"]:
		var key:="older34_cast_"+str(who)
		if l.root.has_node(key) and not (live and ((phase==RETURNED and l.kind=="market") or (phase==VOICE and l.kind=="temple"))):s.field.cup._clear(l,key)
	if done>=0:
		if (l.kind=="temple" and done==0) or (l.kind=="inn" and done==1):
			var p:=Vector2(-3.38,3.76) if done==0 else Vector2(-2.27,3.81)
			_spot(l,TOKEN,TITLES[done],p,Art.new().tray(done,true))
		return
	if not live:return
	match phase:
		RETURNED:
			if l.kind=="market":
				_cast(l,"Гумунгус",Vector2(-.77,.35))
				_cast(l,"Лаит",Vector2(1.32,1.23))
		VOICE:
			if l.kind=="temple":
				var pos:Vector2=[Vector2(-3.38,3.76),Vector2(-1.22,-.65),Vector2(-3.38,3.76)][stride]
				_spot(l,MAT,hint(s).get_slice(" · ",1).capitalize(),pos,Art.new().mat(stride))
				_cast(l,"Лаит",Vector2(-2.5,4.57))
				_cast(l,"Гумунгус",Vector2(1.29,.03) if stride<2 else Vector2(-1.59,3.28))
		TRAIL:
			if l.kind=="inn" and not (clues&1):_spot(l,RIBBON,"Край ленты",Vector2(-2.27,3.81),Art.new().tray(0,false))
			if l.kind=="forge" and not (clues&2):_spot(l,PIPE,"Слепок мундштука",Vector2(-2.73,.12),Art.new().tray(1,false))
		IDENTIFY:
			if l.kind=="market":_spot(l,CLAIM,"Корзина свистков",Vector2(-2.48,-1.01),Art.new().basket())

func use(l,key:String)->bool:
	var s=l.g.saga
	if key==TOKEN and s.field.choice.has(22):
		l.g.note(LORE[s.field.choice[22]],6.)
		return true
	if not here(s,key):return false
	s.field.note=""
	s.open()
	return true

func _advance(s,n:int,leave:=false):
	var l=s.g.locals
	phase=n
	s.witness.install(l)
	install(l)
	if expects(s):l.refresh_speaker()
	s.g.save_game()
	if leave:
		s.g.panel("")
		s.g.note(hint(s),4.)

func _finish(s,n:int):
	if s.decision not in [-1,n]:return
	s.field.choice[22]=n
	s.decision=n
	s.trace_count=s.trace_needed()
	s.field.reset()
	s._resolve()
	install(s.g.locals)

# Choosing freedom for the second prisoner changes the bear's response.
# Both sets of cues are visual as well, including with the mixer disabled.
func gentle(s)->bool:return s.traces.get(21)==0 or s.fittings.archive.get(42,0)%2==1
func braid(s)->bool:return s.traces.get(19)==0
func silver(s)->bool:return s.deeds.get(20)==1 or s.traces.get(21)==1

func act(s,cmd:String):
	var l=s.g.locals
	var key:=route(l)
	if not here(s,key):return
	s.field.note=""
	match phase:
		NAME:
			if cmd=="name":
				_advance(s,RETURNED)
				s.g.sparks(Vector2(-.77,.35),Color("f3a86c"))
			elif cmd in ["shadow","hound"]:s.field.note="Тишина. Тузик — гнол. Клоп прячется в тени."
		RETURNED:
			if cmd=="follow":_advance(s,DECIDE,true)
		DECIDE:
			if cmd not in ["listen","seek"]:return
			var mode:=int(cmd=="seek")
			if s.decision not in [-1,mode]:return
			s.g.emit_event("talk",0,"Эрик")
			_advance(s,TRAIL if mode else VOICE,true)
		VOICE:
			if stride==2:
				if cmd=="quiet":_finish(s,0)
				return
			if cmd not in ["loud","soft"]:return
			if (cmd=="soft")!=(gentle(s)==(stride==0)):
				s.field.note="Уши прижаты. Сбавь голос." if cmd=="loud" else "Гул перекрыл слова. Позови в полный голос."
				return
			stride+=1
			_advance(s,VOICE,true)
		TRAIL:
			if key==RIBBON:
				if cmd not in ["silk","wool"]:return
				if (cmd=="silk")!=braid(s):
					s.field.note="Концы не сходятся. Посмотри на переплетение."
					return
				clues|=1
			elif key==PIPE:
				if cmd not in ["single","pair"]:return
				if (cmd=="pair")!=silver(s):
					s.field.note="На слепке остался лишний край. Пересчитай канавки."
					return
				clues|=2
			else:return
			_advance(s,IDENTIFY if clues==3 else TRAIL,true)
		IDENTIFY:
			if cmd=="handler":_finish(s,1)
			elif cmd in ["smith","waiter"]:s.field.note="Совпала только одна деталь. Сверь обе."

func _button(h,m:Vector2,id:String,text:String,x:int,width:int,y:=271):
	h.button("saga_field_"+id,text,m+Vector2(x,y),width,true,66)

func _two(h,m:Vector2,k:String,v:String,a:String,b:String,lock:=-1):
	if lock!=1:_button(h,m,k,a,-146,278)
	if lock!=0:_button(h,m,v,b,146,278)

func draw(h,s,p:Vector2):
	if phase==WEIGH and s.witness.here(s):
		s.witness.draw(h,s,p)
		return
	var m:=p+Vector2(329,0)
	var key:=route(s.g.locals)
	var near:=here(s,key)
	var text:=""
	var title:=hint(s)
	var clue:=""
	if phase<=DECIDE:text=DIALOGUE[phase]
	if phase==WEIGH:_button(h,m,"battle","Обычный путь",193,196,416)
	elif phase==NAME and near:
		for j in 3:_button(h,m,["hound","name","shadow"][j],["Тузик","Гумунгус","Клоп"][j],(j-1)*192,178)
	elif phase==RETURNED and near:_button(h,m,"follow","Пойти за Эриком",0,361)
	elif phase==DECIDE and near:_two(h,m,"listen","seek","Голос Лаита","Искать владельца",s.decision)
	elif phase==VOICE:
		text="У стены храма два войлочных круга. Откликнется ли медведь на голос Лаита без свистка? Встань на отмеченный круг."
		if near and stride<2:
			text="Лаит  ·  Гончая вложила морду в ладони сама. Дай и ему время. Скажи, когда можно поднять голос." if gentle(s) else "Лаит  ·  Гончей пришлось дать место. Давай сначала окликнем его издали."
			clue="Уши прижаты. Даже шёпот слышен под сводом." if gentle(s)==(stride==0) else "Звон с улицы глушит голос. Уши повёрнуты сюда."
			_two(h,m,"soft","loud","Шёпотом","В полный голос")
		elif near:
			text="Под красной лапой край ленты. Лаит вспоминает слова Эрика и вынимает язычок из свистка. С улицы зовут снова. Медведь не двигается."
			_button(h,m,"quiet","Договорить имя",0,374)
	elif phase==TRAIL:
		text="Проверь обрывок ленты в таверне и слепок в кузнице. Выбирай порядок сам. К лотку Олдеров вернись с обеими приметами."
		if near and key==RIBBON:
			title="Таверна · край ленты"
			text="Слуга, которого ты отвёл домой, достал из-под лавки обрывок. «Этим шнурком он привязывал дудку к запястью»." if braid(s) else "Под ножкой скамьи застрял шнурок. Хозяйка помнит седого постояльца. «Привязывал дудку к запястью»."
			clue="Гладкие нити ловят свет." if braid(s) else "Пушистый ворс свалялся узелками."
			_two(h,m,"silk","wool","Шёлк","Шерсть")
		elif near:
			title="Кузница · слепок мундштука"
			text="Кузнец  ·  Ты встречал металл Инферно. Здесь такой же двойной желобок." if s.traces.get(21)==1 else "Кузнец  ·  Воск заполняет каждую канавку под мундштуком. Не перепутай их с насечками на боку."
			clue="На воске два ребра." if silver(s) else "На воске одно ребро."
			_two(h,m,"single","pair","Один желобок","Два желобка")
	elif phase==IDENTIFY:
		var thread:="шёлк" if braid(s) else "шерсть"
		var grooves:=2 if silver(s) else 1
		text="На ленте %s. Канавок на слепке  ·  %d. Чей свисток?"%[thread,grooves]
		var options:=["Кузнец  ·  %s  ·  %d"%[thread,3-grooves],"Вожатый  ·  %s  ·  %d"%[thread,grooves],"Слуга  ·  %s  ·  %d"%["шерсть" if braid(s) else "шёлк",grooves]]
		if near:
			for j in 3:_button(h,m,["smith","handler","waiter"][j],options[j],0,462,151+j*74)
	if not near and phase!=WEIGH:clue="Текущая цель  ·  "+hint(s)
	s.reader._fit(h,title,m.x,p.y+38,602,h.HIGHLIGHT,h.TITLE,30)
	s.reader._paragraph(h,text,p+Vector2(42,60),575,53 if phase==IDENTIFY else 131)
	if clue!="":s.reader._fit(h,clue,m.x,m.y+207,592,Color("97e2cf"),h.BODY,21)
	if s.field.note!="":s.reader._fit(h,s.field.note,m.x,m.y+355,594,h.GOLD,h.BODY,20)
	h.button("saga_field_resume","К герою",m+Vector2(-193,416),191,false,66)
	if s.g.wild.active and not s.g.wild.danger():_button(h,m,"map","К цели",0,165,416)

class Art extends "res://wild/places/atelier.gd":
	func mat(n:int)->Mesh:
		rng.seed=34722
		var colour:=ROSE if n==2 else PINE
		band(0,0,.025,.653,.024,BEAM,CLOTH,24)
		band(0,0,.044,.618,.021,colour,CLOTH,24)
		for j in 20:
			var a:=TAU*j/20.
			rod(polar(0,.065,0,.493,a),polar(0,.065,0,.58,a+.075),.018,IVORY,CLOTH)
		band(0,.108,.071,.204,.014,IVORY,CLOTH,18)
		for j in 4:band((j-1.5)*.18,absf(j-1.5)*.116-.319,.071,.078,.014,IVORY,CLOTH,10)
		return finish()

	func _flute(x:float,y:float,z:float,broken:bool):
		var a:=Vector3(x-.34,y,z)
		var b:=Vector3(x+.32,y,z)
		if broken:
			rod(a,a+Vector3(.31,0,.04),.063,BRASS,METAL,12)
			rod(b,b-Vector3(.27,0,.07),.087,BRASS,METAL,12,.063)
		else:
			rod(a,b,.059,BRASS,METAL,12,.089)
			for j in 4:
				var tip:=a+Vector3(.133+j*.11,.059,0)
				rod(tip,tip+Vector3.UP*.022,.025,DARK,METAL,8)
		rod(b,b+Vector3(.094,0,0),.091,BRONZE,METAL,12,.138)

	func tray(n:int,done:bool)->Mesh:
		rng.seed=34723
		for j in 4:
			var z:=(j-1.5)*.205
			box(0,.42,z,1.11,.08,.199,vary(OAK),WOOD)
		for x in [-.46,.46]:
			for z in [-.33,.33]:
				rod(Vector3(x,.018,z),Vector3(x,.52,z),.073,BEAM,WOOD,6)
				jewel(x,.53,z,.085,BRASS)
		box(0,.477,0,.88,.023,.682,ROSE if done else PINE,CLOTH)
		if n==0:
			for j in 14:
				var a:=TAU*j/14.
				var b:=TAU*(j+1)/14.
				rod(Vector3(.34*cos(a),.52,.23*sin(a)),Vector3(.34*cos(b),.52,.23*sin(b)),.029,IVORY if j%2 else BRASS,CLOTH,6)
			if done:_flute(0.,.593,0.,false)
		elif done:_flute(0.,.59,0.,true)
		else:
			box(0,.53,0,.718,.075,.37,IVORY,CLOTH)
			for j in [-.055,.055]:rod(Vector3(-.24,.575,j),Vector3(.24,.575,j),.035,BRONZE,METAL,8)
		return finish()

	func basket()->Mesh:
		rng.seed=34724
		for j in 8:band(0.,0.,.047+j*.076,.48+j*.018,.066,vary(OAK),WOOD,15)
		for j in 10:rod(polar(0,0,0,.46,TAU*j/10.),polar(0,.671,0,.613,TAU*j/10.),.026,BEAM,WOOD)
		band(0,0,.655,.59,.035,ROSE,CLOTH,15)
		for j in 3:_flute(0,.754,(j-1)*.29,false)
		return finish()
