extends RefCounted
# The lever opens the real gate first. What holds the dragon behind it is a
# current. The two bypasses depend on a measured volume or the order in
# which we ground the poles, never on an audio cue or a countdown.
const Menu=preload("res://saga/watch16.gd")
const MOTHER:="heart55_grille"
const WELL:="heart55_well"
const INLET:="heart55_in"
const OUTLET:="heart55_out"
const TITLES:=["Соль на прутьях","Земля под крылом"]
const LORE:=[
	"Вода сбежала с решётки, оставив белую кайму. Драконица провела по ней когтем. «Две бороздки, Лаит. Одну за каждого, кто меня ждал».",
	"В медном витке застряло маховое перо. Драконица укрыла им ладонь Алексея. «Расскажешь им, что я и сама когда-то не умела летать?»"]
var way:=-1
var large:=0
var small:=0
var earth:=0
var charged:=false

func reset():
	way=-1
	large=0
	small=0
	earth=0
	charged=false

func write(cfg):
	cfg.set_value("saga","heart55",[way,large,small,earth,charged])

func read_save(s,cfg):
	reset()
	if s.current()!=55 or s.receipt or not s.field.step:return
	var a=cfg.get_value("saga","heart55",[])
	if not a is Array or a.size()!=5 or not a[0] is int or a[0] not in [0,1]:return
	if not a[1] is int or not a[2] is int or not a[3] is int or not a[4] is bool:return
	if a[0]==0:
		if a[1] not in range(6) or a[2] not in range(4) or a[3]!=0:return
		if a[4] and a[1]!=volume(s):return
		if a[1] not in [0,5] and a[2] not in [0,3]:return
	elif a[3] not in [0,1,2] or a[1]!=0 or a[2]!=0 or a[4]!=(a[3]==2):return
	way=a[0]
	large=a[1]
	small=a[2]
	earth=a[3]
	charged=a[4]

func volume(s)->int:
	return 2 if s.answers[54]==0 else 4

func first(s)->String:
	return INLET if s.answers[54]==1 else OUTLET

func echo(s)->String:
	var trail:="Белые следы ведут на стену." if s.field.choice[55]==0 else "Лаит затянул на запястье медь с привода."
	if s.traces.get(55)==0:trail+=" Сердце под кожей."
	if s.traces.get(55)==1:trail+=" Враг унёс слепок."
	return trail+(" Звякнул бубенец." if s.deeds.get(55)==0 else " Запел шёлк.")

func begin(s):
	s._locate()
	s.g.note(hint(s),4.)

func here(l)->bool:
	return l.active and l.kind=="dungeon" and l.region==19 and not l.annex and not l.vault and l.level==0

func route(l)->String:
	if l.g.in_city:return "gate"
	if l.w.active:return "depth"
	if l.kind=="siege":return "battle"
	if l.kind=="city" and l.region==19:return "dungeon"
	if not here(l):return "backdoor" if l.annex else "exit"
	if not l.done("secret"):return "secret"
	if charged or way<0:return MOTHER
	if way==0:return WELL
	var origin:=first(l.g.saga)
	return origin if earth==0 else (OUTLET if origin==INLET else INLET)

func hint(s)->String:
	match route(s.g.locals):
		"secret":return "Рычаг  ·  открыть тайник"
		MOTHER:return "Драконица  ·  за прутьями" if not charged else "Лаит  ·  последняя печать"
		WELL:return "Рассол  ·  две чаши"
		INLET:return "Медный рог  ·  у входа"
		OUTLET:return "Железный шип  ·  у спуска"
	return "Мёртвые земли  ·  первый ярус"

