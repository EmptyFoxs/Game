extends "res://chronicle/minepiece34.gd"
const LINE=preload("res://voices23/testimony.gd").SCENES[6]
const OFFER="Встать у затвора"
const INTRO="Спасти смену снаружи или через старый проход"
const ARMS=[-2,-1,1,2]
const GROUPS=[2,3,2]
enum {FLOW=1, DECIDE, CHAIN, FLAMES, END}

func marker()->String:return "passage6"

func reset():
	stage=0
	note=""
	data={"order":1325,"selected":-1,"rise":0,"level":0,"lamps":0}

func opening(t)->int:
	data.order=5231 if t.choice(5)==1 else 1325
	data.rise=0 if t.evidence(5)==2 else 1
	return FLOW

func validate(t):
	var sorted:=weights()
	sorted.sort()
	if data.order<1000 or data.order>9999 or sorted!=[1,2,3,5]:data.order=1325
	data.selected=clampi(data.selected,-1,3)
	data.rise=clampi(data.rise,0,4)
	data.level=clampi(data.level,0,2)
	data.lamps=clampi(data.lamps,0,6)
	if stage>FLOW and not ((t.living.drainage==1 and torque()==0) or t.living.drainage==2):stage=FLOW
	elif stage==END or stage>DECIDE and not t.evidence(6):stage=DECIDE

func weights()->Array:
	var x:int=data.order
	return [(x/1000)%10,(x/100)%10,(x/10)%10,x%10]

func load_at(k:int)->int:
	var w:=weights()
	return w[0]*2+w[1] if k==0 else w[2]+w[3]*2

func torque()->int:return load_at(1)-load_at(0)

func title(t)->String:
	match stage:
		FLOW:return "Противовесы"
		DECIDE:return "Последняя смена"
		CHAIN:return "Тормоз клети"
		FLAMES:return "Семь человек в воде"
	return "Семь зарубок" if t.choice(6)==0 else "Против течения"

func hint()->String:return "Затвор старой шахты у опорной балки. Бригадир не бросит тех, кто ещё внизу."

func coda(t)->Array:
	if t.choice(6)==0:return ["На стойке семь зарубок. Одну из них","бригадир делает тупой стороной ножа.","«Этот не мог поднять руку. Я за него».","Холодный воздух несёт к вам пустые каски.","Из отстойника доносится стук."]
	return ["Семь огней вышли к берегу.","Один поплыл обратно. Вверх по течению.","«Да у него же руки обожжены. Это он","за нами держал тормоз, пока мы шли».","Струя выносит огонь к погрузке."]

func speak(t):
	if stage==FLOW:
		var b:Dictionary=t.speech.scene(t)[0]
		t.speech.play(t,b.key,b.text,b.speaker)
	elif stage==DECIDE:
		var s:String=LINE.tell if not t.evidence(6) else (LINE.yes if t.evidence(6)==1 else LINE.trick)
		t.speech.say(t,s,LINE.speaker)
	elif stage in [CHAIN,FLAMES]:
		var b:Dictionary=t.speech.scene(t)[1 if stage==CHAIN else 2]
		t.speech.play(t,b.key,b.text,b.speaker)

func _exchange(t,i:int):
	if data.selected<0:
		data.selected=i
		note="Укажи второй груз для обмена."
		return
	if data.selected==i:
		data.selected=-1
		note=""
		return
	var w:=weights()
	var j:int=data.selected
	var a:int=w[i]
	w[i]=w[j]
	w[j]=a
	data.order=w[0]*1000+w[1]*100+w[2]*10+w[3]
	data.selected=-1
	if torque()!=0:data.rise=mini(4,data.rise+1)
	_fit(site(t))
	t.g.sound.play("reply")
	note="Вровень! Открой затвор." if torque()==0 else "Тяжелее справа." if torque()>0 else "Тяжелее слева."

func press(t,key:String):
	match stage:
		FLOW:
			if key in ["mass0","mass1","mass2","mass3"]:_exchange(t,int(key.right(1)))
			elif key=="drain":
				if torque()!=0:
					note="Перекос. Сначала выровняй балку."
					return
				t.living.drainage=1
				t.mines.start(t,DECIDE)
			elif key=="break" and data.rise>=3:
				t.living.drainage=2
				t.mines.start(t,DECIDE)
		DECIDE:
			if not t.evidence(6):
				if key=="cord":
					note=LINE.no
					t.speech.say(t,note,LINE.speaker)
				elif key in ["rail","key"]:
					note=""
					t.living.clues[6]=1 if key=="rail" else 2
					speak(t)
			elif key in ["lift","share"]:t.mines.start(t,CHAIN if key=="lift" else FLAMES)
		CHAIN:
			if key=="brake" and data.level%2==0:
				data.level+=1
				note="Трос натянут. Подтяни клеть."
			elif key=="pull" and data.level%2==1:
				data.level+=1
				note="Зафиксируй тормоз на следующем зубце."
			else:
				note="Сначала зажми тормоз." if data.level==0 else "Тормоз уже зажат. Тяни трос."
				return
			_hoist(site(t))
			t.g.sound.play("reply")
			if data.level==3:t.mines.resolve(t,0)
		FLAMES:
			if key in ["lamp0","lamp1","lamp2"]:
				var i:=int(key.right(1))
				if data.lamps&(1<<i):return
				if t.living.drainage==2 and i!=1 and not (data.lamps&2):
					note="Среднюю связку уносит. Начни с неё."
					return
				data.lamps|=1<<i
				_light(site(t))
				t.g.sound.play("reply")
				note="Свет дошёл. На берегу уже %d из 7."%rescued()
				if data.lamps==7:t.mines.resolve(t,1)

