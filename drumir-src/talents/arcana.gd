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
	mesh.surface_set_uv(Vector2(x,0.))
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

# The bright leader and short branches use a deterministic noise sequence.
# Never consume the simulation's random stream when redrawing a paused cast.
func lightning(e:Dictionary,low:bool):
	var age:float=e.max-e.life
	var hop:int=e.hop
	if is_instance_valid(e.source):
		e.from=e.source.cast_origin() if hop==0 else e.source.position+e.start_offset
	if is_instance_valid(e.target):e.to=e.target.position+e.offset
	var a:Vector3=e.from
	var b:Vector3=e.to
	var time:=age-hop*.075
	# Every link deals its damage immediately. A faint connection is
	# visible at once, followed by a flash travelling down the chain.
	var pulse:=.28 if time<0. else 1.-smoothstep(.06,.43,time)
	var flare:=maxf(0.,1.-absf(time-.215)*15.)
	pulse=maxf(pulse,.86*flare)
	if pulse<.005:return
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
		var width:=(.178-hop*.014)*(.58+.42*pulse)
		_ray(last,at,width,width,BLUE,pulse)
		if not low:_ray(last,at,width*.49,width*.49,CYAN,pulse*.78)
		if j%4==2 and j<count and not low:
			var tip:=at+side*(.32+.19*sin(phase))*signf(bend)+chord.normalized()*.19
			var elbow:=at.lerp(tip,.49)+up*.12
			_ray(at,elbow,.073,.05,CYAN,.78*pulse)
			_ray(elbow,tip,.05,.005,BLUE,.71*pulse)
		last=at
	# Crawl around the struck body rather than ending in another floor ring.
	for j in (3 if low else 6):
		var axis:=right*cos(j*2.4+seed)+up*sin(j*2.4+seed)
		var elbow:=b+axis*.28+view*.32
		_ray(b+view*.26,elbow,.082,.064,CYAN,pulse)
		_ray(elbow,elbow+axis*.27-up*.18,.064,.003,BLUE,pulse)

func _radial(angle:float)->Vector3:
	return Vector3(cos(angle),0.,sin(angle))

func starlight(e:Dictionary,low:bool):
	var t:=clampf(1.-e.life/e.max,0.,1.)
	if t<.47 and is_instance_valid(e.target):
		e.foot=e.target.position
		e.to=e.foot+e.offset
	var foot:Vector3=e.foot+Vector3.UP*.088
	var focus:Vector3=e.to
	var charged:bool=e.charged
	var power:=1.-smoothstep(.27,.89,t)
	var bloom:=1.-smoothstep(.11,.66,t)
	var width:=(.16+bloom*.33)*(1.27 if charged else 1.)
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
			var q:=foot.lerp(top,u)+_radial(angle)*(.23+.29*bloom)*sin(u*PI)
			_ray(prev,q,.044,.044,CYAN if charged and arm==0 else GOLD,power*.84)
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
	if not is_instance_valid(e.target):return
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
