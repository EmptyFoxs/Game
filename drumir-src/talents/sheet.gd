extends RefCounted

const DIM=Color("beb5a4")
const SLATE=Color("10181ff5")

# Combat and assignment share the same two emblems. Keep the existing
# medallion rim, but replace the generic staff and sword with spell glyphs.
func sigil(h,at:Vector2,r:float,bolt:bool):
	var color:=Color("5bdbff") if bolt else Color("ffcc58")
	var shine:=Color("e8fbff") if bolt else Color("fff7da")
	h.draw_circle(at,r,Color("0b1c3dda") if bolt else Color("401323e6"),true,-1.,true)
	for i in 6:h.draw_circle(at,r*(.97-.14*i),Color(color,.05+.015*i),true,-1.,true)
	for i in 16:
		var v:=Vector2.from_angle(i*2.4)*r*(.46+.46*absf(sin(i*41.7)))
		h.draw_circle(at+v,r*(.015 if i%3 else .029),Color(shine,.8),true,-1.,true)
	if bolt:
		for side in [-1.,1.]:
			var branch:=PackedVector2Array()
			for q in [Vector2(.02,-.23),Vector2(-.41,-.31),Vector2(-.45,-.12),Vector2(-.84,-.21)]:
				branch.append(at+q*r*side)
			h.draw_polyline(branch,color,r*.087,true)
			h.draw_polyline(branch,shine,r*.037,true)
		var flash:=PackedVector2Array()
		for q in [Vector2(.45,-.83),Vector2(-.42,.16),Vector2(-.04,.12),Vector2(-.43,.84),
				Vector2(.43,-.16),Vector2(.04,-.12)]:
			flash.append(at+q*r)
		h.draw_colored_polygon(flash,shine)
		flash.append(flash[0])
		h.draw_polyline(flash,color,r*.036,true)
	else:
		h.draw_arc(at,r*.46,0.,TAU,32,Color(color,.87),1.25,true)
		var star:=PackedVector2Array()
		for i in 16:
			var size:=.19 if i%2 else (.42 if i%4 else (.95 if i%8 else .73))
			star.append(at+Vector2.from_angle(i*PI/8.)*size*r)
		h.draw_colored_polygon(star,color)
		for j in 4:
			var normal:=Vector2.from_angle(j*PI*.5)
			h.draw_colored_polygon(PackedVector2Array([at+normal.orthogonal()*r*.104,
				at-normal.orthogonal()*r*.104,at+normal*r*(.84 if j%2 else .64)]),shine)
		h.draw_circle(at,r*.115,shine,true,-1.,true)

func _text(h,s:String,pos:Vector2,size:int,color:Color,font,width:float,align:=.5):
	while size>15 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width:size-=1
	h.words(s,pos,size,color,font,align)

func _panel(h,rect:Rect2,tint:Color,chosen:=false):
	var edge:Color=tint if chosen else h.BRASS
	h.draw_colored_polygon(h.bevel(rect.grow(3),12),Color("03070ac9"))
	h.draw_colored_polygon(h.bevel(rect,10),SLATE)
	h.draw_texture_rect(h.leather,rect.grow(-5.),true,Color(1.,.82,.6,.055))
	h.grad(rect.grow(-6),Color(tint,.21 if chosen else .045),Color(tint,0),true)
	h.rim(rect,10,edge,Color(edge,.65))
	if chosen:h.rim(rect.grow(-5),7,Color(edge,.42),Color(edge,.25))

func _key(h,pos:Vector2,plus:bool,id:String,enabled:bool,tint:Color):
	var rect:=Rect2(pos-Vector2(29,29),Vector2(58,58))
	var edge:Color=tint if enabled else Color("626567")
	h.draw_colored_polygon(h.bevel(rect,9),Color(edge,.15 if enabled else .06))
	h.rim(rect,9,edge,Color(edge,.62))
	h.draw_line(pos-Vector2(10,0),pos+Vector2(10,0),edge,2.8,true)
	if plus:h.draw_line(pos-Vector2(0,10),pos+Vector2(0,10),edge,2.8,true)
	if enabled:h.zones[id]=rect.grow(3)

