extends RefCounted

# Screen directions follow the camera. The painted chart stays north-up.
const CHART=preload("res://drumir.png")
const DARK=Color("090e15ed")
const NIGHT=Color("080d12")
const BLUE=Color("79f6fc")
const TURQUOISE=Color("34ffe3")
const BRASS=Color("c49b62")
const AMBER=Color("ffdc91")
const RED=Color("ff8c76")
const GREEN=Color("a7e4a4")
const QUEST=Color("ffe07c")
const PAPER=Color("f9ebce")
const MUTED=Color("bac6c7")
const ZOOMS=[1.,2.,4.]
enum Focus {HUB, PIN, QUEST_SITE, DEN, SHIP, SHOAL}
var w
var g
var _chart_box:=Rect2()
var _source:=Rect2()
var _magnify:=0
var _focus:=Focus.HUB
var _picked:=0
var _point:=Vector2.ZERO
var _center:=Vector2.ZERO
var _confirm:=false
var _port_labels:={}
var _camps:={}

func _player()->Vector2:
	return g.xz(g.hero.position)

func _terrain(p:Vector2)->bool:
	return w.data.land(p)

func _pin(p:Vector2,kind:int):
	_confirm=false
	_focus=kind
	_point=p
	_picked=w.region(p)
	_center=w.data.pixel(p)

# A chart selection changes the view only. Like other atlas destinations,
# walking or setting a permanent pin still needs a separate button press.
func _shoal(i:int):
	var s=w.sea.shoals
	if s.signs.is_empty():return
	_pin(s.signs[posmod(i,s.signs.size())],Focus.SHOAL)
	_magnify=maxi(_magnify,1)

func _soundings():
	var s=w.sea.shoals
	var v=w.tales.voyage
	var nearest:=INF
	var pick:=0
	for i in s.signs.size():
		if v.found(i) and v.islets()<s.signs.size():continue
		var d:=_player().distance_squared_to(s.signs[i])
		if d<nearest:
			nearest=d
			pick=i
	_shoal(pick)

func _city(i:int):
	_picked=posmod(i,w.count())
	_point=w.center(_picked)
	_focus=Focus.HUB
	_center=w.data.pixel(_point)
	_confirm=false

func open():
	_magnify=0
	var here:=_player()
	if w.waypoint!=null:
		_pin(w.waypoint,Focus.PIN if _terrain(w.waypoint) else Focus.SHIP)
		if _point.distance_to(w.center(_picked))<.25:_city(_picked)
		elif _point.distance_to(w.packs.lair(_picked))<.25:_focus=Focus.DEN
		elif _point==g.tracker.point():_focus=Focus.QUEST_SITE
		elif w.sea.shoals.signs.has(_point):_focus=Focus.SHOAL
	elif w.sail():_pin(here,Focus.SHIP)
	else:_city(w.region(here))

func _screen(location:Vector2)->Vector2:
	return _chart_box.position+(w.data.pixel(location)-_source.position)*(_chart_box.size/_source.size)

# Leave the painted lettering uncovered. Both the label and its seal select
# the same geographic point. Offsets are in screen units on the full chart.
const SEALS=[-26,11,-14,-16,0,-8,-27,-24,2,0,29,20,-29,13,9,28,-11,-29,13,31,-21]
const SEAL_X={2:-16,6:-10,11:9,18:16}
func _seal(i:int)->Vector2:
	var at:=_screen(w.center(i))
	if i>=SEALS.size():return at
	var offset:float=SEALS[i]
	if _magnify>0:
		if absf(offset)<17.:return at
		offset+=signf(offset)*6.*_magnify
	var pos:=at+Vector2(SEAL_X.get(i,0) if _magnify==0 else 0,offset)
	if _chart_box.grow(-20.).has_point(pos):return pos
	return at

func _near_hub(pos:Vector2)->int:
	var closest:=-1
	var radius:=26.
	for i in w.count():
		var marker:=_screen(w.center(i))
		var dist:=minf(pos.distance_to(marker),pos.distance_to(_seal(i)))
		if dist<radius and _chart_box.has_point(marker):
			closest=i
			radius=dist
	for i in _port_labels:
		if _port_labels[i].has_point(pos):return i
	return closest

func tap(pos:Vector2)->bool:
	if _confirm or not _chart_box.has_point(pos):return false
	g.sound.play("ui")
	var nearest:=_near_hub(pos)
	var goal=g.tracker.point()
	if goal!=null:
		var icon:=_screen(goal)
		var touched:bool=pos.distance_to(icon)<19. and _chart_box.grow(-14).has_point(icon)
		var shown:bool=icon.distance_to(_screen(_player()))>19. and icon.distance_to(_screen(_point))>19.
		if touched and shown and (nearest<0 or pos.distance_to(icon)<minf(pos.distance_to(_screen(w.center(nearest))),pos.distance_to(_seal(nearest)))):
			_pin(goal,Focus.QUEST_SITE)
			return true
	for i in _camps:
		var gap:float=pos.distance_to(_camps[i])
		if gap>=20.:continue
		if nearest>=0 and (gap>=minf(pos.distance_to(_screen(w.center(nearest))),pos.distance_to(_seal(nearest))) or _port_labels.get(nearest,Rect2()).has_point(pos)):continue
		_pin(g.dangers.spot(i,g.dangers.cycle()),Focus.PIN)
		_magnify=maxi(_magnify,1)
		return true
	if nearest>=0:
		_city(nearest)
	else:
		var px:=_source.position+(pos-_chart_box.position)*(_source.size/_chart_box.size)
		var dest:Vector2=w.data.world(px).clamp(w.data.LOW+Vector2.ONE,w.data.HIGH-Vector2.ONE)
		_pin(dest,Focus.PIN if _terrain(dest) else Focus.SHIP)
	return true

