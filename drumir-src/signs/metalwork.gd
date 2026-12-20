extends RefCounted
## Assemble a rigid part in one surface. Coordinates use local +Z as front.
var v:=PackedVector3Array()
var ns:=PackedVector3Array()
var cs:=PackedColorArray()
static var material:ShaderMaterial

func mesh()->ArrayMesh:
    if not material:
        material=ShaderMaterial.new()
        material.shader=preload("res://signs/matter.gdshader")
        material.set_shader_parameter("patina",preload("res://actors/tempered.png"))
    var data:=[]
    data.resize(Mesh.ARRAY_MAX)
    data[Mesh.ARRAY_VERTEX]=v
    data[Mesh.ARRAY_NORMAL]=ns
    data[Mesh.ARRAY_COLOR]=cs
    var m:=ArrayMesh.new()
    m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
    m.surface_set_material(0,material)
    return m

func tri(a:Vector3,b:Vector3,c:Vector3,col:Color)->void:
    var n:=(b-a).cross(c-a).normalized()
    v.append(a)
    v.append(c)
    v.append(b)
    for i in 3:
        ns.append(n)
        cs.append(col)

func quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,col:Color)->void:
    tri(a,b,c,col)
    tri(a,c,d,col)

func box(center:Vector3,size:Vector3,col:Color,axes:=Basis.IDENTITY)->void:
    var h:=axes.scaled_local(size*.5)
    for i in 3:
        var w:=h[(i+1)%3]
        var u:=h[(i+2)%3]
        var f:=center+h[i]
        var k:=center-h[i]
        quad(f-w-u,f+w-u,f+w+u,f-w+u,col)
        quad(k+w-u,k-w-u,k-w+u,k+w+u,col)

func beam(a:Vector3,b:Vector3,width:float,col:Color,depth:=0.)->void:
    var y:=(b-a).normalized()
    var x:=y.cross(Vector3.BACK if absf(y.z)<.999 else Vector3.RIGHT).normalized()
    box((a+b)*.5,Vector3(width,a.distance_to(b)+.01,depth if depth else width),col,Basis(x,y,x.cross(y)))

func ray(t:float)->Vector3:
    return Vector3(sin(t),0,cos(t))

# Use small flat bevels around each rim to catch the grazing sunlight.
func drum(y:float,h:float,lower:float,upper:float,col:Color,sides:=10,center:=Vector3.ZERO)->void:
    var a:=center+Vector3.UP*y
    var b:=a+Vector3.UP*h
    for i in sides:
        var t:=ray((i-.5)*TAU/sides)
        var u:=ray((i+.5)*TAU/sides)
        if lower>0.:
            tri(a,a+u*lower,a+t*lower,col)
            tri(a+t*lower,a+u*lower,b+u*upper,col)
        if upper>0.:
            tri(b,b+t*upper,b+u*upper,col)
            tri(a+t*lower,b+u*upper,b+t*upper,col)

func gem(at:Vector3,r:float,h:float,col:Color)->void:
    drum(-h*.56,h*.56,0.,r,col,6,at)
    drum(0.,h*.44,r,0.,col,6,at)

func arc(at:Vector3,r:float,first:float,last:float,w:float,col:Color,depth:=0.,steps:=18)->void:
    var prev:=at+Vector3(sin(first),cos(first),0.)*r
    for i in steps:
        var t:=lerpf(first,last,(i+1.)/steps)
        var pt:=at+Vector3(sin(t),cos(t),0.)*r
        beam(prev,pt,w,col,depth)
        prev=pt
