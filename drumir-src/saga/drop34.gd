extends RefCounted

# The shore station belongs to a streamed coastal cell. The landing stone
# belongs to the first regular floor. Neither marker can move the hero.
const Menu=preload("res://saga/watch16.gd")
const BANK=Vector2(-245,10)
const STONE="drop34_plate"
const LIFT="drop34_car"
const TITLES={33:["Белый круг","Пустые скобы"],34:["Носилки у порога","Пустая клеть"]}
const LORE={33:["Бурый оставил белый круг для отставших.","Знак Дома снят. Остались две медные скобы."],34:["Первыми вынесли раненых.","Пустая клеть увела резерв Котов."]}
var knot:=-1
var marked:=false
var dot:=Vector2i.ZERO
var captured:=false
var helped:=false
var loadout:=-1
var mass:=0

func reset():
	knot=-1
	marked=false
	dot=Vector2i.ZERO
	captured=false
	helped=false
	loadout=-1
	mass=0

func write(cfg):
	cfg.set_value("saga","drop34",[knot,marked,dot,captured,helped,loadout,mass])

func read_save(s,cfg):
	if s.current() not in [33,34] or not s.field.step or s.receipt:return
	var a=cfg.get_value("saga","drop34",[])
	if not a is Array or a.size()!=7:return
	if s.current()==33:
		if not s.field.bits&1 or not a[0] is int or a[0] not in range(4):return
		knot=a[0]
		marked=is_same(a[1],true) and knot==depth(s)
		if marked and a[2] is Vector2i and a[2].x in range(4) and a[2].y in range(4):dot=a[2]
		return
	if not is_same(a[3],true):return
	captured=true
	helped=is_same(a[4],true)
	if a[5] is int and a[5] in [0,1] and a[6] is int and a[6] in range(11):
		loadout=a[5]
		mass=a[6]

func bank(w,k:Vector2i):
	w.spawn_site(k,{"key":w.g.saga.field.id(33,0),"kind":"kirill34","pos":BANK,"chapter":33,"mark":0,"title":"Вешка у отмели"})

func visible(s,item:Dictionary,done:int)->bool:
	var rev:=Vector3i(done,knot,int(marked))
	if item.get("revision")==rev:return true
	item.revision=rev
	var root:Node3D=item.node
	var mast=root.get_node_or_null("Lead")
	if not mast:
		mast=MeshInstance3D.new()
		mast.name="Lead"
		mast.material_override=s.g.wild.places._material
		root.add_child(mast)
	mast.mesh=Art.new().stake(knot,marked,done)
	return true

func _crew(s)->int:return s.answers[32] if s.answers.size()>32 else -1
func depth(s)->int:return 1 if s.traces.get(32,-1)==0 else 3 if s.traces.get(32,-1)==1 else 2
func mark(s)->Vector2i:return Vector2i(3 if _crew(s)==0 else 1 if _crew(s)==1 else 2,depth(s))
func load_needed(s)->int:
	var hold:=int(s.field.choice.get(33,-1)==0)
	return 7-hold-int(helped) if loadout==0 else 6+hold+int(s.decision==1)

func begin(s):
	var g=s.g
	if g.wild.active:g.wild.refresh()
	if g.locals.active:
		g.locals.refresh_speaker()
		s.fittings.install(g.locals)
		install(g.locals)
	g.note(hint(s),4.)

func victory(s):
	var battle=s.g.siege
	if captured or not battle.active or not battle.won or battle.defending or battle.region!=28:return
	captured=true
	helped=battle.support.used and battle.support.speaker=="Череп"

func target(s)->Vector2:
	if s.current()==33 and not marked:return BANK
	return s.g.wild.center(28)+(s.g.locals.DEPTH if s.current()==33 else s.g.locals.DOOR)

func _floor(l)->bool:return l.active and l.kind=="dungeon" and l.region==28 and l.level==0 and not l.annex and not l.vault

func route(l)->String:
	if l.g.in_city:return "gate"
	if l.kind=="siege" and l.active:return "battle"
	if l.g.saga.current()==33:
		if l.w.active:return "depth" if marked else "forest34"
		if _floor(l) and marked:return STONE if l.done("secret") else "secret"
	else:
		if l.w.active:return "door"
		if l.region==28:
			if l.kind=="city":return "castle" if captured else "companion"
			if captured and l.kind=="castle":return LIFT
	return "backdoor" if l.annex else "exit"

