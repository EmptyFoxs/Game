extends RefCounted
# The family caught in the sacrificial web. Only the player can work
# either end. Crossing, tracing and leaving the floor never unload a cart.
const Menu=preload("res://saga/watch16.gd")
const RIM:="loom59_near"
const POST:="loom59_far"
const NAMES:=["Кузнец","Дочь","Мать"]
const TITLES:=["Сундук под канатом","Три узла на опоре"]
const LORE:=[
	"Под обручем сундука — бумага с детскими буквами. «Мама, если Ллос попросит дать ей имя, я ей дам своё старое. Ведь у меня теперь есть новое».",
	"Три шёлковых узла. У самого нижнего появилась деревянная птичка. Дочь кузнеца вырезала её для того, кто придёт сюда один."]
var mode:=-1
var weights:=0
var riding:=-1
var safe:=0

func reset():
	mode=-1
	weights=0
	riding=-1
	safe=0

func write(cfg):
	cfg.set_value("saga","loom59",[mode,weights,riding,safe])

func needed(s)->int:return 6 if s.answers[58]==1 else 7
func load_of(bits:int)->int:return 2*(bits&1)+3*((bits>>1)&1)+4*((bits>>2)&1)
func next(s,landed:int)->int:
	var first:=int(s.answers[58]==1)
	if landed==0:return first
	if landed==1<<first:return 2
	if landed==4+(1<<first):return 1-first
	return -1

func read_save(s,cfg):
	reset()
	if s.current()!=59 or s.receipt or not s.field.step:return
	var a=cfg.get_value("saga","loom59",[])
	if not a is Array or a.size()!=4:return
	for item in a:
		if not item is int:return
	if a[0]==0:
		if a[1] not in range(8) or a[2] not in [-1,3] or a[3] not in [0,7]:return
		if a[3] and a[2]!=-1:return
		if (a[3] or a[2]==3) and load_of(a[1])!=needed(s):return
	elif a[0]==1:
		if a[1]!=0 or (a[3]!=7 and next(s,a[3])<0) or a[2] not in [-1,next(s,a[3])]:return
	else:return
	mode=a[0]
	weights=a[1]
	riding=a[2]
	safe=a[3]

func echo(s)->String:
	var line:="Кузнец дал скобу с сундука." if s.field.choice[59]==0 else "Девочка показывает три узла."
	if s.traces.get(59)==0:line+=" След на запястье бледнеет."
	if s.traces.get(59)==1:line+=" Шёлк врезался в ладонь."
	return line

func begin(s):
	s._locate()
	install(s.g.locals)
	s.g.note(hint(s),4.)

func here(l)->bool:
	return l.active and l.kind=="dungeon" and l.region==15 and not l.annex and not l.vault and l.level==0

func route(l)->String:
	if l.g.in_city:return "gate"
	if l.w.active:return "depth"
	if l.kind=="siege":return "battle"
	if l.kind=="city" and l.region==15:return "dungeon"
	if not here(l):return "backdoor" if l.annex else "exit"
	return POST if riding>=0 or safe==7 else RIM

func hint(s)->String:
	match route(s.g.locals):
		RIM:return "Лебёдка у входа  ·  семья кузнеца"
		POST:return "Дальний край  ·  снять петлю" if safe==7 else "У лестницы  ·  принять клеть"
	return "Тёмные земли  ·  к лебёдке на первом ярусе"

func install(l):
	if not here(l):return
	var s=l.g.saga
	var done:int=s.field.choice.get(59,-1)
	var active:bool=s.current()==59 and s.field.playing(s)
	for key in [RIM,POST]:
		var far:bool=key==POST
		if not ((active and key==route(l)) or (done>=0 and far)):
			if l.sites.has(key):
				if l.target==key:l.stop()
				s.field.cup._clear(l,key)
			continue
		var rev:=hash([mode,weights,riding,safe,done])
		if l.sites.has(key) and l.sites[key].get("rev")==rev:continue
		var title:String=TITLES[done] if done>=0 else ("Принять клеть" if far else "Лебёдка")
		if active and safe==7:title="Нить Руаты"
		var anchor:Vector2=l.sites.down.pos if far else l.data.start
		var point:Vector2=l.sites[key].pos if l.sites.has(key) else s.fittings.position_at(l,anchor)
		var shape:=Art.new().frame59(done,far,weights,safe)
		s.field.cup._prop(l,key,title,point,Vector2.ZERO,shape)
		l.sites[key].rev=rev

func use(l,key:String)->bool:
	if key not in [RIM,POST] or not here(l) or not l.near(key):return false
	var s=l.g.saga
	if s.field.choice.has(59):l.g.note(LORE[s.field.choice[59]],5.)
	elif s.current()==59 and s.field.playing(s) and near(s):
		s.field.note=""
		s.open()
		if mode<0:s.g.trail.speech.say(s.g.trail,"Клеть держит троих. А верёвка?","Кузнец")
		elif safe==7:s.g.trail.speech.say(s.g.trail,"Папа, это ведь не наша нитка.","Дочь кузнеца")
	return true

