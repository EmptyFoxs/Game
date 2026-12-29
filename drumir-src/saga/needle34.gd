extends RefCounted

# 061. The promise opens a second approach. One shared save slot is enough:
# step 1 = collect a tool, 2 = anchor the outer end, 3 = work at the prisoner.
# The actual surrender of the Shadow remains a separate deed after the trial.
const Menu=preload("res://saga/watch16.gd")
const LOCKER:="needle61_board"
const RATCHET:="needle61_jaw"
const CRADLE:="needle61_loop"
const TITLES:=["Гребёнка Руаты","Обрезанная страховка"]
const LORE:=[
	"На зубцах остались два отпечатка. Макария отпустила свой рычаг, только когда Лаит сам снял петлю с горла.",
	"Лаит провёл ножом по волоску у щеки. Три нити упали к его ногам. Он закрыл лезвие ладонью, прежде чем потянуться к другим."]
const DELIVERY:=["Руата принесла рычаг и ушла. Сказала, что иначе опять станет просить Ллос вернуть ей князя.","Под половицей два свёртка. На одном было кольцо князя. Второй Лаит перевязал ниткой из своего рукава."]
const THREAD:=["Слева","В центре","Справа"]

func knot(s)->int:
	return s.field.choice.get(60,s.answers[60])

func pick(s)->int:
	return int(s.traces.get(58,-1)==1)

func turns(s)->int:
	return (1 if knot(s)==0 else 3)+int(s.traces.get(60,-1)==1)

func loose(s)->int:
	return posmod(knot(s)+s.traces.get(60,-1)+1,3)

func pins(s)->int:
	return 7^(1<<loose(s))

func echo(s)->String:
	var line:="Лаит оставил рычаг у стола." if s.field.choice[61]==0 else "Лаит унёс свой нож. На столе остался другой."
	line+=" Жрец помнит дорогу." if s.deeds.get(61)==0 else "У твоих ног нет Тени."
	match s.traces.get(61,-1):
		0:return line+" Пленник видел лезвие."
		1:return line+" Пауки не прошли."
	return line

func active(s)->bool:
	return s.current()==61 and s.field.playing(s)

func below(l)->bool:
	return l.active and l.kind=="dungeon" and l.region==15 and l.level==0 and not l.vault and not l.annex

func equipment(s)->bool:
	return s.oath and s.field.step==1

func target(s)->Vector2:
	var l=s.g.locals
	return s.g.wild.center(15)+(l.DOOR if equipment(s) else l.DEPTH)

func route(l)->String:
	var s=l.g.saga
	if l.g.in_city:return "gate"
	if l.w.active:return "door" if equipment(s) else "depth"
	if l.kind=="siege":return "battle"
	if l.region!=15:return "backdoor" if l.annex else "exit"
	if equipment(s):
		if l.kind=="city":return "companion" if s.promise(61)==0 else "house"
		if l.kind=="house" and s.promise(61)==1:return LOCKER
	elif l.kind=="city":return "dungeon"
	elif below(l):
		if not s.oath and not l.done("secret"):return "secret"
		return CRADLE if s.field.step==3 else RATCHET
	return "backdoor" if l.annex else "exit"

func hint(s)->String:
	if equipment(s):
		return "Второй рычаг  ·  Макария на площади" if s.promise(61)==0 else "Свёрток Лаита  ·  половица в доме"
	if not below(s.g.locals):return "Тёмные земли  ·  первый ярус"
	match route(s.g.locals):
		"secret":return "Сначала открой решётку"
		CRADLE:return "К Лаиту у входа  ·  крюк у петли"
	return "Гребёнка у натяжного рычага"

func begin(s):
	s.field.order=0
	s.field.bits=0
	s._locate()
	s.g.note(hint(s),4.)

