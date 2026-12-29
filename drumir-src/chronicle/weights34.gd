extends "res://chronicle/forest34.gd"

const OFFER="Проверить весы"
const INTRO="Взвесить пустые чаны"
enum {LEFT=1, RIGHT, ASK, CRACK, SWAP, WALK, TRACE, RETURN, END}
const TOOL=Vector3(-1.032,.908,.365)
const WEIGHT=Vector3(.77,1.019,.345)
const SOLES=[Vector3(-.914,.26,.516),Vector3(.143,.26,.025),Vector3(1.121,.26,-.488)]
var cursor:=0

func reset():
	stage=0
	data={"tare":0,"sign":0,"soles":0}
	note=""
	held=false
	drift=0.
	cursor=0
func marker()->String:return "witness38" if stage==TRACE else "passage37"
func opening(_t)->int:return LEFT
func title(_t)->String:return ["","Чан у печи","Чан у окна","Имя на чаше","По шву","Подмена","Приказчик у двери","У затонувшей башни","Слепок с каблука","Щепоть соли"][stage]
func hint()->String:
	if stage==TRACE:return "Следуй за приказчиком к затонувшей башне."
	if stage==RETURN:return "Сверь отпечаток подковки с пустой чашей."
	return "Найди равновесие на весах у пустых чанов."
func validate(t):
	data.tare=clampi(data.tare,0,3)
	data.sign=clampi(data.sign,0,3)
	data.soles=clampi(data.soles,0,3)
	if data.tare!=3:stage=LEFT
	elif data.sign!=3 or not t.marsh32.pond:stage=RIGHT
	elif stage==RETURN and data.soles!=3:stage=TRACE
	elif stage==END:stage=ASK
	if stage==WALK:data.soles=0
	cursor=0
func coda(t)->Array:
	return ["Вода вырвалась из трещины." if not t.choice(37) else "Подковка приказчика оставила",
		"Под каждой гирей теснится пруд." if not t.choice(37) else "на весах тот же след, что у башни.",
		"«Утром я записал, сколько весят","чаны. К вечеру в книге вместо цифр",
		"проступили имена утонувших».","Ищи язык набата у башни."]
func speak(t):
	if stage==LEFT:t.speech.say(t,"Да вы сами посмотрите. Дно сухое!","Приказчик")
	elif stage==ASK:t.speech.say(t,"Я узнаю эти буквы. Это я написал. Только я сроду не умел писать.","Приказчик")
	elif stage==END:t.speech.say(t,"Утром я записал, сколько весят чаны. К вечеру в книге вместо цифр проступили имена утонувших.","Приказчик")

func press(t,key:String):
	if stage==ASK:
		if key=="seam":t.mines.start(t,CRACK)
		elif key=="copy":t.mines.start(t,SWAP)
	elif stage in [CRACK,SWAP] and key=="back":t.mines.start(t,ASK)
	elif stage==WALK and key=="follow":t.mines.start(t,TRACE)
	elif stage==TRACE:
		if data.soles==3:
			if key=="return":t.mines.start(t,RETURN)
			return
		if key!="sole"+str(data.soles):
			note="Трещина на подковке растёт с каждым шагом."
			return
		var item=site(t).get_node("Print"+str(data.soles))
		item.scale*=1.18
		data.soles+=1
		note="Слепок готов." if data.soles==3 else "След совпадает."
	elif stage==RETURN and key=="compare":t.mines.resolve(t,1)

func can_drag()->bool:return stage in [LEFT,RIGHT,CRACK,SWAP]
func notch(i:int)->Vector3:return Vector3(-1.032+i*.344,.714,.672)
func handle()->Vector3:return notch(0) if stage in [LEFT,RIGHT] else TOOL
func goal()->Vector3:return notch(6) if stage in [LEFT,RIGHT] else WEIGHT

func balance()->int:return 3 if stage==LEFT else 4