func back():
	if _confirm:_confirm=false
	else:g.panel("")

func command(cmd:String)->bool:
	if g.page!="atlas" or not cmd.begins_with("chart_"):return false
	if _confirm and cmd not in ["chart_back","chart_yes"]:return true
	match cmd:
		"chart_shoal":_soundings()
		"chart_left","chart_right":
			var step:=-1 if cmd=="chart_left" else 1
			if _focus==Focus.SHOAL:_shoal(w.sea.shoals.signs.find(_point)+step)
			else:_city(_picked+step)
		"chart_hero":
			var here:=_player()
			if w.sail():_pin(here,Focus.SHIP)
			else:_city(w.region(here))
			_center=w.data.pixel(here)
		"chart_quest":
			var dest=g.tracker.point()
			if dest==null:g.tracker.open()
			else:
				_pin(dest,Focus.QUEST_SITE)
				_magnify=maxi(_magnify,1)
		"chart_zoom":
			_confirm=false
			_magnify=(_magnify+1)%ZOOMS.size()
		"chart_den":
			if _focus==Focus.DEN:_city(_picked)
			else:
				_pin(w.packs.lair(_picked),Focus.DEN)
				_magnify=maxi(_magnify,1)
		"chart_unset":
			g.dangers.clear_track()
			w.stop_walk()
			w.waypoint=null
			_city(w.region(_player()))
		"chart_mark","chart_walk":
			g.dangers.clear_track()
			var target:int=g.dangers.index_at(_point)
			if target>=0:
				g.dangers.target=target
				g.dangers.tracked=g.dangers.cycle()
			w.stop_walk()
			w.waypoint=_point
			g.panel("")
			if cmd=="chart_walk":w.navigate(_point,true)
			else:g.note("Метка на карте  ·  %d м"%ceili(_point.distance_to(_player())))
		"chart_travel":
			if _point.distance_to(w.center(_picked))<.6 and _can_pay():_confirm=true
		"chart_yes":
			if _confirm:
				_confirm=false
				if _can_pay():w.travel(_picked)
		"chart_back":back()
		_:return false
	return true

func _badge(h,box:Rect2,color:Color=DARK,rim_color:=BRASS):
	h.draw_colored_polygon(h.bevel(box,9),color)
	h.rim(box,9,rim_color,rim_color.darkened(.44))

