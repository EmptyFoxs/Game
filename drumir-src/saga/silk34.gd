extends RefCounted
# Temple of the Dark Lands. Neither a timeout nor a sound cue is required.
# Only a footprint on the loose selvage moves a live thread. The other
# route compares two rubbings and keeps Ruata's braid exactly as it is.
const Menu=preload("res://saga/watch16.gd")
const REEL:="silk60_reel"
const LEAF:="silk60_leaf"
const HEM:="silk60_hem"
const TITLES:=["Три стежка свободы","Иголка в чужой ладони"]
const LORE:=[
	"На пустой катушке три узла. Два коротких, долгий. Руата выбила этот знак пальцами, когда Лаит попросил прощения. «Я слышу тебя».",
	"Копия двух гребней осталась на камне. От третьего прокола тянется волос. Ллос дёргала за руку жертвы, чтобы та сама затягивала петлю."]
const LANE:=[2.22,.87,-.48]
const PLACES:=[Vector2(-3.53,3.72),Vector2(3.58,3.71)]
var way:=-1
var stage:=0
var pins:=[1,2,3]
var brushed:=false

func reset():
	way=-1
	stage=0
	pins=[1,2,3]
	brushed=false

func write(cfg):
	cfg.set_value("saga","silk60",[way,stage,pins.duplicate()])

func read_save(s,cfg):
	reset()
	if s.current()!=60 or s.receipt or not s.field.step:return
	var a=cfg.get_value("saga","silk60",[])
	if not a is Array or a.size()!=3 or not a[0] is int or a[0] not in [0,1]:return
	if not a[1] is int or a[1] not in range(4) or not a[2] is Array or a[2].size()!=3:return
	for pin in a[2]:
		if not pin is int or pin not in [1,2,3] or a[2].count(pin)!=1:return
	if (a[0]==0 or a[1]==0) and a[2]!=[1,2,3]:return
	if a[0]==1 and a[1]>=2 and a[2]!=pattern(s):return
	way=a[0]
	stage=a[1]
	pins=a[2].duplicate()

func separate(s)->bool:return s.field.choice.get(59,-1)==1
func false_line(s)->bool:return s.traces.get(59,-1)==1
func pattern(s)->Array:return [3,1,2] if separate(s) else [2,3,1]
func branch(s)->int:return 1 if false_line(s) else (0 if separate(s) else 2)
func loose(s,n:int)->int:
	var right:=separate(s)
	if n==1 or (n==2 and false_line(s)):right=not right
	return 1 if right else -1

func echo(s)->String:
	var sign:="Два коротких, долгий. Макария узнаёт знак Руаты." if s.field.choice[60]==0 else "Макария ведёт пальцем по отводу. «Здесь держится рука Ллос»."
	if s.traces.get(60)==0:return sign+" На игле остался волос дроу."
	if s.traces.get(60)==1:return sign+" Игла повернулась к стене."
	return sign

func here(l)->bool:return l.active and l.region==15 and l.kind=="temple"
func begin(s):
	s._locate()
	s.g.note(hint(s),4.)

func route(l)->String:
	if l.g.in_city:return "gate"
	if l.w.active:return "door"
	if l.kind=="siege":return "battle"
	if l.annex:return "backdoor"
	if l.region==15 and l.kind=="city":return "temple"
	if not here(l):return "exit"
	if stage==3 or way<0:return REEL
	return HEM if way==0 else LEAF

func hint(s)->String:
	match route(s.g.locals):
		REEL:return "Катушка  ·  знак Руаты" if stage==3 else "Павший  ·  катушка у скамьи"
		HEM:return "Ступи в петлю  ·  %s  ·  %d/3"%["справа" if loose(s,stage)>0 else "слева",stage+1]
		LEAF:return ["Второй гребень  ·  оттиск","Гребни  ·  совместить штыри","Лишний прокол  ·  отвод"][stage]
	return "Тёмные земли  ·  храм"

