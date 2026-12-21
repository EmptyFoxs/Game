extends "res://wild/tales/panel.gd"

const JADE=Color("82ddce")
const WOOD=Color("24201d")
const SLATE=Color("101c23")
const CREAM=Color("ffdfaa")

func _plate(h,b:Rect2,fill:Color,edge:Color):
	h.draw_colored_polygon(h.bevel(b,6),fill)
	h.rim(b,6,edge,edge.darkened(.44))

func emblem(h,p:Vector2):
	h.draw_arc(p+Vector2.UP*10,6,PI,TAU,14,h.GOLD,3.,true)
	_plate(h,Rect2(p-Vector2(17,4),Vector2(34,17)),Color("673c25"),Color("bb8952"))
	_plate(h,Rect2(p-Vector2(14,12),Vector2(28,27)),Color("90522b"),Color("f8c685"))
	h.draw_line(p+Vector2(-12,-1),p+Vector2(12,-1),h.HIGHLIGHT,1.5,true)
	h.draw_rect(Rect2(p-Vector2(3,3),Vector2(6,7)),h.HIGHLIGHT)
	h.draw_line(p+Vector2(-7,9),p+Vector2(7,9),Color("e5ab64"),2.,true)

func shortcut(h):
	var g=h.game
	var p:Vector2=Vector2(h.size.x-234,51)
	var w:=123.
	if g.in_city:
		p=Vector2(h.size.x-625,52)
		w=177.
	elif g.wild.active:
		p=Vector2(h.size.x-96,139)
		w=154.
	elif g.locals.active and not g.siege.active:
		p=Vector2(h.size.x-131,206)
		w=212.
	var box:=Rect2(p-Vector2(w*.5,29),Vector2(w,58))
	h.zones["bag_open"]=box
	_plate(h,box,Color("221c16f0"),h.GOLD)
	h.rim(box.grow(-4),6,Color("73512e"),Color("362317"))
	emblem(h,p+Vector2(-44,0))
	h.words("Рюкзак",p+Vector2(20,0),18 if w<140 else 21,CREAM)
	if g.bag.belt=="":return
	var id:String=g.bag.belt
	if g.crafting.stock(id)<=0:return
	var spot:=Vector2(h.size.x-84,h.size.y-101)
	if g.in_city:spot=p+Vector2(132,0)
	elif g.paths.can_fight():spot=g.touchpad.belt(h)
	_plate(h,Rect2(spot-Vector2(37,34),Vector2(74,68)),Color("0a141bee"),JADE)
	h.zones["belt_use"]=Rect2(spot-Vector2(37,34),Vector2(74,68))
	g.crafting.icon(h,id,spot,21.)
	h.words(str(g.crafting.stock(id)),spot+Vector2(24,18),17,h.IVORY)
	if g.bag.lock>0.:h.words("%.1f"%g.bag.lock,spot,20,h.IVORY)

