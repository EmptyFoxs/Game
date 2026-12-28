extends RefCounted

const Herald=preload("res://politics/banner.gd")
const Atlas=preload("res://drumir.png")
const DARK=Color("090e17")
const WARM=Color("ebc083")
const FOG=Color("bfd0d9")
const JADE=Color("86e4c1")
const RED=Color("ff9883")
const TABS=["Карта войн","Дипломатия","Мой клан","Приказы","Вести"]
var bench=preload("res://workshop/bench.gd").new()
var shapes:=[]
var u:=Vector2.ZERO

func _init():
	for i in 8:shapes.append(Herald.paths(i))

func _seal(h,p:Vector2,id:int,tint:Color,r:float):
	h.draw_circle(p,r+2,DARK,true,-1,true)
	h.draw_circle(p,r,Color(tint,.16),true,-1,true)
	h.draw_circle(p,r,tint,false,1.4,true)
	for shape in shapes[id]:
		var points:=PackedVector2Array()
		for q in shape:points.append(p+q*r/22.)
		h.draw_colored_polygon(points,tint)

func _txt(h,s:String,x:float,y:float,width:float,px:=23,col:=FOG,title:=false,align:=.5):
	bench._fitted(h,s,u+Vector2(x,y),px,col,h.TITLE if title else h.BODY,width,align)

func _box(h,cmd:String,b:Rect2,on:bool,tint:Color):
	var bright:bool=on or not h.touch and b.has_point(h.hover)
	h.draw_colored_polygon(h.bevel(b,8),Color(tint,.17 if bright else .041))
	h.rim(b,8,Color(tint,.93 if bright else .29),Color(tint,.68 if bright else .19))
	if cmd!="":h.zones["pol_"+cmd]=b

func _side(h,title:String,tint:Color,description:String,stats:Array,crest:=-1):
	if crest>=0:_seal(h,u+Vector2(768,194),crest,tint,29)
	_txt(h,title,996 if crest>=0 else 965,194,385 if crest>=0 else 450,35,tint,true)
	h.linework(u+Vector2(965,240),166)
	var lines:=bench_text(h,description)
	for n in lines.size():_txt(h,lines[n],965,313+(n-(lines.size()-1)*.5)*26.,442,20,h.IVORY)
	for n in stats.size():_txt(h,stats[n],965,410+(n-(stats.size()-1)*.5)*28.,450,21,tint if n==0 else FOG)

