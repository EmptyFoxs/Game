extends RefCounted

# A voluntary tool for each repeat expedition. No changes to the first
# descent, secret rooms, rewards, gate conditions or collision masks.
const Stand=preload("res://delves/stand34.gd")
const TITLE=["","Ударить в гонг","Взять два клина","Взять компас"]
const HELP=["","Ветеран услышал гонг. Жди его здесь или перехвати в проходе.","У края шипов нажми «Заклинить». С собой два клина.","Компас ведёт к дозору. Оставь сундуки до зачистки ради премии."]
const JADE=Color("54eabf")
var mode:int
var base:MeshInstance3D
var part:MeshInstance3D
var needle:MeshInstance3D
var tier:=-1
var age:=0.
var swing:=0.
var target:={}
var left:=-1
var pin:=-1
var stock:=2
var scan:=0.
var bearing:=Vector2.INF
var guide_delay:=0.
var pursuit:=PackedVector2Array()
var goal:=Vector2.INF

# Follow a stable corridor until the next bend. Re-solving every few
# frames on opposite sides of a grid seam can make the guard turn back.
# Combat (including dodges, knockback and ranged AI) stays with the game.
func answer(l,f:Dictionary,dt:float)->bool:
	if mode!=1 or not f.get("veteran",false) or not l.done("r34_start") or l.g.grace>0.:return false
	var p:Vector2=l.g.xz(f.node.position)
	var end:Vector2=l._pos()
	if f.stun>0. or f.wind>0. or f.shove.length_squared()>.0001 or (p.distance_squared_to(end)<100. and l.clear_path(p,end,.05)):
		pursuit.clear()
		return false
	while not pursuit.is_empty() and p.distance_squared_to(pursuit[0])<.024:pursuit.remove_at(0)
	if pursuit.is_empty() or end.distance_squared_to(goal)>2.25 or not l.clear_path(p,pursuit[0],.345):
		goal=end
		pursuit=l.nav.plan(p,end)
	if pursuit.is_empty():return false
	var to:Vector2=p.direction_to(pursuit[0])
	l.g.motion.foe(f,dt)
	f.clock+=dt
	f.cool=maxf(0.,f.cool-dt)
	l.g.motion.approach(f,to*minf(f.speed,p.distance_to(pursuit[0])*6.),to,dt)
	return true

static func point(nav,data:Dictionary)->Vector2:
	var a:Vector2=data.start
	var side:=1. if data.layout%2==1 else -1.
	for delta in [Vector2(3.,.5),Vector2(-3.,.5),Vector2(2.5,-1.),Vector2(-2.5,-1.),Vector2(2.5,.5)]:
		var pos:Vector2=a+delta*Vector2(side,1)
		if nav.clear(a,pos,.44):return pos
	return a+Vector2(2.,-.5)

func place(l):
	mode=l.data.mode
	var at:=point(l.nav,l.data)
	l.sites.r34_start={"key":"r34_start","title":TITLE[mode],"pos":at}
	_refresh(l)
	base.position=l.g.floor_pos(at)
	part.position=base.position+Vector3.UP*([0.,1.16,.65,1.06][mode])
	match mode:
		1:
			for f in l.g.foes:
				if f.get("veteran",false):
					target=f
					if l.done("r34_start"):f.active=true
					break
		2:
			for i in 2:
				if l.done("r34_wedge"+str(i)):stock-=1
			l.sites.r34_pin={"key":"r34_pin","title":"","pos":at}
		3:
			l.sites.r34_trail={"key":"r34_trail","title":"","pos":at}
			_balance(l)
	needle=l.hollows._mesh(l.root,Stand.new().arrow(mode),"Указатель")
	needle.hide()
	tick(l,0.,l.data.start)

func _refresh(l):
	var quality:int=l.g.detail_quality()
	if quality==tier:return
	tier=quality
	var body:=Stand.new().platform(mode,tier)
	var mobile:=Stand.new().mover(mode,tier)
	if not base:
		base=l.hollows._mesh(l.root,body,"Пост")
		part=l.hollows._mesh(l.root,mobile,"Привод")
	else:
		base.mesh=body
		part.mesh=mobile

func live()->bool:
	return not target.is_empty() and not target.dead and is_instance_valid(target.node)

func open_site(l,key:String)->bool:
	match key:
		"r34_start":return not l.done(key) and (mode!=1 or live()) and (mode!=3 or left>0)
		"r34_pin":return mode==2 and pin>=0 and stock>0 and not l.done("trap"+str(pin)) and l.near(key)
		"r34_trail":return mode==3 and l.done("r34_start") and live()
	return false

func _balance(l):
	left=l.g.alive_count()
	var amount:int=14+3*l.level+(20 if left==0 else 0)
	for key in ["chest","chest2"]:
		l.sites[key].title=("С премией" if left==0 else "Взять сейчас")+" · +"+str(amount)
	l.sites.r34_trail.title="К дозору · "+str(left)

