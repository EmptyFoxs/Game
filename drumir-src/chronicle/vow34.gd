extends "res://chronicle/minepiece34.gd"

const LINE=preload("res://voices23/testimony.gd").SCENES[9]
const FILM=preload("res://dub23/lines.gd")
const OFFER="Собрать присягу"
const INTRO="Алтарь в казармах или старый проход"
const RUNES=["Я присягаю","до последнего","удара"]
const FAMILY_AT=Vector2(.0,-.436)
const SEATED=Vector2(1.314,.231)
const SEAL=Vector3(.0,1.01,.07)
const PEN=Vector3(1.062,1.434,.416)
enum {ROWS=1,TERM,LISTEN,INK,FAMILY,CUP,END}
var picked:=-1
var origin:=Vector2.ZERO
var travel:=0.
var turn_to:=-1

func reset():
	stage=0
	note=""
	picked=-1
	data={"order":312,"cup":0,"paces":0}

func opening(t)->int:
	data.order=312 if t.choice(8)==0 else 231
	return ROWS

func marker()->String:return "witness9" if stage==FAMILY else "passage9"

func validate(t):
	data.cup=clampi(data.cup,0,2)
	data.paces=clampi(data.paces,0,10000)
	if data.order not in [123,132,213,231,312,321]:data.order=312
	if data.order!=123:stage=ROWS
	elif stage==ROWS or not t.living.oath:stage=TERM
	elif stage==END or (stage>LISTEN and not t.evidence(9)):stage=LISTEN
	elif stage==CUP and data.cup!=2:stage=FAMILY

func title(t)->String:
	match stage:
		ROWS:return "Строка по кускам"
		TERM:return "Чей последний удар?"
		LISTEN:return "Долг длиною в жизнь"
		INK:return "Дата под крестом"
		FAMILY:return "На полковой кухне"
		CUP:return "Чай для прадеда"
	return "Перо солдата" if t.choice(9)==0 else "Старая кружка"

func hint()->String:
	if stage==FAMILY:return "Вернись к глашатаю. За дверью кухни разыщи правнучку солдата."
	if stage==CUP:return "Приведи правнучку с кружкой к алтарю, пока не остыл чай."
	return "В полковой часовне остались осколки присяги. Восстанови строку и выбери срок."

func coda(t)->Array:
	var finish:=["«Слышите? Сердце молчит». Он свободен.","Только он может дать отбой.","Барабанщику придётся сменить дробь."] if t.living.oath==1 else ["Снаружи бьёт городской колокол.","«Не умолкает. Я остаюсь».","Без солдата полк не услышит отбой."]
	if t.choice(9)==0:return ["На полях дата его смерти. Перо дрожит.","«Как странно. Я помню этот день»."]+finish
	return ["«Ты всё ещё любишь крепкий?»","Он узнаёт отбитое ушко своей кружки."]+finish

func _line(t)->String:
	if stage==CUP:return LINE.aside[1]
	if stage==INK:return LINE.trick if t.evidence(9)==2 else LINE.yes
	if stage==FAMILY:return "Синюю разбили, когда пришла весть. У его кружки я сама склеила ушко."
	if stage==LISTEN and note!="":return LINE.no if note=="Сын родился после похода." else LINE.tell
	if stage==LISTEN:return LINE.open
	return ""

func speak(t):
	if stage in [ROWS,TERM,LISTEN] and note=="":
		var b:Dictionary=t.speech.scene(t)[stage-1]
		t.speech.play(t,b.key,b.text,b.speaker)
	elif stage!=END:t.speech.say(t,_line(t),"Правнучка" if stage==FAMILY else LINE.speaker)

func strip(i:int)->Vector3:return Vector3(.0,1.02,.61*(i-1))
func word(i:int)->int:return int(str(data.order)[i])-1

func grab(t,p:Vector2)->bool:
	picked=-1
	origin=p
	travel=0.
	turn_to=-1
	if stage==ROWS:
		for i in 3:
			var delta:=p-point(t,strip(i))
			if absf(delta.x)<144 and absf(delta.y)<41:picked=i
	elif stage==INK and p.distance_to(point(t,PEN))<68.:picked=0
	if picked>=0:note=""
	return picked>=0

