extends "lens154.gd"

# Compare with Atlas._fit at its minimum body font, before the ellipsis.
# Run the two original orders, including the changed posts in 155.
var widest:=0.
var first_post:={}
var seen_hints:={}

func fits154(note:String):
	var width:float=g.hud.BODY.get_string_size(note,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
	widest=maxf(widest,width)
	ok(width>0. and width<=514.,"uncut terrace banner "+note)

func take(label:String):
	await super.take(label)
	if not failed.is_empty():return
	var item:Dictionary=w.objs[w.focus]
	var track:MeshInstance3D=item.node.get_node("Track")
	var geometry:=hash(track.mesh.get_faces())
	if label.ends_with("-return"):
		var side:int=g.saga.witness.history[Terrace.KEY][2]
		if not ok(first_post.has(item.job) and first_post[item.job]!=geometry,"returned post changes its silhouette"):return
		fits154(Terrace.AFTER[side])
		if side:
			ok(seen_hints.size()==6,"all six stages visited")
			print("CLARITY154 ",seen_hints.size()," stages max ",widest," px of 514")
		return
	var stage:=Terrace.stage(g.saga)
	var hint:=Terrace.hint(g.saga)
	seen_hints[stage]=hint
	fits154(hint)
	if stage==Terrace.BOTH:
		ok(hint.contains("Плащ") and hint.contains("Смолу"),"both ways in the same notice")
		first_post[item.job]=geometry
	if stage==0:fits154(Terrace.TORN)
	if item.job==1:
		var western:=INF
		var edge:=Vector3.ZERO
		for point in track.mesh.get_faces():
			if point.y>.14 and point.x<western:
				western=point.x
				edge=track.to_global(point)
		if not ok(western<-.8,"western scratch visible beyond the clay centre"):return
		var screen:=root.get_final_transform()
		var pixel:Vector2=screen*g.camera.unproject_position(edge)
		var feet:Vector2=screen*g.camera.unproject_position(g.hero.global_position)
		var head:Vector2=screen*g.camera.unproject_position(g.hero.global_position+Vector3.UP*1.9)
		var margin:=pixel.distance_to(Geometry2D.get_closest_point_to_segment(pixel,feet,head))
		print("CLARITY154 ",label," western scratch to hero axis ",margin," px")
		ok(g.camera.is_position_in_frustum(edge) and margin>20.,"western claw mark outside the centre of the cloak")