func _fit(h,s:String,p:Vector2,width:float,fontsize:int,color:Color,book:=false,align:=.5):
	var font:Font=h.TITLE if book else h.BODY
	var px:=fontsize
	while px>14 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width:px-=1
	if px==14 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width:
		while s.length()>1 and font.get_string_size(s+"…",HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width:s=s.left(-1)
		s+="…"
	h.words(s,p,px,color,font,align)

func _two_lines(h,s:String,p:Vector2,width:float,px:int,color:Color):
	var at:=0
	for i in range(1,s.length()):
		if s[i]==" " and absf(float(i)-.5*s.length())<absf(float(at)-.5*s.length()):at=i
	if at==0 or h.BODY.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x<width:
		_fit(h,s,p,width,px,color)
	else:
		_fit(h,s.left(at),p-Vector2(0,px*.62),width,px,color)
		_fit(h,s.substr(at+1),p+Vector2(0,px*.62),width,px,color)

func _divider(h,c:Vector2,r:float):
	h.draw_line(c-Vector2(r,0),c+Vector2(r,0),Color(BRASS,.4),1.2)
	h.gem(c,5,BRASS)
	h.gem(c,3,NIGHT)

func _arrow(h,pt:Vector2,dir:Vector2,size:float,tint:Color):
	var d:=dir.normalized() if not dir.is_zero_approx() else Vector2.UP
	var ortho:=d.orthogonal()
	for n in [1.32,1.0]:
		var r:float=size*n
		h.draw_colored_polygon(PackedVector2Array([pt+d*r,pt-d*r*.83+ortho*r*.72,pt-d*r*.46,pt-d*r*.83-ortho*r*.72]),NIGHT if n>1 else tint)

func _city_icon(h,pt:Vector2,col:Color,r:float):
	h.draw_circle(pt,r+1.6,NIGHT,true,-1,true)
	h.draw_circle(pt,r,col,false,1.8,true)
	h.draw_rect(Rect2(pt-Vector2(6,3),Vector2(12,9)),col)
	for dx in [-6,-1,4]:h.draw_rect(Rect2(pt+Vector2(dx,-6),Vector2(2,4)),col)
	h.draw_rect(Rect2(pt+Vector2(-1,2),Vector2(3,4)),NIGHT)

func _hub_icon(h,i:int,pt:Vector2,col:Color,r:float):
	if not w.data.port(i):
		_city_icon(h,pt,col,r)
		return
	var light:Color=AMBER if w.tales.lit(i) else col
	h.draw_circle(pt,r+2.,NIGHT,true,-1,true)
	h.draw_circle(pt,r,light,false,1.8,true)
	h.draw_colored_polygon(PackedVector2Array([
		pt+Vector2(-2,-2),pt+Vector2(2,-2),pt+Vector2(4,6),pt+Vector2(-4,6)]),col)
	h.draw_line(pt+Vector2(-4,-2),pt+Vector2(4,-2),col,1.5,true)
	if w.tales.lit(i):
		h.draw_circle(pt+Vector2(0,-5),6.,Color(AMBER,.4),true,-1,true)
		h.draw_line(pt+Vector2(-7,-5),pt+Vector2(7,-5),AMBER,1.3,true)
	h.gem(pt+Vector2(0,-5),2.7,light)

# Printed names belong to the old chart. Anchor new names to the map seals,
# and keep their tappable areas separate from quest and player markers.
const PLATES=[Vector2(0,-1),Vector2(-1,0),Vector2(1,0),Vector2(-1,0),Vector2(1,0),Vector2(0,-1),
	Vector2(-1,-.28),Vector2.DOWN,Vector2.UP,Vector2.DOWN,Vector2.DOWN,Vector2(1,-.83),Vector2(0,1.14),Vector2(.7,1),Vector2.DOWN]
func _port_label(h,i:int,p:Vector2,here:Vector2,pin:Vector2,goal):
	var selected:=_picked==i
	var name:String=w.hub_name(i)
	var compact:bool=_magnify==0 and i>=w.data.PORT_END
	var lines:PackedStringArray=name.split(" ",false,1) if compact else PackedStringArray([name])
	var px:=15 if compact else (16 if _magnify==0 else 19)
	var span:=0.
	for line in lines:
		span=maxf(span,h.BODY.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x)
	var size:=Vector2(span+12. if compact else span+18.,38. if compact else px+9.)
	var dir:Vector2=PLATES[i-w.data.PORT_START]
	for v in [dir,-dir,Vector2.DOWN,Vector2.UP,Vector2.LEFT,Vector2.RIGHT]:
		var gap:=14. if compact else 16.
		if selected:gap=25.+clampf((pin-p).dot(v),0.,14.)
		var box:=Rect2((p+v*(size*.5+Vector2.ONE*gap)-size*.5).round(),size)
		if not _chart_box.grow(-5.).encloses(box):continue
		if box.grow(16.).has_point(here) or box.grow(23.).has_point(pin):continue
		if goal!=null and box.grow(12.).has_point(_screen(goal)):continue
		if w.waypoint!=null and box.grow(12.).has_point(_screen(w.waypoint)):continue
		var blocked:=false
		for j in w.count():
			if i!=j and box.grow(12.).has_point(_seal(j)):
				blocked=true
				break
		for other in _port_labels.values():
			if box.grow(4.).intersects(other):
				blocked=true
				break
		if blocked:continue
		var hue:=AMBER if selected or (w.data.port(i) and w.tales.lit(i)) else (BLUE if w.visited(i) else PAPER)
		h.draw_colored_polygon(h.bevel(box,6.),Color("051423dc"))
		h.rim(box,6.,Color(hue,.56),Color(BRASS,.43))
		for j in lines.size():
			h.words(lines[j],box.get_center()+Vector2(0,17.*(j-(lines.size()-1)*.5)),px,hue)
		_port_labels[i]=box
		break

func _star(h,p:Vector2,r:float,col:Color):
	h.gem(p,r+3,NIGHT)
	h.gem(p,r,col)
	h.gem(p,r*.58,NIGHT)
	h.gem(p,r*.28,col)

func _crown(h,p:Vector2,col:Color,r:float):
	h.draw_circle(p,r+1.,NIGHT,true,-1,true)
	h.draw_circle(p,r,col,false,1.4,true)
	var tips:=PackedVector2Array()
	for t in [Vector2(-.64,-.36),Vector2(-.29,-.08),Vector2(0,-.64),Vector2(.29,-.08),Vector2(.64,-.36),Vector2(.48,.31),Vector2(-.48,.31)]:
		tips.append(p+t*r)
	h.draw_colored_polygon(tips,col)
	h.draw_line(p+Vector2(-.48,.5)*r,p+Vector2(.48,.5)*r,col,1.4,true)

# Place the crown after town labels. On the full chart it can move a little
# along a leader line, while a tap always resolves the exact combat site.
func _show_camps(h,inside:Rect2,here:Vector2,pin:Vector2,q:Vector2,wp:Vector2):
	_camps.clear()
	var d=g.dangers
	var occupied:=[here,pin,q,wp]
	for region in w.count():
		occupied.append(_seal(region))
		occupied.append(_screen(w.center(region)))
	for i in 4:
		if not d.ready(i):continue
		var site:Vector2=d.spot(i,d.cycle())
		var point:=_screen(site)
		if not inside.has_point(point) or site==_point or site==w.waypoint:continue
		var away:=_screen(w.center(d.area(i,d.cycle()))).direction_to(point)
		for step in [Vector2.ZERO,away*15.,away*28.,away.rotated(.92)*29.,away.rotated(-.92)*29.,Vector2.UP*34.,Vector2.DOWN*34.]:
			var at:Vector2=point+step
			if not inside.has_point(at) or at.distance_squared_to(pin)<1225.:continue
			var free:=true
			for other in occupied:
				if at.distance_squared_to(other)<841.:
					free=false
					break
			if not free:continue
			for plate in _port_labels.values():
				if plate.grow(15.).has_point(at):
					free=false
					break
			if not free:continue
			if step.length()>12.:
				h.draw_line(point,at,NIGHT,3.5,true)
				h.draw_line(point,at,d.COLORS[i],1.5,true)
				h.gem(point,3.,d.COLORS[i])
			_crown(h,at,d.COLORS[i],12.)
			_camps[i]=at
			occupied.append(at)
			break

func _picture(h,box:Rect2):
	_chart_box=box
	var tex:Vector2=CHART.get_size()
	var crop:Vector2=tex/ZOOMS[_magnify]
	_source=Rect2((_center-crop*.5).clamp(Vector2.ZERO,tex-crop),crop)
	_badge(h,box.grow(6),NIGHT)
	h.draw_texture_rect_region(CHART,box,_source,Color("dce5eb"))
	h.draw_rect(box,Color("1813211f"))
	w.wander.survey.paint(h,box,_source)
	h.rim(box.grow(2),5,AMBER,BRASS)
	var inside:=box.grow(-14)
	var here:=_screen(_player())
	var pin:=_screen(_point)
	var unique:=pin.distance_to(here)>25.
	if _focus==Focus.HUB and unique:pin=_seal(_picked)
	if unique and inside.has_point(here) and inside.has_point(pin):
		h.draw_dashed_line(here,pin,Color("040608c5"),4.5,9.)
		h.draw_dashed_line(here,pin,AMBER,2.,9.)
	var goal=g.tracker.point()
	var q:=_screen(goal) if goal!=null else Vector2.INF
	var wp:=_screen(w.waypoint) if w.waypoint!=null else Vector2.INF
	var show_goal:=inside.has_point(q) and q.distance_squared_to(pin)>361. and q.distance_squared_to(here)>361.
	var show_pin:=inside.has_point(wp) and wp.distance_squared_to(pin)>361. and wp.distance_squared_to(here)>361.
	for i in w.count():
		var p:=_seal(i)
		if not inside.has_point(_screen(w.center(i))):continue
		if show_goal and p.distance_squared_to(q)<625.:continue
		if show_pin and p.distance_squared_to(wp)<625.:continue
		if _focus==Focus.HUB and _picked==i:continue
		if minf(here.distance_squared_to(p),pin.distance_squared_to(p))<625.:continue
		_hub_icon(h,i,p,BLUE if w.visited(i) else Color("dbc5a3"),10.)
	if show_goal:_star(h,q,11.,QUEST)
	if show_pin and (not show_goal or wp.distance_squared_to(q)>361.):_star(h,wp,11.,BLUE)
	if inside.has_point(pin):
		h.draw_circle(pin,20,NIGHT,false,5,true)
		h.draw_circle(pin,20,AMBER,false,2,true)
		var selected_titan:int=g.dangers.index_at(_point)
		if _focus==Focus.HUB:_hub_icon(h,_picked,pin,AMBER,14.)
		elif selected_titan>=0:_crown(h,pin,g.dangers.COLORS[selected_titan],14.)
		else:_star(h,pin,14.,AMBER)
	_port_labels.clear()
	for i in range(w.data.PORT_START,w.count()):
		var pos:=_seal(i)
		if inside.has_point(pos):_port_label(h,i,pos,here,pin,goal)
	_show_camps(h,inside,here,pin,q,wp)
	if box.has_point(here):
		h.draw_circle(here,14,NIGHT,true,-1,true)
		h.draw_circle(here,13,BLUE,false,2,true)
		_arrow(h,here,g.face,10.,BLUE)

func _can_pay()->bool:
	var fee:int=w.travel_cost(_picked)
	return fee>=0 and int(g.town.data.silver)>=fee

func _logbook(h,box:Rect2):
	var v=w.tales.voyage
	var i:int=w.sea.shoals.signs.find(_point)
	var x:=box.get_center().x
	var y:=box.get_center().y-320.
	var width:=box.size.x-40.
	_badge(h,box)
	_fit(h,"МАЛЫЕ ОСТРОВА    ·    %d / 10"%v.islets(),Vector2(x,y+29),width,19,BLUE)
	_divider(h,Vector2(x,y+55),width*.46)
	_fit(h,v.MARKS[i],Vector2(x,y+94),width,34,PAPER,true)
	var state:="В лоции" if v.found(i) else "Не отмечен"
	_fit(h,"%s    ·    %d м"%[state,ceili(_player().distance_to(_point))],Vector2(x,y+140),width,21,GREEN if v.found(i) else AMBER)
	_two_lines(h,v.LOG[i],Vector2(x,y+214),width,20,PAPER)
	_divider(h,Vector2(x,y+273),width*.46)
	_fit(h,"Роза ветров    ·    %d / 10"%(i+1),Vector2(x,y+303),width,23,BLUE)
	h.button("chart_mark","Метка",Vector2(x-width*.25-5,y+367),width*.5-10,false,60)
	h.button("chart_walk","Плыть",Vector2(x+width*.25+5,y+367),width*.5-10,false,60)
	_two_lines(h,"Найди розу ветров на берегу и подойди к ней пешком.",Vector2(x,y+468),width,20,MUTED)
	_fit(h,"‹   ›    Выбрать остров",Vector2(x,y+536),width,20,AMBER)
	h.button("chart_back","К игре",Vector2(x,y+602),width,false,61)

func _lineup(h,box:Rect2):
	if _focus==Focus.SHOAL and w.sea.shoals.signs.has(_point):
		_logbook(h,box)
		return
	var x:=box.get_center().x
	var y:=box.get_center().y-320.
	var width:=box.size.x-40.
	var dim:=Color("d5bd98")
	var here:=_player()
	var seen:=0
	for i in w.count():
		if w.visited(i):seen+=1
	var dist:=ceili(here.distance_to(_point))
	var near_hub:=_point.distance_to(w.center(_picked))<.6
	var ferry:bool=w.data.port(_picked) or w.data.port(w.region(here))
	var low:int=w.level(_picked)
	var current:int=g.town.level()
	var land:=_terrain(_point)
	var danger:=RED if low>current+3 else (AMBER if low>current else GREEN)
	var region:String=w.hub_name(_picked)
	var titan:int=g.dangers.index_at(_point)
	var distance:="%d м"%dist
	var band:="Ур. %d–%d"%[low,mini(100,low+4)]
	if not land:region="Открытое море"
	var left:=x-width*.5+4.
	var right:=x+width*.5-4.
	_badge(h,box)
	h.draw_texture_rect(h.leather,box.grow(-5),true,Color(.7,.74,.66,.05))
	h.words("Герой  ·  Ур. %d"%current,Vector2(left,y+29),19,BLUE,h.BODY,0.)
	h.words("Открыто  %d / %d"%[seen,w.count()],Vector2(right,y+29),18,dim,h.BODY,1.)
	_divider(h,Vector2(x,y+55),width*.46)
	_fit(h,region,Vector2(x,y+90),width,36,PAPER,true)
	if not land:band=g.stable.ship_kind()
	var tag:="Открыто" if w.visited(_picked) else "Не посещено"
	if w.data.port(_picked) and near_hub:
		tag="Маяк горит" if w.tales.lit(_picked) else "Маяк погас"
	match _focus:
		Focus.QUEST_SITE:tag="Задание"
		Focus.DEN:tag="Логово"
		Focus.PIN:tag="Метка"
		Focus.SHIP:tag="Метка"
	if titan>=0:
		band="Ур. %d"%g.dangers.rank(titan,g.dangers.cycle())
		tag="Стоянка"
	_fit(h,band+"   ·   "+distance+"   ·   "+tag,Vector2(x,y+129),width,19,danger if land else BLUE)
	if _confirm:
		_fit(h,"Переправа на пароме" if ferry else "Поездка с караваном",Vector2(x,y+219),width,30,AMBER,true)
		_two_lines(h,"До места назначения %d м. После поездки ты окажешься на площади."%ceili(here.distance_to(w.center(_picked))),Vector2(x,y+277),width,20,PAPER)
		var fare:int=w.travel_cost(_picked)
		_fit(h,"Плата  %d    ·    В кошельке  %d"%[fare,g.town.data.silver],Vector2(x,y+348),width,20,BLUE)
		h.button("chart_yes","Отплыть" if ferry else "Поехать",Vector2(x,y+442),width,true,64)
		h.button("chart_back","Отмена",Vector2(x,y+527),width,false,64)
		return
	h.words(("ОСНОВНОЙ РЕСУРС" if titan<0 else "ДОБЫЧА") if land else "МОРСКИЕ НАХОДКИ",Vector2(x,y+174),16,BRASS)
	var harvest:String=w.Deposits.label(_picked,w.Deposits.primary(_picked)) if land else "Бирюзовые ромбы — сундуки с жемчугом"
	if titan>=0:harvest="Жемчуг, кристаллы, эссенция"
	_two_lines(h,harvest,Vector2(x,y+207),width,19,PAPER)
	if titan>=0:
		h.words("МИРОВОЙ БОСС",Vector2(x,y+248),16,g.dangers.COLORS[titan])
		_fit(h,g.dangers.NAMES[titan],Vector2(x,y+281),width,22,PAPER)
	elif _focus==Focus.DEN:
		var cleared:bool=w.packs.boss_down(_picked)
		h.words("ПОБЕЖДЁН" if cleared else "ХРАНИТЕЛЬ",Vector2(x,y+248),16,GREEN if cleared else RED)
		_fit(h,w.packs.boss_name(_picked)+"   ·   Ур. %d"%mini(low+2,100),Vector2(x,y+281),width,21,PAPER)
	else:
		h.words("ПРОТИВНИКИ" if land else "БЛИЖАЙШАЯ ЗЕМЛЯ",Vector2(x,y+248),16,BRASS)
		_two_lines(h,w.monster_names(_picked) if land else w.hub_name(_picked),Vector2(x,y+281),width,19,PAPER)
	_divider(h,Vector2(x,y+315),width*.46)
	h.button("chart_mark","Метка",Vector2(x-width*.25-5,y+359),width*.5-10,false,57)
	var den:="К центру" if _focus==Focus.DEN else ("Очищено" if w.packs.boss_down(_picked) else "Логово")
	h.button("chart_den",den,Vector2(x+width*.25+5,y+359),width*.5-10,false,57)
	var label:="Плыть" if w.sail() or not land or (ferry and w.region(here)!=_picked) else "Идти"
	if land and titan<0:
		h.button("chart_walk",label,Vector2(x-width*.286,y+432),width*.428-6,true,65)
		h.button("region_open","Подземелья",Vector2(x+width*.214,y+432),width*.572-6,false,65)
	else:h.button("chart_walk",label,Vector2(x,y+432),width,true,65)
	var cost:int=w.travel_cost(_picked)
	if cost>0 and near_hub and _can_pay():
		h.button("chart_travel",("Паром" if ferry else "Караван")+"  ·  %d серебра"%cost,Vector2(x,y+507),width,false,58)
	else:
		var msg:="Для поездки выбери поселение на карте"
		if titan>=0:msg=g.dangers.COUNTER[titan]
		elif _focus==Focus.QUEST_SITE:msg=g.tracker.info(g.tracker.active()).goal
		elif _focus==Focus.DEN:msg="Хранитель повержен. Логово временно пустует." if w.packs.boss_down(_picked) else "Запасись зельями перед боем с хранителем"
		elif not land:msg="Судно появится у берега само"
		elif near_hub:
			if not w.visited(_picked):msg="Посети это место, чтобы открыть паром" if ferry else "Посети этот город, чтобы открыть караван"
			elif w.center(_picked).distance_to(here)<=16.:msg="Ты в этом поселении"
			elif cost>0:msg="Нужно %d серебра. Есть %d"%[cost,g.town.data.silver]
			elif w.danger():msg="Закончи бой перед поездкой"
			else:msg="Перейди на площадь для быстрой переправы" if ferry else "Караваны отправляются с площади поселения"
		_two_lines(h,msg,Vector2(x,y+508),width,18,MUTED)
	h.button("wander28_open","В пути",Vector2(x-width*.25-5,y+603),width*.5-10,true,61)
	h.button("chart_back","К игре",Vector2(x+width*.25+5,y+603),width*.5-10,false,61)

func draw(h):
	var size:Vector2=h.size
	var center:=size*.5
	var side:=clampf(size.x*.285,360.,440.)
	var width:=minf(size.x-side-78.,(size.y-140.)*1.5)
	var height:=width/1.5
	var pad:=20.
	var x0:=floorf(center.x-(width+side+pad)*.5)
	var map:=Rect2(Vector2(x0,center.y-(height+84.)*.5).round(),Vector2(width,height))
	var menu:=Rect2(Vector2(x0+width+pad,center.y-maxf(654.,height+84.)*.5),Vector2(side,maxf(654.,height+84.)))
	h.draw_texture_rect(CHART,Rect2(Vector2.ZERO,size),false,Color("213343"))
	h.draw_rect(Rect2(Vector2.ZERO,size),Color("01070ece"))
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,size),false)
	_picture(h,map)
	_lineup(h,menu)
	if _confirm:
		h.draw_rect(map,Color("080e147f"))
		_chart_box=Rect2()
		return
	var y:=map.end.y+54.
	var logbook:bool=w.tales.voyage.started or w.tales.voyage.soundings!=0
	var free:=width-2*74-99-5*12
	var bw:=(free-12.)/4. if logbook else free/3.
	var x:=x0+36.
	h.button("chart_left","‹",Vector2(x,y),72,false,62)
	x+=36+12+bw*.5
	h.button("chart_hero","К герою",Vector2(x,y),bw,false,62)
	x+=bw+12
	h.button("chart_quest","К заданию",Vector2(x,y),bw,false,62)
	x+=bw+12
	if logbook:
		h.button("chart_shoal","Лоция",Vector2(x,y),bw,false,62)
		x+=bw+12
	if w.waypoint!=null:h.button("chart_unset","Снять" if bw<138 else "Снять метку",Vector2(x,y),bw,false,62)
	else:h.button("talents","Умения",Vector2(x,y),bw,false,62)
	x+=bw*.5+12+49.
	h.button("chart_zoom","× %d"%ZOOMS[(_magnify+1)%ZOOMS.size()],Vector2(x,y),98,false,62)
	x+=49+12+36.
	h.button("chart_right","›",Vector2(x,y),72,false,62)

