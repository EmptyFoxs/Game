extends Node3D
## Town residents share one rig convention. The walk clock comes from actual
## displacement so changes of speed do not drag the planted boot over the road.
const CAST := {
    "guard": preload("res://folk/guard.glb"),
    "merchant": preload("res://folk/merchant.glb"),
    "smith": preload("res://folk/smith.glb"),
    "priest": preload("res://folk/priest.glb"),
    "gravekeeper": preload("res://folk/gravekeeper.glb"),
    "herald": preload("res://folk/herald.glb"),
    "citizen": preload("res://folk/citizen.glb"),
}
const WALKERS := [preload("res://folk/citizen.glb"),preload("res://folk/courier.glb"),preload("res://folk/mason.glb"),preload("res://folk/pilgrim.glb")]
static var _resident := 0
const HEIGHT := {"guard":1.045, "smith":1.053, "priest":1.03, "herald":1.044, "merchant":.978}
const STRIDE := 1.16
const BONES := ["hips","body","head","armR","handR","armL","handL","thighR","shinR","footR","thighL","shinL","footL"]
var role := ""
var _rig: Skeleton3D
var _bones := PackedInt32Array()
var _time := 0.0
var _last := Vector3.ZERO
var _first := true
var _gait := 0.0
var _walk := false
var _basket := false
var _phase := .25
var _height := 1.0

func setup(key: String) -> void:
    role=key if CAST.has(key) else "citizen"
    _height=HEIGHT.get(role,1.0)
    var choice: PackedScene=CAST[role]
    if role=="citizen":
        choice=WALKERS[_resident]
        _basket=_resident==0
        _height=[.98,1.022,1.045,.957][_resident]
        _resident=(_resident+1)%WALKERS.size()
    var model:=choice.instantiate()
    model.scale=Vector3.ONE*_height
    add_child(model)
    var outfit: MeshInstance3D=model.find_child("Attire",true,false)
    for i in outfit.mesh.get_surface_count():
        var mat: StandardMaterial3D=outfit.mesh.surface_get_material(i)
        var cloth:=mat.resource_name=="Silk"
        mat.albedo_texture=preload("res://actors/wool.png") if cloth else preload("res://actors/tempered.png")
        mat.normal_enabled=true
        mat.normal_texture=preload("res://actors/warp.png") if cloth else preload("res://actors/burnish.png")
        mat.normal_scale=.43 if cloth else .25
    _rig=model.find_child("Skeleton3D",true,false)
    for bone in BONES:
        _bones.append(_rig.find_bone(bone))
    _time=fmod(get_instance_id()*.771,18.)
    _pose()

func walking(value: bool) -> void:
    _walk=value

func _process(dt: float) -> void:
    if not _rig or not is_visible_in_tree():return
    var distance := position.distance_to(_last)/_height
    _last=position
    if _first:
        distance=0
        _first=false
    _time+=dt
    if _walk and distance<.7:
        _phase=fposmod(_phase+distance/STRIDE,1.)
    _gait=move_toward(_gait,1. if _walk else 0.,dt*6.7)
    _pose()

func _rot(index: int, x: float, y:=0., z:=0.) -> void:
    _rig.set_bone_pose_rotation(_bones[index],Quaternion.from_euler(Vector3(x,y,z)))

func _leg(base: int, phase: float, y: float) -> void:
    var along:=.25-phase
    var lift:=0.
    if phase>=.5:
        var t:=(phase-.5)*2.
        along+=smoothstep(0.,1.,t)
        lift=sin(t*PI)
    var z:=STRIDE*along*_gait
    var h:=y-.098-.12*lift*_gait
    var length:=clampf(sqrt(z*z+h*h),.03,.8519)
    var a:=acos(clampf((.4285*.4285+length*length-.4235*.4235)/(.857*length),-1.,1.))
    var b:=acos(clampf((.4235*.4235+length*length-.4285*.4285)/(.847*length),-1.,1.))
    var thigh:=-atan2(z,h)-a+.047
    var shin:=a+b-.094
    _rot(base,thigh)
    _rot(base+1,shin)
    _rot(base+2,-thigh-shin+.24*lift*_gait)

func _pose() -> void:
    var t:=_time
    var breath:=sin(2.35*t)
    var second:=sin(1.38*t)
    var swing:=cos(_phase*TAU)*_gait
    var lean:=sin(_phase*TAU)*_gait
    var gesture:=smoothstep(.48,1.,sin(t*1.1))*(1.-_gait)
    var y:=.947-.003*breath*breath-_gait*(.018+.046*pow(cos(_phase*TAU),2.))
    _rig.set_bone_pose_position(_bones[0],Vector3(-.022*lean,y,0.))
    _leg(7,_phase,y)
    _leg(10,fposmod(_phase+.5,1.),y)
    _rot(1,.018*breath+.053*_gait,-.072*swing+.024*second,-.031*lean)
    var pitch:=.03*breath
    var yaw:=.21*sin(.87*t)*(.52+.48*cos(.53*t))
    var arm_r:=.032*second+.305*swing
    var arm_l:=.028*breath-.305*swing
    var hand_r:=-.043*breath
    var hand_l:=-.04*second
    match role:
        "guard":
            yaw+=.37*gesture
            arm_r=.016*second+.1*swing
            arm_l*=.47
            hand_r*=.31
        "merchant":
            arm_r-=.19*gesture
            hand_r-=.18*gesture
            pitch+=.28*gesture
            yaw-=.156*gesture
        "smith":
            arm_r-=.175*gesture
            hand_r-=.31*gesture
            pitch+=.238*gesture
            yaw-=.406*gesture
        "priest":
            arm_l=.012*second-.07*swing
            hand_l*=.29
            hand_r-=.536*gesture
            pitch-=.118*gesture
        "gravekeeper":
            arm_r=.009*breath+.135*swing
            hand_r*=.21
            pitch+=.137+.083*second
        "herald":
            arm_l=-.095*gesture
            arm_r=arm_l
            hand_l=-.24*gesture-.042*breath
            hand_r=hand_l
            pitch+=.39*gesture
            yaw*=1.-gesture
        "citizen":
            if _basket:
                arm_r*=.3
                hand_r=-arm_r+.032*second
    _rot(2,pitch,yaw+.046*swing,.032*second)
    _rot(3,arm_r)
    _rot(4,hand_r)
    _rot(5,arm_l)
    _rot(6,hand_l)
