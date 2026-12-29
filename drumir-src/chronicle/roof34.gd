extends "res://chronicle/families34.gd"

const OFFER="Разметить дом и двор"
const INTRO="Согласовать комнаты и выслушать караул"
enum {TERMS=1,PLAN,CHORUS,END}
# The rooms are identified by their location in the model and by the
# corresponding captions. Both tokens stay movable up to ratification.
const ROOMS=[Vector3(-.609,1.041,-.482),Vector3(.609,1.041,-.482),Vector3(-.609,1.041,.349),Vector3(.609,1.041,.349)]
const SOURCE=[Vector3(-1.257,1.113,-.027),Vector3(1.257,1.113,-.027)]
const VOICES=[Vector3(-.945,1.146,.414),Vector3(.0,1.146,.414),Vector3(.945,1.146,.414)]
var grasp:=-1
var cursor:=Vector2.ZERO

func reset():
	stage=0
	note=""
	grasp=-1
	data={"asked":0,"line":0,"rita":-1,"tim":-1,"order":0}

func opening(t)->int:return CHORUS if t.house.owner else TERMS
func marker()->String:return "witness23" if stage==CHORUS else "passage23"

func validate(t):
	data.line=clampi(data.line,0,2)
	data.asked&=3
	data.rita=clampi(data.rita,-1,3)
	data.tim=clampi(data.tim,-1,3)
	if data.tim==data.rita:data.tim=-1
	data.order=clampi(data.order,0,1)
	if t.house.owner:stage=CHORUS
	elif stage!=PLAN or data.asked!=3:stage=TERMS

func title(t)->String:
	match stage:
		TERMS:return "Кому что оставить"
		PLAN:return "Две семьи, четыре адреса"
		CHORUS:return "Кто не хочет уходить?"
	return "Один остаётся" if t.choice(23)==0 else "Плечом к плечу"

func hint()->String:
	if stage==CHORUS:return "У порога чащи остался голос. Спроси стража, кого он ждёт."
	return "Вернись в дом. Поставь вещи обеих семей на план двора."

func coda(t)->Array:
	var addresses:Array=[["Рита у своей печи. Тим поставил","верстак в доме при мельнице."],["Тиму досталась мастерская в доме.","Рита с вещами у смотрительницы."],["Тим работает в новой пристройке.","Рита у печи. Двор теперь общий."]][t.house.owner-1]
	return addresses+(["«Я ещё не дождался внука».","Старый страж остаётся у брода."] if t.choice(23)==0 else ["Солдаты взяли товарищей под руки.","Вместе они вышли из леса."])+["«Мел, ты помнишь наш мостик?»","Услышав сестру, Мел бросился бежать."]

func speak(t):
	match stage:
		TERMS:say(t,data.line)
		PLAN:say(t,2)
		CHORUS:t.house.say(t,"Звонарь стянул наши голоса в одну струну. Распусти нас по двое. Постой… Один хочет остаться.","Хор")
		END:t.house.say(t,"Мел, ты помнишь наш мостик?","Ива")

func room(i:int)->int:return data.rita if i==0 else data.tim
func token(i:int)->Vector3:return SOURCE[i] if room(i)<0 else ROOMS[room(i)]
func owner()->int:
	if data.rita==0 and data.tim==1:return 1
	if data.rita==2 and data.tim==0:return 2
	if data.rita==0 and data.tim==3:return 3
	return 0

func grab(t,p:Vector2)->bool:
	if stage!=PLAN:return false
	for i in 2:
		if p.distance_to(point(t,token(i)))<54.:
			grasp=i
			cursor=p
			return true
	return false

func drag(t,p:Vector2):
	cursor=p
	var at:=token(grasp)
	var u:=point(t,at+Vector3.RIGHT)-point(t,at)
	var v:=point(t,at+Vector3.BACK)-point(t,at)
	var d:=Transform2D(u,v,point(t,at)).affine_inverse()*p
	site(t).get_node("Token"+str(grasp)).position=Vector3(clampf(at.x+d.x,-1.354,1.354),1.282,clampf(at.z+d.y,-.754,.704))

func cancel(t):
	if grasp>=0 and site(t)!=null:site(t).get_node("Token"+str(grasp)).position=token(grasp)
	grasp=-1

func release(t):
	var who:=grasp
	cancel(t)
	var dest:=-1
	for i in 4:
		if point(t,ROOMS[i]).distance_to(cursor)<65.:dest=i
	if dest<0:return
	if room(1-who)==dest:
		note="Здесь уже живут. Переставь сначала их вещи."
		return
	if who==0:data.rita=dest
	else:data.tim=dest
	site(t).get_node("Token"+str(who)).position=token(who)
	note=_summary()
	t.g.sound.play("step")

