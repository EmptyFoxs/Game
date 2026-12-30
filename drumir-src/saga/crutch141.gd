extends RefCounted

const ID:=141
const KEY:=565
const REGION:=18
const VOICE:="Сам поднимусь. Дай плечо или найди, где рука удержит костыль."
const AFTER:=[
	"Часовой дошёл до двери на твоём плече. На лавке у стены остался ремень.",
	"Две белые черты на полу. За ними раненые снова держат костыли."
]
const WALL:=["Ты срезал сеть. Часовой упал на левое колено.","Ты поймал прядильщика. Часовой повредил правую ногу."]
const NEWS:=["Теперь он у двери. Я обещал, что он дойдёт сам.","Ты отметил рубеж. Я передал лекарям, куда нести щиты."]
const SEEN:=["На часового я уже махнул рукой. Он шёл сам, только плечом опирался на тебя.","Ищи мел у двери. За второй чертой я поднял его костыль одной рукой."]
const BOARD:=["I","II","III","IV","V"]
const TESTED:=31
# Five probes and two successive weight transfers fit the existing work byte.
# Bands 0..2 are the first crossing, bands 3..5 are the second.
const TILT:=[0,-1,1]
static func valid(n:int)->bool:
	return n>=0 and n<192

static func edge(s)->int:
	# A legacy vote is only a fallback when the new physical record is absent.
	if s.witness.history.has(s.witness.Loom.KEY):
		return 2+int(s.witness.history[s.witness.Loom.KEY][2])
	return 3 if s.answers.size()>140 and s.answers[140]==1 else 2

static func marked(n:int,seam:int)->bool:
	var both:=3<<(seam-1)
	return (n&both)==both

static func load_at(n:int)->int:
	return TILT[(n>>5)%3]

static func target(n:int,seam:int)->int:
	return -1 if (seam==2)==(n<96) else 1

static func resolve(w,s,side:int):
	w.Night.close(w,s,side)
	s.g.trail.speech.say(s.g.trail,AFTER[side],"Часовой")

static func act(w,s,cmd:String):
	var n:int=w.progress.get(KEY,0)
	var seam:=edge(s)
	var tilt:=load_at(n)
	var contact:=cmd.trim_prefix("plank141_")
	w.notice=""
	if cmd.begins_with("plank141_") and contact in BOARD:
		var j:=BOARD.find(contact)
		n|=1<<j
		w.notice="Пальцы разжались. Костыль упал." if j<seam else "Пальцы сомкнулись. Костыль держится."
	elif cmd=="chalk141":
		if marked(n,seam):
			resolve(w,s,1)
			return
		w.notice="Найди две соседние доски с разным хватом."
	elif cmd in ["left141","right141"]:
		tilt=clampi(tilt+(-1 if cmd=="left141" else 1),-1,1)
		n=(n&TESTED)+((3 if n>=96 else 0)+TILT.find(tilt))*32
	elif cmd=="step141":
		if tilt!=target(n,seam):w.notice="Ремень скользит. Подтяни его до метки."
		elif n<96:
			# Keep the tension and all probes while changing the supporting leg.
			n+=96
			w.notice="Первая ступень. Перенеси вес на другое плечо."
		else:
			resolve(w,s,0)
			return
	else:return
	w.progress[KEY]=n
	var obj=s.g.locals.sites[w.SITE].node
	obj.mesh=Art.new().rack(-1,n,seam)
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var n:int=w.progress.get(KEY,0)
	var seam:=edge(s)
	var r=s.reader
	var m:=p+Vector2(329,0)
	r._fit(h,"Костыли у порога",m.x,m.y+32,568,h.GOLD,h.TITLE,29)
	r._paragraph(h,VOICE+" Проверь доски костылём.",p+Vector2(42,57),575,83)
	for j in 5:
		var label:String=BOARD[j]
		if n&(1<<j):label="Падает" if j<seam else "Держит"
		w.button(h,m,"plank141_"+BOARD[j],label,(j-2)*115,174,105)
	r._fit(h,"Шаг %d из 2. Совмести пряжку с меткой на ремне."%(2 if n>=96 else 1),m.x,m.y+229,578,h.IVORY,h.BODY,22)
	var strap:=m+Vector2(0,263)
	h.draw_line(strap-Vector2(210,0),strap+Vector2(210,0),h.BRASS,6.)
	for j in [-1,0,1]:
		var site:=strap+Vector2(175*j,0)
		if j==target(n,seam):h.draw_circle(site,16.,r.JADE,false,4.,true)
		if j==load_at(n):h.gem(site,12,h.GOLD)
		else:h.draw_circle(site,5.,h.IVORY)
	w.button(h,m,"left141","Тянуть слева",-145,321,274)
	w.button(h,m,"right141","Тянуть справа",145,321,274)
	w.button(h,m,"step141","Сделать шаг",-145,397,274,load_at(n)==target(n,seam))
	w.button(h,m,"chalk141","Взять мел",145,397,274,marked(n,seam))
	r._fit(h,w.notice if w.notice!="" else "Обозначь границу хвата мелом или доведи часового.",m.x,m.y+456,590,h.GOLD,h.BODY,19)

class Art extends "res://craft24/geometry.gd":
	func crutch(x:float,dir:float):
		var base:=Vector3(x,.063,.20)
		var knee:=base+Vector3(dir*.07,.51,-.092)
		rod(base,knee,.038,BEAM,WOOD,7)
		rod(base,base+Vector3(0.,.09,0.),.052,IRON,METAL,7)
		for sign_x:float in [-1.,1.]:
			stem([knee,knee+Vector3(.099*sign_x,.205,-.045),knee+Vector3(.118*sign_x,.708,-.121)],[.034,.029,.026],OAK,WOOD,7)
		rod(knee+Vector3(-.109,.31,-.061),knee+Vector3(.109,.31,-.061),.031,BRASS,METAL,6)
		rod(knee+Vector3(-.176,.71,-.121),knee+Vector3(.176,.71,-.121),.056,IVORY,CLOTH,8)

	func rack(result:int,n:=0,seam:=2)->Mesh:
		rng.seed=141
		for i in 5:
			var x:=(i-2)*.198
			box(x,.03,0.,.19,.06,.94,BEAM if i%2 else OAK,WOOD)
			if result<0 and (n&(1<<i)):box(x,.069,.352,.105,.018,.062,ROSE if i<seam else IVORY,CLOTH)
		if result==1:
			for d in [-.028,.028]:box((seam-2.5)*.198+d,.069,.005,.023,.018,.9,IVORY,CLOTH)
		for x:float in [-.348,.348]:
			for z:float in [-.345,-.10]:box(x,.26,z,.079,.40,.076,BEAM,WOOD)
		ashlar(Vector3(0.,.46,-.22),Vector3(.475,.046,.183),.022,OAK,WOOD)
		if result!=0:
			crutch(-.29,1.)
			crutch(.29,-1.)
		if result!=1:
			var buckle:=Vector3(TILT[(n>>5)%3]*.145,.53,.26 if n>=96 else .067)
			if result==0:buckle=Vector3(.096,.545,-.25)
			for sign_x:float in [-1.,1.]:
				var end:=Vector3(sign_x*.327,.528,-.33)
				stem([end,Vector3(sign_x*.225,.55,-.09),buckle],[.041,.039,.037],ROSE,CLOTH,6)
			ashlar(buckle,Vector3(.071,.041,.046),.014,BRASS,METAL)
		return finish()
