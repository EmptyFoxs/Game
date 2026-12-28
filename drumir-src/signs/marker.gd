extends Node3D
## Interactive scenery. The quest controller owns position and game state.
## The avatars face local +Z, all other props face the isometric camera.
const Kit=preload("res://signs/metalwork.gd")
const Resident=preload("res://folk/npc.gd")
const BRASS:=Color("c67f36")
const GOLD:=Color("ffcc72")
const IRON:=Color("29323b")
const STEEL:=Color("798493")
const INDIGO:=Color("25364b")
const JADE:=Color("267269")
const WOOD:=Color("874428")
const BARK:=Color("441f1a")
const STONE:=Color("7e7771")
const AMBER:=Color("ff972435")
const ICE:=Color("32cbfb38")
const GREEN:=Color("39ef5e35")
const BLOOD:=Color("ff2b0d33")
const LILAC:=Color("af62ff43")

static var _parts:Dictionary={}
static var _effects:Dictionary={}
static var _fire:ShaderMaterial
var _kind:String
var _idx:int
var _made:=false
var _timer:=0.
var _motion:=0.
var _person:Node3D
var _joint:Node3D
var _rays:Node3D
var _orb:Node3D
var _glyph:Node3D
var _form:Kit
var _piece_key:String

func setup(kind:String,idx:int=0)->void:
    _kind=kind
    _idx=clampi(idx,0,2)
    _timer=idx*1.67
    if kind!="escort" and kind!="ward":
        rotation.y=.56
    _joint=Node3D.new()
    add_child(_joint)
    _rays=Node3D.new()
    add_child(_rays)
    match kind:
        "rescue": _cage()
        "lights": _torch()
        "camp": _camp()
        "chest": _chest()
        "seal": _obelisk()
        "relic": _relic()
        "marsh32": _marsh_evidence()
        "pond32": _salt_pond()
        "escape","exit": _gate()
        "ward": _ward()
        "escort": _traveler()
        "hazard": _glyph=_fx(self,3,BLOOD,Vector3.UP*.075,3.3)
    _rays.visible=kind not in ["lights","chest","rescue","seal"]
    set_process(kind not in ["hazard","camp","exit","escape","lights","seal"])

func activate()->void:
    if _made:return
    _made=true
    match _kind:
        "chest","rescue","seal":
            _rays.show()
            if _glyph:_glyph.hide()
            set_process(true)
        "lights":
            _rays.show()
            if _glyph:_glyph.hide()
        "hazard":
            hide()
        "ward":
            _glyph.hide()
            _fx(self,1,GREEN,Vector3.UP*.084,1.48)
        "camp","escort":
            _fx(self,1,GREEN,Vector3.UP*.084,1.56)
        "escape","exit":
            _fx(self,0,GREEN,Vector3(0.,1.16,.19),1.87)
        "relic":
            _rays.hide()
            _fx(self,1,GREEN,Vector3.UP*.084,1.36)
        "marsh32","pond32":
            _rays.hide()
            _fx(self,1,GREEN,Vector3.UP*.084,1.6)

func walking(on:bool)->void:
    if is_instance_valid(_person):
        _person.walking(on)

