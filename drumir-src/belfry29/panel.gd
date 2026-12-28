extends "res://wild/tales/panel.gd"

# An eight-notch depth gauge is a readout, never a floor selector. Cyan and
# amber have distinct marks and text so the water setting survives muting.
const INK=Color("07151cf7")
const DEEP=Color("0f262ff8")
const SEA=Color("7fe4d9")
const BRINE=Color("34535c")
const COPPER=Color("eab670")
const EDGE=Color("37545b")

func _plate(h,b:Rect2,fill:Color,edge:Color,cut:=10.):
	h.draw_colored_polygon(h.bevel(b,cut),fill)
	h.rim(b,cut,edge,edge.darkened(.5))

func _title(l)->String:
	return str(l.data.title).trim_prefix("%d · "%(l.level+1))

func action(l,key:String)->String:
	if l.level==3 and key in ["boat","bank"]:
		if l.bell.river.aboard:return "Высадиться"
		if key=="boat":
			return "Сесть в лодку" if absf(l.bell.river.last.x+l.bell.river.MOOR)<.2 else "Подтянуть лодку"
	return l.sites[key].title

func _water(h,l,p:Vector2,px:int):
	var low:bool=l.marks.has("bell29/drain")
	var color:=COPPER if low else SEA
	for i in (1 if low else 3):
		var y:=p.y+6.-6.*i
		var x:=p.x-12.
		h.draw_polyline(PackedVector2Array([Vector2(x,y),Vector2(x+6,y-3),Vector2(x+12,y),Vector2(x+18,y-3),Vector2(x+24,y)]),color,2.,true)
	h.words("Вода спущена" if low else "Вода высоко",p+Vector2(24,0),px,color,h.BODY,0.)

func _gauge(h,l,p:Vector2):
	h.words("Этаж %d из 8"%(l.level+1),p+Vector2(0,-10),19,h.IVORY,h.BODY,0.)
	for i in 8:
		var x:=p.x+i*13.
		if i==l.level:h.gem(Vector2(x+4,p.y+11),6.,COPPER)
		else:h.draw_rect(Rect2(x,p.y+9,8,4),EDGE)

func _bell(h,p:Vector2):
	h.draw_circle(p,31.,INK)
	h.draw_arc(p,31.,0.,TAU,48,COPPER,1.7,true)
	h.draw_arc(p,26.,.15,PI-.15,24,SEA,1.4,true)
	h.draw_arc(p+Vector2.UP*3.,11.,PI,TAU,24,COPPER,2.6,true)
	for side in [-1.,1.]:
		h.draw_polyline(PackedVector2Array([p+Vector2(side*11,-3),p+Vector2(side*12,4),p+Vector2(side*16,9),p+Vector2(0,9)]),COPPER,2.5,true)
	h.gem(p+Vector2.UP*17.,3.5,COPPER)
	h.gem(p+Vector2.DOWN*14.,4.,SEA)

func banner(h,l,nearby:Dictionary):
	var mid:float=h.size.x*.5
	var rect:=Rect2(mid-236,14,472,79)
	_plate(h,rect,INK,COPPER)
	_gauge(h,l,rect.position+Vector2(22,40))
	h.draw_line(rect.position+Vector2(141,12),rect.position+Vector2(141,67),EDGE,1.)
	if nearby.is_empty():
		_fit(h,_title(l),mid+63.,39.,302.,h.IVORY,h.TITLE,28)
		_water(h,l,Vector2(mid+1.,70),18)
	else:
		_fit(h,nearby.title,mid+66.,39.,302.,h.IVORY,h.TITLE,27)
		h.bar(Vector2(mid-64,61),264,clampf(float(nearby.hp)/maxf(1.,nearby.maximum),0.,1.))
	var note:bool=l.g.notice_time>0 and l.g.notice!=l.data.title
	if not nearby.is_empty() and not note:
		_plate(h,Rect2(mid-96,99,192,39),INK,EDGE)
		_water(h,l,Vector2(mid-69,119),18)
		return
	var msg:String=l.g.notice if note else l.bell.hint(l)
	if msg.is_empty():return
	var wide:float=minf(566.,h.size.x-716.)
	var strip:=Rect2(mid-wide*.5,99,wide,56)
	_plate(h,strip,INK,EDGE)
	l.w.atlas._two_lines(h,msg,strip.get_center(),wide-24.,19,h.IVORY if note else MIST)

func _frame(h,l,title:String,back:String)->Vector2:
	var top:Vector2=(h.size*.5-Vector2(581,325)).round()
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("03101996"))
	var bounds:=Rect2(top,Vector2(1162,650))
	_plate(h,bounds,INK,COPPER,18.)
	h.draw_texture_rect(h.leather,bounds.grow(-12.),true,Color(.35,.85,.88,.044))
	h.rim(bounds.grow(-7.),13.,EDGE,EDGE.darkened(.15))
	_bell(h,top+Vector2(63,63))
	h.words("ЗАТОНУВШАЯ ЗВОННИЦА",top+Vector2(117,41),17,SEA,h.BODY,0.)
	_fit(h,title,top.x+116.,top.y+76.,512.,h.IVORY,h.TITLE,39,0.)
	_gauge(h,l,top+Vector2(654,63))
	_water(h,l,top+Vector2(803,62),19)
	h.button(back,"Назад",top+Vector2(1054,62),144.,false,67.)
	_bar(h,top+Vector2(34,116),1094.)
	return top

