extends RefCounted
# The old chest and its reward stay available. The owner search begins
# only after the existing lock and ends before the independent oath.
const Menu=preload("res://saga/watch16.gd")
const TABLE:="wardrobe34_table"
const LINE:="wardrobe34_line"
const TITLES:=["Нашивки по росту","Бирки попарно"]
const LORE:=["Череп развесил куртки по росту. На каждой свой шов. У самой маленькой ещё хватит припуска на весну.","Череп разделил корешки. Половина бумаги висит на узлах у стены, половина в руках у пленных. Никому не придётся называть имя."]
const CUFF:=["На детской рукавице снова две завязки. Утром за ней пришла сестра.","На левой рукавице проложили красную нить. Часовой узнает ребёнка по шву."]
const STITCH:=["Подол","Плечо","Рукав","Петля"]
var way:=-1
var value:=0
var checked:=false

func reset():
	way=-1
	value=0
	checked=false

func write(cfg):
	cfg.set_value("saga","seam36",[way,value,checked])

func read_save(s,cfg):
	reset()
	if s.current()!=36 or not s.field.step or s.receipt:return
	var a=cfg.get_value("saga","seam36",[])
	if a is Array and a.size()==3 and a[0] is int and a[0] in [0,1] and a[1] is int and a[1] in range(8) and a[2] is bool:
		way=a[0]
		value=a[1]
		checked=a[2] and ((way==0 and value==4) or (way==1 and value==pair(s)))
		# A missing completion flag must never become credit or index a fifth hole.
		if way==0 and not checked and value>=4:value=0

func offer(s)->bool:
	return s.current()==36 and s.active and not s.receipt and not s.tracing and not s.oath and s.scout==0 and s.ready() and s.fittings.archive.has(72) and not s.field.choice.has(36)

func begin(s):
	if not offer(s):return
	s.main_count=0
	s.field.step=1
	s._locate()
	s.g.save_game()

func active(s)->bool:return s.current()==36 and s.field.playing(s)
func room(s)->String:return "castle" if s.witness.history.get(140,[28,"castle",-1])[2]==1 else "inn"
func twin(s)->bool:return s.traces.get(35,-1)==1
func order(s)->Array:return [3,0,1,2] if twin(s) else [0,3,2,1]
func pair(s)->int:return 3 if twin(s) else 5

func hint(s)->String:
	if checked:return "У стены Котов · бельевая верёвка"
	return "Стол у ключницы · "+("замок Котов" if room(s)=="castle" else "трактир Котов")

func route(l)->String:
	if l.g.in_city:return "gate"
	if l.w.active:return "door"
	if l.kind=="siege":return "battle"
	if l.annex:return "backdoor"
	if l.region!=28 or l.vault:return "exit"
	if l.kind=="city":return LINE if checked else room(l.g.saga)
	if not checked and l.kind==room(l.g.saga):return TABLE
	return "exit"

func install(l):
	if not l.active or l.region!=28:return
	var s=l.g.saga
	var result:int=s.field.choice.get(36,-1)
	for key in [TABLE,LINE]:
		var wanted:bool=(l.kind==room(s) and (active(s) or result>=0)) if key==TABLE else (l.kind=="city" and ((active(s) and checked) or result>=0))
		var stamp:=[result,way,checked,s.traces.get(36,-1),s.answers[36] if s.answers.size()>36 else -1]
		if l.sites.has(key) and (not wanted or l.sites[key].get("stamp")!=stamp):s.field.cup._clear(l,key)
		if not wanted or l.sites.has(key):continue
		var label:String=TITLES[result] if result>=0 else ("Стол ключницы" if key==TABLE else "Верёвка Черепа")
		var point:=Vector2(2.27,2.46) if key==TABLE else Vector2(4.31,9.68)
		s.field.cup._prop(l,key,label,point,Vector2.ZERO,Art.new().build(key,result if result>=0 else way,stamp[4]))
		l.sites[key].stamp=stamp

func near(s)->bool:
	var l=s.g.locals
	return active(s) and l.active and l.region==28 and l.near(LINE if checked else TABLE)

func echo(s)->String:
	return LORE[s.field.choice[36]]+(" Отдали по именам." if s.answers[36]==0 else " Унесли под печатью.")

func use(l,key:String)->bool:
	if key not in [TABLE,LINE]:return false
	var s=l.g.saga
	if s.field.choice.has(36):
		l.g.note(LORE[s.field.choice[36]],5.)
		return true
	if not near(s):
		l.g.note(hint(s),3.)
		return true
	s.field.note=""
	s.open()
	l.g.trail.speech.say(l.g.trail,"Чья куртка, та и помнит, как её штопали. Видишь проколы?" if not checked else "Одни знают имена. Другие помнят, как пах дом.","Череп")
	return true

func act(s,k:String):
	if k=="map":
		s.field.briar.preview(s)
		return
	if k=="battle":
		s.field.reset()
		s.main_count=1
		s._locate()
		s.g.save_game()
		return
	if not near(s):return
	s.field.note=""
	if checked:
		if k!="hang":return
		s.field.choice[36]=way
		s.field.reset()
		s.main_count=1
		s._locate()
		s.g.save_game()
		return
	if way<0:
		if k not in ["needle","copy"]:return
		way=int(k=="copy")
	elif way==0 and k in ["0","1","2","3"]:
		if int(k)==order(s)[value]:
			value+=1
			checked=value==4
		else:s.field.note="Новый прокол. Потянись к старой дырочке."
	elif way==1:
		if k in ["0","1","2"]:value^=1<<int(k)
		if k=="compare":
			checked=value==pair(s)
			if not checked:s.field.note="По краю светится щель. Поменяй корешок."
	install(s.g.locals)
	s.g.save_game()

