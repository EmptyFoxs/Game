extends "res://chronicle/minepiece34.gd"
const LINE=preload("res://voices23/testimony.gd").SCENES[4]
const OFFER="Подойти к корзинам"
const INTRO="Белые ладони или старый проход"
const CRADLE="passage4"
const CROSS="witness6"
const SPAN=1.03
const HIGH=1.21
enum {TRAIL=1, SEARCH, ASK, KNOCK, FIREFLY, END}
var next:=0
var held:=false

func reset():
	stage=0
	note=""
	held=false
	data={"inspect":-1,"knocks":0,"perch":0,"child":1}

func opening(t)->int:
	data.child=2 if t.choice(3)==0 else 0
	return SEARCH if t.living.trial==1 else TRAIL

func validate(t):
	data.child=2 if t.choice(3)==0 else 0
	data.inspect=clampi(data.inspect,-1,2)
	data.knocks=clampi(data.knocks,0,2)
	data.perch=clampi(data.perch,0,2)
	if stage==END or (stage>=ASK and (t.evidence(4)==0 or data.inspect!=data.child)):stage=SEARCH

func marker()->String:return CROSS if stage==TRAIL else CRADLE
func title(t)->String:
	match stage:
		TRAIL:return "Белая стена"
		SEARCH:return "След под корзиной"
		ASK:return "Ребята спрятались"
		KNOCK:return "Условный знак"
		FIREFLY:return "Между ручками"
	return "Стук изнутри" if t.choice(4)==0 else "Младший выходит"

func hint()->String:
	if stage==TRAIL:return "Пройди в обход. Мел оставил два знака на стене старой клети."
	return "Вернись к подвесным корзинам у выработки на Холме Гнолов."

func coda(t)->Array:
	if t.choice(4)==0:
		return ["Пятка дважды стукнула в стенку.","На третий раз из-под крышки высунулся","башмак. Слышно, как брат сдерживает смех.","За корзиной гнол выводит мелом своё имя.","Дети зовут его Мелом."]
	return ["Светляк сел на рукав младшего.","«Дай он с нами пойдёт. Он один не боится».","Ребёнок вылез и подал руку старшему.","Гнол пробует их окликнуть. Тишина.","Камень у алтаря поёт его голосом."]

func speak(t):
	if stage==ASK:t.speech.say(t,LINE.trick if t.evidence(4)==2 else LINE.tell,LINE.speaker)

func press(t,key:String):
	match stage:
		TRAIL:
			if key=="follow":t.mines.start(t,SEARCH)
		SEARCH:
			if key in ["tilt0","tilt1","tilt2"]:
				data.inspect=int(key.right(1))
				note=""
				_tilt(site(t))
			elif key=="lift" and data.inspect>=0:
				if data.inspect!=data.child:note="Коготь пересёк ладонь. Здесь уголь."
				else:
					t.living.clues[4]=1
					t.mines.start(t,ASK)
		ASK:
			if key=="feint" and t.evidence(4)!=2:
				t.living.clues[4]=2
				t.speech.say(t,LINE.trick,LINE.speaker)
			elif key=="step":t.mines.start(t,KNOCK)
			elif key=="light":t.mines.start(t,FIREFLY)
		KNOCK,FIREFLY:
			if key=="back":t.mines.start(t,ASK)
			elif stage==KNOCK and key in ["toe","sole"]:
				if (key=="sole")!=(data.knocks==2):
					data.knocks=0
					note="Доска загудела. Попробуй с начала."
				else:
					note=""
					data.knocks+=1
					t.g.sound.play("reply")
					if data.knocks==3:
						_stomp(site(t),true,t.g)
						t.mines.resolve(t,0)
						return
				_stomp(site(t),key=="sole",t.g)
	_pose_if_needed(t)

func _pose_if_needed(t):
	if stage==FIREFLY and site(t)!=null:_fly(site(t),int(data.perch))

func _basket(i:int)->Vector3:return Vector3((i-1)*SPAN,HIGH,0)
func _perch(i:int)->Vector3:
	var x:float=(-1.53 if i==0 else (i-2)*SPAN)*(1. if data.child==2 else -1.)
	return Vector3(x,.89 if i==0 else 1.32-(i%2)*.27,.11)

