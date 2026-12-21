extends RefCounted

# World-space magic, batched into one additive surface per frame. Geometry
# is depth-tested, including the back of the helix and the floor ornament.
const LIGHT := """
shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, fog_disabled;
void fragment(){
	float x=abs(UV.x*2.0-1.0);
	float heart=1.-smoothstep(.02,.15,x);
	float halo=1.-smoothstep(.0,1.,x);
	float edge=1.-smoothstep(.09,.34,x);
	vec3 tint=mix(COLOR.rgb,vec3(.98,1.,1.),heart*.88);
	ALBEDO=OUTPUT_IS_SRGB ? tint : pow(tint,vec3(2.2));
	ALPHA=clamp((heart+.42*edge+.42*halo*halo)*COLOR.a,0.,1.);
	if(UV.y>2.5){
		vec2 xy=UV*2.0-vec2(1.,7.);
		float falloff=max(0.,1.-dot(xy,xy));
		ALBEDO=OUTPUT_IS_SRGB ? COLOR.rgb : pow(COLOR.rgb,vec3(2.2));
		ALPHA=COLOR.a*falloff*falloff*falloff;
	}else if(UV.y>1.5){
		vec3 stroke=mix(pow(COLOR.rgb,vec3(1.67)),vec3(1.),.35*heart);
		ALBEDO=OUTPUT_IS_SRGB ? stroke : pow(stroke,vec3(2.2));
		ALPHA=clamp((.74*heart+.44*edge+.59*halo*halo)*COLOR.a,0.,1.);
	}else if(UV.y>.5){
		ALBEDO=OUTPUT_IS_SRGB ? COLOR.rgb : pow(COLOR.rgb,vec3(2.2));
		ALPHA=COLOR.a;
	}
}
"""
const BLUE := Color("3878ff")
const CYAN := Color("42dfff")
const SUN := Color("ff9927")
const GOLD := Color("ffcd4a")
var mesh:=ImmediateMesh.new()
var light:=ShaderMaterial.new()
var view:=Vector3.ZERO
var right:=Vector3.RIGHT
var up:=Vector3.UP
var drawing:=false
var stroke_lane:=0.

func install(owner:Control):
	light.shader=Shader.new()
	light.shader.code=LIGHT
	light.render_priority=3
	var rays:=MeshInstance3D.new()
	rays.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rays.mesh=mesh
	owner.add_child(rays)

func begin(cam:Camera3D):
	mesh.clear_surfaces()
	drawing=false
	var basis:=cam.global_transform.basis
	view=basis.z
	right=basis.x
	up=basis.y

func finish():
	if drawing:
		mesh.surface_end()
		drawing=false

func _point(p:Vector3,x:float):
	mesh.surface_set_uv(Vector2(x,stroke_lane))
	mesh.surface_add_vertex(p)

# Widths are half-widths in metres, including the soft outer halo.
func _ray(a:Vector3,b:Vector3,w:float,end_w:float,color:Color,energy:float):
	if energy<.012 or w<=0.:return
	var normal:=(b-a).cross(view)
	if normal.length_squared()<.0000001:return
	normal=normal.normalized()
	if not drawing:
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,light)
		drawing=true
	mesh.surface_set_color(Color(color,clampf(energy,0.,1.)))
	_point(a-normal*w,0.)
	_point(a+normal*w,1.)
	_point(b-normal*end_w,0.)
	_point(b-normal*end_w,0.)
	_point(a+normal*w,1.)
	_point(b+normal*end_w,1.)

func _shard(p:Vector3,axis:Vector3,size:float,width:float,tint:Color,energy:float):
	_ray(p,p+axis*size,width,0.,tint,energy)
	_ray(p,p-axis*size,width,0.,tint,energy)

# Every hit is immediate. A thin trace connects all struck enemies on the
# first frame. Its brighter leader reaches each bend in sequence, at the
# same instant that the following link starts. No extra timers or nodes.
const HOP_SECONDS:=.075
static func link_time(e:Dictionary)->float:
	return e.max-e.life-e.hop*HOP_SECONDS

static func can_track(node)->bool:
	# The Hunter vanishes mid-fight. Keep the last visible position of a
	# disappearing target until its afterimage fades, including at handoffs.
	return is_instance_valid(node) and node.visible and not node.is_queued_for_deletion()

