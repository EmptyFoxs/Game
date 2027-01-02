extends RefCounted

const BOOK=preload("res://saga/volumes.gd")
const ROOMS={"inn":"Таверна","castle":"Замок","temple":"Храм","market":"Рынок","forge":"Кузница","house":"Дом","cellar":"Подвал"}
const PATHS=preload("res://chapters/promises.gd").PATHS
const DEEDS=preload("res://chapters/promises.gd").DEEDS
const NOTES=preload("res://chapters/letters.gd").NOTES
const BOND=BOOK.STEPS
const TOTAL=9*BOOK.STEPS
var g
var field=preload("res://saga/kirill34.gd").new()
var token=preload("res://saga/token34.gd").new()
var reader=preload("res://saga/reader.gd").new()
var trials=preload("res://saga/trials.gd").new()

# The number of recorded answers is the next objective. A receipt shows
# the last result before continuing. Paid is retained across all replays.
var answers:=[]
var paid:=0
# Completed original scenes are kept by stable index until the new story
# catches up with them. A replay may have earned more loot than it has answers.
var imported:={}
var old_paid:=0
var pending:=[]
var active:=false
var receipt:=false
var awarded:=false
var main_count:=0
var count:int:
	get:return trace_count if tracing else (oath_count if oath else main_count)
	set(value):
		if tracing:trace_count=value
		elif oath:oath_count=value
		else:main_count=value
var state:=0
# 0 = direct route, 1 = scouting, 2 = dispatch, 3 = scouting complete.
var scout:=0

# Cross-volume promises add routes without overwriting a partial hunt.
# A deed is an extra, unrewarded decision after a trial, before the receipt.
var oath:=false
var oath_count:=0
var used_paths:={}
var deeds:={}
var passed:=false
var legacy_trial:=false

func _reset_paths():
	oath=false
	oath_count=0
	passed=false
	legacy_trial=false

# The extra lead has its own objective. Changing leads never consumes a
# puzzle move, overwrites a scouting dispatch or resets a partial hunt.
var tracing:=false
var trace_count:=0
var decision:=-1
var traces:={}
const SUPPORT_SPAN=5
const WINGS=56
const RIFT=130

var view:="shelf"
var selected:=0
var diary:=0
var postscript:=0
var message:=""
var suggested:=-1
var twin=preload("res://saga/twin163.gd").new()
var accounts=preload("res://saga/deposition34.gd").new()
var plaza=preload("res://saga/plaza34.gd").new()
var fittings=preload("res://saga/fittings34.gd").new()
var witness=preload("res://saga/witness34.gd").new()
var return_page:=""

func setup(game):
	g=game

func fresh():
	accounts.reset()
	plaza.reset()
	fittings.reset()
	witness.reset()
	token.reset()
	field.reset()
	field.choice.clear()
	field.silver.packed=false
	answers=[]
	paid=0
	imported.clear()
	old_paid=0
	pending=[]
	active=false
	receipt=false
	awarded=false
	main_count=0
	scout=0
	traces.clear()
	deeds.clear()
	used_paths.clear()
	_reset_paths()
	_reset_trace()
	state=0
	view="shelf"
	selected=0
	diary=0
	postscript=0
	return_page=""
	_clear_tip()

func write(cfg:ConfigFile):
	accounts.write(cfg)
	plaza.write(cfg)
	fittings.write(cfg)
	witness.write(cfg)
	token.write(cfg)
	field.write(cfg)
	cfg.set_value("saga","edition",63)
	cfg.set_value("saga","oath",oath)
	cfg.set_value("saga","oath_count",oath_count)
	cfg.set_value("saga","deeds",deeds.duplicate())
	cfg.set_value("saga","paths",used_paths.duplicate())
	cfg.set_value("saga","passed",passed)
	cfg.set_value("saga","legacy_trial",legacy_trial)
	cfg.set_value("saga","imported",imported.duplicate())
	cfg.set_value("saga","old_paid",old_paid)
	cfg.set_value("saga","pending",pending.duplicate())
	cfg.set_value("saga","answers",answers.duplicate())
	cfg.set_value("saga","paid",paid)
	cfg.set_value("saga","active",active)
	cfg.set_value("saga","receipt",receipt)
	cfg.set_value("saga","awarded",awarded)
	cfg.set_value("saga","count",main_count)
	cfg.set_value("saga","scout",scout)
	cfg.set_value("saga","state",state)
	cfg.set_value("saga","traces",traces.duplicate())
	cfg.set_value("saga","tracing",tracing)
	cfg.set_value("saga","trace_count",trace_count)
	cfg.set_value("saga","decision",decision)

func _integer(cfg:ConfigFile,key:String)->int:
	var n=cfg.get_value("saga",key,0)
	return n if n is int else 0

func _credit(i:int,value:Variant)->bool:
	return i>=0 and i<TOTAL and value is int and (value in [0,1] if scene(i)[0]=="vow" else value==-1)

func _advance():
	while imported.has(answers.size()):
		answers.append(imported[answers.size()])
		imported.erase(answers.size()-1)
		paid=maxi(paid,answers.size())
	_prepare()
	if not pending.is_empty() and not finished() and pending[0]==current():
		count=clampi(pending[1],0,needed())
		if BOOK.SCOUT.has(current()) and count<needed():scout=clampi(pending[2],0,3)
		legacy_trial=ready()
		state=trials.restored(encounter(),pending[3]) if ready() else trials.initial(encounter())
		pending=[]

func _migrate(cfg:ConfigFile,data:Array):
	for n in mini(data.size(),BOOK.LEGACY.size()):
		var i:=BOOK.expanded(n)
		if not _credit(i,data[n]):break
		imported[i]=data[n]
	old_paid=maxi(imported.size(),clampi(_integer(cfg,"paid"),0,BOOK.LEGACY.size()))
	if imported.size()==data.size() and data.size()<BOOK.LEGACY.size() and not is_same(cfg.get_value("saga","receipt",false),true):
		pending=[BOOK.expanded(data.size()),_integer(cfg,"count"),_integer(cfg,"scout"),_integer(cfg,"state")]
	active=is_same(cfg.get_value("saga","active",false),true)
	_advance()

func rewarded(i:int)->bool:
	if i<paid:return true
	var order:=BOOK.ORIGINAL.find(i%BOOK.STEPS)
	return order!=-1 and book(i)*6+order<old_paid

func read_save(cfg:ConfigFile):
	fresh()
	if not cfg.has_section("saga"):return
	token.read_save(cfg)
	paid=clampi(_integer(cfg,"paid"),0,TOTAL)
	var data=cfg.get_value("saga","answers",[])
	if not data is Array:return
	if _integer(cfg,"edition")<10:
		paid=0
		_migrate(cfg,data)
		return
	old_paid=clampi(_integer(cfg,"old_paid"),0,BOOK.LEGACY.size())
	var archive=cfg.get_value("saga","imported",{})
	if archive is Dictionary:
		for i in archive:
			if i is int and i>=data.size() and i%BOOK.STEPS in BOOK.ORIGINAL and _credit(i,archive[i]):imported[i]=archive[i]
	var checkpoint=cfg.get_value("saga","pending",[])
	if checkpoint is Array and checkpoint.size()==4 and checkpoint.all(func(n):return n is int):pending=checkpoint
	for value in data:
		if answers.size()>=TOTAL or not value is int:break
		if scene(answers.size())[0]=="vow":
			if not value in [0,1]:break
		elif value!=-1:break
		answers.append(value)
	if data.size()!=answers.size():
		# A broken suffix must never credit a pending objective.
		paid=maxi(paid,answers.size())
		_prepare()
		return
	paid=maxi(paid,answers.size())
	accounts.read_save(self,cfg)
	var saved=cfg.get_value("saga","traces",{})
	if saved is Dictionary:
		for i in saved:
			if i is int and i>=0 and i<answers.size() and saved[i] is int and saved[i] in [0,1]:
				traces[i]=saved[i]
	var remembered=cfg.get_value("saga","deeds",{})
	if remembered is Dictionary:
		for i in remembered:
			if i is int and i<answers.size() and DEEDS.has(i) and remembered[i] is int and remembered[i] in [0,1]:
				deeds[i]=remembered[i]
	var paths=cfg.get_value("saga","paths",{})
	if paths is Dictionary:
		for i in paths:
			if i is int and i<answers.size() and paths[i] is int and paths[i]>=0 and paths[i]==promise(i):
				used_paths[i]=paths[i]
	receipt=not answers.is_empty() and is_same(cfg.get_value("saga","receipt",false),true)
	awarded=receipt and is_same(cfg.get_value("saga","awarded",false),true)
	active=(receipt or not finished()) and is_same(cfg.get_value("saga","active",false),true)
	if not receipt and not finished():
		var prior:=_integer(cfg,"count")
		if current()==266 and _integer(cfg,"edition")<63 and prior==1 and not _has_help("kill"):prior=0
		if current() in [247,248] and _integer(cfg,"edition")<56 and prior==1 and not _has_help("gather" if current()==247 else "kill"):prior=0
		if current()==239 and _integer(cfg,"edition")<53 and prior<3-int(_has_help("kill")):prior=0
		if current()==234 and _integer(cfg,"edition")<51 and prior==1 and not _has_help("kill"):prior=0
		if current()==227 and _integer(cfg,"edition")<49 and prior==1 and not _has_help("gather"):prior=0
		if current()==219 and _integer(cfg,"edition")<46 and prior==1 and not _has_help("kill"):prior=0
		if current()==220 and _integer(cfg,"edition")<46 and prior==1 and not _has_help("gather"):prior=0
		if current()==203 and _integer(cfg,"edition")<41 and prior==1 and not _has_help("kill"):prior=0
		if current()==201 and _integer(cfg,"edition")<40 and prior==1 and not _has_help("gather"):prior=0
		if current()==200 and _integer(cfg,"edition")<40 and prior<3-int(_has_help("kill")):prior=0
		if current()==192 and _integer(cfg,"edition")<38 and prior==1 and not _has_help("kill"):prior=0
		if current()==186 and _integer(cfg,"edition")<37 and prior==1 and not _has_help("gather"):prior=0
		if current()==178 and _integer(cfg,"edition")<34 and prior==1 and not _has_help("gather"):prior=0
		if current()==176 and _integer(cfg,"edition")<33 and prior==1 and not _has_help("kill"):prior=0
		if current()==170 and _integer(cfg,"edition")<31 and prior==1 and not _has_help("gather"):prior=0
		if current()==169 and _integer(cfg,"edition")<30 and prior==1 and not _has_help("kill"):prior=0
		if current()==155 and _integer(cfg,"edition")<23 and prior<3-int(_has_help("kill")):prior=0
		count=clampi(prior,0,needed())
		if BOOK.SCOUT.has(current()) and not ready():scout=clampi(_integer(cfg,"scout"),0,3)
		if scout==0 and not ready() and promise(current())>=0:
			oath=is_same(cfg.get_value("saga","oath",false),true)
			if oath:oath_count=clampi(_integer(cfg,"oath_count"),0,1)
		# A mid-puzzle 0.18 save keeps its active puzzle until the receipt.
		legacy_trial=ready() and (_integer(cfg,"edition")<19 or is_same(cfg.get_value("saga","legacy_trial",false),true))
		passed=ready() and scout!=2 and not legacy_trial and (DEEDS.has(current()) or mirror_detour()) and is_same(cfg.get_value("saga","passed",false),true)
		state=trials.restored(encounter(),_integer(cfg,"state")) if ready() else trials.initial(encounter())

		trace_count=clampi(_integer(cfg,"trace_count"),0,trace_needed())
		if current()==238 and _integer(cfg,"edition")<53 and _integer(cfg,"trace_count")==1 and not _has_help("kill"):trace_count=0
		if current()==264 and _integer(cfg,"edition")<62 and _integer(cfg,"trace_count")==1 and not _has_help("gather"):trace_count=0
		if current()==256 and _integer(cfg,"edition")<60 and _integer(cfg,"trace_count")==1 and not _has_help("gather"):trace_count=0
		if current()==252 and _integer(cfg,"edition")<58 and _integer(cfg,"trace_count")==1 and not _has_help("kill"):trace_count=0
		if current()==249 and _integer(cfg,"edition")<57 and _integer(cfg,"trace_count")==1 and not _has_help("gather"):trace_count=0
		if current()==241 and _integer(cfg,"edition")<54 and _integer(cfg,"trace_count")==1 and not _has_help("gather"):trace_count=0
		if current()==236 and _integer(cfg,"edition")<52 and _integer(cfg,"trace_count")==1 and not _has_help("gather"):trace_count=0
		if current()==229 and _integer(cfg,"edition")<50 and _integer(cfg,"trace_count")==1 and not _has_help("gather"):trace_count=0
		if current()==218 and _integer(cfg,"edition")<46 and _integer(cfg,"trace_count")==1 and not _has_help("kill"):trace_count=0
		if current()==213 and _integer(cfg,"edition")<45 and _integer(cfg,"trace_count")==1 and not _has_help("gather"):trace_count=0
		if current()==204 and _integer(cfg,"edition")<42 and _integer(cfg,"trace_count")==1 and not _has_help("kill"):trace_count=0
		if current()==199 and _integer(cfg,"edition")<40 and _integer(cfg,"trace_count")==1 and not _has_help("gather"):trace_count=0
		if current()==194 and _integer(cfg,"edition")<39 and _integer(cfg,"trace_count")==1 and not _has_help("kill"):trace_count=0
		if current()==188 and _integer(cfg,"edition")<37 and _integer(cfg,"trace_count")==1 and not _has_help("gather"):trace_count=0
		if current()==176 and _integer(cfg,"edition")<33 and _integer(cfg,"trace_count")==1 and not _has_help("gather"):trace_count=0
		var selected_decision=cfg.get_value("saga","decision",-1)
		if trace_count==trace_needed() and selected_decision is int and selected_decision in [0,1]:
			decision=selected_decision
		tracing=decision<0 and is_same(cfg.get_value("saga","tracing",false),true)

	plaza.read_save(cfg)
	plaza.verse.read_save(self,cfg)
	witness.read_save(cfg)
	if current()==81 and trace_count==1 and not plaza.Formation81.phase(self):
		# A single kill used to finish the old patrol with help.
		if _has_help("kill"):
			trace_count=2
			var legacy=cfg.get_value("saga","decision",-1)
			if legacy is int and legacy in [0,1]:
				decision=legacy
				tracing=false
		else:witness.progress[plaza.Formation81.SHADOW]=1
	if current()==140 and not receipt:
		if not witness.history.has(witness.Loom.KEY) and _integer(cfg,"count")<3-int(_has_help("kill")):main_count=0
		if decision<0 and not witness.history.has(witness.Loom.TRACE):trace_count=0
	_restore_chronos(_integer(cfg,"edition"))
	for key in [656,657,660,661,664,665,668,669,672,673,676,677,680,681,684,685,688,689,692,693,696,697,700,701,704,705,708,709,712,713,716,717,720,721,722,724,725,728,729,732,733,736,737,740,741,744,745,748,749,752,753,756,757,760,761,764,765,768,769,772,773,776,777,778,780,781,784,785,788,789,792,793,796,797,800,801,804,805,808,809,812,813,816,817,820,821,824,825,818,828,829,832,833,836,837,840,841,842,844,845,848,849,850,852,853,856,857,860,861,864,865,868,869,872,873,876,877,880,881,882,884,885,888,889,890,892,893,896,897,900,901,904,905,908,909,912,913,914,916,917,920,921,924,925,928,929,932,933,936,937,940,941,944,945,948,949,952,953,956,957,958,960,961,964,965,968,969,972,973,976,977,980,981,982,984,985,986,988,989,992,993,996,997,1000,1001,1004,1005,1008,1009,1012,1013,1014,1016,1017,1020,1021,1024,1025,1028,1029,1032,1033,1036,1037,1040,1041,1042,1044,1045,1048,1049,1052,1053,1056,1057,1058,1060,1061,1064,1065,1068,1069,1070,1072,1073,1076,1077,1078]:
		var introduced:=63 if key>=1064 else 62 if key>=1052 else 61 if key>=1040 else 60 if key>=1024 else 59 if key>=1012 else 58 if key>=1004 else 57 if key>=996 else 56 if key>=984 else 55 if key>=972 else 54 if key>=960 else 53 if key>=952 else 52 if key>=940 else 51 if key>=928 else 50 if key>=916 else 49 if key>=904 else 48 if key>=892 else 47 if key>=884 else 46 if key>=864 else 45 if key>=848 else 44 if key>=840 else 43 if key==818 or key>=828 else 42 if key>=816 else 41 if key>=808 else 40 if key>=796 else 39 if key>=776 else 38 if key>=756 else 37 if key>=744 else 36 if key>=732 else 35 if key>=720 else 34 if key>=708 else (33 if key>=696 else (32 if key>=684 else (31 if key>=680 else (30 if key>=672 else 29))))
		if _integer(cfg,"edition")<introduced:
			witness.history.erase(key)
			witness.progress.erase(key)
		elif key/4==current() and not receipt and witness.history.has(key):
			if key in [722,778,818,842,850,882,890,914,958,982,986,1014,1042,1058,1070,1078]:
				if promise(current())!=witness.history[key][2]:
					witness.history.erase(key)
					oath_count=0
				else:oath_count=1
			elif key%4:trace_count=1
			else:main_count=1
			witness.progress.erase(key)
	if _integer(cfg,"edition")<42 and not receipt and current()==204 and _integer(cfg,"trace_count")==1 and not trace_count:witness.progress[817]=1
	if _integer(cfg,"edition")<41 and not receipt and current()==203 and not main_count and _integer(cfg,"count")==1:witness.progress[812]=1
	if _integer(cfg,"edition")<40 and not receipt:
		if current()==199 and _integer(cfg,"trace_count")==1 and not trace_count:witness.progress[797]=1
		if current()==201 and not main_count and _integer(cfg,"count")==1:witness.progress[804]=1
		if current()==200 and not main_count and _integer(cfg,"count") in [1,2]:witness.progress[800]=_integer(cfg,"count")
	if _integer(cfg,"edition")<46 and not receipt and current()==218 and _integer(cfg,"trace_count")==1 and not trace_count:witness.progress[873]=1
	if _integer(cfg,"edition")<45 and not receipt and current()==213 and _integer(cfg,"trace_count")==1 and not trace_count:witness.progress[853]=1
	if _integer(cfg,"edition")<46 and not receipt and current() in [219,220] and not main_count and _integer(cfg,"count")==1:witness.progress[4*current()]=1
	if _integer(cfg,"edition")<53 and not receipt:
		if current()==238 and _integer(cfg,"trace_count")==1 and not trace_count:witness.progress[953]=1
		if current()==239 and not main_count and _integer(cfg,"count") in [1,2]:witness.progress[956]=_integer(cfg,"count")
		if current()==239 and not main_count:witness.Last239.restore(self)
	if current()==269 and witness.progress.has(1078):
		var route269:int=promise(269)
		if route269<0 or witness.progress[1078] not in [1+2*route269,2+2*route269]:witness.progress.erase(1078)
	if current()==267 and witness.progress.has(1070):
		var route267:int=promise(267)
		if route267<0 or witness.progress[1070] not in [1+2*route267,2+2*route267]:witness.progress.erase(1070)
	if current()==264 and witness.progress.has(1058):
		var route264:int=promise(264)
		if route264<0 or witness.progress[1058] not in [1+2*route264,2+2*route264]:witness.progress.erase(1058)
	if current()==260 and witness.progress.has(1042):
		var shift:int=promise(260)
		var step:int=witness.progress[1042]
		if shift<0 or step not in [1+shift*2,2+shift*2]:witness.progress.erase(1042)
	if current()==253 and witness.progress.has(1014) and not witness.Vow253.stage(self):witness.progress.erase(1014)
	if current()==246 and witness.progress.has(986) and not witness.Vow246.stage(self):witness.progress.erase(986)
	if _integer(cfg,"edition")<56 and current() in [247,248] and not receipt and not main_count and _integer(cfg,"count")==1:
		witness.progress[4*current()]=1
	if current()==245 and witness.progress.has(982) and not witness.Vow245.stage(self):witness.progress.erase(982)
	if current()==239 and witness.progress.has(958) and not witness.Vow239.stage(self):witness.progress.erase(958)
	if _integer(cfg,"edition")<58 and not receipt and current()==252 and _integer(cfg,"trace_count")==1 and not trace_count:witness.progress[1009]=1
	if _integer(cfg,"edition")<57 and not receipt and current()==249 and _integer(cfg,"trace_count")==1 and not trace_count:witness.progress[997]=1
	if _integer(cfg,"edition")<54 and not receipt and current()==241 and _integer(cfg,"trace_count")==1 and not trace_count:witness.progress[965]=1
	if _integer(cfg,"edition")<52 and not receipt and current()==236 and _integer(cfg,"trace_count")==1 and not trace_count:witness.progress[945]=1
	if _integer(cfg,"edition")<51 and not receipt and current()==234 and not main_count and _integer(cfg,"count")==1:witness.progress[936]=1
	if _integer(cfg,"edition")<50 and not receipt and current()==229 and _integer(cfg,"trace_count")==1 and not trace_count:witness.progress[917]=1
	if _integer(cfg,"edition")<49 and not receipt and current()==227 and not main_count and _integer(cfg,"count")==1:witness.progress[908]=1
	if current()==228 and witness.progress.has(914) and not witness.Vow228.stage(self):witness.progress.erase(914)
	if current()==222 and witness.progress.has(890) and not witness.Vow222.stage(self):witness.progress.erase(890)
	if current()==220 and witness.progress.has(882) and not witness.Vow220.stage(self):witness.progress.erase(882)
	if current()==212 and witness.progress.has(850) and not witness.Vow212.stage(self):witness.progress.erase(850)
	if current()==210 and witness.progress.has(842) and not witness.Vow210.stage(self):witness.progress.erase(842)
	if current()==204 and witness.progress.has(818) and not witness.Oath204.stage(self):witness.progress.erase(818)
	if current()==194 and not receipt:
		if _integer(cfg,"edition")<39 and _integer(cfg,"trace_count")==1 and not trace_count:
			witness.progress[witness.Crystal194.TRACE]=1
		if promise(194)<0 or (promise(194)==1 and witness.progress.get(778,0)>2):witness.progress.erase(778)
	if current()==180 and promise(180)==1 and witness.progress.get(722,0)>2:witness.progress.erase(722)
	if _integer(cfg,"edition")<38 and not receipt and current()==192 and _integer(cfg,"count")==1 and not main_count:
		witness.progress[witness.Trail192.KEY]=1
	if _integer(cfg,"edition")<37 and not receipt:
		if current()==186 and _integer(cfg,"count")==1 and not main_count:witness.progress[witness.Snow186.KEY]=1
		if current()==188 and _integer(cfg,"trace_count")==1 and not trace_count:witness.progress[witness.Unicorn188.TRACE]=1
	# One of two mirror shards survives a transfer from the old gathering task.
	if current()==178 and not receipt and _integer(cfg,"edition")<34 and _integer(cfg,"count")==1 and not main_count:
		witness.progress[witness.Ray178.KEY]=1
	# Edition 32 used two ordinary kills and two samples. Preserve one
	# useful action on each unfinished line, without inventing a choice.
	if current()==176 and not receipt and _integer(cfg,"edition")<33:
		if _integer(cfg,"count")==1 and not main_count:witness.progress[witness.Sand176.KEY]=witness.Sand176.SHIELD+1
		if _integer(cfg,"trace_count")==1 and not trace_count:witness.progress[witness.Sand176.TRACE]=1
	if current()==170 and not receipt and _integer(cfg,"edition")<31 and _integer(cfg,"count")==1 and not _has_help("gather"):
		witness.progress[witness.Tide170.KEY]=witness.Tide170.WEST
	# A guard cleared under the old rules buys the first metre on the tow line.
	if current()==169 and not receipt and _integer(cfg,"edition")<30 and _integer(cfg,"count")==1 and not _has_help("kill"):
		witness.progress[witness.Flood169.KEY]=witness.Flood169.RAFT+2
	if _integer(cfg,"edition")<29 and current() in [165,166] and not receipt and decision<0 and _integer(cfg,"trace_count")==1 and not _has_help("gather" if current()==165 else "kill"):
		witness.progress[4*current()+1]=1
		trace_count=0
	# Do not turn a DEV63 generic workbench into a finished pane.
	if _integer(cfg,"edition")<28:
		for key in [witness.Twin.KEY,witness.Leash.KEY,witness.Glass163.KEY]:
			witness.history.erase(key)
			witness.progress.erase(key)
	if current()==162 and not receipt and witness.history.has(witness.Leash.KEY):
		trace_count=1
		witness.progress.erase(witness.Leash.KEY)
	if current()==163 and not receipt:
		if witness.history.has(witness.Twin.KEY):
			trace_count=1
			witness.progress.erase(witness.Twin.KEY)
		elif accounts.evidence.has(163) and _integer(cfg,"edition")<28 and not trace_count:
			witness.progress[witness.Twin.KEY]=witness.Twin.LIMIT
		if witness.Twin.stage(self):accounts.evidence[163]=1
	if current()==163 and not receipt and witness.history.has(witness.Glass163.KEY):
		main_count=1
		witness.progress.erase(witness.Glass163.KEY)
	# A DEV62 sketch is not a repaired clasp. Preserve the old counters
	# and puzzle if the hero was already working on the journal screen.
	if _integer(cfg,"edition")<27:
		for key in [witness.Pin.KEY,witness.Acid.KEY]:
			witness.history.erase(key)
			witness.progress.erase(key)
	if current()==161 and not receipt:
		if witness.history.has(witness.Pin.KEY):
			main_count=1
			witness.progress.erase(witness.Pin.KEY)
		if witness.history.has(witness.Acid.KEY):
			trace_count=1
			witness.progress.erase(witness.Acid.KEY)
	# Old map directions are not evidence the carrier made the crossing.
	if _integer(cfg,"edition")<26:
		witness.history.erase(witness.Cradle160.KEY)
		witness.history.erase(witness.Winch.KEY)
		witness.progress.erase(witness.Winch.KEY)
		var map_step:int=witness.progress.get(witness.Cradle160.KEY,0)
		witness.progress.erase(witness.Cradle160.KEY)
		if current()==160 and not receipt and not main_count and map_step in [1,2,3]:witness.progress[witness.Cradle160.KEY]=1
	if current()==160 and not receipt and witness.history.has(witness.Cradle160.KEY):
		main_count=1
		witness.progress.erase(witness.Cradle160.KEY)
	if current()==159 and not receipt and witness.history.has(witness.Winch.KEY):
		trace_count=1
		witness.progress.erase(witness.Winch.KEY)
	if current()==158 and not receipt:
		if witness.history.has(witness.Smith.KEY):
			trace_count=1
			witness.progress.erase(witness.Smith.KEY)
		elif _integer(cfg,"edition")<25 and _integer(cfg,"trace_count")==0:
			var old_heat=cfg.get_value("saga","work34",{})
			if old_heat is Dictionary and old_heat.get(633) is int and old_heat[633] in range(1,8):witness.progress[633]=witness.Smith.STOCK
	if current()==157 and not receipt:
		if witness.history.has(witness.Sluice.KEY):main_count=1
		if witness.history.has(witness.Foam.KEY):trace_count=1
		elif _integer(cfg,"edition")<24 and decision<0 and _integer(cfg,"trace_count")==1 and not _has_help("gather"):
			trace_count=0
			witness.progress[witness.Foam.KEY]=1
	if current()==156 and not receipt:
		if witness.history.has(witness.Manifest.KEY):main_count=1
		if witness.history.has(witness.Trade.KEY):trace_count=1
	if current()==155 and not receipt:
		if witness.history.has(witness.Snare.KEY):main_count=1
		elif _integer(cfg,"edition")<23 and not main_count and _integer(cfg,"count")>0:
			witness.progress[witness.Snare.KEY]=witness.Snare.RAISED
		if witness.history.has(witness.Copper.KEY):trace_count=1
	if current()==154 and not receipt:
		if witness.history.has(witness.Trail154.KEY):main_count=1
		elif _integer(cfg,"edition")<22 and _integer(cfg,"count")==1 and not _has_help("gather"):
			main_count=0
			state=0
			witness.progress[witness.Trail154.KEY]=1
		if witness.history.has(witness.Sediment.KEY):trace_count=1
	if current()==153 and not receipt:
		if witness.history.has(witness.Paw.KEY):main_count=1
		if witness.history.has(witness.Scent.KEY):trace_count=1
		elif _integer(cfg,"edition")<21 and decision<0 and _integer(cfg,"trace_count")==1 and not _has_help("gather"):
			# A single unassisted sample used to be half the required work.
			trace_count=0
			witness.progress[witness.Scent.KEY]=127
	if current()==152 and not receipt:
		if witness.history.has(witness.Ring.KEY):main_count=1
		if witness.history.has(witness.Lower.KEY):trace_count=1
	if current()==151 and not receipt:
		if witness.history.has(witness.Relief.KEY):main_count=1
		if witness.history.has(witness.Flash.KEY):trace_count=1
		elif decision<0:trace_count=0
	if current()==149 and not receipt and decision<0 and not witness.history.has(witness.Pillar.TRACE):trace_count=0
	if current()==148 and not receipt and decision<0 and not witness.history.has(witness.Ticket.KEY):trace_count=0
	if current()==147 and not receipt and decision<0 and not witness.history.has(witness.Prism.KEY):trace_count=0
	if current()==147 and not receipt and not witness.history.has(witness.Sprout.KEY):
		# A completed harvest in an older build still opens the report.
		if _integer(cfg,"count")<2-int(_has_help("gather")):main_count=0
	if current()==146 and not receipt and decision<0 and not witness.history.has(witness.Tackle.KEY):trace_count=0
	if current()==139 and not receipt and decision<0 and not witness.history.has(witness.Slope.KEY):trace_count=0
	if current()==137 and not receipt:
		# A partial generic DEV39 patrol is not an ambush victory. Keep a
		# previously unlocked rune page and any already signed testimony.
		if not witness.history.has(witness.Quiver.RECORD) and _integer(cfg,"count")<2-int(_has_help("kill")):
			main_count=0
		if decision<0 and not witness.history.has(witness.Quiver.TRACE):trace_count=0
	# Older builds counted field kills here. Retain signed decisions only.
	if current()==135 and not receipt and decision<0 and not witness.history.has(witness.Hoist.OIL):
		trace_count=0
	if current()==133 and not receipt and decision<0 and not witness.history.has(witness.Captive.DRIVE):
		trace_count=0
	if current()==75 and not receipt:
		var observed:int=witness.Mirror75.mask(self)
		var prior_decision=cfg.get_value("saga","decision",-1)
		if observed==0 and prior_decision in [0,1] and _integer(cfg,"trace_count")>=2-int(_has_help("gather")):
			decision=prior_decision
			trace_count=2
			tracing=false
		elif decision<0:
			trace_count=int(bool(observed&1))+int(bool(observed&2))
	fittings.read_save(cfg)
	if current()==256 and not receipt and _integer(cfg,"edition")<60:
		if not trace_count and decision<0 and _integer(cfg,"trace_count")==1:witness.progress[witness.Map256.TRACE]=1
		var old_route=cfg.get_value("saga","rubbing34",{})
		if not main_count and old_route is Dictionary and old_route.get(256) is int and old_route[256] in range(1,plaza.limit(256)):witness.progress[witness.Map256.KEY]=1
	if _integer(cfg,"edition")<63 and not receipt:
		if current()==266 and not main_count and _integer(cfg,"count")==1:witness.progress[1064]=1
		if current()==268 and not trace_count and (accounts.asked.has(268) or accounts.evidence.has(268)):witness.progress[1073]=1
		if current()==269 and not trace_count:
			var rubbing=cfg.get_value("saga","rubbing34",{})
			if rubbing is Dictionary and rubbing.get(269) is int and rubbing[269] in range(1,plaza.limit(269)):witness.progress[1077]=1
		for token in [533,535]:
			if current()*2+1==token and fittings.work.has(token):
				if not trace_count and token==535 and fittings.work[token]!=[0,0,0]:witness.progress[1069]=1
				fittings.work.erase(token)
	if _integer(cfg,"edition")<62 and not receipt:
		if current()==265 and not main_count and (accounts.asked.has(265) or accounts.evidence.has(265)):
			witness.progress[witness.Key265.KEY]=1
		if current()==264 and not trace_count and decision<0 and _integer(cfg,"trace_count")==1:witness.progress[1057]=1
		if current()==264 and fittings.work.has(528):
			if not main_count and not oath and fittings.work[528]!=[0,0,0]:witness.progress[witness.Gear264.KEY]=1
			fittings.work.erase(528)
	if current() in [260,261] and not receipt and _integer(cfg,"edition")<61:
		if accounts.asked.has(current()) or accounts.evidence.has(current()):
			if current()==260 and not trace_count and decision<0:witness.progress[witness.Letter260.TRACE]=1
			if current()==261 and not main_count:witness.progress[witness.Tanya261.KEY]=1
	if current() in [261,262] and not receipt and _integer(cfg,"edition")<61:
		var old_mark=cfg.get_value("saga","rubbing34",{})
		var id:=current()
		if old_mark is Dictionary and old_mark.get(id) is int and old_mark[id] in range(1,plaza.limit(id)):
			if id==261 and not trace_count and decision<0:witness.progress[witness.Tanya261.TRACE]=1
			if id==262 and not main_count:witness.progress[witness.Palm262.KEY]=1
	if current()==259 and not receipt and _integer(cfg,"edition")<60 and fittings.work.has(519):
		if not trace_count and decision<0 and fittings.work[519]!=[0,0,0]:witness.progress[witness.Coin259.TRACE]=1
		fittings.work.erase(519)
	if current()==255 and not receipt and _integer(cfg,"edition")<59 and fittings.work.has(511):
		if not trace_count and decision<0 and fittings.work[511]!=[0,0,0]:witness.progress[witness.Braces255.TRACE]=1
		fittings.work.erase(511)
	if current()==253 and not receipt and _integer(cfg,"edition")<59:
		if not main_count and not oath and fittings.work.has(506) and fittings.work[506]!=[0,0,0]:witness.progress[witness.Pendulum253.KEY]=1
		fittings.work.erase(506)
		var old_mark=cfg.get_value("saga","rubbing34",{})
		if not trace_count and decision<0 and old_mark is Dictionary and old_mark.get(253) is int and old_mark[253] in range(1,plaza.limit(253)):witness.progress[witness.Pendulum253.TRACE]=1
	if current()==252 and not receipt and _integer(cfg,"edition")<58 and fittings.work.has(504):
		# The old brace or padding counts as inspecting the case, never as a rescue.
		if not main_count and fittings.work[504]!=[0,0,0]:witness.progress[witness.Spark252.KEY]=1
		fittings.work.erase(504)
	if current()==162 and not receipt and _integer(cfg,"edition")<28 and not trace_count and decision<0 and fittings.work.has(325):
		if fittings.work[325]!=[0,0,0]:witness.progress[witness.Leash.KEY]=1
		fittings.work.erase(325)
	if current()==161 and not receipt and _integer(cfg,"edition")<27 and not trace_count and decision<0 and fittings.work.has(323):
		if fittings.work[323]!=[0,0,0]:witness.progress[witness.Acid.KEY]=1
		fittings.work.erase(323)
	if current()==159 and not receipt and _integer(cfg,"edition")<26 and not trace_count and decision<0 and fittings.work.has(319):
		if fittings.work[319]!=[0,0,0]:witness.progress[witness.Winch.KEY]=1
		fittings.work.erase(319)
	if current()==157 and not receipt and not main_count and _integer(cfg,"edition")<24 and fittings.work.has(314):
		witness.progress[witness.Sluice.KEY]=witness.Sluice.target(self)
	if current()==156 and not receipt and not main_count and fittings.work.has(312) and not witness.progress.has(witness.Manifest.KEY):
		witness.progress[witness.Manifest.KEY]=1
	if current()==154 and not receipt and _integer(cfg,"edition")<22 and not trace_count and decision<0 and fittings.work.has(309):
		witness.progress[witness.Sediment.KEY]=1
	field.read_save(self,cfg)