func install(l):
	if not here(l):return
	var s=l.g.saga
	var active:bool=s.current()==60 and s.field.playing(s)
	var done:int=s.field.choice.get(60,-1)
	for key in [REEL,HEM,LEAF]:
		var keep:bool=key==REEL and done>=0
		if not keep and (not active or (key!=REEL and route(l)!=key)):
			if l.sites.has(key):
				if l.target==key:l.stop()
				s.field.cup._clear(l,key)
			continue
		var rev:=hash([way,stage,done,pins,s.decision,s.traces.get(60,-1)])
		if l.sites.has(key) and l.sites[key].get("rev")==rev:continue
		var at:Vector2=PLACES[0]
		var label:=""
		var mesh:Mesh
		match key:
			REEL:
				label=TITLES[done] if done>=0 else "Катушка Павшего"
				mesh=Art.new().reel(done,stage,s.traces.get(60,s.decision))
			LEAF:
				at=PLACES[1]
				label="Гребень Ллос"
				mesh=Art.new().comb(pins,stage)
			HEM:
				at=Vector2(1.06*loose(s,stage),LANE[stage])
				label=hint(s)
				mesh=Art.new().silk(self,s,at)
				if l.target==key:l.stop()
				if l.sites.has(key):s.field.cup._clear(l,key)
		s.field.cup._prop(l,key,label,at,Vector2.ZERO,mesh)
		l.sites[key].rev=rev

func tick(l,p:Vector2):
	if way!=0 or stage>=3 or not l.sites.has(HEM):return
	var s=l.g.saga
	if not s.field.playing(s) or not s.g.page.is_empty():return
	var aim:Vector2=l.sites[HEM].pos
	if p.distance_squared_to(aim)<.305:
		stage+=1
		brushed=false
		install(l)
		s.g.ring(aim,.59,Color("74e4c4"),.51)
		s.g.note(hint(s),4.)
		s.g.save_game()
	elif absf(p.y-aim.y)<.31 and p.x*aim.x<-.39:
		if not brushed:s.g.note("Туго! Вернись к открытому кольцу. "+hint(s),3.)
		brushed=true
	elif absf(p.y-aim.y)>.44:brushed=false

func use(l,key:String)->bool:
	if key not in [REEL,LEAF,HEM] or not here(l) or not l.near(key):return false
	var s=l.g.saga
	if s.field.choice.has(60):l.g.note(LORE[s.field.choice[60]],5.)
	elif s.current()==60 and s.field.playing(s):
		if key!=route(l):l.g.note(hint(s),3.)
		else:
			s.field.note=""
			s.open()
			if key==REEL:
				var line:="Смотри на пальцы. Она сама ответит." if stage==3 else "Она заплетала косу, пока мы выводили пленных. Я думал, ей просто страшно."
				s.g.trail.speech.say(s.g.trail,line,"Павший")
	return true

func near(s)->bool:
	var l=s.g.locals
	return here(l) and l.near(route(l)) and not l.danger()

func leave(s):
	install(s.g.locals)
	s.g.save_game()
	s.g.panel("")
	s.g.note(hint(s),4.)

func act(s,k:String):
	var f=s.field
	var l=s.g.locals
	f.note=""
	if k=="map":
		f.briar.preview(s)
		return
	if k=="battle" and way<0:
		f.reset()
		s._locate()
		s.g.save_game()
		s.g.panel("")
		return
	if k=="return" and way>=0 and stage<3:
		reset()
		leave(s)
		return
	if not near(s):return
	match route(l):
		REEL:
			if way<0 and k in ["ease","mark"]:
				way=int(k=="mark")
				leave(s)
			elif k=="answer" and stage==3:
				var chosen:=way
				f.choice[60]=chosen
				f.reset()
				s._resolve(chosen)
				install(l)
			return
		LEAF:
			if stage==0 and k=="ink":stage=1
			elif stage==1 and k in ["left","right"]:
				var n:=int(k=="right")
				var pin:int=pins[n]
				pins[n]=pins[n+1]
				pins[n+1]=pin
			elif stage==1 and k=="pierce":
				if pins==pattern(s):stage=2
				else:f.note="Штыри входят мимо проколов. Сравни оба ряда."
			elif stage==2 and k in ["0","1","2"]:
				if int(k)==branch(s):
					stage=3
					leave(s)
					return
				f.note="Обычный стежок. Ищи крохотное отверстие со спины."
			else:return
		_:return
	install(l)
	s.g.save_game()
	s.g.hud.queue_redraw()

