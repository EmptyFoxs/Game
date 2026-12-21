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
	if size==15 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width:
		while s.length() and font.get_string_size(s+"…",HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width:s=s.left(-1)
		s+="…"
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
		_text(h,"Выбрано" if chosen else ("Бой" if p.swap_lock>0. else "Выбрать"),at+Vector2(488,29),18,tint if chosen else h.GOLD,h.BODY,102,1.)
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
		h.words("Вкладки умений появятся сверху.",top+Vector2(332,357),21,DIM)
		h.words("Менять ветки и ячейки можно бесплатно.",top+Vector2(332,394),21,DIM)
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
	var at:=top+Vector2(0,434)
	_text(h,"В бою  ·  "+p.kit_name(),at+Vector2(32,0),21,h.GOLD,h.BODY,284,0.)
	for s in 4:
		var pos:=at+Vector2(352+s*83,0)
		if p.equipped(s):p.medallion(h,pos,24,p.skill_id(s),p.skill_tint(s))
		else:
			h.draw_circle(pos,26,h.BRASS,false,1.5,true)
			h.words("Ур. "+str(p.Arts.CHARGE[s]),pos,15,DIM)

func emblem(h,at:Vector2,r:float,n:int,tint:Color):
	h.draw_circle(at,r,Color("0a1220"),true,-1.,true)
	for i in 7:h.draw_circle(at,r*(.98-.12*i),Color(tint,.06),true,-1.,true)
	h.draw_arc(at,r*.78,0.,TAU,38,Color(tint,.34),1.,true)
	var ink:=tint.lightened(.47)
	if n==4 or n==5 or n==7:
		h.draw_circle(at,r*.24,tint)
		h.draw_circle(at-r*Vector2(.05,.08),r*.12,ink)
		if n==4:
			for i in 3:
				var a:=i*TAU/3.-PI/2
				h.draw_arc(at,r*.61,a+.25,a+1.64,14,tint,r*.07,true)
				h.draw_circle(at+Vector2.from_angle(a)*r*.61,r*.14,ink)
		else:
			for i in 8:
				var dir:=Vector2.from_angle(i*PI/4.)
				var center:=at+dir*r*.34
				var wing:=dir.orthogonal()*r*.11
				h.draw_colored_polygon(PackedVector2Array([center+wing,at+dir*r*(.9 if i%2==0 else .64),center-wing]),ink)
			if n==7:h.draw_circle(at,r*.54,Color("48261b"),false,r*.21,true)
		return
	var shape:Array=[
		[[-.73,-.32],[-.26,-.32],[-.26,-.7],[.8,0],[-.26,.7],[-.26,.32],[-.73,.32],[-.43,0]],
		[[.18,-.81],[-.19,-.44],[-.31,-.08],[-.16,.28],[.11,.5],[.62,.5],[.08,.77],[-.46,.6],[-.71,.14],[-.6,-.44]],
		[[0,-.8],[.67,-.49],[.54,.22],[0,.84],[-.54,.22],[-.67,-.49]],
		[[.66,-.72],[.29,.25],[-.41,.42],[-.22,-.28]],
		[],[],
		[[.32,-.82],[.6,.21],[.34,.63],[-.08,.77],[-.58,.48],[-.63,-.19],[-.21,.09],[-.4,.14],[-.21,.43],[.12,.45],[.32,.19],[.14,-.66]],
		[],
		[[-.25,-.66],[.31,-.66],[.64,-.21],[.23,.58],[0,.82],[-.29,.5],[-.6,-.22]]][n]
	var pts:=PackedVector2Array()
	for v in shape:pts.append(at+Vector2(v[0],v[1])*r)
	h.draw_colored_polygon(pts,tint)
	pts.append(pts[0])
	h.draw_polyline(pts,ink,r*.05,true)
	if n in [2,8]:
		h.gem(at,r*.48,Color("461c31"))
		h.gem(at,r*.28,ink)
	if n in [1,3]:
		var d:=Vector2(.68,-.73)*r
		h.draw_line(at-d*.9,at+d*.76,ink,r*.083,true)

func _trait_icon(p,h,id:int,pos:Vector2,r:float):
	var data:Array=p.TRAITS[id]
	var color:=Color(data[5])
	h.medallion(pos,r,data[4],color)
	h.draw_circle(pos,r,Color("101822"),true,-1.,true)
	for k in 5:h.draw_circle(pos,r*(.92-.13*k),Color(color,.066),true,-1.,true)
	var white:=color.lightened(.62)
	var pen:=r*.095
	match id:
		0:
			for i in 4:
				var d:=Vector2.from_angle(i*PI*.5)
				h.draw_line(pos,pos+r*.53*d,color,r*.28,true)
			h.gem(pos,r*.22,white)
		1,3:
			var points:=PackedVector2Array([pos+r*Vector2(0,-.68),pos+r*Vector2(.52,-.4),pos+r*Vector2(.43,.28),pos+r*Vector2(0,.67),pos+r*Vector2(-.43,.28),pos+r*Vector2(-.52,-.4),pos+r*Vector2(0,-.68)])
			h.draw_polyline(points,color,pen,true)
			if id==1:h.gem(pos,r*.27,white)
			else:h.draw_arc(pos,r*.24,0,TAU,20,white,pen,true)
		2:
			for side in [-1.,1.]:
				var at:Vector2=pos+Vector2(.24,-.2)*r*side
				h.draw_circle(at,r*.35,color if side==1. else white,false,pen*1.27,true)
		4,10:
			for k in 3:
				var d:=Vector2(.32*(k-1),0)
				h.draw_line(pos+(d+Vector2(-.21,.45))*r,pos+(d+Vector2(.21,-.45))*r,color if k<2 else white,pen,true)
			if id==4:h.draw_line(pos-Vector2(r*.56,0),pos+Vector2(r*.56,0),white,pen,true)
		5:
			for side in [-1.,1.]:
				var d:=Vector2(.47*side,.47)*r
				h.draw_line(pos-d,pos+d,color,pen,true)
				h.draw_line(pos+d*.45+d.orthogonal()*.27,pos+d*.45-d.orthogonal()*.27,white,pen,true)
		6:
			for k in 3:
				var center:=pos+Vector2.from_angle(TAU*k/3.-PI*.5)*r*.39
				h.draw_circle(center,r*.19,color)
				h.draw_circle(center-Vector2(.04,.04)*r,r*.09,white)
		7:
			for k in 2:h.draw_arc(pos-Vector2(.4,.0)*r*k,r*.48,-1.94,1.94,22,white if k else color,pen,true)
		8:
			for k in 6:
				var d:=Vector2.from_angle(TAU*k/6.)*r
				h.draw_line(pos,pos+d*.64,color,pen,true)
				for side in [-1.,1.]:h.draw_line(pos+d*.29,pos+d*.48+d.orthogonal()*.18,white,pen*.62,true)
		9:
			for k in 2:
				var u:=pos-Vector2(.44*k-.38,0)*r
				h.draw_polyline(PackedVector2Array([u+Vector2(-.2,-.41)*r,u+Vector2(.12,0)*r,u+Vector2(-.2,.41)*r]),white if k else color,pen,true)
		11:
			h.draw_circle(pos+Vector2(0,r*.18),r*.39,color)
			h.draw_line(pos,pos-Vector2(0,.52)*r,color,r*.32,true)
			h.draw_line(pos+Vector2(-.25,-.52)*r,pos+Vector2(.25,-.52)*r,white,pen,true)
			h.draw_circle(pos+Vector2(.12,.04)*r,r*.11,white)
	for side in [-1.,1.]:h.gem(pos+Vector2(0,r*side),r*.22,color)

# Previews always read the selected card. Editing a reserve never equips it.
func _preview(p,h,index:int,slot:int,passive:bool,pos:Vector2,r:float)->String:
	if passive:
		var choice:int=p.traits_for(index)[slot]
		if p.trait_slot(slot) and choice>=0:
			var id:int=p.trait_id(choice)
			_trait_icon(p,h,id,pos,r)
			return p.TRAITS[id][0]
	elif p.ready_move(index,slot):
		var id:int=p.id_for(p.moves_for(index)[slot])
		p.medallion(h,pos,r,id,p.TINT[id] if id<12 else p.Arts.COLORS.get(id,h.GOLD))
		return p.Arts.MOVES[id][0]
	h.draw_circle(pos,r,Color(h.IVORY,.22),false,1.7,true)
	h.gem(pos,r*.32,h.BRASS)
	if passive and p.trait_slot(slot):return "Свободно"
	return "С уровня %d"%(p.Instincts.UNLOCK[slot] if passive else p.Arts.CHARGE[slot])

func _kits(p,h,top:Vector2):
	for index in 2:
		var active:bool=p.kit[p.selected]==index
		var accent:Color=Color("9fead3") if active else h.GOLD
		var at:=top+Vector2(index*612,0)
		_panel(h,Rect2(at,Vector2(588,493)),accent,active)
		h.gem(at+Vector2(39,33),8,accent)
		h.words(["I","II"][index]+("   ·   Используется" if active else "   ·   В резерве"),at+Vector2(56,33),18,accent,h.BODY,0.)
		_text(h,p.kit_name(index),at+Vector2(27,73),37,h.IVORY,h.TITLE,330,0.)
		h.button("talent_name"+str(index),"Переименовать",at+Vector2(467,54),196,false,62)
		for section in 2:
			var y:=113 if section==0 else 286
			h.words("Активные" if section==0 else "Пассивные",at+Vector2(29,y),19,accent,h.BODY,0.)
			h.draw_line(at+Vector2(158,y),at+Vector2(561,y),Color(accent,.28),1.3)
			for slot in (4 if section==0 else 2):
				var pos:=at+Vector2(56+(slot%2)*272,y+50+(slot>>1)*67)
				var label:=_preview(p,h,index,slot,section==1,pos,21)
				var dim:=label.begins_with("С уровня") or label=="Свободно"
				_text(h,label,pos+Vector2(38,0),19,DIM if dim else h.IVORY,h.BODY,193,0.)
		h.button("talent_edit"+str(index),"Настроить",at+Vector2(159,436),251,false,66)
		if active:
			h.gem(at+Vector2(351,436),9,accent)
			h.words("Активен",at+Vector2(437,436),24,accent)
		else:h.button("talent_kit"+str(index),"Включить",at+Vector2(428,436),251,true,66)

func _slot(p,h,at:Vector2,slot:int,passive:bool):
	var rect:=Rect2(at,Vector2(384,119 if passive else 94))
	var ready:bool=p.trait_slot(slot) if passive else p.ready_move(p.editing(),slot)
	var chosen:bool=p.socket==slot
	var color:Color=Color("a7edce") if passive else p.TINT[p.active()]
	_panel(h,rect,color,chosen)
	if ready:h.zones["talent_slot"+str(slot)]=rect
	var pos:=at+Vector2(52,rect.size.y*.5)
	var label:=_preview(p,h,p.editing(),slot,passive,pos,29)
	var kind:="Пассивная" if passive else "Боевая"
	h.words("%s  ·  %d"%[kind,slot+1],pos+Vector2(47,-19),17,color if chosen else DIM,h.BODY,0.)
	_text(h,label,pos+Vector2(47,13),27,h.IVORY if ready else DIM,h.TITLE,263,0.)
	if chosen:h.gem(at+Vector2(355,24),8,color)

func _loadout(p,h,top:Vector2):
	var passive:bool=p.tab==2
	var tint:Color=Color("a7edce") if passive else p.TINT[p.active()]
	var index:int=p.editing()
	var reserve:bool=index!=p.kit[p.selected]
	var action:int=1-p.kit[p.selected]
	_text(h,("Резерв" if reserve else "Активен")+"  ·  "+["I","II"][index],top+Vector2(4,15),16,h.GOLD if reserve else tint,h.BODY,184,0.)
	_text(h,p.kit_name(index),top+Vector2(4,44),25,h.IVORY,h.TITLE,187,0.)
	h.button("talent_kit"+str(action),"Включить "+["I","II"][action],top+Vector2(292,30),184,false,61)
	for k in (2 if passive else 4):
		_slot(p,h,top+Vector2(0,81+k*(135 if passive else 106)),k,passive)
	if passive:
		_panel(h,Rect2(top+Vector2(0,350),Vector2(384,143)),tint)
		var center:=top+Vector2(192,383)
		_text(h,p.title(),center,28,tint,h.TITLE,350)
		h.words("Срабатывают автоматически",center+Vector2(0,39),19,h.IVORY)
		h.words("Вторая ячейка с 5 уровня",center+Vector2(0,71),18,DIM)
	var tabs:=["Общие",p.g.build.JOBS[p.g.build.job]] if passive else ["Основные","Классовые","Другие ветки"]
	var w:=806./tabs.size()
	for n in tabs.size():
		h.button("talent_leaf"+str(n),tabs[n],top+Vector2(402+(n+.5)*w,30),w-14,p.leaf==n,61)
	var choices:Array=[[0,1,2],[3,4,5]][p.leaf] if passive else [[0,1,2,3],[4,5,6],[7,8,9]][p.leaf]
	var step:=424./choices.size()
	for j in choices.size():
		var n:int=choices[j]
		var id:int=p.trait_id(n) if passive else p.id_for(n)
		var data:Array=p.TRAITS[id] if passive else p.Arts.MOVES[id]
		var at:=top+Vector2(409,81+j*step)
		var rect:=Rect2(at,Vector2(791,step-12))
		var placed:int=p.traits_for(index).find(n) if passive else p.moves_for(index).find(n)
		var available:bool=p.trait_ready(n) if passive else p.unlocked(n)
		var color:Color=Color(data[5]) if passive else (p.TINT[id] if id<12 else p.Arts.COLORS.get(id,h.GOLD))
		if not available:color=DIM
		_panel(h,rect,color,placed==p.socket)
		if available:h.zones[("talent_trait" if passive else "talent_skill")+str(n)]=rect
		var pos:=at+Vector2(55,rect.size.y*.5)
		if passive:_trait_icon(p,h,id,pos,31)
		else:p.medallion(h,pos,31,id,color)
		var title:=pos+Vector2(49,-31 if step>120 else -22)
		_text(h,data[0],title,29,color,h.TITLE,332,0.)
		var need:int=data[3] if passive else p.need(n)
		var status:="С уровня "+str(need) if not available else "Выбрать"
		if placed>=0 and (passive or p.ready_move(index,placed)):status="Ячейка "+str(placed+1)
		elif available and p.swap_lock>0.:status="Бой"
		h.words(status,Vector2(at.x+763,title.y),19,color,h.BODY,1.)
		if passive:
			for line in 2:
				_text(h,data[line+1],title+Vector2(0,37+26*line),21,h.IVORY if available else DIM,h.BODY,658,0.)
		else:
			var label:=("%d маны   ·   %.1f с"%[data[2],data[3]*p.recovery()]).replace(".",",")
			_text(h,label,title+Vector2(413,0),17,DIM,h.BODY,186)
			_text(h,data[5],title+Vector2(0,38),20 if step>120 else 19,h.IVORY if available else DIM,h.BODY,664,0.)
			if step>120:
				var hint:String="От героя" if data[4]<=0 else "Дальность до %s м"%str(data[4]).trim_suffix(".0").replace(".",",")
				if n>=7:hint=p.NAMES[id]+"   ·   "+hint
				h.words(hint,title+Vector2(0,68),17,color,h.BODY,0.)

func draw(p,h):
	var size:Vector2=h.size
	var c:Vector2=(size*.5).round()
	var tex:Vector2=p.MAP.get_size()
	var crop:=size/maxf(size.x/tex.x,size.y/tex.y)
	var screen:=Rect2(Vector2.ZERO,size)
	h.draw_texture_rect_region(p.MAP,screen,Rect2((tex-crop)*.5,crop))
	h.draw_rect(screen,Color("070f18da"))
	h.draw_texture_rect(h.vignette,screen,false)
	var top:=c-Vector2(600,248)
	var label:String=p.g.build.JOBS[p.g.build.job]
	_text(h,label,c+Vector2(-600,-305),36,h.IVORY,h.TITLE,230,0.)
	h.words("Ур. %d"%p.g.town.level(),c+Vector2(-284,-302),21,h.GOLD,h.BODY,1)
	h.button("talent_stats","Ветки",c+Vector2(-190,-303),153,p.tab==0,61)
	if p.selected>=0:
		h.button("talent_spells","Активные",c+Vector2(3,-303),203,p.tab==1,61)
		h.button("talent_traits","Пассивные",c+Vector2(231,-303),222,p.tab==2,61)
		h.button("talent_kits","Комплекты",c+Vector2(478,-303),242,p.tab==3,61)
	var tip:="Выбери ветку, чтобы настроить активные и пассивные умения."
	if p.tab==3 and p.selected>=0:
		_kits(p,h,top)
		tip="В бой идут все умения активного комплекта. Время перезарядки сохраняется."
		if p.same_kits():
			tip="Комплекты одинаковы. Нажми «Настроить» и выбери другие умения."
	elif p.tab in [1,2] and p.selected>=0:
		_loadout(p,h,top)
		tip="Выбери ячейку слева и умение справа. Изменения сохраняются сразу."
		if p.tab==2 and p.traits_for(p.editing())[p.socket]>=0:
			h.button("talent_remove","Снять",c+Vector2(315,302),203,false,62)
			tip="Коснись другой способности справа, чтобы заменить выбранную."
		if p.editing()!=p.kit[p.selected]:
			tip="Ты меняешь резерв. В бою остаётся «"+p.kit_name()+"»."
	else:
		_paths(p,h,top)
		_skills(p,h,top+Vector2(537,0))
		if p.selected>=0:
			h.button("talent_none","Без пути",c+Vector2(122,302),153,false,62)
			h.button("talent_reset","Вернуть очки",c+Vector2(322,302),204,false,62)
			tip="Коснись комплекта в бою для смены, удерживай для настройки."
	if p.swap_lock>0.:
		tip="Смена через %s с без урона. Закрой меню для отсчёта."%("%.1f"%(ceilf(p.swap_lock*10.)/10.)).replace(".",",")
		for cmd in h.zones.keys():
			if not cmd.begins_with("talent_") or p.editable(cmd):continue
			var r:Rect2=h.zones[cmd]
			if cmd.begins_with("talent_kit") or cmd.begins_with("talent_name") or cmd.begins_with("talent_add") or cmd.begins_with("talent_sub") or cmd in ["talent_reset","talent_none","talent_remove"]:
				h.draw_colored_polygon(h.bevel(r,9),Color("0b142494"))
			h.zones.erase(cmd)
	_text(h,tip,c+Vector2(-599,302),19,h.GOLD if p.swap_lock>0. else h.IVORY,h.BODY,810 if p.tab else 626,0.)
	h.button("talent_back","Назад",c+Vector2(523,302),154,true,62)