func lightning(e:Dictionary,low:bool):
	if e.life<=0.:return
	var hop:int=e.hop
	if can_track(e.source):
		e.from=e.source.cast_origin() if hop==0 else e.source.position+e.start_offset
	if can_track(e.target):e.to=e.target.position+e.offset
	var a:Vector3=e.from
	var b:Vector3=e.to
	var time:=link_time(e)
	var head:=clampf(time/HOP_SECONDS,0.,1.)
	var fade:=1.-smoothstep(.12,.43,time)
	if fade<.015:return
	var seed:=floorf(maxf(time,0.)*19.)*6.73+hop*2.35
	var chord:=b-a
	var length:=chord.length()
	var count:=clampi(ceili(length*4.),6,18)
	var side:=chord.cross(view).normalized()
	if side.is_zero_approx():side=right
	var swing:=minf(.29,length*.125)
	var last:=a
	for j in range(1,count+1):
		var t:=float(j)/count
		var phase:=seed+j*19.632
		var bend:=sin(phase*5.72)*.71+cos(phase*2.07)*.42
		var at:=a+chord*t+(side*bend+Vector3.UP*(.24+sin(phase*1.37)*.53))*swing*sin(t*PI)
		var ready:=smoothstep(t-.18,t,head)
		var crest:=1.-smoothstep(.0,.4,absf(time/HOP_SECONDS-t))
		var pulse:=(.24+.50*ready+.26*crest)*fade
		var width:=(.18-hop*.014)*(.43+.52*ready+.38*crest)
		_ray(last,at,width,width,BLUE,pulse)
		if ready>.01 and not low:
			_ray(last,at,width*.43,width*.43,CYAN,pulse*ready*.71)
			if j%4==2 and j<count:
				var tip:=at+side*(.32+.19*sin(phase))*signf(bend)+chord.normalized()*.19
				var elbow:=at.lerp(tip,.49)+up*.12
				_ray(at,elbow,.073,.05,CYAN,.78*pulse)
				_ray(elbow,tip,.05,.005,BLUE,.71*pulse)
		last=at
	if head<1.:return
	# Crawl around a body only once the leader has reached it.
	for j in (3 if low else 6):
		var axis:=right*cos(j*2.4+seed)+up*sin(j*2.4+seed)
		var elbow:=b+axis*.28+view*.32
		_ray(b+view*.26,elbow,.082,.064,CYAN,fade)
		_ray(elbow,elbow+axis*.27-up*.18,.064,.003,BLUE,fade)

func _radial(angle:float)->Vector3:
	return Vector3(cos(angle),0.,sin(angle))

func starlight(e:Dictionary,low:bool):
	var t:=clampf(1.-e.life/e.max,0.,1.)
	if t<.47 and can_track(e.target):
		e.foot=e.target.position
		e.to=e.foot+e.offset
	var foot:Vector3=e.foot+Vector3.UP*.088
	var focus:Vector3=e.to
	var charged:bool=e.charged
	var power:=1.-smoothstep(.27,.89,t)
	var bloom:=1.-smoothstep(.11,.66,t)
	# Keep a slim gold core on impact, with only one brief surge.
	var surge:=sin(PI*clampf(t/.35,0.,1.))
	var width:=(.12+.14*bloom+.22*surge)*(1.19 if charged else 1.)
	var top:=foot+Vector3.UP*(7.6-6.2*smoothstep(.32,.93,t))
	_ray(foot,top,width,width*.61,SUN,power)
	_ray(foot,top,width*.48,width*.38,GOLD,power)
	# Two opposing gold filaments collapse into the core after impact.
	var n:=10 if low else 18
	for arm in 2:
		var prev:=foot
		for j in range(1,n+1):
			var u:=float(j)/n
			var angle:=arm*PI+t*6.-u*7.4
			var q:=foot.lerp(top,u)+_radial(angle)*(.17+.27*bloom+.24*surge)*sin(u*PI)
			var w:=.088 if charged else .046
			_ray(prev,q,w,w,CYAN if charged else GOLD,power*.84)
			prev=q
	# The eight-pointed compass is fixed to the impact, not to the screen.
	var radius:=(.52+.86*(1.-pow(1.-t,5.)))*(1.12 if charged else 1.)
	var fade:=1.-smoothstep(.32,1.,t)
	for j in 8:
		var angle:=TAU*j/8.+t*.58
		var tip:=foot+_radial(angle)*radius*(1. if j%2==0 else .69)
		for signum in [-1.,1.]:
			var edge:=foot+_radial(angle+signum*PI/8.)*radius*.44
			_ray(edge,tip,.082,.031,GOLD,fade)
		if low and j%2!=0:continue
		var mote:=foot+_radial(angle+.26)*radius*(.89+.25*sin(j*6.09))
		mote.y+=.25+t*(2.68+sin(j*8.27))
		_shard(mote,up,.13,.056,GOLD,fade)
		_shard(mote,right,.085,.046,SUN,fade)
	var star:=focus+view*.51
	for j in 4:
		var angle:=j*PI*.25
		var size:=(.48+.79*bloom)*(1. if j%2==0 else .6)
		_shard(star,right*cos(angle)+up*sin(angle),size,.14,SUN,power)