func _choice(h,id:String,label:String,n:int,b:Rect2):
	var hot:bool=not h.touch and b.has_point(h.hover)
	_plate(h,b,Color("1d444a") if hot else DEEP,SEA if hot else EDGE)
	var center:=b.get_center()
	var pt:=Vector2(b.position.x+36.,center.y)
	h.draw_circle(pt,18.,INK)
	h.draw_circle(pt,18.,COPPER,false,1.6,true)
	h.words(str(n),pt,21,COPPER)
	_fit(h,label,b.position.x+75.,center.y,b.size.x-132.,h.IVORY,h.BODY,24,0.)
	var tip:=Vector2(b.end.x-30,center.y)
	h.draw_polyline(PackedVector2Array([tip+Vector2(-8,-8),tip,tip+Vector2(-8,8)]),SEA,2.3,true)
	h.zones[id]=b

func draw(h,l):
	var line:Dictionary=l.bell.line
	var top:=_frame(h,l,line.name,"bell29:back")
	var opts:Array=line.options
	var body:=Rect2(top+Vector2(60,141),Vector2(1042,431.-maxi(0,opts.size()-1)*92.))
	var px:=30
	var lines:=_lines(line.text,h.BODY,body.size.x,px)
	while px>18 and lines.size()*px*1.35>body.size.y-46:
		px-=1
		lines=_lines(line.text,h.BODY,body.size.x,px)
	var at:=body.position+Vector2(0,21.)
	_fit(h,_title(l),at.x,at.y,body.size.x,COPPER,h.BODY,21,0.)
	for i in lines.size():
		h.words(lines[i],at+Vector2(0,53+i*px*1.35),px,h.IVORY,h.BODY,0.)
	for i in opts.size():
		var b:=Rect2(top+Vector2(47,535-(opts.size()-1-i)*92),Vector2(1068,79))
		_choice(h,"bell29:"+str(i),opts[i],i+1,b)

func _map(h,l,keys:Array,rect:Rect2):
	var bounds:Rect2=l.nav.bounds
	var unit:=minf((rect.size.x-38.)/bounds.size.x,(rect.size.y-38.)/bounds.size.y)
	var offset:=rect.get_center()-bounds.get_center()*unit
	_plate(h,rect,Color("08141b"),EDGE)
	var area:=Rect2(offset+bounds.position*unit,bounds.size*unit)
	h.draw_rect(area,Color("344f50") if l.marks.has("bell29/drain") else Color("25475a"))
	if l.level==3:
		var river=l.bell.river
		h.draw_rect(Rect2(offset-Vector2(river.LIP,2.77)*unit,Vector2(2.*river.LIP,5.54)*unit),Color("14647c"))
		if l.marks.has("bell29/drain"):
			var bank:=offset+Vector2(-river.LIP,river.FORD)*unit
			h.draw_dashed_line(bank,bank+Vector2.RIGHT*unit*2.*river.LIP,COPPER,4.,7.)
	for b:Rect2 in l.nav.walls:
		var wall:=Rect2(offset+b.position*unit,b.size*unit).intersection(area)
		if wall.has_area():h.draw_rect(wall,INK)
	h.draw_rect(area,Color("6c8d91"),false,1.4)
	for f in l.g.foes:
		if not f.dead:h.gem(offset+l.g.xz(f.node.position)*unit,7.,Color("fa775f"))
	var hero:Vector2=offset+l._pos()*unit
	h.draw_circle(hero,10.,INK)
	h.gem(hero,8.,SEA)
	for i in keys.size():
		var k:String=keys[i]
		var p:Vector2=offset+l.sites[k].pos*unit
		if hero.distance_squared_to(p)<27.*27.:
			h.draw_circle(p,23.,SEA,false,2.6,true)
			h.gem(p+Vector2.UP*23.,5.,SEA)
		h.draw_circle(p,17.,INK)
		h.draw_circle(p,17.,COPPER,false,1.8,true)
		h.words(str(i+1),p,20,COPPER)
		h.zones["guide_walk:"+k+"@"]=Rect2(p-Vector2.ONE*26.,Vector2.ONE*52.)

func plan(h,l):
	var top:=_frame(h,l,_title(l),"guide_back")
	var keys:=[]
	for k in l.sites:
		if l.usable(k):keys.append(k)
	_map(h,l,keys,Rect2(top+Vector2(33,143),Vector2(500,395)))
	for i in keys.size():
		var k:String=keys[i]
		_choice(h,"guide_walk:"+k,l.sites[k].title,i+1,Rect2(top+Vector2(556,143+i*78),Vector2(568,66)))
	var at:=top+Vector2(57.,563.)
	h.gem(at,7.,SEA)
	h.words("Герой",at+Vector2(18,0),19,SEA,h.BODY,0.)
	h.gem(at+Vector2(127,0),7.,Color("fa775f"))
	h.words("Противник",at+Vector2(145,0),19,h.IVORY,h.BODY,0.)
	l.w.atlas._two_lines(h,l.bell.hint(l),top+Vector2(283,604),487.,20,COPPER)
	if keys.size()<=5:
		var help:="Закончи бой, чтобы воспользоваться механизмом." if l.danger() else "Нажми на номер или название. Герой подойдёт сам."
		if l.level==3:
			if l.bell.river.aboard:help="Веди лодку стиком. У настила нажми «Высадиться»."
			elif l.marks.has("bell29/drain"):help="Жёлтый пунктир — брод. Пройди по нему стиком или сядь в лодку."
			else:help="Подойди к причалу. У другого берега снова коснись настила."
		l.w.atlas._two_lines(h,help,top+Vector2(840,583),531.,22,MIST)
