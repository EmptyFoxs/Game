extends RefCounted
# The bowstring comes from the normal, guarded floor chest. The second lead
# belongs to the resin gatherer, irrespective of the promise made at the trap.
const Figure=preload("res://portraits/figure.gd")
const STOPS=[Vector2(-13,14),Vector2(-18,-2),Vector2(10,-12)]
const LABELS=["Ель · чашка у корня","Ель · надрез на коре","Таали · край облавы"]
const TITLES=["Две пустые петли","Белая тропа"]
const LORE=["Таали отпустила тетиву по пальцу. Два зверя вышли из петель. Один ещё долго не уходил, пока в траве не отозвался второй.","Таали разделила тетиву на белые нити. Теперь тропу можно пройти в сумерках. Там, где кончаются метки, начинается цепь загонщиков."]
var string_taken:=false
var resin:=0
var lead:=-1
var hold:=0
var tied:=0
var plan:=-1

func reset():
	string_taken=false
	resin=0
	lead=-1
	hold=0
	tied=0
	plan=-1

func write(cfg):
	cfg.set_value("saga","taali34",[string_taken,resin,lead,plan,hold,tied])

func read_save(s,cfg):
	if s.current()!=12 or not s.field.step or s.receipt:return
	var a=cfg.get_value("saga","taali34",[])
	if not a is Array or a.size()!=6 or not is_same(a[0],true):return
	string_taken=true
	if not a[1] is int or a[1] not in range(4):return
	resin=a[1]&s.field.bits
	if resin!=3 or not s.field.bits&4:return
	if not a[2] is int or a[2] not in [0,1] or s.decision not in [-1,a[2]]:return
	lead=a[2]
	if not a[3] is int or a[3] not in [0,1]:return
	plan=a[3]
	if a[4] is int and a[4] in [0,1,2]:hold=a[4]
	if a[5] is int and a[5] in range(4):tied=a[5]

func chest(s):
	var l=s.g.locals
	if not l.active or l.kind!="dungeon" or l.region!=4 or l.vault or l.annex or l.level!=0 or not l.done("chest") or not l.near("chest"):return
	string_taken=true
	s.g.save_game()

func goal()->int:
	if plan==1 and tied!=3:return int(tied==1)
	if resin==3:return 2
	return int(resin==1)

func hint()->String:
	if plan==1 and tied!=3:return LABELS[goal()]+" · белая нить"
	if not string_taken:return "Зелёный лес · сундук первого яруса"
	return LABELS[goal()]+" · смола %d/2"%((resin&1)+((resin>>1)&1)) if resin<3 else LABELS[2]

func _leave(s):
	s.g.panel("")
	s.g.note(hint(),4.)

func _finish(s):
	if lead not in [0,1] or s.decision not in [-1,lead] or plan not in [0,1] or tied!=3:return
	s.trace_count=s.trace_needed()
	s.decision=lead
	s.field.choice[12]=plan
	var promise:=plan
	s.field.reset()
	s._resolve(promise)
	s.g.wild.refresh()

func snag(s)->int:
	# The master threaded the left pin. The overseer laid his stamped
	# wire across the other one. Neither solution depends on colour.
	return int(s.field.choice.get(11,0)==1)

func act(s,j:int,key:String):
	var f=s.field
	if not string_taken or j<0 or not f.bits&(1<<j):return
	f.note=""
	if j<2:
		if not resin&(1<<j):
			if key not in ["bark","bowl"]:return
			if key!=["bowl","bark"][j]:f.note="Волокна крошатся. Нужна прозрачная смола."
			else:
				resin|=1<<j
				_leave(s)
		elif plan==1 and key=="flag" and not tied&(1<<j):
			tied|=1<<j
			_leave(s)
		else:return
	elif resin!=3:return
	elif lead<0:
		if key not in ["mend","stamp"]:return
		var side:=int(key=="stamp")
		if s.decision not in [-1,side]:return
		lead=side
	elif plan<0:
		if key not in ["loose","warn"]:return
		plan=int(key=="warn")
		if plan==1:_leave(s)
	elif tied==3 and key=="hand":
		_finish(s)
		return
	elif plan==0 and tied!=3:
		if key in ["left","right"]:
			var pin:=int(key=="right")
			if tied&(1<<pin):return
			hold=pin+1
		elif key=="ease":
			var expected:=snag(s) if not tied else 1-snag(s)
			if hold!=expected+1:f.note="Пружина тянет другую петлю. Удержи её сверху."
			else:
				tied|=1<<expected
				hold=0
		else:return
	else:return
	s.g.wild.refresh()
	s.g.save_game()

