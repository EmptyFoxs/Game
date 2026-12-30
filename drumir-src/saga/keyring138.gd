extends RefCounted

# Three levers, two shared pawls. Wax is a separate, reversible way to
# exchange the key. Never derive the outcome from the later narrative vote.
const ID:=138
const REGION:=18
const KEY:=552
const SEAL:=8
const WARM:=16
const AFTER:=[
	"Ключ от стены лежит под стойкой. На связке остался только пустой карабин.",
	"Сменщики унесли слепок. У стойки осталась треснувшая восковая форма."
]
const TRACES:=["Письмо цело.","На письме уцелели две буквы."]
const EVIDENCE:=["На шёлке две печати.","Под узлом вчерашний пароль."]
const VOICE:="Не отдавай им ключ. Они сказали, что вернут отца, когда я открою ворота."

static func boy(s)->String:
	var line:String=TRACES[s.witness.Quiver.start(s)]
	if s.witness.history.has(s.witness.Quiver.TRACE):
		line+=" "+EVIDENCE[s.witness.history[s.witness.Quiver.TRACE][2]]
	return line

static func initial(s)->int:
	# The side struck by the volley determines which outer catch sticks.
	return 1 if s.witness.Quiver.start(s)==0 else 4

static func act(w,s,cmd:String):
	var n:int=w.progress.get(KEY,initial(s))
	w.notice=""
	match cmd:
		"left138":n^=3
		"right138":n^=6
		"heat138":
			if n&SEAL:
				w.notice="Воск снова расплавился. Прижми ключ ещё раз."
				n&=7
			n|=WARM
		"stamp138":
			if n&WARM:n=(n&7)|SEAL
			else:w.notice="Холодный воск крошится. Согрей его."
		"hide138","swap138":
			var swap:=cmd=="swap138"
			if swap and not n&SEAL:w.notice="Сначала сними целый слепок."
			elif not swap and n&7!=7:w.notice="Подними все три язычка."
			else:
				w.Night.close(w,s,int(swap))
				s.g.trail.speech.say(s.g.trail,AFTER[int(swap)],"Лазарь")
				return
		_:return
	w.progress[KEY]=n
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var n:int=w.progress.get(KEY,initial(s))
	var r=s.reader
	var m:=p+Vector2(329,0)
	r._fit(h,"Ключница трактирщика",m.x,m.y+38,573,h.GOLD,h.TITLE,30)
	r._paragraph(h,"Чтобы спрятать ключ, подними три язычка. Рычаг меняет два соседних. Или отлей подмену в воске.",p+Vector2(44,68),575,89)
	for i in 3:
		var up:=bool(n&(1<<i))
		var at:=m+Vector2((i-1)*65-137,181)
		h.draw_rect(Rect2(at-Vector2(19,22),Vector2(38,44)),Color("080e12"))
		h.draw_rect(Rect2(at-Vector2(15,18 if up else -1),Vector2(30,17)),r.JADE if up else h.BRASS)
	r._fit(h,"Оттиск готов" if n&SEAL else ("Воск мягкий" if n&WARM else "Воск холодный"),m.x+146,m.y+181,254,h.IVORY,h.BODY,22)
	w.button(h,m,"left138","Рычаг I и II",-145,244,268)
	w.button(h,m,"heat138","Согреть воск",145,244,268,bool(n&WARM))
	w.button(h,m,"right138","Рычаг II и III",-145,319,268)
	w.button(h,m,"stamp138","Снять слепок",145,319,268,bool(n&SEAL))
	w.button(h,m,"hide138","Спрятать ключ",-145,394,268,n&7==7)
	w.button(h,m,"swap138","Подменить",145,394,268,bool(n&SEAL))
	r._fit(h,w.notice,m.x,m.y+452,587,h.GOLD,h.BODY,19)

class Art extends "res://craft24/geometry.gd":
	func rack(result:int)->Mesh:
		rng.seed=138
		for x:float in [-.48,.48]:
			box(x,.67,0.,.093,1.34,.12,BEAM,WOOD)
			box(x,.08,0.,.23,.16,.59,IRON,METAL)
		for j in 4:box(0.,.71+j*.16,-.052,.96,.154,.08,OAK,WOOD)
		box(0.,1.36,0.,1.17,.12,.27,BEAM,WOOD)
		box(0.,.58,.11,1.18,.075,.53,BEAM,WOOD)
		for i in 3:
			var x:=-.26+.26*i
			rod(Vector3(x,1.18,0.),Vector3(x,1.25,.17),.029,BRASS,METAL,8)
			if i==1 and result>=0:continue
			for j in 10:
				var a:=TAU*j/10.
				var b:=TAU*(j+1)/10.
				rod(Vector3(x+.08*cos(a),1.14+.08*sin(a),.12),Vector3(x+.08*cos(b),1.14+.08*sin(b),.12),.016,BRASS,METAL,5)
			var bottom:=.79+.08*i
			rod(Vector3(x,1.07,.12),Vector3(x,bottom,.12),.02,BRASS,METAL,7)
			box(x+.038,bottom,.12,.094,.069,.04,BRASS,METAL)
		if result==1:
			for i in 2:box(.14*i-.09,.654,.23,.118,.074,.22,ROSE,CLOTH)
		elif result==0:box(0.,.50,.1,.76,.12,.42,IRON,METAL)
		else:band(0.,.21,.66,.13,.076,ROSE,CLOTH,12)
		return finish()
