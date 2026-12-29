extends RefCounted

# 062. The statement, the exposure method, the name and the handling of
# the silver vein have separate records. No one can erase the name by
# choosing to inspect the metal, or lose the chance to hear the guard.
const Menu=preload("res://saga/watch16.gd")
const Ledger=preload("res://saga/night34.gd")
const CASE=249
const EDGE="blade62_stone"
const EYE="blade62_glass"
const STONE_AT:=Vector2(4.,10.25)
const SIGHT:=[Vector2(1.,11.95),Vector2(7.,11.95)]
const TITLES:=["Изнанка шёлка","Встречное письмо"]
const LORE:=[
	"С последним витком на пальцах проступило одно слово. Павший принял от тебя распущенный шёлк.",
	"В двух отражениях совпали буквы. Павший убрал зеркальце, сохранив на нём полоску чужого почерка."]
const AFTER:=["Срезанное имя","Запечатанный клинок"]
const NOTE:=[
	"Из города ушёл человек, которого в книге караула всё ещё нет. На чистой оплётке Лаит нацарапал «прости».",
	"Павший оставил у плиты свёрток под стражей. На шёлке отпечаток имени богини. Рядом просят не оглашать вторую строку."]
const TRACE:=["Наруч оружейника","Серебряный отпечаток"]
const RETOLD:=[
	"Кузнец снова держит клещи обеими руками. На новом наруче остались два чёрных полумесяца.",
	"Кузнец взял оттиск имени Ллос в рамку. Клещи пока держит одной рукой."]
const OPEN:="Павший  ·  Вчера стражник получил клинок вместо раненого. Сегодня спросили, почему клинок есть, а человека нет."
const SEEN:="Павший  ·  На краю вижу имя Ллос. Смотри ниже, где шёлк липнет к рукам. Чьё имя ей понадобилось?"
var spindle:=Vector2.ZERO
var glint:=0.

func live(s)->bool:
	return s.current()==62 and s.field.playing(s)

func route(l)->String:
	if l.g.in_city:return "gate"
	if l.w.active:return "door"
	if l.kind=="siege":return "battle"
	if l.annex:return "backdoor"
	if l.region!=16 or l.kind!="city":return "exit"
	var s=l.g.saga
	if not s.accounts.told.has(62):
		return s.accounts.route(l) if s.accounts.nearby(l) else "companion"
	if s.field.step==1:return "companion"
	if s.field.step==2 and s.field.order==1 and s.field.bits in [1,2]:return EYE
	return EDGE

func hint(s)->String:
	if not s.accounts.told.has(62):
		if s.accounts.asked.has(62) and not s.accounts.evidence.has(62):return "Поговори с караульным у портала"
		return "Изначальный город  ·  Павший на площади"
	if s.field.step==1:return "Выбрать способ  ·  Павший"
	if s.field.step==2 and s.field.order==1 and s.field.bits in [1,2]:
		return "У зеркальца  ·  встань лицом к клинку"
	return "Клинок на плите у портала"

func near(s)->bool:
	var l=s.g.locals
	return live(s) and s.accounts.told.has(62) and l.active and l.region==16 and l.kind=="city" and l.near(route(l)) and l.g.hp>0.

func echo(s)->String:
	var line:="Лаит крутит чистую нить." if s.answers[62]==0 else "Лаит оглянулся на свёрток."
	line+=" Кузнец сшил рукавицы." if s.traces.get(62)==0 else " Снятый оттиск греет ладонь." if s.traces.get(62)==1 else ""
	if s.field.choice[62]==1:return line+" «Грым бы прочёл и наоборот»."
	return line+" «А Грым бы развязал одной рукой»."

func begin(s):
	glint=0.
	s.field.bits=0
	s.field.order=0
	s._locate()
	s.g.note(hint(s),4.)

func slit(s)->int:
	# The hand of the one who actually took it off the table.
	return int(s.field.choice.get(61,-1)==1)

func length62(s)->int:
	return 3 if s.deeds.get(61,-1)==0 else 4

func winding(s)->int:
	var reverse:bool=s.field.bits in [1,3]
	return 1 if reverse==bool(slit(s)) else -1

func eye(s)->int:
	return int(s.deeds.get(61)==1)^int(s.field.bits==2)

func aligned(s)->bool:
	return s.field.step==2 and s.field.order==1 and s.field.bits in [1,2]

