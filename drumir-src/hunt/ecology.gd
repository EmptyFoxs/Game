extends RefCounted

const Gait=preload("res://wild/packs/gait.gd")

# Resident creatures share the encounter's windup clock. No timers survive a
# zone change. Locked marks, a charge path and the contact point use metres.
const Signs=preload("res://hunt/signals.gd")
const Rules=preload("res://hunt/tactics.gd")
const COLORS:={
	"moth":Color("ffb8fc"),"drummer":Color("ffbe62"),"lantern":Color("ffe567"),
	"jelly":Color("80f2fe"),"blossom":Color("ff8f9c"),"lynx":Color("eecda1"),
	"bison":Color("5ae6ff"),"toad":Color("b5f252"),"cobra":Color("98ff44"),
	"tortoise":Color("ffa846"),"owl":Color("b6ddff"),"ray":Color("47ead6")
}
const POOL_RADIUS:=1.35
const WARD_RADIUS:=4.0

static func _allied(g,f,other,reach:float)->bool:
	if not Rules.friends(f,other):return false
	var a:Vector2=g.xz(f.node.position)
	var b:Vector2=g.xz(other.node.position)
	return a.distance_squared_to(b)<=reach*reach and g.clear_path(a,b,.13)

static func defense(g,f,power:float)->float:
	var h:Dictionary=f.hunt
	if h.has("exposed"):power*=1.48
	elif h.role=="tortoise" and f.stun<=0. and f.wind>f.duration*.34:
		# Its shell covers the flanks as well as the back. Aim for the face.
		var front:Vector2=g.xz(f.node.position).direction_to(g.xz(g.hero.position))
		if f.dir.dot(front)<.72:power*=.4
	# A medusa protects its companions but not itself. Removing, staggering
	# or separating the shield-bearer opens a window for the whole party.
	if f.has("pack") or f.has("local_key"):
		for ally in g.foes:
			if not ally.has("hunt") or not ally.hunt.has("ward") or ally.stun>0.:continue
			if _allied(g,f,ally,WARD_RADIUS):
				g.ring(g.xz(f.node.position),.75,ally.hunt.color,.22)
				return power*.57
	return power

static func warn(fx,f):
	var h:Dictionary=f.hunt
	if h.has("pool"):
		if fx is Control:Signs.pool(fx,h,POOL_RADIUS)
		fx.burn(h.spot,Vector2.DOWN,POOL_RADIUS,1,.43+.23*cos(h.next*TAU),h.color)
	if h.has("ward") and f.stun<=0.:
		var p:Vector3=f.node.position
		fx.burn(Vector2(p.x,p.z),Vector2.DOWN,WARD_RADIUS,3,.3,h.color)
		if fx is Control:
			for other in fx.game.foes:
				if _allied(fx.game,f,other,WARD_RADIUS):Signs.tether(fx,f,other)
	if h.has("wave"):
		for p in h.wave_marks:
			fx.burn(p,Vector2.DOWN,1.13,1,clampf(1.-h.wave/.99,0.,1.),h.color)
	if f.style!="sigil" or f.stun>0.:return
	if f.wind<=f.duration*.34:
		if h.role=="lantern" and fx is Control and f.wind>f.duration*.22:
			Signs.lane(fx,f,clampf((f.wind/f.duration-.22)/.12,0.,1.),true)
		return
	var t:=clampf((1.-f.wind/f.duration)/.66,0.,1.)
	if h.role=="owl":
		for axis in h.fan:fx.burn(h.origin,axis,7.5,2,t,h.color)
	elif h.role in ["bison","lantern"]:
		fx.burn(h.origin,f.dir,h.range,2,t,h.color)
		if fx is Control:Signs.lane(fx,f,t)
	elif h.mode=="ward":
		fx.burn(h.origin,Vector2.DOWN,WARD_RADIUS,3,.5*(1.-t),h.color)
	else:
		for p in h.targets:fx.burn(p,Vector2.DOWN,f.reach,1,t,h.color)
		if h.role=="lynx":fx.burn(h.land,Vector2.DOWN,.6,3,t*.8,h.color)
		if h.role=="toad":
			fx.burn(h.origin,f.dir,h.range,2,t,h.color)

static func _contains(g,marks:PackedVector2Array,r:float,player:Vector2)->bool:
	for p in marks:
		if p.distance_squared_to(player)<=r*r and g.clear_path(p,player,.05):return true
	return false

