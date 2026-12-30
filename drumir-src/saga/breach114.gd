extends RefCounted

const ID:=114
const FIT:=228
const RECORD:=458
const SENSE:=[
	"Сажа легла полосой в сторону западного откоса. Стас просит сверить нижний паз.",
	"На кромке осталась крошка прозрачного стекла. Стас просит проверить верхнее кольцо."
]
const AFTER:=[
	"Нижний паз пуст, а сажа тянется к скобе. Стас отметил на снимке опору у пола.",
	"Верхнее кольцо удержало осколок. Стас зарисовал цепь и отметину на прозрачной створке."
]

static func side(s)->int:
	return s.witness.history.get(s.witness.Table113.ROOM,[0,"house",0])[2]

static func operate(f,s,a:Array,cmd:String):
	f.notice=""
	match cmd:
		"joint":a[1]=1
		"slot","ring":
			if a[1]>0:a[1]=2+int(cmd=="ring")
			else:f.notice="Осмотри срез между засовом и стеной."
		"sketch":
			if a[1]!=2+side(s):f.notice="Здесь Пробой не оставил следа. Сверь кромку."
			else:
				s.witness.history[RECORD]=[0,"dungeon",side(s)]
				f.finish(s,s.g.locals,a)
				s.g.trail.speech.say(s.g.trail,AFTER[side(s)],"Стас")
				return
		_:return
	f.work[FIT]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(f,h,s,o:Vector2,a:Array):
	var m:=o+Vector2(329,0)
	var r=s.reader
	r._fit(h,"След Пробоя",m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Сравни следы на аварийном затворе. По сорванной петле Стас восстановит направление Пробоя.",o+Vector2(43,77),575,94)
	r._paragraph(h,SENSE[side(s)] if a[1]>0 else "Срез ещё не осмотрен.",o+Vector2(43,180),575,89)
	f.btn(h,m,0,3,"joint","Осмотреть срез",290)
	f.btn(h,m,1,3,"slot","Нижний паз",290)
	f.btn(h,m,2,3,"ring","Верхнее кольцо",290)
	f.btn(h,m,0,1,"sketch","Снять зарисовку",372)
	r._fit(h,f.notice,m.x,m.y+436,582,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func gate(mode:int,imprint:bool)->Mesh:
		rng.seed=1142
		ashlar(Vector3(0.,.18,0.),Vector3(.73,.21,.42),.043,STONE_GREY,STONE)
		for x:float in [-.51,.51]:
			ashlar(Vector3(x,.729,0.),Vector3(.13,.64,.14),.027,STONE_GREY,STONE)
		rod(Vector3(-.64,1.41,.05),Vector3(.63,1.38,.037),.084,IRON,METAL,14)
		for j in 4:
			var x:=-.44+.25*j
			rod(Vector3(x,.383,.085),Vector3(x-.17*j/4.,1.32,.057),.045,IRON,METAL,12)
		band(.29,.133,.96,.128,.101,BRASS,METAL,14)
		if imprint:
			var y:=.42 if mode==0 else 1.16
			box(-.19,y,.15,.30,.04,.30,IVORY,CLOTH)
			for i in 3:box(-.22,y+.032,.07+i*.07,.14,.012,.02,SOOT,CLOTH)
		return finish()
