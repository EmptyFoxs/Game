extends SceneTree

const Hollows=preload("res://delves/hollows.gd")
const Art=preload("res://delves/landmarks.gd")
const Vault=preload("res://delves/vaults.gd")
const Ranges=preload("res://wild/packs/ranges.gd")
const Dens=preload("res://wild/packs/bestiary.gd")
var errors:=[]
var checks:=0

func check(condition:bool,detail:String):
	checks+=1
	if not condition:
		errors.append(detail)
		push_error(detail)

# Fingerprint only the geometry. Repainting the same object cannot satisfy
# the check, and different surrounding terrain cannot hide a duplicate.
func silhouette(i:int)->int:
	var art:=Art.new()
	art.index=i
	art.accent=Color(Art.CRAFT[i][0])
	art.shine=Color.WHITE
	art.ground=Color.WHITE
	art.wall=Color.GRAY
	art.rng.seed=82731
	art._landmark()
	check(art._vert.size()>72,"missing local landmark %d"%i)
	return hash(art._vert)

func _initialize():
	var dungeon:=Hollows.new()
	var forms:={}
	var arches:={}
	var creatures:={}
	var count:=0
	var peak:=0
	for i in 36:
		var stamp:=silhouette(i)
		check(not forms.has(stamp),"duplicate object %d"%i)
		forms[stamp]=true
		arches[Art.CRAFT[i][1]]=true
		var levels:=dungeon.floors(i)
		check(Ranges.UNDERGROUND[i].split(" ").size()==levels+1,"resident count %d"%i)
		for n in levels+1:
			var big:=n==levels
			var level:=0 if big else n
			var layout:=Vault.ID if big else 0
			var area:=Node3D.new()
			var data:Dictionary=dungeon.build(area,i,level,layout)
			var label:="%d / %s"%[i,data.title]
			var gallery:MeshInstance3D=area.get_node("Галереи")
			var surface:ShaderMaterial=gallery.material_override
			var extent:float=surface.get_shader_parameter("extent")
			var lights:ImageTexture=surface.get_shader_parameter("glow")
			check(extent==data.bounds.size.x and extent==(90. if big else 54.),"extent "+label)
			check(lights.get_width()==int(extent*2.) and lights.get_height()==lights.get_width(),"light field "+label)
			check(gallery.mesh.get_surface_count()==1,"draws "+label)
			var triangles:int=gallery.mesh.surface_get_array_index_len(0)/3
			peak=maxi(triangles,peak)
			var entry:=false
			for lamp in dungeon._lamps:
				if lamp[2]==5.05 and lamp[0].distance_to(data.start)<3.1 and lamp[1]==Color(Art.CRAFT[i][0]):
					entry=true
			check(entry,"missing local landmark beside stair "+label)
			var resident:=Ranges.dungeon(i,level,0,"",layout)
			check(Dens.DROPS.has(resident) and Dens.VITALITY.has(resident),"unknown resident "+label)
			check(Ranges.dungeon(i,level,1,"scout",layout)=="scout","patrol lost "+label)
			creatures[resident]=true
			check(not data.enemies.is_empty(),"no resident "+label)
			for site in data.sites:
				check(data.bounds.has_point(site.pos),"out of bounds "+label)
			dungeon.tick(.041,data.start)
			dungeon.unlock()
			dungeon.tick(.08,data.start)
			check(area.get_node("Реликвия").visible,"relic "+label)
			area.free()
			count+=1
	check(count==121 and forms.size()==36 and arches.size()==10,"coverage")
	print("CATACOMBS | %d levels, %d sculptures, %d arches, %d residents, peak %d triangles, %d checks, failures="%[count,forms.size(),arches.size(),creatures.size(),peak,checks],errors)
	quit(0 if errors.is_empty() else 1)