func install(l):
	if not l.active or l.region!=16 or l.kind!="city":return
	var s=l.g.saga
	var f=s.field
	var end:int=f.choice.get(62,-1)
	var done:int=s.answers[62] if end>=0 and s.answers.size()>62 else -1
	var what:int=s.traces.get(62,s.decision if s.current()==62 else -1)
	var working:bool=live(s) and f.step>=2
	for key in [EDGE,EYE]:
		var show:bool=working and aligned(s) if key==EYE else working or end>=0
		if not show:
			if l.sites.has(key):
				if key==EYE:glint=0.
				if l.target==key:l.stop()
				f.cup._clear(l,key)
			continue
		var way:int=end if end>=0 else f.order
		var turns:int=f.bits if working and f.step==2 else 5
		var id:=hash([way,turns,done,what,eye(s)])
		if l.sites.has(key) and l.sites[key].rev==id:continue
		var at:Vector2=STONE_AT if key==EDGE else SIGHT[eye(s)]
		var title:String=("Шёлк у портала" if done<0 else AFTER[done]) if key==EDGE else "Зеркальце на земле"
		var shape:Mesh=Art.new().slab(way,turns,done,what) if key==EDGE else Art.new().lens(at.direction_to(STONE_AT))
		f.cup._prop(l,key,title,at,Vector2.ZERO,shape)
		l.root.get_node(key).position=Vector3(at.x,0.,at.y)
		l.sites[key].rev=id

func use(l,key:String)->bool:
	if key not in [EDGE,EYE,"companion"] or l.kind!="city" or not l.near(key):return false
	var s=l.g.saga
	if key==EDGE and s.answers.size()>62 and s.field.choice.has(62):
		var voice:String="Караульный оставил записку." if s.accounts.told.get(62)==1 else "Павший остался у плиты один."
		l.g.note(voice+" "+NOTE[s.answers[62]],6.)
		return true
	if not live(s) or not s.accounts.told.has(62):return false
	if key==EYE or key!=route(l):
		l.g.note(hint(s),4.)
		return true
	s.field.note=""
	s.open()
	if key==EDGE and s.field.step==3:s.g.trail.speech.say(s.g.trail,SEEN.get_slice("  ·  ",1),"Павший")
	return true

func tick(l,p:Vector2,dt:float):
	var s=l.g.saga
	if not live(s) or not aligned(s) or l.g.hp<=0. or not l.sites.has(EYE) or not l.sites.has(EDGE):return
	var pos:Vector2=l.sites[EYE].pos
	var looking:float=p.direction_to(STONE_AT).dot(l.g.face)
	var close:=p.distance_to(pos)<.82
	glint=glint+dt if close and looking>.56 and l.g.state=="idle" else 0.
	var mirror:Node3D=l.root.get_node(EYE)
	mirror.position.y=minf(.116,glint*.33)
	if glint<.39:return
	s.field.bits+=1
	glint=0.
	l.g.ring(p,.7,Color("a3e4dd"),.55)
	install(l)
	l.g.note("Первое отражение  ·  «Ла…»" if s.field.bits==2 else "Второе отражение  ·  «…ит». Вернись к плите.",4.)
	l.g.save_game()

func grab(s,pos:Vector2)->bool:
	return live(s) and s.field.step==2 and s.field.order==0 and near(s) and pos.distance_to(spindle)<=92. and pos.distance_to(spindle)>=38.

func release(s,at:Vector2,move:Vector2):
	if not grab(s,at) or s.g.page!="saga":return
	var a:=at-spindle
	var b:=a+move
	if b.length()<34. or b.length()>132. or absf(a.angle_to(b))<.7:
		s.field.note="Обведи четверть круга по нити."
		s.g.hud.queue_redraw()
		return
	act(s,"right" if a.cross(b)>0. else "left")

func leave(s):
	glint=0.
	s._locate()
	s.g.panel("")
	s.g.note(hint(s),4.)
	s.g.save_game()

