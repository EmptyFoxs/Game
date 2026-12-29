extends RefCounted

# 018. The pass, the ring and the opening order belong to different people.
# A cleared chamber has a false bottom, not another purse or a second chest.
const Cup=preload("res://saga/cup34.gd")
const Watch=preload("res://saga/watch16.gd")
const DROW="ruata34_door"
const FLOOR="ruata34_bottom"
const ELF=Cup.CELL
const TITLES=["Две двери сразу","По одному в темноте"]
const LORE=[
	"Таали опустила лук. Из обеих дверей вышли без оружия. Инерион пропустил дроу. Руата оставила знак Дома Ночи, чтобы однажды позвать её воинов.",
	"Инерион заговорил с часовыми. Дроу ушли боковым ходом. Последней скрылась Руата, оставив тебе знак разового вызова Дома Ночи."
]
const CALLS=["Три стука","Пауза","Один стук"]
var cloak:=-1
var ring:=false
var plan:=-1
var sent:=false
var pace:=0
var turn:=0

func reset():
	cloak=-1
	ring=false
	plan=-1
	sent=false
	pace=0
	turn=0

func write(cfg):
	cfg.set_value("saga","ruata34",[ring,cloak,plan,sent,pace,turn])

func read_save(s,cfg):
	if s.current()!=18 or not s.field.step or s.receipt:return
	var a=cfg.get_value("saga","ruata34",[])
	if not a is Array or a.size()!=6:return
	ring=is_same(a[0],true)
	if not a[1] is int or a[1] not in [0,1] or s.decision not in [-1,a[1]]:return
	cloak=a[1]
	if not ring or not a[2] is int or a[2] not in [0,1]:return
	plan=a[2]
	sent=is_same(a[3],true)
	if not a[4] is int or a[4] not in range(3) or not a[5] is int or a[5] not in range(3):return
	pace=a[4]
	if plan==1:turn=a[5]

func where_first(s)->String:
	return DROW if s.field.choice.get(17,s.traces.get(17,0))==1 else ELF

func task(s)->String:
	if cloak<0:return DROW
	if not ring:
		return FLOOR if s.g.locals.sites.has(FLOOR) else "chest"
	var first:=where_first(s)
	if sent:return ELF if first==DROW else DROW
	return first

func hint(s)->String:
	match task(s):
		DROW:return "Руата · пропуск дроу" if cloak<0 else "Правая дверь · Дом Ночи"
		ELF:return "Левая дверь · Инерион"
		FLOOR:return "Сундук · второе дно"
		_:return "Норы · сундук у караульной"

func target(s)->Vector2:
	return s.g.wild.center(1)+s.g.locals.DEPTH

func route(l)->String:
	if l.g.in_city:return "gate"
	if l.w.active:return "depth"
	if l.kind=="siege":return "battle"
	if l.annex:return "backdoor"
	if l.region!=1 or l.level!=0 or l.vault:return "exit"
	if l.kind=="city":return "dungeon"
	return task(l.g.saga) if l.kind=="dungeon" else "exit"

func _floor(l)->bool:
	return l.active and l.kind=="dungeon" and l.region==1 and l.level==0 and not l.annex and not l.vault

func _near(l)->bool:
	return _floor(l) and not l.danger() and l.near(task(l.g.saga))

static func drow_pos(data:Dictionary)->Vector2:
	return Cup.door_pos(data,1)

func install(l):
	if not _floor(l):return
	var s=l.g.saga
	var done:int=s.field.choice.get(18,-1)
	var live:bool=s.current()==18 and s.field.step>0 and not s.receipt
	var cup=s.field.cup
	if not live and done<0:
		for node in [DROW,FLOOR,"Cast_Руата"]:cup._clear(l,node)
		if s.current()==18 and not s.field.choice.has(16) and l.sites.has(ELF):cup.install(l)
		return
	var first:=where_first(s)
	var elf_title:="Камера Инериона"
	if sent and first==ELF:elf_title="Инерион · наготове"
	if done>=0:elf_title="Распахнутая дверца" if done==0 else "Оставленная цепь"
	cup.put_bars(l,elf_title,done>=0)
	var q:=drow_pos(l.data)
	if done<0 and not l.root.has_node("Cast_Руата"):l.g.castbook.spawn(l.root,"Руата",q+Vector2(0,-.77))
	if done>=0:cup._clear(l,"Cast_Руата")
	var drow_title:="Руата · Дом Ночи"
	if sent and first==DROW:drow_title="Руата · наготове"
	if done>=0:drow_title=TITLES[done]
	var wearer:int=cloak if done<0 else s.traces.get(18,-1)
	cup._prop(l,DROW,drow_title,q,Vector2(0,-.25),Art.new().door(done,wearer,sent and first==DROW))
	l.root.get_node(DROW).scale.x=.73 if Cup.recess(l.data,1) else 1.
	if done<0 and not ring and l.done("chest"):
		cup._prop(l,FLOOR,"Второе дно",l.sites.chest.pos,Vector2(0,.31),Art.new().bottom())
	else:cup._clear(l,FLOOR)

