extends "res://wild/tales/panel.gd"

const JADE=Color("8ae8d6")
const IRIS=Color("c8b2ff")
const EMBER=Color("ff9168")
const INK=Color("08141eef")
const BORDER=Color("335460")
const WINGS="Путь для крыльев"
const CLOCK="Разлом времени"

func _frame(h,b:Rect2,col:Color):
	h.draw_colored_polygon(h.bevel(b,12),INK)
	h.rim(b,12,col.darkened(.22),col.darkened(.67))

func _mark(h,p:Vector2,crypt:bool,c:Color):
	h.draw_circle(p,56.,Color("0a171f"))
	for i in 24:
		var d:=Vector2.UP.rotated(i*TAU/24.)
		h.draw_line(p+d*48.,p+d*(54 if i%3 else 57),c,1.5,true)
	h.draw_arc(p,44.,0.,TAU,64,Color(c,.48),1.7,true)
	if crypt:
		for side in [-1,1]:
			h.draw_line(p+Vector2(-23,side*25),p+Vector2(23,side*25),c,3.,true)
			h.draw_polyline(PackedVector2Array([p+Vector2(-19,side*24),p+Vector2(-17,side*14),p,p+Vector2(17,side*14),p+Vector2(19,side*24)]),c,2.,true)
		h.draw_colored_polygon(PackedVector2Array([p+Vector2(-13,-16),p+Vector2(13,-16),p]),Color(c,.65))
		h.draw_colored_polygon(PackedVector2Array([p+Vector2(-14,20),p+Vector2(14,20),p+Vector2(0,13)]),c)
		for k in 3:h.draw_circle(p+Vector2(0,4+k*4),1.1,c)
	else:
		for side in [-1,1]:
			var outline:=PackedVector2Array()
			for a in [Vector2(0,7),Vector2(11,-12),Vector2(34,-22),Vector2(29,-7),Vector2(19,0),Vector2(17,9),Vector2(5,13),Vector2(0,24),Vector2(0,7)]:
				outline.append(p+Vector2(a.x*side,a.y))
			h.draw_colored_polygon(outline,Color(c,.28))
			h.draw_polyline(outline,c,2.1,true)
			h.draw_line(outline[1],outline[4],c,1.4,true)
			h.draw_line(outline[1],outline[5],c,1.4,true)
		h.gem(p+Vector2.UP*12,6.,c)

