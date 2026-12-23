extends "res://domain/panel.gd"

const BOOK=preload("res://saga/volumes.gd")
const INKS=["f8cc82","80d8dd","aacb91","f39678","ceaff3","86bdf3"]
const ACTIONS=["atlas15_story","exp15","ret15_open","realm15","rel15_open","elem15"]
const HEADS=["Сага","Экспедиции","Спутники","Кланы и дороги","Живое оружие","Стихии"]
const DETAILS=["","Драконица и разлом времени","Гумунгус и отряд нежити","Караваны, замки и разведка","Души, комплекты и пробуждение","Реакции, ловушки и приёмы"]

func is_menu(page:String)->bool:
	return page=="atlas15" or page.begins_with("exp15") or page.begins_with("realm15") or page.begins_with("ret15") or page.begins_with("rel15") or page.begins_with("elem15")

func seal(h,p:Vector2,i:int,c:Color):
	h.draw_circle(p,46,c.darkened(.85))
	h.draw_arc(p,46,0,TAU,64,Color(c,.6),1.6,true)
	h.draw_arc(p,40,.32,PI-.32,25,c.darkened(.42),1.4,true)
	h.draw_arc(p,40,PI+.32,TAU-.32,25,c.darkened(.42),1.4,true)
	for s in [-1,1]:h.gem(p+Vector2(s*40,0),3,c)
	match i:
		0:
			for s in [-1,1]:
				var q=PackedVector2Array([p+Vector2(0,-13),p+Vector2(s*12,-18),p+Vector2(s*24,-18),p+Vector2(s*24,13),p+Vector2(s*12,13),p+Vector2(0,19),p+Vector2(0,-13)])
				h.draw_colored_polygon(q,Color(c,.18))
				h.draw_polyline(q,c,2.3,true)
				for k in 3:h.draw_line(p+Vector2(s*6,k*6-7),p+Vector2(s*18,k*6-10),c,1.8,true)
		1:
			for s in [-1,1]:
				var v:=PackedVector2Array()
				for a in [Vector2(0,4),Vector2(11,-13),Vector2(29,-20),Vector2(20,-4),Vector2(16,12),Vector2(8,6),Vector2(0,18),Vector2(0,4)]:
					v.append(p+Vector2(a.x*s,a.y))
				h.draw_colored_polygon(v,Color(c,.23))
				h.draw_polyline(v,c,2.4,true)
				h.draw_line(v[1],v[4],c,2.,true)
				h.draw_line(v[1],v[5],c,2.,true)
			h.gem(p+Vector2.UP*12,5.5,c)
		2:
			for a in [Vector2(-18,-6),Vector2(-7,-17),Vector2(7,-17),Vector2(18,-6)]:h.draw_circle(p+a,5.,c,true,-1,true)
			h.draw_circle(p+Vector2(0,7),11,c)
			for s in [-1,1]:h.draw_circle(p+Vector2(s*9,13),7,c)
		3:
			for s in [-1,0,1]:
				var q=p+Vector2(17*s,18)
				var y:int=36 if s==0 else 25
				h.draw_rect(Rect2(q-Vector2(7,y),Vector2(14,y)),c)
				for k in [-1,1]:h.draw_rect(Rect2(q+Vector2(k*5-2,-y-5),Vector2(4,6)),c)
				h.draw_line(q+Vector2(0,-y+6),q+Vector2(0,-y+14),INSET,3.)
			h.draw_circle(p+Vector2(0,12),5.,INSET)
			h.draw_rect(Rect2(p+Vector2(-5,12),Vector2(10,8)),INSET)
		4:
			for s in [-1,1]:
				var u=Vector2(s,-1).normalized()
				h.draw_line(p-u*27,p+u*19,c,4.5,true)
				h.draw_line(p-u*15+u.orthogonal()*10,p-u*15-u.orthogonal()*10,c,3.,true)
				h.gem(p+u*19,6.,c)
			h.gem(p+Vector2.UP*23,4.,c)
		5:
			for k in 3:
				var q=p+Vector2.UP.rotated(k*TAU/3)*13
				h.draw_arc(q,14,0,TAU,32,c,2.4,true)
			h.gem(p,5,c)

func draw(h,_unused=null):
	var g=h.game
	var saga=g.saga
	var o:Vector2=((h.size-Vector2(1216,676))*.5).round()
	h.grad(Rect2(Vector2.ZERO,h.size),Color("10272cfb"),Color("070e17fd"))
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	h.words("Хроники Друмира",o+Vector2(4,45),53,h.IVORY,h.TITLE,0.)
	var current:int=saga.current()
	var book:int=saga.book(current)
	_fit(h,"Том "+BOOK.ROMAN[book]+"    /    "+BOOK.TITLES[book],o.x+1208,o.y+44,595,h.GOLD,h.BODY,24,1.)
	for i in 6:
		var rect:=Rect2(o+Vector2((i%2)*616,101+int(i/2)*166),Vector2(598,146))
		var c:=Color(INKS[i])
		h.zones[ACTIONS[i]]=rect
		_box(h,rect,c)
		var p:=rect.get_center()
		if rect.has_point(h.hover) and not h.touch:h.rim(rect,10,c,c.darkened(.3))
		seal(h,p+Vector2(-222,0),i,c)
		var detail:String=DETAILS[i] if i else ("Девять томов пройдены" if saga.finished() else BOOK.CHAPTERS[current][0])
		_fit(h,HEADS[i] if i else ("Сага   ·   %d / 270"%saga.answers.size()),p.x-151,p.y-21,389,h.IVORY,h.TITLE,35,0.)
		_fit(h,detail,p.x-151,p.y+23,390,c,h.BODY,21,0.)
		h.words("›",p+Vector2(258,-3),43,c)
	for i in 9:
		var b:=Rect2(o+Vector2(7+i*102,644),Vector2(94,5))
		if i>book:
			h.draw_rect(b,Color("384047"))
			continue
		h.zones["atlas15_volume_"+str(i)]=Rect2(b.position-Vector2(0,49),Vector2(94,62))
		var c:=Color(BOOK.COLORS[i])
		h.draw_rect(b,c.darkened(.72))
		h.draw_rect(Rect2(b.position,Vector2(b.size.x*saga.completed(i)/30.,5)),c)
		h.words(BOOK.ROMAN[i],b.get_center()+Vector2.UP*22,20,c if book==i else Color("d4d0be"))
	h.button("atlas15_back","Назад",o+Vector2(1094,628),234,false,63)
