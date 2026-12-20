extends "res://wild/tales/panel.gd"

const DARK:=Color("0b1419")
const INK:=Color("111f25")
const BRASS:=Color("b48955")

# Family crests mirror the hazards. Points, arcs and connecting bars share the
# same size even at the narrowest supported landscape aspect ratio.
func _crest(h,p:Vector2,i:int,tint:Color):
	h.draw_circle(p,33.,DARK)
	h.draw_circle(p,32.,Color(tint,.52),false,1.7,true)
	h.draw_arc(p,28.,-.88,PI+.32,36,Color(tint,.29),2.5,true)
	var paths:Array
	match i:
		0:paths=[[-1,15,-9,-2,-8,-19],[-9,-2,-17,-7,-20,-13],[-12,-4,-16,-18]]
		1:paths=[[0,19,-7,8,-7,-4,0,-13],[0,-18,-12,-12,-19,-2,-16,3],[-7,1,-16,11,-12,16]]
		2:paths=[[0,-20,-6,-4,-16,-11,-10,7,0,19],[-10,7,-4,9],[-6,-4,0,1]]
		_:paths=[[0,20,-15,11,-13,-3,-6,4,-8,-8,0,-20],[0,17,-5,11,0,2]]
	for path in paths:
		for side in [-1,1]:
			var line:=PackedVector2Array()
			for n in range(0,path.size(),2):line.append(p+Vector2(side*path[n],path[n+1]))
			h.draw_polyline(line,tint,2.35,true)
			h.gem(line[-1],2.5,LIGHT)

func draw(d,h):
	var g=d.g
	var w=g.wild
	var c:Vector2=h.size*.5
	var o:=c-Vector2(587,327)
	var epoch:int=d.cycle()
	var remain:=ceili(d.PERIOD-fmod(w.travel_time,d.PERIOD))
	var now:Vector2=w.pos() if w.active else w.center(g.locals.area())
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("060b10ee"))
	var b:=Rect2(o,Vector2(1174,654))
	h.draw_colored_polygon(h.bevel(b,18),DARK)
	h.rim(b,18,BRASS,Color("503821"))
	h.words("Мировые боссы",o+Vector2(43,48),47,LIGHT,h.TITLE,0.)
	h.words("До смены стоянок   %02d мин %02d с"%[floori(remain/60.),remain%60],o+Vector2(1130,46),22,MIST,h.BODY,1.)
	_bar(h,o+Vector2(43,87),1088)
	for i in 4:
		var rect:=Rect2(o+Vector2(38,108+109*i),Vector2(507,98))
		var p:=rect.position
		var tint:Color=d.COLORS[i] if d.ready(i) else DULL
		h.draw_colored_polygon(h.bevel(rect,10),DARK.lerp(tint,.145) if i==d.selected else INK)
		h.rim(rect,10,tint if i==d.selected else Color("2c3940"),Color("242e32"))
		h.zones["danger_pick_%d"%i]=rect
		_crest(h,p+Vector2(53,49),i,tint)
		_fit(h,d.NAMES[i],p.x+109,p.y+32,292,tint,h.TITLE,31,0.)
		h.words("Ур. %d"%d.rank(i,epoch),p+Vector2(481,34),20,LIGHT,h.BODY,1.)
		_fit(h,w.hub_name(d.area(i,epoch)),p.x+109,p.y+68,260,MIST,h.BODY,19,0.)
		var offset:int=ceili(now.distance_to(d.spot(i,epoch)))
		h.words("%d м"%offset if d.ready(i) else "Победа",p+Vector2(481,68),18,tint,h.BODY,1.)
	var i:int=d.selected
	var tint:Color=d.COLORS[i]
	var x:=o+Vector2(592,0)
	h.words(d.SPELLS[i],x+Vector2(0,142),37,tint,h.TITLE,0.)
	var phase:=" Когда у босса остаётся половина здоровья, каждый удар магией повторяется."
	if i==2:phase=" Волк сразу бьёт дважды, второй раз поперёк первого следа."
	_paragraph(h,d.COUNTER[i]+phase,x+Vector2(0,184),530.,132.)
	_bar(h,x+Vector2(0,330),530.)
	h.words("Добыча",x+Vector2(0,370),32,LIGHT,h.TITLE,0.)
	h.words("Побед   %d"%d.wins[i],x+Vector2(530,370),20,MIST,h.BODY,1.)
	h.words("Жемчуг ×%d   ·   Кристалл ×2   ·   Эссенция ×3"%(2 if d.wins[i]==0 else 1),x+Vector2(0,415),21,LIGHT,h.BODY,0.)
	h.words("%d опыта   ·   %d серебра"%[175+d.rank(i,epoch)*5,44+d.rank(i,epoch)],x+Vector2(0,453),21,DULL,h.BODY,0.)
	var lock:String=d.locked()
	var note:String=lock if lock!="" else ("Выше твоего уровня. Запасись зельями." if d.rank(i,epoch)>g.town.level()+4 else "Маршрут ведёт к стоянке в открытом мире.")
	_fit(h,note,x.x,x.y+513,536.,Color("f3bb87") if lock!="" else MIST,h.BODY,20,0.)
	h.button("danger_back","Назад",o+Vector2(166,596),251,false,62)
	if lock=="":h.button("danger_walk","К месту охоты",x+Vector2(352,596),368,true,62)
	else:_fit(h,"Стоянки меняются каждые 12 минут в открытом мире.",x.x+530,x.y+596,540.,DULL,h.BODY,18,1.)
