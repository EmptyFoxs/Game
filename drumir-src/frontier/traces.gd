extends RefCounted

# One batch of alternating paw prints, on the final stretch outside the city.
# Skip solid surfaces instead of painting a path through a wall or the sea.
var footprint:MeshInstance3D
var tint:StandardMaterial3D

func clear():
	if is_instance_valid(footprint):
		footprint.hide()
		footprint.queue_free()
	footprint=null
	tint=null

func _oval(w,st:SurfaceTool,p:Vector2,axis:Vector2,rx:float,rz:float):
	var a:=axis.orthogonal()*rx
	var b:=axis*rz
	var start:Vector3=w.g.floor_pos(p,.052)
	for i in 9:
		st.add_vertex(start)
		for j in [i,i+1]:
			var v:=p+a*cos(TAU*j/9.)+b*sin(TAU*j/9.)
			st.add_vertex(w.g.floor_pos(v,.052))

func show(w,region:int,to:Vector2,alpha:float):
	if is_instance_valid(footprint) and not footprint.is_queued_for_deletion():
		tint.albedo_color=Color(.99,.79,.39,.69+sin(alpha*4.2)*.19)
		return
	footprint=MeshInstance3D.new()
	w.root.add_child(footprint)
	footprint.name="Tracks"
	footprint.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tint=StandardMaterial3D.new()
	tint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	tint.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	tint.cull_mode=BaseMaterial3D.CULL_DISABLED
	tint.albedo_color=Color("ffca66a8")
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(tint)
	var axis:Vector2=w.center(region).direction_to(to)
	var step:=1.8
	var prints:=0
	for i in 12:
		var p:=to-axis*step+axis.orthogonal()*(.24 if i%2 else -.24)
		step+=1.08
		if not w.data.land(p) or not w.valid(p,.32):continue
		_oval(w,st,p,axis,.144,.115)
		for j in [-1.,0.,1.]:
			var toe:Vector2=p+axis*(.20-.042*absf(j))+axis.orthogonal()*j*.141
			_oval(w,st,toe,axis,.05,.074)
		prints+=1
	if prints>0:footprint.mesh=st.commit()
