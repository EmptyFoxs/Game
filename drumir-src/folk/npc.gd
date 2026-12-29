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
var sculpt24=preload("res://sculpt24/rig.gd").new()
var _look24:=""
var _attire24:MeshInstance3D

func _enter_tree():
    if not is_in_group(&"sculpt24"):add_to_group(&"sculpt24")
    refit_sculpt24()

func refit_sculpt24():
    if is_inside_tree() and is_instance_valid(_attire24):
        var level:int=get_tree().get_meta(&"sculpt24",1)
        # Distant residents already use a reduced-frequency gait. Return the
        # matching complete old outfit, head included, for a one-mesh crowd.
        sculpt24.person(_attire24,_look24,1 if distant else level)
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
var voice28:=0.
var timed_voice:=false
var mood28:=0.
var greeting:=false
var distant:=false:
    set(value):
        if value==distant:return
        distant=value
        refit_sculpt24()
var stride:=STRIDE
var glance:=0.
var exchange:=false
var station:=""
var point34:=0.
var _last_yaw:=0.
var _bank:=0.
var _advance:=0.
var _across:=0.
var _reach_stride:=STRIDE
var _gaze:=0.
var _welcome:=0.
var _nod:=0.
var _work:=0.
var _task:=""
var _slow:=0.
var _anchors:=[Vector2.ZERO,Vector2.ZERO]
var _planted:=[false,false]
var _marked:=[false,false]
var _last_heel:=[Vector2.ZERO,Vector2.ZERO]
var _follow:=[false,false]
var _swing_limit:=0.
var _contact_yaw:=[0.,0.]
var _twist:=[0.,0.]
var _settle:=preload("res://actors/settle.gd").new()
var _pace:=0.
var _brake:=0.
var _stop_twist:=[0.,0.]

func attend(angle:float,visitor:bool,peer:bool,task:String):
    glance=clampf(angle,-.63,.63)
    greeting=visitor
    exchange=peer
    station=task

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
    _attire24=outfit
    _look24=["citizen","courier","mason","pilgrim"][WALKERS.find(choice)] if role=="citizen" else role
    refit_sculpt24()
    for bone in BONES:
        _bones.append(_rig.find_bone(bone))
    _time=fmod(get_instance_id()*.771,18.)
    _pose()

func walking(value: bool) -> void:
    _walk=value

func _process(dt: float) -> void:
    if not _rig or not is_visible_in_tree():return
    if distant:
        _slow+=dt
        if _slow<.064:return
        dt=_slow
        _slow=0.
    var displacement:=position-_last
    # Travel is horizontal even when a porter steps up onto a kerb.
    # The direction is relative to the body, which can still face the
    # player while the feet move sideways to let them pass.
    var local:=Vector2(displacement.x,displacement.z).rotated(rotation.y)
    local/=Vector2(scale.x,scale.z)*_height
    var distance:=local.length()
    var turn:=angle_difference(_last_yaw,rotation.y)
    _last_yaw=rotation.y
    _last=position
    if _first or distance>.7 or dt<=0.:
        distance=0.
        turn=0.
        _planted.fill(false)
        _marked.fill(false)
        _follow.fill(false)
        _twist.fill(0.)
        _settle.cancel()
        _pace=0.
        _brake=0.
        _advance=0.
        _across=0.
        _gait=0.
        _first=false
    _time+=dt
    var travel:=distance if _walk else 0.
    # Walk backwards when yielding to the player. On a pivot the soles
    # lift with the turn but the swing must not extend along the street.
    var pivot:=absf(turn)*lerpf(.54,.72,absf(_across))
    # In a tight turn most of the stride is angular. Shorten the reach
    # in the direction of travel so the outside boot can come around.
    var direction:=local/maxf(pivot,travel) if travel>0. else Vector2.ZERO
    _advance=move_toward(_advance,direction.y,dt*10.)
    _across=move_toward(_across,direction.x,dt*12.)
    _reach_stride=stride*(1.-.46*absf(_across)-.09*maxf(0.,-_advance))
    var pace:=maxf(travel,pivot)/maxf(dt,.001)
    if distant or pace>.015 or distance>.01:
        if _settle.support>=0:_settle.cancel()
    elif _pace>.015 and _gait>.68:
        # Capture the actual street pose including turns and carried loads.
        var right:=_rig.get_bone_global_pose(_bones[9]).origin-Vector3(-.111,.098,0.)
        var left:=_rig.get_bone_global_pose(_bones[12]).origin-Vector3(.111,.098,0.)
        _stop_twist[0]=_twist[0]
        _stop_twist[1]=_twist[1]
        _settle.begin(_planted,right,left,_pace)
    if _settle.support>=0:_settle.tick(dt)
    _brake=lerpf(_brake,clampf((pace-_pace)/maxf(.001,dt*11.),-1.,1.),1.-exp(-dt*12.))
    _pace=pace
    _swing_limit=dt*(3.25+1.17*minf(pace,2.4))
    _phase=fposmod(_phase+maxf(travel,pivot)/_reach_stride,1.)
    _gait=move_toward(_gait,smoothstep(.015,.61,pace),dt*6.5)
    _bank=lerpf(_bank,clampf(turn/maxf(.001,dt),-4.,4.)*minf(1.,pace)*.027,1.-exp(-dt*7.))
    _gaze=move_toward(_gaze,glance,dt*3.2)
    _welcome=move_toward(_welcome,float(greeting),dt*3.5)
    _nod=move_toward(_nod,float(exchange),dt*3.7)
    if not station.is_empty():_task=station
    _work=move_toward(_work,float(not station.is_empty() and not greeting),dt*2.5)
    _pose()
    _react()

