extends RefCounted

const Bench=preload("res://workshop/bench.gd")
const INK=Color("0c151c")
const JADE=Color("84d8bf")
const SMOKE=Color("afbfc4")
const WHEAT=Color("f3ca89")
const SKY=Color("94caee")
const VIOLET=Color("c4b1f3")
const TINT=[WHEAT,SKY,JADE,WHEAT,JADE,SKY,WHEAT,VIOLET]
var skin=Bench.new()

func _icon(h,p:Vector2,k:int,col:Color):
	if k>=0:
		skin._resource(h,p,k)
		return
	match k:
		-2,-8:skin._symbol(h,p,0 if k==-2 else 1,col,.88)
		-3:
			h.draw_rect(Rect2(p+Vector2(-11,-1),Vector2(22,14)),col)
			h.draw_rect(Rect2(p+Vector2(-3,4),Vector2(6,9)),INK)
			h.draw_polyline(PackedVector2Array([p+Vector2(-16,0),p+Vector2(0,-14),p+Vector2(16,0)]),col,3.,true)
			h.gem(p+Vector2(0,-5),2.5,col)
		-4:
			h.draw_circle(p,14.,col,false,2.,true)
			for i in 4:
				var spoke:=Vector2.from_angle(PI*i*.25)*15.
				h.draw_line(p-spoke,p+spoke,col,2.,true)
			h.draw_circle(p,5.,col,true,-1.,true)
			h.gem(p,3.,INK)
		-5:
			h.draw_line(p+Vector2(0,14),p+Vector2(0,-7),col,2.,true)
			for i in 4:
				var end:=p+Vector2(0,11-5*i)
				var sign_x:=1 if i%2 else -1
				h.draw_colored_polygon(PackedVector2Array([end,end+Vector2(5*sign_x,-10),end+Vector2(14*sign_x,-14),end+Vector2(12*sign_x,-5)]),col)
			h.gem(p+Vector2(0,-12),5.,col)
		-6:
			h.draw_rect(Rect2(p+Vector2(-10,-13),Vector2(20,25)),col)
			for i in 3:h.draw_line(p+Vector2(-6,i*5-8),p+Vector2(6,i*5-8),INK,2.)
			h.draw_line(p+Vector2(-13,-14),p+Vector2(13,-14),col,2.)
			h.draw_circle(p+Vector2(8,9),6.,INK)
			h.gem(p+Vector2(8,9),5.,WHEAT)
		-7:
			for i in 3:
				var coin:=p+Vector2(-6+i*6,7-i*7)
				h.draw_circle(coin,10.,INK,true,-1.,true)
				h.draw_circle(coin,8.,col,true,-1.,true)
				h.gem(coin,4.,INK)
		_:
			for n in 8:
				var ray:=Vector2.from_angle(n*TAU/8.)
				h.draw_line(p+ray*9.,p+ray*(17. if n%2==0 else 13.),col,2.,true)
			h.gem(p,9.,col)
			h.gem(p,4.,INK)

func _color(icon:int)->Color:return Bench.RESOURCE[icon] if icon>=0 else TINT[-icon-1]