func _process(dt:float)->void:
    if not is_visible_in_tree():return
    _timer+=dt
    if _made:
        _motion=move_toward(_motion,1.,dt*2.)
    var s:=smoothstep(0.,1.,_motion)
    match _kind:
        "rescue":
            _joint.rotation.y=-1.98*smoothstep(0.,.49,_motion)
            if _made:
                var flee:=smoothstep(.34,.95,_motion)
                _person.walking(flee>0.)
                _person.position.z=flee*.75
                _person.position.y=.13*(1.-flee)
                _rays.visible=_motion>.59
                _person.visible=_motion<.84
                if _motion>=1.:
                    _rays.hide()
                    set_process(false)
        "seal":
            _joint.position.y=-1.23*s
            _rays.position.y=.05*s
            if _motion>=1.:set_process(false)
        "chest":
            _joint.rotation.x=-1.82*s
            _rays.scale.y=.3+.7*s
            if _motion>=1.:set_process(false)
        "relic":
            _joint.position.y=1.28+.09*sin(_timer*2.85)+s*.65
            _joint.rotation.y=_timer*1.25
            _joint.scale=Vector3.ONE*maxf(.001,1.-s)
            if _motion>=1.:
                _joint.hide()
                set_process(false)
        "ward":
            _joint.position.y=1.07+.085*sin(_timer*2.62)
            _joint.rotation.y=_timer*.83
            _orb.rotation.y=-_timer*1.78
            _orb.rotation.z=.31*sin(_timer*1.2)
        "escort":
            # The resident rig integrates local displacement for each stride.
            # Give it world positions to preserve foot contact on curved paths.
            _person.global_transform=global_transform
            _joint.rotation.z=.035*sin(_timer*3.1)
            _joint.position.y=.018*sin(_timer*3.1)

# Build and cache one mesh per rigid assembly, including its ornaments.
func _begin(key:String)->bool:
    _piece_key=key
    if _parts.has(key):return false
    _form=Kit.new()
    return true

func _put(parent:Node3D)->void:
    if _form:
        _parts[_piece_key]=_form.mesh()
        _form=null
    var piece:=MeshInstance3D.new()
    piece.mesh=_parts[_piece_key]
    parent.add_child(piece)

func _marsh_evidence():
    if _begin("marsh32_%d"%_idx):
        match _idx:
            0:
                for j in 5:
                    _form.box(Vector3(0,.62,(j-2)*.28),Vector3(2.12-.2*absi(j-2),.12,.30),WOOD if j%2 else BARK)
                for side in [-1.,1.]:
                    _form.box(Vector3(.25*side,.28,0),Vector3(.2,.18,1.72),BARK,Basis(Vector3.UP,side*.65))
                    _form.box(Vector3(.82*side,.82,0),Vector3(.19,.28,1.36),BARK)
                _form.box(Vector3(0,.84,0),Vector3(1.62,.12,.17),IRON)
            1:
                _form.box(Vector3(0,1.08,0),Vector3(1.75,2.1,.35),BARK)
                for j in 5:
                    _form.box(Vector3(0,1.36+j*.09,-.18),Vector3(1.66,.061,.03),Color("c3cddd").darkened(.095*j))
                _form.box(Vector3(0,.19,-.08),Vector3(1.98,.22,.78),STONE)
            2:
                _form.box(Vector3(0,.13,0),Vector3(1.55,.24,1.14),BARK)
                _form.box(Vector3(0,.58,0),Vector3(.74,.63,.73),BRASS)
                _form.box(Vector3(0,.96,0),Vector3(.94,.11,.9),IRON)
                _form.box(Vector3(0,.96,-.007),Vector3(.096,.105,.92),JADE)
                for j in 2:_form.box(Vector3(.17+j*.1,.65,-.368),Vector3(.035,.19,.035),GOLD)
    _put(_joint)
    _fx(_rays,1,AMBER,Vector3.UP*.075,1.74)
    set_process(false)

func _salt_pond():
    if _begin("pond32_%d"%_idx):
        _form.box(Vector3(0,.13,0),Vector3(1.68,.23,1.43),BARK)
        _form.box(Vector3(0,.33,0),Vector3(1.23,.11,1.04),BRASS)
        _form.box(Vector3(0,.404,0),Vector3(1.01,.047,.83),Color("256f97"))
        for j in 4:
            var x:=float(j%2)*2.-1.
            var z:=floorf(float(j)/2.)*2.-1.
            _form.box(Vector3(x*.57,.54,z*.46),Vector3(.12,.32,.12),IRON)
        for j in _idx+1:
            _form.box(Vector3((j-1)*.14,.402,-.49),Vector3(.033,.06,.09),GOLD)
    _put(_joint)
    _fx(_rays,1,ICE,Vector3.UP*.433,1.08)
    set_process(false)

