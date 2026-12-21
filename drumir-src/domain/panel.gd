extends "res://wild/tales/panel.gd"
const JADE:=Color("89e1ca")
const RED:=Color("ffad89")
const PALE:=Color("ded5c4")
const INSET:=Color("101c23")
const COLORS:=[Color("7bd1cf"),Color("f0b570"),Color("baca82"),Color("deb77b"),Color("d69fb3"),Color("8fbde2")]

func _box(h,b:Rect2,tint:=JADE):
	h.draw_colored_polygon(h.bevel(b,10),INSET.lerp(tint,.055))
	h.rim(b,10,tint.darkened(.28),tint.darkened(.72))
	h.rim(b.grow(-5),7,Color(tint,.18),Color(tint,.08))

func _badge(h,p:Vector2,n:int):
	var col:Color=COLORS[n]
	h.draw_circle(p,43,Color("0c161e"))
	h.draw_arc(p,40,-2.84,2.84,50,col.darkened(.43),2.,true)
	h.draw_arc(p,35,.42,4.69,36,Color(col,.28),1.5,true)
	h.gem(p+Vector2.LEFT*40,4,col)
	match n:
		0:
			for a in [Vector2(-13,-9),Vector2(-5,-16),Vector2(5,-16),Vector2(13,-9)]:
				h.draw_circle(p+a,4.1,col,true,-1,true)
			h.draw_circle(p+Vector2(0,6),10,col)
			for s in [-1,1]:h.draw_circle(p+Vector2(7*s,11),7,col)
		1:
			for s in [-1,1]:
				h.draw_polyline(PackedVector2Array([p+Vector2(9*s,2),p+Vector2(19*s,-6),p+Vector2(23*s,-20),p+Vector2(11*s,-12),p+Vector2(6*s,-12)]),col,3.,true)
			h.draw_circle(p,13,col)
			h.draw_rect(Rect2(p-Vector2(7,0),Vector2(14,19)),col)
			for s in [-1,1]:h.draw_circle(p+Vector2(s*6,1),4,INSET)
		2:
			for i in 5:
				var x:float=i*8-16
				h.draw_line(p+Vector2(x*.81,-16),p+Vector2(x,-4),col if i%2==0 else col.darkened(.43),8.)
				h.draw_circle(p+Vector2(x,-4),4.1,col if i%2==0 else col.darkened(.43))
			for s in [-1,1]:h.draw_line(p+Vector2(s*15,0),p+Vector2(s*15,14),col,3.)
			h.draw_rect(Rect2(p+Vector2(-19,11),Vector2(38,6)),col)
		3:
			for s in [-1,0,1]:
				var q:=p+Vector2(14*s,-14 if s==0 else -7)
				h.draw_rect(Rect2(q-Vector2(6,0),Vector2(12,31 if s==0 else 24)),col)
				for v in [-4,0,4]:h.draw_line(q+Vector2(v,-4),q+Vector2(v,1),col,2.)
				h.draw_line(q+Vector2.UP*-3,q+Vector2.DOWN*8,INSET,2.)
			h.draw_circle(p+Vector2.DOWN*11,4,INSET)
			h.draw_rect(Rect2(p+Vector2(-4,11),Vector2(8,7)),INSET)
		4:
			h.draw_line(p+Vector2.UP*18,p+Vector2.DOWN*19,col,3.)
			h.draw_line(p+Vector2(-18,-10),p+Vector2(18,-10),col,3.)
			h.gem(p+Vector2.UP*16,5,col)
			for s in [-1,1]:
				var q:=p+Vector2(14*s,-10)
				for v in [-1,1]:h.draw_line(q,q+Vector2(v*8,16),col,1.7,true)
				h.draw_arc(q+Vector2.DOWN*14,8,0,PI,14,col,3.,true)
		5:
			for s in [-1,1]:
				h.draw_arc(p,22,PI+.2,TAU-.2,24,col,3.,true)
				h.draw_line(p+Vector2(20*s,6),p+Vector2(9*s,6),col,3.)
			h.draw_line(p+Vector2.DOWN*5,p+Vector2(10,-12),col,3.)
			h.draw_circle(p+Vector2.DOWN*5,5,col)
			h.draw_line(p+Vector2(-14,15),p+Vector2(14,15),col,2.)