# Radar is player-centred and camera-aligned. Map coordinates and all distances
# stay in metres even if the player changes the camera zoom or window aspect.
const RESOURCE_TINTS=[Color("bcd6ed"),Color("94eac1"),Color("e9b08a"),Color("ffffd2"),Color("c99af9"),Color("f382be")]
const RADIUS=75.
var _disc:=PackedVector2Array()
var _uv:=PackedVector2Array()
var _vectors:=PackedVector2Array()
var _origin:=Vector2(-1,-1)

func _radar_rect(at:Vector2)->Rect2:
	return Rect2(at-Vector2(RADIUS+6,RADIUS+6),Vector2(RADIUS*2+12,RADIUS*2+41))

func _use_at(h)->Vector2:
	return Vector2(h.size.x*.5,h.size.y-(89 if h.touch else 164))

func obscured(h,rect:Rect2)->bool:
	var size:Vector2=h.size
	if not Rect2(Vector2.ZERO,size).grow(-8.).encloses(rect):return true
	if rect.intersects(_radar_rect(Vector2(size.x-273.,100.)).grow(6.)):return true
	if rect.intersects(Rect2(size.x-184,14,177,166)):return true
	if rect.intersects(Rect2(10,12,345,270)):return true
	if rect.intersects(Rect2(size.x-515,220,515,91)):return true
	if h.touch:
		if rect.intersects(Rect2(size.x-433.,size.y-425.,433.,425.)) or rect.intersects(g.touchpad.tab(h)):return true
	elif rect.intersects(Rect2(size.x-418.,size.y-230.,418.,230.)):return true
	if rect.intersects(Rect2(_use_at(h)-Vector2(176,45),Vector2(352,90))) and not w.action_label().is_empty():return true
	return false