func draw(h,s,p:Vector2):
	var l=s.g.locals
	var m:=p+Vector2(329,0)
	var words:="Храм Тёмных земель. Найди ткацкую катушку у первой скамьи. Павший придерживает волосы Руаты, чтобы шёлк не затянулся."
	var height:=179
	if way==0 and stage<3 and here(l):
		words="Повернись от входа к алтарю. Джойстиком проведи героя через три раскрытые петли на ковре. Двигайся к кольцу с двумя рожками. Тянуть красный узел нельзя."
		if s.decision==0:words+=" Игла освободила прядь у виска."
	elif near(s):
		match route(l):
			REEL:
				if stage==3:
					words="«Смотри на пальцы». Руата выстукивает по камню три удара. Ты отвечаешь, и она разжимает кулак." if way==0 else "Лаит кладёт рядом два оттиска. От лишнего прокола шёлк тянется к руке Руаты. «Это Ллос её пальцами затягивает петлю»."
					Menu.button(h,m,"answer","Отстучать знак" if way==0 else "Отдать схему",0,329)
				else:
					words="«Я думал, ей просто страшно». Павший снимает с катушки косу Руаты. «Она вплела в неё путь к столу. Потянешь за конец, и Ллос узнает». "
					if s.field.choice.has(59):words+="На гребне три отдельных пряди." if separate(s) else "Три пряди связаны с грузом."
					Menu.button(h,m,"ease","Ослабить петлю",-150,286)
					Menu.button(h,m,"mark","Снять оттиск",150,286)
			LEAF:
				if stage==0:
					words="У входа лежит гребень Руаты, здесь такой же у Ллос. Не трогай волосы. Приложи к зубцам лист с оттиском первого гребня."
					Menu.button(h,m,"ink","Приложить лист",0,320)
				else:
					height=79
					words="Меняй местами соседние планки снизу. Число штырей должно совпасть с числом отверстий сверху." if stage==1 else "Переверни лист. В каком столбце остался лишний прокол под штырями?"
					for i in 3:
						var a:=m+Vector2((i-1)*166,162)
						var top:int=pattern(s)[i]
						for j in top:h.draw_circle(a+Vector2((2*j-top+1)*15,0),9.,h.GOLD,false,3.,true)
						for j in pins[i]:h.draw_circle(a+Vector2((2*j-pins[i]+1)*15,43),8.,Color("7acab9"),true,-1.,true)
						if stage==2:
							if i==branch(s):h.draw_circle(a+Vector2(0,65),6.,h.GOLD,false,3.,true)
							Menu.button(h,m,str(i),["Левый","Средний","Правый"][i],(i-1)*166,157)
					if stage==1:
						Menu.button(h,m,"left","1 ↔ 2",-185,154)
						Menu.button(h,m,"right","2 ↔ 3",0,154)
						Menu.button(h,m,"pierce","Прижать",185,165)
	elif here(l) and l.sites.has(route(l)):words="На плане выбери «"+l.sites[route(l)].title+"»."
	s.reader._fit(h,hint(s),m.x,p.y+37,610,h.HIGHLIGHT,h.TITLE,28)
	s.reader._paragraph(h,words,p+Vector2(34,64),590,height)
	if s.field.note!="":s.reader._fit(h,s.field.note,m.x,p.y+352,610,h.GOLD,h.BODY,18)
	Menu.button(h,m,"resume","К герою",-201,176,416,false)
	if s.g.wild.active and not s.g.wild.danger():Menu.button(h,m,"map","К цели",-14,166,416)
	if way<0:Menu.button(h,m,"battle","Обычный путь",186,218,416,false)
	elif stage<3 and here(l):Menu.button(h,m,"return","Сменить способ",190,235,416,false)

