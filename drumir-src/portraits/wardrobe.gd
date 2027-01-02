extends RefCounted

# Body, silhouette, hair, crest, main hand, off hand, hair/metal/cloth/highlight, scale.
const SHAPES={
"Лаит":["elf","bone","silver","king","scepter","yangur","e9e9ff 485477 421942 bd72ff",1.04],
"Таали":["elf","plate","braid","diadem","sword","fox","b54f2e b9ccdc 207c87 f3ce75",1.01],
"Кирилл":["elf","rogue","crop","band","dagger","knife","5e3328 654c3d 265e52 8fdbc2",.99],
"Грым":["goblin","patch","bald","none","crook","knife","ede6cd 77594b 586050 d8a465",.68],
"Эрик":["man","plate","beard","band","axe","vets","bd7945 6f8796 38514c e9be78",1.02],
"Стас":["man","rogue","crop","hood","knife","knife","332523 44556a 293346 d0aa64",1.],
"Часовщик":["man","smith","moustache","lens","jewel","ruby","b5b0a1 87745a 37555b ff725b",.95],
"Мира":["woman","courier","braid","band","scroll","satchel","5e3028 755342 2c64a0 82daff",.95],
"Дежурная смены":["woman","medic","bun","visor","slate","none","442d31 c4e4eb 2e848f 81e9ef",.95],
"Лена":["elf","robe","long","flowers","flowers","none","e7c889 c4dfe3 558a91 ecd992",.92],
"Череп":["man","general","moustache","band","sword","vets","e2d7c3 39546e 9d3834 f7bf57",1.04],
"Зена":["goblin","plate","braid","crest","mace","star","652942 93a8c6 833463 ffabce",.72],
"Вжик":["goblin","rogue","crop","band","fang","fang","262537 6e453e 792746 ff4868",.69],
"Пуха":["goblin","robe","bun","hat","portal","book","e47732 477996 493e8a 86e8ff",.72],
"Бомба":["troll","hide","braid","band","club","none","332331 875d4c 934365 8ce0ff",1.25],
"Трор":["dwarf","smith","dwarf","lens","jewel","ruby","98452d 9b7153 245d55 ff7f68",.79],
"Макария":["woman","robe","long","flowers","ember","none","eed495 d6e9eb 7964a0 94fff0",1.],
"Руата":["drow","court","long","web","rapier","silk","e11e46 47325f 822249 ec79c8",1.04],
"Павший":["shadow","night","none","hood","void","void","243054 292741 2f2341 b581ff",1.13],
"Ллос":["drow","spider","long","web","whip","silk","d2d1ed 402a44 8c1a47 fe3052",1.17],
"Умка":["snow","plate","mohawk","none","pillar","none","deeaff a3d7de 314e92 8effff",1.36],
"Анунах":["man","plate","beard","wing","great","sun","956139 c7d7e5 426cac edbf67",1.09],
"Оксана":["woman","patch","braid","none","pick","satchel","794227 996e50 8b583f f1cc94",.92],
"Седой":["man","spy","crop","visor","mask","none","272134 4a5065 26324a 77cbff",.99],
"Ауле":["dwarf","forge","dwarf","forge","hammer","fire","e9b978 6a4750 b74628 ffc759",1.19],
"Оркус":["man","plate","beard","crest","sword","star","4f3738 546e8c 842e31 ffc488",1.08],
"Верен":["demon","infernal","beard","horns","axe","fire","241322 70364a 5f2033 ff7044",1.24],
"Тавор":["elf","general","silver","diadem","rapier","knife","efe6b7 79869d 49337f c6aaff",1.08],
"Асмодей":["demon","infernal","mohawk","ram","trident","cage","381f32 512941 a42726 ff914a",1.34],
"Приблуда":["man","smith","crop","lens","wrench","fist","a66039 567181 944c2d efb352",.97],
"Луккезе":["man","spy","moustache","hatband","cane","ring","cbbeac 383545 7d3434 fac271",1.02],
"Хронос":["man","clock","dwarf","king","hour","none","d4e5e6 3a5977 34558a f2cd74",1.22],
"Гестия":["woman","robe","bun","flowers","fire","jug","bd6538 f0dfbd ba4632 ffbb46",1.],
"Серафим":["angel","plate","silver","wing","great","none","ffe6b4 d8dfdd ae8449 fff4ae",1.17],
"Лилим":["lady","court","long","horns","whip","whip","361939 572e4b 8b294c ff8166",1.04],
"Авось":["man","miner","crop","band","pick","ruby","7c4728 477452 86523a a0f09c",.92],
"Джу":["lady","general","silver","mask","rapier","chain","ddae63 875244 872640 ffd168",1.07],
"Элкил":["shadow","night","none","hood","scythe","book","222331 394363 302968 6df0c9",1.11],
"Дурин":["dwarf","forge","dwarf","forge","hammer","none","c6c6d6 7488ac 1b486a 7ee3fc",.8],
"Ратурас":["machine","forged","none","visor","fist","fist","849aab 54738b 264466 5adaff",1.09],
"Дух Эрлоста":["dryad","court","long","tree","tree","flowers","649444 597645 387864 ecd27b",1.05],
"Гунар":["elf","smith","crop","band","cleaver","ruby","644130 84543c 2f5652 ebb664",1.02],
"Инерион":["elf","patch","long","none","none","chain","c69c59 7e765d 767249 c2c4ad",1.03],
"Клоп":["man","rogue","crop","hood","knife","ring","48292b 4e485b 2c4948 d6b375",0.64],
"Акилум":["lich","bone","none","king","scythe","book","887562 514259 294038 83fe68",1.09],
"Бурый":["man","plate","beard","crest","axe","vets","623a24 876959 773525 f8be71",1.08],
"Док":["man","medic","moustache","lens","book","fist","bbb2a0 b7d1cd 406a6e 93f7df",1.0],
"Младкор":["man","plate","beard","wing","great","star","673c2e 698db1 8f3845 eec883",1.08],
"Бьянка":["woman","patch","long","none","none","satchel","aa643d 597884 9a5c51 cfa367",0.97],
"Змей":["man","court","moustache","diadem","serpent","scroll","262131 2c6e5f 723437 eac176",1.0],
"Дана":["drow","court","braid","diadem","none","jug","c7c4da 695779 394870 beb2ff",0.99],
"Димка Хаман":["boy","courier","crop","band","clay","none","a46334 885342 556e55 9ad39a",0.71],
"Кремень":["man","plate","silver","crest","sword","sun","d1d3dc 9fa6b6 436491 fbd867",1.07],
"Андрей":["man","spy","crop","lens","scroll","book","674538 446268 556888 72c8cf",1.0],
"Анастасия Павловна":["woman","robe","bun","diadem","book","none","bca88c bcd0ce 61707c f1c795",0.96],
"Лазарь":["man","rogue","moustache","hood","dagger","none","bbb4a8 555560 4c3345 dc9961",1.0],
"Цао-Цао":["man","plate","moustache","crest","great","scroll","352024 934b3e 602a31 f7bb65",1.04],
"Йаванна":["dryad","robe","long","tree","flowers","none","87ae60 dde7ad 567c3c e3cb68",1.12],
"Ярослав":["man","smith","beard","lens","hammer","fire","83482b 7d7061 5d4644 f79049",1.02],
"Асклепий":["man","robe","beard","flowers","serpent","jug","a59578 e5dfc6 427c7c 75e0bd",1.0],
"Эйлистри":["drow","robe","silver","diadem","flute","rapier","dee4fa 8094bf 4d4791 d3ecff",1.05],
"Акимов":["man","rescue","crop","rescue","axe","slate","443032 425469 bd432d ffea68",1.0],
"Астра":["woman","rogue","braid","mask","fang","vial","93472d 6d4948 8a2445 fe7465",0.98],
"Катя":["woman","rescue","long","none","ruby","none","653934 e78a37 416c85 fbe9b4",0.92],
"Ната":["woman","rogue","braid","hood","knife","satchel","693338 34435d 3e4e71 8ce2fa",0.99],
"Мураш":["goblin","patch","crop","hood","scroll","none","e8f8ff 587383 335068 94cbed",0.69],
"Алёнка":["girl","robe","braid","flowers","flowers","none","e3b16d e9d1c6 8a5078 f0cc61",0.64],
"Диа":["woman","court","flame","diadem","pick","ruby","ff921f b7814c 863c31 ffd062",1.01],
"Жан":["man","general","moustache","crest","staff","slate","9e7954 3d627e 475b73 e1c782",1.03],
"Сиреневый":["boy","robe","crop","band","cloth","none","b79ed2 9a7abb 603c84 d9bbff",0.66],
"Лана":["woman","robe","long","flowers","flute","none","f1d993 8dbfca 41538a e8db99",1.0],
"Шад":["man","shad","bald","king","great","sun","817057 64697d 3d4856 ddb555",1.21],
"Квазимодо":["man","smith","beard","band","jewel","dagger","59402e 71737a 9b7342 dbaf75",0.91],
"Стоединый":["shadow","clock","silver","king","cane","void","ccd8eb 6c6d9d 3e3069 dea6ff",1.21],
"Бранка":["woman","court","bun","flowers","coin","none","c29562 c29a6f 803d51 ecb554",0.92],
"Таня":["woman","civilian","braid","none","slate","none","b54f2e 527d8e 304b65 80d8ea",0.97]
}

