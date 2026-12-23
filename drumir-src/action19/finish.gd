extends RefCounted

# A single, deliberate strike. No forced camera, teleport, invulnerability,
# replay by a shadow or separate reward path. Keep a reference only as long
# as the target belongs to *this* encounter (packs stream out and back in).
const REACH := [2.08, 5.2, 2.58]
const DURATION := [.61, .54, .48]
const COLOR := [Color("ffce76"), Color("8bebff"), Color("b1ffd2")]
const TITLE := ["Гром щита", "Сбор искр", "Шаг сквозь тень"]
const FOLLOW := [.66, 0., 1.18]
var g
var cooldown := 0.
var shown := {}

func _init(game):
	g=game

func reset():
	cooldown=0.
	shown={}

func executing()->bool:
	return g.state=="attack" and g.hero_hit.has("execution")

func available()->bool:
	if cooldown>0. or g.arena14.active or g.hunts14.active or g.wild.harvest.active():return false
	if g.state not in ["idle","run"] and not (g.state=="attack" and g.phase>.655 and not executing()):return false
	return g.paths.can_fight() and not g.wild.sail()

func _present(f:Dictionary)->bool:
	if f.is_empty() or f.dead or f.hp<=0 or f.kind=="boss" or f.get("veiled",false):return false
	if f.hp>f.maximum*(.28 if f.get("breach",0.)>0. else .18):return false
	if not is_instance_valid(f.node) or f.node.is_queued_for_deletion() or not f.node.is_visible_in_tree():return false
	for enemy in g.foes:
		if is_same(enemy,f):return true
	return false

func _clear(f:Dictionary,reach:float)->bool:
	var p:Vector2=g.xz(g.hero.position)
	var q:Vector2=g.xz(f.node.position)
	if p.distance_squared_to(q)>reach*reach or not g.clear_path(p,q):return false
	if g.elements.props.obstruction(p,q,.075)!=null:return false
	if g.build.job==1 and not is_same(g.intercept(p,q),f):return false
	return true

func target()->Dictionary:
	if not available():return {}
	var lock:Dictionary=g.assist.current()
	var victim:Dictionary={}
	var d:float=REACH[g.build.job]
	for f in g.foes:
		if not lock.is_empty() and not is_same(f,lock):continue
		if not _present(f) or not _clear(f,d):continue
		if not g.camera.is_position_in_frustum(f.node.position+Vector3.UP):continue
		d=g.xz(g.hero.position).distance_to(g.xz(f.node.position))
		victim=f
	return victim

func begin(f:Dictionary)->bool:
	if not available() or not _present(f) or not _clear(f,REACH[g.build.job]):return false
	if "watch" in g:g.watch.break_cover()
	if g.locals.active:g.locals.stop()
	if g.wild.active:g.wild.stop_walk()
	g.destination=null
	g.motion.stop()
	g.buffer=0.
	g.attack_held=false
	g.face=g.xz(g.hero.position).direction_to(g.xz(f.node.position))
	if g.face.is_zero_approx():g.face=Vector2.UP
	g.aim(g.hero,g.face)
	g.combo=2 if g.build.job==0 else 0
	g.cast=g.build.job==1
	g.hero_hit=g.start_hit()
	g.hero_hit.execution=f
	g.hero_hit.done=true
	g.state="attack"
	g.phase=0.
	g.length_sec=DURATION[g.build.job]/clampf(g.build.attack_speed(),.87,1.28)
	g.last_hit=-10.
	cooldown=2.8
	g.ring(g.xz(f.node.position),.86,COLOR[g.build.job],.33)
	shown={}
	return true

func cancel():
	if not executing() or g.hero_hit.get("resolved",false):return
	g.state="idle"
	g.phase=0.
	g.cast=false
	g.buffer=0.
	g.hero_hit.clear()
	g.elements.label(g.xz(g.hero.position),"Добивание сорвано",Color("ff996d"))

func advance(old:float,t:float):
	var f:Dictionary=g.hero_hit.execution
	if g.hero_hit.get("resolved",false) or not _present(f):return
	var p:Vector2=g.xz(g.hero.position)
	var q:Vector2=g.xz(f.node.position)
	if old<.25:
		# Limited tracking before commitment. A sidestep can still dodge.
		var turn:=maxf(0.,minf(.25,t)-old)*1.6
		g.face=g.face.rotated(clampf(g.face.angle_to(q-p),-turn,turn))
		g.aim(g.hero,g.face)
	var stride:float=FOLLOW[g.build.job]*(smoothstep(.06,.43,t)-smoothstep(.06,.43,old))
	var room:=maxf(0.,(q-p).dot(g.face)-1.21)
	if minf(stride,room)>.00001:g.move_unit(g.hero,g.face*minf(stride,room))

