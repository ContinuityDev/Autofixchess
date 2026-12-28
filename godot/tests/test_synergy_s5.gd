extends SceneTree

const EXPECTED_GOLDENS: Array[String] = [
	"S5_CONFIG systems=10 memory_cost=2 hotkey=Ctrl+Y",
	"S5_TIERS LIGHT thresholds=2,3,4,5 tiers=0,0,1,2,3,4,4,4,4,4,4",
	"S5_TIERS GROUND thresholds=2,4,6,8 tiers=0,0,1,1,2,2,3,3,4,4,4",
	"S5_TIERS FLORA thresholds=3,4,5,6 tiers=0,0,0,1,2,3,4,4,4,4,4",
	"S5_TIERS FAIRY thresholds=2,4,6,8 tiers=0,0,1,1,2,2,3,3,4,4,4",
	"S5_TIERS ARTIFICIAL thresholds=2,4,6 tiers=0,0,1,1,2,2,3,3,3,3,3",
	"S5_TIERS GOURMET thresholds=3,4,5 tiers=0,0,0,1,2,3,3,3,3,3,3",
	"S5_TIERS STELLAR thresholds=1,2,3 tiers=0,1,2,3,3,3,3,3,3,3,3",
	"S5_TIERS NORMAL thresholds=3,5,7,9 tiers=0,0,0,1,1,2,2,3,3,4,4",
	"S5_TIERS GRASS thresholds=3,5,7,9 tiers=0,0,0,1,1,2,2,3,3,4,4",
	"S5_TIERS BABY thresholds=3,5,7 tiers=0,0,0,1,1,2,2,3,3,3,3",
	"S5_SPOTLIGHT seed=1 cells=9,15,12,16,19,16",
	"S5_SPOTLIGHT seed=42 cells=18,4,8,5,9,12",
	"S5_SPOTLIGHT seed=2026 cells=23,15,13,17,14,18",
	"S5_LIGHT ap=20 atk_pct=20 pp=8 def_pct=50 safeguard=8000 shield=100 heal=0,10,15,20,25 near_ap=10 near_shield=0,10,15,20,30 near_heal=5",
	"S5_GROUND tier=1 depth=0 rows=0 def=0 atk=0 armor=0",
	"S5_GROUND tier=1 depth=2 rows=0 def=2 atk=0 armor=0",
	"S5_GROUND tier=1 depth=5 rows=0 def=5 atk=3 armor=0",
	"S5_GROUND tier=2 depth=0 rows=0 def=0 atk=0 armor=0",
	"S5_GROUND tier=2 depth=2 rows=0 def=4 atk=0 armor=1",
	"S5_GROUND tier=2 depth=5 rows=0 def=10 atk=5 armor=1",
	"S5_GROUND tier=3 depth=0 rows=0 def=0 atk=0 armor=0",
	"S5_GROUND tier=3 depth=2 rows=0 def=6 atk=0 armor=2",
	"S5_GROUND tier=3 depth=5 rows=0 def=15 atk=8 armor=2",
	"S5_GROUND tier=4 depth=0 rows=0 def=0 atk=0 armor=0",
	"S5_GROUND tier=4 depth=2 rows=0 def=6 atk=0 armor=3",
	"S5_GROUND tier=4 depth=5 rows=3 def=30 atk=16 armor=3",
	"S5_FLORA hp=20 ap=0,0,5,5,5 mulch=0,0,0,2,3 bloom_shield=25",
	"S5_FAIRY shield=0,20,40,60,80 crit=0,5,10,15,20 luck=5 charms=1",
	"S5_ARTIFICIAL item_pct=0,0,5,10",
	"S5_GOURMET hats=0,1,1,2 dishes=0,1,2,2",
	"S5_STELLAR tier=0 normal_counts=0,2,3,5",
	"S5_STELLAR tier=1 normal_counts=0,2,4,6",
	"S5_STELLAR tier=2 normal_counts=0,2,5,7",
	"S5_STELLAR tier=3 normal_counts=9,9,9,9",
	"S5_NORMAL shield=0,15,20,25,30 atk_pct=30 ap=30 scarves=SILK_SCARF,FRIEND_BOW,BLACK_BELT,MACH_RIBBON,LUCKY_RIBBON,COVER_BAND",
	"S5_GRASS heal=0,5,15,25,25 interval=2000 overheal=40 berry_ap=50",
	"S5_BABY chance=10 hatch=5 earlier=1 golden_sell=10 emera=1",
	"S5_LAYOUT viewport=1920x1080 hud=1400,748,156,60 badge=1400,814,156,40 card=160,60,1600,960 tier0=340,248,300,240 card5=1172,692,404,140",
	"S5_LAYOUT viewport=1280x720 hud=933,499,104,40 badge=933,543,104,27 card=107,40,1067,640 tier0=227,165,200,160 card5=781,461,269,93",
	"REFERENCE fails=0",
]

