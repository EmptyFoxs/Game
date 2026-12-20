extends RefCounted

const Friend=preload("res://frontier/companions.gd")
const Party=preload("res://frontier/party.gd")
const JADE:=Color("94efcc")
const BLUE:=Color("8fdcea")
const PAPER:=Color("f1dfc5")
const GREY:=Color("baa997")
const NIGHT:=Color("0e141a")
var view:SubViewport
var model

func close():
	if is_instance_valid(view):view.queue_free()
	view=null
	model=null

func preview(f):
	close()
	if f.tab==1 or DisplayServer.get_name()=="headless":return
	view=SubViewport.new()
	view.size=Vector2i(670,492)
	view.transparent_bg=true
	view.world_3d=World3D.new()
	view.msaa_3d=Viewport.MSAA_2X
	view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	view.process_mode=Node.PROCESS_MODE_ALWAYS
	f.g.add_child(view)
	var env:=Environment.new()
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("d9e6ff")
	env.ambient_light_energy=.8
	view.world_3d.environment=env
	for j in 2:
		var sun:=DirectionalLight3D.new()
		view.add_child(sun)
		sun.rotation=Vector3(-.59,2.19 if j==0 else -.72,0.)
		sun.light_color=Color("ffe8bb") if j==0 else Color("72d8ff")
		sun.light_energy=1.95
	model=Friend.new()
	var id:int=f.chosen
	model.make(view,id)
	var camera:=Camera3D.new()
	view.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=[1.52,1.73,2.20,1.46,1.38,1.61,3.02,2.76,2.76][id]
	var pivot:=Vector3(0,[.465,.537,.784,.48,.30,1.52,1.19,1.07,1.07][id],0.)
	camera.position=pivot+Vector3(3.5 if id<6 else 1.96,1.68 if id!=4 else 2.62,-4.)
	camera.look_at(pivot)
	view.render_target_update_mode=SubViewport.UPDATE_ONCE

func _fit(h,text:String,p:Vector2,width:float,size:int,color:Color,font=null,align:=.5):
	if font==null:font=h.BODY
	while size>15 and font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width:size-=1
	h.words(text,p,size,color,font,align)

func _frame(h,b:Rect2,accent:Color):
	h.draw_leather(b,.08)
	h.grad(b,Color(accent,.075),Color("100f1100"),true)
	h.rim(b,11,h.BRASS,Color("54412b"))
	h.rim(b.grow(-5),8,Color(accent,.25),Color(h.BRASS,.23))

func _portrait(h,f,p:Vector2):
	var id:int=f.chosen
	var tint:Color=Friend.TINT[id]
	_frame(h,Rect2(p,Vector2(456,478)),tint)
	var c:=p+Vector2(228,235)
	for i in range(10,0,-1):h.draw_circle(c,17.*i,Color(tint,.024))
	for z in 32:
		var a:=Vector2.from_angle(z*TAU/32.)
		var r:=9. if z%4==0 else 3.
		h.draw_line(c+a*144.,c+a*(144.+r),Color(tint,.57),1.5,true)
	h.draw_arc(c,141.,0,TAU,90,Color(tint,.24),1.5,true)
	h.draw_arc(c,151.,-.53,1.34,36,Color(tint,.7),1.25,true)
	h.draw_arc(c,151.,PI-.53,PI+1.34,36,Color(tint,.7),1.25,true)
	if is_instance_valid(view):h.draw_texture_rect(view.get_texture(),Rect2(c-Vector2(218,160),Vector2(436,320)),false)
	h.words(Party.NAMES[id],p+Vector2(228,42),42,h.IVORY,h.TITLE)
	h.words(Party.TYPES[id],p+Vector2(228,82),21,tint)
	var xp:int=f.party.xp[id]
	var rank:int=f.party.rank(id)
	for n in 5:
		var v:=p+Vector2(166+31*n,403)
		h.gem(v,10,h.BRASS)
		h.gem(v,7,tint if n<rank else NIGHT)
	var status:="Ищи на охоте" if id<6 else "Можно нанять"
	if f.tab==0 and f.rescued:status="Спасённый зверь"
	if xp>=0:
		status="Ранг %d"%rank
		if rank<5:status+="   ·   Опыт %d / %d"%[xp,Party.RANK[rank]]
		else:status+="   ·   Высший ранг"
	h.words(status,p+Vector2(228,443),21,h.IVORY)

