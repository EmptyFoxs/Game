extends "res://chronicle/river34.gd"

# The encounter belongs to the streamed crossing. Reflection and wolf are
# local rigs. Neither enters the combat list or survives unloading the pass.
const OFFER="К Белому Вожаку"
const INTRO="Вспомнить своё движение у ледяного трона"
const Echo=preload("res://actors/actor.gd")
const Wolf=preload("res://hunt/beast.gd")
const Spirit=preload("res://actors/spirit.gdshader")
enum {VOICE=1,WATCH,RECALL,PACT,DUEL,PAIR,END}
const PLATES=[Vector3(-1.049,.243,.703),Vector3(.0,.243,.703),Vector3(1.049,.243,.703)]
const TRACK=[Vector3(-1.3,.275,.577),Vector3(-.597,.275,.16),Vector3(.0,.275,.736),Vector3(.665,.275,.279),Vector3(1.328,.275,.697)]
const SIDES=["слева","прямо","справа"]
const FROST=Color("a5daee")
var beat:=0
var clock:=0.
var dragging:=false
var step:=0
var miss:=false
var origin:=Vector2.ZERO

func reset():
	stage=0
	note=""
	data={"count":0,"strikes":0,"hand":0,"manual":0,"rhythm":0,"length":0}
	beat=0
	clock=0.
	dragging=false
	step=0
	miss=false

func marker()->String:return "passage47"

func opening(t)->int:
	# Take a snapshot once. A detour into a different story cannot change
	# the steps already demonstrated. The first and last blows are the
	# outline of the player's weapon and the reach remembered on the bridge.
	var snow=t.frost32
	var key:=2 if snow.magic or t.g.build.job==1 else 0
	var sequence:=[key]
	for turn in [0,1]:
		var sweep:Array=snow.attacks(Vector2(0,-1),Vector2.ZERO,Vector2.DOWN,turn)
		for p in sweep[0]:
			var lane:=1
			if not p.is_zero_approx():
				var x:float=p.x if not is_zero_approx(p.x) else p.y
				lane=0 if x<0. else 2
			if lane!=sequence.back():sequence.append(lane)
		if snow.skill<0:break
	if sequence.size()<3:sequence.append(2-key)
	if t.choice(46)==1:sequence.reverse()
	data.rhythm=0
	for i in sequence.size():data.rhythm|=int(sequence[i])<<(2*i)
	data.length=sequence.size()
	return VOICE

func lane(i:int)->int:return (data.rhythm>>(i*2))&3

func validate(t):
	if stage==END or data.length<3 or data.length>7 or data.rhythm<0:
		reset()
		stage=opening(t)
		return
	for i in data.length:
		if lane(i)>2:
			reset()
			stage=opening(t)
			return
	data.strikes=clampi(data.strikes,0,1)
	data.hand=clampi(data.hand,0,1)
	data.manual=clampi(data.manual,0,1)
	data.count=clampi(data.count,0,data.length)
	if data.count<data.length and stage>=PACT:stage=RECALL
	if stage==RECALL and data.count==data.length:stage=PACT
	beat=0
	clock=0.
	dragging=false
	step=0

func title(t)->String:
	if stage==END:return "Вожак отступил" if t.choice(47) else "Дорога дозора"
	return ["","Седьмой след","Следи за льдом","Повтори связку","Чья это рука?","Под клыками","Шаг за шагом"][stage]

func hint()->String:return "У ледяного трона Тень помнит твои удары. Проверь, куда легли трещины."

func coda(t)->Array:
	if t.choice(47):
		return ["Тень сжимает твою руку.","На льду следы идут рядом.","Вожак спрыгнул с трона.","На этом берегу остался дозор,","на другом волк сторожит стаю."]
	return ["Последняя льдинка разбита.","Дозорный снимает с вожака","ошейник с выжженным приказом.","Первым по мосту он проводит","того, кто написал приказ."]

