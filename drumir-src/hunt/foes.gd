extends RefCounted

const Alliance=preload("res://wild/packs/alliance.gd")
const Gait=preload("res://wild/packs/gait.gd")

# The existing encounter owns movement bounds, the animation clock, interruption,
# the weapon sweep, block and dodge. An enemy never leaves its wave to use a skill.
const Crests = preload("res://hunt/crests.gd")
const Tactics = preload("res://hunt/tactics.gd")
const Ecology=preload("res://hunt/ecology.gd")
const SPECIES := ["marsh","ember","frost","drake","weaver","prism","treant","shade","mantis",
	"moth","drummer","lantern","jelly","blossom","lynx","bison","toad","cobra","tortoise","owl","ray"]
const NAMES := {
	"moth":"Лунный мотылёк","drummer":"Горный барабанщик","lantern":"Сторожевой фонарь","jelly":"Медуза грёз",
	"blossom":"Хищный лотос","lynx":"Дымчатая рысь","bison":"Грозовой зубр","toad":"Камышовая жаба",
	"cobra":"Пепельная кобра","tortoise":"Базальтовая черепаха","owl":"Полярный филин","ray":"Скат прилива",
	"drake":"Огненная виверна", "weaver":"Ткач Бездны", "prism":"Солнечная призма",
	"treant":"Древень-целитель", "shade":"Сборщик душ", "mantis":"Нефритовый богомол",
	"marsh":"Соляной краб", "ember":"Шлаковый голем", "frost":"Инеевый волк",
	"worker": "Гнол-работник", "scout": "Гнол-разведчик", "guard": "Гнол-страж",
	"archer": "Гнол-стрелок", "shaman": "Гнол-шаман", "stalker": "Гнол-ловчий"
}
const WARDENS := [
	"Надсмотрщик", "Камнелом", "Сотник", "Владыка гнолов", "Зелёный клык",
	"Костяной рог", "Старый корень", "Зовущий бурю", "Хозяин чащи",
	"Матка отмелей", "Литейщик", "Лютый вожак"
]
const SIGILS := [
	"Таран", "Горный обвал", "Сомкнуть строй", "Клеймо владыки", "Заросли тёрна",
	"Капкан", "Хватка корней", "Громовой раскат", "Дикая охота",
	"Солёный прилив", "Сердце печи", "Ледяной раскол"
]
const COLORS := [
	Color("ffbb68"), Color("ffdba1"), Color("ffa475"), Color("ff8558"),
	Color("d2ef77"), Color("ffe981"), Color("73f6cd"), Color("a6cfff"), Color("e6adff"),
	Color("89ffc9"),Color("ff7a30"),Color("6fe9ff")
]
const PACE := {
	"moth":2.24,"drummer":2.3,"lantern":2.59,"jelly":2.14,
	"blossom":2.02,"lynx":3.26,"bison":2.66,"toad":2.55,
	"cobra":2.85,"tortoise":1.98,"owl":2.95,"ray":2.69,
	"worker":2.40, "scout":3.06, "guard":2.48, "archer":2.56,
	"shaman":2.35, "stalker":2.92, "marsh":2.69,"ember":2.28,"frost":3.36,
	"drake":3.15,"weaver":2.37,"prism":2.10,"treant":2.08,"shade":2.78,"mantis":3.35}
var g
var crests := Crests.new()

func configure(f, role: String, region: int) -> void:
	var boss := role=="warden"
	var zone := clampi(region,0,WARDENS.size()-1)
	f.title = WARDENS[zone] if boss else NAMES[role]
	f.speed = PACE.get(role,2.92)
	f.hunt = {
		"role":role, "zone":zone, "side":1.0 if g.foes.size()%2==0 else -1.0,
		"delay":2.3 if boss else .52+f.cool, "targets":PackedVector2Array(),
		"color":COLORS[zone] if boss else Color("94e6c1"),
		"sequence":0, "lunge":false
	}
	if role in SPECIES or (boss and zone>=9):
		var species:String=SPECIES[zone-9] if boss else role
		if Ecology.COLORS.has(species):
			f.hunt.color=Ecology.COLORS[species]
			f.hunt.delay=f.cool
		elif Tactics.COLORS.has(species):
			f.hunt.color=Tactics.COLORS[species]
			f.hunt.delay=f.cool
		else:f.hunt.color=COLORS[9+SPECIES.find(species)]
		f.node.change_species(species,boss)
	else:
		crests.dress(f.node,role,zone,COLORS[zone])

func footing()->float:
	return Tactics.footing(g)

