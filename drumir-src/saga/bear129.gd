extends RefCounted

const ID:=129
const REGION:=13
const LOG:=516
const SITE:="bear129_clasp"
const HONEY:=517
const HIVES:=["bear129_willow","bear129_ridge"]
const OFFSETS:=[Vector2(-8.6,14.8),Vector2(8.4,15.8)]
const HIVE_NAMES:=["Мёд в ивовом дупле","Соты у каменной россыпи"]
const HIVE_CLUES:=[
	"В иве осталась мягкая светлая сота. Её можно положить на натёртую шею.",
	"Сухой тёмный мёд снимает налёт на железе. Под ним проступит клеймо ловца."
]
const AFTER:=[
	"Гумунгус сорвал раскрытую скобу и перестал царапать шею. Потом лёг у северной стены и прислушался.",
	"Заклёпка вышла вместе с клеймом. Гумунгус свободен. Гномы унесли метку к мастеру."
]
static func bees(s)->bool:
	return s.active and s.current()==ID and s.tracing and not s.receipt

static func hive_mask(s)->int:
	return s.witness.progress.get(HONEY,0)&3

static func next_hive(s)->int:
	var preferred:=method(s)
	return 1-preferred if hive_mask(s)&(1<<preferred) else preferred

static func anchors(w,k:Vector2i,c:Vector2,spots:Array,objects:Array):
	if k!=w.data.CELLS[REGION]:return
	for i in HIVES.size():
		spots.append(OFFSETS[i])
		objects.append({"key":HIVES[i],"kind":"bear129_hive","title":HIVE_NAMES[i],"pos":c+OFFSETS[i],"job":i})

static func hive_visible(s,item:Dictionary)->bool:
	return (bees(s) and not s.ready()) or s.witness.history.get(HONEY,[REGION,"city",-1])[2]==item.job

static func hive_mesh(w,item:Dictionary,l:Node3D):
	var prop:=MeshInstance3D.new()
	prop.mesh=Art.new().hive(item.job)
	prop.material_override=w.scenery._style(false)
	prop.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	l.add_child(prop)

static func hive_use(w,item:Dictionary):
	var s=w.g.saga
	var index:int=item.job
	if not hive_visible(s,item):return
	w.g.note(HIVE_CLUES[index],5.)
	if not bees(s) or s.ready() or hive_mask(s)&(1<<index):return
	s.witness.progress[HONEY]=hive_mask(s)|(1<<index)
	if hive_mask(s)==3:s.witness.history[HONEY]=[REGION,"city",index]
	s.signal_event("gather",REGION,item.key)
	s.g.save_game()
	if s.ready():s.open()

static func live(s)->bool:
	return s.active and s.current()==ID and not s.tracing and not s.oath and not s.scout and not s.receipt

static func method(s)->int:
	return s.witness.history.get(s.witness.Vein128.TRACE,[REGION,"dungeon",0])[2]

static func available(l)->bool:
	return l.active and l.kind=="dungeon" and l.region==REGION and not l.vault and not l.annex and l.level==l.hollows.floors(REGION)-1 and l.done("boss")

static func install(l):
	if not available(l):return
	var s=l.g.saga
	var answer:int=s.witness.history.get(LOG,[REGION,"dungeon",-1])[2]
	if answer<0 and (not live(s) or s.ready()):return
	var at:=Vector2.INF
	if l.sites.has(SITE):
		var old:Dictionary=l.sites[SITE]
		if old.answer==answer:return
		at=old.pos
		old.node.queue_free()
		l.sites.erase(SITE)
	if not at.is_finite():
		var p:Array[Vector2]=s.witness.Ring118.positions(l)
		if p.is_empty():return
		at=p[0]
	var part:=MeshInstance3D.new()
	part.name=SITE
	part.mesh=Art.new().clasp(method(s),answer>=0)
	part.material_override=l.hollows._material
	part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	part.position=Vector3(at.x,0.,at.y)
	l.root.add_child(part)
	l.sites[SITE]={"key":SITE,"pos":at,"node":part,"title":"Медвежий ошейник","answer":answer}

static func use(l):
	if not available(l) or not l.near(SITE):return
	var s=l.g.saga
	if s.witness.history.has(LOG):
		l.g.note(AFTER[s.witness.history[LOG][2]],5.)
	elif live(s) and not s.ready():s.open()

static func ready_at(s)->bool:
	return live(s) and not s.ready() and available(s.g.locals) and s.g.locals.near(SITE) and not s.g.locals.danger()

static func work(s,cmd:String):
	if not ready_at(s):return
	match cmd:
		"inspect129":
			s.witness.progress[LOG]=2
			s.g.save_game()
		"brace129","pin129":
			if s.witness.progress.get(LOG,0)<2:
				s.message="Осмотри железо и отметину на полу."
			elif int(cmd=="pin129")!=method(s):
				s.message="Скоба не поддаётся. Сверь направление стука и форму клейма."
			else:
				var side:=method(s)
				s.witness.history[LOG]=[REGION,"dungeon",side]
				s.witness.progress.erase(LOG)
				s.message=""
				s.signal_event("boss",REGION,"dungeon")
				s.g.trail.speech.say(s.g.trail,AFTER[side],"Гумунгус")
				install(s.g.locals)
		_:return
	s.g.hud.queue_redraw()

static func draw(s,h,o:Vector2):
	var m:=o+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Скоба Гумунгуса",m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Медведь слушает стену. После боя можно подойти к ошейнику и проверить, как скоба опирается на железо.",o+Vector2(43,73),575,94)
	var line:String=["Маг советует поддеть скобу у мягкой породы.","У клейма выступает штифт. На отпечатке отмечено, с какой стороны его выбить."][method(s)]
	r._paragraph(h,line if s.witness.progress.get(LOG,0)==2 else "Ошейник пока не осмотрен.",o+Vector2(43,177),575,86)
	s.fittings.btn(h,m,0,1,"inspect129","Осмотреть ошейник",280)
	s.fittings.btn(h,m,0,2,"brace129","Поддеть распоркой",373)
	s.fittings.btn(h,m,1,2,"pin129","Вынуть штифт",373)
	r._fit(h,s.message,m.x,m.y+435,575,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func hive(side:int)->Mesh:
		rng.seed=1293+side
		stone(Vector3(0.,.17,0.),Vector3(.56,.23,.42),STONE_GREY,STONE,11)
		rod(Vector3(0.,.20,0.),Vector3(.095,.71,-.11),.31,BEAM,WOOD,10)
		for i in 6:
			var x:=-.24+i*.102
			band(x,.28,.59+.06*int(i%2),.072,.095,BRASS.lightened(.24) if side==0 else BRASS,METAL,6)
		return finish()

	func clasp(method:int,opened:bool)->Mesh:
		rng.seed=1290
		ashlar(Vector3(0.,.15,0.),Vector3(.62,.24,.48),.045,STONE_GREY,STONE)
		for i in 14:
			if opened and i in [0,1,2]:continue
			var start_angle:=TAU*i/14.
			var end_angle:=TAU*(i+1)/14.
			rod(Vector3(cos(start_angle)*.49,.43,sin(start_angle)*.32),Vector3(cos(end_angle)*.49,.43,sin(end_angle)*.32),.054,IRON,METAL,9)
		if method==0:rod(Vector3(-.23,.25,-.31),Vector3(-.34,.57,.22),.079,OAK,WOOD,10)
		else:rod(Vector3(.28,.43,-.25),Vector3(.49,.46,.34),.045,BRASS,METAL,9)
		return finish()
