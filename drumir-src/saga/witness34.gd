extends RefCounted

# Entering a venue and handling its evidence are different game events.
# Each book keeps a distinct workspace for the lead, promise and reconnaissance.
const Durin=preload("res://saga/durin34.gd")
const Throne=preload("res://saga/throne34.gd")
const Freight=preload("res://saga/freight34.gd")
const Shadows=preload("res://saga/shadows34.gd")
const Dust=preload("res://saga/dust34.gd")
const Edge=preload("res://saga/edge136.gd")
const Hoist=preload("res://saga/hoist135.gd")
const Captive=preload("res://saga/captive134.gd")
const Order133=preload("res://saga/order133.gd")
const Hearth132=preload("res://saga/hearth132.gd")
const Ratchet131=preload("res://saga/ratchet131.gd")
const Echo130=preload("res://saga/echo130.gd")
const Bear129=preload("res://saga/bear129.gd")
const Paw=preload("res://saga/paw153.gd")
const Trail192=preload("res://saga/trail192.gd")
const Lait193=preload("res://saga/lait193.gd")
const Chain189=preload("res://saga/chain189.gd")
const Ribbon190=preload("res://saga/ribbon190.gd")
const Wagon191=preload("res://saga/wagon191.gd")
const Debt244=preload("res://saga/debt244.gd")
const Letter245=preload("res://saga/letter245.gd")
const Vow245=preload("res://saga/vow245.gd")
const Ruby246=preload("res://saga/ruby246.gd")
const Vow246=preload("res://saga/vow246.gd")
const Gear247=preload("res://saga/gear247.gd")
const Hunters248=preload("res://saga/hunters248.gd")
const Fairy249=preload("res://saga/fairy249.gd")
const Bloom250=preload("res://saga/bloom250.gd")
const STATUE_JOBS:=[Chain189,Ribbon190,Wagon191,Trail192,Lait193,Debt244,Letter245,Vow245,Ruby246,Vow246,Gear247,Hunters248,Fairy249,Bloom250]
const STATUE_ROOMS:={Chain189.KEY:"city",Chain189.TRACE:"dungeon",Ribbon190.KEY:"city",Ribbon190.TRACE:"city",Wagon191.KEY:"inn",Wagon191.TRACE:"house",Trail192.KEY:"field",Trail192.TRACE:"city",Lait193.KEY:"city",Lait193.TRACE:"temple"}
const Pass199=preload("res://saga/pass199.gd")
const Gate200=preload("res://saga/gate200.gd")
const Wing201=preload("res://saga/wing201.gd")
const Murash202=preload("res://saga/murash202.gd")
const Tail203=preload("res://saga/tail203.gd")
const Pier204=preload("res://saga/pier204.gd")
const Spirit205=preload("res://saga/spirit205.gd")
const Soul206=preload("res://saga/soul206.gd")
const Oath204=preload("res://saga/oath204.gd")
const Seraph207=preload("res://saga/seraph207.gd")
const Ember208=preload("res://saga/ember208.gd")
const Thread209=preload("res://saga/thread209.gd")
const Vow210=preload("res://saga/vow210.gd")
const Names210=preload("res://saga/names210.gd")
const Drawing211=preload("res://saga/drawing211.gd")
const Vow212=preload("res://saga/vow212.gd")
const Bowl212=preload("res://saga/bowl212.gd")
const Hearth213=preload("res://saga/hearth213.gd")
const Vessel214=preload("res://saga/vessel214.gd")
const Eyes215=preload("res://saga/eyes215.gd")
const Pick216=preload("res://saga/pick216.gd")
const Luck217=preload("res://saga/luck217.gd")
const Dia218=preload("res://saga/dia218.gd")
const Ticket219=preload("res://saga/ticket219.gd")
const Vow220=preload("res://saga/vow220.gd")
const Table220=preload("res://saga/table220.gd")
const Jean221=preload("res://saga/jean221.gd")
const Door222=preload("res://saga/door222.gd")
const Vow222=preload("res://saga/vow222.gd")
const Lana223=preload("res://saga/lana223.gd")
const Deal224=preload("res://saga/deal224.gd")
const Petition225=preload("res://saga/petition225.gd")
const Ore226=preload("res://saga/ore226.gd")
const Vein227=preload("res://saga/vein227.gd")
const Tribute228=preload("res://saga/tribute228.gd")
const Vow228=preload("res://saga/vow228.gd")
const Power229=preload("res://saga/power229.gd")
const Sign230=preload("res://saga/sign230.gd")
const Rat231=preload("res://saga/rat231.gd")
const Kids232=preload("res://saga/kids232.gd")
const Hour233=preload("res://saga/hour233.gd")
const Lash234=preload("res://saga/lash234.gd")
const Bench235=preload("res://saga/bench235.gd")
const Saw236=preload("res://saga/saw236.gd")
const Reserve237=preload("res://saga/reserve237.gd")
const Evac238=preload("res://saga/evac238.gd")
const Last239=preload("res://saga/last239.gd")
const Vow239=preload("res://saga/vow239.gd")
const Cage240=preload("res://saga/cage240.gd")
const Bear241=preload("res://saga/bear241.gd")
const Bead242=preload("res://saga/bead242.gd")
const Shad243=preload("res://saga/shad243.gd")
const Collection251=preload("res://saga/collection251.gd")
const Spark252=preload("res://saga/spark252.gd")
const Pendulum253=preload("res://saga/pendulum253.gd")
const Vow253=preload("res://saga/vow253.gd")
const Wall254=preload("res://saga/wall254.gd")
const Braces255=preload("res://saga/braces255.gd")
const Map256=preload("res://saga/map256.gd")
const Shard257=preload("res://saga/shard257.gd")
const Bread258=preload("res://saga/bread258.gd")
const Coin259=preload("res://saga/coin259.gd")
const Letter260=preload("res://saga/letter260.gd")
const Tanya261=preload("res://saga/tanya261.gd")
const Palm262=preload("res://saga/palm262.gd")
const Ash263=preload("res://saga/ash263.gd")
const Gear264=preload("res://saga/gear264.gd")
const Key265=preload("res://saga/key265.gd")
const Net266=preload("res://saga/net266.gd")
const Nut267=preload("res://saga/nut267.gd")
const Line268=preload("res://saga/line268.gd")
const Window269=preload("res://saga/window269.gd")
const Cord269=preload("res://saga/cord269.gd")
const EIGHT_JOBS:=[Vow210,Names210,Drawing211,Vow212,Bowl212,Hearth213,Vessel214,Eyes215,Pick216,Luck217,Dia218,Ticket219,Vow220,Table220,Jean221,Door222,Vow222,Lana223,Deal224,Petition225,Ore226,Vein227,Tribute228,Vow228,Power229,Sign230,Rat231,Kids232,Hour233,Lash234,Bench235,Saw236,Reserve237,Evac238,Last239,Vow239,Cage240,Bear241,Bead242,Shad243,Collection251,Spark252,Pendulum253,Vow253,Wall254,Braces255,Map256,Shard257,Bread258,Coin259,Letter260,Tanya261,Palm262,Ash263,Gear264,Key265,Net266,Nut267,Line268,Window269,Cord269]
const CITADEL_JOBS:=[Soul206,Seraph207,Ember208,Thread209]
const FRONTIER_JOBS:=[Wing201,Murash202,Tail203,Oath204,Pier204,Spirit205]
const VALLEY_JOBS:=[Pass199,Gate200]
const EVAC_ROOMS:={Murash202.KEY:[7,"city"],Murash202.TRACE:[7,"inn"],Pass199.KEY:[17,"dungeon"],Pass199.TRACE:[17,"city"],Gate200.KEY:[17,"city"],Gate200.TRACE:[17,"house"],Wing201.KEY:[7,"field"],Wing201.TRACE:[7,"dungeon"],Tail203.KEY:[7,"field"],Tail203.TRACE:[7,"city"],Pier204.KEY:[7,"city"],Pier204.TRACE:[7,"field"],Spirit205.KEY:[7,"dungeon"],Spirit205.TRACE:[7,"temple"],Soul206.KEY:[30,"dungeon"],Soul206.TRACE:[30,"dungeon"],Oath204.KEY:[7,"city"],Seraph207.KEY:[30,"city"],Seraph207.TRACE:[30,"city"],Ember208.KEY:[30,"castle"],Ember208.TRACE:[30,"dungeon"],Thread209.KEY:[30,"dungeon"],Thread209.TRACE:[30,"city"],Names210.KEY:[19,"temple"],Names210.TRACE:[19,"city"],Vow210.KEY:[19,"city"],Drawing211.KEY:[18,"city"],Drawing211.TRACE:[18,"house"],Bowl212.KEY:[18,"city"],Bowl212.TRACE:[18,"temple"],Vow212.KEY:[18,"city"],Hearth213.KEY:[16,"house"],Hearth213.TRACE:[16,"city"],Vessel214.KEY:[16,"dungeon"],Vessel214.TRACE:[16,"city"],Eyes215.KEY:[16,"city"],Eyes215.TRACE:[16,"dungeon"],Pick216.KEY:[8,"dungeon"],Pick216.TRACE:[8,"forge"],Luck217.KEY:[8,"city"],Luck217.TRACE:[8,"city"],Dia218.KEY:[8,"market"],Dia218.TRACE:[8,"inn"],Ticket219.KEY:[8,"city"],Ticket219.TRACE:[8,"dungeon"],Vow220.KEY:[8,"city"],Table220.KEY:[8,"house"],Table220.TRACE:[8,"inn"],Jean221.KEY:[34,"city"],Jean221.TRACE:[34,"castle"],Door222.KEY:[34,"dungeon"],Door222.TRACE:[34,"city"],Vow222.KEY:[34,"city"],Lana223.KEY:[34,"inn"],Lana223.TRACE:[34,"temple"],Deal224.KEY:[34,"city"],Deal224.TRACE:[34,"dungeon"],Petition225.KEY:[34,"castle"],Petition225.TRACE:[34,"city"],Ore226.KEY:[12,"market"],Ore226.TRACE:[12,"forge"],Vein227.KEY:[12,"dungeon"],Vein227.TRACE:[12,"dungeon"],Tribute228.KEY:[12,"dungeon"],Tribute228.TRACE:[12,"city"],Vow228.KEY:[12,"city"],Power229.KEY:[12,"dungeon"],Power229.TRACE:[12,"forge"],Sign230.KEY:[12,"dungeon"],Sign230.TRACE:[12,"dungeon"],Rat231.KEY:[12,"dungeon"],Rat231.TRACE:[12,"city"],Kids232.KEY:[12,"city"],Kids232.TRACE:[12,"house"],Hour233.KEY:[34,"city"],Hour233.TRACE:[34,"dungeon"],Lash234.KEY:[34,"city"],Lash234.TRACE:[34,"forge"],Bench235.KEY:[34,"city"],Bench235.TRACE:[34,"market"],Saw236.KEY:[34,"forge"],Saw236.TRACE:[34,"city"],Reserve237.KEY:[34,"dungeon"],Reserve237.TRACE:[34,"dungeon"],Evac238.KEY:[34,"city"],Evac238.TRACE:[34,"city"],Last239.KEY:[34,"city"],Last239.TRACE:[34,"dungeon"],Vow239.KEY:[34,"city"],Cage240.KEY:[34,"market"],Cage240.TRACE:[34,"dungeon"],Bear241.KEY:[34,"city"],Bear241.TRACE:[34,"city"],Bead242.KEY:[34,"inn"],Bead242.TRACE:[34,"forge"],Shad243.KEY:[34,"dungeon"],Shad243.TRACE:[34,"dungeon"],Debt244.KEY:[35,"city"],Debt244.TRACE:[35,"city"],Letter245.KEY:[35,"inn"],Letter245.TRACE:[35,"city"],Vow245.KEY:[35,"city"],
 Ruby246.KEY:[35,"forge"],Ruby246.TRACE:[35,"dungeon"],Vow246.KEY:[35,"castle"],
 Gear247.KEY:[35,"city"],Gear247.TRACE:[35,"forge"],Hunters248.KEY:[35,"city"],Hunters248.TRACE:[35,"dungeon"],
 Fairy249.KEY:[35,"dungeon"],Fairy249.TRACE:[35,"city"],Bloom250.KEY:[35,"dungeon"],Bloom250.TRACE:[35,"temple"],
 Collection251.KEY:[34,"market"],Collection251.TRACE:[34,"house"],Spark252.KEY:[34,"dungeon"],Spark252.TRACE:[34,"city"],
 Pendulum253.KEY:[34,"dungeon"],Pendulum253.TRACE:[34,"city"],Vow253.KEY:[34,"house"],Wall254.KEY:[34,"city"],Wall254.TRACE:[34,"castle"],
 Braces255.KEY:[34,"dungeon"],Braces255.TRACE:[34,"dungeon"],
 Map256.KEY:[34,"city"],Map256.TRACE:[34,"market"],Shard257.KEY:[19,"city"],Shard257.TRACE:[19,"temple"],
 Bread258.KEY:[19,"house"],Bread258.TRACE:[19,"market"],
 Coin259.KEY:[0,"dungeon"],Coin259.TRACE:[0,"dungeon"],
 Letter260.KEY:[0,"house"],Letter260.TRACE:[0,"city"],Letter260.OATH:[0,"inn"],
 Tanya261.KEY:[0,"city"],Tanya261.TRACE:[0,"city"],Palm262.KEY:[0,"city"],Palm262.TRACE:[0,"house"],
 Ash263.KEY:[0,"temple"],Ash263.TRACE:[0,"inn"],
 Gear264.KEY:[0,"dungeon"],Gear264.TRACE:[0,"castle"],Gear264.OATH:[0,"house"],
 Key265.KEY:[0,"city"],Key265.TRACE:[0,"inn"],
 Net266.KEY:[0,"city"],Net266.TRACE:[0,"dungeon"],
 Nut267.KEY:[0,"dungeon"],Nut267.TRACE:[0,"temple"],Nut267.OATH:[0,"house"],
 Line268.KEY:[0,"house"],Line268.TRACE:[0,"city"],
 Window269.KEY:[0,"house"],Window269.TRACE:[0,"city"],Cord269.KEY:[0,"house"]}