func _intro(q,h):
	var o:Vector2=((h.size-Vector2(1216,676))*.5).round()
	h.grad(Rect2(Vector2.ZERO,h.size),Color("112932"),Color("090e1a"),true)
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	h.words("Экспедиции",o+Vector2(8,37),51,h.IVORY,h.TITLE,0.)
	h.words("ХРОНИКИ ДРУМИРА   /   ДВА ПУТИ",o+Vector2(1207,41),19,JADE,h.BODY,1.)
	for i in 2:
		var crypt:=i==1
		var c:=IRIS if crypt else JADE
		var selected:bool=q.is_time==crypt
		var b:=Rect2(o+Vector2(4,93+249*i),Vector2(419,231))
		h.zones["exp15_time" if crypt else "exp15_dragon"]=b
		_frame(h,b,c if selected else BORDER)
		if selected:h.draw_colored_polygon(h.bevel(b.grow(-6),9),Color(c,.089))
		_mark(h,b.position+Vector2(80,80),crypt,c)
		var v:=b.position+Vector2(155,58)
		_fit(h,CLOCK if crypt else WINGS,v.x,v.y,249,h.IVORY,h.TITLE,33,0.)
		h.words("«Битва»  ·  гл. 6" if crypt else "«Клан»  ·  гл. 20–21",v+Vector2(0,42),20,c,h.BODY,0.)
		var status:String=("Станции   %d / 3    ·    Исходы   %d / 2"%[q.record,int(q.beacon)+int(q.cache)]) if crypt else ("Зов драконицы открыт" if q.rescued else "Мать ждёт помощи")
		h.draw_line(b.position+Vector2(22,155),b.position+Vector2(397,155),Color(c,.3),1.)
		_fit(h,status,b.position.x+26,b.position.y+192,336,c,h.BODY,20,0.)
		h.words("›",b.position+Vector2(378,189),40,c)
	var shade:=IRIS if q.is_time else JADE
	var p:=o+Vector2(446,93)
	_frame(h,Rect2(p,Vector2(764,480)),shade)
	var a:=p+Vector2(34,41)
	h.words("СКЛЕП   /   СТАНЦИЯ 1" if q.is_time else "ЯСНЫЙ ГОРОД   /   ЗВЕРИНЕЦ",a,18,shade,h.BODY,0.)
	h.words(CLOCK if q.is_time else WINGS,a+Vector2(0,52),45,h.IVORY,h.TITLE,0.)
	var story:="На башне вылупились двое Призрачных Драконов. Их ослепшую мать собираются казнить в полдень. В зверинце остались три сигнальных колокола."
	var steps:=["Обойди свет дозора и погаси две печати купола.","Веди драконицу звоном. Каждый звон выдаёт вас.","Срежь тетиву заранее или прикрой колокол щитом."]
	var prize:="В награду драконица раз за осаду придёт на зов."
	if q.is_time:
		story="Снаружи маг пробует открыть портал каждую минуту. В склепе за это время пройдёт неделя. Дроиды меняются у электрощита, а заслон перекрывает то левый, то правый проход."
		steps=["Разбей Дроидов, погаси реле и доберись до щита.","Маяк вызовет Ветеранов. Удерживай круг 12 секунд.","Или спустись на третью станцию за тайником Мастера."]
		prize="Маяк   %s     ·     Тайник   %s"%["зажжён" if q.beacon else "64 серебра","открыт" if q.cache else "125 серебра"]
	_paragraph(h,story,a+Vector2(0,91),692,135)
	for i in 3:
		var at:=a+Vector2(13,257+43*i)
		h.gem(at,12,shade.darkened(.51))
		h.words(str(i+1),at,15,h.IVORY)
		_fit(h,steps[i],at.x+28,at.y,635,h.IVORY,h.BODY,21,0.)
	h.draw_line(a+Vector2(0,375),a+Vector2(691,375),Color(shade,.38),1.3)
	_fit(h,prize,a.x,a.y+405,690,shade,h.BODY,21,0.)
	h.button("exp15_back","Назад",o+Vector2(129,630),248,false,61)
	_fit(h,q.page_hint if q.page_hint!="" else "При выходе поход начнётся заново.",o.x+541,o.y+630,529,h.GOLD if q.page_hint=="" else EMBER,h.BODY,20)
	h.button("exp15_go","Войти в склеп" if q.is_time else "К зверинцу",o+Vector2(1021,630),376,true,61)

func draw(q,h):
	if q.g.page=="exp15":
		_intro(q,h)
		return
	var p:Vector2=h.size*.5
	var color:=IRIS if q.is_time else JADE
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("07111aba"))
	_frame(h,Rect2(p-Vector2(440,207),Vector2(880,414)),color)
	var title:String=q.notice
	var info:String=q.reward
	var note:="Разлом времени" if q.is_time else "Путь для крыльев"
	if q.g.page=="exp15_decide":
		title="Станция %d   ·   Питание восстановлено"%q.floor_id
		info="Встань в круг на 12 секунд. Через 6 секунд придёт отряд Ветеранов. Портал вернёт тебя к месту старта."
		note="Спуск вернёт 17% здоровья. Новая смена Дроидов будет сильнее."
		if q.floor_id==3:note="Можно открыть тайник Мастера и покинуть склеп без отряда."
		h.button("exp15_beacon","Зажечь маяк",p+Vector2(-201,103),366,false,62)
		h.button("exp15_lower" if q.floor_id<3 else "exp15_cache","Спуститься ниже" if q.floor_id<3 else "Открыть тайник",p+Vector2(196,103),386,true,62)
		h.button("exp15_back","К станции",p+Vector2(0,167),268,false,48)
	elif q.g.page=="exp15_exit":
		title="Прервать поход?"
		info="Ты вернёшься к месту старта. В следующую экспедицию придётся идти с самого начала."
		h.button("exp15_leave","Уйти",p+Vector2(-202,125),364,false,64)
		h.button("exp15_back","Остаться",p+Vector2(202,125),364,true,64)
	else:
		if q.is_time:note="Пройдено станций   %d / 3    ·    "%q.floor_id+_time(q)
		elif q.integrity>0:
			note="Крыло   %d / 3    ·    Отбито болтов   %d    ·    %s"%[q.integrity,q.guard_hits,"Без тревоги" if q.stealth_bonus else "Дозор поднял тревогу"]
		h.button("exp15_return","К месту старта",p+Vector2(0,126),419,true,66)
	_fit(h,title,p.x,p.y-146,808,h.IVORY,h.TITLE,43)
	h.linework(p-Vector2(0,100),212.)
	_paragraph(h,info,p+Vector2(-379,-78),758,85)
	_fit(h,note,p.x,p.y+29,781,color,h.BODY,20)