func _fx(parent:Node3D,mode:int,col:Color,at:Vector3,w:float,h:=0.)->Node3D:
    var key:=str(mode,col,w,h)
    if not _effects.has(key):
        var mat:=ShaderMaterial.new()
        mat.shader=preload("res://signs/halo.gdshader")
        mat.set_shader_parameter("shape",mode)
        mat.set_shader_parameter("ink",Vector3(col.r,col.g,col.b))
        var plane:=PlaneMesh.new()
        plane.size=Vector2(w,h if h else w)
        if mode in [0,2]:plane.orientation=PlaneMesh.FACE_Z
        plane.material=mat
        _effects[key]=plane
    var glow:=MeshInstance3D.new()
    glow.mesh=_effects[key]
    glow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    parent.add_child(glow)
    glow.position=at
    return glow

func _flame(parent:Node3D,at:Vector3,w:float)->void:
    if not _fire:
        var noise:=FastNoiseLite.new()
        noise.frequency=.021
        var tex:=ImageTexture.create_from_image(noise.get_image(128,128))
        _fire=ShaderMaterial.new()
        _fire.shader=preload("res://abbey/hearth.gdshader")
        _fire.set_shader_parameter("turbulence",tex)
    var q:=QuadMesh.new()
    q.size=Vector2(w,w*1.24)
    q.material=_fire
    var flame:=MeshInstance3D.new()
    parent.add_child(flame)
    flame.position=at+Vector3.UP*w*.38
    flame.mesh=q
    flame.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    _fx(parent,0,AMBER,at+Vector3.UP*.19,w*1.48)

func _human(parent:Node3D,choice:int)->void:
    _person=Resident.new()
    parent.add_child(_person)
    var prev:=Resident._resident
    Resident._resident=choice
    _person.setup("citizen")
    Resident._resident=prev

func _cage()->void:
    const EDGE:=.57
    if _begin("cage"):
        _form.box(Vector3.UP*.077,Vector3(1.28,.154,1.28),BARK)
        for j in 4:
            var t:=j*PI*.5
            var out:=_form.ray(t)
            var across:=_form.ray(t+PI*.5)
            var a:=out*EDGE
            for i in [0,1]:
                _form.box(a+Vector3.UP*(.16+1.86*i),Vector3(1.26,.105,.115),BRASS,Basis(Vector3.UP,t))
            var p:=a+across*EDGE
            _form.box(p+Vector3.UP*1.06,Vector3(.108,1.97,.108),IRON)
            _form.gem(p+Vector3.UP*2.12,.1,.33,GOLD)
            _form.beam(p+Vector3.UP*2.04,Vector3.UP*2.2,.055,STEEL)
            if j!=0:
                for i in range(-2,3):
                    var x:=a+across*i*.183
                    _form.box(x+Vector3.UP*1.04,Vector3(.04,1.87,.04),STEEL)
        _form.drum(2.17,.085,.155,.095,GOLD)
    _put(self)
    _joint.position=Vector3(-EDGE,0,EDGE)
    if _begin("bars"):
        for i in range(1,6):
            _form.box(Vector3(.19*i,1.087,0.),Vector3(.033,1.79,.033),IRON)
        for y in [.31,1.04,1.87]:
            _form.box(Vector3(.57,y,0.),Vector3(1.12,.071,.061),STEEL)
        _form.box(Vector3(1.027,1.07,.065),Vector3(.195,.232,.078),BRASS)
        _form.gem(Vector3(1.027,1.07,.125),.073,.164,BLOOD)
    _put(_joint)
    _human(self,_idx+1)
    _person.position.y=.13
    _fx(_rays,0,GREEN,Vector3(0,1.,.85),2.31)
    set_process(false)

