extends RefCounted
const JADE=Color("99e1d5")
const PAPER=Color("d2bb8f")
const FAINT=Color("afc1bc")
const CLAY=Color("b56844")
const INK=Color("503227")
const QUESTIONS=[["Кто расписался?","Позвать Мела"],["А где девочка?","Вскрыть письмо"],["Кто писал первым?","Спросить писца"],["Зачем тебе имя?","Попросить совета"]]
const KNOT=[Vector2(-18,17),Vector2(-9,-1),Vector2(6,-13),Vector2(14,-7),Vector2(7,11),Vector2(-5,8),Vector2(-4,4),Vector2(17,1),Vector2(9,24),Vector2(1,31),Vector2(-5,29),Vector2(8,17),Vector2(31,3)]
const FISH=[Vector2(-29,0),Vector2(-18,-8),Vector2(-3,-10),Vector2(8,-6),Vector2(24,7),Vector2(24,-7),Vector2(8,6),Vector2(-3,10),Vector2(-18,8),Vector2(-29,0)]
const BOAT=[Vector2(-66,12),Vector2(57,10),Vector2(42,23),Vector2(-47,24),Vector2(-66,12),Vector2(-10,8),Vector2(-8,-42),Vector2(31,4),Vector2(-34,5),Vector2(-10,-35)]
func path(h,pos:Vector2,vertices:Array,col:Color,n:=2.,scale:=1.):
	var pts:=PackedVector2Array()
	for p in vertices:pts.append(pos+p*scale)
	h.draw_polyline(pts,col,n,true)

func words(t,h,msg:String,p:Vector2,width:float,size:int,col:Color):
	t.g.wild.atlas._fit(h,msg,p,width,size,col)

func note(h,pos:Vector2,text:String,clr:=INK):
	h.words(text,pos,20,clr,h.TITLE)

func stamp(h,p:Vector2,color:Color,r:float):
	h.draw_circle(p,r,color,false,3.,true)
	h.draw_circle(p,r*.8,color,false,1.3,true)
	for j in 12:
		var u:=Vector2.RIGHT.rotated(j*PI/6.)
		h.draw_line(p+u*r*.8,p+u*r*.95,color,1.65,true)
	var outline=[Vector2(-.54,-.12),Vector2(0,-.53),Vector2(.56,-.08),Vector2(.37,-.16),Vector2(.37,.39),Vector2(-.33,.39),Vector2(-.33,-.21)]
	path(h,p,outline,color,2.5,r)
	h.draw_line(p+r*Vector2(.25,-.33),p+r*Vector2(.25,-.54),color,3.,true)
	h.draw_line(p+r*Vector2(0,.39),p,color,r*.19,true)

func _leaf(h,p:Vector2,w:float,x:float):
	var box:=Rect2(p-Vector2(w*.5,85),Vector2(w,170))
	h.draw_colored_polygon(h.bevel(box,8),PAPER)
	h.draw_texture_rect(h.leather,box.grow(-3.),true,Color(.4,.32,.22,.23))
	h.rim(box.grow(-7),5,Color("98784d"),Color("b19a72"))
	for j in 8:
		var v:=p+Vector2(-w*.5+17.,float(j-4)*15.)
		h.draw_line(v,v+Vector2((w-52)*(.85+.14*sin(float(j)*14.2+x)),0),Color(INK,.22),1.4,true)

