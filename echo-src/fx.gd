extends Control

# Project from the same world coordinates and active camera as the combat checks.
const FONT = preload("res://inter.ttf")
const GOLD := Color("ffda87")
const ICE := Color("6ceaff")
const HOT := Color("ff6a42")
const INK := Color("110f16")
var game
var cam: Camera3D

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _process(_dt: float) -> void:
	queue_redraw()

func project(p: Vector2, height := 0.07) -> Vector2:
	return cam.unproject_position(Vector3(p.x,height,p.y))

func arc_points(p: Vector2, radius: float, direction:=0.0, half_span:=PI, height:=0.07) -> PackedVector2Array:
	var points := PackedVector2Array()
	var steps := ceili(half_span*11)
	for i in steps+1:
		var angle := direction + half_span*(2.0*i/steps-1.0)
		points.append(project(p + Vector2.from_angle(angle)*radius,height))
	return points

func halo(p: Vector2, radius: float, color: Color, thickness := 2.0) -> void:
	var points := arc_points(p, radius)
	draw_polyline(points,Color(color,color.a*.19),thickness+6.0,true)
	draw_polyline(points,color,thickness,true)

func _draw() -> void:
	if game == null or game.page != "" or game.hero == null:
		return
	cam = game.camera
	var hero: Vector2 = game.xz(game.hero.position)
	var visible_foe := false
	var visible_area := Rect2(Vector2.ZERO,size).grow(-48.0)
	for f in game.foes:
		if f.dead or cam.is_position_behind(f.node.position):
			continue
		var p: Vector2 = game.xz(f.node.position)
		var head := project(p, 2.1)
		if visible_area.has_point(project(p,.95)):
			visible_foe = true
		if f.wind > f.duration*.34:
			threat(f,p)
		if game.target == f:
			var r := 1.29 if f.kind == "boss" else .81
			for n in 4:
				var bracket := arc_points(p,r,n*PI*.5+game.elapsed*.6,.57)
				draw_polyline(bracket,INK,4.0,true)
				draw_polyline(bracket,GOLD,2.0,true)
		if f.kind != "boss":
			var w := 55.0 if f.kind=="knight" else 47.0
			var bar := Rect2(head-Vector2(w*.5,2),Vector2(w,4))
			draw_rect(bar.grow(2.0),Color(INK,.86))
			draw_rect(bar.grow(2.0),Color(GOLD,.58) if game.target == f else Color(INK,.6),false,1)
			bar.size.x *= clampf(float(f.hp)/f.maximum,0.0,1.0)
			draw_rect(bar,Color("ee5947") if f.stun<=0 else GOLD)
		if f.stun > .14:
			for n in 3:
				var a: float = game.elapsed*6+n*TAU/3.0
				var center := head + Vector2(17*cos(a),4*sin(a)-14)
				draw_line(center-Vector2(0,4),center+Vector2(0,4),GOLD,2.2,true)
				draw_line(center-Vector2(3,0),center+Vector2(3,0),GOLD,1.8,true)
	if not visible_foe:
		var next = game.nearest(120.0)
		if next != null:
			guide(hero,game.xz(next.node.position))
	if game.state == "block":
		var perfect: bool = game.phase <= .58
		var shield := arc_points(hero,1.0,game.face.angle(),1.43,.96)
		var tint := GOLD if perfect else ICE
		draw_polyline(shield,Color(tint,.24),14.0,true)
		draw_polyline(shield,tint,3.4,true)
		draw_polyline(shield,Color.WHITE,1.6,true)
	elif game.state == "dodge":
		halo(hero,.7,Color(ICE,.58*(1.0-game.phase)))
	if is_instance_valid(game.ghost):
		halo(game.xz(game.ghost.position),.69,Color(ICE,.65))
	for arrow in game.arrows:
		if cam.is_position_in_frustum(game.floor_pos(arrow.p)+Vector3.UP):
			projectile(arrow)
	for effect in game.effects:
		if cam.is_position_behind(game.floor_pos(effect.p)):
			continue
		var age := clampf(1.0-effect.life/effect.max,0.0,1.0)
		match effect.type:
			"slash": slash(effect,age)
			"sparks": sparks(effect,age)
			"ring":
				var radius: float = effect.radius*(1.0-.93*pow(1.0-age,2.4))
				halo(effect.p,radius,Color(effect.color,1.0-age),1.0+3.0*(1.0-age))
	for info in game.floating:
		var t := clampf(1.0-info.life/.72,0.0,1.0)
		var alpha := clampf(info.life*4.5,0.0,1.0)
		var pos := project(info.p,2.3)+Vector2(-160+16*sin(t*PI),-50*sqrt(t))
		var font_size := 22+roundi(maxf(0.0,1.0-t*4)*11)
		draw_string_outline(FONT,pos,info.text,HORIZONTAL_ALIGNMENT_CENTER,320,font_size,4,Color(INK,.91*alpha))
		draw_string(FONT,pos,info.text,HORIZONTAL_ALIGNMENT_CENTER,320,font_size,Color(info.color,alpha))

