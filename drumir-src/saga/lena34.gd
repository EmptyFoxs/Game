extends RefCounted

# The fledglings are calling to a reflection. The player can put out its
# eyes from inside the beam or let Lena pay for news of the mother.
const Menu=preload("res://saga/watch16.gd")
const NEST:="lena54_nest"
const MAIL:="lena54_mail"
const BEAM:="lena54_light"
const AT:=Vector2(-4.65,5.48)
const LOFT:=Vector2(5.52,-3.68)
const LENS:=[Vector2(-4.65,1.62),Vector2(-.26,5.48)]
const TITLES:=["Накрытое гнездо","Плата за дорогу"]
const LORE:=[
	"Вы закрыли оба блика. Лена впервые расслышала, как птенец зовёт второго. «Они и друг друга боялись потерять». Одну слезу она оставила на твоей ладони.",
	"Гонец унёс единственную слезу. На обороте карты Лена вывела каждую чешуйку. «У них ещё нет имён. Как она узнает, кто из них плакал?»"]
const TRACE:=["Люлька без звона","Игла по слезе"]
const ECHO:=["Жрецы относят тихую слезу к гнезду. На подушечке остался отпечаток маленького когтя.","На цепочке вместо подвески качается стрелка. Сквозь камень она указывает на зверинец."]
var phase:=0
var way:=-1
var covered:=0
var parcel:=-1
var glow:MeshInstance3D

func reset():
	phase=0
	way=-1
	covered=0
	parcel=-1
	glow=null

func write(cfg):
	cfg.set_value("saga","lena54",[phase,way,covered,parcel])

func read_save(s,cfg):
	reset()
	if s.current()!=54 or not s.field.step or s.receipt or not s.accounts.told.has(54):return
	phase=1
	var a=cfg.get_value("saga","lena54",[])
	if not a is Array or a.size()!=4 or not a.all(func(k):return k is int):return
	if a[0] not in [2,3,4] or a[1] not in [0,1]:return
	if a[1]==0:
		if a[3]!=-1 or a[2] not in [0,1,2,3]:return
		if a[0]==2 and a[2]!=0:return
		if (a[0]==4)!=(a[2]==3):return
	elif a[2]!=0 or a[3]!=(-1 if a[0]==2 else star(s)):return
	phase=a[0]
	way=a[1]
	covered=a[2]
	parcel=a[3]

func active(s)->bool:return s.current()==54 and s.field.playing(s)
func hollow(s)->int:return (int(s.traces.get(53,-1)==1)+int(s.answers[50]==1))%3
func star(s)->int:return (int(s.answers[50]==1)+int(s.traces.get(53,-1)==0)+1)%3
func ray(s)->int:
	if covered>0:return int(covered==1)
	return int(s.field.choice.get(48)==1)

func echo(s)->String:
	var word:String="На решётке видны две такие же светлые точки. Алексей накрывает их рукавом." if s.answers[54]==0 else "Посыльный успел. На карте Лены крестом помечен привод у зверинца."
	if s.traces.get(54)==1:return word+" Игла смотрит вниз."
	if s.traces.get(54)==0:return word+" В гнезде тихо."
	return word

func begin(s):
	if s.accounts.told.has(54):phase=1
	s._locate()
	s.g.note(hint(s),3.)

func heard(s):
	if phase==0 and s.accounts.told.has(54):
		phase=1
		s.g.save_game()

func hint(s)->String:
	match phase:
		0:return "Лена · у северной башни"
		1:return "Лена · что делать со слезами?"
		2:return "К гнезду · двор замка"
		3:
			if way==1:return "Голубятня · посыльный"
			return "Прикрой северный блик" if ray(s)==0 else "Прикрой восточный блик"
	return "Лена · у гнезда"

func route(l)->String:
	if l.g.in_city:return "gate"
	if l.w.active:return "door"
	if l.kind=="siege":return "battle"
	if l.annex:return "backdoor"
	if l.region!=17 or l.kind!="city":return "exit"
	var s=l.g.saga
	if phase==0:
		var key:String=s.accounts.route(l)
		return key if not key.is_empty() else "companion"
	if phase==1:return "companion"
	if phase==3:return MAIL if way==1 else BEAM
	return NEST

func near(s)->bool:
	var l=s.g.locals
	return active(s) and phase>0 and l.active and l.region==17 and l.kind=="city" and l.near(route(l))

func _hide(l,key:String):
	if not l.sites.has(key):return
	if l.target==key:l.stop()
	l.g.saga.field.cup._clear(l,key)