func speak(t):
	var line:=""
	match stage:
		VOICE:line=t.frost32.testimony(t)
		WATCH:line="Смотри на лёд. Узнаёшь руку?"
		RECALL:line="Повтори удары. Я подожду."
		PACT:line="Ты помнишь, как ударить. А как отпустить?"
		DUEL:line="Под клыками ошейник. Бей по замкам, пока я его держу."
		PAIR:line="В ту ночь ты разжал пальцы. В этот раз дойдём вместе."
		END:line="Оставь ему тот берег. Там его ждут." if t.choice(47) else "Его тоже держали приказом."
	if line!="":t.speech.say(t,line,"Тень")

func press(t,key:String):
	match stage:
		VOICE:
			if key=="show":_watch(t)
		WATCH:
			if key=="next":_next(t)
			elif key=="hold":
				data.manual=1-data.manual
				clock=0.
				_beat(site(t))
		RECALL:
			if key=="show":_watch(t)
			elif key in ["ice0","ice1","ice2"]:
				var hit:=int(key.right(1))
				if hit!=lane(data.count):
					note="Волк заслонил след. Вернись к нему или посмотри ещё раз."
					site(t).get_node("Wolf/Body").update(.05,"attack",.641)
					t.g.sound.play("parry")
					return
				note=""
				data.count+=1
				t.g.sound.play("echo")
				if data.count==data.length:t.mines.start(t,PACT)
				else:_light(site(t),hit)
		PACT:
			if key in ["duel","hand"]:t.mines.start(t,DUEL if key=="duel" else PAIR)
		DUEL,PAIR:
			if key=="back" and not data.strikes and not data.hand:t.mines.start(t,PACT)

func _watch(t):
	beat=0
	clock=0.
	t.mines.start(t,WATCH)

func _next(t):
	clock=0.
	beat+=1
	if beat>=data.length:
		beat=0
		t.mines.start(t,RECALL)
		t.g.save_game()
	else:
		t.g.sound.play("echo")
		_beat(site(t))
	t.g.hud.queue_redraw()

func _light(n,k:int):
	for i in 3:
		n.get_node("Flare"+str(i)).visible=i==k

func _beat(n):
	var k:=lane(beat)
	var echo=n.get_node("Echo")
	echo.rotation.y=-2.533-k*.608
	echo.pose(.048,"attack",.434,k)
	n.get_node("Trail").hide()
	_light(n,k)

func tick34(t,dt:float):
	if stage!=WATCH or data.manual:return
	var n=site(t)
	if not is_instance_valid(n):return
	clock+=minf(dt,.08)
	if clock>=1.18:
		_next(t)
		return
	var k:=lane(beat)
	var phase:=clampf(clock*1.12,0.,1.)
	var echo=n.get_node("Echo")
	echo.pose(dt,"attack",phase,k,t.frost32.magic)
	n.get_node("Wolf/Body").update(dt,"idle",0.)
	var at:Vector3=PLATES[k]
	var point_:Vector3=n.to_local(echo.blade_points()[1])
	var line=n.get_node("Trail")
	line.visible=phase>=.34 and phase<.87
	if line.visible:
		line.position=point_
		line.scale.z=maxf(.001,point_.distance_to(at))
		line.look_at(n.to_global(at),Vector3.UP,true)
	_light(n,k if phase>=.33 else -1)

func clasp()->Vector3:
	return Vector3(.793,1.028,.045) if not data.strikes else Vector3(.463,.859,.15)

func pull()->Vector3:
	return clasp()+Vector3(.711 if not data.strikes else -.746,-.649,.475)

func palm()->Vector3:return Vector3(-.817,1.071,.079)

func grab(t,p:Vector2)->bool:
	if stage not in [DUEL,PAIR]:return false
	var target:=clasp() if stage==DUEL else TRACK[0]
	if p.distance_to(point(t,target))>63.:return false
	step=1
	dragging=true
	miss=false
	origin=p-point(t,target)
	note=""
	return true

