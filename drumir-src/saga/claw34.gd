extends RefCounted

# Two machines on opposite ends of the lake. The lift is for cargo only.
const Menu=preload("res://saga/watch16.gd")
const TITLES={42:["Мостки Пухи","Парный блок"],43:["Чистый коготь","Колба Вжик"]}
const LORE={42:["Пуха чертит мелом на мостках. «За чертой бьёт хвост. Здесь упри дубину в доски».","Пуха чертит мелом на уступе. «Хвост достаёт досюда. Кинь трос второго блока под лапы»."],43:["Вжик заворачивает чистый коготь для Трора. «Глянь, Бомба, дубина оставила зарубку!»","Вжик запечатывает колбу для Трора. Бомба не сводит глаз с капли яда. «Только не тряси»."]}
const PIN=["Сумка целителя","Подвес для пробы"]
const CARGO=["Сокол","Мышь","Сумка","Один"]
const LINES={
	"claw34_shop":["Пуха","Сверху нас не видят. Дашь мостки для носилок или соберёшь тягу для ловушки?"],
	"claw34_lift":["Пуха","Клеть берёт тебя и один груз. Сокол схватит мышь, а мышь сгрызёт сумку. Не оставляй их наедине."],
	"claw34_brace":["Бомба","Сбить замах и смыть яд? Или поддеть панцирь тросом, взять коготь с ядом?"],
	"claw34_fang":["Вжик","Выведи борозду из зажима, иначе сколешь кончик."]
}
const SHOP="claw34_shop"
const HOIST="claw34_lift"
const BRACE="claw34_brace"
const CLAW="claw34_fang"
var mode:=-1
var load_bits:=0
var issued:=false
var cut:=0

func reset():
	mode=-1
	load_bits=0
	issued=false
	cut=0

func write(cfg):
	cfg.set_value("saga","claw34",[mode,load_bits,issued,cut])

func read_save(s,cfg):
	if not s.field.step or s.current() not in [42,43] or s.receipt:return
	var a=cfg.get_value("saga","claw34",[])
	if not a is Array or a.size()!=4 or not a[0] is int or a[0] not in [0,1]:return
	mode=a[0]
	if s.current()==42:
		if a[1] is int and a[1] in [0,1,2,4,5,10,11,13,14,15]:load_bits=a[1]
	else:
		issued=is_same(a[2],true)
		if a[3] is int and a[3] in range(4):cut=a[3]

func echo43(s)->String:
	return LORE[42][s.field.choice[42]]+(" Целитель спустился." if s.traces.get(42)==0 else " Подняли пробу яда." if s.traces.get(42)==1 else "")

func begin(s):
	if s.g.locals.active:
		s.witness.install(s.g.locals)
		install(s.g.locals)
	s.g.note(hint(s),4.)

func _below(l)->bool:
	return l.active and l.kind=="dungeon" and l.region==6 and not l.annex and not l.vault

func target(s)->Vector2:
	return s.g.wild.center(6)+s.g.locals.DEPTH

func route(l)->String:
	if l.g.in_city:return "gate"
	if l.w.active:return "depth"
	if l.active and l.region==6 and l.kind=="city":return "dungeon"
	if not _below(l):return "backdoor" if l.annex else "exit"
	if l.g.saga.current()==42:
		if l.level!=0:return "exit"
		return SHOP if mode<0 else HOIST
	if l.level==0:return "down"
	if mode<0:return BRACE
	return CLAW if l.done("boss") else "boss"

func hint(s)->String:
	var l=s.g.locals
	if not _below(l):return "Мрачная долина  ·  Залы эха"
	match route(l):
		SHOP:return "Слепое озеро  ·  у верстака Пухи"
		HOIST:return "Клеть  ·  уступ" if load_bits&8 else "Клеть  ·  у лебёдки"
		"down":return "К лестнице  ·  Серый лабиринт"
		BRACE:return "Бомба  ·  упор у лестницы"
		"boss":return "Хранитель  ·  помоги Бомбе"
		CLAW:return "Вжик  ·  коготь у логова"
	return "Выше  ·  Слепое озеро"

