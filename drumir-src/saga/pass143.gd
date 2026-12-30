extends RefCounted

const FIT:=287
const RECORD:=573
const MEMO:=[
	"С жетона снят оттиск. Переводчик нашёл лестницу под водой.",
	"Пломба на жетоне сломана. Мост виден караулу из зала."
]
# The mitten has a left-hand seam. Holding it to the coin reverses the plan.
static func face(s)->int:
	return s.witness.history.get(s.witness.Nest.CORE,[18,"dungeon",0])[2]

static func notch(s,a:Array)->int:
	return posmod((3 if face(s) else 1)-a[1],4)

static func act(f,s,a:Array,cmd:String):
	f.notice=""
	match cmd:
		"turn143","back143":
			if a[2]!=0:f.notice="Отведи пластину, прежде чем крутить."
			else:a[1]=posmod(a[1]+(1 if cmd=="turn143" else -1),4)
		"lift143":a[2]=0
		"leaf143","seal143":a[2]=1 if cmd=="leaf143" else 2
		"press143":
			if not a[2]:f.notice="Подложи лист или обломок печати."
			elif notch(s,a)!=0:f.notice="Ушко на ободе должно смотреть строго вверх."
			else:
				var result:int=a[2]-1
				s.witness.history[RECORD]=[33,"dungeon",result]
				f.finish(s,s.g.locals,a)
				s.g.trail.speech.say(s.g.trail,MEMO[result],"Оркус")
				return
		_:return
	f.work[FIT]=a
	s.g.locals.sites[f.PLACE].node.mesh=Art.new().press(-1,notch(s,a),a[2])
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(f,h,s,p:Vector2,a:Array):
	var m:=p+Vector2(329,0)
	var r=s.reader
	r._fit(h,"План на обороте",m.x,m.y+34,560,h.GOLD,h.TITLE,29)
	r._paragraph(h,"Подведи ушко к верхней стрелке. Сними план на бумагу или проломи печать караула.",p+Vector2(42,56),570,87)
	var q:=m+Vector2(0,177)
	var color:Color=[h.BRASS,h.IVORY,r.JADE][a[2]]
	h.draw_circle(q,47.,color,false,6.)
	h.draw_line(q-Vector2(0,68),q-Vector2(0,53),h.GOLD,7.)
	h.draw_circle(q+Vector2.UP.rotated(notch(s,a)*PI*.5)*44.,9.,color)
	h.draw_line(q-Vector2(31,0),q+Vector2(31,0),color,4.)
	f.btn(h,m,0,2,"turn143","Влево",267)
	f.btn(h,m,1,2,"back143","Вправо",267)
	f.btn(h,m,0,2,"leaf143","Лист",337)
	f.btn(h,m,1,2,"seal143","Печать",337)
	f.btn(h,m,0,2,"lift143","Снять",407)
	f.btn(h,m,1,2,"press143","Прижать",407)
	r._fit(h,f.notice if f.notice!="" else ["Подложки нет","Лист на месте","Печать под жетоном"][a[2]],m.x,m.y+460,579,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func press(result:int,angle:int,mode:int)->Mesh:
		rng.seed=143
		ashlar(Vector3(0,.15,0),Vector3(.51,.15,.41),.04,STONE_GREY,STONE)
		for j:float in [-.38,.38]:
			rod(Vector3(j,.25,-.11),Vector3(j,1.08,-.11),.067,IRON,METAL,8)
		box(0,1.05,-.11,.94,.13,.16,BEAM,WOOD)
		rod(Vector3(0,1.21,-.11),Vector3(0,.88 if mode==0 else .7,-.11),.042,BRASS,METAL,8)
		if mode==1 or result==0:box(0,.33,.06,.65,.045,.57,IVORY,CLOTH)
		if mode==2 or result==1:band(0,.16,.31,.16,.08,ROSE,METAL,12)
		var pin:=Vector3(0,.635,.10)
		rod(pin,pin+Vector3.BACK*.075,.23,BRASS,METAL,18)
		var mark:=pin+Vector3.UP.rotated(Vector3.FORWARD,angle*PI*.5)*.216
		rod(mark,mark+Vector3.BACK*.1,.057,IRON,METAL,9)
		return finish()