const PINS: Dictionary = {
	"assets/backgrounds/SOURCE.md": "56922a7ffa141b4a62fe62ceb23fd4497fad4307032d1e3993601a09ebf4a59a",
	"assets/berries/CREDITS.md": "818f8382885c274c509fbe14303ddb7f770f7414fbcb29718667c287df651e41",
	"assets/eggs/CREDITS.md": "736a22cbca6d622d3b01e29712912af34c2317a549633b8e23c5371949ba4fd2",
	"assets/emeras/CREDITS.md": "65959879ef73f6e23702a4c4a07b1191548fae4acef6238361893eb44ea56b85",
	"assets/emeras/sounds/emera.ogg": "7c655734421b7ca37a688e4bed932cc9a54bc650cb4cdf4f0e1423f3ac0a5a96",
	"assets/emeras/sounds/emera_error.ogg": "b15535c0510cc0d8568060a821f66052752fdeb404b3963ad9027234f4f0f37d",
	"assets/emeras/sounds/emera_major.ogg": "361f805479b79c100036263bc0edab3f65d46d806d89ce216f700aa9b71bdf19",
	"assets/evolutions/CREDITS.md": "2ccab17443fbb1a46cb20c42e310cadb1b571e15b4c413ddb2f910e5ddf3c324",
	"assets/fonts/Jost-VF.ttf": "1fdc10f5288f68a1925343a237550276082b4d6d53177142d251f696fb7d7d3c",
	"assets/pokemon/CREDITS.md": "8fcb251608107f829c750441dfb8236ee1eeef5e01d9082203896aac1f01630c",
	"assets/pokemon/anim/abra/anim.json": "660972fdf8b1a4f1ec023703aea7797b0b447b99a3089fbc14ba916eba263667",
	"assets/pokemon/anim/absol/anim.json": "f775c1ff69fbbf718ed7b439e00b86f93dab4029a1ab3358dfc72c68c2c1d05f",
	"assets/pokemon/anim/aerodactyl/anim.json": "37caf8b1acf822419c52ef52a2117749a0c2fb09024330b203435bdf43001fe2",
	"assets/pokemon/anim/aggron/anim.json": "48ab111fa024d90a73eba311c8e99dcaeea7352dab7be599c4d06ee7ca565464",
	"assets/pokemon/anim/alakazam/anim.json": "11f91cafc063d364338b601f5a169f4dfdb2d672336956d45000c14814039b0b",
	"assets/pokemon/anim/ampharos/anim.json": "348131c7ea6e341a683ea15885f879a2004e795a2408fb77dd629e3a3e42f2d9",
	"assets/pokemon/anim/aron/anim.json": "2203ebda514a0d292754bda4396f46752869987f75f9c0ea52d1efdffc3462e9",
	"assets/pokemon/anim/azumarill/anim.json": "afe2f3a65a3ff003d1149d42d475e059ecbc166390946e7d912265685504653d",
	"assets/pokemon/anim/azurill/anim.json": "e6e271e9d9bf11205fc7dfac44ec33d26383f9fa5369559beeee4175a3871645",
	"assets/pokemon/anim/blastoise/anim.json": "97874c235b0ee476668cb2478eeba40200a17e37abdb672929cb8549e2f61f78",
	"assets/pokemon/anim/bruxish/anim.json": "a50d5618ce4bcb5ee56839c8ba37bfcdcb946aea985c93f12f0be086ac8b4464",
	"assets/pokemon/anim/budew/anim.json": "204e7d5dea89a78c1a71a668a951a5da213f823f48e1b96240667dec579eff21",
	"assets/pokemon/anim/bulbasaur/anim.json": "215b58c2ba47907393568291c3dbbf6289b1b0727e5a2352147b0c3c077a0202",
	"assets/pokemon/anim/butterfree/anim.json": "eb1e84f9dab8910d89bebaf4e3100dc93f43065871f3e09c582da5c4100dfce0",
	"assets/pokemon/anim/carnivine/anim.json": "88caceb86af2bce1effd7823e2e05e2332aa272ea3da962b486b1d38bfe4b9b3",
	"assets/pokemon/anim/caterpie/anim.json": "6e6238847467ef55ed93dc2ea8b6226fda731e4b9464563b6c29878136449379",
	"assets/pokemon/anim/chandelure/anim.json": "d102ed79972bf9e612f5487e6de640b6279bead747d5b755d8de9d0e1879506f",
	"assets/pokemon/anim/charizard/anim.json": "15952c04d9dc95fc4b457d112b5143be61e3d196b1a2483c6079e8ba9f97b43f",
	"assets/pokemon/anim/charmander/anim.json": "cb05dadfaee15634fc50d172ff71ac00d9ae5b15cf0cbc56396d4f0cd52eecb3",
	"assets/pokemon/anim/charmeleon/anim.json": "99202bc439dece1b59899dd29672a674e2a96c44ed1cc3a558023012459d87a3",
	"assets/pokemon/anim/conkeldurr/anim.json": "c3b218d2aab4e0b67b1a116c202ca0c11ab2218b4882dfeefd5b0ab3d08a1bb4",
	"assets/pokemon/anim/crobat/anim.json": "4b6ef8cc4e7f8002e1eb5e36be278cf3cad957913edebfb3cfe7638fcc5f8205",
	"assets/pokemon/anim/crocalor/anim.json": "e5418ac5ca754f3980c344f810f58de991d7919b820c44adece900ce453e6d39",
	"assets/pokemon/anim/duosion/anim.json": "802b90e3df604899ae1e16d99994860bb8597057ece33aded3a90fed8f15b5c6",
	"assets/pokemon/anim/dusclops/anim.json": "9ca38e058a857948d49f7e2f2509f825ff1e51c4a47b2b2f5f1c4a17df1be338",
	"assets/pokemon/anim/dusknoir/anim.json": "a7d0ef8f65f6c347b7941f5fffb415c171a91b6aeb72a0ccbf40b49417680c8a",
	"assets/pokemon/anim/duskull/anim.json": "b35b402f040c96d2431f4baa0acfd1cbcf24fb4058248627c767d4d12e3f1e17",
	"assets/pokemon/anim/eevee/anim.json": "9099b6288815fca98f0cd5a90eed218ecd96fe98b3209c77df7835b13c517dd5",
	"assets/pokemon/anim/electabuzz/anim.json": "91d4ddc2fb472a8d6bf7243256ec4144b4d5a76a5c633c0d0befb9ba3fc49c56",
	"assets/pokemon/anim/electivire/anim.json": "7bd822b9cbf18bec803faf0636cc2e4af762d9fa76687ba1ad69ff45593d43c6",
	"assets/pokemon/anim/elekid/anim.json": "7c7e70d84cd9c955b96d66937a643b195618d67db710514372b4497325365188",
	"assets/pokemon/anim/espeon/anim.json": "621cf5ea3e3181acff5df5adffc205467cbcd5ae7380bd1be276d6fdd5455609",
	"assets/pokemon/anim/exploud/anim.json": "00895ba184dee7c4efd7d9a64c977ca486cb8956f3b17dc857be2f9a9b1bd1f6",
	"assets/pokemon/anim/farfetch_d/anim.json": "cabab1be4695ed9c49acf5dd5fd87878d12ac541d3aac911dd99d89a7163f973",
	"assets/pokemon/anim/fearow/anim.json": "564ef5ab3c0cef448bfa94d35d4e6c3248105d69f0dd285e58de2e16747e819d",
	"assets/pokemon/anim/flaffy/anim.json": "e2db2c1018482ae39b4255a8b52da59d9b6e3ef75a31908b37d2d56dd5530bfa",
	"assets/pokemon/anim/flareon/anim.json": "824279cd4217c2ed94dbb33517219d322815e692e45fa3b1cd2a03622f9dc0bf",
	"assets/pokemon/anim/floragato/anim.json": "3a8e41a181cd5321e45d56f92c9749c5bd8da942faa28771e5324e480c9d7fa8",
	"assets/pokemon/anim/flygon/anim.json": "34f849a2d9ea737c31f730e97af307e205da16e1cd4751c1c0de8c277b36398a",
	"assets/pokemon/anim/fuecoco/anim.json": "48b6d0243ae8819a5f81504438c029f139494563783b9ceb48daf6b38de7a90f",
	"assets/pokemon/anim/gabite/anim.json": "c7c80540898028b38e69210f6792c3368c6cec379995b830b73891f8fecf7d6f",
	"assets/pokemon/anim/garchomp/anim.json": "4813cddb288ef154a48b6a0249b8782fae03fb68651fd8986d4697ca6cfb9927",
	"assets/pokemon/anim/gastly/anim.json": "ba712522fa05ebe6096638d92f2f9e8d6f93e77cfc83bf81582d55bdadcdd467",
	"assets/pokemon/anim/gengar/anim.json": "b51470221533b5e9b1ef6cb2deb7a6fa189b221ab3d8d8dd251de615ed3b5218",
	"assets/pokemon/anim/geodude/anim.json": "0137937dd5dc132c362382d0c2c0da94fff0032afe8da8fbfd0c06c984fbb298",
	"assets/pokemon/anim/gible/anim.json": "48b6d0243ae8819a5f81504438c029f139494563783b9ceb48daf6b38de7a90f",
	"assets/pokemon/anim/glaceon/anim.json": "7c7d98cc28bf1efae9c159d8819e0418622c8287141149cb472238a17d0f7850",
	"assets/pokemon/anim/golbat/anim.json": "cd195376325b59b8c2a8d73c1e1603ffd5919bc5404bb0b32ee5fbe0a6267a88",
	"assets/pokemon/anim/golem/anim.json": "9ebc6fd340ed99d67bcf3cd9d8bc35fa4114b8b735eb48eb28cd00b28ca9621d",
	"assets/pokemon/anim/graveler/anim.json": "89dc565be8902f17e5d7084a5752c7c65902016adcfdf0fbe0ca0af9ab76266c",
	"assets/pokemon/anim/grovyle/anim.json": "12c5809f84fee7eeb1bea8564d6a78fd98a4daad87dd0a88b796e46ee98bc578",
	"assets/pokemon/anim/gurdurr/anim.json": "8d431d89d62bd0a404971ce094d74639ff1b76f901de5485b3fd35bc429cabea",
	"assets/pokemon/anim/gyarados/anim.json": "0353fe5a78ac2552cf2d07f296489e5e025907fdfb333af227209c835c7d097a",
	"assets/pokemon/anim/haunter/anim.json": "98e11d86f7fa7cec403a325872611e48b8c441038fa942f830bcbd627d6f4a77",
	"assets/pokemon/anim/heracross/anim.json": "dd751a4ebb317e3abaca36bb15352f25ca90d03dbfa18f1935938dc26eba2fcc",
	"assets/pokemon/anim/horsea/anim.json": "666df7ae3665b7a4e6a57b5a790dbb4360c5af60af944f47780ff4245362e954",
	"assets/pokemon/anim/igglybuff/anim.json": "5fb572fb032dd6ef23223fffba1e726e400e855994e8952315fe962683ddc675",
	"assets/pokemon/anim/incineroar/anim.json": "d82d612cd496dab0e71d744fba3ab60b7a7969624e5440f16260422a4c326135",
	"assets/pokemon/anim/ivysaur/anim.json": "d3cf09a3288999bca99aef0ca2302cba5c85e13838edc9d17cb9312c6ab61d5b",
	"assets/pokemon/anim/jigglypuff/anim.json": "0d1c05f030394adaaa2439f62c6c411aaf4cc3a35270bac898120631c0dd658d",
	"assets/pokemon/anim/jolteon/anim.json": "d28ad4b1fdc5c9fd00a4bf6461d93831a543fbf2a06e4069f9b7a26a99466411",
	"assets/pokemon/anim/kadabra/anim.json": "79384da909716e158011d129b8f11ba1a6f1b0977041c98885732ec4b07ad255",
	"assets/pokemon/anim/kingdra/anim.json": "835d35a4ded337c4c2d4d02fd49eeab3ac0c7b0b38be764a2899415a884bb7cf",
	"assets/pokemon/anim/kubfu/anim.json": "a86dc2266a99aafc73c2a80bf3cf11623307c7af34807b9d0b72cf6ceadf5344",
	"assets/pokemon/anim/lairon/anim.json": "0d2e914b7fa98dc46e4e088e0facd851f1914db80c3ebc944c532e7331e48beb",
	"assets/pokemon/anim/lampent/anim.json": "d102ed79972bf9e612f5487e6de640b6279bead747d5b755d8de9d0e1879506f",
	"assets/pokemon/anim/larvitar/anim.json": "e69d53c3bea5b1b228c2a16f125eb60402931936022a13c0b18c9907b0b2658a",
	"assets/pokemon/anim/leafeon/anim.json": "bc8ebf8bd80b19ac2a935389ba7f8560fc0550ef9a16fb2e4b8135afc0b8fcb7",
	"assets/pokemon/anim/leavanny/anim.json": "5b04d231a2334c608fd5693b09a5b258a1e085107850def753bba919ee5e60e7",
	"assets/pokemon/anim/litten/anim.json": "5bbfe2669b9baefd79739ce20f9e1ddf91950fd64e31a5a7aecfcfbe82ec3a03",
	"assets/pokemon/anim/litwick/anim.json": "6d680e9d9e3e3a51c4246975d313ce0048e71e93908119bd7fef14a217f3bb3c",
	"assets/pokemon/anim/loudred/anim.json": "a226a8a1926e8e08b90e6d7d6fec18fa8e01f4f24d0c34f1681ae6f54035c347",
	"assets/pokemon/anim/machamp/anim.json": "1993c21a8c2ade4345dfcb750803b1443e9251f8491b591f5ba4c41dac2bdf9f",
	"assets/pokemon/anim/machoke/anim.json": "002f7799d4867c33e7b4c049234123a2c89cf4458dbb7eb2da147108724a04f4",
	"assets/pokemon/anim/machop/anim.json": "378452fd522081aa9d0fb01dd21859ad5c87dae94eed2ee90b91502c794bcd99",
	"assets/pokemon/anim/magby/anim.json": "8a918655808305b67fe6ec852a0acc2ec105f190723e00c1e5507c0768981edb",
	"assets/pokemon/anim/magikarp/anim.json": "45d49d3471dfad477a53ef32c897f69e44a0ed7dcc76acde640c78270e87039e",
	"assets/pokemon/anim/magmar/anim.json": "672dc2361b7f05dd311a0435d7a4f17dfa32d3a64242d4d2e698c4be32583a83",
	"assets/pokemon/anim/magmortar/anim.json": "d10139617b5f3067fcb41d7e4c44bb6bc2f89862d5a2147702eac6a957e7eccc",
	"assets/pokemon/anim/mamoswine/anim.json": "4fa06abd1e5d0812f783d67dbcd5159864515f9a184196042cb89275ceebd8cb",
	"assets/pokemon/anim/mareep/anim.json": "283576fe5ed7c7f963698d7d79f415d1cd092ff2c2266c4226991d01f62d9a9f",
	"assets/pokemon/anim/marill/anim.json": "542e725db5413cc247a8fd71e6f332912a0ce7ba09592bcdbc9480076df85bab",
	"assets/pokemon/anim/mega_alakazam/anim.json": "a538c86a238b3ae621775a04179b1d26488a007b4375e7cf9e688eaa68b3ce17",
	"assets/pokemon/anim/mega_charizard_x/anim.json": "34ef26e6de5b3c8990ee90817608143b7bffca2b06fd1f80c882d9b65065653b",
	"assets/pokemon/anim/mega_charizard_y/anim.json": "852f832373ee5a91379b1bfb6493918f2e973cd5a14678c5100d4cc034d26c46",
	"assets/pokemon/anim/mega_gengar/anim.json": "b51470221533b5e9b1ef6cb2deb7a6fa189b221ab3d8d8dd251de615ed3b5218",
	"assets/pokemon/anim/mega_tyranitar/anim.json": "a7ca72ac97c3af44e71045bcf667012d51e8ed5b215d46e87c05306acebe9126",
	"assets/pokemon/anim/melmetal/anim.json": "b1a8e56787c6b41302afe346698a9956710d4910acf0ae1662259a07b646f26c",
	"assets/pokemon/anim/meowscarada/anim.json": "a1b20f52d1ceee98360fc41bfb1d4b0099f23d5f85da66d0ec2d065260b0049f",
	"assets/pokemon/anim/metapod/anim.json": "c4818eeb5a923a23cce2e66c6420bbd2f2e9fd1d59e97ab3578ba1b7311112ef",
	"assets/pokemon/anim/mimikyu/anim.json": "d1de0a03fbb9aa0fa9b0e9c71e354ea0fccda9469ff03f532912ed31ff5a4ec5",
	"assets/pokemon/anim/omanyte/anim.json": "3bd62b09862aee95fce8890ef8d987367f0903f7894db51475bad7ae3cfe2cc2",
	"assets/pokemon/anim/omastar/anim.json": "f7cf7f928652afcca9eda73195a6bad34baa7ad81de2a946b0d9cdca190f927d",
	"assets/pokemon/anim/pawmi/anim.json": "9d4d06ed03d1613d58093c017862f45fe661992a8e7e2bea6e45f0643b6506cc",
	"assets/pokemon/anim/pawmo/anim.json": "a42ccc8117cf536151f9d9dd45a64817f032349093f7c03114a38e0fe24cc9a3",
	"assets/pokemon/anim/pawmot/anim.json": "a42ccc8117cf536151f9d9dd45a64817f032349093f7c03114a38e0fe24cc9a3",
	"assets/pokemon/anim/pichu/anim.json": "cf8f0ebe47ff445d2a42e07f4538aa89806eefb12aa2cc4487035addfe565500",
	"assets/pokemon/anim/pikachu/anim.json": "32223c403043c92473f2f6f83f682bed1050462fcb055976f379f2d1fb201982",
	"assets/pokemon/anim/piloswine/anim.json": "323b58f7b374ae801d2d83818c7928db1731610f5aa8ebdc279e2985664111c1",
	"assets/pokemon/anim/pupitar/anim.json": "55ee52c0295e22b7103495a4431889680e1af2e498f2e0510d9f638706452e24",
	"assets/pokemon/anim/raichu/anim.json": "a42ccc8117cf536151f9d9dd45a64817f032349093f7c03114a38e0fe24cc9a3",
	"assets/pokemon/anim/reuniclus/anim.json": "1d80a5a456adb5ce1cf7253c8ea5abf47efde6dc8174225a97339ba3f546467b",
	"assets/pokemon/anim/roselia/anim.json": "f359f6d65c58fd08b7cfc6f72794e3ffdbb3aa18a38f2ad003c5b414d90d9dec",
	"assets/pokemon/anim/roserade/anim.json": "2574d5db19f6a47cb39a44062e4262e84cdf6f8bd35f830634cb2f1f7b1a6b2f",
	"assets/pokemon/anim/sceptile/anim.json": "2b72a4da3ebd2eb130a5f546561afd1008e02845437c6462bc1fa929e7a8af0e",
	"assets/pokemon/anim/scyther/anim.json": "a057425ef10ae441638c6b3201c50e9c5ab43651027aa9a6cda88ab254df6a80",
	"assets/pokemon/anim/seadra/anim.json": "a5440e68a5c72303a1bd81761e7b6d9d5f0938cf1c39a4da091a0953ea48a9c4",
	"assets/pokemon/anim/serperior/anim.json": "71605b489a523a596d2abc11573c20131a7aa536483944b51600d0df75b63dc4",
	"assets/pokemon/anim/servine/anim.json": "6f2e667da9e427f9e2855cb2baf3dae98ddc8152374b042a81c4cf960b8fe4b9",
	"assets/pokemon/anim/seviper/anim.json": "939b8ba701966636075c2db9b4e95d4cf52e6e58c2db8268c05fb272d6bd83bb",
	"assets/pokemon/anim/sewaddle/anim.json": "3bf97f0e92ff0d35ada1485b7b74a837394a4a75674df281dccdd255bf259621",
	"assets/pokemon/anim/skeledirge/anim.json": "e5418ac5ca754f3980c344f810f58de991d7919b820c44adece900ce453e6d39",
	"assets/pokemon/anim/snivy/anim.json": "616de6b12e2ebe4e6e49b86fa50882ddee3dd4582b2e92eeccb86733cdb5ea5b",
	"assets/pokemon/anim/solosis/anim.json": "95e8e24eda0c33cf5f83534817c81591d11b01f14d22d568c25245883c10e2c3",
	"assets/pokemon/anim/spearow/anim.json": "f8a7fb40a0f9e0ae758796e8d285c0f1106b1c33532f34eadaf04556fe8be539",
	"assets/pokemon/anim/sprigatito/anim.json": "24ba2618fc3bdf994eb166e5a025a01fd3cf31d68d5cd61daf186b51725ecd5f",
	"assets/pokemon/anim/squirtle/anim.json": "202fa34455c7cf20d52918a98adff9360f1803cc01d96d926ea5c69a69589e67",
	"assets/pokemon/anim/swadloon/anim.json": "5b04d231a2334c608fd5693b09a5b258a1e085107850def753bba919ee5e60e7",
	"assets/pokemon/anim/swellow/anim.json": "019cb1399c5ead59c719f0947fa1675f054ec3822eba9d6aa9c224322984b8cc",
	"assets/pokemon/anim/swinub/anim.json": "e0631efb091c8633b75908d08430f835f8e8343aaafea30294fd4d1f208f0794",
	"assets/pokemon/anim/sylveon/anim.json": "081ef22e7e0c0a372fc874177ae7caa48c13659f6f424208808ac3314ed84c95",
	"assets/pokemon/anim/taillow/anim.json": "62c7938bfad410439b83b3a8172e2ef717d1c13f9fbd12e70ee6ccfdf46bd72d",
	"assets/pokemon/anim/timburr/anim.json": "a57c178a2d1e0ac8006c106934b07fa42ed4babf247eb0a4ac9545f31b3929d7",
	"assets/pokemon/anim/togekiss/anim.json": "958fbcaea90d60a2f7e99de82f8069c7cc48cabc69b66cf545c21543e9dc5487",
	"assets/pokemon/anim/togepi/anim.json": "17e9ca72db48a72ef2e8aa0e4936fb2f9f9a62d3404a8fc3858d7d416d9dc575",
	"assets/pokemon/anim/togetic/anim.json": "eab0edf28d74af8dd33b039cbf8d04b6cd21e9c77fbdcb6bc3e47f730b4ef905",
	"assets/pokemon/anim/torracat/anim.json": "4ce127047626d51c3c421c0a31e5ee5131d4e22785a81cbe60345536d7f7ee36",
	"assets/pokemon/anim/trapinch/anim.json": "d2b660b9050c721c49340db17e0b4963b5b483b46c74c72d9032a60a40013383",
	"assets/pokemon/anim/treecko/anim.json": "a1d5624cf9fbf478c5746d93a9fd30277bb1117b1022d6f48c0b6d6dd054089e",
	"assets/pokemon/anim/tyranitar/anim.json": "ed5cc0570e9c4f2fb77faf490e6e6348abc13c0c3b5439ce64f9375e4d79875c",
	"assets/pokemon/anim/tyrogue/anim.json": "ff94fee3cc29845f04cabfb778e359f3fec111626dd07fafd91a7bd9a0324f6b",
	"assets/pokemon/anim/umbreon/anim.json": "78fc5c30a164b5b9d1a73b0c41b9b96ab59d40a03dee5f01dd10cdc1177334fb",
	"assets/pokemon/anim/vaporeon/anim.json": "699199e5e30148826ceb45cce511542fad0a877fccfa607236a8bf0458685ec1",
	"assets/pokemon/anim/venusaur/anim.json": "64d24b68acfdae0f4d4ae25885bd8cc9e078433f60b817f1c07bec5d7621d8fa",
	"assets/pokemon/anim/vibrava/anim.json": "2ffb8e8d7776bc27d0f06567bb6d9ab5d328070e16300526c771f08baa17e802",
	"assets/pokemon/anim/wartortle/anim.json": "d8146842d1ae0ea232d1dd9c2a6522a52220d0899245c7934d1b06c35571e3c1",
	"assets/pokemon/anim/whismur/anim.json": "4ee57da9d67d143b095e11069db524066c306b90d9e9438fb9ea3537a64add1a",
	"assets/pokemon/anim/wigglytuff/anim.json": "9bb3e470633047571da7a979dfae697e70b8e98bce1a8f41fd398732deb7dc42",
	"assets/pokemon/anim/zangoose/anim.json": "e24626107a20bc43e875d65ce145ee3a3ac071de52a8d7e7d8e535b7f1520202",
	"assets/pokemon/anim/zubat/anim.json": "ef05ad9f755287f6fbb444d97615b153d3b5ff5007a22e15e256b92b7b0f4b23",
	"assets/pokemon/anim8/abra/anim8.json": "5b7f059bb254f2d65562eb71dd2bd1a11e10851140e5bc0c1f056ed751a8e864",
	"assets/pokemon/anim8/absol/anim8.json": "ee483a4cd5e1293ad437da6ffa72866b691e3960c2d426c312b4597fe4ff6825",
	"assets/pokemon/anim8/aerodactyl/anim8.json": "09ddce6d1caef96ce908ad4b991f59486ece30049f288473a3739cd7e488b89b",
	"assets/pokemon/anim8/aggron/anim8.json": "f4876fd7b0c7da74d0f3797bfa34cca10b42068691f5537c7c70eb01e3c4552e",
	"assets/pokemon/anim8/alakazam/anim8.json": "1ac19495860d98cb5ff12af732f099d359967c9bb4f79c9d964670ca265c5c4a",
	"assets/pokemon/anim8/ampharos/anim8.json": "ccd09c296a00a4e65eed93950a947b5f0adc9b08b774da9ce897f124287655f2",
	"assets/pokemon/anim8/ariados/anim8.json": "252e917814b5b09aca9ed6e65a109d446bef874c270f24c4e2f24b75c39e14d2",
	"assets/pokemon/anim8/aron/anim8.json": "e78aea25f41e65b9d66bb263e720fc0c95295a95d3df8534aae7e6f014200a18",
	"assets/pokemon/anim8/azumarill/anim8.json": "ad4e71130fdf7d4d64e6ca56daadb45c815cb9d32bc38840cf970ea875c73039",
	"assets/pokemon/anim8/azurill/anim8.json": "fad66bc915c5048096da7c85b4a70e61a5e06244e2958dfe6997883aefd8d445",
	"assets/pokemon/anim8/beedrill/anim8.json": "96af16e75b176df3ffe3ef5850efd5fba350e718a534dfeac1ec74112cca97df",
	"assets/pokemon/anim8/beldum/anim8.json": "ce3b3f27a7f63dad4747b1678c128dcda10a326f6b0a3c8663e8ac737331a31a",
	"assets/pokemon/anim8/blastoise/anim8.json": "4551ca21cedb620fb162ad9747da6f5dabfc1db8aba1cc3d015839eed32df4c9",
	"assets/pokemon/anim8/bounsweet/anim8.json": "ebb15f0947ab120443c906d03e065ca507ce1899a3ec3bbfc4b7aa307666fb66",
	"assets/pokemon/anim8/bruxish/anim8.json": "1d0bf8a2fdf486720731539bb8ab914658a408baeaa707d6653af53d9af95f8e",
	"assets/pokemon/anim8/budew/anim8.json": "22ac5dc41055ea2f3f78ea3c31d03e7dd475f32000fb3eae33d2ea899d81e42c",
	"assets/pokemon/anim8/bulbasaur/anim8.json": "20c1732cd2ae9254b028d828c538f1a59329e366f494cd89cd70978b01726509",
	"assets/pokemon/anim8/butterfree/anim8.json": "274e239b300b6a888eaff462f5e56cd1e26a7bbb6edb994f762ca16dc8d8056f",
	"assets/pokemon/anim8/carnivine/anim8.json": "1517e1826187e996a0d57029a2fedcca2c8176a48f211b2027ea087e1c19df84",
	"assets/pokemon/anim8/caterpie/anim8.json": "a8f02bc09537239ef775e2a08dc10e7230c027ad431e1a6cc533db4fd0a19726",
	"assets/pokemon/anim8/chandelure/anim8.json": "b07f3af2ea9edfee2a216ccf612fb4fd40dbbfdeb41f066b52f430b70338b284",
	"assets/pokemon/anim8/charizard/anim8.json": "2650f219f9b0cb44ea3b7c12b82bef200f4f64cc1a9196922e3e66bc65338cc3",
	"assets/pokemon/anim8/charmander/anim8.json": "39eacf4682d90b1f662a1c79b91635017bcb42bdee56c52147e43b5de0eaeea4",
	"assets/pokemon/anim8/charmeleon/anim8.json": "3cb09952052c556b52cf55738e88b6b24c192e2a2bec6bb2160c6e229db2069b",
	"assets/pokemon/anim8/conkeldurr/anim8.json": "0cf38c5b06ea1afaee4d8b293ab264bb4c99ca733697e39f7532be5d31a6fa9b",
	"assets/pokemon/anim8/crobat/anim8.json": "cfbf80b81287ee4f9f3328d0b2104421312491b0adb64620b23a9415be2636f8",
	"assets/pokemon/anim8/crocalor/anim8.json": "9997a9b7f2d3898e6e98f21e25ce4f774c543843cee46f8d5f45df1ed50c7df2",
	"assets/pokemon/anim8/darmanitan/anim8.json": "944db58488ca148ca06929621227ca7ff4e1a119efb639d399f51f3b84ae015b",
	"assets/pokemon/anim8/darumaka/anim8.json": "f7e4e3880cbebc82f87d9a2c23bc8b8142b42da829362d4a3e81150328ed3aad",
	"assets/pokemon/anim8/directions8.json": "dd87cef670ca50012bae31e0ca128ae3be115f2e336127d39b7142a0f447db60",
	"assets/pokemon/anim8/donphan/anim8.json": "846635375db6f5acbb328bd937605fa95ab733f9523f99a656714b54621e552b",
	"assets/pokemon/anim8/duosion/anim8.json": "9db859f26cc210cfbb9bb0f553f97e5d4adc10f8e0adb607bdadc1abd32b3428",
	"assets/pokemon/anim8/dusclops/anim8.json": "6fae9735af07bd40b35a5c801e5546371b765b6b800c45e3c0f0ff5a8beca4d7",
	"assets/pokemon/anim8/dusknoir/anim8.json": "cb11432888e4bbcf075fc11e4a42403606c6f56d9bc4b681a157eb6f0cf67a71",
	"assets/pokemon/anim8/duskull/anim8.json": "ebe99e13d0545231f98f70fa9e8798fded27b58bd4932bbc085ff9f3482f7c6f",
	"assets/pokemon/anim8/eevee/anim8.json": "41578c280424df77742cd00592556dc1ebbf85068ee6c0c3bbb14f785d76ddff",
	"assets/pokemon/anim8/electabuzz/anim8.json": "22cba791769ac916451ee27bbe173c8c3d4a3b0f86466c0623224b9a843e6038",
	"assets/pokemon/anim8/electivire/anim8.json": "a5eaf7c6b855c9d92de3dc920dae29958e3dff9e7a3bc80f3e742fa52e7e63c2",
	"assets/pokemon/anim8/elekid/anim8.json": "8cb390745211f9ec9ecb6ca2c57ec8b723c03b9fd83687b41305b355874368c5",
	"assets/pokemon/anim8/espeon/anim8.json": "75c91cf6ea59ffc4dd0424422fa95cefc9fa5d338857a16c1c1f36536df5e142",
	"assets/pokemon/anim8/exploud/anim8.json": "72ae757165c2b45590ac5b6830114e43472fbd5c99023cf8d65ad65fe64b0019",
	"assets/pokemon/anim8/farfetch_d/anim8.json": "f6b3dd032e59e9f494deec1eab8716cc005dbe66bb4aa0c5bf78e7551f32f181",
	"assets/pokemon/anim8/fearow/anim8.json": "75905a7a3ab2f52824d21218e16e56b031ed102c69752226f92e5668a6054ae9",
	"assets/pokemon/anim8/flaffy/anim8.json": "62088eb8df070e616b01b2dcd59e9d71d70fac317b4f4d156fccb3a2d5492c4a",
	"assets/pokemon/anim8/flareon/anim8.json": "5a2d958ad57486a637b6164d3a9e3e9a6561c9adc70c98a423fb726de7feb81b",
	"assets/pokemon/anim8/floragato/anim8.json": "61063a3021537d5b942f5a43e31155ac65b2a581f62f5119e70ccc1743498f5b",
	"assets/pokemon/anim8/flygon/anim8.json": "e697b2eda5c4bee940f44a2bd21bd7c3a313d41e88bbb3500317553dd6fb2ebc",
	"assets/pokemon/anim8/fuecoco/anim8.json": "6e7a81bbf3527cd5e78ea9cec8bf23113f62046aa968916900db98460e813638",
	"assets/pokemon/anim8/gabite/anim8.json": "c05b02689f47cf53867f0aea939076cd4c9244f5396554bb0a05bce9bdedba7b",
	"assets/pokemon/anim8/garchomp/anim8.json": "90940bdfe5b560df83609a2f160809383f5f058a6d594047a04de2358a424079",
	"assets/pokemon/anim8/gastly/anim8.json": "bc5d31dcb57309cd0d348eef800e0e1e20e7b8578f579c3450a28ba7e2c2aa6d",
	"assets/pokemon/anim8/gengar/anim8.json": "eddf2da68b37b9febcf4ec0cce27d0607e949c66da7c30f40305c67f677b7041",
	"assets/pokemon/anim8/geodude/anim8.json": "26ca14dbc98e01a55fcde439e73d39c7855190646cf55a96e9dae14f56a231bc",
	"assets/pokemon/anim8/gible/anim8.json": "6e7a81bbf3527cd5e78ea9cec8bf23113f62046aa968916900db98460e813638",
	"assets/pokemon/anim8/glaceon/anim8.json": "48343418026140b44b74a917ab8363a000e9ff12dbd2ff15e860be9194b2802e",
	"assets/pokemon/anim8/golbat/anim8.json": "203a0047a1cfaa9e0328285d056ab0eb1c9cd5f7263402f65e1c4c59f1a8ee7c",
	"assets/pokemon/anim8/golem/anim8.json": "9f9bdb5c7761fbfaa7f65345f0a662b7e95d493bec61ce364dac613fd6e515f4",
	"assets/pokemon/anim8/graveler/anim8.json": "b2f2f4e502bc913bbc1acd774e8ca74a2fa6c4512fd888ed79641bed0d30234c",
	"assets/pokemon/anim8/grookey/anim8.json": "eae8897ca19ebeb9ddf15152b87a5851bac998bceb858ae2f9b21b028e47c02d",
	"assets/pokemon/anim8/grovyle/anim8.json": "b4c266025f9992279e49065e43b17099ee65ea0a307f30c120f2e481ae8bab9f",
	"assets/pokemon/anim8/gurdurr/anim8.json": "047e5c929e1b1d4dab948b00d0ab7f2ec82ed2a286af9d63bed80836d2ee3069",
	"assets/pokemon/anim8/gyarados/anim8.json": "382b9bfab879626da48db1cc2445a4045667f4cee10b2d0befe75ad9023865ad",
	"assets/pokemon/anim8/haunter/anim8.json": "ceb0088750b6bce1734d186d54f91333cb884d3f6b6d0df1d1b57f3d6c214720",
	"assets/pokemon/anim8/heracross/anim8.json": "55515036fad97c16b3de39f2236b717f9aad14b62cd5cfe6e6a6938b3e38ed44",
	"assets/pokemon/anim8/horsea/anim8.json": "f4d7bf30fffab77e4adb1544a6e470d3b536ff532cf7b3fff89a6ab46abd722d",
	"assets/pokemon/anim8/igglybuff/anim8.json": "6e5d0c61b4d2e9fd82393021f8d04097d9c7e55bc3088394d756d5eedc0f2c60",
	"assets/pokemon/anim8/incineroar/anim8.json": "3c0547b4021d9760f5dcb278c3aba8954d67e6d16779da241e678a2dbda1fbc5",
	"assets/pokemon/anim8/ivysaur/anim8.json": "70748fbbbf35baf34cc90e3e0d31cd1ea5690c75bc6fc6f0984f4f71bcb8a149",
	"assets/pokemon/anim8/jigglypuff/anim8.json": "c18cf9adb6c3676003bdbd363cae42a25fbc2a71d942693c941d90fe6f2f54a1",
	"assets/pokemon/anim8/jolteon/anim8.json": "da224a0af68bd182c396804d3740cd8ed55ba2c49a8114d3b4c7d980fe456d86",
	"assets/pokemon/anim8/kadabra/anim8.json": "17892ad9b7a593946674991ff75295d7e0591adaf0c54cc82ebd5624e01bc1dd",
	"assets/pokemon/anim8/kakuna/anim8.json": "6d57cb9a768a41e8c568d52b7ca4e3651d61c3c18abf2ebde5c8f6fe5607ae11",
	"assets/pokemon/anim8/kingdra/anim8.json": "f7930acec68dfcc30e844130935cc7d3316a7d047efa8c46af9a1d54a82b8a49",
	"assets/pokemon/anim8/kubfu/anim8.json": "27ad137deec19a596334580059d615b84644a1e83b104bafce20d48009adea17",
	"assets/pokemon/anim8/lairon/anim8.json": "4df5bbec18447a8aff40b9c0a66bcc79757d26ffe26d212bfbf4f2c267eb91e6",
	"assets/pokemon/anim8/lampent/anim8.json": "b07f3af2ea9edfee2a216ccf612fb4fd40dbbfdeb41f066b52f430b70338b284",
	"assets/pokemon/anim8/larvitar/anim8.json": "79cbba3dd931f642bc361732cff82db1d3be7f05b36d29d9c36506ce3e4a6d86",
	"assets/pokemon/anim8/leafeon/anim8.json": "d237dad22f33f22c311559d319e02dd7bfc5e9fd9507df1c90e02dac19467ea4",
	"assets/pokemon/anim8/leavanny/anim8.json": "5c97a6dba388334e2b42e34593e50f536d33d0287608efd664f86b2f634011b6",
	"assets/pokemon/anim8/litten/anim8.json": "8395c95f39cf490cda71446b9c4834dfda1b181cbd5dd27a5c7b22e7df66eb47",
	"assets/pokemon/anim8/litwick/anim8.json": "1630b1fca68af1c8c863daef79cfb16774035d17990119b6418e634f92838f18",
	"assets/pokemon/anim8/loudred/anim8.json": "a37b0f894176dbbabb4c57792421ad10b7e75183327e8a2927221104379eb0c7",
	"assets/pokemon/anim8/lycanroc_day/anim8.json": "5ac2f6197c230c601250089ef2e177036e1e55b3e6e02762e5c467b81b7b181d",
	"assets/pokemon/anim8/machamp/anim8.json": "2b7e2c7c0745fabeab94b881d0da1212d24fc188bea8cd334d844d2d2777b44e",
	"assets/pokemon/anim8/machoke/anim8.json": "a428c91685d7e2a6757cad3dab328d7fd83704408cccb03be79b4c69eb7d3157",
	"assets/pokemon/anim8/machop/anim8.json": "fde23878457dd53bd969548267b0201adee262c62526f10c8cb51bb54c0c11fb",
	"assets/pokemon/anim8/magby/anim8.json": "d5dd871044ae2c2b69fb094dfa1c98dcf1c32ff0abc6d8a18082deda0a06f548",
	"assets/pokemon/anim8/magikarp/anim8.json": "8f6c6fda53393552d91496a2455fe7c56e5aedbd07c4f83690cb95c5875e6b79",
	"assets/pokemon/anim8/magmar/anim8.json": "ee0f01ddaee1c2b3bdd80507e0b65ae940ac14e502e49d666688de0fbfcda635",
	"assets/pokemon/anim8/magmortar/anim8.json": "6ff70c0d033de89470ce864584cc46e3402be07dc1ee68f47af1ea2fb24c7173",
	"assets/pokemon/anim8/magnemite/anim8.json": "59cb373f8f77578cd6c1a285c0843c3c78051923fb729c911ea4bc700e99dd17",
	"assets/pokemon/anim8/magneton/anim8.json": "4d4f33427dde2a87c9a8744d1a7c3871571cffb70b813b105e8aee308321c952",
	"assets/pokemon/anim8/magnezone/anim8.json": "24e0cbebb42bb3ad558e3e8f3f18cee0ccb6f97d3bca3780e1d6fd1f6f4f949c",
	"assets/pokemon/anim8/mamoswine/anim8.json": "edb5d30eb4791472a4ecab0a0cb70086e8cc2f9c67569935d0149288a730bf8d",
	"assets/pokemon/anim8/mareep/anim8.json": "1d3d31ec1bf9a68e08ef8a6c2fda5b90b03cbfbf55d82da0ada702d1295867c8",
	"assets/pokemon/anim8/marill/anim8.json": "b4f6ebf25e7bd6359afe6bf0afbe9310611720d59db3762fbe50ca552fc8ef5f",
	"assets/pokemon/anim8/mega_alakazam/anim8.json": "378633cdba4135974efd750d25093beeb5a457e5fc50a5945c8fd257598c47a1",
	"assets/pokemon/anim8/mega_charizard_x/anim8.json": "3f62314ca90502559ea5a6f77f73175cd8af4cd11b07039215913948b05fbf03",
	"assets/pokemon/anim8/mega_charizard_y/anim8.json": "b351b33c91e371b9f9efd6c6ded6891dcb6118c3f319d8871f9d7c1a3e2ca9e3",
	"assets/pokemon/anim8/mega_gengar/anim8.json": "eddf2da68b37b9febcf4ec0cce27d0607e949c66da7c30f40305c67f677b7041",
	"assets/pokemon/anim8/mega_tyranitar/anim8.json": "c5640d9c5ab92f411eb765e4dfb2a26ea3689da832587872e1ed09106978487c",
	"assets/pokemon/anim8/melmetal/anim8.json": "75c56b06d67339bb2530b9a00d5285a35f618454033a2ecf2211b4d4c8458807",
	"assets/pokemon/anim8/meowscarada/anim8.json": "10d77f5472518ff4be799a2e9e9c5f6876ab11d7f7d2b53d76f0252abdc54cde",
	"assets/pokemon/anim8/metagross/anim8.json": "881d063559f1f32b5d9a46bc373daabd693e51c20ac79728cdd3b4dd6a50ba4f",
	"assets/pokemon/anim8/metang/anim8.json": "08c28d300f56de09933fbf449bde9318cc2b4544666dac8e6aaa2376b435b2da",
	"assets/pokemon/anim8/metapod/anim8.json": "6c858d69314482b207c317b3fe5edc1336dd6f6e6ce35b37c9be69e660365d24",
	"assets/pokemon/anim8/mimikyu/anim8.json": "970d11a0218312b8847bd1869a655fa3bb7cf8f8a4068c0c840ba5274ba567bd",
	"assets/pokemon/anim8/omanyte/anim8.json": "a114fa872c93da93cc8785133211810ac80a415902481cac5e210120053827ef",
	"assets/pokemon/anim8/omastar/anim8.json": "04073ec0920e0021200d79bc45ec01b9ebbd612f7f485973ed4efff8b26287f9",
	"assets/pokemon/anim8/pawmi/anim8.json": "21233639dec226225d2fbaf8f39711e64d6ee23cbf446e0f65ae99fa65aa8a8a",
	"assets/pokemon/anim8/pawmo/anim8.json": "622fe3e12d4c94eb04d454bd6a08f24bb59f4ea4c558261ff0904077a9316a8e",
	"assets/pokemon/anim8/pawmot/anim8.json": "622fe3e12d4c94eb04d454bd6a08f24bb59f4ea4c558261ff0904077a9316a8e",
	"assets/pokemon/anim8/phanpy/anim8.json": "7b9f54d65ad5c2b9b49d896fece1ba21efaa126faf5d6cbed1b215179d898804",
	"assets/pokemon/anim8/pichu/anim8.json": "8b2b3090b841ac3d1bfadf802f999891c5a22e5391ccb64ad47058a490569b79",
	"assets/pokemon/anim8/pikachu/anim8.json": "70a6462ff76347343a098ae92e42591b65bca1ef1eee80fe2c7a159be91b8eef",
	"assets/pokemon/anim8/piloswine/anim8.json": "08a27778e4f20e4218aea2500adef177e192f9585bb1cf8491daf69f62c76948",
	"assets/pokemon/anim8/pupitar/anim8.json": "c3e2dc430f53e0f1930ed47e1356c29d0812a1e3bbff34b095b9888976650b1b",
	"assets/pokemon/anim8/quaquaval/anim8.json": "859e1267e36377892b33ab8be90f4a6b86520a0e1a8949b811d62072a5ef2c7e",
	"assets/pokemon/anim8/quaxly/anim8.json": "aea476756882c44b902d33d7e5185dab0cdf78d579644fcd5d5fb7506d0ceaff",
	"assets/pokemon/anim8/quaxwell/anim8.json": "87fe1647d552d8d7d204d39f2a8bc08b93346fcc00ac46006ff8ace47f72bbd2",
	"assets/pokemon/anim8/raichu/anim8.json": "622fe3e12d4c94eb04d454bd6a08f24bb59f4ea4c558261ff0904077a9316a8e",
	"assets/pokemon/anim8/reuniclus/anim8.json": "73842bbd81fa464ef325994d99f337f9ae236a28f7a5606c3b19f4c0c3da0454",
	"assets/pokemon/anim8/rillaboom/anim8.json": "114353e374d19f28fbd05e087247afe0a92da8e90c3dc40934983af850f5bb48",
	"assets/pokemon/anim8/rockruff/anim8.json": "70eac06a15c78ccf35cd4d233f95fd4f919946c0f054cfb87cf0930849bc0f88",
	"assets/pokemon/anim8/roselia/anim8.json": "d1fff058ba67861d0499c422c4484ba037e67141960f9b2ce14d4205cb078996",
	"assets/pokemon/anim8/roserade/anim8.json": "f6ef92bdc69935227328ae8289b16e105ccc8f85d1fe2eb0c5c6ed37aebcc34c",
	"assets/pokemon/anim8/sceptile/anim8.json": "7b9aa6705a2b16f55e58a16ae94144ff165e72194bdfdbab68cb0b72d560ad9e",
	"assets/pokemon/anim8/scyther/anim8.json": "c602fbc97b1983d4c85c9503850a084ab3e0fa638e84cb8f185f58b8517400c0",
	"assets/pokemon/anim8/seadra/anim8.json": "09f3e1df8f636d0e7965c357b4d507b003d51c505c40b241bbbc2d6e622ff143",
	"assets/pokemon/anim8/serperior/anim8.json": "d08428f205e673e6e9e00176f8ea6929aca80e2bf38d1f873b8f5850283dd601",
	"assets/pokemon/anim8/servine/anim8.json": "091d24f72e9a425426c45dbe18bc3eb0b53cb7dca9728df3683b964a363d11a8",
	"assets/pokemon/anim8/seviper/anim8.json": "e8ed7ed9b7aecb6ec65c305fecca420b230844b54ed541cb171cbcb60bf76f74",
	"assets/pokemon/anim8/sewaddle/anim8.json": "00ea80408f5f7721a71272b0ccd50ce6226477b1abe6458c6fa49a19b05c3f82",
	"assets/pokemon/anim8/skeledirge/anim8.json": "9997a9b7f2d3898e6e98f21e25ce4f774c543843cee46f8d5f45df1ed50c7df2",
	"assets/pokemon/anim8/snivy/anim8.json": "955e566d5939ae45cd695e14a19d39446c1d017d74a7cc2bdb24184a9c23cf91",
	"assets/pokemon/anim8/solosis/anim8.json": "94738c6b23aed3f7b959ec7eb48c4cc97469ca3138113e40baddf0b0640005a9",
	"assets/pokemon/anim8/spearow/anim8.json": "65040a8495fca3721ff173eca99725d8948196063012dba802e7362faf581f6c",
	"assets/pokemon/anim8/spinarak/anim8.json": "6cea05e34eee100a3d2a8644e14b811265cc6a834572e9378073d55e8d5bbf79",
	"assets/pokemon/anim8/sprigatito/anim8.json": "6abdb3d3a339898e7fef41c6dbaf0979b4bff3cfac669a9f95662341072b4e33",
	"assets/pokemon/anim8/squirtle/anim8.json": "2b45ad5ecd4c99692fae1dd73ac27b3c249d68ee372c790d58e5698f4f702255",
	"assets/pokemon/anim8/steenee/anim8.json": "c5e841d811600d6e24dcda8ddd31ec060ffbaaf23857b60d479fcdd70bed6226",
	"assets/pokemon/anim8/swadloon/anim8.json": "5c97a6dba388334e2b42e34593e50f536d33d0287608efd664f86b2f634011b6",
	"assets/pokemon/anim8/swellow/anim8.json": "9f90d7009d9356b8d81c8ea51f965334956ecf5a0ea1b2012d98643b546c2739",
	"assets/pokemon/anim8/swinub/anim8.json": "8cfa9235e0c56124fcbbde1153c02655cf306b5e8492c868052ff926a291b94f",
	"assets/pokemon/anim8/sylveon/anim8.json": "97499daf63208ee96befb5c7597ef3ecc2e6f2bf5957cf02469b5967d0f6ae07",
	"assets/pokemon/anim8/taillow/anim8.json": "4b0b0c878e1ebcfa5e55b3c6812a1c9ac7344f364f21dd24d2d152b96efbdaf5",
	"assets/pokemon/anim8/thwackey/anim8.json": "724f97492a41b795d5fbdbd18051a12a7ae76b9c7f2849370505551db99e8d18",
	"assets/pokemon/anim8/timburr/anim8.json": "4b82e4ac7767e9a6b4cd1bfc8edd6c2fab1654be5f1e67af3686f1479d079cba",
	"assets/pokemon/anim8/togekiss/anim8.json": "6be584cca578ecad53636f713a6d67028f9ba8804cdb35708d9fe26b108e3462",
	"assets/pokemon/anim8/togepi/anim8.json": "9a29ee4feb309d15bacb0fbb9d778512d90200963e3e3a39fc47911d8c9e6026",
	"assets/pokemon/anim8/togetic/anim8.json": "01709a150d3ab759c472cbf4cdeb819178e134f2ed020165b10c1419973d922e",
	"assets/pokemon/anim8/torracat/anim8.json": "0068165a36b296fdb5473a64a111b0a140c4838f8e7748eae0ec45d995d93a15",
	"assets/pokemon/anim8/trapinch/anim8.json": "b10e02d4a9b5eb79bf30a2cc53fe4297225c30b02d0f5a588803ca1ae3030362",
	"assets/pokemon/anim8/treecko/anim8.json": "cd8f90325098a08e12c212afc99edbb253b10ca09d580a36aecec38dace024cb",
	"assets/pokemon/anim8/tsareena/anim8.json": "f682fc98088b2673ed08958c3aea2547d92d5237e7762f5ec0090baeff7e0396",
	"assets/pokemon/anim8/tyranitar/anim8.json": "4d3f70edf5465f53b16882894f9802a94289627fd38caa574e7bc12238938211",
	"assets/pokemon/anim8/tyrogue/anim8.json": "a1142edfcb9c0ac9aac3713cbb01f5f837a4bef55a8c29270f1a327fae58051f",
	"assets/pokemon/anim8/umbreon/anim8.json": "c3ebe78723e9b6f8490644146e56abf7cdf028ccf31a9f3df1f73e43985cdf91",
	"assets/pokemon/anim8/unique_u1_directions8.json": "50d78bbf80f6b1a1d8db1ddbc59e06026596e0f9c4cde93dca200b2c711b85f9",
	"assets/pokemon/anim8/vaporeon/anim8.json": "0512ae38758069622d6d52986e7717201a76ef8a2fb8fb23f992842bf4a1c90b",
	"assets/pokemon/anim8/venusaur/anim8.json": "6b2ed74378cdb6c69c5c05ff065e5587bf3296c6be3b393dfbeb17c45506402f",
	"assets/pokemon/anim8/vibrava/anim8.json": "3a77710af2dc58eb0722a896f6da00df53fef76c13b6beda41cc62fdd0e487af",
	"assets/pokemon/anim8/wartortle/anim8.json": "aa5073a9e8420697eb4b903a72a161c8e06f0f6d8acc764edd8c7ab3e0e025b2",
	"assets/pokemon/anim8/weedle/anim8.json": "c0e32454c92748fa1b69c85b96695f377178f081e324bfc833753ac6311fc85d",
	"assets/pokemon/anim8/whismur/anim8.json": "901d6fac5f191a9ebf2fd7e4cced25b98548334506520e71e56d31687c322cc4",
	"assets/pokemon/anim8/wigglytuff/anim8.json": "b1a0fafe09d7015bb4cd3497b4a4f5db4a157b5fb97d424af5d26655068ed5e8",
	"assets/pokemon/anim8/zangoose/anim8.json": "f78ff3118648ff037a26e3ceac635eb33feae26b44bad8e8ce1e0d318bb5867e",
	"assets/pokemon/anim8/zubat/anim8.json": "6f6ead3d5c7e222ecf98bc23e7e1878b81b62854dabf8fcdb02e7692c33a295e",
	"assets/portraits/CREDITS.md": "06baf74f523d6a62252c8734639bf996aa2b22929a243b563c1924e915753a97",
	"assets/roster/wave1_CREDITS.md": "dfbcc560a82a82e2ad92b9365e62dea11e0f6f637a35cc50e7426e3511330780",
	"assets/roster/wave2_CREDITS.md": "22f6b6cc48cd6f70ccb91170ad66264caf35dad555058464988b75f31be3ea29",
	"assets/roster/wave3_CREDITS.md": "ae224c6e0e3602aea12b161dfebbba30d8e85a299c12ddbecc9adef5014bcddb",
	"assets/side_mechanics/cooking_pot.png": "e4adb5164c79a8ae2b6084b782045ab5342e4b3fa9987b47f6a0044b317c9159",
	"assets/side_mechanics/flower_bayleef.png": "ace4bfeb24677a1dac1edf838568fe2f400acc4e64c670cb1e2214c97c9b6750",
	"assets/side_mechanics/flower_bellossom.png": "639519f9f1953921d8bd89797a974aa6cafbc39f081a86d3a6a45154ba4f2e66",
	"assets/side_mechanics/flower_bellsprout.png": "eea916baa38109b1a0fadf4d11191a49448c72a9e04f6f122e5aadedea7cb349",
	"assets/side_mechanics/flower_chikorita.png": "c4ad03ca3248d2fa061993500a396b9d709a318a7e879baea69ed924037c67a1",
	"assets/side_mechanics/flower_gloom.png": "3d73de0b4b00da9f7cd41856977ab6cec25d18c4a565ec2234f2cfa8b6924e41",
	"assets/side_mechanics/flower_hoppip.png": "121fae2b9b82974dbd07a91e2ac74253fd5f4679e431d57f5227775db3e7694b",
	"assets/side_mechanics/flower_jumpluff.png": "5e9054655561bcbf0859e9aa740429e056e77c146ad62e6c1e78c13384f89e87",
	"assets/side_mechanics/flower_meganium.png": "22daf346b5823d8d06081cffb7453a78ae68db1f39ac62e76402d9b8ead7a8f0",
	"assets/side_mechanics/flower_oddish.png": "3ef0142b454020481f3ee30961dff59a7c93d41198db26d77fd7831e4a1e3669",
	"assets/side_mechanics/flower_skiploom.png": "608abc2a5d6f49e0522178f9366f39bac4b914f90d283a1789065f1cff5a5ceb",
	"assets/side_mechanics/flower_victreebel.png": "65633999fcd16c417cf13b0ffb0aeb9bc971e78ef70ea550348cc24c30dbe08c",
	"assets/side_mechanics/flower_vileplume.png": "62d6195bbc92b0944896b0e270fe6fc842f9841ac113caffb2c94d2d6883b362",
	"assets/side_mechanics/flower_weepinbell.png": "ce472486bfcbdc19b8414fca12a0e6409dabbc5a4fabccdac8536d3267c0d0fb",
	"assets/side_mechanics/ground.png": "50da5d365eade54c5565c1d17b7dfbdf0f496af0543b2508360e8a99fd00aee8",
	"assets/side_mechanics/hole1.png": "50da5d365eade54c5565c1d17b7dfbdf0f496af0543b2508360e8a99fd00aee8",
	"assets/side_mechanics/hole2.png": "2154741d4a19a5aea2fbc106c074edf3be9c9a222d6f85a3d651d858908fb8b7",
	"assets/side_mechanics/hole3.png": "4df11834102437caf85e7cbf7c1c310b28434dd937a168dc3b8d96a50bb4b8a2",
	"assets/side_mechanics/hole4.png": "7e8ebc16626c1a7ebe346b5d721b67e8d2c371afa779da1cb89f97098c22a0ce",
	"assets/side_mechanics/hole5.png": "fc7365fd7147ebd793613e97e6ac8f99365f1015d177a608682e178820499401",
	"assets/side_mechanics/item_air_balloon.png": "99f9e1718875342f85a7548ba03c6a7b43163f24c0e61cb77b57ac773416d09d",
	"assets/side_mechanics/item_amaze_mulch.png": "0f2c3867933c09c56a1218a61a25ee66cd0b35952253d33fc40c6aeecba092a6",
	"assets/side_mechanics/item_amorphous_gem.png": "1d67273cfe6602185c6680d80c836036e7b866374d20d12fe65b8044130bd9c4",
	"assets/side_mechanics/item_armor_fossil.png": "babe316c7655900df09c6fe8760a7d8d598132afcdfed58a2c595af81b7b1ba0",
	"assets/side_mechanics/item_balm_mushroom.png": "da35027bb030a4b664f30f85ca99c73a00283ec93a2e4512fc02c39751993e8a",
	"assets/side_mechanics/item_berries.png": "fb32c48eb710d837f35bad9d5be0f032d6b5d7c1709f40855977263affdb372f",
	"assets/side_mechanics/item_berry_juice.png": "17f252e00451e0218050da200fa77171476207a63f2438aa51f0fc218ca2a019",
	"assets/side_mechanics/item_berry_sweet.png": "bbf89aeef7e5882f9724b412d0e1e46985a862c4bc5e65d3067fd83234e9583a",
	"assets/side_mechanics/item_berserk_gene.png": "c8ea5ec292907f08e46ebab17b5d4df17f55c10e8eeadf51e692deb44cb36195",
	"assets/side_mechanics/item_big_mushroom.png": "268c8ce249ae108e92a3cf900926424e1323183eec424904bc034cb3804ef159",
	"assets/side_mechanics/item_big_nugget.png": "a1e263bd90eec77f53d8a64948b86b898f7e17de8001d7f89e72093c01378a99",
	"assets/side_mechanics/item_binding_mochi.png": "c0246388706b77dd70cf9b11dbc06eb1c3a741709a946e94f2c353c9c1bb9a82",
	"assets/side_mechanics/item_black_sludge.png": "da49e475e98259e4a5efa36f35eef854846f14a39bae7c5acf3b52bc32146d9e",
	"assets/side_mechanics/item_blast_wand.png": "35a455b1b3a0797d42616eda24e536da82e7202e71b6a5bb7a32d26c8cf04660",
	"assets/side_mechanics/item_bronze_dojo_ticket.png": "e5d246e947687abb60985454ca139c05a1506372cdbfc35523bd8244aa7e1abb",
	"assets/side_mechanics/item_bug_gem.png": "d1e9306d98bc99abf7f9fa911bda4ed20161a46838ad00a30ff9089cfe1ae1d7",
	"assets/side_mechanics/item_casteliacone.png": "d1ea72d03dfcb31d2f21f56275be7d421d8c4757003609b95e5ed349010b725a",
	"assets/side_mechanics/item_claw_fossil.png": "01a7a0fc336e6bc3dbfbe905992c1bfd7e79722a958d975f7c116eb92ce9755c",
	"assets/side_mechanics/item_clover_sweet.png": "f70757b3c8575628763bd5388e530d6385571e7e6d5a1f3ba9df22fcb078a08c",
	"assets/side_mechanics/item_coin.png": "d1dfc957d061dc1c7119f23abfe573c2532fcf53ca4065c0020343f1103921c2",
	"assets/side_mechanics/item_confuse_wand.png": "f6ee985ad633338d9f123c1324558b97095e5ea21316c139db6922543c33ad43",
	"assets/side_mechanics/item_cooking_pot.png": "fdb85be56471595da44acf23ae334b10e86c321ec8b580c5730706c29bcdde4a",
	"assets/side_mechanics/item_cover_fossil.png": "3b6d7f49612f3282abe2c4dfc3386bbf021016f29e2af0fd4cd27c5204c0d396",
	"assets/side_mechanics/item_curry.png": "40a2b037cf1465cc95f12adfb876e1c2dcc0f16aae843cba483d05e54b916930",
	"assets/side_mechanics/item_dome_fossil.png": "f12116ccd0de505b802632dc467d1397e2c6d41d95e0c347f073cd62aaf5c77d",
	"assets/side_mechanics/item_dragon_gem.png": "1a80d5b970c78dcdce04baf4360cf8e77be8d7f18acc32029aa7fda5cee2795d",
	"assets/side_mechanics/item_dragon_scale.png": "14a5c101d2759eeca52551121976e4bc6c53a96c48a0fc49d5b1034f8c74879b",
	"assets/side_mechanics/item_electirizer.png": "8987e9d3aaf5cc757428707404e07ab9c4d9882d34f8b98a4a3d463428f3c657",
	"assets/side_mechanics/item_energy_root.png": "248fa9f1033779db42578b0886ef8c754646990852fc8de9869566a0af06ee03",
	"assets/side_mechanics/item_explorer_kit.png": "ab17717e31989a83d8a6314e4933f89452111a681b5de791cfb5c341daaeea8f",
	"assets/side_mechanics/item_field_gem.png": "45352bfeafcbe524d363e42c37a21f34e7d1b59b8d7c494d321d248c7905e726",
	"assets/side_mechanics/item_fire_gem.png": "84a1550da13b3877898d29f30beefd0f21decbf28f6985f9ac82aacf76aafe9a",
	"assets/side_mechanics/item_flower_sweet.png": "2870be0cc28126b05939ea3db0006c889caa4574378df6610a3a8a7676d4520a",
	"assets/side_mechanics/item_flying_gem.png": "94b6c2ac1fe12a741a4d9c3d9149cf4c93bc4838ab7fcd74ceb2e39345a3dd75",
	"assets/side_mechanics/item_fossil_stone.png": "ba59736090f9463f94994536c7b2ded2180d0904fb398f304c449c9804c83e54",
	"assets/side_mechanics/item_fruit_juice.png": "5b85538b2dfb2b7bb2d0a43d97f14c28f680d1e6d5409842dc995b8d39832f62",
	"assets/side_mechanics/item_ghost_gem.png": "db20cbc5ab5a036df44d5f69cdae9184bba82be86432f768cda0c3426c8af612",
	"assets/side_mechanics/item_gold_bow.png": "328ab3eecafbaabe12b2ed2c0e01df8c318bbfe7e42169d68db9da80a772043c",
	"assets/side_mechanics/item_gold_dojo_ticket.png": "ab140354d5c1906c9b3af4a979b2ecd15a3eec7d6b39a476f1044ddb48100774",
	"assets/side_mechanics/item_ground_gem.png": "dce9b005fe87d47789e2321247b9f868cde7b3102c5652b82536032a943ba869",
	"assets/side_mechanics/item_guiding_wand.png": "2ff23da35d3d59b6c8908c65b446cf8ab13d4a776d120b34181de1fa13e0d6e7",
	"assets/side_mechanics/item_hearty_stew.png": "b9dbf25b9d02e50aca05be97e1742a59fbbc6843387bb4b7fd67be4a191e340b",
	"assets/side_mechanics/item_helix_fossil.png": "ba59736090f9463f94994536c7b2ded2180d0904fb398f304c449c9804c83e54",
	"assets/side_mechanics/item_herba_mystica.png": "76a53368fb59d641478df0558a3611f3ad011bd4b04136b1437ce8bc064e5e07",
	"assets/side_mechanics/item_herba_mystica_bitter.png": "365f39a869435df05da88eb671b44c6ca345bef2fe5f82d0b43e27badc8f2873",
	"assets/side_mechanics/item_herba_mystica_salty.png": "3bc852c1cfe262f8ae7f99c1eb69653b94b4498a4360ba6192374f981cdad742",
	"assets/side_mechanics/item_herba_mystica_sour.png": "35291f91557d7010614359fdac4e7a8657ba05f11ec84d26e46a9f4322dbc673",
	"assets/side_mechanics/item_herba_mystica_spicy.png": "2cf87c4808741bc2dbf832a3bda530fc4957697c013a4f9fe498cb00a23cfdfa",
	"assets/side_mechanics/item_herba_mystica_sweet.png": "f16c065a87b62cc9d79a108ad8a22c52fc3ae09b7e36118251fec34856ddb56e",
	"assets/side_mechanics/item_honey.png": "09b3bf04eb96bf207bcf09d61ca68d1e1bb9513ed1e21b816f4036b60c461ab8",
	"assets/side_mechanics/item_hp_swap_wand.png": "99ab7a9cc89219517235c6e021b8aeaf53d5fb54ccf77338dd073aa2c7de8856",
	"assets/side_mechanics/item_ice_gem.png": "45bf09d3e5f68c3df8148dc537cc2f4c56204e27a502ee94e5617fc9f05dbed6",
	"assets/side_mechanics/item_incense.png": "ba67b7d6ca07d58c58865ff51676ced3240a1dcf93c402bcf10e3e94b8a309a3",
	"assets/side_mechanics/item_jaw_fossil.png": "9e95af08675c262d5f6f423223cf902ccb8b0c802babe1593075d746795e611f",
	"assets/side_mechanics/item_large_leek.png": "457c7f82c945485ca437de13c3a571af8609da2810613f544abc5bed7cb97da6",
	"assets/side_mechanics/item_leek.png": "f22002151643332c34003c0babb2a2da618431670dcbc635ce7106a6fb0c1264",
	"assets/side_mechanics/item_leftovers.png": "155a7aeeb3ea4b8cc1b0fec1cf191ffef043512d10209b5a786eae8bc7ce4707",
	"assets/side_mechanics/item_light_ball.png": "bffcaee3329b9470085e342728999f7cd6c03d39cff06d424880ec3e0deab9f9",
	"assets/side_mechanics/item_long_wand.png": "2710c06a48d727d450709eb91ea489cf6c61e0602b288a779b77e6ea9d9a3654",
	"assets/side_mechanics/item_love_sweet.png": "14a988eafde0846cddbc3443c0b2c906335a1454dfc5996ec91406d7aab5a124",
	"assets/side_mechanics/item_lucky_egg.png": "ca2f4d7a3ce0430fa860830b9076b7c4e9c697c3ee6e4be43e8fa865b61623b9",
	"assets/side_mechanics/item_macho_brace.png": "bd04dc7c921815d40c770954d73e3b89c0955501dabcc69a61044b44fdcd8ce6",
	"assets/side_mechanics/item_magmarizer.png": "a8209f716fefc3f2beee4ffe738d38a0f1977640639cc602b5ab6911d07a1e63",
	"assets/side_mechanics/item_max_elixir.png": "4184586eaa0c013a51c5681860da57edf6d395297a3c0e6cec6a5682c98a363b",
	"assets/side_mechanics/item_metal_coat.png": "1a527f02179e78e21126c1c5dbc0162fa45340194010d8c8a358fd3740795b96",
	"assets/side_mechanics/item_metronome.png": "c2b0b3a2aa4f323d4248ed0ad976c80518e5fbbb75e3cd017fce9bb30288ecec",
	"assets/side_mechanics/item_moomoo_milk.png": "c7066265c8b38cc3635e8648772571de092ff789220ddaddaf07b4bbf057757f",
	"assets/side_mechanics/item_mushrooms.png": "afadebae90fbf0580590aceee18d183aef5254f4846a78b28480f6f5f4e904e9",
	"assets/side_mechanics/item_nanab_berry.png": "68bd52270dac74be36d72bcb1248ed3cb8e3e96723117cb109f716b1296d84ab",
	"assets/side_mechanics/item_normal_gem.png": "d41c944385732d9c3592589aa9e95236950ea4e83981e0881c45c8bfd59f6717",
	"assets/side_mechanics/item_nugget.png": "fb00d7f8d9f572c57f1194a072e31327fe8b7881328d834c6dc3062f3c504b41",
	"assets/side_mechanics/item_nutritious_egg.png": "ca7e554c0070c31b271c7d7cbd28056a80ed7b384eb05dafa143419f0d1d82c5",
	"assets/side_mechanics/item_olive_oil.png": "d758658e02144dcfd4be14b8dcbe232db00d4befd5d69ac112a2c61e27a26790",
	"assets/side_mechanics/item_petrify_wand.png": "77cebc7912a75eb4bd187b2594b5bd8b36de137d3f69e004bd1a9eb72e993876",
	"assets/side_mechanics/item_plume_fossil.png": "8588591e37d67ea96546fa1d1ccc7e1e8fdc6dc5c87f2c980dd688124ba1710a",
	"assets/side_mechanics/item_poffin.png": "d0188213d137c7c3b4114eb0ba571cb60994269d5ea0135b006ea16ccd92ea5a",
	"assets/side_mechanics/item_poison_gem.png": "8d65db9f68bdfcf0f6e3feb821e2f11a75b4aff948818aa6563be3c8ec4e0ea4",
	"assets/side_mechanics/item_pokerus_vial.png": "4aa8702d84a8e4b28436d2c3c3c52ca92eb761f0f498300e369ec517b033a340",
	"assets/side_mechanics/item_pounce_wand.png": "de4450bb017bcfe36559b385ae455fa99dc29eb81ef3822a2819b35b6f95803a",
	"assets/side_mechanics/item_protector.png": "6d3b3b4eaeeb4c72979a535f9e389ce927080b97404d7669c7d15bfb828f404d",
	"assets/side_mechanics/item_rage_candy_bar.png": "2ae19ecbfbc6124a8180d739a11893cbbc096bdeed5dddde40619c110895fad5",
	"assets/side_mechanics/item_rainbow_bean.png": "1398b4ff0e90c996cab8a31f1322aa9e58c9b48d8ba73398e3c2371f061924c9",
	"assets/side_mechanics/item_ribbon_sweet.png": "b968fe6d57feb138fdb25dd49e4999081e0110efe7b1e18e2eb93a67fb312021",
	"assets/side_mechanics/item_rice.png": "1d7dbba22c0e5a387c92771e90e9b8121a05cac8cfb7430f944d993cc5992f45",
	"assets/side_mechanics/item_rich_mulch.png": "79e342dd705d43f8c89d1363450da23faf94600008656e32c89046f676a3be26",
	"assets/side_mechanics/item_rock_gem.png": "4eb93b20dde025b63721433222f8acb610cebef4a8ac6341ee44eebabbd4e4a4",
	"assets/side_mechanics/item_rock_salt.png": "e65eaf01a97eb598bbae267ab81998f456aa7e051c911e3f3ed1f5bfc485960d",
	"assets/side_mechanics/item_root_fossil.png": "f58793a8a42d3089f614ddf85d1968915de93752922db95e0655bda134c261b9",
	"assets/side_mechanics/item_running_shoes.png": "e800115c8e1502f92e84b389654b6bccd1533e0feeec8341bc84135ca7fb9ff0",
	"assets/side_mechanics/item_sail_fossil.png": "a25a2a94cbe67bc9c7f2f5aa63023421472a8f075b1dd777cb1e61ac2c3d4f95",
	"assets/side_mechanics/item_sandwich.png": "d48a546acc825f4561593b62de9b2a8b3c7dc98a01fc1b018c23eef5c79f1e04",
	"assets/side_mechanics/item_shed_shell.png": "e92eeda1c34b5d9c954a1c7ef61d2a373ac8a6b11e865fd4737e3117335b572b",
	"assets/side_mechanics/item_shiny_charm.png": "bf908c68d5dacb896743d3447f465457762c4bda64675dd4ce21ec9db17a91de",
	"assets/side_mechanics/item_silver_dojo_ticket.png": "bff41baf13f21e7c6aeced7ac56febf84e859d4bddeb6e0f00de67d4a37afc07",
	"assets/side_mechanics/item_sirupy_apple.png": "36f00b04c3f9f3196989e873bde6d2f095fa730d54959e75a2865c6121fe2fb9",
	"assets/side_mechanics/item_skull_fossil.png": "afb222a09bac50dc80ccd7969f36a55cfce01d11ee9aa3400d4986edc2c6d95e",
	"assets/side_mechanics/item_slow_wand.png": "273e060ec988cb62a8d2c18da84a6c6a3f7cd2da539766d7978814ad6ad3dc10",
	"assets/side_mechanics/item_slumber_wand.png": "24348b654fa61c3a77fbd7ee88e295270897f31afc5194693af24139c8ad1e21",
	"assets/side_mechanics/item_smoked_filet.png": "b807179296bafa167099311f3447c069c886ca12f409054c629c78435363d954",
	"assets/side_mechanics/item_spell_tag.png": "edbca1f91798f627ed8d3de60cbe1be57796fb0f8c5b64b35aca8c990c84b0f6",
	"assets/side_mechanics/item_spinda_cocktail.png": "4d195d72cbc3f3f109adcce03c9059507b4fc1f4f098669eade9a56431210fe3",
	"assets/side_mechanics/item_spirit_wand.png": "6d6b16ae3c834fbb9c810d99b46af428c9709bf40a47a9386adcd3c327eb9ea3",
	"assets/side_mechanics/item_star_sweet.png": "8dd7edc0e30472a050a54c8dca9ac17c3bb6047d3961bf2bbda70599142a74c2",
	"assets/side_mechanics/item_steel_gem.png": "986fae06486850040f2a20a5647da991f534671333ecaf7beb7991c028350c40",
	"assets/side_mechanics/item_strawberry_sweet.png": "40e2da6ae307ca21e995b06a8fe90b56d712350ee5215033f6b8abffb4c84e77",
	"assets/side_mechanics/item_surfboard.png": "4928e6c1f360e1115c414c9fc518df4af7e208dcd39db2da2dbbc3838f7fdba9",
	"assets/side_mechanics/item_surround_wand.png": "d196fbfbdbcd9cad3eb78dd6fca0ed07dcb7abf44b555de68596bfc9a3e0142a",
	"assets/side_mechanics/item_sweet_apple.png": "bdd7da317620666608af65e1d626e52ff01be60947379896faa3704b29cb23bb",
	"assets/side_mechanics/item_sweets.png": "9e2f875659c5b26f0e2ddb30de497b9faf837b313659ba0bbc67163d04948a82",
	"assets/side_mechanics/item_switcher_wand.png": "4c248d75a0c7c4f8f1bcd353c22a4bed3ffc7812d594b94622abcb6590929a01",
	"assets/side_mechanics/item_tart_apple.png": "d35a3a92349f3e7e48e8d07b7ed5f2a3a2177b05ef6eb812bac679260980a492",
	"assets/side_mechanics/item_tea.png": "58606869cbc315b621cabdb243033c617f0bc99203b02f9713263e36912fabe6",
	"assets/side_mechanics/item_terrain_extender.png": "abd3edf2cc11fde8a028a56263f9aa706f28a0f8aa72919c1133fee52fc84367",
	"assets/side_mechanics/item_tiny_mushroom.png": "65bd009558dad726d5e40ea2dc68fdcda89ec9f95cf198e65a9284e69cfb1789",
	"assets/side_mechanics/item_trash.png": "90ff344e9db3bf5694ba0c936968701c27a9243cbc19cf3c9631302b141417f4",
	"assets/side_mechanics/item_treasure_box.png": "cc50610ed1b7b9eac3430a3b40261f402fe3582fbf9c1aafcbdc47d8f0769a9b",
	"assets/side_mechanics/item_tunnel_wand.png": "0fc90c987f751f81ca098849bd873d26ea4dc300fe627d723163fc801f964458",
	"assets/side_mechanics/item_two_edged_wand.png": "585d254a56e414412f1cc99f2221cfa99aaeed364ef57a20627a173af8a36d03",
	"assets/side_mechanics/item_warp_wand.png": "15207cd20c56fae4c782c15f695fc46e198a04c674fe2e79c9d6ee2f84d61875",
	"assets/side_mechanics/item_water_gem.png": "06f4161082b40e78285dbb19a5bfcd60cbdaee5f1894032d021b2240055ad1eb",
	"assets/side_mechanics/item_whipped_dream.png": "3d0f480a8c50dc22159cf88f4a3e1f5b6c0d232e071dca6a8279e0fefe5d19ce",
	"assets/side_mechanics/item_whirlwind_wand.png": "0aac0ffb296e3bc36e8b58bf6bd9d2998949ff6fc14f78110cb3f6da5421d10f",
	"assets/side_mechanics/makuhita.png": "464aeb70615292e73c498506e9aeee80027d9ae7c181716f0a97ca496a967d55",
	"assets/side_mechanics/pot_blue.png": "64139b3e1bce82335bc4554884bb26ffa14eb488b2689c88c75b328255b58f04",
	"assets/side_mechanics/pot_orange.png": "1bd2e4fefbd12766e97e2aa67e3b2629a0223904043252f231dd44590b52dca6",
	"assets/side_mechanics/pot_pink.png": "ec3c1829ad91de893699da26e19d0ccb339c27745a320bf59af39830fc0b9feb",
	"assets/side_mechanics/pot_white.png": "307accae5b73cbdf46e751afdee86c9fe35313ebb128e39bc9035382ee50533f",
	"assets/side_mechanics/pot_yellow.png": "7f885cf4e77c8dd9bd80ca63e312458a8d2839bc689fe7715c26bc7e59c94a6f",
	"assets/side_mechanics/training_bag.png": "4e164520c691032b7ab9502f6403fa4b3d4332e94cfffb5acc4b7fd21131bc35",
	"assets/synergy_s5/black_belt.png": "6281ab0128919fe83bd40c7627ef6ccd836a12f3e3943e5aab9a29b7fa210931",
	"assets/synergy_s5/chef_hat.png": "69ead44d0905c3f664bb5e1cf09d7afd17012ad8c52e842b0ed2780d9b5eb59a",
	"assets/synergy_s5/cover_band.png": "501c1e511bbe938de1fd9d8d4ae223656b43ec0e7ddc85ea7d673caef233b61c",
	"assets/synergy_s5/friend_bow.png": "dbb581da4de33933d527686825a841bc4a9d709b29a34ee9b922a0d1520b28f2",
	"assets/synergy_s5/light_cell.png": "4a95aa09909d89f8b85368f3ebb4ba4e26850d07a330840a910094adf1d6b24d",
	"assets/synergy_s5/lucky_ribbon.png": "2afaffcb00087e12abe25b3cf42e96e0df273fbab8052c7a6338e5d671b88b22",
	"assets/synergy_s5/mach_ribbon.png": "b303e64e28dd5205d72cbcae578431cb09802036ce868383facffa795df0f67e",
	"assets/synergy_s5/memory_discs.png": "6219cc2e8b9ed82bba517cb8288b100c87f75d62c4aae889c34fb361cd83a22c",
	"assets/synergy_s5/silk_scarf.png": "ee10dfd4b46a4121c06528c513db7e086213b4914de62d8cf29251f0e0b2cd03",
	"assets/synergy_s5/stellar_shard.png": "d00b1ea4061e554d069b2241921a9949729a5a933f2f7add4481c9c8db355ba8",
	"assets/town_encounters/chatot.png": "36883121ab04e474eaab5151856c93032467ee6695ddfc9ace7ae8cafb12758f",
	"assets/town_encounters/drowzee.png": "8d97a0cce8bbf415a17709b9c91a439449833bcc3322be5286fa87abcaa07447",
	"assets/town_encounters/gift_banquet.png": "7d58c019c8787611f01d1bb448031a0b9656bace504baecb757cb147977b63a7",
	"assets/town_encounters/gift_berries_gift.png": "b08437ca7151ab07eeb78e33bb6c3f63fa3118d7f3639ce0d46fbb92bac8df9f",
	"assets/town_encounters/gift_collection_box.png": "a834f887ec509e538660dfe3dbcf35b3624eed95c8fb04bf14133dd9ec89c46f",
	"assets/town_encounters/gift_common_gift.png": "d60a35e483825b006e5631038a594a1e4232bd9724f5e9abe23d65ef00e5413c",
	"assets/town_encounters/gift_deluxe_box.png": "f65b7009b0d6ea05fba3bd53bc08991a5de46c4aeef113b25d43304686880fbe",
	"assets/town_encounters/gift_ditto_gift.png": "f04b5defd043ff7226ef2f6981421dde7a63471715ad1df16b9b71335f7cb3e1",
	"assets/town_encounters/gift_emera.png": "232e329e1f1ce9a473046e5e1c9a005bebced117cefbbcab57ea459929d41132",
	"assets/town_encounters/gift_epic_gift.png": "615bc09d81ea539390cbe6e78898f574c71221dff84534c7836a6d522f3fe4f0",
	"assets/town_encounters/gift_forage_bag.png": "96ae813152c9429fec16faf25756a4f99726dd9e844bfc604808249f2e704af7",
	"assets/town_encounters/gift_gems_bundle.png": "00de2c6bad5d2379d6c7b3af797e6863d3f9d7373e4c80be81ad5dd5bc0ca8bf",
	"assets/town_encounters/gift_golden_emera.png": "5d397bf3eac38746854bacba48dbfaae2b45869efda5e8eaf5b53f0e1e88395e",
	"assets/town_encounters/gift_hatch_bundle.png": "ccb4473c888a90f17a8d9be0d893eb7e8aab8f7c2cb5b613e73b7d2795d42867",
	"assets/town_encounters/gift_large_exp_gift.png": "87fa409610d62751c50de635aba0b57d161c2860220bbceaf9acbde05a3ba9d3",
	"assets/town_encounters/gift_legendary_gift.png": "a349853d8467e6586f59429870a78edb894e2f80e78349bb2b7e13015c855ee5",
	"assets/town_encounters/gift_potion.png": "67cf21e3272dbe55aef4e7faaf144c80338085f3e963e94d1a984c97971ae487",
	"assets/town_encounters/gift_pretty_box.png": "ff918dc621fd529b48a81203167b4dccd4c18507c52a4020eccf4be9ee95a57b",
	"assets/town_encounters/gift_rare_gift.png": "5e192bc6897970b2cd00fa041358983cb4c6ed27437e0995998b30e168f65992",
	"assets/town_encounters/gift_regional_tour.png": "3fbf13b4851365dffe9bd2868c082b20d26663d9fce54ffb31c90a85f4194b4e",
	"assets/town_encounters/gift_small_exp_gift.png": "7f50a97310304fb49daaa9f9a34a905f74c7b15ecc91c1c064853cbe47e943e5",
	"assets/town_encounters/gift_star_gift.png": "0fbdedab06986267dc125f1eb34d659a5b668db5fb15b9e1c753dca4ee18e3a7",
	"assets/town_encounters/gift_sweets_gift.png": "9e2f875659c5b26f0e2ddb30de497b9faf837b313659ba0bbc67163d04948a82",
	"assets/town_encounters/gift_ticket_bundle.png": "278b59a19a85c02d3cc6e03c82c9b6a426d26b5a80b13b3d6b8a195cee32157a",
	"assets/town_encounters/gift_toolbox.png": "aef914b3da90c737491a21e3f6373f47273026a5abe243c9bcdfa6dc9ce10ef8",
	"assets/town_encounters/gift_ultra_gift.png": "c17694e980eace4b52999c299f4a17bced4d7169043dd4622920108cd86e45bd",
	"assets/town_encounters/gift_uncommon_gift.png": "697e4c4fa77fe855b53c50ba1814c4883ba75448f6f2c7d58378ff6577ceeee9",
	"assets/town_encounters/gift_unique_gift.png": "8acd301f1c69e0a1cf563202aa1329293a6ae9816ec9e2740a31500ba527eda3",
	"assets/town_encounters/kecleon_purple.png": "90c0769f70f8cb6a1062ed7b3d0eb2e2ef36c9a4efd05850b750927e504da46a",
	"assets/town_encounters/unown_a.png": "f40dbe0b770c2f3685d154c268e744bf1fdefb417f25d9712484784767a83555",
	"assets/town_encounters/unown_b.png": "36a8883ad21da67a6d40865cf54e4f29d395d10758e80cc1d6436c281b65d157",
	"assets/town_encounters/unown_c.png": "a7344ea83b5e3143ccd5a06cedb1ee1ff7bdb6e398785532b32d16479ecf2d24",
	"assets/town_encounters/unown_d.png": "c9c0d19765674d870be47f5bba3adb6671fc24e29ce96b96193c2f3c923d8aaa",
	"assets/town_encounters/unown_e.png": "c976c8305ad8bf8aad9c4a2bed5529b8201ca4318b6bacffce65d91af7d80c0f",
	"assets/town_encounters/unown_f.png": "117f629963784b18e1325545bf03b180d4640b3cefa5bf3ac1ba4ad30cacc6cd",
	"assets/town_encounters/unown_g.png": "6bab782b69b0fd90471cb6795abe17335324e881829f37a763bdf4063c6c914e",
	"assets/town_encounters/unown_h.png": "bd622f1d2abc419e7e3fc7aff3e0926025326a43952d22f0888191e0fe2b5a2e",
	"assets/town_encounters/unown_i.png": "ee0fdefd1fa0daa294711660c9414ddd8c8702e9afb761273bb221412039186f",
	"assets/town_encounters/unown_j.png": "8a1be3c511e176b794397cc235128b04f4244e3ff039d4f607e1b1cd5d934a99",
	"assets/town_encounters/unown_k.png": "8d2512b91cb9d3804cc3a77f276c100e39fa0d1f1cea304c5513db5cdc5f7edf",
	"assets/town_encounters/unown_l.png": "4f9be6110fe1e36603146422740e5e450daca29166dae5c10b4e2ac5de97ed48",
	"assets/town_encounters/unown_m.png": "129a2e414be064e7d65e35be097291f5766599d645652abbe6318097083d5e92",
	"assets/town_encounters/unown_n.png": "b96e96767d72b85b7b703c19d93394941639203a76a0adda511897921e4606c8",
	"assets/town_encounters/unown_o.png": "f165e2f77440263993983204f74f83d0e53baeacaeb5c9da7f2a469bd7041ade",
	"assets/town_encounters/unown_p.png": "f8f2c9f977e0de2068b811fe915cce4c1247815d55e22bad02b848a1e6343eaf",
	"assets/town_encounters/unown_q.png": "d5b98fd72296488680493046dccd1916b7c5cf9363999701ea3f5ae4e5cf11e3",
	"assets/town_encounters/unown_r.png": "5195611408207f9e0e7ad6b399b69a14418aafc56729f3dea3d6b78a5d46e341",
	"assets/town_encounters/unown_s.png": "233f319f7e9ddf36aff814b8c6c36a09c8e02bfafc01538fe6de3cfe9748be4f",
	"assets/town_encounters/unown_t.png": "5b9e2c1add73bbb480c8f93b0c08abb7e00e087c8f1ba6856859d2f58aed4de1",
	"assets/town_encounters/unown_u.png": "6db743f8c6484ceacd5148d897f462f8eaed246ef5294505462b18c44740617f",
	"assets/town_encounters/unown_v.png": "6db64a1f83c22655e975668ca10e2f01d84d34b23a39792de584d398a23a666e",
	"assets/town_encounters/unown_w.png": "f16d6546e5ea50c37b2f543aa8e05e77f9a90591c26ef00420e4559433f293fd",
	"assets/town_encounters/unown_x.png": "7fdb178e0c734ff7d3f3904d19964f1e9c0924f349efab52da5a00334cdb674a",
	"assets/town_encounters/unown_y.png": "e537759c5ca90262740bc7d310b3d21b764a6eb3742e7dfa9f9f481652aa966c",
	"assets/town_encounters/unown_z.png": "96a6f9794b4037910ffa0a43c23ccf2e89f337b02b81225ed5c2ed8be81f24d9",
	"assets/ui/detail/CREDITS.md": "55121dcbba09ce9903e7fc6b5b3b4760f0faf0392e8044427be26a9554fc5147",
	"assets/unique/u1_CREDITS.md": "2a5c599629adfd2664a6052a0ef281845e9b86bdeb1f2243ad7534c3c041349b",
	"assets/weather/CREDITS.md": "029cba6431f28412ce256a9b9d51b619be18a1f3a45b9e125d944103d5dc8187",
	"data/BOTS_CREDITS.md": "0c2f08978eb613f866f9e3fc85080664a65f324c98308b226323c5dd5faf9187",
	"data/ability_gaps.md": "5a78d62360b199c9194cd2d2b4235f220f946e42ad206cae3ead7250c44bffc7",
	"data/additional_picks.json": "0edcb1327df0f642dc606cb7b6b0c5cdc6fbb80813c0aebe338dd19fdd827641",
	"data/after_game/config.json": "5e71e81d5dbc0402621f5156b3929ae8ccf17e5110df903ebf1e00f93fd61b50",
	"data/areas.json": "f1b3de6478213f8e56d05110a2563f0277367e0b04fc939ef299c0b334ee3cbf",
	"data/berries.json": "1646d6720b2439acb8098df355ea1905d9b1a3bded973dc89a75f42497a93a7f",
	"data/bot_editor/config.json": "a8c0103c13a2aacd4a0bced3a3f1027d04d7b590dd57a3bc609b8ab0fc1202ad",
	"data/bots.json": "17a272617aac8716a57fbe7d615041377521ba5c862ec0ef8219c8fb7bc31448",
	"data/bots_v2/bots_v2.json": "ed502e77e4d5437131c331d4c131786e81f9aafbec3768d1834b6fb4e88bdaca",
	"data/carousel.json": "b13d997172f69df6cfc0dda01eb55906ac9d45ee6f039f38ef0027c3a3689621",
	"data/combat_rules/config.json": "26dfd0cb6fd383ddf4da577c4033c639bd09c38d5f1c1d52ffafce1e0af7d7d7",
	"data/combat_stats.json": "1236f3578ad344e8183affd08e719e3f90a4cdf73cc3400f0ee28298dd54379e",
	"data/dps_meter/config.json": "c954e1ec4126ce3ec1b890f63e96c9632807ad2fb24821f3ed3c08e7900e666d",
	"data/economy.json": "78b939a68e82c459bea7dc75c747afad9b4b0f6623b28a06f3636ed93996c6cb",
	"data/eggs.json": "46fe98048ec7fe12f870727e74ba2b2be7d55852dfc9459afb8875f202d6ad79",
	"data/emeras.json": "05b51b4a1a199d280d8deeba4268470a901bd0cec5e160874844ccc23e1f8f5d",
	"data/evolution.json": "9c42d21f480bc32e9377f2478db59d7d4628f1850f046d31dbb94d7e3a77592f",
	"data/evolutions.json": "a33f522975c936138fe01b14a355962ae87554f6b2ec1c73a1aa974e188cfd70",
	"data/item_effects.json": "342aa29843e1ef3730f5dd0ce8c59c0d20309126527ab230d780e626987b228f",
	"data/items.json": "7fdfff12cc1d23fecfa389cbd12719152da10b0cc42de6f64b33ebf14e276efa",
	"data/lobby.json": "dfbf3d3144092cfb9cbc3dfc2a4cab9241eb7a047a703949f43bc8e26ed5fbaa",
	"data/local_save/config.json": "d577f798c6363c0e410ec6e188be036770637a9d51e0c448e6b5492ac6a9d15b",
	"data/offline_menu/config.json": "1cecda4bd3e7ffd74ceef993bb243d12193350b46761bf040408b96e5d88d647",
	"data/pause_menu/config.json": "29f072b7f750d613a6b3885b41f6a6549a12369c85c070ad127138d4b370931a",
	"data/pve_stages.json": "dbd536a24623e15ab13388e0049ee1f03a7f85ed3214c2d6e6967d3c55019bb4",
	"data/roster/wave1.json": "ab09b61c2a929436487c9a60b40c3779892b59afd48b3ea5a40be70b95341e6f",
	"data/roster/wave2.json": "15de7c3571f7110afa0781ae29a28b9bf36db0f5e8b051df14b5880b835c2395",
	"data/roster_wave3/wave3.json": "7ed37d6be71113c6c12fc90dd04920bd9acf6f1d27e2f198c0e092589fcb4566",
	"data/side_mechanics/config.json": "5282e01ac519a194f97c96655e0e8aef409cb66779e56db69f2f58c05fa59ee6",
	"data/special_rules/config.json": "283e05e7c2d513fca504ba50ec2159ea3109b97ab91067ab11f57ab2d5794620",
	"data/stage_audio/config.json": "779ed87bc73f39fe7e0b04ae8b52845b3d85c45c00f117f61c2f804817ff7632",
	"data/stages.json": "c3a1e3b6833a4487f52651cb6a36a15ca34e5f6e1fe78426ed49bd16d3728a99",
	"data/synergies.json": "57326424a9bea00dc064562cba8565d4482a00a0c5a4c6dcc277101f0e4e6a3d",
	"data/synergy_s2/s2.json": "46f7da061318ae3d2ff4e85fa52b1ffd1ccdd8a9f61f88efcff0e8fc9dc3a731",
	"data/synergy_s3/s3.json": "c6186d74ec560ff4eedfbf16d6b659c0707adde829326e4b6f090a5adaff2016",
	"data/synergy_s4/s4.json": "8c4e910da078d20a12814e909f6e930389ac84091657fac470fe0724cbd49520",
	"data/synergy_s5/config.json": "fe12ac2d7d255cdad5f839d2abf8851c1f603014cf7873133da257fbc47797b0",
	"data/synergy_text.json": "cd6b669fa6844f3e73a1aa16129009384765a002615c96ee64ff0a30e2463beb",
	"data/team_planner/config.json": "f8e889d971550a3f474b536004c662ca3248ec667166132b24b1c741c47c218f",
	"data/town_encounters/config.json": "aa6fbaa858c540b009f4a18d7adf830103e48c7e04a9cec6efc642aea2447067",
	"data/unique/u1.json": "1bc9d370e031e1e7c2c0eb5dfc4c173a9aff9e8d201dbe94aeeb02e97a0e008e",
	"data/weather.json": "a00e4cde041972ba0e9caefb2b66485f31a4801312187b912b6b48e146edacee",
	"project.godot": "a7bf036f661296033d872f368963ecfedf7e624130710c6e06f315e23f4a02b5",
	"scenes/main.tscn": "71723f97eceb57cfc69a32020ea530fa031b294724a0869cd949afc102d50ccd",
	"scenes/unit.tscn": "de8cbafd658c1663c04f3cabdce1fa488787fff65c048610d9ca2b8327813477",
	"scripts/additional_picks_badge.gd": "9d6055f9ca45acfaee7d8c7c9a1c6b149a295fd2da29036396c8b15e2c324c50",
	"scripts/additional_picks_data.gd": "0b30b956b2c21593cefe202738882423296effdeecf8a423d97c760a23d034b3",
	"scripts/additional_picks_layout.gd": "6c6e29bc9ac3a05f0e49da523ec3f5baea75fc40377ac8939a2f84f3587d235e",
	"scripts/additional_picks_model.gd": "b611848714c9d8dfd4125ceb3a7c1cd92437d713b5fcd06025c18b1b9e62c492",
	"scripts/additional_picks_panel.gd": "43b4d625cfad0f62304999b30f35e3c080accb6449cba4021c4ad5ba38e36dd7",
	"scripts/after_game_data.gd": "4d7005ac3b99b0fc50a7528964e82a934b53bd78376a87da98e54216206d577a",
	"scripts/after_game_layout.gd": "06cba64e1f970fa33f23c37346ecdea6de8cbd25ca790c9d486b2fd16778df5d",
	"scripts/after_game_model.gd": "14062eafddaa018a7066c0964c2a058614915f8557a63f13213c8cd605399920",
	"scripts/after_game_panel.gd": "1ec6eabc95829eeba2482148592aef078bd4e86636c7b8e60642edaa1fb466a6",
	"scripts/area_data.gd": "e901a6080b56932d16430a37234969027b5078dbe10c70e8557868097d0dd793",
	"scripts/area_model.gd": "3d4e674ef897e0f4fe9da19c8f618b2f5c5ff01fada94b7b5fad33b63c967784",
	"scripts/area_picker_view.gd": "302d3b96fea7c2be34728c8e763a877a980fbfa56ccba9ace0eaf3c291e1862c",
	"scripts/atlas_panel.gd": "68c970b9628d4687243c0b87ef511421b7674b8cd747d6215fa2ac384db63354",
	"scripts/berry_badge_layer.gd": "ff37dcdcabbb2334ff3932fb427c7051db967360b430e69f211db24d2604e513",
	"scripts/berry_combat_model.gd": "b7f48cc0630e0718ede02fd03b2619e1201811bfd724d3a2c33b50986c34f699",
	"scripts/berry_data.gd": "a11c656dcac4e4ead0e1ade681761f0204a90f94182dacaa4da709245d1100bd",
	"scripts/berry_layout.gd": "150f256aa0551ced49b291cf8c70e4eebbee5676e068a65768b0ad0a43008cfd",
	"scripts/berry_model.gd": "66b17deceedb4abd032b941ae9114c719567fc9bf49b570ccbaea9b1513e3135",
	"scripts/berry_panel.gd": "20f96ac1542e55ccb1430c74182e99535674788404298c77de613fba1ebb270a",
	"scripts/board_model.gd": "430c1da916f2b2799cc4b37f49bf929b6931072b36d7572955b3e8c999075cbd",
	"scripts/board_view.gd": "904bf52f5b3c1ca1715bd692a39fdba924f631da769d1f081b92a57ef7dd38c4",
	"scripts/bot_data.gd": "78b1fd82479e238a2db0d318102aaca31aa630ee8de27525cca3922da30566e7",
	"scripts/bot_editor_data.gd": "ed34e51d2783b003b93871af188fad2999c1d54ec420595ea01e8fd11939586d",
	"scripts/bot_editor_layout.gd": "f860633d7b730ac2f690e03e23688fb49b37bfc20a4631bc2ab7547305068b25",
	"scripts/bot_editor_model.gd": "3f2811dbbd002c6ed68070840b2784f4fd495f4064136df900d699749a6a191c",
	"scripts/bot_editor_panel.gd": "4e5e0ada277a3d64450a49efcf293cfe93e3df9c6d41d149e2f5054f08b5ba9b",
	"scripts/bot_editor_save_compat.gd": "025e07054179bd6315c2acf12f29a1b9a8ee32ce20b0f7e9c8834b7756c0f168",
	"scripts/bots_v2_data.gd": "b818f3be49a366e4a81008303ce65d912a859517ea5a345e1c2a8f600fc26f12",
	"scripts/bots_v2_lobby_model.gd": "8f2cbb7dddb7cf3574b3e8333f61fda3bdfd32373dfc10d6978fcfcf6d1c2bfb",
	"scripts/carousel_data.gd": "99e9006fa286d44721943fe73356c9492df4487a73a59b696225d443af3aa20a",
	"scripts/carousel_layout.gd": "d87f6d2cca0e934e74e76f6bd05aed8d98803672972ba138a67781f6180d7527",
	"scripts/carousel_model.gd": "fba6eeb1fa6808bb49b4fe4fe1206302f09487e036272fb88d76f8b3153bc823",
	"scripts/carousel_view.gd": "c50247d9fbb0d9eefe37ae365f022398c5cac4eef2b9773771588ae918770ee8",
	"scripts/combat_data.gd": "17ad5253b7256d0fe9e25742904ca60022bd5a2734b60114e6443a22aa246f03",
	"scripts/combat_entity.gd": "14e78ad968c8773749e24881aad6479dd6fa407bf84c5e91edae5b8e18aed3dc",
	"scripts/combat_model.gd": "4392079ae3179da2e41b6bce5d999b32204452326829fdac5e32faa2ee6ab8ff",
	"scripts/combat_rules_data.gd": "18c90b0c331396328072a4934a7503a2d5bb7a280316c2176912115a3d510217",
	"scripts/combat_rules_layout.gd": "4766af8b4e8bc820780d5f3254bc53e6cc70ab640f3265fab5831f369716a737",
	"scripts/combat_rules_model.gd": "544adf81cd1fb7ae28ab9ab797f2740c5cc8c13b598c0bd37f10c3b475179207",
	"scripts/combat_rules_overlay.gd": "bff6d90f20938c9d458bb5a24bd52455bd70eaec858639d84bb78340a5bab06f",
	"scripts/combat_view.gd": "87ec92758204c144f7f504b4ced36aeaa35dff154eb910e1f066afb2072b3200",
	"scripts/combat_view8.gd": "5bd446396b3112686630ca9cc39702fbf4313c5600bda917d64e4e6fccec645c",
	"scripts/dps_meter_data.gd": "70c84b326b8a4b7ff68092b6d4d3393e6f844c3839c9bb56e23010baabb8061e",
	"scripts/dps_meter_layout.gd": "001ecd55f18e8b0ea2d5d432e6e67066718666400c268f07c5457a1cf075ccc1",
	"scripts/dps_meter_model.gd": "74369fcbb69e51c15e599766187f0e01ed9f816b329eac11915e9c4c70762d04",
	"scripts/dps_meter_panel.gd": "dba9250e6a1b345043016401ad32a4a4399d8d2cebfbeeb3b243459af4acf8b6",
	"scripts/economy_data.gd": "13527c8adad710299f709786f65d17ece5091f50f774cc7bf2aef2247df49c44",
	"scripts/economy_model.gd": "614bf27230a105dbdbfe83d32d63be5b9cba16eec1a68d8909010240eb6b0c9d",
	"scripts/egg_badge_layer.gd": "87575040454137e20b1dc70fefdccf1c229699595a24cb033f0051f160cec927",
	"scripts/egg_data.gd": "1ae9d5ed0a3b00f567baa21e083e5a064bf727ea8f795ffbd9c1d95b3885d0be",
	"scripts/egg_layout.gd": "91ac006620476c8ccce7c8b3391ce19f31fba6aaa924e5506c56cbbeafb10c93",
	"scripts/egg_model.gd": "250feef7a86b5ffa6e5ae17fd6693ad3c63c431913bcc6dc482677e2a4c23ca2",
	"scripts/egg_panel.gd": "8c6db213e323cb406c42f2c0a62786c3a8ceb461c88867d0263377e6fa981246",
	"scripts/emera_data.gd": "bee5c6c74a611f20b4b569a08d473904c244283c8266845af94f0ee51bd3cc22",
	"scripts/emera_model.gd": "a1b7f971e763936340092c6862760045e676d24e3396a6f6d8f35a85beba6817",
	"scripts/emera_orb.gd": "6588b07c3d8f18608661c0bd4f0803dede73b448cf066833aa87a51e1b12d6e2",
	"scripts/evo_badge_layer.gd": "91ee453cba41ff43d8a4ad7f3cae39e04a92d7d395d42a7f3c46fc84470d080b",
	"scripts/evo_data.gd": "253d35c17a0e7e95de1569c2e7c67edd9301e61aeacafbe9e458567640167fab",
	"scripts/evo_layout.gd": "c3e54a60c0db54c7eed1182ce44a71d5392f16a332ca631fab9e2ca2489ebe50",
	"scripts/evo_model.gd": "1013c3b3f2fc3277f9aa3ae96a18f84f7cf6009135af1e58138902b1671dda16",
	"scripts/evo_panel.gd": "cf1525e2f68707003061c41ba19159039c546232e3af3dcd6476384a7ce3ce4c",
	"scripts/evolution_data.gd": "d26337e78037c587ca921b43eecb42dad8612e5aa62eaa9531403f2be80448b4",
	"scripts/game_over_view.gd": "048c025e7b32ecfc203c7f3226809c8c1e1f708ab983fa7e59b772e7401b63c0",
	"scripts/hud.gd": "bc00ee71f05862339b323fee564a8ab0b47a596db8bf105d3890e2b8db45b68b",
	"scripts/hud_layout.gd": "bacad99888ed81e52da17576466b541269910531f3254e6c0d23dbcbcab81973",
	"scripts/hud_style.gd": "d8577262c01bb82a3b5d780b42478142d53d60440e0ba9a7a2b54d3785db2d47",
	"scripts/inventory_model.gd": "54e5bf0244daf18bdfbc54c318c927b6fba0455fb491478c77684e58b4bddeba",
	"scripts/item_combat_model.gd": "35b35bee8817546b33a97473b72aca55d1f48c8dfe93f4a74589e3cdeba51571",
	"scripts/item_data.gd": "cf9713e70b2a28e08c4a49b22a84bd7dc3d4c4fe2fb1716dca555f4a06fe9192",
	"scripts/item_dock.gd": "2134d8887b5e32feb0b9526f0cadecd323a4d43d52396be8bac5255002d563ad",
	"scripts/item_effects_data.gd": "2e81d4715eff31820ff14da537de5064f7af6ea45e30bc88f6447df463ccf5ea",
	"scripts/item_effects_layout.gd": "ba0476e4cb08041c24c34ab9f5f527b58f802ec400194804ab7ea09011faf99a",
	"scripts/item_icons.gd": "48d975e94da4e200bf16a4af2343d8ef498a2723203846a8c630c412d337a469",
	"scripts/item_proc_overlay.gd": "1fa7b183ff878ff61c6956106def017ccecb3fed7a43424b0fcddfb672708a17",
	"scripts/item_tooltip.gd": "35fbc271414b2018e1d5151f837d0a5f89e7788b620696ce5dadf4e62c841248",
	"scripts/lazy_team.gd": "9b4f9cc7fc762e090008dd8cfc0228611616626cd7d4f21acd34a64e7d016a51",
	"scripts/lobby_data.gd": "5e467bc78538a0bcb36eca1a05dca97da3dd15ac0124bdec11d403bfe01589af",
	"scripts/lobby_model.gd": "13342bea8ae840e0552ba33f5c8693b108ce9255408bb78cd48b26e0c52e81b9",
	"scripts/local_save_data.gd": "93044e478373f7d4babd1774a35ac8d073fe1583073c9914257e0adc075c76af",
	"scripts/local_save_layout.gd": "2b1c7c1a87b40e2cec47b54d198876a58d5e6f2b81aaf00e334efa3e804e6d2e",
	"scripts/local_save_model.gd": "7f88f15b6b2fed0b494fe4fca1d2ccfbf55864ff75fecd04e17b9f6e8c7f4a35",
	"scripts/local_save_panel.gd": "8641bf3315b785cd9573f57e26b704ede8094e709264c5240962e0e2be92e2e2",
	"scripts/main.gd": "e4e3bf5ba125f99ad3c0fcbff1b0d6a8d4040427821293edba99182ef56145e7",
	"scripts/merge_model.gd": "a8fd25a96f9ffd73ba4c35e30ef34393d065b56dd38e95cd231de19b19cf1c0e",
	"scripts/offline_menu_data.gd": "21ff0b4d8574e6b1c28494eb0d35375af5bfd65d86aed7e9764fe05598720a87",
	"scripts/offline_menu_layout.gd": "c739c26fe40f393c96bcfc7edc645ff0d760fa9febb49c49d96d44bfc25059a3",
	"scripts/offline_menu_model.gd": "13caabfedf6b2cec4900572ba19b25e03e24b8b81da957218eecddaa17262ab5",
	"scripts/offline_menu_panel.gd": "587c5dee31bf8e7ac849799cdaa39a1ccfa94fa9332b48524d0392e25126d70c",
	"scripts/pause_menu_data.gd": "81be33cff036918679230dbe547c3d934524f02dc963d0c2b851b4402452fac4",
	"scripts/pause_menu_layout.gd": "1e68ca54c962ece5b3fb667df43f011af68a625c804523cc70330b36dc768702",
	"scripts/pause_menu_model.gd": "d64e060734d944ed8658ab3d1c4ccfb0a22a11d3d506f9e6d6425271f7c64c08",
	"scripts/pause_menu_panel.gd": "ed25278ba610307bd08f5081cfb6f81b299857576c9250c991925d9ccd74b2c9",
	"scripts/pve_data.gd": "ff507013281fa06ccfc446d4a8e1c21ed841c52ce0d69aced4ea33989beaccaa",
	"scripts/pve_layout.gd": "38a59e1c215089503987c9794235d3490f76c186542b94abfdf112364663e553",
	"scripts/pve_model.gd": "2597176b805a7248815a05dd15d05315aa8906113511576a9ad0a976535a1726",
	"scripts/pve_reward_panel.gd": "1579bf63185b02e67b0b44a674198f4494bab345d4a72a4a2356e85bfa10335a",
	"scripts/roster_data.gd": "b07bac1c6fc4d1a8015ee315671e777bbfd05693e85290b23ee841042f4f620f",
	"scripts/roster_detail_panel.gd": "8042f0d48b8f59d73eefab1b89be6bd0708c3d30758ccfd40a2bc5f571eb1d49",
	"scripts/roster_wave3_data.gd": "0efa3610c6dce9bba5da4ae7ac1b9caf9cb53b74549e43eb9ab687e594c07b39",
	"scripts/sell_zone.gd": "35efa0c2f4057a637e912b67b434347fa8b1827b5d73be88e442bac4900f0461",
	"scripts/shop_model.gd": "ec124b7c6d6068b25d73b350156555ec4c6330367bb527e08f23e207cdb9e80b",
	"scripts/shop_view.gd": "399eeda008054039ea806e00d80dccd27a53ac91aa1914cd808f23c2e5c0726c",
	"scripts/side_mechanics_data.gd": "3539c9e5e5d8be0ebaaefca5c70db14cff709f097e929031c4d7236eda992760",
	"scripts/side_mechanics_layout.gd": "d13e3826859ea4123401f232c2f4bb265a017fb583c4c7ddb1c251c45a3d95e9",
	"scripts/side_mechanics_model.gd": "5352fa7ed0ee2786033d969e3fb19ee15f658fdff9baf576becc2d316f0398ff",
	"scripts/side_mechanics_overlay.gd": "8b5bbdd65ddfb75ec5620f34ab607e4fe9617b6abf002a6be6db866b11633e37",
	"scripts/special_rules_data.gd": "4486b2dbadb73007bfb4570c88213c6c679a76679e0c8e4d01452eb5066514d8",
	"scripts/special_rules_layout.gd": "3ee77be9864113c091ae784fbeeeda7395440dbd11b60aedc0b4c06316c9f84e",
	"scripts/special_rules_model.gd": "c8f41aa693f233dade8624cf97589624e61a7e5cccfca2099a7e98daaf42775d",
	"scripts/special_rules_panel.gd": "de35cff3e72e1fc4ac349463dc0514cbd47a758898d7792f1056c45a05cfe37c",
	"scripts/sprite_animator.gd": "6db2abab7394f2fca83f5bbfdd8423b83ab617477414e594b2799798ad912e1f",
	"scripts/sprite_animator8.gd": "0da8b1763e248bf5cdd6fc78058a44fd6b4a64660f6e6cd6ca291c95cd8214e0",
	"scripts/stage_audio_data.gd": "afd6bded6614cbd8499e2b69da0e56d501beb75a41b960deeb77cc38284a9f7f",
	"scripts/stage_audio_model.gd": "840d432726a5f7ded9bcf07def65bd86739a0094de50fa77a370f9df2c7d3d7c",
	"scripts/stage_audio_panel.gd": "9d7c1167dc2a584621106d9d6700f50726ecc24860976a5e637e3ee84d3a4fc6",
	"scripts/stage_audio_player.gd": "d34b9f5d6adf143bd41a4b45cd34cf564595f88098fdd2c488bc6c54e60338e0",
	"scripts/stage_timer_model.gd": "0834e7f9dede0beccf4ff6ad43450baf75cd8396dc25f57d66de997d087957eb",
	"scripts/stages_data.gd": "bec26c46c02649cf1f1f8d6646e2c37425f8292896420c69283759ea7ee8834b",
	"scripts/star_badge.gd": "68a7ca7bf4eb94ca83f619a7fc029ffd1e052a2a4659e78df7c8aa45708e4fe8",
	"scripts/synergy_counts.gd": "e48c425dc5bae31727d3a82cb2fec58019523905179a88e11898abc72691659e",
	"scripts/synergy_effects_combat_model.gd": "6f4a56b79298f840839b849574b0fd06db84b500da7cc22e49236f6010f71fb8",
	"scripts/synergy_effects_data.gd": "1fbbae71c5b7e9e494a8408d0d4c40351592cb5832a33869d9770d93f4eb33ed",
	"scripts/synergy_model.gd": "0991b831968fb2645939c97f388cec86c835b431986549d5fc010028da85f6e0",
	"scripts/synergy_panel.gd": "37073f3aee9dba643ae4240df180cfa8fef77e85c354d21143556faf29a50907",
	"scripts/synergy_s3_combat_model.gd": "7854dbbc0ac605c09dcb094272a709e3a932147aec271ecbdaa9a06b7a82155e",
	"scripts/synergy_s3_data.gd": "6ae87f2961fab6085d80b76dabb226b1ed7a2319021630b08b8643c1357099e1",
	"scripts/synergy_s4_combat_model.gd": "1397d568cbb9528e1a2b54d1239a644fddcc0f0f7a809bb7ae8311d956c428af",
	"scripts/synergy_s4_data.gd": "85dd7b754eba4e9d33c216b0233e97f78c5aa845b582bbdedd8519639903df92",
	"scripts/synergy_tooltip.gd": "a3812c696a6ed5f1fb660bff55565b60a918e57800028e820788994c0b6d53d2",
	"scripts/team_planner_data.gd": "6eb158a47c07ca7952fd45b89310613043cd70eea0f2e2a758820a9d68f8d575",
	"scripts/team_planner_layout.gd": "067e080d58f7241bb06e8fb96c980dcefefba1d880859f11462483b072b07265",
	"scripts/team_planner_model.gd": "67b3690a7f4de431fcf3709d937258629f81f68740d891c78db11d6ca80c3203",
	"scripts/team_planner_panel.gd": "eedba2aefced398c55107ff7fd42b63dba330ca5fd5d0702f743ea7422ec6d65",
	"scripts/timer_layout.gd": "0b2232bd665e72b6cbf7f39cabdf3e8c3dbfe8d5f884982756e64b198fed9be3",
	"scripts/town_encounters_data.gd": "4887d6db7859a868b4713d5aa1934d8ece9346924f51e91eae93a631c4268ecb",
	"scripts/town_encounters_layout.gd": "5e964d2b8af29013723e9c730efbdd1892b1c701039dcd81d752ca67b6022166",
	"scripts/town_encounters_model.gd": "9267e600b956e5a0c8a2ddba99f444dc13d017dba2c9c5d913b982c7745bf5a2",
	"scripts/town_encounters_overlay.gd": "41f881e24a93bb4c78fe9d001fc66f2908d05d42d599dc4c676c162fc5562f96",
	"scripts/unique_data.gd": "0bc3d67de5e77e6b877a24ea2650d9467f0db02a214e63446897f27bd6f0feb9",
	"scripts/unique_detail_panel.gd": "3dfe25346a6cfbd88991416be20ee9aa52660db4adaec37cd4e8fcc67b775ea1",
	"scripts/unique_model.gd": "8ad27790c18b99785081671ed01d002fbc6292e5844575fa7ef5392f968752a6",
	"scripts/unique_panel.gd": "6def4d55c8ffe053ebb4825528a8c01389239f51754b16521cdf16cb462627ba",
	"scripts/unit_data.gd": "2e8c45e7954a17a1feac89790db34c0b00c7a7322b596e667bd3005275be90be",
	"scripts/unit_detail_panel.gd": "a03bc7f714b550a5a1b3cc25a3ddfd0d8afa3cb0fa2751c200b6c71f52955340",
	"scripts/unit_view.gd": "deeb9353ad11f3dc9486102def77aee3bc53673f12b368e920f73eb42bd1ddb7",
	"scripts/weather_badge.gd": "7a4de4b7c46387f3cc6ad8a539db8aa3cb14913936f095e33eab938dbb6365bb",
	"scripts/weather_data.gd": "f8aaeef2d47dd35d12138ae3307c986c8a97a70337d2d82ffd726ccf151e7a10",
	"scripts/weather_layout.gd": "780dbfe0faada9879baed78b53ecd3b66ed9480e4bba84f18a7864c458deed57",
	"scripts/weather_model.gd": "d1f561f9e6f5f2ee32cc211871db70e691bf85230264ee71b62557aa06be0db5",
	"scripts/weather_overlay.gd": "20f70a9390fbd9c28f31fb2c84a0c2c9ae5c131ad5be9e888773504849b3a33e",
	"tests/test_additional_picks.gd": "5735a1063bf036ec2144d9d572ece8b0ffed7980386adbd71b2ec6b70caf245e",
	"tests/test_after_game.gd": "e4d18ca743bd43eb7c2e2cfdc17a5341288eb0e406cb30f216776fbe6f47be9b",
	"tests/test_area.gd": "e14f12924b500c04fd08b64be27f2e9d6f9fc6f7b9ffb9db71663b07e665c1d5",
	"tests/test_berries.gd": "183bf54e6f85619b5ea8ca7fcb3a52dc00318fe9b275bc993d95815f41ad7ce5",
	"tests/test_board.gd": "1fbf2d00428c8621351f169e478ccd5fae37776957ef6aacd81cfda8b2d81d4c",
	"tests/test_board_grid.gd": "cbf5cbe54ac02b60af63a9de46e83ca5ebf292f2077526526d7d2db2944ece2b",
	"tests/test_bot_editor.gd": "f900a082b1122467c848a2174a0cfc2758507b476d33d0899ff868750d57ca4d",
	"tests/test_bots.gd": "245ada2f944c2dd53fddeefc130ab9ed628f289bfa8632257872be7743fe1b95",
	"tests/test_bots_v2.gd": "3fb90161a9a99cc39c6e4f00cd3985eb351af111049fe0adef5c5c4ca821068b",
	"tests/test_carousel.gd": "36cf6c5602c6c1506f994cf27d2297f401e673e75c96de9c88f631a277ec727f",
	"tests/test_combat.gd": "c8c7833daae801acf79c1d530d3942644e2f76d5449da10fefecf0362e8b95a1",
	"tests/test_combat_rules.gd": "072018549072b3c40702d349e6f3cc6f0cb38606ff9f4f5c3fd3649f13b349c0",
	"tests/test_directions8.gd": "e6a8c12177328a6b1246b2f94efceffe68a1d159cea3d67d4b1137a87b06b9e0",
	"tests/test_dps_meter.gd": "ddd3fe450b795e756d1885c7c8864763796bd856e2860d9c7458fd900c86dccb",
	"tests/test_eggs.gd": "deb1eb0f80805cb51a15f2b94d98ce469c3a9bb775c70b5bae860f75b0167b69",
	"tests/test_emera.gd": "0a7185f00768bce5e5930a31c7666f850cde7f932ec9450bb86c4f81e7045d8e",
	"tests/test_evolutions.gd": "f89805d54dbc6fa4d3d3bff8bc5c4f55c7c40ed173a45d9a8c9952b366009cf1",
	"tests/test_item_effects.gd": "c2250f63c7237cc3772d12f4da956044e9aa4f74c68cf42bc1d92b78228a7f76",
	"tests/test_items.gd": "14f4ea23f269c3a833d684726baff25746837068cc14c15bb4e73805dbb7f8e8",
	"tests/test_layout.gd": "0b24b6e3ddea95c4be0ec6d2a87f26b039242f37697198ca73f3f599426c6021",
	"tests/test_local_save.gd": "31a6075556c44b9ffb515f4ba0360d13e8d96ea1dcb1a4eacb94b35af8e52bc9",
	"tests/test_merge.gd": "432c3b2a52454444d060dbc944b65d3428df9c08d45fa4c1f55480978558d440",
	"tests/test_movement_anim.gd": "90abf8f2e4b09e0b97552b84d879647192b18ffb69f283171ed94f42d46d438d",
	"tests/test_offline_menu.gd": "38e8c3e15e39ab3fbfd1a71bf0dd1da755b19ed5e5e034ad50559ce62291524a",
	"tests/test_pause_menu.gd": "69629d4c56c25fc6c7b824fe204a61c6289116b0278f08e29838c1a4be1401f4",
	"tests/test_polish2.gd": "04006f6865bf1c2201aac1336765a21756e9e63d4a88ceb91c6474fa8b6fda7f",
	"tests/test_polish3.gd": "0ca1dfcd5d25f583f3bcf3fbc32dfdaab1a9822b044183f56478ecf6f5e2cf2c",
	"tests/test_pve.gd": "704580652ee5e8b349bc734c8728aedb91e3f11dd24f69c7bc8852b3c52b1feb",
	"tests/test_roster_evolve.gd": "3671d31ca16f51d09c3eb74539e352766b26320598cb4029d5b65346a04f7d90",
	"tests/test_roster_wave1.gd": "10c4ceb419cc447acd2fac9d1ffe38c33e467df120c2cef71294a0260293eb83",
	"tests/test_roster_wave2.gd": "011d90c8411b15e22d4be362e13638a9a17138ac18c058fa12e1b25213d78fa0",
	"tests/test_roster_wave3.gd": "01afa56c30e22d9dbe7a07bf64af6d55e23ac76dc114d6dfe8d338f013032839",
	"tests/test_shop.gd": "eecc3b405fff51ae2ef0ce475c15104a999904a06f8ff77e8a56a98bd6e944a4",
	"tests/test_side_mechanics.gd": "62cde4d0c16a5995eeba64f489a224ce01ae47a8bb9a13f3621432371674ba18",
	"tests/test_special_rules.gd": "2011ab08f5843f0730a0a5acda2d21f5e68b92ff82b13ae69842d66002757429",
	"tests/test_stage_audio.gd": "0b2aa57166d5286c810a10578b0e7e7048d3c231860e423491337b527a666b96",
	"tests/test_synergy.gd": "3cbbfcfdcffc4aa0486a0fd62a95d9e8538ecd66ba8e3af6f6eaa94184d185b4",
	"tests/test_synergy_s2.gd": "a17d82d7d9b32e362273d56497799a1c241b63e47aea9893cdcb1fe7972d4c64",
	"tests/test_synergy_s3.gd": "1783f261687e0f6d34592b832ec3153dfa03783aedad97bbc699eef8e6cc4cc0",
	"tests/test_synergy_s4.gd": "cbb035f28d00aa42b0b9c042a40a9e8beabfd582e9fc6fbdd56010b8b0bd5f60",
	"tests/test_synergy_tooltip.gd": "46e371ffbaf0c4084d562818e8bd69206379a57f5808b22398c1b35a81082a76",
	"tests/test_team_planner.gd": "4410d704e7833ff5b740f23debe8d3d588a89145a100607933ca106e44df2443",
	"tests/test_timers.gd": "40bf96d3fe2c33e2eddb6535601803188a6e9c7ca65198b8bf799d442c0d6bda",
	"tests/test_town_encounters.gd": "414e4a288b4b43c0ed03a7921830ee701ee9abe808304fd759cefa37f71672c1",
	"tests/test_ui_polish.gd": "5479fc89b721f02d5a51547cbb8c2fa60c7ecaf736e560ea0d1b4cdf4b5a6f4c",
	"tests/test_unique_u1.gd": "37a2824bc6f22fb071b81a6c2d4f065ed6601907af89b06161805a6946200ef4",
	"tests/test_unit_detail.gd": "acf256a9b8a659c658446da91f8bab4a7b3ac353eb9d6320d84b3d5b669932d1",
	"tests/test_weather.gd": "419fabd8beada6fbd0623be6cdb3bbf55a69fa4d24bdfbec42d5f1992076f127",
	"tools/after_game_reference.gd": "90a5ac0dd24869f6be6f9bcaaef5d965afd47c0aa9217d5137c373938b9305e7",
	"tools/bot_editor_reference.gd": "251d3abcd783a68590d14d11bb4e3b5d602559f7322b7c4b3d5214056da1b6f0",
	"tools/bots_v2_reference.gd": "bbce5b5fd618b5a4b52be25b542dfdb71d3f9f00ee75e1b3b810c999fd793b6a",
	"tools/build_unique_u1.py": "8b1c542f4b49f86883018592f64f9b0baee800fcd0e09ec684fd64a091d91ab2",
	"tools/combat_rules_reference.gd": "06364b66f445de08e08ee501a595c9fec053c25372700effa6bbe0658a2dd50f",
	"tools/directions8_reference.gd": "69eb7924d5f2276b709b5922879bdce90fcb1787101fe0b4d2950d8c8ed87476",
	"tools/dps_meter_reference.gd": "be3c1f403e809830e17b4d88b9cde2b66531d59fc574269174d9cfeb0ef1155b",
	"tools/extract_directions8.py": "0cb2bf96d432eaef9fb5807eb25fb7a4758d7227a5ab5c66379a5240e96b5f65",
	"tools/local_save_reference.gd": "cebef3c97e8f96f0fdb7eae0a6b8e867d32982fd682b89c706b1fb469b84a912",
	"tools/offline_menu_reference.gd": "2b3988fb8bcb51c67062043af075436b5705f5180303ada3f5db64198006b3a4",
	"tools/pause_menu_reference.gd": "bb0bf4d78ec4386cc97ec4278f9f5d9dbee439793bd505f3e5ddf07bc535ba70",
	"tools/roster_wave3_reference.gd": "1d63c3e96f923ffdc84f1ea422fd5ae998191871d64fd21bc9a4fd7e0bfcfbad",
	"tools/side_mechanics_reference.gd": "ed3b56c8b64024b65726073d3a61883a3345b83eca44f0ac3b1035eb0b07e479",
	"tools/special_rules_reference.gd": "8af90133690dd5594ff537aadbb141718dc6b0571782f2577207efb11ffd04a4",
	"tools/stage_audio_reference.gd": "577685df1ee881caafb382f751f3f283a8c330da44949bd010192fa7b78fe434",
	"tools/synergy_s2_reference.gd": "81d836cbf548917e264d890fdeecd370d6877fb07f1daba63cf0c0e15a78f318",
	"tools/synergy_s3_reference.gd": "abd93fd441622ff09a07dd0ac594154073ffb3b967089a6a063f79f4f2ac551d",
	"tools/synergy_s4_reference.gd": "7a5a504c5c504f750a6e885aa9b96dd34186f7a712a6dfad5fae605950c9ef5a",
	"tools/synergy_s5_reference.gd": "a4b4e714fcf51b249d0699952f70bcb899c59ee3a39aa4242c82edabad3c1bf5",
	"tools/team_planner_reference.gd": "7cb600af05eb69a60411b751de23294eaabf7b4c9ea1ed9805dc0e2a1c794bd3",
	"tools/town_encounters_reference.gd": "d582560aaa057d5c06fcaebba98d9e29df67095e4f2c194ae5d7529c8bc0adcc",
	"tools/unique_u1_reference.gd": "9a8f2fb7a28d529019df0c6a9ef72b7fea263278d6ebb695e31b53071d74cc6f",
}