const Crystal194=preload("res://saga/crystal194.gd")
const Raft195=preload("res://saga/raft195.gd")
const Voice196=preload("res://saga/voice196.gd")
const Promise194=preload("res://saga/promise194.gd")
const Family197=preload("res://saga/family197.gd")
const Order198=preload("res://saga/order198.gd")
const NORTH_ROOMS:={Crystal194.KEY:"dungeon",Crystal194.TRACE:"dungeon",Promise194.KEY:"city",Raft195.KEY:"city",Raft195.TRACE:"forge",Voice196.KEY:"house",Voice196.TRACE:"city",Family197.KEY:"city",Family197.TRACE:"market",Order198.KEY:"city",Order198.TRACE:"dungeon"}
const Snow186=preload("res://saga/snow186.gd")
const Hound187=preload("res://saga/hound187.gd")
const Unicorn188=preload("res://saga/unicorn188.gd")
const FROST_JOBS:=[Snow186,Hound187,Unicorn188,Crystal194,Promise194,Raft195,Voice196,Family197,Order198]
const Cart183=preload("res://saga/cart183.gd")
const Pass184=preload("res://saga/pass184.gd")
const Refuge185=preload("res://saga/refuge185.gd")
const SOUTH_JOBS:=[Cart183,Pass184,Refuge185]
const Frame180=preload("res://saga/frame180.gd")
const Durin181=preload("res://saga/durin181.gd")
const Debt182=preload("res://saga/debt182.gd")
const Pledge180=preload("res://saga/pledge180.gd")
const Nata177=preload("res://saga/nata177.gd")
const Ray178=preload("res://saga/ray178.gd")
const Call179=preload("res://saga/call179.gd")
const Star174=preload("res://saga/star174.gd")
const Crew175=preload("res://saga/crew175.gd")
const Sand176=preload("res://saga/sand176.gd")
const Dispatch171=preload("res://saga/dispatch171.gd")
const Cloak172=preload("res://saga/cloak172.gd")
const Rescue173=preload("res://saga/rescue173.gd")
const Tide170=preload("res://saga/tide170.gd")
const Strand170=preload("res://saga/strand170.gd")
const Kitchen168=preload("res://saga/kitchen168.gd")
const Flood169=preload("res://saga/flood169.gd")
const Bell169=preload("res://saga/bell169.gd")
const Shoring167=preload("res://saga/shoring167.gd")
const Ward164=preload("res://saga/ward164.gd")
const Hearth165=preload("res://saga/hearth165.gd")
const Choir166=preload("res://saga/choir166.gd")
const Twin=preload("res://saga/twin163.gd")
const Leash=preload("res://saga/leash162.gd")
const Glass163=preload("res://saga/glass163.gd")
const Pin=preload("res://saga/pin161.gd")
const Acid=preload("res://saga/acid161.gd")
const Winch=preload("res://saga/winch159.gd")
const Cradle160=preload("res://saga/cradle160.gd")
const Smith=preload("res://saga/smith158.gd")
const Sluice=preload("res://saga/sluice157.gd")
const Foam=preload("res://saga/foam157.gd")
const Manifest=preload("res://saga/manifest156.gd")
const Trade=preload("res://saga/trade156.gd")
const Snare=preload("res://saga/snare155.gd")
const Copper=preload("res://saga/copper155.gd")
const Trail154=preload("res://saga/trail154.gd")
const Sediment=preload("res://saga/sediment154.gd")
const Scent=preload("res://saga/scent153.gd")
const Lower=preload("res://saga/lower152.gd")
const Ring=preload("res://saga/ring152.gd")
const Relief=preload("res://saga/relief151.gd")
const Flash=preload("res://saga/flash151.gd")
const Chrono=preload("res://saga/chrono150.gd")
const Yesterday=preload("res://saga/yesterday150.gd")
const Pillar=preload("res://saga/pillar149.gd")
const Lock148=preload("res://saga/lock148.gd")
const Ticket=preload("res://saga/ticket148.gd")
const Prism=preload("res://saga/prism147.gd")
const Sprout=preload("res://saga/sprout147.gd")
const Tackle=preload("res://saga/tackle146.gd")
const Ladder=preload("res://saga/ladder146.gd")
const Ward=preload("res://saga/ward139.gd")
const Slope=preload("res://saga/slope139.gd")
const Loom=preload("res://saga/loom140.gd")
const Jade=preload("res://saga/jade143.gd")
const Nest=preload("res://saga/nest142.gd")
const Reserve=preload("res://saga/reserve144.gd")
const Price=preload("res://saga/price145.gd")
const Crutch=preload("res://saga/crutch141.gd")
const Keyring=preload("res://saga/keyring138.gd")
const Quiver=preload("res://saga/quiver137.gd")
const Vein128=preload("res://saga/vein128.gd")
const Shadow127=preload("res://saga/shadow127.gd")
const Dome126=preload("res://saga/dome126.gd")
const Axle125=preload("res://saga/axle125.gd")
const Wall124=preload("res://saga/wall124.gd")
const Cask123=preload("res://saga/cask123.gd")
const Ink122=preload("res://saga/ink122.gd")
const Ember121=preload("res://saga/ember121.gd")
const Clock120=preload("res://saga/clock120.gd")
const Glass119=preload("res://saga/glass119.gd")
const Ring118=preload("res://saga/ring118.gd")
const Exit117=preload("res://saga/exit117.gd")
const Seal116=preload("res://saga/seal116.gd")
const Photo115=preload("res://saga/photo115.gd")
const Breach114=preload("res://saga/breach114.gd")
const Table113=preload("res://saga/table113.gd")
const Stairs112=preload("res://saga/stairs112.gd")
const Tally110=preload("res://saga/tally110.gd")
const Mirror109=preload("res://saga/mirror109.gd")
const Tuzik108=preload("res://saga/tuzik108.gd")
const Pact107=preload("res://saga/pact107.gd")
const Voice105=preload("res://saga/voice105.gd")
const Gates102=preload("res://saga/gates102.gd")
const Pledge100=preload("res://saga/pledge100.gd")
const Arch100=preload("res://saga/arch100.gd")
const Span99=preload("res://saga/span99.gd")
const Courier98=preload("res://saga/courier98.gd")
const Walls97=preload("res://saga/walls97.gd")
const Wedge96=preload("res://saga/wedge96.gd")
const Charter94=preload("res://saga/charter94.gd")
const Garden93=preload("res://saga/garden93.gd")
const Fragment92=preload("res://saga/fragment92.gd")
const Mould91=preload("res://saga/mould91.gd")
const Stamp90=preload("res://saga/stamp90.gd")
const Heart89=preload("res://saga/heart89.gd")
const Bell88=preload("res://saga/bell88.gd")
const Clay86=preload("res://saga/clay86.gd")
const Rain85=preload("res://saga/rain85.gd")
const Well84=preload("res://saga/well84.gd")
const Cradle83=preload("res://saga/cradle83.gd")
const Dana82=preload("res://saga/dana82.gd")
const Formation81=preload("res://saga/formation81.gd")
const Palms80=preload("res://saga/palms80.gd")
const Parcel79=preload("res://saga/parcel79.gd")
const Clutch78=preload("res://saga/clutch78.gd")
const Bagh77=preload("res://saga/bagh77.gd")
const Jade76=preload("res://saga/jade76.gd")
const Pledge75=preload("res://saga/pledge75.gd")
const Mirror75=preload("res://saga/mirror75.gd")
const Lathe74=preload("res://saga/lathe74.gd")
const Roll73=preload("res://saga/roll73.gd")
const Bianca72=preload("res://saga/bianca72.gd")
const Portal70=preload("res://saga/portal70.gd")
const Gate69=preload("res://saga/gate69.gd")
const Landing=preload("res://saga/landing34.gd")
const Mantle=preload("res://saga/mantle34.gd")
const Night=preload("res://saga/night34.gd")
const Circle=preload("res://saga/circle34.gd")
const Cordon=preload("res://saga/cordon34.gd")
const SITE="witness34"
const LABEL={"inn":"Стол у чёрного хода","castle":"Стол писаря","forge":"Закалочный горн","market":"Весы менялы","temple":"Струны под сводом","cellar":"Теневой круг","house":"Замочная скважина","dungeon":"Обвал у входа","city":"Посыльный у вехи"}
var progress:={}
var history:={}
var notice:=""

func reset():
	progress.clear()
	history.clear()
	notice=""

func write(cfg):
	cfg.set_value("saga","work34",progress.duplicate())
	cfg.set_value("saga","ledger34",history.duplicate())