func finished()->bool:
	return answers.size()>=TOTAL

func _restore_chronos(edition:int):
	# The old crypt used 600 for a jack and a crawl, not a vow. The
	# short-lived DEV52 also wrote edition 19, but only its dial used
	# the high bits and only its square wrote a pair of footprints.
	var record:int=witness.Chrono.KEY
	var trail:int=witness.Yesterday.KEY
	if answers.size()>150:
		witness.history[record]=[20,"dungeon",answers[150]]
		return
	if current()!=150 or receipt:return
	if edition<20:
		witness.history.erase(record)
		if witness.progress.get(record,0)<4:witness.progress.erase(record)
	if witness.history.has(record):main_count=1
	if witness.history.has(trail):trace_count=1

func current()->int:
	return mini(answers.size()-int(receipt),TOTAL-1)

func book(i:int)->int:
	@warning_ignore("integer_division")
	return i/BOOK.STEPS

func completed(n:int)->int:
	return clampi(answers.size()-n*BOOK.STEPS,0,BOOK.STEPS)

func scene(i:int)->Array:
	return BOOK.CHAPTERS[i][4]

func encounter()->Array:
	if scout==2:
		var order:Array=BOOK.SCOUT[current()]
		return ["runes",order[2],order[3],order[4],""]
	var i:=current()
	var base:=scene(i)
	if i==269 and oath and not tracing and not passed and witness.history.has(1078):
		return ["read","Послать ответ",echo(270)]
	if i==267 and oath and not tracing and not passed and witness.history.has(1070):
		return ["read","Сверить пророчество",echo(268)]
	if i==264 and oath and not tracing and not passed and witness.history.has(1058):
		return ["read","Прислушаться к валу",echo(265)]
	if i==260 and oath and not tracing and not passed and witness.history.has(1042):
		return ["read","Вернуть письмо Мире",echo(261)]
	if i==253 and oath and not tracing and not passed and witness.history.has(1014):
		return ["read","Сверить мгновение",echo(254)]
	if i==246 and oath and not tracing and not passed and witness.history.has(986):
		return ["read","Сохранить голос",echo(247)]
	if i==245 and oath and not tracing and not passed and witness.history.has(982):
		return ["read","Передать письмо Дурину",echo(246)]
	if i==239 and oath and not tracing and not passed and witness.history.has(958):
		return ["read","Принять помощь Ава",echo(240)]
	if i==228 and oath and not tracing and not passed and witness.history.has(914):
		return ["read","Ответить посланцу",echo(229)]
	if i==222 and oath and not tracing and not passed and witness.history.has(890):
		return ["read","Пропустить посыльных",echo(223)]
	if i==220 and oath and not tracing and not passed and witness.history.has(882):
		return ["read","Позвать друзей к столу",echo(221)]
	if i==212 and oath and not tracing and not passed and witness.history.has(850):
		return ["read","Ответить Тени",echo(213)]
	if i==210 and oath and not tracing and not passed and witness.history.has(842):
		return ["read","Ответить Оркусу",echo(211)]
	if i==204 and oath and not tracing and not passed and witness.history.has(818):
		return ["read","Доложить Зене",echo(205)]
	if i==194 and oath and not tracing and not passed and witness.history.has(778):
		return ["read","Ответить Зене",echo(195)]
	if i==180 and oath and not tracing and not passed and witness.history.has(722):
		return ["read","Вернуться к Эрику",echo(181)]
	if i in [171,172,173,174,175,176,177,178,179,180,181,182,183,184,185,186,187,188,189,190,191,192,193,194,195,196,197,198,199,200,201,202,203,204,205,206,207,208,209,210,211,212,213,214,215,216,217,218,219,220,221,222,223,224,225,226,227,228,229,230,231,232,233,234,235,236,237,238,239,240,241,242,243,244,245,246,247,248,249,250,251,252,253,254,255,256,257,258,259,260,261,262,263,264,265,266,267,268,269] and not passed and not tracing and not oath and witness.history.has(4*i):
		return ["read",["Ответить Акимову","Вернуть плащ","Вывести Серафима","Сообщить Стасу","Доложить Кате","Ответить Андрею","Отвести Нату к лодке","Передать позывной","Доложить Серафиму","Передать раму Эрику","Отчитаться перед Дурином","Закрыть счёт","Отдать осколок Эрику","Передать допуск Стасу","Унести копию из убежища","Показать след Белке","Позвать Стаса","Ответить Анунаху","Открыть путь обозу","Сигнал Зене","Отправить повозку","Вернуть Стаса в строй","Ответить Лаиту","Развести створки","Разгрузить платформу","Дать Лаиту ответить Кате","Отыскать семью Кравченко","Пропустить носилки","Вывести колонну","Ответить Мире","Поднять люк","Ответить Мурашу","Пропустить отставших","Отдать концы","Принять голос","Передать счёт Оркусу","Дать знак Серафиму","Передать список Павшему","Запомнить последний рывок","Ответить Оркусу","Отдать лист Оркусу","Ответить Тени","Передать ключ Оркусу","Показать сосуд Алёнке","Взять семечко","Показать кирку Лаиту","Назвать Авось","Передать кирку Диа","Отдать билет Бэрримору","Позвать друзей к столу","Ответить Жану","Пропустить посыльных","Ответить Лане","Ответить Аву","Забрать пропуск","Показать долю Сиреневому","Показать пробы Аву","Ответить посланцу","Проверить заряд","Ответить Аву","Объявить решение стае","Доложить Бомбе","Вернуть дозор","Осмотреть опору","Ответить Нолю Пятому","Распилить стержень люка","Подать резерв","Подвести итоги обороны","Принять смену","Выпустить Гумунгуса","Узнать своих","Спрятать котёнка","Свернуть купол","Забрать рубин","Вернуть письмо","Узнать голос","Отпустить Гамми","Спрятать каплю","Помочь фее","Показать цветок Ратурасу","Отдать жетон Элкилу","Доложить Сиреневому","Остановить маятник","Доложить Стоединому","Вернуть ход времени","Показать переход Эрлосту","Ответить Лаиту","Поговорить с Бранкой","Открыть переход","Вернуть письмо Мире","Дать Тане ответить","Показать Лаиту","Прочесть признание","Прислушаться к валу","Ответить Элкилу","Подать знак Дурину","Сверить пророчество","Позвать Лаита","Послать ответ"][i-171],echo(i+1)]
	if i==170 and not passed and not tracing and not oath and witness.history.has(680):
		return ["read","Предупредить Оркуса",echo(171)]
	if i in [168,169] and not passed and not tracing and not oath and witness.history.has(4*i):
		return ["read","Передать ключ Черепу" if i==168 else "Доложить Оркусу",echo(i+1)]
	if i==167 and not passed and not tracing and not oath and witness.history.has(668):
		return ["read","Вывести бойца",echo(168)]
	if i in [164,165,166] and not passed and not tracing and not oath and witness.history.has(i*4):
		return ["read",["Принять раненых","Передать чашу","Ответить Руате"][i-164],echo(i+1)]
	if i==witness.Glass119.ID and not oath and not passed and witness.history.has(witness.Glass119.RECORD):
		return ["read","Выслушать Лаита",witness.Glass119.AFTER[witness.Glass119.report(self)]]
	if i==162 and not passed and not tracing and not oath and witness.history.has(witness.Leash.KEY):
		return ["read","Откликнуться Макарии",witness.Leash.AFTER[witness.history[witness.Leash.KEY][2]]]
	if i==161 and not passed and not tracing and not oath and witness.history.has(witness.Pin.KEY):
		return ["read","Отдать заколку Макарии",witness.Pin.AFTER[witness.history[witness.Pin.KEY][2]]]
	if i==160 and not passed and not tracing and not oath and witness.history.has(witness.Cradle160.KEY):
		return ["read","Забрать кольцо",witness.Cradle160.AFTER[witness.history[witness.Cradle160.KEY][2]]]
	if i==157 and not passed and not tracing and not oath and witness.history.has(witness.Sluice.KEY):
		return ["read","Доложить Ауле",witness.Sluice.AFTER[witness.history[witness.Sluice.KEY][2]]]
	if i==156 and not passed and not tracing and not oath and witness.history.has(witness.Manifest.KEY):
		return ["read","Передать накладную Стасу",witness.Manifest.AFTER[witness.history[witness.Manifest.KEY][2]]]
	if i==155 and not passed and not tracing and not oath and witness.history.has(witness.Snare.KEY):
		return ["read","Показать кольцо Багире",witness.Snare.AFTER[witness.history[witness.Snare.KEY][2]]]
	if i==154 and not tracing and not oath and witness.history.has(witness.Trail154.KEY):return ["read","Доложить Аналитику",witness.Trail154.AFTER[witness.history[witness.Trail154.KEY][2]]]
	if i==153 and not tracing and not oath and witness.history.has(witness.Paw.KEY):return ["read","Сообщить Багире",witness.Paw.AFTER[witness.history[witness.Paw.KEY][2]]]
	if i==152 and not tracing and not oath and witness.history.has(witness.Ring.KEY):return ["read","Сообщить Лаиту",witness.Ring.AFTER[witness.history[witness.Ring.KEY][2]]]
	if i==151 and not tracing and not oath and witness.history.has(witness.Relief.KEY):return ["read","Доложить Тянь-Луну",witness.Relief.AFTER[witness.history[witness.Relief.KEY][2]]]
	if i==150 and not tracing and not oath and witness.history.has(witness.Chrono.KEY):return ["read","Отдать письмо Хроносу",witness.Chrono.AFTER[witness.history[witness.Chrono.KEY][2]]]
	if i==149 and not tracing and not oath and witness.history.has(witness.Pillar.KEY):return ["read","Передать оттиск Луккезе",witness.Pillar.AFTER[witness.history[witness.Pillar.KEY][2]]]
	if i==148 and not tracing and not oath and witness.history.has(witness.Lock148.KEY):return ["read","Передать матрицу Бэрримору",witness.Lock148.AFTER[witness.history[witness.Lock148.KEY][2]]]
	if i==143 and not oath and witness.history.has(witness.Jade.RECORD):return ["read","Передать план Оркусу",witness.Jade.OUT[witness.history[witness.Jade.RECORD][2]]]
	if i==144 and not oath and not tracing and witness.history.has(witness.Reserve.RECORD):return ["read","Передать приказ Оркусу",witness.Reserve.OUT[witness.history[witness.Reserve.RECORD][2]]]
	if i==142 and not oath and not passed and witness.history.has(witness.Nest.CORE):
		return ["read","Принять свиток",witness.Nest.EXIT[witness.history[witness.Nest.CORE][2]]]
	if i==147 and not oath and not tracing and witness.history.has(witness.Sprout.KEY):
		return ["read","Рассказать Йаванне",witness.Sprout.AFTER[witness.history[witness.Sprout.KEY][2]]]
	if i==146 and not oath and not tracing and witness.history.has(witness.Ladder.KEY):
		return ["read","Доложить Черепу",witness.Ladder.AFTER[witness.history[witness.Ladder.KEY][2]]]
	if i==139 and not oath and witness.history.has(witness.Ward.KEY):
		return ["read","Доложить Дурину",witness.Ward.AFTER[witness.history[witness.Ward.KEY][2]]]
	if i==witness.Wall124.ID and not oath and witness.history.has(witness.Wall124.LOG):
		return ["read","Доложить о стене",witness.Wall124.AFTER[witness.history[witness.Wall124.LOG][2]]]
	if i==137 and witness.history.has(witness.Quiver.RECORD):
		return ["read","Передать стрелу Руате",witness.Quiver.AFTER[witness.Quiver.start(self)]]
	if i==136 and witness.history.has(witness.Edge.KEY):
		return ["read","Выслушать Кремня",witness.Edge.AFTER[witness.history[witness.Edge.KEY][2]]]
	if i==witness.Hoist.ID and not passed:
		var part:int=witness.Hoist.PLEDGE if oath else witness.Hoist.DRIVE
		if witness.history.has(part):return ["read","Позвать Приблуду",witness.Hoist.result(part,witness.history[part][2])]
	if i==witness.Order133.ID and not oath and witness.history.has(witness.Order133.RECORD):
		return ["read","Позвать Василька",witness.Order133.OUT[witness.history[witness.Order133.RECORD][2]]]
	if i==witness.Hearth132.ID and not oath and not passed and witness.history.has(witness.Hearth132.RECORD):
		return ["read","Вывести отряд из Очага",witness.Hearth132.AFTER[witness.history[witness.Hearth132.RECORD][2]]]
	if i==fittings.Ratchet131.ID and not oath and not passed and witness.history.has(fittings.Ratchet131.KEY):
		return ["read","Доложить Приблуде",fittings.Ratchet131.REPLY[witness.history[fittings.Ratchet131.KEY][2]]]
	if i==witness.Echo130.ID and not oath and witness.history.has(witness.Echo130.RECORD):
		return ["read","Передать услышанное",witness.Echo130.AFTER[witness.history[witness.Echo130.RECORD][2]]]
	if i==witness.Bear129.ID and not oath and witness.history.has(witness.Bear129.LOG):
		return ["read","Подойти к Гумунгусу",witness.Bear129.AFTER[witness.history[witness.Bear129.LOG][2]]]
	if i==fittings.Cask123.ID and not oath and witness.history.has(fittings.Cask123.RECORD):
		return ["read","Отдать кофе Бэрримору",fittings.Cask123.AFTER[witness.history[fittings.Cask123.RECORD][2]]]
	if i==fittings.Ink122.ID and not oath and witness.history.has(fittings.Ink122.RECORD):
		return ["read","Забрать защитный свиток",fittings.Ink122.REPORT[witness.history[fittings.Ink122.RECORD][2]]]
	if i==fittings.Exit117.ID and not oath and not scout and answers.size()>116:
		return ["read","Дать знать Младкору",fittings.Exit117.REPORT[fittings.Exit117.side(self)]]
	if i==fittings.Nerve106.ID and not oath and not scout:
		return ["read","Позвать Лаита",fittings.Nerve106.END[fittings.Nerve106.hand(self)]]
	if i==witness.Photo115.ID and not oath and not passed and witness.history.has(witness.Photo115.CELLAR):
		return ["read","Показать исправленный снимок",witness.Photo115.AFTER[witness.history[witness.Photo115.CELLAR][2]]]
	if i==fittings.Breach114.ID and not oath and not passed and witness.history.has(fittings.Breach114.RECORD):
		return ["read","Передать зарисовку Стасу",fittings.Breach114.AFTER[witness.history[fittings.Breach114.RECORD][2]]]
	if i==fittings.Pipes104.ID and not passed and fittings.archive.has(fittings.Pipes104.CORE):
		return ["read","Выслушать Зену",fittings.Pipes104.FOLLOW[fittings.Pipes104.side(self)]]
	if i==plaza.Gates102.ID and not oath and witness.history.has(plaza.Gates102.KEY):
		return ["read","Передать маршрут Андрею",plaza.Gates102.REPORT[plaza.Gates102.choice(self)]]
	if i==78 and oath and not tracing and plaza.verse.ending>=0:
		return ["read","Передать кладку",plaza.Verse78.AFTER[plaza.verse.ending]]
	if i==75 and oath and witness.history.has(witness.Pledge75.KEY):return witness.Pledge75.SCENE[witness.Pledge75.side(self)]
	if i==fittings.Scouts101.ID and fittings.archive.has(fittings.Scouts101.CORE):
		return ["read","Отпустить разведчиков",fittings.Scouts101.HUSH[fittings.Scouts101.method(self)]]
	if i==100 and oath and not passed and witness.Pledge100.record(self)>=0:
		return ["read","Продолжить путь",witness.Pledge100.AFTER[witness.Pledge100.record(self)]]
	if i==witness.Arch100.ID and not oath and not passed and witness.history.has(witness.Arch100.KEY):
		return ["read","Провести людей через арку",witness.Arch100.REPORT[witness.Arch100.side(self)]]
	if i==witness.Span99.ID and witness.history.has(witness.Span99.KEY):
		return ["read","Передать мерку Дурину",witness.Span99.REPORT[witness.Span99.route_side(self)]]
	if i==witness.Walls97.ID and witness.history.has(witness.Walls97.KEY):
		return ["read","Скрепить договор",witness.Walls97.REPORT[witness.history[witness.Walls97.KEY][2]]]
	if i==witness.Stamp90.ID and not oath and not tracing and witness.Stamp90.result(self)>=0:
		var side:int=witness.Stamp90.result(self)
		return ["read","Доложить Ауле",witness.Stamp90.RETURN[side]]
	if i==witness.Fragment92.ID and not oath and witness.history.has(witness.Fragment92.KEY):return witness.Fragment92.SCENE
	if i==witness.Heart89.ID and not oath and not passed and witness.history.has(witness.Heart89.KEY):return witness.Heart89.SCENE
	if i==plaza.Formation81.ID and witness.history.has(plaza.Formation81.KEY) and not oath:
		return ["runes","Перенеси порядок щитов от живого левого края. "+plaza.Formation81.reflection(self),plaza.Formation81.RUNES,plaza.Formation81.order(self),base[4]]
	if legacy_trial:return base
	if passed:
		if DEEDS.has(i):return ["deed"]+DEEDS[i]
		return base
	if base[0] in ["lights","bridge"] or i in [3,10,34,40,155,201,260] or mirror_detour():
		var memory:=0
		# Stable input only: changing a secondary lead cannot change the puzzle.
		if oath:memory=1+promise(i)
		elif i>0:memory=answers[0]*2
		if i>=240 and deeds.has(239):memory+=deeds[239]
		return ["ordeal",i,(i*5+floori(i/7.)+memory)%56]
	return base

