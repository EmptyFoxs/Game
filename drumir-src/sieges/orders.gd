extends RefCounted

const PANEL=Color("0d161ee3")
const GOLD=Color("eed49a")
const JADE=Color("79f6cf")
const RED=Color("ff8568")
const INK=Color("081013")
const SKY=Color("8cd7ff")

func paint(s,h):
	var g=s.g
	var atlas=g.wild.atlas
	var w:float=h.size.x
	var height:float=h.size.y
	var mid:=maxf(w*.5,529.)
	h.grad(Rect2(.0,.0,w,178.),Color("07141ede"),Color("08141d00"),true)
	atlas._stats(h,s.region)
	h.menu_icon("pause",Vector2(w-57.,51.))
	h.menu_icon("sound",Vector2(w-130.,51.))
	_tracker(s,h,mid,minf(474.,(mid-347.)*2.))
	_minimap(s,h)
	_units(s,h)
	_orders(s,h)
	if g.notice_time>0.:
		var note:=Rect2(mid-224.,128.,448.,38.)
		h.draw_colored_polygon(h.bevel(note,9),PANEL)
		atlas._fit(h,g.notice,note.get_center(),424.,18,h.IVORY)
	var a:Vector2=g.camera.unproject_position(g.hero.position)
	for point in g.locals.trail:
		var b:Vector2=g.camera.unproject_position(g.floor_pos(point,.1))
		h.draw_dashed_line(a,b,Color("f0da94b2"),2.6,8.)
		a=b
	var action:=""
	var key:="focus"
	if s.phase==0:
		key="ram"
		var nearby:bool=g.locals.near("ram")
		if s.defending:
			action="Укрепить ворота" if nearby else "К воротам"
		else:action="Ударить тараном" if nearby else "К тарану"
		if nearby and s.ram_wait>.0:action="Готовность · %.1f с"%s.ram_wait
	elif s.phase==1:
		action="К предводителю" if s.defending else "К коменданту"
	else:
		action="К знамени"
		if s.hero_pos().distance_to(s.fort.flag)<s.CAPTURE:
			action="Отбей круг!" if s.contested else ("Держись · %.1f с"%((1.-s.progress)*s.HOLD))
	if g.locals.near("exit"):
		action="Отступить"
		key="exit"
	var disabled:bool=s.phase==0 and g.locals.near("ram") and s.ram_wait>.0
	if not h.touch and s.phase==1 and not s.captain.is_empty() and s.hero_pos().distance_to(s._pos(s.captain))<3.:return
	var button_x:=w*.5
	if h.touch:button_x=clampf(button_x,410.,maxf(410.,w-535.))
	h.button("siege_"+key,action,Vector2(button_x,height-(72 if h.touch else 154)),309.,not disabled,62.)

func _tracker(s,h,x:float,width:float):
	var a=s.g.wild.atlas
	var box:=Rect2(x-width*.5,15.,width,103.)
	a._badge(h,box,PANEL,h.BRASS)
	var title:String=["Ворота","Предводитель" if s.defending else "Комендант","Знамя"][s.phase]
	var opponent:String=s.invader if s.defending else s.home
	var kind:="Оборона" if s.defending else "Штурм"
	a._fit(h,"%s   ·   %s   ·   %d/3"%[kind,opponent,s.phase+1],Vector2(x,36),width-24.,18,GOLD)
	var part:float=s.gate_hp/s.gate_max
	var tint:=JADE if s.defending else RED
	var metric:="%d / %d"%[ceili(s.gate_hp),ceili(s.gate_max)]
	if s.phase==0 and s.defending:metric="%d%%   ·   %d с"%[ceili(part*100.),ceili(s.PHASE_TIME-s.stage_time)]
	if s.phase==1 and not s.captain.is_empty():
		part=float(s.captain.hp)/s.captain.maximum
		metric="%d / %d"%[ceili(s.captain.hp),s.captain.maximum]
		tint=RED
	if s.phase==2:
		part=s.progress
		metric="%d%%"%floori(part*100.)
		title="Круг оспаривают" if s.contested else "Удерживай круг"
		tint=JADE
	if s.defending and s.claim>.001:
		title="Враг у знамени!"
		part=s.claim
		metric="%d%%"%floori(part*100.)
		tint=RED
	a._fit(h,title,Vector2(box.position.x+22,69),width-141.,28,h.IVORY,true,.0)
	a._fit(h,metric,Vector2(box.end.x-21,68),119.,19,tint,false,1.)
	_meter(h,Rect2(box.position.x+21.,91.,width-42.,10.),part,tint)
	for v in [-1,1]:h.gem(Vector2(x+v*width*.5,65.),6.,h.BRASS)