func read_save(cfg):
	reset()
	var work=cfg.get_value("saga","work34",{})
	if work is Dictionary:
		for k in work:
			if k is int and k>=68 and k<1080 and work[k] is int and work[k]>=0 and work[k]<=255:progress[k]=work[k]
	for k in [Hoist.DRIVE,Hoist.OIL,Hoist.PLEDGE,Edge.KEY,Edge.RACK]:
		var last:=4 if k==Edge.RACK else (2 if k in [Hoist.OIL,Hoist.PLEDGE] else 3)
		if progress.get(k,0)>last:progress.erase(k)
	if not Ticket.valid(progress.get(Ticket.KEY,0)):progress.erase(Ticket.KEY)
	if not Snare.valid(progress.get(Snare.KEY,0)):progress.erase(Snare.KEY)
	if progress.get(Twin.KEY,0)>Twin.SEALED:progress.erase(Twin.KEY)
	for k in [Kitchen168.KEY,Kitchen168.TRACE]:
		if not Kitchen168.valid(k,progress.get(k,0)):progress.erase(k)
	if progress.get(Pledge180.KEY,0)>3:progress.erase(Pledge180.KEY)
	if progress.get(Promise194.KEY,0)>3:progress.erase(Promise194.KEY)
	if not Oath204.valid(Oath204.KEY,progress.get(Oath204.KEY,0)):progress.erase(Oath204.KEY)
	if not Cord269.valid(Cord269.KEY,progress.get(Cord269.KEY,0)):progress.erase(Cord269.KEY)
	if not Nut267.valid(Nut267.OATH,progress.get(Nut267.OATH,0)):progress.erase(Nut267.OATH)
	if not Gear264.valid(Gear264.OATH,progress.get(Gear264.OATH,0)):progress.erase(Gear264.OATH)
	if not Letter260.valid(Letter260.OATH,progress.get(Letter260.OATH,0)):progress.erase(Letter260.OATH)
	if not Vow253.valid(Vow253.KEY,progress.get(Vow253.KEY,0)):progress.erase(Vow253.KEY)
	if not Vow246.valid(Vow246.KEY,progress.get(Vow246.KEY,0)):progress.erase(Vow246.KEY)
	if not Vow245.valid(Vow245.KEY,progress.get(Vow245.KEY,0)):progress.erase(Vow245.KEY)
	if not Vow239.valid(Vow239.KEY,progress.get(Vow239.KEY,0)):progress.erase(Vow239.KEY)
	if not Vow228.valid(Vow228.KEY,progress.get(Vow228.KEY,0)):progress.erase(Vow228.KEY)
	if not Vow222.valid(Vow222.KEY,progress.get(Vow222.KEY,0)):progress.erase(Vow222.KEY)
	if not Vow220.valid(Vow220.KEY,progress.get(Vow220.KEY,0)):progress.erase(Vow220.KEY)
	if not Vow212.valid(Vow212.KEY,progress.get(Vow212.KEY,0)):progress.erase(Vow212.KEY)
	if not Vow210.valid(Vow210.KEY,progress.get(Vow210.KEY,0)):progress.erase(Vow210.KEY)
	for job in [Pier204,Spirit205,Soul206,Seraph207,Ember208,Thread209,Names210,Drawing211,Bowl212,Hearth213,Vessel214,Eyes215,Pick216,Luck217,Dia218,Ticket219,Table220,Jean221,Door222,Lana223,Deal224,Petition225,Ore226,Vein227,Tribute228,Power229,Sign230,Rat231,Kids232,Hour233,Lash234,Bench235,Saw236,Reserve237,Evac238,Last239,Cage240,Bear241,Bead242,Shad243,Debt244,Letter245,Ruby246,Gear247,Hunters248,Fairy249,Bloom250,Collection251,Spark252,Pendulum253,Wall254,Braces255,Map256,Shard257,Bread258,Coin259,Letter260,Tanya261,Palm262,Ash263,Gear264,Key265,Net266,Nut267,Line268,Window269,Tail203,Murash202,Wing201,Pass199,Gate200,Crystal194,Raft195,Voice196,Family197,Order198,Chain189,Ribbon190,Wagon191,Trail192,Lait193,Snow186,Hound187,Unicorn188,Cart183,Pass184,Refuge185,Frame180,Durin181,Debt182,Nata177,Ray178,Call179,Star174,Crew175,Sand176,Dispatch171,Cloak172,Rescue173]:
		for k in [job.KEY,job.TRACE]:
			if not job.valid(k,progress.get(k,0)):progress.erase(k)
	for job in [Tide170,Strand170]:
		if not job.valid(progress.get(job.KEY,0)):progress.erase(job.KEY)
	if not Flood169.valid(progress.get(Flood169.KEY,0)):progress.erase(Flood169.KEY)
	if not Bell169.valid(progress.get(Bell169.KEY,0)):progress.erase(Bell169.KEY)
	for k in [Shoring167.KEY,Shoring167.TRACE]:
		if not Shoring167.valid(k,progress.get(k,0)):progress.erase(k)
	if not Hearth165.valid(progress.get(Hearth165.KEY,0)):progress.erase(Hearth165.KEY)
	if not Choir166.valid(progress.get(Choir166.KEY,0)):progress.erase(Choir166.KEY)
	for k in Ward164.ROOMS:
		if progress.get(k,0)>{656:7,657:6,661:5,665:5}[k]:progress.erase(k)
	if not Leash.valid(progress.get(Leash.KEY,0)):progress.erase(Leash.KEY)
	if not Glass163.valid(progress.get(Glass163.KEY,0)):progress.erase(Glass163.KEY)
	if not Pin.valid(progress.get(Pin.KEY,0)):progress.erase(Pin.KEY)
	if not Acid.valid(progress.get(Acid.KEY,0)):progress.erase(Acid.KEY)
	if not Winch.valid(progress.get(Winch.KEY,0)):progress.erase(Winch.KEY)
	if not Cradle160.valid(progress.get(Cradle160.KEY,0)):progress.erase(Cradle160.KEY)
	if progress.get(Smith.KEY,0) not in [0,8,9,10,11,12,13]:progress.erase(Smith.KEY)
	if not Sluice.valid(progress.get(Sluice.KEY,0)):progress.erase(Sluice.KEY)
	if not Foam.valid(progress.get(Foam.KEY,0)):progress.erase(Foam.KEY)
	if not Manifest.valid(progress.get(Manifest.KEY,0)):progress.erase(Manifest.KEY)
	if not Trade.valid(progress.get(Trade.KEY,0)):progress.erase(Trade.KEY)
	if not Copper.valid(progress.get(Copper.KEY,0)):progress.erase(Copper.KEY)
	if not Trail154.valid(progress.get(Trail154.KEY,0)):progress.erase(Trail154.KEY)
	if not Sediment.valid(progress.get(Sediment.KEY,0)):progress.erase(Sediment.KEY)
	if not Scent.valid(progress.get(Scent.KEY,0)):progress.erase(Scent.KEY)
	if not Lower.valid(progress.get(Lower.KEY,0)):progress.erase(Lower.KEY)
	if not Paw.valid(progress.get(Paw.KEY,0)):progress.erase(Paw.KEY)
	if not Ring.valid(progress.get(Ring.KEY,0)):progress.erase(Ring.KEY)
	if not Relief.valid(progress.get(Relief.KEY,0)):progress.erase(Relief.KEY)
	if progress.get(Flash.KEY,0)>8:progress.erase(Flash.KEY)
	var clock:int=progress.get(Chrono.KEY,0)
	if clock>=48 or (clock&2 and clock>>2 not in [1,2,3,4]):progress.erase(Chrono.KEY)
	if progress.get(Yesterday.KEY,0)>4:progress.erase(Yesterday.KEY)
	var pillar:int=progress.get(Pillar.KEY,0)
	if pillar>=24 or (pillar&2 and pillar>>2 not in [0,2,4]):progress.erase(Pillar.KEY)
	if progress.get(Lock148.KEY,0) not in [0,1,2,3]:progress.erase(Lock148.KEY)
	if progress.get(Prism.KEY,0) not in [0,1,2,3,4,5,7,8,9,10,11]:progress.erase(Prism.KEY)
	if not Sprout.valid(progress.get(Sprout.KEY,0)):progress.erase(Sprout.KEY)
	if progress.get(Tackle.KEY,0)>3:progress.erase(Tackle.KEY)
	if progress.get(Slope.KEY,0)>5:progress.erase(Slope.KEY)
	if progress.get(Jade.RECORD,0)>5:progress.erase(Jade.RECORD)
	if progress.get(Reserve.RECORD,0)>5:progress.erase(Reserve.RECORD)
	if progress.get(Price.RECORD,0) not in [0,1,2,3,7,11,15]:progress.erase(Price.RECORD)
	if progress.get(Nest.RIM,0)>=12:progress.erase(Nest.RIM)
	if not Crutch.valid(progress.get(Crutch.KEY,0)):progress.erase(Crutch.KEY)
	if progress.get(Loom.KEY,0)>4:progress.erase(Loom.KEY)
	if progress.get(Keyring.KEY,0)>=24:progress.erase(Keyring.KEY)
	if progress.get(Quiver.RECORD,0)>2:progress.erase(Quiver.RECORD)
	var archive=cfg.get_value("saga","ledger34",{})
	if archive is Dictionary:
		for k in archive:
			var entry=archive[k]
			if k is int and EVAC_ROOMS.has(k):
				var room:Array=EVAC_ROOMS[k]
				if k in [Gear264.OATH,Nut267.OATH]:
					if entry not in [[0,"house",0],[0,"castle",1]]:continue
				elif k==Cord269.KEY:
					if entry not in [[0,"house",0],[0,"inn",1]]:continue
				elif k==Letter260.OATH:
					if entry not in [[0,"inn",0],[0,"castle",1]]:continue
				elif k==Vow253.KEY:
					if entry not in [[34,"house",0],[34,"forge",1]]:continue
				elif k==Vow246.KEY:
					if entry not in [[35,"castle",0],[35,"inn",1]]:continue
				elif entry not in [room+[0],room+[1]]:continue
			if k is int and NORTH_ROOMS.has(k):
				var room25:String=NORTH_ROOMS[k]
				if entry not in [[25,room25,0],[25,room25,1]]:continue
			if k is int and STATUE_ROOMS.has(k):
				var place:String=STATUE_ROOMS[k]
				if entry not in [[35,place,0],[35,place,1]]:continue
			if k is int and k in [Snow186.KEY,Unicorn188.TRACE] and entry not in [[25,"field",0],[25,"field",1]]:continue
			if k is int and k in [Snow186.TRACE] and entry not in [[25,"house",0],[25,"house",1]]:continue
			if k is int and k in [Hound187.KEY,Hound187.TRACE] and entry not in [[25,"dungeon",0],[25,"dungeon",1]]:continue
			if k is int and k in [Unicorn188.KEY] and entry not in [[25,"city",0],[25,"city",1]]:continue
			if k is int and k in [Cart183.KEY,Refuge185.TRACE] and entry not in [[31,"city",0],[31,"city",1]]:continue
			if k is int and k in [Cart183.TRACE] and entry not in [[31,"castle",0],[31,"castle",1]]:continue
			if k is int and k in [Pass184.KEY] and entry not in [[31,"dungeon",0],[31,"dungeon",1]]:continue
			if k is int and k in [Pass184.TRACE] and entry not in [[31,"inn",0],[31,"inn",1]]:continue
			if k is int and k in [Refuge185.KEY] and entry not in [[31,"cellar",0],[31,"cellar",1]]:continue
			if k is int and k in [Frame180.KEY,Durin181.TRACE] and entry not in [[22,"forge",0],[22,"forge",1]]:continue
			if k is int and k in [Frame180.TRACE] and entry not in [[22,"dungeon",0],[22,"dungeon",1]]:continue
			if k is int and k in [Debt182.KEY] and entry not in [[22,"market",0],[22,"market",1]]:continue
			if k is int and k in [Pledge180.KEY,Durin181.KEY,Debt182.TRACE] and entry not in [[22,"city",0],[22,"city",1]]:continue
			if k is int and k==Nata177.KEY and entry not in [[21,"inn",0],[21,"inn",1]]:continue
			if k is int and k==Nata177.TRACE and entry not in [[21,"cellar",0],[21,"cellar",1]]:continue
			if k is int and k==Ray178.TRACE and entry not in [[21,"forge",0],[21,"forge",1]]:continue
			if k is int and k in [Ray178.KEY,Call179.KEY,Call179.TRACE,Star174.KEY,Star174.TRACE,Crew175.KEY,Sand176.KEY,Sand176.TRACE] and entry not in [[21,"city",0],[21,"city",1]]:continue
			if k is int and k==Crew175.TRACE and entry not in [[21,"dungeon",0],[21,"dungeon",1]]:continue
			if k is int and k==Dispatch171.KEY and entry not in [[7,"city",0],[7,"city",1]]:continue
			if k is int and k==Dispatch171.TRACE and entry not in [[7,"castle",0],[7,"castle",1]]:continue
			if k is int and k in [Cloak172.KEY,Rescue173.KEY,Rescue173.TRACE] and entry not in [[21,"dungeon",0],[21,"dungeon",1]]:continue
			if k is int and k==Cloak172.TRACE and entry not in [[21,"forge",0],[21,"forge",1]]:continue
			if k is int and k==Kitchen168.KEY and entry not in [[16,"castle",0],[16,"castle",1]]:continue
			if k is int and k==Kitchen168.TRACE and entry not in [[16,"cellar",0],[16,"cellar",1]]:continue
			if k is int and k in [Flood169.KEY,Tide170.KEY,Strand170.KEY] and entry not in [[7,"city",0],[7,"city",1]]:continue
			if k is int and k==Bell169.KEY and entry not in [[7,"dungeon",0],[7,"dungeon",1]]:continue
			if k is int and k in [Shoring167.KEY,Shoring167.TRACE] and entry not in [[16,"dungeon",0],[16,"dungeon",1]]:continue
			if k is int and k in Ward164.ROOMS and entry not in [[16,Ward164.ROOMS[k],0],[16,Ward164.ROOMS[k],1]]:continue
			if k is int and k==Hearth165.KEY and entry not in [[16,"temple",0],[16,"temple",1]]:continue
			if k is int and k==Choir166.KEY and entry not in [[16,"city",0],[16,"city",1]]:continue
			if k is int and k==Twin.KEY and entry not in [[10,"city",0],[10,"city",1]]:continue
			if k is int and k==Ticket.KEY and entry not in [[18,"inn",0],[18,"inn",1]]:continue
			if k is int and k==Snare.KEY and entry not in [[3,"city",0],[3,"city",1]]:continue
			if k is int and k in [Pin.KEY,Acid.KEY,Leash.KEY] and entry not in [[10,"dungeon",0],[10,"dungeon",1]]:continue
			if k is int and k==Winch.KEY and entry not in [[32,"dungeon",0],[32,"dungeon",1]]:continue
			if k is int and k==Cradle160.KEY and entry not in [[32,"city",0],[32,"city",1]]:continue
			if k is int and k in [Smith.KEY,Glass163.KEY] and entry not in [[10,"forge",0],[10,"forge",1]]:continue
			if k is int and k==Trade.KEY and entry not in [[3,"market",0],[3,"market",1]]:continue
			if k is int and k==Copper.KEY and entry not in [[3,"city",0],[3,"city",1]]:continue
			if k is int and k==Trail154.KEY and entry not in [[3,"city",0],[3,"city",1]]:continue
			if k is int and k==Sluice.KEY and entry not in [[10,"dungeon",0],[10,"dungeon",1]]:continue
			if k is int and k==Foam.KEY and entry not in [[10,"city",0],[10,"city",1]]:continue
			if k is int and k==Manifest.KEY and entry not in [[3,"dungeon",0],[3,"dungeon",1]]:continue
			if k is int and k==Sediment.KEY and entry not in [[3,"dungeon",0],[3,"dungeon",1]]:continue
			if k is int and k==Scent.KEY and entry not in [[2,"dungeon",0],[2,"dungeon",1]]:continue
			if k is int and k==Lower.KEY and entry not in [[2,"dungeon",0],[2,"dungeon",1]]:continue
			if k is int and k==Paw.KEY and entry not in [[2,"city",0],[2,"city",1]]:continue
			if k is int and k==Ring.KEY and entry not in [[2,"city",0],[2,"city",1]]:continue
			if k is int and k==Relief.KEY and entry not in [[2,"city",0],[2,"city",1]]:continue
			if k is int and k==Flash.KEY and entry not in [[2,"dungeon",0],[2,"dungeon",1]]:continue
			if k is int and k==Chrono.KEY and entry not in [[20,"dungeon",0],[20,"dungeon",1]]:continue
			if k is int and k==Yesterday.KEY and entry not in [[20,"city",0],[20,"city",1]]:continue
			if k is int and k==Pillar.KEY and entry not in [[33,"city",0],[33,"city",1]]:continue
			if k is int and k==Pillar.TRACE and entry not in [[33,"dungeon",0],[33,"dungeon",1]]:continue
			if k is int and k==Lock148.KEY and entry not in [[18,"dungeon",0],[18,"dungeon",1]]:continue
			if k is int and k==Prism.KEY and entry not in [[33,"temple",0],[33,"temple",1]]:continue
			if k is int and k in [Ladder.KEY,Tackle.KEY,Sprout.KEY] and entry not in [[33,"city",0],[33,"city",1]]:continue
			if k is int and k==Ward.KEY and entry not in [[18,"city",0],[18,"city",1]]:continue
			if k is int and k==Slope.KEY and entry not in [[18,"city",0],[18,"city",1]]:continue
			if k is int and k in [Jade.RECORD,Jade.TRACE] and entry not in [[33,"dungeon",0],[33,"dungeon",1]]:continue
			if k is int and k==Reserve.RECORD and entry not in [[33,"dungeon",0],[33,"dungeon",1]]:continue
			if k is int and k==Nest.CORE and entry not in [[18,"dungeon",0],[18,"dungeon",1]]:continue
			if k is int and k==Nest.RIM and entry not in [[18,"forge",0],[18,"forge",1]]:continue
			if k is int and k==Crutch.KEY and entry not in [[18,"house",0],[18,"house",1]]:continue
			if k is int and k==Loom.KEY and entry not in [[18,"city",0],[18,"city",1]]:continue
			if k is int and k==Loom.TRACE and entry not in [[18,"dungeon",0],[18,"dungeon",1]]:continue
			if k is int and k==Keyring.KEY and entry not in [[18,"inn",0],[18,"inn",1]]:continue
			if k is int and k==Quiver.RECORD and entry not in [[18,"city",0],[18,"city",1]]:continue
			if k is int and k==Quiver.TRACE and entry not in [[18,"dungeon",0],[18,"dungeon",1]]:continue
			if k is int and k==Edge.KEY and entry not in [[12,"city",0],[12,"city",1]]:continue
			if k is int and k==Edge.RACK and entry not in [[12,"temple",0],[12,"temple",1]]:continue
			if k is int and k==Hoist.DRIVE and entry not in [[12,"forge",0],[12,"forge",1]]:continue
			if k is int and k==Hoist.OIL and entry not in [[12,"market",0],[12,"market",1]]:continue
			if k is int and k==Hoist.PLEDGE and entry not in [[12,"house",0],[12,"cellar",1]]:continue
			if k is int and k==Captive.DRIVE and entry not in [[30,"forge",0],[30,"forge",1]]:continue
			if k is int and k==Captive.SHADOW and entry not in [[30,"castle",0],[30,"castle",1]]:continue
			if k is int and k==Order133.RECORD and entry not in [[30,"dungeon",0],[30,"dungeon",1]]:continue
			if k is int and k==Hearth132.COAL and entry not in [[13,"city",0],[13,"city",1]]:continue
			if k is int and k==Hearth132.RECORD and entry not in [[13,"temple",0],[13,"temple",1]]:continue
			if k is int and k==Ratchet131.KEY and entry not in [[13,"dungeon",0],[13,"dungeon",1]]:continue
			if k is int and k==Echo130.WATCH and entry not in [[13,"dungeon",0],[13,"dungeon",1]]:continue
			if k is int and k==Echo130.RECORD and entry not in [[13,"dungeon",0],[13,"dungeon",1]]:continue
			if k is int and k==Bear129.HONEY and entry not in [[13,"city",0],[13,"city",1]]:continue
			if k is int and k==Bear129.LOG and entry not in [[13,"dungeon",0],[13,"dungeon",1]]:continue
			if k is int and k==Vein128.TRACE and entry not in [[13,"dungeon",0],[13,"dungeon",1]]:continue
			if k is int and k==Vein128.RECORD and entry not in [[13,"city",0],[13,"city",1]]:continue
			if k is int and k==Shadow127.KEY and entry not in [[31,"city",0],[31,"city",1]]:continue
			if k is int and k==Dome126.BENCH and entry!=[31,"cellar",0]:continue
			if k is int and k==Dome126.CELL and entry not in [[31,"dungeon",0],[31,"dungeon",1]]:continue
			if k is int and k==Axle125.LIST and entry not in [[31,"castle",0],[31,"castle",1]]:continue
			if k is int and k==Axle125.FORGE and entry not in [[31,"forge",0],[31,"forge",1]]:continue
			if k is int and k==Wall124.LENS and entry not in [[18,"dungeon",0],[18,"dungeon",1]]:continue
			if k is int and k==Wall124.LOG and entry not in [[18,"city",0],[18,"city",1]]:continue
			if k is int and k==Cask123.RECORD and entry not in [[18,"dungeon",0],[18,"dungeon",1]]:continue
			if k is int and k==Cask123.MARKET and entry not in [[18,"market",0],[18,"market",1]]:continue
			if k is int and k==Ink122.RECORD and entry not in [[18,"dungeon",0],[18,"dungeon",1]]:continue
			if k is int and k==Ember121.CUP and entry not in [[18,"temple",0],[18,"temple",1]]:continue
			if k is int and k==Clock120.BELL and entry not in [[18,"temple",0],[18,"temple",1]]:continue
			if k is int and k==Clock120.LITTER and entry not in [[18,"house",0],[18,"house",1]]:continue
			if k is int and k==Glass119.RECORD and entry not in [[30,"dungeon",0],[30,"dungeon",1]]:continue
			if k is int and k==Ring118.RECORD and entry not in [[30,"dungeon",0],[30,"dungeon",1]]:continue
			if k is int and k==Exit117.LATCH and entry not in [[15,"dungeon",0],[15,"dungeon",1]]:continue
			if k is int and k==Seal116.PRESS and entry not in [[18,"temple",0],[18,"temple",1]]:continue
			if k is int and k==Seal116.SEAL and entry not in [[18,"dungeon",0],[18,"dungeon",1]]:continue
			if k is int and k==Photo115.TRACE and entry not in [[27,"dungeon",0],[27,"dungeon",1]]:continue
			if k is int and k==Photo115.CELLAR and entry not in [[27,"cellar",0],[27,"cellar",1]]:continue
			if k is int and k==Breach114.ASH and entry not in [[0,"city",0],[0,"city",1]]:continue
			if k is int and k==Breach114.RECORD and entry not in [[0,"dungeon",0],[0,"dungeon",1]]:continue
			if k is int and k==Table113.ROOM and entry not in [[0,"house",0],[0,"house",1]]:continue
			if k is int and k==Stairs112.TEMPLE and entry not in [[18,"temple",0],[18,"temple",1]]:continue
			if k is int and k==Tally110.MARKET and entry not in [[14,"market",0],[14,"market",1]]:continue
			if k is int and k==Tally110.TRACE and entry not in [[14,"city",0],[14,"city",1]]:continue
			if k is int and k==Mirror109.FORGE and entry not in [[30,"forge",0],[30,"forge",1]]:continue
			if k is int and k==Tuzik108.KEY and entry not in [[30,"city",0],[30,"city",1]]:continue
			if k is int and k==Pact107.KEY and entry not in [[30,"castle",0],[30,"castle",1]]:continue
			if k is int and k==Voice105.MAIN and entry not in [[30,"city",0],[30,"city",1]]:continue
			if k is int and k==Voice105.TEMPLE and entry not in [[30,"temple",0],[30,"temple",1]]:continue
			if k is int and k==Gates102.KEY and entry not in [[30,"city",0],[30,"city",1]]:continue
			if k is int and k==Pledge100.KEY and entry not in [[17,"city",0],[17,"house",1]]:continue
			if k is int and k==Arch100.KEY and entry not in [[17,"dungeon",0],[17,"dungeon",1]]:continue
			if k is int and k==Span99.KEY and entry not in [[17,"city",0],[17,"city",1]]:continue
			if k is int and k==Span99.BOLT and entry not in [[17,"forge",0],[17,"forge",1]]:continue
			if k is int and k==Courier98.KEY and entry not in [[17,"city",0],[17,"city",1]]:continue
			if k is int and k==Walls97.KEY and entry not in [[15,"castle",0],[15,"castle",1]]:continue
			if k is int and k in [Wedge96.KEY,Wedge96.TRACE] and entry not in [[15,"city",0],[15,"city",1]]:continue
			if k is int and k==Charter94.KEY and entry not in [[16,"castle",0],[16,"castle",1]]:continue
			if k is int and k==Garden93.POT and entry not in [[32,"temple",0],[32,"temple",1]]:continue
			if k is int and k==Fragment92.KEY and entry not in [[18,"forge",0],[18,"forge",1]]:continue
			if k is int and k==Mould91.KEY and entry not in [[18,"temple",0],[18,"temple",1]]:continue
			if k is int and k==Stamp90.HAMMER and entry not in [[12,"forge",0],[12,"forge",1]]:continue
			if k is int and k==Heart89.KEY and entry not in [[10,"dungeon",0],[10,"dungeon",1]]:continue
			if k is int and k==Bell88.KEY and entry not in [[3,"temple",0],[3,"temple",1]]:continue
			if k is int and k in [Clay86.KEY,Clay86.TRACE] and entry not in [[10,"city",0],[10,"city",1]]:continue
			if k is int and k in [Rain85.KEY,Rain85.MATS] and entry not in [[10,"city",0],[10,"city",1]]:continue
			if k is int and k==Well84.KEY and entry not in [[7,"city",0],[7,"city",1]]:continue
			if k is int and k==Well84.FLASK and entry not in [[7,"market",0],[7,"market",1]]:continue
			if k is int and k==Cradle83.FORGE and entry not in [[13,"forge",0],[13,"forge",1]]:continue
			if k is int and k==Dana82.ORDER and entry not in [[35,"castle",0],[35,"castle",1]]:continue
			if k is int and k==Formation81.KEY and entry not in [[35,"city",0],[35,"city",1]]:continue
			if k is int and k==Palms80.KEY and entry not in [[35,"city",0],[35,"city",1]]:continue
			if k is int and k==Parcel79.KEY and entry not in [[16,"market",0],[16,"market",1]]:continue
			if k is int and k==Parcel79.JUG and entry not in [[16,"house",0],[16,"house",1]]:continue
			if k is int and k==Clutch78.KEY and entry not in [[13,"dungeon",0],[13,"dungeon",1]]:continue
			if k is int and k==Bagh77.KEY and entry not in [[13,"dungeon",0],[13,"dungeon",1]]:continue
			if k is int and k==Jade76.KEY and entry not in [[33,"castle",0],[33,"castle",1]]:continue
			if k is int and k==Pledge75.KEY and entry not in [[13,"temple",0],[13,"forge",1]]:continue
			if k is int and k==Mirror75.KEY and entry not in [[13,"dungeon",0],[13,"dungeon",1]]:continue
			if k is int and k==Portal70.KEY and entry not in [[7,"city",0],[7,"city",1]]:continue
			if k is int and k==Gate69.METHOD and entry not in [[7,"castle",0],[7,"castle",1]]:continue
			if k is int and k==Landing.WORK and entry not in [[7,"city",0],[7,"city",1]]:continue
			if k is int and k==Mantle.CASE and entry not in [[7,"house",0],[7,"house",1]]:continue
			if k is int and k==Durin.ID and entry not in [[17,"forge",0],[17,"forge",1]]:continue
			if k is int and k>=68 and k<1080 and entry is Array and entry.size()==3 and entry[0] is int and entry[0] in range(36) and entry[1] is String and (LABEL.has(entry[1]) or k in [Snow186.KEY,Unicorn188.TRACE,Trail192.KEY,Wing201.KEY,Tail203.KEY,Pier204.TRACE]) and entry[2] is int and entry[2] in [0,1]:history[k]=entry

	# Up to DEV53, the sketch and the oath shared 458. Only the
	# dungeon entry is a sketch. Prefer a validated new record.
	if history.has(458):
		var old:Array=history[458]
		if old[0]!=0 or old[1] not in ["inn","house"]:
			if old[0]==0 and old[1]=="dungeon" and not history.has(Breach114.RECORD):
				history[Breach114.RECORD]=old
			history.erase(458)