func install(l):
	if not l.active or l.region!=15 or not is_instance_valid(l.root):return
	var s=l.g.saga
	var f=s.field
	var end:int=f.choice.get(61,-1)
	var deed:int=s.deeds.get(61,-1)
	var working:=active(s)
	for key in [LOCKER,RATCHET,CRADLE]:
		var keep:=false
		if key==LOCKER:
			keep=working and equipment(s) and s.promise(61)==1 and l.kind=="house"
		elif below(l):
			keep=(working and not equipment(s) and (f.step==3 if key==CRADLE else f.step!=3)) or (end>=0 and key==CRADLE)
		if not keep:
			if l.sites.has(key):
				if l.target==key:l.stop()
				f.cup._clear(l,key)
			continue
		var mark:=pick(s) if key==LOCKER else 0
		var signature:=hash([f.step,f.order,f.bits,end,deed,mark])
		if l.sites.has(key) and l.sites[key].get("version")==signature:continue
		var at:Vector2
		if l.sites.has(key):at=l.sites[key].pos
		elif key==LOCKER:at=s.witness.spot(l)
		else:at=s.fittings.position_at(l,l.sites.secret.pos if key==RATCHET else l.data.start)
		var label:="Половица" if key==LOCKER else ("Гребёнка" if key==RATCHET else "Петля Лаита")
		if end>=0:label=TITLES[end]
		var shape:=Art.new().rig(key,f.order if working else 0,f.bits if working else 0,end,deed,mark)
		f.cup._prop(l,key,label,at,Vector2.ZERO,shape)
		l.sites[key].version=signature
	if not below(l):return
	var actor=l.root.get_node_or_null("Needle61_cast")
	if not working or not l.sites.has(CRADLE):
		if actor:actor.free()
		return
	if not actor:
		actor=l.g.castbook.spawn(l.root,"Лаит",l.sites[CRADLE].pos)
		actor.name="Needle61_cast"
		actor.scale*=.712
		actor.position.y=.082
		# His equipment has been taken. Keep the costume and idle motion.
		for arm in actor.arms:
			for part in arm.get_children():
				if part.name in ["Relic","Light"]:part.hide()

func near(s)->bool:
	var l=s.g.locals
	if not active(s) or not l.active or l.region!=15 or s.g.hp<=0.:return false
	if l.hostile() and l.danger():return false
	var key:=route(l)
	return key in [LOCKER,"companion",RATCHET,CRADLE] and l.near(key)

func use(l,key:String)->bool:
	if key not in [LOCKER,"companion",RATCHET,CRADLE] or not l.near(key):return false
	var s=l.g.saga
	if key=="companion" and not (active(s) and equipment(s) and s.promise(61)==0 and l.visitor==s.speaker()):return false
	if key==CRADLE and s.field.choice.has(61):
		l.g.note(LORE[s.field.choice[61]],5.)
		return true
	if not active(s):return false
	if route(l)!=key or not near(s):l.g.note(hint(s),4.)
	else:
		s.field.note=""
		s.open()
		if key=="companion":l.g.trail.speech.say(l.g.trail,DELIVERY[0],"Макария")
		if key==CRADLE:l.g.trail.speech.say(l.g.trail,"Петлю видно? Хорошо. Я перестал её чувствовать.","Лаит")
	return true

func stow(s,way:int):
	var f=s.field
	f.order=way
	f.bits=0
	f.step=2
	walk(s)

func walk(s):
	s._locate()
	s.g.save_game()
	s.g.panel("")
	s.g.note(hint(s),4.)

func act(s,k:String):
	var f=s.field
	var l=s.g.locals
	f.note=""
	if k=="map":
		f.briar.preview(s)
		return
	if k=="battle" and f.step==1:
		f.reset()
		walk(s)
		return
	if not near(s):return
	if equipment(s):
		if s.promise(61)==0:
			if k=="second":stow(s,0)
		elif k in ["l","r"]:
			if int(k=="r")==pick(s):stow(s,1)
			else:f.note="Пустая оправа князя. Проверь другой свёрток."
		return
	if f.step==1:
		if k in ["split","cut"]:stow(s,int(k=="cut"))
		return
	if f.step==2:
		if f.order==0:
			if k in ["up","down"]:f.bits=clampi(f.bits+(1 if k=="up" else -1),0,5)
			elif k=="pin" and f.bits!=turns(s):f.note="Стало теснее. Ослабь на зубец." if f.bits>turns(s) else "Гребёнка болтается. Подтяни."
			elif k!="pin":return
		else:
			if k in ["line0","line1","line2"]:f.bits^=1<<int(k.right(1))
			elif k=="pin" and f.bits!=pins(s):f.note="Жила дёрнулась у виска. Оставь её свободной." if f.bits&(1<<loose(s)) else "Обе страховки должны лечь на скобу."
			elif k!="pin":return
		if k=="pin" and f.note.is_empty():
			f.step=3
			f.bits=0
			walk(s)
			return
	elif f.step==3:
		if k not in ["brace","free"]:return
		if k=="brace":f.bits=1
		elif f.bits==0:f.note="Падающий край зацепит остальных. Подложи опору."
		else:
			f.choice[61]=f.order
			f.reset()
			s.count=s.needed()
			s.state=s.trials.initial(s.encounter())
			install(l)
			s.g.save_game()
			s.g.hud.queue_redraw()
			return
	install(l)
	s.g.save_game()
	s.g.hud.queue_redraw()