func _hunt(h,f,p:Vector2):
	_portrait(h,f,p)
	p+=Vector2(474,0)
	var area:int=f.ground()
	var quarry:String=f.QUARRY[f.w.biome(area)]
	var shade:Color=Friend.TINT[f.chosen]
	_frame(h,Rect2(p,Vector2(726,478)),shade)
	_fit(h,f.w.hub_name(area)+"   ·   Ур. "+str(f.w.level(area)),p+Vector2(363,50),654,39,h.HIGHLIGHT,h.TITLE)
	h.linework(p+Vector2(363,95),286)
	if f.ready_to_tame():
		h.words("Подружись со зверем",p+Vector2(363,150),39,JADE,h.TITLE)
		h.words("Доверие  %d / 3"%f.trust,p+Vector2(363,208),24,h.IVORY)
		_fit(h,f.SIGNS[f.signal_id()],p+Vector2(363,270),666,26,PAPER)
		for i in 3:
			h.button("fr_call%d"%i,f.CALLS[i],p+Vector2(138+225*i,370),209,false,75)
		h.words("Готовое угощение   ·   %d"%f.food,p+Vector2(363,438),19,GREY)
	else:
		_fit(h,"Зверь спасён" if f.rescued else "Цель охоты   ·   "+quarry,p+Vector2(363,145),668,31,shade)
		var lines:=["Иди по следу и одолей преследователя.","Подойди к спасённому зверю и заслужи доверие.","За охоту получишь шкуру и корм для приручения."]
		if f.rescued:lines=["Зверь ждёт у метки. Выйди из боя","и подойди вплотную. Смотри, как он себя ведёт.","Три верных действия помогут с ним подружиться."]
		elif f.party.xp[f.chosen]>=0:lines[2]="За повторное спасение зверь получит 5 опыта."
		for j in 3:_fit(h,lines[j],p+Vector2(363,213+j*38),664,23,PAPER)
		var rest:=ceili(f.watch[area]-f.w.travel_time)
		if f.camp<0 and rest>0:
			h.words("Свежие следы через %d с пути"%rest,p+Vector2(363,374),25,h.GOLD)
			h.words("Можно начать охоту в другой области.",p+Vector2(363,418),20,GREY)
		elif f.camp==-1:
			h.button("fr_hunt","Идти по следу",p+Vector2(363,386),380,true,75)
		else:
			h.button("fr_hunt","К зверю" if f.rescued else "К цели",p+Vector2(231,386),317,true,75)
			h.button("fr_cancel","Оставить след",p+Vector2(529,386),237,false,75)

func _party(h,f,p:Vector2):
	var id:int=f.chosen
	_portrait(h,f,p)
	p+=Vector2(474,0)
	_frame(h,Rect2(p,Vector2(726,478)),Friend.TINT[id])
	var ready:bool=f.party.xp[id]>=0
	var picked:bool=id in f.party.slots
	for i in 9:
		var x:=p+Vector2(132+(i%3)*231,55+floori(i/3.)*78)
		var box:=Rect2(x-Vector2(109,33),Vector2(218,66))
		var tint:Color=Friend.TINT[i]
		h.zones["fr_friend%d"%i]=box
		h.grad(box,Color(tint,.29 if i==id else .071),Color(tint,.16 if i==id else .015),true)
		h.rim(box,7,tint if i==id else h.BRASS,tint if i==id else Color("4c3929"))
		h.words(Party.NAMES[i],x-Vector2(0,11),24,h.IVORY)
		var tag:String=Party.TYPES[i]
		if i in f.party.slots:tag="В отряде"
		_fit(h,tag,x+Vector2(0,15),202,17,JADE if i in f.party.slots else (tint if f.party.xp[i]>=0 else GREY))
	h.words("Помощь в бою   ·   каждые %d с"%int(Party.WAIT[id]),p+Vector2(363,283),23,h.GOLD)
	_fit(h,f.party.explain(id),p+Vector2(363,326),679,22,PAPER)
	if ready:
		var feed:bool=id<6 and f.party.rank(id)<5
		h.button("fr_select","В лагерь" if picked else "В отряд",p+Vector2(198 if feed else 363,406),322,not picked,69)
		if feed:h.button("fr_feed","Кормить   ·   +2 опыта",p+Vector2(526,406),309,false,69)
	elif id>=6:h.button("fr_select","Нанять   ·   %d серебра"%Party.COST[id],p+Vector2(363,406),432,true,73)
	else:
		var labels:=[]
		var start:int=f.region()
		for offset in f.w.count():
			var i:int=(offset+start)%f.w.count()
			if f.PETS[i]==id and labels.size()<3:labels.append(f.w.hub_name(i))
		_fit(h,"Охота   ·   "+"  /  ".join(labels),p+Vector2(363,399),667,21,BLUE)
		h.words("В этих областях можно приручить зверя.",p+Vector2(363,435),19,GREY)

