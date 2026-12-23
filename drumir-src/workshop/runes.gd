extends "res://wild/tales/panel.gd"

# One socket, shared by all rank II/III weapons. These are conditional
# multipliers at impact, never another permanent bonus in gear._stats.
const Plan=preload("res://delves/strata.gd")
const Track=preload("res://journal/tracker.gd")
const NAMES=["Клык","Бастион","Пепел","Сумрак","Прилив","Иней"]
const HUES=[Color("a9de8c"),Color("edca81"),Color("fc9469"),Color("d9a9ff"),Color("7ddcce"),Color("92ccff")]
const REGIONS=[
	[4,1,28,8,29,32], [0,27,2,5,31,34], [7,10,30,33,12,19],
	[6,3,15,18,17,35], [21,14,22,9,24,26], [16,13,23,11,25,20]]
const BENEFIT=[
	"+10% урона по рядовым врагам", "+12% урона по боссам",
	"+10% урона сильными ударами", "+12% урона, если у врага меньше 50% жизни",
	"−12% входящего урона при жизни ниже 50%", "−18% урона от сокрушительных ударов"]
const TRADE=[
	"−7% урона по боссам", "−7% урона по рядовым врагам",
	"−6% урона остальными ударами", "−6% урона, если у врага 50% жизни или больше",
	"+5% входящего урона при жизни от 50%", "+6% урона от прочих атак"]
const PARTS=["wind","mail","ember","echo","spring","prism"]
const FEE=32
const CRYSTALS=3
const NEED=3
const GOOD=Color("a7dfac")
const BAD=Color("ffa78c")

var pages:=[]
var first:=[]
var made:=[]
var active:=-1
var marked:=-1
var choice:=0
var source:=0
var notice:=""

func _init():fresh()

func fresh():
	for row in [pages,first,made]:row.resize(NAMES.size())
	pages.fill(0)
	first.fill(-1)
	made.fill(false)
	active=-1
	marked=-1
	choice=0
	source=0
	notice=""

func write(cfg):
	for k in ["pages","first","made"]:cfg.set_value("forge17","rune_"+k,get(k).duplicate())
	cfg.set_value("forge17","rune_active",active)
	cfg.set_value("forge17","rune_mark",marked)

func read_save(cfg):
	fresh()
	if not cfg.has_section_key("forge17","rune_pages"):
		# 0.17 kept the current dungeon and vault kills, not the number
		# of previous runs. Only recover evidence that is still present.
		var marks=cfg.get_value("district","marks",{})
		if marks is Dictionary:
			for i in Plan.BOOK.size():
				var last:int=Plan.BOOK[i][1].split("|").size()-1
				for key in ["%d/%d/boss"%[i,last],"v%d/0/boss"%i]:
					if marks.get(key) is bool and marks[key]:_earn(i)
		return
	var p=cfg.get_value("forge17","rune_pages",[])
	var f=cfg.get_value("forge17","rune_first",[])
	var m=cfg.get_value("forge17","rune_made",[])
	for a in [p,f,m]:
		if not a is Array or a.size()!=NAMES.size():return
	for j in NAMES.size():
		if not p[j] is int or p[j]<1 or p[j]>NEED:continue
		if not f[j] is int or f[j] not in REGIONS[j]:continue
		pages[j]=p[j]
		first[j]=f[j]
		made[j]=p[j]==NEED and m[j] is bool and m[j]
	var socket=cfg.get_value("forge17","rune_active",-1)
	if socket is int and socket>=0 and socket<made.size() and made[socket]:active=socket
	var pin=cfg.get_value("forge17","rune_mark",-1)
	if pin is int and family(pin)>=0 and not made[family(pin)]:marked=pin

func family(region:int)->int:
	for i in REGIONS.size():
		if region in REGIONS[i]:return i
	return -1

