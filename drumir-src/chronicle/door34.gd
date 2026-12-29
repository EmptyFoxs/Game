extends "res://chronicle/families34.gd"
const OFFER="Догнать Мела"
const INTRO="Проводить жильцов и найти Мела"
enum {TURN=1,ADDRESS,PLANK,KEEL,CALL,END}
const RAIL=Vector3(-1.143,.989,.622)
const MEL=Vector3(.541,1.155,.356)
var hand:=Vector2.ZERO
var risk:=0.

func reset():
	stage=0
	note=""
	data={"owner":0,"asked":0,"path":0,"saw":0}
	risk=0.

func opening(t)->int:
	data.owner=t.house.owner
	return TURN

func marker()->String:
	if stage==ADDRESS:return ["witness25","witness26","witness27","witness25"][data.owner]
	if stage in [PLANK,KEEL,CALL]:return "passage25"
	return "passage24"

func validate(t):
	data.owner=t.house.owner
	data.path=clampi(data.path,0,1)
	data.saw=clampi(data.saw,0,1)
	data.asked=clampi(data.asked,0,1)
	if stage==END:stage=TURN
	if stage in [ADDRESS,PLANK]:data.path=1
	if stage==KEEL:data.path=0

func title(t)->String:
	match stage:
		TURN:return "У поворота в долину"
		ADDRESS:return ["У трактира","У мельницы","У смотрительницы","Общий двор"][t.house.owner]
		PLANK:return "Разошедшиеся перила"
		KEEL:return "Как называлась доска?"
		CALL:return "Кто звал Мела?"
	return "Две сосны" if t.choice(24)==0 else "Целые руки"

func hint()->String:
	if stage==ADDRESS:return ["Доведи жильцов до трактира.","К мельнице вместе с Сорокиными.","Веди Риту к смотрительнице.","Обе семьи ждут во дворе у пристройки."][data.owner]
	if marker()=="passage25":return "Мел уходит к двум соснам. Догони его у перил старого перехода."
	return "К повороту у Мрачной долины. Дети обронили кусочек мела."

func coda(t)->Array:
	var first:=["Стоило спросить про киль, голос","запнулся. В кустах зашуршала карта."] if t.choice(24)==0 else ["Мел вцепился в починенные перила.","«Мы же плавали здесь каждое лето!»"]
	return first+["Из-за сосен звала не Ива. Она","называла этот мостик кораблём.",["Жильцов ждут в трактире.","Тим уже чинит мельничное колесо.","Рита растопила печку у смотрительницы.","Две семьи под общей крышей."][t.house.owner]]

func speak(t):
	match stage:
		TURN:say(t,0)
		ADDRESS:say(t,1)
		PLANK:t.house.say(t,"Уцепись за перила! Здесь доски вырвало с корнем.","Тим")
		KEEL:t.house.say(t,"Брат, ты ведь помнишь наш мостик? Ещё шаг, и мы дома.","Голос в чаще")
		CALL:t.house.say(t,"Подожди. Сестра никогда не называла это место мостиком.","Мел")
		END:t.house.say(t,"Когда у нас отнимали лодку, мы плыли прямо по лесу.","Мел")

func press(t,key:String):
	match stage:
		TURN:
			if key=="where":
				data.asked=1
				say(t,1)
			if key in ["chase","carry"]:
				data.path=int(key=="carry")
				t.mines.start(t,ADDRESS if data.path else KEEL)
		ADDRESS:
			if key in ["mill","stove","yard","inn"]:
				if key==["inn","mill","stove","yard"][data.owner]:t.mines.start(t,PLANK)
				else:note="Посмотри, куда ночной писец велел отнести вещи."
		KEEL:
			if key=="map":
				data.saw=1
				site(t).get_node("Boat").show()
				note="Мел чертит на доске лодку под двумя соснами."
			elif key=="bridge":note="Голос сразу назвал длину моста. Ива говорила о нём иначе."
			elif key=="keel":
				if not data.saw:note="Мел подаёт знак. Посмотри на его рисунок."
				else:t.mines.start(t,CALL)
		CALL:
			if key=="rescue":decide(t,data.path)

