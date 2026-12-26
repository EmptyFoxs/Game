extends RefCounted

const SEA=Color("8ae7d6")
const FROST=Color("94cfea")
const DARK=Color("0b1924")
const DIM=Color("5a7786")
var h
var p
var origin:Vector2
var high:=-1

func draw(t,hud,board,center:Vector2,highlight:int):
	h=hud
	p=board
	origin=center
	high=highlight
	t.g.wild.atlas._two_lines(h,p.GUIDE[p.mode],origin-Vector2(0,165),922.,23,h.IVORY)
	match p.mode:
		"gears":_gears()
		"pipes","trap","seal":_squares()
		"question":_questions(t)
		"forge":_forge()
		"bridge":_bridge()
		"signal":_signal()
	if p.tip!="":
		t.g.wild.atlas._fit(h,p.tip,origin+Vector2(0,184),884.,21,h.GOLD)
	else:
		h.words("Ходов   ·   "+str(p.moves),origin+Vector2(0,184),17,FROST)
	h.button("voy_back","Отойти",origin+Vector2(-285,251),258,false,65)
	h.button("voy_reset","Сначала",origin+Vector2(0,251),258,false,65)
	h.button("voy_hint","Подсказка",origin+Vector2(285,251),258,false,65)
	h=null
	p=null

func _id(index:int)->String:
	return "voy_key_"+str(p.version)+"_"+str(index)

func _buttons():
	for i in p.choices.size():
		h.button(_id(i),p.choices[i],origin+Vector2((i-1)*264.,115),250.,high==i,65)

func _gears():
	for i in 3:
		var c:=origin+Vector2((i-1)*202,-25)
		var color:Color=SEA if p.values[i]==0 else h.GOLD
		h.draw_circle(c,79,DARK)
		for n in 20:
			var dir:=Vector2.from_angle(TAU*n/20.)
			h.draw_line(c+dir*77.,c+dir*87.,color,12.,true)
		h.draw_circle(c,77,color,false,6.,true)
		h.draw_circle(c,55,Color(color,.5),false,2.,true)
		var arrow:=Vector2.UP.rotated(p.values[i]*PI*.5)
		h.draw_line(c,c+arrow*54.,color,9.,true)
		h.gem(c+arrow*57.,12.,color)
		h.gem(c,15,h.BRASS)
		if i==high:h.draw_circle(c,95.,SEA,false,4.,true)
	_buttons()

func _questions(t):
	t.g.wild.atlas._two_lines(h,p.prompt,origin-Vector2(0,85),892.,24,h.GOLD)
	for i in 3:
		h.button(_id(i),p.choices[i],origin+Vector2(0,-3+64*i),728,high==i,56)

func _squares():
	var trapped:bool=p.mode=="trap"
	var pipe:bool=p.mode=="pipes"
	if trapped:h.words(p.prompt,origin-Vector2(0,110),19,FROST)
	var size:=72. if trapped else 82.
	for i in 9:
		var c:=origin+Vector2((i%3-1)*size,(i/3-1)*size+(36 if trapped else 15))
		var r:=Rect2(c-Vector2.ONE*(size-4)*.5,Vector2.ONE*(size-4))
		var on:bool=(i in p.values) if trapped else not pipe and (p.values[0]&(1<<i))!=0
		var ok:bool=(i in [0,2,6,8]) if trapped else not pipe or i in p.pattern
		var tone:Color=SEA if on else h.BRASS if ok else DIM
		h.draw_colored_polygon(h.bevel(r,8),Color("1b423f") if on else DARK)
		h.rim(r,8,tone,tone)
		if ok:h.zones[_id(i)]=r
		if high==i:h.draw_rect(r.grow(2.),h.HIGHLIGHT,false,4.)
		if pipe:
			for j in 4:
				if p.values[i]&(1<<j):
					var q:Vector2=c+p.DIRECTIONS[j]*size*.5
					h.draw_line(c,q,DIM,20.,true)
					h.draw_line(c,q,FROST,8.,true)
			if i in p.pattern:h.draw_circle(c,11.,FROST,true,-1,true)
			if i in [0,8]:
				var d:=-1 if i==0 else 1
				h.draw_line(c+Vector2(d*40,0),c+Vector2(d*64,0),SEA,6.,true)
				h.words("Вход" if i==0 else "Выход",c+Vector2(d*120,0),22,SEA)
		elif trapped:
			if i==4:h.gem(c,13,h.BRASS)
			else:h.words(("Снято" if on else "?") if ok else str(p.pattern[i]),c,16 if on else 27,SEA if on else h.IVORY)
		else:
			h.gem(c,20,tone)
			h.gem(c,10,h.IVORY if on else DARK)

func _forge():
	var target:int=p.targets[p.values[1]]
	h.words("Удар  %d / 3      ·      Жар  %d      ·      Нужно  %d"%[1+p.values[1],p.values[0],target],origin-Vector2(0,77),23,h.IVORY)
	for k in 9:
		var c:=origin+Vector2((k-4)*72.,0)
		var rect:=Rect2(c-Vector2(31,28),Vector2(62,56))
		h.draw_colored_polygon(h.bevel(rect,6),Color("7b3128").lerp(Color("d99131"),k/8.) if k<=p.values[0] else DARK)
		if k==target:h.rim(rect.grow(3),8,h.GOLD,h.GOLD)
		h.words(str(k),c,25,h.IVORY)
	_buttons()

func _signal():
	for j in p.pattern.size():
		var at:=origin+Vector2((j-(p.pattern.size()-1)*.5)*137,-12)
		var tint:Color=SEA if j<p.values.size() else h.GOLD
		var key:int=p.pattern[j]
		if key==1:h.gem(at,28,tint)
		else:
			h.draw_circle(at,24,tint,true,-1,true)
			if key==2:h.draw_circle(at+Vector2(9,-5),20,DARK,true,-1,true)
		h.words(p.SIGNAL[key],at+Vector2(0,49),18,tint)
	_buttons()

func _bridge():
	for j in 5:
		for k in 5:
			var at:=origin+Vector2((k-2)*90.,(2-j)*54.+9.)
			var traversable:bool=k==2 if j==0 else (p.pattern[j-1]&(1<<k))!=0
			var crossed:bool=j<p.values.size() and p.values[j]==k
			var rect:=Rect2(at-Vector2(40,24),Vector2(80,48))
			if traversable:
				h.draw_colored_polygon(h.bevel(rect,6),Color("27695f") if crossed else Color("314857"))
				h.rim(rect,6,SEA if crossed else DIM,h.BRASS)
			else:
				for i in [-1,1]:h.draw_line(at+Vector2(-16,i*3),at+Vector2(16,i*3),DIM,2.)
			if j==p.values.size():
				if k==high:h.draw_rect(rect,h.HIGHLIGHT,false,3.)
				h.zones[_id(k)]=rect.grow(2)
			if crossed:h.gem(at,13 if j==p.values.size()-1 else 7,h.GOLD)
	h.words("Финиш",origin+Vector2(-317,-99),21,SEA)
	h.words("Старт",origin+Vector2(-317,117),21,h.GOLD)
	h.button(_id(5),"Отступить",origin+Vector2(353,45),200.,high==5,62)
