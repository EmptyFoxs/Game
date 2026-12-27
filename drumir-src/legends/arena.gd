extends RefCounted

# The tournament is an exhibition match. The saved hero stays at the entry
# point. Do not advance patrols, pets, shops, buffs or world time here.
const CENTER=Vector2(0,-14.5)
const RADIUS=6.9
const LIMIT=60.
const EAST=2
var g
var active:=false
var trial:=false
var previous:=""
var saved:={}
var results:=[{},{}]
var round_id:=0
var seconds:=0.
var spent:=0
var broken:=0
var total:=0
var torch:=0.
var flare:=0.
var reveals:=0
var next_veil:=0.
var veil:=0.
var footprint:=0.
var mistakes:=""
var field
var ui=preload("res://legends/arena_ui.gd").new()

func _init(game):
	g=game

func _open():
	if not g.has_save or not g.folio.allowed() or active or g.page not in ["legends14","folio","adventure",""]:return
	previous=g.page
	results=[{},{}]
	mistakes=""
	g.panel("arena14")

func back()->bool:
	if active:
		g.panel("pause" if g.page=="" else "")
		return true
	if g.page!="arena14":return false
	g.panel(previous)
	return true

func command(cmd:String,axis:=Vector2.ZERO)->bool:
	if active:
		match cmd:
			"vet_light":
				if g.page=="":ignite()
			"mastery0","mastery1","mastery2","mastery3":
				if g.page=="":
					var i:=int(cmd.right(1))
					var cost:int=g.paths.cost(i) if g.paths.equipped(i) else 0
					if g.paths.cast(i,axis):spent+=cost
			"pause":g.panel("pause")
			"resume":g.panel("")
			"sound":return false
			"vet_stop":
				if g.page=="pause":_finish("Уход")
			_:pass
		return true
	if cmd=="vet_open":
		_open()
		return true
	if g.page!="arena14":return false
	match cmd:
		"vet_back":back()
		"vet_skills","vet_choose0","vet_choose1":
			g.path_return="arena14"
			mistakes=""
			g.panel("talents")
		"vet_0","vet_1":_start(int(cmd.right(1)))
	return true

func _start(i:int,exam:=-1):
	var p=g.paths
	if active or i not in [0,1] or not g.folio.allowed():return
	if exam==-1:
		if g.page!="arena14":return
	elif exam not in range(5) or g.page!="trials17" or g.trials17.deny(exam)!="":return
	if p.selected<0:
		mistakes="Сперва открой «Умения» и выбери специализацию."
		return
	var l=g.locals
	g.save_game()
	saved={"city":g.in_city,"level":l.level,"kind":l.kind,"region":l.region,"pos":g.xz(g.hero.position),
		"kit":p.kit[p.selected],"hp":g.hp,"mana":g.mana,"potions":g.potions,"gift":g.gift,
		"elapsed":g.elapsed,"time":g.play_time,"stage":g.stage,"buffs":g.crafting.buffs,
		"blessing":g.life.blessing,"oath":g.town.data.oath,"prayer":g.town.data.prayer}
	active=true
	trial=exam>=0
	round_id=i
	mistakes=""
	g.gift=-1
	g.crafting.buffs={}
	g.town.data.oath=false
	g.town.data.prayer=0
	g.life.blessing=0.
	g.spawn_stage(0,false,false,true)
	p._kit(i)
	g.potions=0
	g.hero.position=g.floor_pos(CENTER+Vector2(0,2.65))
	g.aim(g.hero,Vector2.UP)
	g.face=Vector2.UP
	g.elapsed=0.
	g.camera_target=g.hero.position
	seconds=0.
	spent=0
	total=0
	broken=0
	torch=0.
	flare=0.
	reveals=0
	veil=0.
	next_veil=3.25
	footprint=0.
	field=preload("res://legends/arena_ring.gd").new()
	field.build(g.units,CENTER)
	var level:float=1.+g.town.combat_rank()
	var bulk:=roundi((215.+level*18.)*(1.+g.weapon_bonus))
	for n in 3:
		var at:Vector2=CENTER+[Vector2(-1.4,-.83),Vector2(1.4,-.83),Vector2(0,-4.06)][n]
		var f=g.spawn_enemy("archer" if n==2 else "knight",at.x,at.y)
		f.title=["Щитоносец","Страж ворот","Ловчий"][n]
		f.hp=bulk if n<2 else roundi(bulk*1.21)
		f.maximum=f.hp
		f.mult=1.+.021*level
		f.veiled=false
		total+=f.hp
	if trial:g.trials17.begin(exam)
	g.panel("")
	g.update_camera(1.)
	g.sound.play("signal")

