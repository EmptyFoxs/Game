extends RefCounted

const GROUND=preload("res://elements/spill.gdshader")
const GRAIN=preload("res://actors/tempered.png")
const FLAME:=Color("ff6b21")
const SUN:=Color("ffe480")
const ICE:=Color("7de5ff")
const LEAF:=Color("c9ff6a")
const TIDE:=Color("409fff")
const WHITE:=Color("d3f9ff")
const ECHO:=Color("71ffd9")
const WOOD:=Color("ffb861")
const TYPES=["water","oil","ice","burn","ash"]
var sparks:=[]
var glow:OmniLight3D
var energy:=0.
var flash:=0.

func clear():
	sparks.clear()
	flash=0.
	if is_instance_valid(glow):
		glow.hide()
		glow.queue_free()
	glow=null

# Clipped triangle fans follow the ground and the edge of the arena.
# A shared shader handles all five materials, including cooling embers.
func ground(g,p:Vector2,r:float)->MeshInstance3D:
	var layer:=MeshInstance3D.new()
	var ink:=ShaderMaterial.new()
	ink.shader=GROUND
	ink.set_shader_parameter("patina",GRAIN)
	ink.render_priority=1
	layer.material_override=ink
	var m:=ImmediateMesh.new()
	m.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var n:=20 if g.quality>0 else 13
	var directions:=PackedVector2Array()
	var ring:=PackedVector3Array()
	var origin:Vector3=g.floor_pos(p,.064)
	for i in n:
		var axis:=Vector2.from_angle(TAU*i/n)
		var distance:=r
		for j in 6:
			var q:=p+axis*distance
			if g.clear_path(p,q) and (not g.wild.active or g.wild.data.land(q)):break
			distance-=r/6.
		directions.append(axis)
		ring.append(g.floor_pos(p+axis*distance,.064)-origin)
	for i in n:
		m.surface_set_uv(Vector2(.5,.5))
		m.surface_add_vertex(Vector3.ZERO)
		for j in [i,(i+1)%n]:
			m.surface_set_uv(Vector2(.5,.5)+directions[j]*.5)
			m.surface_add_vertex(ring[j])
	m.surface_end()
	layer.position=origin
	layer.mesh=m
	layer.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.units.add_child(layer)
	return layer

func retint(zone):
	var ink:ShaderMaterial=zone.mesh.material_override
	ink.set_shader_parameter("state",TYPES.find(zone.kind))
	ink.set_shader_parameter("strength",1.)
	ink.set_shader_parameter("phase",0.)

func pool_step(zone):
	var ink:ShaderMaterial=zone.mesh.material_override
	ink.set_shader_parameter("phase",float(zone.age))
	if zone.life<.8:ink.set_shader_parameter("strength",smoothstep(0.,.8,zone.life))

func flash_light(g,p:Vector3,c:Color,level:float):
	if g.quality==0 or g.hero.position.distance_squared_to(p)>144.:return
	if not is_instance_valid(glow):
		glow=OmniLight3D.new()
		glow.omni_range=3.6
		glow.shadow_enabled=false
		g.units.add_child(glow)
	glow.light_color=c
	glow.position=p+Vector3.UP*.89
	glow.show()
	energy=level
	flash=.32
	glow.light_energy=energy

func strike(g,kind:String,p:Vector2,r:float,col:Color,life:=.68):
	if sparks.size()>=20:sparks.pop_front()
	var at:Vector3=g.floor_pos(p,.09)
	sparks.append({"kind":kind,"p":at,"time":0.,"life":life,"r":r,"col":col})
	if kind in ["ice","poison","burn"]:flash_light(g,at,col,2.7 if kind=="poison" else 1.52)

func arc(g,a:Vector3,b:Vector3,echo:=false):
	if sparks.size()>=20:sparks.pop_front()
	sparks.append({"kind":"arc","p":a,"to":b,"time":0.,"life":.54,"col":ECHO if echo else TIDE})
	flash_light(g,b,ECHO if echo else ICE,1.38)

func step(dt:float):
	if flash>0. and is_instance_valid(glow):
		flash-=dt
		glow.light_energy=energy*smoothstep(0.,.32,flash)
		if flash<=0.:glow.hide()
	for i in range(sparks.size()-1,-1,-1):
		var e=sparks[i]
		e.time+=dt
		if e.time>=e.life:sparks.remove_at(i)

func _axis(t:float)->Vector3:
	return Vector3(sin(t),0.,cos(t))