func act(s,k:String):
	var f=s.field
	if k=="map":
		if s.g.locals.active:s.g.locals._menu("sites")
		else:f.briar.preview(s)
		return
	if k=="old" and f.step==1:
		f.reset()
		s._locate()
		s.g.save_game()
		return
	if not near(s):return
	f.note=""
	if f.step==1 and k in ["unwind","reflect"]:
		f.order=int(k=="reflect")
		f.step=2
		f.bits=0
		leave(s)
		return
	if f.step==2:
		if k=="change":
			f.order=1-f.order
			f.bits=0
			glint=0.
		elif f.order==0 and k in ["right","left"]:
			if (1 if k=="right" else -1)!=winding(s):f.note="Узел тянет кожу. Веди по светлой стрелке."
			else:
				f.bits+=1
				if f.bits==length62(s):f.step=3
		elif f.order==1 and k=="seat" and f.bits==0:
			f.bits=1
			leave(s)
			return
		elif f.order==1 and k=="reverse" and f.bits==3:f.step=3
		else:return
	elif f.step==3 and k=="name":
		var way:int=f.order
		f.choice[62]=way
		f.reset()
		s.count=s.needed()
		s._locate()
	else:return
	install(s.g.locals)
	s.g.save_game()
	s.g.hud.queue_redraw()

func draw(h,s,p:Vector2):
	var f=s.field
	var m:=p+Vector2(329,0)
	var r=s.reader
	r._fit(h,hint(s),m.x,m.y+36,603,h.HIGHLIGHT,h.TITLE,28)
	var line:=OPEN
	if not near(s):
		if f.step==2 and aligned(s):
			line="Иди к зеркальцу у плиты. Остановись на круге и повернись к рукояти на миг. Для разворота сделай короткий шаг к ней. Оба отражения нужны, чтобы прочесть имя."
		elif f.step>=2:line="Ищи каменную подставку между площадью и порталом. Через портал проходить не нужно."
		elif s.accounts.told.has(62):line="Вернись к Павшему. Он держит клинок через платок."
	elif f.step==1:
		line="Павший  ·  "+("Запишу со слов дозора, чья рука вернула оружие." if s.accounts.told[62] else "Оставим этот разговор между нами.")+" Можно размотать шёлк или поймать обе половины имени в отражениях у портала."
		Menu.button(h,m,"unwind","Снять оплётку",-146,279,285)
		Menu.button(h,m,"reflect","Прочесть в воде",146,279,285)
	elif f.step==2 and f.order==0:
		line="Обводи колесо по стрелке или нажимай кнопки. Витки меняют направление. "+("Лаит ослабил узел гребёнкой." if slit(s)==0 else "Первый конец срезан ножом.")
		spindle=m+Vector2(0,237)
		var sign:=winding(s)
		h.draw_circle(spindle,86.,Color("092129"))
		h.draw_arc(spindle,66.,.58,TAU-.58,44,r.JADE,7.,true)
		for j in 10:
			var ray:=Vector2.from_angle(.74+float(j)*.52)
			h.draw_line(spindle+ray*58.,spindle+ray*73.,h.GOLD,2.)
		var tip:=spindle+Vector2(67,0)
		for x in [-1,1]:h.draw_line(tip,tip+Vector2(14*x,-sign*23),r.JADE,5.,true)
		h.words("%d / %d"%[f.bits,length62(s)],spindle,24,h.IVORY)
		Menu.button(h,m,"left","Влево",-202,161,238,sign<0)
		Menu.button(h,m,"right","Вправо",202,161,238,sign>0)
	elif f.step==2:
		if f.bits==0:
			line="Павший  ·  Подложи под клинок зеркальце. Вода в желобе у плиты раздвоит надпись. Я подержу рукоять, пока ты ищешь обе половины."
			Menu.button(h,m,"seat","Вставить зеркальце",0,395,287)
		elif f.bits==3:
			line="Павший  ·  Вода вернула буквы наоборот. Поверни пластину и прочти их вслух."
			h.words("ТИ   ·   АЛ",m+Vector2(0,203),41,r.JADE,h.TITLE)
			Menu.button(h,m,"reverse","Перевернуть пластину",0,410,295)
		else:line="Повернись лицом к клинку на плите."
	else:
		line=SEEN+" "+["Кузнец подсунул наруч под рукоять.","Оттиск имени Ллос отделился от второй строки.","Серебро холодит руку."][posmod(s.decision,3)]
		Menu.button(h,m,"name","Прочесть имя Лаита",0,409,287)
	r._paragraph(h,line,p+Vector2(33,67),592,82 if f.step==2 and near(s) and f.order==0 else 170)
	if f.note!="":r._fit(h,f.note,m.x,m.y+350,599,h.GOLD,h.BODY,19)
	Menu.button(h,m,"resume","К герою",-199,177,416,false)
	if s.g.locals.active or s.g.wild.active:Menu.button(h,m,"map","План",-12,171,416)
	if f.step==1:Menu.button(h,m,"old","Обычный путь",190,210,416,false)
	elif f.step==2 and near(s):Menu.button(h,m,"change","Сменить способ",188,211,416,false)