func _earn(region:int)->int:
	var i:=family(region)
	if i<0 or pages[i]>=NEED:return -1
	if pages[i]==0:first[i]=region
	pages[i]=mini(NEED,pages[i]+(1 if first[i]==region else 2))
	return i

# locations.kill has already claimed the boss flag. wild.gain commits
# the mark, pages, XP and loot together after this event.
func victory(e,region:int):
	var i:=_earn(region)
	if i<0:return
	var g=e.g
	var complete:bool=pages[i]==NEED
	var label:String=("Чертёж готов  ·  " if complete else "Чертёж  ·  ")+NAMES[i]
	if not complete:label+="  %d/%d"%[pages[i],NEED]
	g.floating.append({"p":g.xz(g.hero.position),"text":label,"life":1.65,"color":HUES[i]})
	g.sound.play("rune" if complete else "loot")

func socketed(e)->int:
	return active if active>=0 and e.rank_of(e.worn[0])>=2 else -1

func attack(e,foe,strong:bool)->float:
	match socketed(e):
		0:return .93 if foe.kind=="boss" else 1.10
		1:return 1.12 if foe.kind=="boss" else .93
		2:return 1.10 if strong else .94
		3:return 1.12 if foe.hp*2.<foe.maximum else .94
	return 1.

func guard(e,smash:bool)->float:
	match socketed(e):
		4:return .88 if e.g.hp*2.<e.g.max_hp else 1.05
		5:return .82 if smash else 1.06
	return 1.

func caption(e)->String:
	if socketed(e)>=0:return "Руна  ·  "+NAMES[active]
	if active>=0:return "Руна спит"
	return "Руны  ·  %d/%d"%[pages.count(NEED),NAMES.size()]

func open(e):
	e.temper.close()
	e.temper.opened=true
	e.temper.inscribing=true
	var here:int=e.g.locals.area()
	if marked>=0:choice=family(marked)
	elif active>=0:choice=active
	elif family(here)>=0 and pages[family(here)]>0:choice=family(here)
	else:choice=pages.find(pages.max())
	_select(choice,marked if marked>=0 else here)

func _select(i:int,region:=-1):
	choice=i
	if region in REGIONS[i]:source=REGIONS[i].find(region)
	else:source=1 if REGIONS[i][0]==first[i] and pages[i]<NEED else 0
	notice=""

func area()->int:return REGIONS[choice][source]

func blocked(e)->String:
	var g=e.g
	if g.hp<=0 or g.arena14.active or g.paths.swap_lock>0 or g.tracker._danger():
		return "Заверши бой и подожди четыре секунды."
	return ""

func failure(e,i:int)->String:
	var g=e.g
	if pages[i]<NEED:return "Победи трёх стражей или двух в разных областях из списка."
	var lock:=blocked(e)
	if lock!="":return lock
	if made[i] and active==i:return ""
	if g.town.level()<18:return "Нужен 18-й уровень героя."
	if e.rank_of(e.worn[0])<2:return "Надень оружие II или III ступени."
	if made[i]:return ""
	if g.town.data.silver<FEE:return "Нужно ещё %d серебра."%(FEE-g.town.data.silver)
	if e.stock(4)<CRYSTALS:return "Не хватает кристаллов. Ищи жилы в Потерянном городе."
	if g.crafting.stock(PARTS[i])<1:return "Нужна заготовка «%s»."%g.crafting.title(PARTS[i])
	return ""

func objective(e)->Dictionary:
	var i:=family(marked)
	var g=e.g
	var title:String="Руна  ·  "+NAMES[i]
	if pages[i]<NEED:
		var target:Vector2=g.wild.center(marked)+g.locals.DEPTH
		var detail:String="%s. Победи стража в глубине. Для повтора выбери «Новый спуск»."%Plan.BOOK[marked][0]
		return {"title":title,"goal":"%s  ·  %d/%d"%[g.wild.hub_name(marked),pages[i],NEED],"detail":detail,"point":target}
	var info:=failure(e,i)
	if info=="":info="Всё готово для резьбы в мастерской."
	return {"title":title,"goal":"Чертёж собран","detail":info,"point":null}

