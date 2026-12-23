extends SceneTree

const Runes=preload("res://workshop/runes.gd")

# Use the same HUD, draw calls and imported font metrics as the game. Keep
# a record of fitted strings for geometry tests even on the dummy renderer.
class MeasuredRunes extends "res://workshop/runes.gd":
	var labels:=[]
	func paint(h,e):
		labels.clear()
		super(h,e)
	func _fit(h,s:String,x:float,y:float,width:float,col:Color,font:Font,px:int,align:=.5):
		while px>14 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width:px-=1
		var w:=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
		labels.append([s,Rect2(x-w*align,y-px*.5,w,px),width])
		super(h,s,x,y,width,col,font,px,align)

var g
var e
var r
var count:=0
var failures:=0
var file:="user://forge18_%d.cfg"%Time.get_ticks_usec()

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,msg:String):
	count+=1
	if not ok:
		failures+=1
		if failures<=12:push_error(msg)

func wait_frame():
	await process_frame
	await process_frame

func spawn():
	g=load("res://world.tscn").instantiate()
	g.save_path=file
	e=g.gear
	r=MeasuredRunes.new()
	e.runes=r
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	await wait_frame()

func capture(name:String):
	var path:=OS.get_environment("CAPTURE")
	if path=="" or DisplayServer.get_name()=="headless":return
	await wait_frame()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path+"/"+name+".png")

func tap(id:String):
	await wait_frame()
	var h=g.hud
	check(h.zones.has(id),"missing %s on %s"%[id,g.page])
	if not h.zones.has(id):return
	var screen:=Rect2(Vector2.ZERO,h.size)
	for key in h.zones:
		var box:Rect2=h.zones[key]
		check(screen.encloses(box),"outside "+key)
		for other in h.zones:
			if key<other:check(not box.intersects(h.zones[other]),"overlap "+key+"/"+other)
	if g.page=="workshop" and e.temper.inscribing:
		check(r.labels.size()>17,"fitted text recorded")
		for i in r.labels.size():
			var a:Array=r.labels[i]
			check(screen.encloses(a[1]) and a[1].size.x<=a[2],"clipped "+a[0])
			for j in i:
				var b:Array=r.labels[j]
				if a[1].intersects(b[1]):check(false,a[0]+" overlaps "+b[0])
	var at:Vector2=h.zones[id].get_center()
	for down in [true,false]:
		var input:=InputEventScreenTouch.new()
		input.index=4
		input.pressed=down
		input.position=at
		h._input(input)
	await wait_frame()

func migration():
	var earlier:=ConfigFile.new()
	earlier.set_value("district","marks",{"0/1/boss":true,"1/0/boss":true,"4/0/boss":true,"v0/0/boss":true,"8/0/boss":true,"3/2/secret":true,"v15/0/boss":false})
	var old=Runes.new()
	old.read_save(earlier)
	check(old.pages==[3,2,0,0,0,0] and old.active==-1,"0.17 kill credit only for real boss flags")
	old.write(earlier)
	old.read_save(earlier)
	check(old.pages==[3,2,0,0,0,0],"no repeated credit after migration")
	earlier.set_value("forge17","rune_pages",[4,3,true,-1,"3",2])
	earlier.set_value("forge17","rune_first",[1,1000,7,6,21,16])
	earlier.set_value("forge17","rune_made",[true,true,true,true,true,true])
	earlier.set_value("forge17","rune_active",5)
	earlier.set_value("forge17","rune_mark",36)
	old.read_save(earlier)
	check(old.pages==[0,0,0,0,0,2] and old.made.count(true)==0 and old.marked==-1 and old.active==-1,"malformed rune data")
	var seen:={}
	for i in Runes.REGIONS.size():
		for area in Runes.REGIONS[i]:
			check(not seen.has(area) and old.family(area)==i and area in range(Runes.Plan.BOOK.size()),"unique region "+str(area))
			seen[area]=true
			old.fresh()
			for n in range(1,5):
				old._earn(area)
				check(old.pages[i]==mini(3,n),"three wins guarantee and cap")
			old.fresh()
			old._earn(area)
			old._earn(Runes.REGIONS[i][0 if area!=Runes.REGIONS[i][0] else 1])
			check(old.pages[i]==3,"exploration bonus")
	check(seen.size()==36,"all 36 dungeons")

