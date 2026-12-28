extends RefCounted

# Keep the isometric bearing used by movement, radar and touch targeting.
# The eye travels over the shell, not through it. The near side of the room
# cuts away along the sight line, including when no room exists behind us.
var pitch:=0.
var ceiling:=0.
var _pressure:=0.
var _service:=Vector2.ZERO

func prepare(area:Node3D,service:Vector2):
	_service=service
	_pressure=0.
	pitch=0.
	ceiling=0.
	# Rooms and galleries are batched meshes. Include the tallest generated
	# arch, wall cap or chimney in this level only, with near-plane clearance.
	for part in area.get_children():
		if part is MeshInstance3D and part.mesh:
			var box:AABB=part.transform*part.get_aabb()
			ceiling=maxf(ceiling,box.end.y)

func _near_wall(nav,p:Vector2,axis:Vector2)->float:
	# Probe along the bottom of the camera boom. Fall off across the edge
	# of each obstacle rather than toggling as a single ray grazes a corner.
	# Use the live wall list so pulling the lever immediately clears the gate.
	var border:Rect2=nav.bounds
	var edge:=minf((border.end.x-p.x)/axis.x,(border.end.y-p.y)/axis.y)
	var pressure:=1.-smoothstep(.45,3.45,edge)
	var probe:=p+axis*1.48
	for box:Rect2 in nav.walls:
		if box.end.x<p.x-.63 or box.end.y<p.y-.63 or box.position.x>p.x+3.4 or box.position.y>p.y+3.4:continue
		var q:=probe.clamp(box.position,box.end)
		var v:=q-p
		var along:=axis.dot(v)
		var across:=absf(axis.cross(v))
		var weight:=smoothstep(-.2,.41,along)*(1.-smoothstep(1.37,3.41,along))
		pressure=maxf(pressure,weight*(1.-smoothstep(.37,1.56,across)))
	return pressure

func frame(nav,p:Vector2,away:Vector3,zoom:float,spread:float,dt:float)->float:
	var weight:=_near_wall(nav,p,Vector2(away.x,away.z))
	_pressure=lerpf(_pressure,weight,1.-exp(-dt*6.))
	# Give distant opponents their full fighting distance, even when the
	# player's back is against a wall. The pitch still clears the parapet.
	var fight:=smoothstep(1.5,5.5,spread)
	pitch=_pressure*lerpf(.224,.115,fight)
	var scale:=.91 if nav.tunnels else .78
	var close:=maxf((.36 if nav.tunnels else .34)+zoom*.32,zoom*(scale-.086*_pressure))
	return lerpf(close,zoom,fight)

func target(hero:Vector3,point:Vector3,tunnels:bool)->Vector3:
	# Don't let the look-ahead centre on the next room when following a bend.
	if tunnels:return point.lerp(hero+Vector3.UP*.85,_pressure*.42)
	var seat:=Vector3(_service.x,1.04,_service.y)
	var interest:=1.-smoothstep(.75,3.32,hero.distance_to(seat))
	return point.lerp(hero+Vector3.UP*.87,.48).lerp(seat,.31*interest)

func clear_eye(point:Vector3,offset:Vector3,right:Vector3)->Vector3:
	var boom:=offset.rotated(right,-pitch)
	# The camera near plane is at .18 m. Allow for the corners of the
	# frustum on wide phones, the tremor of an impact and the moving grille.
	boom.y=maxf(boom.y,ceiling+.57-point.y)
	return boom
