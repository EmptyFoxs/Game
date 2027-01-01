extends "fittingmap34.gd"

# Geometry and state preflight only. The convoy test owns touch input.
const Soul=preload("res://saga/soul206.gd")
const Ember=preload("res://saga/ember208.gd")
const Thread209=preload("res://saga/thread209.gd")

var context:=""
var inspected:=0
var paths:=0
var trap_gap:=INF
var records:=0

func check_path(from:Vector2,to:Vector2,label:String):
	var path:PackedVector2Array=l.nav.plan(from,to)
	verify(not path.is_empty() and path[-1].is_equal_approx(to),context+"unreachable "+label)
	var p:=from
	for q in path:
		verify(l.clear_path(p,q,.345),context+"blocked turn "+label)
		p=q
	paths+=1

func check_site(key:String):
	var station:Dictionary=l.sites[key]
	var p:Vector2=station.pos
	verify(l.valid(p,.42),context+"blocked "+key)
	check_path(l.data.start,p,key)
	check_path(p,l.sites.exit.pos,key+" to exit")
	for other in l.sites:
		if key==other:continue
		var d:=p.distance_to(l.sites[other].pos)
		nearest=minf(d,nearest)
		verify(d>1.85,context+"overlap "+key+" / "+other+" "+str(d))
	for trap in l.data.traps:
		var d:=p.distance_to(trap)
		trap_gap=minf(trap_gap,d)
		verify(d>1.23,context+"trap at "+key)
	var obj:MeshInstance3D=station.node
	verify(obj.get_parent()==l.root and obj.visible and g.xz(obj.position).is_equal_approx(p),context+"misplaced "+key)
	verify(not obj.cast_shadow and obj.material_override==l.hollows._material,context+"material "+key)
	if obj.mesh==null:
		verify(false,context+"missing mesh "+key)
		return
	var bounds:=obj.mesh.get_aabb()
	verify(bounds.is_finite() and bounds.has_volume() and obj.mesh.get_surface_count()==1,context+"model "+key)
	var triangles:=int(obj.mesh.surface_get_array_index_len(0)/3)
	verify(triangles>0,context+"empty mesh "+key)
	farthest=maxi(farthest,triangles)
	inspected+=1

func check_record(job,i:int,line:String):
	var key:String=job.SITES[i]
	g.notice=""
	at(key)
	job.use(l,key)
	verify(g.notice==line and not s.ready() and not s.receipt,context+"reinspect "+key)
	records+=1

func begin_layout(layout:int,side:int,opened:bool):
	context="layout %d side %d grille %s "%[layout,side,"raised" if opened else "closed"]
	l.root=Node3D.new()
	l.sites.clear()
	l.marks.clear()
	s.witness.reset()
	s._prepare()
	s.witness.history[824]=[30,"dungeon",side]
	s.witness.history[825]=[30,"dungeon",1-side]
	s.witness.history[828]=[30,"city",side]
	s.witness.history[829]=[30,"city",1-side]
	s.witness.history[832]=[30,"castle",1-side]
	s.witness.history[833]=[30,"dungeon",side]
	g.page=""
	l.data=l.hollows.build(l.root,30,0,layout)
	l.nav.setup(l.data)
	for item in l.data.sites:l.sites[item.key]=item
	if opened:
		l._mark("secret")
		l.hollows.unlock()
	else:l.nav.walls.append(l.data.gate)
	l._mark("chest")
	l.hollows.take("chest")
	l.sites.draft={"pos":Chamber.new()._threshold(l)}
	var hidden:Vector2=l.sites.relic.pos
	verify(l.nav.plan(l.data.start,hidden).is_empty()!=opened,context+"grille state")
	plans+=1