# Each shard is a pair of facets with a sharply lit leading edge.
# The underlying stun is instantaneous and its duration drives the thaw.
func hoarfrost(e:Dictionary,low:bool):
	if not can_track(e.target):return
	var age:float=e.max-e.life
	var scale:=(.24+.76*smoothstep(.0,.18,age))*smoothstep(.0,.31,e.life)
	if scale<.02:return
	var center:Vector3=e.target.position+Vector3.UP*.074
	var n:=4 if low else 7
	for i in n:
		var dir:=_radial(TAU*i/n+.72)
		var root:=center+dir*.45
		var height:=(.91+.38*cos(i*4.3))*scale
		var top:=root+Vector3.UP*height+dir*.27*scale
		var side:=dir.cross(Vector3.UP)*.132*scale
		var ridge:=root+dir*.15*scale+Vector3.UP*height*.42
		_ray(root,top,.13,.006,BLUE,.85)
		_ray(ridge,top,.055,.012,CYAN,.91)
		for s in [-1.,1.]:
			mesh.surface_set_color(Color(CYAN if s>0. else BLUE,.72))
			_point(root+side*s,.32)
			_point(ridge,.394)
			_point(top,.46)
			_point(root+side*s,.32)
			_point(root,.34)
			_point(ridge,.394)

# The renderer and the combat simulation agree on where each orb leaves
# its orbit. The launch point remains stable if the hero rolls afterwards.
static func satellite(age:float,index:int)->Vector3:
	var angle:=age*3.47+TAU*index/3.
	var radius:=1.74*(.45+.55*smoothstep(0.,.34,age))
	return Vector3(cos(angle)*radius,1.46+.53*sin(angle+.37),sin(angle)*radius)

# A second UV lane supplies solid, translucent facets to the same additive
# surface as the ribbons. Nothing here creates a node or advances combat.
func _facet(a:Vector3,b:Vector3,c:Vector3,tint:Color,alpha:float):
	if alpha<.01:return
	if not drawing:
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,light)
		drawing=true
	mesh.surface_set_color(Color(tint,clampf(alpha,0.,1.)))
	mesh.surface_set_uv(Vector2(.5,1.))
	mesh.surface_add_vertex(a)
	mesh.surface_add_vertex(b)
	mesh.surface_add_vertex(c)

func technique(e:Dictionary,low:bool):
	if e.life<=0.:return
	var t:=clampf(1.-e.life/e.max,0.,1.)
	# Links follow the moving wrist and prey, whereas the seven-metre
	# detonation, the mine and the cut through a line are fixed in space.
	if e.id in [24,25,27,29] and e.has("target") and can_track(e.target):
		e.to=e.target.position+e.offset
	stroke_lane=2.
	match e.id:
		21:_ram(e,t,low)
		22:_crescent(e,t,low)
		23:_redoubt(e,t,low)
		24:_lance(e,t,low)
		25:_satellites(e,t,low)
		26:_supernova(e,t,low)
		27:_grapple(e,t,low)
		28:_powder(e,t,low)
		29:_verdict(e,t,low)
	stroke_lane=0.