func grab(t,p:Vector2)->bool:
	if stage!=FIREFLY or p.distance_to(point(t,_perch(data.perch)))>52:return false
	held=true
	next=data.perch+1
	note=""
	return true

func drag(t,p:Vector2):
	if not held:return
	var node=site(t).get_node("Firefly")
	if next<=3:
		var prev:=_perch(next-1)
		var goal:=_perch(next)
		var a:=point(t,prev)
		var b:=point(t,goal)
		var f:=clampf((p-a).dot(b-a)/maxf((b-a).length_squared(),1.),0.,1.)
		if p.distance_to(a.lerp(b,f))<60.:
			node.position=prev.lerp(goal,f)
			if p.distance_to(b)<39.:
				node.position=goal
				next+=1

func cancel(t):
	held=false
	if stage==FIREFLY and site(t)!=null:_fly(site(t),data.perch)

func release(t):
	held=false
	if next==4:
		t.mines.resolve(t,1)
		return
	if next-1==data.perch:note="Подведи огонёк ближе к ручке."
	data.perch=next-1
	_fly(site(t),data.perch)

func _fly(n,i:int):
	n.get_node("Firefly").position=_perch(i)

func _palm(p,x:float,y:float,z:float,scratch:bool):
	p.band(x,z,y-.01,.122,.016,p.CHALK,p.CLOTH,18)
	for k in 5:
		var offset:float=(k-2)*.047
		p.box(x+offset,y,z+.116-.012*(k-2)*(k-2),.032,.017,.16,p.IVORY,p.CLOTH)
	if scratch:p.rod(Vector3(x-.196,y-.025,z+.179),Vector3(x+.167,y-.025,z-.148),.029,p.ROSE,p.WOOD,8)

func _basket_mesh(p,i:int):
	p.ring(0,0,-.6,.348,0,.42,p.OAK,p.WOOD,18)
	p.band(0,0,-.612,.35,.042,p.BEAM,p.WOOD,20)
	for j in 9:
		var r:=.354+j*.008
		p.ring(0,0,-.589+j*.066,r,-.538+j*.066,r+.007,p.vary(p.BEAM),p.WOOD,18)
	for j in 12:
		var a:=TAU*j/12.
		p.rod(p.polar(0,-.596,0,.36,a),p.polar(0,0,0,.428,a),.016,p.BRONZE,p.WOOD,6)
	p._hoop(Vector3(0,.0,0),.397,.034,.024,p.OAK)
	p.band(0,0,-.06,.414,.064,p.EBONY,p.WOOD,18)
	p.band(0,0,.0,.423,.032,p.BEAM,p.WOOD,18)
	_palm(p,0,-.626,.0,i!=data.child)

func _frame(n,tool,at_rail:bool):
	var p:=Pieces.new()
	for x in [-1.61,1.61]:
		p.box(x,1.09,-.27,.135,2.18,.139,p.BEAM,p.WOOD)
		p.band(x,-.27,0,.18,.196,p.SLATE,p.STONE)
	p.box(.0,2.15,-.27,3.53,.17,.24,p.OAK,p.WOOD)
	for i in 3:
		var at:=_basket(i)
		p.rod(at+Vector3(0,.372,0),at+Vector3(0,.94,-.27),.032,p.BRONZE,p.CLOTH,8)
		if at_rail:
			var b:=Pieces.new()
			_basket_mesh(b,i)
			tool.part(n,b,"Basket"+str(i),at)
	for i in 7:p.box(.0,.067,-.67+i*.252,3.58,.086,.244,p.OAK,p.WOOD)
	tool.part(n,p,"Frame")

func _tilt(n):
	for i in 3:
		var b=n.get_node("Basket"+str(i))
		b.rotation.x=-1.74 if data.inspect==i else 0.