func draw(h,s,p:Vector2):
	var f=s.field
	var m:=p+Vector2(329,0)
	var line:=""
	if not near(s):
		if equipment(s):line=s.path(61)[2]
		elif f.step==3:line="Скоба щёлкнула. У входа дрогнула петля на шее Лаита. Вернись к нему, пока Макария держит сеть."
		elif s.oath:line="Со стороны спуска подойди к гребёнке. Захваченное из города орудие достанет до натяжного рычага сквозь решётку."
		else:line="В первом зале Тёмных земель открой решётку и подойди к гребёнке. На ней есть запасная рукоять и осколок лезвия."
	elif equipment(s):
		line=DELIVERY[s.promise(61)]
		if s.promise(61)==0:
			Menu.button(h,m,"second","Принять второй рычаг",0,430,281)
		else:
			line+=" Обод отпечатался "+("слева." if pick(s) else "справа.")
			Menu.button(h,m,"l","Левый",-139,265,281)
			Menu.button(h,m,"r","Правый",139,265,281)
	elif f.step==1:
		line="Шестерня тянет сеть к стене. Рукоять выдержит натяжение. Осколком можно рассечь страховку. Каким способом освободить Лаита?"
		Menu.button(h,m,"split","Рукоять",-147,272,282)
		Menu.button(h,m,"cut","Осколок",147,272,282)
	elif f.step==2:
		var prior:="Павший дал слабину." if knot(s)==0 else "Отвод натянулся у виска."
		if f.order==0:
			line=prior+" Подведи зубец под метку, затем вставь шплинт. Если перестараться, петля затянется."
			for j in 6:
				var a:=m+Vector2((j-2.5)*70.,207)
				h.draw_rect(Rect2(a-Vector2(24,5),Vector2(48,10)),h.BRASS)
				if j==f.bits:h.gem(a,13,h.GOLD)
				if j==turns(s):h.gem(a-Vector2(0,22),8,s.reader.JADE)
			Menu.button(h,m,"down","Ослабить",-187,176,286)
			Menu.button(h,m,"up","Подтянуть",0,177,286)
			Menu.button(h,m,"pin","Шплинт",187,176,286)
		else:
			line=prior+" "+THREAD[loose(s)]+" бьётся жила Лаита. Подцепи две другие нити и закрепи. Повторное нажатие снимет нить."
			for j in 3:Menu.button(h,m,"line"+str(j),THREAD[j],(j-1)*193,183,210,bool(f.bits&(1<<j)))
			Menu.button(h,m,"pin","Закрепить на скобе",0,371,290)
	else:
		line="Лаит  ·  Петлю видно? Хорошо. Я перестал её чувствовать. Внизу ещё люди."
		line+=[" Верёвка занята. Подай мне пояс."," Пауков отрезали. Подай конец."," Придётся подложить ножны."][posmod(s.decision,3)]
		var prop:String=["Подложить пояс","Подать верёвку","Подложить ножны"][posmod(s.decision,3)]
		if f.bits==0:Menu.button(h,m,"brace",prop,-148,283,287)
		else:s.reader._fit(h,"Опора на месте",m.x-148,m.y+285,270,s.reader.JADE,h.BODY,21)
		Menu.button(h,m,"free","Срезать" if f.order==1 else "Отвести зубцы",148,283,287)
	s.reader._fit(h,hint(s),m.x,p.y+36,604,h.HIGHLIGHT,h.TITLE,27)
	s.reader._paragraph(h,line,p+Vector2(34,63),590,111 if f.step==2 else 177)
	if f.note!="":s.reader._fit(h,f.note,m.x,p.y+350,600,h.GOLD,h.BODY,19)
	Menu.button(h,m,"resume","К герою",-196,184,414,false)
	if s.g.wild.active and not s.g.wild.danger():Menu.button(h,m,"map","К цели",-9,159,414)
	if f.step==1:Menu.button(h,m,"battle","Обычный путь",187,209,414,false)

