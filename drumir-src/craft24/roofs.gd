extends "res://districts/manuscript.gd"
# Keep each workshop's existing layout, door, workbench and signs. Replace
# only its roof assembly, using the same local frame as the original roof.
var fine:=false

func _roof(a:float,b:float,y:float,h:float):
	if a<1.57 or purpose not in ["inn","house","stable","smithy","cellar","hall","cottage"]:
		super._roof(a,b,y,h)
		return
	match province:
		0,8,9,11,12,20,21,22,25:_scalloped(a,b,y,h)
		7:_pavilion24(a,b,y,h)
		10:_mesa(a,b,y,h)
		15:_lantern_roof(a,b,y,h)
		_:super._roof(a,b,y,h)

func _scalloped(a:float,b:float,y:float,h:float):
	var step:=9 if fine else 6
	var rise:=h*(1.314 if province==11 else .961)
	var snow:=province in [11,25]
	var slate:=Color("7899ac") if snow else (Color("85523a") if province==0 else roof)
	for side:float in S:
		var end:=Vector3(a*side,y,b)
		var top:=Vector3(0,y+rise,b)
		var across:=Vector3.FORWARD*b*2.
		var peak:=Vector3(0,y,b)
		var rib:=Vector3(.067*side,.071,0)
		for i in step:
			var t:=i/float(step)
			var f:=(i+1.)/step
			var low:=end.lerp(top,t)-Vector3.UP*.219*sin(t*PI)
			var high:=end.lerp(top,f)-Vector3.UP*.219*sin(f*PI)
			var lip:=low+rib
			var color:=SNOW if snow and i>0 else vary(slate,.816,1.098)
			face([lip,lip+across,high+across,high],color,TILE)
			face([low,low+across,lip+across,lip],color.darkened(.46),WOOD)
			for edge:float in [0.,1.]:
				var shift:=across*edge
				face([low+shift,high+shift,peak+shift],OAK,WOOD)
				rod(low+shift,high+shift,.124,BEAM,WOOD,9)
				rod(lip+shift,high+rib+shift,.046,BRONZE,METAL,8)
			if fine:
				for j in 7:
					var d:=across*(j+1.)/8.
					rod(lip+d,high+d,.031,BRONZE,METAL,6)
		rod(end,end+across,.144,BEAM,WOOD,10)
		for j in 9:
			var p:=end+across*(j+.5)/9.
			rod(p+Vector3.UP*.069,p-Vector3.UP*(.226+.13*absf(sin(j))),.094,SNOW if snow else BRONZE,GLASS if snow else METAL,8,.027)
		_portal(0,y+.102,b*side+.075*side,minf(.384,a*.157),rise*.53)
	var crest:=Vector3(0,y+rise+.082,b+.198)
	rod(crest,Vector3(0,crest.y,-crest.z),.153,BRONZE,METAL,14)
	for j in 13:
		var p:=Vector3(0,crest.y,lerpf(crest.z,-crest.z,j/12.))
		rod(p,p+Vector3.FORWARD*.084,.184,BRASS,METAL,12)

func _pavilion24(a:float,b:float,y:float,h:float):
	var r:=maxf(a,b)
	var segments:=6 if fine else 4
	for j in 48:
		var ca:=TAU*j/48.
		var cb:=TAU*(j+1)/48.
		var c:=IVORY if j%6<3 else cloth
		var p:=polar(0,y,0,r,ca)
		var q:=polar(0,y,0,r,cb)
		var v:=q-Vector3.UP*(.29 if (j+1)%3 else .147)
		var w:=p-Vector3.UP*(.29 if j%3 else .147)
		face([p,q,v,w],c,CLOTH)
		rod(v,w,.021,BRASS,METAL,6)
		for i in segments:
			var t:=(i+1.)/segments
			var radius:=r*(1.-t*.946)
			var z:=y+h*(t-.196*sin(t*PI))
			var m:=polar(0,z,0,radius,ca)
			var n:=polar(0,z,0,radius,cb)
			face([p,q,n,m],c,CLOTH)
			if j%6==0:rod(p,m,.033,BEAM,WOOD,7)
			p=m
			q=n
	band(0,0,y+h-.047,.241,.151,BRONZE,METAL,18)
	ring(0,0,y+h+.104,.213,y+h+.489,.033,BRASS,METAL,18)
	flag(.379,y+h+.488,0,.653,.419,cloth)