func key(s)->int:
	return 4*s.current()+(1 if s.tracing else (2 if s.oath else (3 if s.scout else 0)))

func venue(s)->String:
	if EVAC_ROOMS.has(key(s)) or NORTH_ROOMS.has(key(s)):return ""
	if Chain189.live(s) or Ribbon190.live(s) or Wagon191.live(s) or Trail192.live(s) or Lait193.live(s):return ""
	if Snow186.live(s) or Hound187.live(s) or Unicorn188.live(s):return ""
	if Cart183.live(s) or Pass184.live(s) or Refuge185.live(s):return ""
	if Frame180.live(s) or Durin181.live(s) or Debt182.live(s) or Pledge180.live(s) or Nata177.live(s) or Ray178.live(s) or Call179.live(s) or Star174.live(s) or Crew175.live(s) or Sand176.live(s) or Dispatch171.live(s) or Cloak172.live(s) or Rescue173.live(s) or Tide170.live(s) or Strand170.live(s) or Kitchen168.live(s) or Flood169.live(s) or Bell169.live(s) or Shoring167.live(s) or Ward164.live(s) or Hearth165.live(s) or Choir166.live(s):return ""
	if Leash.live(s) or Glass163.live(s):return ""
	if Pin.live(s) or Acid.live(s):return ""
	if Cradle160.live(s):return ""
	if Smith.live(s):return ""
	if Foam.live(s) or Sluice.live(s):return ""
	if Trade.live(s) or Manifest.live(s):return ""
	if Sediment.live(s) or Scent.live(s) or Lower.live(s) or Flash.live(s):return ""
	if Chrono.live(s):return ""
	if Pillar.live(s):return ""
	if Lock148.live(s):return ""
	if Jade.live(s):return ""
	if Order133.live(s):return ""
	if Echo130.live(s):return ""
	if Glass119.live(s):return ""
	if key(s)==Bagh77.KEY:return ""
	if s.current()==57 and s.field.playing(s):return ""
	if s.current()==60 and s.field.playing(s):return ""
	if s.current()==65 and s.field.playing(s):return ""
	if s.current()==61 and s.field.playing(s):return ""
	if s.current()==63 and s.field.playing(s):return ""
	if s.current()==50 and s.field.playing(s):return ""
	if s.current()==42 and s.field.playing(s):return ""
	if s.current()==45 and s.field.playing(s) and not s.field.fang.finished:return ""
	if s.current()==30 and s.field.playing(s):return ""
	if s.current()==22 and s.field.playing(s) and s.field.older.phase>=s.field.Older.DECIDE:return ""
	if not s.active or s.current()<17 or s.finished() or s.receipt or s.ready():return ""
	match s.goal()[0]:
		"room":return s.detail()
		"city","dungeon":return s.goal()[0]
	return ""

func applies(s,l)->bool:
	if Cordon.live(s):return Cordon.available(l)
	return l.active and venue(s)==l.kind and l.kind in LABEL and l.region==s.goal()[1] and not l.vault and not l.annex and (l.kind!="dungeon" or l.level==0)

func here(s)->bool:
	if Chrono.here(s):return true
	if Pillar.here(s):return true
	if venue(s)=="":return false
	var l=s.g.locals
	return applies(s,l) and l.near(SITE) and l.sites[SITE].case_id==key(s) and (not l.hostile() or not l.danger())

func spot(l)->Vector2:
	var fallback:Vector2=l.data.start
	var best:=0.
	for radius in [4.7,3.6,5.9,2.9,7.4,2.1]:
		for j in 24:
			var p:Vector2=l.data.start+Vector2.RIGHT.rotated((j+l.region)*TAU/24.)*radius
			if not l.valid(p,.51) or not l.clear_path(l.data.start,p,.39):continue
			var space:=9.
			for k in l.sites:
				if k!=SITE:space=minf(space,p.distance_squared_to(l.sites[k].pos))
			if l.kind=="dungeon":
				for t in l.data.traps:space=minf(space,p.distance_squared_to(t))
			if space>4.84:return p
			if space>best:
				best=space
				fallback=p
	return fallback

