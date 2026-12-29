extends Control

const FONT = preload("res://inter.ttf")
const INK := Color("100f11")
const BRASS := Color("d3ae72")
const PEARL := Color("f4e6ca")
const SPIRIT := Color("9ccbc9")
const COPPER := Color("ec9055")

# A floor-bound burn, evaluated in metres so the feather doesn't grow on a boss attack.
# The leading edge reaches the actual hit boundary on the animation's contact frame.
const BRAND := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;
uniform sampler2D grain : repeat_enable, filter_linear;
uniform vec2 origin;
uniform vec2 aim;
uniform float reach;
uniform float progress;
uniform int style;
uniform bool expedition;
uniform bool open_world;
uniform vec3 tint;
varying vec2 stone;
void vertex(){
	stone = (MODEL_MATRIX * vec4(VERTEX,1.0)).xz;
}
void fragment(){
	vec2 v = stone - origin;
	float radius = length(v);
	float along = dot(aim,v);
	float r = reach - radius;
	float t = progress;
	float p = smoothstep(0.0, 0.15, t);
	float rim = r;
	float wave = radius - reach * t;
	float border = abs(stone.y)<6.0 ? 3.24 : (stone.y>0.0 ? 8.95 : 10.95);
	float bank = (1.0-smoothstep(border-.10,border,abs(stone.x))) *
		smoothstep(-24.0,-23.8,stone.y) * (1.0-smoothstep(19.8,20.0,stone.y));
	if(expedition) bank=(1.0-smoothstep(14.98,15.2,abs(stone.x)))*(1.0-smoothstep(18.98,19.2,abs(stone.y)));
	if(open_world) bank=1.0;
	if(style==0){
		rim = min(r,along-0.380925*radius);
	} else if(style==2){
		rim = 0.036-abs(v.x*aim.y-v.y*aim.x);
		wave = along-reach*t;
		bank *= smoothstep(.2,.55,along)*(1.0-smoothstep(reach-.65,reach,along));
	}
	float veins = texture(grain,stone*.12).r;
	float fleck = texture(grain,stone*.45 + vec2(0.0,t*.09)).r;
	float noise = 0.63*veins + 0.37*fleck;
	float ash = smoothstep(.33,.72,noise);
	float edge = abs(rim+.065*(fleck-.5));
	float fire = 1.0-smoothstep(.008,.048,edge);
	float heat = (1.0-smoothstep(.015,.32,edge))*(.24+.76*ash);
	float surge = (1.0-smoothstep(.01,.28,abs(wave+.17*(noise-.5)))) * smoothstep(-.05,.12,rim);
	float body = smoothstep(-.03,.13,rim)*(.09+.15*ash+.06*t);
	float flare = (.18+.82*t*t)*surge;
	float alpha = body + .43*heat + .53*fire + .39*flare;
	float light = .18*heat + fire*(.39+.25*t+.2*ash) + .45*flare;
	vec3 rgb = mix(vec3(.46,.075,.027),tint,clamp(light*1.5+.17*ash,0.,1.));
	if(style==2){
		alpha = (.27*heat+.40*fire+.32*(1.0-smoothstep(.025,.055,edge)))*
			(.65+.35*t)+.48*(1.-smoothstep(.0,.6,abs(wave)))*heat;
		light += .47*(1.-smoothstep(.0,.6,abs(wave)))*heat;
	} else if(style==3){
		float arc = 1.-smoothstep(.006,.018+fwidth(radius),abs(rim));
		alpha = (.84*arc+.18*fire+.105*heat)*(.84+.16*ash)*(1.-t*t);
		rgb = tint;
		p=1.;
	}
	rgb = mix(rgb,vec3(1.,.91,.69),smoothstep(.53,1.18,light)*.83);
	ALBEDO = OUTPUT_IS_SRGB ? rgb : pow(rgb,vec3(2.2));
	ALPHA = clamp(alpha*bank*p,0.,.96);
}
"""

var arcana=preload("res://talents/arcana.gd").new()
var game
var cam: Camera3D
var sigil := Shader.new()
var grain := NoiseTexture2D.new()
var plane := PlaneMesh.new()
var marks: Array[MeshInstance3D] = []
var used := 0
var ribbons := ImmediateMesh.new()
var silk := StandardMaterial3D.new()
var shine := GradientTexture2D.new()
var trail := PackedVector3Array()
var echo_id := 0
var recent_hp := {}
var trim_in:=0.
var clock := 0.0
var idle:=false
var reduced:=false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	plane.size = Vector2(2,2)
	sigil.code = BRAND
	var noise := FastNoiseLite.new()
	noise.frequency = .09
	noise.fractal_octaves = 3
	grain.width = 256
	grain.height = 256
	grain.noise = noise
	grain.seamless = true
	shine.width = 64
	shine.height = 64
	shine.fill = GradientTexture2D.FILL_RADIAL
	shine.fill_from = Vector2(.5,.5)
	shine.fill_to = Vector2(1,.5)
	shine.gradient = ramp([0,.12,.37,.7,1],[1,.68,.28,.06,0])
	var feather := GradientTexture1D.new()
	feather.width = 128
	feather.gradient = ramp([0,.09,.16,.28,.52,1],[0,.62,1,.36,.12,0])
	silk.albedo_texture = feather
	silk.vertex_color_use_as_albedo = true
	silk.vertex_color_is_srgb = true
	silk.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	silk.cull_mode = BaseMaterial3D.CULL_DISABLED
	silk.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	silk.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	silk.render_priority = 2
	var strokes := MeshInstance3D.new()
	strokes.mesh = ribbons
	strokes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(strokes)
	arcana.install(self)

func ramp(knots: Array, alpha: Array) -> Gradient:
	var gradient := Gradient.new()
	var colors := PackedColorArray()
	for a in alpha: colors.append(Color(1,1,1,a))
	gradient.offsets = PackedFloat32Array(knots)
	gradient.colors = colors
	return gradient

func _process(dt: float) -> void:
	var inactive:bool=game==null or game.page!="" or not is_instance_valid(game.hero)
	if idle and inactive:return
	idle=inactive
	if not inactive:reduced=game.detail_quality()==0 or game.effects.size()>42
	queue_redraw()
	used = 0
	ribbons.clear_surfaces()
	if game != null and game.page == "" and is_instance_valid(game.hero):
		cam = game.camera
		arcana.begin(cam)
		clock += dt
		for f in game.foes:
			if f.dead or f.get("veiled",false): continue
			if f.has("hunt"):game.trail.ai.warn(self,f)
			if f.style!="sigil" and f.wind > f.duration*.34:
				var t := clampf((1.-f.wind/f.duration)/.66,0.,1.)
				var style := 2 if f.style=="shot" else (1 if f.style=="smash" else 0)
				burn(game.xz(f.node.position),f.dir,f.reach,style,t,COPPER)
		for e in game.effects:
			var t := clampf(1.-e.life/e.max,0.,1.)
			if e.type == "lightning":
				arcana.lightning(e,reduced)
			elif e.type == "starlight":
				arcana.starlight(e,reduced)
			elif e.type == "hoarfrost":
				arcana.hoarfrost(e,reduced)
			elif e.type == "technique":
				arcana.technique(e,reduced)
			elif e.type == "steel":
				ribbons.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP,silk)
				for pair in [e.a,e.b]:
					span(pair[1],pair[1].lerp(pair[0],.72),Color(e.color,(1.-t)*(1.-t)*.77))
				ribbons.surface_end()
			elif e.type == "slash":
				stroke(e.p,e.dir,e.radius,e.side,t,pigment(e.color))
			elif e.type == "ring":
				burn(e.p,Vector2.DOWN,e.radius*(1.-.91*pow(1.-t,2.6)),3,t,pigment(e.color))
			if e.type=="signature" or e.type=="lightning" or e.type=="starlight" or e.type=="technique":
				game.visual14.paint(arcana,e,reduced)
		game.visual14.status(arcana,reduced)
		game.elements.paint(arcana,reduced)
		game.legacy20.paint(arcana,reduced)
		if game.trail.active:game.trail.company.Aid.paint(game,arcana,reduced)
		arcana.finish()
		if not game.powder_mark.is_empty():
			burn(game.powder_mark.target,Vector2.DOWN,game.POWDER_RADIUS,1,game.powder_mark.time/game.POWDER_FLIGHT,Color("ffcb69"))
		if game.state == "block":
			stroke(game.xz(game.hero.position),game.face,1.,0,game.phase,BRASS if game.phase<=.50 else SPIRIT,true)
		if is_instance_valid(game.ghost): echo_trail(dt)
		trim_in-=dt
		if trim_in<=0.:
			trim_in=.65
			prune_health()
	else:
		arcana.mesh.clear_surfaces()
		if game != null and game.page == "title" and not recent_hp.is_empty(): recent_hp.clear()
	for i in range(used,marks.size()): marks[i].visible = false

func pigment(tint: Color) -> Color:
	if tint.b > tint.r: return SPIRIT if tint.r<.45 else Color("c1d1d4")
	if tint.g > tint.r: return Color("a7c896")
	return COPPER if tint.g<.7 else BRASS

func burn(p: Vector2, axis: Vector2, radius: float, style: int, t: float, tint: Color) -> void:
	if radius<=.01: return
	if used==marks.size():
		var next := MeshInstance3D.new()
		var paint := ShaderMaterial.new()
		paint.shader = sigil
		paint.set_shader_parameter("grain",grain)
		next.mesh = plane
		next.material_override = paint
		next.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(next)
		marks.append(next)
	var mark := marks[used]
	used += 1
	mark.visible = true
	var mat: ShaderMaterial = mark.material_override
	mat.set_shader_parameter("origin",p)
	mat.set_shader_parameter("expedition",game.trail.active)
	mat.set_shader_parameter("open_world",game.wild.active or game.locals.active or game.expedition.active)
	mat.set_shader_parameter("aim",axis)
	mat.set_shader_parameter("reach",radius)
	mat.set_shader_parameter("progress",t)
	mat.set_shader_parameter("style",style)
	mat.set_shader_parameter("tint",Vector3(tint.r,tint.g,tint.b))
	var center := p
	var extents := Vector3(radius+.36,1,radius+.36)
	var basis := Basis.IDENTITY
	if style==2:
		center += axis*radius*.5
		extents = Vector3(.39,1,radius*.5)
		basis = Basis(Vector3.UP,axis.angle_to(Vector2.DOWN))
	if game.wild.active:
		var slope:Vector2=game.wild.scenery.slope(center)
		basis.x.y=slope.dot(Vector2(basis.x.x,basis.x.z))
		basis.z.y=slope.dot(Vector2(basis.z.x,basis.z.z))
	mark.transform = Transform3D(basis.scaled_local(extents),game.floor_pos(center,.085))

# Each strip has a narrow, feathered leading edge, with the width tapering at both ends.
func span(a: Vector3, b: Vector3, tint: Color) -> void:
	ribbons.surface_set_color(tint)
	ribbons.surface_set_uv(Vector2(0,.5))
	ribbons.surface_add_vertex(a)
	ribbons.surface_set_uv(Vector2(1,.5))
	ribbons.surface_add_vertex(b)

func stroke(p: Vector2, dir: Vector2, reach: float, side: int, t: float, tint: Color, shield:=false) -> void:
	var sense := 1. if side==0 else -1.
	var sweep := 1.76 if reach>2.5 else 1.24
	var fade := pow(1.-t,.74)
	var start := -.88+sweep*.83*(1.-pow(1.-t,2))
	ribbons.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP,silk)
	var steps:=16 if reduced else 32
	for i in steps+1:
		var u := float(i)/steps
		var bell := sin(u*PI)
		var angle := (start+(u-.35)*sweep*1.46)*sense
		if shield: angle = (u-.5)*2.73
		var v := dir.rotated(angle)
		var radius := reach*(.75+.19*t+.055*u)
		var h := .97 + sense*(.37-.68*u) + .12*bell
		var delta := (.04+.27*bell)*fade
		if shield:
			h = .68+.37*bell
			radius = .96
			delta = .095+.15*bell
		var normal := Vector3(v.x,0,v.y)
		var point:Vector3 = game.floor_pos(p,h)+normal*radius
		var edge := (normal+Vector3.UP*.39)*delta
		span(point+edge*.16,point-edge*.84,Color(tint,bell*fade*(.39+.54*u)))
	ribbons.surface_end()

func echo_trail(dt: float) -> void:
	var id: int = game.ghost.get_instance_id()
	if echo_id != id:
		echo_id = id
		trail.clear()
	var p: Vector3 = game.ghost.position
	trail.append(p)
	var count := clampi(roundi(.28/maxf(.001,dt)),4,30)
	while trail.size()>count: trail.remove_at(0)
	if trail.size()<3 or trail[0].distance_to(p)<.09: return
	ribbons.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP,silk)
	for i in trail.size():
		var u := float(i)/(trail.size()-1)
		var v := trail[i]+Vector3.UP*(.94+.14*sin(clock*7.+u*5.))
		span(v,v-Vector3.UP*(.18+.56*u),Color(SPIRIT,.34*u))
	ribbons.surface_end()

func project(p: Vector2, height := .07) -> Vector2:
	return cam.unproject_position(game.floor_pos(p,height))

func glow(p: Vector2, radius: float, tint: Color, opacity: float) -> void:
	var half_size := Vector2.ONE*radius
	draw_texture_rect(shine,Rect2(p-half_size,half_size*2),false,Color(tint,opacity))

func _draw() -> void:
	if game == null or game.page != "" or not is_instance_valid(game.hero): return
	cam = game.camera
	cinders()
	cast_effects()
	for e in game.effects:
		if e.type=="clash34" and not cam.is_position_behind(e.at):
			clash34(cam.unproject_position(e.at),clampf(1.-e.life/e.max,0.,1.))
		elif e.type=="sparks" and not cam.is_position_behind(game.floor_pos(e.p)):
			sparks(e,clampf(1.-e.life/e.max,0.,1.))
		elif e.type=="lightning" and not cam.is_position_behind(e.to):
			var age:=arcana.link_time(e)
			if e.hop==0:glow(cam.unproject_position(e.from),31.,arcana.CYAN,1.-smoothstep(.02,.17,age))
			if age<arcana.HOP_SECONDS:continue
			var flash:=1.-smoothstep(.10,.33,age)
			glow(cam.unproject_position(e.to),43.,arcana.CYAN,flash*.68)
		elif e.type=="starlight" and not cam.is_position_behind(e.to):
			var k:=clampf(e.life/e.max,0.,1.)
			glow(cam.unproject_position(e.to),84.,arcana.SUN if e.charged else arcana.GOLD,k*k*.62)
			glow(cam.unproject_position(e.to),32.,PEARL,k)
	for shot in game.bolts:
		var head:=project(shot.p,shot.h)
		var tail:=project(shot.p-shot.dir*minf(1.25,9.2-shot.left),shot.h)
		var tint:=Color("80fafa") if shot.echo else (Color("a7a5cf") if shot.get("weak",false) else Color("bf83ff"))
		for j in 9:
			var t:=j*.125
			var particle:=tail.lerp(head,t)
			glow(particle,6+15*t,tint,.46*t)
			draw_circle(particle,t*4.5,Color(tint,.24+.68*t),true,-1,true)
		glow(head,45 if shot.heavy else 32,tint,.9)
		draw_circle(head,5.5,Color("fdf1fe"),true,-1,true)
	for a in game.arrows:
		if cam.is_position_in_frustum(game.floor_pos(a.p)+Vector3.UP): bolt(a)
	var labels:Array[Rect2]=[]
	# The armoured gnoll's ears rise above the old marker during a block.
	# Keep both the health gauge and the counter window above the ear tips.
	var raised:bool=game.stage==1 and game.abbey.visible and game.detail_quality()>=2
	for f in game.foes:
		if f.dead or f.get("veiled",false) or cam.is_position_behind(f.node.position): continue
		var p: Vector2 = game.xz(f.node.position)
		var response:float=game.reply33.remaining(game,f)
		if response>0. or warning_time(f)>=0. or f.kind != "boss" or game.wild.active or f.get("pressure",0.)>0. or f.get("breach",0.)>0.:
			var at:=project(p,2.30).round()
			if raised and f.kind in ["knight","archer"] and at.y>44.:at.y-=19.
			# Head height can cross the camera plane before the feet. Do not
			# triangulate the stun icon at arbitrarily large screen coordinates.
			if not at.is_finite() or not Rect2(Vector2.ZERO,size).grow(104.).has_point(at):continue
			health(f,at)
			if response>0.:
				var pos:=at+Vector2(51.,0.)
				_reply_mark(pos,response,game.reply33.TINT[game.build.job])
				labels.append(Rect2(pos-Vector2.ONE*17.,Vector2.ONE*34.))
			if not game.floating.is_empty():labels.append(Rect2(at-Vector2(35,11),Vector2(70,22)))
			if game.paths.arts.charged(f):
				charge(at,game.paths.arts.charge_time/game.paths.arts.CHARGE_SECONDS)
				labels.append(Rect2(at-Vector2(58,12),Vector2(23,24)))
			var warning:=warning_time(f)
			if warning>=0.:
				# Reuse the name area while the enemy commits to an attack.
				# Leave the left charge mark and right riposte mark unobstructed.
				var mark:=at+Vector2(0.,-22. if at.y>=36. else 26.)
				attack_mark(mark,f.style,warning)
				labels.append(Rect2(mark-Vector2(30.,12.),Vector2(60.,24.)))
			elif (game.wild.active or f.hp==f.maximum and game.grace>0.) and at.y>36.:
				if not game.floating.is_empty():labels.append(Rect2(at-Vector2(95,32),Vector2(190,22)))
				draw_string_outline(FONT,at+Vector2(-95,-12),f.title,HORIZONTAL_ALIGNMENT_CENTER,190,16,5,INK)
				draw_string(FONT,at+Vector2(-95,-12),f.title,HORIZONTAL_ALIGNMENT_CENTER,190,16,PEARL)
	for info in game.floating:
		var t := clampf(1.-info.life/.72,0.,1.)
		var alpha := clampf(info.life*4.,0.,1.)
		var text: String = info.text
		var damage := text.begins_with("−")
		var numeric := text.is_valid_int() or damage
		var tint := Color("ffa28b") if damage else (PEARL if numeric else SPIRIT)
		if not numeric:tint=info.get("color",SPIRIT).lerp(PEARL,.17)
		var lift := 38.*(1.-pow(1.-t,2.1))
		var pos := project(info.p,2.30)+Vector2(-160.+(12. if damage else -8.)*t,-14.-lift)
		if raised and pos.y>46.:pos.y-=19.
		var font_size := 19 if numeric else 17
		if numeric and not damage and text.to_int()>=50:font_size=22
		var width:=minf(320.,FONT.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x+9.)
		var box:=Rect2(pos+Vector2(160.-width*.5,-font_size),Vector2(width,font_size+6))
		# Give simultaneous damage, cast and counter messages separate lines.
		# Cap the search to keep labels tied to the fighters in dense packs.
		for attempt in 4:
			var next:=box.position.y
			for other in labels:
				if box.intersects(other):next=minf(next,other.position.y-box.size.y-1.)
			if next==box.position.y or next<8.:break
			box.position.y=next
		labels.append(box)
		pos.y=box.position.y+font_size
		if not numeric:draw_rect(box,Color(INK,.53*alpha))
		draw_string_outline(FONT,pos,text,HORIZONTAL_ALIGNMENT_CENTER,320,font_size,3,Color(INK,.86*alpha))
		draw_string(FONT,pos,text,HORIZONTAL_ALIGNMENT_CENTER,320,font_size,Color(tint,alpha))

func _reply_mark(at:Vector2,remaining:float,col:Color):
	draw_circle(at,17.,INK,true,-1,true)
	draw_arc(at,14.,-PI*.5,TAU*remaining-PI*.5,28,col,3.,true)
	var tip:=Vector2(.6,-.8)
	var guard:=at-tip*4.
	draw_line(guard-tip*5.,at+tip*7.,col,2.7,true)
	draw_line(guard-tip.orthogonal()*5.,guard+tip.orthogonal()*5.,PEARL,2.5,true)
	draw_colored_polygon(PackedVector2Array([at+tip*10.,at+tip*3.-tip.orthogonal()*2.,at+tip*3.+tip.orthogonal()*2.]),PEARL)

func charge(at:Vector2,remaining:float):
	var p:=at+Vector2(-46,0)
	draw_circle(p,10.,Color(INK,.91),true,-1.,true)
	draw_arc(p,10.,-PI*.5,TAU*remaining-PI*.5,24,arcana.CYAN,2.,true)
	draw_colored_polygon(PackedVector2Array([p+Vector2(4,-7),p+Vector2(-5,1),p+Vector2(-1,1),
		p+Vector2(-4,7),p+Vector2(5,-1),p+Vector2(1,-1)]),arcana.CYAN)

# Enemies may stay loaded behind the camera. Keep their chip damage when
# there are more than twelve combatants and drop the previous area's IDs.
func prune_health():
	if recent_hp.is_empty():return
	var live:={}
	for f in game.foes:
		if not f.dead and is_instance_valid(f.node):live[f.node.get_instance_id()]=true
	for id in recent_hp.keys():
		if not live.has(id):recent_hp.erase(id)

static func warning_time(f:Dictionary)->float:
	if f.wind<=0. or f.duration<=0. or f.stun>0. or f.style not in ["cleave","shot","smash"]:return -1.
	var hit:float=preload("res://packs/tempo25.gd").CLEAVE_BEGIN if f.style=="cleave" else .66
	var elapsed:float=1.-float(f.wind)/f.duration
	return clampf(elapsed/hit,0.,1.) if elapsed<hit else -1.

func attack_mark(at:Vector2,style:String,t:float):
	var tint:=Color("ffd987").lerp(Color("ff794d"),smoothstep(.45,1.,t))
	for side in [-1.,1.]:
		var a:=at+Vector2(side*12.,0.)
		var b:=at+Vector2(side*28.,0.)
		draw_line(b,a,Color(INK,.95),6.)
		draw_line(b,b.lerp(a,t),tint,3.)
	draw_circle(at,11.,Color(INK,.96),true,-1.,true)
	draw_arc(at,10.,-PI*.5,TAU*t-PI*.5,22,tint,2.,true)
	if style=="shot":
		draw_line(at+Vector2(-4,4),at+Vector2(4,-4),PEARL,2.,true)
		draw_polyline(PackedVector2Array([at+Vector2(-2,-4),at+Vector2(4,-4),at+Vector2(4,2)]),PEARL,2.,true)
	elif style=="smash":
		draw_circle(at,5.,PEARL,false,1.6,true)
		draw_circle(at,2.,tint,true,-1.,true)
	else:
		draw_colored_polygon(PackedVector2Array([at+Vector2(-4,1),at+Vector2(5,-5),at+Vector2(-1,4)]),PEARL)
		draw_line(at+Vector2(-1,5),at+Vector2(-5,1),tint,2.,true)

func health(f: Dictionary, center: Vector2) -> void:
	var width := 62. if f.kind=="knight" else 54.
	var current := clampf(float(f.hp)/f.maximum,0.,1.)
	var key: int = f.node.get_instance_id()
	var was: float = recent_hp.get(key,current)
	var after := move_toward(was,current,get_process_delta_time()*.64)
	recent_hp[key] = maxf(after,current)
	var active: bool = f.wind>0
	var metal := BRASS if active else Color("937955")
	var bar := Rect2(center-Vector2(width*.5,2),Vector2(width,4))
	draw_rect(bar.grow(2),Color(INK,.86))
	draw_rect(bar.grow(1),Color(metal,.86),false,1.)
	draw_rect(bar,Color("270f10"))
	bar.size.x = width*after
	draw_rect(bar,Color("e6b686"))
	bar.size.x = width*current
	draw_rect(bar,Color("b4362d"))
	bar.size.y = 1.
	draw_rect(bar,Color("ed7958"))
	var pressure:float=f.get("pressure",0.)
	var breach:float=f.get("breach",0.)
	if pressure>0. or breach>0.:
		var gauge:=Rect2(center+Vector2(-width*.5,6),Vector2(width,3))
		draw_rect(gauge.grow(1.),INK)
		gauge.size.x*=breach/2.15 if breach>0. else pressure
		draw_rect(gauge,Color("93f4ee") if breach>0. else Color("efb967"))
	if f.stun>.14:
		glow(center,16.,BRASS,.7)
		draw_line(center+Vector2(-12,-7),center+Vector2(12,-7),PEARL,1.,true)
		draw_colored_polygon(PackedVector2Array([center+Vector2(0,-11),center+Vector2(-3,-7),center+Vector2(0,-4),center+Vector2(3,-7)]),BRASS)

# Project the steel head, wood, split vanes and ember from the same moving tip as hit detection.
func bolt(a: Dictionary) -> void:
	var tint := SPIRIT if a.reflected else COPPER
	var tip := project(a.p,a.h)
	var tail := project(a.p-a.dir*.86,a.h)
	var axis := tail.direction_to(tip)
	if axis.length_squared()<.95: return
	var fin := axis.orthogonal()*clampf(tip.distance_to(tail)*.09,2.8,5.)
	var neck := tip-axis*fin.length()*3.
	draw_line(tail,neck,Color(INK,.89),3.7,true)
	draw_line(tail,neck,Color("c9a370"),1.5,true)
	for side in [-1.,1.]:
		var vane: Vector2 = tail+fin*side
		draw_colored_polygon(PackedVector2Array([tail,vane,vane+axis*6.,tail+axis*11.]),tint.darkened(.25))
		var wing: Vector2 = neck+fin*side-axis*3.
		draw_colored_polygon(PackedVector2Array([tip,neck,wing]),tint.lightened(.48) if side>0 else tint)
	draw_line(tail-axis*13.,tail+axis*4.,Color(tint,.44),1.3,true)
	glow(tip,17.,tint,.77)
	draw_line(tip-axis*4.,tip,PEARL,1.7,true)

func sparks(e: Dictionary, t: float) -> void:
	var p: Vector2 = e.p
	var tint := COPPER if e.color.g<.9 else PEARL
	var seed_angle := p.x*14.1+p.y*2.43
	var heat := pow(1.-t,1.38)
	var level:float=e.get("height",1.08)
	glow(project(p,level),46.,tint,heat*.58)
	for i in (8 if reduced else 15):
		var angle := seed_angle+i*2.4
		var speed := .38+.63*absf(sin(angle*7.4))
		var age := minf(1.,t/speed)
		if age>=1.: continue
		var dir := Vector2.from_angle(angle)
		var distance := speed*age*(1.98-.62*age)
		var y := level+(.41+.69*sin(angle*5.2))*age-.91*age*age
		if y<.07: continue
		var end := project(p+dir*distance,y)
		var tail := project(p+dir*(distance-.15*heat),y+.16*(age-.49)*heat)
		glow(end,7.*speed,tint,.46*heat)
		draw_line(tail,end,Color(tint.lerp(PEARL,heat),1.-age),.76+.76*speed,true)

# Slow, world-anchored particles drift with the breeze instead of following the camera.
func cinders() -> void:
	for i in 86:
		var phase := fposmod(i*.618+clock*(.086+.037*sin(i*17.)),1.)
		var p := Vector2(fposmod(i*7.71,19.)-10.,fposmod(i*4.19,44.)-24.)
		p += Vector2(phase*3.+sin(clock*.62+i),.6*cos(clock*.79+i))
		var height := .12+phase*(2.9+sin(i*31.))
		if not cam.is_position_in_frustum(game.floor_pos(p,height)): continue
		var point := project(p,height)
		var alpha := sin(phase*PI)*(.47+.27*sin(clock*3.1+i))
		var light := BRASS if i%4 else COPPER
		glow(point,6.,light,alpha*.47)
		draw_line(point,point+Vector2(.64,-1.38),Color(light,alpha),1.,true)

# Animated rune in flight. Its landing mark has exactly the radius used by
# the damage falloff. The cast orb remains attached to the live crystal.
func cast_effects() -> void:
	if game.state=="attack" and game.cast and game.phase<game.CAST_POINT:
		var center:=cam.unproject_position(game.hero.cast_origin())
		var u:float=game.phase/game.CAST_POINT
		var strength:=.5 if game.hero_hit.get("weak",false) else 1.
		var tint:=Color("d9a2ff")
		glow(center,19.+u*22.,tint,strength*u)
		for j in 6:
			var orbit:=Vector2.from_angle(1.0472*j+5.*u)*lerpf(19.,2.,u)
			orbit.y*=.63
			glow(center+orbit,6.,tint,.8*u*strength)
			draw_circle(center+orbit,1.35,Color(PEARL,strength*u),true,-1.,true)
	var mark:Dictionary=game.powder_mark
	if not mark.is_empty():
		var u:=clampf(mark.time/game.POWDER_FLIGHT,0.,1.)
		var target:Vector2=mark.target
		var start:Vector2=mark.start
		var landing:=project(target,.12)
		var gold:=Color("ffcc72")
		for i in 12:
			var t:=maxf(0.,u-.009*i)
			var p:=project(start.lerp(target,t),.12+(1.-t)*(1.02+6.6*t))
			var amount:=1.-i/12.
			glow(p,28.*amount,gold,.78*amount)
			draw_circle(p,4.2*amount,Color(PEARL,amount),true,-1.,true)
		glow(landing,36.,gold,.24+.53*u)
		for i in 6:
			var angle:=i*TAU/6.+u
			var a:=project(target+Vector2.from_angle(angle)*.55,.07)
			var b:=project(target+Vector2.from_angle(angle+TAU/3.)*.55,.07)
			draw_line(a,b,Color(gold,.27+.57*u),1.6,true)
	for e in game.effects:
		if e.type!="rune":continue
		var u:=clampf(1.-e.life/e.max,0.,1.)
		var fade:=pow(1.-u,2.)
		glow(project(e.p,.62),182.,Color("ffb849"),.78*fade)
		glow(project(e.p,.62),75.,PEARL,fade)
		for i in 29:
			var axis:=Vector2.from_angle(i*2.4)
			var h:=maxf(.08,.14+u*(4.4+sin(i*3.9)*2.-5.*u))
			var radius:float=game.POWDER_RADIUS*(.82+.17*cos(i*2.))*(1.-fade)
			var tint:=Color("ffaa45").lerp(PEARL,.67*fade)
			var head:=project(e.p+axis*radius,h)
			var tail:=project(e.p+axis*(radius-.34*fade),h-.15*fade)
			glow(head,14.,tint,fade)
			draw_line(tail,head,Color(tint,fade),1.7,true)

# Generate a small fan in screen space, anchored to the shield boss.
func clash34(center:Vector2,t:float):
	var scale34:=size.y/720.
	var heat:float=1.-t*t
	glow(center,38.*scale34,Color("ff9735"),.79*heat*heat)
	glow(center,13.*scale34,Color("fff1a9"),heat)
	draw_circle(center,(1.6+3.6*heat)*scale34,Color(Color("fffbdb"),heat),true,-1.,true)
	for ray34 in 12:
		var tip34:=Vector2.from_angle(2.401*ray34)*(12.+float((ray34*7)%5)*4.)*heat*scale34
		var base34:=tip34.orthogonal().normalized()*scale34*1.39
		draw_colored_polygon(PackedVector2Array([center-base34,center+tip34,center+base34]),Color(Color("ffdf94"),heat))
	for i in 17:
		var v:=Vector2.from_angle(2.4*i)*Vector2(1.09,.86)
		var d:=float(16+(i*53)%68)
		var rise:=Vector2(0.,t*(55.*t-28.))
		var tip:=center+(v*d*(2.*t-t*t)+rise)*scale34
		var tail:=tip-(v*(2.+d*.17)*heat+Vector2(0.,5.*t))*scale34
		draw_line(tail,tip,Color(Color("ff9023"),heat),maxf(1.,2.8*scale34*heat),true)
		draw_line(tail.lerp(tip,.43),tip,Color(Color("fff3a4"),heat),maxf(.8,1.3*scale34),true)
