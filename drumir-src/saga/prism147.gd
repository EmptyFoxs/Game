extends RefCounted

const KEY:=589
const REGION:=33
const AFTER:=["В храме белая жилка пустила корни.","На потолке храма остался след вспышки."]
const NAMES:=["Чаша сада памяти","След над сводом"]
const TITLE:="Побег Приблуды"
const STEPS:=[Vector2i(1,0),Vector2i(0,1),Vector2i(-1,0),Vector2i(0,-1)]
const START:=5

# A single ray crosses a 4×3 screen at the temple. Moving a mirror
# slides the glint until a piece of lead interrupts it.
static func move(n:int,cmd:String)->int:
	var i:=["east147","south147","west147","north147"].find(cmd)
	if i<0:return n
	var p:=Vector2i(n%4,n>>2)
	while true:
		var to:Vector2i=p+STEPS[i]
		if not Rect2i(0,0,4,3).has_point(to) or to==Vector2i(2,1):break
		p=to
	return p.x+4*p.y

static func work(w,s,cmd:String):
	var n:int=w.progress.get(KEY,START)
	w.notice=""
	if cmd=="focus147":
		if n in [8,3]:
			var side:=int(n==3)
			w.Night.close(w,s,side)
			s.g.trail.speech.say(s.g.trail,AFTER[side],"Йаванна")
			return
		w.notice="Свет должен коснуться чаши или звезды."
	elif cmd=="reset147":n=START
	else:
		var next:=move(n,cmd)
		if n==next:w.notice="На пути оправа. Поверни зеркало иначе."
		n=next
	w.progress[KEY]=n
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,o:Vector2):
	var r=s.reader
	var m:=o+Vector2(329,0)
	var n:int=w.progress.get(KEY,START)
	r._fit(h,TITLE,m.x,m.y+38,568,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Веди луч до края или оправы. Звезда покажет путь вспышки, чаша даст побегу корни.",o+Vector2(42,67),574,80)
	for i in 12:
		var p:=m+Vector2(-217+(i%4)*59,178+(i>>2)*54)
		h.draw_rect(Rect2(p-Vector2(27,24),Vector2(54,48)),h.BRASS if i==6 else Color("0c1921"))
		if i==3:h.gem(p,16,h.GOLD)
		if i==8:h.draw_arc(p,17,0,PI,16,r.JADE,6.,true)
		if i==n:
			h.draw_circle(p,20.,Color("75eded55"))
			h.draw_circle(p,8.,h.IVORY)
	w.button(h,m,"north147","Вверх",149,176,167)
	w.button(h,m,"west147","Влево",78,252,132)
	w.button(h,m,"east147","Вправо",221,252,132)
	w.button(h,m,"south147","Вниз",149,328,167)
	w.button(h,m,"reset147","В центр",-145,404,269)
	w.button(h,m,"focus147",NAMES[int(n==3)] if n in [3,8] else "Закрепить луч",145,404,269,n in [3,8])
	r._fit(h,w.notice,m.x,m.y+452,574,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func lens(side:int)->Mesh:
		ashlar(U*.12,Vector3(.76,.24,.5),.03,STONE_GREY,STONE)
		rod(U*.2,U*.67,.09,BRONZE,METAL,8)
		rod(U*.52,U*.69,.16,BRASS,METAL,12,.34)
		for x in S:
			rod(U*.67+x*X*.29,U*1.25+x*X*.29,.035,BRASS,METAL,7)
		if side!=0:
			for i in 16:
				var p:=U*1.27+(X*cos(TAU*i/16.)+U*sin(TAU*i/16.))*.33
				var end:=U*1.27+(X*cos(TAU*(i+1)/16.)+U*sin(TAU*(i+1)/16.))*.33
				rod(p,end,.042,BRASS,METAL,6)
				if side==1 and i%2==0:rod(U*1.27,p,.023,Color("86fcff"),LIGHT,5)
			stone(U*1.27,Vector3(.16,.16,.09),Color("79e4de"),GLASS,9)
		else:
			for j in 7:
				var at:=U*(.91+.075*j)+(X*cos(j*2.4)+Z*sin(j*2.4))*.29
				rod(U*.63,at,.029,PINE,WOOD,5)
				stone(at,Vector3(.11,.16,.085),Color("84cf75") if j<6 else IVORY,CLOTH,7)
		return finish()
