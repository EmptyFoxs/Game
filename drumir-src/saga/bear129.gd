extends RefCounted

const ID:=129
const REGION:=13
const LOG:=516
const SITE:="bear129_clasp"
const AFTER:=[
	"Гумунгус сорвал раскрытую скобу и перестал царапать шею. Потом лёг у северной стены и прислушался.",
	"Заклёпка вышла вместе с клеймом. Гумунгус свободен. Гномы унесли метку к мастеру."
]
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