func rescued()->int:
	var n:=0
	for i in 3:
		if data.lamps&(1<<i):n+=GROUPS[i]
	return n

func _fit(n):
	var w:=weights()
	var tilt:=clampf(-torque()*.034,-.31,.31)
	n.get_node("Beam").rotation.z=tilt
	for i in 4:
		var x:float=ARMS[i]*.627
		n.get_node("Block"+str(w[i])).position=Vector3(x*cos(tilt),1.81+x*sin(tilt),.526)
	n.get_node("Water").position.y=.036+.118*data.rise

func _flow(tool,n):
	var p:=Pieces.new()
	for i in 6:p.box(.0,.213+i*.279,-.19,2.63,.257,.174,p.BEAM,p.WOOD)
	for x in [-1.526,1.526]:
		p.box(x,1.118,-.258,.189,2.27,.314,p.SLATE,p.STONE)
		p._light(x,2.19,-.258)
	p.box(.0,1.02,.146,.132,1.99,.193,p.IRON,p.METAL)
	p.rod(Vector3(.0,1.81,-.238),Vector3(.0,1.81,.719),.109,p.BRONZE,p.METAL,12)
	tool.part(n,p,"Posts")
	var beam:=Pieces.new()
	beam.box(0,0,0,2.968,.124,.177,beam.OAK,beam.WOOD)
	for i in ARMS:beam.jewel(i*.627,.0,.096,.055,beam.BRASS)
	tool.part(n,beam,"Beam",Vector3(.0,1.81,.387))
	for k in [1,2,3,5]:
		var a:=Pieces.new()
		a.rod(Vector3.ZERO,Vector3(0,-.397,0),.024,a.COPPER,a.METAL,8)
		a._hoop(Vector3(.0,-.424,0),.098,.03,.029,a.BRASS)
		for i in k:a.band(.0,.0,-.57-i*.068,.185,.059,a.BRONZE if i%2 else a.BRASS,a.METAL,14)
		tool.part(n,a,"Block"+str(k))
	var water:=Pieces.new()
	for i in 8:water.box(.0,.0,-.059+i*.181,3.376,.072,.185,water.vary(water.TEAL),water.WATER)
	tool.part(n,water,"Water")
	_fit(n)

func _cage(tool,n,up:bool):
	var p:=Pieces.new()
	for i in 8:p.box(0,.161+.205*i,-.43,1.69,.197,.128,p.OAK,p.WOOD)
	for x in [-.88,.88]:
		p.box(x,.938,0,.109,1.89,.983,p.BEAM,p.WOOD)
		for y in [.245,1.68]:p.box(x,y,0,.156,.103,1.038,p.IRON,p.METAL)
	p.box(.0,.148,.0,1.726,.111,.981,p.BEAM,p.WOOD)
	p.box(.0,1.729,.431,1.73,.196,.117,p.OAK,p.WOOD)
	for x in [-.627,0.,.627]:p.box(x,.867,.45,.049,1.48,.082,p.IRON,p.METAL)
	p._wheel(.819,.832,.571,.331,true)
	tool.part(n,p,"Cage")
	if up:
		for i in 7:
			var q:=Pieces.new()
			var x:float=(i-3)*.156
			q.rod(Vector3(x-.035,1.665,.499),Vector3(x+.027,1.805,.499),.019,q.IVORY,q.CLOTH,7)
			tool.part(n,q,"Notch"+str(i))
	else:_hoist(n)

func _hoist(n):
	n.get_node("Cage").position.y=-.742+data.level*.263

func _lamps(tool,n,done:bool):
	var p:=Pieces.new()
	for i in 12:p.box(0,.172,(i-5.5)*.165,3.474,.116,.168,p.vary(p.TEAL),p.WATER)
	for s in [-1.,1.]:p.box(1.761*s,.239,0,.185,.478,2.18,p.SLATE,p.STONE)
	for i in 3:
		var x:float=(i-1)*.967
		var q:=Pieces.new()
		q._light(0,.0,.0)
		tool.part(n,q,"Lamp"+str(i),Vector3(x,.591,0))
		p.band(x,.0,.22,.271,.372,p.OAK,p.WOOD,14)
		for j in GROUPS[i]:p._helmet(x+.434*(j-.5*float(GROUPS[i]-1)),.288,.593)
	tool.part(n,p,"Stream")
	if not done:_light(n)
	else:
		var glow=n.get_node("Lamp1")
		glow.name="Upstream"
		glow.position=Vector3(0,.223,.726)
		var drift=glow.create_tween()
		drift.tween_property(glow,"position:z",-.654,3.26)

