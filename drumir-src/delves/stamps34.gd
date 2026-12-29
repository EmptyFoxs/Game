extends "res://craft24/geometry.gd"
# The presses are flush with the floor. They share the gallery light field,
# contact shading and occlusion cut. No extra collision on either approach.
const BLUE=Color("40828f")
const WAX=Color("bd4439")
const JADE=Color("7ad7b6")
var layer:MeshInstance3D
var slides:=[]
var tier:=-1
var clock:=false
var first:=0
var strikes:=[.0,.0]
var sockets:=[]
var gates:=[]
var facets:int

func fit(l):
	clock=l.chamber.clock
	first=l.chamber.first_stamp(l)
	rng.seed=341280
	for i in 2:
		var key:String=l.chamber.Art.CONTROLS[i]
		var q:Vector2=l.sites[key].pos
		sockets.append(Vector3(q.x,0,q.y))
		strikes[i]=float(l.done(key))
		var part:MeshInstance3D=l.hollows._mesh(l.root,_punch(i),"Клеймо"+str(i))
		slides.append(part)
		if clock:
			var pin:MeshInstance3D=l.hollows._mesh(l.root,_stopper(),"Стопор"+str(i))
			gates.append(pin)
			var v:Vector2=l.chamber.Art.RAILS[i*2]
			pin.position=Vector3(v.x,0,v.y)
		_pose(i)
	refresh(l)

func refresh(l):
	var quality:int=l.g.detail_quality()
	if quality==tier:return
	tier=quality
	if tier==0:
		if layer:layer.hide()
		return
	rich=tier==3
	facets=[0,8,12,16][tier]
	frame=Transform3D.IDENTITY
	rng.seed=l.region*5984+l.level*641+l.data.layout*37+64345
	_empty()
	for i in 2:
		frame.origin=sockets[i]
		_socket(i)
	if clock:_clock()
	else:_secret(l.sites.lock.pos)
	if not layer:layer=l.hollows._mesh(l.root,finish(),"Клейма")
	else:layer.mesh=finish()
	layer.show()

func _empty():
	_vert=PackedVector3Array()
	_norm=PackedVector3Array()
	_tint=PackedColorArray()
	_uv=PackedVector2Array()
	_idx=PackedInt32Array()

func _punch(i:int)->ArrayMesh:
	_empty()
	band(0,0,-.21,.409,.21,BRASS,METAL,18)
	band(0,0,.0,.373,.019,BLUE if clock else WAX,GLASS,18)
	if clock:
		for s in S:
			box(.081*s,.035,0,.079,.024,.416,IVORY,CLOTH)
	elif not i:
		# A beetle in sealing wax, its two wing cases meeting on a ridge.
		jewel(0,.047,-.159,.072,IVORY)
		for s in S:
			stone(Vector3(s*.072,.04,.036),Vector3(.063,.051,.141),BRASS,METAL,8,.0)
			for j in 3:
				var p:=Vector3(s*.101,.041,(j-1)*.067)
				rod(p,p+Vector3(.127*s,0,(j-1)*.1),.018,IVORY,METAL)
	else:
		ring(0,-.147,.034,.112,.034,.058,IVORY,METAL,14)
		box(.0,.041,.11,.067,.027,.335,IVORY,METAL)
		for j in 2:box(.056,.041,.14+j*.091,.126,.032,.048,IVORY,METAL)
	return finish()

func _stopper()->ArrayMesh:
	_empty()
	for s in S:
		for j in 6:
			var z:=(j-2.5)*.477
			box(s*.426,.0,z,.16,.057,.463,IRON,METAL)
			rod(Vector3(.49*s,.031,z-.17),Vector3(.37*s,.031,z+.17),.041,JADE,GLASS)
	return finish()

func _pose(i:int):
	var t:=smoothstep(0.,1.,strikes[i])
	slides[i].position=sockets[i]+U*(.19-.162*t)
	slides[i].rotation.y=PI*t
	if clock:gates[i].position.y=lerpf(-.12,.095,t)

func move(l,i:int):
	l.g.ring(l.sites[l.chamber.Art.CONTROLS[i]].pos,.82,JADE,.45)
	if clock:l.g.ring(l.chamber.Art.RAILS[2*i],1.37,JADE,.66)

func advance(l,dt:float):
	refresh(l)
	for i in 2:
		if strikes[i]<1. and l.done(l.chamber.Art.CONTROLS[i]):
			strikes[i]=minf(1.,strikes[i]+dt*2.3)
			_pose(i)