func setup(t,n):
	var tool=t.weigh.scenery
	var p:=Pieces.new()
	if stage==TRAIL:
		p.build("set0")
		p.start(Vector3(.22,1.04,.51))
		p.frame.basis*=Basis(Vector3.RIGHT,-PI*.5)
		_palm(p,-.32,0,0,true)
		_palm(p,.32,0,0,false)
		tool.part(n,p,"Chalk")
		tool.actor(n,"smith","Miner",-1.55,.24)
		return
	_frame(n,tool,true)
	if stage==SEARCH:_tilt(n)
	if stage==FIREFLY:
		p.jewel(0,0,0,.075,p.BRASS,p.LIGHT)
		for s in [-1.,1.]:p.rod(Vector3.ZERO,Vector3(.107*s,.048,.009),.041,p.PALE,p.GLASS,8,.018)
		tool.part(n,p,"Firefly",_perch(data.perch))
		for i in 3:
			var q=n.get_node("Basket"+str(i))
			q.position.y=_perch((i+1) if data.child==2 else (3-i)).y-.27
	elif stage==KNOCK:
		p.box(.0,.037,.0,3.21,.074,.302,p.BEAM,p.WOOD)
		for x in [-1.44,0.,1.44]:p.band(x,0,.072,.031,.011,p.BRONZE,p.METAL,10)
		tool.part(n,p,"Board",Vector3(.0,.133,.71))
		_stomp(n,false)
	elif stage==ASK:tool.actor(n,"priest","Priest",-1.94,.19)

func _stomp(n,heavy:bool,hero=null):
	var b=n.get_node("Board")
	if b.has_meta("impact"):b.get_meta("impact").kill()
	var bounce=b.create_tween()
	b.set_meta("impact",bounce)
	bounce.tween_property(b,"rotation:x",-.15 if heavy else -.078,.074)
	bounce.tween_property(b,"rotation:x",.0,.181)
	# Always derive a strike from the planted pose. The rig is restored by
	# the normal animation player as soon as the field resumes.
	if hero!=null and not hero.stable.is_mounted():
		var rig:Skeleton3D=hero.hero.find_child("Skeleton3D",true,false)
		if rig:
			if rig.has_meta("strike34"):rig.get_meta("strike34").kill()
			var hit:=rig.create_tween()
			rig.set_meta("strike34",hit)
			hit.tween_method(_tap_foot.bind(rig,heavy),0.,1.,.265)
	for i in 2:
		var id:="Knock"+str(i)
		if not n.has_node(id):
			var p:=Pieces.new()
			p.band(0,0,.0,.082,.013,p.CHALK,p.CLOTH,16)
			var m:=MeshInstance3D.new()
			m.name=id
			m.material_override=b.material_override
			m.mesh=p.finish()
			n.add_child(m)
			m.position=Vector3(.33*(i-1),.211,.645)
		n.get_node(id).visible=i<data.knocks

func _tap_foot(progress:float,rig:Skeleton3D,heavy:bool):
	if not is_instance_valid(rig):return
	for key in ["upperleg.r","lowerleg.r","foot.r"]:
		var i:=rig.find_bone(key)
		if i<0:continue
		var rest:String="strike34_"+str(i)
		if not rig.has_meta(rest):rig.set_meta(rest,rig.get_bone_pose_rotation(i))
		var f:float=[.258,-.47,.176][["upperleg.r","lowerleg.r","foot.r"].find(key)]
		if not heavy:f=.23 if key=="foot.r" else f*.37
		rig.set_bone_pose_rotation(i,rig.get_meta(rest)*Quaternion(Vector3.RIGHT,f*sin(progress*PI)))
		if progress>=.999:rig.remove_meta(rest)
	if progress>=.999:rig.remove_meta("strike34")

func outcome(t,n):
	var tool=t.weigh.scenery
	var p:=Pieces.new()
	p.build("set4")
	tool.part(n,p,"Safe")
	mel(n,Vector3(-1.23,0,-.412))
	if t.choice(4)==0:
		var k:=Pieces.new()
		k.rod(Vector3(.813,.692,.24),Vector3(.788,.887,.531),.054,k.OAK,k.CLOTH,9,.071)
		k.rod(Vector3(.788,.882,.506),Vector3(.81,1.03,.533),.066,k.EBONY,k.CLOTH,9)
		var boot=tool.part(n,k,"Heel")
		var bounce=boot.create_tween().set_loops(3)
		bounce.tween_property(boot,"position:y",.058,.13)
		bounce.tween_property(boot,"position:y",.0,.146)
	else:
		tool.actor(n,"citizen","Younger",1.26,.941)
		var child=n.get_node("Younger")
		child.scale=Vector3.ONE*.64
		var l:=Pieces.new()
		l.jewel(.0,.0,.0,.049,l.FIRE,l.LIGHT)
		for s in [-1.,1.]:l.rod(Vector3.ZERO,Vector3(.057*s,.044,.0),.024,l.PALE,l.GLASS)
		tool.part(n,l,"Sleeve",child.position+Vector3(.237,.478,.08))