func real_dungeon():
	g.emit_event("boss",4,"world")
	g.emit_event("kill",4,"warden")
	check(r.pages.count(0)==6,"only dungeon bosses count")
	g.locals.enter(4,"dungeon")
	for n in range(1,4):
		var guardian:Dictionary={}
		for f in g.foes:
			if f.kind=="boss":guardian=f
			else:f.dead=true
		check(not guardian.is_empty(),"guardian for run "+str(n))
		if guardian.is_empty():return
		g.damage_foe(guardian,999999.,Vector2.RIGHT)
		g.locals.kill(guardian)
		check(r.pages[0]==n and g.locals.done("boss"),"single fragment per death")
		var disk:=ConfigFile.new()
		check(disk.load(file)==OK and disk.get_value("forge17","rune_pages")[0]==n and disk.get_value("district","marks").has("4/0/boss"),"kill and fragments saved together")
		if n<3:
			for cmd in ["guide_open","guide_replay","guide_reset"]:g.command(cmd)
		await wait_frame()
	check(not r.made[0],"blueprint alone is not a rune")
	g.locals.enter(0,"city")
	g.paths.swap_lock=0.
	g.hp=g.max_hp

func badges():
	g.command("gear_open")
	await tap("gear_runes")
	check(e.temper.inscribing and r.choice==0,"menu enters collected blueprint")
	for size in [Vector2i(1600,720),Vector2i(1280,960),Vector2i(1280,720)]:
		root.size=size
		await tap("gear_rune5")
		check(g.hud.size.is_equal_approx(Vector2(size)) and r.choice==5,"mobile layout "+str(g.hud.size))
		await tap("gear_rune_next")
	await tap("gear_rune1")
	await capture("rune-scroll")
	for i in 6:
		await tap("gear_rune_next")
		check(r.area()==r.REGIONS[1][(i+1)%6],"cycle boss "+str(i))
	await tap("gear_rune_prev")
	var old:Vector3=g.hero.position
	await tap("gear_rune_pin")
	check(g.page=="tracker" and g.tracker.pin==g.tracker.Pin.FORGE17 and r.marked==34,"forge journal pinned")
	check(g.tracker.point()==g.wild.center(34)+g.locals.DEPTH and g.hero.position==old and g.locals.region==0,"marker is dungeon entrance, no movement")
	await tap("track16_read")
	check(e.temper.inscribing and r.area()==34,"return to exact source")
	await tap("gear_rune_make")
	check(not r.made[1] and r.notice.contains("страж"),"missing pages")
	g.emit_event("boss",0,"dungeon")
	g.emit_event("boss",27,"dungeon")
	check(r.pages[1]==3 and g.tracker.point()==null,"journal updates as soon as complete")
	g.town.data.xp=g.town.Growth.threshold(17)
	g.refresh_gear()
	await tap("gear_rune_make")
	check(not r.made[1] and r.notice.contains("18"),"no crafting at level 17")
	g.town.data.xp=g.town.Growth.threshold(18)
	g.refresh_gear()
	await tap("gear_rune_make")
	check(not r.made[1] and r.notice.contains("оружие"),"no crafting without tier II")
	e.made[0]=2
	e.worn[0]=2
	g.town.data.silver=2000
	e.materials.fill(100)
	g.crafting.bag.clear()
	await tap("gear_rune_make")
	check(not r.made[1] and r.notice.contains("заготовка") and g.town.data.silver==2000,"missing component")
	await tap("gear_rune_part")
	check(g.page=="crafting" and g.crafting.selected=="mail" and g.crafting.make("mail"),"craft the selected component through existing recipes")
	g.crafting.back()
	check(e.temper.inscribing and r.choice==1,"component back")
	g.bag.belt="mail"
	g.paths.swap_lock=2.
	await tap("gear_rune_make")
	check(not r.made[1] and g.crafting.stock("mail")==1,"combat lock")
	g.paths.swap_lock=0.
	e.materials[4]=2
	g.command("gear_rune_make")
	check(not r.made[1] and g.crafting.stock("mail")==1,"missing crystal")
	e.materials[4]=100
	g.town.data.silver=31
	g.command("gear_rune_make")
	check(not r.made[1] and e.stock(4)==100 and g.crafting.stock("mail")==1,"missing silver")
	g.town.data.silver=2000
	await capture("rune-ready")
	await tap("gear_rune_make")
	g.command("gear_rune_make")
	check(r.made[1] and r.active==-1 and g.town.data.silver==1968 and e.stock(4)==97 and g.crafting.stock("mail")==0 and g.bag.belt=="","single payment, separate equip")
	check(r.marked==-1 and g.tracker.pin==g.tracker.Pin.AUTO,"finished rune unpinned")
	await tap("gear_rune_fit")
	g.command("gear_rune_fit")
	check(r.active==1,"duplicate fit harmless")
	g.paths.swap_lock=2.
	await tap("gear_rune_out")
	check(r.active==1,"combat removal blocked")
	g.menu_back()
	check(g.page=="workshop" and not e.temper.opened,"Android back to equipment")
	g.command("gear_remove")
	check(e.worn[0]==2,"weapon cannot bypass lock")
	g.paths.swap_lock=0.
	g.command("gear_remove")
	check(e.worn[0]==0 and r.socketed(e)==-1 and r.active==1,"weapon removed, rune dormant")
	g.command("gear_grade2")
	g.command("gear_wear")
	check(r.socketed(e)==1,"weapon restores rune")
	await tap("gear_runes")
	await tap("gear_rune_out")
	check(r.active==-1 and r.made[1],"removal keeps rune")
	for i in 6:
		if i==1:continue
		await tap("gear_rune"+str(i))
		g.emit_event("boss",r.REGIONS[i][0],"dungeon")
		g.emit_event("boss",r.REGIONS[i][1],"dungeon")
		await tap("gear_rune_part")
		check(g.crafting.selected==r.PARTS[i] and g.crafting.make(r.PARTS[i]),"craftable "+r.PARTS[i])
		g.crafting.back()
		await tap("gear_rune_make")
		await tap("gear_rune_fit")
		check(r.active==i and r.made[i],"equip "+r.NAMES[i])
	check(g.town.data.silver==2000-6*r.FEE,"swapping is free")
	await capture("rune-collection")
	g.command("gear_back")
	g.command("gear_back")