func _light(n):
	for i in 3:n.get_node("Lamp"+str(i)).visible=bool(data.lamps&(1<<i))

func setup(t,n):
	var tool=t.weigh.scenery
	match stage:
		FLOW:_flow(tool,n)
		DECIDE:
			var p:=Pieces.new()
			p.build("set6")
			tool.part(n,p,"Sluice")
			tool.actor(n,"smith","Foreman",-1.295,.746)
			if t.choice(0)==1:mel(n,Vector3(1.52,0,-.147))
		CHAIN:_cage(tool,n,false)
		FLAMES:_lamps(tool,n,false)

func outcome(t,n):
	if t.choice(6)==0:
		_cage(t.weigh.scenery,n,true)
		t.weigh.scenery.actor(n,"smith","Saved",-1.418,.064)
	else:_lamps(t.weigh.scenery,n,true)

func camera(_t)->Array:
	if stage==FLOW:return [Vector3(0,1.24,.235),Vector3(0,.137,1.),7.34]
	if stage==FLAMES:return [Vector3(0,.392,.0),Vector3(0,1.34,1.),7.56]
	return [Vector3(0,.971,.102),Vector3(.284,.647,1.),8.03]

func controls(t,h,c:Vector2,w:float):
	var j=t.journal
	match stage:
		FLOW:
			j._lines(h,["Мастер   ·   Левый трос лопнул. На правом семеро!","Коснись двух грузов, чтобы поменять местами.","У края вес действует вдвое сильнее."],c+Vector2(0,-134),w,22)
			var a:=load_at(0)
			var b:=load_at(1)
			var label:="Слева %d     ·     Справа %d"%[a,b]
			j.fit(h,label,c+Vector2(0,1),25,w,h.HIGHLIGHT,h.BODY)
			j.fit(h,"Вода  %d / 4     ·     Поднимается при перекосе"%data.rise,c+Vector2(0,54),20,w,h.IVORY,h.BODY)
			for i in 4:
				var v:int=weights()[i]
				var at:=point(t,site(t).get_node("Block"+str(v)).position+Vector3(0,-.598,.209))
				h.button("mines34_mass"+str(i),str(v),at,88,data.selected==i,68)
			j.fit(h,note,c+Vector2(0,109),21,w,h.GOLD,h.BODY)
			h.button("mines34_drain","Открыть затвор",c+Vector2(0,178),w,a==b,62)
			if data.rise>=3:h.button("mines34_break","Сорвать заслонку и спасти связку",c+Vector2(0,254),w,false,60)
		DECIDE:
			j.fit(h,"Смена в воде. Сначала спаси связку." if t.living.drainage==2 else "Вода уходит. Бригадир ищет сухой путь.",c+Vector2(0,-125),21,w,h.GOLD,h.BODY)
			var s:String=LINE.tell if note.is_empty() else LINE.no
			if t.evidence(6):s=LINE.yes if t.evidence(6)==1 else LINE.trick
			t.g.wild.atlas._two_lines(h,s,c+Vector2(0,-41),w,22,h.IVORY)
			if t.evidence(6):
				j.fit(h,"Клеть удержит мастер." if t.choice(0)==0 else "Мел отстучит дорогу на поручнях.",c+Vector2(0,68),22,w,h.GOLD,h.BODY)
				pair(h,c,w,193,["lift","share"],["Поднять клеть","Раздать огни"])
			else:
				for i in 3:h.button("mines34_"+["cord","rail","key"][i],[LINE.guess[0],LINE.guess[1],LINE.tricks[t.g.build.job]][i],c+Vector2(0,91+76*i),w,false,62)
		CHAIN:
			j._lines(h,["Жрица   ·   Шестеро. Вон под каской привязана гиря.","Зажми тормоз, подтяни трос и снова зажми.","Не отпускай, пока не упрёшься в стопор."],c+Vector2(0,-112),w,21)
			j.fit(h,note,c+Vector2(0,64),20,w,h.GOLD,h.BODY)
			pair(h,c,w,192,["pull","brake"],["Подтянуть","Тормоз"])
		FLAMES:
			j._lines(h,["Мастер   ·   Кто же тогда снизу держит тормоз?","Укажи, кому передать каждый фонарь.","В воде три связки. Двое, трое и двое."],c+Vector2(0,-112),w,21)
			j.fit(h,note,c+Vector2(0,68),20,w,h.GOLD,h.BODY)
			for i in 3:
				if data.lamps&(1<<i):continue
				var p:=point(t,Vector3((i-1)*.967,.56,.0))
				h.button("mines34_lamp"+str(i),str(GROUPS[i]),p,96,false,68)