func _button(h,m:Vector2,key:String,label:String,x:float,y:float,width:float,bright:=false):
	h.button("saga_field_"+key,label,m+Vector2(x,y),width,bright,63)

func _wires(h,m:Vector2,top:int):
	var wood:=Color("855644")
	h.draw_line(m+Vector2(-214,-34),m+Vector2(214,-34),wood,13.,true)
	for side in [1-top,top]:
		var x:float=side*244.-122.
		var open:bool=(tied&(1<<side))!=0
		var a:=m+Vector2(x,-34)
		var b:=m+Vector2(-x,24)
		var tint:Color=h.BLUE if hold==side+1 else h.IVORY
		h.draw_circle(a,10,h.GOLD)
		if open:
			h.draw_line(a,a+Vector2(0,49),wood,5.,true)
			h.draw_arc(a+Vector2(0,61),15,-1.,3.,11,h.GOLD,4.,true)
		else:
			h.draw_line(a,b,Color("221d23"),16.,true)
			h.draw_line(a,b,tint,6.,true)
			h.draw_arc(b+Vector2(0,15),15,0.,TAU,18,tint,5.,true)
			if hold==side+1:h.draw_circle(a,16,h.BLUE,false,4.,true)

func draw(h,s,p:Vector2,j:int):
	var f=s.field
	var m:=p+Vector2(329,0)
	var r=s.reader
	var text:=""
	var title:=hint()
	var height:=123
	if not string_taken:
		text="Эрик  ·  Разведчики спрятали запасную тетиву в первом сундуке. Открой план подземелья в Зелёном лесу и ищи «Открыть сундук»."
	elif j<0 or not f.bits&(1<<j):
		text="На поверхности поищи две ели у дороги. Таали держит древко стрелы обеими руками. Прежде чем менять натяжение, укрепи лук." if resin<3 else "Выйди к отмеченному месту. Не спеши снимать петли, пока Таали не держит второй конец."
	elif j<2:
		title=LABELS[j]
		if not resin&(1<<j):
			text="Смола стекла по стволу в жестяную чашку. На коре одна пыль." if j==0 else "На краю надреза набухла капля. Чашку у корня затопило дождём."
			_button(h,m,"bowl","Из чашки",-143,251,268)
			_button(h,m,"bark","С коры",143,251,268)
		elif plan==1 and not tied&(1<<j):
			text="Силок под старой хвоей. Повесь белую нить над самой петлёй, чтобы на тропе её заметили даже в темноте."
			_button(h,m,"flag","Отметить силок",0,254,382,true)
		else:text="Проверь следующую метку. "+hint()+"."
	elif resin!=3:
		text="Таали  ·  Не трогай стрелу! Дерево у гнезда лопнуло. Принеси каплю смолы из каждой рощи. Одной я заклею трещину."
	elif lead<0:
		text="Таали  ·  Моей хватило. Вторую оставим мальчишке? Или сделаем слепок клейма с западни? Тогда узнаем, кто за ней вернётся."
		if s.decision!=1:_button(h,m,"mend","Укрепить лук следопыта",0,237,500,true)
		if s.decision!=0:_button(h,m,"stamp","Снять слепок клейма",0,312,500)
	elif plan<0:
		text="Таали  ·  У нас одна тетива. Я могу принять на неё обе пружины, пока ты снимешь петли. Или распустим её на нити и обозначим опасную тропу."
		_button(h,m,"loose","Ослабить петли",0,237,500,true)
		_button(h,m,"warn","Пометить силки",0,312,500)
	elif tied==3:
		text="Таали  ·  Шевелятся оба. Видишь? Один прихрамывает, но идёт. Передай Кириллу, что на той стороне загонщики." if plan==0 else "Таали  ·  Белые нити видны от ручья до дороги. Выведу отряд сама. Беги к Кириллу, пока цепь не сомкнулась."
		r._fit(h,"Следопыт проверяет починенный лук." if lead==0 else "На смоле застывает клеймо загонщика.",m.x,m.y+210,590,h.GOLD,h.BODY,20)
		_button(h,m,"hand","К облаве",0,265,348,true)
	elif plan==1:
		text="Отметь обе петли у елей и вернись. Сейчас видна "+("одна нить." if tied else "только хвоя.")
	else:
		title="Силки · последний узел" if tied else "Силки · две пружины"
		text=("Сверху шнур мастера. Прижми левый колышек и ослабь петлю." if snag(s)==0 else "Клеймо сверху справа. Удержи правый колышек и ослабь петлю.") if not tied else "Удержи второй колышек. Открытый конец уже в руках Таали."
		height=76
		var top:=snag(s) if not tied else 1-snag(s)
		_wires(h,m+Vector2(0,188),top)
		if not tied&1:_button(h,m,"left","Левый",-194,298,178,hold==1)
		_button(h,m,"ease","Ослабить",0,298,185,true)
		if not tied&2:_button(h,m,"right","Правый",194,298,178,hold==2)
	r._fit(h,title,m.x,p.y+36,606,h.HIGHLIGHT,h.TITLE,29)
	r._paragraph(h,text,p+Vector2(34,62),590,height)
	if f.note!="":r._fit(h,f.note,m.x,m.y+356,605,h.GOLD,h.BODY,18)
	_button(h,m,"resume","К герою",-202,415,177)
	if s.g.wild.active and not s.g.wild.danger():_button(h,m,"map","К цели",-10,415,172,true)
	if not string_taken:_button(h,m,"battle","Обычный путь",193,415,211)

