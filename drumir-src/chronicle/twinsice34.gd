extends "res://chronicle/floe34.gd"
const OFFER="Проверить лёд у переправы"
const INTRO="Перевести двоих через разлом"
enum {ASK=1,PACK,FIRST,SECOND,CHOICE,END}
func reset():
	data={"load":0,"first":0}
	stage=0
	note=""
	held=false
	drift=0.
func marker()->String:return "passage46"
func opening(_t)->int:return ASK
func validate(_t):
	data.load=clampi(data.load,0,3)
	data.first=clampi(data.first,0,1)
	if stage==END:stage=ASK
	if stage>PACK and data.load!=2:stage=PACK
func title(_t)->String:return ["","Один шаг на двоих","Кому дать вьюк?","Сначала — куда?","Второй шаг","Два силуэта","Плата за переход"][stage]
func hint()->String:return "У разлома ждёт дозорный с девочкой."
func words()->Array:return ["Дозорный","Я тяжелее. Переложи поклажу. Ступай сначала на белое, а потом на синее. Не ставь нас на одну льдину."]
func coda(t)->Array:
	if t.choice(46):return ["Твой свист перекрыл хруст.","Пока девочка бежала к отцу,","волк схватил твою тень.","На новом берегу она не встала."]
	return ["Девочка подняла руку.","«Я запомню, как тебя звали».","В белой полосе нет тени.","Чьи же следы идут за вами?"]
func at(person:int,landed:bool)->Vector3:
	return Vector3((person*2-1)*.844,.093,-.422 if landed else .599)
func press(t,key:String):
	if key=="back":
		data.first=0
		t.mines.start(t,PACK if stage>PACK else ASK)
	elif stage==ASK and key=="share":t.mines.start(t,PACK)
	elif stage==PACK:
		if key=="child" or key=="adult":
			data.load=clampi(data.load+(1 if key=="child" else -1),0,3)
			arrange(t)
		if key=="go":
			if data.load==2:t.mines.start(t,FIRST)
			else:note="Плита уходит в воду. Уравняй вес на обоих краях."
	elif stage in [FIRST,SECOND] and key in ["left","right"]:
		var which:=int(key=="right")
		if stage==FIRST:
			if which==1:note="На синей льдине проступила вода. Сначала белая!"
			else:
				data.first=0
				t.mines.start(t,SECOND)
		elif which==data.first:note="Под двумя сразу лёд не выдержит."
		else:t.mines.start(t,CHOICE)
	elif stage==CHOICE:
		if key=="call":t.mines.resolve(t,1)
		if key=="step":t.mines.resolve(t,0)
func arrange(t):
	var n=site(t)
	for j in 3:
		var x:=int(j<data.load)
		n.get_node("Bag"+str(j)).position=at(x,false)+Vector3((x*2-1)*.406,.1+.223*j,.0)
	for j in 2:n.get_node("Slab"+str(j)).position.y=(data.load-2)*.081*(1-2*j)
func crossing(n,tool,count:int):
	ice(n,tool,true)
	var p:=Pieces.new()
	for i in 7:
		var z:=(i-3)*.297
		p.rod(Vector3(-.243+.18*sin(i),.052,z),Vector3(-.243+.18*sin(i+1),.052,z+.297),.042,p.EBONY,p.STONE,6)
	tool.part(n,p,"Fault")
	for j in 2:
		var q:=Pieces.new()
		q.band(at(j,true).x,-.42,.011,.491,.071,SNOW if not j else SHELF,q.STONE,12)
		tool.part(n,q,"Slab"+str(j))
		var person=speaker(n,"guard" if j==0 else "merchant","Father" if not j else "Daughter",at(j,j<count),2.86 if j==0 else 3.47)
		if j==1:person.scale*=.69
func setup(t,n):
	if stage==END:outcome(t,n)
	else:
		crossing(n,t.weigh.scenery,clampi(stage-FIRST,0,2))
		if stage==PACK:
			for i in 3:
				var p:=Pieces.new()
				p.band(0,0,.0,.147,.193,p.OAK,p.WOOD,12)
				p.band(0,0,.127,.15,.046,p.BRONZE,p.METAL,12)
				t.weigh.scenery.part(n,p,"Bag"+str(i))
			arrange(t)
		if stage==CHOICE:shadow(n,t.weigh.scenery,false)
func shadow(n,tool,gone:bool):
	var p:=Pieces.new()
	var x:=.21 if not gone else 1.029
	p.band(x,.429,.027,.231,.015,p.EBONY,p.STONE,12)
	for i in [-1.,1.]:
		p.rod(Vector3(x,.049,.52),Vector3(x+i*.207,.057,.92),.053,p.EBONY,p.STONE,8)
		p.rod(Vector3(x,.048,.32),Vector3(x+i*.36,.056,.19),.044,p.EBONY,p.STONE,7)
	tool.part(n,p,"Taken" if gone else "Shade")
func outcome(t,n):
	crossing(n,t.weigh.scenery,2)
	if t.choice(46):
		shadow(n,t.weigh.scenery,true)
		var p:=Pieces.new()
		for d in [-1.,1.]:
			p.ring(1.12+d*.153,.61,.089,.012,.446,.091,SNOW,p.STONE,7)
			p.jewel(1.12+d*.121,.616,.604,.046,p.BRONZE,p.LIGHT)
		p.band(1.12,.57,.419,.256,.133,SHELF,p.STONE,11)
		t.weigh.scenery.part(n,p,"Muzzle")
	else:
		n.get_node("Daughter").respond("open")
		var p:=Pieces.new()
		for i in 4:p.band((i%2-.5)*.31,.83-.297*i,.029,.078,.023,p.CHALK,p.LIGHT,9)
		t.weigh.scenery.part(n,p,"NewTracks")
func camera(_t)->Array:return [Vector3(0,.601,0),Vector3(0,1.188,1.),7.08]
func controls(t,h,c:Vector2,w:float):
	if stage==ASK:
		frost_prompt(t,h,c,w,["У девочки раненая нога.","Отец несёт всю поклажу.","Трещина уже дошла до него."])
		h.button("mines34_share","Разобрать поклажу",c+Vector2(0,209),w,true,62)
		return
	if stage==PACK:
		t.journal._lines(h,["Каждый вьюк весит одну меру.","Отец    %d    ·    дочь    %d"%[7-data.load,3+data.load],"Кому передать вьюк?"],c+Vector2(0,-85),w,21)
		pair(h,c,w,25,["adult","child"],["Отцу","Дочери"])
		h.button("mines34_go","Проверить лёд",c+Vector2(0,101),w,true,60)
	elif stage==CHOICE:
		t.journal._lines(h,["«Папа, он бежит за нами!»","Перед тобой светлая полоса.","Если окликнешь волка, он","унесёт твою тень."],c+Vector2(0,-76),w,20)
		pair(h,c,w,111,["step","call"],["Войти в свет","Отвлечь"])
	else:
		caption(t,h,c,w,1)
		t.journal._lines(h,["Коснись льдины для отца." if stage==FIRST else "Теперь проведи дочь."],c+Vector2(0,69),w,20)
		for i in 2:interact(h,"left" if not i else "right",point(t,at(i,true)),41.)
	info(t,h,c,w,166)
	return_button(h,c,w)