func hit(f, amount: float) -> float:
	if amount>0. and f.has("pack") and f.pack.has("link"):
		var link:Dictionary=f.pack.link
		if link.time<link.warning:Alliance.release(g,link,f.pack.key)
	if f.has("hunt"):amount=Ecology.defense(g,f,amount)
	if f.has("hunt") and f.hunt.role=="prism":
		var forward:Vector3=-f.node.transform.basis.z
		var incoming:Vector2=g.xz(f.node.position).direction_to(g.xz(g.hero.position))
		if f.hunt.has("open"):return amount*1.6
		if f.stun<=0. and g.xz(forward).dot(incoming)>.24:return amount*.58
	# A flanking bonus keeps direct spell, guard break and reflected damage intact.
	if f.has("hunt") and f.hunt.role=="guard" and f.wind>0.0:
		var to_hero: Vector2 = g.xz(f.node.position).direction_to(g.xz(g.hero.position))
		if f.dir.dot(to_hero)<.12:
			return amount*1.25
	return amount

func _fork(f) -> bool:
	return f.style=="shot" and f.hunt.role=="archer" and f.attack%3==2

func warn(fx, f) -> void:
	if f.has("pack") and f.pack.has("link"):
		Alliance.Signs.draw(fx,f)
		return
	if Ecology.COLORS.has(f.hunt.role):
		Ecology.warn(fx,f)
		return
	if Tactics.COLORS.has(f.hunt.role):
		Tactics.warn(fx,f)
		return
	if f.wind<=f.duration*.34 or f.stun>0.0: return
	var t := clampf((1.-f.wind/f.duration)/.66,0.,1.)
	if f.style=="sigil":
		for mark in f.hunt.targets:
			fx.burn(mark,Vector2.DOWN,f.reach,1,t,f.hunt.color)
	elif _fork(f):
		for s in [-.29,.29]:
			fx.burn(g.xz(f.node.position),f.dir.rotated(s),f.reach,2,t,Color("ffba76"))
	elif f.hunt.lunge:
		fx.burn(g.xz(f.node.position),f.dir,3.55 if f.hunt.role=="frost" else 2.92,2,t,f.hunt.color if f.hunt.role=="frost" else Color("ffba76"))

func tick(f, dt: float) -> void:
	# If the previous step led straight into a cast or a stun, its desired
	# movement is no longer live once that animation releases the actor.
	f.erase("step21")
	if f.dead or not f.has("hunt") or g.grace>0.0 or g.hp<=0: return
	var h: Dictionary = f.hunt
	h.delay -= dt
	if Ecology.COLORS.has(h.role):
		Ecology.tick(g,f,dt)
		return
	if Tactics.COLORS.has(h.role):
		Tactics.tick(g,f,dt)
		return
	if f.stun>0.0:
		if f.style=="sigil": f.wind=0.
		h.lunge=false
		return
	var here: Vector2 = g.xz(f.node.position)
	var hero: Vector2 = g.xz(g.hero.position)
	var d := here.distance_to(hero)
	var dir := here.direction_to(hero)
	if f.wind>0.0:
		# Use exactly the transition frame that world.gd uses for normal attacks.
		if f.wind>f.duration*.34 and f.wind-dt<=f.duration*.34:
			if f.style=="sigil":
				_impact(f,here,hero)
			elif _fork(f) and d<=g.SHOT_RANGE+.12 and g.clear_path(here,hero,.14):
				for s in [-.29,.29]: g.fire(f,f.dir.rotated(s))
		if h.lunge and d>1.10:
			var progress: float = 1.-f.wind/f.duration
			if progress>=.27 and progress<.56 and dir.dot(f.dir)>.5:
				g.move_unit(f.node,f.dir*minf((5.65 if h.role=="frost" else 4.)*dt,d-1.10))
		return
	h.lunge=false
	Tactics.flank(g,f,dt,here,hero)
	if h.role=="worker" or h.role=="guard" or d<.08: return
	if h.role=="frost" and h.delay<=0. and f.cool<=0. and d>1.8 and d<=3.35 and g.clear_path(here,hero,.345):
		g.windup(f,dir)
		h.lunge=true
		h.delay=4.2
		f.duration=1.36
		f.wind=f.duration
		return
	if h.role=="warden" or h.role=="shaman" or h.role in ["marsh","ember"]:
		var limit:=3.7 if h.role=="ember" else 6.55
		if h.delay<=0. and f.cool<=.08 and d<=limit and g.clear_path(here,hero,.16):
			_cast(f,here,hero,dir)
		return
	if h.role=="stalker" and h.delay<=0. and f.cool<=0. and d>1.7 and d<=2.72 and g.clear_path(here,hero,.345):
		g.windup(f,dir)
		h.lunge=true
		h.delay=4.8
		f.duration=1.19
		f.wind=f.duration
		return
	# Split a pair of scouts to either flank. Arrows retain their locked direction.
	if f.cool>.32 and d>1.25 and d<4.2 and g.clear_path(here,hero,.16):
		var lateral := 1.65 if h.role=="scout" else .85
		Gait.suggest(g,f,dt,dir.orthogonal()*h.side*lateral)

