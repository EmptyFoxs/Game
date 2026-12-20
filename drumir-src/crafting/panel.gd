extends "res://wild/tales/panel.gd"

const JADE=Color("89dbc1")
const WARM=Color("f7c979")
const DIM=Color("c5bead")
const RED=Color("ff9880")
const EDGE=Color("8d744d")
const SLATE=Color("172126")

func _plate(h,r:Rect2,edge:Color,fill:Color):
	h.draw_colored_polygon(h.bevel(r,7),fill)
	h.rim(r,7,edge,Color(edge,.54))

func _chip(h,cmd:String,text:String,p:Vector2,w:float,selected:bool,height:=57.):
	var r:=Rect2(p-Vector2(w,height)*.5,Vector2(w,height))
	var hot:bool=not h.touch and r.has_point(h.hover)
	var ink:=JADE if selected else (WARM if hot else EDGE)
	_plate(h,r,ink,Color("21443f") if selected else Color("332c22") if hot else Color("1e1c19"))
	if selected:
		h.rim(r.grow(-4),5,Color(ink,.4),Color(ink,.17))
		h.gem(p+Vector2(-w*.5+14,0),4,ink)
	_fit(h,text,p.x,p.y,w-26,JADE if selected else h.IVORY,h.BODY,21)
	h.zones[cmd]=r

func _list(h,c,p:Vector2):
	var y:=0
	var group:int=c.group[c.selected]
	for row in c.P.ROWS[group]:
		var id:String=row[0]
		var available:bool=c.plan(id,1,c.chain).error==""
		if c.only_ready and not available:continue
		var sel:bool=id==c.selected
		var r:=Rect2(p+Vector2(0,72*y),Vector2(444,65))
		var hot:bool=not h.touch and r.has_point(h.hover)
		var color:=Color(row[7])
		var edge:Color=WARM if sel or hot else Color(EDGE,.62)
		_plate(h,r,edge,SLATE.lerp(color,.24 if sel else .12 if hot else .02))
		if sel:h.rim(r.grow(-4),4,Color(edge,.4),Color(edge,.19))
		h.zones["craft_row:"+id]=r
		var left:=r.position
		c.icon(h,id,left+Vector2(40,32),24.)
		_fit(h,row[1],left.x+78,left.y+21,332,h.HIGHLIGHT if sel else h.IVORY,h.BODY,22,0.)
		var held:int=c.stock(id)
		var state:="Доступно" if available else "Не хватает"
		if group==4 and held>0:state="Уже работает"
		elif c.buffs.has(id):state="Действует · %d с"%ceili(c.buffs[id])
		h.words(state,left+Vector2(78,47),17,JADE if available or held>0 else DIM,h.BODY,0.)
		if held>0:h.words("Есть  %d"%held,left+Vector2(420,45),18,color,h.BODY,1.)
		elif c.unlocked.has(id):h.gem(left+Vector2(419,44),5,color)
		y+=1
	if y==0:
		h.words("Сейчас ничего",p+Vector2(222,160),32,h.IVORY,h.TITLE)
		h.words("создать нельзя",p+Vector2(222,195),32,h.IVORY,h.TITLE)
		h.words("Выключи фильтр вверху",p+Vector2(222,250),21,DIM)
		h.words("или выбери другой раздел",p+Vector2(222,280),21,DIM)