static func _after(g,f,h,here:Vector2,hero:Vector2,dt:float):
	if h.has("ward"):
		h.ward-=dt
		if h.ward<=0.:h.erase("ward")
	if h.has("exposed"):
		h.exposed-=dt
		if h.exposed<=0.:h.erase("exposed")
	if h.has("pool"):
		h.pool-=dt
		h.next-=dt
		if h.pool<=0.:h.erase("pool")
		elif h.next<=0.:
			h.next+=1.
			g.ring(h.spot,POOL_RADIUS,h.color,.24)
			if h.spot.distance_to(hero)<=POOL_RADIUS and g.clear_path(h.spot,hero,.06):
				g.take_hit(5.,f)
	if h.has("wave"):
		h.wave-=dt
		if h.wave<=0.:
			h.erase("wave")
			for p in h.wave_marks:g.ring(p,1.13,h.color,.29)
			if _contains(g,h.wave_marks,1.13,hero) and g.clear_path(here,hero):g.take_hit(9.,f)
	f.node.creature._exotic.opened=h.has("exposed") or h.has("ward")

static func _beam(g,f,h,hero:Vector2):
	h.targets.clear()
	f.dir=h.origin.direction_to(hero)
	g.aim(f.node,f.dir)
	h.range=0.
	for i in 6:
		var p:Vector2=h.origin+f.dir*(.84+1.04*i)
		if not g.clear_path(h.origin,p,.12):break
		h.targets.append(p)
		h.range=h.origin.distance_to(p)
	if h.range>0. and g.clear_path(h.origin,h.origin+f.dir*(h.range+.62),.09):h.range+=.62

static func _row(g,marks:PackedVector2Array,origin:Vector2,mid:Vector2,axis:Vector2):
	for i in [-1,0,1]:
		var p:Vector2=mid+axis*1.84*i
		if g.clear_path(origin,p,.1):marks.append(p)

static func _start(g,f,h,here:Vector2,hero:Vector2):
	var d:=here.distance_to(hero)
	if d<.08 or d>6.2 or not g.clear_path(here,hero,.15):return
	var dir:=here.direction_to(hero)
	var side:=dir.orthogonal()
	var title:=""
	var duration:=1.73
	var r:=1.23
	h.mode=h.role
	h.origin=here
	h.targets.clear()
	f.dir=dir
	match h.role:
		"moth":
			title="Кража жизни · отойди"
			h.targets.append(hero)
			r=1.47
		"drummer":
			if d>4.25:return
			title="Боевой ритм · прерви"
			h.targets.append(here)
			r=4.27
			duration=2.28
		"lantern":
			title="Луч следит за тобой"
			duration=2.39
			r=.73
			_beam(g,f,h,hero)
		"jelly":
			for ally in g.foes:
				if _allied(g,f,ally,WARD_RADIUS):
					h.mode="ward"
					break
			if h.mode=="ward":
				title="Щит стаи · прерви"
				h.targets.append(here)
				duration=2.15
			else:
				title="Касание медузы"
				for i in [-1,1]:
					var p:Vector2=hero+side*.61*i
					if g.clear_path(here,p,.1):h.targets.append(p)
		"blossom":
			title="Лепестки · иди к цветку"
			h.targets.append(hero)
			for a in [-1.48,-.76,.0,.76,1.48]:
				var p:Vector2=hero+dir.rotated(a)*1.98
				if g.clear_path(here,p,.09):h.targets.append(p)
			r=1.11
			duration=2.07
		"lynx":
			if d>4.7:return
			title="Прыжок с фланга"
			h.land=here
			for i in [h.side,-h.side]:
				var p:Vector2=hero+side*i*1.07
				if Rules._can_land(g,here,p):
					h.land=p
					break
			if h.land==here:return
			h.targets.append(hero)
			r=1.5
			duration=1.49
		"bison":
			title="Таран · уйди вбок"
			h.land=here
			for i in 5:
				var p:=here+dir*(1.13+i*1.24)
				if not Rules._can_land(g,here,p):break
				h.targets.append(p)
				h.land=p
			h.range=here.distance_to(h.land)
			if g.clear_path(here,h.land+dir*.49,.09):h.range+=.49
			r=1.01
			duration=2.08
		"toad":
			title="Язык · ставь блок"
			h.range=d
			h.targets.append(hero)
			f.node.creature._exotic.reach=d
			r=1.04
		"cobra":
			title="Яд · покинь лужу"
			h.targets.append(hero)
			r=POOL_RADIUS
		"tortoise":
			if d>3.4:return
			title="Панцирь · бей в лоб"
			h.targets.append(here)
			duration=2.21
			r=3.42
		"owl":
			title="Веер · отрази"
			h.fan=PackedVector2Array([dir.rotated(-.45),dir,dir.rotated(.45)])
			h.targets.append(hero)
			duration=1.82
		"ray":
			title="Прилив и отлив"
			_row(g,h.targets,here,hero,side)
			h.wave_marks=PackedVector2Array()
			_row(g,h.wave_marks,here,hero+dir*1.73,side)
			r=1.13
	if h.targets.is_empty():return
	g.aim(f.node,dir)
	Rules._label(g,f,title)
	h.side*=-1.
	h.sequence+=1
	h.delay=7.4 if h.role in ["cobra","drummer","jelly"] else 5.9
	f.reach=r
	f.style="sigil"
	f.duration=duration
	f.wind=duration
	f.cool=duration+1.12
	g.sound.play("rune")

