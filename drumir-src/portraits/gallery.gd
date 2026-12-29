extends "res://wild/tales/panel.gd"

const Book=preload("res://saga/volumes.gd")
const Facets=preload("res://portraits/facets.gd")
const Roster=preload("res://portraits/roster.gd")
const ROWS:=6
const INK:=Color("0c111b")
const TINT:=Color("7bcfd5")
var selected:="Лаит"
var volume:=1
var items:=[]
var page:=0
var angle:=0.
var zoom:=false
var view:SubViewport
var camera:Camera3D
var actor
var base:Node3D
var stage:Node3D

func close():
	if is_instance_valid(view):view.queue_free()
	view=null
	camera=null
	actor=null
	base=null
	stage=null

func _sun(rot:Vector3,power:float,color:Color):
	var sun:=DirectionalLight3D.new()
	view.add_child(sun)
	sun.rotation=rot
	sun.light_energy=power
	sun.light_color=color

func _index(v:int):
	volume=v
	items.clear()
	for key in Roster.PEOPLE:
		if Roster.PEOPLE[key][0]==volume:items.append(key)
	page=0

func open(cast,who:String):
	close()
	selected=who if Roster.PEOPLE.has(who) else "Лаит"
	_index(Roster.PEOPLE[selected][0])
	page=int(items.find(selected)/ROWS)
	if DisplayServer.get_name()!="headless":
		view=SubViewport.new()
		view.size=Vector2i(565,616)
		view.msaa_3d=Viewport.MSAA_2X
		view.transparent_bg=true
		view.world_3d=World3D.new()
		view.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE
		view.process_mode=Node.PROCESS_MODE_ALWAYS
		cast.g.add_child(view)
		var env:=Environment.new()
		env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color=Color("f7f4ff")
		env.ambient_light_energy=.69
		view.world_3d.environment=env
		_sun(Vector3(-.69,.55,0),1.08,Color("ffeac0"))
		_sun(Vector3(-.38,2.38,0),1.33,Color("8dcfff"))
		_sun(Vector3(-.28,-.89,0),.63,Color("e4f6ff"))
		camera=Camera3D.new()
		view.add_child(camera)
		camera.projection=Camera3D.PROJECTION_ORTHOGONAL
		stage=Node3D.new()
		view.add_child(stage)
		_plinth()
	_load(cast)

func _plinth():
	var stone:=Facets.new()
	stone.band(Vector3(0,-.074,0),1.,1.,.112,Color("273245"),40)
	stone.band(Vector3(0,-.096,0),1.006,1.006,.025,stone.GOLD,40)
	stone.hoop(Vector3(0,-.012,0),.958,.013,stone.GOLD,false,40)
	stone.hoop(Vector3(0,-.007,0),.72,.007,stone.STEEL,false,40)
	for i in 32:
		var a:=TAU*i/32.
		var dir:=Vector3(sin(a),0,cos(a))
		stone.rod(dir*.804,dir*.922,.013,.002,TINT if i%4==0 else stone.GOLD,5)
	base=stone.settle(stage,"Pedestal")

func _load(cast):
	if is_instance_valid(actor):actor.free()
	actor=null
	zoom=false
	angle=.251
	if not is_instance_valid(view):return
	actor=cast.Figure.new()
	stage.add_child(actor)
	actor.preview=true
	actor.make(selected)
	if actor.animal:angle=.775
	if selected in ["Пятый","Бэрримор"]:angle=.0
	var b:AABB=actor.bounds()
	var r:=clampf(maxf(b.size.x*.37,b.size.z*.408),.534,1.218)
	base.scale=Vector3(r,1.,r)
	_pose()

func _pose():
	if not is_instance_valid(actor):return
	actor.rotation.y=angle
	var b:AABB=actor.bounds()
	var aim:=b.get_center()
	var tilt:=.24 if actor.animal else .158
	camera.size=maxf(b.size.y*1.105+b.size.z*.087,b.size.x*1.169*view.size.y/view.size.x)
	aim.y-=.042
	if zoom:
		if actor.head:
			aim=actor.head.global_position+Vector3.DOWN*b.size.y*.024
		camera.size=clampf(b.size.y*.441,.83,1.47)
		if actor.head is MeshInstance3D and not actor.animal:
			var head_box:AABB=actor.head.global_transform*actor.head.get_aabb()
			var top:float=head_box.end.y+.046
			var lower:float=aim.y-camera.size*.42
			aim.y=maxf(aim.y,(top+lower)*.5)
			camera.size=maxf(camera.size,(top-aim.y)*2.12)
		tilt=.046
	camera.position=aim+Vector3(0,tilt*7.,7.)
	camera.look_at(aim)

func command(cast,cmd:String)->bool:
	if not cmd.begins_with("castbook_"):return false
	var action:=cmd.trim_prefix("castbook_")
	match action:
		"left","right":
			angle+=PI*.25*(-1. if action=="left" else 1.)
			_pose()
		"zoom":
			zoom=not zoom
			_pose()
		"prev","next":
			page=posmod(page+(-1 if action=="prev" else 1),ceili(items.size()/float(ROWS)))
			selected=items[page*ROWS]
			_load(cast)
		_:
			if action.begins_with("book"):
				var num:=action.trim_prefix("book")
				if not num.is_valid_int() or int(num) not in range(1,10):return true
				_index(int(num))
				selected=items[0]
			elif action.begins_with("pick"):
				var num:=action.trim_prefix("pick")
				if not num.is_valid_int() or int(num) not in range(items.size()):return true
				selected=items[int(num)]
				page=int(int(num)/ROWS)
			else:return true
			_load(cast)
	cast.g.hud.queue_redraw()
	return true