func _paths(p,h,top:Vector2):
	for b in 4:
		var id:int=p.branch_id(b)
		var chosen:bool=b==p.selected
		var tint:Color=p.TINT[id]
		var at:=top+Vector2(0,b*126)
		var rect:=Rect2(at,Vector2(513,115))
		_panel(h,rect,tint,chosen)
		h.zones["talent_path"+str(b)]=rect
		p.medallion(h,at+Vector2(53,58),33,id,tint)
		_text(h,p.NAMES[id],at+Vector2(105,29),31,tint,h.TITLE,255,0.)
		_text(h,"Выбрано" if chosen else "Выбрать",at+Vector2(488,29),18,tint if chosen else h.GOLD,h.BODY,102,1.)
		for i in 2:
			_text(h,p.BONUS[id][i],at+Vector2(105,63+i*23),19,h.IVORY,h.BODY,390,0.)

func _skills(p,h,top:Vector2):
	var id:int=p.active() if p.selected>=0 else p.branch_id(0)
	var tint:Color=p.TINT[id]
	_panel(h,Rect2(top,Vector2(663,493)),tint,p.selected>=0)
	if p.selected<0:
		p.medallion(h,top+Vector2(332,105),51,id,tint)
		h.words("Выбери свой путь",top+Vector2(332,211),42,h.IVORY,h.TITLE)
		h.words("Коснись одной из четырёх веток слева.",top+Vector2(332,275),22,h.GOLD)
		h.words("Первое боевое умение доступно сразу.",top+Vector2(332,319),21,h.IVORY)
		h.words("Каждая ветка помнит твои улучшения.",top+Vector2(332,357),21,DIM)
		h.words("Переключаться можно бесплатно.",top+Vector2(332,394),21,DIM)
		return
	h.words("Развитие",top+Vector2(32,43),34,h.IVORY,h.TITLE,0)
	h.words("Свободно очков   %d / %d"%[p.available(),p.budget()],top+Vector2(630,43),21,tint,h.BODY,1.)
	var edge:=Color(tint,.27)
	h.draw_line(top+Vector2(30,78),top+Vector2(631,78),edge,1.5)
	var cap:int=p.cap()
	for i in 3:
		var n:int=p.rank(i)
		var data:Array=p.SKILLS[id][i]
		var row:=top+Vector2(0,131+102*i)
		_text(h,data[0],row+Vector2(32,-16),27,h.IVORY,h.TITLE,292,0.)
		_text(h,data[1],row+Vector2(32,16),18,DIM,h.BODY,442,0.)
		for j in cap:
			var spot:=row+Vector2(442-(cap-1-j)*23,-16)
			h.gem(spot,8,tint if j<n else Color("76674f"))
			if j>=n:h.gem(spot,5,h.INK)
		_key(h,row+Vector2(512,0),false,"talent_sub"+str(i),n>0,tint)
		_key(h,row+Vector2(594,0),true,"talent_add"+str(i),n<cap and p.available()>0,tint)
		h.draw_line(row+Vector2(30,51),row+Vector2(631,51),edge,1.)
	h.words("В бою",top+Vector2(32,434),21,h.GOLD,h.BODY,0.)
	for s in 2:
		var at:=top+Vector2(145+s*247,434)
		if p.equipped(s):
			p.medallion(h,at,22,p.skill_id(s),p.skill_tint(s))
			_text(h,p.skill_name(s),at+Vector2(35,0),18,h.IVORY,h.BODY,193,0.)
		else:h.words("Ур. 3",at+Vector2(58,0),20,DIM)