func drag(t,p:Vector2):
	if not dragging:return
	var n=site(t)
	var pos:=p-origin
	if stage==PAIR and data.hand:
		if step>=TRACK.size() or miss:return
		var a:=point(t,TRACK[step-1])
		var b:=point(t,TRACK[step])
		var u:=clampf((pos-a).dot(b-a)/a.distance_squared_to(b),0.,1.)
		if pos.distance_to(a.lerp(b,u))>48.:
			miss=true
			return
		var q:Vector3=TRACK[step-1].lerp(TRACK[step],u)
		n.get_node("Pledge").position=q
		var echo=n.get_node("Echo")
		echo.position=q+Vector3(0,-.067,-.666)
		echo.rotation.y=-1.571
		echo.pose(.016,"run",0.)
		if pos.distance_to(b)<30.:step+=1
		return
	var a:=point(t,clasp() if stage==DUEL else TRACK[0])
	var b:=point(t,pull() if stage==DUEL else palm())
	var u:=clampf((pos-a).dot(b-a)/a.distance_squared_to(b),0.,1.)
	if pos.distance_to(a.lerp(b,u))>59.:miss=true
	if stage==DUEL:
		n.get_node("Lock").position=clasp().lerp(pull(),u)
		n.get_node("Echo").pose(.02,"attack",u*.57,data.strikes)
		n.get_node("Wolf/Body").update(.02,"attack",.29+.38*u)
	else:
		n.get_node("Pledge").position=TRACK[0].lerp(palm(),u)
		n.get_node("Echo").pose(.02,"block",u*.24)
	step=2 if pos.distance_to(b)<38. else 1

func cancel(t):
	dragging=false
	step=0
	var n=site(t)
	if is_instance_valid(n):_pose(n)

func release(t):
	if not dragging:return
	var ok:=not miss and step>=(TRACK.size() if stage==PAIR and data.hand else 2)
	cancel(t)
	if not ok:
		note="Лёд подался. Веди по меткам, не отрывая пальца."
		return
	if stage==DUEL:
		t.g.sound.play("parry")
		if data.strikes:
			t.mines.resolve(t,0)
			return
		data.strikes=1
		note="Один замок слетел. Второй под дальней щекой."
		_pose(site(t))
	elif data.hand:t.mines.resolve(t,1)
	else:
		data.hand=1
		note=""
		t.g.sound.play("echo")
		_pose(site(t))

func _bridge(n,tool):
	var p:=Pieces.new()
	p.rng.seed=7348
	for i in 13:
		var x:float=(i-6)*.284
		p.box(x,.09,-.063,.277,.197,2.24+p.rng.randf_range(-.093,.087),p.vary(Color("618fa7")),p.GLASS)
		for s in [-1.,1.]:
			p.box(x,.196,s*.964,.273,.031,.134,p.vary(FROST),p.STONE)
			if i in [0,3,10,12]:p.band(x,s*.984,.202,.036,.02,p.BRASS,p.METAL)
	for i in 13:
		var x:float=(i-6)*.276
		var h:float=.75+.375*sin(i*.53)+.78*cos(i*1.56)
		var at:=Vector3(x,.16,-1.21)
		p.rod(at,at+Vector3(x*.179,.74+absf(h),-.33),.21,p.vary(Color("83bad2")),p.GLASS,6,.024)
		p.rod(at,at+Vector3(.093,.47+absf(h)*.41,.03),.124,p.vary(FROST),p.STONE,7,.013)
	for i in 41:
		var at:=Vector3(p.rng.randf_range(-1.72,1.72),.195,p.rng.randf_range(-.84,.91))
		var mid:=at+Vector3(.149,.0,.062)
		p.rod(at,mid,.006,p.PALE,p.GLASS,4)
		p.rod(mid,mid+Vector3(.092,0,-.031),.005,p.PALE,p.GLASS,4)
	tool.part(n,p,"Rift")

func _wolf(n,at:Vector3):
	var pivot:=Node3D.new()
	pivot.name="Wolf"
	pivot.position=at
	pivot.rotation.y=2.573
	n.add_child(pivot)
	var body:=Wolf.new()
	pivot.add_child(body)
	body.name="Body"
	var glow:=StandardMaterial3D.new()
	glow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	body.setup("frost",true,glow)
	body.scale=Vector3.ONE*.92
	return body

func _echo(t,n):
	var actor:=Echo.new()
	actor.name="Echo"
	n.add_child(actor)
	actor.position=Vector3(-.656,.199,-.371)
	actor.rotation.y=-2.67
	actor.setup("hero")
	actor.outfit(t.g.build.race,t.g.build.job,t.g.build.dye)
	var aura:=ShaderMaterial.new()
	aura.shader=Spirit
	aura.set_shader_parameter("tint",Color("65c6f5"))
	aura.set_shader_parameter("power",.16)
	for part in actor.find_children("*","MeshInstance3D",true,false):
		part.material_override=aura
		part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	actor.pose(.07,"idle",.0)
	return actor