func install(l):
	if not _below(l):return
	var s=l.g.saga
	var i:=42 if l.level==0 else 43
	var done:int=s.field.choice.get(i,-1)
	var active:bool=s.current()==i and s.field.playing(s)
	for key in ([SHOP,HOIST] if i==42 else [BRACE,CLAW]):
		var first:bool=key in [SHOP,BRACE]
		var show:bool=(not first and done>=0) or (active and (first or (mode>=0 and (i==42 or l.done("boss")))))
		if not show:
			if l.sites.has(key):
				if l.target==key:l.stop()
				s.field.cup._clear(l,key)
			continue
		var plan:=done if done>=0 else mode
		var state:=15 if done>=0 else load_bits
		var rev:=hash([plan,state,done])
		if l.sites.has(key) and l.sites[key].get("rev")==rev:continue
		var anchor:Vector2=l.data.start if first else l.sites.down.pos if i==42 else l.sites.boss.pos
		var at:Vector2=l.sites[key].pos if l.sites.has(key) else s.fittings.position_at(l,anchor)
		var mesh:Mesh
		var title:String
		match key:
			SHOP:
				mesh=Art.new().bench(plan)
				title="Верстак Пухи"
			HOIST:
				mesh=Art.new().lift(plan,state)
				title="Клеть над озером"
			BRACE:
				mesh=Art.new().club(plan)
				title="Дубина Бомбы"
			CLAW:
				mesh=Art.new().fang(done)
				title="Коготь мантикоры"
		if done>=0:title=TITLES[i][done]
		s.field.cup._prop(l,key,title,at,Vector2.ZERO,mesh)
		l.sites[key].rev=rev

	var who:=SHOP if i==42 else CLAW if l.sites.has(CLAW) and active else BRACE
	var old=l.root.get_node_or_null("Claw34_cast")
	if old and (not active or old.who!=LINES[who][0]):
		old.free()
		old=null
	if active and not old:
		var anchor:Vector2=l.sites[who].pos
		var pos:=_standing(l,anchor)
		if pos.is_finite():
			var actor=l.g.castbook.spawn(l.root,LINES[who][0],pos)
			actor.name="Claw34_cast"
			actor.rotation.y=atan2(anchor.x-pos.x,anchor.y-pos.y)

func _standing(l,point:Vector2)->Vector2:
	# The companion stands beside the prop, not on the stairs or a trap.
	for r in [1.52,1.86,1.19]:
		for i in 16:
			var p:Vector2=point+Vector2.RIGHT.rotated((i+10)*TAU/16.)*r
			if not l.valid(p,.5) or not l.clear_path(p,point,.36):continue
			var space:float=p.distance_squared_to(l.data.start)
			for k in l.sites:space=minf(space,p.distance_squared_to(l.sites[k].pos))
			for t in l.data.traps:space=minf(space,p.distance_squared_to(t)*.5)
			if space>1.3:return p
	return Vector2.INF

func use(l,key:String)->bool:
	if key not in [SHOP,HOIST,BRACE,CLAW] or not _below(l) or not l.near(key):return false
	var s=l.g.saga
	var i:=42 if l.level==0 else 43
	if s.field.choice.has(i):l.g.note(LORE[i][s.field.choice[i]],4.)
	elif s.current()==i and s.field.playing(s) and not l.danger():
		if route(l)!=key:l.g.note(hint(s),4.)
		else:
			s.field.note=""
			s.open()
			s.g.trail.speech.say(s.g.trail,LINES[key][1],LINES[key][0])
	return true

func _near(s)->bool:
	var l=s.g.locals
	if not _below(l) or l.danger():return false
	var site:=route(l)
	return site in [SHOP,HOIST,BRACE,CLAW] and l.sites.has(site) and l.near(site)

func _help(s)->int:
	return s.field.choice.get(41,-1) if s.current()==42 else s.field.choice.get(42,-1)