func _loadout(p,h,top:Vector2):
	var tint:Color=p.TINT[p.active()]
	for slot in 2:
		var at:=top+Vector2(0,slot*130)
		var rect:=Rect2(at,Vector2(513,118))
		var ready:bool=p.equipped(slot)
		var chosen:bool=p.socket==slot
		_panel(h,rect,tint,chosen)
		h.words("Ячейка "+str(slot+1),at+Vector2(111,35),19,tint if chosen else DIM,h.BODY,0.)
		if ready:
			h.zones["talent_slot"+str(slot)]=rect
			p.medallion(h,at+Vector2(55,59),34,p.skill_id(slot),p.skill_tint(slot))
			_text(h,p.skill_name(slot),at+Vector2(111,76),33,h.IVORY,h.TITLE,358,0.)
			if chosen:h.gem(at+Vector2(472,58),10,tint)
		else:
			h.gem(at+Vector2(55,59),15,h.BRASS)
			h.words("Откроется на 3 уровне",at+Vector2(111,76),21,DIM,h.BODY,0.)
	_panel(h,Rect2(top+Vector2(0,260),Vector2(513,233)),tint)
	h.words("Усиление умений",top+Vector2(256,300),30,h.IVORY,h.TITLE)
	h.words("Урон ×%.2f    ·    Откат −%d%%"%[p.power(),roundi(100.*(1.-p.recovery()))],top+Vector2(256,348),23,tint)
	h.words("Каждый уровень даёт 1% к урону умений.",top+Vector2(256,391),19,h.IVORY)
	h.words("Каждые 10 уровней сокращают откат на 5%.",top+Vector2(256,423),19,h.IVORY)
	if p.active()==p.STORM:
		h.words("Луч выбирает цель с зарядом и бьёт на 25% сильнее.",top+Vector2(256,460),17,tint)
	else:h.words("Оглушение не действует на главарей.",top+Vector2(256,460),17,DIM)
	for n in 4:
		var id:int=p.id_for(n)
		var data:Array=p.Arts.MOVES[id]
		var at:=top+Vector2(537,n*126)
		var rect:=Rect2(at,Vector2(663,115))
		var placed:int=p.loadout[p.selected].find(n)
		var chosen:bool=placed==p.socket
		var available:bool=p.unlocked(n)
		var color:Color=tint if n==0 else h.GOLD
		if not available:color=DIM
		_panel(h,rect,color,chosen)
		if available:h.zones["talent_skill"+str(n)]=rect
		p.medallion(h,at+Vector2(51,57),31,id,color)
		_text(h,data[0],at+Vector2(103,28),29,color,h.TITLE,342,0.)
		var status:="На ур. "+str(p.Arts.NEED[n]) if not available else "Поставить"
		if placed>=0 and p.equipped(placed):status="В ячейке "+str(placed+1)
		h.words(status,at+Vector2(636,28),18,color,h.BODY,1.)
		_text(h,data[5],at+Vector2(103,61),19,h.IVORY if available else DIM,h.BODY,534,0.)
		var range_text:="    ·    %s м"%str(data[4]) if data[4]>0. else ""
		h.words("%d маны    ·    %.1f с%s"%[data[2],data[3]*p.recovery(),range_text],at+Vector2(103,89),17,DIM,h.BODY,0.)

func draw(p,h):
	var size:Vector2=h.size
	var c:Vector2=(size*.5).round()
	var tex:Vector2=p.MAP.get_size()
	var crop:=size/maxf(size.x/tex.x,size.y/tex.y)
	var screen:=Rect2(Vector2.ZERO,size)
	h.draw_texture_rect_region(p.MAP,screen,Rect2((tex-crop)*.5,crop))
	h.draw_rect(screen,Color("070f18da"))
	h.draw_texture_rect(h.vignette,screen,false)
	var spells:bool=p.tab==1 and p.selected>=0
	var top:=c-Vector2(600,248)
	h.words("Путь героя",c+Vector2(-600,-304),44,h.IVORY,h.TITLE,0)
	h.words("%s   ·   Ур. %d"%[p.g.build.JOBS[p.g.build.job],p.g.town.level()],c+Vector2(-353,-301),21,h.GOLD,h.BODY,0)
	h.button("talent_stats","Ветки",c+Vector2(159,-303),202,not spells,61)
	if p.selected>=0:h.button("talent_spells","Боевые умения",c+Vector2(439,-303),321,spells,61)
	var tip:="Очки открываются со 2 уровня. Бонус указан за ранг."
	if spells:
		_loadout(p,h,top)
		tip="Выбери ячейку слева, затем коснись нужного умения справа."
	else:
		_paths(p,h,top)
		_skills(p,h,top+Vector2(537,0))
		if p.selected>=0:
			h.button("talent_none","Без пути",c+Vector2(122,302),153,false,62)
			h.button("talent_reset","Вернуть очки",c+Vector2(322,302),204,false,62)
			if p.budget()>=9:tip="На 11 и 14 уровнях открываются новые ранги."
			elif p.budget()>0:tip="Бонус указан за ранг. Каждая ветка хранит свои очки."
	_text(h,tip,c+Vector2(-599,302),19,h.IVORY,h.BODY,978 if spells else 620,0.)
	h.button("talent_back","Назад",c+Vector2(523,302),154,true,62)