func _traveler()->void:
    _human(self,3)
    _person.top_level=true
    var hook:=Vector3(.306,1.97,-.21)
    if _begin("lamp"):
        _form.beam(Vector3(.127,1.12,-.232),Vector3(.161,2.13,-.211),.038,BARK)
        _form.beam(Vector3(.15,2.09,-.21),hook+Vector3.UP*.134,.041,GOLD)
        _form.drum(-.18,.215,.081,.094,AMBER,6,hook)
        _form.drum(.031,.085,.138,.029,BRASS,6,hook)
        _form.drum(-.225,.046,.054,.11,BRASS,6,hook)
        for j in 3:
            _form.box(hook+_form.ray(j*TAU/3.)*.087-Vector3.UP*.072,Vector3(.016,.229,.016),IRON)
    _put(_joint)
    _fx(_joint,0,AMBER,hook+Vector3(.018,-.012,.041),.75)

func _camp()->void:
    if _begin("fire"):
        _form.drum(.014,.079,.52,.45,IRON)
        for j in 11:
            var a:=_form.ray(j*TAU/11.)*.525
            _form.drum(.018,.138+.04*sin(8.*j),.173,.126,STONE if j%2 else STEEL,6,a)
            var b:=_form.ray(j*TAU/11.+.45)
            _form.beam(b*.43+Vector3.UP*.1,b*.09+Vector3.UP*.42,.103,BARK if j%2 else WOOD)
            _form.gem(a*.5+Vector3.UP*.12,.063,.151,BLOOD)
    _put(self)
    _flame(self,Vector3.UP*.236,1.42)

func _torch()->void:
    if _begin("beacon"):
        _form.drum(0.,.139,.458,.36,STONE,8)
        _form.drum(.139,.15,.37,.242,BRASS,8)
        _form.drum(.289,.676,.2,.125,INDIGO,8)
        for j in 4:
            var r:=_form.ray(j*PI*.5+.785)
            _form.beam(r*.295+Vector3.UP*.225,r*.143+Vector3.UP*.91,.06,GOLD)
            _form.beam(r*.14+Vector3.UP*.64,r*.422+Vector3.UP*1.41,.054,BRASS)
            _form.gem(r*.422+Vector3.UP*1.395,.079,.307,GOLD)
        _form.drum(.84,.152,.215,.227,BRASS)
        _form.drum(.992,.238,.187,.417,IRON)
        _form.drum(1.23,.057,.434,.453,GOLD)
        _form.drum(1.287,.033,.404,.37,BARK)
    _put(self)
    _glyph=_fx(self,1,AMBER,Vector3.UP*.066,1.42)
    _flame(_rays,Vector3.UP*1.3,1.29)

func _chest()->void:
    if _begin("coffer"):
        _form.box(Vector3.UP*.13,Vector3(1.23,.155,.81),IRON)
        for j in 3:
            _form.box(Vector3.UP*(.243+j*.14),Vector3(1.168,.135,.765),WOOD if j!=1 else BARK)
        for x in [-.48,.48]:
            _form.box(Vector3(x,.361,0.),Vector3(.107,.467,.814),BRASS)
            for z in [-.405,.405]:
                _form.gem(Vector3(x,.24,z),.045,.075,GOLD)
                _form.gem(Vector3(x,.526,z),.045,.075,GOLD)
        _form.box(Vector3.UP*.603,Vector3(1.24,.058,.824),GOLD)
        _form.box(Vector3.UP*.634,Vector3(1.119,.016,.693),IRON)
        for j in 19:
            var a:=_form.ray(j*2.39)
            a.z*=.563
            _form.drum(.635,.024+.023*sin(j),.073,.073,GOLD,8,a*sqrt(j)*.123)
    _put(self)
    _joint.position=Vector3(0,.65,-.406)
    if _begin("lid"):
        _form.box(Vector3(0,.026,.406),Vector3(1.23,.075,.828),BRASS)
        for j in 9:
            var t:=(j-4)*PI/9.
            var p:=Vector3(0,.059+.31*cos(t),.406+.392*sin(t))
            var basis:=Basis(Vector3.RIGHT,t)
            _form.box(p,Vector3(1.18,.098,.142),WOOD if j%2 else BARK,basis)
            for x in [-.48,.48]:
                _form.box(p+Vector3.RIGHT*x,Vector3(.106,.133,.146),BRASS,basis)
        for x in [-.537,.537]:
            _form.box(Vector3(x,.14,.406),Vector3(.082,.201,.604),BARK)
            _form.box(Vector3(x,.268,.406),Vector3(.082,.086,.374),BARK)
        # Leather inner lining and brass straps are revealed by the hinge.
        _form.box(Vector3(0.,-.012,.406),Vector3(1.116,.016,.723),BARK)
        for side in [-1,1]:
            _form.beam(Vector3(side*.466,-.021,.096),Vector3(-side*.466,-.021,.716),.037,BRASS)
        _form.drum(-.044,.034,.126,.112,GOLD,8,Vector3.BACK*.406)
        _form.box(Vector3(0,.001,.848),Vector3(.219,.238,.075),GOLD)
        _form.gem(Vector3(0,.001,.895),.092,.208,ICE)
    _put(_joint)
    _fx(_rays,0,AMBER,Vector3.UP*.822,1.58)
    set_process(false)