func _finish(reason:String):
	if not active:return
	if not trial:
		var left:=0
		for f in g.foes:left+=maxi(0,roundi(f.hp))
		results[round_id]={"status":reason,"time":seconds,"lost":roundi(g.max_hp-g.hp),
			"spent":spent,"broken":broken,"dealt":total-left,"total":total,"reveals":reveals,
			"moves":kit_text(round_id),"traits":kit_text(round_id,true),"path":g.paths.title(),
			"points":g.paths.points[g.paths.selected].duplicate()}
	g.paths._kit(saved.kit)
	g.gift=saved.gift
	g.crafting.buffs=saved.buffs
	g.life.blessing=saved.blessing
	g.town.data.oath=saved.oath
	g.town.data.prayer=saved.prayer
	field=null
	if saved.city:
		g.spawn_stage(saved.stage,true)
	else:
		g.locals.last=saved.pos
		g.locals.enter(saved.region,saved.kind,saved.level,"",true)
	g.hero.position=g.floor_pos(saved.pos)
	g.elapsed=saved.elapsed
	g.play_time=saved.time
	g.potions=saved.potions
	g.mana=saved.mana
	g.hp=saved.hp
	active=false
	saved.clear()
	if trial:
		trial=false
		g.trials17.finish(reason)
		g.panel("trials17")
	else:g.panel("arena14")
	g.update_camera(1.)
	g.save_game()
	if reason=="Победа":g.sound.play("loot")

func kit_text(i:int,passives:=false)->String:
	var p=g.paths
	var b:int=p.selected
	if b<0:return "Выбери специализацию" if not passives else ""
	var current:bool=p.kit[b]==i
	var moves:Array=p.loadout[b] if current else p.spare_moves[b]
	var traits:Array=p.traits[b] if current else p.spare_traits[b]
	var result:PackedStringArray=[]
	for j in (traits.size() if passives else moves.size()):
		if passives:
			if traits[j]>=0 and p.trait_slot(j):result.append(p.TRAITS[p.trait_id(traits[j])][0])
		elif p.unlocked(moves[j]) and g.town.level()>=p.Arts.CHARGE[j]:
			result.append(p.Arts.MOVES[p.id_for(moves[j])][0])
	if result.is_empty():return "Без пассивных умений" if passives else "Без приёмов"
	return "  +  ".join(result)

func stale(i:int)->bool:
	var r:Dictionary=results[i]
	if r.is_empty():return false
	if g.paths.selected<0 or r.path!=g.paths.title() or r.points!=g.paths.points[g.paths.selected]:return true
	return r.moves!=kit_text(i) or r.traits!=kit_text(i,true)

func shielded(f:Dictionary)->bool:
	return active and (f.get("veiled",false) or (trial and f.kind=="archer" and g.trials17.locked()))

func ignite():
	if not active or torch>0. or g.page!="" or g.foes[2].dead:return
	if veil<=0.:
		g.note("Когда Ловчий исчезнет, ищи голубые следы",1.8)
		return
	torch=5.
	flare=1.25
	g.sound.play("rune")
	var p:Vector2=g.xz(g.hero.position)
	g.ring(p,6.6,Color("ffc367"),.72)
	if p.distance_to(g.xz(g.foes[2].node.position))<=6.6:
		_reveal(true)
	else:g.note("Скорее подойди к следам",1.4)

func _reveal(caught:bool):
	var f=g.foes[2]
	veil=0.
	f.veiled=false
	f.node.show()
	if caught:
		reveals+=1
		f.stun=1.8
		f.cool=2.1
		g.note("Пойман в свете факела",1.4)
	else:
		f.cool=0.
		g.note("Ловчий вернулся. Блокируй выстрел!",1.7)
	g.sparks(g.xz(f.node.position),Color("ffc367"))

