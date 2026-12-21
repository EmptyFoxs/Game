extends RefCounted

const Gait=preload("res://wild/packs/gait.gd")

# Individual casts share the regular 66% contact frame, hit reactions, parry
# and dodge. Everything persistent is owned by a living enemy, never a timer.
const COLORS := {
	"drake":Color("ff682e"), "treant":Color("87e753"), "mantis":Color("dcff63"),
	"prism":Color("ffcf4c"), "shade":Color("3eeffc"), "weaver":Color("e991ff")
}
const WEB_RADIUS := 1.31
static var _threads:=PackedVector3Array()

# Reuse the combat ribbon batch. The net has one surface for both sticky
# patches and disappears as soon as the weaver dies or leaves combat.
static func _strand(a:Vector3,b:Vector3):
	var edge:=(b-a).normalized().cross(Vector3.UP)*.018
	_threads.append_array(PackedVector3Array([a-edge,b-edge,b+edge,b+edge,a+edge,a-edge]))

static func _net(fx,h):
	if _threads.is_empty():
		for i in 8:
			var a:=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/8.)*WEB_RADIUS
			var b:=a.rotated(Vector3.UP,TAU/8.)
			_strand(Vector3.ZERO,a)
			for r in [.36,.65,.95]:
				_strand(a*r,b*r)
	var tint:=Color("f7caff")
	tint.a=.68*smoothstep(0.,.6,h.silk)
	fx.ribbons.surface_begin(Mesh.PRIMITIVE_TRIANGLES,fx.silk)
	fx.ribbons.surface_set_color(tint)
	fx.ribbons.surface_set_uv(Vector2(.4,.5))
	for web in h.webs:
		var origin:Vector3=fx.game.floor_pos(web,.095)
		var slope:Vector2=fx.game.wild.scenery.slope(web) if fx.game.wild.active else Vector2.ZERO
		for point in _threads:
			point.y=slope.dot(Vector2(point.x,point.z))
			fx.ribbons.surface_add_vertex(origin+point)
	fx.ribbons.surface_end()

static func reset(f):
	var h:Dictionary=f.hunt
	if h.role=="prism":f.node.creature._exotic.open=false
	if h.has("ward") or h.has("exposed"):f.node.creature._exotic.opened=false
	for key in ["pool","ward","exposed","wave"]:h.erase(key)
	h.erase("silk")
	h.erase("open")
	h.erase("second")

static func footing(g)->float:
	var p:Vector2=g.xz(g.hero.position)
	for f in g.foes:
		if f.dead or not f.active or not f.has("hunt") or not f.hunt.has("silk"):continue
		for web in f.hunt.webs:
			if p.distance_squared_to(web)<WEB_RADIUS*WEB_RADIUS and g.clear_path(web,p):return .5
	return 1.

static func warn(fx,f):
	var h:Dictionary=f.hunt
	if h.has("silk"):
		if fx is Control:_net(fx,h)
		for web in h.webs:
			fx.burn(web,Vector2.DOWN,WEB_RADIUS,1,.28+.16*sin(h.silk*4.),h.color)
	if f.style!="sigil" or f.wind<=f.duration*.34 or f.stun>0.:return
	var t:=clampf((1.-f.wind/f.duration)/.66,0.,1.)
	for mark in h.targets:
		fx.burn(mark,Vector2.DOWN,f.reach,1,t,h.color)
	if h.mode=="blink" or h.mode=="dive":
		fx.burn(h.land,Vector2.DOWN,.63,3,t,h.color)

static func _label(g,f,what:String):
	var p:Vector2=g.xz(f.node.position)
	# Keep the callout between the two combatants, below the top HUD strip.
	var anchor:Vector2=p.lerp(g.xz(g.hero.position),.53)
	g.floating.append({"p":anchor,"text":what,"life":1.19,"color":f.hunt.color})