func check_thread(side:int):
	var keys:=Thread209.SITES
	var center:Vector2=l.sites[keys[0]].pos
	at(keys[0])
	Thread209.use(l,keys[0])
	verify(not Thread209.stage(s) and not s.ready(),context+"before defeating guard")
	verify(not l.data.enemies.is_empty(),context+"guard on first floor")
	l._mark("mob0")
	Thread209.use(l,keys[0])
	var beam:MeshInstance3D=l.sites[keys[0]].part
	verify(Thread209.stage(s)==1 and beam.visible and beam.mesh.get_aabb().has_volume(),context+"uncoiled thread")
	var anchor:=Vector2.INF
	for j in 24:
		var candidate:=center+Vector2.from_angle(TAU*j/24.)*1.26
		if not l.clear_path(center,candidate,.345):continue
		var safe:=true
		for trap in l.data.traps:
			if candidate.distance_to(trap)<1.23:safe=false
		for key in l.sites:
			if key!=keys[0] and candidate.distance_to(l.sites[key].pos)<1.34:safe=false
		if safe:
			anchor=candidate
			break
	if not anchor.is_finite():
		verify(false,context+"no free sector on the blue circle")
		return
	check_path(l.data.start,anchor,"blue circle")
	if side:
		for j in [1,2,2]:
			at(keys[j])
			Thread209.use(l,keys[j])
		verify(Thread209.stage(s)==5 and not beam.visible,context+"two weights")
	else:
		g.hero.position=Vector3(anchor.x,0.,anchor.y)
		Thread209.tick_local(l,.5)
		verify(Thread209.stage(s)==1 and beam.position.y>.8 and is_equal_approx(beam.scale.x,1.26),context+"beam follows hero")
		Thread209.tick_local(l,1.2)
		verify(Thread209.stage(s)==2 and not beam.visible,context+"thread held through flash")
	verify(not s.ready() and not s.receipt,context+"return to ring before credit")
	at(keys[0])
	Thread209.use(l,keys[0])
	verify(s.ready() and Thread209.result(s,836)==side and not Thread209.stage(s),context+"answer at the ring")
	Thread209.use(l,keys[0])
	verify(g.notice==Thread209.AFTER[side] and s.count==1 and not s.receipt,context+"reinspect thread")
	finished+=1

func gallery(layout:int,side:int,opened:bool):
	begin_layout(layout,side,opened)
	for job in s.witness.CITADEL_JOBS:job.install(l)
	var keys:Array=Soul.SITES+Ember.SITES.slice(3)+Thread209.SITES.slice(0,3)
	for key in keys:
		if not l.sites.has(key):
			verify(false,context+"missing "+key)
			continue
		check_site(key)
	if not l.sites.has_all(keys):return
	check_record(Soul,0,Soul.AFTER[side])
	check_record(Soul,3,Soul.SIGNS[1-side])
	check_record(Ember,4,Ember.SIGNS[side])
	var old:={}
	for key in keys:old[key]=l.sites[key].node
	check_thread(side)
	for key in keys:verify(l.sites[key].node==old[key],context+"moved station "+key)
	verify(l.nav.plan(l.data.start,l.sites.relic.pos).is_empty()!=opened,context+"grille state retained")

func run():
	s.setup(g)
	l.setup(g)
	l.kind="dungeon"
	l.region=30
	l.level=0
	l.active=true
	l.hollows=Halls.new()
	s.active=true
	s.view="chapter"
	for i in 209:s.answers.append(0 if s.scene(i)[0]=="vow" else -1)
	for layout in 13:
		for side in 2:
			for opened in [false,true]:
				gallery(layout,side,opened)
				l.root.free()
	g.hud.free()
	verify(plans==52 and inspected==520 and records==156 and finished==52,"all 13 layouts, two gate states, two answers")
	print("CITADEL209 ",plans," galleries ",inspected," anchors ",paths," routes ",records," earlier records ",finished," results, min spacing ",nearest," traps ",trap_gap," max triangles ",farthest," failed ",failed.size()," ",failed.slice(0,12))
	quit(int(not failed.is_empty()))