func grab(t,p:Vector2)->bool:
	if stage!=PLANK or point(t,RAIL).distance_to(p)>69.:return false
	risk=0.
	hand=p
	return true

func drag(t,p:Vector2):
	var path:=point(t,MEL)-point(t,RAIL)
	risk=clampf((p-hand).dot(path)/path.length_squared(),0.,1.)
	var pole=site(t).get_node("Rail")
	pole.rotation.z=lerpf(.12,-.085,risk)
	pole.scale.x=.26+.74*risk

func cancel(t):
	risk=0.
	if stage==PLANK and site(t)!=null:site(t).get_node("Rail").scale.x=.26

func release(t):
	if risk>.844:
		risk=0.
		t.mines.start(t,CALL)
	else:
		cancel(t)
		note="Дотяни перила до руки Мела."

func _house(t,n,tool):
	var h=t.house
	porch(n,tool)
	if h.owner==3 or h.owner==0:family(n)
	elif h.owner==1:speaker(n,"mason","Tim",Vector3(.992,.05,.147),-.57)
	else:speaker(n,"merchant","Rita",Vector3(-.942,.057,.147),.455)
	var p:=Pieces.new()
	if h.owner==1:
		var v:=Vector3(-.608,.681,.258)
		p._hoop(v,.581,.074,.117,p.OAK,25)
		for i in 12:
			var d:=Vector3(.559,0,0).rotated(Vector3.BACK,i*PI/6.)
			p.rod(v,v+d,.035,p.BEAM,p.WOOD,8,.021)
			p.box(v.x+d.x,v.y+d.y,v.z,.124,.139,.384,p.COPPER,p.WOOD)
		p.jewel(v.x,v.y,v.z+.097,.103,p.BRASS,p.METAL)
	elif h.owner==2:
		p.box(.613,.449,.308,.842,.814,.69,p.COPPER,p.STONE)
		p.box(.613,.313,.658,.414,.387,.022,p.EBONY,p.STONE)
		p.box(.889,1.332,.214,.232,.976,.242,p.CHALK,p.STONE)
		_glow(n,tool,Vector3(.643,.168,.683),"Hearth")
	else:
		p.box(0,.471,.238,1.032,.097,.592,p.OAK,p.WOOD)
		for x in [-.41,.41]:p.band(x,.216,.046,.061,.399,p.OAK,p.WOOD)
		for x in [-.268,.268]:p.ring(x,.391,.516,.061,.711,.086,p.COPPER,p.METAL)
	tool.part(n,p,["Inn","Mill","Stove","Yard"][h.owner])

func _bridge(n,tool):
	stream(n,tool)
	boards(n,tool)
	mel(n,Vector3(.677,.223,.022),2.57)
	var p:=Pieces.new()
	p.band(RAIL.x,RAIL.z,.222,.074,.781,p.OAK,p.WOOD,11)
	p.band(RAIL.x,RAIL.z,.916,.091,.074,p.BRASS,p.METAL,11)
	tool.part(n,p,"Post")
	var pole:=Pieces.new()
	pole.rod(Vector3.ZERO,Vector3(1.697,.117,-.26),.048,pole.BEAM,pole.WOOD,10)
	pole.jewel(1.697,.117,-.26,.061,pole.BRASS,pole.METAL)
	var rail=tool.part(n,pole,"Rail",RAIL)
	rail.scale.x=.26 if stage==PLANK else 1.
	if stage==KEEL:
		var q:=Pieces.new()
		var center:=Vector3(-.417,1.21,.151)
		q.box(center.x,center.y,center.z,1.074,.843,.081,q.IVORY,q.CLOTH)
		for side in [-1.,1.]:
			var a:=center+Vector3(.224*side,-.02,.063)
			q.rod(a,a+Vector3.UP*.309,.021,q.PINE,q.WOOD,7)
			for z in 3:
				var v:=a+Vector3.UP*(.142+.08*z)
				q.rod(v,v+Vector3(.106,-.099,0),.017,q.PINE,q.WOOD)
				q.rod(v,v+Vector3(-.106,-.099,0),.017,q.PINE,q.WOOD)
			q.rod(center+Vector3(.187*side,-.297,.057),center+Vector3(.361*side,-.116,.057),.022,q.BEAM,q.WOOD)
		for y in [-.112,-.297]:
			var a:=.36 if y>-.13 else .193
			q.rod(center+Vector3(-a,y,.058),center+Vector3(a,y,.058),.021,q.BEAM,q.WOOD)
		tool.part(n,q,"Boat").visible=bool(data.saw)