func bench_text(h,s:String)->Array:
	var lines:=[]
	var phrase:=""
	for word in s.split(" ",false):
		var next:=phrase+" "+word if phrase!="" else word
		if h.BODY.get_string_size(next,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x>439:
			lines.append(phrase)
			phrase=word
		else:phrase=next
	if phrase!="":lines.append(phrase)
	return lines

func _buttons(h,l):
	var actions:Array=l.buttons()
	if l.tab==0:
		var x:=20.
		for i in 5:
			var width:float=[72,72,144,135,174][i]
			bench._chip(h,"pol_"+actions[i][0],u+Vector2(x+width*.5,544),Vector2(width,59),actions[i][1],JADE,false)
			x+=width+10.
		actions=actions.slice(5)
	var n:=actions.size()
	for i in n:
		var a:Array=actions[i]
		var full:bool=n==1 or (i==2 and n==3)
		var x:=965 if full else (848 if i%2==0 else 1082)
		var y:=517 if n<=2 else (485 if i<2 else 550)
		var confirm:bool=l.confirmation==a[0]
		var label:String="Подтвердить" if confirm else a[1]
		h.button("pol_"+a[0],label,u+Vector2(x,y),454. if full else 219.,confirm or (i==0 and l.confirmation==""),56. if n>2 else 65.)

func _map(h,l):
	var map:=Rect2(u+Vector2(19,157),Vector2(643,346))
	var tex:=Atlas.get_size()
	var focus:Vector2=l.w.data.pixel(l.w.center(l.area))
	var crop:=tex if not l.zoom else map.size*.93
	var src:=Rect2((focus-crop*.5).clamp(Vector2.ZERO,tex-crop),crop)
	h.draw_texture_rect_region(Atlas,map,src,Color("cacdd4"))
	h.draw_rect(map,Color("06152570"))
	h.draw_rect(map,h.BRASS,false,1.4)
	var points:={}
	for i in l.w.count():
		var p:Vector2=map.position+(l.w.data.pixel(l.w.center(i))-src.position)*map.size/src.size
		if map.grow(-5.).has_point(p):points[i]=p
	for i in points:
		if l.danger[i]<2:continue
		var rival:int=l.attacker(i)
		var nearest:=INF
		var at:=Vector2.ZERO
		for j in points:
			if l.owner(j)!=rival:continue
			var distance:float=points[i].distance_to(points[j])
			if distance<nearest:
				at=points[j]
				nearest=distance
		if nearest<INF:h.draw_dashed_line(at,points[i],RED,2.4,6.,true,true)
	var lands=l.g.lands21
	var trip:Dictionary=lands.trip
	if not trip.is_empty() and points.has(trip.from) and points.has(trip.to):
		var origin:Vector2=points[trip.from]
		var finish:Vector2=points[trip.to]
		var progress:=clampf(1.-float(trip.left)/lands.journey(trip.from,trip.to),0.,1.)
		var tint:=JADE if trip.aid else WARM
		h.draw_line(origin,finish,DARK,5.,true)
		h.draw_dashed_line(origin,finish,tint,2.4,6.,true,true)
		var cart:=origin.lerp(finish,progress)
		h.draw_circle(cart,7.,DARK,true,-1,true)
		h.draw_circle(cart,5.,tint,true,-1,true)
	for i in points:
		var p:Vector2=points[i]
		var tint:Color=l.color(l.owner(i))
		var r:=12. if l.zoom else 7.
		var size:=Vector2.ONE*(47 if l.zoom else 31)
		h.zones["pol_loc_%d"%i]=Rect2(p-size*.5,size)
		if l.danger[i]>=2:h.draw_circle(p,r+5.,RED,false,2.,true)
		h.gem(p,r+3,DARK)
		h.gem(p,r,tint)
		if l.allied(i):h.gem(p,r*.48,DARK)
		if lands.towns.has(i):
			var badge:=p+Vector2(r*.85,-r*.85)
			h.gem(badge,6.,DARK)
			h.gem(badge,4.,WARM)
		if i==l.area:h.draw_circle(p,r+8.,h.HIGHLIGHT,false,2.5,true)
		if l.zoom and (i>=27 or i==l.area):
			var name_pos:=p+Vector2(0,25)
			name_pos.x=clampf(name_pos.x,map.position.x+72,map.end.x-72)
			if name_pos.y>map.end.y-10:name_pos.y-=49
			h.draw_colored_polygon(h.bevel(Rect2(name_pos-Vector2(75,12),Vector2(150,24)),5),Color("080f17ef"))
			bench._fitted(h,l.w.hub_name(i),name_pos,16,h.IVORY,h.BODY,144.)
	var i:int=l.area
	var id:int=l.owner(i)
	var description:String=l.rumor(i)
	if l.allied(i):description+=" Победа в обороне сохранит владение. Поражение отдаст его противнику."
	elif l.member>=0:description+=" Возьми стены штурмом, чтобы город перешёл твоему клану."
	else:description+=" После твоей победы город получит клан «%s». Вступи в клан, чтобы брать земли себе."%l.clan(l.attacker(i))
	var stats:=[l.clan(id)+"    ·    "+("Осада" if l.danger[i]>=2 else "Дозор"),"Гарнизон   %d/5     ·     Разрушения   %d%%"%[l.power(i),l.damage[i]]]
	if l.arsenal.active(l,i):
		stats.append("Припасы %d   ·   Вооружение %d / %d"%[l.arsenal.food(l,i),l.arsenal.arms(i),l.arsenal.MAX_ARMS])
	_side(h,l.w.hub_name(i),l.color(id),description,stats,l.emblem(id))
	if not trip.is_empty():
		var cargo:String="Обоз помощи" if trip.aid else "Торговый обоз"
		var arrival:="граница закрыта" if lands.hostile(trip.from) or lands.hostile(trip.to) else "%d с до прибытия"%trip.left
		return "%s   ·   %s → %s   ·   %s"%[cargo,l.w.hub_name(trip.from),l.w.hub_name(trip.to),arrival]
	if lands.towns.has(i):
		var t:Dictionary=lands.towns[i]
		return "%s   ·   Дворов %d   ·   Запасов %d   ·   Казна %d   ·   %s"%[lands.state(i),t.homes,t.food,t.cash,lands.POLICIES[t.law]]
	return "Коснись города. Красный круг означает осаду, тёмный центр — союз, золотая метка — грамоту."

func _envoys(h,l):
	for i in 8:
		var b:=Rect2(u+Vector2(16+326*(i%2),156+106*(i/2)),Vector2(317,98))
		var tint:Color=l.color(i)
		_box(h,"envoy_%d"%i,b,i==l.envoy,tint)
		var p:=b.get_center()
		_seal(h,p+Vector2(-116,0),i,tint,29)
		bench._fitted(h,l.clan(i),p+Vector2(-71,-15),23,h.IVORY,h.BODY,218,0.)
		var state:String="Твой клан" if i==l.member else ["Война","Нейтралитет","Союз"][l.treaties[i]+1]
		bench._fitted(h,"%s   ·   %+d"%[state,l.respect[i]],p+Vector2(-71,15),19,tint,h.BODY,219,0.)
	var id:int=l.envoy
	var terms:="Союз от +3    ·    Вступление от −1"
	if l.treaties[id]==1 and l.respect[id]<=-1:terms="Союз под угрозой · при −3 клан перекроет дороги"
	_side(h,l.clan(id),l.color(id),l.LINES[id][2],["Владения   %d    ·    Расположение   %+d"%[l.owners.count(id),l.respect[id]],terms],id)
	return "Дар даёт +2 к расположению. Война повышает цены на ночлег и мешает вступить в клан."

func _mine(h,l):
	var id:int=l.member
	var tint:Color=l.color(id) if id>=0 else WARM
	if id>=0:_seal(h,u+Vector2(90,222),l.emblem(id),tint,54.)
	_txt(h,l.clan(id),398,195,500,40,tint,true)
	_txt(h,"Владения   %d    ·    Влияние   %d"%[l.owners.count(id),l.influence[id]] if id>=0 else "Выбери клан или создай свой",398,246,490)
	for i in 3:
		var b:=Rect2(u+Vector2(19,302+92*i),Vector2(643,81))
		_box(h,"work_%d"%i,b,i==l.project,tint)
		_txt(h,l.PROJECTS[i][0],48,342+92*i,389,25,h.IVORY,false,0.)
		for j in 3:
			var q:=u+Vector2(521+j*50,342+i*92)
			h.gem(q,13,h.BRASS)
			h.gem(q,11,tint if j<l.rank(id,i) else DARK)
	var tier:int=l.rank(id,l.project)
	var text:String=l.PROJECTS[l.project][1]
	if id<0:text+=" Начни с вкладки «Дипломатия» или утверди своё знамя."
	_side(h,l.PROJECTS[l.project][0],tint,text,["Ступень   %d/3"%tier,"Стоимость   ·   %d влияния"%l.develop_fee() if tier<3 else "Полностью развито"])
	return "Влияние дают приказы, поручения и победы. Чтобы взять земли без боя, заключи союз и выбери протекторат."

func _orders(h,l):
	var locked:bool=not l.task.is_empty()
	var index:int=l.task.kind if locked else l.quest
	for i in 6:
		var b:=Rect2(u+Vector2(20,155+71*i),Vector2(640,65))
		_box(h,"" if locked else "job_%d"%i,b,i==index,JADE)
		_txt(h,"%02d"%(i+1),67,187+i*71,48,25,JADE,true)
		_txt(h,l.TASKS[i][0],116,187+i*71,420,23,h.IVORY if not locked or i==index else FOG,false,0.)
		if i==index:h.gem(b.end-Vector2(39,33),8,JADE)
	var info:Array=l.TASKS[index]
	var location:String=l.w.hub_name(l.task.area if locked else l.area)
	var status:="Прогресс   %d/%d"%[l.task.done,info[2]] if locked else "Выбери область на карте войн"
	_side(h,info[0],JADE,info[3]+" Доложи о выполнении здесь, чтобы получить награду.",[location,status])
	return "Награда за приказ   ·   3 влияния    ·    12 серебра    ·    18 опыта    ·    +1 к расположению"

func _news(h,l):
	var lines:Array=l.news.slice(0,5)
	if lines.is_empty():lines=[l.w.hub_name(l.area)+" · "+l.rumor(l.area),"Дозорные сообщают о первых столкновениях. Проверь карту войн."]
	for i in lines.size():
		var b:=Rect2(u+Vector2(18,156+i*85),Vector2(644,79))
		_box(h,"",b,i==0,WARM)
		h.gem(b.position+Vector2(22,39),7,WARM)
		var s:String=lines[i]
		var split:=s.rfind(" ",60)
		if split<0 or s.length()<53:split=s.length()
		var one:bool=split==s.length()
		_txt(h,s.left(split),63,195+i*85-(0 if one else 14),580,20,h.IVORY,false,0.)
		if not one:_txt(h,s.substr(split+1),63,209+i*85,580,19,FOG,false,0.)
	var active:=0
	for n in l.danger:
		if n>=2:active+=1
	_side(h,"Сводка с границы",WARM,"Разведка сменяется осадой. Если гарнизон слабее трёх отрядов, стены могут пасть. Помоги защитникам или выступи в поход.",["В осаде   ·   %d"%active,"До новых вестей   %d с"%ceili(l.PERIOD-l.elapsed)])
	return "Здесь хранятся последние новости о твоих решениях, сражениях и переменах в городах."

func _create(h,l):
	_txt(h,"Выбери герб",343,207,550,33,WARM,true)
	_txt(h,"Цвет полотнища",343,385,550,33,WARM,true)
	for i in 8:
		var x:=20+81*i
		_box(h,"seal_%d"%i,Rect2(u+Vector2(x,249),Vector2(74,82)),i==l.draft_seal,WARM)
		_seal(h,u+Vector2(x+37,290),i,l.COLORS[l.draft_color],27)
		_box(h,"color_%d"%i,Rect2(u+Vector2(x,432),Vector2(74,82)),i==l.draft_color,h.IVORY)
		h.gem(u+Vector2(x+37,473),24,l.COLORS[i])
	var tint:Color=l.COLORS[l.draft_color]
	var path:=PackedVector2Array()
	for p in [Vector2(872,172),Vector2(1058,172),Vector2(1058,364),Vector2(965,331),Vector2(872,364)]:path.append(u+p)
	h.draw_colored_polygon(path,tint.darkened(.34))
	h.draw_line(u+Vector2(852,170),u+Vector2(1078,170),WARM,6.,true)
	_seal(h,u+Vector2(965,254),l.draft_seal,tint,57)
	_txt(h,l.draft,965,410,438,35,h.IVORY,true)
	return "Герб и цвет будут видны в захваченных городах. Изменить их можно в любое время."

func paint(h,l):
	u=((h.size-Vector2(1216,676))*.5).round()
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("050910ed"))
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	_txt(h,"Совет кланов",5,33,287,42,h.IVORY,true,0.)
	h.button("lands21","Земли",u+Vector2(374,33),155,false,55)
	_txt(h,l.clan(l.member),669,33,396,31,WARM,true)
	_txt(h,"Серебро   %d"%l.g.town.data.silver,1208,33,299,23,h.GOLD,false,1.)
	for i in TABS.size():
		bench._chip(h,"pol_tab_%d"%i,u+Vector2(120+i*244,99),Vector2(235,58),TABS[i],WARM,i==l.tab or l.tab==5 and i==2)
	bench._panel(h,Rect2(u+Vector2(0,139),Vector2(682,455)),h.BRASS)
	bench._panel(h,Rect2(u+Vector2(714,139),Vector2(502,455)),h.BRASS)
	var tip:String=""
	match l.tab:
		0:tip=_map(h,l)
		1:tip=_envoys(h,l)
		2:tip=_mine(h,l)
		3:tip=_orders(h,l)
		4:tip=_news(h,l)
		5:tip=_create(h,l)
	_buttons(h,l)
	if l.confirmation!="":tip=l.message+"   Нажми ещё раз."
	elif l.message!="":tip=l.message
	_txt(h,tip,8,637,941,20,RED if l.warning else JADE if l.message!="" else FOG,false,0.)
	h.button("pol_back","Назад",u+Vector2(1106,637),216,false,62)