func install(l):
	if not l.active or not LABEL.has(l.kind) or l.annex or l.vault or (l.kind=="dungeon" and l.level!=0):return
	var s=l.g.saga
	Heart89.install(l)
	Bagh77.install(l)
	Parcel79.install(l)
	Palms80.install(l)
	Dana82.install(l)
	Rain85.after(l)
	Wedge96.after(l)
	Courier98.install(l)
	Arch100.install(l)
	Pledge100.install(l)
	Tuzik108.place(l)
	Mirror109.place(l)
	Price.place(l)
	Tally110.install(l)
	var doing:=applies(s,l)
	var id:=-1
	var result:=-1
	if doing:id=key(s)
	else:
		for k in history:
			if not EVAC_ROOMS.has(k) and not NORTH_ROOMS.has(k) and not STATUE_ROOMS.has(k) and k not in [Snow186.KEY,Snow186.TRACE,Hound187.KEY,Hound187.TRACE,Unicorn188.KEY,Unicorn188.TRACE,Cart183.KEY,Cart183.TRACE,Pass184.KEY,Pass184.TRACE,Refuge185.KEY,Refuge185.TRACE,Frame180.KEY,Frame180.TRACE,Durin181.KEY,Durin181.TRACE,Debt182.KEY,Debt182.TRACE,Pledge180.KEY,Nata177.KEY,Nata177.TRACE,Ray178.KEY,Ray178.TRACE,Call179.KEY,Call179.TRACE,Star174.KEY,Star174.TRACE,Crew175.KEY,Crew175.TRACE,Sand176.KEY,Sand176.TRACE,Dispatch171.KEY,Dispatch171.TRACE,Cloak172.KEY,Cloak172.TRACE,Rescue173.KEY,Rescue173.TRACE,Tide170.KEY,Strand170.KEY,Kitchen168.KEY,Kitchen168.TRACE,Flood169.KEY,Bell169.KEY,Shoring167.KEY,Shoring167.TRACE,Ward164.KEY,Ward164.TRACE,Ward164.WEB,Ward164.BEAT,Hearth165.KEY,Choir166.KEY,Twin.KEY,Leash.KEY,Glass163.KEY,Pin.KEY,Acid.KEY,Winch.KEY,Cradle160.KEY,Smith.KEY,Sluice.KEY,Foam.KEY,Manifest.KEY,Trade.KEY,Snare.KEY,Copper.KEY,Trail154.KEY,Sediment.KEY,Paw.KEY,Scent.KEY,Ring.KEY,Lower.KEY,Relief.KEY,Flash.KEY,Chrono.KEY,Yesterday.KEY,Pillar.KEY,Pillar.TRACE,Lock148.KEY,Landing.WORK,Gate69.METHOD,Portal70.KEY,Bagh77.KEY,Clutch78.KEY,Formation81.KEY,Well84.KEY,Rain85.KEY,Rain85.MATS,Clay86.KEY,Clay86.TRACE,Wedge96.KEY,Wedge96.TRACE,Courier98.KEY,Span99.KEY,Arch100.KEY,Tuzik108.KEY,Tally110.TRACE,Breach114.RECORD,Breach114.ASH,Photo115.TRACE,Seal116.SEAL,Exit117.LATCH,Ring118.RECORD,Glass119.RECORD,Ink122.RECORD,Cask123.RECORD,Wall124.LENS,Dome126.CELL,Shadow127.KEY,Vein128.RECORD,Vein128.TRACE,Bear129.LOG,Bear129.HONEY,Echo130.RECORD,Echo130.WATCH,Ratchet131.KEY,Hearth132.COAL,Order133.RECORD,Edge.KEY,Quiver.RECORD,Quiver.TRACE,Slope.KEY,Tackle.KEY,Sprout.KEY,Loom.KEY,Loom.TRACE,Nest.CORE,Jade.RECORD,Jade.TRACE,Reserve.RECORD] and (k!=Pledge100.KEY or l.kind=="house") and history[k][0]==l.region and history[k][1]==l.kind and k>id and (k<4*s.answers.size() or (k in [Bell88.KEY,Heart89.KEY,Stamp90.HAMMER,Mould91.KEY,Fragment92.KEY,Garden93.POT,Charter94.KEY,Walls97.KEY,Span99.BOLT] and s.current()==floori(k/4.))):
				id=k
				result=history[k][2]
		if id<Stairs112.CASTLE and l.kind=="castle" and l.region==Stairs112.REGION and Stairs112.outcome(s)>=0:
			id=Stairs112.CASTLE
			result=Stairs112.outcome(s)
		if id<Cordon.CASE and history.has(Cordon.CASE) and s.answers.size()>29 and Cordon.available(l):
			var outcome:int=history[Cordon.CASE][2]
			if l.kind in ["city","inn","market" if outcome==0 else "castle"]:
				id=Cordon.CASE
				result=outcome
		if l.region==17 and s.current()==53 and not s.receipt:
			if l.kind=="cellar" and s.main_count and history.has(Freight.DEPOT):
				id=Freight.DEPOT
				result=history[id][2]
			if l.kind=="market" and s.decision>=0 and history.has(Freight.FAIR):
				id=Freight.FAIR
				result=s.decision
	if l.sites.has(SITE):
		var old:Dictionary=l.sites[SITE]
		if id==old.case_id and result==old.result:
			if l.kind=="dungeon":Mirror75.install(self,l,id,result,old.pos)
			return
		notice=""
		if old.case_id in Freight.KEYS and l.target==SITE:l.stop()
		if old.case_id==Mould91.KEY:Mould91.clear_tools(l)
		if old.case_id==Walls97.KEY:Walls97.clear_tools(l)
		old.node.free()
		l.sites.erase(SITE)
	if id<0:
		if l.kind=="dungeon":Mirror75.install(self,l,id,result,Vector2.ZERO)
		return
	var at:=Freight.site(self,s,id,result) if id in Freight.KEYS else spot(l)
	if id==Throne.CASE:at=Throne.STONE
	if id==Mould91.KEY:at=Mould91.TABLE
	if id==Walls97.KEY:at=Vector2(0.,1.6)
	if id==Parcel79.KEY:at=Parcel79.table(l,at)
	var prop:=MeshInstance3D.new()
	prop.name="Evidence34"
	if id in Freight.KEYS:prop.mesh=Freight.Art.new().exhibit(id,Freight.phase(self),result)
	elif id==Mantle.CASE:prop.mesh=Mantle.Rack.new().build(result,s.traces.get(67,-1) if result>=0 else -1)
	elif id==Throne.CASE:prop.mesh=Throne.Art.new().veil(result)
	elif id==Ticket.KEY:prop.mesh=Ticket.Art.new().token(result)
	elif id==Prism.KEY:prop.mesh=Prism.Art.new().lens(result)
	elif id==Ladder.KEY:prop.mesh=Ladder.Art.new().token(result)
	elif id==Ward.KEY:prop.mesh=Ward.Art.new().token(result)
	elif id==Price.RECORD:prop.mesh=Charter94.Art.new().desk(result)
	elif id==Nest.RIM:prop.mesh=Nest.Art.new().anvil(result,progress.get(Nest.RIM,0))
	elif id==Crutch.KEY:prop.mesh=Crutch.Art.new().rack(result,progress.get(Crutch.KEY,0),Crutch.edge(s))
	elif id==Keyring.KEY:prop.mesh=Keyring.Art.new().rack(result)
	elif id==Edge.RACK:prop.mesh=Edge.Art.new().stand(result)
	elif id in Hoist.KEYS:prop.mesh=Hoist.Art.new().build(id,result,l.kind=="house")
	elif id in [Captive.DRIVE,Captive.SHADOW]:prop.mesh=Captive.Art.new().exhibit(id,result)
	elif id==Hearth132.RECORD:prop.mesh=Hearth132.Art.new().firepit(result)
	elif id==Dome126.BENCH:prop.mesh=Dome126.Art.new().field_unit(false,result)
	elif id in [Axle125.LIST,Axle125.FORGE]:prop.mesh=Axle125.Art.new().wagon(id==Axle125.FORGE,result)
	elif id==Wall124.LOG:prop.mesh=Wall124.Art.new().signal_post(result,true)
	elif id==Cask123.MARKET:prop.mesh=Cask123.Art.new().sacks(result)
	elif id==Ember121.CUP:prop.mesh=Ember121.Art.new().shell(result)
	elif id in [Clock120.BELL,Clock120.LITTER]:prop.mesh=Clock120.Art.new().furnish(id==Clock120.LITTER,result)
	elif id==Seal116.PRESS:prop.mesh=Seal116.Art.new().press(result)
	elif id==Photo115.CELLAR:prop.mesh=Photo115.Art.new().wall(result)
	elif id==Table113.ROOM:prop.mesh=Table113.Art.new().table(result)
	elif id in [Stairs112.CASTLE,Stairs112.TEMPLE]:prop.mesh=Stairs112.Art.new().stand(id==Stairs112.TEMPLE,result)
	elif id==Tally110.MARKET:prop.mesh=Tally110.Art.new().market(result)
	elif id in [Mirror109.CASTLE,Mirror109.FORGE]:prop.mesh=Mirror109.Art.new().bench(result)
	elif id==Pact107.KEY:prop.mesh=Pact107.Art.new().pact(result)
	elif id in [Voice105.MAIN,Voice105.TEMPLE]:
		var picked:=result
		if result>=0 and s.answers.size()>Voice105.ID:
			picked=s.traces.get(Voice105.ID,result) if id==Voice105.TEMPLE else clampi(s.answers[Voice105.ID],0,1)
		prop.mesh=Voice105.Art.new().vessel(id==Voice105.TEMPLE,picked)
	elif id==Pledge100.KEY:prop.mesh=Pledge100.Art.new().fixture(1,result>=0)
	elif id==Span99.BOLT:prop.mesh=Span99.Art.new().joint(maxi(0,result),2 if result>=0 else -1)
	elif id==Walls97.KEY:prop.mesh=Walls97.Art.new().shield(result)
	elif id==Charter94.KEY:prop.mesh=Charter94.Art.new().desk(result)
	elif id==Garden93.POT:prop.mesh=Garden93.Art.new().build(2,result)
	elif id==Fragment92.KEY:prop.mesh=Fragment92.Art.new().bench(0,result)
	elif id==Mould91.KEY:prop.mesh=Mould91.Art.new().tray(result)
	elif id==Stamp90.HAMMER:prop.mesh=Stamp90.Art.new().bench(2,result)
	elif id==Heart89.KEY:prop.mesh=Heart89.Art.new().build(2,result)
	elif id==Bell88.KEY:prop.mesh=Bell88.Art.new().build(result)
	elif id==Well84.FLASK:prop.mesh=Well84.Art.new().stand(result)
	elif id==Cradle83.FORGE:prop.mesh=Cradle83.Art.new().build(true,result,-1)
	elif id==Dana82.ORDER:prop.mesh=Dana82.Art.new().order(result)
	elif id==Palms80.KEY:prop.mesh=Palms80.Art.new().board(result)
	elif id in [Parcel79.KEY,Parcel79.JUG]:prop.mesh=Parcel79.Art.new().exhibit(id==Parcel79.JUG,result,Parcel79.side(s))
	elif id==Jade76.KEY:prop.mesh=Jade76.Art.new().build(result)
	elif id==Pledge75.KEY:prop.mesh=Pledge75.Art.new().frame75(Pledge75.side(s) if result<0 else result,result>=0)
	elif id==Mirror75.KEY:prop.mesh=Mirror75.Art.new().build(result)
	elif id==Lathe74.KEY:prop.mesh=Lathe74.Art.new().build(result,true)
	elif id==Roll73.KEY:prop.mesh=Roll73.Art.new().build(result)
	elif id==Bianca72.KEY:prop.mesh=Bianca72.Art.new().build(result)
	elif id==145:prop.mesh=s.field.Wardrobe.Art.new().build("mitten",result,0)
	elif id==189:prop.mesh=s.field.Promise47.Art.new().duct(result)
	elif id==Durin.ID:prop.mesh=Durin.Stand.new().build(result)
	elif id==261:prop.mesh=s.field.Sap.Art.new().saw(s.field.sap.mask(self,s),result)
	elif id==249:prop.mesh=s.field.Blade.Art.new().vice(s.field.blade.bench(self,s),result)
	elif id==253:prop.mesh=s.field.Satchel.Art.new().writ(result)
	elif id==217:prop.mesh=s.field.Lena.Art.new().tray(result)
	elif id==229:prop.mesh=s.field.Doc.Art.new().tower(result,s.field.doc.setup(self))
	elif id==169:prop.mesh=s.field.Claw.Art.new().pin(result)
	elif id in Shadows.TITLE:prop.mesh=Shadows.Art.new().bench(id,result)
	elif id in Dust.TITLE:prop.mesh=Dust.Exhibit.new().build(id,result)
	elif id in Night.TITLE:prop.mesh=Night.Exhibit.new().build(id,result)
	elif id==Cordon.CASE:prop.mesh=Cordon.Post.new().build(l.kind,result)
	else:prop.mesh=Circle.Altar.new().build(result,s.traces.get(26,-1) if result>=0 else -1) if id==Circle.CASE else Bench.new().build(l.kind,result,id)
	prop.material_override=l.hollows._material if l.kind=="dungeon" else l.streets._material._material
	prop.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	prop.position=Vector3(at.x,0.,at.y)
	l.root.add_child(prop)
	if id==Parcel79.KEY and doing:Parcel79.actor(l,prop,at)
	var title:String=LABEL[l.kind] if doing else ("Укрытие свидетеля" if result==0 else "Выписка дозора")
	if id==Cordon.CASE:title=Cordon.PLACES[l.kind] if doing else Cordon.NAMES[result]
	if id in Freight.KEYS:
		Freight.decorate(self,l,prop,id,result)
		title=Freight.label(self,id) if doing else Freight.AFTER[id][result]
	if id==Throne.CASE:
		Throne.add(self,l,prop,result)
		title="Ткань на месте трона" if doing else Throne.END[s.answers[58]]
	if id==Arch100.KEY:title="Крепления Радужного моста"
	if id==Pledge100.KEY:title=Pledge100.LABELS[1]
	if id==Span99.BOLT:title=Span99.BOLT_TITLE if doing else Span99.BOLT_AFTER[result]
	if id==Ticket.KEY:title=Ticket.TITLE if doing else Ticket.NAMES[result]
	if id==Prism.KEY:title=Prism.TITLE if doing else Prism.NAMES[result]
	if id==Ladder.KEY:title="Носилки дозора" if result==0 else "Багор вожака"
	if id==Ward.KEY:title="Обод Дурина"
	if id==Price.RECORD:title="Стол писаря · сверка расписок"
	if id==Nest.RIM:title="Сломанный обод" if doing else "Обод купола"
	if id==Crutch.KEY:title="Костыли у порога"
	if id==Keyring.KEY:title="Ключница трактирщика"
	if id==Edge.RACK:title="Стойка Святого Круга"
	if id in Hoist.KEYS:title=Hoist.title(s,id)
	if id in [Captive.DRIVE,Captive.SHADOW]:title=Captive.TITLES[int(id==Captive.SHADOW)]
	if id==Hearth132.RECORD:title=Hearth132.TITLE
	if id==Dome126.BENCH:title="Ведомость куполов"
	if id in [Axle125.LIST,Axle125.FORGE]:title=Axle125.TITLES[int(id==Axle125.FORGE)]
	if id==Wall124.LOG:title="Запись с парапета"
	if id==Cask123.MARKET:title="Горькое зерно"
	if id==Ember121.CUP:title=Ember121.TITLE
	if id in [Clock120.BELL,Clock120.LITTER]:title=Clock120.TITLES[int(id==Clock120.LITTER)]
	if id==Seal116.PRESS:title="Запасной оттиск"
	if id==Photo115.CELLAR:title="Кладка на снимке"
	if id==Table113.ROOM:title=Table113.TITLE
	if id in [Stairs112.CASTLE,Stairs112.TEMPLE]:title=Stairs112.NAMES[int(id==Stairs112.TEMPLE)]
	if id==Tally110.MARKET:title=Tally110.MARKET_TITLE
	if id in [Mirror109.CASTLE,Mirror109.FORGE]:title=Mirror109.TITLE[int(id==Mirror109.FORGE)]
	if id==Pact107.KEY:title=Pact107.TITLE
	if id in [Voice105.MAIN,Voice105.TEMPLE]:title=Voice105.LABELS[int(id==Voice105.TEMPLE)]
	if id==Walls97.KEY:title=Walls97.TITLE if doing else Walls97.AFTER[result]
	if id==Charter94.KEY:title=Charter94.TITLE if doing else Charter94.AFTER[result]
	if id==Garden93.POT:title=Garden93.POT_TITLE if doing else Garden93.POT_AFTER[result]
	if id==Fragment92.KEY:title=Fragment92.TITLE if doing else Fragment92.NAMES[result]
	if id==Mould91.KEY:title=Mould91.TITLE if doing else Mould91.AFTER[result]
	if id==Stamp90.HAMMER:title=Stamp90.HAMMER_TITLE if doing else Stamp90.HAMMER_AFTER[result]
	if id==Heart89.KEY:title=Heart89.TITLE if doing else Heart89.AFTER[result]
	if id==Bell88.KEY:title=Bell88.TITLE if doing else Bell88.AFTER[result]
	if id==Well84.FLASK:title=Well84.FLASK_TITLE if doing else Well84.FLASK_AFTER[result]
	if id==Cradle83.FORGE:title=Cradle83.TITLE if doing else Cradle83.AFTER[result]
	if id==Dana82.ORDER:title=Dana82.NAME if doing else ["Приём прошений","Копия указа"][result]
	if id==Palms80.KEY:title=Palms80.TITLE if doing else Palms80.AFTER[result]
	if id==Parcel79.KEY:title=Parcel79.MAIN_TITLE if doing else Parcel79.AFTER[0][result]
	if id==Parcel79.JUG:title=Parcel79.JUG_TITLE if doing else Parcel79.AFTER[1][result]
	if id==Jade76.KEY:title=Jade76.TITLE if doing else Jade76.AFTER[result]
	if id==Pledge75.KEY:title=s.path(75)[1] if doing else Pledge75.LABELS[result]
	if id==Mirror75.KEY:title=Mirror75.TITLE if doing else Mirror75.AFTER[result]
	if id==Lathe74.KEY:title=Lathe74.TITLE if doing else Lathe74.AFTER[result]
	if id==Roll73.KEY:title=Roll73.TITLE if doing else Roll73.AFTER[result]
	if id==Bianca72.KEY:title=Bianca72.TITLE if doing else Bianca72.AFTER[result]
	if id==145:title="Детская рукавица" if doing else "Отложено для сестры"
	if id==189:title="Полая кладка" if doing else s.field.Promise47.TRACE[result]
	if id==Mantle.CASE:title="Плащ Вонга" if doing else Mantle.TITLES[result]
	if id==Durin.ID:title=Durin.NAME if doing else Durin.AFTER[result]
	if id==261:title="Сломанная пила" if doing else s.field.Sap.TOOLS[result]
	if id==249:title="Серебряная жилка" if doing else s.field.Blade.TRACE[result]
	if id==253:title="За голову Грыма" if doing else s.field.Satchel.TRACE[result]
	if id==217:title="Три чаши" if doing else s.field.Lena.TRACE[result]
	if id==229:title="Башня Доминошки" if doing else s.field.Doc.AFTER[result]
	if id==169:title="Треснувшая ось" if doing else s.field.Claw.PIN[result]
	if id==180 and result>=0 and s.field.choice.has(45):title=s.field.Fang.TITLES[45][s.field.choice[45]]
	if id in Shadows.TITLE:title=Shadows.TITLE[id] if doing else Shadows.AFTER[id][result]
	if id in Dust.TITLE:title=Dust.TITLE[id] if doing else Dust.AFTER[id][result]
	if id in Night.TITLE:title=Night.TITLE[id] if doing else Night.AFTER[id][result]
	if id==Circle.CASE:title=Circle.NAME if doing else Circle.NAME_END[result]
	l.sites[SITE]={"key":SITE,"title":title,"node":prop,"pos":at,"case_id":id,"result":result}
	if id==Mould91.KEY:Mould91.install(l)
	if id==Walls97.KEY:Walls97.install(l)
	if l.kind=="dungeon":Mirror75.install(self,l,id,result,at)

