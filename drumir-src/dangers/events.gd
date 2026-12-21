extends RefCounted

# Four independent hunts. Only the open-world clock advances a migration.
# The reward ledger never shares IDs or flags with regular dens, quest
# ambushes or the six island guardians.
const PERIOD:=720
const NAMES:=["Ветвистый князь","Хозяин осыпи","Серый буран","Кузнец затмения"]
const COLORS:=[Color("99f680"),Color("ffbb66"),Color("70edff"),Color("ff8071")]
const SPELLS:=["Корни кольцом","Каменный гребень","Косая метель","Печать горна"]
const COUNTER:=[
	"Уходи из центра к просвету между корнями.",
	"Кувырком пройди сквозь гребень к скорпиону.",
	"Уйди вбок от следа волка. Жди второго следа.",
	"Поверни по диагонали, когда загорится крест."
]
# Land sites checked against the field population, quest and coastline.
const GROUNDS:=[
	[[0,-43,-3],[4,39,35],[1,25,-35]],
	[[2,43,1],[13,45,29],[29,41,-13]],
	[[12,-57,21],[7,-19,-59],[8,-1,49]],
	[[32,-53,-9],[11,19,47],[35,-27,-55]]
]
const RIG_AREA:=[4,13,25,26]
const ZONE:=[4,9,11,10]
var g
var wins:=[0,0,0,0]
var last:=[-1,-1,-1,-1]
var selected:=0
var target:=-1
var tracked:=-1

func fresh():
	wins=[0,0,0,0]
	last=[-1,-1,-1,-1]
	selected=0
	target=-1
	tracked=-1

func read_save(cfg):
	fresh()
	for i in 4:
		wins[i]=clampi(int(cfg.get_value("titans","wins%d"%i,0)),0,9999999)
		last[i]=clampi(int(cfg.get_value("titans","cycle%d"%i,-1)),-1,cycle())
	target=clampi(int(cfg.get_value("titans","target",-1)),-1,3)
	tracked=clampi(int(cfg.get_value("titans","tracked",-1)),-1,cycle())

func write(cfg):
	for i in 4:
		cfg.set_value("titans","wins%d"%i,wins[i])
		cfg.set_value("titans","cycle%d"%i,last[i])
	cfg.set_value("titans","target",target)
	cfg.set_value("titans","tracked",tracked)

func cycle()->int:return maxi(0,floori(g.wild.travel_time/PERIOD))
func area(i:int,epoch:int)->int:return GROUNDS[i][epoch%3][0]
func spot(i:int,epoch:int)->Vector2:
	var a=GROUNDS[i][epoch%3]
	return g.wild.center(a[0])+Vector2(a[1],a[2])
func rank(i:int,epoch:int)->int:return mini(100,g.wild.level(area(i,epoch))+3)
func ready(i:int)->bool:return last[i]!=cycle()
func index_at(p:Vector2)->int:
	var epoch:=cycle()
	for i in 4:
		if ready(i) and p.distance_squared_to(spot(i,epoch))<.01:return i
	return -1

func nearest()->int:
	var choice:=-1
	var best:=INF
	var here:Vector2=g.wild.pos() if g.wild.active else g.wild.center(g.locals.area())
	for i in 4:
		if not ready(i):continue
		var score:float=here.distance_to(spot(i,cycle()))+maxi(0,rank(i,cycle())-g.town.level()-3)*60.
		if score<best:
			best=score
			choice=i
	return choice
func brief()->String:
	var i:=nearest()
	return "Все побеждены" if i<0 else NAMES[i]+" · ур. %d"%rank(i,cycle())

func open():
	selected=maxi(0,nearest())
	g.panel("dangers")

func back()->bool:
	if g.page!="dangers":return false
	g.panel("adventure")
	return true

func command(cmd:String)->bool:
	if g.page!="dangers":return false
	if cmd=="danger_back":return back()
	if cmd=="danger_walk":
		_route()
		return true
	if cmd.begins_with("danger_pick_"):
		selected=clampi(cmd.right(1).to_int(),0,3)
		return true
	return false

var poster=preload("res://dangers/poster.gd").new()
func draw(h):poster.draw(self,h)

var art=preload("res://dangers/regalia.gd").new()
const Book=preload("res://wild/packs/bestiary.gd")

func clear_track():
	if target>=0 and tracked>=0:
		var old:=spot(target,tracked)
		if g.wild.waypoint==old:g.wild.waypoint=null
		if g.wild.travel_target==old:g.wild.stop_walk()
	target=-1
	tracked=-1

func migrate():
	if tracked>=0 and cycle()!=tracked:
		var relevant:bool=target>=0 and g.wild.waypoint==spot(target,tracked)
		clear_track()
		if relevant:g.note("Мировые боссы сменили стоянки. Загляни в «Приключения»",3.)

func candidate(p:Vector2)->Dictionary:
	var epoch:=cycle()
	for i in 4:
		if not ready(i):continue
		var point:=spot(i,epoch)
		if p.distance_squared_to(point)>g.wild.packs.LOAD_DISTANCE**2:continue
		return {"key":"e%d_%d"%[i,epoch],"pos":point,"roles":["warden"],"area":area(i,epoch),
			"titan":i,"epoch":epoch}
	return {}