func _mesa(a:float,b:float,y:float,h:float):
	var clay:=Color("c7673f")
	box(0,y+.084,0,a*2.,.193,b*2.,clay)
	for side:float in S:
		for j in 13:
			var x:=(j-6)*a*.154
			var size:=.245+.091*cos(j*1.047)
			box(x,y+.173+size*.5,b*side,a*.151,size,.247,vary(clay))
			box(x,y+.203+size,b*side,a*.157,.067,.266,IVORY)
			rod(Vector3(x,y-.112,b*side*.848),Vector3(x,y-.112,side*(b+.29)),.076,BEAM,WOOD,10)
			box(a*side,y+.293,(j-6)*b*.154,.245,.27,b*.15,clay)
		var p:=Vector3(a*side*.743,y,-b*.521)
		rod(p,p+Vector3.UP*h*1.27,.263,clay,STONE,18,.191)
		band(p.x,p.z,y+h*1.26,.24,.079,IVORY,STONE,18)
		band(p.x,p.z,y+h*1.337,.178,.018,SOOT,WOOD,18)
		var base:=Vector3(a*side*.62,y+.183,b*.49)
		rod(base,base+Vector3.UP*h*.91,.088,OAK,WOOD,10)
	var n:=12 if fine else 8
	for i in n:
		var x:=(2.*i/n-1.)*a*.65
		var x2:=(2.*(i+1)/n-1.)*a*.65
		var p:=Vector3(x,y+.183+h*(.754+.16*pow(x/(a*.65),2)),b*.53)
		var q:=Vector3(x2,y+.183+h*(.754+.16*pow(x2/(a*.65),2)),b*.53)
		var offset:=Vector3(0,.296,-b*.96)
		face([p,q,q+offset,p+offset],cloth if i%2 else IVORY,CLOTH)
		rod(p,q,.03,BRASS,METAL,6)

func _lantern_roof(a:float,b:float,y:float,h:float):
	var slate:=Color("374052")
	box(0,y+.072,0,a*2.,.184,b*2.,slate)
	var n:=24 if fine else 16
	for j in 3:
		var x:=(j-1)*a*.64
		var z:=-b*.212 if j==1 else b*.071
		var radius:=a*(.535 if j==1 else .386)
		var tall:=h*(1.746 if j==1 else 1.128)
		for k in 8:
			var t:=k/8.
			var f:=(k+1.)/8.
			var width:=radius*(1.-pow(t,1.59))
			var span:=radius*(1.-pow(f,1.59))
			ring(x,z,y+.162+t*tall,width,y+.162+f*tall,span,vary(slate),TILE,n)
			ring(x,z,y+.129+t*tall,width+.038,y+.191+t*tall,width+.028,BRONZE,METAL,n)
		for k in 7:
			var a0:=k*TAU/7.
			var p:=polar(x,y+.162,z,radius,a0)
			rod(p,p+Vector3.DOWN*.417,.014,BRONZE,METAL)
			jewel(p.x,p.y-.449,p.z,.077,aura,GLASS)
		band(x,z,y+tall+.085,.154,.11,BRASS,METAL,12)
		ring(x,z,y+tall+.16,.14,y+tall+.647,.008,VERDIGRIS24,METAL,12)
const VERDIGRIS24=Color("346365")

func _oasis(origin:Vector3,size:float,yaw:=0.):
	preload("res://craft24/palm.gd").grow(self,origin,size,yaw,fine)

func _lodge(inn:bool):
	super._lodge(inn)
	if province!=10:return
	# The cliff settlement keeps its working terrace, barrels and crest.
	# Set stone coping around them and shade the working part of the roof.
	var h:=4.88 if inn else 2.85
	var d:=2.05 if inn else 1.77
	var clay:=Color("bf6145")
	for side:float in S:
		for j in 11:
			var x:=(j-5.)*.342
			var height:=.27+.111*cos(j*1.256)
			box(x,h+.097+height*.5,side*d,.333,height,.213,vary(clay))
			box(x,h+.124+height,side*d,.336,.064,.236,IVORY)
		var end:=Vector3(1.674*side,h+.219,d-.316)
		var start_at:=end-Vector3.BACK*.934
		rod(end,end+Vector3.UP*1.086,.069,BEAM,WOOD,9)
		rod(start_at,start_at+Vector3.UP*1.394,.069,BEAM,WOOD,9)
	var n:=18 if fine else 12
	for i in n:
		var t:=i/float(n)
		var u:=(i+1.)/n
		var a:=Vector3((t-.5)*3.49,h+1.303-.24*sin(PI*t),d-.23)
		var b:=Vector3((u-.5)*3.49,h+1.303-.24*sin(PI*u),d-.23)
		var offset:=Vector3(0,.35,-1.115)
		face([a,b,b+offset,a+offset],cloth if i%2 else IVORY,CLOTH)
		rod(a,b,.034,BRASS,METAL,7)
