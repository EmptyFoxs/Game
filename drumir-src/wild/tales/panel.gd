extends RefCounted

const MIST=Color("acd5d3")
const DULL=Color("b6b2a7")
const SALT=Color("4a908d")
const LIGHT=Color("ffe7b6")
const BACK=Color("061016")

func _lines(s:String,font:Font,width:float,px:int)->Array:
	var lines:=[]
	for p in s.split("\n",true):
		var line:=""
		for word in p.split(" ",false):
			var trial:=word if line.is_empty() else line+" "+word
			if not line.is_empty() and font.get_string_size(trial,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width:
				lines.append(line)
				line=word
			else:line=trial
		lines.append(line)
	return lines

func _fit(h,s:String,x:float,y:float,width:float,col:Color,font:Font,px:int,align:=.5):
	while px>14 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width:px-=1
	h.words(s,Vector2(x,y),px,col,font,align)

func _paragraph(h,text:String,p:Vector2,width:float,height:float):
	var px:=26
	var lines:=_lines(text,h.BODY,width,px)
	while px>16 and float(lines.size())*px*1.35>height:
		px-=1
		lines=_lines(text,h.BODY,width,px)
	var y:=p.y
	for line in lines:
		if line!="":
			h.words(line,Vector2(p.x,y+px*.5),px,h.IVORY,h.BODY,0.)
			y+=px*1.35
		else:y+=px*.65

func _bar(h,p:Vector2,width:float):
	h.draw_line(p,p+Vector2.RIGHT*width,h.BRASS,1.)
	h.gem(p,4,h.GOLD)
	h.gem(p+Vector2.RIGHT*width,4,h.GOLD)

func _sluice(h,t,p:Vector2,width:float):
	for i in 2:
		var count:int=3 if i==0 else 5
		var amount:int=t.vessels[i]
		var y:float=p.y+float(i)*44.
		var x:float=p.x+151.
		var step:float=(width-180.)/5.
		h.words("Малый" if i==0 else "Большой",Vector2(p.x,y),21,h.GOLD,h.BODY,0)
		for j in count:
			var box:=Rect2(x+step*j,y-13.,step-5,26.)
			h.draw_rect(box,SALT if j<amount else BACK)
			h.draw_rect(box,h.HIGHLIGHT if i==1 and j==3 else MIST,false,2.)
		h.words(str(amount),Vector2(p.x+width,y),22,MIST,h.BODY,1.)

func _forge(h,t,p:Vector2,width:float):
	var table:=Rect2(p,Vector2(width,28.))
	h.draw_rect(table,BACK)
	h.draw_rect(Rect2(p+Vector2(width*.34,0),Vector2(width*.32,28)),Color("bd8435"))
	h.draw_rect(table,h.BRASS,false,2.)
	var x:float=p.x+width*t.beat()
	h.draw_line(Vector2(x,p.y-4),Vector2(x,p.y+32),MIST,5.,true)
	h.gem(Vector2(x,p.y+14),8,h.IVORY)
	for i in 3:
		h.gem(Vector2(p.x+width*.5+float(i-1)*37.,p.y+63),10.,h.GOLD if i<t.strikes else DULL)
		if i>=t.strikes:h.gem(Vector2(p.x+width*.5+float(i-1)*37.,p.y+63),7.,BACK)

func _dials(h,t,p:Vector2,width:float):
	for k in 2:
		var step:int=t.voyage.wheels[k]
		var at:=p+Vector2(width*(.25+.5*k),0)
		var ink:Color=LIGHT if k==0 else Color("efad89")
		h.draw_circle(at,72.,BACK)
		h.draw_circle(at,72.,ink,false,2.,true)
		h.draw_circle(at,43.,SALT,false,1.,true)
		for j in 6:
			var dir:=Vector2.UP.rotated(j*TAU/6.)
			h.draw_line(at+dir*37.,at+dir*46.,ink,2.)
			h.words(str(j),at+dir*57.,20,h.BLUE if j==0 else ink)
		var needle:=Vector2.UP.rotated(step*TAU/6.)
		h.draw_line(at-needle*14.,at+needle*37.,h.BLUE,4.,true)
		h.gem(at+needle*37.,6.,h.BLUE)
		h.gem(at,8.,ink)
		h.words("Внешняя" if k==0 else "Внутренняя",at+Vector2.DOWN*94.,19,ink)

func _ports(h,t,p:Vector2,width:float):
	for i in range(21,27):
		var y:=p.y+54.*(i-21)
		var lit:bool=t.lit(i)
		var current:bool=t.voyage.started and i==t.voyage.route and not lit
		var col:Color=LIGHT if lit else (h.BLUE if current else DULL)
		h.gem(Vector2(p.x+10.,y),8,col)
		if not lit:h.gem(Vector2(p.x+10.,y),5,BACK)
		_fit(h,t.w.hub_name(i),p.x+36.,y,width-134.,col,h.BODY,21,0.)
		_fit(h,"Горит" if lit else ("Цель" if current else "Ур. %d"%t.w.level(i)),p.x+width,y,96.,col,h.BODY,18,1.)

func _register(h,t,p:Vector2,width:float):
	var lines:Array=[]
	if t.facts.has("boy"):lines.append("Савва жив")
	elif t.facts.has("proof"):lines.append("Писец дал показания")
	if t.facts.has("verdict"):lines.append("Книга сохранена" if t.facts.has("kept") else "Книга продана")
	if t.side.get("flute")==1:lines.append("Выучен свист пастуха")
	if t.facts.has("roots"):lines.append("Роща уцелела")
	if t.facts.has("peace"):lines.append("Мир с лоцманом")
	if t.act=="home":lines.append(t.ENDINGS[t.outcome])
	if lines.is_empty():lines.append("Решения появятся здесь")
	for i in lines.size():
		var y:=p.y+49.*i
		h.gem(Vector2(p.x+10.,y),6,SALT)
		_fit(h,lines[i],p.x+36.,y,width-36.,MIST,h.BODY,21,0.)

func draw(h,t):
	var size:Vector2=h.size
	var c:=size*.5
	var width:=minf(1410.,size.x-88.)
	var left:=c.x-width*.5
	var split:=left+width*.57
	var gap:=42.
	var cw:=split-left-gap*2.
	var right:=left+width
	var rw:=right-split-gap*2.
	var mid:=split+gap+rw*.5
	var shell:=Rect2(left,c.y-323.,width,646.)
	h.draw_rect(Rect2(Vector2.ZERO,size),Color("03070cd1"))
	h.draw_colored_polygon(h.bevel(shell.grow(6.),22),Color("020408ed"))
	h.draw_leather(shell,.034)
	h.grad(Rect2(shell.position,Vector2(width*.57,shell.size.y)),Color("12252dcc"),Color("08121bcc"),true)
	h.draw_line(Vector2(split,c.y-300.),Vector2(split,c.y+300.),h.BRASS,1.)
	h.rim(shell,16,h.GOLD,h.BRASS)
	h.rim(shell.grow(-6.),12,h.BRASS,h.INK)
	var x:=left+gap
	var marine:bool=t.voyage.ocean_page(t)
	if t.here=="log":
		var tab:=(cw-18.)*.5
		h.button("tale_city","Город без имени",Vector2(x+tab*.5,c.y-260.),tab,not marine,58.)
		h.button("tale_sea","Шесть маяков",Vector2(x+cw-tab*.5,c.y-260.),tab,marine,58.)
		_fit(h,t.book.subtitle(t),x,c.y-192.,cw,h.BLUE,h.BODY,19,0.)
	else:
		_fit(h,t.book.subtitle(t),x,c.y-266.,cw,h.BLUE,h.BODY,19,0.)
		_fit(h,t.book.head(t),x,c.y-205.,cw,LIGHT,h.TITLE,50,0.)
	_bar(h,Vector2(x,c.y-157.),cw)
	var puzzle:bool=t.here in ["metal","pump"]
	var dials:bool=t.here=="beacon22" and t.voyage.unlocked(22)
	_paragraph(h,t.book.text(t),Vector2(x,c.y-122.),cw,150. if dials else (240. if puzzle else 297.))
	if dials:_dials(h,t,Vector2(x,c.y+108.),cw)
	elif t.here=="pump":_sluice(h,t,Vector2(x,c.y+147.),cw)
	elif t.here=="metal":_forge(h,t,Vector2(x,c.y+132.),cw)
	else:
		var sub:String=t.brief() if t.here=="log" else ("Придорожная история" if t.here in t.EXTRAS else "Город без имени")
		if marine and t.here!="log":sub="Шесть маяков  ·  %d/6"%t.voyage.count()
		_fit(h,sub,x,c.y+194.,cw,h.GOLD,h.TITLE,30,0.)
	_bar(h,Vector2(x,c.y+232.),cw)
	var line:String=t.hint
	if line.is_empty() and marine:
		line="Жемчуг   %d     ·     Серебро   %d"%[t.g.gear.pearls,t.g.town.data.silver]
	if line.is_empty():
		line="Серебро   %d     ·     Руда   %d     ·     Кристаллы   %d"%[t.g.town.data.silver,t.g.gear.materials[0],t.g.gear.materials[4]]
	_fit(h,line,x,c.y+269.,cw,h.HIGHLIGHT if t.hint!="" else DULL,h.BODY,20,0.)
	var choices:Array=t.book.options(t)
	var caption:="Твой выбор"
	if choices.is_empty():caption="Огни архипелага" if marine else "Последствия"
	elif t.here=="log":caption="Выбери маяк" if marine else "Какой след взять?"
	elif dials:caption="Две стрелки"
	elif t.here=="pump":caption="Управление шлюзом"
	elif t.here=="metal":caption="У горна"
	elif t.here=="bell" and (t.facts.has("won") or t.facts.has("lull")):caption="Последний удар"
	_fit(h,caption,mid,c.y-260.,rw,h.IVORY,h.TITLE,36)
	h.linework(Vector2(mid,c.y-216.),rw*.46)
	if choices.is_empty():
		if marine:_ports(h,t,Vector2(split+gap,c.y-145.),rw)
		else:_register(h,t,Vector2(split+gap,c.y-145.),rw)
	else:
		var first:float=-151. if choices.size()==4 else -133. if choices.size()==3 else -80.
		var step:float=104. if choices.size()==4 else 126.
		for i in choices.size():
			var entry:Array=choices[i]
			var y:=c.y+first+step*i
			var primary:bool=(i==0 and t.here not in ["guard","cave","log","time","font"]) or (t.here=="log" and entry[0]=="track"+str(t.path))
			if marine:primary=entry[0]=="port"+str(t.voyage.route) if t.here=="log" else choices.size()==1
			h.button("tale_"+entry[0],entry[1],Vector2(mid,y),rw,primary,62.)
			_fit(h,entry[2],mid,y+48.,rw,MIST,h.BODY,18)
	h.button("tale_close","Закрыть" if t.here in ["end","log"] else "Вернуться",Vector2(mid,c.y+265.),rw*.78,false,60.)