# One intervention in the first wind-up. An earlier clear never forces a respawn.
func engage(l,f:Dictionary):
	if issued or mode<0 or not _below(l) or not l.g.saga.field.playing(l.g.saga) or f.wind<=0. or l.g.grace>0.:return
	issued=true
	var g=l.g
	var extra:=_help(g.saga)==mode
	if mode==0:
		f.wind=0.
		f.stun=maxf(f.stun,3. if extra else 1.8)
	else:f.breach=maxf(f.get("breach",0.),6. if extra else 4.)
	g.ring(g.xz(f.node.position),1.5,Color("81dccb") if mode==0 else Color("e7a455"),.48)
	g.note("Бомба сбила замах!" if mode==0 else "Бомба вскрыла броню!",3.)
	g.save_game()

func _gap(s)->int:
	return 1 if s.traces.get(41)==0 else 3 if s.traces.get(41)==1 else 2

func pin_act(w,s,cmd:String):
	var n:int=w.progress.get(169,0)%5
	w.notice=""
	if cmd=="tap":n=(n+1)%5
	elif cmd=="pull":n=posmod(n-1,5)
	elif cmd=="set":
		if n==_gap(s):
			w.Night.close(w,s,0)
			return
		w.notice="Щека зажала ось. Совмести риски на кольцах."
	else:return
	w.progress[169]=n
	s.g.save_game()
	s.g.hud.queue_redraw()

func pin_draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var n:int=w.progress.get(169,0)%5
	s.reader._fit(h,"Палец лебёдки",m.x,p.y+37,610,h.HIGHLIGHT,h.TITLE,28)
	var clue:="На железе пятно сгоревшего воска." if _gap(s)==1 else "Клочок подложного списка застрял в оси." if _gap(s)==3 else "На оси отчётливо видна трещина."
	s.reader._paragraph(h,clue+" Поверни нижнее кольцо. Обе золотые риски должны совпасть.",p+Vector2(34,67),590,103)
	for i in 5:
		h.draw_rect(Rect2(m+Vector2(i*90-218,184),Vector2(76,20)),h.GOLD if i==_gap(s) else Color("435667"))
		h.draw_rect(Rect2(m+Vector2(i*90-218,209),Vector2(76,20)),h.HIGHLIGHT if i==n else Color("546670"))
	w.button(h,m,"pull","Влево",-196,292,181)
	w.button(h,m,"tap","Вправо",0,292,181)
	w.button(h,m,"set","Вбить",196,292,181,true)
	s.reader._fit(h,w.notice,m.x,p.y+410,610,h.GOLD,h.BODY,18)

func _leave(s):
	install(s.g.locals)
	s.g.save_game()
	s.g.panel("")
	s.g.note(hint(s),4.)

func _tooth(s)->int:
	return posmod(2+mode-int(s.traces.get(42)==mode),4)

func act(s,key:String):
	var f=s.field
	var g=s.g
	var l=g.locals
	f.note=""
	if key=="map":
		f.briar.preview(s)
		return
	if key=="battle" and mode<0:
		f.reset()
		install(l)
		s._locate()
		g.save_game()
		g.panel("")
		return
	if not _near(s):return
	var i:int=s.current()
	if mode<0:
		if key not in ["brace","cable"]:return
		mode=int(key=="cable")
		if i==42 and _help(s)==mode:load_bits=10
		_leave(s)
		return
	if i==42:
		if key=="send" and load_bits==15:
			f.choice[42]=mode
			f.reset()
			install(l)
			s._resolve()
			g.sound.play("rune")
			return
		if not key.begins_with("ride") or key.length()!=5 or not key.right(1).is_valid_int():return
		var dest:int=s.trials.sail(load_bits,key.right(1).to_int())
		if dest<0:f.note="Пуха держит тормоз. Кого оставишь без присмотра?"
		else:
			load_bits=dest
			install(l)
			g.sound.play("rune")
	elif key=="cut":cut=(cut+1)%4
	elif key=="draw":
		if _tooth(s)!=cut:f.note="Ещё рано. Коготь треснет под губкой."
		else:
			f.choice[43]=mode
			f.reset()
			install(l)
			s.signal_event("boss",6,"dungeon")
			g.sound.play("rune")
			return
	else:return
	g.save_game()
	g.hud.queue_redraw()

