extends RefCounted

# One floor, one guardian. Only the existing dungeon mark and reward survive
# its death. Re-entering an unfinished fight always clears delayed attacks.
enum {STONE, FORGE, BRIAR, TIDE, ECHO}
const TINT:=[Color("ffd07e"),Color("ff8351"),Color("c5ed6a"),Color("81dfff"),Color("dc9cff")]
const NAMES:=[
	["Каменная печать","Обвал","Разлом"],
	["Клеймо горна","Огненный след","Пепельный крест"],
	["Семя терновника","Венец терний","Хватка корней"],
	["Водоворот","Прилив","Отлив"],
	["Зов осколка","Отражение","Осколки"]
]
const JADE:=Color("88ffe5")
const INK:=Color("07101df5")
const RELEASE:=.34 # The shared hunt/foes.gd contact frame, including parry and stun.
var school:=STONE
var phases:=3
var phase:=1
var delay:=1.08
var casting:=false
var follow:=false
var name:=""
var refuge:=Vector2.INF
var previous:=Vector2.INF
var side:=1.

func _init(theme:String,region:int):
	phases=2 if region<3 else 3
	match theme:
		"ember","mine","gold","void":school=FORGE
		"grove","drow":school=BRIAR
		"lake","canal","salt","wreck","rime","frost":school=TIDE
		"clock","crystal","karst","vault","shrine":school=ECHO

func heading(title:String)->String:
	return "%s   ·   Фаза %d/%d"%[title,phase,phases]

func engage(l,f:Dictionary,dt:float):
	# Own the sigil schedule only. The shared AI still handles movement,
	# weapon attacks, enrage, overlapping targets and the actual damage.
	f.hunt.delay=30.
	var g=l.g
	if g.grace>0. or g.hp<=0:return
	var here:Vector2=g.xz(f.node.position)
	var hero:Vector2=l._pos()
	if f.stun>0. or (casting and f.wind<=0.):
		if casting or follow:delay=2.
		casting=false
		follow=false
		return
	if casting:
		var release:float=f.duration*RELEASE
		if f.wind>release and f.wind-dt<=release:
			casting=false
			# Earn a single normal breach by stepping clear of the last
			# wave. Standing inside with invulnerability uses dodge instead.
			if not follow and _outside(hero,f,0.) and here.distance_to(hero)<8.5 and l.clear_path(here,hero,0.):
				f.breach=maxf(f.get("breach",0.),1.85)
				g.ring(here,1.32,JADE,.45)
		return
	delay-=dt
	if f.wind>0.:return
	var next:=clampi(1+phases-ceili(float(f.hp)*phases/f.maximum),1,phases)
	if next>phase:
		phase=next
		delay=.1
		g.ring(here,2.4,TINT[school],.56)
		g.sound.play("boss")
	if not follow and (delay>0. or f.cool>.1):return
	if here.distance_to(hero)>6.55 or not l.clear_path(here,hero,.16):
		follow=false
		return
	_cast(l,f,hero,here)

func _cast(l,f:Dictionary,hero:Vector2,here:Vector2):
	var g=l.g
	var axis:=here.direction_to(hero)
	if axis.is_zero_approx():axis=Vector2.DOWN
	var flank:=axis.orthogonal()
	var points:=PackedVector2Array([hero])
	var radius:=1.34
	name=NAMES[school][0]
	if phase>1:
		name=NAMES[school][1+int(follow)]
		match school:
			STONE:
				# A falling wall, then a fracture at right angles.
				for s in [-1.,1.]:points.append(hero+(axis if follow else flank)*s*2.1)
			FORGE:
				# First burn a path towards the caster. Leave four
				# diagonal exits in the second wave.
				radius=1.18
				for s in [-1.,1.]:
					points.append(hero+axis*s*2.08)
					if follow:points.append(hero+flank*s*2.08)
			BRIAR:
				# Hold the centre of the crown, then abandon it.
				if not follow:
					points.clear()
					radius=1.16
					for i in 6:points.append(hero+axis.rotated(TAU*i/6.)*2.15)
				else:
					radius=1.56
					points.append(hero+axis*1.96)
			TIDE:
				# Waves curl around one flank. Reverse on the ebb.
				for i in [1.,2.]:
					points.append(hero+flank*side*i*1.68+axis*(1.24 if i==1. else .18))
				side*=-1.
			ECHO:
				# Punish returning to the last cast's locked position.
				if previous.is_finite() and hero.distance_to(previous)>1.:
					points.append(previous)
				else:points.append(hero.lerp(here,.65))
				if follow:
					for s in [-1.,1.]:points.append(hero+flank*s*1.96+axis*.93)
	f.hunt.targets.clear()
	for mark in points:
		if l.clear_path(here,mark,.08):f.hunt.targets.append(mark)
	if f.hunt.targets.is_empty():f.hunt.targets.append(hero)
	f.reach=radius
	# Remove peripheral circles in narrow passages until a real walking
	# escape is available. Never aim the guidance through a gate or trap.
	while not f.hunt.targets.is_empty():
		refuge=_escape(l,f,hero,here,axis)
		if refuge.is_finite():break
		f.hunt.targets.resize(f.hunt.targets.size()-1)
	if not refuge.is_finite():
		follow=false
		delay=1.2
		return
	previous=hero
	f.hunt.color=TINT[school].lightened(.21 if follow else 0.)
	f.dir=axis
	g.aim(f.node,axis)
	f.style="sigil"
	f.duration=(1.12 if follow else (1.48 if phases==2 else 1.32))/(1.-RELEASE)
	f.wind=f.duration
	follow=phase==3 and not follow
	f.cool=f.duration+(.24 if follow else .81)
	delay=5.75
	casting=true
	g.sound.play("rune")