static func friends(f,other)->bool:
	if f.node==other.node or other.dead or not other.active:return false
	if f.has("pack"):return other.has("pack") and other.pack.group==f.pack.group
	return f.has("local_key") and other.has("local_key")

# Allies advance through the two flanks of the web. A guard cuts in front of
# a healer, forcing the player to choose between circling it and interrupting.
static func flank(g,f,dt:float,here:Vector2,hero:Vector2):
	if f.cool<.08 or not f.active or f.kind!="knight" or f.stun>0. or f.wind>0.:return
	if not f.has("pack") and not f.has("local_key"):return
	if here.distance_squared_to(hero)>36.:return
	for other in g.foes:
		if not other.has("hunt") or not friends(f,other):continue
		var h:Dictionary=other.hunt
		var point:Vector2
		if h.role=="weaver" and h.has("silk"):
			point=hero+other.dir.orthogonal()*f.hunt.side*1.07
		elif h.role=="treant" and f.hunt.role=="guard" and other.wind>0.:
			point=g.xz(other.node.position).move_toward(hero,1.05)
		else:continue
		if here.distance_squared_to(point)>.4:
			Gait.suggest(g,f,dt,here.direction_to(point)*1.54)
		return

static func _healing_target(g,f,here:Vector2)->Vector2:
	var target:=Vector2.INF
	var fraction:=.86
	for ally in g.foes:
		if not friends(f,ally):continue
		var point:Vector2=g.xz(ally.node.position)
		var hp:float=float(ally.hp)/ally.maximum
		if hp<fraction and here.distance_squared_to(point)<=36. and g.clear_path(here,point,.14):
			fraction=hp
			target=point
	return target

static func _can_land(g,origin:Vector2,target:Vector2)->bool:
	if not g.clear_path(origin,target,.345):return false
	if not g.wild.active:return true
	if not g.wild.data.land(target):return false
	return target.distance_to(g.wild.center(g.wild.region(target)))>=g.wild.packs.SAFE