func _flat(angle:float)->Vector3:
	return right*cos(angle)+up*sin(angle)

func _ram(e,t:float,low:bool):
	var a:Vector3=e["from"]
	var b:Vector3=e.to
	var strike:=smoothstep(0.,.35,t)
	var size:=.47+.49*strike+.12*sin(t*PI)
	var head:=a.lerp(b,strike)+view*.43
	var power:=1.-smoothstep(.47,.93,t)
	var profile:Color=e.color
	for hand:float in [-1.,1.]:
		var x:Vector3=right*hand*size
		var y:=up*size
		var brow:=head+x*.38+y*.26
		var nose:=head-y*.59
		var horn:=head+x*.68+y*.32
		_facet(head+y*.42,brow,nose,profile,power*.41)
		_ray(brow,nose,.105,.052,SUN,power)
		_ray(brow,head+y*.42,.112,.07,GOLD,power)
		_ray(brow-y*.19,head+x*.09-y*.08,.088,.045,GOLD,power)
		_ray(head-y*.25,nose,.11,.031,SUN,power)
		# A pair of curled horns trace the outline of the battering ram.
		var last:=brow
		var n:=8 if low else 14
		for j in range(1,n+1):
			var u:=float(j)/n
			var angle:=2.84-u*6.02
			var p:=horn+(x*cos(angle)+y*sin(angle))*(.51-.36*u)
			_ray(last,p,.176-.11*u,.16-.12*u,profile,power)
			last=p
		var tail:=a.lerp(b,maxf(0.,strike-.61))
		_ray(tail+x*.31,head+x*.74,.009,.14,GOLD,power*.61)
		_ray(tail-y*.46,head+x*.62-y*.31,.012,.084,SUN,power*.84)
	if t>.24:
		for j in (6 if low else 12):
			var outward:=_flat(j*2.4)
			var at:=b+outward*(.48+(t-.24)*(1.4+.47*cos(j*6.1)))
			_ray(at+view*.46,at+view*.46+outward*.44,.083,.002,GOLD,power)

func _crescent(e,t:float,low:bool):
	var a:Vector3=e["from"]
	var b:Vector3=e.to
	var dir:=a.direction_to(b)
	if dir.is_zero_approx():dir=right
	var wing:=dir.cross(view).normalized()
	if wing.is_zero_approx():wing=up
	wing=(wing+up*.22).normalized()
	var power:=1.-smoothstep(.53,1.,t)
	var n:=10 if low else 18
	var progress:=1.-pow(1.-t,3.)
	for j in (1 if low else 3):
		var lead:=a.lerp(b,maxf(0.,progress-j*.17))+view*.3
		var last:=lead
		var back:=lead
		for k in n+1:
			var u:=float(k)/n
			var bow:=sin(PI*u)
			var edge:=lead+wing*((u-.5)*3.13)+dir*(bow*1.3-.87)
			var inner:=edge-dir*(bow*.46)
			if k>0:
				if j==0:
					_facet(last,edge,inner,e.color,.39*power)
					_facet(last,inner,back,BLUE,.48*power)
					_ray(back,inner,.07,.065,CYAN,power*.73)
				_ray(last,edge,.09+bow*.08,.084+bow*.08,e.color,power/(j+1.))
			last=edge
			back=inner
	for side:float in [-1.,1.]:
		var tail:Vector3=wing*.78*side
		_ray(a+tail*.21,a.lerp(b,progress)+tail,.009,.063,CYAN,power*.74)