func _adventure(d,h,o:Vector2):
	var g=d.g
	var s=g.stable
	var area:int=d.here()
	var records:=[
		["adv_pet","Охота и промыслы","Приручение, рыбалка, трофеи"],
		["adv_boss","Мировые боссы",g.dangers.brief()],
		["adv_market","Местная лавка",g.life.shop.title(g)],
		["adv_keep","Мой замок",d.label(d.home)+" · %d серебра"%d.cash if d.home>=0 else "Выбрать место для замка"],
		["adv_law","Закон и тени","Розыск · штраф %d"%d.fine() if d.fine()>0 else ("Везёшь реликвию" if d.loot>=0 else "Кражи, скупщик и штрафы")],
		["adv_ride","Темп · "+s.MODES[s.pace_mode],"Вне боя · %d%% · нажми для смены"%roundi(s.SCALES[s.pace_mode]*100.)]]
	for i in records.size():
		var a:Array=records[i]
		var b:=Rect2(o+Vector2((i%2)*616,92+int(i/2)*166),Vector2(598,149))
		h.zones[a[0]]=b
		var c:Color=COLORS[i]
		_box(h,b,c)
		var p:=b.get_center()
		_badge(h,p+Vector2(-222,0),i)
		_fit(h,a[1],p.x-152,p.y-18,388,h.IVORY,h.TITLE,34,0.)
		_fit(h,a[2],p.x-152,p.y+23,388,c,h.BODY,21,0.)
		h.words("›",p+Vector2(253,-3),43,c)
	if d.msg=="":
		h.button("region_open","Подземелья",o+Vector2(105,630),210,false,62)
		h.button("folio_open","Города из книг",o+Vector2(352,630),250,false,62)
		h.button("legends_open","Легенды",o+Vector2(594,630),200,false,62)
		h.button("atlas15_open","Хроники",o+Vector2(850,630),271,true,62)

func _keep(d,h,o:Vector2):
	var owned:bool=d.home>=0
	var x:=o+Vector2(0,94)
	_box(h,Rect2(x,Vector2(466,495)),h.GOLD)
	_box(h,Rect2(x+Vector2(485,0),Vector2(729,495)),JADE)
	_badge(h,x+Vector2(64,65),3)
	_fit(h,d.label(d.home if owned else d.here()),x.x+123,x.y+48,322,h.IVORY,h.TITLE,32,0.)
	h.words("Личное владение" if owned else "Место для замка",x+Vector2(123,84),19,h.GOLD,h.BODY,0)
	if owned:
		h.words("Казна   ·   %d / 160"%d.cash,x+Vector2(32,149),23,h.IVORY,h.BODY,0.)
		h.words("Руда   ·   %d / 24"%d.ore,x+Vector2(32,187),23,h.IVORY,h.BODY,0.)
		_fit(h,"Через %d с   +%d серебра и %d руды"%[ceili(d.TURN-d.age),d.yield_silver(),d.ranks[2]],x.x+32,x.y+235,410,JADE,h.BODY,20,0.)
		h.draw_rect(Rect2(x+Vector2(32,261),Vector2(402,5)),h.INK)
		h.draw_rect(Rect2(x+Vector2(32,261),Vector2(402*d.age/d.TURN,5)),JADE)
		h.button("adv_take","Забрать из казны",x+Vector2(233,314),396,false,55)
		h.button("adv_visit","Во двор замка",x+Vector2(233,381),396,true,56)
		h.button("adv_defend","К бою!" if d.confirm=="defend" else "Оборонять замок",x+Vector2(233,448),396,false,54)
	else:
		_paragraph(h,"Построй замок в любом поселении. Владения останутся за твоим героем, даже если город перейдёт к другому клану.",x+Vector2(35,144),399,151)
		_paragraph(h,"В замке можно собирать доход, улучшать постройки и держать оборону вместе с гарнизоном.",x+Vector2(35,313),399,146)
	var p:=x+Vector2(519,39)
	for i in 3:
		var b:=Rect2(p+Vector2(0,i*68),Vector2(661,59))
		h.zones["adv_w%d"%i]=b
		h.draw_rect(b,Color("30534d") if i==d.choice else Color("182a31"))
		h.words(d.WINGS[i],b.position+Vector2(18,28),23,h.IVORY,h.BODY,0.)
		for k in 3:h.gem(b.position+Vector2(546+k*33,30),10,h.GOLD if d.ranks[i]>k else Color("59675f"))
	_paragraph(h,d.HELP[d.choice],p+Vector2(4,212),657,93)
	var c:Array=d.cost()
	if not owned or d.ranks[d.choice]<3:
		_fit(h,"Серебро %d/%d    Дерево %d/%d    Руда %d/%d"%[d.g.town.data.silver,c[0],d.g.gear.stock(1),c[1],d.g.gear.stock(0),c[2]],p.x+331,p.y+332,657,JADE if d._funds(c[0],c[1],c[2]) else RED,h.BODY,22)
		h.button("adv_build",("Улучшить" if owned else ("Подписать грамоту" if d.confirm=="build" else "Основать замок")),p+Vector2(331,401),510,true,63)
	else:h.words("Высшая ступень",p+Vector2(331,389),34,h.GOLD,h.TITLE)
	if d.msg=="":_fit(h,"Управление доступно в родном поселении. Во двор можно попасть из любого города." if owned else "Сначала дойди до города, в котором хочешь построить замок.",o.x+8,o.y+630,937,PALE,h.BODY,20,0.)

