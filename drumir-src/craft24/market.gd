extends "res://districts/festival.gd"

# True curved cloth over the original market sockets. Pole and attachment
# origins remain fixed so the moving weathervane stays on its bearing.
var fine:=false

func _parasol(origin:Vector3,h:float,r:float,c:Color):
	var n:=64 if fine else 48
	var depth:=6 if fine else 4
	var step:=n/16
	rod(origin,origin+Vector3.UP*(h+.571),.078,BEAM,WOOD,12)
	for j in n:
		var a:=TAU*j/n
		var b:=TAU*(j+1)/n
		var p:=origin+polar(0,h,0,r,a)
		var q:=origin+polar(0,h,0,r,b)
		var tint:=IVORY if (j/step)%2 else c
		var v:=p-Vector3.UP*(.091+.169*sin(PI*(j%step)/step))
		var w:=q-Vector3.UP*(.091+.169*sin(PI*((j+1)%step)/step))
		face([p,q,w,v],tint,CLOTH)
		rod(v,w,.018,BRASS,METAL,5)
		for k in depth:
			var t:=(k+1.)/depth
			var y:=h+.488*sin(t*PI*.5)
			var radius:=r*maxf(.035,1.-t)
			var prev:=origin+polar(0,y,0,radius,a)
			var next:=origin+polar(0,y,0,radius,b)
			face([p,q,next,prev],tint,CLOTH)
			if j%step==0:rod(p,prev,.017,BRONZE,METAL,5)
			p=prev
			q=next
	band(origin.x,origin.z,h+.424,.143,.093,BRASS,METAL,16)
	ring(origin.x,origin.z,h+.518,.118,h+.749,.014,BRONZE,METAL,16)

func _blackwood(origin:Vector3,size:float,yaw:float,leafy:bool):
	if not leafy:
		super._blackwood(origin,size,yaw,false)
		return
	var old:=start(origin,yaw,size)
	var root:=Vector3(.227,2.712,.144)
	var crown:=Vector3(-.341,5.722,.496)
	rod(Vector3.DOWN*.47,root,.317,BEAM,WOOD,11,.263)
	rod(root,crown,.263,BEAM,WOOD,11,.045)
	for i in 9:
		var theta:=i*2.39
		var d:=Vector3(sin(theta),0,cos(theta))
		var side:=d.cross(Vector3.UP)
		var at:=root.lerp(crown,i*.117)
		var elbow:=at+d*(1.278-i*.081)+Vector3.UP*.631
		var tip:=elbow+d*.439+side*.398+Vector3.UP*1.136
		rod(at,elbow,.126,BEAM,WOOD,9,.094)
		rod(elbow,tip,.096,BEAM,WOOD,8,.015)
		for j in (15 if fine else 9):
			var a:=j*2.39996
			var x:=elbow.lerp(tip,(j%5)/5.)
			var end:=x+Vector3(sin(a),-.394,cos(a))*.94
			var c:=vary(Color("2a685e"),.7,1.19)
			rod(x,end,.023,BEAM,WOOD,5,.011)
			for k in 4:
				var p:=end.lerp(x,k*.156)
				var q:=p+Vector3(sin(a)*.237,-.767-.186*sin(k),cos(a)*.237)
				var w:=Vector3(cos(a),0,-sin(a))*.106
				face([p,p.lerp(q,.56)+w,q,p.lerp(q,.55)-w],c,FOLIAGE)
	frame=old

func _oasis(origin:Vector3,size:float,yaw:=0.):
	preload("res://craft24/palm.gd").grow(self,origin,size,yaw,fine)