func drag(t,p:Vector2):
	if picked<0:return
	var n=site(t)
	if stage==ROWS:
		var gap:=point(t,strip(1)).y-point(t,strip(0)).y
		travel=clampf((p.y-origin.y)/maxf(1.,gap),-picked,2-picked)
		turn_to=roundi(picked+travel)
		var slab=n.get_node("Row"+str(picked))
		slab.position=strip(picked)+Vector3(0,.114,travel*.61)
	elif stage==INK:
		var path:=point(t,SEAL)-point(t,PEN)
		travel=clampf((p-origin).dot(path)/path.length_squared(),0.,1.)
		n.get_node("Pen").position=PEN.lerp(SEAL,travel)
		n.get_node("Pen").rotation.z=travel*.39

func cancel(t):
	picked=-1
	if site(t)==null:return
	if stage==ROWS:_arrange(site(t))
	elif stage==INK:
		site(t).get_node("Pen").position=PEN
		site(t).get_node("Pen").rotation.z=0.

func release(t):
	if picked<0:return
	if stage==INK:
		if travel>.88:
			picked=-1
			t.mines.resolve(t,0)
		else:
			note="Подведи остриё к кресту."
			cancel(t)
		return
	if turn_to>=0 and turn_to!=picked:
		var seq:=[word(0)+1,word(1)+1,word(2)+1]
		var a:int=seq[picked]
		seq[picked]=seq[turn_to]
		seq[turn_to]=a
		data.order=100*seq[0]+10*seq[1]+seq[2]
		note="Клятва ещё не читается. Поменяй плиты."
		t.g.sound.play("reply")
	cancel(t)
	if data.order==123:t.mines.start(t,TERM)

func press(t,key:String):
	match stage:
		TERM:
			if key in ["heart","bell"]:
				t.living.oath=1 if key=="heart" else 2
				t.mines.start(t,LISTEN)
		LISTEN:
			if key in ["ask","born"]:
				note="Сын родился после похода." if key=="born" else "Где заканчивается присяга?"
				speak(t)
			elif key in ["death","trick"]:
				t.living.clues[9]=1 if key=="death" else 2
				note=""
				t.speech.say(t,LINE.trick if key=="trick" else LINE.yes,LINE.speaker)
			elif key in ["pen","family"] and t.evidence(9):
				t.mines.start(t,INK if key=="pen" else FAMILY)
		INK,FAMILY:
			if key=="back":
				t.mines.start(t,LISTEN)
				return
			if stage!=FAMILY:return
			if key in ["blue","clay"]:
				data.cup=1 if key=="blue" else 2
				_pick(site(t))
				note="Синий кубок глашатая. Целый." if data.cup==1 else "Золотой шов на глине."
			elif key=="bring" and data.cup==2:t.mines.start(t,CUP)
		CUP:
			if key=="tea" and data.paces==10000:t.mines.resolve(t,1)

# The kitchen and the altar front the same unobstructed alley. The
# daughter travels on the east side. A detour by the player never strands
# her, and a save resumes the same walk within the streamed district.
func departure(t)->Vector2:return t.g.wild.center(2)+t.road.CONTACT[1]+FAMILY_AT
func doorstep(t)->Vector2:return t.g.wild.center(2)+t.road.ENTRY[1]+SEATED

func _place(t,n):
	var kin=n.get_node("Kin")
	var a:=departure(t)
	var b:=doorstep(t)
	var at:Vector2=a.lerp(b,data.paces*.0001)
	kin.global_position=t.g.floor_pos(at)
	kin.walking(data.paces<10000)
	kin.rotation.y=atan2(b.x-a.x,b.y-a.y) if data.paces<10000 else -1.38
	n.get_node("Cup").visible=data.paces>=10000

func walk_kin(t,dt:float):
	if stage!=CUP or data.paces>=10000 or dt<=0.:return
	var n=site(t)
	if not is_instance_valid(n):return
	var step:=ceili(10000.*6.75*minf(.06,dt)/departure(t).distance_to(doorstep(t)))
	data.paces=mini(10000,data.paces+step)
	_place(t,n)

func _arrange(n):
	for i in 3:
		var block=n.get_node("Row"+str(i))
		block.position=strip(i)
		block.get_node("Pin").position.x=(word(i)-1)*.354

func _rows(n,tool):
	var p:=Pieces.new()
	p.box(0,.425,.0,2.29,.84,1.926,p.SLATE)
	p.box(0,.871,.0,2.44,.091,2.037,p.BRONZE,p.METAL)
	for sign in [-1.,1.]:
		for j in 3:
			var z:float=(j-1)*.672
			p.band(sign*1.238,z,.909,.093,.356,p.IVORY,p.CLOTH,12)
			p.jewel(sign*1.238,1.301,z,.055,p.FIRE,p.LIGHT)
	tool.part(n,p,"Reliquary")
	for i in 3:
		var chip:=Pieces.new()
		chip.box(0,-.051,0,2.114,.19,.52,chip.STONE_GREY)
		for x in [-.984,.984]:chip.box(x,.05,.0,.105,.037,.517,chip.BRASS,chip.METAL)
		var slab=tool.part(n,chip,"Row"+str(i))
		var pin:=Pieces.new()
		pin.band(0,-.195,.048,.061,.017,pin.PALE,pin.GLASS,9)
		tool.part(slab,pin,"Pin")
	_arrange(n)