func _track(l,p:Vector2):
	if l.g.alive_count()!=left:
		_balance(l)
		if left==0 and not (l.done("chest") and l.done("chest2")):
			l.g.note("Дозор пал. В каждом закрытом сундуке ещё 20 серебра.",3.)
	if not l.done("r34_start"):return
	if not live():
		if l.target=="r34_trail":l.stop()
		target={}
		guide_delay=0.
		if left==0:return
		var best:=INF
		for f in l.g.foes:
			if f.dead:continue
			var v:Vector2=l.g.xz(f.node.position)
			var route:PackedVector2Array=l.nav.plan(p,v)
			if route.is_empty():continue
			var dist:=p.distance_to(route[0])
			for i in range(1,route.size()):dist+=route[i-1].distance_to(route[i])
			if dist<best:
				best=dist
				target=f
	if live():l.sites.r34_trail.pos=l.g.xz(target.node.position)

func _aim(l,p:Vector2):
	if not live() or not l.done("r34_start"):
		needle.hide()
		return
	var dst:Vector2=l.g.xz(target.node.position)
	if p.distance_squared_to(dst)<6. or l.danger():
		needle.hide()
		return
	# An arrow pointing through a wall is misleading. Keep the first
	# bend of the walking route and reuse it between navigation probes.
	if guide_delay<=0. or p.distance_squared_to(bearing)<.12:
		guide_delay=.26
		bearing=Vector2.INF
		for q in l.nav.plan(p,dst):
			if p.distance_squared_to(q)>.12:
				bearing=q
				break
	if not bearing.is_finite():
		needle.hide()
		return
	var toward:Vector2=p.direction_to(bearing)
	needle.visible=true
	needle.position=l.g.floor_pos(p.move_toward(bearing,1.1),.12+.05*sin(age*4.))
	needle.rotation.y=atan2(toward.x,toward.y)

func _traps(l,p:Vector2):
	if not l.done("r34_start") or stock==0:return
	var nearest:=2.18
	var previous:=pin
	pin=-1
	for i in l.data.traps.size():
		var q:Vector2=l.data.traps[i]
		var d:=p.distance_to(q)
		if d>nearest or d<.85 or l.done("trap"+str(i)) or not l.clear_path(p,q,.04):continue
		nearest=d
		pin=i
	needle.visible=pin>=0
	if pin>=0:
		var at:Vector2=l.data.traps[pin]
		l.sites.r34_pin.pos=at
		l.sites.r34_pin.title="Заклинить · "+str(stock)
		needle.position=l.g.floor_pos(at,.64+.12*sin(age*5.))
		needle.rotation.x=PI*.5
		# Brake once at the lip of a trap if the guide would run over it.
		# Direct input and a second deliberate order always take priority.
		if previous!=pin and not l.trail.is_empty() and not l.danger():
			if Geometry2D.get_closest_point_to_segment(at,p,l.trail[0]).distance_squared_to(at)<.72:
				l.stop()
				l.g.note("Впереди шипы. Заклини плиту или перекатись.",3.)

func tick(l,dt:float,p:Vector2):
	age+=dt
	_refresh(l)
	swing=maxf(0.,swing-dt)
	guide_delay-=dt
	match mode:
		1:
			part.rotation.x=(1.-cos(age*1.7))*.026+sin((1.65-swing)*14.)*swing*.31
			_aim(l,p)
		2:
			part.rotation.x=-.4*float(2-stock) if l.done("r34_start") else .48
			_traps(l,p)
		3:
			scan-=dt
			if scan<=0. or (not target.is_empty() and target.dead):
				_track(l,p)
				scan=.27
			_aim(l,p)
			part.rotation.z=.29 if left>0 else 0.
			if live():
				var v:Vector2=l.g.xz(target.node.position)-l.sites.r34_start.pos
				part.rotation.y=atan2(v.x,v.y)

func use(l,key:String):
	if not open_site(l,key) or not l.near(key):return
	if key=="r34_trail":
		target.active=true
		return
	if key=="r34_pin":
		l._mark("r34_wedge"+str(2-stock))
		l._mark("trap"+str(pin))
		l.hollows.disarm(pin)
		stock-=1
		needle.hide()
		pin=-1
		l.g.note("Проход безопасен. Остался один клин." if stock==1 else "Клинья кончились. Перекат защитит от остальных шипов.",3.)
	else:
		l._mark(key)
		if mode==1:
			swing=1.65
			target.active=true
		if mode==3:_track(l,l._pos())
		l.g.note(HELP[mode],4.)
	l.g.ring(l.sites[key].pos,1.24,JADE,.64)
	l.g.sound.play(["","signal","parry","chime"][mode])
	l.g.save_game()