func use(l):
	if not l.near(SITE):return
	var s=l.g.saga
	var d:Dictionary=l.sites[SITE]
	if d.result>=0:
		var n:=floori(d.case_id/4.)
		var text:String=s.BOOK.CHAPTERS[n][0]
		if d.case_id in Freight.KEYS:text=Freight.LORE[d.case_id][d.result]
		elif d.case_id==Mantle.CASE:text=Mantle.return_line(s,d.result)
		elif d.case_id==Throne.CASE:text=Throne.AFTER[s.answers[58]]
		elif d.case_id==Ticket.KEY:text=Ticket.AFTER[d.result]
		elif d.case_id==Prism.KEY:text=Prism.AFTER[d.result]
		elif d.case_id==Ladder.KEY:text=Ladder.AFTER[d.result]
		elif d.case_id==Ward.KEY:text=Ward.AFTER[d.result]
		elif d.case_id==Nest.RIM:text=Nest.FORGE[d.result]
		elif d.case_id==Crutch.KEY:text=Crutch.AFTER[d.result]
		elif d.case_id==Keyring.KEY:text=Keyring.AFTER[d.result]
		elif d.case_id==Edge.RACK:text=Edge.RETURN[d.result]
		elif d.case_id in Hoist.KEYS:text=Hoist.result(d.case_id,d.result)
		elif d.case_id==Captive.DRIVE:text=Captive.DRIVE_END[d.result]
		elif d.case_id==Captive.SHADOW:text=Captive.SHADOW_END[d.result]
		elif d.case_id==Hearth132.RECORD:text=Hearth132.AFTER[d.result]
		elif d.case_id==Dome126.BENCH:text="Младкор отправил два купола. Три оставшихся заряда лежат у выхода."
		elif d.case_id==Axle125.LIST:text="Череп вычеркнул лишние ящики. Четыре повозки приняли шестнадцать."
		elif d.case_id==Axle125.FORGE:text=Axle125.RESULT[d.result]
		elif d.case_id==Wall124.LOG:text=Wall124.AFTER[d.result]
		elif d.case_id==Cask123.MARKET:text=Cask123.MARKET_OUTCOME[d.result]
		elif d.case_id==Ember121.CUP:text=Ember121.TRACE[d.result]
		elif d.case_id==Clock120.BELL:text=Clock120.LINES[d.result]
		elif d.case_id==Clock120.LITTER:text=Clock120.HOME[d.result]
		elif d.case_id==Seal116.PRESS:text=Seal116.LETTER[d.result]
		elif d.case_id==Photo115.CELLAR:text=Photo115.AFTER[d.result]
		elif d.case_id==Table113.ROOM:text=Table113.AFTER[d.result]
		elif d.case_id==Stairs112.CASTLE:text=Stairs112.HALL_AFTER[d.result]
		elif d.case_id==Stairs112.TEMPLE:text=Stairs112.PORCH_AFTER[d.result]
		elif d.case_id==Tally110.MARKET:text=Tally110.MARKET_AFTER[d.result]
		elif d.case_id==Mirror109.FORGE:text=Mirror109.FORGED[d.result]
		elif d.case_id==Pact107.KEY:text=Pact107.AFTER[d.result]
		elif d.case_id==Voice105.MAIN:text=Voice105.AFTER[clampi(s.answers[105],0,1)]
		elif d.case_id==Voice105.TEMPLE:text=Voice105.TRACE[s.traces.get(105,d.result)]
		elif d.case_id==Pledge100.KEY:text=Pledge100.AFTER[d.result]
		elif d.case_id==Span99.BOLT:text=Span99.REPORT[d.result]
		elif d.case_id==Walls97.KEY:text=Walls97.REPORT[d.result]
		elif d.case_id==Charter94.KEY:text=Charter94.REPORT[d.result]
		elif d.case_id==Garden93.POT:text=Garden93.POT_STORY[d.result]
		elif d.case_id==Fragment92.KEY:text=Fragment92.REPORT[d.result]
		elif d.case_id==Mould91.KEY:text=Mould91.GUIDE[d.result]
		elif d.case_id==Stamp90.HAMMER:text=Stamp90.HAMMER_REPORT[d.result]
		elif d.case_id==Heart89.KEY:text=Heart89.REPORT[d.result]
		elif d.case_id==Bell88.KEY:text=Bell88.REPORT[d.result]
		elif d.case_id==Well84.FLASK:text=Well84.FLASK_REPORT[d.result]
		elif d.case_id==Cradle83.FORGE:text=Cradle83.REPORT[d.result]
		elif d.case_id==Dana82.ORDER:text=Dana82.REPORT[d.result]
		elif d.case_id==Palms80.KEY:text=Palms80.REPORT[d.result]
		elif d.case_id==Parcel79.KEY:text=Parcel79.REPORT[d.result]
		elif d.case_id==Parcel79.JUG:text=Parcel79.JUG_REPORT[d.result]
		elif d.case_id==Jade76.KEY:text=Jade76.REPORT[d.result]
		elif d.case_id==Pledge75.KEY:text=Pledge75.OUTCOMES[d.result]
		elif d.case_id==Mirror75.KEY:text=Mirror75.REPORT[d.result]
		elif d.case_id==Lathe74.KEY:text=Lathe74.REPORT[d.result]
		elif d.case_id==Roll73.KEY:text=Roll73.REPORT[d.result]
		elif d.case_id==Bianca72.KEY:text=Bianca72.REPORT[d.result]
		elif d.case_id==145:text=s.field.Wardrobe.CUFF[d.result]
		elif d.case_id==Durin.ID:text=Durin.STORY[d.result]
		elif d.case_id==261:text=s.field.Sap.RETOLD[d.result]
		elif d.case_id==249:text=s.field.Blade.RETOLD[d.result]
		elif d.case_id==253:text=s.field.Satchel.LATER[d.result]
		elif d.case_id==217:text=s.field.Lena.ECHO[d.result]
		elif d.case_id==229:text=s.field.Doc.RETURN[d.result]
		elif d.case_id==169:text=s.field.Claw.PIN[d.result]
		elif d.case_id==180 and s.field.choice.has(45):text=s.field.Fang.LORE[45][s.field.choice[45]]
		elif d.case_id in Shadows.TITLE:text=Shadows.RETURN[d.case_id][d.result]
		elif d.case_id in Dust.TITLE:text=Dust.RETURN[d.case_id][d.result]
		elif d.case_id in Night.TITLE:text=Night.RETURN[d.case_id][d.result]
		elif d.case_id==Cordon.CASE:text=Cordon.LINE[d.result]
		elif n==26 and d.case_id==Circle.CASE:
			text=Circle.RESULT[d.result]
			if s.traces.has(26):text+=" "+["У лестницы теперь дежурит каменщик.","Меловая пыль выдала второй след."][s.traces[26]]
		elif n==19 and l.kind=="inn":
			text="Стол заслонили ширмой. Слуга теперь ночует дома." if d.result==0 else "На двери список караульных. Тех двоих больше не впускают."
		elif s.traces.has(n):text+="  ·  "+s.lead(n)[3+s.traces[n]]
		else:text+="  ·  "+("Записи под охраной хозяев" if d.result==0 else "Копия у дозора")
		l.g.note(text,5.)
	elif here(s):
		notice=""
		s.open()
		if d.case_id==Crutch.KEY and not progress.has(Crutch.KEY):l.g.trail.speech.say(l.g.trail,Crutch.VOICE,"Часовой")
		if d.case_id==Keyring.KEY and not progress.has(Keyring.KEY):l.g.trail.speech.say(l.g.trail,Keyring.VOICE,"Ученик гонца")
		if d.case_id==Parcel79.KEY and progress.get(Parcel79.KEY,0)==0:l.g.trail.speech.say(l.g.trail,Parcel79.TALK,"Анунах")
		if d.case_id==Mirror75.KEY and progress.get(Mirror75.KEY,0)==0:l.g.trail.speech.say(l.g.trail,Mirror75.TALK,"Багира")
		if d.case_id==Lathe74.KEY and progress.get(Lathe74.KEY,0)==0:l.g.trail.speech.say(l.g.trail,Lathe74.TALK,"Приблуда")
		if d.case_id==Roll73.KEY and progress.get(Roll73.KEY,0)==0:l.g.trail.speech.say(l.g.trail,Roll73.SPEECH,"Алексей")
		if d.case_id==Bianca72.KEY and phase(s)==0:l.g.trail.speech.say(l.g.trail,Bianca72.TALK,"Бьянка")
		if d.case_id==Mantle.CASE and Mantle.at(self)==0:l.g.trail.speech.say(l.g.trail,Mantle.SPEECH,"Оксана")
		if d.case_id==Throne.CASE and Throne.read(self)==0:l.g.trail.speech.say(l.g.trail,Throne.SAY,"Руата")
		if d.case_id==Freight.DEPOT and Freight.phase(self)==0:l.g.trail.speech.say(l.g.trail,Freight.SPOKEN,"Бэрримор")
		if d.case_id==Cordon.CASE and l.kind=="inn":l.g.trail.speech.say(l.g.trail,Cordon.TAALI,"Таали")
		if d.case_id==Circle.CASE:l.g.trail.speech.say(l.g.trail,Circle.TALK,"Акилум")

