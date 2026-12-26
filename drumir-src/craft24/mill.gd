extends MeshInstance3D

# Only the water wheel spins. Hidden scenes consume no processing time.
func _process(dt:float):
	if is_visible_in_tree():rotate_z(.234*dt)