func mirror_detour()->bool:
	return current()==210 and oath and promise(210)==0 and not witness.history.has(842)

func promise(i:int)->int:
	if not PATHS.has(i):return -1
	var source:int=PATHS[i][0]
	if source<0:return deeds.get(-source,-1)
	if source>=answers.size():return -1
	return answers[source]

func path(i:int)->Array:
	var side:=promise(i)
	return [] if side<0 else PATHS[i][1+side]

func memory_of(i:int)->String:
	var source:int=PATHS[i][0]
	var choice:=promise(i)
	return DEEDS[-source][1+2*choice] if source<0 else scene(source)[1+2*choice]

func lead(i:int)->Array:
	return BOOK.TRAILS[book(i)][i%BOOK.STEPS]

func trace_goal(i:int)->Array:
	if i==154:return ["dungeon",3,"0"]
	if i in [151,152,153]:return ["dungeon",2,"0"]
	var key:String=lead(i)[0]
	var region:int=BOOK.CHAPTERS[i][3][1]
	if ROOMS.has(key):return ["room",region,key]
	if key in ["kill","gather"]:return [key,region,"",2]
	return [key,region]

func trace_needed()->int:
	if current() in [139,146,157,176,188,194,199,204,238,241,249,252,256]:return 1
	if current() in [75,plaza.Formation81.ID,witness.Rain85.ID,witness.Wedge96.ID,witness.Courier98.ID,fittings.Spiral104.ID,witness.Bear129.ID]:return 2
	var task:=trace_goal(current())
	return maxi(1,task[3]-int(_has_help(task[0]))) if task.size()==4 else 1

func _reset_trace():
	tracing=false
	trace_count=0
	decision=-1

func goal()->Array:
	if tracing:return trace_goal(current())
	var objective:Array=BOOK.CHAPTERS[current()][3]
	if oath:
		var route:String=path(current())[0]
		return ["room",objective[1],route] if ROOMS.has(route) else [route,objective[1]]
	if scout>0:return ["room",objective[1],BOOK.SCOUT[current()][0]]
	return objective

func detail()->String:
	return goal()[2] if goal().size()>2 else ""

func bond()->int:
	return answers[BOND] if answers.size()>BOND else imported.get(BOND,-1)

func ally()->String:
	match bond():
		0:return "Напарница Мира"
		1:return "Клан Ветеранов"
	return "Вольный разведчик"

func _has_help(kind:String)->bool:
	if kind not in ["kill","gather"]:return false
	var side:=int(kind=="kill")
	if bond()==side:return true
	for j in range(maxi(0,current()-2),current()):
		if accounts.told.get(j,-1)==side:return true
	for i in range(maxi(0,current()-SUPPORT_SPAN),current()):
		if traces.get(i,-1)==side:return true
	return false

func assisted()->bool:
	if current() in [139,146,157,176,188,194,199,204] and tracing:return false
	if witness.Letter260.applies(self) or witness.Tanya261.applies(self) or witness.Palm262.applies(self) or witness.Ash263.applies(self) or witness.Gear264.applies(self) or witness.Key265.applies(self) or witness.Net266.applies(self) or witness.Nut267.applies(self) or witness.Line268.applies(self) or witness.Window269.applies(self) or witness.Cord269.applies(self) or witness.Coin259.applies(self) or witness.Map256.applies(self) or witness.Shard257.applies(self) or witness.Bread258.applies(self) or witness.Braces255.applies(self) or witness.Pendulum253.applies(self) or witness.Vow253.applies(self) or witness.Wall254.applies(self) or witness.Collection251.applies(self) or witness.Spark252.applies(self) or witness.Fairy249.applies(self) or witness.Bloom250.applies(self) or witness.Gear247.applies(self) or witness.Hunters248.applies(self) or witness.Bear241.applies(self) or witness.Evac238.applies(self) or witness.Last239.applies(self) or witness.Lash234.applies(self) or witness.Tail203.applies(self) or witness.Murash202.applies(self) or witness.Wing201.applies(self) or witness.Gate200.applies(self) or witness.Trail192.applies(self) or witness.Snow186.applies(self) or witness.Ray178.applies(self) or witness.Sand176.applies(self) or witness.Tide170.applies(self) or witness.Flood169.applies(self) or witness.Snare.applies(self) or witness.Trail154.applies(self) or witness.Sprout.applies(self) or witness.Loom.applies(self) or witness.Quiver.applies(self):return false
	if current()==fittings.Exit117.ID and not tracing and not oath and not scout:return false
	if (current() in [plaza.Formation81.ID,witness.Rain85.ID,witness.Wedge96.ID,witness.Courier98.ID,fittings.Spiral104.ID] and tracing) or (current()==witness.Well84.ID and not tracing and not oath):return false
	return _has_help(goal()[0]) and goal().size()==4 and goal()[3]>1

func assistance()->String:
	for j in range(maxi(0,current()-2),current()):
		if accounts.told.get(j,-1)==int(goal()[0]=="kill"):
			return "Свидетель вызвал подкрепление." if goal()[0]=="kill" else "За молчание тебе оставили часть припасов."
	if goal()[0]=="kill":
		return "Ветераны берут на себя одного врага." if bond()==1 else "Дозор отвлечёт одного врага."
	return "Мира найдёт один образец." if bond()==0 else "Жители принесут один образец."

func needed()->int:
	if current() in [139,146,157,176,188,194,199,204] and tracing:return 1
	if witness.Letter260.applies(self) or witness.Tanya261.applies(self) or witness.Palm262.applies(self) or witness.Ash263.applies(self) or witness.Gear264.applies(self) or witness.Key265.applies(self) or witness.Net266.applies(self) or witness.Nut267.applies(self) or witness.Line268.applies(self) or witness.Window269.applies(self) or witness.Cord269.applies(self) or witness.Coin259.applies(self) or witness.Map256.applies(self) or witness.Shard257.applies(self) or witness.Bread258.applies(self) or witness.Braces255.applies(self) or witness.Pendulum253.applies(self) or witness.Vow253.applies(self) or witness.Wall254.applies(self) or witness.Collection251.applies(self) or witness.Spark252.applies(self) or witness.Fairy249.applies(self) or witness.Bloom250.applies(self) or witness.Gear247.applies(self) or witness.Hunters248.applies(self) or witness.Bear241.applies(self) or witness.Evac238.applies(self) or witness.Last239.applies(self) or witness.Lash234.applies(self) or witness.Tail203.applies(self) or witness.Murash202.applies(self) or witness.Wing201.applies(self) or witness.Gate200.applies(self) or witness.Trail192.applies(self) or witness.Snow186.applies(self) or witness.Ray178.applies(self) or witness.Sand176.applies(self) or witness.Tide170.applies(self) or witness.Flood169.applies(self) or witness.Snare.applies(self) or witness.Trail154.applies(self) or witness.Sprout.applies(self) or witness.Loom.applies(self) or witness.Quiver.applies(self):return 1
	if witness.Vein128.applies(self):return 2
	if tracing and current() in [75,plaza.Formation81.ID,witness.Rain85.ID,witness.Wedge96.ID,witness.Courier98.ID,fittings.Spiral104.ID,witness.Bear129.ID]:return trace_needed()
	var base:int=goal()[3] if goal().size()==4 else 1
	return maxi(1,base-int(assisted()))

func ready()->bool:
	if tracing:return trace_count>=trace_needed()
	if scout>0:return scout>=2
	if plaza.Portal70.has_plan(self) and witness.history.has(plaza.Portal70.KEY):return true
	return count>=needed()

func where()->String:
	if current()==33 and field.playing(self) and not field.drop.marked:return g.wild.hub_name(4)
	return g.wild.hub_name(goal()[1])

func targets(event:String,region:int)->bool:
	return active and not finished() and not receipt and not ready() and goal()[0]==event and goal()[1]==region

func speaker()->String:
	return BOOK.CHAPTERS[current()][1]

func destination()->String:
	if plaza.Formation81.tracing(self):return "Площадь · Под мечами"
	if witness.Palms80.tracing(self):return "Площадь · Тёплый мрамор"
	if witness.Chrono.live(self) and not ready():return "Склеп · Две полуночи"
	if witness.Trail192.live(self):return "Площадь · Тринадцатая статуя" if tracing else "Плато изваяний · Найти Стаса"
	if witness.Lait193.live(self):return "Храм · Нулевая строка" if tracing else "Площадь · Помочь Лаиту"
	if witness.Chain189.live(self):
		if tracing:return "Усыпальница · Цепь Хаоса"
		return "Площадь · Встречай обоз" if witness.Chain189.stage(self)>0 else "Лилим · Взять ворота"
	if witness.Ribbon190.live(self):return "Площадь · Ленты на рогах" if tracing else "Площадь · Строй Безумцев"
	if witness.Wagon191.live(self):return "Дом · Лишний тюк" if tracing else "Таверна · Место в повозке"
	if witness.Pass199.live(self):return "Площадь · Чешуя" if tracing else "Провал Страха · Нижний проход"
	if witness.Collection251.live(self):return "Дом · Кружка Стоединого" if tracing else "Рынок · Сбор на восстановление"
	if witness.Letter260.live(self):return witness.Letter260.destination(self)
	if witness.Tanya261.live(self):return "Площадь · Мгновение Тани" if tracing else "Площадь · Слово Тани"
	if witness.Ash263.live(self):return "Таверна · Пепел у порога" if tracing else "Храм · Имя Араша"
	if witness.Gear264.live(self):return witness.Gear264.destination(self)
	if witness.Net266.live(self):return witness.Net266.destination(self)
	if witness.Nut267.live(self):return witness.Nut267.destination(self)
	if witness.Line268.live(self):return "Площадь · Две точки" if tracing else "Дом · Синяя нить"
	if witness.Cord269.live(self):return witness.Cord269.destination(self)
	if witness.Window269.live(self):return "Площадь · Первый жетон" if tracing else "Дом · Последний канал"
	if witness.Key265.live(self):return "Таверна · Открытый замок" if tracing else "Площадь · Калитка Элкила"
	if witness.Palm262.live(self):return "Дом · Две ладони" if tracing else "Площадь · Зачарованное окно"
	if witness.Coin259.live(self):return "Под городом · Запасной паз" if tracing else "Под городом · Переход для пятерых"
	if witness.Map256.live(self):
		if not tracing:return "Площадь · Карта Эрлоста"
		return "Рынок · Пресс спор" if witness.Map256.stage(self,1025) else "За воротами · Пыль Эрлоста"
	if witness.Shard257.live(self):return "Храм · Пятая тень" if tracing else "Площадь · Обломок перехода"
	if witness.Bread258.live(self):return "Рынок · Вкус медяка" if tracing else "Дом · Сухарь Бранки"
	if witness.Braces255.live(self):return "Расколотый неф · Отвес" if tracing else "Расколотый неф · Пролом"
	if witness.Pendulum253.live(self):return "Городская арка · Застывший маятник" if tracing else "Расколотый неф · Чужая секунда"
	if witness.Vow253.live(self):return witness.Vow253.destination(self)
	if witness.Wall254.live(self):return "Замок · Поимённый строй" if tracing else "Цитадель · Подъёмник" if witness.Wall254.stage(self) else "Цитадель · Оборона"
	if witness.Spark252.live(self):return "Цитадель · Разбежавшиеся искры" if tracing else "Расколотый неф · Запасной накопитель"
	if witness.Shad243.live(self):return "Расколотый неф · Защёлка Шада" if tracing else "Нижний ярус · Купол для двоих"
	if witness.Debt244.live(self):return "Площадь · Имя Квазимодо" if tracing else "Площадь · Статуя с рубином"
	if witness.Letter245.live(self):return "Площадь · Азбука Че" if tracing else "Трактир · Письмо на спине"
	if witness.Cage240.live(self):return "Расколотый неф · Соседняя клетка" if tracing else "Рынок · Красная лапа"
	if witness.Bear241.live(self):return "Цитадель · Мох у стены" if tracing else "Цитадель · Гумунгус"
	if witness.Bead242.live(self):return "Кузница · Полая бусина" if tracing else "Трактир · Золотой котёнок"
	if witness.Vow245.live(self):return witness.Vow245.destination(self)
	if witness.Ruby246.live(self):return "Застывший караул · Восьмая бусина" if tracing else "Кузница · Семь косиц"
	if witness.Vow246.live(self):return witness.Vow246.destination(self)
	if witness.Gear247.live(self):
		if tracing:return "Кузница · Подвижные латы"
		return "Рынок · Две пряжки" if witness.Gear247.stage(self) in [1,2] else "У ворот · Гамми"
	if witness.Hunters248.live(self):return "Застывший караул · Сок на шестерне" if tracing else "У ворот · Охотники"
	if witness.Fairy249.live(self):
		if not tracing:return "Застывший караул · Крыло феи"
		return "У храма · Красная пыльца" if witness.Fairy249.stage(self,997)>=2 else "У рынка · Красная пыльца"
	if witness.Bloom250.live(self):return "Храм · Десятая капля" if tracing else "Застывший караул · Цветок Жизни"
	if witness.Vow239.live(self):return witness.Vow239.destination(self)
	if witness.Last239.live(self):
		if tracing:return "Расколотый неф · Засов"
		return "Цитадель · Шлем" if witness.Last239.stage(self)>=3 else "За воротами · Последняя смена"
	if witness.Evac238.live(self):
		if tracing:return "Цитадель · Опора" if witness.Evac238.stage(self,953)>=2 else "За воротами · Гребень волны"
		return "Цитадель · Эвакуация" if witness.Evac238.stage(self) else "Цитадель · Оборона"
	if witness.Bench235.live(self):return "Рынок · Старый долг" if tracing else "Цитадель · Ноль Пятый"
	if witness.Saw236.live(self):return "Площадь · Стёртые зубцы" if tracing else "Кузница · Пилка Авося"
	if witness.Reserve237.live(self):return "Расколотый неф · Ларец" if tracing else "Расколотый неф · Обход"
	if witness.Kids232.live(self):return "Дом · Последний половник" if tracing else "Эльдорадо · Дети Бомбы"
	if witness.Hour233.live(self):return "Подземелье · Часы" if tracing else "Цитадель · Мерная арка"
	if witness.Lash234.live(self):
		if tracing:return "Кузница · Живой металл"
		return "Цитадель · Опора" if witness.Lash234.stage(self)>=2 else "За воротами · След хлыста"
	if witness.Power229.live(self):return "Кузница · Медь" if tracing else "Шахта · Распределитель"
	if witness.Sign230.live(self):return "Шахта · Грифель" if tracing else "Шахта · Плита"
	if witness.Rat231.live(self):return "Площадь · Десятина" if tracing else "Нижний ярус · Корона"
	if witness.Ore226.live(self):return "Кузница · Шлак" if tracing else "Рынок · Доля"
	if witness.Vein227.live(self):return "Шахта · Тяга" if tracing else "Шахта · Пробы"
	if witness.Tribute228.live(self):return "Площадь · Лаит" if tracing else "Шахта · Дань"
	if witness.Vow228.live(self):return witness.Vow228.destination(self)
	if witness.Lana223.live(self):return "Храм · Вздох" if tracing else "Трактир · Лана"
	if witness.Deal224.live(self):return "Неф · Два мешка" if tracing else "Площадь · Заказы"
	if witness.Petition225.live(self):return "Площадь · Номер" if tracing else "Замок · Окно Джу"
	if witness.Jean221.live(self):return "Замок · Реестр" if tracing else "Цитадель · Караул Жана"
	if witness.Door222.live(self):return "Цитадель · Малая дверь" if tracing else "Лестница курьеров"
	if witness.Vow222.live(self):return "Подвал · След Тени" if promise(222) else "Дом · Восьмой удар"
	if witness.Ticket219.live(self):return "Подземелье · Второй корешок" if tracing else "Дикий лес · Тележка Бэрримора"
	if witness.Vow220.live(self):return "Дикий лес · Привал у камня" if promise(220) else "Храм · Узелок тени"
	if witness.Table220.live(self):return "Трактир · Чашки" if tracing else "Дом · Ужин для троих"
	if witness.Pick216.live(self):return "Кузница · Капля Хаоса" if tracing else "Подземелье · Кирка за решёткой"
	if witness.Luck217.live(self):return "Дикий лес · Эхо у дерева" if tracing else "Дикий лес · Сделка с Авом"
	if witness.Dia218.live(self):return "Трактир · Кошелёк Мимина" if tracing else "Рынок · Тележка Диа"
	if witness.Vessel214.live(self):return "Изначальный город · Алёнка" if tracing else "Подземелье · Сосуд Веры"
	if witness.Eyes215.live(self):return "Подземелье · Корни" if tracing else "Изначальный город · Древо"
	if witness.Vow212.live(self):return "Первохрам · Отражение"
	if witness.Bowl212.live(self):return "Храм · Четвёртый отблеск" if tracing else "Первохрам · Чаша судеб"
	if witness.Hearth213.live(self):return "Мастерская · Щепа" if tracing else "Старый дом · Первый огонь"
	if witness.Vow210.live(self):return "Мёртвые земли · Безымянный"
	if witness.Names210.live(self):return "Мёртвые земли · Памятный камень" if tracing else "Храм · Книга имён"
	if witness.Drawing211.live(self):return "Дом · Рисунок" if tracing else "Первохрам · Младкор"
	if witness.Thread209.live(self):return "Цитадель · Ладонь Павшего" if tracing else "Подземелье · Последний всполох"
	if witness.Oath204.live(self):return "Фронтир · Причал Зены"
	if witness.Seraph207.live(self):return "Цитадель · Шпиль" if tracing else "Цитадель · Створ"
	if witness.Ember208.live(self):return "Подземелье · Угольная строка" if tracing else "Замок · Жаровня"
	if witness.Pier204.live(self):
		if tracing:return "Фронтир · Под стеной"
		return "Пристань · Последний борт" if witness.Pier204.stage(self) else "Фронтир · Оборона"
	if witness.Spirit205.live(self):return "Храм · Посох" if tracing else "Подземелье · Голос визарда"
	if witness.Soul206.live(self):return "Цитадель · Изнанка бирки" if tracing else "Цитадель · Весы Оркуса"
	if witness.Tail203.live(self):return "Площадь · Шаг младшего" if tracing else "Фронтир · Стая у обоза"
	if witness.Murash202.live(self):return "Трактир" if tracing else "Площадь"
	if witness.Wing201.live(self):return "Подземелье · Замок люка" if tracing else "Фронтир · Крыло ладьи"
	if witness.Gate200.live(self):return "Дом · Список у порога" if tracing else "Площадь · Ограда"
	if witness.Promise194.live(self):return "Белый дозор · "+path(194)[1]
	if witness.Crystal194.live(self):return "Катакомбы · Химеры" if tracing else "Под причалом · Створ"
	if witness.Raft195.live(self):return "Кузница · Поперечный штырь" if tracing else "Площадь · Под крылом ладьи"
	if witness.Voice196.live(self):return "Площадь · Голос Глеба" if tracing else "Дом · Звон на ветру"
	if witness.Family197.live(self):return "Рынок · Два имени" if tracing else "Площадь · Семья Кравченко"
	if witness.Order198.live(self):return "Катакомбы · Тропа за указателем" if tracing else "Площадь · Кому идти первым"
	if witness.Snow186.live(self):return "Дом · У печи" if tracing else "Белый дозор · Две цепочки следов"
	if witness.Hound187.live(self):return "Тайный ход · Щетина" if tracing else "Тайный ход · Уборщик"
	if witness.Unicorn188.live(self):return "Лагерь · Кони Безумцев" if tracing else "Площадь · Единорог у двери"
	if witness.Cart183.live(self):return "Замок · Колёса без спиц" if tracing else "Площадь · Первый пассажир"
	if witness.Pass184.live(self):return "Таверна · Сломанный угол" if tracing else "Редут ветеранов · Допуск"
	if witness.Refuge185.live(self):return "Площадь · Шестая метка" if tracing else "Подвал · Шестое убежище"
	if witness.Pledge180.live(self):return "Верфи · "+path(180)[1]
	if witness.Frame180.live(self):return "Медные выработки · Бирка" if tracing else "Кузница · Десятая рама"
	if witness.Durin181.live(self):return "Кузница · Родовой ключ" if tracing else "Дурин · Два ключа"
	if witness.Debt182.live(self):return "Верфи · Двойная строка" if tracing else "Рынок · Счёт Бэрримора"
	if witness.Nata177.live(self):return "Подвал · Припасы" if tracing else "Таверна · Ната"
	if witness.Ray178.live(self):return "Кузница · Оправа" if tracing else "Отмель · Сигнальный парус"
	if witness.Call179.live(self):return "Пенный причал · Жетон Миры" if tracing else "Пенный причал · Серафим"
	if witness.Star174.live(self):return "Пенный причал · Между огнями" if tracing else "Пенный причал · Красная звезда"
	if witness.Crew175.live(self):return "Контрабандный ход · Чешуя" if tracing else "Пенный причал · Команда Андрея"
	if witness.Sand176.live(self):return "Западный берег · Борозда" if tracing else "Западный берег · Тёплый песок"
	if witness.Dispatch171.live(self):return "Замок · Журнал смены" if tracing else "Фронтир · Дежурная часть"
	if witness.Cloak172.live(self):return "Кузница · Пряжка Астры" if tracing else "Пенный причал · Плащ Астры"
	if witness.Rescue173.live(self):return "Пенный причал · Тайник" if tracing else "Пенный причал · Серафим"
	if witness.Kitchen168.live(self):return "Подвал · Поварской ключ" if tracing else "Дворец · Караул с поварёшками"
	if witness.Tide170.live(self):return "Фронтир · Чужое море"
	if witness.Strand170.live(self):return "Знак Фронтира · Соль на песке"
	if witness.Flood169.live(self):return "Фронтир · Гул под мостовой"
	if witness.Bell169.live(self):return "Ярус 1 · Далёкий звон"
	if witness.Shoring167.live(self):return "Ярус 1 · Клин для свода" if tracing else "Ярус 1 · Под плитой"
	if witness.Ward164.live(self):return {656:"Асклепий · Лазарет",657:"Дом · Два знамени",661:"Рынок · Паутина в чаше",665:"Подвал · Сбитый такт"}[witness.key(self)]
	if witness.Hearth165.live(self):return "Храм · Песнь Эйлистри"
	if witness.Choir166.live(self):return "Плита дроу · Эхо"
	if witness.Twin.live(self):return "Площадь · Двойная заготовка"
	if witness.Leash.live(self):return "Ярус 3 · На конце поводка"
	if witness.Glass163.live(self):return "Кузница · Жар за стеклом"
	if witness.Pin.live(self):return "Печи · Заколка Макарии"
	if witness.Acid.live(self):return "Печи · Капля на зажиме"
	if witness.Winch.live(self):return "Лесные залы · Лебёдка"
	if witness.Cradle160.live(self):return "Йаванна · Люлька"
	if witness.Smith.live(self):return "Кузница · Серебро Ауле"
	if witness.Sluice.live(self):return "Гончарные печи · Два рукава"
	if witness.Foam.live(self):return "Красные уступы · Белая пена"
	if witness.Manifest.live(self):return "Западная арка · Накладная"
	if witness.Trade.live(self):return "Рынок · Живой товар"
	if witness.Snare.live(self):return "За стеной · Зверолов"
	if witness.Copper.live(self):return "Портик · Медная петля"
	if witness.Trail154.live(self):return "Терраса · Пять сотен следов"
	if witness.Sediment.live(self):return "Западная арка · Осадок пробы"
	if witness.Scent.live(self):return "Сухой ров · Запах стаи"
	if witness.Paw.live(self):return "Костяная крепость · Багира"
	if witness.Lower.live(self):return "Сухой ров · Нижний круг"
	if witness.Ring.live(self):return "Площадь · Круг королей"
	if witness.Relief.live(self):return "Бойницы · Смена караула"
	if witness.Flash.live(self):return "Казематы · Вспышка"
	if witness.Yesterday.live(self):return "Склеп · Вчерашний след"
	if witness.Pillar.live(self) and not ready():return "Столб · Свет и печать"
	if witness.key(self)==witness.Pillar.TRACE and not ready():return "Столб · Воск на ступенях"
	if witness.Lock148.live(self) and not ready():return "Первохрам · Замок и орган"
	if witness.key(self)==witness.Ticket.KEY and not ready():return "Первохрам · Таверна"
	if witness.Sprout.live(self):return "Грядка у стен"
	if witness.Tackle.tracing(self):return "За воротами · лестница Шо"
	if witness.Reserve.live(self) and not ready():return "Шуйфонг · удержать резерв у восточной стены"
	if witness.Price.live(self):return "Замок · сверить списки двух кланов"
	if witness.Slope.tracing(self):return "Первохрам · Сыпучий откос"
	if witness.Loom.live(self):return "Сеть у северной стены"
	if witness.Quiver.live(self):return "Первохрам · шёлк на дороге"
	if fittings.Exit117.live(self):return fittings.Exit117.TITLES[fittings.Exit117.side(self)]
	if fittings.Nerve106.live(self):return fittings.Nerve106.TITLES[fittings.Nerve106.hand(self)]
	if fittings.Spiral104.live(self):return fittings.Spiral104.TITLES[fittings.Spiral104.side(self)]
	if fittings.Orcus95.live(self):return fittings.Orcus95.SIDES[fittings.Orcus95.district(self)]
	if witness.Stamp90.live(self):return "Эльдорадо · "+witness.Stamp90.title(self,witness.Stamp90.route(self))
	if witness.Mirror75.ash(self):return "Пещеры Арха · жаровня и щель со сквозняком"
	if witness.Heart89.open(self):return "Сердце Храма · распорка и тяга первого яруса"
	if witness.Bell88.hunt(self) and not ready():return ["Дорога к носилкам · восточная тропа","Белая нить · западный подход к храму"][witness.Bell88.side(self)]
	if witness.Bear129.live(self) and witness.progress.has(witness.Bear129.LOG):return "Освободить Гумунгуса"
	if witness.Ring118.live(self) and witness.progress.has(witness.Ring118.RECORD):return "Восстановить связь с кольцом"
	if current()==78 and not tracing and not oath and witness.progress.has(witness.Clutch78.KEY):return "Подготовить кладку"
	if witness.Bagh77.surveying(self):return "След Багиры · пещеры Арха"
	if current()==47 and field.playing(self):return field.promise47.hint(self)
	if current() in [42,43] and field.playing(self):return field.claw.hint(self)
	if current() in [40,41] and field.playing(self):return field.valley.hint(self)
	if current() in [38,39] and field.playing(self):return field.silver.hint(self)
	if current() in [36,37,44,45,46,49,50,51,54,55,56,57,59,60,61,62,63,64,65,66] and field.playing(self):return field.hint(self)
	if current() in [33,34] and field.playing(self):return field.drop.hint(self)
	if current()==31 and field.playing(self):return field.dome.hint(self)
	if current()==30 and field.playing(self):return field.cats.hint(self)
	if current()==27 and field.playing(self):return field.draw27.hint(self)
	if witness.Cordon.live(self):return witness.Cordon.title(witness,self)
	if current()==25 and field.playing(self):return field.lilim.hint(self)
	if current()==28 and field.playing(self):return field.ribbon.hint(self)
	if current()==24 and field.playing(self):return field.pack.hint(self)
	if current()==22 and field.playing(self):return field.older.hint(self)
	if fittings.enabled(self):return fittings.cargo(self)
	match goal()[0]:
		"room":return ROOMS[detail()]
		"meet":return "Встреча · "+speaker()
		"landmark":return "Осмотреть памятное место"
		"secret":return "Поднять решётку"
		"chest":return "Открыть сундук"
		"boss":return "Победить хранителя"
		"siege":return "Защитить замок" if detail()=="defend" else "Взять замок"
		"city":return "Войти в город"
		"dungeon":return "Спуститься в подземелье"
		"kill":return "Победить врагов"
		"gather":return "Собрать ресурсы"
	return ""