func visible(s,item:Dictionary,done:int):
	var w=s.g.wild
	var j:int=item.mark
	var root:Node3D=item.node
	var finished:=done>=0
	var result:=done if finished else plan
	var amber:=finished or (resin&(1<<j))!=0
	var wire:=3 if finished else tied
	var resin_use:int=s.traces.get(12,-1) if finished else lead
	var version:=((result+1)*4+wire)*8+int(amber)*4+resin_use+1
	if item.get("revision",-1)==version:
		if j==2 and w.pos().distance_squared_to(item.pos)<144.:
			var now:float=w.travel_time
			var dt:=clampf(now-item.get("pulse",now),0.,.2)
			item.pulse=now
			if dt>0.:root.get_node("Cast_Таали").animate(dt)
		return
	item.revision=version
	for child in root.get_children():child.free()
	var prop:=MeshInstance3D.new()
	prop.name="Snares"
	prop.material_override=w.places._material
	prop.mesh=Art.new().make(j,amber,result,wire,resin_use)
	root.add_child(prop)
	if j==2:
		var actor:=Figure.new()
		root.add_child(actor)
		actor.make("Таали")
		actor.position=Vector3(.94,0,-.56)
		actor.rotation.y=-.88
		if finished and result==0:
			var hares:=Hares.new()
			hares.hare(Vector3(-.84,0,-.398),Color("bd8252"),.91)
			hares.hare(Vector3(-1.19,0,.033),Color("aea89c"),.76)
			hares.place(root,"Hares")
	item.title=TITLES[result] if finished else LABELS[j]