func damage():
	g.locals.enter(1,"dungeon")
	var guardian:Dictionary={}
	for enemy in g.foes:
		if enemy.kind=="boss":guardian=enemy
	check(not guardian.is_empty(),"test target")
	if guardian.is_empty():return
	var dealt:=[]
	var taken:=[]
	for i in [-1,1,0]:
		guardian.maximum=10000.
		guardian.hp=guardian.maximum
		guardian.breach=0.
		r.active=i
		g.damage_foe(guardian,100.,Vector2.RIGHT)
		dealt.append(guardian.maximum-guardian.hp)
	for i in [-1,5]:
		r.active=i
		for smash in [true,false]:
			g.hp=g.max_hp
			g.invulnerable=0.
			g.take_hit(80.,null,smash)
			taken.append(g.max_hp-g.hp)
	check(dealt[1]>dealt[0] and dealt[0]>dealt[2],"actual boss damage "+str(dealt))
	check(taken[2]<taken[0] and taken[3]>taken[1],"actual incoming damage "+str(taken))

func effects():
	var foe:={"kind":"knight","hp":50.,"maximum":100.}
	for job in 3:
		g.build.job=job
		for id in range(1,10):
			e.worn[0]=id
			r.active=0
			check(r.attack(e,foe,false)==(1.10 if e.rank_of(id)>1 else 1.),"gear rank and class")
		foe.kind="boss"
		check(r.attack(e,foe,true)==.93,"fang weakness")
		r.active=1
		check(r.attack(e,foe,false)==1.12,"bastion boss")
		foe.kind="knight"
		check(r.attack(e,foe,false)==.93,"bastion weakness")
		r.active=2
		check(r.attack(e,foe,true)==1.10 and r.attack(e,foe,false)==.94,"strong attacks")
		r.active=3
		foe.hp=49.
		check(r.attack(e,foe,false)==1.12,"dusk finisher")
		foe.hp=50.
		check(r.attack(e,foe,true)==.94 and r.guard(e,true)==1.,"dusk threshold and no stacking")
		r.active=4
		g.hp=g.max_hp*.5
		check(r.guard(e,true)==1.05,"tide risk")
		g.hp-=1.
		check(r.guard(e,false)==.88,"tide protection")
		r.active=5
		check(r.guard(e,true)==.82 and r.guard(e,false)==1.06 and r.attack(e,foe,true)==1.,"frost and no stacking")

func run():
	root.size=Vector2i(1280,720)
	migration()
	await spawn()
	g.command("enter")
	await real_dungeon()
	await badges()
	g.save_game()
	var cfg:=ConfigFile.new()
	cfg.load(file)
	var codec=g.profiles.transfer
	var result=codec.decode(codec.encode(cfg))
	check(result!=null and result.get_value("forge17","rune_active")==5,"hero code round trip")
	g.queue_free()
	await wait_frame()
	await spawn()
	check(g.has_save and r.pages.count(3)==6 and r.made.count(true)==6 and r.socketed(e)==5,"cold reload")
	g.command("continue")
	damage()
	effects()
	e.fresh()
	check(r.active==-1 and r.marked==-1 and r.pages.count(0)==6 and r.made.count(false)==6,"isolated hero state")
	g.queue_free()
	await wait_frame()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	print("FORGE18 ",count," checks, ",failures," failures")
	quit(int(failures>0))