func _time(q)->String:
	var total:=floori(q.age*168./60.)
	return "Снаружи %02d:%02d    ·    Внутри %d д %02d ч"%[floori(q.age/60.),floori(q.age)%60,int(total/24),total%24]

func _radar(q,h):
	var p:=Vector2(95.,262.)
	var k:=5.88
	var b:=Rect2(p-Vector2(64.,92.),Vector2(128.,184.))
	_frame(h,b,BORDER)
	for wall in q.nav.walls:
		h.draw_rect(Rect2(p+wall.position*k,wall.size*k),Color("938fa9"))
	if not q.is_time:
		h.draw_circle(p+q.g.xz(q.art.dragon.body.position)*k,6.,JADE)
		for i in 3:h.gem(p+q.BELLS[i]*k,4.,Color("517579") if i<q.step_id else h.GOLD)
		if q.phase=="bell" and not q.broken:h.gem(p+q.TOWERS[q.step_id]*k,5.,EMBER)
	elif q.phase=="escort":h.draw_circle(p+q.REMOTE*k,2.75*k,Color(IRIS,.54))
	var mark:Vector2=p+q.target()*k
	h.draw_circle(mark,8.+sin(q.age*4.),h.HIGHLIGHT,false,1.85,true)
	for f in q.g.foes:
		if not f.dead:h.draw_circle(p+q.g.xz(f.node.position)*k,3.38,EMBER)
	var me:Vector2=p+q.pos()*k
	h.draw_circle(me,5.5,INK)
	h.draw_circle(me,3.68,h.IVORY)
	h.draw_line(me,me+q.g.face*9.,h.IVORY,2.,true)

func _actions(q,h):
	var action:=""
	var alt:=""
	var close:bool=q.near(q.target())
	match q.phase:
		"seal":
			action="Снять печать" if close else ("К левой печати" if q.target()==q.SEALS[0] else "К правой печати")
			if q.seals==0 and not close:alt="К правой печати"
		"bell":
			action="Позвонить" if close else "К колоколу"
			if not q.broken:alt="Срезать тетиву" if q.near(q.target(true)) else "К баллисте"
		"relay":action="Погасить реле" if close else "К реле"
		"console":
			action="К электрощиту" if not close else ("Включить щит" if q.g.alive_count()==0 else "Щит под охраной")
		_:return
	var p:=Vector2(minf(h.size.x*.5,h.size.x-712.) if h.touch else h.size.x*.5,h.size.y-(67 if h.touch else 167))
	if alt!="":
		var side:=1. if q.phase=="seal" else -1.
		h.button("exp15_alt",alt,p+Vector2(133.*side,0),242,false,59)
		p.x-=126.*side
	h.button("exp15_act",action,p,258,close,59)