func tilt(t):
	var pivot=site(t).get_node("Beam")
	var angle:float=(balance()-cursor)*.086
	pivot.rotation.z=angle
	for s in [-1,1]:
		var pan=site(t).get_node("Tub"+str(s))
		pan.position=Vector3(.924*s*cos(angle),1.486+.924*s*sin(angle),-.208)
	site(t).get_node("Gift").position=notch(cursor)

func drag(t,p:Vector2):
	if stage not in [LEFT,RIGHT]:
		super.drag(t,p)
		return
	var axis:=point(t,goal())-point(t,handle())
	cursor=clampi(roundi((p-origin).dot(axis)*6./maxf(.001,axis.length_squared())),0,6)
	tilt(t)
func cancel(t):
	if held and stage in [LEFT,RIGHT] and site(t)!=null:
		cursor=0
		tilt(t)
	super.cancel(t)
func release(t):
	if stage not in [LEFT,RIGHT]:
		super.release(t)
		return
	var check:=cursor
	cancel(t)
	if check!=balance():
		note="Вес мал. Сдвинь дальше вправо." if check<balance() else "Перевес. Стрелка ушла влево."
		return
	var first:=stage==LEFT
	if first:data.tare=check
	else:data.sign=check-1
	var found:String=t.marsh32.inspect_pond(0 if first else 1,t.g.watch.night())
	if not first:t.marsh32.inspect_pond(2,t.g.watch.night())
	t.mines.start(t,RIGHT if first else ASK)
	note=found
func complete_drag(t):
	if stage==CRACK:t.mines.resolve(t,0)
	elif stage==SWAP:
		data.soles=0
		t.mines.start(t,WALK)

func lump(p,at:Vector3,copy:bool):
	var prev:Transform3D=p.start(at)
	p.band(0,0,-.151,.193,.277,p.OAK if copy else p.IRON,p.METAL,18)
	p.ring(0,0,.12,.193,.18,.082,p.IRON,p.METAL,18)
	p.band(0,0,-.097,.201,.052,p.BRASS,p.METAL,18)
	p._hoop(Vector3(0,.235,.0),.112,.032,.032,p.BRASS)
	for i in 3:p.box(-.056+.055*i,.063,.186,.018,.084,.026,p.IVORY,p.METAL)
	p.frame=prev

func weigh_house(n,tool):
	boards(n,tool)
	var p:=Pieces.new()
	p.box(0,.526,.352,2.914,.614,.954,p.BEAM,p.WOOD)
	for i in 9:p.box((i-4)*.327,.836,.352,.317,.056,1.058,p.vary(p.OAK),p.WOOD)
	lump(p,WEIGHT,false)
	p.ring(.77,.332,.868,.31,.895,.352,p.COPPER,p.METAL,21)
	p.box(.864,.893,.621,.029,.014,.141,p.IRON,p.METAL)
	tool.part(n,p,"Plinth")