func _radar_plate(h,at:Vector2,p:Vector2,radius:float):
	if at!=_origin:
		_origin=at
		_disc.clear()
		_uv.clear()
		_vectors.clear()
		for i in 48:
			var v:=Vector2.from_angle(i*TAU/48.)
			_disc.append(at+v*RADIUS)
			_vectors.append(v.rotated(-g.YAW))
			_uv.append(Vector2.ZERO)
	var px:Vector2=w.data.pixel(p)
	var m_to_px:float=w.data.pixel(p+Vector2(radius,0)).x-px.x
	var tex:Vector2=CHART.get_size()
	for i in 48:
		_uv[i]=((px+_vectors[i]*m_to_px)/tex).clamp(Vector2(.001,.001),Vector2(.999,.999))
	h.draw_circle(at,RADIUS+6,Color(NIGHT,.76),true,-1,true)
	h.draw_polygon(_disc,PackedColorArray([Color("606e7f")]),_uv,CHART)
	h.draw_circle(at,RADIUS,Color("08212882") if w.sail() else Color("0d211d71"))
	h.draw_circle(at,RADIUS*.51,Color(PAPER,.23),false,1,true)
	h.draw_circle(at,RADIUS,BRASS,false,2.,true)
	h.draw_arc(at,RADIUS+3,-2.61,-.58,48,Color(AMBER,.85),1.2,true)
	for j in 16:
		var ray:=Vector2.from_angle(-PI*.5+g.YAW+j*TAU/16.)
		var mark:=at+ray*RADIUS
		h.draw_line(mark,mark-ray*(8. if j%4==0 else 4.),Color(PAPER,.68),1.5,true)
		if j==0:
			h.draw_circle(mark,11,NIGHT,true,-1,true)
			h.words("С",mark,15,PAPER)

