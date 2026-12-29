extends "res://chronicle/forest34.gd"

const OFFER="У затонувшей башни"
const INTRO="Поймать миг, когда вода замирает"
enum {RIPPLE=1, SISTER, PULL, STRIKE, END}
const LOOP=Vector3(-.141,1.312,.519)
const SMALL=Vector3(1.076,1.217,.083)
const WAIT=Vector3(-.151,.431,.657)
var tide:=0.
var breath:=0.

func reset():
	note=""
	data={"manual":0,"pulse":0}
	stage=0
	drift=0.
	held=false
	tide=0.
	breath=0.
func marker()->String:return "passage38"
func opening(_t)->int:return RIPPLE
func title(_t)->String:return ["","Двойной отблеск","Две ладони","На три","Малый колокол","Два удара"][stage]
func hint()->String:return "Дождись, когда блики сойдутся, и натяни петлю."
func validate(_t):
	data.manual=clampi(data.manual,0,1)
	data.pulse=clampi(data.pulse,0,3)
	if stage==END:stage=RIPPLE
func coda(t)->Array:
	return ["Отражение всплыло вместе с канатом." if t.choice(38)==0 else "Пальцы разжались. Под водой пусто.",
		"«По весне я учил её звонить.","Она била дважды, ждала, пока я","откликнусь. Столько лет тишины…»",
		"Два удара слились. На дне ползёт краб.","В панцире застрял язык набата."]
func speak(t):
	if stage==RIPPLE:t.speech.say(t,t.marsh32.beats(t)[0].text,"Звонарь")
	elif stage==SISTER:t.speech.say(t,"Там, под водой! Сестра моя. Обеими руками держится за верёвку набата.","Звонарь")
	elif stage==END:t.speech.say(t,"По весне я учил её звонить. Она била дважды, ждала, пока я откликнусь. Столько лет тишины…","Звонарь")

func press(t,key:String):
	if stage==RIPPLE:
		if key=="time":data.manual=1-data.manual
		elif key=="pulse" and data.manual:data.pulse=(data.pulse+1)%4
		else:return
		note=""
		shine(t)
	elif stage==SISTER:
		if key=="pull":t.mines.start(t,PULL)
		elif key=="small":t.mines.start(t,STRIKE)
	elif stage in [PULL,STRIKE]:
		if key=="back":t.mines.start(t,SISTER)
		elif stage==STRIKE and key=="strike":t.mines.resolve(t,1)

func can_drag()->bool:return stage in [RIPPLE,PULL]
func handle()->Vector3:return LOOP if stage==RIPPLE else WAIT
func goal()->Vector3:return WAIT if stage==RIPPLE else Vector3(-.568,1.718,.425)
func complete_drag(t):
	if stage==RIPPLE:
		if data.pulse==2:t.mines.start(t,SISTER)
		else:note="Блики разошлись. Снова возьмись за петлю."
	elif stage==PULL:t.mines.resolve(t,0)

func tick34(t,dt:float):
	if stage==RIPPLE and not held and not data.manual:
		tide+=dt
		if tide>=1.08:
			tide=fmod(tide,1.08)
			data.pulse=(data.pulse+1)%4
			shine(t)
			t.g.hud.queue_redraw()
	elif stage==END and breath<2.4:
		breath=minf(2.4,breath+dt)
		var n=site(t)
		if n!=null and n.has_node("Mirror"):motion(n,t.choice(38),breath/2.4)

func shine(t):
	var n=site(t)
	if n!=null and n.has_node("Light0"):glints(n)
func glints(n):
	var gap:float=[.568,.321,0.,.321][data.pulse]
	for i in 2:
		var spot=n.get_node("Light"+str(i))
		spot.position=Vector3(.284+gap*(i*2-1),.19,.592+.082*i)
		spot.scale=Vector3.ONE*(1.21 if data.pulse==2 else .83)

func motion(n,answer:int,d:float):
	var shade=n.get_node("Mirror")
	var ease_in:=smoothstep(.15,.90,d)
	shade.position.y=.226+ease_in*.735 if answer==0 else .226-ease_in*1.263
	shade.visible=answer==0 or d<.913
	if answer==1:
		for i in 2:shade.get_node("Reach"+str(i)).rotation.z=(i*2-1)*lerpf(.369,-.926,smoothstep(.0,.354,d))
		var chime=n.get_node("Small")
		chime.rotation.z=.536*sin(d*16.)*(1.-d)

func reflection(n,tool):
	var shade:=Node3D.new()
	shade.name="Mirror"
	n.add_child(shade)
	shade.position=Vector3(.224,.226,.287)
	var q:=Pieces.new()
	q.ring(0,0,-.295,.312,.341,.136,q.TEAL,q.GLASS,19)
	q.ring(0,0,.341,.136,.458,.186,q.PALE,q.GLASS,19)
	q.ring(0,0,.458,.186,.637,.141,q.PALE,q.GLASS,19)
	q.ring(0,0,.637,.141,.729,.016,q.BLUE,q.GLASS,19)
	for i in 7:
		var x:float=(i-3)*.039
		q.rod(Vector3(x,.656,-.061),Vector3(x*.96,.19,-.24),.046,q.BLUE,q.GLASS,7,.009)
	for s in [-1.,1.]:
		q.rod(Vector3(.087*s,.563,.176),Vector3(.033*s,.555,.18),.011,q.TEAL,q.GLASS,7)
		q.rod(Vector3(.181*s,.296,.014),Vector3(.243*s,.152,.208),.062,q.PALE,q.GLASS,8)
	tool.part(shade,q,"Reflection")
	for i in 2:
		var p:=Pieces.new()
		var s:=i*2-1
		p.rod(Vector3.ZERO,Vector3(-.123*s,.24,.0),.061,p.PALE,p.GLASS,9,.042)
		for j in 4:p.rod(Vector3(-.118*s,.226,(j-1.5)*.023),Vector3(-.172*s,.327-.008*j,(j-1.5)*.021),.014,p.IVORY,p.GLASS,7,.009)
		tool.part(shade,p,"Reach"+str(i),Vector3(s*.243,.152,.208)).rotation.z=.369*s