func _outside(p:Vector2,f:Dictionary,margin:float)->bool:
	for mark in f.hunt.targets:
		if p.distance_to(mark)<=f.reach+margin:return false
	return true

func _escape(l,f:Dictionary,hero:Vector2,here:Vector2,axis:Vector2)->Vector2:
	if _outside(hero,f,.35):return hero
	for distance in [2.12,2.72,1.82]:
		for turn in [4,-4,2,-2,0,6,-6,8,3,-3,1,-1,5,-5,7,-7]:
			var p:Vector2=hero+axis.rotated(turn*PI/8.)*distance
			if not _outside(p,f,.24) or not l.clear_path(hero,p,.345):continue
			var closest:=Geometry2D.get_closest_point_to_segment(here,hero,p)
			if closest.distance_to(here)<.94:continue
			var spiked:=false
			for i in l.data.traps.size():
				var trap:Vector2=l.data.traps[i]
				if trap.distance_to(Geometry2D.get_closest_point_to_segment(trap,hero,p))<.94 and not l.done("trap"+str(i)):
					spiked=true
					break
			if not spiked:return p
	return Vector2.INF

func hud(l,h,f:Dictionary,mid:float)->bool:
	for n in range(1,phases):
		var tick:=Vector2(mid-169.+338.*n/phases,67.)
		h.draw_line(tick,tick+Vector2(0,16),INK,5.)
		h.draw_line(tick,tick+Vector2(0,16),h.GOLD,1.6)
	var caption:=""
	var tint:=JADE
	var fill:=0.
	if casting and f.wind>f.duration*RELEASE and f.stun<=0.:
		var left:float=f.wind-f.duration*RELEASE
		fill=1.-left/(f.duration*(1.-RELEASE))
		tint=f.hunt.color
		var safe:=_outside(l._pos(),f,.04)
		var cue:="Вне удара" if safe else "Выйди из круга"
		if not safe:
			var point:Vector3=l.g.floor_pos(refuge,.18)
			if l.g.camera.is_position_in_frustum(point):
				cue="К ромбу"
				var at:Vector2=l.g.camera.unproject_position(point)
				h.gem(at,17.,INK)
				h.gem(at,14.,JADE)
				h.gem(at,9.,INK)
				h.gem(at,4.+fill*3.,JADE)
		caption="%s%s   ·   %s   ·   %.1f с"%[name,"  1/2" if follow else ("  2/2" if phase==3 else ""),cue,ceilf(left*10.)*.1]
	elif f.get("breach",0.)>0.:
		caption="Страж открыт   ·   +35% к следующему удару"
		fill=minf(1.,f.breach/1.85)
	else:return false
	var box:=Rect2(mid-213,97,426,47)
	h.draw_colored_polygon(h.bevel(box,9.),INK)
	h.rim(box,9.,tint.darkened(.25),tint.darkened(.6))
	l.w.atlas._fit(h,caption,Vector2(mid,117),401,20,tint)
	h.draw_rect(Rect2(mid-196,135,392.*fill,3),tint)
	return true