func _color(kind:String)->Color:
	if kind=="flotsam":return TURQUOISE
	var k:int=w.data.KINDS.find(kind)
	if k>=0:return RESOURCE_TINTS[k]
	if kind in ["market","workshop","inn","gate"]:return BLUE
	return QUEST

# At a tile boundary the radar can reach beyond the nine rendered tiles.
# Recompute the outer salvage locations only when passing into a new tile.
var _scan_cell:=Vector2i(-200,-200)
var _salvage:=[]
func _nearest_chest(p:Vector2,range_m:float)->Vector2:
	var here:Vector2i=w.cell(p)
	if here!=_scan_cell:
		_scan_cell=here
		_salvage.clear()
		for x in range(-2,3):
			for y in range(-2,3):
				var chest:Dictionary=w.salvage_site(here+Vector2i(x,y))
				if not chest.is_empty():_salvage.append(chest)
	var closest:=Vector2.INF
	var limit:=range_m*range_m
	for chest in _salvage:
		var distance:=p.distance_squared_to(chest.pos)
		if distance<=limit and w.available(chest):
			closest=chest.pos
			limit=distance
	return closest

func _radar(h,at:Vector2,p:Vector2,area:int,goal,nearby:Array):
	var range_m:=74. if w.sail() else 36.
	var scale:=RADIUS/range_m
	_radar_plate(h,at,p,range_m)
	var hub:Vector2=w.center(area)-p
	if hub.length()*scale<RADIUS-10:
		_hub_icon(h,area,at+hub.rotated(g.YAW)*scale,BRASS,9.)
	var treasure:=_nearest_chest(p,range_m) if w.sail() else Vector2.INF
	for object in nearby:
		if object.kind in ["ferry28","grotto28","log28","pier28"]:continue
		var delta:Vector2=(object.pos-p).rotated(g.YAW)*scale
		if object.kind=="flotsam" and w.sail():continue
		if delta.length_squared()>pow(RADIUS-6,2):continue
		var point:=at+delta
		var hue:=_color(object.kind)
		if object.kind=="flotsam" or w.data.KINDS.has(object.kind):
			h.gem(point,4.7,NIGHT)
			h.gem(point,3.8,hue)
		else:
			h.draw_circle(point,5.,NIGHT,true,-1,true)
			h.draw_circle(point,3.5,hue,true,-1,true)
	for f in g.foes:
		if f.dead:continue
		var delta:Vector2=(g.xz(f.node.position)-p).rotated(g.YAW)*scale
		if delta.length_squared()>pow(RADIUS-8,2):continue
		var point:=at+delta
		if f.has("eclipse"):
			_crown(h,point,g.dangers.COLORS[f.eclipse.id],9.)
		elif f.kind=="boss":
			_star(h,point,8.,RED)
		else:
			h.draw_circle(point,5.,NIGHT,true,-1,true)
			h.draw_circle(point,4.,RED,true,-1,true)
	for i in w.sea.shoals.signs.size():
		var dv:Vector2=(w.sea.shoals.signs[i]-p).rotated(g.YAW)*scale
		if dv.length_squared()>pow(RADIUS-9.,2) or dv.length_squared()<11.*11.:continue
		var at_rose:=at+dv
		var hue:=GREEN if w.tales.voyage.found(i) else AMBER
		h.draw_circle(at_rose,8.,NIGHT,true,-1,true)
		for j in 4:
			h.draw_line(at_rose,at_rose+Vector2.UP.rotated(TAU*j/4.+g.YAW)*7.,hue,2.,true)
		h.draw_circle(at_rose,4.,hue,false,1.,true)
	# If an optional waypoint is set, the story objective remains visible as a small pip.
	for mark in [w.waypoint,goal]:
		if mark==null:continue
		var delta:Vector2=(mark-p).rotated(g.YAW)*scale
		var selected:bool=mark!=goal
		var color:=BLUE if selected else QUEST
		if delta.length_squared()>pow(RADIUS-6,2):_arrow(h,at+delta.normalized()*(RADIUS-9.),delta,8.,color)
		elif delta.length()>9.:_star(h,at+delta,6.,color)
	if treasure.is_finite():
		# Keep the nearby marker clear of the player arrow and the bottom tab.
		var bearing:=(treasure-p).rotated(g.YAW)
		var marker:=at+bearing.normalized()*clampf(bearing.length()*scale,20.,RADIUS-14.)
		if bearing.length()<=w.DIST:
			h.draw_circle(at,16.,TURQUOISE,false,2.,true)
		else:
			h.gem(marker,9.,NIGHT)
			h.gem(marker,7.,_color("flotsam"))
			h.gem(marker,3.,NIGHT)
	_arrow(h,at,g.face.rotated(g.YAW),10.,PAPER)
	var label:=Rect2(at+Vector2(-49,RADIUS-4),Vector2(98,33))
	_badge(h,label)
	h.words("Карта",label.get_center(),18,AMBER)
	h.zones["world_map"]=_radar_rect(at)