func guide(hero: Vector2, goal: Vector2) -> void:
	var dir: Vector2 = game.direction_to(hero,goal)
	var p := project(hero)
	var u := p.direction_to(project(hero+dir))
	var v := u.orthogonal()
	for i in 2:
		var tip := p + u * (119 + i*13 + sin(game.elapsed*4)*5)
		var mark := PackedVector2Array([tip-u*9+v*10,tip,tip-u*9-v*10])
		draw_polyline(mark,Color(INK,.75),6.0,true)
		draw_polyline(mark,Color(GOLD,.63+i*.32),3.0,true)

func threat(f: Dictionary, p: Vector2) -> void:
	var t := clampf((1.0-f.wind/f.duration)/.66,0.0,1.0)
	var hot := HOT.lerp(Color("ffdda1"),pow(t,4.0))
	var reach: float = f.reach
	var dir: Vector2 = f.dir
	if reach < 0.1:
		return
	if f.style == "shot":
		var start := project(p,.91)
		var end := project(p+dir*reach,.91)
		draw_line(start,end,Color(HOT,.15),8,true)
		draw_line(start,end,Color(HOT,.53),1.6,true)
		draw_line(start,start.lerp(end,t),hot,2.2,true)
		draw_circle(start.lerp(end,t),3.5,hot)
		return
	var area: bool = f.style == "smash"
	var half_angle := PI if area else 1.18
	var edge := arc_points(p,reach,dir.angle(),half_angle)
	var fill := edge.duplicate()
	if area:
		fill.resize(fill.size()-1)
	else:
		fill.append(project(p))
		edge.append(project(p))
		edge.append(edge[0])
	draw_colored_polygon(fill,Color(Color("ff2d1c") if area else HOT,.09+.15*t))
	draw_polyline(edge,Color(INK,.4),4.0,true)
	draw_polyline(edge,Color(hot,.72),2.0,true)
	var front := arc_points(p,reach*(.1+.9*t),dir.angle(),half_angle)
	draw_polyline(front,Color(hot,.26),8.0,true)
	draw_polyline(front,hot,1.5+1.7*t,true)
	if area:
		for i in 12:
			var axis := Vector2.from_angle(i*TAU/12)
			draw_line(project(p+axis*(reach-.28)),project(p+axis*reach),hot,2.5,true)

func projectile(a: Dictionary) -> void:
	var color := ICE if a.reflected else Color("ff903b")
	var tip := project(a.p,.99)
	var tail := project(a.p-a.dir*1.01,.99)
	var axis := tail.direction_to(tip)
	draw_line(tail,tip,Color(color,.19),12,true)
	draw_line(tail,tip,color,4,true)
	draw_line(tail.lerp(tip,.3),tip,Color("fffce5"),1.8,true)
	if axis.length_squared()>.9:
		var fin := axis.orthogonal()*4.9
		draw_colored_polygon(PackedVector2Array([tip+axis*6,tip-axis*7+fin,tip-axis*7-fin]),color.lightened(.4))

func slash(e: Dictionary, t: float) -> void:
	var hand := 1.0 if e.side==0 else -1.0
	var dir: Vector2 = e.dir
	var sweep := 1.92 if e.radius>2.5 else 1.42
	var path := PackedVector2Array()
	var back := PackedVector2Array()
	var factor := pow(1.0-t,.68)
	for i in 29:
		var u := float(i)/28
		var angle := dir.angle()+hand*sweep*(u*1.7-.99+t*.61)
		var spoke := Vector2.from_angle(angle)
		var r: float = e.radius*(.81+t*.20+u*.06)
		var h := .82+.34*(.5-u)*hand
		path.append(project(e.p+spoke*r,h))
		var band := .015+.37*sin(u*PI)*factor
		back.append(project(e.p+spoke*(r-band),h))
	draw_polyline(path,Color(e.color,.25*factor),10*factor+1.0,true)
	back.reverse()
	var ribbon := path.duplicate()
	ribbon.append_array(back)
	draw_colored_polygon(ribbon,Color(e.color,.78*factor))
	draw_polyline(path,Color(Color.WHITE,factor),1+1.9*factor,true)

func sparks(e: Dictionary, t: float) -> void:
	var center := project(e.p,1.12)
	for i in 11:
		var angle: float = 2.4*i+e.p.x*3.7
		var dir := Vector2.from_angle(angle)
		var length_px := 27.0+fmod(i*29.0,40.0)
		var point := center + dir*length_px*sqrt(t) + Vector2(0,39*t*t-23*t)
		var tail := point-dir*(1.0-t)*14.0
		draw_line(tail,point,Color(e.color,(1-t)*.3),5.0,true)
		draw_line(tail,point,Color(e.color.lightened(.38),1.0-t),1.9,true)