func hint(s)->String:
	if s.current()==34:
		if not captured:return "Череп  ·  штурм Замка Котов"
		if loadout<0:return "Контрольный зал  ·  подъёмник"
		return "Тормоз  ·  %d из %d зубцов"%[mass,load_needed(s)] if loadout==0 else "Клеть  ·  %d из %d мер"%[mass,load_needed(s)]
	if not marked:return "Зелёный лес  ·  отмель на западе"
	if not _floor(s.g.locals):return "Замок Котов  ·  спуск под стеной"
	return "Плита  ·  восток %d, юг %d"%[mark(s).x,mark(s).y] if s.g.locals.done("secret") else "Первый ярус  ·  подними решётку"

func install(l):
	if not l.active or l.region!=28 or (not _floor(l) and l.kind!="castle"):return
	var s=l.g.saga
	var i:=33 if _floor(l) else 34
	var key:=STONE if i==33 else LIFT
	var done:int=s.field.choice.get(i,-1)
	var show:bool=s.current()==i and s.field.playing(s) and ((marked and l.done("secret")) if i==33 else captured)
	if done<0 and not show:
		if l.sites.has(key):
			if l.target==key:l.stop()
			s.field.cup._clear(l,key)
		return
	var rev:=hash([done,dot,mass,loadout])
	if l.sites.has(key) and l.sites[key].get("rev")==rev:return
	var at:=Vector2(-2.42,.95)
	if i==33:at=l.sites[key].pos if l.sites.has(key) else s.fittings.position_at(l,l.sites.secret.pos)
	var mesh:=Art.new().slab(mark(s) if done>=0 else dot,done) if i==33 else Art.new().lift(loadout,mass,done)
	var title:String=TITLES[i][done] if done>=0 else ("Посадочная плита" if i==33 else "Цепной подъёмник")
	s.field.cup._prop(l,key,title,at,Vector2.ZERO,mesh)
	l.sites[key].rev=rev

func use(l,key:String)->bool:
	if key not in [STONE,LIFT] or not l.near(key):return false
	var i:=33 if key==STONE else 34
	var s=l.g.saga
	if s.field.choice.has(i):l.g.note(LORE[i][s.field.choice[i]],4.)
	elif s.current()==i and s.field.playing(s):
		s.field.note=""
		s.open()
	return true

func _near(s)->bool:
	var l=s.g.locals
	if s.current()==33:return marked and _floor(l) and l.done("secret") and l.sites.has(STONE) and l.near(STONE)
	return captured and l.active and l.region==28 and l.kind=="castle" and l.sites.has(LIFT) and l.near(LIFT)

func _finish(s,side:int):
	var i:int=s.current()
	s.field.choice[i]=side
	s.field.reset()
	install(s.g.locals)
	s.signal_event("secret" if i==33 else "siege",28,"" if i==33 else "attack")
	s.g.sound.play("rune")

func act(s,key:String):
	var f=s.field
	var g=s.g
	var l=g.locals
	var w=g.wild
	if key=="battle" and not captured:
		f.reset()
		if w.active:w.refresh()
		if l.active:
			install(l)
			s.fittings.install(l)
		g.save_game()
		return
	if key=="map" and w.active and not w.danger():
		f.briar.preview(s)
		return
	f.note=""
	if s.current()==33 and not marked:
		if f.nearby(s)!=0 or not f.bits&1:return
		match key:
			"cast":knot=0 if knot<0 else mini(3,knot+1)
			"pull":knot=maxi(0,knot-1)
			"tie":
				if knot!=depth(s):
					f.note="Груз ещё на весу." if knot<depth(s) else "Верёвка провисла. Подтяни."
					return
				marked=true
				g.panel("")
				g.note(hint(s),4.)
			_:return
		w.refresh()
		g.save_game()
		return
	if not _near(s):return
	if s.current()==33:
		match key:
			"east":dot.x=(dot.x+1)%4
			"south":dot.y=(dot.y+1)%4
			"chalk","strip":
				if dot!=mark(s):
					f.note="Промах. Поверни винты до пересечения."
					return
				_finish(s,int(key=="strip"))
				return
			_:return
	else:
		if key=="empty":
			mass=0
			loadout=-1
		elif loadout<0:
			if key not in ["brake","decoy"]:return
			loadout=int(key=="decoy")
		elif key=="send":
			if mass!=load_needed(s):
				f.note="Рано. Ухват не лёг в паз." if loadout==0 else "Груз не тот. Противовес выдаст обман."
				return
			_finish(s,loadout)
			return
		elif loadout==0 and key in ["wind","slip"]:mass=clampi(mass+(3 if key=="wind" else -1),0,10)
		elif loadout==1 and key in ["sack","iron"]:mass=mini(10,mass+(2 if key=="sack" else 3))
		else:return
	install(l)
	g.save_game()

