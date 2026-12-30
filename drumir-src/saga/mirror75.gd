extends RefCounted

const KEY:=300
const MAT:=301
const SAMPLES:=["mirror75_ash","mirror75_draft"]
const OFFSETS:=[Vector2(-7.2,14.8),Vector2(9.1,16.4)]
const MARKS:=["Зола у покинутой жаровни","Пыль у дыхала"]
const MAT_AFTER:=["Матовый щит у жаровни","Струя воздуха у каменной щели"]
const MAT_REPORT:=[
	"Багира притёрла тёплую золу к мокрому щиту. На дороге к пещерам металл больше не ловит отблеск.",
	"Пыль у дыхала показала сквозняк. Багира оставила щит у щели, чтобы отметить выход к воздуху."
]
const PASSAGE:="mirror75_passage"
const TITLE:="Тень у двух проходов"
const AFTER:=["Следы у правого порога","Следы у левой стены"]
const REPORT:=["Багира обошла зал справа. Под правым порогом остались кошачьи следы и полоска мела.","Багира провела отряд слева. На стене сохранились отпечатки лап и знак безопасной ниши."]
const TALK:="Глаза не поднимай. Закрой блестящий край щита, потом опусти фонарь к полу. Тень покажет, где зверь ждёт."
const WALK:="Обойди щиты и пройди к меловой метке у выбранного прохода."

static func ash(s)->bool:
	return s.current()==75 and s.active and s.tracing and not s.receipt and not s.ready()

static func mask(s)->int:return s.witness.progress.get(MAT,0)&3

static func find_sample(s)->String:
	return SAMPLES[0] if not mask(s)&1 else SAMPLES[1]

static func field(w,k:Vector2i,c:Vector2,spots:Array,things:Array):
	if k!=w.data.CELLS[13]:return
	for i in 2:
		spots.append(OFFSETS[i])
		things.append({"key":SAMPLES[i],"kind":"mirror75_ash","title":MARKS[i],"pos":c+OFFSETS[i],"job":i})

static func visible(s,item:Dictionary)->bool:
	return ash(s) or s.traces.get(75,-1)==item.job

static func create(w,item:Dictionary,root:Node3D):
	var node:=MeshInstance3D.new()
	node.name="MatteShield75"
	node.mesh=Art.new().sample(item.job,-1)
	node.material_override=w.scenery._style(false)
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(node)

static func refresh(s,item:Dictionary):
	var stage:int=2 if s.traces.get(75,-1)==item.job else int(bool(mask(s)&(1<<item.job)))
	if stage==item.get("stage75",-1):return
	item.stage75=stage
	item.title=MAT_AFTER[item.job] if stage==2 else MARKS[item.job]
	item.node.get_node("MatteShield75").mesh=Art.new().sample(item.job,stage)

static func use(w,item:Dictionary):
	var g=w.g
	var s=g.saga
	if s.traces.get(75,-1)==item.job:
		g.note(MAT_REPORT[item.job],5.)
		return
	if not ash(s) or mask(s)&(1<<item.job):return
	var clue:="Мелкая зола держится на влажной бронзе, но тяжёлый песок осыпается." if item.job==0 else "У узкой щели пыль ползёт наружу, а не вдоль стены."
	s.witness.progress[MAT]=mask(s)|(1<<item.job)
	s.signal_event("gather",13,item.key)
	g.trail.speech.say(g.trail,clue,"Багира")
	g.note(clue,5.)
	if s.ready():s.open()

static func safe_passage(s)->int:
	return 1-int(s.witness.history.get(s.witness.Lathe74.KEY,[14,"forge",0])[2])

static func act(w,s,cmd:String):
	var state:int=w.progress.get(KEY,0)&7
	w.notice=""
	match cmd:
		"cover":state|=1
		"lower":
			if state&1:state|=2
			else:w.notice="Закрой отблеск на щите. Иначе отражение выдаст нас."
		"left","right":
			if (state&3)==3 and int(cmd=="right")==safe_passage(s):
				w.progress[KEY]=state|4
				install(w,s.g.locals,KEY,-1,s.g.locals.sites[w.SITE].pos)
				s.g.panel(s.return_page)
				s.g.note(WALK,5.)
				s.g.save_game()
				s.g.hud.queue_redraw()
				return
			w.notice="Отметь коридор, куда тень не падает." if (state&3)==3 else "Сперва посмотри, куда падает тень."
		_:return
	w.progress[KEY]=state
	s.g.save_game()
	s.g.hud.queue_redraw()

static func install(w,l,id:int,result:int,origin:Vector2):
	var s=l.g.saga
	var enabled:bool=id==KEY and (result>=0 or (int(w.progress.get(KEY,0))&4)!=0)
	var passage:=safe_passage(s) if result<0 else 1-result
	if l.sites.has(PASSAGE):
		var old:Dictionary=l.sites[PASSAGE]
		if enabled and old.result==result and old.side==passage:return
		if l.target==PASSAGE:l.stop()
		old.node.queue_free()
		l.sites.erase(PASSAGE)
	if not enabled:return
	var sign_x:=1. if passage==1 else -1.
	var target:=origin
	for offset:Vector2 in [Vector2(sign_x*4.,-3.),Vector2(sign_x*4.,2.),Vector2(sign_x*3.6,0.),Vector2(sign_x*2.4,-5.),Vector2(sign_x*3.,3.8),Vector2(sign_x*2.4,-3.5),Vector2(sign_x*1.4,-4.),Vector2(sign_x*1.5,4.5)]:
		var candidate:=origin+offset
		if not l.valid(candidate,.6) or l.nav.plan(origin,candidate).is_empty():continue
		var space:=true
		for other in l.sites.values():
			if candidate.distance_squared_to(other.pos)<4.:space=false
		if not space:continue
		target=candidate
		break
	if target==origin:return
	var prop:=MeshInstance3D.new()
	prop.name="MarkedPassage"
	prop.mesh=Art.new().marker(passage)
	prop.material_override=l.hollows._material
	prop.position=Vector3(target.x,0.,target.y)
	prop.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	l.root.add_child(prop)
	l.sites[PASSAGE]={"key":PASSAGE,"title":"Меловая метка" if result<0 else AFTER[result],"node":prop,"pos":target,"result":result,"side":passage}