class Art extends "res://craft24/geometry.gd":
	const SILVER:=Color("d4b7d5")
	const MIX:=Color("5b3756")
	const JADE:=Color("71e4c9")
	const WINE:=Color("c84754")

	func reel(done:int,progress:int,trace:int)->Mesh:
		rng.seed=603
		ring(0,0,0,.515,.14,.42,IRON,METAL,14)
		ring(0,0,.14,.41,.31,.225,BRONZE,METAL,12)
		band(0,0,.309,.223,.72,BRONZE,METAL,12)
		for i in 2:band(0,0,.29+i*.705,.415,.072,BRASS,METAL,16)
		var radius:=.251 if done>=0 else .353-progress*.031
		for j in 8:
			band(0,0,.364+.078*j,radius+.013*sin(j),.066,SILVER if j%3 else MIX,CLOTH,16)
		for v:float in S:
			var z:=Vector3(.365*v,0,0)
			stem([z,z+U*.53,z+U*.93+X*.12*v,z+U*1.26],[.07,.041,.045,.017],BRASS,METAL,7)
		if done==0:
			for i in 3:
				var a:=Vector3(.33-i*.33,1.09,.19)
				var b:=a+U*(.56 if i==2 else .31)
				rod(a,b,.027,IVORY,CLOTH,7)
				jewel(b.x,b.y,b.z,.071,JADE,LIGHT)
		elif done==1:
			for v:float in S:rod(Vector3(-.632,1.28,v*.349),Vector3(.632,1.28,v*.349),.053,BRASS,METAL,8)
			face([Vector3(-.56,1.28,-.35),Vector3(-.56,1.28,.35),Vector3(.56,1.28,.35),Vector3(.56,1.28,-.35)],IVORY,CLOTH)
			for i in 3:rod(Vector3(-.45+i*.28,1.31,-.31),Vector3(-.12+i*.25,1.31,.31),.022,WINE,CLOTH,5)
		else:
			for j in 3:
				var cord:=PackedVector3Array()
				var sizes:=PackedFloat32Array()
				for i in 15:
					var a:float=i*.85+j*TAU/3.
					cord.append(Vector3(.084*cos(a),1.13-i*.062+.087*sin(a),.36+i*.039))
					sizes.append(.058)
				stem(cord,sizes,IVORY if j==1 else MIX,CLOTH,6)
		if trace>=0:
			var t:=Vector3(.39 if trace else -.39,1.64,0)
			rod(Vector3(0,.75,0),t,.027,SNOW,METAL,7)
			jewel(t.x,t.y,0,.047,WINE,METAL)
		return finish()

	func comb(pins:Array,progress:int)->Mesh:
		rng.seed=605
		for v:float in S:
			var p:=X*v*.78
			rod(p,p+U*1.51,.067,BRONZE,METAL,7)
			for d:float in S:rod(p+Z*.28*d,p+U*.53,.044,BRASS,METAL,6)
		for y in [.48,1.36]:rod(Vector3(-.84,y,0),Vector3(.84,y,0),.072,BRASS,METAL,8)
		for i in 3:
			var x:float=(i-1)*.495
			for j in pins[i]:
				var p:=Vector3(x+(j-(pins[i]-1)*.5)*.134,1.39,0)
				rod(p,p-U*.89,.022,IVORY,CLOTH,6)
				jewel(p.x,p.y,p.z,.063,JADE if progress==2 else BRASS,METAL)
		if progress>0:
			for i in 6:rod(Vector3(-.765,.53+i*.148,.082),Vector3(.765,.53+i*.148,.082),.017,SILVER,CLOTH,5)
		return finish()

	func silk(thread,s,anchor:Vector2)->Mesh:
		for i in range(thread.stage,3):
			var d:int=thread.loose(s,i)
			var y:float=thread.LANE[i]-anchor.y
			var p:=Vector3(-anchor.x,.09,y)
			var f:=p+X*d*1.06
			var knot:=p-X*d*1.06
			var face_col:Color=JADE if i==thread.stage else SILVER
			stem([p-X*d*1.78+U*.29,knot,p-U*.046,f-X*d*.43],[.023,.037,.019,.018],SILVER,CLOTH,6)
			stone(knot,Vector3(.145,.12,.166),WINE,CLOTH,8,.01)
			for v:float in S:
				var a:=knot+X*v*.34+U*.156
				stem([knot,a+Z*.183,a,a-Z*.144,knot],[.028,.037,.035,.029,.024],WINE,CLOTH,6)
			var curve:=PackedVector3Array()
			var radii:=PackedFloat32Array()
			for j in 16:
				var theta:=lerpf(.49,TAU-.49,j/15.)
				curve.append(f+Vector3(sin(theta)*.449,.03,cos(theta)*.423))
				radii.append(.04)
			stem(curve,radii,face_col,LIGHT if i==thread.stage else CLOTH,6)
			for n in [0,15]:
				var b:=curve[n]
				stem([b,b+U*.17,b+U*.29+Z*.08],[.059,.045,.007],face_col,METAL,6)
		return finish()