func _commit(e,cmd:String):
	var g=e.g
	var t=g.tracker
	var i:=choice
	# Distinct commands keep a repeated touch from spending twice or
	# taking off a just-equipped rune, even before the next draw.
	if cmd=="gear_rune_make" and made[i]:return
	if cmd=="gear_rune_fit" and (not made[i] or active==i):return
	if cmd=="gear_rune_out" and active!=i:return
	notice=failure(e,i)
	if notice!="":return
	match cmd:
		"gear_rune_make":
			var part:String=PARTS[i]
			g.town.data.silver-=FEE
			e.materials[4]-=CRYSTALS
			g.crafting._change(part,-1)
			if g.bag.belt==part and not g.crafting.stock(part):g.bag.belt=""
			made[i]=true
			if family(marked)==i:
				marked=-1
				if e.temper.order.is_empty() and t.pin==Track.Pin.FORGE17:t.pin=Track.Pin.AUTO
			notice="Руна «%s» готова. Вставь её в оружие."%NAMES[i]
		"gear_rune_fit":
			active=i
			notice="В оружие вставлена руна «%s»."%NAMES[i]
		"gear_rune_out":
			active=-1
			notice="Руна осталась в коллекции."
		_:return
	g.sound.play("rune")
	g.save_game()

func command(e,cmd:String):
	match cmd:
		"gear_rune0","gear_rune1","gear_rune2","gear_rune3","gear_rune4","gear_rune5":
			_select(int(cmd.right(1)))
		"gear_rune_prev","gear_rune_next":
			source=posmod(source+(1 if cmd=="gear_rune_next" else -1),REGIONS[choice].size())
			notice=""
		"gear_rune_part":
			notice=""
			e.g.crafting.open(PARTS[choice])
		"gear_rune_pin":
			if made[choice]:return
			marked=area()
			var t=e.g.tracker
			e.close()
			t._select(Track.Pin.FORGE17)
			t._pin()
			t.open()
		"gear_rune_make","gear_rune_fit","gear_rune_out":_commit(e,cmd)

# Each mark has its own silhouette, so rarity and status do not rely on hue.
const GLYPHS=[
	[[ -15,-19, -16,0, -6,19, -4,1, 5,-7, 13,-20 ],[ -5,-19, -4,-9, 1,-14 ],[ 15,-11, 12,3, 4,14 ]],
	[[ -16,-20, -16,6, 0,20, 16,6, 16,-20, 8,-10, 0,-18, -8,-10, -16,-20 ],[ -9,-3, 0,5, 9,-3 ],[ 0,5, 0,18 ]],
	[[ 0,-21, -4,-8, -9,-3, -13,-9, -16,3, -13,12, -4,18, -6,8, 0,0, 5,9, 4,19, 13,12, 16,2, 9,-8, 8,-1, 0,-21 ]],
	[[ 7,-20, -6,-16, -15,-6, -15,5, -7,16, 7,20, -4,8, -4,-7, 7,-20 ],[ 10,-8, 13,-2, 18,0, 13,2, 10,8, 7,2, 2,0, 7,-2, 10,-8 ]],
	[[ -18,5, -7,-8, 1,-12, 10,-12, 17,-5, 11,-6, 5,-3, 4,5, 10,8, 17,6 ],[ -17,15, -7,6, 2,14, 13,16 ]],
	[[ 0,-21, 0,21 ],[ -17,-10, 17,10 ],[ -17,10, 17,-10 ],[ -7,-17, 0,-10, 7,-17 ],[ -7,17, 0,10, 7,17 ],[ -16,-2, -9,-5, -10,-13 ],[ 16,2, 9,5, 10,13 ]]]
