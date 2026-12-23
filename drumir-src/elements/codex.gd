extends "res://domain/panel.gd"

const TITLES=["Грозовая лужа","Скользкая корка","Раскол доспеха","Горящее масло","Завеса пара","Вспышка яда","Встречный разряд","Пороховая бочка","Ледяная жила","Добивание"]
const RECIPE=["Вода  +  Цепь молний","Вода  +  холод","Заморозка  +  тяжёлый удар","Масло  +  огонь","Вода  +  огонь","Ядовитая игла  +  огонь","Тень  +  Цепь молний","Удар  +  красная бочка","Два удара  +  кристалл","Раненая цель  +  Добить"]
const COLOR=[Color("9bceff"),Color("82e6ff"),Color("c1e0ed"),Color("ffab71"),Color("b0d4d2"),Color("c5de80"),Color("7ef1cd"),Color("ff8564"),Color("a1e9ff"),Color("ffce76")]
const STORY=[
	"Примань отряд к воде. Если хотя бы одна цель цепи намокла, разряд ударит по всем врагам в луже. Каждому достанется ещё 18 урона, даже четвёртому.",
	"Направь Ледяное копьё в цель у воды или примени Ледостав. Поверхность замёрзнет на 6 секунд. На льду тебя и врагов заносит при повороте и торможении.",
	"Пока цель скована холодом, нанеси тяжёлый удар. Лёд треснет, и этот удар получит 35% к урону. Пробитая броня пропустит ещё 15% урона в течение 3 секунд.",
	"Разбей янтарную бочку, затем брось порох или накрой лужу Пеплом. Пламя держится 4 секунды. Каждые полсекунды оно наносит 6 урона всем врагам внутри.",
	"Взорви порох у синей бочки. Пар сорвёт замахи и оглушит обычных противников на 1,1 секунды. Огонь на льду сначала растопит корку.",
	"Подожги отравленную цель порохом или миной. Остаток яда сгорит сразу. Взрыв заденет всех в двух метрах и нанесёт от 30 до 54 урона.",
	"Запиши цепочку обычных ударов и призови Тень. Пока она рядом, бей Цепью молний. Тень пошлёт встречный разряд на 22 урона по первой доступной цели.",
	"Разбей бочку с крестом и отойди за круг. Через 0,88 с взрыв отбросит тебя и врагов, нанесёт им от 12 до 32 урона и подожжёт масло и соседние бочки.",
	"Расколи жилу рядом с отрядом. Вытекшая вода сразу замёрзнет, обычные враги потеряют равновесие. Тяжёлый удар расколет их броню, но на льду и тебя занесёт.",
	"При 18% здоровья врага или 28% после пробоя нажми «Добить» или G. Страж оттолкнёт отряд, Чернокнижник вернёт 12 маны, Дуэлянт сразу сможет перекатиться."]
const TIP=[
	"Синие бочки и дождевые лужи проводят ток.",
	"Перекат поможет резко сменить курс.",
	"Третий удар в серии считается тяжёлым.",
	"Сверхновая и Пороховая мина тоже дают огонь.",
	"Пар не остановит главаря.",
	"Чем больше доз осталось, тем сильнее взрыв.",
	"Тени нужна прямая видимость в пределах 8 м.",
	"Вода и лёд под бочкой гасят запал.",
	"Достаточно одного тяжёлого удара.",
	"Боссы защищены. Пропущенный удар сорвёт добивание."]
var pick:=0