func _redoubt(e,t:float,low:bool):
	if not is_instance_valid(e.source):return
	var center:Vector3=e.source.position
	var age:float=e.max-e.life
	var rise:=smoothstep(.0,.29,age)
	var pulse:=(.47+.45*(1.-smoothstep(.26,.82,age))+.08*cos(age*6.))*smoothstep(0.,.52,e.life)
	var red:Color=e.color
	# A mobile wall of kite shields. The emblem actually travels around
	# the body, so the hero occludes the far side.
	for i in 3:
		var angle:=TAU*i/3.+age*1.4+.42
		var p:=center+_radial(angle)*(1.33-.23*rise)+Vector3.UP*(.17+.94*rise+.08*sin(i*3.1+age*4.))
		var x:=_radial(angle+PI*.5)*.65
		var y:=Vector3.UP*.83
		var tip:=p-y
		var crest:=p+y
		for hand:float in [-1.,1.]:
			var edge:Vector3=p+x*hand+y*.66
			var knee:Vector3=p+x*.79*hand-y*.26
			_facet(crest,edge,knee,red,pulse*.32)
			_facet(crest,knee,tip,red,pulse*.21)
			_ray(crest,edge,.12,.108,GOLD,pulse)
			_ray(edge,knee,.111,.085,red,pulse)
			_ray(knee,tip,.088,.132,red,pulse)
			if not low:_ray(p+y*.16,p+x*hand*.47+y*.16,.086,.069,SUN,pulse)
		_ray(p+y*.62,p-y*.41,.093,.054,GOLD,pulse)
	if e.heal and age<1.1:
		for i in (3 if low else 6):
			var p:=center+_radial(i*2.4+age)*.89+Vector3.UP*(.52+fposmod(age*2.41+i*.64,2.19))
			_shard(p,right,.146,.062,Color("64ffae"),1.-t*3.6)
			_shard(p,up,.21,.074,Color("64ffae"),1.-t*3.6)

func _lance(e,t:float,low:bool):
	var a:Vector3=e["from"]
	var b:Vector3=e.to
	var d:=a.direction_to(b)
	if d.is_zero_approx():d=right
	var side:=d.cross(view).normalized()
	if side.is_zero_approx():side=right
	var progress:=smoothstep(.0,.37,t)
	var power:=1.-smoothstep(.4,.72,t)
	var tip:=a.lerp(b,progress)+d*.38+view*.37
	var hilt:=tip-d*1.32
	var tail:=a.lerp(hilt,progress*.29)
	_ray(tail,hilt,.036,.24,BLUE,power)
	_ray(tail,tip,.033,.135,CYAN,power)
	for hand:float in [-1.,1.]:
		var fin:Vector3=hilt+side*hand*.37
		_facet(fin,tip,hilt+d*.23,BLUE if hand<0. else CYAN,power*.64)
		_ray(fin,tip,.133,.028,e.color,power)
		_ray(fin,hilt+d*.24,.078,.13,BLUE,power)
		_ray(hilt+side*.19*hand,tail+side*.29*hand,.086,.004,BLUE,power)
	if t<.23:return
	# The tip splinters into a six-armed snowflake on contact.
	var frost:=(1.-smoothstep(.56,.98,t))*smoothstep(.23,.38,t)
	var extent:=.32+1.14*smoothstep(.21,.64,t)
	for i in 6:
		var arm:=_flat(i*PI/3.+.12)
		var start:=b+view*.48
		var end:=start+arm*extent
		_ray(start,end,.158,.017,CYAN,frost)
		for j in (1 if low else 2):
			for hand:float in [-1.,1.]:
				var knot:=start.lerp(end,.39+j*.25)
				var branch:=knot+_flat(i*PI/3.+.12+.84*hand)*extent*.28
				_ray(knot,branch,.079,.013,e.color,frost)

func _satellites(e,t:float,low:bool):
	if e.get("shot",false):
		var a:Vector3=e["from"]
		var b:Vector3=e.to
		var last:=a
		var head:=minf(1.,.14+t*2.1)
		var power:=1.-smoothstep(.42,1.,t)
		for j in 9:
			var u:=maxf(.0,head-.76+j*.095)
			var p:=a.lerp(b,u)+up*(.56*sin(PI*u))
			if j:_ray(last,p,j*.016,(j+1)*.016,e.color,power)
			last=p
		_shard(last,up,.54,.29,e.color,power)
		_shard(last,right,.45,.23,CYAN,power)
		return
	if not is_instance_valid(e.source):return
	var age:float=e.time
	var center:Vector3=e.source.position
	var power:=smoothstep(.0,.47,e.life)
	var n:=8 if low else 14
	for i in range(3-e.remaining,3):
		var orb:=center+satellite(age,i)
		var tail:=orb
		for j in range(1,n+1):
			var u:=float(j)/n
			var at:=center+satellite(maxf(0.,age-u*.48),i)
			_ray(tail,at,.123*(1.06-u),.112*(1.-u),e.color,power*(1.-u*.75))
			tail=at
		var plane:=(_flat(i*1.33+age*.74)+view*.31).normalized()
		var height:=plane.cross(view).normalized()
		var prev:=orb+plane*.309
		for j in range(1,n+1):
			var angle:float=TAU*j/n
			var edge:=orb+plane*cos(angle)*.309+height*sin(angle)*.278
			_facet(prev,edge,orb,e.color,.39*power)
			_ray(prev,edge,.064,.064,e.color,power)
			prev=edge
		_ray(orb-plane*.46,orb+plane*.46,.065,.059,CYAN,power)
		_shard(orb,up,.23,.19,Color("d587ff"),power)

