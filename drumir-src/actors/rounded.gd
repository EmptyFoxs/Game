extends "res://light22/hero_mesh.gd"

# Medium and Ultra share this variant of the original Regalia mesh.
# All measurements are in joint-space mm. The original skin, per-actor
# palette, rune charge and existing draw are preserved.
var field34:=false

static func shape(source:MeshInstance3D,kind:String,race:int,fitted:=false)->ArrayMesh:
	var key:=("field/" if fitted else "rounded/")+kind+str(race)
	if not cache.has(key):
		var atelier:=preload("res://actors/rounded.gd").new()
		atelier.skin=source.skin
		atelier.field34=fitted
		atelier._make(kind,race)
		cache[key]=atelier._bake()
	return cache[key]

# Only the central jewel is still pinned to the breast. The old attached
# fringe and fan were made for the rigid pauldrons of the court uniform.
func _gorget(kind:String):
	if field34:
		_bezel(Vector3(0,12,237),48.,63.,28.)
	else:
		super._gorget(kind)

# Three overlapping steel lames sit on the same curved form as the
# Ultra underlayer. Keeping a gap in the metal leaves the weave visible.
func _knight_lames(s:float):
	const ARC:=12
	for band in 3:
		for row in 7:
			var v:float=[0.,.19,.61,.89,.89,1.,1.][row]
			var rise:float=[11.,24.,32.,29.,29.,26.,7.][row]
			for j in ARC+1:
				var u:=float(j)/ARC
				var angle:float=(u-.5)*(2.55-.24*band+.2*v)
				var cut:=.048+.283*band+.298*v-.087*pow(absf(2.*u-1.),3.)*v
				var p:=_shell("hero",s,angle,cut)
				var a:=_shell("hero",s,angle+.002,cut)-p
				var b:=_shell("hero",s,angle,cut+.002)-p
				var n:=a.cross(b).normalized()*s
				p+=n*rise
				var normal23:Vector3=(n+b.normalized()*(1.8 if row==6 else v-.46)).normalized()
				var slot:=GOLD if row>=4 else (ENAMEL if band==1 else STEEL)
				_point(p,normal23,slot,.73 if row==6 else 1.)

			if row and row!=4:_join(ARC+1,s<0.)

# Raised rolled collar, sculpted on the moving mantle rather than the
# chest so that the lower garment still follows breathing and turning.
func _clasp(kind:String):
	super._clasp(kind)
	const STEPS:=16
	var seam:=PackedVector3Array()
	for j in 6:
		var angle:=lerpf(-1.23,1.21,j/5.)
		var relief:=30.*cos(angle)
		for k in STEPS+1:
			var u:=k/float(STEPS)
			var a:=(u-.5)*2.54
			var radius:=153.+relief+3.*sin(u*TAU*8.)
			var p:=Vector3(256.*sin(a),-41.-43.*sin(angle)+38.*absf(sin(a)),-radius*cos(a))
			var n:=Vector3(.67*sin(a)*cos(angle),-sin(angle),-cos(a)*cos(angle)).normalized()
			var slot:=7 if kind=="mage" else (9 if kind=="duelist" else 8)
			_point(p,n,slot,.96,Color(u,j/5.,.5).linear_to_srgb())
			if j==4:seam.append(p)
		if j:_join(STEPS+1)
	_welt(seam,Y,5.2)

# Keep the bow shoulder free. The archer has a scalloped hide guard over
# one shoulder; the worker has two rolled iron plates with a copper lip.
func _hunter_kit(kind:String,s:float,_reach:float):
	var hide:=kind=="archer"
	if hide and s>0.:
		_lashing()
		return
	var arcs:=20 if hide else 16
	for row in 6:
		var v:float=[0.,.34,.68,.875,.875,1.][row]
		for j in arcs+1:
			var u:=j/float(arcs)
			var angle:=(u-.5)*(3.36 if hide else 3.17)
			var p:=_cap(s,angle,v,hide)
			var a:=_cap(s,angle+.002,v,hide)-p
			var b:=_cap(s,angle,v+.002,hide)-p
			var n:=a.cross(b).normalized()*s
			var uv:=Color(u,v,.5).linear_to_srgb()
			if hide:
				_point(p,n,SOFT,.82+.18*cos(angle*19.),Color("b27d51"))
			elif row>=4:
				_point(p,n,METAL,.88,COPPER)
			else:
				_point(p,n,8,.78,uv)

		if row and row!=4:_join(arcs+1,s<0.)
	if not hide:
		for j in [3,8,13]:
			var a:float=(j/float(arcs)-.5)*3.17
			var p:=_cap(s,a,.87,false)
			var direction:=Vector3(s*.72,.54*cos(a),.57*sin(a)).normalized()
			_rod(p-direction*6.,p+direction*15.,13.,5.,GOLD,1.,Color.WHITE,6)

func _cap(s:float,a:float,v:float,hide:bool)->Vector3:
	var fray:float=(9.+16.*cos(a*19.))*v*v*v if hide else 0.
	var dome:=sin(PI*v)
	var x:=185.+v*(234. if hide else 262.)-21.*v*sin(a)*sin(a)+fray
	var height:=230.+30.*dome-72.*v*v
	var drop:=97.*v*v+fray
	var depth:=224.+22.*dome-54.*v*v
	return Vector3(s*x,121.+height*cos(a)-drop,23.+depth*sin(a))

func _lashing():
	var start:=Vector3(-172,-287,-302)
	var end:=Vector3(238,142,-367)
	var dir:=start.direction_to(end)
	var left:=dir.cross(Z).normalized()
	var up:=left.cross(dir)
	for twist:float in S:
		var last:=Vector3.ZERO
		for j in 13:
			var v:=j/12.
			var t:=.33+.56*v
			var a:=TAU*v*twist
			var p:=start.lerp(end,t)+(up*cos(a)+left*sin(a))*(73.+28.*t)
			if j:_face([last-dir*5.,p-dir*5.,p+dir*5.,last+dir*5.],SOFT,1.,BONE)
			last=p