func _seal(h,p:Vector2,c:Color):
	h.draw_circle(p,47,Color("0d1820"))
	h.draw_arc(p,43,.0,TAU,64,c.darkened(.27),1.6,true)
	var shape:=PackedVector2Array()
	match pick:
		0,6:
			for x in ([-9,9] if pick==6 else [0]):
				shape.clear()
				for v in [Vector2(4,-27),Vector2(-10,1),Vector2(9,-4),Vector2(-4,25)]:
					shape.append(p+v+Vector2(x,0))
				h.draw_polyline(shape,c,3.,true)
		1,2,8:
			for i in 6:
				var v:=Vector2.from_angle(PI*i/3.+PI*.5)
				h.draw_line(p,p+v*29,c,3.,true)
				for s in [-1.,1.]:h.draw_line(p+v*14,p+v*14+v.rotated(.8*s)*12,c,2.,true)
			if pick==2:h.gem(p,11,h.GOLD)
		3,4,7:
			for x in [-13,0,13]:
				shape.clear()
				for i in 22:
					shape.append(p+Vector2(x+sin(i*.31+x)*3.,i*2-20))
				h.draw_polyline(shape,c,3.,true)
		9:
			for side in [-1,1]:
				var axis:=Vector2(side,-1.).normalized()
				var grip:=p-axis*13.
				h.draw_line(p-axis*28.,p+axis*24.,c,4.,true)
				h.draw_line(grip-axis.orthogonal()*10.,grip+axis.orthogonal()*10.,c,4.,true)
				h.gem(p+axis*28.,4,c)
		5:
			for i in 9:
				var axis:=Vector2.from_angle(i*2.4)
				h.draw_line(p+axis*11,p+axis*28,c,2.,true)
			h.gem(p,8,c)

func show_page(h,flask:int,refill:float):
	var o:Vector2=((h.size-Vector2(1216,676))*.5).round()
	h.grad(Rect2(Vector2.ZERO,h.size),Color("11232c"),Color("070e13"),true)
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	h.words("Стихии в бою",o+Vector2(5,34),49,h.IVORY,h.TITLE,0)
	h.words("ПОЛЕВОЙ СПРАВОЧНИК    /    %02d из %02d"%[pick+1,TITLES.size()],o+Vector2(1203,40),20,JADE,h.BODY,1.)
	for i in TITLES.size():
		var row:=Rect2(o+Vector2(0,87+51*i),Vector2(431,47))
		var c:Color=COLOR[i] if i==pick else DULL
		h.zones["elem15_recipe_"+str(i)]=row
		_box(h,row,c if i==pick else c.darkened(.59))
		if i==pick:h.draw_colored_polygon(h.bevel(row.grow(-4),7),Color(c,.102))
		h.gem(row.position+Vector2(29,23),7 if i==pick else 4,c)
		_fit(h,TITLES[i],row.position.x+51,row.position.y+23,329,c,h.BODY,24,0.)
		h.words("›",row.position+Vector2(399,22),33,c)
	var p:=o+Vector2(454,87)
	var color:Color=COLOR[pick]
	_box(h,Rect2(p,Vector2(758,353)),color)
	_seal(h,p+Vector2(78,77),color)
	_fit(h,RECIPE[pick],p.x+152,p.y+48,580,color,h.BODY,22,0.)
	_fit(h,TITLES[pick],p.x+151,p.y+96,580,h.IVORY,h.TITLE,44,0.)
	h.draw_line(p+Vector2(32,142),p+Vector2(724,142),Color(color,.4),1.4,true)
	_paragraph(h,STORY[pick],p+Vector2(34,160),684,131)
	_fit(h,TIP[pick],p.x+34,p.y+317,682,color,h.BODY,20,0.)
	h.words("Походная фляга",p+Vector2(0,391),33,h.IVORY,h.TITLE,0.)
	var time:="При обычном попадании  ·  раз в 20 с" if refill<=0. else "Снова готова через %d с"%ceili(refill)
	_fit(h,time,p.x+742,p.y+391,471,JADE,h.BODY,21,1.)
	for i in 3:
		h.button("elem15_flask_"+str(i),["Без фляги","Вода","Масло"][i],p+Vector2(123+254*i,454),235,i==flask,59)
	_fit(h,"Бей по бочкам, ящикам и преградам. Перекат сносит лёгкие доски.",o.x+2,o.y+627,936,PALE,h.BODY,22,0.)
	h.button("elem15_back","Назад",o+Vector2(1097,627),222,false,61)