func _supernova(e,t:float,low:bool):
	var center:Vector3=e.to
	var r:float=e.radius
	var swell:=1.-pow(1.-t,4.)
	var power:=1.-smoothstep(.32,.95,t)
	var hot:=1.-smoothstep(.11,.68,t)
	var rim:Color=CYAN if e.boost else GOLD
	# Funnel embers into the core, then release a wave along the ground
	# and curling loops of plasma in a second, tilted plane.
	var n:=18 if low else 32
	for layer in 2:
		var last:=center
		var outer:=center
		var width:=.135 if layer else .084
		var radius:float=r*(swell if layer==0 else .46+.3*sin(t*PI))
		for i in n+1:
			var a:float=TAU*i/n+t*.58
			var d:=_radial(a)
			var p:Vector3
			if layer==0:p=e.foot+Vector3.UP*.143+d*radius
			else:
				var axis:Vector3=_flat(a+.62)*.76+view*cos(a)*.54
				p=center+axis*radius*(.92+.15*cos(6.*a+t*8.))
			var edge:=p+_flat(a+.78)*(.28+.21*sin(a*6.))
			if i:
				_ray(last,p,width,width,rim if layer==0 else e.color,power)
				if layer==1:
					_facet(last,p,center,SUN,.18*hot)
					_ray(outer,edge,.064,.079,rim,power*.67)
			last=p
			outer=edge
	for i in (9 if low else 18):
		var angle:=TAU*i/(9. if low else 18.)+t*.37
		var d:Vector3=(_flat(angle)+view*sin(angle*3.)*.33).normalized()
		var reach:=r*(.73+.18*cos(i*5.1))*swell
		var p:=center+d*reach
		var q:=center+d*reach*.29
		var heat:Color=rim if i%3==0 else e.color
		_ray(q,p,.168,.026,heat,power*.85)
		_ray(p,p+d*.37,.104,.004,heat,power)
		if not low:
			var flare:=center+d*reach*.68+up*(.36+.23*sin(i*3.27))
			_facet(q,p,flare,e.color,power*.26)
			_ray(flare,p,.046,.008,GOLD,power)
	for i in 4:_shard(center+view*.52,_flat(i*PI/4.),1.24*hot,.35,SUN,hot)

func _grapple(e,t:float,low:bool):
	if not is_instance_valid(e.source):return
	var a:Vector3=e.source.position+Vector3.UP*1.19
	var b:Vector3=e.to
	var f:=smoothstep(.0,.24,t)*(1.-smoothstep(.79,1.,t))
	var end:=a.lerp(b,f)+view*.21
	var axis:=a.direction_to(end)
	var normal:=axis.cross(view).normalized()
	if normal.is_zero_approx():normal=up
	var n:=clampi(ceili(a.distance_to(end)*3.63),3,22)
	var sag:=.38-.31*sin(f*1.31)
	var power:=1.-smoothstep(.68,1.,t)
	var last:=a
	for i in range(1,n+1):
		var u:=float(i)/n
		var p:=a.lerp(end,u)-Vector3.UP*(sag*sin(u*PI))
		if i%2==0 or low:_ray(last,p,.077,.078,SUN,power)
		else:
			var link:=last.lerp(p,.5)
			for side:float in [-1.,1.]:
				var edge:Vector3=link+normal*.087*side
				_ray(last,edge,.052,.058,e.color,power)
				_ray(edge,p,.057,.054,e.color,power)
		last=p
	# The open barbed flukes swing shut as the chain goes taut.
	var scale:=.89-.38*smoothstep(.21,.74,t)
	var root:=end-axis*.37
	var tip:=end+axis*.46
	_ray(root,tip,.17,.055,e.color,power)
	for side:float in [-1.,1.]:
		var elbow:Vector3=end+normal*side*scale*.62
		var barb:Vector3=elbow-axis*.38-normal*side*scale*.23
		_ray(tip,elbow,.116,.139,GOLD,power)
		_ray(elbow,barb,.143,.033,e.color,power)
		_facet(tip,elbow,end,e.color,power*.56)