func _stats(h,area:int):
	var level:int=g.town.level()
	var x:=Vector2(58,57)
	h.medallion(x,35,5,BRASS)
	h.bar(Vector2(100,58),210,clampf(g.hp/g.max_hp,0,1))
	_fit(h,g.build.hero_name,Vector2(100,34),105.,25,PAPER,true,0.)
	h.words("%d / %d"%[ceili(maxf(0,g.hp)),roundi(g.max_hp)],Vector2(317,34),17,PAPER,h.BODY,1.)
	if g.build.job==1 or g.paths.equipped(0):
		h.draw_rect(Rect2(99,79,212,12),NIGHT)
		h.grad(Rect2(100,80,210*clampf(g.mana/g.max_mana,0.,1.),10),Color("5279c4"),Color("91dfff"))
		h.words(str(floori(g.mana)),Vector2(316,85),16,BLUE,h.BODY,0.)
	var mark:=Rect2(23,87,68,31)
	_badge(h,mark)
	_fit(h,g.town.progress_title(),mark.get_center(),63.,16,AMBER)
	g.tracker.xp(h,Vector2(100,103),210.)
	if g.locals.active and g.locals.kind=="memory":return
	var name:String=w.hub_name(area)
	var lo:int=w.level(area)
	var tag:="%d–%d"%[lo,mini(lo+4,100)]
	var danger:=RED if lo>level+3 else (AMBER if lo>level else GREEN)
	if w.sail():
		name="Открытое море"
		danger=BLUE
		tag=g.stable.ship_kind()
	var plate:=Rect2(22,126,310,38)
	_badge(h,plate,Color("071017ac"),Color(BRASS,.5))
	_fit(h,name,Vector2(36,145),216.,20,PAPER,false,0.)
	h.words(tag,Vector2(321,145),18,danger,h.BODY,1.)

