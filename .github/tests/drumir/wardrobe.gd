extends SceneTree

# A completed cycle should warm every seated variant once. Keep checking
# the same caches when replacing the actor and changing quality mid-ride.
const Actor=preload("res://actors/actor.gd")
const Grip=preload("res://tailor28/grip.gd")
const Beast=preload("res://mounts/beast.gd")
const Ship=preload("res://mounts/ship.gd")
const Court=preload("res://light22/hero.gd")
var hero:Actor
var court=Court.new()
var errors:=0
var rides:=0

func _initialize():run.call_deferred()

func dress(n:int):
	court.apply(self,n>0)
	set_meta(&"rounded23",n>0)
	set_meta(&"sculpt24",n)
	hero.refit_armour23()
	hero.refit_sculpt24()

func run():
	var last:=Vector2i.ZERO
	for rep in 4:
		hero=Actor.new()
		root.add_child(hero)
		hero.setup("hero")
		for race in 3:
			for job in 3:
				hero.outfit(race,job,job)
				for n in [3,1,2,0]:
					dress(n)
					for on_horse in [true,false]:
						var seat:=Transform3D(Basis.IDENTITY,Beast.SEAT if on_horse else Ship.SEAT)
						hero.sit(.016,seat,on_horse,.6,.7)
						for q in [1,3,2,0,n]:
							dress(q)
							hero.sit(.016,seat,on_horse,-.62,.78)
						rides+=1
						hero.pose(.016,"idle",0.)
						if hero._detail.has_meta(Grip.ORIGINAL28):errors+=1
						if hero.sculpt24.detail and (hero.sculpt24.detail.skin!=hero._parts[0].skin or hero.sculpt24.detail.has_meta(Grip.ORIGINAL28)):errors+=1
		hero.free()
		await process_frame
		var counts:=Vector2i(Grip.seated_meshes.size(),Grip.seated_skins.size())
		if counts.x==0 or counts.y==0 or (rep>0 and counts!=last):errors+=1
		last=counts
		print("CACHE ",rep," mesh / skins ",counts," static MB ",OS.get_static_memory_usage()/1000000.," errors ",errors)
	if rides!=288:errors+=1
	print("FITTINGS ",rides," cycles, failures ",errors)
	quit(int(errors>0))