func scale_set(n,tool):
	boards(n,tool)
	var p:=Pieces.new()
	p.band(0,-.208,.223,.104,1.41,p.BRONZE,p.METAL,12)
	p._hoop(Vector3(0,1.488,-.107),.285,.039,.03,p.COPPER)
	p.box(0,1.773,-.06,.031,.173,.08,p.IVORY,p.METAL)
	p.box(0,.532,.67,2.364,.271,.227,p.BEAM,p.WOOD)
	for i in 7:
		var tare_line:bool=stage==RIGHT and i==1
		p.band(notch(i).x,.672,.671,.055 if tare_line else .031,.043,p.CHALK if tare_line else p.BRASS,p.METAL,10)
	tool.part(n,p,"Scale")
	var q:=Pieces.new()
	q.box(0,0,0,2.12,.108,.121,q.BRASS,q.METAL)
	q.rod(Vector3(.0,0,.241),Vector3(.0,.361,.241),.047,q.WINE,q.METAL,8,.008)
	q.jewel(0,0,.24,.079,q.PALE,q.GLASS)
	tool.part(n,q,"Beam",Vector3(0,1.486,-.208))
	for s in [-1,1]:
		var v:=Pieces.new()
		for i in 3:
			var d:=Vector3(cos(TAU*i/3.),0,sin(TAU*i/3.))*.361
			v.rod(Vector3.ZERO,d+Vector3.DOWN*.409,.019,v.BRONZE,v.METAL,6)
		v.band(0,0,-.734,.346,.069,v.IRON,v.METAL,18)
		if (stage==LEFT)==(s<0):
			v.ring(0,0,-.691,.303,-.382,.394,v.COPPER,v.METAL,18)
			v.ring(0,0,-.382,.394,-.382,.354,v.BRASS,v.METAL,18)
			v.ring(0,0,-.382,.354,-.688,.282,v.BRONZE,v.METAL,18)
		else:lump(v,Vector3(0,-.51,0),false)
		tool.part(n,v,"Tub"+str(s),Vector3(s*.924*cos(balance()*.086),1.486+s*.924*sin(balance()*.086),-.208))
	var m:=Pieces.new()
	m.band(0,0,0,.133,.191,m.TEAL,m.METAL,16)
	m.band(0,0,.19,.146,.046,m.BRASS,m.METAL,16)
	tool.part(n,m,"Gift",handle())
	n.get_node("Beam").rotation.z=balance()*.086

func trail_signs(n,tool):
	stream(n,tool)
	var p:=Pieces.new()
	p.rng.seed=3702
	for i in 4:
		for j in 7:p.box((j-3)*.423,.192,(i-1.5)*.428,.416,.111,.417,p.vary(p.SLATE),p.STONE)
	for i in 5:
		p.band(-.99,-.886,.162+i*.231,.428,.217,p.vary(p.SLATE),p.STONE,14)
		if i==4:p.band(-.99,-.886,1.313,.499,.073,p.COPPER,p.METAL,14)
	p._hoop(Vector3(-.99,.924,-.473),.176,.032,.025,p.BRASS)
	tool.part(n,p,"Tower")
	for i in 3:
		var q:=Pieces.new()
		q.band(.0,0,.0,.145,.019,q.TEAL,q.WATER,15)
		q.box(0,.017,.177,.203,.019,.131,q.BLUE,q.GLASS)
		q.box(.0,.039,.214,.164,.016,.044,q.PALE,q.GLASS)
		q.box(.047,.041,.175,.024,.018,.059+i*.051,q.IRON,q.METAL)
		var boot=tool.part(n,q,"Print"+str(i),SOLES[i])
		boot.rotation.y=-1.075
		if stage==TRACE and i<data.soles:boot.scale*=1.18

func setup(t,n):
	var tool=t.weigh.scenery
	if stage==TRACE:
		trail_signs(n,tool)
		return
	if stage in [LEFT,RIGHT]:
		scale_set(n,tool)
		return
	weigh_house(n,tool)
	if stage==WALK:
		speaker(n,"merchant","Clerk",Vector3(1.176,.224,-.366),1.18)
		var lead:=Pieces.new()
		lump(lead,Vector3(.78,1.055,-.149),true)
		for j in 3:
			lead.band(-.774+.491*j,-.346,.226,.107,.017,lead.TEAL,lead.WATER,12)
			lead.box(-.969+.491*j,.244,-.331,.154,.012,.121,lead.BLUE,lead.GLASS)
		tool.part(n,lead,"Decoy")
		return
	if stage in [ASK,RETURN]:
		if stage==ASK:speaker(n,"merchant","Clerk",Vector3(-.858,.227,-.506),.198)
		else:
			var chalk:=Pieces.new()
			chalk.band(0,0,0,.147,.042,chalk.CHALK,chalk.STONE,15)
			chalk.box(.042,.044,.112,.029,.014,.148,chalk.IRON,chalk.METAL)
			tool.part(n,chalk,"Cast",Vector3(-.924,.876,.354))
		return
	var p:=Pieces.new()
	if stage==CRACK:
		p.rod(Vector3(-.371,.0,.073),Vector3(.028,.0,0),.042,p.OAK,p.WOOD,8)
		p.rod(Vector3(.024,-.063,0),Vector3(.024,.195,0),.113,p.IRON,p.METAL,12)
	else:lump(p,Vector3(0,.105,0),true)
	tool.part(n,p,"Gift",handle())

