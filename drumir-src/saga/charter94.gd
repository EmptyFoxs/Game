extends RefCounted

const ID:=94
const KEY:=377
const REGION:=16
const TITLE:="Княжеская грамота"
const BEFORE:=["Умка принесла лист с саженца. На нём старый знак моего Дома.","Умка сняла оттиск с новой калитки. Скоба скрывала имя моего Дома."]
const AFTER:=["Поручительство под старым знаком","Грамота с записью караула"]
const REPORT:=["Писарь вернул поручителям выданные пропуска. Копия под знаком листа остаётся в замке.","Караул сверил нового князя с книгой. На стойке хранения остаётся копия с железным знаком ворот."]
const SIGNS:=["На краю печати заметны две жилки листа.","На краю печати виден короткий штифт калитки."]

static func side(s)->int:
	return int(s.answers.size()>93 and s.answers[93]==1)

static func act(w,s,cmd:String):
	var stage:int=w.progress.get(KEY,0)&7
	w.notice=""
	match cmd:
		"seal":
			stage|=1
		"leaf","gate":
			if not stage&1:w.notice="Печать лежит лицом вниз. Сначала переверни."
			else:stage=3|(int(cmd=="gate")<<2)
		"write":
			if stage==(3|(side(s)<<2)):
				w.Night.close(w,s,side(s))
				return
			w.notice="Знак не совпадает с тем, который принесла Умка."
		_:return
	w.progress[KEY]=stage
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var stage:int=w.progress.get(KEY,0)
	var r=s.reader
	r._fit(h,TITLE,m.x,m.y+42,582,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Старый жетон ещё висит у часового. Для нового пропуска надо сверить герб на печати с находкой Умки.",p+Vector2(42,74),574,99)
	r._fit(h,SIGNS[side(s)] if stage&1 else "Печать ещё не перевёрнута",m.x,m.y+208,576,h.IVORY,h.BODY,21)
	w.button(h,m,"seal","Перевернуть печать",0,266,419,bool(stage&1))
	w.button(h,m,"leaf","След листа",-145,336,273,stage==3)
	w.button(h,m,"gate","Знак калитки",145,336,273,stage==7)
	w.button(h,m,"write","Заверить пропуск",0,411,419)
	r._fit(h,w.notice,m.x,m.y+450,588,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func desk(result:int)->Mesh:
		rng.seed=946
		for x:float in [-.55,.55]:box(x,.434,.02,.13,.87,.56,BEAM,WOOD)
		ashlar(Vector3(0.,.871,.05),Vector3(1.44,.12,.76),.041,BEAM,WOOD)
		box(.07,.948,.08,.64,.036,.48,IVORY,CLOTH)
		for j in 4:box(.03-j*.03,.973,.02+j*.09,.36-j*.02,.01,.025,SOOT)
		if result<1:
			jewel(-.36,.995,.21,.164,ROSE,CLOTH)
			if result==0:
				for z:float in [-.19,.18]:rod(Vector3(-.46,.993,z),Vector3(-.33,1.002,z+.088),.031,BRASS,METAL,7)
		else:
			ashlar(Vector3(-.37,.981,.07),Vector3(.31,.062,.41),.021,IRON,METAL)
			box(-.37,1.013,.113,.18,.036,.19,BRASS,METAL)
		return finish()