func _mug(n,tool,old:bool,at:Vector3):
	var p:=Pieces.new()
	p.band(0,0,.0,.142,.052,p.BRONZE,p.METAL,14)
	p.ring(.0,.0,.051,.132,.342,.189,p.COPPER if old else p.TEAL,p.CLOTH,18)
	p.ring(.0,.0,.343,.201,.371,.202,p.IVORY,p.CLOTH,18)
	p.ring(.0,.0,.338,.18,.338,.0,p.BEAM,p.WATER,18)
	p._hoop(Vector3(.193,.212,.0),.139,.047,.024,p.COPPER if old else p.TEAL,16)
	if old:
		p.rod(Vector3(.281,.182,.041),Vector3(.365,.231,.04),.015,p.BRASS,p.LIGHT,8)
		p.rod(Vector3(.281,.182,-.04),Vector3(.365,.231,-.04),.015,p.BRASS,p.LIGHT,8)
	tool.part(n,p,"Cup" if old else "Blue",at)

func _pick(n):
	n.get_node("Cup").position.y=1.13 if data.cup==2 else .836
	n.get_node("Blue").position.y=1.13 if data.cup==1 else .836

func _altar(n,tool):
	var p:=Pieces.new()
	p.build("set9")
	tool.part(n,p,"Shrine")
	tool.actor(n,"herald","Veteran",-1.306,.247)
	n.get_node("Veteran").rotation.y=1.15

func setup(t,n):
	var tool=t.weigh.scenery
	if stage==ROWS:
		_rows(n,tool)
		return
	if stage==FAMILY:
		var table:=Pieces.new()
		table.box(0,.763,.16,2.96,.138,.631,table.BEAM,table.WOOD)
		for x in [-1.15,1.15]:table.box(x,.36,.17,.132,.72,.418,table.OAK,table.WOOD)
		tool.part(n,table,"Kitchen")
		tool.actor(n,"citizen","Kin",FAMILY_AT.x,FAMILY_AT.y)
		_mug(n,tool,true,Vector3(.728,.836,.164))
		_mug(n,tool,false,Vector3(-.728,.836,.164))
		_pick(n)
		return
	_altar(n,tool)
	if stage==CUP:
		tool.actor(n,"citizen","Kin",SEATED.x,SEATED.y)
		_mug(n,tool,true,Vector3(.577,1.247,.429))
		_place(t,n)
	elif stage==INK:
		var pen:=Pieces.new()
		pen.make("quill")
		tool.part(n,pen,"Pen",PEN)
	else:
		tool.actor(n,"guard","Son",1.287,.127)
		var talisman:=Pieces.new()
		talisman.make("thread" if t.choice(8)==1 else "bucket")
		tool.part(n,talisman,"Cord" if t.choice(8)==1 else "Helmet",Vector3(-.086,1.834 if t.choice(8)==1 else 1.039,.078))

func outcome(t,n):
	var tool=t.weigh.scenery
	_altar(n,tool)
	if t.choice(9)==0:
		var signature:=Pieces.new()
		signature.make("quill")
		for k in 7:signature.box(-.16+.045*k,.024,.072,.016,.02,.064 if k%3 else .023,signature.WINE,signature.CLOTH)
		tool.part(n,signature,"Signature",SEAL)
	else:
		tool.actor(n,"citizen","Kin",1.32,.261)
		_mug(n,tool,true,Vector3(.021,1.046,.078))
	var token:=Pieces.new()
	if t.living.oath==1:token.make("bucket")
	else:
		token.rod(Vector3(.0,0,.0),Vector3(.0,.64,.0),.063,token.BRONZE,token.METAL,9)
		token.jewel(.0,.039,.0,.091,token.COPPER,token.METAL)
	tool.part(n,token,"Free" if t.living.oath==1 else "Bound",Vector3(-1.065,.038,.725) if t.living.oath==1 else Vector3(.808,.379,.43))

func camera(_t)->Array:
	if stage==ROWS:return [Vector3(0,1.01,0),Vector3(0,3.22,1.),6.13]
	if stage in [FAMILY,INK]:return [Vector3(0,1.074,0),Vector3(0,.56,1.),7.12]
	return [Vector3(0,.992,0),Vector3(0,.483,1.),7.61]

