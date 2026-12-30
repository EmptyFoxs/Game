extends RefCounted

const FIT:=299
const RECORD:=597
const MEMO:=[
	"На верхней ступени застыл знак опасности. Гонцы свернули до решётки.",
	"Воск заполнил узкие борозды. На камне проступила стрелка к Склепу Хроноса."
]
const HEAT:=["Твёрдый","Мягкий","Текучий"]
const COLOURS:=[Color("acdbe5"),Color("f7c560"),Color("f46938")]

# The first field belongs to the passage. The two others count the steps
# climbed by the wax and the heat stored in it. Only player input moves time.
static func valid(a:Array)->bool:
	return a.size()==3 and a[1] in [0,1,2] and a[2] in [0,1,2]

static func act(f,s,a:Array,cmd:String):
	if not valid(a) or s.witness.history.has(RECORD):return
	f.notice=""
	match cmd:
		"warm149":
			if a[2]==2:
				a[1]=0
				a[2]=1
				f.notice="Перегрев! Воск стёк обратно в чашу."
			else:a[2]+=1
		"cool149":
			if a[2]==0:f.notice="Воск уже затвердел."
			else:a[2]-=1
		"rise149":
			if a[1]==2:f.notice="Наверху выбери знак или желоб."
			elif a[2]==0:f.notice="Холодный воск прилип. Подогрей его."
			else:
				a[1]+=1
				a[2]-=1
		"freeze149","pour149":
			var result:=int(cmd=="pour149")
			if a[1]!=2:f.notice="Сперва подними каплю на верхнюю ступень."
			elif a[2]!=2*result:
				f.notice="Для желоба нужен текучий воск." if result else "Остуди воск до твёрдого слепка."
			else:
				s.witness.history[RECORD]=[33,"dungeon",result]
				f.finish(s,s.g.locals,a)
				s.g.trail.speech.say(s.g.trail,MEMO[result],"Луккезе")
				return
		_:return
	f.work[FIT]=a
	s.g.locals.sites[f.PLACE].node.mesh=Art.new().steps(-1,a[1],a[2])
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(f,h,s,p:Vector2,a:Array):
	var m:=p+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Воск на ступенях",m.x,m.y+31,560,h.GOLD,h.TITLE,29)
	r._paragraph(h,"Шаг тратит деление жара. Остуди знак для гонцов или залей желоб к склепу.",p+Vector2(42,52),570,72)
	for j in 3:
		var top:=m+Vector2(-186+84*j,205-25*j)
		h.draw_rect(Rect2(top-Vector2(40,0),Vector2(80,217-(top.y-m.y))),Color("304557"))
		h.draw_line(top-Vector2(40,0),top+Vector2(40,0),h.GOLD if a[1]==j else h.IVORY,3.)
		if a[1]==j:h.draw_circle(top-Vector2(0,14),12.,COLOURS[a[2]])
	for j in 2:
		h.draw_rect(Rect2(m+Vector2(59+83*j,146),Vector2(76,19)),COLOURS[a[2]] if j<a[2] else Color("304557"))
	r._fit(h,HEAT[a[2]],m.x+139,m.y+194,244,h.IVORY,h.BODY,23)
	f.btn(h,m,0,2,"warm149","Подогреть",262)
	f.btn(h,m,1,2,"cool149","Остудить",262)
	f.btn(h,m,0,1,"rise149","Поднять каплю",333)
	f.btn(h,m,0,2,"freeze149","Оставить знак",404)
	f.btn(h,m,1,2,"pour149","Залить желоб",404)
	r._fit(h,f.notice if f.notice!="" else "Если греть текучий воск, он стечёт вниз.",m.x,m.y+460,579,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func steps(result:int,height:int,heat:int)->Mesh:
		rng.seed=149
		for j in 3:
			var z:=.36-.36*j
			var top:=.24*(j+1)
			ashlar(Vector3(0.,top*.5,z),Vector3(.505,top*.5,.178),.039,STONE_GREY,STONE)
			box(.0,top,z,.256,.022,.331,BRONZE,METAL)
			for k:float in S:box(.436*k,top,z,.047,.026,.303,BRASS,METAL)
			if result<0 and j==height:
				var pool:=.106+.022*heat
				stone(Vector3(0.,top+.055,z),Vector3(pool,.112-.031*heat,pool),COLOURS[heat],TILE,10)
		if result==0:
			for k:float in S:
				rod(Vector3(.315*k,.76,-.346),Vector3(-.315*k,1.31,-.346),.052,IVORY,TILE,7)
			jewel(0.,1.034,-.281,.113,ROSE)
		elif result==1:
			var joint:=Vector3(.35,.754,-.36)
			rod(Vector3(-.35,.754,-.36),joint,.041,FIRE,METAL,7)
			for k:float in S:rod(joint,joint+Vector3(-.17,0.,.117*k),.041,FIRE,METAL,7)
			for j in 2:
				box(0.,.264+.24*j,.36-.36*j,.095,.07,.356,FIRE,METAL)
				box(0.,.387+.24*j,.182-.36*j,.094,.242,.058,FIRE,METAL)
		return finish()
