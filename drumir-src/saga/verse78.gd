extends RefCounted

const ID:=78
const REGION:=13
const TITLE:="Камень со считалкой"
const HINT:="У камня на площади Арха найди начало детской считалки и послушай, как откликаются копья."
const AFTER:=[
	"Копья легли поперёк трещины. По древкам гномы вынесли кладку. На камне осталась детская рукавица.",
	"Копья опустились вдоль стены. Дозор прошёл под их прикрытием. На древке завязана полоса ткани от ширмы."
]
const TITLES:=["Мост из копий","Коридор дозора"]

# Partial lines are independent of the chest and the main quest. Completed
# routes retain the spoken ending, even if the player changes books.
var marks:=0
var ending:=-1

func live(s)->bool:
	return s.current()==ID and s.active and s.oath and not s.tracing and not s.receipt and s.promise(ID)==1 and not s.ready()

func read_save(s,cfg):
	var saved=cfg.get_value("saga","verse78",0)
	marks=0
	ending=-1
	if not saved is int or s.promise(ID)!=1:return
	if s.used_paths.get(ID)==1 or (s.current()==ID and s.oath and s.oath_count==1):
		# A completed promise earned before the verse existed remains payable.
		if saved in [4,5]:ending=saved-4
	elif s.current()==ID and not s.receipt and saved in [1,2,3]:marks=saved

func write(cfg):
	cfg.set_value("saga","verse78",4+ending if ending>=0 else marks)

func act(a,s,cmd:String):
	a.problem=""
	match cmd:
		"chalk":marks|=1
		"echo":marks|=2
		"rise":a.problem="Наконечники поднялись. Вспомни, кого ты выводишь."
		"bridge","guard":
			if marks!=3:
				a.problem="Нужны обе строки. Сверь узор с отзвуком."
			else:
				ending=int(cmd=="guard")
				marks=0
				s.signal_event("landmark",REGION,"")
				a.decorate(s.g.locals)
				s.g.trail.speech.say(s.g.trail,AFTER[ending],"Лаит")
		_:return
	s.g.save_game()
	s.g.hud.queue_redraw()

func draw(a,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var r=s.reader
	r._fit(h,TITLE,m.x,m.y+47,575,h.GOLD,h.TITLE,32)
	r._fit(h,"Раз, два, три… Копьё, усни!" if marks&1 else "Край надписи под слоем пыли.",m.x,m.y+100,572,h.IVORY,h.BODY,24)
	r._fit(h,"Для гномов — мост. Для дозора — щит." if marks&2 else "В камне перекликаются два детских голоса.",m.x,m.y+143,572,h.IVORY,h.BODY,22)
	a.button(h,m,"chalk","Смахнуть пыль",-150,207,284,bool(marks&1))
	a.button(h,m,"echo","Слушать эхо",150,207,284,bool(marks&2))
	r._fit(h,"Последнее слово определит путь к кладке",m.x,m.y+286,578,h.GOLD,h.BODY,22)
	a.button(h,m,"bridge","Мост",-197,349,178)
	a.button(h,m,"rise","Ввысь",0,349,178)
	a.button(h,m,"guard","Щит",197,349,178)
	r._fit(h,a.problem,m.x,m.y+429,580,h.GOLD,h.BODY,20)

class Art extends "res://wild/places/atelier.gd":
	func spears(outcome:int)->Mesh:
		rng.seed=78
		box(0,.17,0,1.32,.34,.51,STONE_GREY)
		box(0,.64,0,.67,.73,.21,DARK)
		for j in 3:box(-.18+.18*j,.67,.12,.059,.23+.04*j,.035,IVORY)
		for d:float in S:
			var base:=Vector3(d*.51,.27,.19)
			var tip:=Vector3(d*.52,1.55,.19)
			if outcome==0:
				base=Vector3(-.65,.43+.09*d,.22)
				tip=Vector3(.65,.43+.09*d,.22)
			elif outcome==1:
				tip=Vector3(d*.73,.69,1.1)
			rod(base,tip,.041,OAK,WOOD,8)
			rod(tip,tip+.21*(tip-base).normalized(),.094,BRASS,METAL,8,.003)
		if outcome==1:flag(0,1.17,.15,.58,.61,ROSE)
		return finish()