func _place(l,key:String,title:String,pos:Vector2,state:Array,piece:Mesh):
	_hide(l,key)
	l.g.saga.field.cup._prop(l,key,title,pos,Vector2.ZERO,piece)
	l.sites[key].lena=state

func mark(s)->Vector2:
	return AT.lerp(LENS[ray(s)],.54)

func install(l):
	if not l.active or l.region!=17 or l.kind!="city":return
	var s=l.g.saga
	var doing:=active(s)
	var done:int=s.field.choice.get(54,-1)
	var choice:int=way if doing else done
	var trace:int=s.decision if doing else s.traces.get(54,-1)
	var state:=[phase,choice,covered,parcel,trace,done,s.answers[50] if s.answers.size()>50 else -1]
	if not doing and done<0:_hide(l,NEST)
	elif l.sites.get(NEST,{}).get("lena")!=state:
		var title:String=TITLES[done] if done>=0 else "Птенцы у стекла"
		_place(l,NEST,title,AT,state,Art.new().brood(done,covered,trace,parcel,state[6]))
	if doing and phase==3 and way==0:
		var r:=ray(s)
		if l.sites.get(BEAM,{}).get("lena")!=state:
			_place(l,BEAM,hint(s),mark(s),state,Art.new().light(LENS[r]-mark(s),AT-mark(s)))
			glow=l.root.get_node(BEAM)
	else:
		_hide(l,BEAM)
		glow=null
	if choice==1 and (done>=0 or phase>=3):
		if l.sites.get(MAIL,{}).get("lena")!=state:
			_place(l,MAIL,"Открытая клетка" if done==1 else "Посыльный у голубятни",LOFT,state,Art.new().roost(done==1 or phase==4,trace))
	else:_hide(l,MAIL)

func use(l,key:String)->bool:
	if l.kind!="city":return false
	var s=l.g.saga
	if s.field.choice.has(54) and key in [NEST,MAIL]:
		var n:int=s.field.choice[54]
		l.g.note(LORE[n] if key==NEST else "Под решёткой осталась записка. «Нашёл. Она жива. Крылья целы».",6.)
		if key==NEST:l.g.ring(AT,.78,Color("8ed6e0"),.55)
		return true
	if not active(s) or key not in [NEST,BEAM,MAIL,"companion"]:return false
	if key=="companion" and phase==0:return false
	if key!=route(l):
		l.g.note(hint(s),3.)
		return true
	if key==BEAM:
		l.g.note("Войди в луч между стеклом и гнездом",3.)
		return true
	s.field.note=""
	s.open()
	var phrase:=line(s)
	s.g.trail.speech.say(s.g.trail,phrase.get_slice("  ·  ",1),phrase.get_slice("  ·  ",0))
	return true

func tick(l,p:Vector2):
	var s=l.g.saga
	if not active(s) or phase!=3 or way!=0 or not is_instance_valid(glow):return
	var mid:=mark(s)
	var along:=AT.direction_to(LENS[ray(s)])
	if absf((p-mid).dot(along))>.96 or absf((p-mid).cross(along))>.52:return
	covered|=1<<ray(s)
	if covered==3:phase=4
	l.g.ring(p,.55,Color("88e5db"),.41)
	install(l)
	l.g.note("Один блик погас. Встань перед вторым." if covered!=3 else "Оба блика погасли. У гнезда стало тихо.",4.)
	l.g.save_game()

func line(s)->String:
	if phase==0:return "Выйди на площадь и поговори с Леной. Спроси местных, что они увидели за стеклом."
	if phase==1:
		var preface:="Один всё скрёб стекло? Он видит в нём её глаза." if s.accounts.told.get(54)==1 else "Я уже накрывала их плащом. Они снова лезут к стеклу."
		return "Лена  ·  "+preface+" Закроем отражения? Или заплатим гонцу? Он берёт слезами."
	if phase==2:
		if way==0:return "Лена  ·  Встань между гнездом и зеркальцем, где вижу тебя я. На твоей тени я закреплю ткань. Блеснут ещё раз, и они сорвутся вниз."
		return "Лена  ·  За дорогу просили одну. Сними с подстилки ту, на которой отбилось "+["одно перо.","два пера.","три пера."][star(s)]+" Без неё он не найдёт мать."
	if phase==3:
		if way==0:return "Лена  ·  Встань в полосу света между стеклом и выводком. Прикрой оба блика."
		if s.decision==1:return "Гонец  ·  Игла указывает на зверинец. Возьму одну слезу. Когда прилечу, она увидит своё отражение в ней."
		return "Гонец  ·  Я летаю над зверинцем. Начальник прислал мешок. Зашей его сейчас, пока маленькие не наплакали ещё."
	if way==0:
		if s.decision==0:return "Лена  ·  Оставь тихую слезу с ними. Слышишь? Скребётся уже изнутри. Теперь он учит второго складывать крылья."
		return "Лена  ·  Он подставил мне голову под ладонь. Я ведь тоже звала маму, когда проснулась в чужом доме."
	return "Лена  ·  Я боялась, что придётся отдать всё. Смотри, одна у меня в кулаке. Хочешь, научу тебя различать их голоса?"