func camera(t)->Array:
	if stage==KNOCK:return [Vector3(0,.735,0),Vector3(-.93,1.23,.51),9.9]
	if stage in [END,TRAIL,ASK]:return [Vector3(0,.984,0),Vector3(-.15,.524,1.),8.31]
	return [Vector3(0,1.02,0),Vector3(.0,.22,1.),6.97]

func controls(t,h,c:Vector2,w:float):
	var j=t.journal
	match stage:
		TRAIL:
			j._lines(h,["Сборщик не показал короткий путь.","У клети следы когтей пересекают белые","ладони. Одна осталась целой. Такие же","знаки видны на корзинах для угля."],c+Vector2(0,-94),w,22)
			h.button("mines34_follow","Пройти вдоль стены",c+Vector2(0,196),w,true,65)
		SEARCH:
			j._lines(h,["Кто-то зачеркнул метки на пустых корзинах.","Коснись корзины и осмотри её дно.","Где уцелел след ладони?","Мать указывает на правый край ряда." if t.choice(3)==0 else "На счёте за зубы помечен левый край."],c+Vector2(0,-112),w,22)
			for i in 3:
				var q:=point(t,_basket(i)+Vector3(0,-.19,.416))
				h.zones["mines34_tilt"+str(i)]=Rect2(q-Vector2(66,78),Vector2(132,156))
				ring(h,q,57.)
			j.fit(h,note,c+Vector2(0,102),20,w,h.GOLD,h.BODY)
			if data.inspect>=0:h.button("mines34_lift","Позвать ребят",c+Vector2(0,201),w,true,64)
		ASK:
			var lines:String=LINE.trick if t.evidence(4)==2 else LINE.tell
			t.g.wild.atlas._two_lines(h,lines,c+Vector2(0,-93),w,21,h.IVORY)
			j._lines(h,["«Если позвать, их услышит дозор».","Мел всегда звал их по доскам или светом."],c+Vector2(0,0),w,22)
			if t.evidence(4)!=2:h.button("mines34_feint",LINE.tricks[t.g.build.job],c+Vector2(0,131),w,false,61)
			pair(h,c,w,227,["step","light"],["Знак ногой","Выпустить светляка"])
		KNOCK:
			j._lines(h,["Сначала два лёгких удара носком.","Потом опусти на доску всю стопу.","Гнол отстукивал так у водоспуска."],c+Vector2(0,-113),w,22)
			for i in 3:h.gem(c+Vector2((i-1)*54,38),11 if i<2 else 19,h.GOLD if i<data.knocks else h.BRASS)
			j.fit(h,note,c+Vector2(0,99),21,w,h.GOLD,h.BODY)
			pair(h,c,w,164,["toe","sole"],["Стукнуть носком","Встать на доску"])
			h.button("mines34_back","Сменить сигнал",c+Vector2(0,246),w,false,58)
		FIREFLY:
			j._lines(h,["Возьми светляка пальцем. Проведи его","вдоль трёх ручек, от ближней к дальней.","Можешь дать ему отдохнуть на ручке."],c+Vector2(0,-99),w,22)
			var q:=point(t,site(t).get_node("Firefly").position)
			ring(h,q)
			var i:int=next if held else data.perch+1
			if i<=3:
				var b:=point(t,_perch(i))
				h.draw_dashed_line(q,b,h.GOLD,3.,9.,true,true)
				ring(h,b,28.)
			j.fit(h,note,c+Vector2(0,99),21,w,h.GOLD,h.BODY)
			h.button("mines34_back","Сменить сигнал",c+Vector2(0,225),w,false,65)