# The pair can await the player's return without two additional rigs.
class Hares extends "res://portraits/facets.gd":
	func hare(at:Vector3,coat:Color,k:float):
		var jaw:=at+Vector3(0,.363,.276)*k
		orb(at+Vector3(0,.215,-.036)*k,Vector3(.207,.227,.344)*k,coat,9,6)
		orb(jaw,Vector3(.151,.163,.164)*k,coat.lightened(.095),9,6)
		orb(at+Vector3(0,.212,-.361)*k,Vector3.ONE*.091*k,IVORY,7,4)
		for n:float in [-1.,1.]:
			var ear:=jaw+Vector3(n*.073,.103,-.034)*k
			var tip:=ear+Vector3(n*.071,.293,-.122)*k
			profile([ear,ear.lerp(tip,.61),tip],[.046,.067,.013],[.035,.038,.01],coat,7)
			rod(ear+Vector3.BACK*.037,ear.lerp(tip,.85)+Vector3.BACK*.037,.026,.007,Color("bf8578"))
			orb(jaw+Vector3(n*.103,.016,.113)*k,Vector3.ONE*.024,INK,6,4)
			orb(at+Vector3(n*.136,.14,-.183)*k,Vector3(.11,.145,.168)*k,coat.darkened(.12),8,5)
			orb(at+Vector3(n*.104,.079,.194)*k,Vector3(.061,.076,.147)*k,coat.lightened(.21),7,4)
		orb(jaw+Vector3(0,-.027,.147)*k,Vector3(.06,.046,.048)*k,IVORY,8,4)
		pearl(jaw+Vector3(0,.006,.19)*k,.021,INK)

class Art extends "res://wild/places/atelier.gd":
	func loop(at:Vector3,open:bool):
		for n in (8 if open else 12):
			rod(polar(at.x,at.y,at.z,.228,n*TAU/12.),polar(at.x,at.y,at.z,.228,(n+1)*TAU/12.),.023,IVORY,CLOTH,5)
	func make(site:int,taken:bool,state:int,wires:int,amber:int)->Mesh:
		rng.seed=34120+site
		if site!=2:
			rod(Vector3.ZERO,Vector3(.03,2.107,-.073),.151,BEAM,WOOD,9,.043)
			for tier in 3:
				var y:=.78+tier*.428
				for n in 6:
					var a:=TAU*n/6.+tier*.45
					var tip:=polar(.0,y+.039,0,.698-tier*.127,a)
					rod(Vector3(0,y+.31,0),tip,.058,OAK,WOOD,5,.017)
					for m in 3:
						var p:=Vector3(0,y+.31,0).lerp(tip,.28+m*.171)
						rod(p,tip+Vector3(.036*m,-.194+m*.055,.027),.158,vary(PINE,.79,1.32),CLOTH,6,.012)
			rod(Vector3(0,1.628,-.06),Vector3(.03,2.379,-.073),.351,PINE,CLOTH,8,.011)
			band(-.234,.215,.081,.189,.18,IRON,METAL,11)
			band(-.234,.215,.259,.169,.021,DARK,METAL,11)
			if not taken:jewel(.015 if site else -.236,.571 if site else .31,.175,.102,FIRE,LIGHT)
			if state==1:
				loop(Vector3(.327,.093,.396),false)
				if wires&(1<<site):flag(.311,1.29,.38,.342,.736,IVORY)
		else:
			if amber==0:
				for n in 8:
					var a:=PI*n/8.
					var b:=PI*(n+1)/8.
					rod(Vector3(-.64*cos(a),.13,-.58-sin(a)*.29),Vector3(-.64*cos(b),.13,-.58-sin(b)*.29),.034,OAK,WOOD,7)
				rod(Vector3(-.64,.13,-.58),Vector3(.64,.13,-.58),.013,IVORY,CLOTH,5)
			elif amber==1:
				band(0,-.592,.062,.209,.105,BRASS,METAL,13)
				for n in 3:box((n-1)*.083,.169,-.592,.051,.035,.189,IRON,METAL)
			for n in 2:
				var x:=(n-.5)*.907
				var pin:=Vector3(x,.912,-.169)
				rod(Vector3(x,.01,0),pin,.077,OAK,WOOD,8,.053)
				var freed:bool=state==0 and wires&(1<<n)
				loop(Vector3(-x,.099,.267),freed)
				rod(pin,Vector3(x if freed else -x,.111,.151),.029,IVORY,CLOTH,6)
			rod(Vector3(-.641,1.107,-.174),Vector3(.55,.766,-.19),.034,BRASS,METAL,6)
			rod(Vector3(.55,.766,-.19),Vector3(.817,.693,-.197),.078,IRON,METAL,6,.0)
		return finish()