func _add(index:int,x:float,y:=0.,z:=0.):
    var bone:=_bones[index]
    var pose:=_rig.get_bone_pose_rotation(bone)
    _rig.set_bone_pose_rotation(bone,pose*Quaternion.from_euler(Vector3(x,y,z)))

func _react():
    # Only the free hand can gesture. The herald and priest carry objects.
    var nod:=sin(PI*_nod)*.17+_welcome*sin(_time*3.7)*.048
    _add(2,nod,_gaze,_bank*.55)
    _add(1,.05*_welcome,_gaze*.29,-_bank)
    if role=="citizen" and not _basket:
        var wave:=sin(PI*_welcome)*.84
        _add(5,-wave,0.,.41*wave)
        _add(6,-wave*.91,0.,-.38*wave)
    if _work<=0.:return
    var pulse:=_work*(.5+.5*sin(2.74*_time))
    match _task:
        "forge","smith","dungeon":
            _add(1,.15*pulse)
            _add(2,.2*pulse,-.23*_work)
            if role!="herald":_add(4,-.46*(_work-pulse))
        "board","market","merchant","herald","inn":
            _add(2,.2*pulse,.21*(_work-2.*pulse))
            _add(1,.08*_work,.11*pulse)
        "temple","priest","gravekeeper":
            _add(1,.19*pulse)
            _add(2,.2*_work)
        _:
            _add(2,-.08*pulse,.33*_work*sin(_time*1.6))

func _rot(index: int, x: float, y:=0., z:=0.) -> void:
    _rig.set_bone_pose_rotation(_bones[index],Quaternion.from_euler(Vector3(x,y,z)))

# Store the heel in street coordinates at touchdown. Undo the current
# heading and model scale to keep it planted while the hips shift and turn.
func _ankle(side:int,phase:float,sway:float)->Vector3:
    var hip:=.111 if side else -.111
    var t:=maxf(0.,phase*2.-1.)
    var step:=(.25-phase+smoothstep(0.,1.,t))*_reach_stride*_gait
    var along:=step*_advance
    var lift:=sin(t*PI)*(.117+.022*cos(t*PI))*_gait
    var root:=Vector2(position.x,position.z)
    # Open the stance during a sidestep; never cross the supporting knee.
    var lateral:=step*_across+signf(hip)*absf(_across)*.081
    lateral=signf(hip)*clampf(signf(hip)*lateral,-.076,.233)
    _twist[side]=0.
    _planted[side]=false
    if _settle.support>=0:
        _follow[side]=false
        _marked[side]=false
        _twist[side]=_stop_twist[side]*(1.-_settle.phase(side))
        return _settle.place(side,Vector3.ZERO)-Vector3.RIGHT*sway
    if _gait<=0.:
        _follow[side]=false
        _marked[side]=false
        return Vector3(-sway,0.,0.)
    var size:=Vector2(scale.x,scale.z)*_height
    var landing:=false
    if _gait>.68 and (phase<.5 or (_marked[side] and phase<.65)):
        if not _marked[side]:
            landing=true
            _contact_yaw[side]=rotation.y
        _marked[side]=true
        var foot:=Vector2(hip+lateral,along) if landing else Vector2((_anchors[side]-root).rotated(rotation.y)/size)
        var weight:=smoothstep(.68,.98,_gait)*(1.-smoothstep(.5,.65,phase))
        var twist:=angle_difference(rotation.y,_contact_yaw[side])
        _twist[side]=clampf(twist,-.98,.98)*weight
        var pinned:=signf(hip)*clampf(signf(hip)*foot.x,.029,.365)-hip
        lateral=lerpf(lateral,pinned,weight)
        along=lerpf(along,clampf(foot.y,-.421,.421),weight)
        # A side-step can become a full turn while yielding to the hero.
        # Lift the toe as the hip passes the old mark, avoiding a crossed
        # knee or a long skid along the edge of the road.
        var slip:=foot.distance_to(Vector2(hip+pinned,clampf(foot.y,-.421,.421)))
        lift=maxf(lift,.074*smoothstep(0.,.062,slip))
        _planted[side]=slip<.0001 and weight>.999
    else:_marked[side]=false
    var at:=root+(Vector2(hip+lateral,along)*size).rotated(-rotation.y)
    if _follow[side] and (landing or not _planted[side]):
        var limit:=_swing_limit*size.x
        if _last_heel[side].distance_squared_to(at)>limit*limit:
            at=_last_heel[side].move_toward(at,limit)
            var actual:Vector2=(at-root).rotated(rotation.y)/size
            lateral=signf(hip)*clampf(actual.x*signf(hip),.022,.38)-hip
            along=clampf(actual.y,-.43,.43)
            at=root+(Vector2(hip+lateral,along)*size).rotated(-rotation.y)
    _last_heel[side]=at
    _follow[side]=true
    if landing:_anchors[side]=at
    return Vector3(lateral-sway,lift,along)