func _law(d,h,o:Vector2):
	var i:int=d.here()
	var x:=o+Vector2(0,94)
	_box(h,Rect2(x,Vector2(570,495)),JADE)
	_box(h,Rect2(x+Vector2(585,0),Vector2(629,495)),h.GOLD)
	var a:=x+Vector2(285,0)
	var b:=x+Vector2(900,0)
	if d.pick>=0:
		var p:=a+Vector2.DOWN*238
		h.draw_circle(p,172,Color("101618"))
		for k in 48:
			var u:=Vector2.from_angle(k*TAU/48.)
			h.draw_line(p+u*(139 if k%4==0 else 151),p+u*165,h.BRASS,3.,true)
		h.draw_arc(p,132,0,TAU,90,h.BRASS,3.,true)
		h.draw_arc(p,132,d.centre-d.hit_zone(),d.centre+d.hit_zone(),44,JADE,19.,true)
		h.draw_line(p,p+Vector2.from_angle(d.needle)*153,h.HIGHLIGHT,6.,true)
		h.gem(p,17,h.GOLD)
		h.words("Засов  %d / 3"%(d.pick+1),a+Vector2.DOWN*447,29,h.IVORY,h.TITLE)
		h.words("Городская реликвия",b+Vector2.DOWN*77,39,h.GOLD,h.TITLE)
		_paragraph(h,"Нажми кнопку, когда стрелка войдёт в зелёный сектор. Открой три засова подряд. При промахе или уходе стража объявит розыск.",b+Vector2(-254,149),508,168)
		h.button("law_pick","Сдвинуть засов",b+Vector2.DOWN*398,501,true,80)
		return
	h.words("Городская стража",a+Vector2.DOWN*54,36,h.IVORY,h.TITLE)
	var n:int=d.surcharge(i)/10
	for k in 3:h.gem(a+Vector2((k-1)*48,113),15,RED if k<n else Color("42565c"))
	h.words("Розыск %d / 3   ·   +%d%% к цене"%( [n,n*10]) if n else "Претензий нет",a+Vector2.DOWN*168,23,RED if n else JADE)
	var law:="Каждая ступень спадает за 2 минуты вне боя. Поручение с доски или победа в осаде здесь снимает одну ступень."
	if n>=2:law="Стража перекрыла путь в замок и к караванам. Погаси штраф или снизь розыск до первой ступени."
	_paragraph(h,law,a+Vector2(-242,210),484,128)
	if n:
		h.words("До снятия розыска   ·   %d с"%ceili(d.heat[i]),a+Vector2.DOWN*371,19,PALE)
		h.button("law_pay","Уплатить штраф · %d"%d.fine(),a+Vector2.DOWN*436,474,true,62)
	else:h.words("Штрафов нет",a+Vector2.DOWN*413,29,h.GOLD,h.TITLE)
	h.words("Тёмные дела",b+Vector2.DOWN*54,36,h.IVORY,h.TITLE)
	h.words("8 серебра, припасы и ступень розыска",b+Vector2.DOWN*106,20,PALE)
	h.button("law_lift","Подтвердить кражу" if d.confirm=="law_lift" else "Стащить кошель",b+Vector2.DOWN*162,520,false,59)
	h.words("Три засова   ·   опасность при промахе",b+Vector2.DOWN*225,20,PALE)
	h.button("law_chest","Начать взлом" if d.confirm=="law_chest" else "Вскрыть ларец",b+Vector2.DOWN*280,520,false,59)
	if d.loot>=0:
		_fit(h,"Реликвия · "+d.label(d.loot),b.x,b.y+352,526,h.GOLD,h.BODY,21)
		h.button("law_fence","Продать скупщику · %d"%d.value(),b+Vector2.DOWN*421,520,false,59)
	else:
		_paragraph(h,"Скупщик примет украденную реликвию только в другом городе.",b+Vector2(-258,357),515,78)
	if d.msg=="":
		var line:="Чужую реликвию можно продать за серебро. В каждом городе свой розыск."
		if d.waits[i]>0:line="До следующей попытки здесь   ·   %d с"%ceili(d.waits[i])
		elif not d.near_city():line="Для этих действий нужно находиться в поселении."
		_fit(h,line,o.x+8,o.y+630,930,PALE,h.BODY,20,0.)

func draw(d,h):
	var g=d.g
	var o:Vector2=((h.size-Vector2(1216,676))*.5).round()
	h.grad(Rect2(Vector2.ZERO,h.size),Color("101c23fa"),Color("090f15fc"),true)
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	var heading:String={"adventure":"Приключения","keep":"Мой замок","justice":"Закон и тени"}[g.page]
	h.words(heading,o+Vector2(7,38),49,h.IVORY,h.TITLE,0)
	if g.page=="adventure":h.button("heirs","Наследие",o+Vector2(435,40),224,true,62)
	_fit(h,d.label(d.here()),o.x+765,o.y+41,399,JADE,h.BODY,23)
	_fit(h,"%d серебра"%g.town.data.silver,o.x+1209,o.y+41,219,h.GOLD,h.BODY,23,1.)
	match g.page:
		"adventure":_adventure(d,h,o)
		"keep":_keep(d,h,o)
		"justice":_law(d,h,o)
	if d.msg!="":_fit(h,d.msg,o.x+8,o.y+630,932,RED if d.caution else JADE,h.BODY,20,0.)
	h.button("adv_back","Назад" if d.pick<0 else "Уйти",o+Vector2(1106,630),210,false,61)
