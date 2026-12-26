extends RefCounted

# Encounters own their terrain. The only persistent choice is the liquid
# carried by this hero. Switching liquids never resets the refill timer.
const Aura=preload("res://elements/aura.gd")
const FLASK_SECONDS:=20.
const LIMIT:=10
var g
var aura=Aura.new()
var props=preload("res://elements/barricades.gd").new()
var codex=preload("res://elements/codex.gd").new()
var pools:=[]
var flask:=0
var refill:=0.
var tide_stage:=0
var reaction:=false
var epoch:=-1
var clock:=0.

func setup(game):
	g=game
	props.g=g

func fresh():
	flask=0
	refill=0.
	codex.pick=0
	enter()

func read_save(cfg:ConfigFile):
	fresh()
	var selected=cfg.get_value("elements","flask",0)
	if selected is int and selected in [1,2]:flask=selected

func write(cfg:ConfigFile):
	if flask>0:cfg.set_value("elements","flask",flask)

func _drop(i:int):
	var layer=pools[i].mesh
	if is_instance_valid(layer) and not layer.is_queued_for_deletion():
		layer.hide()
		layer.queue_free()
	pools.remove_at(i)

func enter():
	tide_stage=0
	epoch=-1
	clock=0.
	aura.clear()
	props.clear()
	for i in range(pools.size()-1,-1,-1):_drop(i)

func command(cmd:String)->bool:
	if cmd=="elem15" and g.page=="atlas15":
		g.panel("elem15")
		return true
	if g.page!="elem15":return false
	if cmd=="elem15_back":
		g.panel("atlas15")
	elif cmd.begins_with("elem15_recipe_"):
		codex.pick=clampi(int(cmd.get_slice("_",2)),0,codex.TITLES.size()-1)
	elif cmd.begins_with("elem15_flask_"):
		flask=clampi(int(cmd.get_slice("_",2)),0,2)
		if g.has_save:g.save_game()
		g.sound.play("chime")
	g.hud.queue_redraw()
	return true

func draw(h):
	codex.show_page(h,flask,refill)