func install(l):
	if not here(l):return
	var s=l.g.saga
	var done:int=s.field.choice.get(55,-1)
	var active:bool=s.current()==55 and s.field.playing(s) and l.done("secret")
	for key in [MOTHER,WELL,INLET,OUTLET]:
		var keep:bool=key==MOTHER and done>=0
		if not keep and (not active or (key!=MOTHER and (way<0 or charged or (key==WELL)!=(way==0)))):
			if l.sites.has(key):
				if l.target==key:l.stop()
				s.field.cup._clear(l,key)
			continue
		var rev:=hash([way,large,small,earth,charged,done,s.deeds.get(55,-1),s.decision])
		if l.sites.has(key) and l.sites[key].get("rev")==rev:continue
		var anchor:Vector2=l.sites.secret.pos
		var shape:Mesh
		var nameplate:String
		match key:
			WELL:
				nameplate="Две чаши"
				anchor=l.sites.chest2.pos
				shape=Art.new().brine(large,small)
			INLET,OUTLET:
				nameplate="Медный рог" if key==INLET else "Железный шип"
				anchor=l.data.start if key==INLET else l.sites.down.pos
				shape=Art.new().rod_end(key==INLET,earth==1 and key==first(s))
			MOTHER:
				nameplate=TITLES[done] if done>=0 else "Клетка драконицы"
				shape=Art.new().cage(done,charged,s.deeds.get(55,-1))
		var at:Vector2=l.sites[key].pos if l.sites.has(key) else s.fittings.position_at(l,anchor)
		s.field.cup._prop(l,key,nameplate,at,Vector2.ZERO,shape)
		l.sites[key].rev=rev

func use(l,key:String)->bool:
	if not key in [MOTHER,WELL,INLET,OUTLET] or not here(l) or not l.near(key):return false
	var s=l.g.saga
	if s.field.choice.has(55):l.g.note(LORE[s.field.choice[55]],5.)
	elif s.current()==55 and s.field.playing(s) and not l.danger():
		if route(l)!=key:l.g.note(hint(s),4.)
		else:
			s.field.note=""
			s.open()
			if key==MOTHER:
				var line:="Подай руку. Я не вижу, куда ступать." if charged else "Он обещал вывести меня к детям. Почему здесь до сих пор пахнет железом?"
				s.g.trail.speech.say(s.g.trail,line,"Драконица")
	return true

func near(s)->bool:
	var l=s.g.locals
	return here(l) and not l.danger() and l.near(route(l)) and route(l) in [MOTHER,WELL,INLET,OUTLET]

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
	if not near(s):return
	if k=="return" and way>=0 and not charged:
		reset()
		leave(s)
		return
	match route(l):
		MOTHER:
			if k in ["salt","copper"] and way<0:
				way=int(k=="copper")
				leave(s)
			elif k=="hand" and charged:
				f.choice[55]=way
				f.reset()
				s.count=s.needed()
				s._complete()
				install(l)
				s.g.ring(l.sites[MOTHER].pos,1.31,Color("61d9ca"),.58)
			return
		WELL:
			match k:
				"fill":large=5
				"drain":small=0
				"pour":
					var take:=mini(3-small,large)
					if take==0:f.note="Большая пуста или малая полна."
					large-=take
					small+=take
				"dip":
					if large!=volume(s):f.note="В большой чаше нужно ровно %d меры."%volume(s)
					else:
						charged=true
						leave(s)
						return
				_:return
		INLET,OUTLET:
			if k not in ["coil","grit"]:return
			var inlet:=route(l)==INLET
			if (k=="coil")==inlet:
				earth+=1
				charged=earth==2
				leave(s)
				return
			f.note="Глина в медной петле рассыплется." if inlet else "Провод сползает по острию. Забей влажную глину."
	install(l)
	s.g.save_game()
	s.g.hud.queue_redraw()