func controls(t,h,c:Vector2,w:float):
	var j=t.journal
	if stage in [ROWS,TERM,LISTEN]:
		var cue:Array=FILM.ACTS[9][stage-1]
		j.fit(h,FILM.CAST[cue[0]]+"   ·   "+cue[1],c+Vector2(0,-122),21,w,h.GOLD,h.BODY)
	match stage:
		ROWS:
			j._lines(h,["Две клятвы в шлеме." if t.choice(8)==0 else "Под засовом висели две клятвы.","Одна старше города, на другой","ещё не просохли чернила.","Собери строку на алтаре сверху вниз.","Перетащи плиту на место другой.","Начни со слов «Я присягаю»."],c+Vector2(0,-71),w,21)
			for i in 3:
				var slab=site(t).get_node("Row"+str(i))
				var at:=point(t,slab.position)
				h.draw_rect(Rect2(at-Vector2(139,29),Vector2(278,58)),Color(h.INK,.93))
				j.fit(h,RUNES[word(i)],at+Vector2(0,8),25,268,h.GOLD if i==picked else h.IVORY,h.BODY)
			j.fit(h,note,c+Vector2(0,207),20,w,h.GOLD,h.BODY)
		TERM:
			j._lines(h,["«Я присягаю до последнего удара…»","Выбранная строка останется в книге.","Сердце солдата остановилось давно.","Только свободный вправе дать отбой.","Колокол до сих пор звонит каждое утро.","Эта клятва удержит его на посту."],c+Vector2(0,-71),w,21)
			h.button("mines34_heart","…моего сердца",c+Vector2(0,172),w,true,61)
			h.button("mines34_bell","…городского колокола",c+Vector2(0,248),w,false,61)
		LISTEN:
			if t.evidence(9):
				t.g.wild.atlas._two_lines(h,LINE.trick if t.evidence(9)==2 else LINE.yes,c+Vector2(0,-42),w,21,h.IVORY)
				j._lines(h,["У креста до сих пор пустое место.","Впишет ли он дату? Или за ним","придёт кто-нибудь из семьи?"],c+Vector2(0,34),w,21)
				pair(h,c,w,219,["pen","family"],["Дать перо","За правнучкой"])
			else:
				t.g.wild.atlas._two_lines(h,_line(t),c+Vector2(0,-58),w,21,h.IVORY)
				for i in 4:h.button("mines34_"+["ask","born","death","trick"][i],[LINE.ask,LINE.guess[0],LINE.guess[1],LINE.tricks[t.g.build.job]][i],c+Vector2(0,27+71*i),w,false,61)
		INK,CUP:
			t.g.wild.atlas._two_lines(h,_line(t),c+Vector2(0,-71),w,21,h.IVORY)
			if stage==INK:
				ring(h,point(t,PEN))
				ring(h,point(t,SEAL),31.)
				j._lines(h,["Веди перо к кресту в книге.","Солдат сам закончит запись."],c+Vector2(0,31),w,21)
				j.fit(h,note,c+Vector2(0,138),20,w,h.GOLD,h.BODY)
				h.button("mines34_back","Вернуться к солдату",c+Vector2(0,246),w,false,60)
			elif data.paces<10000:
				j._lines(h,["Ты здесь первым. Нажми «Осмотреться»","и подожди её у алтаря."],c+Vector2(0,32),w,21)
			else:
				j._lines(h,["Она отходит ровно на два шага.","«Не бойся. Это твой дом».","Он тянется к знакомой кружке."],c+Vector2(0,17),w,22)
				h.button("mines34_tea","Оставить чай у книги",c+Vector2(0,227),w,true,66)
		FAMILY:
			t.g.wild.atlas._two_lines(h,"Правнучка   ·   "+_line(t),c+Vector2(0,-73),w,21,h.IVORY)
			j._lines(h,["Коснись кружки со следом починки.","Взять можно только одну."],c+Vector2(0,14),w,21)
			for i in 2:
				var at:=point(t,Vector3(-.728+1.456*i,1.041,.164))
				ring(h,at)
				h.zones["mines34_"+("clay" if i else "blue")]=Rect2(at-Vector2(64,59),Vector2(128,118))
			j.fit(h,note,c+Vector2(0,126),20,w,h.GOLD,h.BODY)
			if data.cup==2:h.button("mines34_bring","Вместе к алтарю",c+Vector2(0,183),w,true,60)
			h.button("mines34_back","Вернуться одному",c+Vector2(0,257),w,false,60)