static func tick(g,f,dt:float):
	var h:Dictionary=f.hunt
	if h.has("silk"):
		h.silk-=dt
		if h.silk<=0.:h.erase("silk")
	if h.has("open"):
		h.open-=dt
		if h.open<=0.:h.erase("open")
		f.node.creature._exotic.open=h.has("open")
	if f.stun>0.:
		f.wind=0.
		h.erase("second")
		return
	var here:Vector2=g.xz(f.node.position)
	var hero:Vector2=g.xz(g.hero.position)
	if f.wind>0.:
		if f.style=="sigil" and f.wind>f.duration*.34:
			if h.mode=="dive":
				# Fly along the locked tell. A stun can interrupt the dive mid-flight.
				var u:=smoothstep(.405,.66,1.-(f.wind-dt)/f.duration)
				if u>0.:
					var point:Vector2=h.origin.lerp(h.land,u)
					if not _can_land(g,here,point):
						f.wind=0.
						return
					g.move_unit(f.node,point-here)
					here=g.xz(f.node.position)
			if f.wind-dt<=f.duration*.34:_impact(g,f,here,hero)
		return
	var d:=here.distance_to(hero)
	var dir:=here.direction_to(hero)
	var follow:bool=h.has("second")
	h.erase("second")
	if d<.08 or d>6.35:return
	if not follow and (h.delay>0. or f.cool>.08):
		if f.cool>.14 and d<3.6 and d>1.17 and h.role in ["shade","mantis"]:
			Gait.suggest(g,f,dt,dir.orthogonal()*1.8*h.side)
		return
	if not g.clear_path(here,hero,.15):return
	var side:=dir.orthogonal()
	var r:=1.12
	var title:=""
	var duration:=1.61
	h.mode=h.role
	h.targets.clear()
	match h.role:
		"drake":
			title="Огненный вираж"
			h.mode="dive"
			h.origin=here
			h.land=here
			for i in 4:
				var p:=here+dir*(1.12+i*1.36)
				if not _can_land(g,here,p):break
				h.targets.append(p)
				h.land=p
			duration=1.84
		"weaver":
			title="Липкая сеть"
			h.targets.append(hero)
			var q:Vector2=hero+side*h.side*1.94-dir*.27
			if g.clear_path(here,q,.17):h.targets.append(q)
			r=WEB_RADIUS
		"prism":
			if d>4.45:return
			title="Разряд · иди к ядру"
			duration=1.96
			for i in 6:
				var q:=here+dir.rotated(i*TAU/6.)*2.52
				if g.clear_path(here,q,.05):h.targets.append(q)
			r=1.39
		"mantis":
			if d>3.76:return
			h.mode="cross" if follow else "scythe"
			title="Обратный взмах" if follow else "Двойной срез"
			duration=1.06 if follow else 1.34
			var axis:Vector2=(side+dir*.83*h.side).normalized()
			for i in [-1,0,1]:
				var q:Vector2=hero+axis*i*1.36
				if g.clear_path(here,q,.11):h.targets.append(q)
			r=1.02
		"shade":
			title="Шаг за спину"
			h.mode="blink"
			h.land=here
			for angle in [0.,1.24*h.side,-1.24*h.side,PI]:
				var q:=hero+dir.rotated(angle)*1.21
				if _can_land(g,here,q):
					h.land=q
					break
			if here.distance_to(h.land)<.35:return
			h.targets.append(hero)
			r=1.54
			duration=1.79
		"treant":
			var ally:=_healing_target(g,f,here)
			if ally.is_finite():
				title="Исцеление · прерви"
				h.mode="heal"
				h.targets.append(ally)
				duration=2.1
				r=2.45
			else:
				title="Терновник"
				h.targets.append(hero)
				r=1.89
	if h.targets.is_empty():return
	f.dir=dir
	g.aim(f.node,dir)
	_label(g,f,title)
	h.side*=-1.
	h.sequence+=1
	h.delay=7.8 if h.mode=="heal" else 6.1
	f.style="sigil"
	f.reach=r
	f.duration=duration
	f.wind=duration
	f.cool=duration+1.
	g.sound.play("rune")

static func _impact(g,f,here:Vector2,hero:Vector2):
	var h:Dictionary=f.hunt
	var hit:=false
	for point in h.targets:
		g.ring(point,f.reach,h.color,.34)
		g.sparks(point,h.color)
		if point.distance_to(hero)<=f.reach and g.clear_path(point,hero):hit=true
	g.sound.play("crystal")
	if h.mode=="heal":
		var center:Vector2=h.targets[0]
		for ally in g.foes:
			if not friends(f,ally) or ally.hp>=ally.maximum:continue
			var p:Vector2=g.xz(ally.node.position)
			if center.distance_to(p)>f.reach or not g.clear_path(here,p,.12):continue
			var hp:=minf(ally.maximum-ally.hp,ceilf(ally.maximum*.18))
			ally.hp+=hp
			g.floating.append({"p":p,"text":"+"+str(int(hp)),"life":.95,"color":h.color})
		return
	if h.mode=="weaver":
		h.webs=h.targets.duplicate()
		h.silk=3.65
	elif h.mode=="prism":
		h.open=3.2
		f.node.creature._exotic.open=true
		_label(g,f,"Ядро открыто")
	elif h.mode=="dive":
		g.aim(f.node,-f.dir)
		here=h.origin
	elif h.mode=="blink":
		if _can_land(g,here,h.land):
			g.sparks(here,h.color)
			g.move_unit(f.node,h.land-here)
			g.aim(f.node,h.land.direction_to(h.targets[0]))
			g.sparks(h.land,h.color)
		else:return
	elif h.mode=="scythe":h.second=true
	if hit and g.clear_path(here,hero,.06):
		g.take_hit(9. if h.role in ["weaver","mantis"] else 15.,f)