func draw(h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var line:=""
	var height:=174
	var f=s.field
	if s.current()==33 and not marked:
		if f.nearby(s)!=0 or not f.bits&1:
			line="Бурый  ·  Вода под замком поднимает плиту. У отмели на западном берегу Зелёного леса торчит вешка. Принеси мне мерку, иначе маг выйдет по колено в камне."
		else:
			height=100
			line="Сестра Руаты примотала к грузу записку. «Долга нет. Опусти до первого узла»." if depth(s)==1 else "Проводник прячется от дозора. На столбе три косых зарубки. Три узла верёвки." if depth(s)==3 else "Две чёрные полосы на дереве. Лоцман оставил меру в два узла."
			h.draw_line(m+Vector2(-180,190),m+Vector2(180,190),h.GOLD,3.)
			for i in 4:
				h.draw_circle(m+Vector2(-180+i*120,190),14. if knot==i else 6.,h.HIGHLIGHT if knot==i else h.GOLD)
			Menu.button(h,m,"pull","Подтянуть",-190,180)
			Menu.button(h,m,"cast","Опустить",0,180)
			Menu.button(h,m,"tie","Завязать",190,180)
	elif s.current()==33:
		if not _near(s):
			line="Вернись на восток. Ищи спуск под стенами Замка Котов. На первом ярусе подними решётку, затем осмотри плиту рядом с рычагом."
		else:
			height=104
			line=("Добровольцы держат крайний ряд." if _crew(s)==0 else "Маг один, держится у левого края." if _crew(s)==1 else "Выход в середине ряда.")+" Перемести метку на крест. Четвёртый поворот вернёт винт в начало."
			var start:=m+Vector2(-230,169)
			for y in 4:
				for x in 4:
					var pt:=start+Vector2(29*x,29*y)
					h.draw_circle(pt,10. if dot==Vector2i(x,y) else 4.,h.HIGHLIGHT if dot==Vector2i(x,y) else h.IVORY)
					if mark(s)==Vector2i(x,y):
						for j in [-1,1]:h.draw_line(pt-Vector2(11,11*j),pt+Vector2(11,11*j),h.GOLD,4.)
			Menu.button(h,m,"east","На восток",-27,194,198)
			Menu.button(h,m,"south","На юг",180,194,198)
			Menu.button(h,m,"chalk","Белый круг",-27,194,287)
			Menu.button(h,m,"strip","Снять знак",180,194,287)
	elif not captured:line="Череп  ·  Ты уже провёл первую группу. Встреться со мной в квартале Замка Котов, проломи ворота тараном и удержи знамя. Дальше, под аркой, спешит клеть."
	elif not _near(s):line="После победы вернись с площади в замок. Под левой аркой воет цепь подъёмника. Череп подаёт знак остановиться."
	elif loadout<0:
		line=("Череп  ·  Белая метка видна из зала. Успеем." if f.choice.get(33,-1)==0 else "Череп  ·  Наводимся по скобам. Тяжелее тянуть." if f.choice.has(33) else "Череп  ·  Поддержи цепь.")+" Либо ловим носилки у порога, либо шлём вниз груз вместо караула, чтобы оттянуть резерв."
		Menu.button(h,m,"brake","Принять носилки",-146,276)
		Menu.button(h,m,"decoy","Обмануть резерв",146,276)
	else:
		height=90
		if loadout==0:
			line=("Круг Черепа дал передышку. " if helped else "")+"Доведи тормоз до золотого зубца. Ворот тянет по три, спуск отпускает по одному."
		else:
			line=("Резерв отрезан. Добавь меру для подставной смены. " if s.decision==1 else "")+"Подбери вес смены. Мешок весит две меры, железо три. Перегрузишь — выгрузи всё."
		for n in 11:
			var at:=m+Vector2(-240+48*n,171)
			h.draw_rect(Rect2(at-Vector2(17,10),Vector2(34,20)),h.HIGHLIGHT if n<=mass else h.BRASS)
			if n==load_needed(s):h.draw_rect(Rect2(at-Vector2(20,15),Vector2(40,30)),h.GOLD,false,4.)
		Menu.button(h,m,"wind" if loadout==0 else "sack","Ворот +3" if loadout==0 else "Мешок +2",-190,180)
		Menu.button(h,m,"slip" if loadout==0 else "iron","Спуск −1" if loadout==0 else "Железо +3",0,180)
		Menu.button(h,m,"send","Зажать" if loadout==0 else "Послать",190,180)
	s.reader._fit(h,hint(s),m.x,p.y+37,610,h.HIGHLIGHT,h.TITLE,28)
	s.reader._paragraph(h,line,p+Vector2(34,64),590,height)
	if f.note!="":s.reader._fit(h,f.note,m.x,p.y+355,610,h.GOLD,h.BODY,18)
	Menu.button(h,m,"resume","К герою",-201,176,416,false)
	if s.g.wild.active and not s.g.wild.danger():Menu.button(h,m,"map","К цели",-14,166,416)
	if not captured:Menu.button(h,m,"battle","Обычный путь",186,218,416,false)
	elif loadout>=0:Menu.button(h,m,"empty","Разгрузить",186,218,416,false)

class Art extends "res://wild/places/atelier.gd":
	func stake(n:int,ready:bool,done:int)->Mesh:
		rng.seed=34330
		box(.05,1.,0,.17,2.37,.18,BEAM,WOOD)
		box(-.45,1.85,0,1.35,.102,.14,OAK,WOOD)
		rod(Vector3(.05,.77,0),Vector3(-.61,1.84,0),.061,OAK,WOOD,6)
		rod(Vector3(-.93,1.86,0),Vector3(-.93,.23,0),.026,IVORY,CLOTH,6)
		for i in 4:band(-.93,0,1.42-i*.315,.081,.073,BRONZE,METAL,8)
		band(-.93,0,1.42-maxi(n,0)*.315,.155,.185,BRASS,METAL,10)
		for i in 3:box(.05,.42+i*.215,.087,.187,.047,.06,IVORY,CLOTH)
		if done!=1:flag(.05,2.19,.04,.48,.661,IVORY if ready or done==0 else WATER_BLUE)
		return finish()

	func slab(pos:Vector2i,done:int)->Mesh:
		rng.seed=34331
		box(0,.11,0,1.464,.22,1.464,STONE_GREY,STONE)
		for i in 4:
			var u:=.298*(i-1.5)
			box(u,.22,0,.04,.04,1.286,BRONZE,METAL)
			box(0,.22,u,1.286,.04,.04,BRONZE,METAL)
		if done==0:
			for i in 20:
				var a:=TAU*i/20.
				var b:=a+TAU/20.
				rod(Vector3(cos(a)*.61,.305,sin(a)*.61),Vector3(cos(b)*.61,.305,sin(b)*.61),.056,IVORY,CLOTH,6)
		if done!=1:
			var x:=.298*(pos.x-1.5)
			var z:=.298*(pos.y-1.5)
			band(x,z,.305,.14,.11,BRASS,METAL,8)
			jewel(x,.41,z,.115,WATER_BLUE)
		for sign:float in S:
			for n in [-1,1]:box(sign*.631,.298,n*.117,.045,.188,.041,BRASS,METAL)
			box(sign*.631,.403,0,.056,.046,.278,BRASS,METAL)
		return finish()

	func lift(side:int,n:int,done:int)->Mesh:
		rng.seed=34340
		var y:=.23 if done==0 else 1.12 if done==1 else 1.07-.076*n
		for sign:float in S:
			var x:=sign*.816
			box(x,1.165,-.382,.175,2.33,.232,BEAM,WOOD)
			for i in 4:box(x,.26+i*.504,-.382,.21,.151,.26,BRONZE,METAL)
			rod(Vector3(sign*.592,y,.14),Vector3(sign*.592,2.16,.14),.048,IRON,METAL,7)
			rod(Vector3(x,2.141,-.31),Vector3(sign*.592,2.16,.14),.116,BRASS,METAL,8)
			box(sign*.592,y+.24,.06,.077,.53,.886,BEAM,WOOD)
		for i in 6:box(0,y,i*.167-.362,1.28,.117,.153,vary(OAK),WOOD)
		box(0,2.24,-.292,1.93,.27,.388,OAK,WOOD)
		if done==0 or side==0:
			for sign:float in S:box(0,y+.127,sign*.232-.04,1.56,.083,.08,IVORY,WOOD)
			box(0,y+.17,-.04,1.101,.092,.475,IVORY,CLOTH)
			box(.32,y+.238,-.04,.061,.05,.31,ROSE,CLOTH)
			box(.32,y+.238,-.04,.25,.05,.066,ROSE,CLOTH)
		else:
			for i in (7 if done==1 else n):box((i%3-1)*.29,y+.141+.144*(i/3),.06,.273,.115,.525,IRON,METAL)
		return finish()
