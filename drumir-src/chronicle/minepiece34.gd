extends RefCounted
const Pieces=preload("res://cinema23/pieces.gd")
const Miner=preload("res://stage23/miner.gd")
var stage:=0
var data:={}
var note:=""

func site(t):
	var item=t.g.wild.objs.get(marker())
	return item.get("prop34") if item else null

func marker()->String:return ""
func grab(_t,_p:Vector2)->bool:return false
func drag(_t,_p:Vector2):pass
func cancel(_t):pass
func release(_t):pass
func speak(_t):pass
func tick34(_t,_dt:float):pass

func point(t,p:Vector3)->Vector2:
	return t.g.camera.unproject_position(site(t).to_global(p))

func mel(n:Node3D,p:Vector3,yaw:=2.63):
	var model:=Miner.new()
	var body:=Node3D.new()
	body.name="Mel"
	n.add_child(body)
	body.position=p
	body.rotation.y=yaw
	model.part(body,"ChalkMiner",model.body)
	model.part(body,"ChalkFace",model.head).position=Vector3(0,1.27,-.19)

func pair(h,c:Vector2,w:float,y:float,keys:Array,labels:Array):
	for k in 2:h.button("mines34_"+keys[k],labels[k],c+Vector2((k*2-1)*w*.25,y),w*.5-8,false,60)

func ring(h,p:Vector2,r:=38.):
	h.draw_circle(p,r,Color(h.INK,.79),false,9.,true)
	h.draw_circle(p,r,h.GOLD,false,3.,true)