func _fire(a,q,low:bool):
	var center:Vector3=q.mesh.position
	var fade:=smoothstep(0.,.68,q.life)
	# Paired tongues taper independently, with embers breaking off above them.
	for j in (6 if low else 14):
		var phase:=fposmod(q.age*.98+float(j)*.73,1.)
		var s:=_axis(j*2.40)
		var start:Vector3=center+s*q.r*(.24+.63*absf(sin(j*2.1)))
		var lift:float=.55+.85*(1.-cos(phase*TAU))*.5
		var curl:=s*.18*sin(phase*TAU)
		var joint:=start+Vector3.UP*lift*.456+curl
		var tip:=start+Vector3.UP*lift-curl*.429
		var heat:float=fade*(.71+.26*cos(j*1.47+q.age*6.1))
		_billow(a,joint,.62,FLAME,heat*.64)
		a._ray(start,joint,.29,.185,FLAME,heat)
		a._ray(joint,tip,.185,.001,FLAME,heat)
		if not low:
			a._ray(start,joint,.071,.0,SUN,.6*heat)
			var coal:=tip+Vector3.UP*.63*phase
			a._ray(coal,coal+Vector3.UP*.114,.024,.0,SUN,(1.-phase)*fade)

func _ice(a,q,low:bool):
	var center:Vector3=q.mesh.position+Vector3.UP*.023
	var fade:=smoothstep(0.,.55,q.life)
	for i in (5 if low else 8):
		var angle:=2.4*i
		var beam:=_axis(angle)
		var bent:=_axis(angle+.51)
		var cusp:Vector3=center+beam*q.r*(.43+.12*sin(i*6.82))
		var start:=cusp-bent*.35
		var tip:Vector3=center+beam*q.r*.83
		a._ray(start,cusp,.026,.039,WHITE,.86*fade)
		a._ray(cusp,tip,.039,.012,ICE,.88*fade)
		a._ray(cusp,cusp+bent*.49,.029,.01,WHITE,.73*fade)
		if not low:
			var shine:float=maxf(.0,sin(i*4.61+q.age*2.47))
			a._shard(cusp,a.up,.117,.028,ICE,fade*shine)
			a._shard(cusp,a.right,.154,.051,ICE,fade*shine)

func _discharge(a,e,low:bool):
	var fade:=1.-smoothstep(.2,1.,float(e.time)/e.life)
	var seed:=floorf(e.time*17.)*2.431
	var count:=7 if low else 13
	var last:Vector3=e.p
	for i in range(1,count+1):
		var t:=float(i)/count
		var b:Vector3=e.p.lerp(e.to,t)+_axis(i*4.95+seed)*.19*sin(PI*t)
		b.y+=absf(sin(i*3.81+seed))*.29*sin(PI*t)
		a._ray(last,b,.112,.084,e.col,fade)
		if i%3==0:a._ray(b,b+_axis(i*2.84+seed)*.33,.074,.001,ICE,.61*fade)
		last=b

func _billow(a,at:Vector3,r:float,tint:Color,k:float):
	if k<.01:return
	if not a.drawing:
		a.mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,a.light)
		a.drawing=true
	a.mesh.surface_set_color(Color(tint,k))
	for uv:Vector2 in [Vector2.ZERO,Vector2.RIGHT,Vector2.DOWN,Vector2.DOWN,Vector2.RIGHT,Vector2.ONE]:
		a.mesh.surface_set_uv(Vector2(uv.x,3.+uv.y))
		a.mesh.surface_add_vertex(at+(a.right*(uv.x*2.-1.)+a.up*(uv.y*2.-1.))*r)