func _reach(foot:Vector3)->float:
    return .098+foot.y+sqrt(.8518*.8518-foot.x*foot.x-foot.z*foot.z)

func _leg(base:int,foot:Vector3,y:float):
    var h:=y-.098-foot.y
    var plane:=sqrt(h*h+foot.x*foot.x)
    var roll:=atan2(foot.x,h)
    var length:=clampf(sqrt(foot.z*foot.z+plane*plane),.03,.8519)
    var a:=acos(clampf((.4285*.4285+length*length-.4235*.4235)/(.857*length),-1.,1.))
    var b:=acos(clampf((.4235*.4235+length*length-.4285*.4285)/(.847*length),-1.,1.))
    var thigh:=-atan2(foot.z,plane)-a+.047
    var shin:=a+b-.094
    var tilt:=Quaternion(Vector3.BACK,roll)
    var toe:=foot.y*clampf(1.48-foot.z*7.,-.58,3.3)
    _rig.set_bone_pose_rotation(_bones[base],tilt*Quaternion(Vector3.RIGHT,thigh))
    _rot(base+1,shin)
    var swivel:=Quaternion(Vector3.UP,_twist[0 if base==7 else 1])
    _rig.set_bone_pose_rotation(_bones[base+2],Quaternion(Vector3.RIGHT,-thigh-shin)*tilt.inverse()*swivel*Quaternion(Vector3.RIGHT,toe))

func _pose() -> void:
    var t:=_time
    var breath:=sin(2.35*t)
    var second:=sin(1.38*t)
    var swing:=cos(_phase*TAU)*_gait*_advance
    var lean:=sin(_phase*TAU)*_gait
    var gesture:=smoothstep(.48,1.,sin(t*1.1))*(1.-_gait)
    var y:=.947-.003*breath*breath-_gait*(.018+.046*pow(cos(_phase*TAU),2.))
    var sway:=-.022*lean+.018*_across*_gait-.036*_settle.load
    y-=.023*absf(_settle.load)
    var right:=_ankle(0,_phase,sway)
    var left:=_ankle(1,fposmod(_phase+.5,1.),sway)
    y=minf(y,minf(_reach(right),_reach(left)))
    _rig.set_bone_pose_position(_bones[0],Vector3(sway,y,0.))
    _leg(7,right,y)
    _leg(10,left,y)
    _rot(1,.018*breath+.053*_gait+.088*_brake,-.072*swing+.024*second,-.031*lean-.069*_across*_gait+.056*_settle.load)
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
    if sculpt24.tier>=2:
        sculpt24.expression.pose(_rig,t,_gaze,maxf(_welcome,_nod),voice28,mood28,timed_voice)
        var listen:=smoothstep(.30,.88,sin(t*1.14))*(1.-_gait)
        pitch+=.047*listen*sin(t*3.87)
        yaw+=.075*listen
        if role=="citizen" and not _basket:hand_l-=.11*listen
    if point34>0. and role=="merchant":
        # Shoulder leads, elbow straightens later. Hands relax on the way down.
        arm_r=lerpf(arm_r,-1.256+.04*breath,point34)
        hand_r=lerpf(hand_r,-.238-.036*breath,smoothstep(.18,1.,point34))
        yaw*=1.-point34
        _add(1,-.072*point34,.138*point34)
    _rot(2,pitch,yaw+.046*swing,.032*second)
    _rot(3,arm_r)
    _rot(4,hand_r)
    _rot(5,arm_l)
    _rot(6,hand_l)