func _plinth()->void:
    _form.drum(0.,.122,.523,.459,STONE,8)
    _form.drum(.122,.091,.464,.351,BRASS,8)
    _form.drum(.213,.105,.375,.31,INDIGO,8)
    _form.drum(.318,.037,.353,.35,GOLD,8)

func _obelisk()->void:
    if _begin("stone foot"):
        _plinth()
    _put(self)
    if _begin("obelisk"+str(_idx)):
        _form.drum(.355,1.263,.396,.282,INDIGO,4)
        _form.drum(1.618,.115,.319,.386,BRASS,4)
        _form.drum(1.733,.092,.408,.329,JADE,4)
        _form.drum(1.825,.331,.321,0.,GOLD,4)
        for j in 4:
            var r:=_form.ray(j*PI*.5+PI*.25)
            _form.beam(r*.38+Vector3.UP*.36,r*.28+Vector3.UP*1.637,.043,BRASS)
        for j in _idx+1:
            var y:=1.066+(j-_idx*.5)*.341
            var p:=Vector3(0.,y,.28-(y-.355)*.064)
            _form.gem(p,.151,.337,ICE)
            _form.gem(p+Vector3.BACK*.102,.064,.172,GOLD)
    _put(_joint)
    _glyph=_fx(self,1,ICE,Vector3.UP*.063,1.48)
    _fx(_rays,0,GREEN,Vector3(0.,.748,.081),.844)
    _fx(_rays,1,GREEN,Vector3.UP*.064,1.41)

func _relic()->void:
    if _begin("pedestal"):
        _plinth()
        _form.drum(.355,.36,.226,.154,JADE,8)
        _form.drum(.715,.074,.178,.331,BRASS,8)
        _form.drum(.789,.054,.364,.36,GOLD,8)
        for j in 5:
            var r:=_form.ray((j+.5)*TAU/5.)
            _form.beam(r*.187+Vector3.UP*.554,r*.35+Vector3.UP*.931,.038,BRASS)
            _form.gem(r*.35+Vector3.UP*.941,.056,.153,GOLD)
    _put(self)
    if _begin("jewel"+str(_idx)):
        var col:Color=[LILAC,ICE,AMBER][_idx]
        _form.gem(Vector3.ZERO,.219,.755,col)
        _form.drum(-.036,.075,.235,.234,GOLD,6)
        for j in 6:
            _form.gem(_form.ray(j*TAU/6.)*.233,.056,.145,BRASS)
        _form.arc(Vector3.ZERO,.455,-2.62,2.62,.028,GOLD,.031,27)
        _form.gem(Vector3.UP*.455,.075,.188,col)
    _put(_joint)
    _fx(_rays,0,[LILAC,ICE,AMBER][_idx],Vector3.UP*1.32,1.13)
    _fx(_rays,1,[LILAC,ICE,AMBER][_idx],Vector3.UP*.061,1.44)

