extends SceneTree
var game
var failed := 0
var count := 0
var pairs := 0
var units := 0
func _initialize():
    OS.set_environment("ECHO_QA","1")
    call_deferred("start")
func check(ok,msg):
    if not ok:
        failed+=1
        printerr(msg," ",game.trail.index,":",game.trail.step)
func visible_count(expected):
    var alive := 0
    for f in game.foes:
        if f.dead: continue
        if f.node.is_visible_in_tree() and f.node.position.y>-.1 and f.hp>0: alive+=1
    check(alive==expected and game.alive_count()==expected,"Visible count mismatch")
func defeat_party():
    var alive=game.alive_count()
    count+=1
    units+=alive
    visible_count(alive)
    for f in game.foes.duplicate():
        if f.dead:continue
        game.damage_foe(f,10000.,Vector2.LEFT)
        alive-=1
        visible_count(alive)
func start():
    game=load("res://world.tscn").instantiate()
    game.save_path="user://lineage.cfg"
    root.add_child(game)
    game.sound.set_enabled(false)
    game.set_process(false)
    game.set_physics_process(false)
    game.quest_taken=true
    game.spawn_stage(0)
    game.panel("")
    await process_frame
    var t=game.trail
    t.active=true
    for i in t.TOTAL:
        t.index=i
        t.base=Vector2(0,14)
        t.route=0 if i<36 else 1+(i-36)/4
        for k in t.parts():
            t.step=k
            for f in game.foes:f.node.free()
            for item in t.decorations:item.free()
            game.foes.clear()
            game.arrows.clear()
            game.floating.clear()
            game.effects.clear()
            t.traps.clear()
            t.decorations.clear()
            t.points.clear()
            t.convoy=null
            game.hero.position=game.floor_pos(t.base)
            game.invulnerable=10.
            t.prepare()
            defeat_party()
            if t.kind=="ambush":
                pairs+=1
                t.tick(.02)
                check(t.second_party and game.alive_count()>0,"Missing second party")
                var expected=game.alive_count()
                game.grace=0.
                for n in 198:
                    for f in game.foes:
                        if not f.dead: t.ai.tick(f,1./60.)
                        game.update_foe(f,1./60.)
                    game.separate_actors()
                    game.update_arrows(1./60.)
                    visible_count(expected)
                defeat_party()
            t.base=t.destination
    print(count," parties, ",units," enemies, ",pairs," ambushes, ",failed," faults")
    t.active=false
    game.queue_free()
    await process_frame
    quit(1 if failed>0 else 0)