func _meter(h,box:Rect2,value:float,hue:Color):
	h.draw_rect(box.grow(2.),INK)
	h.draw_rect(box,Color("36414c"))
	if value>.0:h.grad(Rect2(box.position,Vector2(box.size.x*minf(1.,value),box.size.y)),hue.darkened(.38),hue)

func _minimap(s,h):
	var z:=clampf((h.size.y-450.)*.17+123.,131.,171.)
	var box:=Rect2(23.,178.,z+8.,z)
	s.g.wild.atlas._badge(h,box,PANEL,h.BRASS)
	var scale:float=(z-14.)/30.
	var center:=box.get_center()+Vector2.DOWN*scale
	var arena:Rect2=s.fort.bounds
	h.draw_rect(Rect2(center+arena.position*scale,arena.size*scale),Color("354245"))
	for b:Rect2 in s.g.locals.nav.walls:
		h.draw_rect(Rect2(center+b.position*scale,b.size*scale),Color("a79270") if b==s.fort.gate else INK)
	s.tide.minimap(h,center,scale)
	if s.region==19 and s.defending:s.g.saga.field.wing.minimap(s,h,center,scale)
	var flag:Vector2=center+s.fort.flag*scale
	h.draw_circle(flag,s.CAPTURE*scale,Color(GOLD,.19))
	h.draw_circle(flag,s.CAPTURE*scale,GOLD,false,1.3,true)
	h.gem(flag,5.,GOLD)
	h.gem(center+s.fort.engine*scale,5.,SKY)
	for a in s.squad:
		if not a.dead:h.draw_circle(center+s._pos(a)*scale,3.8,JADE)
	for f in s.g.foes:
		if not f.dead:h.draw_circle(center+s._pos(f)*scale,5.3 if f.kind=="boss" else 3.6,RED)
	var self_point:Vector2=center+s.hero_pos()*scale
	h.draw_circle(self_point,6.3,INK)
	h.draw_circle(self_point,4.7,h.IVORY)
	h.draw_line(self_point,self_point+s.g.face*9.,h.IVORY,2.,true)
func _units(s,h):
	var g=s.g
	# Hostile health and titles already come from the normal combat pass.
	for unit in s.squad:
		if unit.dead:continue
		var point:Vector3=unit.node.position+Vector3.UP*2.15
		if not g.camera.is_position_in_frustum(point):continue
		var p:Vector2=g.camera.unproject_position(point)
		if p.y<166. or p.x<213. and p.y<358. or p.x>h.size.x-244. and p.y<275.:continue
		h.gem(p-Vector2(36,0),4.,JADE)
		_meter(h,Rect2(p.x-27.,p.y-2.,54.,4.),float(unit.hp)/unit.maximum,JADE)

func _orders(s,h):
	var x:float=h.size.x-124.
	var g=s.g
	var living:=0
	for a in s.squad:
		if not a.dead:living+=1
	if s.gate69.ready(s):
		h.button("siege_tower69","Ворот · %d / 3"%s.gate69.teeth,Vector2(x-216.,128),204.,true,54.)
	var engine_text:="Дать залп" if g.locals.near("engine") else ("К катапульте" if s.catapult else "К баллисте")
	if s.para159.job==1:engine_text="Двойной залп" if g.locals.near("engine") else "К дальномеру"
	if s.fire_wait>.0:engine_text="Залп · %.1f с"%s.fire_wait
	h.button("siege_engine",engine_text,Vector2(x,128),204.,false,54.)
	if s.reserve21>=0 and not s._ended:
		h.button("siege_reserve21",g.lands21.ORDERS[s.reserve21],Vector2(x-216.,194),200.,true,54.)
	if living>0:
		var order:="К воротам" if s.phase==0 else "К знамени"
		if not s.following:order="За мной"
		h.button("siege_order","%s · %d"%[order,living],Vector2(x,194),204.,false,54.)
		h.words("Приказ отряду",Vector2(x,240),16,JADE)
