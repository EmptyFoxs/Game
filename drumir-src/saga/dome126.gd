extends RefCounted

const ID:=126
const REGION:=31
const BENCH:=504
const CELL:=505
const FIT:=253
const TITLES:=["Три пузыря","Десятый накопитель"]
const NOTE:=[
	"Запасной заряд поставили у перевязочной. В кладовой осталась пустая оболочка.",
	"Младкор подключил запасную оболочку к куполу. Под стеной проверяют границу укрытия."
]

static func bench(w,s,cmd:String):
	var bits:int=w.progress.get(BENCH,0)&3
	w.notice=""
	match cmd:
		"lanes126":bits|=1
		"reserve126":bits|=2
		"send126":
			if bits!=3:w.notice="Проверь оба листа рядом с куполом."
			else:
				s.signal_event("room",REGION,"cellar")
				w.install(s.g.locals)
				s.g.hud.queue_redraw()
				return
		_:return
	w.progress[BENCH]=bits
	s.g.save_game()
	s.g.hud.queue_redraw()

static func shell(f,s,a:Array,cmd:String):
	f.notice=""
	match cmd:
		"test126":a[1]=1
		"aid126","rim126":
			if a[1]==0:f.notice="Сначала проверь, остался ли заряд в оболочке."
			else:
				var mode:=int(cmd=="rim126")
				s.witness.history[CELL]=[REGION,"dungeon",mode]
				f.finish(s,s.g.locals,a)
				s.g.trail.speech.say(s.g.trail,NOTE[mode],"Младкор")
				return
		_:return
	f.work[FIT]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw_bench(w,h,s,o:Vector2):
	var m:=o+Vector2(329,0)
	var r=s.reader
	var bits:int=w.progress.get(BENCH,0)&3
	r._fit(h,TITLES[0],m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	var prior:String=s.echo(ID)
	if prior.is_empty():prior="На стенде осталось девять накопителей. Младкор просит выбрать, сколько куполов выдержат дорогу."
	r._paragraph(h,prior,o+Vector2(43,73),572,91)
	r._paragraph(h,"Два накопителя уходят на пуск. Один нужен уже на дороге." if bits&1 else "Ведомость пуска ещё закрыта.",o+Vector2(43,165),571,60)
	r._paragraph(h,"Три оставляют про запас на случай возврата раненых." if bits&2 else "Запас ещё не сверяли.",o+Vector2(43,228),571,60)
	w.button(h,m,"lanes126","Проверить ведомость",-145,302,267,bool(bits&1))
	w.button(h,m,"reserve126","Пересчитать запас",145,302,267,bool(bits&2))
	w.button(h,m,"send126","Доложить Младкору",0,383,417,bits==3)
	r._fit(h,w.notice,m.x,m.y+439,575,h.GOLD,h.BODY,18)

static func draw_shell(f,h,s,o:Vector2,a:Array):
	var m:=o+Vector2(329,0)
	var r=s.reader
	r._fit(h,TITLES[1],m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	r._paragraph(h,"В оболочке остался небольшой заряд. Его хватит на свет у перевязочной или на проверку купола под стеной.",o+Vector2(43,74),576,95)
	r._paragraph(h,"Внутреннее кольцо ещё проводит ток. Снаружи корпус цел." if a[1]>0 else "Проверь внутреннее кольцо.",o+Vector2(43,178),576,81)
	f.btn(h,m,0,1,"test126","Проверить заряд",291)
	f.btn(h,m,0,2,"aid126","Отдать перевязочной",372)
	f.btn(h,m,1,2,"rim126","Проверить купол",372)
	r._fit(h,f.notice,m.x,m.y+434,575,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func field_unit(cell:bool,mode:int)->Mesh:
		rng.seed=1260+int(cell)
		ashlar(Vector3(0.,.15,0.),Vector3(.59,.18,.38),.046,STONE_GREY,STONE)
		if cell:
			for x:float in [-.25,0.,.25]:band(x,.09,.50,.12,.36,IRON,METAL,10)
			if mode<0:stone(Vector3(0.,.88,.08),Vector3(.10,.15,.09),Color("6da394"),STONE,11)
			else:box(.19, .59,.26,.18,.14,.061,Color("758b7c") if mode else IVORY,CLOTH)
		else:
			for i in 9:
				var x:=-.39+.39*(i%3)
				var z:=-.27+.26*floori(i/3.)
				band(x,z,.47,.107,.27,BRASS,METAL,9)
			for x:float in [-.48,.48]:rod(Vector3(x,.35,.21),Vector3(x*.36,1.07,0.),.039,IRON,METAL,8)
		return finish()