static func cross(w,l):
	var s=l.g.saga
	var site:Dictionary=l.sites[PASSAGE]
	if site.result>=0:
		l.g.note(REPORT[site.result],5.)
		return
	if not w.applies(s,l) or w.key(s)!=KEY or (int(w.progress.get(KEY,0))&4)==0:return
	w.history[KEY]=[l.region,l.kind,1-site.side]
	w.progress.erase(KEY)
	s.signal_event("dungeon",l.region,str(l.level))
	w.install(l)
	l.g.note(REPORT[1-site.side],5.)
	if s.receipt:s.open()

static func draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var state:int=w.progress.get(KEY,0)&3
	s.reader._fit(h,TITLE,m.x,m.y+42,593,h.HIGHLIGHT,h.TITLE,31)
	s.reader._paragraph(h,TALK,p+Vector2(43,72),572,89)
	var blocked:=1-safe_passage(s)
	for i in 2:
		var at:=m+Vector2(-142+284*i,202)
		var dark:=state==3 and i==blocked
		h.draw_rect(Rect2(at-Vector2(92,37),Vector2(184,74)),Color("686459") if state==3 else Color("343735"))
		if dark:
			var shadow:=PackedVector2Array([Vector2(-81,23),Vector2(-65,14),Vector2(-34,20),Vector2(-1,2),Vector2(15,-1),Vector2(39,-23),Vector2(39,-15),Vector2(52,-24),Vector2(57,-12),Vector2(79,-6),Vector2(81,1),Vector2(55,3),Vector2(22,20),Vector2(4,35),Vector2(-24,35),Vector2(-12,21),Vector2(-38,31),Vector2(-66,23),Vector2(-83,28)])
			h.draw_colored_polygon(Transform2D(0.,at) * shadow,Color("151923"))
		h.words("Тень зверя" if dark else ("Проход чист" if state==3 else "Не видно"),at+Vector2(0,-27),20,h.IVORY)
	w.button(h,m,"cover","Закрыть отблеск",-149,277,270,bool(state&1))
	w.button(h,m,"lower","Опустить фонарь",149,277,270,bool(state&2))
	w.button(h,m,"left","Путь слева",-149,368,270)
	w.button(h,m,"right","Путь справа",149,368,270)
	s.reader._fit(h,w.notice,m.x,m.y+432,588,h.GOLD,h.BODY,19)

class Art extends "res://craft24/geometry.gd":
	func sample(i:int,stage:int)->Mesh:
		rng.seed=755+i
		if i==0:
			band(0.,0.,.22,.38,.12,IRON,METAL,14)
			band(0.,0.,.35,.32,.044,STONE_GREY,STONE,14)
			for j in 3:rod(Vector3(.22*cos(j*TAU/3.),.34,.22*sin(j*TAU/3.)),Vector3(.28*cos(j*TAU/3.),.06,.28*sin(j*TAU/3.)),.044,BEAM,WOOD,8)
		else:
			for x:float in [-.28,.28]:
				ashlar(Vector3(x,.30,.05),Vector3(.37,.59,.49),.074,STONE_GREY,STONE)
			ashlar(Vector3(0.,.61,.05),Vector3(.89,.18,.55),.05,STONE_GREY,STONE)
			for j in 5:stone(Vector3(.055*sin(j*1.9),.095,.14+j*.077),Vector3(.059,.032,.052),IVORY,STONE,8,.006)
		if stage>=1:
			var color:=Color("77766b") if i==0 else Color("7b927c")
			rod(Vector3(-.54,.10,.28),Vector3(-.47,.52,.16),.05,BEAM,WOOD,8)
			stone(Vector3(-.47,.45,.187),Vector3(.31,.39,.072),color,METAL,16,.014)
		if stage==2:
			flag(.59,1.12,.42,.35,.27,Color("939478") if i==0 else Color("84a09d"))
		return finish()

	func marker(side:int)->Mesh:
		box(0.,.08,0.,.5,.16,.78,STONE_GREY)
		var x:=-.18 if side==0 else .18
		rod(Vector3(-x,.175,0.),Vector3(x,.175,0.),.026,Color("d9cfb5"),STONE,7)
		for z:float in [-.13,.13]:
			rod(Vector3(0.,.175,z),Vector3(x,.175,0.),.025,Color("d9cfb5"),STONE,7)
		return finish()

	func build(result:int)->Mesh:
		rng.seed=750
		for i in 2:
			var x:=(-1.+i*2.)*.72
			box(x,.109,.0,.9,.218,1.31,STONE_GREY)
			rod(Vector3(x-.34,.244,-.48),Vector3(x+.33,.244,-.48),.042,BRASS,METAL,7)
			if result>=0 and i==1-result:
				for j in 4:
					var p:=Vector3(x+(-1. if j%2 else 1.)*.134,.243,.198*j-.36)
					jewel(p.x,p.y,p.z,.084,WATER_BLUE)
			if result<0:
				box(x,.495,-.37,.51,.51,.11,IRON,METAL)
		rod(Vector3(-.26,.16,.47),Vector3(.24,.16,.54),.051,BEAM,WOOD,8)
		jewel(.27,.22,.54,.100,BRASS)
		return finish()
