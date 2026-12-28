extends RefCounted

# Bank coordinates describe the walkable landing. The smaller hull stops
# short of the wall. Its passenger moves with the wheel, not the collider.
const Ship=preload("res://mounts/ship.gd")
const Wake=preload("res://mounts/trail.gd")
const Spray=preload("res://mounts/spray.gd")
const ROW="bell29/rowing"
const WESTBOUND="bell29/westbound"
const EAST="bell29/east"
const DRAIN="bell29/drain"
const LIP=7.25
const MOOR=5.45
const FORD=2.1

class Waterline:
	var low:=false
	func land(p:Vector2)->bool:
		return absf(p.x)>=7.24 or absf(p.y)>=2.78 or (low and p.y>1.68)

var coast:=Waterline.new()
var aboard:=false
var vessel
var wake
var spray
var last:=Vector2.ZERO
var speed:=Vector2.ZERO
var yaw:=0.
var berth:=0.
var calling:=false
var approach:=false
var hop:=0.

func setup(l):
	coast.low=l.marks.has(DRAIN)
	vessel=Ship.new()
	vessel.build(l.root,0,1)
	wake=Wake.new()
	wake.setup(vessel.boat,Ship.BEAM[0],Ship.LENGTH[0],l.w.scenery.grain())
	spray=Spray.new()
	spray.setup(vessel.boat)
	speed=Vector2.ZERO
	calling=false
	approach=false
	hop=0.
	berth=MOOR if l.marks.has(EAST) else -MOOR
	var p:Vector2=l._pos()
	aboard=l.marks.has(ROW) and absf(p.x)<=8.1 and absf(p.y)<2.45
	if absf(p.x)<LIP and not _ford(p.y):aboard=true
	if aboard:
		l.marks[ROW]=true
		berth=MOOR*signf(p.x)
		last=_hull(p)
	else:
		l.marks.erase(ROW)
		last=Vector2(berth,0.)
	yaw=PI*.5*signf(berth)
	if aboard:yaw=PI*.5 if l.marks.has(WESTBOUND) else -PI*.5
	tick(l,0.)

func leave(l):
	if aboard and is_instance_valid(l.g.hero):l.g.hero.pose(0.,"idle",0.)
	aboard=false
	vessel=null
	wake=null
	spray=null

func _ford(z:float)->bool:
	return coast.low and absf(z-FORD)<=.34

func _hull(p:Vector2)->Vector2:
	return Vector2(clampf(p.x,-MOOR,MOOR),p.y*(1.-smoothstep(4.45,LIP,absf(p.x))))

func board(l)->bool:
	var p:Vector2=l._pos()
	var side:=1. if p.x>0. else -1.
	if aboard:
		if absf(p.x)<LIP:
			l.g.note("Подведи нос к краю причала")
			return false
		aboard=false
		berth=side*MOOR
		l.marks.erase(ROW)
		l.marks.erase(WESTBOUND)
		if side>0:l.marks[EAST]=true
		else:l.marks.erase(EAST)
		hop=-.32
		l.g.hero.pose(0.,"idle",0.)
		l.g.note("Швартов затянут. Можно идти.")
	else:
		if not l.near("bank" if p.x>0. else "boat"):return false
		if absf(p.x)<LIP or absf(p.y)>.94 or absf(p.x)>8.25:
			l.walk(Vector2(side*8.,0.))
			approach=true
			l.g.note("Сядь в лодку с края настила")
			return false
		berth=side*MOOR
		if absf(last.x-berth)>.2:
			calling=true
			l.g.note("Подтяни лодку за канат и сядь у настила")
			return false
		aboard=true
		hop=.32
		calling=false
		l.marks[ROW]=true
		l.g.dismiss()
		l.g.note("Веди лодку стиком. У берега выбери причал.",3.5)
	approach=false
	l.stop()
	speed=Vector2.ZERO
	l.g.motion.reset()
	l.g.destination=null
	l.g.attack_held=false
	l.g.buffer=0.
	l.g.phase=0.
	l.g.state="idle"
	tick(l,0.)
	l.g.save_game()
	return true

