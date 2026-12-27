extends RefCounted

# Only the body changes support. The collider, navigation and the save file
# always refer to the actual point on the shore. Neither endpoint is a
# second actor. Retain the two carrier frames across a quick reversal.
const DURATION:=.50
var phase:=0.
var blend:=0.
var deck:=Transform3D.IDENTITY
var saddle:=Transform3D.IDENTITY
var seat:=Transform3D.IDENTITY
var rudder:=0.
var pull:=0.
var sway:=0.
var weight:=0.
var load_pose:=Vector4.ZERO
# For the first 150 ms the departing support stays at the bank.
# A reversal retains the current support until the new take-off.
const PUSH:=.30
var launch_from_saddle:=false

func clear():
	phase=0.
	blend=0.
	load_pose=Vector4.ZERO
	sway=0.
	weight=0.
	rudder=0.
	pull=0.

func moving()->bool:
	return phase>0. and phase<1.

func advance(dt:float,land:bool,snap:bool):
	var target:=float(land)
	if snap:
		phase=target
		launch_from_saddle=land
	elif phase!=target:
		if not moving():launch_from_saddle=phase==1.
		phase=move_toward(phase,target,dt/DURATION)
		if absf(phase-target)<.00001:phase=target
	blend=smoothstep(0.,1.,phase)

# Approach the left stirrup. The mount runs alongside until the rider
# clears the saddle. Keep this visual offset out of pathfinding.
func show_saddle()->bool:
	if not moving():return phase==1.
	return phase>=(1.-PUSH if launch_from_saddle else PUSH)

func approach()->Vector3:
	return Vector3(1.02,0.,.32)*(1.-smoothstep(.45,.94,blend))

func hold_wheel(frame:Transform3D,turn:float,force:float):
	deck=frame
	rudder=turn
	pull=force

func hold_reins(frame:Transform3D,turn:float,b):
	saddle=frame
	sway=turn
	weight=b.weight
	load_pose=b.rider_load()

func pose(h,dt:float):
	if not moving():
		seat=saddle if phase==1. else deck
		if phase==1.:h.sit(dt,seat,true,sway,weight,load_pose)
		else:h.sit(dt,seat,false,rudder,pull)
		return
	# Rise above the gunwale before swinging the legs clear. Both ends
	# have zero relative velocity, including on a banked hull.
	var arc:=4.*blend*(1.-blend)
	seat=deck.interpolate_with(saddle,blend)
	seat.origin+=Vector3(-.186,.535,-.065)*arc
	seat.basis=seat.basis*Basis(Vector3.FORWARD,-.095*arc)
	h.sit(dt,seat,blend>=.5,lerpf(rudder,sway,blend),lerpf(pull,weight,blend),load_pose,blend)