func instructions()->String:
	if witness.Courier98.tracing(self):return witness.Courier98.hint(self)
	if plaza.Formation81.tracing(self):return plaza.Formation81.instructions(self)
	if witness.Collection251.live(self):return witness.Collection251.hint(self)
	if witness.Letter260.live(self):return witness.Letter260.hint(self)
	if witness.Tanya261.live(self):return witness.Tanya261.hint(self)
	if witness.Palm262.live(self):return witness.Palm262.hint(self)
	if witness.Ash263.live(self):return witness.Ash263.hint(self)
	if witness.Gear264.live(self):return witness.Gear264.hint(self)
	if witness.Key265.live(self):return witness.Key265.hint(self)
	if witness.Net266.live(self):return witness.Net266.hint(self)
	if witness.Nut267.live(self):return witness.Nut267.hint(self)
	if witness.Line268.live(self):return witness.Line268.hint(self)
	if witness.Cord269.live(self):return witness.Cord269.hint(self)
	if witness.Window269.live(self):return witness.Window269.hint(self)
	if witness.Coin259.live(self):return witness.Coin259.hint(self)
	if witness.Map256.live(self):return witness.Map256.hint(self)
	if witness.Shard257.live(self):return witness.Shard257.hint(self)
	if witness.Bread258.live(self):return witness.Bread258.hint(self)
	if witness.Braces255.live(self):return witness.Braces255.hint(self)
	if witness.Pendulum253.live(self):return witness.Pendulum253.hint(self)
	if witness.Vow253.live(self):return witness.Vow253.hint(self)
	if witness.Wall254.live(self):return witness.Wall254.hint(self)
	if witness.Spark252.live(self):return witness.Spark252.hint(self)
	if witness.Shad243.live(self):return witness.Shad243.hint(self)
	if witness.Cage240.live(self):return witness.Cage240.hint(self)
	if witness.Bear241.live(self):return witness.Bear241.hint(self)
	if witness.Bead242.live(self):return witness.Bead242.hint(self)
	if witness.Evac238.live(self):return witness.Evac238.hint(self)
	if witness.Last239.live(self):return witness.Last239.hint(self)
	if witness.Vow239.live(self):return witness.Vow239.hint(self)
	if witness.Bench235.live(self):return witness.Bench235.hint(self)
	if witness.Saw236.live(self):return witness.Saw236.hint(self)
	if witness.Reserve237.live(self):return witness.Reserve237.hint(self)
	if witness.Kids232.live(self):return witness.Kids232.hint(self)
	if witness.Hour233.live(self):return witness.Hour233.hint(self)
	if witness.Lash234.live(self):return witness.Lash234.hint(self)
	if witness.Power229.live(self):return witness.Power229.hint(self)
	if witness.Sign230.live(self):return witness.Sign230.hint(self)
	if witness.Rat231.live(self):return witness.Rat231.hint(self)
	if witness.Ore226.live(self):return witness.Ore226.hint(self)
	if witness.Vein227.live(self):return witness.Vein227.hint(self)
	if witness.Tribute228.live(self):return witness.Tribute228.hint(self)
	if witness.Vow228.live(self):return witness.Vow228.hint(self)
	if witness.Lana223.live(self):return witness.Lana223.hint(self)
	if witness.Deal224.live(self):return witness.Deal224.hint(self)
	if witness.Petition225.live(self):return witness.Petition225.hint(self)
	if witness.Jean221.live(self):return witness.Jean221.hint(self)
	if witness.Door222.live(self):return witness.Door222.hint(self)
	if witness.Vow222.live(self):return witness.Vow222.hint(self)
	if witness.Ticket219.live(self):return witness.Ticket219.hint(self)
	if witness.Vow220.live(self):return witness.Vow220.hint(self)
	if witness.Table220.live(self):return witness.Table220.hint(self)
	if witness.Pick216.live(self):return witness.Pick216.hint(self)
	if witness.Luck217.live(self):return witness.Luck217.hint(self)
	if witness.Dia218.live(self):return witness.Dia218.hint(self)
	if witness.Vessel214.live(self):return witness.Vessel214.hint(self)
	if witness.Eyes215.live(self):return witness.Eyes215.hint(self)
	if witness.Vow212.live(self):return witness.Vow212.hint(self)
	if witness.Bowl212.live(self):return witness.Bowl212.hint(self)
	if witness.Hearth213.live(self):return witness.Hearth213.hint(self)
	if witness.Vow210.live(self):return witness.Vow210.hint(self)
	if witness.Names210.live(self):return witness.Names210.hint(self)
	if witness.Drawing211.live(self):return witness.Drawing211.hint(self)
	if witness.Thread209.live(self):return witness.Thread209.hint(self)
	if witness.Oath204.live(self):return witness.Oath204.hint(self)
	if witness.Seraph207.live(self):return witness.Seraph207.hint(self)
	if witness.Ember208.live(self):return witness.Ember208.hint(self)
	if witness.Pier204.live(self):return witness.Pier204.hint(self)
	if witness.Spirit205.live(self):return witness.Spirit205.hint(self)
	if witness.Soul206.live(self):return witness.Soul206.hint(self)
	if witness.Tail203.live(self):return witness.Tail203.hint(self)
	if witness.Murash202.live(self):return witness.Murash202.hint(self)
	if witness.Wing201.live(self):return witness.Wing201.hint(self)
	if witness.Chrono.live(self) and not ready():return witness.Chrono.HINT[witness.Chrono.stage(self)]
	for job in witness.STATUE_JOBS:
		if job.live(self):return job.hint(self)
	for job in witness.VALLEY_JOBS:
		if job.live(self):return job.hint(self)
	for job in witness.FROST_JOBS:
		if job.live(self):return job.hint(self)
	for job in witness.SOUTH_JOBS:
		if job.live(self):return job.hint(self)
	if witness.Frame180.live(self):return witness.Frame180.hint(self)
	if witness.Durin181.live(self):return witness.Durin181.hint(self)
	if witness.Debt182.live(self):return witness.Debt182.hint(self)
	if witness.Pledge180.live(self):return witness.Pledge180.hint(self)
	if witness.Nata177.live(self):return witness.Nata177.hint(self)
	if witness.Ray178.live(self):return witness.Ray178.hint(self)
	if witness.Call179.live(self):return witness.Call179.hint(self)
	if witness.Star174.live(self):return witness.Star174.hint(self)
	if witness.Crew175.live(self):return witness.Crew175.hint(self)
	if witness.Sand176.live(self):return witness.Sand176.hint(self)
	if witness.Dispatch171.live(self):return witness.Dispatch171.hint(self)
	if witness.Cloak172.live(self):return witness.Cloak172.hint(self)
	if witness.Rescue173.live(self):return witness.Rescue173.hint(self)
	if witness.Kitchen168.live(self):return witness.Kitchen168.hint(self)
	if witness.Tide170.live(self):return witness.Tide170.hint(self)
	if witness.Strand170.live(self):return witness.Strand170.hint(self)
	if witness.Flood169.live(self):return witness.Flood169.hint(self)
	if witness.Bell169.live(self):return witness.Bell169.hint(self)
	if witness.Shoring167.live(self):return witness.Shoring167.hint(self)
	if witness.Ward164.live(self):return witness.Ward164.hint(self)
	if witness.Hearth165.live(self):return witness.Hearth165.hint(self)
	if witness.Choir166.live(self):return witness.Choir166.hint(self)
	if witness.Twin.live(self):return witness.Twin.hint(self)
	if witness.Leash.live(self):return witness.Leash.hint(self)
	if witness.Glass163.live(self):return witness.Glass163.hint(self)
	if witness.Pin.live(self):return witness.Pin.hint(self)
	if witness.Acid.live(self):return witness.Acid.hint(self)
	if witness.Winch.live(self):return witness.Winch.hint(self)
	if witness.Cradle160.live(self):return witness.Cradle160.hint(self)
	if witness.Smith.live(self):return witness.Smith.hint(self)
	if witness.Sluice.live(self):return witness.Sluice.hint(self)
	if witness.Foam.live(self):return witness.Foam.hint(self)
	if witness.Manifest.live(self):return witness.Manifest.hint(self)
	if witness.Trade.live(self):return witness.Trade.hint(self)
	if witness.Snare.live(self):return witness.Snare.hint(self)
	if witness.Copper.live(self):return witness.Copper.hint(self)
	if witness.Trail154.live(self):return witness.Trail154.hint(self)
	if witness.Sediment.live(self):return witness.Sediment.hint(self)
	if witness.Scent.live(self):return witness.Scent.hint(self)
	if witness.Paw.live(self) and witness.Paw.stage(self):return witness.Paw.hint(self)
	if witness.Lower.live(self):return witness.Lower.hint(self)
	if witness.Ring.live(self):return witness.Ring.hint(self)
	if witness.Relief.live(self):return witness.Relief.hint(self)
	if witness.Flash.live(self):return witness.Flash.hint(self)
	if witness.Yesterday.live(self):return witness.Yesterday.HINT[witness.Yesterday.stage(self)]
	if witness.Pillar.live(self) and not ready():return witness.Pillar.HINT[witness.Pillar.stage(self)]
	if witness.key(self)==witness.Pillar.TRACE and not ready():return "На первом ярусе подними решётку рычагом или найди лаз. Подогрей воск и подними каплю по ступеням."
	if witness.Lock148.live(self) and not ready():return witness.Lock148.HINT[witness.Lock148.stage(self)]
	if witness.key(self)==witness.Ticket.KEY and not ready():return "В таверне Первохрама передай номерок слуге или подложи писарю копию. Следи за обходом дозора."
	if current()==147 and tracing and not ready():return "В храме Нефритового Столба направь луч к чаше или звезде."
	if witness.Sprout.live(self):return witness.Sprout.hint(self)
	if witness.Tackle.tracing(self):return witness.Tackle.hint(self)
	if current()==146 and not tracing and not ready():return "Обороняй замок. До прорыва сбрось западную лестницу или приготовь сеть для вожака."
	if witness.Reserve.live(self) and not ready():return witness.Reserve.hint(self)
	if witness.Price.live(self):return "В замке найди обоих писцов в любом порядке. Сверь выдачу у стола писаря."
	if current()==143 and not tracing and not ready():return "Первый ярус. Иди от караула к пруду. У моста выбери отражение или колокол."
	if current()==142 and tracing and not ready():return "В кузнице загни край трещины под серебро или сделай звонкий обод."
	if current()==142 and not oath and not ready():return "На первом ярусе найди рычаг или боковой лаз. Сохрани свет под сводом."
	if current()==141 and tracing and not ready():return "В доме у стены помоги часовому встать или нащупай границу запрета."
	if current()==139 and not tracing and not ready():return "Защити Первохрам. Закрепи купол на земле или верни камень при появлении красной метки."
	if current()==138 and not ready() and not tracing:return "В таверне отыщи ключницу. Сними ключ с подвеса или сделай восковую подмену."
	if witness.Slope.tracing(self):return witness.Slope.hint(self)
	if witness.Loom.live(self):return witness.Loom.hint(self)
	if current()==140 and tracing and not ready():return "Первый ярус. Подними решётку или пройди через лаз, затем уравновесь груз."
	if witness.Quiver.live(self):return witness.Quiver.hint(self)
	if current()==137 and tracing and not ready():return "В глубинах Первохрама сними петли с колчана."
	if current()==136 and not ready():
		if tracing:return "В храме проверь перевязи у стойки. Клинки должны остаться за чертой."
		return "У скамьи проверь, куда обращена кромка, или найди пустые ножны. Вернись к постаменту."
	if current()==135 and not ready():
		if tracing:return "Найди на рынке отстойник и отдели воду от масла."
		if oath:return path(135)[2]
		return "В кузнице Рудников подними заслонку и подбери ход тяги по следам на металле."
	if tracing and current()==133:return "В кузнице Цитадели освободи ключ из тисков. Череп покажет, куда давит пружина."
	if tracing and current()==134:return "В замке разведи тени у окна. У цепи можно снять ошейник, у стены — получить клеймо."
	if witness.Wall124.live(self) and not ready():
		var report:int=witness.history.get(fittings.Cask123.RECORD,[18,"dungeon",0])[2]
		return witness.Wall124.GUIDE[report]+" Затем удержи крепость."
	if plaza.Border103.live(self):return plaza.Border103.hint(self)
	if plaza.Gates102.live(self):return plaza.Gates102.hint(self)
	if witness.Stamp90.live(self):return witness.Stamp90.hint(self)
	if witness.Mould91.live(self):return witness.Mould91.hint(self)
	if witness.Walls97.live(self):return witness.Walls97.hint(self)
	if plaza.Portico87.live(self):return plaza.Portico87.hint(self)
	if plaza.Clay86.tracing(self):return plaza.Clay86.trace_scene(self)
	if plaza.Clay86.live(self):return plaza.Clay86.hint(self)
	if witness.Rain85.tracing(self):return witness.Rain85.mat_hint()
	if witness.Rain85.live(self) and not ready():return witness.Rain85.briefing(self)
	if witness.Well84.live(self):return witness.Well84.hint(self)
	if witness.key(self)==witness.Cradle83.FORGE and not ready():return "Подойди к люльке в кузнице Арха. Подними петлю и реши, оставить ли окно для осмотра скорлупы."
	if witness.key(self)==witness.Dana82.ORDER and not ready():return "Подойди к указу в замке. Сверь дату на обороте с подписью у печати."
	if plaza.Formation81.live(self):return plaza.Formation81.hint(self)
	if witness.Palms80.live(self):return witness.Palms80.hint(witness)
	if current()==79 and not ready():return witness.Parcel79.JUG_HINT if tracing else witness.Parcel79.hint(self)
	if current()==78 and not oath and not tracing and not ready():return "Спустись к хранителю Арха. После боя подойди к кладке и подготовь её к выносу."
	if witness.Bagh77.surveying(self):return witness.Bagh77.hint(self)
	if witness.key(self)==witness.Jade76.KEY and not ready():return "Зайди в замок Нефритового Столба. На столе секретаря лежит яшмовая печать."
	if witness.key(self)==witness.Mirror75.KEY and not ready():
		return witness.Mirror75.WALK if (int(witness.progress.get(witness.Mirror75.KEY,0))&4)!=0 else "В пещерах Арха найди щиты. Багира покажет, как пройти мимо василиска."
	if witness.key(self)==witness.Lathe74.KEY and not ready():return "Во Фритауне подойди к верстаку Приблуды. Подопри груз и проверь резьбу."
	if plaza.Arena71.applies(self):return "У задних ворот Фронтира найди свисток Бомбы. За стеной можно отвести погонщиков или вывести людей по меткам."
	if plaza.Portal70.has_plan(self):
		return "В квартале Фронтира найди носилки или сигнальную стойку Умки. К бою и разведке можно перейти через книгу."
	if plaza.Landing.active(self):
		return "На площади Фронтира осмотри тропу посыльного или трос у плиты. Можно проверить оба места перед отправкой отряда."
	if current()==67 and tracing:return "Подойди к плащу Вонга в доме на Фронтире. Список зашит в подоле."
	if current()==52 and witness.key(self)==208:return "В кузнице подойди к горну Дурина. Оставь один слиток под печатью."
	if current()==65 and tracing:return "Отнеси сломанную пилу к верстаку кузнеца. Разведи зубцы по меткам."
	if current()==62 and tracing:return "В кузнице сожми серебряную жилку, когда та остынет. Зажми оба конца."
	if current()==58:return witness.Throne.evidence(witness,self)
	if current()==53 and witness.key(self) in witness.Freight.KEYS:return witness.Freight.hint(witness,self)
	if current()==48 and field.playing(self):return field.keep.hint(self)
	if current()==47 and field.playing(self):return field.promise47.hint(self)
	if current() in [42,43] and field.playing(self):return field.claw.hint(self)
	if current() in [40,41] and field.playing(self):return field.valley.hint(self)
	if current() in [38,39] and field.playing(self):return field.silver.hint(self)
	if current() in [36,37,44,45,46,49,50,51,54,55,56,57,59,60,61,62,63,64,65,66] and field.playing(self):return field.hint(self)
	if current() in [33,34] and field.playing(self):return field.drop.hint(self)
	if current()==31 and field.playing(self):return field.dome.hint(self)
	if witness.Night.applies(self) and not ready():
		if current()==32:return "Изначальный город. В храме подойди к пластине Дома Ночи. Ключница на площади помнит одну из печатей."
		return "На рынке найди резец менялы. Сведи медные риски с изнанкой монеты." if tracing else "В замке найди доли разведчиков. Меняла на рынке может разменять часть денег до выдачи."
	if current()==30 and field.playing(self):return field.cats.hint(self)
	if witness.Cordon.live(self):return witness.Cordon.instructions(witness)
	if current()==26 and not tracing and not oath:return "Подойди к осколку Алтаря в храме Ясного города. Акилум покажет, как снять слепок или натянуть нить."
	if current()==28 and field.playing(self):return field.ribbon.hint(self)
	if accounts.live(self):return accounts.hint(self)
	if current()==22 and field.playing(self):return field.older.hint(self)
	if witness.Palms80.tracing(self):return "Возьми воск и воду на площади. Сними слепок у памятника и остуди шов."
	if plaza.verse.live(self):return plaza.Verse78.HINT
	if plaza.live(self):return "Найди на площади «"+plaza.CASES[current()][1]+"». Осмотри знак и открой главу у памятника."
	if fittings.enabled(self):return fittings.hint(self)
	if witness.venue(self)!="":
		return "Найди в этом месте объект «"+witness.LABEL[witness.venue(self)]+"». Подойди и коснись его. Ход работы сохранится."
	if field.playing(self):return field.hint(self)
	if not tracing and scout>0:return BOOK.SCOUT[current()][1]+" Восстанови порядок знаков."
	match goal()[0]:
		"room":return "Пройди через ворота и войди в здание с нужной вывеской."
		"meet":return "Разыщи собеседника на площади. Нажми на его имя, чтобы поговорить."
		"landmark":return "Доберись до памятного места на площади и изучи его историю."
		"secret":return "Спустись на первый ярус и найди рычаг на плане этажа. Избавься от стражи, чтобы поднять решётку."
		"chest":return "Спустись в подземелье и открой сундук на первом ярусе. Его можно найти на плане этажа."
		"boss":return "Найди хранителя на последнем ярусе. Следуй к спуску по плану этажа. Перед боем запасись зельями."
		"siege":
			var plans:Dictionary=preload("res://sieges/support.gd").SCENES
			var title:String=BOOK.CHAPTERS[current()][0]
			var command:="Удержи ворота и знамя." if detail()=="defend" else "Разбей ворота, захвати знамя."
			return command+" "+plans[title][2] if plans.has(title) else command
		"city":return "Войди через городские ворота. Когда окажешься внутри, открой книгу."
		"dungeon":return "Найди вход и спустись на первый ярус. За дверью открой книгу."
		"kill":return "Ищи врагов у логова и за стенами. Подойдут и обычные противники в этой области."
		"gather":return "Найди ресурсы на карте мира в этой области. Подойдёт любой вид сырья."
	return ""