func _label(h,s:String,p:Vector2,w:float,px:int,color:Color):
	while px>14 and h.BODY.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>w:px-=1
	if h.BODY.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>w:
		while s.length() and h.BODY.get_string_size(s+"…",HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>w:s=s.left(-1)
		s+="…"
	h.words(s,p,px,color)

func _kit(h):
	var g=h.game
	if g.arena14.active or g.hunts14.active:return
	var skills=g.paths
	var pad=g.touchpad
	var rect:Rect2=pad.tab(h)
	var p:Vector2=rect.get_center()
	var active:bool=skills.selected>=0
	var locked:bool=active and skills.swap_lock>0.
	var shade:Color=Color("ffb77e") if locked else JADE
	var held:bool=pad.pointer!=-20
	h.zones["kit_toggle"]=rect
	_plate(h,rect,Color("143139f5") if held else Color("08141ef2"),shade.darkened(.32))
	var mark:=p+Vector2(-74,0)
	h.draw_circle(mark,18.,h.INK)
	for k in [0.,PI]:
		h.draw_arc(mark,16.,k-1.15,k+1.1,18,shade,2.2,true)
		var arrow:=mark+Vector2.from_angle(k+1.1)*16.
		h.draw_colored_polygon(PackedVector2Array([arrow+Vector2(-4,2).rotated(k),arrow+Vector2(2,-5).rotated(k),arrow+Vector2(6,3).rotated(k)]),shade)
	var index:int=skills.kit[skills.selected] if active else 0
	h.words(["I","II"][index] if active else "+",mark,16,shade)
	_label(h,skills.kit_name(),p+Vector2(19,-11),146.,19,h.IVORY)
	var hint:String=(("Смена · " if h.touch else "Z · ")+skills.kit_name(1-index)) if active else "Открыть умения"
	if locked:hint=("Смена через %.1f с"%(ceilf(skills.swap_lock*10.)*.1)).replace(".",",")
	if held:
		hint="Настроить"
		h.draw_rect(Rect2(rect.position+Vector2(7,rect.size.y-5),Vector2((rect.size.x-14.)*pad.elapsed/pad.HOLD,3)),shade)
	_label(h,hint,p+Vector2(19,12),149.,15,shade)

func slots(h):
	var g=h.game
	var skills=g.paths
	if not skills.can_fight():return
	_kit(h)
	var pad=g.touchpad
	for i in 4:
		if not skills.equipped(i):continue
		var p:Vector2=pad.skill(h,i)
		var hue:Color=skills.skill_tint(i)
		var cd:float=skills.cd[i]
		var cost:int=skills.cost(i)
		var r:float=35.*(pad.scale if h.touch else 1.)
		var rect:=Rect2(p-Vector2(46,45),Vector2(92,90 if pad.minimal else 113))
		h.zones["mastery"+str(i)]=rect
		skills.medallion(h,p,r,skills.skill_id(i),hue)
		if cd>0. or g.mana<cost:
			h.draw_circle(p,r,Color("0b121ad1"))
			if cd>0:
				h.draw_arc(p,r,-PI*.5,-PI*.5+TAU*(1.-cd/maxf(.1,skills.delay(i))),36,hue,3.,true)
				h.words("%.1f"%cd if cd<2. else str(ceili(cd)),p,23)
			else:h.words("Мана",p,16,h.BLUE)
		if not h.touch or not pad.minimal:
			var key:=p+Vector2(-.72*r,-.72*r)
			if h.touch:
				var left:=key-Vector2(8.,0)
				h.draw_colored_polygon(h.bevel(Rect2(key-Vector2(16,12),Vector2(33,24)),6),Color("091729f5"))
				h.draw_colored_polygon(PackedVector2Array([left+Vector2.UP*7,left+Vector2(-4,0),left+Vector2(4,0)]),h.BLUE)
				h.draw_circle(left,4.,h.BLUE)
				h.words(str(cost),key+Vector2(5,0),15,h.BLUE)
			else:
				h.draw_circle(key,14,Color("0b1720"))
				h.words(str(i+1),key,15,h.BLUE)
		if not pad.minimal:
			var tag:=p+Vector2(0,51.)
			var name:String=skills.skill_name(i)
			h.draw_colored_polygon(h.bevel(Rect2(tag-Vector2(47,15),Vector2(94,32)),4),Color("071316ec"))
			if name.contains(" ") and h.BODY.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x>94.:
				_label(h,name.get_slice(" ",0),tag+Vector2.UP*7.,92.,14,h.IVORY)
				_label(h,name.split(" ",true,1)[1],tag+Vector2.DOWN*7.,92.,14,h.IVORY)
			else:
				_label(h,name,tag,92.,16,h.IVORY)

func _icon(b,h,it:Dictionary,p:Vector2):
	var c:Color=it.color
	match it.kind:
		"parcel":
			b.g.crafting.art.draw(h,p,24,5,0,c)
			h.gem(p+Vector2(10,10),8,Color("982c26"))
			h.gem(p+Vector2(10,10),4,h.GOLD)
		"raw":b.skin._resource(h,p,it.id)
		"heal":h.medallion(p,22,4,h.GOLD)
		"piece","relic":b.skin._symbol(h,p,it.slot,c,1.,b.g.build.job)
		"stock":
			h.gem(p,21,c.darkened(.48))
			h.gem(p,15,c)
			h.gem(p,9,SLATE)
			h.words(["С","П","Р"][it.id],p,16,h.HIGHLIGHT)
		"craft":b.g.crafting.icon(h,it.id,p,22.)

func _compare(b,h,entry:Dictionary,p:Vector2):
	var data:Dictionary=b.compare(entry)
	var c:Color=entry.color
	var title:Vector2=p+Vector2(-137,46)
	h.draw_circle(title,34.,Color(c,.13))
	h.draw_circle(title,34.,Color(c,.62),false,1.5,true)
	_icon(b,h,entry,title)
	_fit(h,entry.title,p.x+42,p.y+33,320,h.HIGHLIGHT,h.TITLE,29)
	_fit(h,entry.category,p.x+42,p.y+65,315,c,h.BODY,18)
	_fit(h,"Сейчас  ·  "+data.original,p.x,p.y+106,410,h.IVORY,h.BODY,18)
	h.linework(p+Vector2(0,129),152)
	var tags:=["Бонусы","Сейчас","Снять" if entry.worn else "Надеть","Разница"]
	for i in 4:h.words(tags[i],p+Vector2([-199,-23,70,163][i],154),17,h.GOLD,h.BODY,0. if i==0 else .5)
	for i in 5:
		var y:=p.y+191+i*36
		if i%2==0:h.draw_rect(Rect2(p.x-211,y-16,422,32),Color("08131b"))
		var caption:String="Ход судна" if i==4 else b.g.gear.LABELS[i]
		var suffix:="" if i==2 else "%"
		var delta:int=data.after[i]-data.before[i]
		var tint:=JADE if delta>0 else (Color("ffa08d") if delta<0 else Color("99a6ac"))
		h.words(caption,Vector2(p.x-199,y),18,h.IVORY,h.BODY,0.)
		h.words(str(data.before[i])+suffix,Vector2(p.x-23,y),18,h.IVORY)
		h.words(str(data.after[i])+suffix,Vector2(p.x+70,y),18,tint)
		h.words(("+" if delta>0 else "")+str(delta)+suffix if delta else "—",Vector2(p.x+163,y),18,tint)
	if data.line<0:
		h.words("Учтены бонусы всех надетых вещей",p+Vector2(0,387),17,JADE)
	else:
		var line:int=data.line
		var color:Color=JADE if data.changed>0 else Color("ffa08d")
		var prefix:="Откроется" if data.changed>0 else "Исчезнет"
		_fit(h,prefix+" дар комплекта «"+b.g.gear.LINES[line]+"»",p.x,p.y+366,414,color,h.BODY,17)
		var rows:=_lines(b.g.relics.GIFTS[line],h.BODY,413,16)
		for i in rows.size():h.words(rows[i],p+Vector2(0,389+19*i),16,h.IVORY)
	h.button("bag_use","Снять" if entry.worn else "Надеть",p+Vector2(0,460),345,true,62)

func _detail(b,h,entry:Dictionary,p:Vector2):
	if entry.kind=="piece":
		_compare(b,h,entry,p)
		return
	var c:Color=entry.color
	h.draw_circle(p+Vector2(0,61),43.,Color(c,.1))
	h.draw_arc(p+Vector2(0,61),39,0.,TAU,50,c,1.8,true)
	_icon(b,h,entry,p+Vector2(0,61))
	_fit(h,entry.title,p.x,p.y+137,416,h.HIGHLIGHT,h.TITLE,33)
	var subtitle:String=entry.category+"   ·   "+("Надето" if entry.get("worn",false) else str(entry.count)+" шт.")
	_fit(h,subtitle,p.x,p.y+175,418,c,h.BODY,19)
	h.linework(p+Vector2(0,201),152)
	var rows:=_lines(entry.description,h.BODY,408,20)
	var px:=20
	while rows.size()>5 and px>16:
		px-=1
		rows=_lines(entry.description,h.BODY,408,px)
	for j in rows.size():h.words(rows[j],p+Vector2(0,231+j*(px+5)),px,h.IVORY)
	var caption:="К рецептам"
	match entry.kind:
		"parcel":
			caption="Подтвердить" if b.opening==entry.id else "Вскрыть груз"
			h.button("bag_buyer","Покупатель на карте",p+Vector2(0,389),305,false,51)
		"heal":caption="Выпить зелье"
		"relic":caption="Снять" if entry.worn else "Надеть"
		"craft":
			caption="Использовать" if entry.usable else "Показать рецепт"
			if entry.usable:h.button("bag_pin","Снять с пояса" if b.belt==entry.id else "На пояс",p+Vector2(0,389),305,false,51)
	h.button("bag_use",caption,p+Vector2(0,460),345,true,62)

func draw(b,h):
	var g=b.g
	var p:Vector2=(h.size-Vector2(1220,690))*.5
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("03080cd9"))
	var entries:Array=b.list_items()
	_plate(h,Rect2(p,Vector2(1220,690)),Color("0c151bf9"),h.GOLD)
	h.draw_leather(Rect2(p+Vector2(7,7),Vector2(1206,676)),.05)
	emblem(h,p+Vector2(42,51))
	h.words("Рюкзак",p+Vector2(77,49),44,h.IVORY,h.TITLE,0)
	_fit(h,"%d серебра"%g.town.data.silver,p.x+292,p.y+54,160,h.GOLD,h.BODY,19)
	h.button("bag_craft","Ремесло",p+Vector2(484,51),194,true,57)
	h.button("bag_equip","Снаряжение",p+Vector2(696,51),200,false,57)
	h.button("bag_paths","Умения",p+Vector2(905,51),193,false,57)
	h.button("bag_back","Назад",p+Vector2(1109,51),167,false,57)
	var area:=Rect2(p+Vector2(737,101),Vector2(458,509))
	_plate(h,area,SLATE,Color("736246"))
	for i in 4:
		var tab:=Rect2(p+Vector2(26+i*174,101),Vector2(164,55))
		var active:bool=b.category==i
		_plate(h,tab,Color("214342") if active else WOOD,JADE if active else Color("695741"))
		h.words(b.TAGS[i],tab.get_center(),20,JADE if active else h.IVORY)
		h.zones["bag_tab"+str(i)]=tab
	var page:=floori(float(b.selected)/b.PAGE)
	var pages:=maxi(1,ceili(float(entries.size())/b.PAGE))
	for i in b.PAGE:
		var k:int=page*b.PAGE+i
		var box:=Rect2(p+Vector2(26+(i%4)*174,170+floori(i/4.)*122),Vector2(164,111))
		if k>=entries.size():
			_plate(h,box,Color("0a131a82"),Color("293235"))
			h.gem(box.get_center(),3,Color("3a4242"))
			continue
		var it:Dictionary=entries[k]
		var c:Color=it.color
		var picked:bool=b.selected==k
		_plate(h,box,SLATE.lerp(c,.23 if picked else .05),h.HIGHLIGHT if picked else Color(c,.56))
		if picked:h.rim(box.grow(-4),7,Color(c,.67),Color(c,.23))
		h.zones["bag_item"+str(k)]=box
		var center:=box.get_center()
		_icon(b,h,it,center+Vector2(0,-14))
		var short_name:String=it.title
		if it.get("worn",false) or (it.kind=="craft" and it.id==b.belt):
			h.gem(center+Vector2(-61,-35),8,JADE)
			h.gem(center+Vector2(-61,-35),4,h.INK)
		if it.kind not in ["relic","piece"]:_fit(h,str(it.count),center.x+51,center.y-32,49,CREAM,h.BODY,18)
		var parts:=_lines(short_name,h.BODY,148.,17)
		if parts.size()==2:
			for j in 2:h.words(parts[j],center+Vector2(0,20+j*19),17,h.IVORY)
		else:_fit(h,short_name,center.x,center.y+30,152,h.IVORY,h.BODY,18)
	if entries.is_empty():
		h.words("Здесь пока пусто",p+Vector2(966,283),33,h.IVORY,h.TITLE)
		h.words("Загляни в мастерскую",p+Vector2(966,333),22,JADE)
		h.button("bag_equip_empty","К верстаку",p+Vector2(966,453),291,true)
	else:_detail(b,h,entries[b.selected],area.position+Vector2(229,0))
	if page>0:h.button("bag_prev","‹    Назад",p+Vector2(123,574),190,false,54)
	if page<pages-1:h.button("bag_next","Далее    ›",p+Vector2(618,574),190,false,54)
	h.words("Всего  %d    ·    %d / %d"%[entries.size(),page+1,pages],p+Vector2(367,574),18,h.IVORY)
	var effects:Array=g.crafting.effects()
	var hint:String=b.message
	if hint=="" and effects.size():hint="   ·   ".join(effects.slice(0,3))
	if hint=="":hint="Бирюзовый ромб отмечает надетые вещи и предмет на поясе."
	_fit(h,hint,p.x+610,p.y+647,1146,JADE,h.BODY,20)