func outfit(f:Dictionary,a:Dictionary):
	var i:int=a.titan
	f.level=rank(i,a.epoch)
	Book.outfit(g,g.wild.packs.art,f,"warden",RIG_AREA[i],ZONE[i],false,false)
	f.title=NAMES[i]+" · "+str(f.level)
	f.maximum=roundi(f.maximum*1.55)
	f.hp=f.maximum
	f.mult*=1.06
	f.cool=1.1
	f.hunt.color=COLORS[i]
	f.hunt.delay=INF
	f.eclipse={"id":i,"epoch":a.epoch,"next":1.2,"cast":0,"warning":false,"aftershock":false,"echo":false}
	art.equip(f,i,COLORS[i])

# The regular sigil renderer, hit test, invulnerability, dodge and parry
# continue to resolve all attacks. Only the pattern and its timing differ.
func battle(f:Dictionary,dt:float):
	var e:Dictionary=f.eclipse
	var i:int=e.id
	e.crown.visible=not f.dead
	if f.dead:return
	e.crown.rotation.y=f.clock*(1.34 if f.angry else .63)
	e.crown.position.y=1.02+sin(f.clock*2.1)*.16
	if not f.active:
		e.warning=false
		e.next=1.2
		e.aftershock=false
		return
	if g.grace>0. or g.hp<=0.:return
	var here:Vector2=g.xz(f.node.position)
	var hero:Vector2=g.wild.pos()
	if not e.warning:
		g.note(SPELLS[i]+"  ·  "+COUNTER[i],3.1)
		e.warning=true
		if g.wild.travel_target==spot(i,e.epoch):g.wild.stop_walk()
	if f.stun>0.:
		e.aftershock=false
		e.next=maxf(e.next,1.)
		return
	e.next-=dt
	if e.next>0. or f.wind>0. or f.cool>.08 or here.distance_to(hero)>7.3 or not g.clear_path(here,hero,.12):return
	var dir:=here.direction_to(hero)
	if dir.is_zero_approx():dir=Vector2.UP
	var cross:=dir.orthogonal()
	var extra:bool=e.aftershock
	var marks:PackedVector2Array=f.hunt.targets
	marks.clear()
	var points:=[hero]
	var radius:=1.21
	match i:
		0:
			# A gap towards the animal, reversed on the second pulse.
			var axis:=dir if not extra else -dir
			for n in [-2,-1,0,1,2]:
				points.append(hero+axis.rotated(n*PI*.3333)*2.35)
			radius=1.16
		1:
			for n in [-2,-1,1,2]:
				points.append(hero+cross*(n*1.91)+dir*abs(n)*(.64 if not extra else -.64))
			radius=1.29
		2:
			var axis:=dir if e.cast%2==0 else cross
			for n in [-2,-1,1,2]:points.append(hero+axis*n*1.84)
			radius=1.18
		3:
			for n in 4:
				var axis:=dir.rotated(PI*.5*n+(.785 if extra else 0.))
				points.append(hero+axis*2.34)
				points.append(hero+axis*4.52)
	for point in points:
		if g.clear_path(here,point,.08):marks.append(point)
	e.cast+=1
	e.aftershock=(f.angry or i==2) and not extra
	e.next=1.86 if e.aftershock else 6.25
	f.hunt.sequence+=1
	f.dir=dir
	g.aim(f.node,dir)
	f.style="sigil"
	f.reach=radius
	f.duration=1.37 if extra else 1.86
	f.wind=f.duration
	f.cool=f.duration+(.05 if e.aftershock else 1.17)
	e.echo=extra
	g.sound.play("rune")

func reward(f:Dictionary):
	var i:int=f.eclipse.id
	var epoch:int=f.eclipse.epoch
	if last[i]>=epoch:return
	var pearls:=2 if wins[i]==0 else 1
	wins[i]+=1
	last[i]=epoch
	if target==i and tracked==epoch:clear_track()
	var xp:int=g.town.Growth.adjusted(140+2*f.level,g.town.level(),f.level)
	var silver:int=44+f.level
	var loot:=[0,0,0,0,2,3]
	g.gear.add_pearl(pearls)
	f.pack.reward="+%d опыта  ·  +%d серебра"%[xp,silver]
	g.wild.gain(xp,silver,loot)
	g.note("%s  ·  Жемчуг +%d, кристаллы +2, эссенция +3"%[NAMES[i],pearls],3.9)

func nearby(p:Vector2)->bool:
	var epoch:=cycle()
	for i in 4:
		if ready(i) and p.distance_squared_to(spot(i,epoch))<60.*60.:return true
	return false

func locked()->String:
	if not ready(selected):return "Босс повержен до следующей смены."
	if g.hp<=0. or g.siege.active or g.locals.hostile() or g.trail.active:
		return "Выйди на поверхность, чтобы начать охоту."
	if g.wild.active and g.wild.danger():return "Сначала закончи бой."
	if not g.wild.active and not g.in_city and not g.locals.active:return "Вернись в город."
	return ""

func _route():
	if not locked().is_empty():return
	var w=g.wild
	if not w.active:
		var region:int=g.locals.area()
		w.last_hp=g.hp/g.max_hp
		w.last_mp=g.mana/g.max_mana
		w.remaining=g.potions
		w.enter(w.center(region)+w.START,true)
	g.panel("")
	target=selected
	tracked=cycle()
	var point:=spot(target,tracked)
	w.waypoint=point
	w.navigate(point)
	g.note(NAMES[target]+"  ·  "+w.hub_name(area(target,tracked))+"  ·  %d м"%ceili(point.distance_to(w.pos())),3.)
	g.save_game()