func belfry(n,tool,departed:=false):
	stream(n,tool)
	var p:=Pieces.new()
	for i in 6:
		for s in [-1,1]:
			p.box(1.417*s,i*.273+.148,-.363,.343,.267,.432,p.vary(p.SLATE),p.STONE)
			p.box(1.417*s,i*.273+.148,-.363,.356,.072,.445,p.BEAM,p.WOOD)
	p.box(0,1.831,-.372,3.243,.189,.37,p.BEAM,p.WOOD)
	p.box(-1.047,.208,.058,.911,.155,1.268,p.OAK,p.WOOD)
	p.rod(Vector3(.22,1.814,-.317),Vector3(.22,.213,.493),.032,p.BRONZE,p.WOOD,10)
	p.rod(Vector3(1.076,1.837,-.384),Vector3(1.076,1.597,.083),.044,p.BRASS,p.METAL,9)
	for i in 5:p.ring(.182,.347,.164+i*.002,.216+i*.125,.164+i*.002,.225+i*.125,p.PALE,p.GLASS,36)
	tool.part(n,p,"Reeds")
	var q:=Pieces.new()
	q.ring(0,0,.028,.064,-.052,.143,q.COPPER,q.METAL,18)
	q.ring(0,0,-.052,.143,-.321,.212,q.BRASS,q.METAL,18)
	q.ring(0,0,-.321,.212,-.405,.301,q.COPPER,q.METAL,18)
	q.band(0,0,-.456,.306,.061,q.BRASS,q.METAL,18)
	q.jewel(0,-.497,0,.071,q.IRON)
	tool.part(n,q,"Small",Vector3(1.076,1.597,.083))
	if not departed:speaker(n,"priest","Ringer",Vector3(-1.024,.284,.047),.503)

func setup(t,n):
	var tool=t.weigh.scenery
	belfry(n,tool)
	if stage!=RIPPLE:reflection(n,tool)
	else:
		for i in 2:
			var p:=Pieces.new()
			p.jewel(0,0,0,.062,p.IVORY,p.LIGHT)
			p.ring(0,0,.021,.202,.021,.171,p.PALE,p.GLASS,24)
			tool.part(n,p,"Light"+str(i))
		glints(n)
	if can_drag():
		var q:=Pieces.new()
		q._hoop(Vector3.ZERO,.121,.033,.037,q.BRASS)
		q.rod(Vector3(.022,.109,0),Vector3(.068,.226,.023),.033,q.OAK,q.WOOD,8)
		tool.part(n,q,"Gift",handle())

func outcome(t,n):
	var tool=t.weigh.scenery
	belfry(n,tool,t.choice(39)>=0)
	reflection(n,tool)
	motion(n,t.choice(38),breath/2.4 if stage==END else 1.)

func camera(_t)->Array:return [Vector3(0,1.012,.0),Vector3(0,.875,1.),7.36]
func controls(t,h,c:Vector2,w:float):
	if stage==RIPPLE:
		t.g.wild.atlas._two_lines(h,t.marsh32.beats(t)[0].text,c+Vector2(0,-94),w,20,h.IVORY)
		t.journal._lines(h,["Когда блики совпадут, возьми петлю","и протяни вниз. Пока держишь петлю,","вода не шевелится."],c+Vector2(0,-25),w,20)
		var cue:="Тяни сейчас!" if data.pulse==2 else "Два блика · "+str(data.pulse+1)+" / 4"
		t.journal.fit(h,cue,c+Vector2(0,99),23,w,h.GOLD,h.BODY)
		info(t,h,c,w,158)
		ring(h,point(t,handle().lerp(goal(),drift)),39.)
		ring(h,point(t,goal()),28.)
		if data.manual:pair(h,c,w,237,["time","pulse"],["Пустить время","Ещё волна"])
		else:h.button("mines34_time","Без спешки",c+Vector2(0,237),w,false,59)
	elif stage==SISTER:
		t.journal._lines(h,["Звонарь","«Там, под водой! Сестра моя.","Обеими руками держится","за верёвку набата».","","Малый колокол зовёт домой.","Что она выберет, если услышит?"],c+Vector2(0,-112),w,20)
		pair(h,c,w,218,["pull","small"],["Тянуть вместе","В малый"])
	elif stage==PULL:
		t.journal._lines(h,["Перехвати верёвку снизу.","Тяни к звонарю, вверх и влево."],c+Vector2(0,-64),w,21)
		guides(t,h,c,w)
	else:
		interact(h,"strike",point(t,SMALL))
		t.journal._lines(h,["Выжди тишину.","Коснись малого колокола."],c+Vector2(0,-71),w,21)
		h.button("mines34_back","Назад",c+Vector2(0,226),w,false,59)
