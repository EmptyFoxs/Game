extends RefCounted

# A two-member manoeuvre belongs to ordinary outdoor creatures only. Both
# members share the locked geometry and one clock, without referencing
# each other. Unloading a sector therefore never keeps an actor alive.
const Gait=preload("res://wild/packs/gait.gd")
const Signs=preload("res://wild/packs/links.gd")
enum { PINCER, VOLLEY, FISSURE }
const CAPTIONS:=["Клещи","Двойной залп","Разлом"]
const INKS:=[Color("ff8a46"),Color("ffe369"),Color("dd8cff")]
const RUNNERS:=["frost","boar","stag","lynx","bison","scout","guard","drake","mantis","stalker"]
const SHOOTERS:=["archer","owl","drummer","worker","moth","sting","cobra","toad"]
const RADIUS:=.72
const CRATER:=1.24
const REST:=10.5

static func _partner(g,key:String):
	for other in g.foes:
		if other.has("pack") and other.pack.key==key:return other
	return null

static func _ready(f:Dictionary)->bool:
	var a:Dictionary=f.pack
	if f.dead or not f.active or f.wind>0. or f.stun>0. or f.shove.length_squared()>.02:return false
	if f.get("breach",0.)>0. or f.get("brace",0.)>0.:return false
	if not a.noticed or a.returning or a.has("link") or a.rally>0. or a.hesitate>0.:return false
	# Never pause an existing effect by replacing its caster's ordinary tick.
	for effect in ["pool","ward","exposed","wave","silk","open","second"]:
		if f.hunt.has(effect):return false
	return true

static func _passable(g,start:Vector2,finish:Vector2)->bool:
	if not g.clear_path(start,finish,.37):return false
	var steps:=ceili(start.distance_to(finish)*2.8)
	var y:float=g.wild.scenery.elevation(start)
	for j in range(1,steps+1):
		var p:=start.lerp(finish,float(j)/steps)
		if not Gait.allowed(g,p):return false
		var next:float=g.wild.scenery.elevation(p)
		if absf(next-y)>.22:return false
		y=next
	return true

static func _plan(g,u:Dictionary,v:Dictionary,hero:Vector2)->Dictionary:
	var a:Vector2=g.xz(u.node.position)
	var b:Vector2=g.xz(v.node.position)
	if a.distance_to(b)>5.7 or a.distance_to(b)<1.05 or not g.clear_path(a,b,.11):return {}
	for p in [a,b]:
		var range_to:float=p.distance_to(hero)
		if range_to<1.64 or range_to>7.35 or not g.clear_path(p,hero,.14):return {}
	var middle:=a.lerp(b,.5)
	var direction:=middle.direction_to(hero)
	if middle.distance_to(hero)<1.38:return {}
	var side:=direction.orthogonal()
	if side.dot(a-b)<0.:side=-side
	var mode:=PINCER if u.pack.role in RUNNERS else (VOLLEY if u.pack.role in SHOOTERS else FISSURE)
	var ends:=PackedVector2Array()
	var travel:=.29
	match mode:
		PINCER:
			# The two bodies must have enough lateral separation to pass
			# without a cross-over. Abort early on steep banks or solid cover.
			if side.dot(a-b)<.91:return {}
			for j in 2:
				var start:=a if j==0 else b
				var end:=hero+direction*.96+side*(.49 if j==0 else -.49)
				if not _passable(g,start,end):return {}
				ends.append(end)
			travel=clampf(maxf(a.distance_to(ends[0]),b.distance_to(ends[1]))/10.7,.33,.73)
		VOLLEY:
			for p in [a,b]:
				var dir:Vector2=p.direction_to(hero)
				# The projectile is a moving threat and can be parried just
				# like an ordinary arrow. Cover truncates the marked line.
				var end:=hero
				for k in range(1,30):
					var q:=hero+dir*.48*k
					var shooter:Dictionary=u if ends.is_empty() else v
					var flight:float=15. if shooter.kind=="archer" else 12.65
					if p.distance_to(q)>flight or not g.clear_path(hero,q):break
					end=q
				ends.append(end)
		FISSURE:
			for j in 2:
				var p:=hero+side*(.92 if j==0 else -.92)
				if not Gait.allowed(g,p) or not g.clear_path(a,p,.11) or not g.clear_path(b,p,.11):return {}
				ends.append(p)
	return {"keys":[u.pack.key,v.pack.key],"mode":mode,"starts":PackedVector2Array([a,b]),"ends":ends,
		"ink":INKS[mode],"time":0.,"warning":1.17 if mode==PINCER else 1.35,"travel":travel,
		"struck":false,"closed":false,"radius":CRATER if mode==FISSURE else RADIUS}

