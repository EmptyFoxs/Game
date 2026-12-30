extends RefCounted

const ID:=128
const REGION:=13
const RECORD:=512
const TRACE:=513
const FIT:=257
const SITES:=["vein128_ice","vein128_copper"]
const POSITIONS:=[Vector2(-10.,16.),Vector2(10.2,14.9)]
const TITLES:=["Холодная жила под известняком","Медная жила у россыпи"]
const FOLLOW:=["Аналитик вывел след к холодной жиле. Зверь за перегородкой ещё слышит шаги у северной стены.","Медь отозвалась из боковой штольни. Гумунгус держится у скобы, повёрнутой к старому выходу."]
const CLUES:=[
	"На холодной жиле иней лежит под пеплом. Соль сохранилась ниже ледяной кромки.",
	"Медь осталась под солью. На сколе есть непрерывный след переносного круга."
]
const TRACE_AFTER:=[
	"Маг выбрался из мягкого слоя. У ворот Арха он показывает, где услышал цепь Гумунгуса.",
	"Сапог Тавора оставил глубокий оттиск. По зарубке Аналитик нашёл сторону железной скобы."
]

static func trace_work(f,s,a:Array,cmd:String):
	f.notice=""
	match cmd:
		"vein128_find":a[1]=1
		"vein128_brace","vein128_press":
			if a[1]==0:f.notice="Проверь камень. Медная жила указывает, куда уходит нагрузка."
			else:
				var option:=int(cmd=="vein128_press")
				s.witness.history[TRACE]=[REGION,"dungeon",option]
				f.finish(s,s.g.locals,a)
				s.g.trail.speech.say(s.g.trail,TRACE_AFTER[option],"Аналитик")
				return
		_:return
	f.work[FIT]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

static func trace_draw(f,h,s,o:Vector2,a:Array):
	var m:=o+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Медный выход",m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	r._paragraph(h,"За створкой медная жила нагрелась. Герой может распереть мягкую породу у мага или снять след сапога с твёрдого края.",o+Vector2(43,74),575,100)
	r._paragraph(h,"Слева откололась глина. Справа остался край отпечатка." if a[1]>0 else "Проверь прожилку над трещиной.",o+Vector2(43,178),575,81)
	f.btn(h,m,0,1,"vein128_find","Осмотреть прожилку",290)
	f.btn(h,m,0,2,"vein128_brace","Поставить распорку",372)
	f.btn(h,m,1,2,"vein128_press","Снять отпечаток",372)
	r._fit(h,f.notice,m.x,m.y+432,582,h.GOLD,h.BODY,18)

static func applies(s)->bool:
	return s.current()==ID and not s.tracing and not s.oath and not s.scout

static func live(s)->bool:
	return applies(s) and s.active and not s.receipt and not s.ready()

static func mask(s)->int:
	return s.witness.progress.get(RECORD,0)&3

static func next(s)->int:
	var preferred:int=s.witness.history.get(s.witness.Shadow127.KEY,[31,"city",0])[2]
	return 1-preferred if mask(s)&(1<<preferred) else preferred

static func anchors(w,k:Vector2i,center:Vector2,spots:Array,objects:Array):
	if k!=w.data.CELLS[REGION]:return
	for i in SITES.size():
		spots.append(POSITIONS[i])
		objects.append({"key":SITES[i],"kind":"vein128","title":TITLES[i],"pos":center+POSITIONS[i],"job":i})

static func visible(s,item:Dictionary)->bool:
	return live(s) or s.witness.history.get(RECORD,[REGION,"city",-1])[2]==item.job

static func create(w,item:Dictionary,holder:Node3D):
	var marker:=MeshInstance3D.new()
	marker.mesh=Art.new().vein(item.job)
	marker.material_override=w.scenery._style(false)
	marker.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(marker)

static func use(w,item:Dictionary):
	var s=w.g.saga
	var part:int=item.job
	if not live(s):
		if visible(s,item):w.g.note(CLUES[part],5.)
		return
	var bit:=1<<part
	w.g.note(CLUES[part],5.)
	if mask(s)&bit:return
	s.witness.progress[RECORD]=mask(s)|bit
	w.g.trail.speech.say(w.g.trail,CLUES[part],"Аналитик")
	var both:=mask(s)==3
	if both:s.witness.history[RECORD]=[REGION,"city",part]
	s.signal_event("gather",REGION,item.key)
	if both and s.ready():s.open()
	s.g.save_game()

class Art extends "res://craft24/geometry.gd":
	func portal(mode:int)->Mesh:
		rng.seed=1288
		ashlar(Vector3(0.,.15,0.),Vector3(.67,.23,.46),.042,STONE_GREY,STONE)
		for i in 6:
			var x:=-.57+i*.22
			rod(Vector3(x,.25,-.22),Vector3(x+.16,1.18,.11),.036,BRASS,METAL,7)
		if mode==0:rod(Vector3(-.54,.21,.29),Vector3(-.37,1.15,.29),.078,OAK,WOOD,9)
		if mode==1:
			box(.32,.40,.25,.34,.054,.44,IVORY,CLOTH)
			for j in 4:box(.29,.433,.13+j*.067,.17,.018,.031,IRON,METAL)
		return finish()

	func vein(part:int)->Mesh:
		rng.seed=1280+part
		stone(Vector3(0.,.25,0.),Vector3(.68,.41,.52),Color("888681"),STONE,12)
		for j in 7:
			var x:=-.44+j*.147
			rod(Vector3(x,.35,-.22),Vector3(x+.28,.53,.14),.032,Color("9cbfd3") if part==0 else Color("9f6944"),STONE,7)
		return finish()