const LEGACY_ANIM_METADATA_PINS: Dictionary = {
	"assets/pokemon/anim/ariados/anim.json": "a375d1964d2b0e23502533f6f4bc96da1d6a9927b19ab90be7539384e7ad46ec",
	"assets/pokemon/anim/beedrill/anim.json": "fc437dc43a42980c58f1f71fee91e2543502eeb3f6da50699c3f6b174dfb04bc",
	"assets/pokemon/anim/beldum/anim.json": "083367816cd9781970d2de782b8071bf4eef7b86b1069bafb71ae9971a5eb1b4",
	"assets/pokemon/anim/bounsweet/anim.json": "0347903b33b54f401d66bed443b78ba5fc2bdbae5d7f4ad4f2851a0e265576d0",
	"assets/pokemon/anim/darmanitan/anim.json": "db9427c9405ebf32d0f979770fc6f73d2da9340c37394a0304c746631d507229",
	"assets/pokemon/anim/darumaka/anim.json": "aadc0757700f33794d2a3442cfef401c944e6d08d794028d78480f9f4bf7f707",
	"assets/pokemon/anim/donphan/anim.json": "98305e8cafe583d17c0d0836183bf71af41d73b957dfbfe2bdc3cd39f87610fe",
	"assets/pokemon/anim/grookey/anim.json": "02f6317702c9a6249f9fce6858e48cc1c636268a97f46f980c6197c46e3243a9",
	"assets/pokemon/anim/kakuna/anim.json": "3ecf8a0f03db33a33c5252f87e2ff6fc975cdd726cd06c2d81fef31067a1e892",
	"assets/pokemon/anim/lycanroc_day/anim.json": "18be910541aa33a0c9e1242f627d6a008978dc7940f1737ce125d7cfd8f39021",
	"assets/pokemon/anim/magnemite/anim.json": "f04d26b03534b8414671f0f0b519ee5b89371023e8a4ab4c679b4791ce20826c",
	"assets/pokemon/anim/magneton/anim.json": "aaed39e4b8c3eb058d4e90bcd3d34b7d74e16d2986ef5ab97eae1292f477f527",
	"assets/pokemon/anim/magnezone/anim.json": "39e8c37c39b668ba16d028c56b4f0724c7d15f93fb2d3ae09cd3a958a3bb757d",
	"assets/pokemon/anim/metagross/anim.json": "5fe65ec9f2344e08c04d687aa63933fa356d4fdff6635ea2bc7e1516a548304e",
	"assets/pokemon/anim/metang/anim.json": "e230becc76c544af5afdfde60cd1add4b64681e8cb149b8133b32fff3bdf10c7",
	"assets/pokemon/anim/phanpy/anim.json": "ec42ec9500750ba5197e6dbd1db1f1966a0f95ad5e087eae6534fc8b56bc3974",
	"assets/pokemon/anim/quaquaval/anim.json": "0d53f2d345280e5ddcb881d2bb13f7dfde7d7602cbc612f40f2f8e05a671e4a6",
	"assets/pokemon/anim/quaxly/anim.json": "fc7e8f48bd2e58c48ea3566063431ea1e63f2bc30b05ff4afab954e1648e8df6",
	"assets/pokemon/anim/quaxwell/anim.json": "c166cfcd70390cae6027665654ddf740cecab2c2084d931aaa5a7b64b8157948",
	"assets/pokemon/anim/rillaboom/anim.json": "6b1f10ba8f739df54c03e929372dc3ff52b6b24caf3ed68a6f211f8fb6519a8b",
	"assets/pokemon/anim/rockruff/anim.json": "33d0662ee4cb6e6b22fd1a6f58c30f0704d16d5fbb379187d54069fe4d0d9c23",
	"assets/pokemon/anim/spinarak/anim.json": "cd97fd6c2ed9296cc24b8c23159440a6cc1dfd378fa11b46532f27719b1e3fdf",
	"assets/pokemon/anim/steenee/anim.json": "c9b5dc5852a69823b995e32de15f9feaa6b49ae1f24d54193296897c36f7d0e3",
	"assets/pokemon/anim/thwackey/anim.json": "2c3e4b5bf7917370108bb61d4e9c857a23f1a46649369b05a25ec8513bd05a82",
	"assets/pokemon/anim/tsareena/anim.json": "428b0921d434845961ffd7fbb6cc4006d8de9cae90cd53c3da939eba77809cbe",
	"assets/pokemon/anim/weedle/anim.json": "fc1e3a1eca8ee16dab557668d72850a988e743f35c373356df08e966bf08e685",
}

