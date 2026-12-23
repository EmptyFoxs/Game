extends RefCounted

const MAP=preload("res://drumir.png")
const BACK:=Color("0a1018")
const WARM:=Color("ffb16e")
const COLD:=Color("93d6ec")
const PALE:=Color("c4d2d3")
const GOOD:=Color("92e3bb")
const BAD:=Color("ff9880")
const TIDE:=Color("68ebc1")
const LINES:=[WARM,COLD,TIDE]
const RESOURCE:=[Color("b1c7d4"),Color("c28552"),Color("e5996f"),Color("c8c692"),Color("67caf1"),Color("c09afd"),TIDE]
const HINT:=[
	"Руда • Ищи жилы в копях или загляни на рынок поселения.",
	"Древесина • Руби деревья в Зелёном лесу или купи на рынке.",
	"Шкуры • Добывай в лесу и в боях со зверями. Проверь рынок.",
	"Лён • Собирай на полях за воротами и в болотах. Проверь рынок.",
	"Кристалл • Ищи в шахтах и среди ледников. Проверь рынок.",
	"Эссенция • Побеждай главарей и исследуй глушь. Проверь рынок.",
	"Жемчуг • Ищи сундуки в море, зажигай маяки и побеждай хранителей островов."]

func _fitted(h,content:String,p:Vector2,px:int,col:Color,font,width:float,align:=.5):
	while px>16 and font.get_string_size(content,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width:px-=1
	h.words(content,p,px,col,font,align)

func _panel(h,b:Rect2,border:Color):
	var body:=b.grow(-5)
	h.draw_colored_polygon(h.bevel(b.grow(3),16),Color("03070bbb"))
	h.draw_colored_polygon(h.bevel(b,14),BACK)
	h.draw_texture_rect(h.leather,b.grow(-7),true,Color(1.,.88,.75,.052))
	h.rim(b,14,border,Color(border,.66))
	h.rim(body,10,Color(border,.26),Color(border,.14))

func _chip(h,cmd:String,p:Vector2,size:Vector2,title:String,tint:Color,active:bool,check:=false):
	var b:=Rect2(p-size*.5,size)
	var border:Color=tint if active else h.BRASS
	h.draw_colored_polygon(h.bevel(b,8),Color(border,.21 if active else .08))
	h.rim(b,8,border,Color(border,.62))
	h.zones[cmd]=b
	_fitted(h,title,p,31 if title in ["‹","›"] else 22,tint if active else h.IVORY,h.BODY,size.x-10)
	if check:h.gem(p+Vector2(size.x*.5-17,0),6,GOOD)

func _symbol(h,origin:Vector2,kind:int,col:Color,scale:float,job:int=0):
	if kind==0 and job==1:
		h.draw_line(origin+Vector2(-13,17),origin+Vector2(7,-7),col,4.,true)
		var k:=origin+Vector2(9,-10)
		h.draw_arc(k,11,-.5,PI+1.6,16,col,3.,true)
		h.gem(k,7,col)
		h.gem(k,3,col.lightened(.7))
		return
	if kind==0 and job==2:
		h.draw_line(origin+Vector2(-14,17),origin+Vector2(18,-18),col,3.,true)
		h.draw_arc(origin+Vector2(-8,9),9,-.6,PI*1.35,16,col,3.,true)
		h.draw_line(origin+Vector2(-15,0),origin+Vector2(1,14),col,3.,true)
		h.gem(origin+Vector2(-14,17),4,col)
		return
	var pts:Array
	match kind:
		0:pts=[[-14,15],[-7,6],[-15,-1],[-12,-4],[-5,1],[11,-17],[19,-19],[17,-10],[0,6],[5,11],[2,14],[-4,9],[-13,19]]
		1:pts=[[-19,-15],[-8,-19],[0,-8],[8,-19],[19,-15],[13,-3],[9,-4],[12,14],[0,20],[-12,14],[-9,-4],[-13,-3]]
		2:pts=[[-18,-9],[-7,-1],[0,-18],[7,-1],[18,-9],[12,11],[0,15],[-12,11]]
		_:pts=[[-14,-11],[-7,-19],[7,-19],[14,-11],[13,-4],[18,18],[0,11],[-18,18],[-13,-4]]
	var path:=PackedVector2Array()
	for pt in pts:path.append(origin+Vector2(pt[0],pt[1])*scale)
	h.draw_colored_polygon(path,col)
	path.append(path[0])
	h.draw_polyline(path,col.lightened(.32),1.3,true)
	if kind>0:
		h.gem(origin+Vector2(0,3)*scale,6.*scale,BACK)
		h.gem(origin+Vector2(0,3)*scale,3.*scale,col.lightened(.57))
	else:h.draw_line(origin+Vector2(-2,3)*scale,origin+Vector2(13,-13)*scale,BACK,1.8,true)

func _resource(h,c:Vector2,index:int):
	var rgba:Color=RESOURCE[index]
	if index==6:
		# Nacre over a small, fluted shell.
		for i in range(-3,4):
			var ray:=Vector2.UP.rotated(i*.44)
			var foot:=c+Vector2(0,12)
			var end:=foot+ray*(26.-absf(i)*3.)
			h.draw_line(foot,end,rgba.darkened(.5 if i%2 else .21),6.,true)
			h.draw_circle(end,3.,rgba,true,-1,true)
		h.draw_circle(c+Vector2(0,3),11.,Color("295167"),true,-1,true)
		h.draw_circle(c+Vector2(0,2),9.,Color("a7cee3"),true,-1,true)
		h.draw_circle(c,7.,Color("ffe5de"),true,-1,true)
		h.draw_circle(c+Vector2(-2,-3),4.,Color.WHITE,true,-1,true)
		return
	var shape:Array
	match index:
		0:shape=[[-15,5],[-10,-10],[2,-14],[12,-7],[15,5],[5,13],[-7,12]]
		1:shape=[[-13,-8],[6,-13],[14,-6],[13,7],[-5,14],[-13,7]]
		2:shape=[[-16,-12],[-4,-7],[0,-11],[6,-7],[16,-12],[10,0],[15,13],[0,10],[-15,13],[-10,0]]
		3:shape=[[-13,12],[-7,-7],[8,-16],[11,-5],[6,9]]
		4:shape=[[-11,-2],[0,-17],[11,-3],[7,10],[-1,16],[-8,10]]
		_:shape=[[-10,1],[0,-16],[11,1],[8,11],[0,15],[-8,11]]
	var center:=c+Vector2(-2,-2)
	for j in shape.size():
		var a:Array=shape[j]
		var b:Array=shape[(j+1)%shape.size()]
		var color:=rgba.lerp(Color.WHITE,.34) if j==0 else (rgba if j<=2 else rgba.darkened(.24+j%2*.18))
		h.draw_colored_polygon(PackedVector2Array([c+Vector2(a[0],a[1]),c+Vector2(b[0],b[1]),center]),color)
	if index==5:h.gem(c+Vector2(0,3),5,Color("eedcff"))

func _stock(h,gear,b:Rect2):
	_fitted(h,"Мастерская",b.position+Vector2(2,34),43,h.IVORY,h.TITLE,200,0.)
	var sw:=(b.size.x-214)/7.
	for i in 7:
		var left:=b.position+Vector2(214+i*sw,0)
		var center:=left+Vector2(23,34)
		h.draw_line(left+Vector2(1,11),left+Vector2(1,55),Color(h.BRASS,.5),1.)
		_resource(h,center,i)
		_fitted(h,gear.label(i),left+Vector2(45,19),18,RESOURCE[i],h.BODY,sw-50.,0.)
		_fitted(h,str(gear.stock(i)),left+Vector2(45,45),23,h.IVORY,h.BODY,sw-50.,0.)
		h.zones["gear_info"+str(i)]=Rect2(left,Vector2(sw,66))

func _inventory(h,gear,b:Rect2):
	_panel(h,b,h.BRASS)
	var c:=b.get_center()
	var x:=b.position.x
	var top:=b.position.y
	h.words("На герое",Vector2(c.x,top+32),33,h.IVORY,h.TITLE)
	for i in 4:
		var r:=Rect2(x+16,top+62+i*77,b.size.x-32,70)
		var p:=r.get_center()
		var value:int=gear.worn[i]
		var selected:bool=i==gear.slot
		var tint:Color=LINES[gear.line(value)] if value>0 else h.GOLD
		var border:Color=h.HIGHLIGHT if selected else Color(h.BRASS,.66)
		h.draw_colored_polygon(h.bevel(r,9),Color(tint,.16 if selected else .03))
		h.rim(r,9,border,border)
		_symbol(h,Vector2(x+53,p.y),i,tint if value>0 or selected else h.BRASS,1.,gear.g.build.job)
		var rarity:int=gear.g.relics.rarity(i,value)
		var suffix:String=(" · "+gear.g.relics.label(i,rarity)) if rarity else ""
		_fitted(h,gear.SLOTS[i]+suffix,Vector2(x+86,p.y-15),18,gear.g.relics.HUE[rarity] if rarity else tint,h.BODY,b.size.x-112,0.)
		var title:String=gear.item_name(i,value) if value else "Без улучшений"
		_fitted(h,title,Vector2(x+86,p.y+13),22,h.IVORY if value else PALE,h.BODY,b.size.x-112,0.)
		h.zones["gear_slot"+str(i)]=r
	var count:Array=gear.pairs(gear.worn)
	for i in LINES.size():
		var tint:Color=LINES[i]
		var y:=top+386+29*i
		var txt:String=gear.LINES[i]+" • "+["урон","защита","бег"][i]
		_fitted(h,txt,Vector2(x+25,y),19,tint,h.BODY,b.size.x-139,0.)
		for j in 4:
			var crystal:=Vector2(b.end.x-94+18*j,y)
			h.gem(crystal,7,tint)
			if count[i]<=j:h.gem(crystal,5,BACK)
	h.words("2 вещи  +2%    •    4 вещи  +4%",Vector2(c.x,top+473),17,PALE)
	_fitted(h,"Лодка с «Приливом»  +10 / 20%",Vector2(c.x,top+496),17,TIDE,h.BODY,b.size.x-28)

func _doll(h,gear,b:Rect2,tex,tint:Color):
	var p:=b.get_center()
	var top:=b.position.y
	var r:=Rect2(p.x-168,top+16,336,430)
	h.grad(b,Color(tint,.035),Color(tint,.18),true)
	for i in 5:
		h.draw_arc(Vector2(p.x,top+235),142+5*i,0,TAU,92,Color(tint,.32 if i in [0,4] else .067),1.3,true)
	for j in 28:
		var a:=TAU*j/28
		h.gem(Vector2(p.x,top+235)+Vector2(cos(a),sin(a))*152,4 if j%7==0 else 2,tint)
	if tex:h.draw_texture_rect(tex,r,false)
	var y:=top+475
	_chip(h,"gear_turn_back",Vector2(b.position.x+29,y),Vector2(56,58),"‹",h.GOLD,false)
	_chip(h,"gear_turn",Vector2(b.end.x-29,y),Vector2(56,58),"›",h.GOLD,false)
	var wearing:bool=gear.worn[gear.slot]==gear.choice()
	if wearing:
		h.words("Надето",Vector2(p.x,y),22,GOOD)
	else:
		var trying:bool=gear.trying
		_chip(h,"gear_compare",Vector2(p.x,y),Vector2(b.size.x-132,58),"Примерка" if trying else "На герое",tint,trying)

func _stats(h,gear,b:Rect2):
	var before:Array=gear.bonuses(gear.worn)
	var after:Array=gear.bonuses(gear.preview())
	for i in 4:
		var c:=b.position+Vector2((i+.5)*b.size.x/4.,0)
		var delta:int=after[i]-before[i]
		var unit:="" if i==2 else "%"
		var value:="+"+str(after[i])+unit
		if delta:value=str(before[i])+unit+" › "+str(after[i])+unit
		h.words(gear.LABELS[i],c+Vector2(0,15),18,PALE)
		var tint:Color=GOOD if delta>0 else (BAD if delta<0 else h.IVORY)
		_fitted(h,value,c+Vector2(0,45),21,tint,h.BODY,b.size.x*.25-5.)
		if i>0:h.draw_line(c-Vector2(b.size.x/8.,-6),c-Vector2(b.size.x/8.,-52),Color(h.BRASS,.5),1.)

func _recipe(h,gear,b:Rect2,tint:Color):
	_panel(h,b,tint.darkened(.26))
	var c:=b.get_center()
	var left:=b.position.x+23
	var width:=b.size.x-46
	var top:=b.position.y
	var pick:int=gear.choice()
	var current:bool=gear.worn[gear.slot]==pick
	var kept:bool=gear.owns(gear.slot,pick)
	var missing:int=gear.missing()
	var locked:bool=gear.made[gear.design(gear.slot,gear.pattern)]<gear.tier-1
	var title:String=gear.item_name(gear.slot,pick)
	h.words(title,Vector2(c.x,top+36),34,tint,h.TITLE)
	for i in LINES.size():
		var p:=Vector2(left+(i+.5)*width/3.,top+97)
		_chip(h,"gear_line"+str(i),p,Vector2(width/3.-9,55),gear.LINES[i],LINES[i],i==gear.pattern)
	for i in 3:
		var p:=Vector2(left+(i+.5)*width/3.,top+160)
		var learned:bool=gear.owns(gear.slot,i+1+gear.pattern*3)
		_chip(h,"gear_grade"+str(i+1),p,Vector2(width/3.-9,51),gear.RANKS[i+1],tint,i+1==gear.tier,learned)
	var kind:="Бонусы снаряжения" if current else "Бонусы  •  сейчас  ›  после замены"
	h.words(kind,Vector2(c.x,top+211),18,tint)
	_stats(h,gear,Rect2(left,top+230,width,58))
	h.draw_line(Vector2(left,top+304),Vector2(left+width,top+304),Color(h.BRASS,.58),1.)
	if kept:
		h.words("Снаряжение надето" if current else "Есть в запасе",Vector2(c.x,top+345),27,GOOD,h.TITLE)
		var info:="Можешь снять и надеть его снова." if current else "Можно надеть без затрат материалов."
		var j:int=gear.temper.index(gear)
		var cut:int=gear.temper.cuts[j]
		if cut>=0:info=gear.temper.TITLES[cut]+"   ·   "+gear.temper.effect(gear.tier,cut,gear.temper.best[j])
		_fitted(h,info,Vector2(c.x,top+389),19,PALE,h.BODY,width-12)
	else:
		var recipe:Dictionary=gear.cost()
		var j:=0
		for i in recipe:
			var p:=Vector2(left+(j%2)*width*.5,top+339+floorf(j*.5)*50.)
			_resource(h,p+Vector2(22,0),i)
			_fitted(h,gear.label(i),p+Vector2(46,0),19,TIDE if i==gear.PEARL else PALE,h.BODY,105,0.)
			var qty:="%d / %d"%[gear.stock(i),recipe[i]]
			_fitted(h,qty,p+Vector2(width*.5-12,0),20,GOOD if gear.stock(i)>=recipe[i] else BAD,h.BODY,width*.5-168,1.)
			j+=1
	var p:=Vector2(c.x,top+463)
	if kept:
		h.button("gear_remove" if current else "gear_wear","Снять" if current else "Надеть",p-Vector2(width*.255,0),width*.46,not current,66)
		h.button("gear_forge","Перековать",p+Vector2(width*.246,0),width*.49,false,66)
	elif locked:
		h.button("gear_previous","Сначала нужна ступень "+gear.RANKS[gear.tier-1],p,width-10,false,66)
	elif missing>=0:
		h.button("gear_info"+str(missing)+"_need","Где добыть",p-Vector2(width*.255,0),width*.46,false,66)
		h.button("gear_forge","К закалке",p+Vector2(width*.246,0),width*.49,true,66)
	else:
		h.button("gear_forge","Выбрать закалку   ·   ур. %d"%gear.temper.LEVEL[gear.tier-1],p,width-10,true,66)

func paint(h,gear,tex):
	var screen:=Rect2(Vector2.ZERO,h.size)
	var texsize:=MAP.get_size()
	var crop:Vector2=screen.size/maxf(h.size.x/texsize.x,h.size.y/texsize.y)
	h.draw_texture_rect_region(MAP,screen,Rect2((texsize-crop)*.5,crop))
	h.draw_rect(screen,Color("08101be8"))
	h.draw_texture_rect(h.vignette,screen,false)
	var size:=Vector2(minf(h.size.x-64,1380),680)
	var origin:Vector2=((h.size-size)*.5).round()
	var all:=Rect2(origin,size)
	var tint:Color=LINES[gear.pattern]
	_stock(h,gear,all)
	var width:=roundf(size.x*.263)
	var slab:=roundf(size.x*.445)
	var other:=size.x-width-slab-34.
	_inventory(h,gear,Rect2(origin.x,origin.y+76,width,520))
	_doll(h,gear,Rect2(origin.x+width+17,origin.y+76,other,520),tex,tint)
	_recipe(h,gear,Rect2(all.end.x-slab,origin.y+76,slab,520),tint)
	h.button("gear_back","Назад",all.end-Vector2(106,33),208,false,61)
	h.button("rel15_open","Живое оружие",all.end-Vector2(351,33),251,false,61)
	h.button("gear_runes",gear.runes.caption(gear),all.end-Vector2(603,33),221,false,61)
	var info:="Нажми на ресурс вверху, чтобы узнать, где его искать."
	var color:=PALE
	if gear.help_id>=0:
		info=HINT[gear.help_id]
		color=RESOURCE[gear.help_id].lightened(.36)
	elif gear.notice!="":
		info=gear.notice
		color=GOOD
	var text_width:=size.x-741.
	if h.BODY.get_string_size(info,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x>text_width:
		var mid:=info.find(" ",int(info.length()*.47))
		_fitted(h,info.left(mid),origin+Vector2(8,633),20,color,h.BODY,text_width,0.)
		_fitted(h,info.substr(mid+1),origin+Vector2(8,658),20,color,h.BODY,text_width,0.)
	else:_fitted(h,info,origin+Vector2(8,647),22,color,h.BODY,text_width,0.)