# Once the chapter is signed, the paper trail stays at the visited places.
func sign(s):
	var n:int=s.current()
	for id in range(4*n,4*n+4):
		progress.erase(id)
		if not history.has(id):continue
		if id%4==1 and s.decision<0 and not EVAC_ROOMS.has(id) and not NORTH_ROOMS.has(id) and not STATUE_ROOMS.has(id) and id not in [Snow186.KEY,Snow186.TRACE,Hound187.KEY,Hound187.TRACE,Unicorn188.KEY,Unicorn188.TRACE,Cart183.KEY,Cart183.TRACE,Pass184.KEY,Pass184.TRACE,Refuge185.KEY,Refuge185.TRACE,Frame180.KEY,Frame180.TRACE,Durin181.KEY,Durin181.TRACE,Debt182.KEY,Debt182.TRACE,Pledge180.KEY,Nata177.KEY,Nata177.TRACE,Ray178.KEY,Ray178.TRACE,Call179.KEY,Call179.TRACE,Star174.KEY,Star174.TRACE,Crew175.KEY,Crew175.TRACE,Sand176.KEY,Sand176.TRACE,Dispatch171.KEY,Dispatch171.TRACE,Cloak172.KEY,Cloak172.TRACE,Rescue173.KEY,Rescue173.TRACE,Tide170.KEY,Strand170.KEY,Kitchen168.KEY,Kitchen168.TRACE,Flood169.KEY,Bell169.KEY,Shoring167.KEY,Shoring167.TRACE,Ward164.KEY,Ward164.TRACE,Ward164.WEB,Ward164.BEAT,Hearth165.KEY,Choir166.KEY,Twin.KEY,Leash.KEY,Glass163.KEY,Pin.KEY,Acid.KEY,Winch.KEY,Cradle160.KEY,Smith.KEY,Foam.KEY,Trade.KEY,Copper.KEY,Pillar.TRACE,Sediment.KEY,Scent.KEY,Lower.KEY,Flash.KEY,Yesterday.KEY]:history.erase(id)
		elif EVAC_ROOMS.has(id) or NORTH_ROOMS.has(id) or STATUE_ROOMS.has(id) or id in [Snow186.KEY,Snow186.TRACE,Hound187.KEY,Hound187.TRACE,Unicorn188.KEY,Unicorn188.TRACE,Cart183.KEY,Cart183.TRACE,Pass184.KEY,Pass184.TRACE,Refuge185.KEY,Refuge185.TRACE,Frame180.KEY,Frame180.TRACE,Durin181.KEY,Durin181.TRACE,Debt182.KEY,Debt182.TRACE,Pledge180.KEY,Nata177.KEY,Nata177.TRACE,Ray178.KEY,Ray178.TRACE,Call179.KEY,Call179.TRACE,Star174.KEY,Star174.TRACE,Crew175.KEY,Crew175.TRACE,Sand176.KEY,Sand176.TRACE,Dispatch171.KEY,Dispatch171.TRACE,Cloak172.KEY,Cloak172.TRACE,Rescue173.KEY,Rescue173.TRACE,Tide170.KEY,Strand170.KEY,Kitchen168.KEY,Kitchen168.TRACE,Flood169.KEY,Bell169.KEY,Shoring167.KEY,Shoring167.TRACE,Ward164.KEY,Ward164.TRACE,Ward164.WEB,Ward164.BEAT,Hearth165.KEY,Choir166.KEY,Twin.KEY,Leash.KEY,Glass163.KEY,Pin.KEY,Acid.KEY,Winch.KEY,Cradle160.KEY,Smith.KEY,Sluice.KEY,Foam.KEY,Manifest.KEY,Trade.KEY,Snare.KEY,Copper.KEY,Durin.ID,Mantle.CASE,Landing.WORK,Gate69.METHOD,Portal70.KEY,Roll73.KEY,Lathe74.KEY,Mirror75.KEY,Pledge75.KEY,Jade76.KEY,Bagh77.KEY,Clutch78.KEY,Parcel79.KEY,Palms80.KEY,Formation81.KEY,Cradle83.FORGE,Well84.KEY,Rain85.KEY,Clay86.KEY,Bell88.KEY,Heart89.KEY,Stamp90.HAMMER,Mould91.KEY,Fragment92.KEY,Garden93.POT,Charter94.KEY,Wedge96.KEY,Wedge96.TRACE,Walls97.KEY,Courier98.KEY,Span99.KEY,Span99.BOLT,Arch100.KEY,Pledge100.KEY,Voice105.MAIN,Voice105.TEMPLE,Pact107.KEY,Tuzik108.KEY,Mirror109.FORGE,Tally110.TRACE,Tally110.MARKET,Stairs112.TEMPLE,Table113.ROOM,Breach114.RECORD,Breach114.ASH,Photo115.CELLAR,Photo115.TRACE,Seal116.SEAL,Seal116.PRESS,Exit117.LATCH,Ring118.RECORD,Glass119.RECORD,Clock120.BELL,Clock120.LITTER,Ember121.CUP,Ink122.RECORD,Cask123.RECORD,Cask123.MARKET,Wall124.LOG,Wall124.LENS,Axle125.LIST,Axle125.FORGE,Dome126.BENCH,Dome126.CELL,Shadow127.KEY,Vein128.RECORD,Vein128.TRACE,Bear129.LOG,Bear129.HONEY,Echo130.RECORD,Echo130.WATCH,Ratchet131.KEY,Hearth132.RECORD,Hearth132.COAL,Order133.RECORD,Captive.SHADOW,Hoist.DRIVE,Hoist.PLEDGE,Edge.KEY,Quiver.RECORD,Quiver.TRACE,Slope.KEY,Keyring.KEY,Ward.KEY,Ladder.KEY,Tackle.KEY,Sprout.KEY,Prism.KEY,Lock148.KEY,Ticket.KEY,Pillar.KEY,Pillar.TRACE,Sluice.KEY,Foam.KEY,Manifest.KEY,Trade.KEY,Snare.KEY,Copper.KEY,Trail154.KEY,Sediment.KEY,Paw.KEY,Scent.KEY,Ring.KEY,Lower.KEY,Relief.KEY,Flash.KEY,Chrono.KEY,Yesterday.KEY,Loom.KEY,Loom.TRACE,Crutch.KEY,Nest.CORE,Nest.RIM,Jade.RECORD,Jade.TRACE,Reserve.RECORD]:continue
		elif s.decision in [0,1] and id not in [Circle.CASE,Cordon.CASE,Night.PURSES,Freight.DEPOT,Throne.CASE]:history[id][2]=s.decision
	notice=""

func phase(s)->int:
	var n:int=progress.get(key(s),0)
	match venue(s):
		"temple","house","inn","city","castle":return n if n<4 else 0
		"market","forge":return n if n<8 else 0
		"cellar":return n if n<12 else 0
		"dungeon":return n if n in [0,1,3] else 0
	return 0

func seed_for(s)->int:
	if key(s)==180 and s.field.playing(s):return 1+s.field.fang.mode+int(s.decision==1)
	return s.current()+s.goal()[1]*7+int(s.tracing)*5

func act(s,cmd:String):
	if Chrono.here(s):
		Chrono.act(self,s,cmd)
		return
	if Pillar.here(s):
		Pillar.act(self,s,cmd)
		return
	if Pledge100.near(s):
		Pledge100.guide(self,s,cmd)
		return
	if not here(s):return
	if key(s)==Charter94.KEY:
		Charter94.act(self,s,cmd)
		return
	if key(s)==Walls97.KEY:
		Walls97.act(self,s,cmd)
		return
	if key(s)==Span99.BOLT:
		Span99.bolt(self,s,cmd)
		return
	if key(s)==Arch100.KEY:
		Arch100.act(self,s,cmd)
		return
	if key(s)==Pledge100.KEY:
		Pledge100.window(self,s,cmd)
		return
	if key(s)==Garden93.POT:
		Garden93.tend(self,s,cmd)
		return
	if key(s)==Fragment92.KEY:
		Fragment92.act(self,s,cmd)
		return
	if key(s) in [Captive.DRIVE,Captive.SHADOW]:
		Captive.work(self,s,cmd)
		return
	if key(s) in Hoist.KEYS:
		Hoist.work(self,s,cmd)
		return
	if key(s)==Edge.RACK:
		Edge.work(self,s,cmd)
		return
	if key(s)==Nest.RIM:
		Nest.work(self,s,cmd)
		return
	if key(s)==Price.RECORD:
		Price.act(self,s,cmd)
		return
	if key(s)==Crutch.KEY:
		Crutch.act(self,s,cmd)
		return
	if key(s)==Keyring.KEY:
		Keyring.act(self,s,cmd)
		return
	if key(s)==Ticket.KEY:
		Ticket.work(self,s,cmd)
		return
	if key(s)==Prism.KEY:
		Prism.work(self,s,cmd)
		return
	if key(s)==Hearth132.RECORD:
		Hearth132.work(self,s,cmd)
		return
	if key(s)==Dome126.BENCH:
		Dome126.bench(self,s,cmd)
		return
	if key(s) in [Axle125.LIST,Axle125.FORGE]:
		Axle125.act(self,s,cmd)
		return
	if key(s)==Cask123.MARKET:
		Cask123.market(self,s,cmd)
		return
	if key(s)==Ember121.CUP:
		Ember121.act(self,s,cmd)
		return
	if key(s) in [Clock120.BELL,Clock120.LITTER]:
		Clock120.adjust(self,s,cmd)
		return
	if key(s)==Seal116.PRESS:
		Seal116.cast(self,s,cmd)
		return
	if key(s)==Photo115.CELLAR:
		Photo115.act(self,s,cmd)
		return
	if key(s)==Table113.ROOM:
		Table113.act(self,s,cmd)
		return
	if key(s) in [Stairs112.CASTLE,Stairs112.TEMPLE]:
		Stairs112.use(self,s,cmd)
		return
	if key(s)==Tally110.MARKET:
		Tally110.market_act(self,s,cmd)
		return
	if key(s) in [Mirror109.CASTLE,Mirror109.FORGE]:
		Mirror109.act(self,s,cmd)
		return
	if key(s)==Pact107.KEY:
		Pact107.act(self,s,cmd)
		return
	if key(s) in [Voice105.MAIN,Voice105.TEMPLE]:
		Voice105.work(self,s,cmd)
		return
	if key(s)==Mould91.KEY:
		Mould91.act(self,s,cmd)
		return
	if key(s)==Stamp90.HAMMER:
		Stamp90.hammer(self,s,cmd)
		return
	if key(s)==Heart89.KEY:
		Heart89.act(self,s,cmd)
		return
	if key(s)==Bell88.KEY:
		Bell88.act(self,s,cmd)
		return
	if key(s)==Well84.FLASK:
		Well84.market(self,s,cmd)
		return
	if key(s)==Cradle83.FORGE:
		Cradle83.rivet(self,s,cmd)
		return
	if key(s)==Dana82.ORDER:
		Dana82.work(self,s,cmd)
		return
	if key(s)==Palms80.KEY:
		Palms80.act(self,s,cmd)
		return
	if key(s) in [Parcel79.KEY,Parcel79.JUG]:
		Parcel79.act(self,s,cmd)
		return
	if key(s)==Jade76.KEY:
		Jade76.act(self,s,cmd)
		return
	if key(s)==Mirror75.KEY:
		Mirror75.act(self,s,cmd)
		return
	if key(s)==Pledge75.KEY:
		Pledge75.act(self,s,cmd)
		return
	if key(s)==Lathe74.KEY:
		Lathe74.main(self,s,cmd)
		return
	if key(s)==Roll73.KEY:
		Roll73.act(self,s,cmd)
		return
	if key(s)==Bianca72.KEY:
		Bianca72.act(self,s,cmd)
		return
	if key(s)==Durin.ID:
		Durin.act(self,s,cmd)
		return
	if key(s)==Mantle.CASE:
		Mantle.act(self,s,cmd)
		return
	if key(s)==Throne.CASE:
		Throne.act(self,s,cmd)
		return
	if key(s) in Freight.KEYS:
		Freight.act(self,s,cmd)
		return
	if key(s)==145:
		s.field.wardrobe.stitch(self,s,cmd)
		return
	if key(s)==261:
		s.field.sap.saw(self,s,cmd)
		return
	if key(s)==249:
		s.field.blade.jaw(self,s,cmd)
		return
	if key(s)==253:
		s.field.satchel.inspect_act(self,s,cmd)
		return
	if key(s)==217:
		s.field.lena.inspect_act(self,s,cmd)
		return
	if key(s)==229:
		s.field.doc.lift(self,s,cmd)
		return
	if key(s)==189:
		s.field.promise47.inspect_act(self,s,cmd)
		return
	if key(s)==169:
		s.field.claw.pin_act(self,s,cmd)
		return
	if key(s) in Shadows.TITLE and s.tracing:
		Shadows.act(self,s,cmd)
		return
	if Dust.applies(s):
		Dust.act(self,s,cmd)
		return
	if Night.applies(s):
		Night.act(self,s,cmd)
		return
	if Cordon.live(s):
		Cordon.act(self,s,cmd)
		return
	if Circle.unfinished(s):
		Circle.act(self,s,cmd)
		return
	if s.current()==22 and s.field.playing(s) and s.field.older.phase!=s.field.Older.WEIGH:return
	var l=s.g.locals
	var n:=phase(s)
	var seed:=seed_for(s)
	var done:=false
	var side:=0
	notice=""
	match l.kind:
		"castle":
			var code:=(seed+1)%3
			if cmd=="steam":n|=1
			elif cmd=="wax":n|=2
			elif cmd in ["0","1","2"]:
				done=n==3 and int(cmd)==code
				if not done:notice="Край отстаёт. Проверь и бумагу, и печать." if n!=3 else "Нет, у этой грамоты другой оттиск."
		"inn":
			if cmd=="listen":n|=1
			elif cmd=="wait":n^=2
			elif cmd in ["kitchen","yard"]:
				var yard:=cmd=="yard"
				done=(n&1)!=0 and yard!=bool((seed+(n>>1))%2)
				side=int(yard)
				if not done:notice="За дверью лязг шпор. Вернуться успели оба."
		"forge":
			if cmd=="bellows":n=mini(7,n+2)
			elif cmd=="douse":n=maxi(0,n-1)
			elif cmd=="strike":
				done=n==3+seed%4
				if not done:notice="Ещё темно. Раздуй уголь." if n<3+seed%4 else "Металл плывёт! Остуди водой."
		"market":
			if cmd in ["1","2","4"]:n^=int(cmd)
			elif cmd=="test":
				done=n==2+seed%6
				if not done:notice="Убери гирю с левой чаши." if n>2+seed%6 else "Товар пока тяжелее."
		"cellar":
			if cmd=="left":n=posmod(n-1,12)
			elif cmd=="right":n=posmod(n+1,12)
			elif cmd=="chalk":
				done=n==2+seed%9
				if not done:notice="Мел осыпался. Тень должна лечь в паз."
		"temple":
			if cmd=="pinch":n=0
			elif cmd in ["0","1","2"]:
				var note:=int(cmd)
				if note==tune(seed,n):
					n+=1
					done=n==4
				else:
					n=0
					notice="Под сводом затихло эхо. Начни с первого звука."
		"house":
			if cmd=="turn":n=(n+1)%4
			elif cmd=="file":n=posmod(3-n,4)
			elif cmd=="open":
				done=n==1+seed%3
				if not done:notice="Бородка не проходит в прорезь."
		"dungeon":
			if cmd=="shore":n|=1
			elif cmd=="jack" and n&1:n|=2
			elif cmd=="chip" and n&2:done=true
			elif cmd=="crawl":
				side=1
				done=n==1
				if not done:notice="Сначала закрепи свод. Чтобы пролезть, опусти домкрат."
			elif cmd=="lower" and n==3:n=1
			else:notice="Камни шевелятся! Нужны подпорка и домкрат."
		"city":
			if cmd=="map":n|=1
			elif cmd=="call":n|=2
			elif cmd in ["ferry","stairs"]:
				side=int(cmd=="stairs")
				done=n==3 and side==seed%2
				if not done:notice="Разберись, какую улицу перекрыли. Спроси и сверь с картой."
	if done:
		if key(s)==180 and s.field.playing(s):
			if not s.field.fang.finished:return
			side=s.field.fang.mode
			s.field.choice[45]=side
			s.field.reset()
		history[key(s)]=[l.region,l.kind,side]
		progress.erase(key(s))
		s.signal_event(s.goal()[0],l.region,"0" if l.kind=="dungeon" else s.detail())
		install(l)
	else:
		progress[key(s)]=n
		s.g.save_game()
	s.g.hud.queue_redraw()

func tune(seed:int,n:int)->int:
	return [seed%3,(seed+1)%3,(floori(seed/3.)+1)%3,(seed+2)%3][n%4]

func button(h,m:Vector2,key_name:String,label:String,x:int,y:int,w:=278,active:=false):
	h.button("saga_sign_"+key_name,label,m+Vector2(x,y),w,active,66)