func _map_rule(screen:Vector2)->Rect2:
	var left:=350.
	var right:=screen.x-376.
	var span:=minf(496.,right-left)
	return Rect2(Vector2((left+right-span)*.5,17),Vector2(span,77))

func _agenda(h,screen:Vector2,p:Vector2,goal):
	var card:=_map_rule(screen)
	var center:=card.get_center()
	for foe in g.foes:
		if foe.dead or not foe.active or foe.kind!="boss":continue
		if p.distance_squared_to(g.xz(foe.node.position))>361.:continue
		_badge(h,card,Color("140d0ee6"),RED)
		var heading:String=foe.title
		var ink_color:=PAPER
		if foe.has("eclipse") and foe.style=="sigil" and foe.wind>foe.duration*.34 and foe.stun<=0.:
			heading=g.dangers.SPELLS[foe.eclipse.id]+(" · вторая волна" if foe.eclipse.echo else "")
			ink_color=g.dangers.COLORS[foe.eclipse.id]
		_fit(h,heading,center-Vector2(0,16),card.size.x-70.,25,ink_color,true)
		h.bar(center+Vector2(-card.size.x*.5+30.,6.),card.size.x-60.,clampf(float(foe.hp)/foe.maximum,0,1))
		break
	g.tracker.card(h,176.)
	# A manual mark stays cyan on the compass. Gold always leads to the
	# chosen objective, including while a boss bar is visible.
	var anchor=goal if goal!=null else w.waypoint
	var ink:=QUEST if goal!=null else BLUE
	if anchor!=null and p.distance_squared_to(anchor)>2.25:
		var delta:Vector2=(anchor-p).rotated(g.YAW)
		var heading:=Vector2(delta.x,delta.y*.69).normalized()
		var origin:Vector2=g.camera.unproject_position(g.hero.position)
		if not Rect2(Vector2.ZERO,screen).has_point(origin):return
		var marker:=origin+heading*112.
		if marker.y>screen.y-199 and not h.touch:marker.y=screen.y-199
		_arrow(h,marker,heading,15.,ink)

func hud(h):
	var screen:Vector2=h.size
	var p:=_player()
	var area:int=w.region(p)
	var goal=g.tracker.point()
	var objects:Array=w.nearby()
	h.grad(Rect2(0,0,screen.x,167),Color("050910bf"),Color("05091000"),true)
	_stats(h,area)
	_radar(h,Vector2(screen.x-273.,100.),p,area,goal,objects)
	_agenda(h,screen,p,goal)
	var label:String=w.action_label()
	if not label.is_empty():
		h.button("world_use",label,_use_at(h),332,true,72.)
	if g.notice_time>0 and not g.notice.is_empty():
		var fade:=clampf(g.notice_time*3.5,0.,1.)
		var banner:=Rect2(Vector2(screen.x*.5-272,104),Vector2(544,50))
		h.draw_colored_polygon(h.bevel(banner,8),Color(.02,.04,.05,.79*fade))
		_fit(h,g.notice,banner.get_center(),514.,20,Color(PAPER,fade))