func use(l,key:String)->bool:
	if key not in [ELF,DROW,FLOOR] or not _floor(l):return false
	var s=l.g.saga
	if s.field.choice.has(18):
		var glove:="Плащ висит у щели, а на подоле кровь раненой." if s.traces.get(18)==0 else "В пустом кармане остался план караульной."
		var reply:="Инерион первым погасил свет." if s.field.choice[18]==1 else "Между дверьми лежит стрела без наконечника."
		l.g.note(glove if key==DROW else reply,5.)
		return true
	if s.current()!=18 or not s.field.playing(s):return false
	if key==FLOOR and l.near(FLOOR) and not l.danger() and l.done("chest"):
		chest(s)
		s.g.sound.play("loot")
		s.g.save_game()
		return true
	if key!=task(s) or not _near(l):
		l.g.note(hint(s),3.)
		return true
	s.field.note=""
	s.open()
	return true

func chest(s):
	var l=s.g.locals
	if ring or not _floor(l) or not l.done("chest") or not l.near("chest"):return
	ring=true
	install(l)
	l.g.note("Связка Тавора · "+hint(s),4.)

func signal_at(s,n:int)->int:
	var start:=(int(where_first(s)==DROW)+cloak+int(s.field.choice.get(16)==1))%3
	return posmod(start+(2-n if sent else n),3)

func lit(s)->int:
	return 1+(int(task(s)==DROW)+cloak+turn)%3

func _finish_door(s):
	var l=s.g.locals
	if not sent:
		sent=true
		pace=0
		turn=0
		install(l)
		s.g.panel("")
		s.g.note(hint(s),4.)
		s.g.save_game()
		return
	var vow:=plan
	s.field.choice[18]=vow
	s.trace_count=s.trace_needed()
	s.decision=cloak
	s.field.reset()
	s._resolve(vow)
	install(l)

func act(s,cmd:String):
	var l=s.g.locals
	if not _near(l) or task(s) not in [ELF,DROW]:return
	s.field.note=""
	if cloak<0:
		if cmd not in ["wounded","runner"]:return
		var side:=int(cmd=="runner")
		if s.decision not in [-1,side]:return
		cloak=side
		s.g.emit_event("meet",1,"Руата")
		s.g.emit_event("talk",1,"Руата")
		install(l)
		s.g.panel("")
		s.g.note(hint(s),4.)
	elif not ring:return
	elif plan<0:
		if cmd not in ["both","side"]:return
		plan=int(cmd=="side")
	elif cmd=="revise" and not sent:
		plan=-1
		pace=0
		turn=0
	elif plan==0:
		if cmd not in ["call0","call1","call2"]:return
		if int(cmd.right(1))==signal_at(s,pace):
			pace+=1
			if pace>=3:
				_finish_door(s)
				return
		else:
			pace=0
			s.field.note="За дверью тишина. Начни условный стук заново."
	else:
		if cmd not in ["wait","step"]:return
		if cmd=="step":
			if pace+1==lit(s):
				pace=0
				s.field.note="На полу свет. Вернись в тень и пережди обход."
			else:
				pace+=1
				if pace>=3:
					_finish_door(s)
					return
		turn=(turn+1)%3
	s.g.save_game()

func _passage(h,s,m:Vector2):
	var bright:=lit(s)
	for i in 4:
		var origin:=m+Vector2((i-1.5)*105,182)
		if i==bright:
			h.draw_colored_polygon(PackedVector2Array([origin+Vector2(0,-36),origin+Vector2(-45,11),origin+Vector2(45,11)]),Color("ed9d4ebb"))
			h.draw_circle(origin+Vector2(0,-29),8.,h.GOLD)
		h.draw_rect(Rect2(origin-Vector2(48,3),Vector2(96,23)),Color("d99962") if i==bright else Color("364751"))
		if i==pace:h.gem(origin+Vector2(0,6),14.,Color("80f3ea"))
		s.reader._fit(h,"Укрытие" if i==0 else "Ступень "+str(i),origin.x,m.y+228,101,h.IVORY,h.BODY,16)
	Watch.button(h,m,"wait","Переждать",-142,264)
	Watch.button(h,m,"step","Шагнуть",142,264)

func _signal(h,s,m:Vector2):
	for n in 3:
		var x:=(n-1)*192
		var i:=signal_at(s,n)
		var shade:Color=h.GOLD if n==pace else Color("8cd9c6") if n<pace else Color("92979e")
		if i==1:h.draw_line(m+Vector2(x-21,178),m+Vector2(x+21,178),shade,5.)
		else:
			for j in 3 if i==0 else 1:h.draw_circle(m+Vector2(x+19*(j-1 if i==0 else 0),178),6.,shade)
		s.reader._fit(h,CALLS[i],m.x+x,m.y+218,178,shade,h.BODY,22)
		Watch.button(h,m,"call"+str(n),CALLS[n],x,181)