const SKIN={"lich":"cbc1a5","boy":"dfa273","girl":"efb99a","elf":"f2bd92","woman":"efb99a","goblin":"79a650","drow":"605778","man":"d89c72","troll":"9290a4","dwarf":"d99b74","snow":"e6ecff","shadow":"202337","angel":"f7cf9f","demon":"b44239","lady":"b95d64","machine":"708199","dryad":"a3b773"}
var who:String
var race:String
var suit:String
var hair:String
var crown:String
var main:String
var other:String
var mane:Color
var mail:Color
var cloth:Color
var light:Color
var skin:Color
var size:float
var width:float
var tall:bool
var heavy:bool
var slim:bool
var magical:bool

func select(name:String):
	who=name
	var defaults=["man","courier","crop","band","scroll","satchel","6f4532 956645 435775 e3c280",1.]
	var a:Array=SHAPES.get(name,defaults)
	race=a[0]
	suit=a[1]
	hair=a[2]
	crown=a[3]
	main=a[4]
	other=a[5]
	var palette:PackedStringArray=a[6].split(" ")
	mane=Color(palette[0])
	mail=Color(palette[1])
	cloth=Color(palette[2])
	light=Color(palette[3])
	skin=Color(SKIN[race])
	size=a[7]
	tall=race in ["snow","troll","demon"]
	heavy=suit in ["plate","infernal","forge","forged","bone"]
	slim=race in ["woman","elf","drow","lady","dryad"] and name!="Джу"
	magical=suit in ["night","robe","clock","court","spider"]
	width=1.38 if race in ["dwarf","snow","troll"] else (1.12 if race in ["goblin","machine","demon"] else (.88 if slim else 1.))
	if who=="Мураш":skin=Color("679eb4")
	if who=="Асклепий":width=1.28
	if who=="Шад":width=1.38
	if who=="Дана":skin=Color("617583")
	if race in ["boy","girl"]:
		width=.96
		slim=true
