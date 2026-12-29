extends "res://chronicle/front34.gd"

class Sister extends "res://stage23/miner.gd":
	func hood():
		super.head()
		for i in 5:
			var v:=Vector3(-.068+.028*i,.204,.074)
			curl24(v,v+Vector3(.014,.122,-.202),Vector3(.056+.013*i,.088-.011*i,-.219),.052,.008,Color("fff1ce"))
	func coat():
		super.body()
		var cloth:=Color("218c87")
		shaft(Vector3(0,.939,-.032),Vector3(0,1.112,-.063),.391,.339,cloth,.09,0.,19,.77)
		for i in 7:
			var a:=Vector3(-.22+.072*i,1.049,-.263)
			curl24(a,a+Vector3(.026,-.142,-.068),a+Vector3(.13,-.381-.014*i,.013),.043,.016,cloth if i!=0 else SAND)

func iva(n,pos:Vector3,yaw:=2.634):
	var model:=Sister.new()
	var actor:=Node3D.new()
	actor.name="Iva"
	n.add_child(actor)
	actor.position=pos
	actor.rotation.y=yaw
	model.part(actor,"IvaCoat",model.coat)
	model.part(actor,"IvaHead",model.hood).position=Vector3(0,1.27,-.19)

func stern(n,tool,mark:bool):
	var p:=Pieces.new()
	p.rng.seed=917
	for i in 9:
		var x:float=(i-4)*.324
		p.box(x,.303,.0,.315,.223,2.073-.221*x*x,p.vary(p.BEAM),p.WOOD)
	for s in [-1.,1.]:p.rod(Vector3(-1.436,.427,.842*s),Vector3(1.436,.427,.842*s),.067,p.OAK,p.WOOD,11)
	tool.part(n,p,"Stern")
	if mark:
		var q:=Pieces.new()
		var line:=[Vector3(-.82,0,.146),Vector3(-.531,0,.474),Vector3(.574,0,.474),Vector3(.826,0,.146),Vector3(-.82,0,.146)]
		for i in 4:q.rod(line[i],line[i+1],.023,q.CHALK,q.CLOTH,8)
		q.rod(Vector3(0,0,.145),Vector3(0,0,-.58),.029,q.CHALK,q.CLOTH,8)
		for v in [-1,1]:
			var b:=Vector3(v*.496,0,.01)
			q.rod(Vector3(0,0,-.541),b,.019,q.CHALK,q.CLOTH,7)
			q.rod(Vector3.ZERO,b,.02,q.CHALK,q.CLOTH,7)
		tool.part(n,q,"Skiff",Vector3(0,.441,0))

var held:=false
var origin:=Vector2.ZERO
var drift:=0.
func grab(t,p:Vector2)->bool:
	if not can_drag() or p.distance_to(point(t,handle()))>63.:return false
	held=true
	origin=p
	drift=0.
	note=""
	return true
func can_drag()->bool:return false
func handle()->Vector3:return Vector3.ZERO
func goal()->Vector3:return Vector3.RIGHT
func part_id()->String:return "Gift"
func drag(t,p:Vector2):
	var dir:=point(t,goal())-point(t,handle())
	drift=clampf((p-origin).dot(dir)/maxf(.001,dir.length_squared()),0.,1.)
	site(t).get_node(part_id()).position=handle().lerp(goal(),drift)
func cancel(t):
	if held and site(t)!=null:site(t).get_node(part_id()).position=handle()
	held=false
	drift=0.
func release(t):
	var ok:=held and drift>.853
	cancel(t)
	if ok:complete_drag(t)
	else:note="Проведи до самого края."
func complete_drag(_t):pass
func guides(t,h,c,w):
	ring(h,point(t,handle().lerp(goal(),drift)),42.)
	ring(h,point(t,goal()),31.)
	info(t,h,c,w,116)
	if stage>1:h.button("mines34_back","Назад",c+Vector2(0,226),w,false,59)
