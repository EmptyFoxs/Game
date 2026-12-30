extends RefCounted

const ID:=92
const KEY:=368
const CORE:=185
const TITLE:="Примерка второго осколка"
const NAMES:=["Упор под короткой кромкой","Упор под косой бороздой"]
const REPORT:=[
	"Ауле поставил левый упор. На мягком слепке видна кромка для короткого соединения.",
	"Ауле переставил упор под косую борозду. На металле осталась риска под будущую тягу."
]
const SCENE:=["read","Передать свиток Умке","Ауле опустил молот рядом с формой. Искры сложились в крону дерева. Умка берёт свиток и предлагает отнести Йаванне саженец."]

static func wanted(s)->int:
	return s.witness.history.get(s.witness.Mould91.KEY,[18,"temple",0])[2]

static func sound(s)->int:
	return s.witness.history.get(s.witness.Stamp90.HAMMER,[12,"forge",0])[2]

static func act(w,s,cmd:String):
	var stage:int=w.progress.get(KEY,0)&7
	w.notice=""
	match cmd:
		"mould":
			stage|=1
		"left","right":
			if not stage&1:w.notice="Сначала приложи слепок к осколку."
			else:
				stage=3|(int(cmd=="right")<<2)
				w.notice="Слепок держится." if stage==(3|(wanted(s)<<2)) else "Под этой кромкой остался просвет."
		"tap":
			if stage==(3|(wanted(s)<<2)):
				w.Night.close(w,s,wanted(s))
				s.g.trail.speech.say(s.g.trail,REPORT[wanted(s)],"Ауле")
				return
			w.notice="Удар расшатает край. Сверь опору со слепком."
		_:return
	w.progress[KEY]=stage
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var stage:int=w.progress.get(KEY,0)
	var r=s.reader
	r._fit(h,TITLE,m.x,m.y+42,586,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Ауле положил осколок на стол. Приложи слепок из храма. Упор ставят под той стороной, на которой глина садится без просвета.",p+Vector2(42,78),576,92)
	r._fit(h,(["Короткая кромка слева","Косая борозда справа"][wanted(s)] if stage&1 else "Слепок ещё не приложен"),m.x,m.y+226,582,h.IVORY,h.BODY,21)
	w.button(h,m,"mould","Приложить слепок",0,276,427,bool(stage&1))
	w.button(h,m,"left","Упор слева",-149,348,269,stage==3)
	w.button(h,m,"right","Упор справа",149,348,269,stage==7)
	w.button(h,m,"tap","Пробный удар",0,421,427)
	r._fit(h,w.notice,m.x,m.y+459,586,h.GOLD,h.BODY,18)

static func core(f,s,a:Array,cmd:String):
	f.notice=""
	match cmd:
		"seat":
			a[1]=1
		"direct","padded":
			if a[1]>0:
				a[1]=2+int(cmd=="padded")
				f.notice="Осколок отозвался." if a[1]==2+sound(s) else "Через этот упор молот не слышит осколок."
			else:f.notice="Сперва положи скол в чашу."
		"wrap":
			if a[1]==2+sound(s):
				f.finish(s,s.g.locals,a)
				return
			f.notice="Сверь дрожание по насечке. Рано заворачивать скол."
		_:return
	f.work[CORE]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

static func core_hud(f,h,s,p:Vector2,a:Array):
	var m:=p+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Крошка Сердца",m.x,m.y+42,586,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Осколок отзывается на молот. Положи крошку в чашу и проверь, нужен ли прямой контакт или подкладка.",p+Vector2(42,70),570,90)
	r._fit(h,["Каменная рукоять передаёт удар прямо.","Клин держит подкладку между молотом и чашей."][sound(s)],m.x,m.y+212,588,h.IVORY,h.BODY,20)
	f.btn(h,m,0,3,"seat","Уложить в чашу")
	f.btn(h,m,1,3,"direct","Прямой контакт")
	f.btn(h,m,2,3,"padded","Подложить ткань")
	f.btn(h,m,0,1,"wrap","Завернуть крошку",361)
	r._fit(h,f.notice,m.x,m.y+418,586,h.GOLD,h.BODY,20)

class Art extends "res://craft24/geometry.gd":
	func bench(mode:int,result:int)->Mesh:
		rng.seed=920+mode
		for x:float in [-.51,.51]:box(x,.46,.02,.14,.92,.53,BEAM,WOOD)
		ashlar(Vector3(0.,.89,0.),Vector3(1.39,.14,.74),.04,OAK,WOOD)
		stone(Vector3(.09,1.173,.038),Vector3(.35,.36,.31),Color("74a294"),STONE,14,.019)
		if mode==0:
			box(-.37,.984,.06,.39,.055,.43,Color("81605a"),CLOTH)
			if result>=0:
				var x:float=-.25 if result==0 else .48
				rod(Vector3(x,.967,.231),Vector3(.09,1.189,.116),.054,BRASS,METAL,11)
		else:
			band(.1,.038,.977,.31,.135,STONE_GREY,STONE,14)
			if result>=0:box(.1,1.07,.039,.55,.07,.48,Color("809387"),CLOTH)
		return finish()