func _hunt(dt:float):
	torch=maxf(0.,torch-dt)
	flare=maxf(0.,flare-dt)
	field.tick(g.xz(g.hero.position),flare,seconds)
	var f=g.foes[2]
	if f.dead:return
	if seconds>=next_veil and f.stun<=0. and f.wind<=0.:
		veil=3.5
		next_veil=seconds+9.
		f.veiled=true
		f.node.hide()
		g.sparks(g.xz(f.node.position),Color("97dfe4"))
		g.note("Зажги факел у голубых следов",2.4)
	if veil<=0.:return
	veil-=dt
	footprint-=dt
	var p:Vector2=g.xz(f.node.position)
	var d:Vector2=p.direction_to(g.xz(g.hero.position))
	if footprint<=0.:
		footprint=.32
		g.ring(p,.34,Color("89fff2"),.58)
	var chase:float=clampf((p.distance_to(g.xz(g.hero.position))-3.6)*.66,-.62,1.)
	g.move_unit(f.node,(d*chase+d.orthogonal()*.56)*2.48*dt)
	if flare>0. and g.hero.position.distance_to(f.node.position)<=6.6:_reveal(true)
	elif veil<=0.:_reveal(false)

func _hold(unit):
	# Keep tangent momentum along the circular rail, without letting
	# a glancing roll carry the actor into the spectator stands.
	var offset:Vector2=g.xz(unit.position)-CENTER
	var radius:float=RADIUS-g.body_radius(unit)
	if offset.length_squared()<=radius*radius:return
	var normal:=offset.normalized()
	if unit==g.hero:
		if g.motion.velocity.dot(normal)>0.:g.motion.velocity=g.motion.velocity.slide(normal)
		if g.motion.recoil.dot(normal)>0.:g.motion.recoil=g.motion.recoil.slide(normal)
	unit.position=g.floor_pos(CENTER+normal*radius)

func step(delta:float):
	if not active or g.page!="":return
	if g.hp<=0.:
		_finish("Поражение")
		return
	seconds+=delta
	g.notice_time-=delta
	g.red=maxf(0.,g.red-delta)
	g.shake=move_toward(g.shake,0.,delta*1.05)
	for entries in [g.effects,g.floating]:
		for n in range(entries.size()-1,-1,-1):
			entries[n].life-=delta
			if entries[n].life<=0.:entries.remove_at(n)
	var dt:=delta
	if g.impact_time>0.:
		g.impact_time-=dt
		dt*=.19
	g.elapsed+=dt
	g.tempo.advance(dt,g.state not in ["attack","dodge","block"])
	g.relics.step(dt)
	g.impact.tick(dt)
	g.invulnerable-=dt
	g.counter_time=maxf(0.,g.counter_time-dt)
	g.buffer=maxf(0.,g.buffer-dt)
	for j in g.cooldown.size():g.cooldown[j]=maxf(0.,g.cooldown[j]-dt)
	var regen:float=2+g.build.stats[3]+(g.paths.rank(2) if g.paths.active()==g.paths.STORM else 0)
	g.mana=minf(g.max_mana,g.mana+regen*dt)
	g.hp=minf(g.max_hp,g.hp+dt*.1*g.build.stats[3])
	_hunt(dt)
	g.paths.tick(dt)
	g.update_hero(dt)
	if trial:g.trials17.step()
	if not g.history.is_empty():
		var last:Dictionary=g.history.back()
		if last.cast and not last.weak and not last.get("counted",false):
			spent+=int(g.SPELL_COST)
			last.counted=true
	g.update_ghost(dt)
	g.update_spells(dt)
	for f in g.foes:
		if f.veiled:continue
		# Track cancelled windups, including a killing hit or a parry
		# during update_foe. A normal finish follows the impact frame.
		var charging:bool=f.get("charging",false)
		var cancelled:bool=charging and (f.dead or f.wind<=0.)
		g.update_foe(f,dt)
		if cancelled or (charging and f.wind<=0.):broken+=1
		f.charging=not f.dead and f.wind>f.duration*.34
	g.separate_actors()
	for f in g.foes:
		if not f.dead:_hold(f.node)
	_hold(g.hero)
	g.update_arrows(dt)
	if g.hp<=0.:_finish("Поражение")
	elif g.alive_count()==0:_finish("Победа")
	elif seconds>=LIMIT:_finish("Время вышло")

func draw(h):ui.paint(self,h)
