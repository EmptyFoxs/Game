extends RefCounted

const ID:=116
const REGION:=18
const CASE:=232
const PRESS:=465
const SEAL:=464
const CLUES:=[
	"Внутренний скос петли совпадает с узкой выемкой. Прижми язычок у ближней петли футляра.",
	"Наружное ребро совпало с широкой выемкой. Прижми язычок у дальней петли футляра."
]
const ROUTE:=[
	"На войлоке осталась синяя нить. Мира ждёт у северного подхода, пока разведчики отвлекают дозор.",
	"На подкладке остался оттиск перчатки. Лаит передал Младкору отметку о западной дороге."
]
const LETTER:=[
	"Письмо матери запечатано. Копия лежит у чаши, чтобы гонец мог сверить почерк Глеба.",
	"Пропуск скреплён. Его зарубка повторена на оправе печати для караула."
]

static func hinge(s)->int:
	return s.witness.history.get(s.witness.Photo115.TRACE,[27,"dungeon",s.witness.Photo115.orientation(s)])[2]

static func open_case(f,s,a:Array,cmd:String):
	f.notice=""
	match cmd:
		"seam":a[1]=1
		"near","far":
			if a[1]>0:a[1]=2+int(cmd=="far")
			else:f.notice="Осмотри прорезь до нажима."
		"lift":
			var side:=hinge(s)
			if a[1]==2+side:
				s.witness.history[SEAL]=[REGION,"dungeon",side]
				f.finish(s,s.g.locals,a)
				s.g.trail.speech.say(s.g.trail,"Печать цела. Реши, как Лаит понесёт её к Тавору.","Павший")
				return
			f.notice="Крышка держится. Отпусти язычок и проверь другую петлю."
		_:return
	f.work[CASE]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

static func cast(w,s,cmd:String):
	var wax:int=w.progress.get(PRESS,0)&3
	w.notice=""
	match cmd:
		"cloth":wax|=1
		"witness":wax|=2
		"letter","pass":
			if wax!=3:w.notice="Сними ткань и сравни пробный оттиск с насечкой."
			else:
				var side:=int(cmd=="pass")
				w.Night.close(w,s,side)
				s.g.trail.speech.say(s.g.trail,LETTER[side],"Лаит")
				return
		_:return
	w.progress[PRESS]=wax
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw_case(f,h,s,o:Vector2,a:Array):
	var m:=o+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Футляр запасной печати",m.x,m.y+40,576,h.GOLD,h.TITLE,30)
	r._paragraph(h,"Приподними крышку только после осмотра язычка. Под ней воск, который легко смазать.",o+Vector2(43,74),575,88)
	r._paragraph(h,CLUES[hinge(s)] if a[1]>0 else "Прорезь у петли пока не проверена.",o+Vector2(43,179),575,80)
	f.btn(h,m,0,3,"seam","Осмотреть прорезь",290)
	f.btn(h,m,1,3,"near","Ближняя петля",290)
	f.btn(h,m,2,3,"far","Дальняя петля",290)
	f.btn(h,m,0,1,"lift","Открыть футляр",369)
	r._fit(h,f.notice,m.x,m.y+432,582,h.GOLD,h.BODY,18)

static func draw_press(w,h,s,o:Vector2):
	var m:=o+Vector2(329,0)
	var r=s.reader
	var wax:int=w.progress.get(PRESS,0)&3
	r._fit(h,"Запасной оттиск",m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Печать выдержит один оттиск. Заверить им письмо матери или пропуск для группы спасения?",o+Vector2(43,75),572,94)
	r._paragraph(h,"На ткани остался край рукава Павшего." if wax&1 else "Печать ещё закрыта тканью.",o+Vector2(43,173),572,61)
	r._paragraph(h,"На пробе есть две зарубки, обе совпали." if wax&2 else "Зарубки на пробе ещё не сверены.",o+Vector2(43,230),572,61)
	w.button(h,m,"cloth","Снять ткань",-145,309,273,bool(wax&1))
	w.button(h,m,"witness","Сверить пробу",145,309,273,bool(wax&2))
	w.button(h,m,"letter","Запечатать письмо",-145,384,273)
	w.button(h,m,"pass","Скрепить пропуск",145,384,273)
	r._fit(h,w.notice,m.x,m.y+443,575,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func casket(result:int)->Mesh:
		rng.seed=1169
		ashlar(Vector3(0.,.35,0.),Vector3(.63,.40,.39),.044,STONE_GREY,STONE)
		ashlar(Vector3(0.,.85,0.),Vector3(.48,.14,.28),.034,OAK,WOOD)
		for x:float in [-.36,.36]:
			box(x,.993,.04,.06,.038,.53,BRASS,METAL)
			band(x,.27,.909,.045,.099,IRON,METAL,10)
		if result>=0:box(-.22+.44*result,1.001,.12,.19,.031,.17,Color("628d9d"),CLOTH)
		return finish()

	func press(result:int)->Mesh:
		rng.seed=1161
		ashlar(Vector3(0.,.32,0.),Vector3(.59,.36,.36),.046,STONE_GREY,STONE)
		box(0.,.727,.04,1.08,.105,.61,OAK,WOOD)
		band(-.30,.04,.837,.112,.116,BRASS,METAL,14)
		box(.18,.808,.029,.456,.046,.310,IVORY,CLOTH)
		if result>=0:
			band(.17+.114*result,.10,.848,.062,.035,Color("ad5944"),CLOTH,12)
			if result==1:box(.41,.827,.123,.088,.040,.18,IRON,METAL)
		return finish()