const FOLDER_PINS: Dictionary = {
	"assets/backgrounds": [14, "82bd78a1d274bad2fb6323817663b4ee09623c8f6ceb3647e9fffb137d9c1af8"],
	"assets/backgrounds/previews": [14, "409aa075888af932214a711c5936cdab6e7f9c14bae404d8b7aacb33ae31a3a5"],
	"assets/berries": [23, "0954feb27fe7ab3077cbeb4e8242ceed3c2c4beb2deb3808c2a4416b51a9df7b"],
	"assets/berries/trees": [140, "2585dd84782bf473adfacaa26c705fe7f3b1d8a2bec66a430c14ef927b654549"],
	"assets/eggs": [2, "9fa5fdcc56aa9be6492b114c05f2871089a9cb8b4e20a5438c249fb9b00a500c"],
	"assets/emeras": [14, "ce2b6bad3657aba502deedb318fd9fabf10799d97b9635043ff4fcb1cd062cd5"],
	"assets/emeras/encounters": [31, "d07d3dd42f9623d704c9dac943fef32dd501d0a58c449265517f4d25eb4b6f20"],
	"assets/emeras/items": [13, "f74ba4ebdbee739a5e81f9a7aa28af0e0a61f7ed0d9a4e4e719e87ccbc5bb5f2"],
	"assets/evolutions": [1, "dc3d10f9e169eba4f171f69fb62d88bf34371e561a3b2529a88b20e09cb84814"],
	"assets/hud": [10, "6e53eba6384c077b647d4f746c72c5711792f4fc8ab00459b7a5b3cbf9a1fc17"],
	"assets/items": [64, "8c24be42bbfa97589732fc83f8295494c383c06b83dc51cbbf61468b6030f274"],
	"assets/pokemon": [501, "fd9911a672b9e29a075f5b87f5a5b7436b0adc8b738e481b6da3f35f93fac753"],
	"assets/pokemon/anim/abra": [62, "c0bd51c569811558e043022ef413d63121e66f4982ab3707e11604d99693045a"],
	"assets/pokemon/anim/absol": [56, "87785642aa22d3bcd81e05f2edf7f122ec8bdc6e57e369b6a9ce1f535902ec41"],
	"assets/pokemon/anim/aerodactyl": [60, "d6f7e0e978732aa491617efca50654c876041c2d2156a0f82a534013fdc5e36a"],
	"assets/pokemon/anim/aggron": [72, "2cb0c488f9ce22dbbd26d84b81297854fea34b749f57163f27a071bcfa16eed9"],
	"assets/pokemon/anim/alakazam": [52, "83c9a0854c87a78c81d7c985242694c8e1ea4aea8d6a2b7541f239b242f76dd5"],
	"assets/pokemon/anim/ampharos": [52, "1ec378cf1215cccef6508decb1637d003d97e35944a4da16dbadf6554004c521"],
	"assets/pokemon/anim/ariados": [60, "9126ca4430f68f650943262d3e7703556a3677c8d0b88ced334dda55c35f1106"],
	"assets/pokemon/anim/aron": [48, "7c10df22fe568f13ecc75af65ead1309afe3403b08e61b31cc6cd416a84ec410"],
	"assets/pokemon/anim/azumarill": [62, "75f2881f2c3ab96da9a8228a9f1dc06fb5ddafc7a3f3e047a22acd251bc23760"],
	"assets/pokemon/anim/azurill": [52, "f6180b8746c7722dac7809a42c14c2ebfc216d7a475f3119ded494c3bee731da"],
	"assets/pokemon/anim/beedrill": [72, "18469548b0a2f14975b13db2bbd934d773a663f4c764fa0baba1fb2bf569bb2d"],
	"assets/pokemon/anim/beldum": [70, "5aa7a4eab716c8e7697cd7a268e1444b6c619100f364e689c59858b9497694e4"],
	"assets/pokemon/anim/blastoise": [54, "250995b19bac35709fa016fbf669b19d38c45db2b1444241c43f9e6cef05205b"],
	"assets/pokemon/anim/bounsweet": [56, "91db6f68f039934c1cc74c8eb33a5de20a2c502a3c825c25a630043e0c5d8ca1"],
	"assets/pokemon/anim/bruxish": [70, "1656b8f2af94a5cd2e7d28f2e0a4e96edbf07233916c6c22ff2a2e9a78511477"],
	"assets/pokemon/anim/budew": [58, "0e0e906e5fa9cab04c6aa768ddc64d50d7d60bba385fde120467af279082b836"],
	"assets/pokemon/anim/bulbasaur": [46, "26c310018168b636161f74b40fb5068219e375a2b88b4f3945f24231a0625778"],
	"assets/pokemon/anim/butterfree": [84, "9cfd2a0405bc94fd6f46dadfbb4f10b11dde16dcc5865d10384e17991a0f347c"],
	"assets/pokemon/anim/carnivine": [70, "f2c0aba939c1641efe5891dd709d23097108fde2f5214c3abd6feaadde254036"],
	"assets/pokemon/anim/caterpie": [44, "21149e6560d72f98e41673c186cb783fc12a41552ed20a4320401d3ea8ad6a1a"],
	"assets/pokemon/anim/chandelure": [64, "14e8791bdb0e505634ebb598ea45a6382c07ac6065ad9fc8581ae975dfe32098"],
	"assets/pokemon/anim/charizard": [56, "e9f7e32ed0ac662e418218c18902b6dbcf5be1f714e9fcda371332bde54a58da"],
	"assets/pokemon/anim/charmander": [48, "b4a3a0088f41f49535752808b14abcccd5c2230aa45cc75cdd4d6c03e0525a97"],
	"assets/pokemon/anim/charmeleon": [52, "0b4cb84dcc775a33bd21f617cfff06b2751b2d352d29add5ee910ee602f4a0a4"],
	"assets/pokemon/anim/conkeldurr": [58, "7ae05be0899a1825bae1d88801f3e634170f9971967b6a2bab8d5b3d044201fa"],
	"assets/pokemon/anim/crobat": [64, "fccf5ab6cf570279d631d177e6593f2b0e7b064205e9f6abbd630725812b3deb"],
	"assets/pokemon/anim/crocalor": [52, "208ab6c562e630a4321dd247594168524f681457a08004dfefa58e4b85912184"],
	"assets/pokemon/anim/darmanitan": [60, "4c2d5a0539c7ca4041dac3448b586dc325e68d8835872116927fdc19ba2cfedd"],
	"assets/pokemon/anim/darumaka": [56, "7c6dbfc19886c18c7c0cf3cb443c5d22d9203626f46ed91b71595fde35713669"],
	"assets/pokemon/anim/donphan": [40, "c1ef8234b82dec68f7680f0c71e985be8c5dafd798b9161ec9c619179acf13dc"],
	"assets/pokemon/anim/duosion": [68, "4563f21a19d7c7a9bd7a6ed8e510011f6e12e6b5b18a6cd85b524c7dc16c9c2a"],
	"assets/pokemon/anim/dusclops": [50, "0f345820ca27647e58a6e1a135558ed725da148d3562803c707ae03d3d023e34"],
	"assets/pokemon/anim/dusknoir": [48, "e315c76d3e2c50361c6c3eaa198966e123409dee1648dc62909e497e7964b853"],
	"assets/pokemon/anim/duskull": [68, "63993fe97be15004b8d4e1671e2f307bbf133ae512249c1da95ae2e07404b1e3"],
	"assets/pokemon/anim/eevee": [54, "1adb7d67017b8aa55843701900abcb4afb19da1687b8963bc95b1a2f66291473"],
	"assets/pokemon/anim/electabuzz": [56, "39d079de23a4ced7cd0dfe663e3e3ef1cec7f5d9e3e0dc5f4271a84f436fe332"],
	"assets/pokemon/anim/electivire": [52, "4e71c9613555374f25959aa501451f7d486a5cf45fb779f805b71d4a655a3d59"],
	"assets/pokemon/anim/elekid": [62, "cd5fec83f3f113ba804abed23e43c99192e7d03eb4322e1174d8cc053c0c66ff"],
	"assets/pokemon/anim/espeon": [52, "883d266c45ffcc5a6963840844e05586f704d346151d5c65e05c4328ba867e5c"],
	"assets/pokemon/anim/exploud": [56, "68f5303faf7f4c00580c143d766296a4cdfb4421a33b0a6c91799bdbbb065122"],
	"assets/pokemon/anim/farfetch_d": [54, "0ef5734d1d6dc49b10157f3db14a1c1b622295ae27772177384d4c5218da030c"],
	"assets/pokemon/anim/fearow": [72, "5a2e51a2b69392d25add3c29bf8a3fee38a80ec670f5cb00ab087124d26dcd1f"],
	"assets/pokemon/anim/flaffy": [52, "a9a7e2401b30d66f014bd82b9c57a66c00fc99337763e8988ab9d096c23391b3"],
	"assets/pokemon/anim/flareon": [50, "a6e724669ff298088a90f4a869b13700d86f25b9a8f7d6639aaead80853503ce"],
	"assets/pokemon/anim/floragato": [50, "872b86e4ca2160f54516a2dd58c39de87636a5014cac24509fa40ac321a76d78"],
	"assets/pokemon/anim/flygon": [48, "b43b09c17ec80ac10769446a69d95f5de70c0016aaf4e0c45a5aa5d8628f8c79"],
	"assets/pokemon/anim/fuecoco": [70, "e5fee65181069eb555edb85c2f68db28a7b79c2c328524be6f65d18231ff8e20"],
	"assets/pokemon/anim/gabite": [70, "0d4c55d52e8b5d3af22fb90141fc7c3835f84d39707bf4c8bc53811a45ff0bbb"],
	"assets/pokemon/anim/garchomp": [68, "3fb8f6582fd4ec6c528244eacdcefe178233d5bdb27e2413c921f80d625e2442"],
	"assets/pokemon/anim/gastly": [70, "d736d44e58191aade4e3d7fd515444db157b3c38f0767a9f9ec6acbfa3411a48"],
	"assets/pokemon/anim/gengar": [48, "edd1167c67fd2c977246066290a8813999e4061cdc26e14dfa9a3357f589ae33"],
	"assets/pokemon/anim/geodude": [54, "254a7c398d9eca66e30a4ef954331389d0d2213b3f3ce10cf914fbd40a512cbc"],
	"assets/pokemon/anim/gible": [70, "6291e6812c0af78c3d3eab9ea10247030dc3b8d94cad975136adb06f9ebe2943"],
	"assets/pokemon/anim/glaceon": [38, "69612106752364dfdb861cfadf14b312952488b1ebb6d340344fb3b600cafcf8"],
	"assets/pokemon/anim/golbat": [58, "8266c24eb3489f34381c93c0d17f0c191f4d3996567f164925731bb2f1c7d005"],
	"assets/pokemon/anim/golem": [64, "395e9883d55d406f7cdd6f7abcb5f2a87340a4fc8c48738452997a71ec774d7e"],
	"assets/pokemon/anim/graveler": [56, "27a31a3e37f53d90599537f8675c7e4aa9d6bc91d4d9ee3f45cb078d6259ff5b"],
	"assets/pokemon/anim/grookey": [54, "d0756857987cec16b5a6896f6bde163731711d78a5ae2dd5a519dd41c25fafc4"],
	"assets/pokemon/anim/grovyle": [50, "84942ecbd8173c71b04b4f728ff39f5ed1f032e77d63cb31125905b62814d91d"],
	"assets/pokemon/anim/gurdurr": [48, "2095404f068d4a559c6b4440edf631248bcf43089a288ae0386e1eea4ad5a4c3"],
	"assets/pokemon/anim/gyarados": [52, "99e5943e74fae8689844a2635e9c58071ead9d8c9319b2c07cbb1e3710333682"],
	"assets/pokemon/anim/haunter": [64, "1c54b728e29e24e1d58f6d33eb0d174857bc1b599e5a938a9e36838137db8dc8"],
	"assets/pokemon/anim/heracross": [62, "fcd573be4e98df45f939fd5e43eeb9ee51ed7072d98e8d93b3ee3d51cf27aad5"],
	"assets/pokemon/anim/horsea": [50, "9a63f662d2a37b0d39a33d41f13f063a6b34a9f4e56574801bcf0ffd7fbb4294"],
	"assets/pokemon/anim/igglybuff": [46, "34fa6d7ff5ccbb4377686b15f1ec386362228a00b5c47b1786e77372373f36fd"],
	"assets/pokemon/anim/incineroar": [62, "f41ee012c26d0cfd954e82a47d405aece45fe1ad693b4458db278961a92eff27"],
	"assets/pokemon/anim/ivysaur": [38, "bb392748688efd296e9513c74e7a2c9563ec3a040d6bc7524ac9d0a26a438fba"],
	"assets/pokemon/anim/jigglypuff": [52, "a6636f1d8ce5d624508b50553d5d3e32c48ab6fe079e24b6f2ea8dc430d33cdc"],
	"assets/pokemon/anim/jolteon": [52, "068779524c9d71e20b65d260a0e0a51dd31b323c4e62db130a6e136d6af9c5bd"],
	"assets/pokemon/anim/kadabra": [54, "0fa7363fe60a89c51f67d55270db5d6d099f8ea2fb6f0f45220247846d2d59ca"],
	"assets/pokemon/anim/kakuna": [58, "7cbe0b7bdaf9dca46b92d7e3afd9482f4f684117a00e88f5c2a945ceaabf49e8"],
	"assets/pokemon/anim/kingdra": [52, "b73d317f402c760e4a493112f5b104dceacd20d22f7ab17128eeb87c009cbb05"],
	"assets/pokemon/anim/kubfu": [46, "48aded9b94045fe838e4f4fd2c2a3324689f7369119f447c0fc7a0461aad4ee2"],
	"assets/pokemon/anim/lairon": [48, "590c7c27c9cb8929c763a8df57957c8627c805fc824517e670cc8863995c5619"],
	"assets/pokemon/anim/lampent": [64, "2f958ea24f60eec4915f8da57c3c219dc009f5dbf7291205a106583ddfa4c019"],
	"assets/pokemon/anim/larvitar": [50, "ff1a339b92292aa93c14ff298e05aca1918539c8f474b62d9a9486d9ae2691d7"],
	"assets/pokemon/anim/leafeon": [54, "415ad1813963654bb90c4231afeb943f123b91f0f543ce036f18e09fbf61e658"],
	"assets/pokemon/anim/leavanny": [48, "96e22b7432eef83c1c21a6b5f2981dd7f3c21ffac9d08989a741d096dcbe9df1"],
	"assets/pokemon/anim/litten": [62, "9456c45d50eb3e9bca9b37f636e738709b85cb999484b0fc41218c43697b309f"],
	"assets/pokemon/anim/litwick": [38, "ef77659ddd0f77e0fe833fc4e0d7a7d7f665a2e01d73e371281525e090a8c3d6"],
	"assets/pokemon/anim/loudred": [64, "67a0d7e308fb00001d84a227aafaabfabdd592cab199004f8f2d8943246fe918"],
	"assets/pokemon/anim/lycanroc_day": [48, "2d062c4a87d4622861d8763f5a2037a6de14f5c49800a775f5f1dfb395b44421"],
	"assets/pokemon/anim/machamp": [56, "5bd75640ca24b61fa210278e4eeb31ad38991c50916817d17ca422056111668a"],
	"assets/pokemon/anim/machoke": [50, "c9300726a1c892858a6d7ac69cc52d1432f2dd923439be77a0feacc1e3b10da9"],
	"assets/pokemon/anim/machop": [48, "9da9e9825ae46ddfe861be27f14dda8cddaf660ec4c18979f573331e4e3f5257"],
	"assets/pokemon/anim/magby": [48, "c3aabd7c6d5094d11efd1c395e1773a24d5ae8759178a50f1829f85d4dfc958f"],
	"assets/pokemon/anim/magikarp": [64, "3bc43dd9e5f4945ee875cf1523143f02d79e79c9e263be3873b65c58934e4d67"],
	"assets/pokemon/anim/magmar": [52, "33631a8c8457c270378013ec82109b329724caf1e486ce8ef55ef5837154766a"],
	"assets/pokemon/anim/magmortar": [54, "cec0cf87b83d134270b22afeb23b1a7c7eb2db8acb7d2cd29b3188907444d156"],
	"assets/pokemon/anim/magnemite": [48, "361acd4b259b107ff89882620f585c10513c0554bb04fc958aa0207ed783ef14"],
	"assets/pokemon/anim/magneton": [52, "7b34a7d71256b4669d5cc1beacc22f29a929844260ae977100c470ee5c07c8ac"],
	"assets/pokemon/anim/magnezone": [72, "9904d0469980388980ad110dc91952b68bc116b6fca2a05695660c8bb7e1ceb8"],
	"assets/pokemon/anim/mamoswine": [64, "2c3c3f41c6087e2b1c01ce27d93aa19ad874a1fdcff41aaa42d8a253eb3ead43"],
	"assets/pokemon/anim/mareep": [46, "da5312d019c2460f7e51cb606446f8acfd593736f223ac72a884857372d9068a"],
	"assets/pokemon/anim/marill": [56, "d126c5a5177a7594d866121e15dcb8a5d08b3f2ac6444fb5c3a62e7ccad70d89"],
	"assets/pokemon/anim/mega_alakazam": [60, "8cca19dc10b7142dac1a7e135e56201af6fd494cef7e06725c0a002aa65267eb"],
	"assets/pokemon/anim/mega_charizard_x": [58, "d18384bfea1dd13fc83ae63a5d0a3c6a8c6c2d71a8b9d9d2dc9421463811a517"],
	"assets/pokemon/anim/mega_charizard_y": [76, "198f3780e5e4969be27a4ebefacb1088d7a61bc24c2011d924c197f6a47f3d8c"],
	"assets/pokemon/anim/mega_gengar": [48, "e15684e60f5892d57eba54503c487327e7f59e15034a669fdd12ef50096c8e63"],
	"assets/pokemon/anim/mega_tyranitar": [56, "78f1ff63789d742e56053c7d70d93938cb7d14d85de3fb6474358b552c269fb3"],
	"assets/pokemon/anim/melmetal": [62, "4c0eae6a298f3d7509d81b623008f4d568cc61113a937e53b1d359c5d9e2f93f"],
	"assets/pokemon/anim/meowscarada": [46, "0c4819d5055a253b838313082e9af4b3b209413d33f7862ffe28a5774899bc46"],
	"assets/pokemon/anim/metagross": [68, "5a185c314332f8765c8f26836559239a8289dc34589a6d001d1bc1868c5a7a3f"],
	"assets/pokemon/anim/metang": [68, "649266658ca0acbcff40aa2d3ca790f4f75f469848bc095a8ed60684b92b83a4"],
	"assets/pokemon/anim/metapod": [66, "24ded4505c72f06140205d033276a406455c45440ed516b8d19ad000780f7817"],
	"assets/pokemon/anim/mimikyu": [56, "3e4dd26f2b56e590f9dae0ec665bdfb0e9df0bba20005b78d7d5297b6a575b44"],
	"assets/pokemon/anim/omanyte": [62, "c02c179cb19ac1da0581ed23c39e8ec80a94b58a29488b9be6d0ff100902c3e7"],
	"assets/pokemon/anim/omastar": [62, "2d0789c94a54b75617b1194b62a075e50ca2cc6358bb80e9a5e0c38b5e37d316"],
	"assets/pokemon/anim/pawmi": [60, "0d6f2f266cc1d54c5ae104ba5d1a6903c2055af813309402a5e20143c8e33446"],
	"assets/pokemon/anim/pawmo": [54, "1fd4625f83ae19832c9c3c687dfab10b9c10c199db93b8d69c0734bf81834e32"],
	"assets/pokemon/anim/pawmot": [54, "8f9a9263af3b0c8e42097ffd51acef48eeefcf8ecea28d4415ed90e240ebb48a"],
	"assets/pokemon/anim/phanpy": [54, "347955f1059abe5c7a042111fccf1a517c292f51b84cdc093db280a790e4b916"],
	"assets/pokemon/anim/pichu": [62, "989e920c9477f19160568644fddf25eb84205a29bc34193182c1f68a68305f3a"],
	"assets/pokemon/anim/pikachu": [54, "ddbca97394a2843c853db68de6f02813bb436401d6f424a52231f42eeb0c1e18"],
	"assets/pokemon/anim/piloswine": [58, "f5a476fa0f59bec6f7810665b371e80baba5a3c4a710d7168cda9766cc508c32"],
	"assets/pokemon/anim/pupitar": [54, "575b56d16320b6fa70c812620b3e1b57bc58e1f3ee79a859bf5614c7694dccc1"],
	"assets/pokemon/anim/quaquaval": [62, "37432290223cd7a9b081d91c6bba36cccbf0749bf24f7ee0dc27bc2903aae528"],
	"assets/pokemon/anim/quaxly": [48, "0c8a4a4f13411a671850ba041ad3bc67233f6d8fb20e1b6b438bea47e77f4031"],
	"assets/pokemon/anim/quaxwell": [58, "f32a7d879ac0e562d7f619c34af45758b9424dc58dfa4ffd5febd7ff8511bd89"],
	"assets/pokemon/anim/raichu": [54, "8aa5bc4a41ecbb6bba87740f9e8dfd8433158afc7be0e62c5d4ff78d715decda"],
	"assets/pokemon/anim/reuniclus": [60, "ab724e726a9131140d138479814ed0fa2f684f7b855f101f22e1cc6b443981c4"],
	"assets/pokemon/anim/rillaboom": [56, "7432ab3b41af4b7587fd69a5d7d2bdf12eb73ab134fccdf08c731a7c92d898d2"],
	"assets/pokemon/anim/rockruff": [74, "de18a7cc28422a8330e862c9c32ee43ac08dda1989f48dc7c7c386e07333dc56"],
	"assets/pokemon/anim/roselia": [62, "7dd5c5f1b4eff5fb3c1a884650ba2bf573d9ab577697864c30cb458aa7f104bd"],
	"assets/pokemon/anim/roserade": [60, "4822ba2cc8a095ba657d5de37cbcfb31c11ee4d27fb7fdc8cf93ea3742437c8f"],
	"assets/pokemon/anim/sceptile": [52, "e91e10c9773c5078723afab224cbe51f8b7e1e74919ae5968140a19c9ca05f75"],
	"assets/pokemon/anim/scyther": [54, "61e6152047c15f49619af13f1eb843aef0fe1a1e31fb5f34b76b9167909a1584"],
	"assets/pokemon/anim/seadra": [52, "3fc56f4969edf2c7cb51a05165ea849e6f5e95442650aaad69b1fcde78ee8c63"],
	"assets/pokemon/anim/serperior": [56, "b3b34842f05d75c49283bef5e335c32cd81a3aaa7ab84137076bf1accedd0f5b"],
	"assets/pokemon/anim/servine": [48, "c569e97e9e7fde38d9d51ee19793de5004119cf70ba8a96086e4f49952e4131b"],
	"assets/pokemon/anim/seviper": [54, "32bbdea7926009daebc8baa876ba7738a8de638d37db9fe54e261612c3dd9568"],
	"assets/pokemon/anim/sewaddle": [54, "8c49f79789700780dbf15e38b3d4fb8e467dca72e12a806b81850c45accb8ab5"],
	"assets/pokemon/anim/skeledirge": [52, "074367852aa5c40d5c7db3fc1c0339f21bbe8779dad42128bc0d7cb133cc2926"],
	"assets/pokemon/anim/snivy": [50, "63897dbf86bd474dbd8fcf938005eddc973028bf382749b52e5387de62a5012f"],
	"assets/pokemon/anim/solosis": [58, "9a50d948b949cb19f143c5106e62373447306cbb5ff41f5898c7236386e3524a"],
	"assets/pokemon/anim/spearow": [66, "cf102d921f52f5e869c0e4ed8d33146e3b612a59f8b4c99e4fc327896a9a1c77"],
	"assets/pokemon/anim/spinarak": [58, "8d87f79932799b92f35d52e95662dae8bb931bb73ef74ca280e0bf9780b81a59"],
	"assets/pokemon/anim/sprigatito": [54, "d5a563bde8ab32988e01154bcc9fa6135e19fd2765860b02e7700f2b70eae52a"],
	"assets/pokemon/anim/squirtle": [48, "da27912c067e6faeb807bedd74fc454d949d4d5c6e66d39e23c912b500f12278"],
	"assets/pokemon/anim/steenee": [54, "7f4055e9226f4019467406f84e46a6ac433101c54f2330368e67ee212109a66a"],
	"assets/pokemon/anim/swadloon": [48, "eca58e9b23d08981410b8cecbdd642d98131ec9c1842518ea7621da13becbf54"],
	"assets/pokemon/anim/swellow": [60, "5a9022c8edcd3aa77498cba3b75af34b976b37638001d295c425e8086cb0f25b"],
	"assets/pokemon/anim/swinub": [54, "167429890b39c1158e24dc1ae2bc87471cbe33903ec5c92339cd6a35460fa9ae"],
	"assets/pokemon/anim/sylveon": [50, "d00e81ff254550b5b6e1327482a9554d11de0904932a13bdb527e40a75d00ba9"],
	"assets/pokemon/anim/taillow": [62, "3cc06b910371a1f4a9a32bb930f5fbe62e35617b18244776ae69d7659e366e01"],
	"assets/pokemon/anim/thwackey": [58, "99cc3e6e2c68cc4a4fed440628450e62ed27909ee010318670f6cbcbae855ff5"],
	"assets/pokemon/anim/timburr": [48, "ba0703f30450c59de69967f929635f2f2193dbae6b6f0a3b32794d1ca46efab8"],
	"assets/pokemon/anim/togekiss": [74, "c54e5701802d528c8a9dc0cbc925897fceab8ac8c2b1279335b4de41dbf3e607"],
	"assets/pokemon/anim/togepi": [54, "051604b3fcc221dd0b19dfb23cb4b92c6268ccca0c0afa2b8b5657ff3694abfe"],
	"assets/pokemon/anim/togetic": [56, "08f10fff44fe6ab8a99f991d0637a89a9ce5768822aaf4d192e2de0144b9487c"],
	"assets/pokemon/anim/torracat": [60, "81eee217b9f596037be7210eb73a961628ce1e697ecae341cf375fc22f509210"],
	"assets/pokemon/anim/trapinch": [52, "103aa4827461b50559ad5aca8dece336c8df8175c01c4224e39cc08d83dfa623"],
	"assets/pokemon/anim/treecko": [32, "1e485254568e588744e19458a2f4b983723468bf5dd8e33981fb3f13fc9415c3"],
	"assets/pokemon/anim/tsareena": [56, "be8b0354e1473818beeb07960ed226083c5f7108425a316919d7df2e2306e6e6"],
	"assets/pokemon/anim/tyranitar": [56, "e751de51d6c9d895614fb211184265a85e8c1103fcc84f571e2729cff612b2e7"],
	"assets/pokemon/anim/tyrogue": [48, "53c4e4ff47657230f39d015830d566dcc18db65e7e2f3f16c9e9efcfdf108ccf"],
	"assets/pokemon/anim/umbreon": [46, "28ab518ef6fe1792e84c3d7b9e7fb0ba7991f6b20eaf6c1ec29ad5a880e3fa0e"],
	"assets/pokemon/anim/vaporeon": [54, "61fda9fd4c8e3038940a95a577dba656471dcbdea5ff006139e499d6dd9d1e11"],
	"assets/pokemon/anim/venusaur": [42, "c983dfae8cf012a31b7118a2139dfbe1041ec9e775d8d2c1ad9c85b32f7944c3"],
	"assets/pokemon/anim/vibrava": [56, "785e7ec25f320f630b35dde78368f9031ca1fd80ef445aaa4a97bee0cc67b790"],
	"assets/pokemon/anim/wartortle": [60, "dc300f1cdaef612df2ad5a6ba7b63c19b2e5b62e0aff28bab393c0316d9dd3b8"],
	"assets/pokemon/anim/weedle": [50, "5d68898753e09fe8d614ab4ef73f51b1bd5150b7787e090c1b619fda75c588e3"],
	"assets/pokemon/anim/whismur": [68, "1537a7c947e46f088627a1ab12246048a500af9a77be3973695c7da0f9678b1f"],
	"assets/pokemon/anim/wigglytuff": [54, "4394595240ec2fd992ba5168efb17d31f92400677a97a7c74b89295abc086c78"],
	"assets/pokemon/anim/zangoose": [62, "c7287accc7af7d419164795654cfb725f0877c09b3d4f2fe74867374c9677a6b"],
	"assets/pokemon/anim/zubat": [68, "94df960bfe549d4b6781ac251f5093b653ca47c90c6853c28125b26e3367f48c"],
	"assets/pokemon/anim8/abra": [248, "910a06b57299e3d3fbeb3490f93fa371a098c54cfb4e9d0d8e6a4d8b4ea41b0a"],
	"assets/pokemon/anim8/absol": [224, "caabf502d78f888f06df6a96038f42e4af5fbfd02328ef38efc05133a4b8e2d9"],
	"assets/pokemon/anim8/aerodactyl": [240, "3412da93d68201d55f99c2f4c9a2872448c1f0b390d79d630014be81f3620d4a"],
	"assets/pokemon/anim8/aggron": [288, "ef7104d2b647d7f3040080a70256c5d4ab88f032ca9a32de74ad53b51f67209e"],
	"assets/pokemon/anim8/alakazam": [208, "e809e2692040ed213c2ab3aa8ff58c481085da1f1f3cc7d1ce622718652a9f52"],
	"assets/pokemon/anim8/ampharos": [208, "5b6edf5298257df9d15239351de3d37017b8d9236b29c6af8d846a0158011de0"],
	"assets/pokemon/anim8/ariados": [240, "4db1ba7b8f0c41a25d373a9aa1e5b2acefae8426ef4c17a0aa553504f4506eb4"],
	"assets/pokemon/anim8/aron": [192, "78ff3c6e9c9eb0fe67e721e85df68ecffe0aefdf9e78de220dbd14701934c636"],
	"assets/pokemon/anim8/azumarill": [248, "5f53c72064172d7a8647b4e7e08fa10880ce01e81c6fbca67a8dbc52da3f4ccc"],
	"assets/pokemon/anim8/azurill": [208, "2f59b1def43137bed232800583212f70136dfd0de579e96930177858da030238"],
	"assets/pokemon/anim8/beedrill": [288, "4bf8f28e4a0bf8b54e025589aae0b5ef85fe8f4bd0da1dbfdc38d518d399a23b"],
	"assets/pokemon/anim8/beldum": [280, "cd323db40bdb5e0bddc02519b6db4c7e1a5c817bc02a57aadbaedc51df34414f"],
	"assets/pokemon/anim8/blastoise": [216, "a45d3b55a683711a46986db27790186906e043f5bbb3fbc6b777794d34e2b2a9"],
	"assets/pokemon/anim8/bounsweet": [224, "fab28ea68e15918e29583e5cbc0cd1dee8234c4373a49f2d8ee4567efdd1fed4"],
	"assets/pokemon/anim8/bruxish": [280, "6cc58245b684a64247c417825aa8b15bdfde49cc7b3fbe2803d944f35939a496"],
	"assets/pokemon/anim8/budew": [232, "fae9e53c8ba53b57185f1b3117977534dade3eab9a06394555ef6c0b336967d2"],
	"assets/pokemon/anim8/bulbasaur": [184, "3d958e6f58727ff049316c73f638194b4d6e9415f333ed53ba288bf349ee521c"],
	"assets/pokemon/anim8/butterfree": [336, "7f9ccb5237cf54f47adae121fd562edab46532f8f2071f9831ccc2432e883ed0"],
	"assets/pokemon/anim8/carnivine": [280, "57807079a35f3a3a0f613958125897dc2a7c2b5695c86d5275972012cf56df7f"],
	"assets/pokemon/anim8/caterpie": [176, "2cc33671d1b32c901c5abdf52c9c337f09d4e97814dc1228371b46375b9e2078"],
	"assets/pokemon/anim8/chandelure": [256, "2d70c132b233a7c6270395b457ed1a2f4b1353117060aa7619b1e7798da67f8d"],
	"assets/pokemon/anim8/charizard": [224, "736eb7d235e609457b68654a9a34570be6c41018c9128899aa60a197668ef91c"],
	"assets/pokemon/anim8/charmander": [192, "88f9660a54167139bf339c99c5f33de4f9bbbc884bf4ba8f1e1272e0fa743ce6"],
	"assets/pokemon/anim8/charmeleon": [208, "8c82efa19c47f7923e659222ab0e49707cd5730458474a9b8397f3b51bf26156"],
	"assets/pokemon/anim8/conkeldurr": [232, "1f41adb8ccb32d61a37191dff08c7c98204f7755f38bf52250dfda40b00d2f40"],
	"assets/pokemon/anim8/crobat": [256, "7166272b474236182f8fe9f2c54c65d2939fa4b958006ad700b665821bd626b7"],
	"assets/pokemon/anim8/crocalor": [208, "b0834c34a5602ffe38e91b32bf2f96da6bdce06c69768036fda29e76e40a94dc"],
	"assets/pokemon/anim8/darmanitan": [240, "79cc51b7c28e3993ae483202da1c2d19462484c36c3587713414461ad697127a"],
	"assets/pokemon/anim8/darumaka": [224, "d0564a7db3c3fc4b228e8c180c0452f5c876cecc3960e450fbc942eb5da20dbd"],
	"assets/pokemon/anim8/donphan": [160, "8fb0dab80cc976d6ac0eced96dd6a058eac77902971b57a0af1a9dc1447b4dcb"],
	"assets/pokemon/anim8/duosion": [272, "fe0a529a4ddf93a852549a8a71f9b675e5ebf0b739a99aff17844bca60d0cda9"],
	"assets/pokemon/anim8/dusclops": [200, "87f32efa64973c4fc86fc3ad68a5a7269f259fbc52b1da2a167342629a489c78"],
	"assets/pokemon/anim8/dusknoir": [192, "3462887de2c78f5721bcc03884c1c55ef71dba937533dcf67d3e69d184326989"],
	"assets/pokemon/anim8/duskull": [272, "6542053bfae13ca134f025a8c8b79612d8dd1f690e48f1f0ba2476f927d66c77"],
	"assets/pokemon/anim8/eevee": [216, "bd45efc9d22f8ef743c5b99f10ae048b1e9515f515b02c41ad5de2c6ff119b03"],
	"assets/pokemon/anim8/electabuzz": [224, "0ca8c378dcd55d6311c4cc50e5eece167ed5231f0b321d489b6b00648a2d9b5d"],
	"assets/pokemon/anim8/electivire": [208, "26a5abb887eebf4b2021a2ed0ceb13ccf8dcd6c8c05801288bd2a4020e19cc95"],
	"assets/pokemon/anim8/elekid": [248, "af2e35244715b7625dc91dadfc3d8fbdfce50e823d85addc07d6ba3baadcdf66"],
	"assets/pokemon/anim8/espeon": [208, "61bb30e58d5f1ba443e56f8d59e6e350c7b8dce503920bba3fb1ab8fb2e5216c"],
	"assets/pokemon/anim8/exploud": [224, "9309efa211a89cc3e6d9425e3b722d35216f7587c1d0401311b9eb41ac52519c"],
	"assets/pokemon/anim8/farfetch_d": [216, "caf8554cf0ce595e2eb2376d9a6e0791f35e6d1a0c920c4bf5355bd62b3e8083"],
	"assets/pokemon/anim8/fearow": [288, "8729ab4b2faddbd3dee63566d6657e7bca8dee3c8028c713cafc3dfc6d8bf6c4"],
	"assets/pokemon/anim8/flaffy": [208, "587d87f4c2e31b9cc45bd7a758bda8f949bcf190f763bb3467eeb94e3831db5e"],
	"assets/pokemon/anim8/flareon": [200, "2fe62def4d7ac087bebd47c2bf5be59792f4d81fe44f04171fb07537c3e15288"],
	"assets/pokemon/anim8/floragato": [200, "8fc1e3f2a803a567f96f1d34b2a726f02fde800cc9df00451fd7b4b5876798ef"],
	"assets/pokemon/anim8/flygon": [192, "bdfc4e7a0b9c30b98c74d4a62e40b26a490b7253a496f2d89650e528939d9e25"],
	"assets/pokemon/anim8/fuecoco": [280, "324eaedba66ed2faa0be1376c9c9706782a14f2e797933e63f06615c088e036f"],
	"assets/pokemon/anim8/gabite": [280, "3910db26086bbe820d803e588619f3fdc79158432d79d3674dbe2b0cf31538ee"],
	"assets/pokemon/anim8/garchomp": [272, "785bdae8eac390b513f685229bc1ccf5e0828e253c0b7548cfdfabb986f516a4"],
	"assets/pokemon/anim8/gastly": [280, "fd4b8db1fe633bce2ee3766b755b6bc05427e9a53e25fdbba9fa32383dca6b17"],
	"assets/pokemon/anim8/gengar": [192, "8d4987d22aabb1294b15755b19399e2fcbb9c81e8fef2ba4ac74c7c4038b0019"],
	"assets/pokemon/anim8/geodude": [216, "2053a578c28798409c52676f47404ade956b85fb0bc22ef6e2bfcabbb430e30a"],
	"assets/pokemon/anim8/gible": [280, "8d2c8876a775adef80d1c79b4913ebc2d27b7627484367ef72a896343d6ef3d5"],
	"assets/pokemon/anim8/glaceon": [152, "ea80bfbb83def601f7edb4fa5f9584b6c4f3fdf8017bfba4fd39e0441ce5f48e"],
	"assets/pokemon/anim8/golbat": [232, "2ec63abcd9f6592e2df4eb5e921fc03217501dd5d17fed07518b241449dfc6c7"],
	"assets/pokemon/anim8/golem": [256, "5671b2efc88406ac9eed9f7eb45def21d00b5ec0c13bf553032e309209d740a2"],
	"assets/pokemon/anim8/graveler": [224, "4e11ac256629a224930c6ccd39cdcca7e22467940a6ffb5aa914cc0c42ae1e70"],
	"assets/pokemon/anim8/grookey": [216, "552b5a74a58dfc430357c34146002248dc6d00df97c16f08176fc24f19443c0e"],
	"assets/pokemon/anim8/grovyle": [200, "fed16e42eacbf753c211b8ec6f536627e263d91f77aed83ba99863d753f7f4ac"],
	"assets/pokemon/anim8/gurdurr": [192, "6f015eece4f81ddada8bbca0c6168040940aacac56426b0b2ed244f2dd9006f1"],
	"assets/pokemon/anim8/gyarados": [208, "e299717a9a987a1fbb4566edbb86eebf8550c24cd5aa6c1fb7e4f9cb294609b5"],
	"assets/pokemon/anim8/haunter": [256, "4c170ad1ff3605c113299b231a2a7b38303eb44d2b9445244c70044324eac4a7"],
	"assets/pokemon/anim8/heracross": [248, "d7ab4fd4a614cbc0b19800f104b7981adfac81fd0562871c512bf07e74def842"],
	"assets/pokemon/anim8/horsea": [200, "9b014e455afb419a381d3bd6376885141b6afe0233e284bd063ee7781a3f38d2"],
	"assets/pokemon/anim8/igglybuff": [184, "4b026fd15a887fe55a3a2bb0437f9533b8d170202adb45a6c2211633c256ace7"],
	"assets/pokemon/anim8/incineroar": [248, "082bd1335ad5888a243d33aea02233da82698ff7735ed136e18c54158021a1c9"],
	"assets/pokemon/anim8/ivysaur": [152, "d71216a5c50cbe2e9cf9b8a55ef1d54a8b2b62c814b298ff0df41f812b3a440e"],
	"assets/pokemon/anim8/jigglypuff": [208, "4f34c883796aca693aec869cf79cd860a0bd0ecf6be634e20fb539ef2f772c9f"],
	"assets/pokemon/anim8/jolteon": [208, "f49103ddd6cbd6fb42268eb7b89dbb2feb154d90d9a6c4440163129e950fd9f1"],
	"assets/pokemon/anim8/kadabra": [216, "7ebb4aafd172c83832971a935a0633ec2df94e2897a4cfddf6a5ed6df0af2cd5"],
	"assets/pokemon/anim8/kakuna": [232, "5a7f049abec59e4c6d432a9f43a6b81f483348e0766bdc2282684db12e4d6e2a"],
	"assets/pokemon/anim8/kingdra": [208, "979ee9345216b980c6c881e897310e1768203f71ce177b951bef1a01ef3327d5"],
	"assets/pokemon/anim8/kubfu": [184, "f6357c3f17d6299b93874459e1ec0ec82d6309ad772fd0f2c977ba9876326da6"],
	"assets/pokemon/anim8/lairon": [192, "a50f74a976a1f524ebdd61be603e8b82e4c4d9d8c0edbc61f3d07675d0fb75b5"],
	"assets/pokemon/anim8/lampent": [256, "e841feefbfbb568da4734204116369bbb38b81693c6ab8c23a6492fb364f6eae"],
	"assets/pokemon/anim8/larvitar": [200, "a53036f96a8a40eadafc1e4f06938f705e394b44df5ddfcb4aee08c33c40e3fc"],
	"assets/pokemon/anim8/leafeon": [216, "084b71f93a542816bd30694dad34c0b97daee1d0d0cc8755fb6c1f5e5bcccfbc"],
	"assets/pokemon/anim8/leavanny": [192, "2a06d90d4ecdc2a7137997676d34748b674c0e57d0cf793a9bd23d330b7ac0ac"],
	"assets/pokemon/anim8/litten": [248, "eb5552b3351ae35521ece8de25748b8111eac37d3410b08f15180dbb84d21509"],
	"assets/pokemon/anim8/litwick": [152, "45adeaaa774ac033d44952f4c34faaf401e5c13a8bd70b24faec68560a491988"],
	"assets/pokemon/anim8/loudred": [256, "fa5bef80c7ea4292358ab1c201709dc78192b80a469eb18cb0d447080ab08281"],
	"assets/pokemon/anim8/lycanroc_day": [192, "ead3431b996688b3ffd16ee859d2c20000a5146076c0c36177504b292cdf96e7"],
	"assets/pokemon/anim8/machamp": [224, "b3130e6cd026d1820d02bc27e0f013b61400022dac88cd5fc388806b0cbef9e7"],
	"assets/pokemon/anim8/machoke": [200, "d3ddc1ba28d21700454427b4f0892ba6eda08c24ad75a779d5f5ac2c2c6f54d0"],
	"assets/pokemon/anim8/machop": [192, "97e3216aa232c051a7a226e376fb46d0e8c681578470b23f041e840cf5b99909"],
	"assets/pokemon/anim8/magby": [192, "6fcf48fb52f531c6464dc897b0cc7d8d574623c46b9bc7390662858b958f06fc"],
	"assets/pokemon/anim8/magikarp": [256, "621205b6ff02c69ea55eba7a9d3ed1713c7455f4d6838bd0ee9340572206afb8"],
	"assets/pokemon/anim8/magmar": [208, "8967c29a2b75bb722693b959f85738b91b37a4d8cf94dedd0bf02ef4d340f351"],
	"assets/pokemon/anim8/magmortar": [216, "d4fe1c48fbd2ca6639bc87535b143630f6829bf59d7bd6cb38b4182f1db7f7b4"],
	"assets/pokemon/anim8/magnemite": [192, "6882457aecdab628017f001d9b83c79fa3d133ccacf51428aa05f7615ac718d4"],
	"assets/pokemon/anim8/magneton": [208, "1f1ff4b5132ef872311e30e0337ca4575c6a57e2bc17bb9d60e29abd3a3873a9"],
	"assets/pokemon/anim8/magnezone": [288, "0ec4483d4a93c73819ba3cd772b99036837069834361ea4dec088c340009135c"],
	"assets/pokemon/anim8/mamoswine": [256, "e89d728508aa15f4134ef9668b17325318490b32e305da10074d5cde1a618344"],
	"assets/pokemon/anim8/mareep": [184, "9f0ec532440f222ee95e1b7774b41d2e5c5ef341f27ef1b5ebd2366c54d0f6d2"],
	"assets/pokemon/anim8/marill": [224, "00e173c5167b00282b85fd03328817a2a5169c6d96cdd6201eeb41ba8abdbbfe"],
	"assets/pokemon/anim8/mega_alakazam": [240, "203b3f68197aa7e4bd6f0dda4083fd14cbae78771fc9882125304dcbaa05b330"],
	"assets/pokemon/anim8/mega_charizard_x": [232, "a18d530c2414407a86615c92ae54937d5b5115e6126d3b174c56d6b764db991f"],
	"assets/pokemon/anim8/mega_charizard_y": [304, "c1ecfd4a350b07561824c2b90d358c1985d1dbba01f26a4ad58f853ca26020f4"],
	"assets/pokemon/anim8/mega_gengar": [192, "17c6955df07ecb201111a8a78944289a01e4aca61841cee0dad41080f97ab535"],
	"assets/pokemon/anim8/mega_tyranitar": [224, "fbcdb8f6672c16c90e3aff74035336848117e7a4e93af005680933416d6d8d1c"],
	"assets/pokemon/anim8/melmetal": [248, "0547de64907e7f8176e41130898884079397903db79e876f530c28f1a3dab4d1"],
	"assets/pokemon/anim8/meowscarada": [184, "97278234ffbe3394cd1879b542750aa9998273d67023dafd05533635a42cd335"],
	"assets/pokemon/anim8/metagross": [272, "b7fbd90eb69a88067bc746e9a6f25ed5364dfde6a2f526bbb5c54c4e49c5115b"],
	"assets/pokemon/anim8/metang": [272, "ba98c79ef099fb6558cb29afcda8d44ac9082d482b2dedf0cc0b965caa6e313d"],
	"assets/pokemon/anim8/metapod": [264, "637858cfead13281b437af9edc8171437bfb3d6a7cc7c4b4fb522c024f0805e3"],
	"assets/pokemon/anim8/mimikyu": [224, "aac6cd231aa3bbac331f04d2a1b4338d21ff3ed0223227bda2e584a35a52a1c7"],
	"assets/pokemon/anim8/omanyte": [248, "6a6a704efe263372285bc14679609c73b445ba64e1974fb5edd42de590e333c8"],
	"assets/pokemon/anim8/omastar": [248, "51dfb1609f557250fc84e0c1c5e12b9110e7f1785c0aa6744b37c13edd90a61e"],
	"assets/pokemon/anim8/pawmi": [240, "06a78ac501924c63dd674e86e6b278780f2e981aed90ad657d89a13cd9990337"],
	"assets/pokemon/anim8/pawmo": [216, "e50d2c2af40d86fb382645fec2b81e73afd135bf84b12e1ba837dca4ac4bfef6"],
	"assets/pokemon/anim8/pawmot": [216, "a68c68ec1835b9128a33134584a234a277bbb412fa93fa7c3cabd23375548e2c"],
	"assets/pokemon/anim8/phanpy": [216, "e7827955901ab6f449fad66a01bf3186453f7a63991db63ed23ffcd75d1d7abd"],
	"assets/pokemon/anim8/pichu": [248, "c0adba2e3adf3f5d75d911de0fc6a75e6decd864fce39bb3bed4277aff14034c"],
	"assets/pokemon/anim8/pikachu": [216, "60fc0f9ee80cb33d6082df05415884f3e4ca2afba7533e14f388b5b8a5c4d04f"],
	"assets/pokemon/anim8/piloswine": [232, "555d28e8aa7406a91c515f1a8f05b7a14faab33aa4252084605934303c2add19"],
	"assets/pokemon/anim8/pupitar": [216, "4dd3bc7236f38e7ce8a7aec99465e92803223c865af9715524b64ba12912a90f"],
	"assets/pokemon/anim8/quaquaval": [248, "6314ff833ea459ce707e0bcce0337c2e5b62f491545852c2c05e62a2d43095ea"],
	"assets/pokemon/anim8/quaxly": [192, "5b9c42c4d607073ef32225972d963a9acc743714b23c6d1804febf55df381cc0"],
	"assets/pokemon/anim8/quaxwell": [232, "e43f8b2bfcbb82178b21c52f0ef73e02ded378db9d8e169154dda9c9c9b2451b"],
	"assets/pokemon/anim8/raichu": [216, "6464c3067ebf013abc9803e34971f0cb6ff107793d0a50e1273c88b978bfd7dc"],
	"assets/pokemon/anim8/reuniclus": [240, "f6103114a854a5c1cf95d130923cf314c37cb23dab520f1177df19e07c0d6745"],
	"assets/pokemon/anim8/rillaboom": [224, "632d0e65ba0c886436744916a7c62960295f0492a4745a5240d8400ca6049b45"],
	"assets/pokemon/anim8/rockruff": [296, "4bf9ee5f97173d1e60b3e0c8301c18f0b9e5f66b5bcadee1de532394419de2ef"],
	"assets/pokemon/anim8/roselia": [248, "572e03fd9a945e2caa4b7ac5495d7eeb825f63cdda1ef187c892f1b74e0be1f6"],
	"assets/pokemon/anim8/roserade": [240, "519e6ed93081e583c2b351ffed71e4f70a73c79aaec425236629e661b8d72f60"],
	"assets/pokemon/anim8/sceptile": [208, "b2caaf074e8956ba7785010d848d34a0f8b498141bb74293a042f34f20fdaa37"],
	"assets/pokemon/anim8/scyther": [216, "6399473743e787cccc5cc0f55847f9b9278273806375552b9344a9f2c4ce48b8"],
	"assets/pokemon/anim8/seadra": [208, "44ab9da726f8df2f5c358bc48843fe18b0ab48edc0c45e548eef6c0f43ae6f6e"],
	"assets/pokemon/anim8/serperior": [224, "c72053b461c00e9776c10d0a342e8cc28f2cd04ad8a84e987e3471add9e1a466"],
	"assets/pokemon/anim8/servine": [192, "2927aae10b7db5384d229f1dbd5a773bd427ea4b3a22554ae61ab18659cc6518"],
	"assets/pokemon/anim8/seviper": [216, "5a0daa7914ecf948f4263f31f97938a47b5641087530ca5506192710a6eff1f0"],
	"assets/pokemon/anim8/sewaddle": [216, "3b41cc8160fb2948754a370d04e28f553829d49d5b15795f7703e00d83a6a5c8"],
	"assets/pokemon/anim8/skeledirge": [208, "0d97c1bda4af4cc4d3e975fbb056f66e0e83a5aed1b4a151b1772da4f544f4c2"],
	"assets/pokemon/anim8/snivy": [200, "683bfa9fe85973ac330681f78d9f4ef87771254acf689423a4b6373d02b2cd32"],
	"assets/pokemon/anim8/solosis": [232, "6a8d695162c9753ff25227bd4321a892227fbfcf7152069cf5795351289bd095"],
	"assets/pokemon/anim8/spearow": [264, "afd3d0a6f3401a0abade1c0f73c0e641ff1c7ee70c9be5202a2e3a964771526c"],
	"assets/pokemon/anim8/spinarak": [232, "0e64fc2ab7e1a58ba7bb9ccda402c67f38d6f78b1ac82933ed369b81858665e4"],
	"assets/pokemon/anim8/sprigatito": [216, "4ebd00fa3b441e8be7b1c904d69adae54a80e8ef34c9a8a15bfc88fe99eaf384"],
	"assets/pokemon/anim8/squirtle": [192, "ac937da51d30a1f5332045f32a6f446bd247314098bd32f951786f4d68088c59"],
	"assets/pokemon/anim8/steenee": [216, "ab2cd728bc14725475ece924242420a3073f785bf23638445a5819100aff4610"],
	"assets/pokemon/anim8/swadloon": [192, "e0549d6165380d7deda38b1df4304a6be98145e3ceceb05b43a2f45da2020f0b"],
	"assets/pokemon/anim8/swellow": [240, "1473f6b2e62564a6c92adf664a2f44434c04700e9f9141a0416a29c0fcdccab6"],
	"assets/pokemon/anim8/swinub": [216, "078a8839b0a29b60c0587521de65477b8b5cc4eee32d885bcaa5af1b26d59877"],
	"assets/pokemon/anim8/sylveon": [200, "8f2eb734e4ffe844e19b3b57af35f3c29485067fdee60acc2bb24df1fb996953"],
	"assets/pokemon/anim8/taillow": [248, "051a46a1820daab5e01f2d0779673de47b16044296be1ec101940a10c60be35f"],
	"assets/pokemon/anim8/thwackey": [232, "bbf3a45ea6d3dac9576077dead2d44f9125fa54dacb61643a7f55b6f95493123"],
	"assets/pokemon/anim8/timburr": [192, "6e1311fefd3f89ff89a317f68247fdf7bdfaa0001e798c3e62cc47035eeb5ed0"],
	"assets/pokemon/anim8/togekiss": [296, "284a2e02b20e63bfd412c69e5ccb4446df07c8f1a1ab64119afe0a0ce65c254a"],
	"assets/pokemon/anim8/togepi": [216, "8b9d84e63772e7bc1dc1382167e5384c7970124fba81de383d7682f70e61762c"],
	"assets/pokemon/anim8/togetic": [224, "1e42198fb1b5a175358bd57996db49ffc2a3b101459f40afef088d26c80e3de1"],
	"assets/pokemon/anim8/torracat": [240, "6f66ddc02b6ad6eec79b9c9beb486ee99503c974558583ba6dfadba80f5bbfba"],
	"assets/pokemon/anim8/trapinch": [208, "407b3218a92722e71f8a5425702d66c6d8f61eec438fb4190acc6c8a691e8da2"],
	"assets/pokemon/anim8/treecko": [128, "374d11dfcbdc5f7da716ab3b470763acf1f03830b79505ba5b088f393a1f025e"],
	"assets/pokemon/anim8/tsareena": [224, "5d5f9a3ac171a65adece57da91461123e2df84d53fa73adb1262c8eb4852e6d1"],
	"assets/pokemon/anim8/tyranitar": [224, "b2c2822dbf9b99ea5c079bf6217f3c8a05b84f01046585421d83baef949f427a"],
	"assets/pokemon/anim8/tyrogue": [192, "b9a7b1e2b4842789a73162f50ffdded1bc199d35b045410fccfce53f87e720f7"],
	"assets/pokemon/anim8/umbreon": [184, "771238aa67a18db2c2cbf6700460a34f6720c430c0562fedd42604eb74521eb5"],
	"assets/pokemon/anim8/vaporeon": [216, "7aeebd7db8c958d92ade5c29a37c1133b46acd02526fbc513f8540bf0236700e"],
	"assets/pokemon/anim8/venusaur": [168, "ccc8cb59dcbf427fa7b58d716c041438624e104f28c3f736355329aecb39698a"],
	"assets/pokemon/anim8/vibrava": [224, "70be801b01ad803d9e0d0daf63a86145a5939d8607f05b75d898a244699cd989"],
	"assets/pokemon/anim8/wartortle": [240, "cd5dc0109d602270d9d25847886a8447ee0b98cefa3ef8ce4063691055c9c329"],
	"assets/pokemon/anim8/weedle": [200, "94545f03ea134bdf3d9a9c40634ab8f1caf24b80ce4c7c3123715fa1bf5662eb"],
	"assets/pokemon/anim8/whismur": [272, "63ede21b2139d74474e2895648d005fbcdea68ae7f9aba0e5801456ea8959462"],
	"assets/pokemon/anim8/wigglytuff": [216, "bb1a307c99dbb7b64529a59ab93b04e8e5c4b12104f5b1e00ab78f5ebd2ad7d7"],
	"assets/pokemon/anim8/zangoose": [248, "0d9178f74953468fb9abbf22e4f2fb052a1304c4cf5276b263ff085618651ef8"],
	"assets/pokemon/anim8/zubat": [272, "74d26c66065b39c0ae118a7acf5b5f290f95ed7f62224c9063c12c80f3f88b76"],
	"assets/portraits": [250, "19a4acce9caf10806361de590f4982815d5108e639130e4c8c8cb92863b6444c"],
	"assets/types": [32, "12105e0af0a54566fff2d5200c32b887deab16660e67d0e1021082080c3146ed"],
	"assets/ui": [4, "4391344d947f3bafdfa847432a25b99a5a5a03fa83885541595e33bc845be7c7"],
	"assets/ui/detail": [14, "14181de3c61b65691222c6af890f815dca74a20ff73748a712ff763eee47cc97"],
	"assets/weather": [13, "703abfdd32f287b9e872c5ea2ce0e3ed17228de7608bc345ee237c898948daab"],
}