func draw(h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var text:="В мешке у Черепа одежда пленных. Ключница помнит хозяев по кройке. Отыщи её по старому адресу."
	if checked:
		text="Череп   ·   Повесим на виду у всех? Подойти за вещами смогут даже те, кто боится назвать имя."
		if near(s):Menu.button(h,m,"hang","Развесить вещи",0,406)
	elif near(s):
		if way<0:
			text="Ключница   ·   По дырочкам на ткани восстановим рост. По рваным квитанциям найдём пары. Как пойдём?"
			Menu.button(h,m,"needle","Провести нить",-149,281)
			Menu.button(h,m,"copy","Свести края",149,281)
		elif way==0:
			text="Веди нить по старым проколам. "+("От петли к подолу, с плеча на рукав." if twin(s) else "От подола к петле, с рукава на плечо.")
			s.reader._fit(h,"Нить  ·  %d / 4"%value,m.x,m.y+198,580,s.reader.JADE,h.BODY,23)
			for n in 4:Menu.button(h,m,str(n),STITCH[n],(n%2)*291-145,270,248+78*int(n/2))
		else:
			text="Наложи корешки с совпадающими надрывами. На просвет видны разрывы "+("слева и в центре." if twin(s) else "слева и справа.")
			for n in 3:Menu.button(h,m,str(n),["Левый","Средний","Правый"][n],(n-1)*191,183,213,bool(value&(1<<n)))
			Menu.button(h,m,"compare","На просвет",0,308,288)
	s.reader._fit(h,hint(s),m.x,m.y+37,584,h.HIGHLIGHT,h.TITLE,30)
	s.reader._paragraph(h,text,p+Vector2(36,64),586,108)
	if s.field.note!="":s.reader._fit(h,s.field.note,m.x,m.y+371,586,h.GOLD,h.BODY,20)
	Menu.button(h,m,"resume","К герою",-204,177,411,false)
	Menu.button(h,m,"map","К цели",-19,165,411)
	Menu.button(h,m,"battle","К клятве",187,213,411,false)

func stitch(w,s,cmd:String):
	if cmd not in ["0","1","2"]:return
	var n:int=clampi(w.progress.get(145,0),0,2)
	var seq:=[2,0,1] if way==1 else [1,2,0]
	if int(cmd)==seq[n]:n+=1
	else:n=0
	if n==3:
		w.Night.close(w,s,0)
		return
	w.progress[145]=n
	s.g.save_game()

func seam(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	s.reader._fit(h,"Детская рукавица",m.x,m.y+39,570,h.HIGHLIGHT,h.TITLE,32)
	s.reader._paragraph(h,"Хозяйка   ·   По руке дочери. Я начинала "+("с пальца, через запястье к краю." if way==1 else "с края, с пальца на запястье.")+" Повтори три стежка.",p+Vector2(36,68),586,111)
	s.reader._fit(h,"Стежки   ·   %d / 3"%w.progress.get(145,0),m.x,m.y+218,571,s.reader.JADE,h.BODY,26)
	for n in 3:w.button(h,m,str(n),["Запястье","Край","Палец"][n],(n-1)*192,299,182,true)

class Art extends "res://wild/places/atelier.gd":
	func build(key:String,mode:int,vow:int)->Mesh:
		rng.seed=3460
		var tone:=WATER_BLUE if mode==0 else ROSE
		if key=="wardrobe34_line":
			for d in S:
				rod(Vector3(d*1.42,0,0),Vector3(d*1.42,2.08,0),.086,OAK,WOOD,8)
				band(d*1.42,0,1.86,.105,.11,BRASS,METAL)
				rod(Vector3(0,1.68,0),Vector3(d*1.42,1.94,0),.027,BEAM,WOOD,6)
			for n in 5:
				var x:float=(n-2)*.52
				var y:float=1.68+absf(x)*.18
				var cloth:=tone if n%2==0 else IVORY
				for j in 5:
					var r:=Vector3(x+(j-2)*.076,y,.036*cos(j*2.))
					rod(r,r+Vector3(.038,.0 if vow==1 else -.36-.08*n,.12)+Vector3.DOWN*.29,.067,cloth,STONE,6,.086)
				band(x,.0,y-.036,.082,.11,BRONZE,METAL)
				if mode==1:jewel(x,y-.2,.16,.077,IVORY,STONE)
		else:
			for d in S:
				for e in S:rod(Vector3(.46*d,.03,.29*e),Vector3(.36*d,.75,.23*e),.084,OAK,WOOD,7)
			band(0,0,.68,.74,.14,OAK,WOOD,12)
			band(0,0,.78,.753,.047,BRASS,METAL,12)
			for n in 4:
				var x:float=-.41+.25*n
				rod(Vector3(x,.94,-.32),Vector3(x,.94,.28),.127,tone if n%2 else IVORY,STONE,10)
				band(x,.29,.91,.042,.16,BRASS,METAL)
			if key=="mitten":
				rod(Vector3(-.06,1.01,.08),Vector3(-.06,1.51,.05),.17,tone,STONE,10,.135)
				rod(Vector3(.01,1.19,.08),Vector3(.23,1.39,.08),.084,tone,STONE,8)
				band(-.06,.08,1.03,.194,.084,IVORY,STONE)
		return finish()