func next_step()->String:
	if not active or receipt or finished() or ready():return ""
	return g.locals.saga_hint()

func route_label()->String:
	return g.locals.saga_label()

func short_goal()->String:
	if witness.Slope.tracing(self):return "Первохрам · Сыпучий откос"
	if witness.Loom.live(self):return destination()
	if witness.Quiver.live(self):return destination()
	if not active:return ""
	if receipt:return "Книги · Итог главы"
	if finished():return ""
	if field.playing(self):return field.hint(self)
	if ready():return "Книги · Решить судьбу" if tracing else "Книги · Открыть главу"
	if witness.Reserve.live(self):return "Шуйфонг · удержать резерв"
	if witness.Price.live(self):return "Замок · сверить расписки"
	if witness.Chain189.live(self) or witness.Ribbon190.live(self) or witness.Wagon191.live(self) or witness.Trail192.live(self) or witness.Lait193.live(self):return destination()
	if (witness.EVAC_ROOMS.has(witness.key(self)) or witness.NORTH_ROOMS.has(witness.key(self))) and not ready():return destination()
	if witness.Snow186.live(self) or witness.Hound187.live(self) or witness.Unicorn188.live(self):return destination()
	if witness.Cart183.live(self) or witness.Pass184.live(self) or witness.Refuge185.live(self):return destination()
	if witness.Frame180.live(self) or witness.Durin181.live(self) or witness.Debt182.live(self) or witness.Pledge180.live(self) or witness.Nata177.live(self) or witness.Ray178.live(self) or witness.Call179.live(self) or witness.Star174.live(self) or witness.Crew175.live(self) or witness.Sand176.live(self) or witness.Dispatch171.live(self) or witness.Cloak172.live(self) or witness.Rescue173.live(self) or witness.Tide170.live(self) or witness.Strand170.live(self) or witness.Kitchen168.live(self) or witness.Flood169.live(self) or witness.Bell169.live(self) or witness.Shoring167.live(self) or witness.Ward164.live(self) or witness.Hearth165.live(self) or witness.Choir166.live(self):return destination()
	if witness.Twin.live(self) or witness.Leash.live(self) or witness.Glass163.live(self):return destination()
	if witness.Pin.live(self) or witness.Acid.live(self):return destination()
	if witness.Winch.live(self) or witness.Cradle160.live(self):return destination()
	if witness.Smith.live(self) or witness.Sluice.live(self) or witness.Foam.live(self) or witness.Manifest.live(self) or witness.Trade.live(self) or witness.Snare.live(self) or witness.Copper.live(self) or witness.Trail154.live(self) or witness.Sediment.live(self) or witness.Paw.live(self) or witness.Scent.live(self) or witness.Ring.live(self) or witness.Lower.live(self):return destination()
	if witness.Relief.live(self) or witness.Flash.live(self) or witness.Chrono.live(self) or witness.Yesterday.live(self):return destination()
	if witness.Pillar.live(self) or witness.key(self)==witness.Pillar.TRACE:return destination()
	if witness.Lock148.live(self) or witness.key(self)==witness.Ticket.KEY:return destination()
	if witness.Sprout.live(self) or witness.Tackle.tracing(self):return destination()
	match goal()[0]:
		"kill":return "Книги · Враги %d/%d"%[count,needed()]
		"gather":return "Книги · Сбор %d/%d"%[count,needed()]
		"landmark":return "Книги · Осмотреть место"
		"meet":return "Книги · "+speaker().left(20)
		"siege":return "Книги · "+destination()
		"secret","chest","boss":return "Книги · "+destination()
		"dungeon":return "Книги · Подземелье"
		"room":return "Книги · "+destination()
	return "Книги · "+where()

func echo(i:int)->String:
	if i in [169,170,171,172,173,174,175,176,177,178,179,180,181,182,183,184,185,186,187,188,189,190,191,192,193,194,195,196,197,198,199,200,201,202,203,204,205,206,207,208,209,210,211,212,213,214,215,216,217,218,219,220,221,222,223,224,225,226,227,228,229,230,231,232,233,234,235,236,237,238,239,240,241,242,243,244,245,246,247,248,249,250,251,252,253,254,255,256,257,258,259,260,261,262,263,264,265,266,267,268,269,270]:
		var prev:=4*(i-1)
		var news:=PackedStringArray()
		var main_lines:Array=[witness.Kitchen168.AFTER,witness.Flood169.AFTER,witness.Tide170.AFTER,witness.Dispatch171.AFTER,witness.Cloak172.AFTER,witness.Rescue173.AFTER,witness.Star174.AFTER,witness.Crew175.AFTER,witness.Sand176.AFTER,witness.Nata177.AFTER,witness.Ray178.AFTER,witness.Call179.AFTER,witness.Frame180.AFTER,witness.Durin181.AFTER,witness.Debt182.AFTER,witness.Cart183.AFTER,witness.Pass184.AFTER,witness.Refuge185.AFTER,witness.Snow186.AFTER,witness.Hound187.AFTER,witness.Unicorn188.AFTER,witness.Chain189.AFTER,witness.Ribbon190.AFTER,witness.Wagon191.AFTER,witness.Trail192.AFTER,witness.Lait193.AFTER,witness.Crystal194.AFTER,witness.Raft195.AFTER,witness.Voice196.AFTER,witness.Family197.AFTER,witness.Order198.AFTER,witness.Pass199.AFTER,witness.Gate200.AFTER,witness.Wing201.AFTER,witness.Murash202.AFTER,witness.Tail203.AFTER,witness.Pier204.AFTER,witness.Spirit205.AFTER,witness.Soul206.AFTER,witness.Seraph207.AFTER,witness.Ember208.AFTER,witness.Thread209.AFTER,witness.Names210.AFTER,witness.Drawing211.AFTER,witness.Bowl212.AFTER,witness.Hearth213.AFTER,witness.Vessel214.AFTER,witness.Eyes215.AFTER,witness.Pick216.AFTER,witness.Luck217.AFTER,witness.Dia218.AFTER,witness.Ticket219.AFTER,witness.Table220.AFTER,witness.Jean221.AFTER,witness.Door222.AFTER,witness.Lana223.AFTER,witness.Deal224.AFTER,witness.Petition225.AFTER,witness.Ore226.AFTER,witness.Vein227.AFTER,witness.Tribute228.AFTER,witness.Power229.AFTER,witness.Sign230.AFTER,witness.Rat231.AFTER,witness.Kids232.AFTER,witness.Hour233.AFTER,witness.Lash234.AFTER,witness.Bench235.AFTER,witness.Saw236.AFTER,witness.Reserve237.AFTER,witness.Evac238.AFTER,witness.Last239.AFTER,witness.Cage240.AFTER,witness.Bear241.AFTER,witness.Bead242.AFTER,witness.Shad243.AFTER,witness.Debt244.AFTER,witness.Letter245.AFTER,witness.Ruby246.AFTER,witness.Gear247.AFTER,witness.Hunters248.AFTER,witness.Fairy249.AFTER,witness.Bloom250.AFTER,witness.Collection251.AFTER,witness.Spark252.AFTER,witness.Pendulum253.AFTER,witness.Wall254.AFTER,witness.Braces255.AFTER,witness.Map256.AFTER,witness.Shard257.AFTER,witness.Bread258.AFTER,witness.Coin259.AFTER,witness.Letter260.AFTER,witness.Tanya261.AFTER,witness.Palm262.AFTER,witness.Ash263.AFTER,witness.Gear264.AFTER,witness.Key265.AFTER,witness.Net266.AFTER,witness.Nut267.AFTER,witness.Line268.AFTER,witness.Window269.AFTER][i-169]
		var trace_lines:Array=[witness.Kitchen168.SIGNS,witness.Bell169.AFTER,witness.Strand170.AFTER,witness.Dispatch171.SIGNS,witness.Cloak172.SIGNS,witness.Rescue173.SIGNS,witness.Star174.SIGNS,witness.Crew175.SIGNS,witness.Sand176.SIGNS,witness.Nata177.SIGNS,witness.Ray178.SIGNS,witness.Call179.SIGNS,witness.Frame180.SIGNS,witness.Durin181.SIGNS,witness.Debt182.SIGNS,witness.Cart183.SIGNS,witness.Pass184.SIGNS,witness.Refuge185.SIGNS,witness.Snow186.SIGNS,witness.Hound187.SIGNS,witness.Unicorn188.SIGNS,witness.Chain189.SIGNS,witness.Ribbon190.SIGNS,witness.Wagon191.SIGNS,witness.Trail192.SIGNS,witness.Lait193.SIGNS,witness.Crystal194.SIGNS,witness.Raft195.SIGNS,witness.Voice196.SIGNS,witness.Family197.SIGNS,witness.Order198.SIGNS,witness.Pass199.SIGNS,witness.Gate200.SIGNS,witness.Wing201.SIGNS,witness.Murash202.SIGNS,witness.Tail203.SIGNS,witness.Pier204.SIGNS,witness.Spirit205.SIGNS,witness.Soul206.SIGNS,witness.Seraph207.SIGNS,witness.Ember208.SIGNS,witness.Thread209.SIGNS,witness.Names210.SIGNS,witness.Drawing211.SIGNS,witness.Bowl212.SIGNS,witness.Hearth213.SIGNS,witness.Vessel214.SIGNS,witness.Eyes215.SIGNS,witness.Pick216.SIGNS,witness.Luck217.SIGNS,witness.Dia218.SIGNS,witness.Ticket219.SIGNS,witness.Table220.SIGNS,witness.Jean221.SIGNS,witness.Door222.SIGNS,witness.Lana223.SIGNS,witness.Deal224.SIGNS,witness.Petition225.SIGNS,witness.Ore226.SIGNS,witness.Vein227.SIGNS,witness.Tribute228.SIGNS,witness.Power229.SIGNS,witness.Sign230.SIGNS,witness.Rat231.SIGNS,witness.Kids232.SIGNS,witness.Hour233.SIGNS,witness.Lash234.SIGNS,witness.Bench235.SIGNS,witness.Saw236.SIGNS,witness.Reserve237.SIGNS,witness.Evac238.SIGNS,witness.Last239.SIGNS,witness.Cage240.SIGNS,witness.Bear241.SIGNS,witness.Bead242.SIGNS,witness.Shad243.SIGNS,witness.Debt244.SIGNS,witness.Letter245.SIGNS,witness.Ruby246.SIGNS,witness.Gear247.SIGNS,witness.Hunters248.SIGNS,witness.Fairy249.SIGNS,witness.Bloom250.SIGNS,witness.Collection251.SIGNS,witness.Spark252.SIGNS,witness.Pendulum253.SIGNS,witness.Wall254.SIGNS,witness.Braces255.SIGNS,witness.Map256.SIGNS,witness.Shard257.SIGNS,witness.Bread258.SIGNS,witness.Coin259.SIGNS,witness.Letter260.SIGNS,witness.Tanya261.SIGNS,witness.Palm262.SIGNS,witness.Ash263.SIGNS,witness.Gear264.SIGNS,witness.Key265.SIGNS,witness.Net266.SIGNS,witness.Nut267.SIGNS,witness.Line268.SIGNS,witness.Window269.SIGNS][i-169]
		if i==181 and witness.history.has(722):news.append(witness.Pledge180.AFTER[witness.history[722][2]])
		elif i==195 and witness.history.has(778):news.append(witness.Promise194.AFTER[witness.history[778][2]])
		elif i==270 and witness.history.has(1078):news.append(witness.Cord269.AFTER[witness.history[1078][2]])
		elif i==268 and witness.history.has(1070):news.append(witness.Nut267.WATCH[witness.history[1070][2]])
		elif i==265 and witness.history.has(1058):news.append(witness.Gear264.WATCH[witness.history[1058][2]])
		elif i==261 and witness.history.has(1042):news.append(witness.Letter260.WATCH[witness.history[1042][2]])
		elif i==254 and witness.history.has(1014):news.append(witness.Vow253.AFTER[witness.history[1014][2]])
		elif i==247 and witness.history.has(986):news.append(witness.Vow246.AFTER[witness.history[986][2]])
		elif i==246 and witness.history.has(982):news.append(witness.Vow245.AFTER[witness.history[982][2]])
		elif i==240 and witness.history.has(958):news.append(witness.Vow239.AFTER[witness.history[958][2]])
		elif i==229 and witness.history.has(914):news.append(witness.Vow228.AFTER[witness.history[914][2]])
		elif i==223 and witness.history.has(890):news.append(witness.Vow222.AFTER[witness.history[890][2]])
		elif i==221 and witness.history.has(882):news.append(witness.Vow220.AFTER[witness.history[882][2]])
		elif i==213 and witness.history.has(850):news.append(witness.Vow212.AFTER[witness.history[850][2]])
		elif i==211 and witness.history.has(842):news.append(witness.Vow210.AFTER[witness.history[842][2]])
		elif i==205 and witness.history.has(818):news.append(witness.Oath204.AFTER[witness.history[818][2]])
		elif witness.history.has(prev):news.append(main_lines[witness.history[prev][2]])
		if witness.history.has(prev+1):news.append(trace_lines[witness.history[prev+1][2]])
		if not news.is_empty():return " ".join(news)
	if i==168 and witness.history.has(668):
		var rescue:String=witness.Shoring167.AFTER[witness.history[668][2]]
		if witness.history.has(669):rescue+=" "+witness.Shoring167.SIGNS[witness.history[669][2]]
		return rescue
	if i in [165,166,167]:
		var record:=4*(i-1)
		var lines:=PackedStringArray()
		if witness.history.has(record):
			var endings:Array=[witness.Ward164.AFTER[656],witness.Hearth165.AFTER,witness.Choir166.AFTER][i-165]
			lines.append(endings[witness.history[record][2]])
		if witness.history.has(record+1):lines.append(witness.Ward164.AFTER[record+1][witness.history[record+1][2]])
		if not lines.is_empty():return " ".join(lines)
	if i==164:
		var imprint:=PackedStringArray()
		for result in [witness.Glass163,witness.Twin]:
			if witness.history.has(result.KEY):imprint.append(result.AFTER[witness.history[result.KEY][2]])
		if not imprint.is_empty():return " ".join(imprint)
	if i==163 and witness.history.has(witness.Leash.KEY):return witness.Leash.AFTER[witness.history[witness.Leash.KEY][2]]
	if i==162:
		var evidence:=PackedStringArray()
		for event in [witness.Pin,witness.Acid]:
			if witness.history.has(event.KEY):evidence.append(event.AFTER[witness.history[event.KEY][2]])
		if not evidence.is_empty():return " ".join(evidence)
	if i==161 and witness.history.has(witness.Cradle160.KEY):return witness.Cradle160.AFTER[witness.history[witness.Cradle160.KEY][2]]
	if i==160 and witness.history.has(witness.Winch.KEY):return witness.Winch.AFTER[witness.history[witness.Winch.KEY][2]]
	if i==159 and answers.size()>158 and answers[158] in [0,1]:
		var support:String=["Починенные латы. Позови бойцов к знамени.","Устой под скалой. Спусти брус к воротам."][answers[158]]
		if witness.history.has(witness.Smith.KEY):support+=" "+witness.Smith.AFTER[witness.history[witness.Smith.KEY][2]]
		return support
	if i==158:
		var record:=PackedStringArray()
		for event in [witness.Sluice,witness.Foam]:
			if witness.history.has(event.KEY):record.append(event.AFTER[witness.history[event.KEY][2]])
		if not record.is_empty():return " ".join(record)
	if i==157:
		var record:=PackedStringArray()
		for event in [witness.Manifest,witness.Trade]:
			if witness.history.has(event.KEY):record.append(event.AFTER[witness.history[event.KEY][2]])
		if not record.is_empty():return " ".join(record)
	if i==156:
		var record:=PackedStringArray()
		for event in [witness.Snare,witness.Copper]:
			if witness.history.has(event.KEY):record.append(event.AFTER[witness.history[event.KEY][2]])
		if not record.is_empty():return " ".join(record)
	if i==155:
		var account:=PackedStringArray()
		for event in [witness.Trail154,witness.Sediment]:
			if witness.history.has(event.KEY):account.append(event.AFTER[witness.history[event.KEY][2]])
		if not account.is_empty():return " ".join(account)
	if i==154:
		var pack:=PackedStringArray()
		if witness.history.has(witness.Paw.KEY):pack.append(witness.Paw.AFTER[witness.history[witness.Paw.KEY][2]])
		if witness.history.has(witness.Scent.KEY):pack.append(witness.Scent.AFTER[witness.history[witness.Scent.KEY][2]])
		if not pack.is_empty():return " ".join(pack)
	if i==153:
		var report:=PackedStringArray()
		if witness.history.has(witness.Ring.KEY):report.append(witness.Ring.AFTER[witness.history[witness.Ring.KEY][2]])
		if witness.history.has(witness.Lower.KEY):report.append(witness.Lower.AFTER[witness.history[witness.Lower.KEY][2]])
		if not report.is_empty():return " ".join(report)
	if i==152:
		var record:=PackedStringArray()
		if witness.history.has(witness.Relief.KEY):record.append(witness.Relief.AFTER[witness.history[witness.Relief.KEY][2]])
		if witness.history.has(witness.Flash.KEY):record.append(witness.Flash.AFTER[witness.history[witness.Flash.KEY][2]])
		if not record.is_empty():return " ".join(record)
	if i==151:
		var notes:=PackedStringArray()
		if witness.history.has(witness.Chrono.KEY):notes.append(witness.Chrono.AFTER[witness.history[witness.Chrono.KEY][2]])
		if witness.history.has(witness.Yesterday.KEY):notes.append(witness.Yesterday.AFTER[witness.history[witness.Yesterday.KEY][2]])
		if not notes.is_empty():return " ".join(notes)
	if i==150:
		var signs:=PackedStringArray()
		if witness.history.has(witness.Pillar.KEY):signs.append(witness.Pillar.AFTER[witness.history[witness.Pillar.KEY][2]])
		if witness.history.has(witness.Pillar.TRACE):signs.append(fittings.Wax149.MEMO[witness.history[witness.Pillar.TRACE][2]])
		if not signs.is_empty():return " ".join(signs)
	if i==149:
		var queue:=PackedStringArray()
		for event in [witness.Lock148,witness.Ticket]:
			if witness.history.has(event.KEY):queue.append(event.AFTER[witness.history[event.KEY][2]])
		if not queue.is_empty():return " ".join(queue)
	if i==148:
		var harvest:=PackedStringArray()
		for event in [witness.Sprout,witness.Prism]:
			if witness.history.has(event.KEY):harvest.append(event.AFTER[witness.history[event.KEY][2]])
		if not harvest.is_empty():return " ".join(harvest)
	if i==147:
		var reports:=PackedStringArray()
		for event in [witness.Ladder,witness.Tackle]:
			if witness.history.has(event.KEY):reports.append(event.AFTER[witness.history[event.KEY][2]])
		if not reports.is_empty():return " ".join(reports)
	if i==146 and witness.Price.result(self)>=0:return witness.Price.AFTER[witness.Price.result(self)]
	if i==145 and witness.history.has(witness.Reserve.RECORD):return witness.Reserve.OUT[witness.history[witness.Reserve.RECORD][2]]
	if i==144 and witness.history.has(witness.Jade.RECORD):return witness.Jade.OUT[witness.history[witness.Jade.RECORD][2]]
	if i==143 and witness.history.has(witness.Nest.CORE):return witness.Nest.echo(self)
	if i==142 and witness.history.has(witness.Crutch.KEY):
		return witness.Crutch.AFTER[witness.history[witness.Crutch.KEY][2]]
	if i==141 and witness.history.has(witness.Loom.KEY):
		var web:String=witness.Loom.AFTER[witness.history[witness.Loom.KEY][2]]
		if witness.history.has(witness.Loom.TRACE):web+=" "+witness.Loom.BELOW[witness.history[witness.Loom.TRACE][2]]
		return web
	if i==139 and witness.history.has(witness.Keyring.KEY):
		return witness.Keyring.AFTER[witness.history[witness.Keyring.KEY][2]]
	if i==140:
		var signs:=PackedStringArray()
		for event in [witness.Ward,witness.Slope]:
			if witness.history.has(event.KEY):signs.append(event.AFTER[witness.history[event.KEY][2]])
		if not signs.is_empty():return " ".join(signs)
	if i==138 and witness.history.has(witness.Quiver.RECORD):
		var report:String=witness.Quiver.AFTER[witness.Quiver.start(self)]
		if witness.history.has(witness.Quiver.TRACE):report+=" "+witness.Quiver.TRACE_AFTER[witness.history[witness.Quiver.TRACE][2]]
		return report
	if i==137 and witness.history.has(witness.Edge.KEY):
		var word:String=witness.Edge.AFTER[witness.history[witness.Edge.KEY][2]]
		return word+(" "+witness.Edge.RETURN[traces[136]] if traces.has(136) else "")
	if i==136:
		var part:int=witness.Hoist.PLEDGE if used_paths.has(135) else witness.Hoist.DRIVE
		if witness.history.has(part):
			var msg:String=witness.Hoist.result(part,witness.history[part][2])
			if traces.has(135):msg+=" "+witness.Hoist.SUPPLY[traces[135]]
			return msg
	if i==135 and witness.history.has(witness.Captive.SHADOW):
		return witness.Captive.SHADOW_END[witness.history[witness.Captive.SHADOW][2]]
	if i==134 and witness.history.has(witness.Order133.RECORD):
		var report:String=witness.Order133.OUT[witness.history[witness.Order133.RECORD][2]]
		if traces.has(133):report+=" "+witness.Captive.DRIVE_END[traces[133]]
		return report
	if i==133 and witness.history.has(witness.Hearth132.RECORD):
		var hearth=witness.Hearth132
		var exit_report:String=hearth.AFTER[witness.history[hearth.RECORD][2]]
		if witness.history.has(hearth.COAL):exit_report+=" "+hearth.ASH[witness.history[hearth.COAL][2]]
		return exit_report
	if i==132 and witness.history.has(fittings.Ratchet131.KEY):return fittings.Ratchet131.REPLY[witness.history[fittings.Ratchet131.KEY][2]]
	if i==131 and witness.history.has(witness.Echo130.RECORD):
		var pulse=witness.Echo130
		var report:String=pulse.AFTER[witness.history[pulse.RECORD][2]]
		if witness.history.has(pulse.WATCH):report+=" "+pulse.WATCH_AFTER[witness.history[pulse.WATCH][2]]
		return report
	if i==130 and witness.history.has(witness.Bear129.LOG):
		var healed:String=witness.Bear129.AFTER[witness.history[witness.Bear129.LOG][2]]
		if witness.history.has(witness.Bear129.HONEY):healed+=" "+witness.Bear129.HIVE_CLUES[witness.history[witness.Bear129.HONEY][2]]
		return healed
	if i==129 and witness.history.has(witness.Vein128.RECORD):
		var vein=witness.Vein128
		var passage:String=vein.FOLLOW[witness.history[vein.RECORD][2]]
		if witness.history.has(vein.TRACE):passage+=" "+vein.TRACE_AFTER[witness.history[vein.TRACE][2]]
		return passage
	if i==128 and witness.history.has(witness.Shadow127.KEY):return witness.Shadow127.AFTER[witness.history[witness.Shadow127.KEY][2]]
	if i==127 and witness.history.has(witness.Dome126.CELL):return witness.Dome126.NOTE[witness.history[witness.Dome126.CELL][2]]
	if i==126 and witness.history.has(witness.Axle125.FORGE):return witness.Axle125.AFTER[witness.history[witness.Axle125.FORGE][2]]
	if i==125:
		var wall=witness.Wall124
		var record:String=wall.AFTER[witness.history[wall.LOG][2]] if witness.history.has(wall.LOG) else ""
		if witness.history.has(wall.LENS):
			if not record.is_empty():record+=" "
			record+=wall.LENS_AFTER[witness.history[wall.LENS][2]]
		if not record.is_empty():return record
	if i==124 and witness.history.has(fittings.Cask123.RECORD):return fittings.Cask123.AFTER[witness.history[fittings.Cask123.RECORD][2]]
	if i==123 and witness.history.has(fittings.Ink122.RECORD):return fittings.Ink122.REPORT[witness.history[fittings.Ink122.RECORD][2]]
	if i==122 and answers.size()>witness.Ember121.ID and answers[witness.Ember121.ID] in [0,1]:
		var after:String=witness.Ember121.AFTER[answers[witness.Ember121.ID]]
		if witness.history.has(witness.Ember121.CUP):after+=" "+witness.Ember121.TRACE[witness.history[witness.Ember121.CUP][2]]
		return after
	if i==121 and witness.history.has(witness.Clock120.BELL):
		var cue:String=witness.Clock120.LINES[witness.history[witness.Clock120.BELL][2]]
		if witness.history.has(witness.Clock120.LITTER):cue+=" "+witness.Clock120.HOME[witness.history[witness.Clock120.LITTER][2]]
		return cue
	if i==120 and witness.history.has(witness.Glass119.RECORD):return witness.Glass119.AFTER[witness.Glass119.report(self)]
	if i==119 and witness.history.has(witness.Ring118.RECORD):return witness.Ring118.AFTER[witness.history[witness.Ring118.RECORD][2]]
	if i==118 and witness.history.has(fittings.Exit117.LATCH):return fittings.Exit117.AFTER[witness.history[fittings.Exit117.LATCH][2]]
	if i==117 and answers.size()>116 and answers[116] in [0,1]:
		var route:String=witness.Seal116.ROUTE[answers[116]]
		if witness.history.has(witness.Seal116.PRESS):route+=" "+witness.Seal116.LETTER[witness.history[witness.Seal116.PRESS][2]]
		return route
	if i==116 and witness.history.has(witness.Photo115.CELLAR):
		var picture:String=witness.Photo115.AFTER[witness.history[witness.Photo115.CELLAR][2]]
		if witness.history.has(witness.Photo115.TRACE):picture+=" "+witness.Photo115.TRACE_AFTER[witness.history[witness.Photo115.TRACE][2]]
		return picture
	if i==115 and witness.history.has(fittings.Breach114.RECORD):
		var gate:String=fittings.Breach114.AFTER[witness.history[fittings.Breach114.RECORD][2]]
		if witness.history.has(fittings.Breach114.ASH):gate+=" "+fittings.Breach114.TRACE_AFTER[witness.history[fittings.Breach114.ASH][2]]
		return gate
	if i==114 and witness.history.has(witness.Table113.ROOM):return witness.Table113.AFTER[witness.history[witness.Table113.ROOM][2]]
	if i==113:
		var news:String=witness.Stairs112.memory(self)
		if not news.is_empty():return news
	if i==112 and witness.history.has(witness.Tally110.MARKET):return witness.Tally110.MARKET_AFTER[witness.history[witness.Tally110.MARKET][2]]
	if i==111:
		var courier:int=witness.Tally110.result(self)
		if courier>=0:return witness.Tally110.AFTER[courier]
	if i==110:
		var result:int=witness.Mirror109.castle_result(self)
		if result>=0:return witness.Mirror109.AFTER[result]
	if i==109 and witness.history.has(fittings.Tuzik108.KEY):
		return fittings.Tuzik108.AFTER[witness.history[fittings.Tuzik108.KEY][2]]
	if i==108 and witness.history.has(witness.Pact107.KEY):
		return witness.Pact107.AFTER[witness.history[witness.Pact107.KEY][2]]
	if i==107 and traces.has(fittings.Nerve106.ID):
		return fittings.Nerve106.END[fittings.Nerve106.hand(self)]+" "+fittings.Nerve106.TRACE[traces[fittings.Nerve106.ID]]
	if i==106 and answers.size()>witness.Voice105.ID and witness.history.has(witness.Voice105.MAIN):
		var line:String=witness.Voice105.AFTER[clampi(answers[105],0,1)]
		if traces.has(105):line+=" "+witness.Voice105.TRACE[traces[105]]
		return line
	if i==105:
		var echo:=""
		if fittings.archive.has(fittings.Pipes104.CORE):echo=fittings.Pipes104.FOLLOW[fittings.Pipes104.side(self)]
		if traces.has(fittings.Spiral104.ID):
			if not echo.is_empty():echo+=" "
			echo+=fittings.Spiral104.RESULT[traces[fittings.Spiral104.ID]]
		if not echo.is_empty():return echo
	if i==104 and traces.has(plaza.Border103.ID):return plaza.Border103.REPORT[traces[plaza.Border103.ID]]
	if i==103 and witness.history.has(plaza.Gates102.KEY):return plaza.Gates102.FOLLOW[plaza.Gates102.choice(self)]
	if i==76 and witness.history.has(witness.Pledge75.KEY):
		return witness.Pledge75.OUTCOMES[witness.history[witness.Pledge75.KEY][2]]
	if i==102 and fittings.archive.has(fittings.Scouts101.CORE):
		return fittings.Scouts101.HUSH[fittings.Scouts101.method(self)]
	if i==101 and witness.Pledge100.record(self)>=0:return witness.Pledge100.AFTER[witness.Pledge100.record(self)]
	if i==101 and witness.history.has(witness.Arch100.KEY):return witness.Arch100.REPORT[witness.Arch100.side(self)]
	if i==100 and witness.history.has(witness.Span99.KEY):return witness.Span99.REPORT[witness.Span99.route_side(self)]
	if i==99 and traces.has(98):return witness.Courier98.REPORT[traces[98]]
	if i==98 and witness.history.has(witness.Walls97.KEY):return witness.Walls97.REPORT[witness.history[witness.Walls97.KEY][2]]
	if i==97 and witness.Wedge96.record(self)>=0:
		var line:String=witness.Wedge96.REPORT[witness.Wedge96.record(self)]
		if traces.has(96):line+=" "+witness.Wedge96.TRACE_REPORT[traces[96]]
		return line
	if i==96 and traces.has(95):return fittings.Orcus95.WORDS[traces[95]]
	if i==95 and witness.history.has(witness.Charter94.KEY):return witness.Charter94.REPORT[witness.history[witness.Charter94.KEY][2]]
	if i==94 and answers.size()>witness.Garden93.ID:return witness.Garden93.REPORT[answers[witness.Garden93.ID]]
	if i==93 and witness.history.has(witness.Fragment92.KEY):return witness.Fragment92.REPORT[witness.history[witness.Fragment92.KEY][2]]
	if i==92 and witness.history.has(witness.Mould91.KEY):return witness.Mould91.GUIDE[witness.history[witness.Mould91.KEY][2]]
	if i==91 and answers.size()>witness.Stamp90.ID:return witness.Stamp90.RETURN[answers[witness.Stamp90.ID]]
	if i==90 and witness.history.has(witness.Heart89.KEY):return witness.Heart89.REPORT[witness.history[witness.Heart89.KEY][2]]
	if i==88 and answers.size()>plaza.Portico87.ID:return plaza.Portico87.RETURN[answers[plaza.Portico87.ID]]
	if i==87 and witness.history.has(plaza.Clay86.KEY):return plaza.Clay86.WORDS[witness.history[plaza.Clay86.KEY][2]]
	if i==86 and witness.history.has(witness.Rain85.KEY):return witness.Rain85.RETURN[witness.history[witness.Rain85.KEY][2]]
	if i==85 and witness.history.has(witness.Well84.KEY):return witness.Well84.REPORT[witness.history[witness.Well84.KEY][2]]
	if i==84 and witness.history.has(witness.Cradle83.FORGE):return witness.Cradle83.REPORT[witness.history[witness.Cradle83.FORGE][2]]
	if i==83 and answers.size()>witness.Dana82.ID:return witness.Dana82.WORDS[answers[witness.Dana82.ID]]
	if i==82 and witness.history.has(plaza.Formation81.KEY):return plaza.Formation81.WORDS[witness.history[plaza.Formation81.KEY][2]]
	if i==81 and witness.history.has(witness.Palms80.KEY):return witness.Palms80.REPORT[witness.history[witness.Palms80.KEY][2]]
	if i==80 and witness.history.has(witness.Parcel79.KEY):return witness.Parcel79.REPORT[witness.history[witness.Parcel79.KEY][2]]
	if i==79 and used_paths.get(78)==1 and plaza.verse.ending>=0:return plaza.Verse78.AFTER[plaza.verse.ending]
	if i==79 and witness.history.has(witness.Clutch78.KEY):return witness.Clutch78.NOTE[witness.history[witness.Clutch78.KEY][2]]
	if i==78 and witness.history.has(witness.Bagh77.KEY):return witness.Bagh77.REPORT[witness.history[witness.Bagh77.KEY][2]]
	if i==77 and witness.history.has(witness.Jade76.KEY):return witness.Jade76.REPORT[witness.history[witness.Jade76.KEY][2]]
	if i==76 and witness.history.has(witness.Mirror75.KEY):return witness.Mirror75.REPORT[witness.history[witness.Mirror75.KEY][2]]
	if i==75 and witness.history.has(witness.Lathe74.KEY):return witness.Lathe74.REPORT[witness.history[witness.Lathe74.KEY][2]]
	if i==74 and witness.history.has(witness.Roll73.KEY):return witness.Roll73.REPORT[witness.history[witness.Roll73.KEY][2]]
	if i==73 and traces.has(72):return witness.Bianca72.REPORT[traces[72]]
	if i==72 and traces.has(71):return plaza.Arena71.WORDS[traces[71]]
	if i==71 and witness.history.has(plaza.Portal70.KEY):return plaza.Portal70.RESULT[witness.history[plaza.Portal70.KEY][2]]
	if i==70 and witness.history.has(witness.Gate69.METHOD):return witness.Gate69.STORY[witness.history[witness.Gate69.METHOD][2]]
	if i==69 and witness.history.has(plaza.Landing.WORK):return plaza.Landing.REMEMBER[witness.history[plaza.Landing.WORK][2]]
	if i==68 and traces.has(67):
		return ["Семьи из списка Оксаны ждут у колодца и покажут тропу.","Дозор Оксаны отвёл людей от посадочной плиты."][traces[67]]
	if i==53 and witness.history.has(208):return witness.Durin.echo(self)
	if i==54 and witness.history.has(witness.Freight.DEPOT):return witness.Freight.echo(self)
	if i==49 and field.choice.has(48):return field.keep.echo(self)
	if i==66 and field.choice.has(65):return field.sap.echo(self)
	if i==65 and field.choice.has(64):return field.bridle.echo(self)
	if i==52 and field.choice.has(51):return field.assay.echo(self)
	if i==42 and field.choice.has(41):return field.valley.last(self)
	if i==48 and field.choice.has(47):return field.promise47.echo48(self)
	if i==43 and field.choice.has(42):return field.claw.echo43(self)
	if i in [50,51] and field.choice.has(i-1):return field.makaria.echo(self,i)
	if i==55 and field.choice.has(54):return field.lena.echo(self)
	if i==60 and field.choice.has(59):return field.loom.echo(self)
	if i==56 and field.choice.has(55):return field.heart.echo(self)
	if i==57 and field.choice.has(56):return field.wing.echo(self)
	if i==58 and field.choice.has(57):return field.doc.echo(self)
	if i==63 and field.choice.has(62):return field.blade.echo(self)
	if i==62 and field.choice.has(61):return field.needle.echo(self)
	if i==61 and field.choice.has(60):return field.silk.echo(self)
	if i==64 and field.choice.has(63):return field.satchel.echo(self)
	if i==67 and field.choice.has(66):return field.agate.echo(self)
	if i==47 and field.choice.has(46):return field.lun.echo(self)
	if i in [44,45,46] and field.choice.has(i-1):return field.fang.echo(self,i)
	if i==41 and field.choice.has(40):return "Пуха оставила Вжик кружку воды. Зарубка на восточной стороне." if field.choice[40]==0 else "Носилки прошли прямо по настилу. Зарубка к югу от тропы."
	if i==37 and field.choice.has(36):return field.wardrobe.echo(self)
	if i==38 and field.choice.has(37):return field.nest.echo(self)
	if i==35 and field.choice.has(34):
		return ["С подъёмника сняли носилки. Отнеси серебро к раненым.","За пустой клетью ушёл весь резерв. Обоз разведчиков ждать не будет."][field.choice[34]]
	if i==39 and field.choice.has(38):return field.silver.echo39(self)
	if i==40 and field.choice.has(39):return field.silver.echo40(self)
	if i==36 and witness.history.has(140):
		var found:String="Фельдшер узнал рукавицу." if witness.history[140][2]==0 else "В обозе нашли рукавицу."
		return found+(" Меняла указал на второй тайник." if traces.get(35)==1 else " Парной в ведомости нет.")
	if i==29 and field.choice.has(28):return witness.Cordon.story(self)
	if i==30 and witness.history.has(116):
		return ["Гонец на свободе. В таверне Котов тебя ждёт проводник.","Список уже у судьи. Покажи капитану копию в замке."][answers[29]]
	if i==27 and witness.history.has(104):
		return ["На табличке виден оттиск ладони. Сверь его с пропуском.","Над песком дрожит нить. Под ней отпечатались чужие шаги."][witness.history[104][2]]
	if i==26 and field.choice.has(25):return field.lilim.echo(self)
	if i==28 and field.choice.has(27):return field.ribbon.echo(self)
	if i==31 and field.choice.has(30):return field.Cats.ECHO[field.choice[30]]
	if i==32 and field.choice.has(31):return field.dome.echo(self)
	if i==25 and field.choice.has(24):return field.pack.echo(self)
	if i==24 and field.choice.has(23):return field.chair.echo(self)
	if i==269 and accounts.told.has(268):
		var thread:String="Мира двумя пальцами держит нить. " if accounts.told[268]==0 else "Соседи поддерживают за Мирой дверь. "
		return thread+BOOK.ECHO[269][1+answers[0]]
	if i in [114,198,262,266] and accounts.told.has(i-1):
		return ["Слова остались между нами. У ворот никто меня не окликнул.","У дозорного на столе копия показаний. На ней ещё не высохли чернила."][accounts.told[i-1]]
	if i==23 and field.choice.has(22):
		return "У третьего кресла Гумунгус. Ждёт, когда Лаит позовёт его к столу." if field.choice[22]==0 else "На месте Кирилла лежит свёрток с разобранным свистком."
	if i==22 and fittings.archive.has(42):return fittings.echo(self)
	if i==6 and field.choice.has(5):
		return "На сгибе плаща видна восковая ладонь." if field.choice[5]==0 else "Узор на подкладке повторяет тайный знак Гильдии."
	if i==7 and field.choice.has(6):
		return "Ученик ведёт к откосу в новом капюшоне." if field.choice[6]==0 else "Письмо Миры спрятано во внутреннем шве."
	if i==9 and field.choice.has(8):
		return "На кружке вырезано имя с ошейника Тузика." if field.choice[8]==0 else "Такая же петля была на ошейнике Тузика."
	if i==10 and field.choice.has(9):
		return "Дочь ученика вырезала на рукояти маленькую лапу." if field.choice[9]==0 else "На колесе телеги виден след второго клейма."
	if i==18 and field.choice.has(17):
		return "За левой решёткой звенят ключи Клопа." if field.choice[17]==0 else "На воске, что оставил Клоп, две тонкие губы."
	if i==17 and field.choice.has(16):
		return "У арки ждут три семьи с одеялами." if field.choice[16]==0 else "Клоп знает, кого поведут первым."
	if i==16 and field.choice.has(15):
		return "На защёлке Таали царапина от ногтя." if field.choice[15]==0 else "Лаит тихо свистит в прорезь на оправе."
	if i==15 and field.choice.has(14):
		return "Гумунгус греет лапой оправу." if field.choice[14]==0 else "У оправы лежит лук, брошенный ловчим."
	if i==14 and field.choice.has(13):
		return "С другого берега Кирилл подаёт знак жердью." if field.choice[13]==0 else "На седле остался красный лоскут попоны."
	if i==13 and field.choice.has(12):
		return "У ручья целый лук держит молодой следопыт." if traces.get(12)==0 else "В смоле застыл знак загонщика у ручья."
	if i==12 and field.choice.has(11):
		return "Таали узнаёт плетение мастера на его хлебной сумке." if field.choice[11]==0 else "Номер на ловушке совпадает с записью надсмотрщика."
	if used_paths.has(i):return "«"+memory_of(i)+"»  ·  "+path(i)[1]
	if i==212 and "trail" in g and g.trail!=null:
		if g.trail.ending()>=0:return "У завала Тень тоже ждала моего ответа. Восьмой удар. Теперь я знаю, кто стучал."
		match g.trail.choice(0):
			0:return "Точно так отзывался рельс у кузнеца. Поднесу к стеклу обломок железа."
			1:return "Восемь. Гнол из шахты учил меня отвечать через трубы."
	if not BOOK.ECHO.has(i):return ""
	var pair:Array=BOOK.ECHO[i]
	return pair[1+answers[pair[0]]]

