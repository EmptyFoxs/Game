extends RefCounted
## A short two-step stop in rig space. Neither rig moves its collision
## shape, emits another footfall or needs a timer node for this transition.
var support:=-1
var _start:=PackedVector3Array([Vector3.ZERO,Vector3.ZERO])
var _duration:=0.
var _time:=0.
var load:=0.
var progress:=0.

func begin(planted:Array,a:Vector3,b:Vector3,speed:float):
	_start[0]=a
	_start[1]=b
	support=0 if a.y<=b.y else 1
	if planted[0]!=planted[1]:support=0 if planted[0] else 1
	_duration=lerpf(.258,.346,smoothstep(.35,4.,speed))
	_time=0.
	progress=0.

func cancel():
	support=-1
	load=0.

func tick(dt:float):
	_time+=dt
	progress=minf(1.,_time/_duration)
	if progress>=1.:
		cancel()
		return
	# Signed load passes over the boot that bears the weight.
	load=sin(TAU*progress)*(1. if support==0 else -1.)

func phase(i:int)->float:
	return smoothstep(.5,1.,progress) if i==support else smoothstep(0.,.48,progress)

func place(i:int,target:Vector3,slope:=Vector2.ZERO)->Vector3:
	var t:=phase(i)
	var start:=_start[i]
	var shift:=Vector2(target.x-start.x,target.z-start.z).length()
	# Keep the sole clear when re-positioning a planted foot. An already
	# airborne foot can descend directly, without a second upward kick.
	var lift:=minf(.084,shift*.26)*4.*t*(1.-t)
	var p:=start.lerp(target,t)
	var floor_y:=target.y+slope.dot(Vector2(p.x-target.x,p.z-target.z))
	# A sprint includes flight. Seat the lower foot even when the last
	# sampled frame was between contacts, before the free leg comes down.
	if i==support:
		p.y=lerpf(start.y,floor_y,smoothstep(0.,.21,progress))
	p.y=maxf(p.y,floor_y+lift)
	return p
