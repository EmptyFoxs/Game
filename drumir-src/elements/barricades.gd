extends RefCounted

const HEIGHT={"powder":1.21,"rime":1.42,"water":1.18,"oil":1.18,"crate":.97,"fence":1.12,"door":1.89}
const RADIUS={"powder":.485,"rime":.49,"water":.47,"oil":.47,"crate":.57,"fence":.19,"door":.18}
const DURABILITY={"powder":1,"rime":2,"water":1,"oil":1,"crate":1,"fence":2,"door":3}
const LABEL={"powder":"Порох","rime":"Ледяная жила","water":"Вода","oil":"Масло","crate":"Ящик","fence":"Частокол","door":"Створка ворот"}
const TINT={"powder":Color("ff8564"),"rime":Color("a1e9ff"),"water":Color("6fe7ff"),"oil":Color("ffbf60"),"crate":Color("ffd69b"),"fence":Color("ffd69b"),"door":Color("ffd69b")}
const FUSE:=.88
const BLAST:=2.62
var fuses:=[]
var timber=preload("res://elements/timber.gd").new()
var items:=[]
var chips:=[]
var camps:={}
var pending:=true
var scan:=0.
var last_encounter:=-1
var g

func _discard(node):
	if is_instance_valid(node) and not node.is_queued_for_deletion():
		node.hide()
		node.queue_free()

func clear():
	for item in items:_discard(item.node)
	for bit in chips:_discard(bit.mesh)
	chips.clear()
	for fuse in fuses:_discard(fuse.node)
	fuses.clear()
	items.clear()
	camps.clear()
	pending=true
	scan=0.
	last_encounter=-1

func _mesh(kind:String,p:Vector3)->MeshInstance3D:
	var node:=MeshInstance3D.new()
	node.mesh=timber.timber(kind)
	node.position=p
	g.units.add_child(node)
	return node

# An upright gate and a fence have thin, oriented colliders. The same chain
# of contact volumes is used for rolled collisions, staff shots and steel.
func spawn(kind:String,p:Vector2,rotation:=.0)->bool:
	if items.size()+fuses.size()>=12 or not HEIGHT.has(kind):return false
	var wide:=kind in ["door","fence"]
	var reach:=1.03 if wide else .59
	if not g.in_bounds(p,reach):return false
	if g.wild.active:
		if not g.wild.data.land(p) or not g.wild.valid(p,reach):return false
		if p.distance_squared_to(g.wild.center(g.wild.region(p)))<484.:return false
	if g.locals.active:
		for site in g.locals.sites.values():
			if p.distance_squared_to(site.pos)<4.4:return false
		if g.locals.data.has("traps"):
			for trap in g.locals.data.traps:
				if trap is Vector2 and p.distance_squared_to(trap)<1.7:return false
	if g.trail.active:
		for site in g.trail.points+g.trail.traps:
			if p.distance_squared_to(site.at)<4.:return false
	if p.distance_squared_to(g.xz(g.hero.position))<(reach+1.)*(reach+1.):return false
	for f in g.foes:
		if _live(f) and p.distance_squared_to(g.xz(f.node.position))<(reach+.68)*(reach+.68):return false
	for other in items:
		if p.distance_squared_to(other.p)<pow(other.reach+reach,2):return false
	var line:=PackedVector2Array()
	if wide:
		var axis:=Vector2.from_angle(-rotation)
		for i in range(-3,4):line.append(p+axis*(.27 if kind=="fence" else .245)*i)
	else:line.append(p)
	var node:=_mesh(kind,g.floor_pos(p))
	node.rotation.y=rotation
	items.append({"p":p,"kind":kind,"node":node,"reach":reach,"r":RADIUS[kind],
			"hp":DURABILITY[kind],"line":line,"tilt":.0,"weight":.0})
	return true

func _live(f)->bool:
	return not f.dead and not f.get("veiled",false) and is_instance_valid(f.node) and not f.node.is_queued_for_deletion()

func _legacy():
	match g.stage:
		0:
			spawn("water",Vector2(-1.34,11.3))
			spawn("oil",Vector2(3.86,11.7))
			spawn("crate",Vector2(5.21,11.36),.18)
			spawn("powder",Vector2(2.93,9.98))
			spawn("fence",Vector2(-5.41,9.17),.26)
		1:
			spawn("water",Vector2(-2.14,4.7))
			spawn("rime",Vector2(-1.93,-3.42))
			spawn("oil",Vector2(2.13,-2.1))
			spawn("crate",Vector2(4.24,-8.33),.32)
		2,3:
			spawn("fence",Vector2(-5.35,-13.51),-.25)
			spawn("door",Vector2(-3.22,-13.78))
			spawn("crate",Vector2(-6.73,-15.18),.29)
			spawn("oil",Vector2(-1.44,-11.24))
			spawn("water",Vector2(3.21,-10.14))
			spawn("fence",Vector2(5.98,-11.84),.36)
			spawn("powder",Vector2(-2.88,-9.62))
			spawn("rime",Vector2(5.49,-14.21))