static func _recruit(g,f:Dictionary,hero:Vector2):
	var a:Dictionary=f.pack
	if a.sight<.21 or a.get("scan",.0)>a.sight or not _ready(f):return
	# Check visibility and terrain at a modest rate while searching.
	a.scan=a.sight+.29
	for other in g.foes:
		if not other.has("pack") or other.pack.group!=a.group or other.pack.member<=a.member:continue
		if not _ready(other):continue
		var link:=_plan(g,f,other,hero)
		if link.is_empty():continue
		for j in 2:
			var participant:Dictionary=f if j==0 else other
			participant.pack.link=link
			participant.pack.rally=REST
			Gait.stop(participant.pack)
			participant.dir=link.starts[j].direction_to(link.ends[j])
			g.aim(participant.node,participant.dir)
			g.ring(link.starts[j],.87,link.ink,.48)
		g.floating.append({"p":hero,"text":CAPTIONS[link.mode]+" · сорви ударом","life":link.warning,"color":link.ink,"pact":link.keys[0]})
		g.sound.play("rune")
		return

# Hitting either endpoint as it prepares interrupts the pair. The other
# member's guard breaks under the backlash, using the usual breach rules.
static func release(g,link:Dictionary,hit_key:=""):
	if link.closed:return
	link.closed=true
	for j in range(g.floating.size()-1,-1,-1):
		if g.floating[j].get("pact","")==link.keys[0]:g.floating.remove_at(j)
	if hit_key!="":
		g.floating.append({"p":g.wild.pos(),"text":"Связка сорвана","life":.87,"color":Color("a3fff0")})
	for key in link.keys:
		var f=_partner(g,key)
		if f==null:continue
		f.pack.erase("link")
		if f.dead:continue
		f.cool=maxf(f.cool,.92)
		f.hunt.delay=maxf(f.hunt.delay,.83)
		if hit_key!="" and key!=hit_key:
			f.pack.hesitate=1.04
			f.stun=maxf(f.stun,.48)
			g.motion.load_guard(f,1.)
			var p:Vector2=g.xz(f.node.position)
			g.ring(p,1.41,Color("a3fff0"),.52)
			g.sparks(p,Color("a3fff0"))

static func withdraw(g,f:Dictionary):
	var a:Dictionary=f.pack
	if a.has("link"):release(g,a.link)
	a.sight=0.
	a.scan=0.
	a.hesitate=0.
	a.rally=0.
	Gait.stop(a)

static func fallen(g,f:Dictionary):
	var a:Dictionary=f.pack
	if a.has("link"):
		var link:Dictionary=a.link
		release(g,link,a.key if link.time<link.warning else "")
		return
	for other in g.foes:
		if other.dead or not other.active or not other.has("pack") or other.pack.group!=a.group:continue
		if not other.pack.has("velocity") or other.pack.has("link"):continue
		if other.node.position.distance_squared_to(f.node.position)>49.:continue
		other.pack.hesitate=.67
		other.cool=maxf(other.cool,.68)
		other.hunt.delay=maxf(other.hunt.delay,.68)

