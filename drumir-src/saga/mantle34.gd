extends RefCounted

const CASE:=269
const FOLD:=128
const HEM:=64
const STITCHES:=[1,4,6,14]
const TITLES:=["Перевёрнутый плащ","Футляр с иглами"]
const TEAL:=Color("3e8388")
const LINING:=Color("ab5744")
const SPEECH:="Не читай имён вслух. Кто узнает мою строчку, тот узнает и тех, кто шил рядом со мной."

static func pattern(s)->int:
	return 1+int(s.field.choice.get(66)==1)+int(s.accounts.told.get(67)==1)

static func at(w)->int:
	var value:int=w.progress.get(CASE,0)
	if value in range(FOLD,FOLD+4) or value in range(HEM,HEM+32):return value
	return 0

static func reflect(cell:int,axis:int)->int:
	return cell^((3 if axis&1 else 0)|(12 if axis&2 else 0))

static func loose(bits:int,i:int)->bool:
	if bits&(1<<i):return false
	var left:=(1<<i)-1
	var right:=31^((1<<(i+1))-1)
	return (bits&left)==left or (bits&right)==right

static func completed(s,value:int)->bool:
	return value==FOLD+pattern(s) or value==HEM+31

static func return_line(s,result:int)->String:
	var text:String=["На изнанке теперь вышито имя Оксаны. Ткань осталась целой.","Мальчик вернул Оксане иглы. Она тонкой нитью зашивает дыру в его шапке."][result]
	if s.traces.has(67):text+=[" Семьи ночуют под лестницей."," У двери стоит выставленный по списку дозор."][s.traces[67]]
	return text

static func act(w,s,cmd:String):
	var value:=at(w)
	w.notice=""
	match cmd:
		"again":value=0
		"fold":
			if value!=0:return
			value=FOLD
		"hem":
			if value!=0:return
			value=HEM
		"left","top":
			if value<FOLD:return
			value^=1 if cmd=="left" else 2
		"list":
			if completed(s,value):
				w.Night.close(w,s,int(value<FOLD))
				return
			w.notice="Список ещё держится на нитках."
		"0","1","2","3","4":
			if value<HEM or value>=FOLD:return
			var index:=int(cmd)
			if loose(value-HEM,index):value|=1<<index
			else:w.notice="Пока доступны только петли с краёв."
		_:return
	w.progress[CASE]=value
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var value:=at(w)
	var mid:=p+Vector2(329,0)
	s.reader._fit(h,"Изнанка Вонга",mid.x,p.y+39,603,h.HIGHLIGHT,h.TITLE,30)
	if value==0:
		var clue:="Подол зашит двойным швом." if s.field.choice.get(66)==1 else "На изнанке узлы. В подоле спрятан список."
		s.reader._paragraph(h,"Оксана. «"+SPEECH+"»\n"+clue,p+Vector2(34,75),590,161)
		w.button(h,mid,"fold","Сложить ткань",-148,345,276)
		w.button(h,mid,"hem","Распустить шов",148,345,276)
		return
	if value>=FOLD:
		s.reader._paragraph(h,"Переворачивай ткань вдоль швов. Совмести белые кольца с золотыми узлами.",p+Vector2(35,68),588,83)
		for i in 16:
			var c:=mid+Vector2(39*(i%4)-58,156+37*floori(i/4.))
			h.draw_rect(Rect2(c-Vector2(18,17),Vector2(36,34)),TEAL if value&1 else LINING)
			if reflect(i,pattern(s)) in STITCHES:h.draw_circle(c,8.,h.GOLD)
			if reflect(i,value-FOLD) in STITCHES:h.draw_arc(c,12.,0,TAU,20,h.IVORY,3.,true)
		w.button(h,mid,"left","Левый шов",-208,211,174)
		w.button(h,mid,"top","Верхний шов",208,211,174)
	else:
		s.reader._paragraph(h,"Поддевай крайние петли. Если потянуть среднюю, список порвётся.",p+Vector2(35,68),588,83)
		for i in 5:
			var c:=mid+Vector2((i-2)*109,191)
			h.draw_rect(Rect2(c-Vector2(51,27),Vector2(102,54)),TEAL)
			if value&(1<<i):h.draw_circle(c,6.,h.IVORY)
			else:
				h.draw_arc(c,20.,0,TAU,24,h.GOLD,4.,true)
				w.button(h,mid,str(i),str(i+1),(i-2)*109,266,97)
	var label:String="Под тканью список адресов." if completed(s,value) else w.notice
	s.reader._fit(h,label,mid.x,p.y+341,596,h.GOLD,h.BODY,21)
	w.button(h,mid,"again","Другой способ",-148,410,278)
	w.button(h,mid,"list","Вынуть список",148,410,278,completed(s,value))

class Rack extends "res://craft24/geometry.gd":
	func build(result:int,trace:int)->Mesh:
		rng.seed=167
		for side:float in [-1.,1.]:
			rod(Vector3(side*.62,.05,0),Vector3(side*.62,1.71,0),.052,BEAM,WOOD,8)
			ashlar(Vector3(side*.62,.08,0),Vector3(.119,.071,.397),.03,OAK,WOOD)
		rod(Vector3(-.77,1.65,0),Vector3(.77,1.65,0),.046,BRONZE,METAL,9)
		for i in 11:
			var x:=(i-5)*.093
			var bottom:=Vector3(x,.39+.06*cos(i),.1+.079*sin(i))
			var top:=Vector3(x*.67,1.64,.043*cos(i))
			stem(PackedVector3Array([bottom,bottom.lerp(top,.4)+Z*.037,top]),PackedFloat32Array([.074,.065,.052]),LINING if result<0 else TEAL,CLOTH,7)
		if result==1:
			ashlar(Vector3(0,.85,.33),Vector3(.38,.21,.09),.037,OAK,WOOD)
			for i in 5:
				rod(Vector3((i-2)*.13,.83,.43),Vector3((i-2)*.13,1.18,.44),.017,IVORY,METAL,6)
		elif result==0:
			for i in 5:
				rod(Vector3((i-2)*.16,.55,.21),Vector3((i-2)*.16,.65,.22),.016,BRASS,METAL,6)
		if trace==0:
			for i in 3:ashlar(Vector3(.77,.16+.19*i,.33),Vector3(.23,.096,.39),.062,IVORY,CLOTH)
		elif trace==1:
			for side:float in [-1.,1.]:
				rod(Vector3(.81,.08,side*.27),Vector3(.81,1.34,-side*.19),.042,IRON,METAL,8)
		return finish()