func _blast(a,e,low:bool):
	var t:=clampf(float(e.time)/e.life,.0,1.)
	var fade:=1.-smoothstep(.26,1.,t)
	var steam:bool=e.kind=="steam"
	var poison:bool=e.kind=="poison"
	var n:=8 if low else (22 if steam else 16)
	var extent:float=e.r*(1.-pow(1.-t,6. if poison else 3.))
	var prev:Vector3=e.p+_axis(0.)*extent
	for j in range(1,n+1):
		var axis:=_axis(TAU*j/n)
		var rim:Vector3=e.p+axis*extent
		if not steam:a._ray(prev,rim,.07,.07,e.col,.78*fade)
		prev=rim
		var k:=.39+absf(cos(j*2.6))*.51
		var start:Vector3=e.p+axis*extent*k
		var scale:=sin(PI*t)
		start.y+=scale*k*(1.48 if poison else 1.)
		if steam:
			# Broad billows on the soft radial UV lane, without a white core.
			start.y+=t*(.41+k)
			start+=a.right*.21*sin(j+t*4.3)
			_billow(a,start,.73+.59*t,WHITE,(.29 if low else .19)*fade)
		else:
			var point:Vector3=start+(axis*.43+Vector3.UP*.19)*scale
			a._ray(start,point,.134 if poison else .071,.005,e.col,fade)
			if poison:
				var cloud:=rim+Vector3.UP*(.23+scale*k*1.23)
				_billow(a,cloud,.88*(.63+scale),LEAF,.39*fade)
				a._ray(point,cloud,.12,.019,LEAF,fade)
				a._shard(cloud,a.up,.22,.08,LEAF,fade)
				a._shard(cloud,a.right,.15,.06,SUN,fade)
			if e.kind=="ice":
				a._facet(start-a.right*.083,start+a.right*.083,point+Vector3.UP*.34,WHITE,.8*fade)

# All finishers share the existing additive surface and the single pooled
# light. The lowest quality setting reduces segments without changing timing.
func finisher(g,job:int,at:Vector3,tint:Color):
	if sparks.size()>=20:sparks.pop_front()
	var source:Vector3=g.hero.position+Vector3.UP*.13 if job==0 else at
	var end:Vector3=g.hero.cast_origin() if job==1 else at
	sparks.append({"kind":"finish","job":job,"p":source,"to":end,"time":0.,"life":.47,"col":tint})
	flash_light(g,source,tint,1.67)

func _finish(a,e,low:bool):
	var t:=clampf(float(e.time)/e.life,0.,1.)
	var fade:=1.-smoothstep(.19,1.,t)
	match e.job:
		0:
			# Shield wall. Plates rise on the edge of the push wave.
			var count:=6 if low else 10
			var reach:=.24+2.28*(1.-pow(1.-t,3.))
			var height:=sin(PI*t)*.72+.05
			for i in count:
				var axis:=_axis(TAU*i/count+.38*t)
				var lateral:=axis.cross(Vector3.UP)*(.085+.12*height)
				var foot:Vector3=e.p+axis*reach
				var crest:=foot+Vector3.UP*height+axis*.109
				a._facet(foot,crest-lateral,crest+lateral,e.col,fade*.43)
				a._ray(crest-lateral,crest+lateral,.043,.043,SUN,fade)
				a._ray(crest,foot,.066,.01,e.col,fade)
		1:
			# Two winding streams carry the sparks back to the staff.
			var count:=5 if low else 10
			for side in [-1.,1.]:
				var prev:Vector3=e.p
				for i in range(count+1):
					var u:=clampf(t*1.52-.52*(1.-float(i)/count),.0,1.)
					var angle:=10.*u+4.*t
					var drift:Vector3=(a.right*cos(angle)+a.up*sin(angle))*(side*.29*sin(PI*u))
					var point:Vector3=e.p.lerp(e.to,u)+drift
					if i>0:a._ray(prev,point,.027,.071,e.col,fade*float(i)/count)
					if i==count:a._shard(point,a.up,.21,.066,WHITE,fade)
					prev=point
		2:
			# A second, delayed crosscut follows the rapier's actual tip.
			for side in [-1.,1.]:
				var u:=clampf(t*1.28-(.14 if side>0. else 0.),0.,1.)
				var axis:Vector3=(a.up+a.right*side).normalized()
				var tip:Vector3=e.p+axis*(smoothstep(0.,.61,u)*2.22-1.11)
				var tail:Vector3=e.p+axis*(smoothstep(.21,1.,u)*2.22-1.11)
				a._ray(tail,tip,.01,.129,e.col,fade)
				a._shard(tip,a.right,.206,.055,WHITE,fade)
				if not low:a._shard(tip,a.up,.301,.048,e.col,fade)

func paint(g,a,low:bool,zones:Array):
	if sparks.is_empty() and zones.is_empty():return
	a.stroke_lane=2.
	for q in zones:
		if not is_instance_valid(q.mesh) or g.hero.position.distance_squared_to(q.mesh.position)>289.:continue
		if q.kind=="ice":_ice(a,q,low)
		elif q.kind=="burn":_fire(a,q,low)
	for e in sparks:
		if g.hero.position.distance_squared_to(e.p)>324.:continue
		if e.kind=="arc":_discharge(a,e,low)
		elif e.kind=="finish":_finish(a,e,low)
		else:_blast(a,e,low)
	a.stroke_lane=0.