func _powder(e,t:float,low:bool):
	var base:Vector3=e.foot+Vector3.UP*.115
	if not e.get("burst",false):
		# Four toothed brass plates close over the fuse during arming.
		var progress:=smoothstep(.0,.36,e.time)
		var power:float=(.73+.21*sin(e.time*10.))*smoothstep(.0,.43,e.life)
		var n:=4 if low else 7
		for i in 4:
			var angle:=PI*.5*i+.19
			var p:=base+_radial(angle)*(.73-.27*progress)
			var chord:=_radial(angle+PI*.5)*.28
			var tooth:=base+_radial(angle)*(.45-.21*progress)+up*(.39-.26*progress)
			_facet(p-chord,p+chord,tooth,e.color,.56*power)
			_ray(p-chord,tooth,.087,.069,GOLD,power)
			_ray(p+chord,tooth,.087,.069,GOLD,power)
			var prior:Vector3=base+_radial(angle)*e.radius
			for j in range(1,n+1):
				var point:Vector3=base+_radial(angle+float(j)*1.09/n)*e.radius
				_ray(prior,point,.084,.072,e.color,power)
				prior=point
		var fuse:=base+Vector3.UP*(.32+sin(e.time*7.)*.08)
		_shard(fuse,right,.38,.11,e.color,power)
		_shard(fuse,up,.26,.103,GOLD,power)
		return
	var power:=1.-smoothstep(.39,1.,t)
	var count:=11 if low else 21
	for i in count:
		var d:=_radial(i*2.4)
		var speed:float=(.43+.53*absf(cos(i*2.17)))*e.radius
		var h:=1.67+.84*sin(i*7.2)
		var fade:=maxf(0.,t-.18)
		var head:=base+d*speed*t+Vector3.UP*h*4.*t*(1.-t)
		var tail:=base+d*speed*fade+Vector3.UP*h*4.*fade*(1.-fade)
		_ray(tail,head,.063,.137,e.color,power)
		_shard(head,d,.18,.133,GOLD,power)
		if i%3==0:
			var tip:Vector3=base+d*e.radius*smoothstep(.0,.51,t)
			_ray(base,tip,.278,.012,SUN,power)

func _verdict(e,t:float,low:bool):
	var focus:Vector3=e.to+view*.59
	var power:=1.-smoothstep(.47,.9,t)
	var tint:Color=Color("8ffc4b") if e.boost else e.color
	# Two hinged knives close from opposite sides. Poison puts a green edge
	# on the second blade, leaving the two cuts recognisable in silhouette.
	for hand:float in [-1.,1.]:
		var u:=smoothstep(.0,.49,t if hand<0. else t-.076)
		var axis:=_flat(PI*.5+hand*(.09+.78*u))
		var side:=axis.cross(view).normalized()
		var crossing:Vector3=focus+right*hand*1.18*(1.-u)
		var root:=crossing-axis*1.16
		var tip:=crossing+axis*1.46
		var edge:=root+side*.22*hand
		var color:Color=e.color if hand<0. else tint
		_facet(root,tip,edge,color,power*.85)
		_ray(root,tip,.14,.04,color,power)
		_ray(edge,tip,.132,.032,color,power)
		_ray(root+side*.33,root-side*.33,.09,.088,GOLD,power)
		_ray(root,root-axis*.49,.122,.086,Color("b54dff"),power)
		if not low:
			var echo:Vector3=right*hand*.42
			_ray(root+echo,tip+echo,.086,.018,color,power*.58)
	if t>.26:
		for i in (5 if low else 11):
			var dir:=_flat(i*2.4)
			var p:=focus+dir*maxf(0.,t-.26)*2.
			_ray(p,p+dir*.43,.092,.004,tint,power)
