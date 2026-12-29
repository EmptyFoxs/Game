extends RefCounted

# A plate is always optional. The active circle, full damage, rolls and
# the two carried wedges in the stake expedition keep their original rules.
const Art=preload("res://delves/catches34.gd")
const School=preload("res://delves/guardian.gd")
const LABEL=["Весы дозора","Заслонки горна","Колючая вязь","Водяной затвор","Обратное эхо"]
const RESULT=["Груз уравновешен","Жар перекрыт","Петли сняты","Поплавок встал на риску","Отзвук погас"]
const TIP=["Переложи груз на лёгкую чашу. Считай и камни на цепях.",
	"Погаси все сопла. Рычаг меняет каждое сопло, к которому идёт трубка.",
	"Сними верхнюю лозу. Найди её конец и распутай оставшиеся переплетения.",
	"Пусти воду из колодца. В левой чаше нужно оставить ровно четыре меры.",
	"Повтори отзвук от дальней стены к ближней. Сначала знак справа."]
const GLYPHS=["Рог","Глаз","Луна"]
const DARK=Color("0b171eef")
const EDGE=Color("796743")
const PALE=Color("ffeac7")
const WATER=Color("55d9d4")
const LIVE=Color("ff885e")
const DIM=Color("6a8081")
const RADIUS2=.72
const REACH2=3.28*3.28
var school:int
var index:=-1
var seed_key:int
var state:=0
var hint:=""
var mesh:MeshInstance3D
var key:=""
var guiding:=false
var tone:=0.

func fit(l):
	school=l.hollows.guardian.school
	seed_key=37*l.region+13*l.level+7*l.data.layout
	key=""

func available(l,i:int)->bool:
	if i<0 or i>=l.data.traps.size() or l.done("trap"+str(i)):return false
	var p:Vector2=l._pos()
	var to:Vector2=l.data.traps[i]
	var d:=p.distance_squared_to(to)
	return d>RADIUS2 and d<=REACH2 and l.clear_path(p,to,.085)

func target(l)->int:
	var best:=REACH2
	var found:=-1
	var p:Vector2=l._pos()
	for i in l.data.traps.size():
		var d:=p.distance_squared_to(l.data.traps[i])
		if d<=best and available(l,i):
			best=d
			found=i
	return found

func offer(l)->bool:
	if not l.danger():
		for i in l.data.traps.size():
			if not l.done("trap"+str(i)):return true
	return false

# Trim the last leg of an actual walkable route. The floor plan never
# sends the hero to the centre of the trap, even at a blind bend.
static func braking(nav,p:Vector2,to:Vector2,path:PackedVector2Array)->PackedVector2Array:
	var safe:=PackedVector2Array()
	for v in path:
		var dir:=v-p
		var n:=maxi(1,ceili(dir.length()/.19))
		for i in range(n):
			var test:=p+dir*(float(i)/n)
			var d:=test.distance_squared_to(to)
			if d>2.64*2.64:continue
			if d<1.35*1.35:return PackedVector2Array()
			if nav.clear(test,to,.085):
				safe.append(test)
				return safe
		safe.append(v)
		p=v
	return PackedVector2Array()

# Direct touches on the three-dimensional mechanism must not be interpreted
# as a request to walk into its centre. Named sites keep priority.
func tap(l,screen:Vector2)->bool:
	var camera:Camera3D=l.g.camera
	var best:=38.*38.
	var which:=-1
	for i in l.data.traps.size():
		var to:Vector2=l.data.traps[i]
		if l.done("trap"+str(i)):continue
		var p:Vector3=l.g.floor_pos(to,.29)
		if not camera.is_position_in_frustum(p):continue
		var d:=screen.distance_squared_to(camera.unproject_position(p))
		if d<best:
			which=i
			best=d
	if which<0:return false
	if available(l,which):
		index=which
		open(l,"snare34_"+str(which))
	else:approach(l,which)
	return true

