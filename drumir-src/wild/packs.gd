extends RefCounted

const Alliance=preload("res://wild/packs/alliance.gd")
const Gait=preload("res://wild/packs/gait.gd")
const Ranges=preload("res://wild/packs/ranges.gd")
const Book=preload("res://wild/packs/bestiary.gd")
const GROUP_STEP:=24.
const LOAD_DISTANCE:=24.
const UNLOAD_DISTANCE:=31.
const MAX_LIVE:=9
const ROAM_LIMIT:=7  # Two places stay free for a story encounter at the player.
const SAFE:=22.
var w
var g
var breeds=preload("res://wild/packs/breeds.gd").new()
var art=preload("res://wild/packs/wildlife.gd").new()
var _expiry:={}
var _guardians:={}
var _ambushes:={}
var _next_scan:=0.
var _cache:={}
var _last:=Vector2i(-200,-200)
var _safe:=false

func fresh():
	g.dangers.fresh()
	_expiry.clear()
	_guardians.clear()
	_ambushes.clear()
	reset()

func reset():
	_cache.clear()
	_last=Vector2i(-200,-200)
	_next_scan=0.

func read_save(cfg):
	fresh()
	g.dangers.read_save(cfg)
	var cleared=cfg.get_value("packs","guardians",{})
	if cleared is Dictionary:
		for i in range(w.data.PORT_START,w.data.PORT_END):
			if cleared.get(i,false)==true:_guardians[i]=true
	var saved=cfg.get_value("packs","cooldowns",{})
	if saved is Dictionary:
		for key in saved:
			var cd=saved[key]
			if key is String and cd is Dictionary and cd.get("pos") is Vector2 and (cd.get("until") is int or cd.get("until") is float):
				_expiry[key]=cd.duplicate()
	saved=cfg.get_value("packs","ambushes",{})
	if saved is Dictionary:
		for key in saved:
			var a=saved[key]
			if not (key is String and a is Dictionary and a.get("pos") is Vector2 and a.get("roles") is Array):continue
			if not w.inside(a.pos) or a.roles.size()>MAX_LIVE:continue
			var valid:=false
			for r in a.roles:
				if not r is String or (r!="" and not Book.VITALITY.has(r)):
					valid=false
					break
				if r!="":valid=true
			if valid:_ambushes[key]=a.duplicate(true)

func write(cfg):
	g.dangers.write(cfg)
	cfg.set_value("packs","guardians",_guardians.duplicate())
	cfg.set_value("packs","cooldowns",_expiry.duplicate())
	cfg.set_value("packs","ambushes",_ambushes.duplicate(true))

func monster_names(i:int)->String:return Ranges.names(i)
func visitor_name(i:int)->String:return Ranges.guest(i)
func habit(i:int)->String:return Ranges.habits(i)
func boss_name(i:int)->String:return Book.DENS[i][0]
func lair(i:int)->Vector2:
	var row:Array=Book.DENS[i]
	return w.center(i)+Vector2(row[2],row[3])
func guardian_defeated(i:int)->bool:return _guardians.has(i)
func boss_down(i:int)->bool:return _expiry.has("b%d/0"%i)

func _quest_key(pos:Vector2)->String:return "q%d,%d"%[roundi(pos.x),roundi(pos.y)]

# Only an explicit peaceful quest resolution can dismiss a living party here.
# It is not a combat kill. The story records the outcome and saves afterwards.
func pacify(pos:Vector2):
	var key:=_quest_key(pos)
	_ambushes.erase(key)
	for j in range(g.arrows.size()-1,-1,-1):
		var owner=g.arrows[j].source
		if owner!=null and owner.has("pack") and owner.pack.group==key:g.arrows.remove_at(j)
	for j in range(g.foes.size()-1,-1,-1):
		var f:Dictionary=g.foes[j]
		if f.dead or not f.has("pack") or f.pack.group!=key:continue
		g.ring(g.xz(f.node.position),1.,Color("8cf0dc"),.55)
		f.node.hide()
		f.node.queue_free()
		g.foes.remove_at(j)

func ambush(pos:Vector2,roles:Array):
	var key:=_quest_key(pos)
	if _ambushes.has(key) or roles.is_empty() or roles.size()>MAX_LIVE:return
	for role in roles:
		if not Book.VITALITY.has(role):return
	_ambushes[key]={"pos":pos,"roles":roles.duplicate()}
	_next_scan=0.
	g.save_game()