func _summary()->String:
	if data.rita<0 or data.tim<0:return "Распредели оба знака."
	if data.rita not in [0,2]:return "Рита согласна только на дом или комнаты смотрительницы с печью."
	if data.tim==2:return "Верстак Тима не влезет у смотрительницы."
	if not owner():return "У дома должен остаться хозяин. Пристройку ставят рядом с печью Риты."
	return ["","Рита в доме. Тим у мельницы.","Тим в доме. Рита у смотрительницы.","Рита в доме. Тим в пристройке. Двор общий."][owner()]

func _ratify(t):
	var claim:=owner()
	if claim==0:
		note=_summary()
		return
	if t.house.owner>0:return
	if claim==3 and t.g.gear.stock(1)<3:
		if not data.order or t.house.lumber!=0:
			note="Нужны три доски. Лесник выдаст их в обмен на помощь с обозом."
			return
		# Credit and spend in the same action. Abandoning the model or
		# requesting a different address cannot produce spare timber.
		t.g.gear.materials[1]+=3
		if not t.house._claim(t,claim):
			t.g.gear.materials[1]-=3
			return
	elif not t.house._claim(t,claim):return
	t.mines.start(t,CHORUS)

func _ready_papers(t)->bool:return t.house.heard==3 and t.house.ledger==3 and t.house.proof==3

func press(t,key:String):
	match stage:
		TERMS:
			if key in ["rita","tim"]:
				data.line=int(key=="tim")
				data.asked|=1<<data.line
				t.house.heard|=1<<data.line
				say(t,data.line)
			if key=="copies" and data.asked==3 and not _ready_papers(t):
				# Identical fallback to the old register for pre-26 saves.
				t.house.ledger=3
				t.house.proof=3
				note="Копии сверены. У Риты договор владения, у Тима договор найма."
			if key=="plan":
				if not _ready_papers(t) or data.asked!=3:note="Выслушай условия обеих семей."
				else:t.mines.start(t,PLAN)
		PLAN:
			if key=="order" and owner()==3 and t.house.lumber==0 and t.g.gear.stock(1)<3:
				data.order=1
				note="Лесник подаст три доски при подписании. Помоги следующему обозу."
			if key=="claim":_ratify(t)
		CHORUS:
			if key=="listen":
				data.line=2
				t.house.say(t,"Я ещё не дождался внука. Здесь он знает, где меня искать.","Старый страж")
				site(t).get_node("Middle").position.z=.518
			if key=="stay" and data.line==2:decide(t,0)
			if key=="pairs":decide(t,1)

func _plan(n,tool):
	bench(n,tool)
	var p:=Pieces.new()
	for i in 4:
		var pos:Vector3=ROOMS[i]
		p.box(pos.x,.862,pos.z,.962,.053,.69,p.CHALK,p.CLOTH)
		for side in [-1.,1.]:
			p.box(pos.x+.453*side,.917,pos.z,.029,.088,.64,p.OAK,p.WOOD)
			p.box(pos.x,.921,pos.z+.317*side,.933,.088,.029,p.OAK,p.WOOD)
		if i==1:p._hoop(pos+Vector3(.319,.007,-.239),.141,.034,.03,p.BRONZE)
		if i==3:
			for j in 3:p.box(pos.x+.337,.904,pos.z-.244+.072*j,.157,.046,.056,p.COPPER,p.WOOD)
	tool.part(n,p,"Yard")
	for i in 2:
		var sign:=Pieces.new()
		if i==0:
			sign.box(0,.017,0,.362,.215,.279,sign.WINE,sign.STONE)
			sign.box(.082,.196,-.048,.104,.193,.118,sign.BEAM,sign.STONE)
			sign.box(0,.044,.124,.164,.157,.091,sign.EBONY,sign.STONE)
		else:
			sign.box(0,.091,0,.469,.113,.226,sign.TEAL,sign.WOOD)
			for side in [-1.,1.]:sign.box(.156*side,-.067,.0,.061,.203,.132,sign.BEAM,sign.WOOD)
			sign.box(.081,.157,0,.063,.022,.189,sign.BRASS,sign.METAL)
		tool.part(n,sign,"Token"+str(i),token(i))

func _guard(n,tool,solo:bool):
	for i in 3:
		if solo and i!=1:continue
		var body=speaker(n,"guard","Middle" if i==1 else "Side"+str(i),Vector3(VOICES[i].x,.044,-.068),(.198 if i==0 else -.19))
		if i==1:
			Costume.free_hands(body,true)
			if data.line==2:body.position.z=.518
	if solo:return
	var p:=Pieces.new()
	for j in 13:
		var v:=Vector3(-1.203+j*.184,1.166+.082*sin(j*.7),.421)
		p.rod(v,Vector3(v.x+.184,1.166+.082*sin((j+1)*.7),.421),.024,p.COPPER,p.METAL,7)
		p.jewel(v.x,v.y,v.z,.037,p.BRASS,p.METAL)
	tool.part(n,p,"Chord")