func _ward()->void:
    if _begin("cradle"):
        _form.drum(-.578,.147,0.,.186,GOLD,8)
        _form.drum(-.431,.115,.202,.348,JADE,8)
        _form.drum(-.316,.047,.357,.356,GOLD,8)
        _form.drum(.325,.134,.348,.206,BRASS,8)
        _form.drum(.459,.187,.178,0.,GOLD,8)
        _form.gem(Vector3.UP*.705,.089,.241,ICE)
        for j in 6:
            var r:=_form.ray(j*TAU/6.)
            var p:=r*.473
            _form.beam(r*.23-Vector3.UP*.363,p,.042,BRASS)
            _form.beam(p,r*.247+Vector3.UP*.371,.042,GOLD)
            _form.gem(p,.083,.237,JADE)
            _form.gem(p*1.05,.058,.138,ICE)
    _put(_joint)
    _orb=Node3D.new()
    _joint.add_child(_orb)
    if _begin("heart"):
        _form.gem(Vector3.ZERO,.196,.575,ICE)
        _form.arc(Vector3.ZERO,.612,0.,TAU,.029,BRASS,.047,28)
        _form.arc(Vector3.ZERO,.655,0.,TAU,.016,ICE,.021,28)
        for x in [-.61,.61]:
            _form.gem(Vector3.RIGHT*x,.089,.213,GOLD)
    _put(_orb)
    _fx(_joint,0,ICE,Vector3.ZERO,1.47)
    _glyph=_fx(self,1,ICE,Vector3.UP*.067,1.48)

func _gate()->void:
    var col:=ICE if _kind=="escape" else AMBER
    if _begin(_kind):
        var p:=Vector3.UP*1.24
        _form.arc(p,1.061,-2.483,2.483,.136,INDIGO,.26,30)
        _form.arc(p,.972,-2.47,2.47,.051,col,.129,30)
        _form.arc(p,1.15,-2.39,2.39,.039,GOLD,.18,30)
        for side in [-1,1]:
            var base:=Vector3(.858*side,0.,0.)
            _form.drum(0.,.124,.38,.31,STONE,8,base)
            _form.drum(.124,.093,.341,.231,GOLD,8,base)
            _form.drum(.217,.531,.25,.135,JADE,8,base)
            var outer:=base*1.34+Vector3.UP*1.58
            _form.beam(base+Vector3.UP*.176,outer,.101,BRASS,.207)
            _form.gem(outer+Vector3.UP*.096,.132,.575,GOLD)
            if _kind=="escape":
                # Leaves follow a second curling branch along the blue arch.
                for j in 6:
                    var a:float=side*(.4+.22*j)
                    var axis:=Basis(Vector3.FORWARD,a)
                    var root:=p+axis*Vector3(0.,1.129,-.018)
                    var shoot:=(Vector3(-.26*side,.167,0.) if j<4 else Vector3(-.354*side,.197,0.))
                    var tip:=root+axis*shoot
                    var stem:=root.lerp(tip,.5)
                    var blade:=axis*Vector3(.055,.077*side,0.)
                    var vein:=stem+Vector3.BACK*.054
                    _form.tri(root,stem+blade,vein,JADE)
                    _form.tri(stem+blade,tip,vein,JADE)
                    _form.tri(tip,stem-blade,vein,Color("65a490"))
                    _form.tri(stem-blade,root,vein,Color("65a490"))
                    _form.beam(root,vein,.023,GOLD)
                    _form.beam(vein,tip,.017,GOLD)
            for j in 4:
                var t:float=side*(j+1)*.391
                var q:=p+Vector3(sin(t),cos(t),.138)*1.065
                _form.gem(q,.081,.235,GOLD)
                _form.gem(q+Vector3.BACK*.047,.065,.141,col)
        _form.gem(Vector3(0.,2.285,.124),.196,.653,BRASS)
        _form.gem(Vector3(0.,2.293,.236),.136,.406,col)
        for j in 3:
            _form.box(Vector3(0.,.045+.061*j,.12-j*.105),Vector3(1.55-j*.091,.089,1.-.221*j),STONE)
    _put(self)
    _fx(self,2,col,Vector3.UP*1.214,2.371,2.506)
    _fx(self,0,col,Vector3(0.,2.31,.371),1.221)