func approach(l,which:=-1):
	if not offer(l):return
	var p:Vector2=l._pos()
	var best:=INF
	var trail:=PackedVector2Array()
	for i in l.data.traps.size():
		if which>=0 and i!=which:continue
		if l.done("trap"+str(i)):continue
		var to:Vector2=l.data.traps[i]
		if available(l,i) and p.distance_to(to)<2.65:
			l.g.panel("")
			tick(l,0.)
			return
		var route:=braking(l.nav,p,to,l.nav.plan(p,to))
		if route.is_empty():continue
		var total:=p.distance_to(route[0])
		for j in range(1,route.size()):total+=route[j].distance_to(route[j-1])
		if total<best:
			best=total
			trail=route
	l.g.panel("")
	if trail.is_empty():
		l.g.note("За углом нет места. Подойди к краю вручную.")
		return
	l.stop()
	l.g.destination=null
	l.prev=p
	l.trail=trail
	guiding=true

func tick(l,dt:float):
	var prev:=index
	index=target(l)
	if guiding:
		if l.trail.is_empty() or l.target!="":guiding=false
		elif l.danger() or (index>=0 and l._pos().distance_to(l.data.traps[index])<2.65):
			l.stop()
			guiding=false
	if index<0:
		if mesh:mesh.hide()
		return
	if prev!=index:tone=0.
	tone+=dt
	if not mesh:
		mesh=l.hollows._mesh(l.root,Art.new().vanes(school),"Зацеп")
	if l.hollows._profile==0:
		mesh.hide()
		return
	mesh.show()
	mesh.position=l.g.floor_pos(l.data.traps[index],.41+.045*sin(4.8*tone))
	mesh.rotation.y=tone*.74
	mesh.scale.y=.86+.136*cos(4.8*tone)

func hud(l,h,at:Vector2,occupied:Array):
	if index<0 or not available(l,index):return
	# Leave the normal nearby and second chest buttons at their fixed
	# positions. Never turn the trap into the default collection action.
	var rect:=Rect2(at-Vector2(169,32),Vector2(338,64))
	for box in occupied:
		if rect.grow(4).intersects(box):rect.position.y=box.position.y-76.
	for zone in h.zones.values():
		if rect.grow(3).intersects(zone):return
	occupied.append(rect)
	h.button("snare34_"+str(index),"Разобрать · "+LABEL[school],rect.get_center(),338,false,64)
	var p:Vector2=h.game.camera.unproject_position(l.g.floor_pos(l.data.traps[index],.5))
	h.draw_arc(p,28.,.29,PI-.29,20,Color.BLACK,6.,true)
	h.draw_arc(p,28.,.29,PI-.29,20,LIVE,2.8,true)

func map(l,h,origin:Vector2,factor:float):
	for i in l.data.traps.size():
		var p:Vector2=origin+l.data.traps[i]*factor
		if l.done("trap"+str(i)):
			if l.done("cleared"+str(i)):
				h.draw_line(p+Vector2(-4,0),p+Vector2(-1,3),WATER,2.,true)
				h.draw_line(p+Vector2(-1,3),p+Vector2(5,-4),WATER,2.,true)
			continue
		var a:=PackedVector2Array([p+Vector2(0,-7.),p+Vector2(7,5),p+Vector2(-7,5),p+Vector2(0,-7.)])
		h.draw_colored_polygon(a.slice(0,3),DARK)
		h.draw_polyline(a,LIVE,1.7,true)
		h.draw_line(p+Vector2.UP*2.,p+Vector2.DOWN*2.,PALE,2.)

# A stage is local to the real trap (including vault/region/level).
# Partial progress is a small set of boolean district marks, like the
# hatch stamps. Replay clears the regular floor only. No rewards here.
func _bit(i:int)->String:return key+"_"+str(i)
func _remember(l,forget:=false):
	for i in 5:
		if not forget and state&(1<<i):l._mark(_bit(i))
		else:l.marks.erase(l._tag(_bit(i)))

func retired(l,i:int):
	key="teeth"+str(i)
	_remember(l,true)
	if index==i:
		index=-1
		if mesh:mesh.hide()

func flip()->int:return (seed_key+index)%2
func salt()->int:return (seed_key+index)%3

func open(l,cmd:String):
	if index<0 or cmd!="snare34_"+str(index) or not available(l,index) or l.danger():return
	if l.g.hp<=0. or l.g.state not in ["idle","run"]:return
	key="teeth"+str(index)
	state=0
	for i in 5:
		if l.done(_bit(i)):state|=1<<i
	if state>[4,7,2,23,3][school]:state=0
	hint=""
	l._menu("snare34")

