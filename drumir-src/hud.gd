extends Control

const BODY = preload("res://inter.ttf")
const TITLE = preload("res://cormorant-garamond.ttf")
const ART = [preload("res://icon0.webp"),preload("res://icon1.webp"),
	preload("res://icon2.webp"),preload("res://icon3.webp"),
	preload("res://icon4.webp"),preload("res://icon5.webp"),
	preload("res://mage.webp"),preload("res://duelist.webp"),preload("res://powder.webp")]
const KEYMAP = [KEY_F,KEY_E,KEY_SPACE,KEY_Q,KEY_R,KEY_T]
const SHORTCUTS = ["F","E","Пробел","Q","R","T"]
const SKILLS = ["Удар мечом","Парирование","Перекат","Тень","Лечение","Рунный порох"]
const STORY_BACK = {"prologue":"title","letter":"victory"}
const GOLD = Color("d5ac6a")
const BRASS = Color("85633c")
const HIGHLIGHT = Color("ffe4a3")
const IVORY = Color("f9eacf")
const INK = Color("0d0c0d")
const BLUE = Color("94eeee")
const RADII = [66,47,48,47,39,42]
const OFFSETS = [Vector2(122,116),Vector2(91,239),Vector2(260,86),Vector2(218,218),Vector2(348,132),Vector2(345,235)]

var game
var version_label:String="v"+str(ProjectSettings.get_setting("application/config/version"))
var town_ui = preload("res://town_ui.gd").new()
var creator = preload("res://creator.gd").new()
var rotate_id := -20
var rotate_start := 0.0
var zones := {}
var zone_page := ""
var stick_id := -20
var stick_tap_until:=0
var stick := Vector2.ZERO
var stick_base := Vector2.ZERO
var held := {}
var gestures := {}
var sight=preload("res://talents/sight.gd").new()
var auto_dir := Vector2.ZERO
var touch := false
var hover := Vector2(-999,-999)
var cover:Texture2D
var leather:Texture2D
var vignette:=GradientTexture2D.new()

func viewport34():
	# A drag belongs to one projection. A changed aspect ratio invalidates
	# it even if Android never sends the old finger's touch-up.
	if game is Node and game.is_node_ready() and game.get("page")=="trail_map":
		release_all()
		queue_redraw()

func _ready():
	resized.connect(viewport34)
	creator.setup(self)
	town_ui.h=self
	# Fine grained hide under the brass inlay. Bake it once into a small tile.
	var grain:=FastNoiseLite.new()
	grain.seed=97621
	grain.frequency=.22
	grain.noise_type=FastNoiseLite.TYPE_CELLULAR
	grain.cellular_return_type=FastNoiseLite.RETURN_DISTANCE2_SUB
	var tile:=grain.get_image(128,128)
	leather=ImageTexture.create_from_image(tile)
	texture_repeat=CanvasItem.TEXTURE_REPEAT_ENABLED
	vignette.fill=GradientTexture2D.FILL_RADIAL
	vignette.fill_from=Vector2(.5,.48)
	vignette.fill_to=Vector2(1,.98)
	vignette.width=256
	vignette.height=144
	vignette.gradient=Gradient.new()
	vignette.gradient.offsets=PackedFloat32Array([0,.46,.73,1])
	vignette.gradient.colors=PackedColorArray([Color("08102000"),Color("08102000"),Color("07112432"),Color("050919a5")])
	touch=OS.has_feature("mobile") or OS.get_environment("ECHO_QA")=="1" or (OS.has_feature("web") and DisplayServer.is_touchscreen_available())
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	process_mode=PROCESS_MODE_ALWAYS

func release_all():
	if game.page=="saga":game.saga.plaza.cancel()
	if game.page=="trail_map":
		game.trail.court.cancel_grip(game.trail)
		game.trail.mines.cancel(game.trail)
	rotate_id=-20
	stick_id=-20
	stick_tap_until=0
	held.clear()
	gestures.clear()
	sight.reset()
	game.touchpad.cancel()
	auto_dir=Vector2.ZERO
	stick=Vector2.ZERO
	zones.clear()
	game.move_dir=Vector2.ZERO
	game.attack_held=false
	game.buffer=0.0
	game.destination=null