func leave(s):
	s.g.panel("")
	s.field.note=""
	install(s.g.locals)
	s.g.save_game()
	s.g.note(hint(s),3.)

func act(s,k:String):
	if k=="map":
		if s.g.locals.active:s.g.locals._menu("sites")
		else:s.field.briar.preview(s)
		return
	if k=="old" and phase<2:
		s.field.reset()
		s._locate()
		s.g.save_game()
		return
	if not near(s):return
	s.field.note=""
	if phase==1 and k in ["cover","send"]:
		phase=2
		way=int(k=="send")
	elif phase==2 and k=="turn":
		phase=1
		way=-1
	elif phase==2 and way==0 and k=="dark":phase=3
	elif phase==2 and way==1 and k in ["0","1","2"]:
		if int(k)!=star(s):
			s.field.note="На этом кристалле другой отпечаток."
			return
		parcel=int(k)
		phase=3
	elif phase==3 and way==1 and k=="sew":phase=4
	elif phase==4 and k=="promise":
		var pick:=way
		s.field.choice[54]=pick
		s.field.reset()
		s._resolve(pick)
		install(s.g.locals)
		return
	else:return
	leave(s)

func draw(h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var text:=line(s)
	if not near(s):
		if phase>0 and not (phase==3 and way==0):text="Следующий шаг  ·  "+hint(s)+". Найди место в городе «Супер-Нова»."
	elif phase==1:
		Menu.button(h,m,"cover","Заслонить глаза",-149,288)
		Menu.button(h,m,"send","Позвать гонца",149,288)
	elif phase==2:
		if way==0:Menu.button(h,m,"dark","Держи ткань",0,338)
		else:
			for n in 3:
				var x:=(n-1)*181
				var pos:=m+Vector2(x,212)
				h.gem(pos,46,h.HIGHLIGHT)
				h.gem(pos,39,Color("31505d"))
				for k in 1+(n+1)%3:
					var c:=pos+Vector2((k-(n+1)%3*.5)*14.,0)
					h.draw_line(c+Vector2(-6,12),c+Vector2(5,-13),h.IVORY,5.,true)
				Menu.button(h,m,str((n+1)%3),"Взять",x,158,303)
	elif phase==3 and way==1:Menu.button(h,m,"sew","Зашить мешочек",0,393)
	elif phase==4:Menu.button(h,m,"promise","Остаться с Леной" if way==0 else "Ждать вестей",0,437)
	s.reader._fit(h,hint(s),m.x,p.y+34,584,h.HIGHLIGHT,h.TITLE,30)
	s.reader._paragraph(h,text,p+Vector2(42,65),578,95 if phase==2 and way==1 else 139)
	if s.field.note!="":s.reader._fit(h,s.field.note,m.x,m.y+356,589,h.GOLD,h.BODY,20)
	Menu.button(h,m,"resume","К герою",-202,171,418,false)
	if s.g.locals.active:Menu.button(h,m,"map","План",0,182,418)
	elif s.g.wild.active and not s.g.wild.danger():Menu.button(h,m,"map","К цели",0,182,418)
	if phase<2:Menu.button(h,m,"old","Обычный путь",205,196,418,false)
	elif phase==2 and near(s):Menu.button(h,m,"turn","Передумать",205,196,418,false)

# Each test in the temple is voluntary. Both signs (ripples and crack)
# are conveyed visually even when speech and effects are muted.
func inspect_act(w,s,k:String):
	var state:int=w.progress.get(217,0)&15
	w.notice=""
	if k in ["0","1","2"]:
		var j:=int(k)
		state=(state&7)|(1<<j)|8
		if j==hollow(s):w.notice="На воде ни круга. Даже Лена перестала шептать."
		else:w.notice="Смотри, как задрожала чаша."
	elif k in ["take0","take1","take2"]:
		var j:=int(k.right(1))
		if state&7!=7:w.notice="Сравни все три чаши."
		elif j!=hollow(s):w.notice="От звона из гнезда снова донёсся писк."
		else:
			w.Night.close(w,s,0)
			return
	else:return
	w.progress[217]=state
	s.g.save_game()
	s.g.hud.queue_redraw()

func inspect_draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var state:int=w.progress.get(217,0)&7
	s.reader._fit(h,"Храм   ·   Тихая слеза",m.x,m.y+38,592,h.HIGHLIGHT,h.TITLE,31)
	s.reader._paragraph(h,"Лена  ·  Коснись каждой слезы над чашей. Возьми ту, от которой вода не дрогнет.",p+Vector2(41,66),576,78)
	for j in 3:
		var x:=(j-1)*190
		var c:=m+Vector2(x,190)
		var touched:bool=state&(1<<j)!=0
		h.draw_arc(c,41,0,PI,24,h.BRASS,6.,true)
		h.gem(c+Vector2(0,-31),17,h.HIGHLIGHT if touched else h.BRASS)
		if touched and j!=hollow(s):
			for n in 3:h.draw_arc(c+Vector2(0,7),9+n*10,0,PI,19,h.HIGHLIGHT,3.,true)
		elif touched:h.draw_line(c+Vector2(-27,8),c+Vector2(27,8),h.HIGHLIGHT,4.,true)
		w.button(h,m,str(j),"Коснуться",x,269,175,touched)
		w.button(h,m,"take"+str(j),"Взять",x,343,175)
	s.reader._fit(h,w.notice,m.x,m.y+413,610,h.GOLD,h.BODY,20)

class Art extends "res://craft24/geometry.gd":
	const MIST=Color("92b1c2")
	const PEARL=Color("c4e8dd")
	const GLOW=Color("85e4ea")
	func tear(at:Vector3,r:float):
		stone(at,Vector3(.71,1.,.71)*r,GLOW,GLASS,9,.01)
		rod(at+U*.2*r,at+U*1.8*r,r*.72,MIST,GLASS,8,.004)
		jewel(at.x,at.y,at.z+.57*r,r*.24,IVORY,LIGHT)

	func tray(result:int)->Mesh:
		rng.seed=5417
		for d in S:
			rod(Vector3(.71*d,0,0),Vector3(.59*d,1.86,0),.07,BRONZE,METAL,7)
			trim(.56*d,1.82,0,.29,.51,BRASS)
		rod(Vector3(-.69,1.69,0),Vector3(.69,1.69,0),.057,BRASS,METAL,7)
		box(0,.78,0,1.5,.12,.57,IVORY,STONE)
		for i in 3:
			var x:=(i-1)*.44
			band(x,0,.84,.09,.08,BRONZE,METAL,9)
			ring(x,0,.92,.091,1.04,.208,BRASS,METAL,10)
			band(x,0,1.04,.203,.02,WATER_BLUE,WATER,10)
			if result<0 or i!=1:
				rod(Vector3(x,1.68,0),Vector3(x,1.47,0),.011,BRASS,METAL)
				tear(Vector3(x,1.31,0),.105)
		if result==0:flag(0,1.72,.15,.69,.58,ROSE)
		if result==1:stem([Vector3(-.31,1.84,.25),Vector3(.25,1.84,.26)],[.066,.001],WATER_BLUE,GLASS,8)
		return finish()

	func fledgling(x:float,resting:bool):
		var old:=start(Vector3(x,.46,0),-x*.94,.84 if x<0 else .67)
		var brow:=Vector3(0,.35,.217) if resting else Vector3(0,.81,.195)
		stone(Vector3(0,.22,0),Vector3(.31,.227,.41),MIST,CLOTH,10,.02)
		stone(brow,Vector3(.24,.246,.26),PEARL,CLOTH,10,.01)
		stem([Vector3(0,.2,0),Vector3(0,.37,.055),brow],[.214,.184,.16],MIST,CLOTH,9)
		stone(brow+Z*.23-U*.04,Vector3(.17,.088,.151),MIST,CLOTH,9,.018)
		for d in S:
			var tip:Vector3=brow+X*d*.148+Z*.199
			if not resting:jewel(tip.x,tip.y,tip.z,.052,FIRE,LIGHT)
			else:rod(tip-U*.02,tip+X*d*.072-U*.024,.016,IRON,METAL,6)
			stem([brow+X*d*.129+U*.11,brow+X*d*.223+U*.296-Z*.133,brow+X*d*.25+U*.35-Z*.261],[.076,.05,.004],IVORY,STONE,7)
			var bend:=Vector3(d*.31,.32 if resting else .59,-.19)
			var root:=Vector3(d*.186,.223,.08)
			stem([root,bend,bend-Z*.28],[.066,.055,.011],MIST,CLOTH,6)
			for k in 4:
				var last:Vector3=bend-Z*(.17+.06*k)-U*(.095*k)+X*d*.041*k
				face([root,bend,last],WATER_BLUE if k%2 else PINE,CLOTH)
				rod(bend,last,.017,PEARL,CLOTH,5,.004)
		stem([Vector3(0,.24,-.215),Vector3(-.23,.14,-.39),Vector3(-.13,.133,-.63),Vector3(.23,.34,-.62)],[.109,.086,.051,.002],MIST,CLOTH,7)
		frame=old

	func brood(done:int,bits:int,trace:int,parcel:int,blanket:int)->Mesh:
		rng.seed=5421
		rich=true
		ring(0,0,.1,.65,.422,.94,BRONZE,WOOD,16)
		band(0,0,.392,.92,.047,ROSE if blanket==0 else PINE,CLOTH,16)
		for j in 17:
			var a:=TAU*j/17.
			stem([polar(0,.177,0,.77,a),polar(0,.37,0,.92,a+.4),polar(0,.47+.08*sin(a*5),0,.98,a+.6)],[.052,.06,.012],BEAM,WOOD,6)
		for d in S:
			fledgling(d*.319,done==0 or (bits&1 if d<0 else bits&2)!=0)
		for i in 3:
			if i!=parcel and done!=1:tear(Vector3(-.39+.39*i,.515,.62),.115)
		if trace==0:tear(Vector3(-.73,.539,.219),.16)
		if trace==1:trim(.748,.529,.18,.32,.46,BRASS)
		if done==0:
			for d in S:rod(Vector3(d*.86,0,-.42),Vector3(d*.86,1.63,-.42),.054,BRONZE,METAL,6)
			for n in 9:
				var x:=1.79*(n/9.-.5)
				var y:=1.54+.18*sin(x*x*3.)
				face([Vector3(x,y,-.56),Vector3(x+.21,y,-.56),Vector3(x+.21,y-.097,.22),Vector3(x,y-.097,.22)],PINE if n%2 else WATER_BLUE,CLOTH)
		if done==1:
			rod(Vector3(.81,0,-.21),Vector3(.81,1.6,-.21),.04,IRON,METAL)
			flag(.81,1.52,-.21,.53,.76,IVORY)
		return finish()

	func light(lens:Vector2,nest:Vector2)->Mesh:
		rng.seed=5402
		var source:=Vector3(lens.x,1.27,lens.y)
		var end:=Vector3(nest.x,.862,nest.y)
		var ground:=source-U*1.27
		rod(ground,source,.037,IRON,METAL,7)
		band(lens.x,lens.y,.037,.22,.11,BRASS,METAL,9)
		stone(source,Vector3(.23,.26,.165),WATER_BLUE,GLASS,9,.01)
		for n in 9:
			var p:=source.lerp(end,(n+1)*.1)
			rod(p,p.lerp(end,.11),.018,GLOW,LIGHT,5,.006)
			jewel(p.x,p.y,p.z,.028,GLOW,LIGHT)
		ring(0,0,.037,.54,.04,.47,GLOW,LIGHT,18)
		return finish()

	func roost(empty:bool,trace:int)->Mesh:
		rng.seed=5419
		var h:=1.726
		for i in 8:
			var p:=polar(0,.77,0,.421,i*TAU/8.)
			rod(p-U*.77,p+U*h*.54,.035,BEAM,WOOD,6)
			rod(p+U*h*.54,U*(h+.411),.027,BRONZE,METAL,6)
		for y in [.39,.79,h]:band(0,0,y,.46,.056,OAK,WOOD,12)
		if not empty:
			stone(Vector3(0,.989,0),Vector3(.158,.129,.256),PEARL,CLOTH,9,.04)
			stone(Vector3(0,1.177,.16),Vector3.ONE*.12,IVORY,CLOTH,8,.013)
			rod(Vector3(0,1.18,.24),Vector3(0,1.16,.38),.044,BRONZE,METAL,6,.004)
		else:
			flag(-.441,1.61,.289,.58,.71,WATER_BLUE if trace==1 else ROSE)
			box(0,.87,0,.34,.06,.25,IVORY,CLOTH)
		return finish()