# Deterministic encounter IDs do not change as chunks load and unload.
# A 24m grid with offset centres keeps the trails only one of many possible routes.
func _field(k:Vector2i)->Dictionary:
	var rng:=RandomNumberGenerator.new()
	rng.seed=8959321+(k.x+64)*4583+(k.y+64)*173207
	if rng.randf()<.17:return {}
	var p:Vector2=(Vector2(k)+Vector2.ONE*.5)*GROUP_STEP+Vector2(rng.randf_range(-4.,4.),rng.randf_range(-4.,4.))
	if not w.inside(p) or not w.data.land(p):return {}
	var area:int=w.region(p)
	if p.distance_to(w.center(area))<26. or p.distance_to(lair(area))<15.:return {}
	# The western pier and crew occupy a narrow approach north of z=7.
	var relative:Vector2=p-w.center(area)
	if w.data.port(area) and relative.x<0. and absf(relative.y-3.5)<12.5:return {}
	# The guard, salt and bell encounters are opened by a conversation.
	# Random encounters must not add a second, visually identical wave.
	for site in w.tales.sites():
		if site.kind in ["npc","gate"] and p.distance_squared_to(site.pos)<144.:return {}
	# The Net Yards have a permanent crew. Don't spawn a wild pack in
	# their courtyard. Scripted fights and pursuers remain on the road.
	if p.distance_squared_to(Vector2(-234,8))<144.:return {}
	var tile:={"pos":p,"roles":[],"key":"f%d,%d"%[k.x,k.y],"area":area}
	Ranges.encounter(tile,k,relative,rng)
	tile.elite=rng.randf()<.14 and (w.level(area)>1 or p.length()>64.)
	return tile

func _candidates(p:Vector2)->Array:
	var result:=[]
	for key in _ambushes:
		var job:Dictionary=_ambushes[key]
		if job.pos.distance_to(p)<LOAD_DISTANCE:
			result.append({"pos":job.pos,"roles":job.roles,"key":key,"area":w.region(job.pos),"story":true})
	var titan:Dictionary=g.dangers.candidate(p)
	if not titan.is_empty():result.append(titan)
	var herd:Dictionary=g.realm.migrant(p)
	if not herd.is_empty():result.append(herd)
	for i in w.count():
		var den:=lair(i)
		if den.distance_to(p)>LOAD_DISTANCE:continue
		var roles:=["warden"]
		if w.level(i)>=15 and not boss_down(i):
			var locals:=String(Book.DENS[i][5]).get_slice(" ",0)
			roles.append(locals)
		result.append({"pos":den,"roles":roles,"key":"b%d"%i,"area":i})
	var cell:=Vector2i((p/GROUP_STEP).floor())
	if cell!=_last:
		_last=cell
		_cache.clear()
		for x in range(-1,2):
			for y in range(-1,2):
				var tile:=_field(cell+Vector2i(x,y))
				if not tile.is_empty():_cache[tile.key]=tile
	var near:=[]
	for a in _cache.values():
		if a.pos.distance_to(p)<=LOAD_DISTANCE:near.append(a)
	near.sort_custom(func(a,b):return p.distance_squared_to(a.pos)<p.distance_squared_to(b.pos))
	result.append_array(near)
	return result

func _free_place(center:Vector2,offset:Vector2,radius:float,region:int,story:bool,local:=false)->Vector2:
	for j in 17:
		var q:=center+offset if j==0 else center+Vector2.from_angle(2.4*j+offset.angle())*(1.15+.22*j)
		if q.distance_to(w.center(region))<SAFE+1. or not w.inside(q):continue
		if local and w.region(q)!=region:continue
		if not w.chunks.has(w.cell(q)) or not w.data.land(q) or not w.valid(q,radius):continue
		if story and q.distance_squared_to(w.pos())<6.25:continue
		var free:=true
		for f in g.foes:
			if not f.dead and g.xz(f.node.position).distance_squared_to(q)<1.9:
				free=false
				break
		if free:return q
	return Vector2.INF