# Secondary investigation. Pressing either jaw while the vein has risen
# forces a release. The blank between waves is deliberately untimed.
func cold(s)->int:
	return 1+int(s.traces.get(61,-1)==1)+int(s.deeds.get(61,-1)==1)

func bench(w,s)->int:
	var n:int=w.progress.get(CASE,0)
	return n if n<=15 else 0

func jaw(w,s,k:String):
	var n:=bench(w,s)
	var beat:=n&3
	var mask:=n>>2
	w.notice=""
	if k=="wait":beat=(beat+1)%4
	elif k in ["l","r"]:
		var right:=int(k=="r")
		var first:=int(s.traces.get(61,-1)==0)
		if beat!=cold(s):
			mask=0
			w.notice="Жилка обожгла губки. Дождись, пока уйдёт свет."
		elif not mask and first!=right:w.notice="Сначала удержи обломанный край."
		elif not (mask&(1<<right)):
			mask|=1<<right
			beat=(beat+2)%4
	elif k=="lift":
		if mask==3:
			Ledger.close(w,s,0)
			return
		w.notice="Придержи жилку с обоих концов."
	else:return
	n=beat+4*mask
	w.progress[CASE]=n
	s.g.locals.sites[w.SITE].node.mesh=Art.new().vice(n,-1)
	s.g.save_game()
	s.g.hud.queue_redraw()