func _rows(h,l,v,origin:Vector2):
	var left:=Rect2(origin+Vector2(0,80),Vector2(426,514))
	skin._panel(h,left,h.BRASS)
	var step:=73. if l.page=="special" else minf(92.,486./v.rows.size())
	for i in v.rows.size():
		var row:Array=v.rows[i]
		var item:=Rect2(left.position+Vector2(14,14+i*step),Vector2(398,step-4.))
		var active:bool=i==l.selected
		var hot:bool=active or (not h.touch and item.has_point(h.hover))
		var tint:=_color(row[2])
		var mid:=item.get_center()
		h.zones["life_row%d"%i]=item
		h.draw_colored_polygon(h.bevel(item,8),Color(tint,.145 if hot else .026))
		h.rim(item,8,Color(tint,.86 if hot else .14),Color(tint,.55 if hot else .08))
		var c:=mid+Vector2(-161,0)
		h.gem(c,25.,Color(tint,.35 if hot else .18))
		h.gem(c,23.,INK)
		_icon(h,c,row[2],tint)
		skin._fitted(h,row[0],mid+Vector2(-123,-12),24,h.HIGHLIGHT if hot else h.IVORY,h.BODY,288,0.)
		skin._fitted(h,row[1],mid+Vector2(-123,14),18,SMOKE,h.BODY,288,0.)
		if active:h.gem(mid+Vector2(181,0),5,tint)
	if l.page=="special":
		var y:=left.position+Vector2(14,310)
		var accent:=Color(l.shop.Shops.Patterns.STYLES[l.city][3])
		h.grad(Rect2(y,Vector2(398,191)),Color(accent,.19),Color(accent,.025),true)
		if is_instance_valid(l.shop.portrait.view):
			h.draw_texture_rect(l.shop.portrait.view.get_texture(),Rect2(y+Vector2(0,1),Vector2(164,189)),false)
		var center:=y+Vector2(271,0)
		var keeper:Array=l.shop.LIST[l.city]
		skin._fitted(h,keeper[0],center+Vector2(0,37),39,h.HIGHLIGHT,h.TITLE,229)
		skin._fitted(h,keeper[1].capitalize(),center+Vector2(0,76),21,accent,h.BODY,225)
		for i in 36:
			var dot:=center+Vector2((i%12-5.5)*17,111+21*(i/12))
			h.gem(dot,8,accent if i==l.city else Color(h.BRASS,.58))
			h.gem(dot,6,h.HIGHLIGHT if l.shop.stamps.has(i) else INK)
			if i==l.city:h.gem(dot+Vector2(0,9),2,accent)
	elif v.rows.size()<4:
		var y:float=left.position.y+step*v.rows.size()+21.
		var rect:=Rect2(Vector2(left.position.x+20,y),Vector2(386,left.end.y-y-20))
		_map(h,l,rect)
	elif v.rows.size()==4:
		h.linework(Vector2(left.get_center().x,left.end.y-64.),92.)

# The same north-up chart and origin used by the world atlas.
func _map(h,l,rect:Rect2):
	var tex:=Bench.MAP.get_size()
	var start:Vector2=l.w.data.pixel(l.w.pos() if l.w.active else l.w.center(l.city))
	var dest:=start
	if not l.order.is_empty():
		dest=l.w.data.pixel(l.order.site if l.is_escort() and l.order.stage==2 else l.w.center(l.order.to))
	var span:Vector2=(dest-start).abs()+Vector2(152,136)
	var scale:=clampf(maxf(span.x/rect.size.x,span.y/rect.size.y),1.1,minf(tex.x/rect.size.x,tex.y/rect.size.y))
	var crop:=rect.size*scale
	var uv:=Rect2(((start+dest)*.5-crop*.5).clamp(Vector2.ZERO,tex-crop),crop)
	h.draw_texture_rect_region(Bench.MAP,rect,uv,Color("b8b8ba"))
	h.draw_rect(rect,Color("101c2440"))
	h.draw_rect(rect,h.BRASS,false,1.)
	var p:=rect.position+(start-uv.position)/scale
	var q:=rect.position+(dest-uv.position)/scale
	if p.distance_squared_to(q)>36.*36. and rect.grow(-14).has_point(q):
		var mid:=p.lerp(q,.5)
		h.draw_dashed_line(p,q,h.INK,4.,9.,true,true)
		h.draw_dashed_line(p,q,h.HIGHLIGHT,2.,9.,true,true)
		h.gem(q,13,h.INK)
		h.gem(q,10,WHEAT)
		h.gem(q,4,h.INK)
		h.gem(mid,3,h.HIGHLIGHT)
	if rect.grow(-10).has_point(p):
		h.draw_circle(p,12.,h.INK,true,-1.,true)
		h.draw_circle(p,9.,JADE,false,2.,true)
		h.gem(p,5.,JADE)