func draw(h,s,p:Vector2):
	if Chrono.here(s):
		Chrono.draw(self,h,s,p)
		return
	if Pillar.here(s):
		Pillar.draw(self,h,s,p)
		return
	if key(s)==Charter94.KEY:
		Charter94.draw(self,h,s,p)
		return
	if key(s)==Walls97.KEY:
		Walls97.draw(self,h,s,p)
		return
	if key(s)==Span99.BOLT:
		Span99.draw(self,h,s,p)
		return
	if key(s)==Arch100.KEY:
		Arch100.draw(self,h,s,p)
		return
	if key(s)==Pledge100.KEY:
		Pledge100.draw(self,h,s,p)
		return
	if key(s)==Garden93.POT:
		Garden93.pot_hud(self,h,s,p)
		return
	if key(s)==Fragment92.KEY:
		Fragment92.draw(self,h,s,p)
		return
	if key(s) in [Captive.DRIVE,Captive.SHADOW]:
		Captive.draw(self,h,s,p)
		return
	if key(s) in Hoist.KEYS:
		Hoist.draw(self,h,s,p)
		return
	if key(s)==Edge.RACK:
		Edge.rack(self,h,s,p)
		return
	if key(s)==Nest.RIM:
		Nest.smith(self,h,s,p)
		return
	if key(s)==Price.RECORD:
		Price.draw(self,h,s,p)
		return
	if key(s)==Crutch.KEY:
		Crutch.draw(self,h,s,p)
		return
	if key(s)==Keyring.KEY:
		Keyring.draw(self,h,s,p)
		return
	if key(s)==Ticket.KEY:
		Ticket.draw(self,h,s,p)
		return
	if key(s)==Prism.KEY:
		Prism.draw(self,h,s,p)
		return
	if key(s)==Hearth132.RECORD:
		Hearth132.draw(self,h,s,p)
		return
	if key(s)==Dome126.BENCH:
		Dome126.draw_bench(self,h,s,p)
		return
	if key(s) in [Axle125.LIST,Axle125.FORGE]:
		Axle125.draw(self,h,s,p)
		return
	if key(s)==Cask123.MARKET:
		Cask123.draw_market(self,h,s,p)
		return
	if key(s)==Ember121.CUP:
		Ember121.draw(self,h,s,p)
		return
	if key(s) in [Clock120.BELL,Clock120.LITTER]:
		Clock120.draw(self,h,s,p)
		return
	if key(s)==Seal116.PRESS:
		Seal116.draw_press(self,h,s,p)
		return
	if key(s)==Photo115.CELLAR:
		Photo115.draw(self,h,s,p)
		return
	if key(s)==Table113.ROOM:
		Table113.draw(self,h,s,p)
		return
	if key(s) in [Stairs112.CASTLE,Stairs112.TEMPLE]:
		Stairs112.draw(self,h,s,p)
		return
	if key(s)==Tally110.MARKET:
		Tally110.market_draw(self,h,s,p)
		return
	if key(s) in [Mirror109.CASTLE,Mirror109.FORGE]:
		Mirror109.draw(self,h,s,p)
		return
	if key(s)==Pact107.KEY:
		Pact107.draw(self,h,s,p)
		return
	if key(s) in [Voice105.MAIN,Voice105.TEMPLE]:
		Voice105.draw(self,h,s,p)
		return
	if key(s)==Mould91.KEY:
		Mould91.draw(self,h,s,p)
		return
	if key(s)==Stamp90.HAMMER:
		Stamp90.draw(self,h,s,p)
		return
	if key(s)==Heart89.KEY:
		Heart89.draw(self,h,s,p)
		return
	if key(s)==Bell88.KEY:
		Bell88.draw(self,h,s,p)
		return
	if key(s)==Well84.FLASK:
		Well84.panel(self,h,s,p)
		return
	if key(s)==Cradle83.FORGE:
		Cradle83.draw(self,h,s,p)
		return
	if key(s)==Dana82.ORDER:
		Dana82.draw(self,h,s,p)
		return
	if key(s)==Palms80.KEY:
		Palms80.draw(self,h,s,p)
		return
	if key(s) in [Parcel79.KEY,Parcel79.JUG]:
		Parcel79.draw(self,h,s,p)
		return
	if key(s)==Jade76.KEY:
		Jade76.draw(self,h,s,p)
		return
	if key(s)==Mirror75.KEY:
		Mirror75.draw(self,h,s,p)
		return
	if key(s)==Pledge75.KEY:
		Pledge75.draw(self,h,s,p)
		return
	if key(s)==Lathe74.KEY:
		Lathe74.draw(self,h,s,p)
		return
	if key(s)==Roll73.KEY:
		Roll73.draw(self,h,s,p)
		return
	if key(s)==Bianca72.KEY:
		Bianca72.draw(self,h,s,p)
		return
	if key(s)==Durin.ID:
		Durin.draw(self,h,s,p)
		return
	if key(s)==Mantle.CASE:
		Mantle.draw(self,h,s,p)
		return
	if key(s)==Throne.CASE:
		Throne.draw(self,h,s,p)
		return
	if key(s) in Freight.KEYS:
		Freight.draw(self,h,s,p)
		return
	if key(s)==145:
		s.field.wardrobe.seam(self,h,s,p)
		return
	if key(s)==261:
		s.field.sap.forge(self,h,s,p)
		return
	if key(s)==249:
		s.field.blade.forge(self,h,s,p)
		return
	if key(s)==253:
		s.field.satchel.inspect_draw(self,h,s,p)
		return
	if key(s)==217:
		s.field.lena.inspect_draw(self,h,s,p)
		return
	if key(s)==229:
		s.field.doc.tower_view(self,h,s,p)
		return
	if key(s)==189:
		s.field.promise47.inspect_draw(self,h,s,p)
		return
	if key(s)==169:
		s.field.claw.pin_draw(self,h,s,p)
		return
	if key(s) in Shadows.TITLE and s.tracing:
		Shadows.draw(self,h,s,p)
		return
	if Dust.applies(s):
		Dust.draw(self,h,s,p)
		return
	if Night.applies(s):
		Night.draw(self,h,s,p)
		return
	if Cordon.live(s):
		Cordon.draw(self,h,s,p)
		return
	if Circle.unfinished(s):
		Circle.draw(self,h,s,p)
		return
	var m:=p+Vector2(329,0)
	var k:String=s.g.locals.kind
	var n:=phase(s)
	var seed:=seed_for(s)
	var r=s.reader
	var desc:=""
	var clue:=""
	r._fit(h,LABEL[k],m.x,m.y+41,584,h.GOLD,h.TITLE,33)
	match k:
		"castle":
			desc="Писарь  ·  Приговор Лаиту подменили. На подлиннике водяное клеймо и след моего перстня. Прочти оба." if s.current()==19 else "Писарь выложил три свитка. Пар проявит отлив бумаги. Рельеф воска подскажет, какой свиток скрепляли при свидетелях."
			clue=("Бумага · "+["лён","пенька","лён"][(seed+1)%3] if n&1 else "Бумага · ?")+("    Воск · "+["сокол","сокол","вяз"][(seed+1)%3] if n&2 else "    Воск · ?")
			button(h,m,"steam","Подержать над паром",-149,265,286,n&1!=0)
			button(h,m,"wax","Снять слепок",149,265,286,n&2!=0)
			for j in 3:button(h,m,str(j),["Лён · сокол","Пенька · сокол","Лён · вяз"][j],(j-1)*199,348,187)
		"inn":
			desc="Слуга  ·  Я был в зале. Двое в форме шли следом. Пожалуйста, проведи меня к столу, где они не увидят моего лица." if s.current()==19 else "Хозяин  ·  На двух выходах одна смена. Каждый раз, когда бьют часы, стража переходит от одной двери к другой. Выведи гостя тихо."
			clue=("Сапоги у "+("двора" if (seed+(n>>1))%2 else "кухни")) if n&1 else "Видны два выхода. Откуда доносятся шаги?"
			button(h,m,"listen","Прислушаться",-146,265)
			button(h,m,"wait","Дождаться смены",146,265)
			button(h,m,"kitchen","Через кухню",-146,348)
			button(h,m,"yard","Через двор",146,348)
		"forge":
			desc="Заготовка остынет в воде на одно деление. Один взмах мехов даст два деления жара. Ударь в момент, когда металл прогреется до метки."
			for j in 8:
				var t:=Rect2(m+Vector2(j*57-225,181),Vector2(48,19))
				h.draw_rect(t,Color("ee8250") if n>=j else Color("374b4e"))
				if j==3+seed%4:h.draw_rect(t.grow(4),h.GOLD,false,3.)
			button(h,m,"bellows","Мехи",-146,265)
			button(h,m,"douse","Вода",146,265)
			button(h,m,"strike","Ударить по клейму",0,348,432)
		"market":
			desc="Олдер  ·  Оба свистка с виду одинаковы. Подделка из свинца тяжелее. Уравняй латунный с гирями." if s.current()==22 else "Меняла предлагает проверить товар. Подбери гири на пустую чашу. Чтобы убрать гирю, коснись её снова."
			var weight:=2+seed%6
			clue="Гири  %d      ·      Товар  %d"%( [n,weight] )
			for j in 3:button(h,m,str(1<<j),"Гиря "+str(1<<j),(j-1)*190,265,178,n&(1<<j)!=0)
			button(h,m,"test","Отпустить коромысло",0,348,420)
		"temple":
			desc="Служитель  ·  Струны дрожат даже в тишине. Повтори ход эха по высоте резных меток."
			var words:=["Низ","Середина","Верх"]
			for j in 4:
				r._fit(h,words[tune(seed,j)],m.x+(j-1.5)*136,m.y+190,128,h.GOLD if j==n else Color("88bfb3"),h.BODY,24)
			for j in 3:button(h,m,str(j),words[j],(j-1)*190,265,178)
			button(h,m,"pinch","Заглушить струны",0,348,420)
		"cellar":
			desc="На стене девять зарубок. В полдень тень должна лечь на десятую. Поверни медный обод до уцелевшей риски." if s.current()==20 else "Отметь мелом край тени. Вращай обод до скола на грани. Один оборот делится на двенадцать рисок."
			for j in 12:
				var pt:=m+Vector2(43*(j-5.5),191)
				h.gem(pt,13 if j==n else 7,Color("70cfbe") if j==n else h.IVORY)
				if j==2+seed%9:h.draw_circle(pt,17.,h.GOLD,false,3.,true)
			button(h,m,"left","Влево",-146,265)
			button(h,m,"right","Вправо",146,265)
			button(h,m,"chalk","Провести мелом",0,348,420)
		"house":
			desc="В двери оставили ключ. Совмести бородку с прорезью. Личинку можно повернуть на четверть или перевернуть сам ключ."
			var pos:=["вверх","вправо","вниз","влево"]
			clue="Ключ · "+pos[n%4]+"     Прорезь · "+pos[1+seed%3]
			button(h,m,"turn","Повернуть",-146,265)
			button(h,m,"file","Перевернуть",146,265)
			button(h,m,"open","Открыть",0,348,420)
		"dungeon":
			desc="За камнями есть лаз. Подопри свод. Дальше можно протиснуться или поднять плиту и отбить образец."
			clue=["Осыпь дрожит","Подпорка держит","","Плита поднята"][n%4]
			button(h,m,"shore","Подпереть",-146,265)
			button(h,m,"lower" if n==3 else "jack","Опустить" if n==3 else "Поднять плиту",146,265)
			button(h,m,"chip","Отбить образец",-146,348)
			button(h,m,"crawl","Ползти под свод",146,348)
		"city":
			desc="Посыльный  ·  Стража перекрыла дорогу. Я знаю, где вчера видели патруль. Узнай, какой проход свободен сегодня."
			clue=("Смена у "+("лестницы" if seed%2==0 else "парома") if n&2 else "Смена · ?")+("     План сверен" if n&1 else "")
			button(h,m,"map","Сверить карту",-146,265)
			button(h,m,"call","Окликнуть дозор",146,265)
			button(h,m,"ferry","К парому",-146,348)
			button(h,m,"stairs","К лестнице",146,348)
	if not clue.is_empty():r._fit(h,clue,m.x,m.y+193,586,Color("89dcd0"),h.BODY,24)
	r._paragraph(h,desc,p+Vector2(47,72),564,91)
	r._fit(h,notice if notice!="" else "Можно уйти и продолжить здесь позже.",m.x,m.y+418,588,h.GOLD,h.BODY,21)

class Bench extends "res://wild/places/atelier.gd":
	func build(kind:String,result:int,id:int)->Mesh:
		rng.seed=340000+id
		var trim:=BRASS if result<0 else (WATER_BLUE if result==0 else ROSE)
		for x in [-.44,.44]:
			for z in [-.28,.28]:box(x,.38,z,.11,.76,.11,BEAM,WOOD)
		box(0,.78,0,1.12,.12,.79,OAK,WOOD)
		box(0,.67,.326,1.,.13,.065,BEAM,WOOD)
		if result>=0:
			if result==0:
				for j in 6:box(-.49+.19*j,1.27,-.29,.20,.91,.045,trim if j%2 else DARK,CLOTH)
				box(0,1.76,-.29,1.17,.072,.06,BRASS,METAL)
			else:
				box(0,1.25,-.26,.98,.84,.08,OAK,WOOD)
				for j in 4:box(0,1.49-.13*j,-.20,.72-.04*j,.064,.024,IVORY,CLOTH)
		elif kind in ["market","inn","temple"]:
			rod(Vector3(0,.82,0),Vector3(0,1.51,0),.044,BRONZE,METAL,9)
			box(0,1.48,0,1.,.062,.06,trim,METAL)
			for x in [-.4,.4]:
				rod(Vector3(x,1.49,0),Vector3(x,1.05,0),.015,IVORY,CLOTH,6)
				ring(x,0,.99,.09,1.1,.176,trim,METAL,12)
			if kind=="inn":band(.26,.17,.85,.102,.22,OAK,WOOD,9)
		elif kind in ["cellar","house","forge"]:
			band(0,0,.85,.34,.09,IRON,METAL,16)
			for j in 12:band(.27*cos(TAU*j/12.),.27*sin(TAU*j/12.),.94,.022,.09,trim,METAL,6)
			jewel(0,1.,0,.128,FIRE if kind=="forge" else WATER_BLUE,LIGHT)
		else:
			box(-.14,.86,0,.59,.025,.59,IVORY,CLOTH)
			rod(Vector3(-.39,.90,0),Vector3(.14,.90,0),.042,OAK,WOOD,7)
			band(.31,-.17,.86,.102,.25,BRONZE,METAL,8)
			jewel(.29,1.17,-.17,.081,ROSE,LIGHT)
		return finish()