func _socket(i:int):
	ring(0,0,.02,.56,.088,.478,BRONZE,METAL,facets*2)
	ring(0,0,.088,.478,.045,.405,IRON,METAL,facets*2)
	for j in 12:
		var p:=polar(0,.089,0,.482,TAU*j/12.)
		jewel(p.x,p.y,p.z,.031,BRASS)
	for j in (1 if i==first or clock else 2):
		box(j*.105,.043,.681,.071,.044,.221,IVORY,CLOTH)

func _clock():
	# Three glass ribs, raised crowns and paired bypass lanes. The tooth
	# fields stay fully visible. Only the side brakes can be engaged.
	for i in 3:
		frame=Transform3D.IDENTITY
		# The first niche is west, local negative Z points east at -π/2.
		frame.basis=Basis(U,(1-i)*PI*.5)
		for s in S:
			var x:float=s*1.05
			for j in 8:
				var z:=-2.06-j*.34
				var p:=Vector3(x,.04,z)
				var tip:=p-Z*.13
				for side in S:
					rod(tip,p+X*.116*side,.023,BRASS if i==1 else BLUE,GLASS)
			var base:=Vector3(s*1.12,2.27,-7.52)
			var curve:=PackedVector3Array()
			var widths:=PackedFloat32Array()
			for j in 9:
				var a:=PI*.5*j/8.
				curve.append(base+Vector3(-s*1.12*(1.-cos(a)),1.29*sin(a),.111*sin(a)))
				widths.append(.122+.036*cos(4*a))
			stem(curve,widths,BRASS,METAL,facets,.087)
			for j in (6 if rich else 3):
				var p:=curve[j+1]+Z*.091
				rod(p,p-U*(.31+.22*cos(j*2.)),.091,BLUE,GLASS,6,.0)
			rod(Vector3(s*.37,.35,-6),Vector3(s*.6,1.17,-6),.057,BRASS,METAL,8,.013)
		for k in i+1:jewel(.237*(k-.5*i),2.93,-7.34,.098,JADE,LIGHT)
		for side in S:
			box(0,.066,-3.+side*.597,3.12,.028,.085,WAX,GLASS)
		for k in 9:
			var j:=TAU*k/9.
			var p:=polar(0,.064,-6,.544,j)
			rod(p,p+U*(.19+.117*sin(2*j)),.075,BRONZE,METAL,6,.026)

func _secret(at:Vector2):
	frame=Transform3D(Basis.IDENTITY,Vector3(at.x,0,at.y))
	# Bent brass keeper with an escutcheon over the chest. The conduits
	# lead from the stamps back to the correct end bay, even if mirrored.
	for i in 2:
		var p:Vector3=sockets[i]-frame.origin
		var mid:=Vector3(.0,.0,-1.)-frame.origin
		for seg in 2:
			var a:Vector3=p if seg==0 else mid
			var b:Vector3=mid if seg==0 else Vector3.ZERO
			var n:=int(a.distance_to(b)/.38)
			for k in range(2,n):
				var q:=a.lerp(b,float(k)/n)
				var r:=a.lerp(b,(k+.84)/n)
				var side:=U.cross(q.direction_to(r))*.061
				if seg:side*=1.84
				q+=U*.031+side*(i*2.-1.)
				r+=U*.031+side*(i*2.-1.)
				rod(q,r,.026,BRASS if i==first else BLUE,METAL)
	for s in S:
		var base:=Vector3(s*1.13,.0,-1.78)
		for k in 4:
			var p:=base+U*(.36+.442*k)
			ashlar(p,Vector3(.238,.094,.242),.043,vary(BRONZE),METAL)
			jewel(p.x,p.y,p.z+.26,.076,BRASS)
		var pipe:=PackedVector3Array([base+U*1.78,base+U*2.48,Vector3(s*.916,2.86,-1.71),Vector3(s*.55,3.1,-1.71),Vector3(0,3.21,-1.71)])
		stem(pipe,PackedFloat32Array([.089,.129,.16,.116,.07]),IRON,METAL,facets,.069)
		if tier>1:
			for j in 7:
				var t:=j/6.
				var p:=Vector3(s*(1.07-.64*t),2.36-.31*sin(PI*t),-1.4)
				jewel(p.x,p.y,p.z,.071,BRASS if j%2 else BRONZE)
	for j in 14:
		var a:=TAU*j/14.
		var p:=Vector3(sin(a)*.429,2.497+cos(a)*.429,-1.435)
		var q:=Vector3(sin(a+TAU/14.)*.429,2.497+cos(a+TAU/14.)*.429,-1.435)
		rod(p,q,.061,BRASS,METAL,6)
	rod(Vector3(0,2.72,-1.435),Vector3(0,2.18,-1.435),.12,IRON,METAL,8,.027)