func votes(side:int)->int:
	return answers.count(side)+traces.values().count(side)

func score()->String:
	return "Забота  %d     ·     Дозор  %d"%[votes(0),votes(1)]

func ending()->String:
	var diff:=votes(0)-votes(1)
	if diff>2:return "Хранитель имён"
	if diff< -2:return "Картограф миров"
	return "Проводник между мирами"

func epilogue()->String:
	var line:String=g.build.hero_name+", "
	match ending():
		"Хранитель имён":line+="в списках Миры не осталось пустых строк. Теперь каждое утро у твоей двери ждут те, кто ищет родных."
		"Картограф миров":line+="твою карту вывесили в каждом порту. С неё уже срисовывают первые маршруты через Древо."
		_:line+="на твоей карте рядом с переходами стоят имена. На другом берегу каждого путника встретит проводник."
	if bond()==0:line+=" Мира повязывает тебе на запястье синий шнурок."
	else:line+=" Ветераны поднимают твоё знамя над Южным замком."
	if traces.has(0) and traces.has(TOTAL-1):
		line+=" У окна мать Миры отбивает старый пароль." if traces[TOTAL-1]==0 else " На дороге путников встречает стук первого жетона."
	if answers.back()==0:return line+" Сквозь стекло слышны голоса родных."
	return line+" В Ясном городе открывается первая общая станция связи."

# No fabricated deeds on imported saves. Main vows always exist after 270.
func last_letter()->String:
	var line:=""
	match postscript:
		1:
			line="Синий шнур, который ты искал, завязан на нашем почтовом ящике. Мама сама научила меня этому узлу." if answers[0]==0 else "На старой копии журнала проступило твоё имя. Пишу его на первом мешке с почтой."
			line+=" В убежище уже некуда складывать посылки. Приноси ещё." if bond()==0 else " Ветераны залатали крышу поста. Отсюда видно обе дороги."
			if used_paths.has(29):line+=" Привет тебе от гонца с арены."
		2:
			line="Твой часовой снова дежурит на стене. Когда ему скучно, он выстукивает по камню имена своих." if answers[140]==0 else "Мы научились плести узел прядильщика. Теперь даже дети откроют лаз изнутри."
			if deeds.has(155):line+=" На площади раскупают медные кольца. Ловчих с тех пор не видели." if deeds[155]==0 else " Телеги с клетками по сей день ищут брод."
			line+=" Видели бы вы Саблезуба. Отрастил живот и спит у воды." if used_paths.has(155) else ""
		3:
			line="Это я, та самая девочка с листком. Узнаешь адрес? Внизу, где жила Мира, я открыла почту." if answers[200]==0 else "Из амбара мы вышли втроём. Вчера по голосу нашли четвёртого. Он попросил написать тебе."
			if deeds.has(212):line+=" Тень научилась отвечать на стук. Иногда мы с ней меняемся местами." if deeds[212]==0 else " Тень пришла сама. Теперь может идти туда, куда выберет."
			line+=" У окна ждут твои родные. Им первым я прочту твои письма." if answers[269]==0 else " Теперь твои письма читают на каждой станции."
	return line

func reward(i:int,choice:int)->String:
	var items:=[]
	if choice==0:items.append("2 льна")
	elif choice==1:items.append("1 кристалл")
	elif i%BOOK.STEPS==BOOK.STEPS-1:items.append("1 эссенция")
	if traces.has(i):items.append("1 древесина" if traces[i]==0 else "1 руда")
	return "   +".join(items)

func xp(i:int)->int:
	return 24+book(i)*5+2*(i%BOOK.STEPS)

func silver(i:int)->int:
	return 9+book(i)*2+floori((i%BOOK.STEPS)*.6)

func _clear_tip():
	message=""
	suggested=-1

func _prepare():
	field.reset()
	_reset_paths()
	_reset_trace()
	count=0
	scout=0
	state=0 if finished() else trials.initial(encounter())
	_clear_tip()

func _show_page():
	if receipt or not finished():
		active=true
		view="chapter"
		g.save_game()
		_locate()
	else:view="ending"

func _shelf():
	view="shelf"
	selected=book(current())

func open():
	return_page=g.page if g.page!="saga" else ""
	if active:
		view="chapter"
		_locate()
	elif finished() and not receipt:view="ending"
	else:_shelf()
	g.panel("saga")

func back():
	match view:
		"diary":view="shelf"
		"confirm":view="ending"
		"chapter","ending":_shelf()
		_:g.panel(return_page)