func _wrapped(font,content:String,px:int,width:int)->Array:
	var lines:=[]
	var buffer:=""
	for word in content.split(" ",false):
		var next:=buffer+" "+word if not buffer.is_empty() else word
		if font.get_string_size(next,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width:
			lines.append(buffer)
			buffer=word
		else:buffer=next
	if not buffer.is_empty():lines.append(buffer)
	return lines

func _detail(h,l,v,origin:Vector2):
	var icon:int=v.rows[l.selected][2]
	var tint:=_color(icon)
	var box:=Rect2(origin+Vector2(440,80),Vector2(776,514))
	var center:=box.position+Vector2(388,0)
	skin._panel(h,box,h.BRASS)
	h.grad(box.grow(-10),Color(tint,.09),Color(tint,0.),true)
	var seal:=center+Vector2(0,50)
	for sign_x in [-1,1]:
		h.draw_line(seal+Vector2(45*sign_x,0),seal+Vector2(200*sign_x,0),Color(tint,.48),1.,true)
		h.gem(seal+Vector2(200*sign_x,0),3.,tint)
		h.gem(seal+Vector2(47*sign_x,0),4.,tint)
	h.gem(seal,34.,tint)
	h.gem(seal,32.,INK)
	h.draw_circle(seal,25.,Color(tint,.35),false,1.,true)
	if l.page=="special" and l.selected in [0,2]:
		var goods:Array=l.shop.LIST[l.city]
		if l.selected==0:
			l.g.crafting.icon(h,goods[7],seal+Vector2.LEFT*14,23.)
			l.g.crafting.icon(h,goods[8],seal+Vector2.RIGHT*14,23.)
		else:l.g.crafting.icon(h,goods[8],seal,24.)
	else:_icon(h,seal,icon,tint)
	skin._fitted(h,v.heading,center+Vector2(0,113),42,h.HIGHLIGHT,h.TITLE,716)
	var px:=23
	var lines:=_wrapped(h.BODY,v.text,px,676)
	while lines.size()>4 and px>17:
		px-=1
		lines=_wrapped(h.BODY,v.text,px,676)
	for i in lines.size():h.words(lines[i],center+Vector2(0,223.+(i-(lines.size()-1)*.5)*31.),px,h.IVORY)
	var plaque:=Rect2(box.position+Vector2(38,305),Vector2(700,104))
	h.draw_colored_polygon(h.bevel(plaque,10),Color("050910ab"))
	h.rim(plaque,10,Color(tint,.33),Color(tint,.2))
	for i in v.facts.size():
		var y:float=357+(i-(v.facts.size()-1)*.5)*31
		skin._fitted(h,v.facts[i],center+Vector2(0,y),22,tint if i==0 else h.IVORY,h.BODY,675)
	if v.actions.is_empty():
		h.linework(center+Vector2(0,456),151.)
		return
	for i in v.actions.size():
		var action:Array=v.actions[i]
		var counts:int=v.actions.size()
		var x:float=(i-(counts-1)*.5)*(356. if counts<3 else 237.)
		var width:float=495. if counts==1 else (344. if counts==2 else 226.)
		h.button("life_"+action[0],action[1],center+Vector2(x,457),width,i==0,65.)

func paint(h,l,v):
	var u:Vector2=((h.size-Vector2(1216,676))*.5).round()
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("050910dd"))
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	if l.page=="market":h.button("life_go_special",l.shop.label(l),u+Vector2(207,39),408,true,64)
	else:skin._fitted(h,v.title,u+Vector2(4,38),46,h.IVORY,h.TITLE,420.,0.)
	skin._fitted(h,l.w.hub_name(l.city),u+Vector2(676,39),33,h.HIGHLIGHT,h.TITLE,464.)
	skin._fitted(h,"Серебро   %d"%l.g.town.data.silver,u+Vector2(1209,39),24,h.GOLD,h.BODY,295.,1.)
	_rows(h,l,v,u)
	_detail(h,l,v,u)
	var tip:String=v.tip
	var color:=SMOKE
	if tip.is_empty():tip="%s    ·    Репутация в городе   %d"%[l.Lore.BADGES[l.reputation_rank()],l.reputation[l.city]]
	if not l.message.is_empty() and v.text!="«"+l.message+"»":
		tip=l.message
		color=skin.BAD if l.bad else skin.GOOD
	skin._fitted(h,tip,u+Vector2(4,638),21,color,h.BODY,957.,0.)
	h.button("life_back","Назад",u+Vector2(1106,637),216,false,62)
