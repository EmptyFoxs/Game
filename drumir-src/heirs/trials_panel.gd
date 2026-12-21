extends "res://domain/panel.gd"

func _track(t,h,o:Vector2):
	for i in 5:
		var rect:=Rect2(o+Vector2(0,104+97*i),Vector2(440,86))
		var center:=rect.get_center()
		var chosen:bool=t.pick()==i
		var ink:Color=h.GOLD if chosen else (JADE if i<t.cleared else MIST)
		_box(h,rect,ink)
		if chosen:h.draw_rect(rect.grow(-6),Color(ink,.12))
		h.zones["trials17:pick"+str(i)]=rect
		var seal:=center+Vector2.LEFT*169
		h.draw_arc(seal,30,0.,TAU,48,ink,2.,true)
		h.words(str(t.level(i)),seal,29,ink,h.TITLE)
		_fit(h,t.TITLES[i],center.x-120,center.y-14,322,h.IVORY,h.TITLE,28,0.)
		var state:="Нужен уровень %d"%t.level(i)
		if i<t.cleared:
			state="Пройдено"
			if t.record.size()>i and t.record[i]>0:state+=("   ·   %.1f с"%(t.record[i]*.001)).replace(".",",")
		elif t.g.town.level()>=t.level(i):
			state="Можно начать" if i==t.cleared else "Пройди предыдущее"
		h.words(state,center+Vector2(-120,18),19,ink,h.BODY,0.)

func draw_trials(t,h):
	var g=t.g
	var o:Vector2=((h.size-Vector2(1216,676))*.5).round()
	var i:int=t.pick()
	var id:int=g.paths.active()
	var ink:Color=g.paths.TINT[id] if id>=0 else MIST
	h.grad(Rect2(Vector2.ZERO,h.size),Color("1d323cfe"),Color("09131afe"),true)
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	h.words("Испытания класса",o+Vector2(7,32),46,h.IVORY,h.TITLE,0.)
	h.words("Восточный замок   ·   %d / 5"%t.cleared,o+Vector2(8,75),21,h.GOLD,h.BODY,0.)
	h.button("trials17:skills","Умения",o+Vector2(597,49),227,false,64)
	h.button("evolve17","Эволюция",o+Vector2(851,49),237,false,64)
	h.button("heirs","Назад",o+Vector2(1104,49),222,false,64)
	_track(t,h,o)
	var left:=o+Vector2(459,104)
	_box(h,Rect2(left,Vector2(757,474)),ink)
	var x:=left+Vector2(35,0)
	_fit(h,t.TITLES[i],x.x,x.y+42.,432,h.IVORY,h.TITLE,38,0.)
	h.words("«%s»"%t.SOURCES[i],x+Vector2(686,44),23,ink,h.BODY,1.)
	_bar(h,x+Vector2(0,79),684)
	_paragraph(h,t.RULES[i]+" Победи всех троих за минуту.",x+Vector2(0,96),688,122)
	h.words(g.build.JOBS[g.build.job]+"  ·  "+g.paths.title(),x+Vector2(0,251),29,ink,h.TITLE,0.)
	_fit(h,t.TASK[g.build.job]+".",x.x,x.y+296.,686,h.IVORY,h.BODY,25,0.)
	var note:String="За руну   ·   "+t.GIFT[id] if id>=0 else "У каждой специализации свой дар руны"
	_fit(h,note,x.x,x.y+334.,686,ink,h.BODY,22,0.)
	_bar(h,x+Vector2(0,369),684)
	var reward:="Награда   ·   1 печать эволюции и %d серебра"%t.prize(i)
	if i<t.cleared:reward="Награда получена   ·   Можно улучшить время"
	_fit(h,reward,x.x,x.y+401.,686,h.GOLD,h.BODY,23,0.)
	var reason:String=t.deny(i)
	var hint:String="Текущий комплект   ·   "+g.paths.kit_name() if reason.is_empty() else reason
	_fit(h,hint,x.x,x.y+440.,686,MIST,h.BODY,20,0.)
	h.button("trials17:pin","В журнал",o+Vector2(145,631),285,false,68)
	_fit(h,t.result if t.result!="" else "Силы и зелья вернутся после боя.",o.x+594,o.y+631,574,h.IVORY,h.BODY,22)
	if reason.is_empty():
		h.button("trials17:go","Повторить" if i<t.cleared else "В бой",o+Vector2(1059,631),311,true,68)
	else:
		_box(h,Rect2(o+Vector2(904,597),Vector2(311,68)),DULL)
		h.words("Пока закрыто",o+Vector2(1059,631),23,DULL)

func _project(g,p:Vector2)->Vector2:
	return g.camera.unproject_position(g.floor_pos(p,.06))

func _sigil(g,h,p:Vector2,r:float,ink:Color,clock:float):
	var boundary:=PackedVector2Array()
	for i in 49:
		boundary.append(_project(g,p+Vector2.from_angle(i*TAU/48.)*r))
	h.draw_colored_polygon(boundary,Color(ink,.17))
	h.draw_polyline(boundary,Color(h.INK,.78),6.,true)
	h.draw_polyline(boundary,ink,3.,true)
	var inner:=PackedVector2Array()
	for i in 5:
		var at:=_project(g,p+Vector2.from_angle(i*TAU/4.+clock)*r*.79)
		inner.append(at)
		h.gem(at,5,ink)
	h.draw_polyline(inner,Color(ink,.90),2.,true)

func field(t,h):
	var g=t.g
	var a=g.arena14
	if t.hazard.is_finite():
		_sigil(g,h,t.hazard,t.BLAST,Color("ff6051"),-a.seconds*1.7)
		var spot:=_project(g,t.hazard)
		h.draw_arc(spot,23,-PI*.5,TAU*maxf(0.,t.strike-a.seconds)/t.FUSE-PI*.5,36,RED,6.,true)
	if t.opened<t.COUNT[t.running]:
		var mark:Vector2=t.rune()
		_sigil(g,h,mark,t.RADIUS,JADE,a.seconds*.89)
		var aim:=_project(g,mark)
		var pos:=_project(g,g.xz(g.hero.position))
		if pos.distance_to(aim)>125:
			var dir:=pos.direction_to(aim)
			h.draw_dashed_line(pos+dir*33,aim-dir*74,JADE,2.2,8.)
			var tip:=pos+dir*61.
			h.draw_polyline(PackedVector2Array([tip-dir*11+dir.orthogonal()*9,tip,tip-dir*11-dir.orthogonal()*9]),JADE,3.,true)
	if t.locked() and not g.foes[2].veiled:
		var shield:Vector2=g.camera.unproject_position(g.foes[2].node.position+Vector3.UP*2.54)
		h.draw_circle(shield,16,h.INK)
		h.gem(shield,11,h.GOLD)
		h.gem(shield,6,h.INK)

func banner(t,h,c:Vector2,time:int):
	var n:int=t.COUNT[t.running]
	var tip:String=t.SHORT[t.g.build.job]
	if t.opened==n:tip="Раскрой Ловчего факелом" if t.needs_light() else "Добей противников"
	_fit(h,tip,c.x,c.y-11.,422,h.IVORY,h.TITLE,28)
	h.words("%d с   ·   Руны %d/%d   ·   Враги %d/3"%[time,t.opened,n,t.g.alive_count()],c+Vector2(0,22),19,RED if time<=10 else h.GOLD)