func load_left()->int:return state if not flip() else 4-state
func fires()->int:return [5,4,7][salt()]^state
func root_id(row:int)->int:return posmod(salt()+row*(-1 if flip() else 1),3)
func echo_id(row:int)->int:return root_id([0,1,2,1][row])

func _change(i:int)->bool:
	hint=""
	match school:
		School.STONE:
			if i>1:return false
			var left:=load_left()
			var next:=clampi(left+(1 if i==0 else -1),0,4)
			if left==next:hint="На другой чаше нет камней."
			state=next if not flip() else 4-next
			return state==3
		School.FORGE:
			state^=[1,3,6][i]
			return fires()==0
		School.BRIAR:
			if i==root_id(state):state+=1
			else:
				hint="Нижняя лоза натянулась. Освободи верхнюю."
				state=0
			return state==3
		School.TIDE:
			var a:=state/4
			var b:=state%4
			if i==0:a=5
			elif i==1:
				var moved:=mini(3-b,a)
				a-=moved
				b+=moved
				if not moved:hint="Переливать можно только в свободную чашу."
			else:b=0
			state=a*4+b
			return a==4
		School.ECHO:
			if i==echo_id(3-state):state+=1
			else:
				hint="Стены ответили вразнобой. Начни справа."
				state=0
			return state==4
	return false

func command(l,cmd:String):
	if l.guide!="snare34" or l.g.page!="district" or not available(l,index) or l.danger():return
	if cmd not in ["catch34_0","catch34_1","catch34_2","catch34_reset"]:return
	if cmd=="catch34_reset":
		hint=""
		state=0
	elif _change(int(cmd.right(1))):
		var id:=index
		var at:Vector2=l.data.traps[id]
		l._mark("trap"+str(id))
		l._mark("cleared"+str(id))
		l.hollows.disarm(id)
		retired(l,id)
		l.g.panel("")
		l.g.ring(at,.9,WATER,.62)
		l.g.sound.play("parry")
		l.g.note(RESULT[school]+"  ·  Проход безопасен",2.6)
		l.g.save_game()
		return
	_remember(l)
	l.g.sound.play("rune" if hint.is_empty() else "heavy")
	l.g.save_game()

func _line(h,p:Vector2,q:Vector2,col:Color,width:=4.):
	h.draw_line(p,q,DARK,width+4.,true)
	h.draw_line(p,q,col,width,true)

func _scales(h,c:Vector2)->Array:
	var amount:=load_left()
	var error:=float(3-state)*(1.-2.*flip())
	var arm:=Vector2(213,12.*error)
	var top:=c+Vector2.UP*92
	_line(h,top,c+Vector2.DOWN*95,EDGE,14.)
	_line(h,top-arm*1.2,top+arm*1.2,PALE,9.)
	h.gem(top,13,LIVE)
	for i in 2:
		var pivot:=top+arm*(2*i-1)
		var p:=pivot+Vector2.DOWN*132
		for s in [-1,1]:
			var edge:=p+Vector2(93*s,0)
			_line(h,pivot,edge,EDGE,2.)
			_line(h,edge,p+Vector2.DOWN*11,PALE,6.)
		for j in (amount if i==0 else 4-amount):
			h.gem(p+Vector2((j%2)*38-19,-12-30*(j/2)),18,WATER)
		if i!=flip():
			for s in [-1,1]:
				var chain:=p+Vector2(67*s,0)
				_line(h,chain,chain+Vector2.DOWN*28,EDGE)
				h.gem(chain+Vector2.DOWN*37,16,PALE)
	return ["На левую","На правую"]

