extends RefCounted
## Chapter 13. A sheet held against a lamp reveals a seal, while grazing
## light brings out the indentations. Save the physical pose and the finds.
enum Trace { SEAL = 1, BOAT = 2, HAND = 4 }
enum Custody { UNKNOWN, MEL, HALL, REGISTER }
const SLOTS:=12
const NOTES:={
	Trace.SEAL:"Печать уходит на соседний лист. В книге осталась половина.",
	Trace.BOAT:"Бумажный кораблик. На сгибе два раза вывели одну и ту же букву.",
	Trace.HAND:"В петле буквы остался мел. Рядом ладонь поменьше. Чья она?"
}
var slot:=0
var raised:=true
var fragment:=0
var found:=0
var custody:=Custody.UNKNOWN
var returned_ticket:=false
var copied:=false

func fresh():
	slot=0
	raised=true
	fragment=0
	found=0
	custody=Custody.UNKNOWN
	returned_ticket=false
	copied=false

func turn(steps:int):
	if custody==Custody.UNKNOWN:slot=posmod(slot+steps,SLOTS)

func slide(offset:int):
	if custody==Custody.UNKNOWN:fragment=clampi(fragment+offset,-2,2)

func tilt():
	if custody==Custody.UNKNOWN:raised=not raised

func angle()->float:
	return TAU*float(slot)/SLOTS

func direction()->Vector2:
	return Vector2.UP.rotated(angle())

func contrast(trace:int)->float:
	# The crest, the top edge of the sail and the chalk loop cast shadows
	# in different directions. The edges fade, so a touch need not be exact.
	if trace not in NOTES or raised!=(trace==Trace.SEAL):return 0.
	var light:=2 if trace==Trace.SEAL else 9 if trace==Trace.BOAT else 5
	var level:=maxf(0.,cos(angle()-TAU*float(light)/SLOTS))
	if trace==Trace.HAND:level*=maxf(0.,1.-.40*absf(fragment-1.))
	return level*level

func examine()->int:
	if custody!=Custody.UNKNOWN:return 0
	for trace in [Trace.HAND,Trace.SEAL,Trace.BOAT]:
		if (found & trace)==0 and contrast(trace)>.70:
			found|=trace
			return trace
	return 0

func options()->Array:
	if custody!=Custody.UNKNOWN or (found & 6)!=6:return []
	var choices:=[Custody.MEL,Custody.HALL]
	if found==7:choices.append(Custody.REGISTER)
	return choices

func give(to:int)->bool:
	if to not in options():return false
	custody=to
	returned_ticket=to!=Custody.MEL
	copied=to==Custody.REGISTER
	return true

func write(cfg:ConfigFile):
	for key in ["slot","raised","fragment","found","custody","returned_ticket","copied"]:
		cfg.set_value("chronicle","lamp24_"+key,get(key))

func read_save(cfg:ConfigFile):
	fresh()
	for key in ["slot","raised","fragment","found"]:
		var value=cfg.get_value("chronicle","lamp24_"+key,get(key))
		if typeof(value)==typeof(get(key)):set(key,value)
	slot=posmod(slot,SLOTS)
	found=found & 7
	fragment=clampi(fragment,-2,2)
	var owner=cfg.get_value("chronicle","lamp24_custody",0)
	if owner is int and owner in options():give(owner)