func _pose(n):
	var echo=n.get_node("Echo")
	var wolf=n.get_node("Wolf/Body")
	if stage==DUEL:
		var hit:=bool(data.strikes)
		n.get_node("Lock").position=clasp()
		n.get_node("Chain").visible=not hit
		echo.rotation.y=-1.827
		echo.pose(.06,"attack",.269 if not hit else .374,data.strikes)
		wolf.update(.05,"hit" if hit else "attack",.391)
	elif stage==PAIR:
		n.get_node("Pledge").position=TRACK[0]
		n.get_node("Path").visible=bool(data.hand)
		n.get_node("Wolf").rotation.y=3.61 if data.hand else 2.573
		wolf.update(.04,"idle",0.)
		echo.position=TRACK[0]+Vector3(0,-.067,-.666) if data.hand else Vector3(-.656,.199,-.371)
		echo.rotation.y=-1.571 if data.hand else -2.67
		echo.pose(.05,"idle" if not data.hand else "block",.19)

func setup(t,n):
	var tool=t.weigh.scenery
	_bridge(n,tool)
	var echo=_echo(t,n)
	var wolf=_wolf(n,Vector3(1.125,.2,-.429))
	if stage in [WATCH,RECALL]:
		echo.position.x=0.
		wolf.scale*=.79
		var line:=Pieces.new()
		line.rod(Vector3.ZERO,Vector3.BACK,.016,line.PALE,line.LIGHT,6,.037)
		tool.part(n,line,"Trail").hide()
		for i in 3:
			var p:=Pieces.new()
			p.band(.0,.0,-.053,.303,.046,p.DARK,p.METAL)
			p.ring(0,0,-.007,.264,-.007,.302,p.BRASS,p.METAL,26)
			for j in i+1:
				var x:float=(j-.5*i)*.117
				p.rod(Vector3(x,0,-.139),Vector3(x,0,.139),.024,p.IVORY,p.METAL,9)
			tool.part(n,p,"Mark"+str(i),PLATES[i])
			var q:=Pieces.new()
			q.ring(0,0,0,.286,0,.369,q.FIRE,q.LIGHT,28)
			for j in 5:
				var x:=cos(j*2.513)
				var z:=sin(j*2.513)
				q.rod(Vector3.ZERO,Vector3(x*.389,.011,z*.422),.021,q.FIRE,q.LIGHT,8,.004)
			tool.part(n,q,"Flare"+str(i),PLATES[i]).hide()
		if stage==WATCH:_beat(n)
	elif stage==DUEL:
		var p:=Pieces.new()
		p._hoop(Vector3.ZERO,.127,.038,.038,p.BRASS)
		p.jewel(0.,0.,.052,.065,p.FIRE,p.LIGHT)
		tool.part(n,p,"Lock")
		var chain:=Pieces.new()
		for i in 7:chain._hoop(Vector3(.823+.054*i,1.027+.046*i,.143-.081*i),.063,.018,.021,chain.BRONZE,9)
		tool.part(n,chain,"Chain")
		_pose(n)
	elif stage==PAIR:
		var p:=Pieces.new()
		p.band(.0,.0,-.015,.17,.041,p.BRONZE,p.METAL)
		p.band(.0,.0,.026,.134,.017,p.TEAL,p.GLASS)
		p.jewel(0,.084,.0,.069,p.IVORY,p.LIGHT)
		tool.part(n,p,"Pledge",TRACK[0])
		var q:=Pieces.new()
		for i in TRACK.size():
			if i>0:q.rod(TRACK[i-1],TRACK[i],.019,q.PALE,q.GLASS,8)
			var at:Vector3=TRACK[i]
			for s in [-1.,1.]:
				q.box(at.x+s*.062,at.y+.027,at.z+s*.029,.076,.028,.137,q.SNOW,q.CLOTH)
		tool.part(n,q,"Path")
		_pose(n)