func _bellows(h,c:Vector2)->Array:
	for i in 3:
		var p:=c+Vector2((i-1)*262,85)
		for k in 3:
			if [1,3,6][i]&(1<<k):
				_line(h,p,c+Vector2((k-1)*262,-67),EDGE,8.)
	for i in 3:
		var p:=c+Vector2((i-1)*262,-67)
		var on:bool=bool(fires()&(1<<i))
		h.draw_circle(p,45.,DARK)
		h.draw_circle(p,42.,LIVE if on else DIM,false,6.,true)
		if on:h.draw_colored_polygon(PackedVector2Array([p-Vector2(19,0),p+Vector2(5,-36),p+Vector2(23,8),p+Vector2(0,26)]),LIVE)
		else:_line(h,p-Vector2.RIGHT*26,p+Vector2.RIGHT*26,DIM,8.)
		h.gem(p+Vector2.DOWN*152,16,PALE)
	return ["Заслонка I","Заслонка II","Заслонка III"]

func _vine(h,c:Vector2)->Array:
	for j in range(2,state-1,-1):
		var id:=root_id(j)
		var color:Color=[PALE,WATER,LIVE][id]
		var end:=c+Vector2((id-1)*262,98)
		var old:=end
		for i in range(1,25):
			var f:=float(i)/24.
			var p:=c+Vector2((id-1)*262*cos(f*PI)+sin(f*PI)*61*(j-1),98-212*f)
			_line(h,old,p,color,12.)
			old=p
		h.gem(end,19.,color)
		h.words(str(id+1),end,20,Color.BLACK)
		for k in id+1:h.gem(old+Vector2((k-id*.5)*27,0),13.,color)
	return ["Лоза I","Лоза II","Лоза III"]

func _water(h,c:Vector2)->Array:
	for i in 2:
		var cap:=5 if not i else 3
		var now:=state/4 if not i else state%4
		var base:=c+Vector2(344*i-172,92)
		for j in cap:
			var p:=base-Vector2.DOWN*(39*j)
			var box:=Rect2(p-Vector2(95,35),Vector2(190,36))
			h.draw_rect(box,WATER if j<now else DIM)
			h.words(str(j+1),box.get_center(),23,DARK)
			if not i and j==3:
				h.draw_rect(box.grow(2),PALE,false,4.)
				h.words("4",p+Vector2(-130,-17),28,PALE)
		h.words("%d / %d"%[now,cap],base+Vector2.DOWN*23,23,PALE)
	return ["Наполнить I","Из I во II","Слить II"]

func _echo(h,c:Vector2)->Array:
	for j in 4:
		var p:=c+Vector2((j-1.5)*206,-19)
		var col:Color=WATER if j>=4-state else PALE
		h.draw_arc(p,69.,-PI*.72,PI*.72,29,col,5.,true)
		match echo_id(j):
			0:
				_line(h,p+Vector2(-28,-29),p+Vector2.DOWN*18,col,8.)
				_line(h,p+Vector2(28,-29),p+Vector2.DOWN*18,col,8.)
			1:
				h.draw_arc(p,32.,0,TAU,32,col,4.,true)
				h.gem(p,15,col)
			2:
				h.draw_circle(p,35,col)
				h.draw_circle(p+Vector2(16,-11),31,DARK)
		h.words(GLYPHS[echo_id(j)],p+Vector2.DOWN*87,25,col)
	return GLYPHS

func draw(l,h):
	var c:Vector2=h.size*.5
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("05090db0"))
	var box:=Rect2(c-Vector2(526,318),Vector2(1052,636))
	h.draw_colored_polygon(h.bevel(box,19),DARK)
	h.rim(box,19,EDGE,PALE)
	h.words(LABEL[school],c-Vector2.DOWN*263,42,PALE,h.TITLE)
	l.display._fit(h,TIP[school],c.x,c.y-196,968.,PALE,h.BODY,23)
	var buttons:Array
	match school:
		School.STONE:buttons=_scales(h,c)
		School.FORGE:buttons=_bellows(h,c)
		School.BRIAR:buttons=_vine(h,c)
		School.TIDE:buttons=_water(h,c)
		School.ECHO:buttons=_echo(h,c)
	l.display._fit(h,hint,c.x,c.y+146,932.,LIVE,h.BODY,21)
	for i in buttons.size():
		h.button("catch34_"+str(i),buttons[i],c+Vector2((i-(buttons.size()-1)*.5)*262,201),244,false,60)
	h.button("guide_back","Оставить",c+Vector2(-170,274),288,false,58)
	h.button("catch34_reset","Сначала",c+Vector2(170,274),288,false,58)