func _fish(h,f,p:Vector2):
	var colors:=[Color("87d6eb"),Color("e7a159"),Color("c9aff2"),Color("f18b72"),Color("55b3ce"),Color("c4cb92")]
	var b:=Rect2(p,Vector2(714,478))
	_frame(h,b,BLUE)
	var x:=p+Vector2(357,0)
	h.words("Морская рыбалка",x+Vector2(0,45),40,h.IVORY,h.TITLE)
	if f.w.sail() and f.left()==0:
		h.words("Косяк уплыл. Пора сменить место.",x+Vector2(0,93),22,BLUE)
	elif f.w.sail():
		_fit(h,"Клюёт   ·   "+f.FISH[f.local_fish()]+"    /    В косяке  %d"%f.left(),x+Vector2(0,93),643,22,BLUE)
	else:h.words("Забрасывай удочку с любого судна.",x+Vector2(0,93),22,BLUE)
	var sea:=Rect2(p+Vector2(27,127),Vector2(660,128))
	h.grad(sea,Color("20516b"),Color("0a202c"),true)
	for j in 6:
		for i in 13:
			var v:=sea.position+Vector2(i*49+22+sin(j*1.37+f.cast_time)*13,12+j*20+cos(i*3.7+j+f.cast_time*1.3)*5)
			h.draw_line(v,v+Vector2(16+9*cos(i*1.3+j),-2.),Color(BLUE,.21),1.5,true)
	var bar:=Rect2(p+Vector2(46,222),Vector2(622,20))
	var v:=Vector2(bar.position.x+bar.size.x*(f.hook if f.waiting else .5),bar.position.y-42.)
	if f.waiting:
		h.draw_rect(bar,NIGHT)
		for outer in [true,false]:
			var r:float=bar.size.x*(f.spread() if outer else .075)
			h.draw_rect(Rect2(Vector2(bar.position.x+bar.size.x*f.center-r,bar.position.y),Vector2(r*2.,20)),Color("41bea9") if outer else h.GOLD)
		h.draw_line(v+Vector2(0,12),v+Vector2(0,68),h.IVORY,3.,true)
		h.gem(v+Vector2(0,53),7,h.IVORY)
		h.draw_rect(Rect2(p+Vector2(27,252),Vector2(660.*(1.-clampf(f.cast_time/13.,0.,1.)),4)),JADE)
	h.draw_arc(v,19.,.04*PI,.96*PI,24,BLUE,1.6,true)
	h.draw_arc(v,26.,.03*PI,.97*PI,24,Color(BLUE,.54),1.5,true)
	h.draw_line(v+Vector2(0,-39),v,Color("ffdcad"),3.,true)
	h.draw_circle(v+Vector2(0,-11),12,PAPER)
	h.draw_circle(v+Vector2(0,-16),9,Color("dc552d"))
	if f.waiting:
		h.words("Подсечки   ·   %d из 3"%f.cast_step,x+Vector2(0,290),24,JADE)
		h.button("fr_pull","Подсечь",x+Vector2(0,395),407,true,83)
	else:
		h.words("Попади в полосу трижды. Точность даёт редкий улов.",x+Vector2(0,294),21,PAPER)
		var action:="Забросить" if f.w.sail() else "Идти к воде"
		if f.w.sail() and f.left()==0:action="К другому косяку"
		h.button("fr_cast" if f.left()>0 else "fr_sea",action,x+Vector2(0,396),414,true,80)
	_fit(h,"Золотая середина   ·   тройная награда",x+Vector2(0,328),637,19,h.GOLD)
	p+=Vector2(732,0)
	_frame(h,Rect2(p,Vector2(468,478)),JADE)
	h.words("Улов  ·  %d"%f.fish_total(),p+Vector2(234,41),34,h.HIGHLIGHT,h.TITLE)
	for i in 12:
		var at:=p+Vector2(52,88+i*31)
		var c:Color=h.GOLD if i>=6 else colors[i]
		h.draw_colored_polygon(PackedVector2Array([at+Vector2(-10,0),at+Vector2(-21,-9),at+Vector2(-21,9)]),c)
		for j in 3:h.draw_circle(at+Vector2((j-1)*6,0),8-abs(j-1)*2,c)
		h.draw_circle(at+Vector2(7,-1),2,NIGHT)
		h.words(f.FISH[i],at+Vector2(32,0),20,PAPER if f.catch_count[i]>0 else GREY,h.BODY,0.)
		h.words(str(f.catch_count[i]),at+Vector2(376,0),20,c,h.BODY,1.)

func draw(h,f):
	var o:Vector2=((h.size-Vector2(1200,664))*.5).round()
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("080b11f6"))
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	for i in 3:h.button("fr_tab%d"%i,["Охота","Рыбалка","Отряд"][i],o+Vector2(117+i*246,40),230,f.tab==i,63)
	_fit(h,"Корм  %d     ·     Серебро  %d"%[f.food,f.g.town.data.silver],o+Vector2(1196,39),451,23,h.GOLD,h.BODY,1.)
	var p:=o+Vector2(0,90)
	match f.tab:
		0:_hunt(h,f,p)
		1:_fish(h,f,p)
		2:_party(h,f,p)
	var help:String=["Успешных охот   ·   %d     /     В каждой области водится свой зверь."%f.wins,"Виды рыб меняются в зависимости от места и времени суток.","Отряд вмещает одного зверя и одного наёмника. Победы дают им опыт."][f.tab]
	_fit(h,f.note if f.note!="" else help,o+Vector2(3,623),944,21,JADE if f.note!="" else GREY,h.BODY,0.)
	h.button("fr_back","Назад",o+Vector2(1089,623),218,false,65)