func _cast(f, here: Vector2, hero: Vector2, dir: Vector2) -> void:
	var h: Dictionary = f.hunt
	var boss: bool = h.role=="warden"
	var side := dir.orthogonal()
	var rel := PackedVector2Array([Vector2.ZERO])
	var r := 1.26
	if h.role=="marsh":
		# Two converging salt vents, alternating which flank stays open.
		rel.append(side*1.72*h.side-dir*.34)
		h.side*=-1.
		r=1.07
	elif h.role=="ember":
		# A stationary blast from the forge. Retreat or roll behind its fist.
		rel=PackedVector2Array([here-hero+dir*1.21])
		r=2.18
	if boss:
		match h.zone:
			0: # A short fissure between opponents.
				rel.append(-dir*1.65)
				r=1.55
			1: # A fan of falling rocks. Escape towards the miner.
				for s in [-1,1]: rel.append(side*s*2.18+dir*.94)
				r=1.47
			2: # A closing line with room to dodge along the attack axis.
				for s in [-1,1]: rel.append(side*s*2.4)
				r=1.33
			3: # A cross leaves four diagonal exits.
				for a in [dir,-dir,side,-side]: rel.append(a*2.33)
			4: # Thorns reach behind a fleeing player.
				for n in [1,2]: rel.append(dir*n*1.98)
				r=1.34
			5: # Alternating hooked traps.
				for n in [1,2]:
					rel.append(side*h.side*n*1.7+dir*(1.22 if n==1 else .27))
				h.side*=-1.
			6: # A core with three branches.
				for n in 3: rel.append(dir.rotated(n*TAU/3.)*2.55)
				r=1.59
			7: # Rotate the path of a lightning strike each cast.
				var axis := side.rotated(.77*h.side)
				for s in [-2,-1,1,2]: rel.append(axis*s*1.88)
				h.side*=-1.
				r=1.16
			8: # Spiral with safe gaps between the outer sigils.
				for n in 5: rel.append(dir.rotated(n*TAU/5.+h.sequence*.63)*2.46)
				r=1.30
			9:
				for s in [-1.,1.]:
					rel.append(side*s*2.14-dir*.78)
					rel.append(side*s*2.74+dir*1.41)
				r=1.31
			10:
				rel.append(here-hero)
				for s in [-1.,1.]:
					rel.append(side*s*2.81+dir*.84)
				r=1.63
			11:
				for n in [-2,-1,1,2]: rel.append((side*.83+dir*h.side*.57)*n*1.8)
				h.side*=-1.
				r=1.16
		var name_text:String=SIGILS[h.zone]
		if h.get("frost32",false):
			var echo:Array=g.trail.frost32.attacks(here,hero,dir,h.sequence)
			rel=echo[0]
			r=echo[1]
			name_text=g.trail.frost32.attack_name()
		g.floating.append({"p":here,"text":name_text,"life":1.06,"color":h.color})
	h.targets.clear()
	for delta in rel:
		var pos: Vector2 = hero+delta
		if g.clear_path(here,pos,.08): h.targets.append(pos)
	h.sequence+=1
	h.delay=5.3 if boss and g.boss_enraged else 6.35
	f.dir=dir
	g.aim(f.node,dir)
	f.style="sigil"
	f.reach=r
	f.duration=1.88 if boss else 1.53
	f.wind=f.duration
	f.cool=f.duration+(.65 if boss else 1.16)
	g.sound.play("rune")

func _impact(f, here: Vector2, hero: Vector2) -> void:
	var h: Dictionary = f.hunt
	var struck := false
	for mark in h.targets:
		g.ring(mark,f.reach,h.color,.33)
		g.sparks(mark,h.color)
		if mark.distance_to(hero)<=f.reach and g.clear_path(mark,hero): struck=true
	g.sound.play("heavy" if f.kind=="boss" else "crystal")
	# Overlapping circles resolve as one hit. A wall, dodge, block or parry still works.
	if struck and g.clear_path(here,hero):
		g.take_hit(24. if f.kind=="boss" else 14.,f)