func _trail():
	var p:Vector2=g.trail.base
	var end:Vector2=g.trail.destination
	var edge:=p.direction_to(end).orthogonal()
	var signum:=1. if g.trail.seed_value%2==0 else -1.
	var rotation:float=-edge.angle()
	spawn("water",p.lerp(end,.19)+edge*1.51*signum)
	spawn("oil",p.lerp(end,.28)-edge*1.66*signum)
	spawn("crate",p.lerp(end,.28)-edge*2.98*signum,rotation+.34)
	var bend:=p.lerp(end,.54)
	spawn("door",bend+edge*1.84,rotation)
	spawn("fence",bend+edge*3.95,rotation)
	spawn("fence",bend-edge*2.57,rotation)
	spawn("powder",p.lerp(end,.35)-edge*1.63*signum)
	spawn("rime",p.lerp(end,.71)+edge*2.08*signum)

func _dungeon():
	var layout=["water","oil","door","fence","crate","rime","powder"]
	var k:=0
	for f in g.foes:
		if not _live(f):continue
		var home:Vector2=g.xz(f.node.position)
		for n in 9:
			var a:float=(n+g.locals.level)*2.4+k*1.59
			if spawn(layout[k],home+Vector2.from_angle(a)*2.05,-a):
				k+=1
				break
		if k>=layout.size():break

func _camps():
	var pos:Vector2=g.xz(g.hero.position)
	for i in range(items.size()-1,-1,-1):
		if pos.distance_squared_to(items[i].p)>900.:
			_discard(items[i].node)
			items.remove_at(i)
	for key in camps.keys():
		if pos.distance_squared_to(camps[key])>1600.:camps.erase(key)
	if g.wild.sail():return
	for f in g.foes:
		if not _live(f) or not f.has("pack") or not f.pack.has("group"):continue
		var key:String=f.pack.group
		if camps.has(key) or pos.distance_squared_to(f.pack.home)>441.:continue
		camps[key]=f.pack.home
		var forward:=Vector2.from_angle((key.hash()%360)*PI/180.)
		var side:=forward.orthogonal()
		var origin:Vector2=f.pack.home
		spawn("water",origin+forward*1.85)
		spawn("oil",origin-forward*1.85)
		# Two competing tactics. One visible prop per pack, with a second
		# angle for uneven ground. No drop or sellable contents on stream-in.
		var kind:="rime" if key.hash()%2==0 else "powder"
		if not spawn(kind,origin+side*1.71-forward*1.69):
			spawn(kind,origin-side*1.84+forward*1.64)
		spawn("crate",origin-side*1.66-forward*1.93,.57)
		if key.hash()%3==0:spawn("fence",origin+side*3.42,-forward.angle())
		if g.wild.climate._wet>.56 and g.wild.valid(origin,.56):
			g.elements.spill("water",origin,2.1)

func _populate(dt:float):
	# The world scene is streamed after spawn_stage. Wait until the first
	# simulation tick when its navmesh, sites and actual enemies are ready.
	if g.in_city or g.arena14.active or g.hunts14.active or g.expedition.active or g.keeper!=null:return
	if g.wild.active:
		scan-=dt
		if scan<=0.:
			scan=.61
			_camps()
		return
	if g.trail.active and last_encounter!=g.trail.seed_value:
		clear()
		last_encounter=g.trail.seed_value
	if not pending or g.foes.is_empty():return
	pending=false
	if g.locals.active:
		if g.locals.hostile() and not g.locals.annex:_dungeon()
	elif g.trail.active:_trail()
	elif g.abbey.visible:_legacy()

func step(dt:float):
	var was:=items.size()
	_populate(dt)
	if items.size()!=was and g.detail_quality()==2:g.display16.lighting.decor.apply(g,true)
	_burn(dt)
	for item in items:
		item.weight=maxf(0.,item.weight-dt)
		if item.tilt<=0.:continue
		item.tilt=maxf(0.,item.tilt-dt)
		item.node.rotation.z=.14*sin(item.tilt*32.)*smoothstep(0.,.32,item.tilt)
	for i in range(chips.size()-1,-1,-1):
		var e=chips[i]
		e.life-=dt
		if e.life<=0.:
			_discard(e.mesh)
			chips.remove_at(i)
			continue
		var node:MeshInstance3D=e.mesh
		var v:Vector3=e.velocity
		node.position+=v*dt+Vector3.DOWN*6.4*dt*dt
		v.y-=12.8*dt
		if node.position.y<e.floor_y and v.y<0.:
			node.position.y=e.floor_y
			v*=Vector3(.55,-.34,.55)
		e.velocity=v
		node.rotation+=e.spin*dt*smoothstep(0.,.9,e.life)
		node.scale=Vector3.ONE*maxf(.01,smoothstep(.0,.24,e.life))