func _who(far:bool)->String:
	var names:=PackedStringArray()
	for i in 3:
		if bool(load_bits&(1<<i))==far:names.append(CARGO[i])
	if bool(load_bits&8)==far:names.append("Ты")
	return " · ".join(names) if names.size()>0 else "—"

func draw(h,s,p:Vector2):
	var f=s.field
	var m:=p+Vector2(329,0)
	var line:=""
	var height:=174
	if not _near(s):
		if s.current()==42:
			line="Пуха ждёт у верстака на первом ярусе. Оттуда иди к лебёдке у дальней лестницы. Клеть поднимет груз. Сам спускайся по ступеням."
		else:line="У входа на второй ярус осмотри дубину. Помоги Бомбе одолеть хранителя и отдай Вжик коготь у логова."
	elif mode<0:
		if s.current()==42:
			line="Пуха присела на корточки. «"+LINES[SHOP][1]+"»"
			line+=[" Щепа с заслона сэкономит первый рейс."," Запасной блок сэкономит первый рейс.",""][posmod(_help(s),3)]
			Menu.button(h,m,"brace","Сбить мостки",-148,277)
			Menu.button(h,m,"cable","Спарить блоки",148,277)
		else:
			line="Бомба протянула дубину. «"+LINES[BRACE][1]+"»"
			line+=[" Мостки продлят оглушение."," Парный блок дольше держит броню открытой.",""][posmod(_help(s),3)]
			Menu.button(h,m,"brace","Сбить замах",-148,277)
			Menu.button(h,m,"cable","Сорвать броню",148,277)
	elif s.current()==42:
		height=93
		line=LINES[HOIST][1]
		for j in 2:s.reader._fit(h,("Уступ    " if j else "Низ    ")+_who(j==1),m.x,p.y+173+36*j,590,h.GOLD if bool(load_bits&8)==bool(j) else h.IVORY,h.BODY,21)
		if load_bits==15:Menu.button(h,m,"send","Закрепить клеть",0,298)
		else:
			for j in 4:
				if j<3 and bool(load_bits&8)!=bool(load_bits&(1<<j)):continue
				Menu.button(h,m,"ride"+str(j),CARGO[j],154*j-231,144,287)
	else:
		height=121
		line="Вжик развернула холст. «"+LINES[CLAW][1]+"» "+("Целитель указал чистую грань." if s.traces.get(42)==0 else "Образец показал, где лежит яд." if s.traces.get(42)==1 else "Чёрный след выдаёт грань.")
		s.reader._fit(h,"Грань  %d / 4      Зажим  %d / 4"%[_tooth(s)+1,cut+1],m.x,p.y+209,590,h.GOLD,h.BODY,23)
		Menu.button(h,m,"cut","Повернуть",-148,277)
		Menu.button(h,m,"draw","Извлечь",148,277)
	s.reader._fit(h,hint(s),m.x,p.y+37,610,h.HIGHLIGHT,h.TITLE,28)
	s.reader._paragraph(h,line,p+Vector2(34,64),590,height)
	if f.note!="":s.reader._fit(h,f.note,m.x,p.y+355,610,h.GOLD,h.BODY,18)
	Menu.button(h,m,"resume","К герою",-201,176,416,false)
	if s.g.wild.active and not s.g.wild.danger():Menu.button(h,m,"map","К цели",-14,166,416)
	if mode<0:Menu.button(h,m,"battle","Обычный путь",186,218,416,false)