static func _charge(g,link:Dictionary,f:Dictionary,j:int,hero:Vector2,t0:float,t1:float):
	if link.closed or t1<=.0:return
	var advance:=smoothstep(0.,1.,t1)-smoothstep(0.,1.,t0)
	var motion:Vector2=(link.ends[j]-link.starts[j])*advance
	var p:Vector2=g.xz(f.node.position)
	if not _passable(g,p,p+motion):
		# Obstacle contact after a knock or body block ends the rush.
		g.sparks(p,link.ink)
		release(g,link)
		f.stun=maxf(.47,f.stun)
		return
	g.move_unit(f.node,motion)
	var q:Vector2=g.xz(f.node.position)
	if link.struck:return
	var near:=Geometry2D.get_closest_point_to_segment(hero,p,q)
	if near.distance_to(hero)<=RADIUS and g.clear_path(q,hero):
		link.struck=true
		g.take_hit(17.,f)
		if f.stun>0. or f.dead:release(g,link,f.pack.key)

static func _strike(g,link:Dictionary,pair:Array,hero:Vector2):
	g.sound.play("arrow" if link.mode==VOLLEY else "heavy")
	if link.mode==VOLLEY:
		for f in pair:
			g.fire(f,f.dir)
			g.sparks(g.xz(f.node.position),link.ink)
	elif link.mode==FISSURE:
		for mark in link.ends:
			g.ring(mark,CRATER,link.ink,.42)
			g.sparks(mark,link.ink)
			if mark.distance_to(hero)<=CRATER and g.clear_path(mark,hero):link.struck=true
		if link.struck:
			var source:Dictionary=pair[0] if pair[0].node.position.distance_squared_to(g.hero.position)<pair[1].node.position.distance_squared_to(g.hero.position) else pair[1]
			if g.clear_path(g.xz(source.node.position),hero):g.take_hit(16.,source)

static func tick(g,f:Dictionary,hero:Vector2,dt:float)->bool:
	var a:Dictionary=f.pack
	# Simulate both endpoints together once per world frame. This also handles
	# left/right spawn order and a finishing cast whose shared state was freed.
	if a.get("handled",-1.)==g.wild.travel_time:return true
	if g.grace>0. or g.hp<=0.:
		if a.has("link"):release(g,a.link)
		return false
	a.sight+=dt
	a.rally=maxf(0.,a.rally-dt)
	if not a.has("link"):_recruit(g,f,hero)
	if not a.has("link"):return false
	var link:Dictionary=a.link
	var pair:=[]
	for key in link.keys:
		var member=_partner(g,key)
		if member==null or not member.active or member.pack.returning or member.pack.lost>2.:
			release(g,link)
			return false
		if member.dead or member.stun>0. or member.shove.length_squared()>.02:
			release(g,link,key if link.time<link.warning else "")
			return false
		var p:Vector2=g.xz(member.node.position)
		if link.time<link.warning and p.distance_squared_to(link.starts[pair.size()])>.12:
			release(g,link)
			return false
		if member.pack.home.distance_to(p)>24.:
			release(g,link)
			return false
		pair.append(member)
	var previous:float=link.time
	link.time+=dt
	var t0:float=(previous-link.warning)/link.travel
	var t1:float=(link.time-link.warning)/link.travel
	if t0<0. and t1>=0.:_strike(g,link,pair,hero)
	for j in 2:
		var member:Dictionary=pair[j]
		if link.closed or member.dead:break
		member.pack.handled=g.wild.travel_time
		member.clock+=dt
		member.cool-=dt
		member.hunt.delay-=dt
		g.motion.foe(member,dt)
		if link.mode==PINCER:_charge(g,link,member,j,hero,t0,t1)
		if member.dead:continue
		Gait.sense(g,member,g.xz(member.node.position))
		var phase:float=.58*minf(1.,link.time/link.warning)+.42*clampf(t1,0.,1.)
		if link.mode==PINCER and t1>0. and member.node.creature and not member.node.creature._legs.is_empty():
			member.node.pose(dt,"run",0.)
		else:member.node.pose(dt,"attack",phase)
	if t1>=1.:release(g,link)
	return true
