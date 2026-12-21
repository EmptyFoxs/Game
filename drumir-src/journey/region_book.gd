extends RefCounted

const Vault=preload("res://delves/vaults.gd")
const Old=preload("res://delves/strata.gd")
const Deposits=preload("res://wild/deposits.gd")
const TINT=Color("94e4cf")
const IVORY=Color("f6e9d2")
const BRASS=Color("deb875")
const RULES:=["Найди ключ","Собери две печати","Победи хранителя ключа","Одолей пятерых дозорных","Найди две руны по порядку","Одолей хранителя"]
const LAND:=[
	"Поля и перелески","Холмы с рыжими осыпями","Скалистые рубежи","Террасы среди руин",
	"Липовые рощи","Лесные холмы","Туманные низины","Песчаные дюны и кактусы",
	"Лесные дебри","Соляные отмели","Уступы красного каньона","Снежные перевалы",
	"Рудные уступы","Известняковые гряды","Холмы у пристани","Чёрный лес",
	"Древние террасы","Глухая долина","Священная роща","Пепельная пустошь",
	"Каменные пласты","Пенные отмели","Медные утёсы","Стеклянные гряды",
	"Лагуны и отмели","Ледяная кромка","Скалы остывшей лавы","Серый кряж",
	"Солнечные склоны","Каменные иглы","Лавовые гребни","Южные увалы",
	"Кроны и корни","Нефритовые скалы","Разломы Хаоса","Плато изваяний"]
var g
var selected:=0
var origin:=""
var msg:=""
func open(game,i:int):
	g=game
	selected=i
	origin=g.page
	msg=""
	g.panel("region_book")
func back():g.panel(origin)
func command(cmd:String):
	match cmd:
		"region_back":back()
		"region_prev","region_next":
			selected=posmod(selected+(1 if cmd=="region_next" else -1),g.wild.count())
			msg=""
		"region_one","region_deep":_go(cmd=="region_one")
		"stone_trade":
			var b=g.wild.harvest
			if not g.domain.near_city() or selected!=g.locals.area():msg="Обмен доступен в своём текущем городе."
			elif b.stone<3:msg="Нужны три камня. Ищи камень в рудных жилах."
			else:
				b.stone-=3
				g.gear.materials[0]+=2
				g.town.data.silver+=7
				g.save_game()
				msg="Каменщик выдал две руды и семь серебра."
	g.hud.queue_redraw()

func _go(one:bool):
	var w=g.wild
	var l=g.locals
	if l.hostile() or (w.active and w.danger()):
		msg="Сначала закончи бой или покинь подземелье."
		return
	if not w.active:
		if selected!=l.area():
			msg="Выйди в открытый мир и проложи путь с карты."
			return
		if one:l.enter_vault(selected)
		else:l.enter(selected,"dungeon")
		return
	var target:Vector2=w.center(selected)+l.DEPTH+(Vector2(0,4.3) if one else Vector2.ZERO)
	g.dangers.clear_track()
	w.waypoint=target
	g.panel("")
	w.navigate(target)
	w.auto_interact=("vault" if one else "depth")+str(selected)
	g.note("Ко входу   ·   "+str(Vault.title(selected) if one else Old.BOOK[selected][0]),2.5)

func draw(h):
	var i:=selected
	var w=g.wild
	var c:Vector2=h.size*.5
	var a=w.atlas
	var left:=c.x-297.
	var right:=c.x+297.
	h.grad(Rect2(Vector2.ZERO,h.size),Color("1a3038"),Color("0b121b"),true)
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	h.button("region_prev","‹",c+Vector2(-530,-275),84,false,62)
	h.button("region_next","›",c+Vector2(530,-275),84,false,62)
	a._fit(h,w.hub_name(i),c-Vector2(0,295),916,44,IVORY,true)
	a._fit(h,"%s     ·     Ур. %d–%d"%[LAND[i],w.level(i),mini(100,w.level(i)+4)],c-Vector2(0,246),910,22,BRASS)
	for j in 2:
		var x:float=[left,right][j]
		var color:Color=TINT if j==0 else BRASS
		var b:=Rect2(x-284,c.y-205,568,277)
		a._badge(h,b,Color("111f27"),color.darkened(.29))
		h.words("БОЛЬШОЙ ЗАЛ   ·   ОДИН ЭТАЖ" if j==0 else "ПОДЗЕМЕЛЬЕ   ·   ЭТАЖЕЙ %d"%Old.BOOK[i][1].split("|").size(),Vector2(x,c.y-168),19,color)
		a._fit(h,Vault.title(i) if j==0 else Old.BOOK[i][0],Vector2(x,c.y-119),501,35,IVORY,true)
		var goal:String=RULES[Vault.rule(i)]+"   ·   "+Vault.BOOK[i][5] if j==0 else "Первый зал   ·   "+Old.BOOK[i][1].split("|")[0]
		if j==0 and g.locals.vault_done(i):goal="Пройдено   ·   "+str(Vault.BOOK[i][5])
		a._fit(h,goal,Vector2(x,c.y-65),509,21,color)
		h.button("region_one" if j==0 else "region_deep","Ко входу" if w.active else "Войти",Vector2(x,c.y+9),398,j==0,69)
		var lower:=Rect2(x-284,c.y+90,568,158)
		a._badge(h,lower,Color("0e1b24"),Color("544c38"))
	var main:=Deposits.primary(i)
	w.trade.skin._resource(h,Vector2(left-230,c.y+131),main)
	a._fit(h,Deposits.label(i,main),Vector2(left+17,c.y+129),407,28,TINT,true)
	a._fit(h,"Много   ·   "+Deposits.SOURCES[i],Vector2(left,c.y+172),509,21,IVORY)
	a._fit(h,"Другие пять видов сырья встречаются редко",Vector2(left,c.y+212),514,19,Color("b3c7cd"))
	a._fit(h,w.monster_names(i),Vector2(right,c.y+129),511,27,BRASS,true)
	a._fit(h,w.packs.habit(i),Vector2(right,c.y+172),510,21,IVORY)
	a._fit(h,"Редкий гость   ·   "+w.packs.visitor_name(i),Vector2(right,c.y+212),510,19,Color("b3c7cd"))
	h.button("stone_trade","Каменщик  ·  %d / 3"%w.harvest.stone,c+Vector2(-445,298),263,false,62)
	var hint:="Обменяй 3 камня в городе на 2 руды и 7 серебра"
	if i in [7,13] and i==g.locals.area() and msg=="" and not g.locals.hostile() and not (w.active and (w.danger() or w.sail())):
		h.button("hunt_worm" if i==7 else "hunt_basilisk","Песчаный червь" if i==7 else "Король василисков",c+Vector2(25,298),468,true,62)
	else:
		a._fit(h,msg if msg!="" else hint,c+Vector2(25,298),602,20,IVORY)
	h.button("region_back","Назад",c+Vector2(465,298),223,false,62)