func hud(h):
	if not g.paths.can_fight():return
	for fuse in props.fuses:
		var top:Vector3=fuse.node.position+Vector3.UP*1.76
		if not g.camera.is_position_in_frustum(top):continue
		var point:Vector2=g.camera.unproject_position(top)
		if not h.in_play_area(point):continue
		h.draw_circle(point,21.,Color(h.INK,.87),true,-1.,true)
		h.draw_arc(point,19.,-PI*.5,TAU*fuse.remaining/props.FUSE-PI*.5,24,props.TINT.powder,3.,true)
		h.words("!",point,22,h.IVORY)
	if props.items.is_empty():return
	var near=props.nearest(g.xz(g.hero.position),2.65)
	if near==null:return
	var pt:Vector2=g.camera.unproject_position(near.node.position+Vector3.UP*(props.HEIGHT[near.kind]+.36))
	if not h.in_play_area(pt):return
	for box in h.zones.values():
		if box is Rect2 and box.grow(17.).has_point(pt):return
	var note:String=props.LABEL[near.kind]
	if props.DURABILITY[near.kind]>1:note+="  ·  "+str(near.hp)
	var r:=Vector2(h.BODY.get_string_size(note,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+22,25)
	var tag:=Rect2(pt-r*.5,r)
	h.draw_colored_polygon(h.bevel(tag,6),Color("080f17ce"))
	h.words(note,pt,16,props.TINT[near.kind])

func paint(a,low:bool):
	aura.paint(g,a,low,pools)

func label(p:Vector2,s:String,c:Color):
	g.floating.append({"p":p,"text":s,"color":c,"life":1.08})

func _enabled()->bool:
	return not g.in_city and not g.arena14.active and (not g.locals.active or g.locals.hostile()) and not g.wild.sail()

func _live(f)->bool:
	return not f.is_empty() and not f.dead and not f.get("veiled",false) and is_instance_valid(f.node) and not f.node.is_queued_for_deletion()

func _inside(a:Vector2,b:Vector2,r:float)->bool:
	return a.distance_squared_to(b)<=r*r and g.clear_path(a,b)

func _foes(p:Vector2,r:float)->Array:
	var result:=[]
	for f in g.foes:
		if not _live(f):continue
		var at:Vector2=g.xz(f.node.position)
		if _inside(p,at,r) and props.obstruction(p,at,.04)==null:result.append(f)
	return result

func _change(q,kind:String,duration:float):
	q.kind=kind
	q.age=0.
	q.life=duration
	q.next=.5
	q.start=clock
	aura.retint(q)

func spill(kind:String,p:Vector2,r:float):
	if not _enabled() or not g.in_bounds(p) or kind not in ["water","oil","ash"]:return
	if g.wild.active and not g.wild.data.land(p):return
	var life:=6. if kind=="ash" else 15.
	# Repeated hits at the same spot refresh one pool and never multiply
	# a burn by adding duplicate oil at the exact same position.
	for q in pools:
		if q.kind==kind and p.distance_squared_to(q.p)<.64:
			q.life=life
			aura.retint(q)
			return
	if pools.size()>=LIMIT:_drop(0)
	var pool:={"kind":kind,"p":p,"r":r,"mesh":aura.ground(g,p,r)}
	_change(pool,kind,life)
	pools.append(pool)
	if kind!="ash":aura.strike(g,"spill",p,r,Aura.ICE if kind=="water" else Aura.WOOD,.49)

func grip(p:Vector2)->float:
	for q in pools:
		if q.kind=="ice" and _inside(q.p,p,q.r):return .19
	return 1.

func _pour(f):
	if flask==0 or refill>0. or not _live(f) or not _enabled():return
	var p:Vector2=g.xz(f.node.position)
	refill=FLASK_SECONDS
	spill("water" if flask==1 else "oil",p,2.17)
	label(p,"Фляга  ·  вода" if flask==1 else "Фляга  ·  масло",Aura.ICE if flask==1 else Aura.WOOD)

func outgoing(f,amount:float,strong:bool)->float:
	if amount<=0. or not _enabled():return amount
	if not reaction and flask>0 and refill<=0. and g.state=="attack" and not g.cast and g.hero_hit.get("victims",[]).has(f.node):
		_pour(f)
	if strong and f.get("rime_until",0.)>clock:
		f.rime_until=0.
		f.fracture_until=clock+3.
		var p:Vector2=g.xz(f.node.position)
		aura.strike(g,"ice",p,1.46,Aura.ICE)
		g.sound.play("crystal")
		label(p,"Раскол  +35%",Aura.WHITE)
		return amount*1.35
	if f.get("fracture_until",0.)>clock:return amount*1.15
	return amount

func freeze(f,duration:float):
	if _enabled() and _live(f) and f.kind!="boss":
		f.rime_until=clock+duration

func frost(p:Vector2,r:float):
	if not _enabled():return
	for q in pools:
		if q.kind!="water" or not _inside(p,q.p,r+q.r):continue
		_change(q,"ice",6.)
		aura.strike(g,"ice",q.p,q.r,Aura.ICE)
		label(q.p,"Гололёд",Aura.WHITE)
		for f in _foes(q.p,q.r):
			if f.kind!="boss":
				f.wind=0.
				f.stun=maxf(f.stun,.65)
				f.rime_until=maxf(f.get("rime_until",0.),clock+.65)
				g.effects.append({"type":"hoarfrost","target":f.node,"foot":f.node.position,"life":.65,"max":.65})

# Bonus damage from a reaction is part of the initiating hit. Do not
# spend a second counter, apply a second impact impulse or let a burning
# floor break posture by itself. Damage and kills still use the real path.
func _secondary(f,damage:float):
	var counter:float=g.counter_time
	var stop:float=g.impact_time
	var shake:float=g.shake
	var impulse:Vector2=f.shove
	var stun:float=f.stun
	var first=null
	var point:Vector2=g.xz(f.node.position)
	for note in g.floating:
		if note.life>=.719 and note.text.is_valid_int() and note.p.distance_squared_to(point)<.00001:
			first=note
			break
	var size:int=g.floating.size()
	reaction=true
	g.counter_time=0.
	g.damage_foe(f,damage,Vector2.ZERO)
	g.counter_time=counter
	g.impact_time=stop
	g.shake=shake
	reaction=false
	if not f.dead:
		f.shove=impulse
		if f.stun<=.131:f.stun=stun
	if first!=null:
		for i in range(size,g.floating.size()):
			var entry=g.floating[i]
			if entry.text.is_valid_int() and entry.p.distance_squared_to(point)<.00001:
				first.text=str(int(first.text)+int(entry.text))
				g.floating.remove_at(i)
				break

func conduct(linked:Array,power:float):
	if linked.is_empty() or not _enabled():return
	var struck:={}
	var announced:=false
	for q in pools:
		if q.kind!="water":continue
		var fed:=false
		for f in linked:
			if is_instance_valid(f.node) and _inside(q.p,g.xz(f.node.position),q.r):
				fed=true
				break
		if not fed:continue
		var origin:Vector3=q.mesh.position+Vector3.UP*.1
		aura.strike(g,"charge",q.p,q.r,Aura.TIDE,.51)
		for f in _foes(q.p,q.r):
			var id:int=f.node.get_instance_id()
			if struck.has(id):continue
			struck[id]=true
			aura.arc(g,origin,f.node.position+Vector3.UP*.88)
			_secondary(f,18.*power)
		if not announced:
			announced=true
			label(q.p,"Проводник",Aura.ICE)
	if not is_instance_valid(g.ghost) or g.ghost.is_queued_for_deletion():return
	for f in linked:
		if not _live(f) or not _inside(g.xz(g.ghost.position),g.xz(f.node.position),8.):continue
		aura.arc(g,g.ghost.cast_origin(),f.node.position+Vector3.UP,true)
		_secondary(f,22.*power)
		label(g.xz(g.ghost.position),"Ответ Тени",Aura.ECHO)
		break

func _poison(p:Vector2,r:float):
	var arts=g.paths.arts
	if arts.poison_steps<=0 or arts.poison.is_empty() or not is_instance_valid(arts.poison.node):return
	var center:Vector2=g.xz(arts.poison.node.position)
	if not _inside(p,center,r+g.body_radius(arts.poison.node)):return
	var damage:float=24.+6.*arts.poison_steps
	arts.poison_steps=0
	arts.poison={}
	aura.strike(g,"poison",center,2.08,Aura.LEAF)
	g.sound.play("heavy")
	label(center,"Вспышка яда",Aura.LEAF)
	for f in _foes(center,2.08):
		_secondary(f,damage)

func ignite(p:Vector2,radius:float):
	if not _enabled():return
	props.smash(p,radius)
	_poison(p,radius)
	var changed:=false
	for i in range(pools.size()-1,-1,-1):
		var q=pools[i]
		if not _inside(p,q.p,radius+q.r):continue
		match q.kind:
			"oil":
				_change(q,"burn",4.)
				aura.strike(g,"burn",q.p,q.r,Aura.FLAME)
				label(q.p,"Горение",Aura.SUN)
				changed=true
			"ice":
				_change(q,"water",9.)
				aura.strike(g,"spill",q.p,q.r,Aura.ICE)
				label(q.p,"Оттепель",Aura.ICE)
				changed=true
			"water":
				aura.strike(g,"steam",q.p,q.r,Aura.WHITE,1.45)
				for f in _foes(q.p,q.r):
					if f.kind!="boss":
						f.wind=0.
						f.stun=maxf(f.stun,1.1)
				label(q.p,"Пар",Aura.WHITE)
				_drop(i)
				changed=true
	if not changed:
		spill("ash",p,minf(radius,2.42))
		aura.flash_light(g,g.floor_pos(p),Aura.FLAME,1.57)

func _pulse(q):
	var when:float=q.start+q.next
	_poison(q.p,q.r)
	for f in _foes(q.p,q.r):
		if f.get("next_burn",0.)>when:continue
		f.next_burn=when+.45
		_secondary(f,6.)

# The siege portal washes the lane clean. Only after its real nav barrier
# is removed do the shallow pools become available for counterattacks.
func _tide():
	var t=g.siege.tide
	if not t.used or tide_stage>=2:return
	if t.remain>0.:
		if tide_stage==1:return
		tide_stage=1
		for i in range(pools.size()-1,-1,-1):
			var q=pools[i]
			if t.lane.has_point(q.p):
				if q.kind=="burn":aura.strike(g,"steam",q.p,q.r,Aura.WHITE,1.1)
				_drop(i)
		for i in range(props.items.size()-1,-1,-1):
			var obj=props.items[i]
			if t.lane.has_point(obj.p):props.hit(obj,3,Vector2.DOWN)
		return
	tide_stage=2
	for t01 in [.52,.82]:
		var p:=Vector2(t.lane.get_center().x,lerpf(t.lane.position.y,t.lane.end.y,t01))
		if g.locals.valid(p,.41):spill("water",p,1.67)

func step(dt:float):
	if g.trail.active and epoch!=g.trail.seed_value:
		enter()
		epoch=g.trail.seed_value
	clock+=dt
	refill=maxf(0.,refill-dt)
	props.step(dt)
	if g.siege.active:_tide()
	aura.step(dt)
	for i in range(pools.size()-1,-1,-1):
		var q=pools[i]
		q.life-=dt
		q.age+=dt
		if q.kind=="burn":
			while q.next<=minf(q.age+.00001,4.):
				_pulse(q)
				q.next+=.5
		if q.life<.00001:
			if q.kind=="burn":_change(q,"ash",6.)
			elif q.kind=="ice":_change(q,"water",8.)
			else:
				_drop(i)
				continue
		aura.pool_step(q)

func block(unit,next:Vector2)->Vector2:return props.block(unit,next)
func sweep(hit,before,blade,chain,echo):props.sweep(hit,before,blade,chain,echo)
func smash(p,radius):props.smash(p,radius)
func bolt(a:Vector2,b:Vector2,echo:bool,heavy:bool,victim)->bool:
	var t:float=INF if victim==null else g.contact(a,b,g.xz(victim.node.position),g.body_radius(victim.node)+.27)
	if props.shot(a,b,t,3 if heavy else (2 if echo else 1)):return true
	if victim!=null and not echo:_pour(victim)
	return false
func arrow(a:Vector2,b:Vector2,t:float)->bool:return props.shot(a,b,t,1)
func nearest_prop(pos:Vector2,reach:float):
	var item=props.nearest(pos,reach)
	return item.p if item!=null else null
func bear_smash(pos:Vector2,reach:float)->bool:
	var item=props.nearest(pos,reach)
	if item==null:return false
	props.hit(item,3,pos.direction_to(item.p))
	return true