func _spawn(a:Dictionary,j:int,key:String)->bool:
	var story:bool=a.get("story",false)
	var elite:bool=a.get("elite",false) and j==0
	var role:String=a.roles[j]
	var boss:=role=="warden"
	var region:int=a.area
	var kind:="boss" if boss else ("archer" if role in ["shaman","archer"] else "knight")
	var offset:=Vector2.from_angle(float(key.hash()%360)*PI/180.)*j*1.93
	if a.has("habit"):offset=Ranges.offset(a,j)
	if story:offset=Vector2.from_angle(a.pos.angle()+j*TAU/a.roles.size())*3.4
	var spawn:=_free_place(a.pos,offset,.72 if boss else .52,region,story,a.has("habit"))
	if spawn==Vector2.INF:return false
	var f:Dictionary=g.spawn_enemy(kind,spawn.x,spawn.y)
	var n:=key.hash()
	var rise:=2 if boss or elite else int(n%3)
	if w.level(region)<=2 and not boss and not elite:rise=0
	f.level=mini(w.level(region)+rise,100)
	if story and a.key!=g.realm.ROAD:
		# A staged patrol or scripted ambush should still be beatable
		# for a hero who chose the dialogue route through earlier quests.
		var chapter:int=g.saga.current() if g.saga.targets("kill",region) else 0
		f.level=g.town.Growth.scene_level(f.level,g.town.level(),chapter,boss)
	f.cool=.51+float(n%4)*.12 if not story else 1.05+j*.32
	if a.has("titan"):g.dangers.outfit(f,a)
	else:Book.outfit(g,art,f,role,region,w.biome(region),elite,story)
	f.pack={"key":key,"group":a.key,"member":j,"region":region,"story":story,"role":role,
		"elite":elite,"home":spawn,"returning":false,"lost":0.,"noticed":false,
		"phase":float(n%360)*PI/180.,"wait":float(n%6)*.52,"goal":spawn,"pose_dt":0.}
	if a.has("habit"):
		Ranges.assign(f,a,j)
		Gait.bind(g,f)
		if f.pack.native:breeds.dress(f)
		g.aim(f.node,a.dir)
	else:g.aim(f.node,Vector2.from_angle(f.pack.phase))
	g.realm.outfit(f,a)
	if not boss and not story and a.key.begins_with("f") and j==0 and g.watch.night() and n%3!=0:
		g.watch.night_hunter(f,n)
	if story:
		g.ring(spawn,1.42,Color("ffb060"),.8)
		f.active=true
	return true

func tick(dt:float):
	var p:Vector2=w.pos()
	_safe=w.sail() or p.distance_squared_to(w.center(w.region(p)))<SAFE*SAFE
	_next_scan-=dt
	if _next_scan>0.:return
	_next_scan=.24
	g.dangers.migrate()
	var loaded:={}
	var live:=0
	var natural:=0
	for j in range(g.foes.size()-1,-1,-1):
		var f:Dictionary=g.foes[j]
		if not f.has("pack"):continue
		var d:=p.distance_to(g.xz(f.node.position))
		if (f.dead and f.clock>3.01) or (not f.dead and not f.active and d>UNLOAD_DISTANCE):
			f.node.queue_free()
			g.foes.remove_at(j)
			continue
		loaded[f.pack.key]=true
		if not f.dead:
			live+=1
			if not f.pack.story:natural+=1
	for key in _expiry.keys():
		# Do not resurrect creatures in sight of a party looting the encounter.
		if w.travel_time>=_expiry[key].until and p.distance_squared_to(_expiry[key].pos)>256.:
			_expiry.erase(key)
	if live>=MAX_LIVE or w.sail():return
	var budget:=2
	var reserve:bool=g.dangers.nearby(p)
	for a in _candidates(p):
		for j in a.roles.size():
			if a.roles[j]=="":continue
			var key:String=a.key+"/"+str(j)
			if loaded.has(key) or _expiry.has(key):continue
			if live>=MAX_LIVE or budget<=0:return
			if not a.get("story",false) and natural>=ROAM_LIMIT:return
			# Keep one slot available as the player approaches an arena.
			if reserve and natural>=ROAM_LIMIT-1 and a.key.begins_with("f"):continue
			if _spawn(a,j,key):
				live+=1
				if not a.get("story",false):natural+=1
				budget-=1