func hud(q,h):
	var g=q.g
	var mid:float=h.size.x*.5
	h.aim_guide()
	if g.red>0.:h.draw_rect(Rect2(Vector2.ZERO,h.size),Color(.8,0,0,minf(g.red,.23)))
	h.grad(Rect2(0,0,h.size.x,164),Color(h.INK,.76),Color(h.INK,0),true)
	h.bar(Vector2(90,62),222,clampf(g.hp/g.max_hp,0,1))
	h.medallion(Vector2(60,61),35,5,h.BRASS)
	_fit(h,g.build.hero_name,98.,35.,126.,h.IVORY,h.TITLE,22,0.)
	h.words("%d / %d"%[ceili(g.hp),g.max_hp],Vector2(320,39),16,h.IVORY,h.BODY,1.)
	h.grad(Rect2(93,83,219*g.mana/g.max_mana,8),Color("5279c4"),h.BLUE)
	h.words(str(floori(g.mana)),Vector2(319,88),16,h.BLUE,h.BODY,0.)
	h.menu_icon("pause",Vector2(h.size.x-57,51))
	h.menu_icon("sound",Vector2(h.size.x-130,51))
	h.button("exp15_exit","Прервать поход",Vector2(147.,132.),233,false,48.)
	var tint:=IRIS if q.is_time else JADE
	var heading:String="Станция %d   ·   Дроидов %d"%[q.floor_id,g.alive_count()] if q.is_time else WINGS
	var label:String=_time(q) if q.is_time else "Крыло   %d / 3     ·    Колокола   %d / 3"%[q.integrity,q.step_id]
	var hint:=""
	match q.phase:
		"seal":
			label="Печати   %d / 2    ·    "%int(q.seals>0)+("Тревога!" if q.alarm else "Видимость %d%%"%roundi(q.exposed/.48*100.))
			hint="Сними обе печати с купола"
		"bell":hint="Теперь позвони" if q.broken else "Сломай баллисту или рискни"
		"flight":
			if q.step_id==2 and q.flight>2.85:
				hint="Птенцы услышали зов матери"
				label="Крыло   %d / 3     ·    Колокола   3 / 3"%q.integrity
			elif not q.broken and not q.bell_ringing:
				hint="Укрой колокол   ·   Болт через %.1f с"%maxf(0.,2.35-q.flight)
				tint=EMBER
			else:hint="Драконица идёт на звон"
		"console","relay":
			if q.phase=="relay":hint="Реле %d / %d"%[q.charge,q.floor_id-1]
			else:hint="Разбей охрану" if g.alive_count()>0 else "Включи щит"
			hint+="   ·   Проход "+("слева" if q.lane else "справа")
		"escort":
			hint=("Держи круг" if q.pos().distance_to(q.REMOTE)<2.75 else "Вернись в круг!")+"   ·   %.1f с"%maxf(0.,q.countdown)
			if q.pos().distance_to(q.REMOTE)>=2.75:tint=EMBER
			for ally in q.escorts:
				if ally.wait<.73:continue
				var a:Vector2=g.camera.unproject_position(ally.node.position+Vector3.UP*1.18)
				var b:Vector2=g.camera.unproject_position(g.floor_pos(ally.point,1.03))
				var t:=clampf((1.1-ally.wait)/.37,0.,1.)
				var v:=a.lerp(b,t)
				h.draw_line(a,v,Color(JADE,.21),6.,true)
				h.draw_line(a.lerp(b,t*.41),v,JADE,2.4,true)
				h.draw_circle(v,4.,h.IVORY)
	_frame(h,Rect2(mid-251.,13.,502.,106.),tint)
	_fit(h,heading,mid,37.,465.,h.IVORY,h.TITLE,29)
	_fit(h,label,mid,68.,465.,h.GOLD,h.BODY,18)
	_fit(h,hint,mid,95.,465.,tint,h.BODY,18)
	if g.notice_time>0.:
		h.draw_colored_polygon(h.bevel(Rect2(mid-246.,128.,492.,38.),9),INK)
		_fit(h,g.notice,mid,147.,473.,h.IVORY,h.BODY,18)
	_radar(q,h)
	h.controls()
	g.bag.ui.shortcut(h)
	g.bag.ui.slots(h)
	_actions(q,h)
