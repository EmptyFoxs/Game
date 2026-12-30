extends RefCounted

const ID:=91
const KEY:=365
const TITLE:="Мокрая глина"
const AFTER:=["Общий стол для лепки","Защищённый слепок"]
const GUIDE:=["Край формы оставили открытым. Ученики видят, как поддеть глину, не трогая осколок.","Форму накрыли и пометили крышку. Умка заберёт слепок к осколку в кузнице."]
const CUES:=["Надрез широкий и короткий. Валику нужен один проход вдоль кромки.","На сколе вытянутая борозда. Веди валик поперёк, иначе сорвёшь наружный край."]

static func pattern(s)->int:
	return s.witness.history.get(s.witness.Stamp90.HAMMER,[12,"forge",0])[2]

static func act(w,s,action:String):
	var state:int=w.progress.get(KEY,0)&7
	w.notice=""
	match action:
		"inspect":
			state|=1
			w.notice=CUES[pattern(s)]
		"wet":
			if not state&1:w.notice="Сначала посмотри на линию скола."
			else:state|=2
		"along","across":
			if (state&3)!=3:w.notice="Глину нужно смочить до прокатки."
			elif int(action=="across")!=pattern(s):w.notice="Край потянуло за валиком. Попробуй другой проход."
			else:state|=4
		"lift":
			if state==7:
				w.Night.close(w,s,pattern(s))
				return
			w.notice="Пока глина не повторила линию, форму снимать рано."
		_:return
	w.progress[KEY]=state
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var center:=p+Vector2(329,0)
	var state:int=w.progress.get(KEY,0)&7
	var r=s.reader
	r._fit(h,TITLE,center.x,center.y+42,578,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Димка оставил форму возле узкой чаши. Прочти скол, смочи глину, прокатай и сними форму одним движением.",p+Vector2(42,71),574,89)
	r._paragraph(h,CUES[pattern(s)] if state&1 else "Рисунок скола пока закрыт сухой глиной.",p+Vector2(42,168),574,66)
	w.button(h,center,"inspect","Рассмотреть скол",-144,258,273,bool(state&1))
	w.button(h,center,"wet","Смочить глину",144,258,273,bool(state&2))
	w.button(h,center,"along","Валик вдоль",-144,328,273,bool(state&4) and pattern(s)==0)
	w.button(h,center,"across","Валик поперёк",144,328,273,bool(state&4) and pattern(s)==1)
	w.button(h,center,"lift","Снять форму",0,399,419,state==7)
	r._fit(h,w.notice,center.x,center.y+455,578,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func tray(result:int)->Mesh:
		rng.seed=918
		for x:float in [-.52,.52]:box(x,.45,.05,.13,.9,.66,BEAM,WOOD)
		ashlar(Vector3(0.,.90,.055),Vector3(1.34,.14,.76),.042,OAK,WOOD)
		band(-.43,.14,.982,.138,.113,Color("887668"),STONE,16)
		band(-.43,.14,1.084,.115,.018,Color("487278"),GLASS,16)
		ashlar(Vector3(.24,.998,.066),Vector3(.59,.09,.48),.048,Color("805b50"),STONE)
		for i in 6:
			var x:=-.006+.067*i
			var z:=.10+.046*cos(float(i))
			box(x,1.058,z,.067,.02,.029,Color("563d43"),STONE)
		if result<1:rod(Vector3(-.26,1.035,-.16),Vector3(-.05,1.041,.23),.041,BRASS,WOOD,12)
		else:ashlar(Vector3(.24,1.096,.06),Vector3(.609,.065,.49),.031,IVORY,WOOD)
		if result==0:
			for x:float in [-.45,-.21]:stone(Vector3(x,.997,-.22),Vector3(.106,.074,.113),Color("b88565"),STONE,12,.017)
		return finish()
