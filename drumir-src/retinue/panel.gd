extends RefCounted

const HONEY=Color("f1b466")
const JADE=Color("84ebce")
const ASH=Color("b3c5ce")
const DUSK=Color("101b24")
const STORY=[
	"Сорвал с гнола ошейник. Тот встал, отряхнулся и принёс его обратно.",
	"Капает с обмоток. Когда лучник снова натягивает тетиву, вода замирает в воздухе.",
	"На щите свежие зарубки. Гнол помнит, откуда пришёл каждый удар.",
	"Разведчик дважды обежал лагерь. На третьем круге из-под ног взлетели куропатки.",
	"Ловчий затаился и ждёт, пока враг повернётся к нему спиной.",
	"Костяная погремушка молчит. Вместо неё на запястье бьётся слабый пульс.",
	"Он прижал нос к твоей ладони. Красный Медведь узнал тебя."
]
const SPECIAL=[
	"В ближнем бою быстрее разбивает защиту врага.",
	"Бьёт с 7 м. Каждый третий выстрел выпускает три стрелы.",
	"Подставляет щит под удар и прикрывает тебя чаще.",
	"Сближается быстрее и чаще атакует.",
	"Наносит двойной урон врагам, занятым замахом.",
	"Бьёт издали. Третье попадание лечит тебя на 5%.",
	"Ломает преграды. При доверии 2 ищет тайные ходы."
]

func fit(h,label:String,p:Vector2,width:int,px:int,col:Color,title:=false,align:=0.):
	var font:Font=h.TITLE if title else h.BODY
	while px>13 and font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width:px-=1
	h.words(label,p,px,col,font,align)

func _emblem(h,p:Vector2,c:Color,bear:bool):
	h.draw_circle(p,71,Color("0c1218"))
	h.draw_arc(p,66,0.,TAU,60,Color(c,.54),1.4,true)
	h.draw_arc(p,57,0.,TAU,60,Color(c,.19),1.2,true)
	for n in 12:h.gem(p+Vector2.from_angle(TAU*n/12.)*66,3.5 if n%3==0 else 2.,c)
	if bear:
		for i in 5:
			var v:=Vector2.UP.rotated(.454*(i-2))
			h.draw_circle(p+v*35.,7,c,true,-1,true)
			h.draw_line(p+v*44.,p+v*49.,c,2.8,true)
		for i in [-1.,1.]:h.draw_circle(p+Vector2(i*11,18.),14.,c,true,-1,true)
		h.draw_circle(p+Vector2(0,9.),16.,c,true,-1,true)
		h.gem(p+Vector2(0,16.),7,DUSK)
	else:
		for s in [-1.,1.]:
			h.draw_arc(p+Vector2(s*42,1),32.,PI*(s*.5+.14),PI*(s*.5+.84),24,c,2.,true)
			h.draw_line(p+Vector2(s*29,-27),p+Vector2(s*13,-13),c,4.,true)
			h.draw_line(p+Vector2(s*18,17),p+Vector2(0,40),c,3.,true)
		h.gem(p,29,c)
		h.gem(p,23,DUSK)
		h.gem(p,12,c)