func arrive(kind:String,region:int,extra:String):
	if kind=="gather" and region==0 and witness.Net266.live(self):witness.Net266.harvest(self,extra)
	if kind=="gather" and region==34 and witness.Map256.live(self):witness.Map256.harvest(self,extra)
	if witness.key(self) in [witness.Pier204.KEY,witness.Evac238.KEY,witness.Wall254.KEY] and kind=="siege":signal_event(kind,region,extra)
	elif region==0 and kind=="chest" and witness.Nut267.live(self):signal_event(kind,region,extra)
	elif region==8 and kind=="chest" and witness.Ticket219.live(self):signal_event(kind,region,extra)
	elif region==12 and kind=="secret" and witness.Power229.live(self):signal_event(kind,region,extra)
	elif region==12 and kind=="chest" and witness.Sign230.live(self):signal_event(kind,region,extra)
	elif region==12 and kind=="secret" and witness.Vein227.live(self):signal_event(kind,region,extra)
	elif region==12 and kind=="chest" and witness.Tribute228.live(self):signal_event(kind,region,extra)
	elif region==35 and kind=="chest" and witness.Ruby246.live(self):signal_event(kind,region,extra)
	elif region==34 and kind=="chest" and witness.Cage240.live(self):signal_event(kind,region,extra)
	elif region==34 and kind=="chest" and witness.Spark252.live(self):signal_event(kind,region,extra)
	elif region==34 and kind=="chest" and witness.Braces255.live(self):signal_event(kind,region,extra)
	elif region==34 and kind=="chest" and witness.Reserve237.live(self):signal_event(kind,region,extra)
	elif region==34 and kind=="chest" and witness.Deal224.live(self):signal_event(kind,region,extra)
	elif region==35 and kind=="secret" and (witness.Hunters248.live(self) or witness.Fairy249.live(self)):signal_event(kind,region,extra)
	elif region==0 and kind=="secret" and (witness.Coin259.live(self) or witness.Gear264.live(self) or witness.Net266.live(self)):signal_event(kind,region,extra)
	elif region==34 and kind=="secret" and witness.Pendulum253.live(self):signal_event(kind,region,extra)
	elif region==34 and kind=="secret" and witness.Shad243.live(self):signal_event(kind,region,extra)
	elif region==34 and kind=="secret" and witness.Last239.live(self):signal_event(kind,region,extra)
	elif region==34 and kind=="secret" and witness.Hour233.live(self):signal_event(kind,region,extra)
	elif region==34 and kind=="secret" and witness.Door222.live(self):signal_event(kind,region,extra)
	elif region==8 and kind=="secret" and witness.Pick216.live(self):signal_event(kind,region,extra)
	elif region==16 and kind in ["secret","chest"] and (witness.Vessel214.live(self) or witness.Eyes215.live(self)):signal_event(kind,region,extra)
	elif region==30 and kind in ["secret","chest"] and (witness.Soul206.live(self) or witness.Ember208.live(self)):signal_event(kind,region,extra)
	if witness.EVAC_ROOMS.has(witness.key(self)) or witness.NORTH_ROOMS.has(witness.key(self)):return
	if witness.STATUE_ROOMS.has(witness.key(self)) and kind in ["city","room","meet","secret","landmark","kill"]:return
	if witness.key(self) in [744,745,748,749,752,753] and kind in ["room","chest","secret","meet","gather"]:return
	if current() in [180,181,182,183,184,185] and kind in ["room","chest","meet","landmark"]:return
	if kind in ["room","city","gather","landmark"] and (witness.Nata177.live(self) or witness.Ray178.live(self) or witness.Call179.live(self)):return
	if kind in ["landmark","meet","chest","kill","gather"] and (witness.Star174.live(self) or witness.Crew175.live(self) or witness.Sand176.live(self)):return
	if kind in ["room","meet","dungeon","chest","secret"] and (witness.Dispatch171.live(self) or witness.Cloak172.live(self) or witness.Rescue173.live(self)):return
	if kind=="landmark" and witness.Strand170.live(self):return
	if kind=="gather" and witness.Tide170.live(self):return
	if kind=="room" and witness.Kitchen168.live(self):return
	if kind=="kill" and witness.Flood169.live(self):return
	if kind=="secret" and witness.Bell169.live(self):return
	if kind in ["chest","secret"] and witness.Shoring167.live(self):return
	if kind=="room" and (witness.Ward164.live(self) or witness.Hearth165.live(self)):return
	if kind=="secret" and witness.Leash.live(self):return
	if kind=="room" and witness.Glass163.live(self):return
	if kind=="dungeon" and witness.Pin.live(self):return
	if kind=="chest" and witness.Acid.live(self):return
	if kind=="city" and witness.Cradle160.live(self):return
	if kind=="secret" and witness.Winch.live(self):return
	if kind=="gather" and witness.Foam.live(self):return
	if kind=="secret" and witness.Sluice.live(self):return
	if kind=="room" and witness.Smith.live(self):return
	if kind=="room" and witness.Trade.live(self):return
	if kind=="chest" and witness.Manifest.live(self):return
	if kind=="dungeon" and (witness.Sediment.live(self) or witness.Scent.live(self) or witness.Lower.live(self) or witness.Flash.live(self) or witness.Chrono.live(self)):return
	if kind=="city" and witness.Pillar.live(self):return
	if kind=="chest" and witness.Lock148.live(self):return
	if kind=="gather" and witness.Trail154.live(self):return
	if kind=="gather" and witness.Sprout.live(self):return
	if kind=="kill" and witness.Tackle.tracing(self):return
	if kind=="gather" and witness.Slope.tracing(self):return
	if kind=="kill" and witness.Snare.live(self):return
	if kind=="kill" and witness.Loom.live(self):return
	if kind=="kill" and witness.Quiver.live(self):return
	if kind=="gather" and (witness.Mirror75.ash(self) or witness.Stamp90.live(self) or witness.Courier98.tracing(self) or witness.Span99.live(self) or witness.Vein128.live(self) or witness.Bear129.bees(self)):return
	if kind=="kill" and (fittings.Exit117.live(self) or fittings.Nerve106.live(self) or fittings.Spiral104.live(self) or witness.Bell88.hunt(self) or fittings.Orcus95.live(self) or witness.Wedge96.tracing(self) or plaza.Formation81.tracing(self)):return
	if kind=="meet" and (plaza.Clay86.tracing(self) or accounts.live(self) or (witness.Pledge100.live(self) and promise(100)==0)):return
	if kind=="landmark" and witness.Copper.live(self):return
	if kind=="landmark" and plaza.live(self):return
	if kind in ["chest","secret"] and fittings.enabled(self):return
	if kind in ["room","city","dungeon"] and witness.venue(self)!="":
		if witness.applies(self,g.locals):witness.install(g.locals)
		return
	signal_event(kind,region,extra)

func _locate():
	if current()==23 and g.locals.active:field.chair.install(g.locals)
	if current()==25 and g.locals.active:field.lilim.install(g.locals)
	if current()==28 and g.locals.active:field.ribbon.install(g.locals)
	if current()==30 and g.locals.active:field.cats.install(g.locals)
	if current() in [33,34] and g.locals.active:field.drop.install(g.locals)
	if current()==47 and g.locals.active:field.promise47.install(g.locals)
	if current() in [42,43] and g.locals.active:field.claw.install(g.locals)
	if current()==36 and g.locals.active:field.wardrobe.install(g.locals)
	if current() in [24,37,44,45,48,51,64] and field.step>0 and g.wild.active:g.wild.refresh()
	if current()==46 and g.locals.active:field.lun.install(g.locals)
	if current() in [49,50] and g.locals.active:field.makaria.install(g.locals)
	if current()==54 and g.locals.active:field.lena.install(g.locals)
	if current()==59 and g.locals.active:field.loom.install(g.locals)
	if current()==55 and g.locals.active:field.heart.install(g.locals)
	if current()==61 and g.locals.active:field.needle.install(g.locals)
	if current()==65 and g.locals.active:field.sap.install(g.locals)
	if current()==62 and g.locals.active:field.blade.install(g.locals)
	if current()==56 and g.locals.active:field.wing.install(g.locals)
	if current()==57 and g.locals.active:field.doc.install(g.locals)
	if current()==60 and g.locals.active:field.silk.install(g.locals)
	if current()==63 and g.locals.active:field.satchel.install(g.locals)
	if current()==66 and g.locals.active:field.agate.install(g.locals)
	if current()==31 and g.locals.active:field.dome.install(g.locals)
	if g.locals.active:plaza.decorate(g.locals)
	if current()>=21 and g.locals.active:fittings.install(g.locals)
	if current()>=17 and g.locals.active:
		witness.install(g.locals)
		witness.Clutch78.install(g.locals)
		witness.Ring118.install(g.locals)
		witness.Bear129.install(g.locals)
		witness.Glass119.install(g.locals)
		witness.Echo130.install(g.locals)
		witness.Jade.install(g.locals)
		witness.Lock148.install(g.locals)
		witness.Pillar.install(g.locals)
		witness.Reserve.install(g.locals)
		witness.Chrono.install(g.locals)
		witness.Sediment.install(g.locals)
		witness.Winch.install(g.locals)
		witness.Cradle160.install(g.locals)
		witness.Smith.install(g.locals)
		witness.Trade.install(g.locals)
		witness.Sluice.install(g.locals)
		witness.Dispatch171.install(g.locals)
		witness.Cloak172.install(g.locals)
		witness.Rescue173.install(g.locals)
		witness.Star174.install(g.locals)
		witness.Crew175.install(g.locals)
		witness.Nata177.install(g.locals)
		witness.Ray178.install(g.locals)
		witness.Call179.install(g.locals)
		if g.locals.region in [0,8,12,16,18,19,34]:
			for job in witness.EIGHT_JOBS:job.install(g.locals)
		if g.locals.region==30:
			for job in witness.CITADEL_JOBS:job.install(g.locals)
		if g.locals.region==7:
			for job in witness.FRONTIER_JOBS:job.install(g.locals)
		if g.locals.region==17:
			for job in witness.VALLEY_JOBS:job.install(g.locals)
		if g.locals.region==35:
			for job in witness.STATUE_JOBS:job.install(g.locals)
		if g.locals.region==25:
			for job in witness.FROST_JOBS:job.install(g.locals)
		if g.locals.region==31:
			for job in witness.SOUTH_JOBS:job.install(g.locals)
		witness.Frame180.install(g.locals)
		witness.Durin181.install(g.locals)
		witness.Debt182.install(g.locals)
		witness.Strand170.install(g.locals)
		witness.Kitchen168.install(g.locals)
		witness.Bell169.install(g.locals)
		witness.Shoring167.install(g.locals)
		witness.Ward164.install(g.locals)
		witness.Hearth165.install(g.locals)
		witness.Choir166.install(g.locals)
		witness.Leash.install(g.locals)
		witness.Glass163.install(g.locals)
		# Remove inactive tools before allocating the other set of anchors.
		if tracing:witness.Pin.install(g.locals)
		witness.Acid.install(g.locals)
		if not tracing:witness.Pin.install(g.locals)
		witness.Manifest.install(g.locals)
		witness.Scent.install(g.locals)
		witness.Paw.install(g.locals)
		witness.Lower.install(g.locals)
		witness.Copper.install(g.locals)
		witness.Ring.install(g.locals)
		witness.Flash.install(g.locals)
		witness.Relief.install(g.locals)
		witness.Order133.decorate(g.locals)
	if current()==22 and field.playing(self):field.older.install(g.locals)
	if not active or receipt or finished() or ready() or not g.locals.active:return
	var kind:String=g.locals.kind
	if current()==0 and kind=="house" and g.locals.region==0 and not g.locals.sites.has(token.SITE):token.install(g.locals)
	if current()==18 and field.playing(self) and kind=="dungeon":
		if not g.locals.sites.has(field.Ruata.DROW) or (not field.ruata.ring and g.locals.done("chest") and not g.locals.sites.has(field.Ruata.FLOOR)):field.ruata.install(g.locals)
	if current()==14 and field.playing(self):field.roar.install(g.locals)
	if current()==15 and field.playing(self) and kind=="forge" and not g.locals.sites.has(field.Clasp.SEAM):field.clasp.install(g.locals)
	if current()==16 and field.playing(self) and kind=="dungeon" and not g.locals.sites.has(field.Cup.CELL):field.cup.install(g.locals)
	if kind=="city":
		g.locals.refresh_speaker()
		arrive("city",g.locals.region,"")
	elif kind=="dungeon":arrive("dungeon",g.locals.region,str(g.locals.level))
	else:arrive("room",g.locals.region,kind)

func _expedition_credit()->bool:
	if current() not in [WINGS,RIFT] or not "expedition" in g or g.expedition==null:return false
	if current()==WINGS:return g.expedition.rescued
	return g.expedition.beacon or g.expedition.cache

func signal_event(kind:String,region:int,extra:String):
	var statue_key:int=witness.key(self)
	if witness.EVAC_ROOMS.has(statue_key) and not witness.history.has(statue_key):
		if statue_key==witness.Wall254.KEY and kind=="siege" and region==34 and extra=="defend" and g.locals.active and witness.Wall254.live(self) and g.siege.active and g.siege.won and g.siege.defending and g.siege.region==34:
			witness.Wall254.victory(self)
		if statue_key==witness.Evac238.KEY and kind=="siege" and region==34 and extra=="defend" and g.locals.active and witness.Evac238.live(self) and g.siege.active and g.siege.won and g.siege.defending and g.siege.region==34:
			witness.Evac238.victory(self)
		if region==35 and kind=="secret" and witness.Hunters248.live(self) and g.locals.active:witness.Hunters248.install(g.locals)
		if region==35 and kind=="secret" and witness.Fairy249.live(self) and g.locals.active:witness.Fairy249.install(g.locals)
		if region==0 and kind=="secret" and witness.Coin259.live(self) and g.locals.active:witness.Coin259.install(g.locals)
		if region==0 and kind=="secret" and witness.Gear264.live(self) and g.locals.active:witness.Gear264.install(g.locals)
		if region==0 and kind=="secret" and witness.Net266.live(self) and g.locals.active:witness.Net266.install(g.locals)
		if region==0 and kind=="chest" and witness.Nut267.live(self) and g.locals.active:witness.Nut267.install(g.locals)
		if region==34 and kind=="secret" and witness.Pendulum253.live(self) and g.locals.active:witness.Pendulum253.install(g.locals)
		if region==34 and kind=="secret" and witness.Shad243.live(self) and g.locals.active:witness.Shad243.install(g.locals)
		if region==34 and kind=="secret" and witness.Last239.live(self) and g.locals.active:witness.Last239.install(g.locals)
		if statue_key==witness.Pier204.KEY and kind=="siege" and region==7 and extra=="defend" and g.locals.active and witness.Pier204.live(self) and g.siege.active:
			witness.Pier204.victory(self)
		if region==8 and kind=="chest" and witness.Ticket219.live(self) and g.locals.active:witness.Ticket219.install(g.locals)
		if region==12 and kind=="secret" and witness.Power229.live(self) and g.locals.active:witness.Power229.install(g.locals)
		if region==12 and kind=="chest" and witness.Sign230.live(self) and g.locals.active:witness.Sign230.install(g.locals)
		if region==12 and kind=="secret" and witness.Vein227.live(self) and g.locals.active:witness.Vein227.install(g.locals)
		if region==12 and kind=="chest" and witness.Tribute228.live(self) and g.locals.active:witness.Tribute228.install(g.locals)
		if region==35 and kind=="chest" and witness.Ruby246.live(self) and g.locals.active:witness.Ruby246.install(g.locals)
		if region==34 and kind=="chest" and witness.Cage240.live(self) and g.locals.active:witness.Cage240.install(g.locals)
		if region==34 and kind=="chest" and witness.Spark252.live(self) and g.locals.active:witness.Spark252.install(g.locals)
		if region==34 and kind=="chest" and witness.Braces255.live(self) and g.locals.active:witness.Braces255.install(g.locals)
		if region==34 and kind=="chest" and witness.Reserve237.live(self) and g.locals.active:witness.Reserve237.install(g.locals)
		if region==34 and kind=="chest" and witness.Deal224.live(self) and g.locals.active:witness.Deal224.install(g.locals)
		if region==34 and kind=="secret" and witness.Hour233.live(self) and g.locals.active:witness.Hour233.install(g.locals)
		if region==34 and kind=="secret" and witness.Door222.live(self) and g.locals.active:witness.Door222.install(g.locals)
		if region==8 and kind=="secret" and witness.Pick216.live(self) and g.locals.active:witness.Pick216.install(g.locals)
		if region==16 and kind=="chest" and witness.Vessel214.live(self) and g.locals.active:witness.Vessel214.install(g.locals)
		if region==16 and kind=="secret" and witness.Eyes215.live(self) and g.locals.active:witness.Eyes215.install(g.locals)
		if region==30 and kind=="chest" and witness.Ember208.live(self) and g.locals.active:witness.Ember208.install(g.locals)
		if region==30 and kind in ["chest","secret"] and witness.Soul206.live(self) and g.locals.active:witness.Soul206.install(g.locals)
		if statue_key==witness.Wing201.TRACE and kind=="chest" and region==7 and g.locals.active:witness.Wing201.install(g.locals)
		return
	if witness.NORTH_ROOMS.has(statue_key) and not witness.history.has(statue_key):
		if region==25 and kind=="secret" and witness.Crystal194.live(self) and g.locals.active:witness.Crystal194.install(g.locals)
		if region==25 and kind=="secret" and witness.Order198.live(self) and g.locals.active:witness.Order198.install(g.locals)
		return
	if witness.STATUE_ROOMS.has(statue_key) and not witness.history.has(statue_key):
		if region==35 and g.locals.active:
			if kind=="siege" and extra=="attack" and statue_key==witness.Chain189.KEY and witness.Chain189.live(self) and g.siege.active:
				witness.Chain189.victory(self)
			if kind=="secret" and statue_key==witness.Chain189.TRACE:witness.Chain189.install(g.locals)
		return
	if witness.key(self) in [744,745,748,749,752,753] and not witness.history.has(witness.key(self)):
		if region==25 and kind in ["chest","secret"] and witness.Hound187.live(self) and g.locals.active:witness.Hound187.install(g.locals)
		return
	if current() in [180,181,182,183,184,185] and kind in ["room","chest","meet","landmark"] and not witness.history.has(witness.key(self)):
		if region==31 and kind=="chest" and witness.Pass184.live(self) and g.locals.active:witness.Pass184.install(g.locals)
		if region==22 and kind=="chest" and witness.Frame180.live(self) and g.locals.active:witness.Frame180.install(g.locals)
		return
	if kind in ["room","city","gather","landmark"] and witness.key(self) in [708,709,712,713,716,717] and not witness.history.has(witness.key(self)):return
	if kind in ["landmark","meet","chest","kill","gather"] and witness.key(self) in [696,697,700,701,704,705] and not witness.history.has(witness.key(self)):
		if region==21 and kind=="chest" and witness.Crew175.live(self):witness.Crew175.install(g.locals)
		return
	if kind in ["room","meet","dungeon","chest","secret"] and witness.key(self) in [684,685,688,689,692,693] and not witness.history.has(witness.key(self)):
		if region==21 and kind=="chest" and witness.Cloak172.live(self):witness.Cloak172.install(g.locals)
		if region==21 and kind=="secret" and witness.Rescue173.live(self):witness.Rescue173.install(g.locals)
		return
	if kind in ["gather","landmark"] and witness.key(self) in [680,681] and not witness.history.has(witness.key(self)):return
	if kind in ["room","kill","secret"] and witness.key(self) in [672,673,676,677] and not witness.history.has(witness.key(self)):
		if kind=="secret" and region==7 and witness.Bell169.live(self):witness.Bell169.install(g.locals)
		return
	if kind in ["chest","secret"] and witness.key(self) in [668,669] and not witness.history.has(witness.key(self)):
		if region==16 and witness.Shoring167.live(self):witness.Shoring167.install(g.locals)
		return
	if kind in ["landmark","meet","room"] and witness.key(self) in [656,657,660,661,664,665] and not witness.history.has(witness.key(self)):return
	if kind=="secret" and witness.key(self)==witness.Leash.KEY and not witness.history.has(witness.Leash.KEY):return
	if kind=="room" and witness.key(self)==witness.Glass163.KEY and not witness.history.has(witness.Glass163.KEY):return
	if kind=="boss" and region==10 and extra=="dungeon" and witness.Leash.live(self) and witness.Leash.in_room(g.locals) and not main_count:
		main_count=1
		witness.Leash.install(g.locals)
		g.save_game()
		return
	if kind=="dungeon" and witness.key(self)==witness.Pin.KEY and not witness.history.has(witness.Pin.KEY):return
	if kind=="chest" and witness.key(self)==witness.Acid.KEY and not witness.history.has(witness.Acid.KEY):return
	if kind=="secret" and witness.key(self)==witness.Winch.KEY and not witness.history.has(witness.Winch.KEY):return
	if kind=="city" and witness.key(self)==witness.Cradle160.KEY and not witness.history.has(witness.Cradle160.KEY):return
	if kind=="meet" and witness.key(self)==witness.Twin.KEY and not witness.history.has(witness.Twin.KEY):return
	if kind=="meet" and witness.key(self)==witness.Paw.KEY and not witness.history.has(witness.Paw.KEY):return
	if kind=="dungeon" and witness.key(self)==witness.Sediment.KEY and not witness.history.has(witness.Sediment.KEY):return
	if kind=="dungeon" and witness.key(self)==witness.Scent.KEY and not witness.history.has(witness.Scent.KEY):return
	if kind=="dungeon" and witness.key(self)==witness.Lower.KEY and not witness.history.has(witness.Lower.KEY):return
	if kind=="secret" and witness.key(self)==witness.Sluice.KEY and not witness.history.has(witness.Sluice.KEY):return
	if kind=="gather" and witness.key(self)==witness.Foam.KEY and not witness.history.has(witness.Foam.KEY):return
	if kind=="chest" and witness.key(self)==witness.Manifest.KEY and not witness.history.has(witness.Manifest.KEY):return
	if kind=="room" and witness.key(self)==witness.Smith.KEY and not witness.history.has(witness.Smith.KEY):return
	if kind=="room" and witness.key(self)==witness.Trade.KEY and not witness.history.has(witness.Trade.KEY):return
	if kind=="landmark" and witness.key(self)==witness.Copper.KEY and not witness.history.has(witness.Copper.KEY):return
	if kind=="landmark" and witness.key(self)==witness.Ring.KEY and not witness.history.has(witness.Ring.KEY):return
	if kind=="siege" and witness.key(self)==witness.Relief.KEY and not witness.history.has(witness.Relief.KEY):return
	if kind=="dungeon" and witness.key(self)==witness.Flash.KEY and not witness.history.has(witness.Flash.KEY):return
	if kind=="dungeon" and witness.key(self)==witness.Chrono.KEY and not witness.history.has(witness.Chrono.KEY):return
	if kind=="landmark" and witness.key(self)==witness.Yesterday.KEY and not witness.history.has(witness.Yesterday.KEY):return
	if kind=="city" and witness.key(self)==witness.Pillar.KEY and not witness.history.has(witness.Pillar.KEY):return
	if kind=="secret" and witness.key(self)==witness.Pillar.TRACE and not witness.history.has(witness.Pillar.TRACE):return
	if kind=="gather" and witness.Trail154.live(self) and not witness.history.has(witness.Trail154.KEY):return
	if kind=="gather" and witness.Sprout.live(self) and not witness.history.has(witness.Sprout.KEY):return
	if kind=="kill" and witness.Tackle.tracing(self) and not witness.history.has(witness.Tackle.KEY):return
	if kind=="gather" and witness.Slope.tracing(self) and not witness.history.has(witness.Slope.KEY):return
	if kind=="kill" and witness.Snare.live(self) and not witness.history.has(witness.Snare.KEY):return
	if kind=="kill" and witness.Loom.live(self) and not witness.history.has(witness.Loom.KEY):return
	if kind=="dungeon" and witness.Jade.live(self) and not witness.history.has(witness.Jade.RECORD):return
	if kind=="boss" and witness.Reserve.live(self) and not witness.history.has(witness.Reserve.RECORD):return
	if kind=="room" and witness.Price.live(self) and not witness.Price.signed(self):return
	if kind=="chest" and witness.key(self)==witness.Jade.TRACE and not witness.history.has(witness.Jade.TRACE):return
	if kind=="secret" and witness.key(self)==witness.Nest.CORE and not witness.history.has(witness.Nest.CORE):return
	if kind=="room" and witness.key(self)==witness.Nest.RIM and not witness.history.has(witness.Nest.RIM):return
	if kind=="secret" and current()==140 and tracing and not witness.history.has(witness.Loom.TRACE):return
	if kind=="kill" and witness.Quiver.live(self) and not witness.history.has(witness.Quiver.RECORD):return
	if kind=="chest" and current()==137 and tracing and not witness.history.has(witness.Quiver.TRACE):return
	# A pack already challenged keeps its identity even with the book shelved.
	if current()==24 and field.step>0 and kind=="kill" and region==8:field.pack.killed(self)
	if field.playing(self):
		if current()==49 and region==18 and kind=="meet" and extra==speaker():field.makaria.heard(self)
		if current()==54 and region==17 and kind=="meet" and extra==speaker():field.lena.heard(self)
		if current()==55 and region==19 and kind=="secret":field.heart.install(g.locals)
		if current()==56 and region==19 and kind=="siege" and extra=="defend":field.wing.victory(self)
		if current()==22 and kind=="room" and region==0 and extra=="market":field.older.weighed(self)
		if current()==25 and kind=="boss" and region==0 and extra=="dungeon":field.lilim.install(g.locals)
		if current() in [42,43] and region==6 and kind in ["boss","secret"]:field.claw.install(g.locals)
		if current()==34 and kind=="siege" and region==28 and extra=="attack":field.drop.victory(self)
		if current()==33 and kind=="secret" and region==28:field.drop.install(g.locals)
		if current()==17 and kind=="siege" and region==1 and extra=="attack":field.watch.victory(self)
		if current()==18 and kind=="chest" and region==1 and extra=="chest":field.ruata.chest(self)
		if current()==15 and kind=="gather" and region==4:field.clasp.harvest(self,extra)
		if current()==65 and kind=="gather" and region==29:field.sap.harvest(self,extra)
		if current()==51 and kind=="gather" and region==12:field.assay.harvest(self,extra)
		if current()==14 and kind=="secret" and region==4:field.roar.install(g.locals)
		if current()==13 and kind=="kill" and region==4:field.beaters.killed(self)
		if current()==8 and kind=="kill" and region==1:field.tuzik.killed(self)
		if current()==12 and kind=="chest" and extra=="chest" and region==4:field.taali.chest(self)
		return
	if not active or receipt or finished():return
	if kind=="expedition":
		if decision<0 and ((current()==WINGS and extra=="dragon") or (current()==RIFT and extra in ["beacon","cache"])):
			trace_count=trace_needed()
			g.save_game()
			g.note("Книги   ·   Новый след",3.)
		return
	if ready():return
	if goal()[0]!=kind or goal()[1]!=region:return
	if kind=="dungeon" and witness.Order133.live(self) and not witness.history.has(witness.Order133.RECORD):return
	if kind=="dungeon" and witness.Echo130.live(self) and not witness.history.has(witness.Echo130.RECORD):return
	if kind=="dungeon" and witness.Glass119.live(self) and not witness.history.has(witness.Glass119.RECORD):return
	if kind=="landmark" and witness.Palms80.tracing(self):
		if region!=witness.Palms80.REGION or witness.Palms80.tools(self)!=7 or extra!="marble80_cool":return
		witness.progress.erase(witness.Palms80.TRACE)
	if kind=="landmark" and plaza.verse.live(self) and plaza.verse.ending<0:return
	if kind=="landmark" and witness.Edge.live(self) and not witness.history.has(witness.Edge.KEY):return
	if kind=="room" and witness.key(self)==witness.Crutch.KEY and not witness.history.has(witness.Crutch.KEY):return
	if kind=="room" and witness.key(self)==witness.Keyring.KEY and not witness.history.has(witness.Keyring.KEY):return
	if kind=="room" and witness.key(self)==witness.Edge.RACK and not witness.history.has(witness.Edge.RACK):return
	if kind=="room" and witness.key(self) in witness.Hoist.KEYS and not witness.history.has(witness.key(self)):return
	if kind=="room" and witness.key(self) in [witness.Captive.DRIVE,witness.Captive.SHADOW] and not witness.history.has(witness.key(self)):return
	if kind=="room" and witness.key(self)==witness.Ticket.KEY and not witness.history.has(witness.Ticket.KEY):return
	if kind=="chest" and witness.key(self)==witness.Lock148.KEY and not witness.history.has(witness.Lock148.KEY):return
	if kind=="room" and witness.key(self)==witness.Prism.KEY and not witness.history.has(witness.Prism.KEY):return
	if kind=="room" and witness.key(self)==witness.Hearth132.RECORD and not witness.history.has(witness.Hearth132.RECORD):return
	if kind=="room" and witness.key(self)==witness.Dome126.BENCH and witness.progress.get(witness.Dome126.BENCH,0)!=3:return
	if kind=="room" and witness.key(self)==witness.Axle125.LIST and witness.progress.get(witness.Axle125.LIST,0)!=3:return
	if kind=="room" and witness.key(self)==witness.Axle125.FORGE and not witness.history.has(witness.Axle125.FORGE):return
	if kind=="room" and witness.key(self)==witness.Cask123.MARKET and not witness.history.has(witness.Cask123.MARKET):return
	if kind=="room" and witness.key(self)==witness.Ember121.CUP and not witness.history.has(witness.Ember121.CUP):return
	if kind=="room" and witness.key(self)==witness.Clock120.BELL and (int(witness.progress.get(witness.Clock120.BELL,0))&3)!=3:return
	if kind=="room" and witness.key(self)==witness.Clock120.LITTER and not witness.history.has(witness.Clock120.LITTER):return
	if kind=="room" and witness.Mirror109.live(self) and witness.Mirror109.found(self)!=3:return
	if kind=="landmark" and witness.Hearth132.trace(self) and not witness.history.has(witness.Hearth132.COAL):return
	if kind=="landmark" and witness.Shadow127.live(self) and not witness.history.has(witness.Shadow127.KEY):return
	if kind=="landmark" and witness.Breach114.tracing(self) and not witness.history.has(witness.Breach114.ASH):return
	if kind=="landmark" and plaza.Border103.live(self) and plaza.Border103.known(self)!=3:return
	if kind=="landmark" and plaza.Clay86.live(self) and not witness.history.has(plaza.Clay86.KEY):return
	if kind=="landmark" and plaza.Gates102.live(self) and not witness.history.has(plaza.Gates102.KEY):return
	if witness.Bagh77.surveying(self) and not witness.history.has(witness.Bagh77.KEY):return
	if kind=="kill" and fittings.Exit117.live(self) and extra!=fittings.Exit117.TITLES[fittings.Exit117.side(self)]:return
	if kind=="kill" and fittings.Nerve106.live(self) and extra!=fittings.Nerve106.TITLES[fittings.Nerve106.hand(self)]:return
	if kind=="kill" and fittings.Spiral104.live(self) and extra!=fittings.Spiral104.TITLES[fittings.Spiral104.side(self)]:return
	if kind=="kill" and plaza.Formation81.tracing(self) and extra not in plaza.Formation81.POSTS:return
	if kind=="kill" and (plaza.Arena71.applies(self) or (witness.Wedge96.tracing(self) and extra not in witness.Wedge96.STANDARDS)):return
	if kind=="gather" and witness.Well84.live(self) and not witness.history.has(witness.Well84.KEY):return
	if kind in ["dungeon","boss","secret","chest"]:
		if g.locals.vault or g.locals.annex:return
		if kind!="boss" and g.locals.level!=0 and not (kind=="secret" and witness.key(self)==witness.Leash.KEY and witness.Leash.in_room(g.locals)):return
	if kind=="gather" and witness.Bear129.bees(self) and extra not in witness.Bear129.HIVES:return
	if kind=="gather" and witness.Vein128.live(self) and extra not in witness.Vein128.SITES:return
	if kind=="gather" and witness.Span99.live(self) and (witness.Span99.mask(self)!=3 or extra not in witness.Span99.SITES):return
	if kind=="gather" and witness.Courier98.tracing(self):
		var delivery:int=witness.Courier98.result(self)
		if extra not in witness.Courier98.SITES:return
		if trace_count==0 and witness.Courier98.mask(self)!=(1<<witness.Courier98.SITES.find(extra)):return
		if trace_count==1 and (delivery<0 or extra!=witness.Courier98.SITES[delivery]):return
	if kind=="gather" and witness.Rain85.tracing(self) and extra not in witness.Rain85.MAT_SITES:return
	if kind=="gather" and witness.Mirror75.ash(self) and extra not in witness.Mirror75.SAMPLES:return
	if kind=="gather" and witness.Stamp90.live(self) and (witness.Stamp90.result(self)<0 or extra!=witness.Stamp90.SITES[witness.Stamp90.result(self)]):return
	if detail()!="" and detail()!=extra:return
	if kind=="meet" and extra!=speaker():return
	if kind=="meet" and plaza.Clay86.tracing(self) and not plaza.Clay86.trace_ready(self):return
	if kind=="boss" and extra!="dungeon":return
	if kind=="boss" and witness.Bear129.live(self) and not witness.history.has(witness.Bear129.LOG):
		witness.progress[witness.Bear129.LOG]=maxi(1,witness.progress.get(witness.Bear129.LOG,0))
		g.save_game()
		return
	if kind=="boss" and witness.Ring118.live(self) and not witness.history.has(witness.Ring118.RECORD):
		witness.progress[witness.Ring118.RECORD]=maxi(1,witness.progress.get(witness.Ring118.RECORD,0))
		g.save_game()
		return
	if kind=="boss" and current()==78 and not oath and not tracing and not witness.history.has(witness.Clutch78.KEY):
		witness.progress[witness.Clutch78.KEY]=1
		g.save_game()
		return
	if not tracing and scout==1:
		scout=2
		state=trials.initial(encounter())
	else:count+=1
	if current()==75 and not tracing and ready() and witness.history.has(witness.Mirror75.KEY):
		_complete()
		return
	if current()==74 and not tracing and ready() and witness.history.has(witness.Lathe74.KEY):
		_complete()
		return
	if current()==52 and not tracing and not oath and ready() and witness.history.has(208):
		_complete()
		return
	if current()==35 and not tracing and not oath and ready() and witness.history.has(140):
		_complete()
		return
	if current()==26 and not tracing and ready() and witness.history.has(104):
		_complete()
		return
	if current()==20 and not tracing and ready() and decision>=0 and witness.history.has(80):_complete()
	g.save_game()
	if g.page!="saga":
		g.note(short_goal(),3.0)

