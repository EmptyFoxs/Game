extends RefCounted

# A trail ends at a permanent den. Both the den and the safe exit belong
# to the same district, even at a region border. Never tunnel out of combat.
var dens:={}
var target=null
var origin:=Vector2.ZERO
var region:=-1
var pulse:=0.
var paw:=Color("fcc46d")

func clear():
	target=null
	region=-1
	pulse=0.

func read_save(w,saved):
	dens.clear()
	if not saved is Dictionary:return
	for k in saved:
		var q=saved[k]
		if k is int and k>=0 and k<w.count() and q is Vector2 and q.is_finite() and w.inside(q) and w.region(q)==k and w.data.land(q):
			dens[k]=q

func label(m)->String:
	var w=m.g.wild
	if not w.active or w.sail():return "Взять след"
	var p:Vector2=w.pos()
	var i:int=w.region(p)
	if dens.has(i):
		if p.distance_to(dens[i])<2.35:return "К воротам"
		if p.distance_to(w.center(i)+w.START)<7.:return "В тайный ход"
		return "Найти ход"
	return "Идти по следу" if target!=null and region==i else "Взять след"

func begin(m):
	var g=m.g
	var w=g.wild
	if not w.active or w.sail():
		m.note="Ищи тропу в открытом мире на суше. Рядом с преградой медведь ударит лапой."
		return
	if w.danger():
		m.note="Сначала оторвись от погони."
		return
	var p:Vector2=w.pos()
	var i:int=w.region(p)
	var gate:Vector2=w.center(i)+w.START
	if dens.has(i):
		if p.distance_to(dens[i])<2.35 or p.distance_to(gate)<7.:
			var end:Vector2=gate if p.distance_to(dens[i])<2.35 else dens[i]
			w.last_hp=g.hp/g.max_hp
			w.last_mp=g.mana/g.max_mana
			w.remaining=g.potions
			w.waypoint=null
			m.order=0
			w.enter(end,true)
			g.ring(w.pos(),1.8,paw,.76)
			g.note("Лаз под корнями   ·   "+w.hub_name(i))
			return
		w.waypoint=dens[i]
		w.navigate(dens[i])
		m.order=0
		g.panel("")
		g.note("Гумунгус ведёт к тайному ходу. У входа открой «Спутники».",3.8)
		return
	if target!=null and region==i:
		w.navigate(target)
		g.panel("")
		g.note("Держись золотых следов")
		return
	# Lay a walkable line of paw prints. Test coasts separately from solid
	# colliders, since the player may switch to a boat, but a bear cannot.
	var forward:Vector2=w.center(i).direction_to(p)
	if forward.is_zero_approx():forward=Vector2.DOWN
	for radius in [15.,12.,9.,6.]:
		for k in 21:
			var q:Vector2=p+forward.rotated((1. if k%2 else -1.)*ceili(k*.5)*.293)*radius
			if w.region(q)!=i or q.distance_to(gate)<10. or not w.clear(p,q,.37) or not w.valid(q,.48):continue
			var land:=true
			for j in range(1,31):
				if not w.data.land(p.lerp(q,j/30.)):
					land=false
					break
			if not land:continue
			region=i
			target=q
			origin=p
			m.order=3
			g.panel("")
			g.note("Иди за медведем по золотым следам. Повтори приказ для автопути.",4.)
			return
	m.note="След обрывается на камнях. Отойди от ворот на поляну."

func tick(m,dt:float):
	if target==null:return
	var g=m.g
	var w=g.wild
	if not w.active or region!=w.region(w.pos()) or w.sail():
		clear()
		m.order=0
		return
	pulse+=dt
	if w.pos().distance_to(target)>1.63 or g.xz(m.actor.position).distance_to(target)>2.1 or w.danger():return
	var i:=region
	dens[i]=target
	g.ring(target,1.63,paw,.67)
	g.sparks(target,paw)
	clear()
	m.order=0
	m.trust=mini(6,m.trust+1)
	m.earn(3)
	g.emit_event("den",i,"bear")
	w.gain(20,12,[1])
	g.sound.play("loot")
	g.note("Тайный ход   ·   +12 серебра, руда. Коснись имени медведя и выбери «К воротам».",5.)

func hud(m,h):
	if target==null:return
	var g=m.g
	var axis:=origin.direction_to(target)
	var count:=ceili(origin.distance_to(target)/1.07)
	var area:=Rect2(Vector2(25,40),h.size-Vector2(50,120))
	for j in count:
		var q:=origin.lerp(target,float(j+1)/count)+axis.orthogonal()*(.15 if j%2 else -.15)
		var p:Vector2=g.camera.unproject_position(g.floor_pos(q,.08))
		if not area.has_point(p):continue
		var u:=p.direction_to(g.camera.unproject_position(g.floor_pos(q+axis*.23,.08)))
		var tint:=Color(paw,.68+.27*cos(pulse*5.-j*.73))
		h.draw_circle(p,5.,Color("39250e"),true,-1,true)
		h.draw_circle(p,3.7,tint,true,-1,true)
		for d in [-1.,0.,1.]:h.draw_circle(p+u.rotated(d*.68)*7.1,1.9,tint,true,-1,true)
	var point:Vector2=g.camera.unproject_position(g.floor_pos(target,.28))
	point=point.clamp(Vector2(226,186),h.size-Vector2(307,210))
	var distance:=ceili(g.wild.pos().distance_to(target))
	h.gem(point,11.,Color("27180a"))
	h.gem(point,8.,paw)
	h.words("Лаз   %d м"%distance,point+Vector2(0,-26),18,paw)