func _lamp(h,p:Vector2,l):
	var x:float=l.fragment*13.
	# Both hands used the same curled Cyrillic д, at different scales.
	_leaf(h,p+Vector2(-95,0),181.,0.)
	_leaf(h,p+Vector2(91,x-13),181.,4.)
	var seal:=Color(INK,.08+.88*l.contrast(1) if (l.found&1)==0 else 1.)
	var boat:=Color(Color("314951"),.07+.85*l.contrast(2) if (l.found&2)==0 else 1.)
	var palm:=Color(INK,.055+.93*l.contrast(4) if (l.found&4)==0 else 1.)
	stamp(h,p+Vector2(113,x+4),seal,37.)
	path(h,p+Vector2(-86,21),BOAT,boat,2.4)
	path(h,p+Vector2(-129,-58),KNOT,boat,2.3,.76)
	path(h,p+Vector2(119,-59+x),KNOT,palm,2.7,1.03)
	var a:=p+Vector2(36,x-4)
	h.draw_circle(a,18,palm,true,-1,true)
	for j in 5:
		var axis:=Vector2.UP.rotated(-1.22+.47*j)
		var len:float=[26,35,41,38,33][j]
		h.draw_line(a+axis*14.,a+axis*len,palm,6.5,true)
		h.draw_circle(a+axis*len,3.25,palm)
	for j in 12:
		var dir:=Vector2.UP.rotated(TAU*j/12.)
		var at:=p+dir*Vector2(232,133)
		h.draw_circle(at,19,Color("392f27") if l.slot==j else Color("19242a"))
		h.draw_circle(at,18,h.HIGHLIGHT if l.slot==j else h.BRASS,false,1.5,true)
		h.words(str(j if j else 12),at,17,h.IVORY)
	var light:Vector2=p+l.direction()*Vector2(232,133)
	for j in 8:h.draw_circle(light,26+j*6,Color(1.,.62,.12,.035))
	var side:Vector2=l.direction().orthogonal()*(110. if l.raised else 52.)
	h.draw_colored_polygon(PackedVector2Array([light,p+side,p-side]),Color(1.,.76,.36,.135))

func _coins(h,p:Vector2,n:int):
	var a:=p+Vector2(-102,-17)
	var b:=p+Vector2(103,-17)
	for j in 5:h.draw_circle(a+Vector2(0,4-j),81.,Color("52616c"))
	h.draw_circle(a,81.,Color("c7cdca"))
	h.draw_circle(b,85,CLAY)
	h.draw_circle(b,80,Color("743c28"),false,2.,true)
	if n>=1:stamp(h,b,Color("6e3620"),66.)
	if n<2:stamp(h,a,Color("3b5869"),68.)
	else:
		h.draw_circle(a,70,Color("667b82"),false,2.,true)
		path(h,a,FISH,Color("465562"),4.,1.5)
		h.draw_circle(a+Vector2(59,13),6,Color("1c252d"))
		h.draw_circle(a+Vector2(58,12),6,h.IVORY,false,1.8,true)
	for j in 28:
		var axis:=Vector2.RIGHT.rotated(j*PI/14.)
		h.draw_line(a+axis*73,a+axis*79,Color("5e707d"),2.,true)
	if n==3:
		h.draw_line(b+Vector2(61,13),b+Vector2(29,35),Color("341c17"),4.,true)
		h.draw_circle(b+Vector2(61,13),6,Color("341c17"))
	h.words("Серебро",a+Vector2(0,120),21,h.IVORY)
	h.words("Глина",b+Vector2(0,120),21,h.IVORY)

func _crown(h,p:Vector2,ink):
	for j in range(-2,3):
		var a:=p+Vector2(j*76,-23)
		var line:=PackedVector2Array([a+Vector2(-44,32),a+Vector2(0,-81),a+Vector2(44,32)])
		h.draw_colored_polygon(line,Color("be8647"))
		h.gem(a+Vector2(0,-28),13,Color("6e251e"))
		h.gem(a+Vector2(0,-28),8,JADE)
		h.draw_circle(a+Vector2(0,-81),7.,Color("f0c672"))
	h.grad(Rect2(p-Vector2(196,22),Vector2(392,91)),Color("745033"),Color("d5ac68"),true)
	h.draw_rect(Rect2(p-Vector2(196,21),Vector2(392,89)),h.HIGHLIGHT,false,2.,true)
	note(h,p+Vector2(0,38),"ПАВШИЕ")
	for j in 16:
		var at:=p+Vector2(-42+5*j,48)
		h.draw_line(at,at+Vector2(9,-22),Color("e9ce9d"),1.4,true)
	note(h,p+Vector2(0,5),"ЖИВЫЕ",Color("fce5bb"))
	h.words("Петля в слове «живые» разомкнута.",p+Vector2(0,104),21,JADE)