func _complete():
	if current()==witness.Stamp90.ID and not oath and not tracing and witness.Stamp90.result(self)>=0:
		_resolve(witness.Stamp90.result(self))
		return
	if current()==269 and oath and not tracing and witness.history.has(1078):
		_resolve(witness.history[1078][2])
		return
	if current() in [230,231,235,238,240,241,247,252,257,261,265,269] and not tracing and not oath and witness.history.has(4*current()):
		_resolve(witness.history[4*current()][2])
		return
	if current()==223 and not tracing and not oath and witness.history.has(892):
		_resolve(witness.history[892][2])
		return
	if current()==221 and not tracing and not oath and witness.history.has(884):
		_resolve(witness.history[884][2])
		return
	if current()==217 and not tracing and not oath and witness.history.has(868):
		_resolve(witness.history[868][2])
		return
	if current()==210 and not tracing and witness.history.has(842 if oath else 840):
		_resolve(witness.history[842 if oath else 840][2])
		return
	if current()==211 and not tracing and not oath and witness.history.has(844):
		_resolve(witness.history[844][2])
		return
	if current()==207 and not tracing and not oath and witness.history.has(witness.Seraph207.KEY):
		_resolve(witness.history[witness.Seraph207.KEY][2])
		return
	if current()==202 and not tracing and not oath and witness.history.has(witness.Murash202.KEY):
		_resolve(witness.history[witness.Murash202.KEY][2])
		return
	if current()==200 and not tracing and not oath and witness.history.has(witness.Gate200.KEY):
		_resolve(witness.history[witness.Gate200.KEY][2])
		return
	if current()==197 and not tracing and not oath and witness.history.has(witness.Family197.KEY):
		_resolve(witness.history[witness.Family197.KEY][2])
		return
	if current()==193 and not tracing and not oath and witness.history.has(witness.Lait193.KEY):
		_resolve(witness.history[witness.Lait193.KEY][2])
		return
	if current()==188 and not tracing and not oath and witness.history.has(witness.Unicorn188.KEY):
		_resolve(witness.history[witness.Unicorn188.KEY][2])
		return
	if current()==185 and not tracing and not oath and witness.history.has(witness.Refuge185.KEY):
		_resolve(witness.history[witness.Refuge185.KEY][2])
		return
	if current()==181 and not tracing and not oath and witness.history.has(witness.Durin181.KEY):
		_resolve(witness.history[witness.Durin181.KEY][2])
		return
	if current()==179 and not tracing and not oath and witness.history.has(witness.Call179.KEY):
		_resolve(witness.history[witness.Call179.KEY][2])
		return
	if current()==175 and not tracing and not oath and witness.history.has(witness.Crew175.KEY):
		_resolve(witness.history[witness.Crew175.KEY][2])
		return
	if current()==172 and not tracing and not oath and witness.history.has(witness.Cloak172.KEY):
		_resolve(witness.history[witness.Cloak172.KEY][2])
		return
	if current()==168 and not tracing and not oath and witness.history.has(witness.Kitchen168.KEY):
		_resolve(witness.history[witness.Kitchen168.KEY][2])
		return
	if current()==153 and not tracing and not oath and witness.history.has(witness.Paw.KEY):
		_resolve(witness.history[witness.Paw.KEY][2])
		return
	if witness.Chrono.live(self) and witness.history.has(witness.Chrono.KEY):
		_resolve(witness.history[witness.Chrono.KEY][2])
		return
	if DEEDS.has(current()) or mirror_detour():
		passed=true
		state=0
		_clear_tip()
		g.save_game()
	else:_resolve()

func _resolve(choice:=-1):
	var i:=current()
	if i==150 and not oath and choice in [0,1]:
		witness.history[witness.Chrono.KEY]=[20,"dungeon",choice]
	if i==witness.Clock120.ID and not oath and choice in [0,1] and witness.progress.get(witness.Clock120.BELL,0)==3:
		witness.history[witness.Clock120.BELL]=[witness.Clock120.REGION,"temple",choice]
	if i==witness.Axle125.ID and not oath and witness.progress.get(witness.Axle125.LIST,0)==3:
		witness.history[witness.Axle125.LIST]=[witness.Axle125.REGION,"castle",0]
	if i==witness.Dome126.ID and not oath and witness.progress.get(witness.Dome126.BENCH,0)==3:
		witness.history[witness.Dome126.BENCH]=[witness.Dome126.REGION,"cellar",0]
	accounts.sign(i)
	fittings.sign(self)
	if i==71:
		for key in [plaza.Arena71.RESCUE,plaza.Arena71.ANSWERED]:witness.progress.erase(key)
	witness.sign(self)
	if decision in [0,1]:traces[i]=decision
	if oath:used_paths[i]=promise(i)
	_reset_paths()
	_reset_trace()
	answers.append(choice)
	if i>=17 and g.locals.active:
		witness.install(g.locals)
		plaza.decorate(g.locals)
	if i==59 and field.choice.has(59) and g.locals.active:field.loom.install(g.locals)
	if i==55 and field.choice.has(55) and g.locals.active:field.heart.install(g.locals)
	if i==63 and field.choice.has(63) and g.locals.active:field.satchel.install(g.locals)
	if i==66 and field.choice.has(66) and g.locals.active:field.agate.install(g.locals)
	if i==61 and field.choice.has(61) and g.locals.active:field.needle.install(g.locals)
	if i==65 and field.choice.has(65) and g.locals.active:field.sap.install(g.locals)
	if i==62 and field.choice.has(62) and g.locals.active:field.blade.install(g.locals)
	if i==18 and field.choice.has(16) and g.locals.active and g.locals.kind=="dungeon":field.cup.install(g.locals)
	receipt=true
	if i>=21 and g.locals.active:fittings.install(g.locals)
	awarded=not rewarded(i)
	count=0
	scout=0
	state=0
	_clear_tip()
	paid=maxi(paid,i+1)
	if awarded:
		if choice>=0:g.politics.change(BOOK.CHAPTERS[i][3][1],choice==0,BOOK.CHAPTERS[i][0])
		var loot:=[0,0,0,0,0,0]
		if traces.has(i):loot[1-traces[i]]=1
		if choice==0:loot[3]=2
		elif choice==1:loot[4]=1
		elif i%BOOK.STEPS==BOOK.STEPS-1:loot[5]=1
		# gain writes the entire profile, so the chapter and loot commit together.
		g.wild.gain(xp(i),silver(i),loot)
	else:g.save_game()

func _play(n:int):
	var e:=encounter()
	var type:String=e[0]
	_clear_tip()
	match type:
		"deed":
			if n in [0,1]:
				deeds[current()]=n
				_resolve()
			return
		"ordeal":
			var board=trials.ordeal
			var to:int=board.move(e,state,n)
			if to==board.WON:
				_complete()
				return
			if to==board.BLOCKED:
				message=board.DANGERS[book(current())]
				return
			if board.hint(e,to)<0:
				message="Этот ход отрежет путь к цели. Попробуй иначе."
				return
			state=to
		"vow":
			if n in [0,1]:_resolve(n)
			return
		"read":
			if n==0:_complete()
			return
		"mind":
			if n==e[3]:_resolve()
			else:message=e[4]
			return
		"runes":
			if n!=trials.hint(e,state):
				message="Узор погас. Начни с первого знака."
				state=0
			else:
				state+=1
				if state==e[3].length():
					if scout==2:
						scout=3
						state=trials.initial(encounter())
						g.save_game()
						return
					_resolve()
					return
		"lights":
			if n<0 or n>=9:return
			state=state^trials.CROSS[n]
			if state==trials.LIGHTS:
				_resolve()
				return
		"bridge":
			var to:int=trials.sail(state,n)
			if to<0:
				message="Эта пара не уживётся без тебя."
				return
			state=to
			if state==trials.FAR_BANK:
				_resolve()
				return
	g.save_game()

func _chapter_command(action:String):
	if receipt:
		if action=="next":
			var volume:=book(current())
			receipt=false
			awarded=false
			_advance()
			if finished():
				active=false
				view="ending"
			elif book(current())!=volume:
				active=false
				_shelf()
			else:_locate()
			g.save_game()
		return
	if finished() or not active:return
	if action.begins_with("plaza_"):
		plaza.step(self,action.trim_prefix("plaza_"))
		return
	if witness.Bear129.ready_at(self) and action.begins_with("fit_"):
		witness.Bear129.work(self,action.trim_prefix("fit_"))
		return
	if action.begins_with("fit_"):
		fittings.act(self,action.trim_prefix("fit_"))
		return
	if action.begins_with("sign_"):
		witness.act(self,action.trim_prefix("sign_"))
		return
	if action.begins_with("field_"):
		field.act(self,action.trim_prefix("field_"))
		return
	if field.playing(self) and not (current() in [24,30,31,33,34,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,54,55,56,57,59,60,61,62,63,64,65,66] and action=="trace"):
		if action=="go" and (current() in [8,9,12,13,14,15,16,17,18,22,24,25,27,28,30,31,33,34,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,54,55,56,57,59,60,61,62,63,64,65,66] or current() in field.Briar.IDS or current() in field.Grym.IDS):g.saga_route(goal()[0],goal()[1],detail())
		return
	if action=="trace" and decision<0:
		tracing=not tracing
		if current()==157 and g.wild.active:g.wild.refresh()
		if current()==64 and g.wild.active:g.wild.refresh()
		if tracing and _expedition_credit():trace_count=trace_needed()
		_clear_tip()
		g.save_game()
		_locate()
		return
	if tracing:
		if current()==0 and ready() and action.begins_with("rim34_"):
			token.adjust(self,action.trim_prefix("rim34_"))
			return
		if ready() and action in ["care","watch"]:
			if current()==0 and token.visited and (not token.compared or not token.here(self)):return
			if current() in [168,177,182] and witness.history.has(4*current()+1) and witness.history[4*current()+1][2]!=int(action=="watch"):return
			if current()==witness.Courier98.ID and witness.Courier98.result(self) not in [-1,int(action=="watch")]:return
			decision=int(action=="watch")
			if current()==plaza.Border103.ID:witness.progress.erase(plaza.Border103.KEY)
			if current()==plaza.Clay86.ID:plaza.Clay86.finish_trace(self)
			if current()==witness.Wedge96.ID:witness.Wedge96.trace_finish(self)
			if current()==witness.Courier98.ID:witness.Courier98.finish(self)
			if current()==0 and token.visited and token.here(self):
				var item=g.locals.root.get_node_or_null("Token34")
				if item!=null:item.free()
				token.install(g.locals)
			tracing=false
			if current()==64 and g.wild.active:g.wild.refresh()
			if current()==20 and ready() and witness.history.has(80):_complete()
			g.save_game()
			_locate()
		elif not ready() and action=="go":
			_locate()
			if not ready():g.saga_route(goal()[0],goal()[1],detail())
		return
	if not ready():
		if (action=="scout" and BOOK.SCOUT.has(current())) or (action=="oath" and promise(current())>=0) or (action=="fight" and (oath or scout==1)):
			oath=action=="oath"
			scout=1 if action=="scout" else 0
			state=trials.initial(encounter())
			_clear_tip()
			g.save_game()
			_locate()
		elif action=="go":
			_locate()
			if not ready():g.saga_route(goal()[0],goal()[1],detail())
		return
	if action.begins_with("pick"):
		var key:=action.trim_prefix("pick")
		if key.is_valid_int():_play(int(key))
	elif action=="hint":
		suggested=trials.hint(encounter(),state)
		message="Подсвечен следующий шаг."
	elif action=="reset":
		_clear_tip()
		state=trials.initial(encounter())
		g.save_game()

func command(cmd:String)->bool:
	if not cmd.begins_with("saga_"):return false
	var action:=cmd.trim_prefix("saga_")
	match action:
		"close","close_site34":g.panel(return_page)
		"cast":
			var who:String=BOOK.CHAPTERS[diary if view=="diary" else current()][1]
			g.castbook.open(who)
		"shelf":_shelf()
		"back":back()
		_:
			match view:
				"shelf":
					if action.begins_with("book"):
						var key:=action.trim_prefix("book")
						if key.is_valid_int() and int(key) in range(book(current())+1):selected=int(key)
					elif action=="play" and selected==book(current()):_show_page()
					elif action=="pause" and active:
						active=false
						if current() in [24,37,44,45,48,51,64] and field.step>0 and g.wild.active:g.wild.refresh()
						if current()>=17 and g.locals.active:
							witness.install(g.locals)
							if current()==witness.Pillar.ID:witness.Pillar.install(g.locals)
							if current()==155:witness.Copper.install(g.locals)
							if current()==154:witness.Sediment.install(g.locals)
							if current()==156:witness.Trade.install(g.locals)
							if current()==156:witness.Manifest.install(g.locals)
							if g.locals.region in [0,8,12,16,18,19,34]:
								for job in witness.EIGHT_JOBS:job.install(g.locals)
							if g.locals.region==30:
								for job in witness.CITADEL_JOBS:job.install(g.locals)
							if g.locals.region==7:
								for job in witness.FRONTIER_JOBS:job.install(g.locals)
							if g.locals.region==17:
								for job in witness.VALLEY_JOBS:job.install(g.locals)
							if g.locals.region==35:
								for job in witness.STATUE_JOBS:job.install(g.locals)
							if g.locals.region==25:
								for job in witness.FROST_JOBS:job.install(g.locals)
							if g.locals.region==31:
								for job in witness.SOUTH_JOBS:job.install(g.locals)
							if current()==180:witness.Frame180.install(g.locals)
							if current()==181:witness.Durin181.install(g.locals)
							if current()==182:witness.Debt182.install(g.locals)
							if current()==177:witness.Nata177.install(g.locals)
							if current()==178:witness.Ray178.install(g.locals)
							if current()==179:witness.Call179.install(g.locals)
							if current()==174:witness.Star174.install(g.locals)
							if current()==175:witness.Crew175.install(g.locals)
							if current()==171:witness.Dispatch171.install(g.locals)
							if current()==172:witness.Cloak172.install(g.locals)
							if current()==173:witness.Rescue173.install(g.locals)
							if current()==170:witness.Strand170.install(g.locals)
							if current()==168:witness.Kitchen168.install(g.locals)
							if current()==169:witness.Bell169.install(g.locals)
							if current()==167:witness.Shoring167.install(g.locals)
							if current() in [164,165,166]:
								witness.Ward164.install(g.locals)
								witness.Hearth165.install(g.locals)
								witness.Choir166.install(g.locals)
							if current()==163:witness.Glass163.install(g.locals)
							if current()==162:witness.Leash.install(g.locals)
							if current()==161:
								witness.Pin.install(g.locals)
								witness.Acid.install(g.locals)
							if current()==160:witness.Cradle160.install(g.locals)
							if current()==159:witness.Winch.install(g.locals)
							if current()==158:witness.Smith.install(g.locals)
							if current()==157:witness.Sluice.install(g.locals)
							if current()==153:
								witness.Scent.install(g.locals)
								witness.Paw.install(g.locals)
							if current()==152:
								witness.Ring.install(g.locals)
								witness.Lower.install(g.locals)
							if current()==151:
								witness.Flash.install(g.locals)
								witness.Relief.install(g.locals)
							if current()==witness.Chrono.ID:witness.Chrono.install(g.locals)
							if current()==22:field.older.install(g.locals)
							if current()==25:field.lilim.install(g.locals)
							if current()==28:field.ribbon.install(g.locals)
							if current()==30:field.cats.install(g.locals)
							if current() in [33,34]:field.drop.install(g.locals)
							if current()==47:field.promise47.install(g.locals)
							if current() in [42,43]:field.claw.install(g.locals)
							if current()==36:field.wardrobe.install(g.locals)
							if current()==46:field.lun.install(g.locals)
							if current() in [49,50]:field.makaria.install(g.locals)
							if current()==54:field.lena.install(g.locals)
							if current()==59:field.loom.install(g.locals)
							if current()==62:field.blade.install(g.locals)
							if current()==65:field.sap.install(g.locals)
							if current()==61:field.needle.install(g.locals)
							if current()==55:field.heart.install(g.locals)
							if current()==56:field.wing.install(g.locals)
							if current()==57:field.doc.install(g.locals)
							if current()==60:field.silk.install(g.locals)
							if current()==63:field.satchel.install(g.locals)
							if current()==66:field.agate.install(g.locals)
							if current()==31:field.dome.install(g.locals)
							plaza.decorate(g.locals)
						if current()>=21 and g.locals.active:fittings.install(g.locals)
						g.save_game()
					elif action=="history" and completed(selected)>0:
						diary=selected*BOOK.STEPS+completed(selected)-1
						view="diary"
				"chapter":_chapter_command(action)
				"diary":
					if action=="prev" and diary>selected*BOOK.STEPS:diary-=1
					if action=="forward" and diary+1<selected*BOOK.STEPS+completed(selected):diary+=1
				"ending":
					if action=="repeat":view="confirm"
					elif action=="postscript" and finished():postscript=(postscript+1)%4
				"confirm":
					if action=="again" and finished():
						var high_water:=paid
						var page:=return_page
						fresh()
						paid=high_water
						return_page=page
						_prepare()
						_show_page()
	return true

func draw(h):
	reader.draw(h,self)
