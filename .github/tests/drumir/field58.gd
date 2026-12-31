extends "field57.gd"

# DEV57, 1652849. Same twenty movement frames and lens as field57.
# Compare the number and distribution of projected leaves, separately
# from screenshots. The parent checks paths, roots and triangle budgets.
const ARKH57:=[[4355,180],[11176,270],[15465,294]]

func sample57(id:int,q:int):
	super.sample57(id,q)
	if q==0:return
	if id==8:
		var row=w.chunks[w.cell(w.pos())].root.get_node("Road34_fern")
		var wake:Vector4=row.material_override.get_shader_parameter("walker28")
		if q>=2:
			verify(Vector2(wake.x,wake.y).distance_to(w.pos())<.01,"fresh footsteps after profile switch")
		print("FIELD58 forest q",q," wake ",wake," player ",w.pos())
		return
	var far:=0
	var patches:={}
	for y in WIDTH:
		for x in WIDTH:
			if not cover55[y*WIDTH+x]:continue
			var offset:=Vector2(x+.5-WIDTH*.5,y+.5-WIDTH*.5)*.08
			if offset.length_squared()<36. or offset.length_squared()>121.:continue
			far+=1
			patches[Vector2i(x/12,y/12)]=true
	var ref:Array=ARKH57[q-1]
	verify(far>ref[0]*1.15 and patches.size()>ref[1],"more Arkh foliage and plots q%d"%q)
	var count:=0
	for key in w.chunks:
		var chunk=w.chunks[key].root
		var rows=chunk.find_children("Road34_*","MultiMeshInstance3D",true,false)
		rows.append_array(chunk.find_children("Outwash34","MultiMeshInstance3D",true,false))
		for row in rows:
			if row.get_meta("area34",-1)!=id or row.has_meta("cape34"):continue
			verify(row.visibility_range_end==[0.,47.,48.,57.][q],"Arkh visibility q%d"%q)
			var centre:Vector3=row.global_transform*row.get_aabb().get_center()
			var distance:=centre.distance_to(g.camera.global_position)
			if distance>37. and distance<=row.visibility_range_end:
				count+=1
				if q==1:print("FIELD58 ",key," ",row.name," distance ",distance)
	if q==1:verify(count>=1,"far chunk visible in medium quality")
	print("FIELD58 Arkh q",q," far ",far," plots ",patches.size()," batches ",count)

func photo(label:String):
	await super.photo(label.replace("field57","field58"))
