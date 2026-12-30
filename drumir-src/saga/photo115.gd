extends RefCounted

const ID:=115
const REGION:=27
const CELLAR:=460
const LOCK:=231
const TRACE:=461
const PANEL:=[
	"Цепь на снимке держит декоративную решётку. На настоящей стене цепь стягивает прозрачную створку.",
	"У самого пола есть камень с белым сколом. Тавор передвинул его, чтобы скрыть крепление створки."
]
const AFTER:=[
	"На столе оставлен лист с настоящей цепью. Оркус велел искать прозрачную створку за кольцом.",
	"В подвале отмечен камень с белым сколом. Младкор получил место, где можно закрепить запасную печать."
]

const EDGE:=[
	"На снимке линия цепи сходится с обратной стороной петли. Приложи её к внутренней щёчке.",
	"Скол под скобой совпадает с плоской стороной петли. Сверь её по наружному ребру."
]
const TRACE_AFTER:=[
	"В описи подшит оттиск внутренней щёчки. Лаит знает, где искать пустую камеру.",
	"К описи пришит рисунок наружного ребра. Лаит знает, какая дверь ведёт в крыло."
]

static func orientation(s)->int:
	return s.witness.history.get(CELLAR,[REGION,"cellar",0])[2]

static func align(f,s,a:Array,cmd:String):
	f.notice=""
	match cmd:
		"edge":a[1]=1
		"inner","outer":
			if a[1]>0:a[1]=2+int(cmd=="outer")
			else:f.notice="Сначала сравни край снимка с петлей."
		"press":
			var mode:=orientation(s)
			if a[1]!=2+mode:f.notice="Кромки разошлись. Поверни петлю и сверь её снова."
			else:
				s.witness.history[TRACE]=[REGION,"dungeon",mode]
				f.finish(s,s.g.locals,a)
				s.g.trail.speech.say(s.g.trail,TRACE_AFTER[mode],"Оркус")
				return
		_:return
	f.work[LOCK]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw_lock(f,h,s,o:Vector2,a:Array):
	var m:=o+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Край снимка",m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Кладка указывает на одну из двух кромок. Приложи найденную петлю к снимку и сними оттиск.",o+Vector2(43,75),575,97)
	r._paragraph(h,EDGE[orientation(s)] if a[1]>0 else "Образец ещё не осмотрен.",o+Vector2(43,181),575,84)
	f.btn(h,m,0,3,"edge","Осмотреть край",290)
	f.btn(h,m,1,3,"inner","Внутренняя щёчка",290)
	f.btn(h,m,2,3,"outer","Наружное ребро",290)
	f.btn(h,m,0,1,"press","Снять оттиск",374)
	r._fit(h,f.notice,m.x,m.y+432,582,h.GOLD,h.BODY,18)

static func act(w,s,cmd:String):
	var state:int=w.progress.get(CELLAR,0)&3
	w.notice=""
	match cmd:
		"chain":state|=1
		"base":state|=2
		"glass","chalk":
			if state!=3:w.notice="Сначала сверь цепь и камень у пола."
			else:
				var method:=int(cmd=="chalk")
				w.Night.close(w,s,method)
				s.g.trail.speech.say(s.g.trail,AFTER[method],"Оркус")
				return
		_:return
	w.progress[CELLAR]=state
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,o:Vector2):
	var m:=o+Vector2(329,0)
	var r=s.reader
	var state:int=w.progress.get(CELLAR,0)&3
	r._fit(h,"Сорок секунд",m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	var prior:String=s.echo(ID)
	r._paragraph(h,prior if not prior.is_empty() else "Оркус принёс снимок. Проверь две детали настоящей кладки.",o+Vector2(43,75),572,94)
	for i in 2:
		r._paragraph(h,PANEL[i] if state&(1<<i) else ["Цепь ещё не осмотрена.","Нижний камень ещё не сверили."][i],o+Vector2(43,171+64*i),572,61)
	w.button(h,m,"chain","Проверить цепь",-145,309,273,bool(state&1))
	w.button(h,m,"base","Сверить камень",145,309,273,bool(state&2))
	w.button(h,m,"glass","Отметить створку",-145,384,273)
	w.button(h,m,"chalk","Отметить скол",145,384,273)
	r._fit(h,w.notice,m.x,m.y+443,575,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func hinge(mode:int)->Mesh:
		rng.seed=1158
		ashlar(Vector3(0.,.38,0.),Vector3(.63,.42,.38),.049,STONE_GREY,STONE)
		box(0.,.835,0.,.84,.108,.51,OAK,WOOD)
		for x:float in [-.19,.11]:
			box(x,.91,.044,.47,.046,.13,BRONZE,METAL)
			for z:float in [-.086,.193]:band(x,z,1.01,.061,.14,IRON,METAL,11)
		if mode>=0:box(mode*.41-.20,.917,.22,.234,.037,.107,IVORY,CLOTH)
		return finish()

	func wall(result:int)->Mesh:
		rng.seed=1151
		for i in 3:
			var y:=.165+i*.32
			ashlar(Vector3(-.33,y,-.16),Vector3(.39,.18,.30),.053,STONE_GREY,STONE)
			ashlar(Vector3(.38,y,-.14),Vector3(.34,.18,.26),.053,STONE_GREY,STONE)
		rod(Vector3(-.39,.39,.20),Vector3(-.28,1.21,.17),.033,IRON,METAL,10)
		for j in 4:band(-.4+.026*j,.201,.48+j*.15,.071,.048,IRON,METAL,9)
		box(.30,.845,.17,.37,.57,.045,Color("4f685f"),GLASS)
		var y:=.96 if result==0 else .25
		if result>=0:rod(Vector3(.14,y,.22),Vector3(.49,y+.14,.22),.016,IVORY,CLOTH,7)
		return finish()
