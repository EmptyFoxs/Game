extends RefCounted

# Use the existing additive batch. Each school has a different silhouette
# even with the colour information removed. Markers live in world space.
static func _point(p:Vector2,height:=.091)->Vector3:
	return Vector3(p.x,height,p.y)

static func _strip(mesh:ImmediateMesh,a:Vector3,b:Vector3,width:float,color:Color):
	var edge:=(b-a).normalized().cross(Vector3.UP)*width
	mesh.surface_set_color(color)
	mesh.surface_set_uv(Vector2(.2,.5))
	mesh.surface_add_vertex(a-edge)
	mesh.surface_add_vertex(b-edge)
	mesh.surface_add_vertex(b+edge)
	mesh.surface_add_vertex(b+edge)
	mesh.surface_add_vertex(a+edge)
	mesh.surface_add_vertex(a-edge)

static func lane(fx,f,t:float,impact:=false):
	var h:Dictionary=f.hunt
	var charging:bool=h.role=="bison"
	var a:Vector3=fx.game.floor_pos(h.origin,.12)
	var axis:=_point(f.dir,0.)
	var b:Vector3=fx.game.floor_pos(h.origin+f.dir*h.range,.12)
	var side:=axis.cross(Vector3.UP)
	var width:float=f.reach
	var ink:Color=h.color
	var mesh:ImmediateMesh=fx.ribbons
	var alpha:=smoothstep(.0,.13,t)
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,fx.silk)
	if not impact:
		_strip(mesh,a,b,width,Color(ink,(.07+.102*t)*alpha))
		for s in [-1.,1.]:
			var edge:Vector3=side*s*width
			_strip(mesh,a+edge,b+edge,.022,Color(ink,(.63+.34*t)*alpha))
		_strip(mesh,b+side*width,b-side*width,.022,Color(ink,alpha*.64))
		if charging:
			# Arrowheads advance down the entire charge lane. No circle
			# overlaps or dead zones between marks.
			for i in 5:
				var u:=fposmod(i*.2+t*.55,.998)
				var tip:=a.lerp(b,u)
				for s in [-1.,1.]:
					var wing:Vector3=tip+side*s*.48-axis*minf(.31,u*h.range)
					_strip(mesh,wing,tip,.045,Color(ink,sin(u*PI)*alpha*.96))
	if not charging:
		var eye:Vector3=f.node.creature._trunk.global_transform*Vector3(0,.14,-.41)
		var target:=b+Vector3.UP*.46
		if impact:
			_strip(mesh,eye,target,.325,Color(ink,.46*t))
			_strip(mesh,eye,target,.083,Color("fff9da",t))
		else:_strip(mesh,eye,target,.016+.026*t,Color(ink,alpha*(.13+.57*t)))
	mesh.surface_end()

static func pool(fx,h,r:float):
	var mesh:ImmediateMesh=fx.ribbons
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,fx.silk)
	var origin:Vector3=fx.game.floor_pos(h.spot,.12)
	var ink:Color=h.color
	var fade:=smoothstep(0.,.33,h.pool)
	for i in 10:
		var u:=fposmod(i*.283+fx.clock*.81,1.)
		var axis:=Vector3.RIGHT.rotated(Vector3.UP,i*2.4)
		var p:=origin+axis*r*(.16+.069*i)
		var q:=p+Vector3.UP*(u*.58)
		_strip(mesh,q-axis*.037,q+axis*.037,.053,Color("d4ff68",fade*sin(u*PI)))
		_strip(mesh,p-axis*.127,p+axis*.127,.111,Color(ink,fade*(.16+.12*u)))
	mesh.surface_end()

static func tether(fx,f,ally):
	var mesh:ImmediateMesh=fx.ribbons
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,fx.silk)
	var a:Vector3=f.node.position+Vector3.UP
	var b:Vector3=ally.node.position+Vector3.UP*.81
	var last:=a
	var tint:Color=f.hunt.color
	for i in 10:
		var u:float=(i+1)*.1
		var p:=a.lerp(b,u)+Vector3.UP*(sin(PI*u)*.5)
		var glow:=.69+.29*cos(u*TAU-fx.clock*6.)
		_strip(mesh,last,p,.092,Color(tint,glow*.55))
		_strip(mesh,last,p,.028,Color("f0fffe",glow))
		last=p
	for i in 12:
		var p:=Vector3.RIGHT.rotated(Vector3.UP,TAU*i/12.)*.73
		var q:=p.rotated(Vector3.UP,TAU/12.)
		_strip(mesh,b+p,b+q,.024,Color(tint,.86))
	mesh.surface_end()