func _walk(f:Dictionary,p:Vector2,dt:float,distance:float):
	var a:Dictionary=f.pack
	a.pose_dt+=dt
	# Lower update frequency away from the player, without changing travel speed.
	if distance>15. and a.pose_dt<.12:return
	var delta:float=a.pose_dt
	a.pose_dt=0.
	f.clock+=delta
	a.wait-=delta
	if a.returning:
		a.goal=a.home
		if p.distance_to(a.home)<.57:
			a.returning=false
			a.wait=1.42
			f.angry=false
	elif a.wait<=0. and a.has("habit"):
		var q:=Ranges.next_goal(a)
		if w.inside(q) and w.region(q)==a.region and q.distance_to(w.center(a.region))>SAFE+1. and w.data.land(q) and w.valid(q,.68) and g.clear_path(p,q,.38):
			a.goal=q
		else:a.goal=a.home
	elif a.wait<=0.:
		a.phase+=2.4
		var r:=.95 if f.kind=="boss" else 2.45
		var q:Vector2=a.home+Vector2.from_angle(a.phase)*r
		if q.distance_to(w.center(a.region))>SAFE+1. and w.data.land(q) and w.valid(q,.68) and g.clear_path(p,q,.38):
			a.goal=q
		a.wait=4.2+sin(a.phase)*1.3
	if f.hp<f.maximum:f.hp=minf(f.maximum,f.hp+delta*f.maximum*.085)
	if a.has("velocity"):
		var pace:float=3.2 if a.returning else a.pace
		var dist:float=p.distance_to(a.goal)
		var wish:=Vector2.ZERO
		if dist>.18:
			var dir:Vector2=g.direction_to(p,a.goal,g.body_radius(f.node))
			wish=dir*minf(pace,dist/maxf(.15,delta))
		Gait.move(g,f,p,wish,Vector2.ZERO,pace,delta)
		return
	if p.distance_to(a.goal)>.18:
		var dir:Vector2=g.direction_to(p,a.goal,g.body_radius(f.node))
		var pace:float=3.2 if a.returning else a.get("pace",.84)
		g.move_unit(f.node,dir*minf(delta*pace,p.distance_to(a.goal)))
		g.aim(f.node,dir)
		f.node.pose(delta,"run",0.)
	else:f.node.pose(delta,"idle",0.)

func pursue(f:Dictionary,dt:float,p:Vector2,hero:Vector2,reach:float,clear:bool)->bool:
	if not f.has("pack") or not f.pack.has("velocity"):return false
	Gait.pursue(g,f,dt,p,hero,reach,clear)
	return true

func engage(f:Dictionary,dt:float)->bool:
	if not f.has("pack"):return true
	var a:Dictionary=f.pack
	if f.dead:
		if f.has("eclipse"):f.eclipse.crown.hide()
		if f.clock>.55 and a.has("reward"):
			g.floating.append({"p":g.xz(f.node.position),"text":a.reward,"life":1.02,"color":Color("87e2cc")})
			a.erase("reward")
		return true
	var pos:Vector2=g.xz(f.node.position)
	var hero:Vector2=w.pos()
	var d:=hero.distance_to(pos)
	if f.skin=="sting":
		art.sting_pose(f)
		if a.role=="sting" and f.wind>0. and f.style=="sigil" and a.get("cast",0)!=f.hunt.sequence:
			# One locked fan, telegraphed throughout the windup. As in the
			# original AI, overlapping circles only deal a single hit.
			a.cast=f.hunt.sequence
			var marks:PackedVector2Array=f.hunt.targets
			marks.clear()
			f.reach=1.03
			for i in [-1,0,1]:
				var tooth:Vector2=hero+f.dir.orthogonal()*1.68*i+f.dir*abs(i)*.95
				if g.clear_path(pos,tooth,.08):marks.append(tooth)
	var boss:bool=f.kind=="boss"
	var aggro:=8.4 if boss else (4.55 if a.role=="stag" else 6.7)
	if a.has("habit"):aggro=Ranges.ALERT[a.habit]
	if f.get("dusk19",false):aggro+=.8
	# Give travellers a path past packs in dangerous regions. This
	# shortens the first sighting only. Provocation or proximity still
	# initiates a full-strength encounter with normal pursuit.
	if not f.active and not boss and not a.story and f.level>g.town.level()+12:aggro=minf(aggro,3.4)
	var leash:=18. if boss else 24.
	var over:bool=pos.distance_to(a.home)>leash
	if not f.active and not _safe and not a.returning and pos.distance_to(w.center(a.region))>=SAFE:
		if d<aggro and g.clear_path(pos,hero,.14) and g.watch.sees(f,dt):f.active=true
	if f.active:
		a.lost=a.lost+dt if d>12. else 0.
		if _safe or a.lost>2. or over:
			f.active=false
			a.returning=true
			if a.has("velocity"):Alliance.withdraw(g,f)
			a.noticed=false
			f.wind=0.
			f.stun=0.
			f.shove=Vector2.ZERO
			f.cool=.69
			f.hunt.lunge=false
			preload("res://hunt/tactics.gd").reset(f)
		else:
			if not a.noticed:
				a.noticed=true
				a.returning=false
				a.pose_dt=0.
				for friend in g.foes:
					if not friend.dead and friend.has("pack") and friend.pack.group==a.group and not friend.pack.returning:friend.active=true
			if a.has("velocity"):
				a.sidestep=Vector2.ZERO
				a.hesitate=maxf(.0,a.hesitate-dt)
				if Alliance.tick(g,f,hero,dt):return false
				if f.stun>0. or f.wind>0.:
					Gait.stop(a)
					Gait.sense(g,f,pos)
			# A stag backs away after a sweep to get room for a
			# second, telegraphed charge. It cannot move during a stun.
			if not a.has("velocity") and a.role=="stag" and f.wind<=0. and f.stun<=0. and f.cool>.4 and d<2.2:
				var retreat:=hero.direction_to(pos)*dt*2.67
				if g.clear_path(pos,pos+retreat,.36):g.move_unit(f.node,retreat)
			if boss:
				g.boss_enraged=f.angry
				if f.hp<=f.maximum*.5 and g.grace<=0.:f.angry=true
			if f.has("eclipse"):g.dangers.battle(f,dt)
			return true
	if f.has("eclipse"):g.dangers.battle(f,dt)
	_walk(f,pos,dt,d)
	return false