func setup(t,n):
	var tool=t.weigh.scenery
	if stage==PLAN:
		_plan(n,tool)
		return
	porch(n,tool)
	if stage==TERMS:family(n)
	else:_guard(n,tool,false)

func reunion(n):
	# The singer is an elder of the old watch. Keep the younger watchman
	# and his separate fate from the confrontation on the original deck.
	var elder=speaker(n,"guard","Grandfather",Vector3(.127,.226,-.566),.264)
	Costume.free_hands(elder,true)
	elder.scale=Vector3.ONE*.957

func outcome(t,n):
	var tool=t.weigh.scenery
	porch(n,tool)
	var p:=Pieces.new()
	if t.house.owner in [1,3]:
		p.box(-.988,.481,.25,.694,.857,.61,p.COPPER,p.STONE)
		p.box(-.988,.392,.571,.359,.472,.031,p.EBONY,p.STONE)
		_glow(n,tool,Vector3(-.958,.228,.612),"Hearth")
		tool.part(n,p,"Stove")
	if t.house.owner in [2,3]:
		var q:=Pieces.new()
		for side in [-1.,1.]:q.band(.922+side*.413,.211,.041,.061,.82,q.BEAM,q.WOOD,8)
		q.box(.922,.862,.213,1.105,.118,.613,q.OAK,q.WOOD)
		if t.house.owner==3:
			for j in 3:q.box(1.499,.278+j*.317,-.339,.095,.292,1.054,q.OAK,q.WOOD)
			q.box(1.011,1.788,-.091,1.352,.105,1.216,q.WINE,q.WOOD)
		tool.part(n,q,"Annex" if t.house.owner==3 else "Bench")
	if t.choice(23)==0:_guard(n,tool,true)
	else:
		speaker(n,"mason" if t.house.owner==2 else "merchant","Resident",Vector3(.0,.05,.143),.133)

func camera(_t)->Array:
	if stage==PLAN:return [Vector3(0,.996,0),Vector3(0,3.31,1.),7.475]
	return [Vector3(0,1.137,.0),Vector3(.0,.31,1.),7.914]

func controls(t,h,c:Vector2,w:float):
	var j=t.journal
	match stage:
		TERMS:
			caption(t,h,c,w,data.line)
			j._lines(h,["В доме одна жилая комната.","Второй семье нужен другой адрес."],c+Vector2(0,4),w,20)
			info(t,h,c,w,102)
			pair(h,c,w,166,["rita","tim"],["Условие Риты","Условие Тима"])
			if data.asked==3 and not _ready_papers(t):h.button("mines34_copies","Прочесть копии",c+Vector2(0,242),w,true,61)
			else:h.button("mines34_plan","Разметить двор",c+Vector2(0,242),w,true,61)
		PLAN:
			for i in 4:j.fit(h,["Дом","Мельница","Смотрительница","Пристройка"][i],point(t,ROOMS[i])+Vector2(0,53),18,171,h.IVORY,h.BODY)
			for i in 2:ring(h,point(t,token(i)),32.)
			j._lines(h,["Перетащи печь Риты в дом или","к смотрительнице. Верстак Тима","в дом, к мельнице или в пристройку.","","Доски   ·   "+str(t.g.gear.stock(1))+" из 3"],c+Vector2(0,-113),w,20)
			t.g.wild.atlas._two_lines(h,_summary() if note.is_empty() else note,c+Vector2(0,88),w,20,h.GOLD)
			if owner()==3 and t.g.gear.stock(1)<3 and not data.order and t.house.lumber==0:h.button("mines34_order","Заказать три доски",c+Vector2(0,165),w,false,61)
			h.button("mines34_claim","Подписать договор",c+Vector2(0,243),w,true,61)
		CHORUS:
			t.g.wild.atlas._two_lines(h,t.house.address(),c+Vector2(0,-84),w,21,h.IVORY)
			if data.line==2:
				j._lines(h,["«Я ещё не дождался внука.","Здесь он знает, где меня искать».","","Старый страж просит позволения","остаться у брода."],c+Vector2(0,4),w,20)
				pair(h,c,w,231,["stay","pairs"],["Оставить стража","Вместе со всеми"])
			else:
				j._lines(h,["«Звонарь стянул наши голоса в одну","струну. Распусти нас по двое.","Постой… Один хочет остаться».","","За чужими голосами слышен шёпот."],c+Vector2(0,4),w,20)
				pair(h,c,w,231,["listen","pairs"],["Спросить его","Увести по двое"])