func draw(h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var body:=""
	var height:=176
	if not _near(s.g.locals) or task(s) not in [DROW,ELF]:
		match task(s):
			DROW:body="Правая решётка у лестницы в Норах падальщиков. Руата ждёт под знаком паука. Подойди к ней после боя."
			ELF:body="Вернись к решётке слева от спуска. Инерион просовывает руку сквозь прутья. Слышишь, как звенит ключ?"
			FLOOR:body="Сундук уже открыт. Тавор спрятал связку под доской. На плане этажа выбери «Второе дно» и достань ключи."
			_:body="Тавор оставил нам связку в караульной. Пройди от камер к сундуку на первом ярусе и открой его. В дальнем конце зала добыча стражи, ключей там нет."
	elif cloak<0:
		body="Руата  ·  На мне плащ с пауком. Один. Закрой им раненую, чтобы часовой не узнал её. Или дай разведчику. Тогда он пройдёт в караульную и запомнит смену."
		for n in 2:
			if s.decision in [-1,n]:Watch.button(h,m,"runner" if n else "wounded","Разведчику" if n else "Раненой",290*n-145,278)
	elif plan<0:
		body="Ключи уже здесь, у Инериона." if where_first(s)==ELF else "Под ногтем Руаты остался воск с оттиска Клопа."
		body+=" Договоритесь об общем стуке и распахните обе двери вместе. Или уведите дроу под прикрытием Инериона, пока свет идёт по ступеням."
		Watch.button(h,m,"both","Обе двери",-145,278)
		Watch.button(h,m,"side","Тайный выход",145,278)
	else:
		height=81
		if plan==0:
			body="Ответь в обратном порядке. Инерион и Руата высвободят засовы вместе. Ответ подсвечен." if sent else "Передай три сигнала по порядку. Освободи цепь, оставив дверь на засове до ответа соседей."
			_signal(h,s,m)
		else:
			body="Веди раненую. Ступай на тёмную ступень. Каждый ход фонарь смещается вправо, с третьей на первую." if cloak==0 else "Разведчик знает обход. Шагай в тень. Фонарь переходит вправо каждый ход, с третьей на первую."
			_passage(h,s,m)
		if not sent:Watch.button(h,m,"revise","Сменить план",186,218,416,false)
	s.reader._fit(h,hint(s),m.x,p.y+37,609,h.HIGHLIGHT,h.TITLE,29)
	s.reader._paragraph(h,body,p+Vector2(34,62),590,height)
	if s.field.note!="":s.reader._fit(h,s.field.note,m.x,m.y+354,607,h.GOLD,h.BODY,18)
	Watch.button(h,m,"resume","К герою",-202,176,416,false)
	if s.g.wild.active and not s.g.wild.danger():Watch.button(h,m,"map","К цели",-14,166,416)
	if not ring and cloak<0:Watch.button(h,m,"battle","Обычный путь",186,218,416,false)

class Art extends "res://wild/places/atelier.gd":
	func bottom()->Mesh:
		box(0,.392,0,.68,.082,.23,OAK,WOOD)
		for j in 3:
			var x:=(j-1)*.17
			band(x,-.04,.451,.055,.052,BRASS,METAL,10)
			box(x,.475,.066,.038,.046,.183,BRASS,METAL)
		return finish()
	func door(done:int,wearer:int,ready:bool)->Mesh:
		rng.seed=34180
		for side in S:
			box(side*.73,.95,0,.145,1.9,.146,IRON,METAL)
			box(side*.73,1.81,0,.26,.167,.219,BRONZE,METAL)
			rod(Vector3(side*.76,1.88,0),Vector3(0,2.16,0),.056,BRASS,METAL,7)
			for j in 3:
				var h:=1.94-.088*j
				rod(Vector3(0,h,.042),Vector3(side*.23,h+(.07-j*.051),.071),.017,BRASS,METAL,6)
		jewel(0,1.862,.091,.115,ROSE,LIGHT)
		for j in 7:
			if done==0 and j in [2,3,4]:continue
			if done==1 and j>3:continue
			var x:=(j-3)*.195
			band(x,0,.1,.027,1.55,IRON,METAL,7)
			jewel(x,1.64,0,.058,BRASS,METAL)
		if ready or done>=0:box(.522,.908,.024,.247,.106,.096,BRASS,METAL)
		else:box(.046,.901,.024,.56,.089,.079,BRONZE,METAL)
		if wearer>=0:
			for j in 5:
				var x:=(j-2)*.078
				var c:=ROSE if wearer==0 else WATER_BLUE
				box(-.723+x,1.088,.11-.036*(j%2),.09,.986+.126*(j%2),.051,c.darkened(.2*(j%2)),CLOTH)
			jewel(-.728,1.52,.192,.082,BRASS,METAL)
		return finish()
