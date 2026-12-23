extends RefCounted

const DARK=Color("09171ff2")
const COOL=Color("8cdecb")
const WARM=Color("ffc583")
const LINE=Color("627476")
const FOG=Color("b1c8cc")

func card(h,b:Rect2,edge:Color):
	h.draw_colored_polygon(h.bevel(b,10),DARK)
	h.rim(b,10,edge,Color("3d4d4b"))

func lens(h,p:Vector2,dark:bool):
	if dark:
		h.draw_circle(p,11,COOL)
		h.draw_circle(p+Vector2(4,-4),9,DARK)
	else:
		h.draw_circle(p,7,WARM)
		for j in 8:
			var r:=Vector2.RIGHT.rotated(j*PI*.25)
			h.draw_line(p+r*10.,p+r*14.,WARM,2.,true)

func tag(w,h,p:Vector2,width:float,sneak:bool):
	var r:=Rect2(p-Vector2(width*.5,27),Vector2(width,54))
	for other in h.zones.values():
		if r.intersects(other):return
	var id:="watch_sneak" if sneak else "watch_open"
	h.zones[id]=r
	var tint:=COOL if (w.sneaking if sneak else w.night()) else WARM
	card(h,r,tint)
	if not sneak:lens(h,r.position+Vector2(25,27),w.night())
	var t:String=("Встать" if w.sneaking else "Красться") if sneak else "Дозор  "+w.clock()
	w.g.wild.atlas._fit(h,t,p+Vector2(0 if sneak else 15,0),width-(16 if sneak else 48),19,tint)
	if sneak and w.sneaking:
		h.draw_rect(Rect2(r.position.x+9,r.end.y-9,width-18,4),LINE)
		h.draw_rect(Rect2(r.position.x+9,r.end.y-9,(width-18)*w.suspicion,4),WARM)

func hud(w,h):
	var g=w.g
	if g.wild.harvest.active() or g.siege.active:return
	var x:float=h.size.x*.5
	if w.sneaking:_vision(w,h)
	if w.local():
		tag(w,h,Vector2(x+345 if g.locals.active else h.size.x-825,53),186,false)
	elif w.covert() and not w.alert():
		if w.wilds():tag(w,h,Vector2(x-85,52),186,false)
		if not g.stable.is_mounted():
			var center:=Vector2(x+85,52)
			if g.locals.active:center=Vector2(x+315,51)
			if g.trail.active:center=Vector2(x+258,52)
			tag(w,h,center,130,true)

# Clip each wedge against the same walls used by the line-of-sight test.
# Triangles are separate so a column between two rays leaves a real gap.
func _vision(w,h):
	var g=w.g
	var hero:Vector2=g.xz(g.hero.position)
	var drawn:=0
	var ink:=COOL.lerp(WARM,w.suspicion)
	for f in g.foes:
		if drawn>=4:break
		if f.dead or f.active or f.kind=="boss":continue
		if g.trail.active and not f.get("road19",false):continue
		var p:Vector2=g.xz(f.node.position)
		if p.distance_squared_to(hero)>100. or not g.camera.is_position_in_frustum(f.node.position):continue
		var o:Vector2=g.camera.unproject_position(f.node.position)
		var prev:=o
		var dist:float=w.reach(f)
		for i in 9:
			var d:=Vector2.UP.rotated(-f.node.rotation.y+(i-4)*.2471)
			var far:=dist
			var cover=g.elements.props.obstruction(p,p+d*far,.06)
			if cover!=null:far*=cover.t
			if not g.clear_path(p,p+d*far,.12):
				var low:=0.
				for k in 4:
					var mid:=(low+far)*.5
					if g.clear_path(p,p+d*mid,.12):low=mid
					else:far=mid
				far=low
			var tip:Vector2=g.camera.unproject_position(g.floor_pos(p+d*far,.05))
			if i>0 and absf((prev-o).cross(tip-o))>1.:
				h.draw_colored_polygon(PackedVector2Array([o,prev,tip]),Color(ink,.104))
				h.draw_line(prev,tip,Color(ink,.54),1.25,true)
			if i==0 or i==8:h.draw_line(o,tip,Color(ink,.37),1.3,true)
			prev=tip
		drawn+=1
	var center:Vector2=g.camera.unproject_position(g.hero.position)+Vector2(0,39)
	h.draw_rect(Rect2(center-Vector2(56,4),Vector2(112,8)),DARK)
	h.draw_rect(Rect2(center-Vector2(54,2),Vector2(108*w.suspicion,4)),ink)
	h.words("Тихий шаг" if w.suspicion<.1 else "Подозрение %d%%"%int(w.suspicion*100),center+Vector2(0,17),16,ink)

