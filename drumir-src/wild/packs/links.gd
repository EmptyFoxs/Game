extends RefCounted

# One dynamic surface per manoeuvre. The warning geometry is derived from
# the locked cast positions, with a height sample for each section.
const S=preload("res://hunt/signals.gd")
const LIGHT=Color("fff5d8")
const SIDES=[-1.,1.]

static func _circle(g,mesh:ImmediateMesh,p:Vector2,r:float,t:float,ink:Color):
	for k in 22:
		var a:=Vector2.from_angle(TAU*k/22.)
		var b:=Vector2.from_angle(TAU*(k+1)/22.)
		var fill:=float(k)/22.<t
		var q:Vector3=g.floor_pos(p+a*r,.128)
		var n:Vector3=g.floor_pos(p+b*r,.128)
		S._strip(mesh,q,n,.043 if fill else .021,Color(LIGHT if fill else ink,.94))
		if k%2==0:
			var m:Vector3=g.floor_pos(p+a*(r-.12),.134)
			S._strip(mesh,m,q,.035,Color(ink,.96))

static func _lane(g,mesh:ImmediateMesh,ink:Color,from:Vector2,to:Vector2,r:float,t:float,dash:bool):
	var dir:=from.direction_to(to)
	var side:=dir.orthogonal()
	var length:=from.distance_to(to)
	var steps:=maxi(2,ceili(length*1.65))
	for k in steps:
		var a:=from.lerp(to,k/float(steps))
		var b:=from.lerp(to,(k+1.)/steps)
		var ca:Vector3=g.floor_pos(a,.118)
		var cb:Vector3=g.floor_pos(b,.118)
		S._strip(mesh,ca,cb,r,Color(ink,.07+.12*t))
		for s in SIDES:
			var q:Vector2=side*(r*s)
			if not dash and k%2==1:continue
			S._strip(mesh,g.floor_pos(a+q,.125),g.floor_pos(b+q,.125),.026,Color(ink,.82))
	for k in (4 if dash else 8):
		var u:=fposmod(k*(.25 if dash else .125)+t*.68,.998)
		var tip:=from.lerp(to,u)
		for s in SIDES:
			var base:Vector2=tip+side*s*r*.64-dir*minf(u*length,.33 if dash else .19)
			S._strip(mesh,g.floor_pos(base,.145),g.floor_pos(tip,.145),.046 if dash else .025,Color(LIGHT,sin(u*PI)))
	if dash:
		S._strip(mesh,g.floor_pos(to-side*r,.12),g.floor_pos(to+side*r,.12),.031,Color(ink,.91))

static func _braid(mesh:ImmediateMesh,a:Vector3,b:Vector3,t:float,clock:float,ink:Color):
	# Counter-rotating strands connect the two creatures above the grass.
	var along:=a.direction_to(b)
	var normal:=along.cross(Vector3.UP).normalized()
	var up:=normal.cross(along).normalized()
	for sign_ in SIDES:
		var prev:=a
		for j in 20:
			var u:=(j+1)/20.
			var phase:=u*TAU*2.-clock*5.1
			var pulse:=sin(u*PI)
			var p:Vector3=a.lerp(b,u)+up*pulse*.59
			p+=(up*sin(phase)+normal*cos(phase))*(sign_*.117*pulse)
			var lit:=.54+.44*cos(phase+sign_*1.63)
			S._strip(mesh,prev,p,.072+.018*t,Color(ink,.21+lit*.19))
			S._strip(mesh,prev,p,.014+.009*t,Color(ink.lerp(LIGHT,lit*.76),.84))
			prev=p

static func draw(fx,f:Dictionary):
	var link:Dictionary=f.pack.link
	if link.keys[0]!=f.pack.key or link.closed or link.time>=link.warning:return
	var t:float=link.time/link.warning
	var ink:Color=link.ink
	if link.mode==2:
		for mark in link.ends:fx.burn(mark,Vector2.DOWN,link.radius,1,t,ink)
	if not fx is Control:return
	var mesh:ImmediateMesh=fx.ribbons
	var g=fx.game
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,fx.silk)
	var a:Vector3=g.floor_pos(link.starts[0],1.16)
	var b:Vector3=g.floor_pos(link.starts[1],1.16)
	_braid(mesh,a,b,t,fx.clock,ink)
	for i in 2:
		var origin:Vector2=link.starts[i]
		var target:Vector2=link.ends[i]
		_circle(g,mesh,origin,.73,t,ink)
		if link.mode==2:
			_circle(g,mesh,target,link.radius,t,ink)
			var arc:=PackedVector3Array()
			for j in 11:
				var u:=j*.1
				arc.append(g.floor_pos(origin.lerp(target,u),.14+sin(PI*u)*.81))
				if j>0:S._strip(mesh,arc[j-1],arc[j],.02,Color(ink,.69))
		else:_lane(g,mesh,ink,origin,target,link.radius if link.mode==0 else .38,t,link.mode==0)
	mesh.surface_end()