var passed: int = 0
var failed: int = 0
var cfg: Dictionary = {}
var fixture_prefix: String = "user://test_s5_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
var cleanup_paths: Array[String] = []

func check(ok: bool,message: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		printerr("FAIL: "+message)

func _check_file_pins(pins: Dictionary) -> void:
	for path in pins:
		check(FileAccess.get_sha256("res://" + str(path)) == str(pins[path]), "file pin: " + str(path))

func _folder_digest(folder: String) -> Array:
	var names: Array[String] = []
	for file in DirAccess.get_files_at(folder):
		if file.ends_with(".png"):
			names.append(file)
	names.sort()
	var content: String = ""
	for file in names:
		content += "%s %s\n" % [file, FileAccess.get_sha256(folder + "/" + file)]
	return [names.size(), content.sha256_text()]

func _check_pins() -> void:
	check(PINS.size() == 804, "804 prescribed file pins")
	check(LEGACY_ANIM_METADATA_PINS.size() == 26, "26 legacy metadata pins")
	check(FOLDER_PINS.size() == 349, "349 PNG folder digests")
	_check_file_pins(PINS)
	_check_file_pins(LEGACY_ANIM_METADATA_PINS)
	for path in FOLDER_PINS:
		var expected: Array = FOLDER_PINS[path]
		var actual: Array = _folder_digest("res://" + str(path))
		check(int(actual[0]) == int(expected[0]) and str(actual[1]) == str(expected[1]), "folder digest: " + str(path))

func _compare_reference() -> void:
	var output: Array = []
	var code: int = OS.execute(OS.get_executable_path(), PackedStringArray([
		"--headless", "--path", ProjectSettings.globalize_path("res://"),
		"--script", ProjectSettings.globalize_path("res://tools/synergy_s5_reference.gd")
	]), output, true)
	var transcript: String = "\n".join(PackedStringArray(output))
	check(code == 0, "reference process exited 0")
	for marker in ["SCRIPT ERROR", "Parse Error", "ERROR:"]:
		check(not transcript.contains(marker), "reference has no " + marker)
	var lines: Array[String] = []
	for raw in transcript.split("\n"):
		var line: String = raw.trim_suffix("\r")
		if line.begins_with("S5_") or line.begins_with("REFERENCE "):
			lines.append(line)
	check(lines.size() == 41 and EXPECTED_GOLDENS.size() == 41, "exactly 41 reference lines including success marker")
	for i in range(mini(lines.size(), EXPECTED_GOLDENS.size())):
		check(lines[i] == EXPECTED_GOLDENS[i], "golden %d: expected %s; got %s" % [i + 1, EXPECTED_GOLDENS[i], lines[i]])
		print(lines[i])
	if code != 0 or lines.size() != 41:
		print(transcript)

func _settle(frames: int = 3) -> void:
	for i in range(frames):
		await process_frame

var data
var layout
var model_script

func _join(a: Array) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for x in a:
		parts.append("%d"%int(x) if x is int or x is float else str(x))
	return ",".join(parts) if not parts.is_empty() else "-"

func _rect(v: Array,w: int,h: int) -> String:
	var r: Rect2=layout.scaled(layout.to_rect(v),Vector2(w,h))
	return "%d,%d,%d,%d"%[roundi(r.position.x),roundi(r.position.y),roundi(r.size.x),roundi(r.size.y)]

func _implementation_goldens() -> void:
	var lines: Array[String]=[]
	lines.append("S5_CONFIG systems=%d memory_cost=%d hotkey=%s" % [cfg.order.size(),int(cfg.memory.cost),str(cfg.hotkey)])
	for type in cfg.order:
		var th: Array = []
		for threshold in data.thresholds(cfg,type):
			th.append(int(threshold))
		var sequence: Array = []
		for count in range(11):
			sequence.append(data.tier_for(th,count))
		lines.append("S5_TIERS %s thresholds=%s tiers=%s" % [str(type),_join(th),_join(sequence)])
	for seed_value in [1,42,2026]:
		var cells: Array = []
		var previous: int = -1
		for stage in range(1,7):
			var cell: int = data.spotlight_for(seed_value,stage,previous)
			check(cell >= 0 and cell < 24 and cell != previous,"spotlight moves")
			cells.append(cell)
			previous = cell
		lines.append("S5_SPOTLIGHT seed=%d cells=%s" % [seed_value,_join(cells)])
	var l: Dictionary = cfg.light
	lines.append("S5_LIGHT ap=%d atk_pct=%d pp=%d def_pct=%d safeguard=%d shield=%d heal=%s near_ap=%d near_shield=%s near_heal=%d" % [int(l.ap),int(l.atk_pct),int(l.pp_per_sec),int(l.def_pct),int(l.safeguard_ms),int(l.shield),_join(l.heal),int(l.near_ap),_join(l.near_shield),int(l.near_heal)])
	for ground_tier in range(1,5):
		for depth in [0,2,5]:
			var rows: int = 3 if ground_tier == 4 and depth == 5 else 0
			var bonus: Dictionary=data.ground_bonus(cfg,ground_tier,depth,rows)
			var defense: int=int(bonus.def)
			var attack: int=int(bonus.atk)
			var armor: int=int(bonus.armor)
			lines.append("S5_GROUND tier=%d depth=%d rows=%d def=%d atk=%d armor=%d" % [ground_tier,depth,rows,defense,attack,armor])
	lines.append("S5_FLORA hp=%d ap=%s mulch=%s bloom_shield=%d" % [int(cfg.flora.hp_per_growth),_join(cfg.flora.ap_per_growth),_join(cfg.flora.extra_mulch),int(cfg.flora.bloom_shield)])
	lines.append("S5_FAIRY shield=%s crit=%s luck=%d charms=%d" % [_join(cfg.fairy.shield),_join(cfg.fairy.crit),int(cfg.fairy.luck),int(cfg.fairy.charm_per_tier)])
	lines.append("S5_ARTIFICIAL item_pct=%s" % _join(cfg.artificial.item_pct))
	lines.append("S5_GOURMET hats=%s dishes=%s" % [_join(cfg.gourmet.hats),_join(cfg.gourmet.dishes)])
	for stellar in range(4):
		var boosted: Array = []
		for count2 in [0,2,3,5]:
			var value: int = data.boosted_count(cfg,"NORMAL",count2,stellar)
			boosted.append(value)
		lines.append("S5_STELLAR tier=%d normal_counts=%s" % [stellar,_join(boosted)])
	lines.append("S5_NORMAL shield=%s atk_pct=%d ap=%d scarves=%s" % [_join(cfg.normal.shield),int(cfg.normal.atk_pct),int(cfg.normal.ap),_join(cfg.normal.scarves.keys())])
	lines.append("S5_GRASS heal=%s interval=%d overheal=%d berry_ap=%d" % [_join(cfg.grass.heal),int(cfg.grass.interval_ms),int(cfg.grass.overheal_pct),int(cfg.grass.berry_ap)])
	lines.append("S5_BABY chance=%d hatch=%d earlier=%d golden_sell=%d emera=%d" % [int(cfg.baby.egg_pct),int(cfg.baby.hatch_stages),int(cfg.baby.earlier),int(cfg.baby.golden_sell),int(cfg.baby.golden_emera)])
	for size in [Vector2i(1920,1080),Vector2i(1280,720)]:
		var rect_config: Dictionary = cfg.layout
		lines.append("S5_LAYOUT viewport=%dx%d hud=%s badge=%s card=%s tier0=%s card5=%s" % [size.x,size.y,_rect(rect_config.hud,size.x,size.y),_rect(rect_config.badge,size.x,size.y),_rect(rect_config.card,size.x,size.y),_rect(rect_config.controls.Tier0,size.x,size.y),_rect(rect_config.controls.Card5,size.x,size.y)])
	lines.append("REFERENCE fails=0")
	check(lines.size()==EXPECTED_GOLDENS.size(),"implementation golden count")
	for i in range(mini(lines.size(),EXPECTED_GOLDENS.size())):
		check(lines[i]==EXPECTED_GOLDENS[i],"implementation golden %d: %s"%[i+1,lines[i]])

func _make_game(mode: int, name: String, full: bool = false):
	var game=load("res://scenes/main.tscn").instantiate()
	game.area_selection_enabled=false
	game.synergy_tooltip_mode=1
	game.side_mechanics_mode=1 if name!="fallback" else 0
	game.synergy_s5_mode=mode
	game.synergy_s5_config=cfg.duplicate(true)
	if name=="invalid":
		game.synergy_s5_config.background="res://assets/backgrounds/town.png"
	if full:
		game.combat_rules_mode=1
		game.town_encounters_mode=1
		game.special_rules_mode=1 if name=="c7" else 0
		game.team_planner_mode=0
		game.bot_editor_mode=0
		game.offline_menu_mode=1
		game.offline_menu_config=load("res://scripts/offline_menu_data.gd").load_config()
		game.offline_menu_config.settings_path=fixture_prefix+"_"+name+"_offline.json"
		game.pause_menu_mode=1
		game.pause_menu_config=load("res://scripts/pause_menu_data.gd").load_config()
		game.pause_menu_config.settings_path=fixture_prefix+"_"+name+"_pause.json"
		game.after_game_mode=1
		game.after_game_config=load("res://scripts/after_game_data.gd").load_config()
		game.after_game_config.history_path=fixture_prefix+"_"+name+"_history.json"
		game.local_save_mode=1
		game.local_save_config=load("res://scripts/local_save_data.gd").load_config()
		game.local_save_config.autosave_path=fixture_prefix+"_"+name+"_auto.json"
		game.local_save_config.manual_slot_paths=[fixture_prefix+"_"+name+"_1.json",fixture_prefix+"_"+name+"_2.json",fixture_prefix+"_"+name+"_3.json"]
		game.stage_audio_mode=1
		game.dps_meter_mode=1
		game.roster_mode=1
		game.roster_wave3_mode=1
		game.unique_mode=1
		game.bots_v2_mode=1
		game.directions8_mode=1
		game.phase_timers_mode=1
		game.item_effects_mode=1
		game.berries_mode=1
		game.eggs_mode=1
		game.evolutions_mode=1
		game.pve_mode=1
		game.carousel_mode=0
		game.additional_picks_mode=0
		game.weather_mode=1
		game.synergy_s2_mode=1
		game.synergy_s3_mode=1
		game.synergy_s4_mode=1
		for suffix in ["_offline.json","_pause.json","_history.json","_auto.json","_1.json","_2.json","_3.json"]:
			var path: String=fixture_prefix+"_"+name+suffix
			cleanup_paths.append(path)
			cleanup_paths.append(path+".tmp")
	return game

func _release_game(game) -> void:
	if game.stage_audio_player!=null:
		game.stage_audio_player.set_process(false)
		game.stage_audio_player.stop_all()
	game.queue_free()
	await _settle(4)
	OS.delay_msec(120)
	await process_frame

func _gate_checks() -> void:
	for entry in [[-1,"auto"],[0,"off"],[1,"on"],[1,"invalid"]]:
		var mode: int=int(entry[0])
		var name: String=str(entry[1])
		var game=_make_game(mode,name)
		root.add_child(game)
		game.set_process(false)
		var expected: bool=mode==1 and name!="invalid"
		check(game.synergy_s5_on==expected,"mode gate "+name)
		check((game.synergy_s5!=null)==expected and (game.synergy_s5_overlay!=null)==expected,"model and overlay gate")
		await _release_game(game)

func _fixture_board(game) -> void:
	game.board.model.units.clear()
	var unit_data=load("res://scripts/unit_data.gd")
	var u=unit_data.new("pikachu","Pichu","Common",1,0,1)
	check(game.board.model.add_unit(u),"free battle cell")
	u=unit_data.new("charmander","Charmander","Common",1,1,1)
	check(game.board.model.add_unit(u),"second battle cell")
	u=unit_data.new("squirtle","Squirtle","Common",1,2,0)
	check(game.board.model.add_unit(u),"free bench cell")
	game.board.model.gold=1000
	game.player_life=90
	game.inventory.items.clear()
	if game.berries!=null:
		game.berries.pouch.clear()
		game.berries.held.clear()
	if game.eggs!=null:
		game.eggs.eggs.clear()
		game.eggs.melmetal_hp.clear()
	if game.evolutions!=null:
		game.evolutions.stacks.clear()
	game.board.refresh()

func _reset(game,stage: int) -> void:
	_fixture_board(game)
	game.economy.round_number=stage
	if game.stage_timer!=null:
		game._begin_pick_timer()
	if game.side_mechanics!=null:
		game.side_mechanics.start_match(42)
	game.synergy_s5.start_match(42)
	if game.town_encounters!=null:
		game.town_encounters.start_match(42)
		for k in ["gift","encounter","portal","carousel","travel"]:
			game.town_encounters.state[k]={}
		game.town_encounters.state.wanderers=[]
		game.town_encounters.state.seen=[]

func _data_checks() -> void:
	check(data.validate_config(cfg),"valid S5 configuration")
	check(data.load_config("res://data/does_not_exist_s5.json").is_empty(),"missing config")
	var path: String=fixture_prefix+"_corrupt.json"
	cleanup_paths.append(path)
	var file: FileAccess=FileAccess.open(path,FileAccess.WRITE)
	file.store_string("{bad}")
	file.close()
	check(data.load_config(path).is_empty(),"corrupt JSON rejected silently")
	for section in cfg.keys():
		var bad: Dictionary=cfg.duplicate(true)
		bad.erase(section)
		check(not data.validate_config(bad),"required config section "+str(section))
	for field in ["schema_version","background","title","hotkey","order","synergies","all_thresholds","art","art_sources","palette","layout"]:
		var bad: Dictionary=cfg.duplicate(true)
		bad[field]=false
		check(not data.validate_config(bad),"wrong object type "+field)
	for section in ["memory","light","ground","flora","fairy","artificial","gourmet","stellar","normal","grass","baby"]:
		for field in cfg[section]:
			var bad: Dictionary=cfg.duplicate(true)
			bad[section][field]=null
			check(not data.validate_config(bad),"required nested value "+section+"."+str(field))
	var bad: Dictionary=cfg.duplicate(true)
	bad.light.interval_ms=0
	check(not data.validate_config(bad),"zero Light interval")
	bad=cfg.duplicate(true)
	bad.baby.egg_pct=101
	check(not data.validate_config(bad),"baby chance range")
	bad=cfg.duplicate(true)
	bad.ground.max_depth=4
	check(not data.validate_config(bad),"ground depth exactly five")
	bad=cfg.duplicate(true)
	bad.baby.earlier=bad.baby.hatch_stages
	check(not data.validate_config(bad),"hatch time positive")
	check(not data.is_int(true) and data.is_int(1.0) and not data.is_int(1.5),"int/float-safe validation")
	check(not data.safe_art("res://assets/../assets/backgrounds/crystal_cave1.png"),"reject unsafe path")
	var s: Dictionary=data.initial_state(42,true)
	check(data.validate_state(cfg,s),"fresh state valid")
	check(data.validate_state(cfg,data.parse_json(JSON.stringify(s))),"JSON roundtrip")
	for key in s:
		var invalid: Dictionary=s.duplicate(true)
		invalid.erase(key)
		check(not data.validate_state(cfg,invalid),"required state "+str(key))
	var invalid: Dictionary=s.duplicate(true)
	invalid.memories={"pikachu":"UNKNOWN"}
	check(not data.validate_state(cfg,invalid),"unknown memory")
	invalid=s.duplicate(true)
	invalid.scarves=[{"item":"UNKNOWN","holder":""}]
	check(not data.validate_state(cfg,invalid),"unknown scarf")
	invalid=s.duplicate(true)
	invalid.chefs=["a","a"]
	check(not data.validate_state(cfg,invalid),"duplicate chefs")
	invalid=s.duplicate(true)
	invalid.fallback={"bogus":true}
	check(not data.validate_state(cfg,invalid),"invalid fallback")
	for type in cfg.all_thresholds:
		var th: Array=data.thresholds(cfg,type)
		for i in range(th.size()):
			var n: int=int(th[i])
			check(data.tier_for(th,n)==i+1,"threshold "+str(type))
			check(data.tier_for(th,n-1)==i,"below threshold "+str(type))
	for actual in range(9):
		for desired in range(5):
			var mapped: Array=model_script.mapped_thresholds(actual,desired,4,[2,4,6,8])
			check(mapped.size()==4 and data.tier_for(mapped,actual)==desired,"mapped thresholds")
	for i in range(24):
		var r: Rect2=layout.board_rect(cfg,i)
		check(r.size==Vector2(90,90) and r.get_center()==Vector2(672+96*(i%8),664-96*int(i/8)),"board spotlight cell")
	check(not layout.board_rect(cfg,-1).has_area() and not layout.board_rect(cfg,24).has_area(),"invalid cell")
	var a: Dictionary=data.seeded(42,6,"gourmet")
	var b: Dictionary=data.seeded(42,6,"gourmet")
	check(data.same(data.sample(a,["a","b","c"],3),data.sample(b,["a","b","c"],3)),"deterministic sample")
	check(data.pick(a,[])=="","empty sample")
	var depths: Array=[]
	depths.resize(24)
	depths.fill(5)
	check(data.full_rows(cfg,depths)==3,"full rows")
	depths[0]=0
	check(data.full_rows(cfg,depths)==2,"partial row")

func _three_stellar(game) -> void:
	var m=game.synergy_s5
	var u=game.board.model.get_unit("squirtle")
	u.position_y=1
	game.board.refresh()
	for id in ["pikachu","charmander","squirtle"]:
		check(m.give_memory(id,"STELLAR"),"grant Stellar memory "+id)
	check(m.tier("STELLAR")==3,"Stellar 3")
	for t in cfg.all_thresholds:
		if t!="STELLAR":
			check(m.tier(t)==cfg.all_thresholds[t].size(),"Stellar activates "+str(t))

func _exercise(game) -> void:
	var m=game.synergy_s5
	_reset(game,6)
	var s=m.side()
	check(m.uses_c6() and s==game.side_mechanics,"C6 shared model")
	var gold: int=game.board.model.gold
	check(m.give_memory("pikachu","LIGHT") and game.board.model.gold==gold-2,"memory costs two")
	check(not m.give_memory("pikachu","LIGHT"),"duplicate memory refused")
	check(m.give_memory("charmander","LIGHT") and m.tier("LIGHT")==1,"Light two holders")
	m.state.spotlight=23
	var before: int=game.board.model.gold
	check(m.spotlight_unit("pikachu") and int(m.state.spotlight)==0 and game.board.model.gold==before-1,"spotlight move")
	check(not m.spotlight_unit("charmander"),"once per round")
	check(not m.spotlight_unit("squirtle"),"bench rejected")
	check(m.give_memory("pikachu","GROUND") and m.tier("LIGHT")==0,"memory replaces old type")
	check(m.give_memory("charmander","GROUND") and m.tier("GROUND")==1,"Ground activated")
	check(m.dig(0) and int(s.state.depth[0])==1,"manual dig")
	s.state.depth[1]=5
	s.state.buried[1]="NUGGET"
	s.state.revealed[1]=true
	check(m.claim_buried() and int(m.state.buried_claimed)==1 and not s.state.revealed[1],"claim revealed item")
	_reset(game,6)
	_three_stellar(game)
	s=m.side()
	check(s.unlocked_pots().size()==4,"Flora four pots")
	s.state.rich_mulch=2
	check(m.flower(0) and int(s.state.pots[0].stage)==1,"grow pot")
	check(int(s.state.charm_stock)>=4 and int(m.state.fairy_claimed)==4,"Fairy new-tier charm grant")
	var choice: String=str(s.state.wand_options[0][0])
	check(m.choose_wand(0,choice) and s.state.wands[0]==choice,"choose wand")
	check(m.give_charm("pikachu") and "pikachu" in s.state.charms,"charm equipped")
	check(m.state.tools_granted.size()==3,"three granted tools")
	var tool: String=str(s.state.artificial[0])
	check(m.equip_tool("pikachu",tool) and s.state.tool_holders[tool]=="pikachu","tool equipped")
	check(m.state.chefs.size()==2,"chef hats")
	check(m.assign_chef("squirtle") and m.state.chefs[0]=="squirtle","assign chef")
	check(m.cook_round()==4,"two dishes per chef")
	check(m.state.scarves.size()==4,"four scarves")
	check(m.craft_scarf(0,"BLACK_BELT") and m.state.scarves[0].item=="BLACK_BELT","craft scarf")
	check(m.equip_scarf(0,"charmander") and m.state.scarves[0].holder=="charmander","equip scarf")
	check(not m.craft_scarf(0,"COVER_BAND"),"non-silk cannot be crafted")
	var snapshot: Dictionary=m.snapshot()
	check(data.validate_state(cfg,snapshot),"C6-backed state")
	check(snapshot.fallback.is_empty(),"no duplicate C6 state")
	check(not m.restore_json("{broken}") and data.same(snapshot,m.snapshot()),"atomic corrupt restore")
	check(m.restore_json(JSON.stringify(snapshot)) and data.same(snapshot,m.snapshot()),"direct state roundtrip")
	var old_cell: int=int(m.state.spotlight)
	game.economy.round_number=7
	m.prepare_round()
	s.after_round(6)
	m.after_round(6)
	check(int(m.state.last_completed)==6 and int(m.state.stage)==7 and int(m.state.spotlight)!=old_cell and not m.state.spotlight_moved,"one round advanced")
	var after: Dictionary=m.snapshot()
	m.after_round(6)
	check(data.same(after,m.snapshot()),"duplicate round ignored")
	check(game.board.model.sell("charmander") and not m.state.memories.has("charmander"),"sold memory removed")
	check("charmander" not in m.state.chefs,"sold chef removed")
	for scarf in m.state.scarves:
		check(scarf.holder!="charmander","sold scarf unassigned")
	_reset(game,6)
	check(m.give_memory("pikachu","LIGHT"),"merge memory")
	var unit_script=load("res://scripts/unit_data.gd")
	check(game.board.model.add_unit(unit_script.new("pikachu#1","Pichu","Common",1,4,0)),"second copy")
	check(game.board.model.add_unit(unit_script.new("pikachu#2","Pichu","Common",1,5,0)),"third copy")
	var events: Array=game.shop.merge.try_merge("pikachu")
	check(events.size()==1,"three copies merge")
	if not events.is_empty():
		var id: String=str(events[0].unit_id)
		check(m.state.memories.get(id,"")=="LIGHT","memory transferred to merge survivor")

func _key(overlay,key: int,ctrl: bool=false) -> void:
	var event: InputEventKey=InputEventKey.new()
	event.keycode=key
	event.pressed=true
	event.ctrl_pressed=ctrl
	overlay._input(event)

func _layout_checks(game) -> void:
	var m=game.synergy_s5
	var overlay=game.synergy_s5_overlay
	_reset(game,15)
	_three_stellar(game)
	var s=m.side()
	for dish in s.config.cooking.dishes:
		s._store_dish(dish,2)
	for tool in s.config.fairy.artificial:
		if tool not in s.state.tools:
			s.state.tools.append(tool)
	s.state.revealed[0]=true
	s.state.buried[0]="NUGGET"
	s.state.depth[0]=5
	if game.berries!=null:
		for berry in game.berries.tree_types:
			game.berries.pouch.append(berry)
	if game.eggs!=null:
		check(not game.eggs.create_egg(game.board.model,false).is_empty(),"layout regular egg")
		check(not game.eggs.create_egg(game.board.model,true).is_empty(),"layout golden egg")
	var mode: int=game.process_mode
	_key(overlay,KEY_Y,true)
	check(m.menu_open and overlay.overlay_root.visible and game.process_mode==Node.PROCESS_MODE_DISABLED,"Ctrl+Y pauses Main")
	if game.stage_timer!=null:
		check("synergy_s5" in game.stage_timer.pause_reasons(),"timer paused")
	overlay.set_process(false)
	for viewport in [Vector2(1920,1080),Vector2(1280,720)]:
		overlay.apply_viewport(viewport)
		for type in cfg.order:
			overlay.show_tab(type)
			for idx in range(overlay.page_count()):
				overlay.page=idx
				overlay.refresh()
				await _settle()
				var errors: Array=layout.tree_errors(overlay.card,viewport)
				check(errors.is_empty(),"layout "+type+" page %d at %dx%d: "%[idx,int(viewport.x),int(viewport.y)]+", ".join(PackedStringArray(errors)))
				var fonts: Array=layout.headroom_errors(overlay.card)
				check(fonts.is_empty(),"font headroom "+type+": "+", ".join(PackedStringArray(fonts)))
				for fields in overlay.cards:
					if fields.Panel.visible:
						check(fields.Name.get_theme_color("font_color")==Color("#f5f7ff"),"light card text")
		check(layout.overlap_count(cfg,viewport)==0,"configured layout at both sizes")
	overlay.apply_viewport(Vector2(1920,1080))
	overlay.show_tab("GROUND")
	_key(overlay,KEY_RIGHT)
	check(overlay.page==1,"right page")
	_key(overlay,KEY_LEFT)
	check(overlay.page==0,"left page")
	_key(overlay,KEY_TAB)
	check(overlay.tab=="FLORA","tab cycles")
	_key(overlay,KEY_ESCAPE)
	check(not m.menu_open and not overlay.overlay_root.visible and game.process_mode==mode,"Escape restores Main")
	if game.stage_timer!=null:
		check("synergy_s5" not in game.stage_timer.pause_reasons(),"timer restored")
	for viewport in [Vector2(1920,1080),Vector2(1280,720)]:
		overlay.apply_viewport(viewport)
		var hud: Rect2=layout._actual(overlay.hud_button)
		var badge: Rect2=layout._actual(overlay.hud_badge)
		check(not hud.intersects(badge),"HUD and badge separate")
		for node in [overlay.hud_button,overlay.hud_badge]:
			check(Rect2(Vector2.ZERO,viewport).grow(0.1).encloses(layout._actual(node)),"HUD inside viewport")
			for obstacle in layout.game_obstacles():
				check(not layout._actual(node).intersects(layout.scaled(obstacle,viewport)),"HUD no obstacle overlap")
			check(layout.tree_errors(node,viewport).is_empty(),"HUD text fits")
			check(layout.headroom_errors(node).is_empty(),"HUD font headroom")
	overlay.apply_viewport(Vector2(1920,1080))
	overlay.set_process(true)

func _live_checks(name: String) -> void:
	var game=_make_game(1,name,true)
	root.add_child(game)
	game.set_process(false)
	if not game.synergy_s5_on:
		check(false,"S5 live enabled")
		await _release_game(game)
		return
	var m=game.synergy_s5
	var overlay=game.synergy_s5_overlay
	check(not overlay.can_open(),"offline menu blocks S5")
	if game.special_rules!=null:
		check(game.special_rules.select_rule("CROWDED"),"C7 select")
	game.offline_menu.set_seed_text("42")
	game.offline_menu_panel._start_run()
	game.set_process(false)
	check(bool(m.state.started) and int(m.state.seed)==42,"launch initializes S5")
	check(m.uses_c6()==(name!="fallback"),"expected bridge")
	game.shop.slots[0]="pikachu"
	game._refresh_hud()
	check(game.shop_view.sprites[0].texture!=null and game.shop_view.sprites[0].texture.resource_path=="res://assets/portraits/pichu.png","Pichu portrait")
	check(game.dps_meter!=null and game.dps_meter_panel!=null and game.stage_audio!=null and game.town_encounters!=null,"D2 D7 C5 available")
	_reset(game,6)
	game.lobby.advance_stage(6)
	_three_stellar(game)
	var s=m.side()
	check(game.berries.unlocked_count(game.berry_grass_count())==3 and game.berries.is_golden(game.berry_grass_count()),"B10 golden trees")
	game.berries.stages[0]=int(game.berries_config.trees.ripe_stage)
	check(m.pick_berry(0) and m.feed_berry("pikachu") and game.berries.held.has("pikachu"),"pick and feed berry")
	check(game.egg_tier()==3 and int(game.eggs_config.eggs.hatch_stages)==5,"B11 golden egg tier")
	check(int(game.eggs_config.eggs.breeder_stages_earlier)==1,"B11 breeder")
	if game.synergy_tooltip!=null:
		game.synergy_tooltip.show_type("LIGHT")
		m.refresh_systems()
		check(game.synergy_tooltip.active_tier==4,"S1 tooltip correct tier")
		for i in range(game.synergy_tooltip.tier_blocks.size()):
			var block=game.synergy_tooltip.tier_blocks[i]
			check(block.get_node_or_null("Note")==null and bool(block.get_meta("active"))==(i==3),"S1 active and no note")
		game.synergy_tooltip.hide_tooltip()
	m.state.spotlight=0
	s.state.rich_mulch=4
	s.state.depth[0]=5
	var expected: Dictionary=m.snapshot()
	check(data.validate_state(cfg,expected),"valid running snapshot")
	check(expected.fallback.is_empty()==m.uses_c6(),"fallback serialized iff needed")
	var save=game.local_save
	var snapshot: Dictionary=save.capture(game)
	check(not snapshot.is_empty() and data.same(snapshot.get("progress",{}).get("launch",{}).get(data.SAVE_KEY),expected),"D6 captures S5")
	if not snapshot.is_empty():
		var bad: Dictionary=snapshot.duplicate(true)
		bad.progress.launch[data.SAVE_KEY].seed=-1
		check(not save.restore(bad,game) and data.same(m.snapshot(),expected),"bad S5 restore atomic")
		check(save.save_slot(1),"save slot")
		m.state.spotlight=23
		check(save.load_slot(1) and data.same(m.snapshot(),expected),"S5 restore "+name)
		if game.special_rules!=null:
			check(game.special_rules.is_rule("CROWDED"),"C7 restored")
		var old: Dictionary=snapshot.duplicate(true)
		old.progress.launch.erase(data.SAVE_KEY)
		check(save.restore(old,game) and int(m.state.stage)==6 and m.state.memories.is_empty(),"older save")
	_reset(game,6)
	game.lobby.advance_stage(6)
	_three_stellar(game)
	m.state.spotlight=0
	m.side().state.depth[0]=5
	m.give_charm("pikachu")
	game.start_fight()
	check(game.combat!=null and game.combat_rules!=null,"C4 active with S5")
	if game.combat!=null:
		check(game.combat_view.get_script()==load("res://scripts/combat_view8.gd") and game.combat_view.animator.get_script()==load("res://scripts/sprite_animator8.gd"),"8-direction renderer")
		game.combat_view.sync_animation()
		var animator=load("res://scripts/sprite_animator8.gd")
		for e in game.combat.entities:
			var v: Dictionary=game.combat_view.visual_of(e)
			var frame: Dictionary=animator.sprite_frame8(e.species,e.stars,str(v.state),str(v.facing),float(v.state_ms),float(v.state_total_ms))
			var texture=frame.get("texture")
			check(not bool(v.flip_h) and texture!=null and texture.resource_path.begins_with("res://assets/pokemon/anim8/"),"native directional sprite")
		var focus=game.combat._entity_by_id("pikachu")
		if focus!=null:
			check(focus.ap>=20 and focus.shield>=100 and focus.bonus_pp_per_sec>=8 and focus.safeguard_until>=8000,"Light start stats")
			check(focus.damage_block>=3 and "STELLAR" in focus.types,"Ground and Stellar combat types")
			check(focus.heal_interval_ms==2000 and focus.interval_heal==25,"Grass interval")
			var hp: int=focus.max_hp
			var atk: int=focus.atk
			m.begin_combat()
			check(focus.max_hp==hp and focus.atk==atk,"begin idempotent")
			focus.hp=1
			var crit: float=focus.crit_chance_bonus
			m.sync_combat()
			check(focus.crit_chance_bonus>=crit+0.049,"Fairy charm extra crit")
			var shield: int=focus.shield
			m.sync_combat()
			check(focus.shield==shield,"charm once")
			focus.hp=0
			focus.burn_until=9999
			focus.poison_until=9999
			focus.fatigue=999
			focus.paralysis=999
			focus.curse_death_at=9999
			m.sync_combat()
			check(focus.hp==focus.max_hp and focus.burn_until==0 and focus.poison_until==0 and focus.fatigue==0 and focus.paralysis==0 and focus.curse_death_at==0,"Light resurrect clears statuses")
			focus.hp=0
			m.sync_combat()
			check(focus.hp==0,"resurrection only once")
			focus.hp=focus.max_hp
		check(not game.board.grid_visible(),"hidden combat grid")
		var source: String=FileAccess.get_file_as_string("res://scripts/combat_view8.gd")
		check(source.contains("SpriteAnimator8.sprite_frame8") and not source.contains("StarBadge.draw(") and not source.contains("name_rect("),"no star/name labels")
		if not game.combat.entities.is_empty() and game.combat_rules_overlay!=null:
			game.combat_rules_overlay.show_detail(game.combat.entities[0])
			check(game.combat_rules_overlay.controls.AP.get_theme_color("font_color")==Color("#d172ff"),"purple AP")
			game.combat_rules_overlay.close_detail()
		overlay.set_menu_open(true)
		check(m.menu_open and not m.can_act(),"fight overlay read-only")
		var time: int=int(game.combat.time_ms)
		game.advance_fight(100)
		check(int(game.combat.time_ms)==time,"fight paused")
		overlay.set_menu_open(false)
		game.advance_fight(20)
		check(int(game.combat.time_ms)>=time+20,"fight resumed")
		game.end_fight()
	if name=="plain":
		await _layout_checks(game)
	await _release_game(game)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	data=load("res://scripts/synergy_s5_data.gd")
	layout=load("res://scripts/synergy_s5_layout.gd")
	model_script=load("res://scripts/synergy_s5_model.gd")
	cfg=data.load_config()
	_check_pins()
	check(not cfg.is_empty(),"S5 config loaded")
	_compare_reference()
	if not cfg.is_empty():
		_data_checks()
		_implementation_goldens()
		await _gate_checks()
		var game=_make_game(1,"rewards")
		root.add_child(game)
		game.set_process(false)
		if game.synergy_s5_on:
			_exercise(game)
		else:
			check(false,"S5 gameplay enabled")
		await _release_game(game)
		await _live_checks("plain")
		await _live_checks("fallback")
		await _live_checks("c7")
	for path in cleanup_paths:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	cfg.clear()
	data=null
	layout=null
	model_script=null
	await _settle(3)
	print("RESULT: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