func draw(w,h):
	var g=w.g
	var i:int=w.area()
	var s:Vector2=h.size
	var c:=s*.5
	var a=g.wild.atlas
	var city=g.politics
	var owner:int=city.owner(i)
	var tint:Color=city.color(owner)
	var damage:int=city.damage[i]
	var dark:bool=w.night()
	h.grad(Rect2(Vector2.ZERO,s),Color("112835"),Color("081318"),true)
	h.draw_leather(Rect2(Vector2.ZERO,s))
	var origin:=c-Vector2(540,316)
	card(h,Rect2(origin,Vector2(1080,632)),h.BRASS)
	var left:=origin+Vector2(277,0)
	var right:=origin+Vector2(799,0)
	h.words("Городской дозор",origin+Vector2(42,53),39,h.IVORY,h.TITLE,0)
	lens(h,origin+Vector2(496,52),dark)
	h.words("День %d   ·   %s"%[w.day(),w.clock()],origin+Vector2(607,52),21,COOL if dark else WARM)
	h.button("watch_back","К игре",origin+Vector2(948,54),192,false,55)
	h.draw_line(origin+Vector2(34,99),origin+Vector2(1046,99),LINE,1.)
	h.draw_line(origin+Vector2(540,130),origin+Vector2(540,514),Color(LINE,.67),1.)
	a._fit(h,g.wild.hub_name(i),left+Vector2(0,146),465,33,h.IVORY,true)
	a._fit(h,"Караул  ·  "+city.clan(owner),left+Vector2(0,190),460,21,tint)
	var condition:String="Ворота разбиты" if damage>=60 else ("Идёт ремонт" if damage>0 else "Стены целы")
	a._fit(h,condition+"   ·   Прочность %d%%"%(100-damage),left+Vector2(0,232),467,21,WARM if damage>0 else COOL)
	h.draw_rect(Rect2(left+Vector2(-216,255),Vector2(432,7)),Color("2a3d40"))
	h.draw_rect(Rect2(left+Vector2(-216,255),Vector2(432*(1.-damage*.01),7)),COOL if damage==0 else WARM)
	var effect:String="Крепость   ·   ворота +%d   ·   стража %d/5"%[w.defense(i),city.power(i)]
	a._fit(h,effect,left+Vector2(0,296),460,20,FOG)
	var scene:String="Смена у ворот. Ловчие выходят на охоту." if dark else "Ремесленники у лавок. Дозор в пути."
	if i==0 and g.trail.ending()>=0:scene=["Ива читает список перед горожанами.","Караул принял устав капитана.","Соседи сами несут ночную вахту.","Застава верит подложной печати."][g.trail.ending()]
	a._fit(h,scene,left+Vector2(0,336),474,20,h.IVORY)
	a._fit(h,"Ремонт за 3 древесины и 2 руды  ·  +35%" if damage>0 else "Полный ремонт зажигает огни на стене.",left+Vector2(0,393),466,19,FOG)
	if damage>0 and w.at_shop():h.button("watch_repair","Восстановить стены",left+Vector2(0,462),404,true,62)
	else:
		var action:="К торговцу" if not w.at_shop() else ("До рассвета" if dark else "До сумерек")
		h.button("watch_walk" if not w.at_shop() else "watch_rest",action,left+Vector2(0,462),390,false,62)
	h.words("Ночная лавка",right+Vector2(0,146),33,h.IVORY,h.TITLE)
	h.words("18:00 – 06:00    ·    Серебро %d"%g.town.data.silver,right+Vector2(0,190),20,WARM)
	a._fit(h,"Покров приглушает шаги на три минуты." if w.veil<=0 else "Покров действует ещё %d с"%ceili(w.veil),right+Vector2(0,239),455,20,FOG)
	var open:bool=dark and w.at_shop() and w.sale!=w.shift()
	if open:
		h.button("watch_veil","Покров   ·   %d серебра"%w.price(),right+Vector2(0,302),400,true,57)
		h.button("watch_goods","Эссенция   ·   %d серебра"%(w.price()+5),right+Vector2(0,374),400,false,57)
	else:
		a._fit(h,"Красться можно пешком вне боя.",right+Vector2(0,299),466,21,COOL)
		a._fit(h,"За стеной или за спиной тебя не видно.",right+Vector2(0,336),466,19,FOG)
		a._fit(h,"Атака или шаг вплотную выдаст тебя.",right+Vector2(0,370),466,19,FOG)
	if w.shelter() and (damage>0 or not w.at_shop()):
		h.button("watch_rest","До рассвета" if dark else "До сумерек",right+Vector2(0,462),390,false,60)
	else:a._fit(h,"Ночью твои движения труднее заметить.",right+Vector2(0,462),463,19,COOL)
	h.draw_line(origin+Vector2(34,529),origin+Vector2(1046,529),LINE,1.)
	a._fit(h,w.report(),origin+Vector2(540,558),993,20,h.IVORY)
	var tip:String="Отдых меняет время суток. Походы и осады продолжаются только в пути."
	a._fit(h,tip if w.feedback.is_empty() else w.feedback,origin+Vector2(540,595),990,19,COOL)