func _ingredient(h,c,id:String,n:int,p:Vector2,w:float):
	var held:int=c.stock(id)
	var ink:=JADE if held>=n else RED
	var r:=Rect2(p,Vector2(w,54))
	h.zones["craft_need:"+id]=r
	_plate(h,r,Color(ink,.48),Color(ink,.075))
	var qty:="%d / %d"%[held,n]
	var wide:float=h.BODY.get_string_size(qty,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
	h.gem(p+Vector2(16,27),6,ink)
	if held<n:h.gem(p+Vector2(16,27),4,SLATE)
	var name:String=c.title(id)+("  ›" if c.recipes.has(id) else "")
	_fit(h,name,p.x+31,p.y+27,w-wide-60,h.IVORY,h.BODY,21,0.)
	h.words(qty,p+Vector2(w-16,27),18,ink,h.BODY,1.)

func _detail(h,c,p:Vector2,plan:Dictionary):
	var id:String=c.selected
	var color:=Color(c.recipes[id][7])
	var r:=Rect2(p,Vector2(739,425))
	_plate(h,r,Color(EDGE,.9),Color("101719"))
	h.grad(r.grow(-5),Color(color,.12),Color(color,0),true)
	c.icon(h,id,p+Vector2(61,56),37.)
	_fit(h,c.title(id),p.x+119,p.y+32,559,color,h.TITLE,33,0.)
	var lines:Array=_lines(c.description(id),h.BODY,584,20)
	for i in lines.size():h.words(lines[i],p+Vector2(119,66+25*i),20,h.IVORY,h.BODY,0.)
	_bar(h,p+Vector2(26,113),687)
	h.words("Состав   ·   есть / нужно",p+Vector2(28,148),20,DIM,h.BODY,0.)
	_chip(h,"craft_chain","С заготовками" if c.chain else "Вручную",p+Vector2(584,148),258,c.chain,54.)
	var ids:Array=plan.cost.keys()
	var pages:=ceili(ids.size()/6.)
	var first:int=mini(c.offset,maxi(0,pages-1))*6
	var narrow:bool=ids.size()>3
	for i in mini(6,ids.size()-first):
		var key:String=ids[first+i]
		var xy:=p+Vector2(24+(351 if narrow and i>=3 else 0),183+(i%3)*60)
		_ingredient(h,c,key,plan.cost[key],xy,340 if narrow else 691)
	if pages>1:
		_chip(h,"craft_more","Состав  %d / %d  ›"%[floori(first/6.)+1,pages],p+Vector2(165,390),282,false,54.)
	else:
		var label:="Получится   ×%d"%plan.amount
		if c.group[id]==4:label="Один на героя"
		h.words(label,p+Vector2(28,391),22,WARM,h.BODY,0.)
	if c.group[id]!=4:
		for i in 3:
			var n:int=[1,5,10][i]
			_chip(h,"craft_qty:"+str(n),"×"+str(n),p+Vector2(422+117*i,390),106,c.batch==n,54.)
	else:h.words("Работает из рюкзака",p+Vector2(690,390),20,JADE,h.BODY,1.)

func _actions(h,c,p:Vector2,plan:Dictionary):
	var id:String=c.selected
	var note:String=c.message
	var ink:Color=RED if c.bad else JADE
	if note=="":
		ink=DIM
		note="Нажми на компонент, чтобы узнать, где его найти."
		if not c.chain:note="Нажми на заготовку, чтобы открыть её рецепт."
		elif not plan.parts.is_empty():note="Недостающие заготовки будут сделаны из указанного сырья."
		if plan.error!="":
			note=plan.error
			ink=RED
	var lines:Array=_lines(note,h.BODY,522,20)
	for i in lines.size():
		_fit(h,lines[i],p.x+43,p.y+658+(i-(lines.size()-1)*.5)*25.,522,ink,h.BODY,20,0.)
	if c.group[id]<4 and c.stock(id)>0:
		h.button("craft_use","Использовать",p+Vector2(714,658),245,false,65)
	elif not c.stack.is_empty():
		h.button("craft_exit","В рюкзак" if c.parent=="bag" else "К игре",p+Vector2(714,658),245,false,65)
	elif c.unlocked.has(id):
		h.words("Уже создано",p+Vector2(714,658),19,JADE)
	if plan.error=="":
		h.button("craft_make","Создать  ×%d"%plan.amount,p+Vector2(1053,658),369,true,67)
	else:
		var label:="Уже в рюкзаке" if c.group[id]==4 and c.stock(id)>0 else "Нет материалов"
		_plate(h,Rect2(p+Vector2(868,625),Vector2(369,66)),Color(EDGE,.52),SLATE)
		h.words(label,p+Vector2(1053,658),23,DIM)

func paint(h,c):
	var p:Vector2=h.size*.5-Vector2(640,360)
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color(BACK,.91))
	var main:=Rect2(p+Vector2(16,8),Vector2(1248,704))
	h.draw_leather(main,.07)
	h.rim(main,13,h.BRASS,Color("473b2b"))
	var label:="К рецепту" if not c.stack.is_empty() else ("В рюкзак" if c.parent=="bag" else "Назад")
	h.button("craft_back",label,p+Vector2(159,57),239)
	h.words("Походное ремесло",p+Vector2(640,42),45,h.IVORY,h.TITLE)
	h.words("Освоено рецептов   %d / %d"%[c.unlocked.size(),c.recipes.size()],p+Vector2(640,78),18,h.GOLD)
	_chip(h,"craft_filter","Только доступные",p+Vector2(1100,57),276,c.only_ready,61.)
	for n in c.P.GROUPS.size():
		_chip(h,"craft_group:"+str(n),c.P.GROUPS[n],p+Vector2(135+202*n,135),192,n==c.group[c.selected],61.)
	_list(h,c,p+Vector2(39,183))
	var plan:Dictionary=c.plan(c.selected,c.batch,c.chain)
	_detail(h,c,p+Vector2(500,183),plan)
	_actions(h,c,p,plan)