class Art extends "res://craft24/geometry.gd":
	func oval(at:Vector3,width:float,height:float,cut:bool,colour:Color):
		for j in 18:
			var a:=TAU*j/18.
			var b:=TAU*(j+1)/18.
			if cut and j in [11,12,13,14]:continue
			rod(at+Vector3(cos(a)*width,sin(a)*height,0),at+Vector3(cos(b)*width,sin(b)*height,0),.023,colour,CLOTH,6)

	func rig(key:String,mode:int,flags:int,end:int,deed:int,mark:int)->Mesh:
		rng.seed=6061
		if key=="needle61_board":
			for j in 5:box(0,.056,(j-2)*.196,1.36,.098,.178,vary(BEAM),WOOD)
			for side in S:
				ashlar(Vector3(.307*side,.206,0),Vector3(.27,.093,.365),.084,IVORY,CLOTH)
				box(.306*side,.31,.02,.544,.023,.079,ROSE,CLOTH)
				jewel(side*.306,.329,.021,.071,BRASS,METAL)
				if int(side>0)!=mark:
					for i in 14:
						var base:=Vector3(side*.306,.312,-.157)
						var a:=TAU*i/14.
						var b:=TAU*(i+1)/14.
						rod(base+Vector3(cos(a)*.092,0,sin(a)*.092),base+Vector3(cos(b)*.092,0,sin(b)*.092),.012,BRONZE,METAL,6)
				else:
					for i in S:rod(Vector3(side*.306,.34,.021),Vector3(side*.306+.135*i,.31,.201),.016,IVORY,CLOTH,6)
			return finish()
		if key=="needle61_jaw":
			for side in S:
				ashlar(Vector3(.549*side,.14,0),Vector3(.166,.14,.271),.048,IRON,METAL)
				rod(Vector3(.549*side,.165,0),Vector3(.549*side,1.313,.021),.084,BRONZE,METAL,7)
				jewel(.549*side,1.313,.021,.108,BRASS,METAL)
			rod(Vector3(-.55,.612,0),Vector3(.55,.612,0),.093,BRASS,METAL,8)
			for j in 6:box((j-2.5)*.16,.764,.019,.094,.313,.138,IRON,METAL)
			if mode==0:
				var point:=Vector3((flags-2.5)*.16,.749,.11)
				rod(point,point+Vector3(.13,.62,.377),.055,BEAM,WOOD,7)
				stone(point+Vector3(.13,.62,.377),Vector3.ONE*.093,BRASS,METAL,8)
			else:
				rod(Vector3(-.43,.377,.28),Vector3(.21,.862,.315),.061,IVORY,METAL,6,.006)
				rod(Vector3(-.624,.234,.28),Vector3(-.43,.377,.28),.055,ROSE,CLOTH,8)
				rod(Vector3(-.34,.257,.28),Vector3(-.52,.497,.28),.033,BRASS,METAL,8)
			for j in 3:
				var point:=Vector3((j-1)*.249,.89,.0)
				var held:=mode==1 and bool(flags&(1<<j))
				rod(point,point+Vector3(.031,.719,.363 if held else -.15),.027,ROSE if held else IVORY,CLOTH,6)
			return finish()
		for side in S:
			rod(Vector3(.473*side,.069,0),Vector3(.329*side,1.54,.062),.061,BRONZE,METAL,7)
			rod(Vector3(.329*side,1.54,.062),Vector3(0,1.684,0),.047,BRASS,METAL,6)
			for j in 4:
				var p:=Vector3((.374+j*.019)*side,.45+.218*j,.01)
				rod(p,p+Vector3(-side*.21,.247,.054),.013,IVORY,CLOTH,6)
		var height:=.48 if end<0 else .216
		oval(Vector3(0,1.608-height,.126),.281,height,end==1,ROSE if end<0 else IVORY)
		if end<0:
			for side in S:
				var top:=Vector3(.329*side,1.54,.062)
				var shoulder:=Vector3(.26*side,1.072,.138)
				stem([top,shoulder,shoulder+Z*.068,shoulder-X*side*.053+U*.097],[.029,.028,.021,.012],IVORY,CLOTH,6)
		ashlar(Vector3(0,.118,.415),Vector3(.379,.118,.233),.037,STONE_GREY,STONE)
		if flags==1 or end>=0:rod(Vector3(-.452,.327,.241),Vector3(.452,.327,.241),.049,OAK,WOOD,7)
		if end>=0:
			rod(Vector3(-.18,.257,.455),Vector3(.261,.257,.455),.056,IRON,METAL,5,.002)
			rod(Vector3(-.165,.257,.327),Vector3(-.165,.257,.591),.029,BRASS,METAL,6)
			if deed==1:oval(Vector3(.09,.74,.0),.083,.392,false,SOOT)
			elif deed==0:
				for j in 3:box((j-1)*.089,.256,.553,.029,.025,.069,IVORY,STONE)
		return finish()