static func _impact(g,f,h,here:Vector2,hero:Vector2):
	if h.role=="owl":
		g.sound.play("arrow")
		for axis in h.fan:g.fire(f,axis)
		return
	if h.mode=="ward":
		h.ward=4.
		g.ring(here,WARD_RADIUS,h.color,.55)
		Rules._label(g,f,"Щит · бей медузу")
		return
	g.sound.play("heavy" if h.role in ["bison","drummer","tortoise"] else "crystal")
	for mark in h.targets:
		g.ring(mark,f.reach,h.color,.33)
		g.sparks(mark,h.color)
	var hit:bool=_contains(g,h.targets,f.reach,hero) and g.clear_path(h.origin,hero,.06)
	if h.role in ["bison","lantern"]:
		var offset:Vector2=hero-h.origin
		var along:=offset.dot(f.dir)
		hit=along>=0. and along<=h.range and absf(offset.cross(f.dir))<=f.reach and g.clear_path(h.origin,hero,.06)
	var power:=14.
	match h.role:
		"bison","lynx":
			g.aim(f.node,here.direction_to(h.targets[0]))
			power=18. if h.role=="bison" else 13.
			if not hit:
				h.exposed=2.1
				f.cool=maxf(f.cool,2.1)
				Rules._label(g,f,"Промах · контратакуй")
		"tortoise":
			h.exposed=2.75
			Rules._label(g,f,"Панцирь раскрыт")
		"drummer":
			power=11.
			for ally in g.foes:
				if _allied(g,f,ally,6.1) and ally.wind<=0. and ally.stun<=0.:
					ally.cool=minf(ally.cool,.12)
					if ally.has("hunt"):ally.hunt.delay=minf(ally.hunt.delay,.12)
					g.ring(g.xz(ally.node.position),.9,h.color,.37)
		"moth":power=9.
		"cobra":
			h.spot=h.targets[0]
			h.pool=3.46
			h.next=1.
			power=8.
		"ray":
			h.wave=.99
			power=10.
		"toad":power=10.
	if not hit:return
	var before:float=g.hp
	var blocking:bool=g.state=="block"
	g.take_hit(power,f)
	if f.dead or f.stun>0. or blocking or g.hp>=before or g.hp<=0.:return
	if h.role=="moth":
		var gain:=minf(f.maximum-f.hp,ceilf(f.maximum*.17))
		if gain>0.:
			f.hp+=gain
			g.floating.append({"p":here,"text":"+"+str(int(gain)),"life":.95,"color":h.color})
	elif h.role=="toad":
		var target:=hero.move_toward(here,clampf(hero.distance_to(here)-1.18,0.,1.64))
		if Rules._can_land(g,hero,target):g.move_unit(g.hero,target-hero)

static func tick(g,f,dt:float):
	var h:Dictionary=f.hunt
	var here:Vector2=g.xz(f.node.position)
	var hero:Vector2=g.xz(g.hero.position)
	_after(g,f,h,here,hero,dt)
	if f.stun>0. or f.dead or g.hp<=0.:
		f.wind=0.
		return
	var rig=f.node.creature._exotic
	if f.wind>0.:
		if f.style!="sigil" or f.wind<=f.duration*.34:return
		var phase:float=1.-(f.wind-dt)/f.duration
		if h.role=="lantern":
			if phase<=.29 and here.distance_to(hero)>.2:_beam(g,f,h,hero)
			elif phase>.29 and phase-dt/f.duration<=.29:Rules._label(g,f,"Цель захвачена · вбок")
		elif h.role in ["bison","lynx"]:
			var t:=smoothstep(.397,.66,phase)
			if t>0.:
				var p:Vector2=h.origin.lerp(h.land,t)
				if not Rules._can_land(g,here,p):
					f.wind=0.
					return
				g.move_unit(f.node,p-here)
				here=g.xz(f.node.position)
		if f.wind-dt<=f.duration*.34:_impact(g,f,h,here,hero)
		return
	rig.reach=0.
	if h.delay<=0. and f.cool<=.08:
		_start(g,f,h,here,hero)
	elif here.distance_to(hero)<3.55 and f.cool>.29:
		if h.role in ["lantern","owl","moth"]:
			Gait.suggest(g,f,dt,hero.direction_to(here)*2.39)
		elif h.role=="lynx":
			Gait.suggest(g,f,dt,hero.direction_to(here).orthogonal()*1.35*h.side)
