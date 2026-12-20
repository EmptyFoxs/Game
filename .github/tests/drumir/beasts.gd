extends SceneTree
var game
var ai
var failed := 0
var warnings := 0
var fps := float(OS.get_environment("TEST_FPS")) if OS.has_environment("TEST_FPS") else 60.
var dt := 1./fps
func _initialize():
    OS.set_environment("ECHO_QA","1")
    call_deferred("start")
func burn(_p,_d,r,_style,t,_c):
    warnings+=1
    check(r>.1 and t>=0.0 and t<=1.0, "Invalid warning shape")
func check(result,message):
    if not result:
        failed+=1
        printerr("FAIL: ",message)
func test(role,zone=0,x=3.0):
    for f in game.foes:f.node.free()
    game.foes.clear()
    game.arrows.clear()
    game.grace=0.
    game.invulnerable=0.
    game.hp=game.max_hp
    game.state="idle"
    game.hero.position=game.floor_pos(Vector2(0,12.))
    var kind = "boss" if role=="warden" else ("archer" if role in ["shaman","archer"] else "knight")
    var f=game.spawn_enemy(kind,x,12.)
    ai.configure(f,role,zone)
    f.cool=0.
    f.hunt.delay=0.
    return f
func step(f,count=1):
    for n in ceili(count*fps/60.):
        ai.tick(f,dt)
        game.update_foe(f,dt)
        ai.warn(self,f)
func start():
    game=load("res://world.tscn").instantiate()
    game.save_path="user://huntcheck.cfg"
    root.add_child(game)
    game.sound.set_enabled(false)
    game.set_process(false)
    game.set_physics_process(false)
    game.quest_taken=true
    game.spawn_stage(0)
    game.panel("")
    ai=game.trail.ai if game.get("trail")!=null else game.ai
    await process_frame
    var names={}
    for i in 12:
        var w=test("warden",i)
        step(w)
        check(w.style=="sigil","Cast did not start %s"%i)
        check(w.hunt.targets.size()>=2,"Missing patterns %s"%i)
        names[w.title]=true
        step(w,62)
        check(game.hp==game.max_hp,"Early hit %s"%i)
        step(w,17)
        check(game.hp==game.max_hp-24,"Incorrect hit %s"%i)
        w=test("warden",i)
        step(w,3)
        game.hero.position.z+=4.5
        step(w,79)
        check(game.hp==game.max_hp,"Avoided mark hit %s"%i)
    check(names.size()==12,"Warden names")
    for index in 3:
        var role=ai.SPECIES[index]
        var zone=index+9
        for ordinary in ["worker","guard","stalker","shaman","archer","scout"]:
            var old=test(ordinary,zone)
            step(old,6)
            check(old.node.creature==null and old.title!="","Classic monster conflict")
        for type in [role,"warden"]:
            var reach=1.38 if type==role else 2.15
            var f=test(type,zone,reach)
            f.hunt.delay=120.
            step(f,75)
            check(f.attack>0,"No ordinary strike "+type)
            check(f.node.creature!=null,"Missing mesh")
            check(game.hp==game.max_hp-(27 if type=="warden" else 15),"Incorrect contact "+type+" hp "+str(game.hp)+" zone "+str(zone))
            var p=f.node.blade_points()
            check(p.size()==2 and p[0].is_finite() and p[1].is_finite() and p[0].distance_to(p[1])>.28,"Invalid live socket")
            f.dead=true
            step(f,220)
            check(not f.node.visible,"Despawn")
        var unit=test(role,zone,3.0)
        step(unit,10)
        check(game.hp==game.max_hp,"Early hit")
        if role=="frost":check(unit.hunt.lunge,"No pounce")
        else:check(unit.style=="sigil","Missing elemental attack")
        step(unit,58)
        check(game.hp==game.max_hp-(15 if role=="frost" else 14),"Missing special "+role+" "+str(game.hp))
        var dodged=test(role,zone,3.0)
        step(dodged,10)
        game.hero.position.z+=4.5
        step(dodged,76)
        check(game.hp==game.max_hp,"Dodged hit "+role)
    var v=test("shaman")
    step(v,10)
    check(v.style=="sigil","Shaman spell")
    game.damage_foe(v,14.,Vector2.RIGHT,true)
    step(v,53)
    check(game.hp==game.max_hp,"Interrupted mark struck")
    v=test("shaman")
    step(v,10)
    game.invulnerable=.2
    step(v,54)
    check(game.hp==game.max_hp,"Dodge")
    v=test("shaman")
    step(v,10)
    game.state="block"
    game.phase=.05
    game.face=Vector2.RIGHT
    step(v,54)
    check(game.hp==game.max_hp and v.hp<v.maximum,"Parry")
    step(v,10) # Let the hit flash complete before deleting the test actor.
    v=test("stalker",0,2.52)
    step(v,47)
    check(v.hunt.lunge and v.node.position.x<1.50,"Lunge")
    v=test("archer")
    v.attack=1
    step(v,51)
    check(game.arrows.size()==3,"Arrow fan")
    v=test("guard",0,1.3)
    step(v)
    check(ai.hit(v,12.)==12.,"Standard hit")
    game.hero.position.x=2.7
    check(ai.hit(v,12.)==15.,"Flank hit")
    v=test("scout",0,3.8)
    v.cool=1.5
    step(v,29)
    check(abs(v.node.position.z-12.)>.2,"Footwork")
    v=test("worker",0,3.8)
    step(v,129)
    check(v.attack>0,"Worker attack")
    for role in ["worker","guard","stalker","shaman","archer","scout","warden"]:
        v=test(role)
        v.dead=true
        step(v,200)
        check(not v.node.visible and game.arrows.is_empty() and game.hp==game.max_hp,"Dead AI "+role)
    print(fps," Hz, 12 wardens + 9 roles tested, warnings = ",warnings,", failures = ",failed)
    game.effects.clear()
    game.floating.clear()
    game.red=0.
    game.impact_time=0.
    var starter=test("warden",8)
    game.camera_target=game.hero.position
    game.update_camera(1)
    step(starter,49)
    if OS.get_environment("PHOTO")!="":
        await process_frame
        await RenderingServer.frame_post_draw
        root.get_texture().get_image().save_png(OS.get_environment("PHOTO")+"/sigil.png")
    game.queue_free()
    await process_frame
    quit(1 if failed>0 else 0)