class Art extends "res://wild/places/atelier.gd":
	func pin(done:int)->Mesh:
		rng.seed=421
		barrel(0,0,0,.82)
		rod(Vector3(-.44,.8,0),Vector3(.44,.8,0),.12,IRON,METAL,10)
		for x:float in S:rod(Vector3(.25*x,.8,0),Vector3(.34*x,.8,0),.19,BRASS,METAL,10)
		if done<0:box(0,.915,0,.04,.025,.16,ROSE,METAL)
		else:jewel(0,1.,0,.135,WATER_BLUE if done==0 else ROSE,GLASS)
		return finish()

	func bench(plan:int)->Mesh:
		rng.seed=422
		for x:float in S:
			for z:float in S:box(.36*x,.33,.2*z,.13,.66,.13,BEAM,WOOD)
		for i in 3:box(0,.65,.215*(i-1),1.06,.095,.2,OAK,WOOD)
		for i in 4:box(-.15,.725+i*.06,-.1,.63,.055,.14,IVORY if plan==0 else OAK,WOOD)
		for i in 2:band(.23,.12,.73+i*.086,.15,.07,BRASS if plan==1 else IRON,METAL)
		rod(Vector3(-.5,.6,-.26),Vector3(-.5,1.32,-.26),.039,BRONZE,METAL)
		flag(-.5,1.3,-.26,.29,.36,PINE)
		return finish()

	func lift(plan:int,bits:int)->Mesh:
		rng.seed=423
		for x:float in S:
			box(.5*x,.08,0,.26,.14,.83,IRON,METAL)
			box(.5*x,.93,0,.12,1.74,.14,BEAM,WOOD)
			for j in [.24,1.59]:box(.5*x,j,0,.155,.09,.165,BRASS,METAL)
			rod(Vector3(.5*x,.13,.31),Vector3(.5*x,.79,0),.054,OAK)
		box(0,1.74,0,1.26,.12,.21,OAK,WOOD)
		for x:float in S:
			if plan==0 and x>0.:continue
			rod(Vector3(.18*x,1.66,-.16),Vector3(.18*x,1.66,.16),.146,BRASS,METAL,10)
		var y:=.94 if bits&8 else .2
		for j in 4:box(0,y,(j-1.5)*.149,.85,.068,.134,OAK,WOOD)
		for x:float in S:
			for z:float in S:rod(Vector3(.38*x,y,.23*z),Vector3(.13*x,1.67,.065*z),.018,IVORY)
			box(0,y+.12,.25*x,.85,.17,.056,IRON,METAL)
		for j in 3:
			if bool(bits&(1<<j))==bool(bits&8):jewel((j-1)*.222,y+.22,0,.108,[IVORY,STONE_GREY,ROSE][j])
		if plan==0:
			for j in 5:box(0,.087,.44+j*.123,.64,.056,.11,OAK,WOOD)
		return finish()

	func club(plan:int)->Mesh:
		rng.seed=433
		band(0,0,0,.42,.22,STONE_GREY)
		rod(Vector3(-.21,.18,.05),Vector3(.22,1.4,0),.083,BEAM,WOOD,8,.145)
		for j in 4:
			var a:=Vector3(.091+j*.035,1.02+j*.1,0)
			rod(a,a+Vector3(.035,.09,0),.235 if j in [1,2] else .18,IRON if j%2 else BRASS,METAL,9)
		for x:float in S:
			rod(Vector3(.18,1.25,0),Vector3(.18+x*.36,1.25-x*.11,0),.112,IVORY,METAL,6,.016)
		if plan==0:box(0,.27,.21,.93,.13,.14,OAK,WOOD)
		if plan==1:band(-.24,.1,.23,.19,.12,BRASS,METAL)
		return finish()

	func fang(done:int)->Mesh:
		rng.seed=434
		band(0,0,.02,.41,.18,BEAM,WOOD)
		band(0,0,.18,.44,.08,BRASS,METAL)
		if done==0:
			for j in 4:box(0,.31+j*.083,.015*j,.78-.062*j,.088,.52,IVORY,CLOTH)
			box(0,.48,0,.115,.4,.59,PINE,CLOTH)
		elif done==1:
			ring(0,0,.25,.16,.48,.31,WATER_BLUE,GLASS)
			ring(0,0,.48,.31,.87,.13,PINE,GLASS)
			band(0,0,.87,.159,.12,BRASS,METAL)
			band(0,0,.99,.111,.11,ROSE,WOOD)
		else:
			var a:=Vector3(-.16,.31,0)
			for j in 6:
				var b:=a+Vector3(sin(j*.32-.32),cos(j*.32-.32),0)*.181
				rod(a,b,.21-.032*j,IVORY if j else SOOT,STONE,9,.18-.032*j)
				a=b
			jewel(a.x,a.y-.037,a.z,.057,PINE,GLASS)
		return finish()