func _sigil(h,p:Vector2,i:int):
	var c:Color=HUES[i]
	h.draw_circle(p,38,Color(BACK,.96))
	h.draw_arc(p,36,0,TAU,48,Color(c,.42),1.5,true)
	h.draw_arc(p,32,.08,PI-.08,24,Color(c,.7),1.,true)
	h.draw_arc(p,32,PI+.08,TAU-.08,24,Color(c,.7),1.,true)
	for d in [-1,1]:h.gem(p+Vector2(d*36,0),4,c)
	for path in GLYPHS[i]:
		var points:=PackedVector2Array()
		for j in range(0,path.size(),2):points.append(p+Vector2(path[j],path[j+1]))
		h.draw_polyline(points,Color(c,.17),7,true)
		h.draw_polyline(points,c,2.6,true)

func _card(h,e,i:int,p:Vector2):
	var c:Color=HUES[i]
	var box:=Rect2(p,Vector2(266,132))
	h.zones["gear_rune"+str(i)]=box
	h.draw_colored_polygon(h.bevel(box,11),Color(c,.16 if choice==i else .03))
	h.rim(box,11,c if choice==i else Color(h.BRASS,.65),Color(c,.63 if choice==i else .13))
	if choice==i:h.rim(box.grow(-5),8,Color(c,.35),Color(c,.25))
	_sigil(h,p+Vector2(53,66),i)
	_fit(h,NAMES[i],p.x+104,p.y+36,149,c,h.TITLE,32,0.)
	var status:="Чертёж   %d/%d"%[pages[i],NEED]
	if made[i]:status="В коллекции"
	elif pages[i]==NEED:status="К резьбе"
	if i==active:status="В оружии" if socketed(e)==i else "Спит"
	_fit(h,status,p.x+104,p.y+75,147,h.IVORY,h.BODY,20,0.)
	for n in NEED:
		var q:=p+Vector2(112+n*31,103)
		h.gem(q,7,c if n<pages[i] else h.BRASS)
		h.gem(q,4,h.IVORY if n<pages[i] else BACK)

func _sites(h,e,p:Vector2):
	var i:=area()
	var g=e.g
	for d in [-1,1]:
		var at:=p+Vector2(291+d*258,39)
		var box:=Rect2(at-Vector2(33,37),Vector2(66,74))
		h.zones["gear_rune_next" if d==1 else "gear_rune_prev"]=box
		h.draw_colored_polygon(h.bevel(box,9),Color(h.BRASS,.14))
		h.rim(box,9,h.BRASS,Color(h.BRASS,.68))
		h.draw_polyline(PackedVector2Array([at+Vector2(-7*d,-13),at+Vector2(7*d,0),at+Vector2(-7*d,13)]),h.GOLD,3.,true)
	_fit(h,Plan.BOOK[i][0],p.x+291,p.y+20,424,h.IVORY,h.BODY,25)
	_fit(h,"%s   ·   ур. %d   ·   %d/6"%[g.wild.hub_name(i),g.wild.level(i),source+1],p.x+291,p.y+56,424,MIST,h.BODY,20)
	var subtitle:="Страж даст первый фрагмент чертежа."
	if first[choice]==i:subtitle="«Новый спуск» вернёт стража. За победу ещё 1 фрагмент."
	elif first[choice]>=0:subtitle="Другой страж. Победа завершит чертёж."
	_fit(h,subtitle,p.x+291,p.y+105,580,DULL,h.BODY,21)