func outcome(t,n):
	var tool=t.weigh.scenery
	_bridge(n,tool)
	if t.choice(47)==1:
		_wolf(n,Vector3(1.197,.207,-.493))
		speaker(n,"guard","Watch",Vector3(-1.234,.213,-.251),.824)
		var p:=Pieces.new()
		for i in 7:
			for s in [-1.,1.]:
				p.box((i-3)*.463,.204,.474+.167*s+.041*sin(i*3.),.194,.018,.084,p.SNOW,p.CLOTH)
		tool.part(n,p,"TwoTracks")
	else:
		speaker(n,"guard","Watch",Vector3(.943,.213,-.178),-.521)
		speaker(n,"citizen","Traveller",Vector3(-.429,.213,-.178),.526)
		var p:=Pieces.new()
		for i in 7:
			p.ring((i-3)*.168,.652,.204,.106,.208,.066,p.BRASS,p.METAL,12)
		tool.part(n,p,"BrokenChain")

func camera(_t)->Array:
	return [Vector3(0,.878,-.032),Vector3(0,1.056,1.),8.346] if stage in [WATCH,RECALL,PAIR] else [Vector3(0,1.03,-.053),Vector3(0,.488,1.),8.013]

func controls(t,h,c:Vector2,w:float):
	var recap:String=t.frost32.attack_name()
	match stage:
		VOICE:
			t.g.wild.atlas._two_lines(h,t.frost32.testimony(t),c+Vector2(0,-73),w,20,h.IVORY)
			t.journal.fit(h,recap,c+Vector2(0,29),22,w,h.GOLD,h.BODY)
			t.journal._lines(h,["Вспомни, куда падали удары.","На льду останутся трещины."],c+Vector2(0,88),w,21)
			h.button("mines34_show","Посмотреть",c+Vector2(0,225),w,true,62)
		WATCH:
			t.journal.fit(h,recap,c+Vector2(0,-75),22,w,h.GOLD,h.BODY)
			t.journal._lines(h,["«Узнаёшь руку?»","Удар %d из %d    ·    %s"%[beat+1,data.length,SIDES[lane(beat)]]],c+Vector2(0,-12),w,21)
			h.button("mines34_hold","Продолжить показ" if data.manual else "По одному удару",c+Vector2(0,139),w,false,59)
			h.button("mines34_next","Следующий удар" if beat+1<data.length else "Попробовать",c+Vector2(0,225),w,true,62)
		RECALL:
			t.journal._lines(h,["Коснись граней по порядку.","Тень подождёт."],c+Vector2(0,-86),w,21)
			t.journal.fit(h,"Удары   %d / %d"%[data.count,data.length],c+Vector2(0,23),22,w,h.GOLD,h.BODY)
			info(t,h,c,w,103)
			h.button("mines34_show","Посмотреть ещё раз",c+Vector2(0,225),w,false,62)
			for i in 3:interact(h,"ice"+str(i),point(t,PLATES[i]),44.)
		PACT:
			t.journal._lines(h,["«Ты помнишь, как ударить.","А как отпустить?»","Вожак рвётся вслед за Тенью.","Под мехом звякнул ошейник."],c+Vector2(0,-93),w,21)
			pair(h,c,w,217,["duel","hand"],["Вызов","Дать руку"])
		DUEL,PAIR:
			var fight:=stage==DUEL
			var walk:=not fight and bool(data.hand)
			var lines:=["Проведи звезду по следам.","Не оставляй Тень одну."] if walk else ["Подай Тени звезду.","Сведи два круга."] if not fight else ["Сбей замок под клыками.","Веди кольцо к метке.","Тень прикроет тебя."]
			t.journal._lines(h,lines,c+Vector2(0,-96),w,20)
			info(t,h,c,w,87)
			if not data.hand and not data.strikes:h.button("mines34_back","К выбору",c+Vector2(0,219),w,false,62)
			if walk:
				for i in range(maxi(0,step-1),TRACK.size()):ring(h,point(t,TRACK[i]),37. if i==maxi(0,step-1) else 19.)
			else:
				ring(h,point(t,clasp() if fight else TRACK[0]),42.)
				ring(h,point(t,pull() if fight else palm()),26.)