func draw(m,h):
	var o:Vector2=((h.size-Vector2(1192,662))*.5).round()
	var i:int=m.picked
	var bear:bool=i==m.BEAR
	var c:Color=HONEY if bear else JADE
	var owned:bool=m.owned(i)
	var active:bool=m.active==i
	h.grad(Rect2(Vector2.ZERO,h.size),Color("2d2020") if bear else Color("123334"),Color("080e14"),true)
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	h.words("Спутники",o+Vector2(0,32),50,h.IVORY,h.TITLE,0.)
	h.button("ret15_dead","Некромантия",o+Vector2(347,31),218,not bear,55)
	h.button("ret15_bear","Гумунгус",o+Vector2(592,31),218,bear,55)
	h.button("ret15_bond","Узы",o+Vector2(852,31),226,m.g.bonds20.away[i]>0,55)
	h.button("ret15_back","Назад",o+Vector2(1102,31),178,false,55)
	var pane:=Rect2(o+Vector2(0,88),Vector2(422,508))
	h.draw_colored_polygon(h.bevel(pane,16),Color("10191fec"))
	h.rim(pane,16,c.darkened(.25),c.darkened(.57))
	var p:=o+Vector2(211,188)
	_emblem(h,p,c,bear)
	if not bear:
		h.button("ret15_prev","‹",p-Vector2(151,0),70,false,62)
		h.button("ret15_next","›",p+Vector2(151,0),70,false,62)
	fit(h,m.label(i),p+Vector2(0,115),368,46,h.IVORY,true,.5)
	var role:String="КРАСНЫЙ МЕДВЕДЬ" if bear else m.TITLES[i].to_upper()+"   ·   %d / 6"%(i+1)
	h.words(role,p+Vector2(0,159),19,c,h.BODY,.5)
	var rank:int=m.rank(i)
	var state:String="В отряде" if active else ("В резерве" if owned else ("Ждёт у Эрика" if bear else ("Есть след" if m.essence(i) else "Нужен след")))
	h.words(state,p+Vector2(-173,207),21,JADE if owned or m.essence(i) else ASH,h.BODY,0.)
	h.words("Уровень %d"%rank,p+Vector2(173,207),21,h.IVORY,h.BODY,1.)
	var ratio:float=m.xp[i]/float(m.RANK[rank]) if rank<m.RANK.size() else 1.
	h.draw_rect(Rect2(p+Vector2(-173,232),Vector2(346,8)),Color("324353"))
	if ratio>0.:h.grad(Rect2(p+Vector2(-173,232),Vector2(346*ratio,8)),c.darkened(.31),c)
	var meter:String="Высший уровень" if rank==m.RANK.size() else "%d / %d опыта"%[m.xp[i],m.RANK[rank]]
	h.words(meter,p+Vector2(0,266),19,ASH)
	if bear:
		h.words("Доверие   %d / 6"%m.trust,p+Vector2(0,310),21,c)
		h.words("Доспехи Винипура   %d / 3"%m.armor,p+Vector2(0,351),20,h.IVORY)
	else:
		h.button("ret15_rename","Дать имя",p+Vector2(0,331),322,false,60)
	var right:=o+Vector2(466,110)
	h.words("Срыв   ·   Красный Медведь" if bear else "Срыв   ·   Первый слуга",right,33,h.IVORY,h.TITLE,0.)
	var sentence:String=STORY[i]
	if bear and not owned:sentence="Эрик узнал камень души. Нужна оправа, чтобы вернуть Гумунгуса."
	var line:=""
	var y:=46
	for word in sentence.split(" "):
		if h.BODY.get_string_size(line+word,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x>696.:
			h.words(line,right+Vector2(0,y),22,ASH,h.BODY,0.)
			line=""
			y+=29
		line+=word+" "
	h.words(line,right+Vector2(0,y),22,ASH,h.BODY,0.)
	fit(h,SPECIAL[i],right+Vector2(0,121),710,23,c)
	h.draw_line(right+Vector2(0,151),right+Vector2(716,151),Color(c,.4),1.2,true)
	var act:String="Оставить в лагере" if active else ("Позвать" if owned else ("Призвать · бесплатно" if m.gift() else "Оправа · 8 серебра") if bear else "Поднять · 20 маны")
	if m.g.bonds20.away[i]>0:act="Спутник ушёл"
	h.button("ret15_call",act,right+Vector2(176,207),348,not active,64)
	var wallet:String="%d серебра   ·   %d руды"%[m.g.town.data.silver,m.g.gear.stock(0)] if bear else "Мана   %d / %d"%[floori(m.g.mana),floori(m.g.max_mana)]
	fit(h,wallet,right+Vector2(538,207),325,22,c,false,.5)
	if owned:
		for j in 3:
			h.button("ret15_order"+str(j),m.ORDERS[j],right+Vector2(111+j*243,289),219,active and m.order==j,60)
		var help:String=m.order_help() if active else "Выбери приказ, чтобы сменить спутника."
		fit(h,help,right+Vector2(0,349),716,21,ASH)
		if bear:
			var food:String="Рыба · 1" if m.g.frontier.food>0 else "Мёд · 4 сер."
			var gear:String="Доспехи собраны" if m.armor>=3 else "Ковка · %d сер. + %d руды"%[m.price(),m.armor+1]
			h.button("ret15_food",food,right+Vector2(90,434),175,false,59)
			h.button("ret15_gear",gear,right+Vector2(340,434),293,false,59)
			h.button("ret15_sniff",m.sniff_label(),right+Vector2(614,434),210,m.order==3 and active,59)
		else:
			fit(h,"Стража изгонит нежить в городе. До входа оставь её в лагере.",right+Vector2(0,424),715,22,HONEY)
	elif bear:
		fit(h,"После торгов у Олдеров оправа достанется бесплатно.",right+Vector2(0,293),719,22,h.IVORY)
		fit(h,"Угости медведя рыбой с рыбалки или купи ему мёд.",right+Vector2(0,346),719,21,ASH)
		fit(h,"Лапа ломает преграды. Нюх ведёт за городские стены.",right+Vector2(0,390),719,21,ASH)
	else:
		fit(h,"Одолей гнола нужного вида. След сохранится в камне.",right+Vector2(0,291),719,22,h.IVORY)
		fit(h,"За 20 маны подними его и прикажи охранять тебя.",right+Vector2(0,339),719,21,ASH)
		fit(h,"Стража охотится за нежитью. Отзови слугу перед воротами.",right+Vector2(0,393),719,21,HONEY)
		fit(h,"Собрано следов   %d из 6"%m.count(),right+Vector2(0,447),710,21,c)
	var tip:String="Можно взять одного именного спутника. Коснись его имени в поле, чтобы отдать приказ."
	if m.note!="":tip=m.note
	fit(h,tip,o+Vector2(596,639),1180,21,h.IVORY if m.note!="" else ASH,false,.5)
	var keyboard=h.creator.keyboard
	if keyboard.active:
		h.zones.clear()
		keyboard.arrange()
		keyboard.draw()
		var corner:Vector2=(h.size*.5).round()+Vector2(-544,-312)
		h.draw_rect(Rect2(corner,Vector2(410,65)),Color("121313"))
		h.words("Имя слуги",corner+Vector2(11,32),42,h.IVORY,h.TITLE,0.)