func _splinter(p:Vector3,force:Vector2,ice:=false):
	for i in (4 if g.quality==0 else 8):
		if chips.size()>=32:break
		var axis:=Vector2.from_angle(i*2.4+p.x)
		var v:=axis*(.92+sin(i*4.9)*.68)+force*.72
		var bit:=_mesh("crystal" if ice else ("hoop" if i%4==1 else "chip"),p+Vector3(0,.47,.0))
		bit.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bit.rotation=Vector3(axis.x,i*.46,axis.y)
		chips.append({"mesh":bit,"life":.81+.18*absf(axis.x),"floor_y":p.y+.074,
				"velocity":Vector3(v.x,1.49+cos(i*3.71)*1.38,v.y),"spin":Vector3(4.*axis.x,5.,8.*axis.y)})

func hit(item,points:int,force:=Vector2.ZERO):
	if item.hp<=0:return
	item.hp-=points
	if item.hp>0:
		item.tilt=.32
		g.sparks(item.p,TINT[item.kind])
		g.sound.play("hit")
		return
	items.erase(item)
	if item.kind=="powder":
		item.remaining=FUSE
		fuses.append(item)
		g.ring(item.p,BLAST,TINT.powder,FUSE)
		g.elements.label(item.p,"Запал!",TINT.powder)
		g.sound.play("hit")
		return
	_splinter(item.node.position,force,item.kind=="rime")
	_discard(item.node)
	g.sound.play("heavy")
	if item.kind=="rime":
		g.elements.spill("water",item.p,2.1)
		g.elements.frost(item.p,.62)
		g.sound.play("crystal")
	elif item.kind in ["water","oil"]:
		g.elements.spill(item.kind,item.p,2.36 if item.kind=="water" else 2.04)
		g.elements.label(item.p,LABEL[item.kind],TINT[item.kind])
	else:
		g.sparks(item.p,TINT[item.kind])
		g.ring(item.p,.86,TINT[item.kind],.31)

# Only process charges present at the start of this tick. Chain reactions
# light a new fuse instead of recursing through the mutable prop list.
func _burn(dt:float):
	for i in range(fuses.size()-1,-1,-1):
		var item=fuses[i]
		var wet:=false
		for pool in g.elements.pools:
			if pool.kind in ["water","ice"] and item.p.distance_squared_to(pool.p)<=pool.r*pool.r and g.clear_path(item.p,pool.p):
				wet=true
				break
		item.remaining-=dt
		if not wet and item.remaining>0.:
			item.node.rotation.z=.046*sin(item.remaining*42.)
			item.node.position.y=g.floor_pos(item.p).y+.048*absf(sin(item.remaining*21.))
			continue
		fuses.remove_at(i)
		_discard(item.node)
		_splinter(item.node.position,Vector2.ZERO)
		if wet:
			g.elements.label(item.p,"Запал потух",TINT.water)
			g.elements.aura.strike(g,"steam",item.p,.84,TINT.water)
			continue
		g.elements.aura.strike(g,"burn",item.p,BLAST,TINT.powder)
		g.sound.play("heavy")
		g.elements.ignite(item.p,BLAST)
		for f in g.elements._foes(item.p,BLAST):
			var q:Vector2=g.xz(f.node.position)
			var falloff:=smoothstep(.41,BLAST,q.distance_to(item.p))
			g.elements._secondary(f,lerpf(32.,12.,falloff))
			if f.dead or f.kind=="boss":continue
			f.shove=item.p.direction_to(q)*lerpf(4.24,2.12,falloff)/sqrt(g.motion.mass(f))
			f.stun=maxf(f.stun,.33)
			f.wind=0.
		# Friendly splash is displacement, never an off-screen death. Guard
		# and dodge retain their ordinary mitigation.
		var p:Vector2=g.xz(g.hero.position)
		if p.distance_to(item.p)<BLAST and g.clear_path(p,item.p) and g.invulnerable<=0.:
			var incoming:=p.direction_to(item.p)
			g.motion.kick(incoming,true,g.state=="block" and g.face.dot(incoming)>.32)

func nearest(p:Vector2,r:float):
	var pick=null
	var best:=r*r
	for item in items:
		var d:=p.distance_squared_to(item.p)
		if d<=best and g.clear_path(p,item.p):
			pick=item
			best=d
	return pick