func draw(h,s,p:Vector2):
	var l=s.g.locals
	var m:=p+Vector2(329,0)
	var words:="Зверинец в Курганах забвения, первый ярус. Подними решётку рычагом. Рядом с ним осмотри клетку драконицы."
	var height:=178
	if near(s):
		match route(l):
			MOTHER:
				if charged:
					words="Лаит ломает печать. Мать шагает прямо в стену. «Дай мне ощупать его руку. Я не вижу». "
					words+=["Чехол глушит удары камня.","За воротами бросились за слепком.","Сердце бьётся у самых прутьев."][posmod(s.decision,3)]
					Menu.button(h,m,"hand","Протянуть руку",0,330)
				else:
					words="«Он обещал вывести меня к детям. Почему здесь до сих пор пахнет железом?» Алексей убирает лом. «Ток бьёт в Сердце. Смочим шов рассолом или отведём заряд в землю?»"
					Menu.button(h,m,"salt","Смочить шов",-147,278)
					Menu.button(h,m,"copper","Заземлить",147,278)
			WELL:
				height=123
				words=("Слеза смочила два из четырёх швов. " if volume(s)==2 else "На решётке четыре сухих шва. ")+"Набери в большую чашу %d меры. Переливай в малую до краёв. Опустошить можно лишь малую."%volume(s)
				for j in 2:
					var count:=large if j==0 else small
					var total:=5 if j==0 else 3
					var a:=m+Vector2(292*j-149,215)
					for i in total:
						h.draw_rect(Rect2(a+Vector2(i*43-total*21.5,-17),Vector2(39,31)),Color("56bfc0") if i<count else Color("495461"))
				Menu.button(h,m,"fill","Набрать 5",-228,144)
				Menu.button(h,m,"pour","Перелить",-76,144)
				Menu.button(h,m,"drain","Слить",76,144)
				Menu.button(h,m,"dip","Смочить",228,144)
			INLET,OUTLET:
				words=("Посыльный Лены отметил на карте медный рог. " if first(s)==INLET else "В оковах гудит железный шип. ") if earth==0 else "На ладони остаётся чёрный след от первого зажима. "
				words+="Продень провод через петлю. На острие утрамбуй глину. "
				words+="На роге висит петля." if route(l)==INLET else "Остриё уходит в песок."
				Menu.button(h,m,"coil","Продеть",-147,278)
				Menu.button(h,m,"grit","Утрамбовать",147,278)
	elif l.active and route(l) in [WELL,INLET,OUTLET,MOTHER]:words="На плане выбери «"+l.sites[route(l)].title+"». Алексей останется рядом с матерью."
	s.reader._fit(h,hint(s),m.x,p.y+37,610,h.HIGHLIGHT,h.TITLE,28)
	s.reader._paragraph(h,words,p+Vector2(34,64),590,height)
	if s.field.note!="":s.reader._fit(h,s.field.note,m.x,p.y+352,610,h.GOLD,h.BODY,18)
	Menu.button(h,m,"resume","К герою",-201,176,416,false)
	if s.g.wild.active and not s.g.wild.danger():Menu.button(h,m,"map","К цели",-14,166,416)
	if way<0:Menu.button(h,m,"battle","Обычный путь",186,218,416,false)
	elif not charged and near(s):Menu.button(h,m,"return","Сменить способ",162,278,416,false)