func _plate(h,b:Rect2,c:Color):
	h.grad(b,Color("19222c"),Color("141116"),true)
	h.draw_leather(b,.073)
	h.rim(b,8,c.darkened(.24),h.BRASS.darkened(.23))
	h.rim(b.grow(-6),6,Color(c,.19),Color(c,.091))

func _tabs(h,p:Vector2):
	for i in 9:
		var b:=Rect2(p+Vector2(76*i,0),Vector2(66,56))
		var key:="castbook_book"+str(i+1)
		var color:=Color(Book.COLORS[i])
		var active:=i+1==volume
		h.zones[key]=b
		if active:
			h.grad(b,Color("efd29a"),Color("bb8243"),true)
			h.rim(b,7,h.HIGHLIGHT,h.BRASS)
			h.words(Book.ROMAN[i],b.get_center(),29,INK,h.TITLE)
		else:
			h.grad(b,Color(color,.192),INK,true)
			h.rim(b,7,color.darkened(.32),h.BRASS.darkened(.47))
			h.words(Book.ROMAN[i],b.get_center(),27,color,h.TITLE)

func _list(h,p:Vector2,c:Color):
	var b:=Rect2(p,Vector2(302,586))
	_plate(h,b,c)
	_fit(h,Book.TITLES[volume-1],p.x+151,p.y+37,270.,h.HIGHLIGHT,h.TITLE,29)
	_bar(h,p+Vector2(24,68),254.)
	for i in range(page*ROWS,mini((page+1)*ROWS,items.size())):
		var key:String=items[i]
		var y:=p.y+82+69*(i%ROWS)
		var row:=Rect2(p.x+15,y,272,61)
		h.zones["castbook_pick"+str(i)]=row
		var hot:bool=key==selected
		h.grad(row,Color(c,.267 if hot else .074),Color(c,.114 if hot else .01))
		h.rim(row,6,c if hot else Color(c,.24),h.BRASS if hot else Color(c,.17))
		h.gem(row.position+Vector2(19,31),6,c if hot else h.BRASS)
		if not hot:h.gem(row.position+Vector2(19,31),4,INK)
		_fit(h,key,row.position.x+37,y+30,224.,h.HIGHLIGHT if hot else h.IVORY,h.BODY,21,0.)
	var count:=ceili(items.size()/float(ROWS))
	if count>1:
		h.button("castbook_prev","‹",p+Vector2(58,539),74,false,54)
		h.words("%d / %d"%[page+1,count],p+Vector2(151,539),20,c)
		h.button("castbook_next","›",p+Vector2(244,539),74,false,54)
	else:h.words("Том   "+Book.ROMAN[volume-1],p+Vector2(151,539),23,c,h.TITLE)

func _portrait(h,p:Vector2,c:Color):
	var box:=Rect2(p,Vector2(471,586))
	_plate(h,box,c)
	var center:=p+Vector2(235.5,259)
	for n in range(16,0,-1):h.draw_circle(center,n*14.,Color(c,.022))
	for rad in [199.,212.]:h.draw_circle(center,rad,Color(c,.27),false,1.,true)
	for i in 48:
		var dir:=Vector2.UP.rotated(TAU*i/48.)
		if i%6==0:h.gem(center+dir*205.,5,c)
		else:h.draw_line(center+dir*202.,center+dir*209.,Color(c,.42),1.,true)
	if is_instance_valid(view):h.draw_texture_rect(view.get_texture(),Rect2(p+Vector2(10,12),Vector2(451,492)),false)
	h.button("castbook_left","↺",p+Vector2(63,539),82,false,55)
	h.button("castbook_zoom","Во весь рост" if zoom else "Ближе",p+Vector2(235,539),222,false,55)
	h.button("castbook_right","↻",p+Vector2(407,539),82,false,55)

func _copy(h,p:Vector2,text:String,height:float):
	var size:=21
	var lines:=_lines(text,h.BODY,342.,size)
	while size>16 and lines.size()*size*1.34>height:
		size-=1
		lines=_lines(text,h.BODY,342.,size)
	for i in lines.size():h.words(lines[i],p+Vector2(0,i*size*1.34),size,h.IVORY,h.BODY,0.)

func _bio(h,p:Vector2,c:Color):
	var info:Array=Roster.PEOPLE[selected]
	_plate(h,Rect2(p,Vector2(411,586)),c)
	_fit(h,selected,p.x+205,p.y+53,364.,h.HIGHLIGHT,h.TITLE,45)
	_fit(h,info[1],p.x+205,p.y+101,365.,c,h.BODY,21)
	_bar(h,p+Vector2(34,136),343.)
	h.words("Из истории",p+Vector2(34,175),29,h.GOLD,h.TITLE,0.)
	_copy(h,p+Vector2(34,213),info[2],128.)
	_bar(h,p+Vector2(34,351),343.)
	h.words("Особые приметы",p+Vector2(34,389),29,h.GOLD,h.TITLE,0.)
	_copy(h,p+Vector2(34,431),info[3],138.)

func draw(_cast,h):
	var p:Vector2=((h.size-Vector2(1216,676))*.5).round()
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("060a12f7"))
	h.draw_texture_rect(h.vignette,Rect2(Vector2.ZERO,h.size),false)
	h.words("Лица Друмира",p+Vector2(5,37),44,h.IVORY,h.TITLE,0.)
	_tabs(h,p+Vector2(319,10))
	h.button("castbook_back","Назад",p+Vector2(1117,38),192,false,58)
	var c:=Color(Book.COLORS[volume-1])
	_list(h,p+Vector2(0,88),c)
	_portrait(h,p+Vector2(318,88),c)
	_bio(h,p+Vector2(805,88),c)