func setup(t,n):
	var tool=t.weigh.scenery
	if stage in [PLANK,KEEL,CALL]:_bridge(n,tool)
	elif stage==ADDRESS:_house(t,n,tool)
	else:
		speaker(n,"merchant","Rita",Vector3(-.939,0,.115),.52)
		speaker(n,"mason","Tim",Vector3(.061,0,-.118),-.071)
		mel(n,Vector3(.981,.0,.0),.197)
		var p:=Pieces.new()
		for k in 8:p._slag(.536-.063*cos(k*.67),.0,.812-.218*k,.068,.081,p.CHALK)
		tool.part(n,p,"Chalk")

func outcome(t,n):
	_house(t,n,t.weigh.scenery)
	var p:=Pieces.new()
	if t.choice(24)==0:
		p.box(.083,.122,.798,.603,.029,.353,p.CHALK,p.CLOTH)
		for j in 4:p.box(.08,.139,.683+j*.064,.43+.046*sin(j),.011,.013,p.BEAM,p.WOOD)
		t.weigh.scenery.part(n,p,"Map")
	else:
		p.rod(Vector3(-.671,.143,.814),Vector3(.713,.143,.815),.041,p.BEAM,p.WOOD,8)
		t.weigh.scenery.part(n,p,"Rail")

func camera(_t)->Array:return [Vector3(0,1.091,0),Vector3(0,.34,1.),7.768]

func controls(t,h,c:Vector2,w:float):
	var j=t.journal
	match stage:
		TURN:
			caption(t,h,c,w,data.asked)
			j._lines(h,["В чаще окликнули Мела голосом Ивы.","«Брат, ты помнишь наш мостик?»","Он уже за поворотом. Дети роняют","белый мел вдоль его следов."],c+Vector2(0,6),w,20)
			h.button("mines34_where","Спросить Риту",c+Vector2(0,172),w,false,56)
			pair(h,c,w,245,["chase","carry"],["Следом за Мелом","С жильцами"])
		ADDRESS:
			caption(t,h,c,w,0)
			j._lines(h,["Где разгрузить повозку?","Сверь адрес с записью писца."],c+Vector2(0,0),w,20)
			info(t,h,c,w,95)
			pair(h,c,w,165,["mill","stove"],["У мельницы","У печи"])
			pair(h,c,w,239,["yard","inn"],["Общий двор","Трактир"])
		PLANK:
			j._lines(h,["Полдоски под Мелом отломилось.","Протяни перила от медного кольца","до его руки.","","«Уцепись за перила! Здесь доски","вырвало с корнем». Тим подбежал","со стороны двора."],c+Vector2(0,-116),w,20)
			ring(h,point(t,RAIL),36.)
			ring(h,point(t,MEL),41.)
			info(t,h,c,w,202)
		KEEL:
			j._lines(h,["«Брат, ты ведь помнишь наш мостик?»","В чаще снова зовут голосом Ивы.","Если она и правда помнит детство,","то ответит на вопрос Мела."],c+Vector2(0,-114),w,21)
			info(t,h,c,w,79)
			h.button("mines34_map","Взглянуть на рисунок",c+Vector2(0,160),w,false,61)
			pair(h,c,w,238,["bridge","keel"],["Сколько досок?","Где был киль?"])
		CALL:
			j._lines(h,["«Подожди. Сестра никогда не","называла это место мостиком».","","За деревом шуршит карта." if not data.path else "Мел отпускает перила.","«Мы же плавали здесь каждое лето!»","Голос в чаще сбился на полуслове."],c+Vector2(0,-106),w,21)
			h.button("mines34_rescue","Назад к жильцам",c+Vector2(0,226),w,true,61)