func forge(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var r=s.reader
	var n:=bench(w,s)
	var first:="справа" if s.traces.get(61,-1)==0 else "слева"
	r._fit(h,"Холодная рукоять",m.x,p.y+39,590,h.GOLD,h.TITLE,32)
	r._paragraph(h,"Кузнец  ·  Обломок "+first+". Его зажми первым. Сдвигай волну, пока свет не уйдёт в тёмную выемку. Тогда зажимай.",p+Vector2(36,66),587,104)
	for j in 4:
		var off:=m+Vector2((j-1.5)*83.,206)
		h.draw_circle(off,21.,Color("070e14") if j==cold(s) else h.BRASS)
		if (n&3)==j:h.gem(off,12,r.JADE if j==cold(s) else h.IVORY)
	for j in 2:
		var held:=bool(n&(4<<j))
		w.button(h,m,"r" if j else "l",("Держит" if held else "Правая" if j else "Левая"),(j*2-1)*196,285,181,held)
	w.button(h,m,"wait","След. волна",0,285,188)
	w.button(h,m,"lift","Поднять серебро",0,363,367,n>=12)
	r._fit(h,w.notice if w.notice!="" else "Нажатие зажима сдвигает волну.",m.x,m.y+435,588,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func knife(at:Vector3,removed:int,end:int):
		var guard:=at+X*.078
		rod(guard-X*.798,guard,.112,IRON,METAL,7,.096)
		for side in S:
			rod(guard,guard+Z*.218*side-X*.062,.057,BRASS,METAL,8,.034)
			var point:=guard+X*.803
			var edge:Vector3=guard+Z*.097*side
			var middle:=guard+U*.061
			face([guard,middle,point],IVORY,METAL)
			face([middle,edge,point],Color("9eb6cd") if side==1 else IVORY,METAL)
			rod(edge,point,.017,IVORY,METAL,6,.002)
		stone(guard-X*.791,Vector3(.116,.112,.115),BRASS,METAL,8)
		for j in 8:
			var grip:=guard-X*(.123+.072*j)
			if j>=removed*2:
				rod(grip-X*.044,grip+X*.022,.121,ROSE if j%2 else Color("7a2d51"),CLOTH,8)
			else:
				rod(grip+U*.104-Z*.056,grip+U*.106+Z*.056-X*.036,.015,BRASS,METAL,6)
		if end==1:
			for j in 10:
				var strip:=at-X*.71+X*.157*j
				rod(strip,strip+X*.154,.152,IVORY if j!=5 else BRONZE,CLOTH,9)
			jewel(at.x+.17,at.y+.159,at.z,.079,ROSE,STONE)

	func slab(method:int,turns:int,end:int,proof:int)->Mesh:
		rng.seed=6216
		for side in S:
			var p:Vector3=X*.708*side+U*.42
			ashlar(p,Vector3(.149,.41,.417),.071,STONE_GREY,STONE)
			ashlar(p-U*.322,Vector3(.226,.076,.497),.046,IRON,METAL)
			for j in 3:box(p.x,.68-j*.171,.439,.133,.089,.045,BRASS,METAL)
		ashlar(U*.837,Vector3(1.006,.104,.536),.047,IRON,STONE)
		if end!=0:knife(U*1.051,turns if method==0 else 0,end)
		else:
			box(0,.954,0,1.25,.028,.371,ROSE,CLOTH)
			for j in 12:box((j-6)*.091,.973,.016,.036,.016,.066+(j%3)*.043,IVORY,CLOTH)
		if method==1:
			for side in S:
				var q:=Vector3(side*.41,1.013,-.329)
				rod(q-Vector3(0,.093,.121),q+Vector3(0,.316,-.186),.027,BRONZE,METAL)
				for j in 14:
					var a:=TAU*j/14.
					var b:=TAU*(j+1)/14.
					var c:=q+U*.314-Z*.116
					var e:=c+X*cos(a)*.227+U*sin(a)*.206
					var f:=c+X*cos(b)*.227+U*sin(b)*.206
					rod(e,f,.021,BRASS,METAL,6)
					face([c,e,f],Color("548b92") if turns<2 or j%3==1 else Color("9edbc8"),GLASS)
		else:
			var pos:=Vector3(.721,1.082,.321)
			rod(pos-U*.169,pos+U*.16,.063,BEAM,WOOD,8)
			for j in turns:band(pos.x,pos.z,.959+j*.041,.133,.038,ROSE,CLOTH,10)
			if turns and end<0:rod(pos,pos-X*.688-Z*.266,.014,ROSE,CLOTH,6)
		if proof==1:jewel(-.657,.995,.351,.067,IVORY,METAL)
		if proof==0:box(-.614,.992,.353,.313,.058,.157,BRONZE,METAL)
		return finish()

	func lens(axis:Vector2)->Mesh:
		rng.seed=6217
		band(0,0,.026,.685,.041,BRONZE,METAL,24)
		band(0,0,.059,.619,.024,WATER_BLUE,GLASS,24)
		for j in 15:
			var side:=Vector3(cos(j*TAU/15.),0.,sin(j*TAU/15.))
			rod(side*.48+U*.08,side*.629+U*.08,.019,IVORY,METAL,5)
		var q:=Vector3(axis.x,.0,axis.y)
		for a in S:
			var wing:Vector3=q*.729+q.cross(U)*.391*a+U*.127
			rod(wing,q*1.119+U*.107,.046,BRASS,METAL,5)
			rod(wing-U*.038,wing+U*.058,.064,IVORY,METAL,6)
		return finish()

	func vice(n:int,outcome:int)->Mesh:
		rng.seed=6218
		ashlar(U*.399,Vector3(.561,.398,.231),.054,BEAM,WOOD)
		ashlar(U*.794,Vector3(.954,.095,.423),.042,IRON,METAL)
		for j in 2:
			var x:=(j*2-1)*(.335 if n&(4<<j) or outcome>=0 else .758)
			box(x,.991,.0,.197,.27,.457,BRONZE,METAL)
			box(x,1.147,.0,.244,.052,.508,IRON,METAL)
			for i in S:jewel(x,1.184,.144*i,.042,BRASS,METAL)
		rod(-X*.783+U*.552+Z*.31,X*.783+U*.552+Z*.31,.058,IRON,METAL,8)
		if outcome==0:
			rod(-X*.351+U*1.33,X*.308+U*1.33,.207,OAK,WOOD,13,.152)
			for j in 4:rod(X*(-.321+j*.164)+U*1.33,X*(-.259+j*.164)+U*1.33,.219-j*.014,BRASS,METAL,13)
		elif outcome==1:
			ashlar(U*1.486,Vector3(.408,.346,.072),.063,BRASS,METAL)
			ashlar(U*1.494+Z*.075,Vector3(.357,.286,.02),.012,SOOT,STONE)
			for j in 5:rod(Vector3((j-2)*.123,1.35,.117),Vector3((j-2)*.122+.049,1.656,.117),.026,IVORY,METAL,6)
		else:
			rod(Vector3(-.714,1.047,.276),Vector3(.714,1.047,.276),.043,IVORY,METAL,7)
			jewel(((n&3)-1.5)*.293,1.044,.301,.073,WATER_BLUE,GLASS)
		return finish()