class Art extends "res://craft24/geometry.gd":
	const PLUM:=Color("57334e")
	const TEAL:=Color("59dbd1")
	const VEIN:=Color("c9a976")

	func cage(done:int,cut:bool,deed:int)->Mesh:
		rng.seed=5514
		var bar:=BRASS if done==0 else IRON
		for y in [.17,1.71]:
			var p:=Vector3(-.82,y,-.36)
			var q:=Vector3(.82,y,-.36)
			rod(p,q,.075,BRONZE,METAL,8)
			for v:float in S:
				var edge:=Vector3(v*.82,y,0)
				rod(edge-Z*.36,edge+Z*.47,.067,BRASS,METAL,8)
		for v:float in S:
			for i in 3:
				var p:=Vector3(v*.82,0,-.36+i*.416)
				rod(p,p+U*1.85,.043,bar,METAL,7)
				jewel(p.x,1.88,p.z,.067,TEAL if cut else BRASS,LIGHT if cut else METAL)
		if done<0:
			var snout:=Vector3(0,1.28,.28) if cut else Vector3(0,.89,.385)
			var jaw:=snout+Z*.31-U*.114
			stone(Vector3(-.145,.427,-.106),Vector3(.485,.323,.536),PLUM,CLOTH,10,.025)
			stem([Vector3(-.17,.394,.09),Vector3(-.324,.75,.024),snout-Z*.08],[.258,.217,.173],PLUM,CLOTH,9,.05)
			stone(snout,Vector3(.342,.278,.327),PLUM,CLOTH,10,.019)
			stone(jaw,Vector3(.217,.124,.249),VEIN,CLOTH,9,.023)
			stone(jaw-U*.118,Vector3(.187,.053,.226),PLUM,CLOTH,8,.019)
			for v:float in S:
				var cheek:=snout+X*(v*.21)
				stem([cheek+U*.15,cheek+X*v*.165+U*.32-Z*.19,cheek+X*v*.235+U*.411-Z*.49],[.119,.082,.006],IVORY,STONE,7)
				rod(cheek+Z*.25,cheek+Z*.18+X*(v*.086)+U*.028,.019,IVORY,STONE,6)
				var foot:=Vector3(v*.469,.19,.29)
				stone(foot,Vector3(.16,.136,.262),PLUM,CLOTH,8,.025)
				for i in 3:
					var p:=foot+X*(i-1)*.078+Z*.21
					rod(p,p+Z*.17-U*.096,.041,IVORY,STONE,6,.004)
				var wing:=Vector3(v*.592,1.22,-.119)
				for i in 4:
					var tip:=wing+X*v*.141+Z*.138*(i-2)-U*(.44+i*.112)
					face([foot,wing,tip],ROSE if i%2 else PLUM,CLOTH)
					rod(wing,tip,.024,VEIN,CLOTH,6,.004)
				rod(wing,foot,.044,PLUM,CLOTH,7)
				if not cut:
					var a:=Vector3(v*.39,.27,.67)
					rod(a,a+U*1.339,.024,TEAL,LIGHT,7)
			jewel(.61,1.37,.637,.17,DARK,GLASS)
			trim(.61,1.37,.713,.34,.51,VEIN)
		else:
			for i in 2:
				var side:float=S[i]
				if done==0:
					for j in 12:
						var at:=Vector3(side*.231+sin(j*.41)*.13,.059,.108+.057*j)
						stone(at,Vector3(.058,.026,.08),IVORY,STONE,5,.174)
				else:
					var p:=Vector3(-.34,.49,.27)
					var b:=Vector3(.19,1.45,.39)
					if i==0:rod(p,b,.027,IVORY,STONE,6,.012)
					for j in 12:
						var at:=p.lerp(b,j/12.)
						var tip:=at+X*side*sin((j+1)*.239)*.225+U*(j*.005+.121)
						face([at,tip,at+U*.109+X*.059],ROSE if j%2 else PLUM,CLOTH)
					stem([Vector3(side*.79,.46,.49),p-X*.08,p+U*.24,Vector3(side*.81,1.35,-.32)],[.023,.031,.026,.021],BRASS,METAL,6)
			if deed==1:flag(-.8,1.71,.38,.529,.74,TEAL)
			elif deed==0:
				rod(Vector3(-.79,1.8,.42),Vector3(-.79,1.39,.42),.019,VEIN,WOOD,6)
				ring(-.79,.42,1.17,.19,1.39,.074,BRASS,METAL,10)
				jewel(-.79,1.15,.42,.061,VEIN,METAL)
		return finish()

	func brine(large:int,small:int)->Mesh:
		rng.seed=5518
		for i in 2:
			var x:=.421 if i else -.398
			var r:=.26 if i else .422
			var k:=small if i else large
			var total:=3 if i else 5
			band(x,0,.3,r*.738,.66,IRON,METAL,13)
			ring(x,0,.569,r*.56,.937,r,BRONZE,METAL,13)
			band(x,0,.94,r+.014,.047,BRASS,METAL,13)
			band(x,0,.971,r-.022,.022,TEAL if k else DARK,WATER,13)
			for j in total:
				jewel(x,.122+j*.109,r*.706,.051,TEAL if k>j else BRONZE,LIGHT if k>j else METAL)
		return finish()

	func rod_end(loop:bool,live:bool)->Mesh:
		rng.seed=5516
		band(0,0,.125,.31,.27,BRONZE,METAL,11)
		if loop:
			rod(Vector3.ZERO,U*1.114,.071,BRONZE,METAL,9)
			for j in 16:
				var a:=TAU*j/16.
				var b:=a+TAU/16.
				rod(Vector3(sin(a),cos(a),0)*.289+U*1.38,Vector3(sin(b),cos(b),0)*.289+U*1.38,.044,BRASS,METAL,6)
		else:
			rod(Vector3.ZERO,U*1.492,.187,IRON,METAL,9,.007)
			for j in 6:stone(polar(0,.147,0,.285,TAU*j/6.),Vector3(.16,.214,.184),OAK,STONE,6)
		if live:
			for j in 5:band(0,0,.51+.106*j,.149,.042,TEAL,LIGHT,9)
		return finish()