func _mirror(t,h,p:Vector2,ink):
	var watch:int=t.living.ending(t)
	if watch==0:
		h.draw_circle(p,98.,Color("8b6338"))
		h.draw_circle(p,89.,Color("4b6366"))
		for j in 8:
			var v:=Vector2.UP.rotated(j*PI*.25)
			h.words(str(j),p+v*119,21,JADE if j!=3 else h.HIGHLIGHT)
		h.draw_line(p,p+Vector2.UP.rotated(ink.mirror*PI*.25)*100,h.HIGHLIGHT,6,true)
		h.gem(p,15,h.GOLD)
	else:
		_leaf(h,p,375,0.)
		h.words(t.g.build.hero_name,p+Vector2(0,-50),26,INK,h.TITLE)
		h.draw_rect(Rect2(p+Vector2(-135,-9),Vector2(270,19)),h.INK)
		var symbols:=[Vector2(-55,0),Vector2(0,0),Vector2(55,0)]
		if watch==2:
			for i in 3:h.gem(p+symbols[i],6,JADE if ink.mirror>i else h.BRASS)
		for j in 5:path(h,p+Vector2(-107+j*52,48),FISH,Color(INK,.6),1.8,.75)

func key(h,k:String,s:String,at:Vector2,w:float,gold:=false):
	h.button("ink24_"+k,s,at,w,gold,57)

func _controls(t,h,ink,p:Vector2):
	if ink.solved(ink.chapter):
		if ink.archive:
			key(h,"record","В книгу решений",p+Vector2(0,57),420,true)
			return
		for j in 2:
			var q:Array=t.Story.JOURNEYS[ink.chapter].answers[j]
			var spot:=p+Vector2((j*2-1)*134,55)
			key(h,"b" if j else "a",q[0],spot,258)
			words(t,h,t.LABEL[q[1]],spot+Vector2(0,55),246,18,JADE)
		return
	match ink.chapter:
		12:
			for j in 3:
				key(h,["left","up","right"][j],["−1 час","Набок" if ink.lamp.raised else "Поднять","+1 час"][j],p+Vector2((j-1)*181,0),171)
				key(h,["pull","find","push"][j],["Сдвиг −","Проявить","Сдвиг +"][j],p+Vector2((j-1)*181,71),171,j==1)
			var unlocked:Array=ink.lamp.options()
			for choice in unlocked:
				var x:float=181.*(choice-1.-(unlocked.size()-1)*.5)
				key(h,["","mel","hall","copy"][choice],["","Отдать Мелу","На площадь","Снять копию"][choice],p+Vector2(x,142),171)
		13:
			for j in 3:key(h,["wax","turn","edge"][j],["Оттиснуть","Перевернуть","Ребром"][j],p+Vector2((j-1)*181,55),171)
		14:
			for j in 3:key(h,["nib","heel","knife"][j],["Остриём","Колпачком","Ножом"][j],p+Vector2((j-1)*181,55),171)
		15:
			match t.living.ending(t):
				-1:key(h,"lift","Поднять лист",p+Vector2(0,55),322,true)
				0:
					for j in 3:key(h,["left","beam","right"][j],["Влево","Поймать луч","Вправо"][j],p+Vector2((j-1)*181,55),171)
				1:
					key(h,"reed","Писец",p+Vector2(-137,55),254)
					key(h,"porter","Двое справа",p+Vector2(137,55),254)
				2:
					key(h,"tap","Короткий",p+Vector2(-137,55),254)
					key(h,"beat","Долгий",p+Vector2(137,55),254)