func near(s)->bool:
	var l=s.g.locals
	return here(l) and not l.danger() and l.sites.has(route(l)) and l.near(route(l))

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
	if k=="battle" and mode<0:
		f.reset()
		leave(s)
		return
	if not near(s):return
	if safe==7:
		if k=="give":
			f.choice[59]=mode
			f.reset()
			s.count=s.needed()
			s._complete()
			install(l)
		return
	if riding>=0:
		if k!="take":return
		safe|=7 if riding==3 else 1<<riding
		riding=-1
		if safe!=7:
			leave(s)
			return
	elif k=="undo" and safe==0:reset()
	elif mode<0:
		if k not in ["all","relay"]:return
		mode=int(k=="relay")
	elif mode==0:
		if k in ["w0","w1","w2"]:weights^=1<<int(k.right(1))
		elif k=="lift":
			var delta:=load_of(weights)-needed(s)
			if delta!=0:
				f.note="Клеть рванёт вверх." if delta>0 else "Канат провис. Добавь вес."
				return
			riding=3
			leave(s)
			return
		else:return
	elif k in ["p0","p1","p2"]:
		if int(k.right(1))!=next(s,safe):
			f.note="Мать без носилок. Нужен кто-то с каждой стороны."
			return
		riding=next(s,safe)
		leave(s)
		return
	else:return
	install(l)
	s.g.save_game()

func draw(h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var words:="У разлома в Тёмных землях кузнец вцепился в оборванный шёлк. Вход на первый ярус. У лебёдки можно спасти троих."
	if near(s):
		if safe==7:
			words="«Папа, это ведь не наша нитка». На запястье девочки бьётся петля. Кузнец берётся за нож. «Разрежешь — Руата потеряет руку»."
			words+=(" Дай сюда скобу." if mode==0 else " Научи меня вязать, как ты.")
			Menu.button(h,m,"give","Разжать скобой" if mode==0 else "Перевязать узел",0,338)
		elif riding>=0:
			words=("Все трое здесь." if riding==3 else NAMES[riding]+" у края.")+" Пока держишь тормоз, верёвка цела. Подхвати петлю у лестницы и сними людей."
			Menu.button(h,m,"take","Принять клеть",0,330)
		elif mode<0:
			words="«Клеть держит троих. А верёвка?» Под ногами лопается шёлк. Можно уравновесить клеть гирями или отправить людей по одному."
			Menu.button(h,m,"all","Вместе",-147,278)
			Menu.button(h,m,"relay","По одному",147,278)
		elif mode==0:
			words=("Руата оборвала одну жилу. " if needed(s)==7 else "Письмо сняло печать. ")+"Выровняй груз. Каждая гиря одна. Снять её можно тем же касанием.\nВес на канате  %d из %d."%[load_of(weights),needed(s)]
			for i in 3:Menu.button(h,m,"w"+str(i),("− " if weights&(1<<i) else "+ ")+str(i+2),i*118-240,106)
			Menu.button(h,m,"lift","Поднять",175,210)
		else:
			words=("У кузнеца ключ от дальней опоры. " if needed(s)==7 else "Только дочь пролезет к засову на той стороне. ")+"Мать с больной ногой. Надо усадить её здесь и встретить там. Выбери пассажира."
			for i in 3:Menu.button(h,m,"p"+str(i),NAMES[i] if not safe&(1<<i) else "На месте",i*198-198,188,286,not safe&(1<<i))
	s.reader._fit(h,hint(s),m.x,p.y+37,610,h.HIGHLIGHT,h.TITLE,28)
	s.reader._paragraph(h,words,p+Vector2(34,64),590,182)
	if s.field.note!="":s.reader._fit(h,s.field.note,m.x,p.y+351,610,h.GOLD,h.BODY,18)
	Menu.button(h,m,"resume","К герою",-201,176,416,false)
	if s.g.wild.active and not s.g.wild.danger():Menu.button(h,m,"map","К цели",-14,166,416)
	if mode<0:Menu.button(h,m,"battle","Обычный путь",186,218,416,false)
	elif riding<0 and safe==0 and near(s):Menu.button(h,m,"undo","Сменить способ",162,278,416,false)

class Art extends "res://craft24/geometry.gd":
	const RED:=Color("a32b4e")
	func frame59(done:int,far:bool,bits:int,landed:int)->Mesh:
		rng.seed=5913
		for x:float in S:
			var leg:=X*x*.68
			rod(leg,leg+U*1.77,.088,OAK,WOOD,8)
			rod(leg+Z*.49,leg+U*.77,.059,BRONZE,METAL,7)
			rod(leg-Z*.36,leg+U*.64,.049,BRONZE,METAL,7)
			jewel(leg.x,1.81,0.,.093,BRASS,METAL)
		rod(Vector3(-.82,1.57,0.),Vector3(.82,1.57,0.),.091,BRASS,METAL,9)
		rod(Vector3(0.,1.57,-.13),Vector3(0.,1.57,.13),.197,IRON,METAL,10)
		for i in 3:
			var point:=Vector3((i-1)*.392,.51,.23)
			rod(U*1.53,point,.02,IVORY,CLOTH,6)
			if done==1 or landed&(1<<i):
				stone(point,Vector3(.103,.068,.072),RED,CLOTH,7)
				rod(point,point+X*.076-U*.27,.031,RED,CLOTH,6)
			elif bits&(1<<i):stone(point,Vector3(.098,.165,.112),BRASS,METAL,7)
		if done==0:
			ashlar(Vector3(0,.23,.21),Vector3(.47,.23,.26),.06,OAK,WOOD)
			for x:float in S:ashlar(Vector3(.27*x,.24,.21),Vector3(.044,.244,.278),.02,BRASS,METAL)
		elif done<0 and far:
			ashlar(Vector3(0,.16,.18),Vector3(.51,.07,.35),.024,OAK,WOOD)
			for z:float in S:rod(Vector3(-.51,.46,z*.35+.18),Vector3(.51,.46,z*.35+.18),.047,BRONZE,METAL,8)
		elif done<0:
			rod(Vector3(-.95,.78,0.),Vector3(.68,.78,0.),.13,IRON,METAL,9)
			rod(Vector3(-.95,.78,0.),Vector3(-.95,1.03,.19),.04,BRASS,METAL,8)
		return finish()
