extends RefCounted

const MILESTONES=[
	["Стойкость","+12 здоровья"],["Средоточие","+8 маны"],
	["Точный удар","+4% к урону"],["Закалка","+2% к защите"],
	["Второе сердце","+24 здоровья"],["Глубокий источник","+16 маны"],
	["Стальная воля","+6% к урону"],["Несокрушимость","+3% к защите"],
	["Сила Друмира","+36 здоровья"],["Вершина","+10% к урону и +2% к защите"]]
const MUTED:=Color("b9b3a4")
const JADE:=Color("8bdbbe")

static func box(h,rect:Rect2,fill:Color,edge:Color):
	h.draw_colored_polygon(h.bevel(rect,10),fill)
	h.rim(rect,10,edge,edge.darkened(.38))

static func draw(t,h):
	var base:Vector2=round((h.size-Vector2(1200,668))*.5)
	var lv:int=t.level()
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("06090cf6"))
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	h.words("Рост героя",base+Vector2(0,33),49,h.IVORY,h.TITLE,0.)
	h.words("Уровень %d из 100"%lv,base+Vector2(1190,36),25,h.GOLD,h.BODY,1.)
	var column:=base+Vector2(0,79)
	box(h,Rect2(column,Vector2(424,507)),Color("111d22"),h.BRASS)
	var c:=column+Vector2(212,0)
	var end:bool=t.mastery()==t.Growth.MASTERY
	var title:="До уровня %d"%(lv+1) if lv<100 else ("Вершина мастерства" if end else "До ранга %d"%(t.mastery()+1))
	h.words(title,c+Vector2(0,40),32,h.IVORY,h.TITLE)
	h.words("Достигнут высший ранг" if end else t.xp_label()+" опыта",c+Vector2(0,88),23,JADE)
	h.draw_rect(Rect2(c+Vector2(-178,120),Vector2(356,11)),Color("040909"))
	if t.xp_ratio()>0.:
		h.grad(Rect2(c+Vector2(-178,120),Vector2(356*t.xp_ratio(),11)),Color("327b77"),JADE)
	h.words("Бонусы за развитие",c+Vector2(0,176),25,h.GOLD,h.BODY)
	var stats:=[["Здоровье",str(t.bonus_health())],["Мана",str(t.bonus_mana())],
		["Урон","%.1f%%"%(t.bonus_power()*100.)],["Защита","%d%%"%roundi(t.bonus_armor()*100.)],
		["Очки наставника",str(t.g.wild.trade.earned())]]
	for i in stats.size():
		var y:=217+i*35
		h.words(stats[i][0],c+Vector2(-178,y),20,MUTED,h.BODY,0.)
		h.words("+"+stats[i][1].replace(".",","),c+Vector2(178,y),20,h.IVORY,h.BODY,1.)
	h.linework(c+Vector2(0,391),156)
	h.words("Мастерство   %d / 20"%t.mastery(),c+Vector2(0,426),23,h.GOLD)
	h.words("За ранг +5 здоровья и +2 маны",c+Vector2(0,469),19,h.IVORY)
	for i in 10:
		var at:=base+Vector2(444+382*(i%2),79+104*(i>>1))
		var n:=(i+1)*10
		var unlocked:=lv>=n
		var next:=lv<n and lv>=n-10
		var accent:Color=JADE if unlocked else (h.GOLD if next else MUTED)
		box(h,Rect2(at,Vector2(374,91)),Color("102321") if unlocked else (Color("2e2319") if next else Color("131418")),accent if unlocked or next else Color("45423b"))
		h.gem(at+Vector2(44,45),34,accent.darkened(.56))
		h.gem(at+Vector2(44,45),31,Color("0b1114"))
		h.words(str(n),at+Vector2(44,45),20,accent)
		h.words(MILESTONES[i][0],at+Vector2(86,27),21,accent,h.BODY,0.)
		h.words(MILESTONES[i][1],at+Vector2(86,61),17,h.IVORY,h.BODY,0.)
	var note:="Бонусы действуют сразу. Каждые 10 уровней время восстановления умений сокращается на 3%."
	if t.data.legacy_xp>0:note="Запас из прошлого сохранения — %d опыта. К новым наградам прибавляется 25%%."%t.data.legacy_xp
	elif lv==100:note="За каждые 1 500 опыта герой получает ранг мастера. Всего 20 рангов."
	h.words(note,base+Vector2(0,634),19,h.IVORY,h.BODY,0.)
	h.button("growth_back","Назад",base+Vector2(1098,634),204,false,64)