func _file(t,h,ink,c:Vector2):
	h.words("Восьмая строка",c+Vector2(0,-265),44,h.HIGHLIGHT,h.TITLE)
	words(t,h,ink.post(t),c+Vector2(0,-213),1040,21,JADE)
	for j in 4:
		var at:=c+Vector2(-369,-142+j*97)
		var ready:bool=ink.can_return(t,j+12)
		if ready:key(h,str(12+j),ink.NAMES[j],at,307)
		else:h.words("Глава %d"%(j+13),at,24,FAINT)
		var state:String=ink.result(t,j+12) if ready else "Найди свидетеля в Тронных залах"
		words(t,h,state,at+Vector2(535,0),706,21,h.IVORY)
		h.draw_line(at+Vector2(-147,46),at+Vector2(888,46),Color("41414a"))
	h.words("К свидетельствам пройденных глав можно вернуться без повторной награды.",c+Vector2(0,222),18,FAINT)
	h.button("trail_back","Назад",c+Vector2(0,278),248,false,56)

func draw(t,h,ink):
	var c:Vector2=(h.size*.5).round()
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("040912db"))
	t.journal._frame(h,Rect2(c-Vector2(590,330),Vector2(1180,660)))
	if t.g.page==ink.FILE:
		_file(t,h,ink,c)
		return
	var j:int=ink.chapter-12
	var at:=c+Vector2(-288,-32)
	h.words("ТРОННЫЕ ЗАЛЫ    ·    %02d"%(ink.chapter+1),c+Vector2(-288,-275),18,h.GOLD)
	h.words(ink.NAMES[j],c+Vector2(-288,-220),40,h.HIGHLIGHT,h.TITLE)
	h.draw_line(c+Vector2(0,-295),c+Vector2(0,211),Color("564637"))
	match j:
		0:_lamp(h,at,ink.lamp)
		1:_coins(h,at,ink.coin)
		2:_crown(h,at,ink)
		3:_mirror(t,h,at,ink)
	var solved:bool=ink.solved(ink.chapter)
	var condition:String=ink.result(t,ink.chapter) if solved else ink.hint(t)
	if j==0:
		var l=ink.lamp
		condition=ink.OWNER[l.custody] if solved else "%s    ·    Сдвиг %+d    ·    Следы %d/3"%["Сверху" if l.raised else "Сбоку",l.fragment,int(bool(l.found&1))+int(bool(l.found&2))+int(bool(l.found&4))]
	words(t,h,condition,c+Vector2(-288,167),526,20,JADE)
	if j==0 and not solved:words(t,h,ink.hint(t),c+Vector2(-288,202),520,19,FAINT)
	var right:=c+Vector2(285,0)
	h.words(ink.speaker,right+Vector2(0,-275),31,JADE,h.TITLE)
	var rows:Array=t.cinema.wrap_text(h,ink.line,516.)
	var start:float=-193.-15.*(rows.size()-1)
	for n in rows.size():words(t,h,rows[n],right+Vector2(0,start+32*n),530,22,h.IVORY)
	for q in 2:
		var label:String=QUESTIONS[j][q]
		if j==0 and q==1 and not t.company.has(1):label="Спросить смотрителя"
		key(h,"ask" if q==0 else "reply",label,right+Vector2(-135+270*q,-83),257)
	_controls(t,h,ink,right+Vector2(0,17))
	if solved:words(t,h,"Решение осталось в книге" if ink.archive else "Выбор пути сохранится сразу",right+Vector2(0,175),512,20,h.GOLD)
	else:
		if j==0 and not ink.lamp.options().is_empty():words(t,h,"Отдашь Мелу — вдова лишится места.",right+Vector2(0,211),512,18,h.GOLD)
		elif j==0:words(t,h,"Натри углём кнопкой «Проявить». Вдова подскажет.",right+Vector2(0,149),512,18,h.GOLD)
	h.draw_line(c+Vector2(-530,232),c+Vector2(530,232),Color("544739"))
	h.button("trail_back","Назад" if ink.archive else "Отойти",c+Vector2(-375,276),218,false,56)
	h.words("Доверие Мела    %d / 4"%t.company.trust(t,1),c+Vector2(0,276),20,JADE)
	if not ink.archive:h.button("film23_replay","Сцена",c+Vector2(375,276),218,false,56)