func smash(center:Vector2,radius:float):
	for i in range(items.size()-1,-1,-1):
		var item=items[i]
		if center.distance_to(item.p)<=radius+item.r and g.clear_path(center,item.p):
			hit(item,3,center.direction_to(item.p))

func sweep(stroke,before,blade,chain:int,echo:bool):
	if items.is_empty():return
	var source=g.ghost if echo else g.hero
	if not is_instance_valid(source):return
	var p:Vector2=g.xz(source.position)
	var count:=clampi(ceili(before[1].distance_to(blade[1])/.14),1,18)
	for i in range(items.size()-1,-1,-1):
		var obj=items[i]
		if p.distance_squared_to(obj.p)>13.7 or stroke.victims.has(obj.node) or not g.clear_path(p,obj.p):continue
		var touched:=false
		for q in obj.line:
			var anchor:Vector3=g.floor_pos(q)
			for j in count+1:
				var t:=float(j)/count
				var a:Vector3=before[0].lerp(blade[0],t)
				var b:Vector3=before[1].lerp(blade[1],t)
				if g.blade_contact(a,b,anchor,obj.r,HEIGHT[obj.kind]+.27)!=null:
					touched=true
					break
			if touched:break
		if touched:
			stroke.victims.append(obj.node)
			hit(obj,3 if chain==2 else 1,p.direction_to(obj.p))

# Earliest swept circle vs a capsule. A continuous side plane avoids the
# scalloped edges and repeated contacts of the old chain of round posts.
# Travel, melee clearances and projectiles now agree on the same shape.
func obstruction(a:Vector2,b:Vector2,padding:float,moving:=false):
	if items.is_empty():return null
	var delta:=b-a
	var reach:=delta.length()+padding
	var pick=null
	var first:=INF
	var normal:=Vector2.ZERO
	for obj in items:
		var broad:float=reach+obj.reach
		if a.distance_squared_to(obj.p)>broad*broad:continue
		var radius:float=padding+obj.r
		var line:PackedVector2Array=obj.line
		if line.size()>1:
			var axis:=line[0].direction_to(line[-1])
			var n:=axis.orthogonal()
			var half:float=(line[-1]-obj.p).dot(axis)
			var delta_n:=delta.dot(n)
			var height:float=(a-obj.p).dot(n)
			if height<0.:
				height=-height
				n=-n
				delta_n=-delta_n
			if delta_n<-.000001 or (not moving and height<=radius):
				var t:=maxf(0.,(height-radius)/maxf(.000001,-delta_n))
				if t<first and t<=1. and absf((a-obj.p+delta*t).dot(axis))<=half:
					first=t
					normal=n
					pick=obj
		for i in range(0,line.size(),maxi(1,line.size()-1)):
			var anchor:=line[i]
			if moving and (a-anchor).dot(delta)>=-.0000001:continue
			var t:float=g.contact(a,b,anchor,radius)
			if t>=first:continue
			first=t
			normal=anchor.direction_to(a.lerp(b,t))
			pick=obj
	if pick==null:return null
	return {"item":pick,"t":first,"normal":normal}

func shot(a:Vector2,b:Vector2,t:float,damage:int)->bool:
	var hit_at=obstruction(a,b,.17)
	if hit_at==null or hit_at.t>=t or not g.clear_path(a,a.lerp(b,hit_at.t)):return false
	hit(hit_at.item,damage,a.direction_to(b))
	return true

func block(unit,next:Vector2)->Vector2:
	if items.is_empty() or unit==g.ghost:return next
	var p:Vector2=g.xz(unit.position)
	var player:bool=unit==g.hero
	var r:float=g.body_radius(unit)
	var assist:bool=player and (g.destination!=null or (g.locals.active and not g.locals.trail.is_empty()) or (g.wild.active and not g.wild.track.is_empty()))
	for pass_index in 4:
		var delta:=next-p
		if delta.length_squared()<.00000001:return next
		var result=obstruction(p,next,r,true)
		if result==null:return next
		var obj=result.item
		var knock:=false
		if not player:
			for f in g.foes:
				if f.node==unit:
					knock=f.shove.dot(-result.normal)>3.
					break
		# A scrape spends no battering force. A charge normal to the
		# surface can break it, then continue to the next collider.
		var inward:float=maxf(0.,-delta.dot(result.normal))
		obj.weight+=3.*minf(.16,inward)
		if knock or assist or obj.weight>1.95 or (player and g.state=="dodge" and obj.kind!="door"):
			hit(obj,3,delta.normalized())
			continue
		p=p.lerp(next,maxf(0.,result.t-.0001))
		var tangent:Vector2=(next-p).slide(result.normal)
		if tangent.length_squared()<.00000001:return p
		next=g.slide(p,tangent,r)
	# Opposing constraints in a tight corner. Never project through either.
	return p