func _land(f:Dictionary,point:Vector3):
	g.hero_hit.resolved=true
	var at:Vector2=g.xz(f.node.position)
	var job:int=g.build.job
	# All normal immunity, damage and kill hooks still apply. The last
	# argument limits the displayed damage to the remaining health.
	g.damage_foe(f,f.hp,g.face,true,point,true)
	if not f.dead:return
	var p:Vector2=g.xz(g.hero.position)
	g.elements.label(p,TITLE[job],COLOR[job])
	g.elements.aura.finisher(g,job,point,COLOR[job])
	g.ring(at,1.37,COLOR[job],.41)
	match job:
		0:
			# Push back nearby ordinary attackers, without a second kill roll.
			g.ring(p,2.52,COLOR[job],.48)
			for other in g.foes:
				if other.dead or other.kind=="boss" or other.get("veiled",false):continue
				var q:Vector2=g.xz(other.node.position)
				if p.distance_squared_to(q)>6.35 or not g.clear_path(p,q):continue
				if g.elements.props.obstruction(p,q,.06)!=null:continue
				other.shove=p.direction_to(q)*2.65/sqrt(g.motion.mass(other))
				other.stun=maxf(other.stun,.27)
				other.wind=0.
		1:
			g.mana=minf(g.max_mana,g.mana+12.)
		2:
			g.cooldown[2]=0.
			g.ring(p,.93,COLOR[job],.26)

func pose(t:float):
	var h:Dictionary=g.hero_hit
	var f:Dictionary=h.execution
	var old:float=h.last
	h.last=t
	var job:int=g.build.job
	var at:float=g.CAST_POINT if g.cast else g.BLADE_LOCK
	if old<at and t>=at:g.sound.play(["heavy","crystal","thrust"][job])
	if job==1:
		if t<at or old>=at:return
		if _present(f) and _clear(f,REACH[job]+.08) and g.face.dot(g.xz(g.hero.position).direction_to(g.xz(f.node.position)))>.94:
			var point:Vector3=f.node.position+Vector3.UP*.94
			g.elements.aura.arc(g,g.hero.cast_origin(),point)
			_land(f,point)
		else:g.elements.label(g.xz(g.hero.position),"Цель ушла",COLOR[job])
		return
	var edge:PackedVector3Array=g.hero.blade_points()
	var previous:PackedVector3Array=h.blade
	h.blade=edge
	if t<at or old>g.BLADE_END or edge.size()!=2:return
	if previous.size()!=2:previous=edge
	var first:=clampf((at-old)/maxf(.00001,t-old),0.,1.)
	var last:=clampf((g.BLADE_END-old)/maxf(.00001,t-old),0.,1.)
	var a:=PackedVector3Array([previous[0].lerp(edge[0],first),previous[1].lerp(edge[1],first)])
	var b:=PackedVector3Array([previous[0].lerp(edge[0],last),previous[1].lerp(edge[1],last)])
	g.effects.append({"type":"steel","a":a,"b":b,"life":.123,"max":.123,"color":COLOR[job]})
	if h.get("resolved",false):return
	if _present(f) and _clear(f,REACH[job]+.08):
		var length:=maxf(a[0].distance_to(b[0]),a[1].distance_to(b[1]))
		var count:=clampi(ceili(length/.068),1,24)
		for j in count+1:
			var u:=float(j)/count
			var point=g.blade_contact(a[0].lerp(b[0],u),a[1].lerp(b[1],u),f.node.position,g.body_radius(f.node),1.90)
			if point!=null:
				_land(f,point)
				return
	if t>=g.BLADE_END:
		g.elements.label(g.xz(g.hero.position),"Промах",COLOR[job])
		h.resolved=true

# Keep the action under a stationary thumb. Highlight the victim separately;
# the normal lock/unlock gesture on a body stays available at all times.
func hud(h):
	shown={}
	if h.sight.moved:return
	var f:=target()
	if f.is_empty():return
	var y:float=h.size.y-162.
	for point in [Vector2(h.size.x*.5+128.,y),Vector2(h.size.x*.5+128.,y-76.),Vector2(h.size.x*.5-102.,y-76.),Vector2(h.size.x*.5,y-150.)]:
		var box:=Rect2(point-Vector2(80,30),Vector2(160,60))
		var free:=true
		for rect in h.zones.values():
			if rect is Rect2 and box.grow(6.).intersects(rect):
				free=false
				break
		if not free:continue
		if h.touch:
			for i in h.OFFSETS.size():
				if box.grow(h.action_radius(i)+14.).has_point(h.action_center(i)):free=false
		if not free:continue
		shown=f
		h.button("finish19","Добить" if h.touch else "Добить  G",point,160.,true,60.)
		var chest:Vector2=g.camera.unproject_position(f.node.position+Vector3.UP)
		var pulse:=sin(g.elapsed*8.)
		var c:Color=COLOR[g.build.job]
		for a in [PI*.5,PI*1.5]:
			h.draw_arc(chest,37.+pulse*3.,a-.58,a+.58,14,Color(h.INK,.9),6.,true)
			h.draw_arc(chest,37.+pulse*3.,a-.58,a+.58,14,c,3.,true)
		return