func _process(_delta):
	if game.page in ["create","profiles"]:creator.sync_field()
	if game.page=="" and game.hp>0:
		if size.x<size.y:
			game.command("pause")
		else:
			var dx=int(Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
			var dy=int(Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-int(Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
			var motion:=Vector2(dx,dy) if stick_id==-20 else stick
			game.move_dir=game.screen_dir(motion)
			game.touchpad.tick(self,_delta)
			for id in gestures:
				var g=gestures[id]
				g.time+=_delta
				if held[id]==0 and not g.repeat and g.time>=.225 and g.dir==Vector2.ZERO:
					g.repeat=true
					game.action(0,Vector2.ZERO,g.parry)
					game.attack_held=true
					auto_dir=Vector2.ZERO
	# Static sheets refresh on input, panel switch or resize. World indicators
	# and animated menus retain frame-rate updates.
	if game.page not in ["legacy20","classes20","shadow20","pause","settings16","touch16","help","sheet","growth","confirm","prologue","letter"]:
		queue_redraw()

func _input(event):
	if game.page!="":queue_redraw()
	if size.x<size.y:return
	if event is InputEventKey:
		if game.page=="talents" and game.paths.renaming():
			if event.pressed and event.keycode==KEY_ESCAPE:game.paths.cancel_rename()
			return
		if event.pressed and event.keycode==KEY_ESCAPE and game.menu_back():return
		if game.page=="profiles":return
		if game.page=="create":
			if event.pressed and event.keycode==KEY_ESCAPE:creator.back()
			return
		if event.echo:return
		var key=event.physical_keycode if event.physical_keycode else event.keycode
		if game.wild.harvest.active() and key in [KEY_SPACE,KEY_E,KEY_ENTER]:
			if event.pressed:game.command("harvest_hit")
			return
		if event.pressed and key==KEY_ESCAPE:
			if game.page=="" and game.hp>0:game.command("pause")
			elif game.page=="workshop":game.close_gear()
			elif game.page in ["legends14","arena14","vein14"] and game.menu_back():return
			elif game.wild.back():return
			elif game.page in ["talk","journal","atlas"]:game.command("resume")
			elif game.page=="talents":game.command("talent_back")
			elif game.page.begins_with("trail_"):game.trail.back()
			elif game.page=="pause":game.command("resume")
			elif game.page=="help":game.command("pause")
			elif game.page=="confirm":game.command("title")
			elif STORY_BACK.has(game.page):read_page(STORY_BACK[game.page])
		elif event.pressed and key==KEY_ENTER:
			match game.page:
				"title":game.command("continue" if game.has_save else "new")
				"pause":game.command("resume")
				"dead":game.command("retry")
		elif event.pressed and key==KEY_G and game.page=="":
			game.action19.begin(game.action19.target())
		elif event.pressed and key==KEY_C and game.page=="":game.command("watch_sneak")
		elif event.pressed and key==KEY_B and game.page in ["","pause","bag"]:
			game.command("bag_back" if game.page=="bag" else "bag_open")
		elif event.pressed and game.page=="" and key in [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_Z]:
			game.command({KEY_1:"mastery0",KEY_2:"mastery1",KEY_3:"mastery2",KEY_4:"mastery3",KEY_5:"belt_use",KEY_Z:"kit_toggle"}[key])
		elif game.page=="" and not game.in_city and KEYMAP.has(key):
			if event.pressed:trigger(-2,KEYMAP.find(key))
			else:lift(-2-KEYMAP.find(key))
		return
	if event is InputEventScreenTouch:
		touch=true
		if event.canceled:lift(event.index,true)
		elif event.pressed:press(event.index,event.position)
		else:
			if game.page=="":drag(event.index,event.position)
			lift(event.index)
	elif event is InputEventScreenDrag:
		drag(event.index,event.position)
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.device==InputEvent.DEVICE_ID_EMULATION:return
		touch=false
		if event.pressed:press(-1,event.position)
		else:
			if game.page=="":drag(-1,event.position)
			lift(-1)
	elif event is InputEventMouseMotion:
		if event.device==InputEvent.DEVICE_ID_EMULATION:return
		hover=event.position
		drag(-1,event.position)

func trigger(id:int,i:int,pos:=Vector2.ZERO):
	var key:=id-i if id==-2 else id
	if held.values().has(i):return
	held[key]=i
	if id>=0 and i in [0,3,5] and game.keeper==null:
		gestures[key]={"origin":pos,"dir":Vector2.ZERO,"time":0.,"repeat":false,"parry":game.reply33.serial}
		return
	game.action(i)
	if i==0 and game.keeper==null:game.attack_held=true

func press(id:int,pos:Vector2):
	if game.page!=zone_page:return
	if game.page=="saga" and game.saga.plaza.grab(game.saga,id,pos):return
	if game.page=="trail_map" and (game.trail.court.grab(game.trail,id,pos) or game.trail.mines.grab(game.trail,id,pos)):return
	# Floating map markers can cross a fixed button as the camera moves.
	# Dispatch the top layer first, in the same order as it appears on screen.
	for key in ["kit_toggle","mastery3","mastery2","mastery1","mastery0","belt_use","bag_open","adventure_open"]:
		if zones.has(key) and zones[key].has_point(pos):
			if key=="kit_toggle":
				game.touchpad.begin(id)
				return
			if key.begins_with("mastery") and sight.begin(game,id,pos,int(key.right(1))):return
			game.command(key)
			return
	for cmd in zones:
		if zones[cmd].has_point(pos):
			if game.page=="create":
				if cmd!="name_input":game.sound.play("ui")
				creator.press(cmd)
			elif cmd=="quit":get_tree().quit()
			elif STORY_BACK.has(cmd):read_page(cmd)
			elif cmd=="back":read_page(STORY_BACK[game.page])
			elif cmd=="meet_marker":game.command("meet")
			else:game.command(cmd)
			return
	if game.wild.harvest.active():return
	if game.page=="" and game.wheel34.active(game):
		# During the rescue the left thumb is free to steer. A short tap
		# here must never target a foe behind the story overlay.
		if game.wheel34.stage==game.wheel34.RESCUE and not game.wheel34.leaving and touch and stick_id==-20 and pos.x<minf(size.x*.42,540.) and pos.y>size.y*.4:
			grab_stick(id,pos,false)
		return
	if game.page=="atlas" and game.wild.active:
		game.wild.atlas.tap(pos)
		return
	if game.page=="create":
		if creator.editing():return
		if creator.name_field.has_focus():creator.name_field.release_focus()
		if pos.x<size.x*.49:
			rotate_id=id
			rotate_start=pos.x
		return
	if game.page!="" or game.hp<=0 or game.hunts14.finished():return
	# Two neighbouring buttons can share a few pixels of generous touch padding
	# on the largest setting. Resolve by distance to the visible rim.
	if not ("walking34" in game and game.walking34) and not game.in_city and not game.wild.sail() and (not game.locals.active or game.locals.hostile()):
		var chosen:=-1
		var best:=10.
		for i in OFFSETS.size():
			if touch:
				var gap:=pos.distance_to(action_center(i))-action_radius(i)
				if gap<best:
					chosen=i
					best=gap
			elif skill_rect(i).grow_individual(4,4,4,22).has_point(pos):
				chosen=i
				break
		if chosen>=0:
			trigger(id,chosen,pos)
			return
	if not touch and Rect2(size.x*.5-230,size.y-108,460,108).has_point(pos):return
	if touch and stick_id==-20 and pos.x<minf(size.x*.42,540.) and pos.y>size.y*.4:
		grab_stick(id,pos,true)
		return
	game.tap(pos)

func grab_stick(id:int,pos:Vector2,allow_tap:bool):
	stick_id=id
	stick_tap_until=Time.get_ticks_msec()+330 if allow_tap else 0
	if game.in_city:game.town.stop()
	if game.locals.active:game.locals.stop()
	if game.wild.active:game.wild.stop_walk()
	stick_base=pos
	stick=Vector2.ZERO
	game.destination=null

func drag(id:int,pos:Vector2):
	if game.page=="saga" and game.saga.plaza.drag(id,pos):return
	if game.page=="trail_map" and (game.trail.court.drag(game.trail,id,pos) or game.trail.mines.drag(game.trail,id,pos)):return
	if game.page=="" and game.touchpad.pointer==id:
		game.touchpad.drag(self,id,pos)
		return
	if sight.pointer==id:
		sight.drag(game,pos)
		return
	if id==rotate_id and game.page=="create":
		game.turn_preview((pos.x-rotate_start)*.012)
		rotate_start=pos.x
	if stick_id==id:
		var axis:=pos-stick_base
		if axis.length_squared()>144.:stick_tap_until=0
		if axis.length()>96.:
			stick_base=pos-axis.normalized()*96.
		var magnitude:=clampf((axis.length()-9.)/78.,0.,1.)
		# A wider middle range for lining up with a door or a resource.
		if not game.wild.sail() and not game.stable.is_mounted():
			magnitude=game.motion.analog(axis.length())
		else:magnitude*=.64+.36*magnitude
		stick=axis.normalized()*magnitude
		game.move_dir=game.screen_dir(stick)
	elif gestures.has(id):
		var g=gestures[id]
		var offset:Vector2=pos-g.origin
		g.dir=game.screen_dir(offset.normalized()) if offset.length()>16. else Vector2.ZERO
		if g.repeat:auto_dir=g.dir

func lift(id:int,cancel:=false):
	if game.page=="saga" and game.saga.plaza.drop(game.saga,id,cancel):return
	if game.page=="trail_map" and (game.trail.court.drop(game.trail,id,cancel) or game.trail.mines.drop(game.trail,id,cancel)):return
	if game.page=="" and game.touchpad.pointer==id:
		game.touchpad.finish(self,id,cancel)
		return
	if sight.pointer==id:
		sight.finish(game,cancel)
		return
	if id==rotate_id:rotate_id=-20
	if id==stick_id:
		stick_id=-20
		stick=Vector2.ZERO
		game.move_dir=Vector2.ZERO
		if not cancel and game.page=="" and not ("walking34" in game and game.walking34) and stick_tap_until>Time.get_ticks_msec():game.assist.tap(stick_base,true)
		stick_tap_until=0
	if held.has(id):
		var skill:int=held[id]
		held.erase(id)
		if gestures.has(id):
			var g=gestures[id]
			gestures.erase(id)
			if not cancel and not g.repeat:game.action(skill,g.dir,g.parry)
		if skill==0:
			game.attack_held=false
			auto_dir=Vector2.ZERO

func aim_guide():
	if game.keeper!=null or game.hp<=0:return
	sight.paint(self)
	var origin:Vector2=game.xz(game.hero.position)
	var facing:Vector2=game.face
	var pos:Vector2=game.camera.unproject_position(game.floor_pos(origin+facing*.90,.10))
	var center:Vector2=game.camera.unproject_position(game.hero.position)
	var n:=center.direction_to(pos)
	var side:=n.orthogonal()
	draw_polyline(PackedVector2Array([pos+side*7.,pos+n*8.,pos-side*7.]),Color(HIGHLIGHT,.84),2.4,true)
	for id in gestures:
		var g=gestures[id]
		var echo:bool=held[id]==3
		var d:Vector2=game.look_dir(g.dir)
		var base:=origin
		var col:=BLUE if echo else HIGHLIGHT
		if echo:
			if game.legacy20.can_swap():continue
			var spot=game.echo_pos(d)
			if spot==null:continue
			base=spot
			var loop:=PackedVector2Array()
			for j in 31:
				loop.append(game.camera.unproject_position(game.floor_pos(base+.42*Vector2.from_angle(TAU*j/30.),.10)))
			draw_polyline(loop,Color(col,.87),2.5,true)
		if held[id]==5:
			var spot:Vector2=game.powder_target(d)
			var circ:=PackedVector2Array()
			for i in 49:
				circ.append(game.camera.unproject_position(game.floor_pos(spot+game.POWDER_RADIUS*Vector2.from_angle(TAU*i/48.),.13)))
			draw_colored_polygon(circ,Color("ffac4e39"))
			draw_polyline(circ,Color("ffd093"),2.8,true)
			draw_dashed_line(center,game.camera.unproject_position(game.floor_pos(spot,.13)),Color("ffdb9e"),2,12)
			continue
		var ranged:bool=game.build.job==1
		var reach:=6.8 if ranged else 1.85
		var a:Vector2=game.camera.unproject_position(game.floor_pos(base+d*.45,.10))
		var dest:Vector2=game.slide(base,d*reach,.03)
		if not game.clear_path(base,base+d*reach):
			var distance:=0.
			while distance<reach and game.clear_path(base,base+d*(distance+.08)):distance+=.08
			dest=base+d*distance
		var b:Vector2=game.camera.unproject_position(game.floor_pos(dest,.10))
		if a.distance_to(b)<4:continue
		draw_line(a,b,Color(INK,.55),5.,true)
		draw_line(a,b,Color(col,.9),1.9,true)
		var u:=a.direction_to(b)
		var v:=u.orthogonal()
		draw_colored_polygon(PackedVector2Array([b+u*8.,b-u*7.+v*5.,b-u*7.-v*5.]),col)


func words(s:String,at:Vector2,px:int,col:=IVORY,font:Font=BODY,align:=0.5):
	var w:=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	var pos:=(at+Vector2(-w*align,(font.get_ascent(px)-font.get_descent(px))*.5)).round()
	draw_string_outline(font,pos,s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,3,Color(.015,.008,.001,col.a*.64))
	draw_string(font,pos,s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,col)

func grad(box:Rect2,a:Color,b:Color,vertical:=false):
	var p:=box.position
	var q:=box.end
	var corners:=PackedVector2Array([p,Vector2(q.x,p.y),q,Vector2(p.x,q.y)])
	var colors:=PackedColorArray([a,a,b,b] if vertical else [a,b,b,a])
	draw_polygon(corners,colors)

func gem(p:Vector2,r:float,col:Color):
	draw_colored_polygon(PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r]),col)

func bevel(box:Rect2,c:float)->PackedVector2Array:
	var p:=box.position
	var q:=box.end
	return PackedVector2Array([p+Vector2(c,0),Vector2(q.x-c,p.y),Vector2(q.x,p.y+c),
		q-Vector2(0,c),q-Vector2(c,0),Vector2(p.x+c,q.y),Vector2(p.x,q.y-c),p+Vector2(0,c)])

func rim(box:Rect2,c:float,hi:Color,lo:Color):
	var corners:=bevel(box,c)
	for i in 8:
		draw_line(corners[i],corners[(i+1)%8],hi if i in [0,1,6,7] else lo,1.2,true)

func draw_leather(bg:Rect2,alpha:=.05):
	grad(bg,Color("181614"),Color("09090a"),true)
	draw_texture_rect(leather,bg,true,Color(.9,.73,.55,alpha))

func linework(p:Vector2,length:float):
	for side in [-1,1]:
		var end:=p+Vector2(side*length,0)
		var tail:=p+Vector2(side*17,0)
		draw_line(tail,end,Color(GOLD,.68),1.0,true)
		draw_line(tail+Vector2(0,4),tail+Vector2(side*length*.45,0),Color(BRASS,.84),1.0,true)
		gem(end,2.6,GOLD)
		gem(tail,3.4,BRASS)
	gem(p,9,BRASS)
	gem(p,7,INK)
	gem(p,4,HIGHLIGHT)

func button(cmd:String,s:String,center:Vector2,w:=354.0,primary:=false,h:=61.0):
	var b:=Rect2(center-Vector2(w,h)*.5,Vector2(w,h))
	zones[cmd]=b
	var hot:=b.has_point(hover) and not touch
	draw_colored_polygon(bevel(b.grow(4),10),Color(INK,.85))
	var fill:=b.grow(-3)
	var top:=Color("f1d097") if primary else Color("2c2621")
	var low:=Color("b98748") if primary else Color("131112")
	if hot:
		top=top.lightened(.13)
		low=low.lightened(.08)
	grad(fill,top,low,true)
	draw_texture_rect(leather,fill,true,Color(.41,.22,.11,.16 if primary else .1))
	rim(b,9,HIGHLIGHT if hot or primary else BRASS,BRASS if primary else Color("57432f"))
	rim(fill.grow(-3),4,BRASS if primary else Color(BRASS,.31),Color(IVORY,.48 if primary else .06))
	for side in [-1,1]:
		var p:=center+Vector2(side*(w*.5-25),0)
		if primary or hot:
			gem(p,6,Color("725337") if primary else GOLD)
			gem(p,3,HIGHLIGHT if primary else INK)
			draw_line(p-Vector2(side*9,0),p-Vector2(side*26,0),BRASS,1.0)
	if primary:
		var px:=31
		while px>18 and TITLE.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>w-83:px-=1
		var width:=TITLE.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
		var base:=(center+Vector2(-width*.5,(TITLE.get_ascent(px)-TITLE.get_descent(px))*.5-1)).round()
		draw_string(TITLE,base+Vector2.DOWN,s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,Color(IVORY,.56))
		draw_string(TITLE,base,s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,Color("281809"))
	else:
		var px:=22
		while px>15 and BODY.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>w-24:px-=1
		words(s,center,px,HIGHLIGHT if hot else IVORY)

func medallion(p:Vector2,r:float,icon:int,border:=GOLD):
	draw_circle(p+Vector2(0,3),r+6,Color(INK,.57),true,-1,true)
	draw_circle(p,r+3,INK,true,-1,true)
	var points:=PackedVector2Array()
	var uv:=PackedVector2Array()
	for n in range(48):
		var v:=Vector2.from_angle(TAU*n/48.0)
		points.append(p+v*r)
		uv.append(v*.49+Vector2(.5,.5))
	draw_polygon(points,PackedColorArray([Color.WHITE]),uv,ART[icon])
	draw_circle(p,r+1,border,false,2.5,true)
	draw_arc(p,r+5,-2.7,-.46,28,Color(IVORY,.7),1.4,true)

func menu_icon(cmd:String,p:Vector2):
	if cmd=="sound" and game.page=="" and game.touchpad.minimal:return
	zones[cmd]=Rect2(p-Vector2(35,35),Vector2(70,70))
	var hot:bool=zones[cmd].has_point(hover) and not touch
	var radius:=26 if touch else 21
	var box:=Rect2(p-Vector2.ONE*radius,Vector2.ONE*radius*2)
	draw_colored_polygon(bevel(box,7),Color(INK,.78))
	rim(box,7,HIGHLIGHT if hot else GOLD,BRASS)
	if cmd=="pause":
		for x in [-7,3]:draw_rect(Rect2(p+Vector2(x,-9),Vector2(4,18)),IVORY)
		if not touch:words("Esc",p+Vector2(0,34),14,IVORY)
	else:
		draw_rect(Rect2(p+Vector2(-13,-5),Vector2(8,10)),IVORY)
		draw_colored_polygon(PackedVector2Array([p+Vector2(-9,-4),p+Vector2(0,-11),p+Vector2(0,11),p+Vector2(-9,4)]),IVORY)
		if game.muted:
			for y in [-5,5]:draw_line(p+Vector2(5,y),p+Vector2(15,-y),IVORY,2.3,true)
		else:
			for r in [7,13]:draw_arc(p,r,-.81,.81,12,IVORY,2.3,true)

func read_page(page:String):
	# Return to the existing scene without spawning a new stage or saving.
	game.sound.play("ui")
	game.panel(page)

func story_link(cmd:String,s:String,p:Vector2):
	var half:=114 if cmd=="letter" else 88
	var box:=Rect2(p-Vector2(half,27),Vector2(half*2,54))
	zones[cmd]=box
	var hot:=box.has_point(hover) and not touch
	var tint:=HIGHLIGHT if hot else GOLD
	var text_w:=BODY.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x
	var at:=p-Vector2(text_w*.5+15,0)
	draw_colored_polygon(bevel(box.grow(-4),6),Color(INK,.82 if hot else .46))
	gem(at,11,tint)
	gem(at,9,INK)
	gem(at,5,BLUE)
	words(s,p+Vector2(17,0),21,tint)
	if hot:draw_line(p+Vector2(12-half,22),p+Vector2(half-12,22),BRASS,1.0)

func cover_art():
	if cover:
		var source:=cover.get_size()
		var region:=size/maxf(size.x/source.x,size.y/source.y)
		# Keep the subject on the right visible on narrower tablets.
		var start:=(source-region)*Vector2(.78,.38)
		draw_texture_rect_region(cover,Rect2(Vector2.ZERO,size),Rect2(start,region))
		draw_texture_rect(vignette,Rect2(Vector2.ZERO,size),false)

func title_screen():
	var x:=roundf(minf(size.x*.27,470.0))
	var y:=size.y*.5
	cover_art()
	grad(Rect2(0,0,x*2.55,size.y),Color(INK,.96),Color(INK,0))
	grad(Rect2(0,0,x*1.63,size.y),Color(INK,.65),Color(INK,0))
	grad(Rect2(0,size.y-168,size.x,168),Color(INK,0),Color(INK,.74),true)
	words("E M P T Y F O X S",Vector2(x,y-261),16,GOLD)
	linework(Vector2(x,y-225),123)
	words("ЭХО",Vector2(x,y-143),139,IVORY,TITLE)
	words("ДРУМИРА",Vector2(x,y-43),57,Color("e6c38e"),TITLE)
	linework(Vector2(x,y+10),218)
	words("Дороги памяти",Vector2(x,y+58),27,IVORY,TITLE)
	var action:="continue" if game.has_save else "new"
	button(action,"Продолжить" if game.has_save else "Начать игру",Vector2(x,y+154),352,true,64)
	if game.has_save:
		button("confirm",game.profiles.label(),Vector2(x,y+229),352,false,56)
		button("world_open","Открытый мир",Vector2(size.x-229,size.y-226),346,true,69)
		button("trail_map","Кампания",Vector2(size.x-229,size.y-88),346,false,65)
		words("Глав пройдено   ·   %d из 48"%game.trail.overall(),Vector2(size.x-229,size.y-151),24,IVORY,TITLE)
	else:button("profiles","Перенести героя",Vector2(size.x-229,size.y-88),346,false,65)
	var links_y:=y+(292 if game.has_save else 226)
	story_link("prologue","Пролог",Vector2(x,links_y))
	menu_icon("sound",Vector2(size.x-57,51))
	words("EmptyFoxs     ·     "+version_label,Vector2(34,size.y-28),15,Color(IVORY,.73),BODY,0.0)

func modal(page:String):
	var c:=size*.5
	var w:=1048 if page in ["perks","help","oath","lore","sheet"] else (910 if STORY_BACK.has(page) else 650)
	if page=="prologue":cover_art()
	draw_rect(Rect2(Vector2.ZERO,size),Color(INK,.65))
	var bg:=Rect2(c-Vector2(w*.5,290),Vector2(w,580))
	draw_colored_polygon(bevel(bg.grow(7),24),Color(INK,.93))
	draw_leather(bg)
	rim(bg,19,GOLD,BRASS)
	rim(bg.grow(-7),16,Color(BRASS,.54),Color(BRASS,.44))
	for corner in [bg.position,bg.end,Vector2(bg.position.x,bg.end.y),Vector2(bg.end.x,bg.position.y)]:
		var p:Vector2=corner+(c-corner).sign()*Vector2(18,18)
		gem(p,5,BRASS)
		gem(p,2,HIGHLIGHT)
	var titles={"pause":"Пауза","help":"Управление","confirm":"Новая игра","dead":"Поражение",
		"oath":"Отшельник","lore":"Шахтёрская азбука","sheet":"Персонаж",
		"victory":"Надсмотрщик пал","perks":"Выбери дар","prologue":"Лес у Ясного города","letter":"Один в ответ"}
	if page=="pause" and game.legacy20.enabled():
		words("Пауза",c+Vector2(-217,-210),38,IVORY,TITLE)
		button("legacy20","Наследие",c+Vector2(-26,-210),207,false,64)
		button("lands21","Земли",c+Vector2(188,-210),189,true,64)
	else:words(titles.get(page,"Пауза"),c+Vector2(0,-210),54,IVORY,TITLE)
	linework(c+Vector2(0,-157),199)
	match page:
		"prologue":
			words("Под корнями старой ели темнеет вход в пещеру.",c+Vector2(0,-111),24)
			words("У входа старик стоит на коленях, прижав ладонь к земле.",c+Vector2(0,-76),24)
			words("— Слышишь?",c+Vector2(0,-15),30,IVORY,TITLE)
			words("— Только ветер.",c+Vector2(0,24),31,HIGHLIGHT,TITLE)
			words("Он берёт меня за запястье и кладёт мою руку рядом со своей.",c+Vector2(0,83),23)
			words("Под пальцами вздрагивает корень.",c+Vector2(0,116),23)
			words("Два коротких удара. Пауза. И снова два.",c+Vector2(0,157),24,GOLD)
			button("back","Назад",c+Vector2(0,222),274,false,54)
		"letter":
			words("Отшельник пересчитал шахтёров. Все семеро.",c+Vector2(0,-111),24)
			words("И тут из-за завала донеслись два коротких удара.",c+Vector2(0,-76),24)
			words("— Кто там остался?",c+Vector2(0,-18),33,HIGHLIGHT,TITLE)
			words("Младший из шахтёров опустил глаза.",c+Vector2(0,23),23)
			words("— Гнолы. Их с нами в одну цепь ковали.",c+Vector2(0,63),30,IVORY,TITLE)
			words("Пока мы молчали, моя тень подняла камень.",c+Vector2(0,118),23)
			words("Один удар в ответ. «За вами идут».",c+Vector2(0,157),24,GOLD)
			button("back","Назад",c+Vector2(0,222),274,false,54)
		"oath":
			words("— Слышишь, "+game.build.hero_name+"? Два удара. Живы!",c+Vector2(0,-101),31,HIGHLIGHT,TITLE)
			words("Гнолы держат семерых шахтёров в пещерах под холмом.",c+Vector2(0,-46),25)
			words("На тропе гнолы-работники. У частокола стрелки.",c+Vector2(0,3),25)
			words("Одолей Надсмотрщика, а я выведу людей.",c+Vector2(0,40),25)
			words("Задание    ·    Один в ответ",c+Vector2(0,115),24,GOLD)
			button("lore","Что значит стук?",c+Vector2(-198,203),362,false,70)
			button("accept","Принять задание",c+Vector2(196,203),380,true,70)
		"lore":
			words("— Два удара значат «Здесь живые». Один в ответ — «За вами идут».",c+Vector2(0,-103),30,HIGHLIGHT,TITLE)
			words("— А ты ответил?",c+Vector2(0,-41),25)
			words("Старик разжимает кулак. На ладони лежит гладкий камешек.",c+Vector2(0,3),25)
			words("— Всё ждал, пока кто-нибудь согласится пойти.",c+Vector2(0,42),25)
			words("После серии атак призови Тень. Она повторит удары за последние 3 секунды.",c+Vector2(0,117),22,GOLD)
			button("oath","Вернуться",c+Vector2(0,209),335,true,65)
		"sheet":
			var b=game.build
			words(b.hero_name+"    ·    "+b.RACES[b.race]+"    ·    "+b.JOBS[b.job]+("    ·    "+game.legacy20.title() if game.legacy20.role>=0 else ""),c+Vector2(0,-111),27,HIGHLIGHT,TITLE)
			for i in 5:
				words(b.LABELS[i],c+Vector2(-408,-46+i*45),23,IVORY,BODY,0.0)
				words(str(b.stats[i]),c+Vector2(-144,-46+i*45),25,BLUE,BODY,1.0)
			words("Здоровье   %d / %d"%[ceili(game.hp),game.max_hp],c+Vector2(204,-45),22)
			words("Мана   %d / %d"%[floori(game.mana),game.max_mana],c+Vector2(204,0),22)
			words("Уровень %d   ·   %d опыта   ·   %d серебра"%[game.town.level(),game.town.data.xp,game.town.data.silver],c+Vector2(204,57),21,GOLD)
			words("%s +%d     Броня +%d     Зелья %d"%[game.town.weapon(),game.town.data.weapon,game.town.data.armor,game.potions],c+Vector2(204,99),20)
			words("Урон +%d%%    Защита +%d%%"%[roundi(game.weapon_bonus*100),roundi(game.armor_bonus*100)],c+Vector2(204,139),20,BLUE)
			button("pause","Назад",c+Vector2(-366,223),175,false,61)
			button("growth","Рост героя",c+Vector2(-145,223),228,false,61)
			button("gear_open","Снаряжение",c+Vector2(108,223),240,true,61)
			button("talents","Умения",c+Vector2(350,223),205,false,61)
			var points:int=game.wild.trade.free_points()
			if points>0:words("Свободные очки в трактире   ·   %d"%points,c+Vector2(-274,169),17,GOLD)
		"pause":
			words("%s  ·  %d FPS  ·  %s"%[game.renderer,game.play_fps,version_label],c+Vector2(-77,-123),17,BLUE)
			button("dub23","Озвучка",c+Vector2(181,-123),142,false,51)
			if game.trail.active:
				button("company23","Спутники",c+Vector2(-170,-61),150,false,64)
				button("resume","Дальше",c+Vector2(0,-61),164,true,67)
				button("notes23","Улики",c+Vector2(170,-61),150,false,64)
			else:button("resume","Продолжить",c+Vector2(0,-61),492,true,67)
			button("sound","Звук   "+("выкл." if game.muted else "вкл."),c+Vector2(-128,14),236,false,60)
			button("growth","Рост героя",c+Vector2(128,14),236,false,60)
			button("settings16","Экран и управление",c+Vector2(-128,84),236,false,60)
			button("zoom","Вид · "+game.display16.VIEWS[game.zoom_mode],c+Vector2(128,84),236,false,60)
			button("sheet","Персонаж",c+Vector2(-128,154),236,false,60)
			button("help","Как играть",c+Vector2(128,154),236,false,60)
			button("journal" if game.in_city else "home","План города" if game.in_city else ("Отступить" if game.siege.active else ("К месту старта" if game.hunts14.active or game.expedition.active else ("К выходу" if game.trail.active else "В город"))),c+Vector2(-128,224),236,false,60)
			button("title","В главное меню",c+Vector2(128,224),236,false,60)
		"help":
			var rows=[
				"Веди стиком. Коснись врага для захвата, ещё раз для отмены." if touch else "WASD или стрелки. Щелчком выбери врага или повернись.",
				"По стику или взгляду. Чары за 8 маны, без маны — искра." if game.build.job==1 else "Бей в сторону наклона стика или туда, куда смотришь.",
				"Парируй спереди. Сразу бей по метке — "+game.reply33.HELP[game.build.job]+".",
				"Перекат в момент удара усилит ответный удар на 50%.",
				"Повторяет удары за %d с. Тактика в меню «Наследие»."%int(game.legacy20.memory()),
				"Зелье восстанавливает до 74 единиц здоровья.",
				"Укажи цель. Через полсекунды ударит по площади."]
			for i in range(rows.size()):
				var p:=c+Vector2(-460,-116+41*i)
				if i==6:medallion(p,19,8)
				elif i>0:medallion(p,19,attack_icon() if i==1 else i-1)
				var key:String="Движение" if i==0 else (SKILLS[i-1] if touch else SHORTCUTS[i-1])
				if i==1:key=["Меч","Посох","Рапира"][game.build.job]
				if i==4 and touch:key="Тень"
				if i==6:key="Порох"
				words(key,p+Vector2(38,0),19,GOLD,BODY,0.0)
				words(rows[i],p+Vector2(197,0),20,IVORY,BODY,0.0)
			words("Тяни от боевой кнопки для прицела. Возврат к точке касания отменяет умение.",c+Vector2(0,163),18,GOLD)
			words("Коснись названия набора для смены. Удерживай для настройки четырёх умений." if touch else "Умения 1–4    ·    Зелье на поясе 5    ·    Смена набора Z",c+Vector2(0,186),17,IVORY)
			button("pause","Назад",c+Vector2(0,227))
		"perks":
			var descriptions=[["Урон атак","+24%"],["Полный урон Тени","Раз в 8 секунд"],["Каждое попадание","+4,5 здоровья"]]
			for i in range(3):
				var p:=c+Vector2((i-1)*320,0)
				medallion(p+Vector2(0,-47),66,[0,3,4][i])
				words(descriptions[i][0],p+Vector2(0,73),23)
				words(descriptions[i][1],p+Vector2(0,108),23,BLUE)
				var cmd:="gift"+str(i)
				button(cmd,game.OPTIONS[i],p+Vector2(0,199),271,true)
				zones[cmd]=Rect2(p-Vector2(145,131),Vector2(290,365))
		"confirm","dead","victory":
			var msg:="Новый герой заменит сохранение при входе в мир."
			var btn:="Создать героя"
			if page=="dead":
				msg="Возвращение в бой с полным здоровьем"
				btn="Повторить бой"
			elif page=="victory":
				msg="Семеро спасены. Но стук не стих."
				btn="В Ясный город"
			if page=="victory":
				medallion(c+Vector2(0,-91),39,3)
				words(msg,c+Vector2(0,-12),22,GOLD)
				story_link("letter","Эпилог",c+Vector2(0,42))
			else:
				medallion(c+Vector2(0,-67),53,5 if page=="dead" else 3)
				words(msg,c+Vector2(0,32),20,GOLD)
			button("retry" if page=="dead" else ("home" if page=="victory" else "new"),btn,c+Vector2(0,120),360,true)
			button("home" if page=="dead" else "title","Отмена" if page=="confirm" else (("К выходу" if game.trail.active else "В город") if page=="dead" else "В главное меню"),c+Vector2(0,200))


func bar(p:Vector2,w:float,ratio:float):
	var track:=Rect2(p,Vector2(w,14))
	draw_rect(track.grow(4),Color(INK,.97))
	draw_rect(track.grow(2),Color("49261c"))
	draw_rect(track,Color("1c1010"))
	draw_line(p-Vector2(3,2),p+Vector2(w+3,-2),GOLD,1.2)
	draw_line(p+Vector2(-3,16),p+Vector2(w+3,16),BRASS,1.2)
	if ratio>0:
		var extent:=w*ratio
		grad(Rect2(p,Vector2(extent,14)),Color("de3c26"),Color("790621"),true)
		draw_line(p+Vector2(0,1),p+Vector2(extent,1),Color("f6875c"),1.3)
		draw_line(p+Vector2(extent-1,1),p+Vector2(extent-1,13),Color("f4bc7d"),1.3)
	for i in range(1,4):
		var tick:=p+Vector2(w*i*.25,0)
		draw_line(tick,tick+Vector2(0,3),Color(INK,.8),1.0)
		draw_line(tick+Vector2(0,11),tick+Vector2(0,14),Color(INK,.8),1.0)
	for x in [-4,w+4]:
		gem(p+Vector2(x,7),9,BRASS)
		gem(p+Vector2(x,7),6,INK)
		gem(p+Vector2(x,7),3,GOLD)

func skill_rect(i:int)->Rect2:
	return Rect2(roundf(size.x*.5)+(i-2.5)*72-30,size.y-94,60,60)

func desktop_skills():
	var c:=Vector2(roundf(size.x*.5),size.y-61)
	var bg:=Rect2(c-Vector2(226,45),Vector2(452,98))
	draw_colored_polygon(bevel(bg.grow(4),12),Color(INK,.62))
	draw_leather(bg,.11)
	rim(bg,10,GOLD,BRASS)
	rim(bg.grow(-4),8,Color(BRASS,.58),Color(BRASS,.37))
	for side in [-1,1]:
		var at:=c+Vector2(side*226,0)
		gem(at,10,BRASS)
		gem(at,8,INK)
		gem(at,4,HIGHLIGHT)
		if side==1:continue
		draw_line(at+Vector2(side*11,0),at+Vector2(side*56,0),Color(GOLD,.7),1.0)
		draw_line(at+Vector2(side*11,3),at+Vector2(side*44,0),Color(BRASS,.9),1.0,true)
		gem(at+Vector2(side*59,0),3,BRASS)
	for i in KEYMAP.size():
		var slot:=skill_rect(i)
		var p:=slot.get_center()
		var hot:=slot.grow_individual(4,4,4,22).has_point(hover)
		var pressed:=held.values().has(i)
		var cd:float=game.powder_cd if i==5 else game.cooldown[i]
		var swap:bool=i==3 and game.legacy20.can_swap()
		var unavailable:bool=not swap and (cd>0 or (i==4 and game.potions==0))
		var edge:=HIGHLIGHT if hot or pressed else Color("ad8650")
		draw_colored_polygon(bevel(slot.grow(3),6),Color("050505"))
		draw_texture_rect(ART[attack_icon() if i==0 else (8 if i==5 else i)],slot.grow(-4 if pressed else -1),false)
		rim(slot.grow(2),6,edge,Color("604222"))
		rim(slot,5,Color("4f3723"),edge)
		if i==0 and game.reply33.ready(game):
			rim(slot.grow(4),7,game.reply33.TINT[game.build.job],HIGHLIGHT)
		if unavailable:
			var duration:float=[1,.83,1.04,8 if game.gift==1 else 12,1.6,game.POWDER_DELAY][i]
			var t:=clampf(cd/duration,0,1) if cd>0 else 1.0
			draw_rect(Rect2(slot.position+Vector2.DOWN*slot.size.y*(1.0-t),Vector2(slot.size.x,slot.size.y*t)),Color(INK,.79))
			if cd>0:words("%.1f"%cd if cd<2 else str(ceili(cd)),p,21,IVORY)
		if i==4:
			var tag:=p+Vector2(19,-18)
			draw_circle(tag,11,Color(INK,.94),true,-1,true)
			words(str(game.potions),tag,16,GOLD)
		var key:String=SHORTCUTS[i]+(" · Обмен" if swap else "")
		if i==0 and game.reply33.ready(game):key="Ответ"
		if i==5 and not game.powder_mark.is_empty():
			var queued:bool=game.powder_mark.has("next_dir")
			key+=" · Ждёт" if queued else " · Летит"
			var progress:float=clampf(game.powder_mark.time/game.POWDER_FLIGHT,0.,1.)
			draw_rect(Rect2(slot.position+Vector2(0,55),Vector2(slot.size.x*progress,4)),BLUE if queued else GOLD)
		words(key,p+Vector2(0,41),14 if i==5 else 15,HIGHLIGHT if pressed or hot else IVORY)
		if hot:
			var tooltip:=Rect2(p-Vector2(95,86),Vector2(190,38))
			draw_colored_polygon(bevel(tooltip,6),Color(INK,.93))
			rim(tooltip,6,BRASS,BRASS)
			words(["Удар мечом","Удар посохом","Удар клинком"][game.build.job] if i==0 else SKILLS[i],tooltip.get_center(),18,IVORY)

func attack_icon()->int:
	return [0,6,7][game.build.job]

func action_center(i:int)->Vector2:
	return size-OFFSETS[i]-game.touchpad.offset()

func action_radius(i:int)->float:
	return RADII[i]*game.touchpad.scale

# Use the same clearance for edge markers and button transparency on every device.
func obscures(body:Vector2,i:int)->bool:
	return body.distance_squared_to(action_center(i))<pow(action_radius(i)+32.,2.)

func over_enemy(i:int)->bool:
	for f in game.foes:
		if f.dead or f.get("veiled",false):continue
		var point:Vector3=f.node.position+Vector3.UP*.95
		if not game.camera.is_position_behind(point) and obscures(game.camera.unproject_position(point),i):return true
	return false

func controls(stick_only:=false):
	if game.counter_time>0.:
		var v:=Vector2(size.x*.5,size.y-169)
		draw_arc(v,19.,-PI/2.,TAU*game.counter_time/2.2-PI/2.,34,BLUE,3.,true)
		words("+50",v,15,BLUE)
	if not touch:
		if not game.in_city and not game.wild.sail() and (not game.locals.active or game.locals.hostile()):desktop_skills()
		return
	var p:=Vector2(159,size.y-157) if stick_id==-20 else stick_base
	if stick_id!=-20 or not game.touchpad.minimal:
		draw_circle(p,99,Color(INK,.29),true,-1,true)
		draw_circle(p,94,Color(IVORY,.46),false,2,true)
		for n in range(4):gem(p+Vector2.from_angle(n*PI*.5)*94,5,Color(IVORY,.76))
		if stick_id!=-20 and not game.wild.sail() and not game.stable.is_mounted():
			var run:bool=stick.length()>.45
			var edge:Color=GOLD if run else Color("8bddcf")
			draw_arc(p,86.,-PI*.5,-PI*.5+TAU*stick.length(),52,edge,4.,true)
			if not game.touchpad.minimal and stick.length()>.04 and p.y>138.:
				words("Крадёшься" if game.hero.sneaking else ("Бег" if run else "Шаг"),p+Vector2(0,-118),19,edge,BODY)
		var knob:=p+stick*69
		draw_circle(knob,39,Color(INK,.58),true,-1,true)
		draw_circle(knob,38,Color(GOLD,.9),false,2,true)
		gem(knob,10,Color(IVORY,.78))
		gem(knob,6,INK)
	if stick_only or game.in_city or game.wild.sail() or (game.locals.active and not game.locals.hostile()):return
	for i in OFFSETS.size():
		p=action_center(i)
		var r:float=action_radius(i)
		if held.values().has(i):r-=3
		var t:float=game.powder_cd if i==5 else game.cooldown[i]
		var airborne:bool=i==5 and not game.powder_mark.is_empty()
		var queued:bool=airborne and game.powder_mark.has("next_dir")
		var swap:bool=i==3 and game.legacy20.can_swap()
		var ready:bool=swap or (t<=0 and not (i==4 and game.potions==0) and not (i==3 and game.history.is_empty()))
		if over_enemy(i):
			# Keep the touch hitbox and cooldown feedback, reveal the enemy behind the icon.
			var region:=Rect2(p-Vector2.ONE*r,Vector2.ONE*(2*r))
			var icon:int=attack_icon() if i==0 else (8 if i==5 else i)
			draw_texture_rect(ART[icon],region,false,Color(1,1,1,.13))
			draw_circle(p,r+2,Color(INK,.64),false,4.,true)
			draw_circle(p,r,Color(HIGHLIGHT if ready else BLUE,.84),false,1.8,true)
			var tag:=p+Vector2(0,r-4)
			var mark:String=["Удар","Блок","Шаг","Тень","Зелье","Порох"][i]
			if i==0:mark=["Меч","Посох","Рапира"][game.build.job]
			if i==4:mark=str(game.potions)+" шт."
			if t>0:mark="Обмен" if swap else "%.1f"%t
			if airborne:mark="Ждёт" if queued else "Летит"
			draw_colored_polygon(bevel(Rect2(tag-Vector2(32,12),Vector2(64,24)),5),Color(INK,.77))
			words(mark,tag,16,IVORY)
			continue
		if i==5:
			medallion(p,r,8,Color("ed9b47"))
			var caption:="В очереди" if queued else ("В полёте" if airborne else "Порох")
			if airborne or not game.touchpad.minimal:
				var tag:=p+Vector2(0,r+2.)
				draw_colored_polygon(bevel(Rect2(tag-Vector2(42,11),Vector2(84,22)),5),Color("071316e6"))
				words(caption,tag,15,GOLD if airborne else IVORY)
		else:medallion(p,r,attack_icon() if i==0 else i,(game.legacy20.color() if i==3 else GOLD) if ready else Color("576272"))
		if swap:
			draw_circle(p,r+2,Color("dcacff"),false,3.,true)
			words("Обмен",p+Vector2(0,r-4),17,IVORY)
		if not ready:
			draw_circle(p,r,Color(INK,.75),true,-1,true)
			if t>0:
				var duration:float=[1,.83,1.04,8 if game.gift==1 else 12,1.6,game.POWDER_DELAY][i]
				draw_arc(p,r,-PI*.5,-PI*.5+TAU*(1-t/duration),42,BLUE,3.6,true)
				words("%.1f"%t if t<2 else str(ceili(t)),p,25)
		if airborne:
			var flight:float=clampf(game.powder_mark.time/game.POWDER_FLIGHT,0.,1.)
			draw_arc(p,r+3,-PI*.5,-PI*.5+TAU*flight,36,HIGHLIGHT if queued else GOLD,3.,true)
		if i==0 and game.reply33.ready(game):
			var color:Color=game.reply33.TINT[game.build.job]
			draw_circle(p,r+4.,color,false,3.,true)
			var tag:=p+Vector2(0,r-4)
			draw_colored_polygon(bevel(Rect2(tag-Vector2(34,12),Vector2(68,24)),5),Color(INK,.94))
			words("Ответ",tag,17,color)
		elif i==0 and game.build.job==1 and game.mana>=game.SPELL_COST:
			draw_arc(p,r+5,0,TAU,50,Color("c699ff"),3.2,true)
			gem(p+Vector2(0,-r),8,Color("b99dfb"))
		if i==4:
			var tag:=p+Vector2(-30,-26)
			draw_circle(tag,16,INK)
			words(str(game.potions),tag,20)


func battle():
	aim_guide()
	if game.red>0:draw_rect(Rect2(Vector2.ZERO,size),Color(.8,0,0,minf(game.red,.23)))
	grad(Rect2(0,0,size.x,148),Color(INK,.77),Color(INK,0),true)
	grad(Rect2(0,size.y-138,size.x,138),Color(INK,0),Color(INK,.36),true)
	bar(Vector2(90,62),222,clampf(game.hp/game.max_hp,0,1))
	medallion(Vector2(60,61),35,5,BRASS)
	var hero_name:String=game.build.hero_name
	var name_px:=mini(25,floori(3100.0/maxf(1,TITLE.get_string_size(hero_name,HORIZONTAL_ALIGNMENT_LEFT,-1,25).x)))
	words(hero_name,Vector2(99,38),name_px,IVORY,TITLE,0.0)
	words("%d / %d"%[ceili(maxf(game.hp,0)),game.max_hp],Vector2(316,40),16,IVORY,BODY,1.0)
	var y:=114
	if game.tempo.stamina<99.9:
		var meter:=Rect2(91,117,138,5)
		draw_rect(meter,Color("44514e"))
		meter.size.x*=game.tempo.stamina/game.tempo.CAPACITY
		draw_rect(meter,Color("aad7a5"))
		y+=17
	if game.build.job==1 or game.paths.equipped(0):
		draw_rect(Rect2(91,83,220,10),Color("181726"))
		grad(Rect2(91,83,220*game.mana/game.max_mana,10),Color("5279c4"),Color("91dfff"))
		words(str(floori(game.mana)),Vector2(326,87),15,BLUE,BODY,0.0)
		y+=16
	game.tracker.xp(self,Vector2(91,102),220.)
	var quest:bool=game.keeper!=null
	if game.page=="" and game.has_method("draw_bridge34"):
		words(game.crossing_label,Vector2(94,y),17,GOLD,BODY,0.)
	elif game.trail.active:game.trail.draw_task(self,y)
	else:words("Встреча с отшельником" if quest else "Этап %d    ·    %s"%[game.stage+1,game.NAMES[game.stage]],Vector2(94,y),17,GOLD,BODY,0.0)
	if not quest:
		var line:=Rect2(90,y+14,154,32)
		draw_colored_polygon(bevel(line,7),Color(INK,.78))
		words("Мирный путь" if game.trail.active and game.foes.is_empty() else "Враги    %d / %d"%[game.alive_count(),game.foes.size()],line.get_center(),18,IVORY)
		words("Ур. %d"%game.town.level(),line.get_center()+Vector2(114,0),17,BLUE)
	if quest:
		var pin:Vector2=game.camera.unproject_position(game.keeper.position+Vector3.UP*2.39)
		if Rect2(Vector2(100,117),size-Vector2(200,240)).has_point(pin):
			gem(pin,24,BRASS)
			gem(pin,21,INK)
			words("!",pin,27,HIGHLIGHT)
			zones["meet_marker"]=Rect2(pin-Vector2(49,42),Vector2(98,172))
		button("meet","К отшельнику",Vector2(size.x*.5,size.y-86),308,true,68)
	if game.stage==3 and game.foes.size()>0:
		var boss=game.foes[0]
		words("Надсмотрщик",Vector2(size.x*.5,35),32,IVORY,TITLE)
		bar(Vector2(size.x*.5-202,62),404,clampf(float(boss.hp)/boss.maximum,0,1))
	menu_icon("pause",Vector2(size.x-57,51))
	menu_icon("sound",Vector2(size.x-130,51))
	if game.trail.active:game.trail.company.Aid.draw(self,game.trail.company)
	if game.notice_time>0:
		var p:=Vector2(size.x*.5,120 if game.stage==3 else 53)
		var px:=21 if touch else 19
		if game.stage!=3 and BODY.get_string_size(game.notice,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>size.x-752:p.y=141
		if game.trail.active:
			p.y=139
			p.x+=66.
			while px>16 and BODY.get_string_size(game.notice,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>size.x-691:px-=1
			if BODY.get_string_size(game.notice,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>size.x-691:
				var lines=game.wild.atlas
				var block:=Rect2(374,102,size.x-605,72)
				draw_colored_polygon(bevel(block,12),Color(INK,.78))
				lines._two_lines(self,game.notice,block.get_center(),block.size.x-24.,17,IVORY)
				controls()
				return
		var w:=BODY.get_string_size(game.notice,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
		var opacity:=clampf(game.notice_time*3.5,0,1)
		var banner:=Rect2(p-Vector2(w*.5+23,20),Vector2(w+46,40))
		draw_colored_polygon(bevel(banner,12),Color(INK,.68*opacity))
		for side in [-1,1]:gem(p+Vector2(side*(w*.5+19),0),3,Color(GOLD,opacity))
		words(game.notice,p,px,Color(IVORY,opacity))
	controls()
	for sig in foe_signals():
		var p:Vector2=sig.point
		var d:Vector2=sig.axis
		var side:=d.orthogonal()
		var hue:=Color("ffc985") if sig.archer else Color("ff8c6d")
		draw_circle(p,24,Color(INK,.91),true,-1,true)
		draw_circle(p,22,hue,false,1.6,true)
		var tip:=p+d*40.
		draw_colored_polygon(PackedVector2Array([tip,p+d*23.+side*11.,p+d*23.-side*11.]),INK)
		draw_colored_polygon(PackedVector2Array([tip-d*3.,p+d*25.+side*7.,p+d*25.-side*7.]),hue)
		words(str(sig.metres)+" м",p,15,IVORY)

func in_play_area(p:Vector2)->bool:
	if not Rect2(Vector2.ZERO,size).grow(-33.).has_point(p):return false
	if p.y<169. and p.x<351.:return false
	if p.y<110. and p.x>size.x-205.:return false
	if game.trail.active and p.y<300. and p.x<380.:return false
	if game.trail.active and p.y<100. and game.trail.company.Aid.covers(self,game.trail.company,p):return false
	if p.y<94. and (game.notice_time>0 or game.stage==3) and absf(p.x-size.x*.5)<296.:return false
	if touch:
		var pad:=Vector2(159,size.y-157) if stick_id==-20 else stick_base
		if p.distance_to(pad)<121.:return false
		for i in OFFSETS.size():
			if obscures(p,i):return false
		if p.y>size.y-460. and p.x>size.x-477. and game.paths.selected>=0:
			for i in 4:
				if game.paths.equipped(i) and p.distance_squared_to(game.touchpad.skill(self,i))<72.*72.:return false
	elif p.y>size.y-135 and absf(p.x-size.x*.5)<285.:return false
	return true

# Project each live body separately. Re-use the same screen bounds at every
# aspect ratio and fan out nearly collinear bearings rather than hiding one.
func foe_signals()->Array:
	var marks:=[]
	var cam:Camera3D=game.camera
	var here:Vector3=game.hero.position+Vector3.UP*.95
	var center:=size*.5
	for f in game.foes:
		if f.dead or f.get("veiled",false):continue
		var body:Vector3=f.node.position+Vector3.UP*.95
		if not cam.is_position_behind(body) and in_play_area(cam.unproject_position(body)):continue
		var rel:=cam.global_transform.basis.inverse()*(body-here)
		var axis:=Vector2(rel.x,-rel.y).normalized()
		if axis.is_zero_approx():axis=Vector2.UP
		var edge_x:=center.x-62.
		var edge_y:=center.y-(143. if axis.y<0 else 78.)
		var depth:=minf(edge_x/maxf(.001,absf(axis.x)),edge_y/maxf(.001,absf(axis.y)))
		var p:=center+axis*depth
		if game.trail.active and p.x<390. and p.y<309.:p.y=311.
		elif p.y<201. and p.x<364.:p.y=206.
		if p.y>size.y-515.:
			if touch:p.x=clampf(p.x,310. if p.y>size.y-404. else 62.,size.x-473.)
			elif p.y>size.y-258.:p.x=minf(p.x,size.x-461.)
			if not touch and absf(p.x-center.x)<323.:p.y=minf(p.y,size.y-176.)
		# Reserve independent 78-pixel slots even for a group in single file.
		if game.trail.active and game.notice_time>0 and p.y<175. and absf(p.x-center.x)<319.:p.y=196.
		var anchor:=p
		for n in range(9):
			var conflict:=false
			for old in marks:
				if p.distance_squared_to(old.point)<77.*77.:
					conflict=true
					break
			if not conflict:break
			var step:float=80.*ceilf((n+1)*.5)*(1 if n%2==0 else -1)
			p=anchor+Vector2(step,0)
			if p.x<59. or p.x>size.x-59. or (p.y>size.y-404. and p.x<303.) or (p.x>size.x-465. and p.y>size.y-(515. if touch else 258.)) or (game.trail.active and p.x<380. and p.y<309.):
				p=anchor+Vector2(0,absf(step)*(-1 if anchor.y>center.y else 1))
		marks.append({"id":f.node.get_instance_id(),"point":p,"axis":axis,
			"metres":ceili(here.distance_to(body)),"archer":f.kind=="archer"})
	return marks

func _draw():
	draw_texture_rect(vignette,Rect2(Vector2.ZERO,size),false)
	zones.clear()
	zone_page=game.page
	if size.x<size.y:
		draw_rect(Rect2(Vector2.ZERO,size),Color(INK,.79))
		medallion(size*.5-Vector2(0,163),93,5)
		words("Поверни экран",size*.5+Vector2(0,49),90,IVORY,TITLE)
		words("Для игры нужен горизонтальный режим",size*.5+Vector2(0,155),41,GOLD)
	elif game.page=="bridge34":game.draw_bridge34(self)
	elif game.page=="" and "walking34" in game and game.walking34:game.draw_walk34(self)
	elif game.page=="touch16":game.touchpad.draw(self)
	elif game.arena14.active or game.page=="arena14":game.arena14.draw(self)
	elif game.page=="legends14":game.legends14.paint(self)
	elif game.page=="lands21":game.lands21.draw(self)
	elif game.legacy20.handles(game.page):game.legacy20.draw(self)
	elif game.heirs.handles(game.page):game.heirs.render(self)
	elif game.page=="watch19":game.watch.draw(self)
	elif game.page=="tracker":game.tracker.draw(self)
	elif game.page=="settings16":game.display16.draw(game,self)
	elif game.page=="growth":game.town.draw_growth(self)
	elif game.page=="atlas15":game.atlas15.draw(self)
	elif game.page.begins_with("exp15"):game.expedition.draw(self)
	elif game.page.begins_with("ret15"):game.retinue.draw(self)
	elif game.page.begins_with("realm15"):game.realm.draw(self)
	elif game.page.begins_with("rel15"):game.relics.draw(self)
	elif game.page.begins_with("elem15"):game.elements.draw(self)
	elif game.page=="" and game.expedition.active:
		game.assist.draw(self)
		game.expedition.hud(self)
		game.impact.hud(self)
		game.action19.hud(self)
		return
	elif game.page=="vein14":game.markets14.draw(self)
	elif game.page=="" and game.hunts14.active:game.hunts14.hud(self)
	elif game.page=="create":creator.paint()
	elif game.page=="title":title_screen()
	elif game.page=="folio":game.folio.paint(self)
	elif game.page=="region_book":game.region_book.draw(self)
	elif game.page in ["adventure","keep","justice"]:game.domain.draw(self)
	elif game.page=="dangers":game.dangers.draw(self)
	elif game.page=="frontier":game.frontier.draw(self)
	elif game.page=="profiles":game.profiles.draw(self)
	elif game.page=="residents":game.residents.draw(self)
	elif game.page=="bag":game.bag.draw(self)
	elif game.page=="crafting":game.crafting.draw(self)
	elif game.page=="saga":game.saga.draw(self)
	elif game.page=="politics":game.politics.draw(self)
	elif game.page=="castbook":game.castbook.draw(self)
	elif game.page=="life":game.life.draw(self)
	elif game.page=="stable":game.stable.draw(self)
	elif game.page=="district":game.locals.draw(self)
	elif game.page=="" and game.locals.active:
		aim_guide()
		if game.red>0:draw_rect(Rect2(Vector2.ZERO,size),Color(.8,0,0,minf(game.red,.23)))
		if game.siege.active:game.siege.hud(self)
		else:game.locals.hud(self)
		controls()
	elif game.page=="talents":game.paths.draw(self)
	elif game.page=="workshop":game.gear.draw(self)
	elif game.page=="wander28":game.wild.wander.draw(self)
	elif game.page=="caravan":game.wild.trade.draw(self)
	elif game.page=="tale":game.wild.tales.draw(self)
	elif game.page=="atlas" and game.wild.active:game.wild.atlas.draw(self)
	elif game.page=="" and game.wild.active and game.wild.harvest.active():
		game.wild.atlas._stats(self,game.wild.region(game.wild.pos()))
		zones.clear()
		menu_icon("pause",Vector2(size.x-57,51))
		game.wild.harvest.draw(self)
		return
	elif game.page=="" and game.wild.active:
		aim_guide()
		if game.red>0:draw_rect(Rect2(Vector2.ZERO,size),Color(.8,0,0,minf(game.red,.23)))
		game.wild.marker_overlay(self)
		game.wild.atlas.hud(self)
		game.markets14.hud(self)
		game.locals.shortcuts(self)
		menu_icon("pause",Vector2(size.x-57,51))
		menu_icon("sound",Vector2(size.x-130,51))
		controls()
	elif game.page.begins_with("trail_"):game.trail.draw(self)
	elif game.page in ["talk","journal","atlas"]:town_ui.overlay()
	elif game.page=="" and game.in_city:
		town_ui.street()
		game.locals.shortcuts(self)
	elif game.page=="" and game.wheel34.active(game):
		menu_icon("pause",Vector2(size.x-57,51))
		menu_icon("sound",Vector2(size.x-130,51))
		game.wheel34.draw(game,self)
		return
	elif game.page=="":
		battle()
		game.wheel34.draw(game,self)
	else:modal(game.page)
	if size.x>=size.y and game.page=="" and game.hp>0 and game.has_save and not game.arena14.active:
		game.assist.draw(self)
		game.domain.shortcut(self)
		game.bag.ui.shortcut(self)
		game.bag.ui.slots(self)
		game.impact.hud(self)
		if not game.hunts14.active:
			if game.siege.active:game.expedition.hud(self)
			game.realm.hud(self)
			game.elements.hud(self)
			game.relics.hud(self)
			game.retinue.hud(self)
			game.watch.hud(self)
			game.action19.hud(self)