func paint(h,e):
	var g=e.g
	var o:Vector2=((h.size-Vector2(1176,654))*.5).round()
	var tint:Color=HUES[choice]
	var screen:=Rect2(Vector2.ZERO,h.size)
	h.grad(screen,Color("22212a"),Color("091318"),true)
	h.draw_texture_rect(h.leather,screen,true,Color(.7,.56,.48,.16))
	h.draw_texture_rect(h.vignette,screen,false)
	_fit(h,"Руны хранителей",o.x+2,o.y+32,547,h.IVORY,h.TITLE,46,0.)
	var worn:String=e.item_name(0,e.worn[0]) if e.worn[0] else "Оружие снято"
	var socket:="Гнездо пусто"
	if active>=0:socket=NAMES[active]+("  ·  спит" if socketed(e)<0 else "")
	_fit(h,worn+"   ·   "+socket,o.x+1173,o.y+32,608,h.GOLD,h.BODY,24,1.)
	_bar(h,o+Vector2(3,74),1169)
	for i in NAMES.size():_card(h,e,i,o+Vector2((i%2)*280,99+(i>>1)*145))
	var p:=o+Vector2(591,112)
	_fit(h,NAMES[choice],p.x,p.y,234,tint,h.TITLE,36,0.)
	_fit(h,"Ур. %d   ·   %d серебра"%[g.town.level(),g.town.data.silver],p.x+582,p.y,344,h.GOLD,h.BODY,21,1.)
	_fit(h,BENEFIT[choice],p.x,p.y+48,582,GOOD,h.BODY,24,0.)
	_fit(h,TRADE[choice],p.x,p.y+86,582,BAD,h.BODY,24,0.)
	_bar(h,p+Vector2(3,119),575)
	if pages[choice]<NEED:_sites(h,e,p+Vector2(0,139))
	else:
		_fit(h,"Чертёж собран   ·   3/3",p.x,p.y+165,578,tint,h.TITLE,30,0.)
		_fit(h,"Руны можно менять бесплатно вне боя.",p.x,p.y+213,578,h.IVORY,h.BODY,23,0.)
	_bar(h,p+Vector2(3,273),575)
	if not made[choice]:
		var part:String=PARTS[choice]
		var have:int=g.crafting.stock(part)
		_fit(h,"Ур. 18   ·   Оружие II или III   ·   %d серебра"%FEE,p.x,p.y+309,582,h.IVORY,h.BODY,22,0.)
		g.crafting.icon(h,part,p+Vector2(26,367),26)
		_fit(h,"%s   %d/1"%[g.crafting.title(part),have],p.x+64,p.y+367,276,GOOD if have else BAD,h.BODY,21,0.)
		e._panel._resource(h,p+Vector2(376,367),4)
		_fit(h,"Кристалл   %d/%d"%[e.stock(4),CRYSTALS],p.x+411,p.y+367,171,GOOD if e.stock(4)>=CRYSTALS else BAD,h.BODY,21,0.)
	else:
		_fit(h,"Одно гнездо для всех видов оружия.",p.x,p.y+317,580,h.IVORY,h.BODY,23,0.)
		_fit(h,"Без оружия II или III ступени руна спит.",p.x,p.y+366,580,MIST,h.BODY,22,0.)
	var fail:=failure(e,choice)
	var hint:=fail
	if hint=="":hint="Вставь руну в оружие или выбери другую." if made[choice] else "После резьбы руна останется в коллекции."
	if active==choice and fail=="":hint="Снятая руна останется в коллекции."
	if notice!="":hint=notice
	_fit(h,hint,o.x+588,o.y+551,1165,tint,h.BODY,23)
	h.button("gear_back","Назад",o+Vector2(103,619),204,false,66)
	if not made[choice]:
		h.button("gear_rune_pin","В журнал",o+Vector2(345,619),242,false,66)
		h.button("gear_rune_part","К заготовке",o+Vector2(622,619),274,false,66)
		h.button("gear_rune_make","Вырезать руну" if fail=="" else "Проверить условия",o+Vector2(980,619),390,fail=="",66)
	else:
		var label:="Заменить руну" if active>=0 else "Вставить руну"
		if active==choice:label="Снять руну"
		h.button("gear_rune_out" if active==choice else "gear_rune_fit",label,o+Vector2(980,619),390,fail=="",66)