func kill(f:Dictionary):
	if f.has("eclipse"):
		g.dangers.reward(f)
		return
	var a:Dictionary=f.pack
	var boss:bool=f.kind=="boss"
	if a.story:
		if not _ambushes.has(a.group):return
		var slots:Array=_ambushes[a.group].roles
		if slots[a.member]=="":return
		slots[a.member]=""
		if slots.all(func(role):return role==""):
			_ambushes.erase(a.group)
			if a.group==g.realm.ROAD:g.realm.road_cleared()
	else:
		if _expiry.has(a.key):return
		var cooldown:=360. if boss else (205. if a.elite else 128.)
		_expiry[a.key]={"until":w.travel_time+cooldown,"pos":a.home}
	if a.has("velocity"):Alliance.fallen(g,f)
	var loot:=[0,0,0,0,0,0]
	var primary:int=Book.DROPS[a.role]
	loot[primary]=2 if a.elite or boss or a.get("guest",false) else 1
	if f.get("dusk19",false):loot[4]+=1
	if boss:
		loot[4]+=2
		loot[w.resources(a.region)[0]]+=3
	elif a.elite:loot[5]+=1
	var xp:int=g.town.Growth.field_reward(f.level,a.elite,boss)
	var trade_level:int=g.town.Growth.tier(f.level)
	var silver:int=26+trade_level if boss else (10 if a.elite else 2)+floori(trade_level*.14)
	xp=g.town.Growth.adjusted(xp,g.town.level(),f.level)
	a.reward="+%d опыта  ·  +%d серебра"%[xp,silver]
	# Cooldowns expire when the player leaves. First-clear rewards never do.
	if boss and not a.story and w.data.port(a.region):
		if not guardian_defeated(a.region):
			_guardians[a.region]=true
			g.gear.add_pearl(2)
			a.reward+="  ·  +2 жемчуга"
		w.tales.guardian_down(a.region)
	if a.group!=g.realm.ROAD and not g.life.escort_pack(a.group):w.tales.kills(a.region,a.role,boss,a.story)
	if a.story:
		g.saga.plaza.Arena71.credit(g.saga,a.group,_ambushes.has(a.group))
		g.saga.witness.Bell88.credit(g.saga,a.group)
		g.saga.fittings.Orcus95.credit(g.saga,a.group)
		g.saga.fittings.Spiral104.credit(g.saga,a.group)
		g.saga.fittings.Nerve106.credit(g.saga,a.group)
		g.saga.fittings.Exit117.credit(g.saga,a.group)
		g.saga.witness.Quiver.credit(g.saga,a.group)
		g.saga.witness.Loom.credit(g.saga,a.group)
		g.saga.witness.Lash234.credit(g.saga,a.group)
		g.saga.witness.Evac238.credit(g.saga,a.group)
		g.saga.witness.Last239.credit(g.saga,a.group)
	g.emit_event("kill",a.region,a.role)
	if boss:g.emit_event("boss",a.region,"world")
	w.gain(xp,silver,loot)
