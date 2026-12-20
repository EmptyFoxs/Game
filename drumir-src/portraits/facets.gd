extends "res://mounts/form.gd"

const GOLD:=Color("e5ad55")
const IVORY:=Color("fff1c8")
const INK:=Color("191525")
const LEATHER:=Color("59302a")
const IRON:=Color("69798d")
const STEEL:=Color("c2d6d9")
const ASH:=Color("47526b")
const RED:=Color("d83131")
const FIRE:=Color("ff7c37")
const GREEN:=Color("2e9874")
const ICE:=Color("8afff4")

func band(p:Vector3,rx:float,rz:float,h:float,col:Color,n:=12):
	profile([p-Vector3.UP*h*.5,p+Vector3.UP*h*.5],[rx,rx],[rz,rz],col,n)

func disc(p:Vector3,r:float,h:float,col:Color,n:=12):
	rod(p-Vector3.BACK*h*.5,p+Vector3.BACK*h*.5,r,r,col,n)

func point(p:Vector3,t:Vector3,r:float,col:Color,n:=6):
	rod(p,t,r,.0001,col,n)

func pearl(p:Vector3,r:float,col:Color):orb(p,Vector3.ONE*r,col,7,4)

func gem(p:Vector3,w:float,h:float,col:Color):
	var a:=p-Vector3.UP*h
	var b:=p+Vector3.UP*h
	var c:=p+Vector3.RIGHT*w
	var d:=p-Vector3.RIGHT*w
	var peak:=p+Vector3.BACK*w*.68
	tri(a,c,peak,col.darkened(.13),Vector3.BACK)
	tri(a,d,peak,col.darkened(.25),Vector3.BACK)
	tri(b,c,peak,col.lightened(.23),Vector3.BACK)
	tri(b,d,peak,col,Vector3.BACK)

func hoop(p:Vector3,r:float,width:float,col:Color,facing:=true,n:=20):
	var vertical:=Vector3.UP if facing else Vector3.BACK
	for i in n:
		var a:=i*TAU/n
		var b:=(i+1)*TAU/n
		rod(p+r*(Vector3.RIGHT*cos(a)+vertical*sin(a)),p+r*(Vector3.RIGHT*cos(b)+vertical*sin(b)),width,width,col,5)

func star(p:Vector3,r:float,col:Color,tips:=5):
	for i in tips*2:
		var a:=PI*i/tips
		var b:=PI*(i+1)/tips
		var v:=p+Vector3(sin(a),cos(a),0)*r*(.43 if i%2 else 1.)
		var w:=p+Vector3(sin(b),cos(b),0)*r*(1. if i%2 else .43)
		tri(v,w,p+Vector3(0,0,r*.31),col if i%2 else col.lightened(.11),Vector3.BACK)

func line(path:Array,width:float,col:Color,n:=5):
	for i in range(1,path.size()):rod(path[i-1],path[i],width,width,col,n)

func leaf(p:Vector3,q:Vector3,w:float,col:Color):
	var outward:=Vector3.BACK
	var mid:Vector3=p.lerp(q,.41)
	var tip:=mid+outward*w*.46
	var edge:=outward.cross((q-p).normalized())*w
	tri(p,mid+edge,tip,col,outward)
	tri(mid+edge,q,tip,col.lightened(.08),outward)
	tri(q,mid-edge,tip,col,outward)
	tri(mid-edge,p,tip,col.darkened(.17),outward)

func veterans(p:Vector3,r:float):
	star(p+Vector3(0,.1*r,.004),r*.78,RED)
	for side in [-1,1]:
		for i in 6:
			var a:float=side*(i*.20+.25)
			var b:float=side*((i+1)*.20+.25)
			var v:=p+Vector3(sin(a)*.93,-cos(a)*.91,.014)*r
			var w:=p+Vector3(sin(b)*.93,-cos(b)*.91,.014)*r
			rod(v,w,.015*r,.015*r,GOLD,4)
			leaf(v,w+Vector3(-.2*r*side,.11*r,.0),r*.075,Color("9fa755"))
	for i in 5:
		block(p+Vector3(0,-r*(.57+i*.056),.06*r),Vector3(r*1.35,.068*r,.035*r),INK if i%2==0 else FIRE,Vector3(0,0,-.08))

func settle(parent:Node3D,title:String,p:=Vector3.ZERO,shine:=false)->MeshInstance3D:
	var mesh:=finish()
	var m:StandardMaterial3D=mesh.surface_get_material(0)
	m.roughness=.46
	m.metallic=.16
	if shine:
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		m.metallic=0.
	var part:=place(parent,title,mesh)
	part.position=p
	return part