func slide(l,p:Vector2,d:Vector2,r:float)->Vector2:
	var q:Vector2=l.nav.slide(p,d,r)
	if aboard:
		# Keep the blade tips clear of the rock face. Let the ship slide
		# along a wall even when the player pushes the stick diagonally.
		var width:=1.-.64*smoothstep(4.5,LIP,absf(q.x))
		q.x=clampf(q.x,minf(p.x,-7.84),maxf(p.x,7.84))
		q.y=clampf(q.y,minf(p.y,-width),maxf(p.y,width*(.50 if coast.low else 1.)))
		return q
	if absf(q.x)>=LIP and q.x*p.x>=0.:return q
	if absf(p.x)<LIP and _ford(p.y):
		q.y=clampf(q.y,FORD-.34,FORD+.34)
	elif not _ford(q.y):
		q.x=LIP*signf(p.x)
	return q

func steer(l,dt:float):
	var g=l.g
	g.attack_held=false
	g.buffer=0.
	var intent:Vector2=l.drive(dt,g.move_dir).limit_length()
	var p:Vector2=l._pos()
	# Approach a selected jetty to the very edge; the indoor walker
	# normally stops 1.34 m before the pivot, still over water.
	if l.arrival and absf(p.x)<LIP and l.target in ["boat","bank"]:
		l.arrival=false
		intent=p.direction_to(l.sites[l.target].pos)
	var target:=intent*4.65 if hop<=.12 else Vector2.ZERO
	var gain:=1.-exp(-dt*(7.5 if intent.is_zero_approx() else 4.8))
	speed=speed.lerp(target,gain)
	if speed.length_squared()<.0004:speed=Vector2.ZERO
	var q:=slide(l,p,speed*dt,.345)
	g.hero.position=g.floor_pos(q)
	g.state="run" if q.distance_squared_to(p)>.000001 else "idle"
	g.destination=null

func tick(l,dt:float):
	if not vessel or not is_instance_valid(vessel.boat):return
	var g=l.g
	var p:Vector2=l._pos()
	if approach:
		if not g.move_dir.is_zero_approx():approach=false
		elif l.trail.is_empty() or absf(p.x)<8.2 and absf(p.y)<.60:
			approach=false
			if absf(p.x)>=LIP and absf(p.x)<8.25 and absf(p.y)<.94:
				board(l)
				return
	var point:=_hull(p) if aboard else last.move_toward(Vector2(berth,0.),dt*3.65)
	if calling and is_equal_approx(point.x,berth):
		calling=false
		if berth>0:l.marks[EAST]=true
		else:l.marks.erase(EAST)
		g.note("Лодка у причала")
		if absf(p.x-berth)<2.85 and absf(p.y)<.90 and absf(p.x)>=LIP:
			last=point
			board(l)
			return
	var delta:=point-last
	var pace:=delta.length()/maxf(dt,.001)
	last=point
	if pace>.1:
		if aboard:
			if delta.x<-.0008:l.marks[WESTBOUND]=true
			elif delta.x>.0008:l.marks.erase(WESTBOUND)
		yaw=lerp_angle(yaw,atan2(-delta.x,-delta.y),1.-exp(-dt*6.8))
	var axis:=Basis(Vector3.UP,yaw)
	var forward:=Vector2(-axis.z.x,-axis.z.z)
	var deck:Transform3D=vessel.motion(dt,pace>.1,point,forward,0.,-1.,pace)
	vessel.boat.transform=Transform3D(axis,Vector3(point.x,0.,point.y))*deck
	var quality:int=g.detail_quality()
	var tint:=Vector3(.56,.79,.88)
	wake.set_water(coast,quality,tint)
	spray.set_water(coast,quality,tint)
	wake.advance(dt,point,forward,vessel.force,0.,vessel.heel/Ship.BANK[0])
	spray.advance(g,vessel,dt,point,delta.length(),forward)
	if hop<0. and not g.move_dir.is_zero_approx():hop=0.
	if aboard or hop<0.:
		g.hero.rotation.y=yaw
		g.face=forward
		var seat:Transform3D=g.hero.global_transform.affine_inverse()*vessel.boat.global_transform.translated_local(Ship.SEAT)
		if not is_zero_approx(hop):
			var blend:=smoothstep(0.,.32,hop+.32 if hop<0. else .32-hop)
			seat.origin=Vector3(0.,.81,0.).lerp(seat.origin,blend)+Vector3.UP*.25*sin(PI*blend)
			hop=move_toward(hop,0.,dt)
		if aboard or hop<0.:g.hero.sit(dt,seat,false,vessel.steering,vessel.force)
		else:g.hero.pose(0.,"idle",0.)