func outcome(t,n):
	var tool=t.weigh.scenery
	if t.choice(37):
		trail_signs(n,tool)
		return
	weigh_house(n,tool)
	var p:=Pieces.new()
	for i in 5:
		var v:=WEIGHT+Vector3(.17,.076,.036)
		for j in range(1,13):
			var a:=j/12.
			var u:=WEIGHT+Vector3(.17-a*(1.46+.072*i),.076+3.89*a*(1.-a),.036+.113*a*(i-2))
			p.rod(v,u,.036-.015*a,p.BLUE if i%2 else p.PALE,p.GLASS,7)
			v=u
		p.band(v.x,v.z,.867,.207,.021,p.TEAL,p.WATER,14)
	tool.part(n,p,"Spring")

func camera(_t)->Array:
	if stage==TRACE:return [Vector3(0,.402,.041),Vector3(0,2.715,1),7.08]
	return [Vector3(0,1.03,.066),Vector3(0,.875,1),7.44]
func controls(t,h,c:Vector2,w:float):
	if stage in [LEFT,RIGHT]:
		var lines:=["Приказчик · «Да вы сами посмотрите.","Дно сухое!»"] if stage==LEFT else ["Первый весит пуд. У второго","из-за заплаты ноль на белой риске."]
		lines.append_array(["","Передвинь бегунок под весами.","Отпусти, когда красная стрелка","совпадёт с белой риской."])
		t.journal._lines(h,lines,c+Vector2(0,-117),w,20)
		ring(h,point(t,notch(cursor)),38.)
		info(t,h,c,w,155)
	elif stage==ASK:
		t.journal._lines(h,["Оба чана весят по пуду.","На чаше вырезано имя приказчика.","","«Я узнаю эти буквы. Это я написал.","Только я сроду не умел писать».","", "Разбить гирю или выследить его?"],c+Vector2(0,-125),w,20)
		info(t,h,c,w,149)
		pair(h,c,w,238,["seam","copy"],["Расколоть","Подменить"])
	elif stage==WALK:
		t.journal._lines(h,["Он унёс копию и оставил на досках","мокрые следы. У правого каблука","откололся край.","","След тянется к затонувшей башне."],c+Vector2(0,-117),w,20)
		h.button("mines34_follow","Идти за приказчиком",c+Vector2(0,223),w,true,61)
	elif stage==TRACE:
		t.journal._lines(h,["Приказчик нёс копию к башне.","Скол на подковке всё шире.","Проверь по очереди три следа.","Начни у края, ближе к себе."],c+Vector2(0,-112),w,21)
		for i in 3:
			if i>=data.soles:interact(h,"sole"+str(i),point(t,SOLES[i]),34.)
		info(t,h,c,w,139)
		if data.soles==3:h.button("mines34_return","Идти к весам",c+Vector2(0,223),w,true,61)
		elif t.road.next_route()!=t.route:h.button("trail_routes","Другая весть",c+Vector2(0,223),w,false,61)
	elif stage==RETURN:
		t.journal._lines(h,["Тот же изъян на краю весов.","Приложи слепок к чаше.","Коснись гири."],c+Vector2(0,-84),w,21)
		interact(h,"compare",point(t,WEIGHT))
	else:
		var lines:=["Проведи молотом по шву гири."] if stage==CRACK else ["Переставь копию на чашу.","Иди следом за приказчиком."]
		t.journal._lines(h,lines,c+Vector2(0,-57),w,21)
		guides(t,h,c,w)
