extends SceneTree

var passed: int = 0
var failed: int = 0
var cfg: Dictionary
var evo: Dictionary
var syn: Dictionary
var seen_goldens: Dictionary = {}

const PINS = {
	"data/additional_picks.json": "0edcb1327df0f642dc606cb7b6b0c5cdc6fbb80813c0aebe338dd19fdd827641",
	"data/areas.json": "9d23a63f756e6cbf358d76acb121a223d0072997817f364ebe3b3203a5272d97",
	"data/bots.json": "17a272617aac8716a57fbe7d615041377521ba5c862ec0ef8219c8fb7bc31448",
	"data/carousel.json": "b13d997172f69df6cfc0dda01eb55906ac9d45ee6f039f38ef0027c3a3689621",
	"data/combat_stats.json": "1236f3578ad344e8183affd08e719e3f90a4cdf73cc3400f0ee28298dd54379e",
	"data/economy.json": "78b939a68e82c459bea7dc75c747afad9b4b0f6623b28a06f3636ed93996c6cb",
	"data/emeras.json": "05b51b4a1a199d280d8deeba4268470a901bd0cec5e160874844ccc23e1f8f5d",
	"data/evolution.json": "9c42d21f480bc32e9377f2478db59d7d4628f1850f046d31dbb94d7e3a77592f",
	"data/items.json": "7fdfff12cc1d23fecfa389cbd12719152da10b0cc42de6f64b33ebf14e276efa",
	"data/lobby.json": "dfbf3d3144092cfb9cbc3dfc2a4cab9241eb7a047a703949f43bc8e26ed5fbaa",
	"data/pve_stages.json": "dbd536a24623e15ab13388e0049ee1f03a7f85ed3214c2d6e6967d3c55019bb4",
	"data/stages.json": "c3a1e3b6833a4487f52651cb6a36a15ca34e5f6e1fe78426ed49bd16d3728a99",
	"data/synergies.json": "57326424a9bea00dc064562cba8565d4482a00a0c5a4c6dcc277101f0e4e6a3d",
	"project.godot": "a7bf036f661296033d872f368963ecfedf7e624130710c6e06f315e23f4a02b5",
	"scenes/main.tscn": "71723f97eceb57cfc69a32020ea530fa031b294724a0869cd949afc102d50ccd",
	"scenes/unit.tscn": "de8cbafd658c1663c04f3cabdce1fa488787fff65c048610d9ca2b8327813477",
	"scripts/area_data.gd": "e901a6080b56932d16430a37234969027b5078dbe10c70e8557868097d0dd793",
	"scripts/area_model.gd": "3d4e674ef897e0f4fe9da19c8f618b2f5c5ff01fada94b7b5fad33b63c967784",
	"scripts/area_picker_view.gd": "302d3b96fea7c2be34728c8e763a877a980fbfa56ccba9ace0eaf3c291e1862c",
	"scripts/atlas_panel.gd": "68c970b9628d4687243c0b87ef511421b7674b8cd747d6215fa2ac384db63354",
	"scripts/board_model.gd": "430c1da916f2b2799cc4b37f49bf929b6931072b36d7572955b3e8c999075cbd",
	"scripts/board_view.gd": "904bf52f5b3c1ca1715bd692a39fdba924f631da769d1f081b92a57ef7dd38c4",
	"scripts/bot_data.gd": "78b1fd82479e238a2db0d318102aaca31aa630ee8de27525cca3922da30566e7",
	"scripts/carousel_data.gd": "99e9006fa286d44721943fe73356c9492df4487a73a59b696225d443af3aa20a",
	"scripts/carousel_layout.gd": "d87f6d2cca0e934e74e76f6bd05aed8d98803672972ba138a67781f6180d7527",
	"scripts/carousel_model.gd": "fba6eeb1fa6808bb49b4fe4fe1206302f09487e036272fb88d76f8b3153bc823",
	"scripts/carousel_view.gd": "c50247d9fbb0d9eefe37ae365f022398c5cac4eef2b9773771588ae918770ee8",
	"scripts/combat_data.gd": "17ad5253b7256d0fe9e25742904ca60022bd5a2734b60114e6443a22aa246f03",
	"scripts/combat_entity.gd": "14e78ad968c8773749e24881aad6479dd6fa407bf84c5e91edae5b8e18aed3dc",
	"scripts/combat_model.gd": "e2bc08bd0c8572fb06422e777fbf86c751a90ac24551c68496df0fcc83253cd1",
	"scripts/combat_view.gd": "16ebd3a5c87c51e22fd8caef1e87bb9d0a49ff1b4ae29dd5766975703f90284a",
	"scripts/economy_data.gd": "13527c8adad710299f709786f65d17ece5091f50f774cc7bf2aef2247df49c44",
	"scripts/economy_model.gd": "614bf27230a105dbdbfe83d32d63be5b9cba16eec1a68d8909010240eb6b0c9d",
	"scripts/emera_data.gd": "bee5c6c74a611f20b4b569a08d473904c244283c8266845af94f0ee51bd3cc22",
	"scripts/emera_model.gd": "a1b7f971e763936340092c6862760045e676d24e3396a6f6d8f35a85beba6817",
	"scripts/emera_orb.gd": "6588b07c3d8f18608661c0bd4f0803dede73b448cf066833aa87a51e1b12d6e2",
	"scripts/evolution_data.gd": "d26337e78037c587ca921b43eecb42dad8612e5aa62eaa9531403f2be80448b4",
	"scripts/game_over_view.gd": "048c025e7b32ecfc203c7f3226809c8c1e1f708ab983fa7e59b772e7401b63c0",
	"scripts/hud.gd": "bc00ee71f05862339b323fee564a8ab0b47a596db8bf105d3890e2b8db45b68b",
	"scripts/hud_layout.gd": "bacad99888ed81e52da17576466b541269910531f3254e6c0d23dbcbcab81973",
	"scripts/hud_style.gd": "d8577262c01bb82a3b5d780b42478142d53d60440e0ba9a7a2b54d3785db2d47",
	"scripts/inventory_model.gd": "657f79e837d0a4310fffef62cef0b13d47e5a7a8ee004ecc2b65bf45f428904d",
	"scripts/item_data.gd": "cf9713e70b2a28e08c4a49b22a84bd7dc3d4c4fe2fb1716dca555f4a06fe9192",
	"scripts/item_dock.gd": "328d481877589acb83d9000a1e1bdfeb81ff69e5e3d1367748569c05631fa902",
	"scripts/item_icons.gd": "48d975e94da4e200bf16a4af2343d8ef498a2723203846a8c630c412d337a469",
	"scripts/item_tooltip.gd": "35fbc271414b2018e1d5151f837d0a5f89e7788b620696ce5dadf4e62c841248",
	"scripts/lazy_team.gd": "9b4f9cc7fc762e090008dd8cfc0228611616626cd7d4f21acd34a64e7d016a51",
	"scripts/lobby_data.gd": "5e467bc78538a0bcb36eca1a05dca97da3dd15ac0124bdec11d403bfe01589af",
	"scripts/lobby_model.gd": "13342bea8ae840e0552ba33f5c8693b108ce9255408bb78cd48b26e0c52e81b9",
	"scripts/merge_model.gd": "a8fd25a96f9ffd73ba4c35e30ef34393d065b56dd38e95cd231de19b19cf1c0e",
	"scripts/pve_data.gd": "ff507013281fa06ccfc446d4a8e1c21ed841c52ce0d69aced4ea33989beaccaa",
	"scripts/pve_layout.gd": "38a59e1c215089503987c9794235d3490f76c186542b94abfdf112364663e553",
	"scripts/pve_model.gd": "2597176b805a7248815a05dd15d05315aa8906113511576a9ad0a976535a1726",
	"scripts/pve_reward_panel.gd": "1579bf63185b02e67b0b44a674198f4494bab345d4a72a4a2356e85bfa10335a",
	"scripts/sell_zone.gd": "35efa0c2f4057a637e912b67b434347fa8b1827b5d73be88e442bac4900f0461",
	"scripts/shop_model.gd": "ec124b7c6d6068b25d73b350156555ec4c6330367bb527e08f23e207cdb9e80b",
	"scripts/shop_view.gd": "399eeda008054039ea806e00d80dccd27a53ac91aa1914cd808f23c2e5c0726c",
	"scripts/sprite_animator.gd": "6db2abab7394f2fca83f5bbfdd8423b83ab617477414e594b2799798ad912e1f",
	"scripts/stage_timer_model.gd": "0834e7f9dede0beccf4ff6ad43450baf75cd8396dc25f57d66de997d087957eb",
	"scripts/stages_data.gd": "bec26c46c02649cf1f1f8d6646e2c37425f8292896420c69283759ea7ee8834b",
	"scripts/star_badge.gd": "68a7ca7bf4eb94ca83f619a7fc029ffd1e052a2a4659e78df7c8aa45708e4fe8",
	"scripts/synergy_model.gd": "0991b831968fb2645939c97f388cec86c835b431986549d5fc010028da85f6e0",
	"scripts/synergy_panel.gd": "37073f3aee9dba643ae4240df180cfa8fef77e85c354d21143556faf29a50907",
	"scripts/timer_layout.gd": "0b2232bd665e72b6cbf7f39cabdf3e8c3dbfe8d5f884982756e64b198fed9be3",
	"scripts/unit_data.gd": "2e8c45e7954a17a1feac89790db34c0b00c7a7322b596e667bd3005275be90be",
	"scripts/unit_detail_panel.gd": "a03bc7f714b550a5a1b3cc25a3ddfd0d8afa3cb0fa2751c200b6c71f52955340",
	"scripts/unit_view.gd": "deeb9353ad11f3dc9486102def77aee3bc53673f12b368e920f73eb42bd1ddb7",
	"tests/test_area.gd": "c9057f4a81296ef5426938e122fb30420dd5b93e916d169f64154997fd97d524",
	"tests/test_board.gd": "1fbf2d00428c8621351f169e478ccd5fae37776957ef6aacd81cfda8b2d81d4c",
	"tests/test_bots.gd": "ca6e481ad227ebbf82bd2e2e02aa0012ca8d48667c0a48acc5e4f712310daf0b",
	"tests/test_carousel.gd": "a9bd09e0ba377c8f285d425ff4f91b4af26c92bc4b6679aa86bce66d217b9210",
	"tests/test_combat.gd": "c8c7833daae801acf79c1d530d3942644e2f76d5449da10fefecf0362e8b95a1",
	"tests/test_emera.gd": "4cfc32e9b6607935f518b7981964d587d616fbf820d287ec52302894a966b399",
	"tests/test_items.gd": "14f4ea23f269c3a833d684726baff25746837068cc14c15bb4e73805dbb7f8e8",
	"tests/test_layout.gd": "0b24b6e3ddea95c4be0ec6d2a87f26b039242f37697198ca73f3f599426c6021",
	"tests/test_merge.gd": "432c3b2a52454444d060dbc944b65d3428df9c08d45fa4c1f55480978558d440",
	"tests/test_movement_anim.gd": "90abf8f2e4b09e0b97552b84d879647192b18ffb69f283171ed94f42d46d438d",
	"tests/test_pve.gd": "9bdb29f5337051ed51ed5f0c95b915951806eed2f39275a12459b9461af2fbb5",
	"tests/test_roster_evolve.gd": "3671d31ca16f51d09c3eb74539e352766b26320598cb4029d5b65346a04f7d90",
	"tests/test_shop.gd": "eecc3b405fff51ae2ef0ce475c15104a999904a06f8ff77e8a56a98bd6e944a4",
	"tests/test_synergy.gd": "3cbbfcfdcffc4aa0486a0fd62a95d9e8538ecd66ba8e3af6f6eaa94184d185b4",
	"tests/test_timers.gd": "bf9162cbd28cba94a283d3a3a843a1197d9695d73f664fc3ccf3f389f0421f9a",
	"tests/test_ui_polish.gd": "5479fc89b721f02d5a51547cbb8c2fa60c7ecaf736e560ea0d1b4cdf4b5a6f4c",
	"tests/test_unit_detail.gd": "acf256a9b8a659c658446da91f8bab4a7b3ac353eb9d6320d84b3d5b669932d1",
	"scripts/additional_picks_badge.gd": "9d6055f9ca45acfaee7d8c7c9a1c6b149a295fd2da29036396c8b15e2c324c50",
	"scripts/additional_picks_data.gd": "0b30b956b2c21593cefe202738882423296effdeecf8a423d97c760a23d034b3",
	"scripts/additional_picks_layout.gd": "6c6e29bc9ac3a05f0e49da523ec3f5baea75fc40377ac8939a2f84f3587d235e",
	"scripts/additional_picks_model.gd": "b611848714c9d8dfd4125ceb3a7c1cd92437d713b5fcd06025c18b1b9e62c492",
	"scripts/additional_picks_panel.gd": "43b4d625cfad0f62304999b30f35e3c080accb6449cba4021c4ad5ba38e36dd7",
	"tests/test_additional_picks.gd": "639f6b43faf82e8f9e32c7d4c8a1412b036b66b2ef283dd58d78da3d09606c65",
	"data/weather.json": "a00e4cde041972ba0e9caefb2b66485f31a4801312187b912b6b48e146edacee",
	"assets/weather/windy.png": "f359b19b8a6c7d42936039d25b774fec93492e2f39e75dff4827a4caef115c06",
	"assets/weather/night.png": "6ea10041959cda9b8d0dd89b786e9d6d874c23c75494944670ec61211a1645d1",
	"assets/weather/sandstorm.png": "2ea349fe8131143ff695246d592d3d602cb782402c65a4c1b9a7d42efb7e3e3a",
	"assets/weather/zenith.png": "de8d62081828b9af6dd3df30d403286fde9b29e8fb45f37727c21de9fed57be7",
	"assets/weather/rain.png": "c3af6908b0ae743529d216493794c552e30da7c027d00d6a091ab45cc85300c3",
	"assets/weather/smog.png": "72cd6d34bd8b129a5750a394c60fa823ee61f0183d94bf80b3e2a2ad6ee65c7c",
	"assets/weather/misty.png": "934d34f9fc6015a32a92d23fd0c0e8904e6bf8a6cfa632316c7071b5bd245bdb",
	"assets/weather/drought.png": "80f1a8e8b3e1b20d3757e744b21e8c02cb7a8dc69ceed887ac8e66a6752a5880",
	"assets/weather/murky.png": "5884785e69334eb88f08d7d282ab5482320ec98eabc538bfa5b465870be8b2ab",
	"assets/weather/bloodmoon.png": "4f999f69d01dd309e859b5052496cecd990b479fd6dac48c73b9dd401daeba98",
	"assets/weather/storm.png": "bb2c4d5fb5706a138b66393f33b909fd1bc72e720ed3e5bbd85675f2ceec21fc",
	"assets/weather/snow.png": "c6b9273f4c0e4736f158a14033fe65f0aa8f31a43752924a5591bcb14831de64",
	"assets/weather/neutral.png": "55ea56c2914524bb34b7a973531a2e4f9eae21de4a3415ff429c93e6a6797cc5",
	"scripts/weather_data.gd": "f8aaeef2d47dd35d12138ae3307c986c8a97a70337d2d82ffd726ccf151e7a10",
	"scripts/weather_model.gd": "d1f561f9e6f5f2ee32cc211871db70e691bf85230264ee71b62557aa06be0db5",
	"scripts/weather_layout.gd": "780dbfe0faada9879baed78b53ecd3b66ed9480e4bba84f18a7864c458deed57",
	"scripts/weather_overlay.gd": "20f70a9390fbd9c28f31fb2c84a0c2c9ae5c131ad5be9e888773504849b3a33e",
	"scripts/weather_badge.gd": "7a4de4b7c46387f3cc6ad8a539db8aa3cb14913936f095e33eab938dbb6365bb",
	"tests/test_weather.gd": "413754994bc4991b5cc5bf4b8ee16c3d8f0abcdcb435fbecd1ac70827c93c2c1",
	"data/item_effects.json": "342aa29843e1ef3730f5dd0ce8c59c0d20309126527ab230d780e626987b228f",
}

const GOLDENS = [
	"EQ neutral items (18): miracle_seed,mystic_water,heart_scale,never_melt_ice,charcoal,magnet,black_glasses,twisted_spoon,fossil_stone,silk_scarf,choice_specs,heavy_duty_boots,wide_lens,razor_claw,kings_rock,shell_bell,rocky_helmet,big_eater_belt",
	"EQ with_items=false same=300/300 digest=230847286",
	"EQ with_items=true same=300/300 digest=226410531",
	"ITEM none result=WIN time=13380 hp0=253 hp1=0",
	"ITEM pikachu#1 miracle_seed start(hp=135 atk=8 def=4 sd=6 ap=0 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=miracle_seed) result=WIN time=13380 hp0=268 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 mystic_water start(hp=120 atk=8 def=4 sd=6 ap=0 spd=54 pp=15/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=mystic_water) result=WIN time=13380 hp0=253 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 heart_scale start(hp=120 atk=8 def=7 sd=6 ap=0 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=heart_scale) result=WIN time=13380 hp0=261 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 never_melt_ice start(hp=120 atk=8 def=4 sd=9 ap=0 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=never_melt_ice) result=WIN time=13380 hp0=256 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 charcoal start(hp=120 atk=11 def=4 sd=6 ap=0 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=charcoal) result=WIN time=12200 hp0=260 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 magnet start(hp=120 atk=8 def=4 sd=6 ap=0 spd=64 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=magnet) result=WIN time=14420 hp0=203 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 black_glasses start(hp=120 atk=8 def=4 sd=6 ap=0 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=black_glasses) result=WIN time=13380 hp0=253 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 twisted_spoon start(hp=120 atk=8 def=4 sd=6 ap=10 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=twisted_spoon) result=WIN time=13380 hp0=253 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 fossil_stone start(hp=120 atk=8 def=4 sd=6 ap=0 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=fossil_stone) result=WIN time=13380 hp0=253 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 silk_scarf start(hp=120 atk=8 def=4 sd=6 ap=0 spd=54 pp=0/100 sh=15 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=silk_scarf) result=WIN time=13380 hp0=268 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 old_amber start(hp=120 atk=8 def=4 sd=6 ap=0 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY,FOSSIL items=old_amber) result=WIN time=13380 hp0=253 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 dawn_stone start(hp=120 atk=8 def=4 sd=6 ap=20 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY,PSYCHIC items=dawn_stone) result=WIN time=13380 hp0=253 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 water_stone start(hp=120 atk=8 def=4 sd=6 ap=0 spd=54 pp=30/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY,WATER items=water_stone) result=WIN time=15040 hp0=215 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 thunder_stone start(hp=120 atk=8 def=4 sd=6 ap=0 spd=74 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=thunder_stone) result=WIN time=14900 hp0=136 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 fire_stone start(hp=120 atk=14 def=4 sd=6 ap=0 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY,FIRE items=fire_stone) result=WIN time=12380 hp0=256 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 moon_stone start(hp=120 atk=8 def=10 sd=6 ap=0 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=moon_stone) result=WIN time=13380 hp0=262 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 dusk_stone start(hp=120 atk=8 def=4 sd=6 ap=0 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY,DARK items=dusk_stone) result=WIN time=13380 hp0=253 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 leaf_stone start(hp=150 atk=8 def=4 sd=6 ap=0 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY,GRASS items=leaf_stone) result=WIN time=13380 hp0=283 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 ice_stone start(hp=120 atk=8 def=4 sd=12 ap=0 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY,ICE items=ice_stone) result=WIN time=13380 hp0=258 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 choice_specs start(hp=120 atk=8 def=4 sd=6 ap=100 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=choice_specs) result=WIN time=13380 hp0=253 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 soul_dew start(hp=120 atk=8 def=4 sd=6 ap=0 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=soul_dew) result=WIN time=13340 hp0=223 hp1=0 ievents=13 isum=65 first=[1000:periodic_stat:pikachu#1>pikachu#1:5 2000:periodic_stat:pikachu#1>pikachu#1:5 3000:periodic_stat:pikachu#1>pikachu#1:5]",
	"ITEM pikachu#1 upgrade start(hp=120 atk=8 def=4 sd=6 ap=10 spd=64 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=upgrade) result=WIN time=12920 hp0=257 hp1=0 ievents=10 isum=50 first=[1020:on_attack_stat:pikachu#1>pikachu#1:5 2000:on_attack_stat:pikachu#1>pikachu#1:5 2940:on_attack_stat:pikachu#1>pikachu#1:5]",
	"ITEM pikachu#1 reaper_cloth start(hp=120 atk=8 def=4 sd=6 ap=10 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=reaper_cloth) result=WIN time=13380 hp0=253 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 ability_shield start(hp=120 atk=8 def=4 sd=6 ap=10 spd=54 pp=0/100 sh=24 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=ability_shield) result=WIN time=13380 hp0=277 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 power_lens start(hp=120 atk=8 def=4 sd=16 ap=10 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=power_lens) result=WIN time=14000 hp0=261 hp1=0 ievents=2 isum=13 first=[4320:reflect_special:pikachu#1>enemy_4:5 8000:reflect_special:pikachu#1>enemy_1:8]",
	"ITEM pikachu#1 pokemonomicon start(hp=120 atk=11 def=4 sd=6 ap=30 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=pokemonomicon) result=WIN time=12200 hp0=260 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 heavy_duty_boots start(hp=120 atk=8 def=16 sd=6 ap=50 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=heavy_duty_boots) result=WIN time=13380 hp0=277 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 aqua_egg start(hp=120 atk=8 def=4 sd=6 ap=0 spd=54 pp=30/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=aqua_egg) result=WIN time=14200 hp0=218 hp1=0 ievents=2 isum=46 first=[4280:cast_pp:pikachu#1>pikachu#1:22 11980:cast_pp:pikachu#1>pikachu#1:24]",
	"ITEM pikachu#1 blue_orb start(hp=120 atk=8 def=4 sd=6 ap=0 spd=64 pp=15/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=blue_orb) result=WIN time=11280 hp0=299 hp1=0 ievents=5 isum=40 first=[2980:chain_lightning:pikachu#1>enemy_2:8 2980:chain_lightning:pikachu#1>enemy_5:8 7260:chain_lightning:pikachu#1>enemy_1:9]",
	"ITEM pikachu#1 scope_lens start(hp=120 atk=8 def=4 sd=6 ap=0 spd=54 pp=15/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=scope_lens) result=WIN time=13380 hp0=253 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 star_dust start(hp=120 atk=8 def=4 sd=16 ap=0 spd=54 pp=15/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=star_dust) result=WIN time=13380 hp0=278 hp1=0 ievents=1 isum=50 first=[5340:cast_shield:pikachu#1>pikachu#1:50]",
	"ITEM pikachu#1 green_orb start(hp=135 atk=8 def=4 sd=6 ap=0 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=green_orb) result=WIN time=13380 hp0=320 hp1=0 ievents=9 isum=52 first=[2000:periodic_heal_area:pikachu#1>pikachu#1:7 4000:periodic_heal_area:pikachu#1>pikachu#1:7 6000:periodic_heal_area:pikachu#1>pikachu#1:7]",
	"ITEM pikachu#1 deep_sea_tooth start(hp=120 atk=15 def=4 sd=6 ap=0 spd=54 pp=15/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=deep_sea_tooth) result=WIN time=12200 hp0=257 hp1=0 ievents=6 isum=45 first=[1100:on_attack_pp:pikachu#1>pikachu#1:5 2160:on_attack_pp:pikachu#1>pikachu#1:5 3220:on_attack_pp:pikachu#1>pikachu#1:5]",
	"ITEM pikachu#1 shiny_charm start(hp=120 atk=8 def=7 sd=6 ap=0 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=shiny_charm) result=WIN time=11380 hp0=303 hp1=0 ievents=1 isum=15 first=[8000:low_hp_protect:enemy_1>pikachu#1:15]",
	"ITEM pikachu#1 xray_vision start(hp=120 atk=8 def=4 sd=6 ap=0 spd=104 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=xray_vision) result=WIN time=13040 hp0=231 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 razor_fang start(hp=120 atk=8 def=4 sd=6 ap=0 spd=64 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=razor_fang) result=WIN time=12200 hp0=263 hp1=0 ievents=9 isum=18000 first=[1020:armor_break_on_hit:pikachu#1>enemy_2:2000 2000:armor_break_on_hit:pikachu#1>enemy_2:2000 2980:armor_break_on_hit:pikachu#1>enemy_2:2000]",
	"ITEM pikachu#1 gracidea_flower start(hp=120 atk=8 def=4 sd=6 ap=0 spd=74 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=gracidea_flower) result=WIN time=14900 hp0=136 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 loaded_dice start(hp=120 atk=8 def=4 sd=9 ap=0 spd=64 pp=0/100 sh=0 rng=1 dodge=0.00 luck=20 types=ELECTRIC,FAIRY items=loaded_dice) result=WIN time=14060 hp0=198 hp1=0 ievents=3 isum=15 first=[2000:splash_attack:pikachu#1>enemy_5:5 3960:splash_attack:pikachu#1>enemy_5:5 4940:splash_attack:pikachu#1>enemy_5:5]",
	"ITEM pikachu#1 punching_glove start(hp=120 atk=11 def=4 sd=6 ap=0 spd=64 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=punching_glove) result=WIN time=11580 hp0=276 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 muscle_band start(hp=120 atk=8 def=7 sd=6 ap=0 spd=64 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=muscle_band) result=WIN time=11800 hp0=270 hp1=0 ievents=8 isum=72 first=[1220:damage_stacks:pikachu#1>pikachu#1:2 1920:damage_stacks:pikachu#1>pikachu#1:4 2440:damage_stacks:pikachu#1>pikachu#1:6]",
	"ITEM pikachu#1 wonder_box start(hp=120 atk=11 def=4 sd=6 ap=0 spd=74 pp=15/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=blue_orb,punching_glove) result=WIN time=11760 hp0=285 hp1=0 ievents=6 isum=28 first=[0:wonder_box:pikachu#1>pikachu#1:0 0:wonder_box:pikachu#1>pikachu#1:0 2780:chain_lightning:pikachu#1>enemy_2:8]",
	"ITEM pikachu#1 smoke_ball start(hp=120 atk=8 def=4 sd=6 ap=0 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=smoke_ball) result=WIN time=10820 hp0=242 hp1=0 ievents=1 isum=70 first=[5300:low_hp_smoke:pikachu#1>pikachu#1:70]",
	"ITEM pikachu#1 wide_lens start(hp=120 atk=8 def=4 sd=9 ap=0 spd=54 pp=0/100 sh=0 rng=3 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=wide_lens) result=WIN time=17400 hp0=132 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 razor_claw start(hp=120 atk=11 def=4 sd=6 ap=0 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=razor_claw) result=WIN time=12420 hp0=267 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 safety_goggles start(hp=120 atk=8 def=7 sd=6 ap=0 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=safety_goggles) result=WIN time=13380 hp0=261 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 kings_rock start(hp=220 atk=8 def=4 sd=6 ap=0 spd=54 pp=0/100 sh=44 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=kings_rock) result=WIN time=13380 hp0=397 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 sticky_barb start(hp=135 atk=8 def=10 sd=6 ap=0 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=sticky_barb) result=WIN time=11420 hp0=264 hp1=0 ievents=8 isum=40 first=[740:retaliate_melee:pikachu#1>enemy_5:5 1220:retaliate_melee:pikachu#1>enemy_2:5 1920:retaliate_melee:pikachu#1>enemy_5:5]",
	"ITEM pikachu#1 protective_pads start(hp=120 atk=14 def=4 sd=6 ap=0 spd=54 pp=0/100 sh=60 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=protective_pads) result=WIN time=12380 hp0=316 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 max_revive start(hp=120 atk=8 def=4 sd=6 ap=0 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=max_revive) result=WIN time=13380 hp0=253 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 assault_vest start(hp=120 atk=8 def=4 sd=46 ap=0 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=assault_vest) result=WIN time=13380 hp0=269 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 shell_bell start(hp=120 atk=13 def=4 sd=11 ap=0 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=shell_bell) result=WIN time=12900 hp0=299 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 poke_doll start(hp=120 atk=8 def=7 sd=9 ap=0 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=poke_doll) result=WIN time=13380 hp0=287 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 red_orb start(hp=120 atk=18 def=4 sd=6 ap=0 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=red_orb) result=WIN time=11800 hp0=263 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 flame_orb start(hp=120 atk=21 def=7 sd=6 ap=0 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=flame_orb) result=WIN time=12480 hp0=205 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 rocky_helmet start(hp=120 atk=8 def=29 sd=6 ap=0 spd=54 pp=0/100 sh=0 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=rocky_helmet) result=WIN time=13380 hp0=287 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 friend_bow start(hp=120 atk=8 def=4 sd=6 ap=0 spd=54 pp=0/100 sh=30 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY,NORMAL items=friend_bow) result=WIN time=13380 hp0=283 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 black_belt start(hp=120 atk=8 def=4 sd=6 ap=0 spd=54 pp=0/100 sh=15 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=black_belt) result=WIN time=13380 hp0=268 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 mach_ribbon start(hp=120 atk=8 def=4 sd=6 ap=0 spd=64 pp=0/100 sh=15 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=mach_ribbon) result=WIN time=13260 hp0=267 hp1=0 ievents=4 isum=80 first=[3000:periodic_stat:pikachu#1>pikachu#1:20 6000:periodic_stat:pikachu#1>pikachu#1:20 9000:periodic_stat:pikachu#1>pikachu#1:20]",
	"ITEM pikachu#1 explosive_band start(hp=120 atk=11 def=4 sd=6 ap=0 spd=54 pp=0/100 sh=50 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=explosive_band) result=WIN time=11100 hp0=324 hp1=0 ievents=1 isum=25 first=[4320:shield_explode:pikachu#1>pikachu#1:25]",
	"ITEM pikachu#1 twist_band start(hp=120 atk=8 def=4 sd=26 ap=0 spd=54 pp=0/100 sh=50 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=twist_band) result=WIN time=13380 hp0=314 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 lucky_ribbon start(hp=120 atk=8 def=4 sd=6 ap=50 spd=54 pp=0/100 sh=15 rng=1 dodge=0.15 luck=20 types=ELECTRIC,FAIRY items=lucky_ribbon) result=WIN time=13500 hp0=247 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 big_eater_belt start(hp=170 atk=8 def=4 sd=6 ap=0 spd=54 pp=0/100 sh=15 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=big_eater_belt) result=WIN time=13380 hp0=318 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 cover_band start(hp=120 atk=8 def=16 sd=6 ap=0 spd=54 pp=0/100 sh=50 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=cover_band) result=WIN time=13380 hp0=327 hp1=0 ievents=0 isum=0 first=[]",
	"ITEM pikachu#1 efficient_bandanna start(hp=120 atk=8 def=4 sd=6 ap=0 spd=54 pp=15/85 sh=15 rng=1 dodge=0.00 luck=0 types=ELECTRIC,FAIRY items=efficient_bandanna) result=WIN time=14200 hp0=233 hp1=0 ievents=0 isum=0 first=[]",
	"PROC soul_dew seed=1 holder=pikachu#1 result=WIN time=13340 hp0=223 hp1=0 ievents=13 isum=65 first=[1000:periodic_stat:pikachu#1>pikachu#1:5 2000:periodic_stat:pikachu#1>pikachu#1:5 3000:periodic_stat:pikachu#1>pikachu#1:5 4000:periodic_stat:pikachu#1>pikachu#1:5]",
	"PROC upgrade seed=1 holder=pikachu#1 result=WIN time=12920 hp0=257 hp1=0 ievents=10 isum=50 first=[1020:on_attack_stat:pikachu#1>pikachu#1:5 2000:on_attack_stat:pikachu#1>pikachu#1:5 2940:on_attack_stat:pikachu#1>pikachu#1:5 3840:on_attack_stat:pikachu#1>pikachu#1:5]",
	"PROC reaper_cloth seed=5 holder=pikachu#1 result=WIN time=13800 hp0=187 hp1=0 ievents=1 isum=75 first=[5340:ability_crit:pikachu#1>enemy_0:75]",
	"PROC power_lens seed=1 holder=pikachu#1 result=WIN time=14000 hp0=261 hp1=0 ievents=2 isum=13 first=[4320:reflect_special:pikachu#1>enemy_4:5 8000:reflect_special:pikachu#1>enemy_1:8]",
	"PROC pokemonomicon seed=1 holder=geodude#1 result=WIN time=13720 hp0=252 hp1=0 ievents=0 isum=0 first=[]",
	"PROC aqua_egg seed=1 holder=pikachu#1 result=WIN time=14200 hp0=218 hp1=0 ievents=2 isum=46 first=[4280:cast_pp:pikachu#1>pikachu#1:22 11980:cast_pp:pikachu#1>pikachu#1:24]",
	"PROC blue_orb seed=1 holder=pikachu#1 result=WIN time=11280 hp0=299 hp1=0 ievents=5 isum=40 first=[2980:chain_lightning:pikachu#1>enemy_2:8 2980:chain_lightning:pikachu#1>enemy_5:8 7260:chain_lightning:pikachu#1>enemy_1:9 7260:chain_lightning:pikachu#1>enemy_5:8]",
	"PROC scope_lens seed=1 holder=geodude#1 result=WIN time=13200 hp0=256 hp1=0 ievents=4 isum=40 first=[2440:crit_pp_steal:geodude#1>enemy_2:10 3660:crit_pp_steal:geodude#1>enemy_2:10 4880:crit_pp_steal:geodude#1>enemy_2:10 10380:crit_pp_steal:geodude#1>enemy_4:10]",
	"PROC star_dust seed=1 holder=pikachu#1 result=WIN time=13380 hp0=278 hp1=0 ievents=1 isum=50 first=[5340:cast_shield:pikachu#1>pikachu#1:50]",
	"PROC green_orb seed=1 holder=pikachu#1 result=WIN time=13380 hp0=320 hp1=0 ievents=9 isum=52 first=[2000:periodic_heal_area:pikachu#1>pikachu#1:7 4000:periodic_heal_area:pikachu#1>pikachu#1:7 6000:periodic_heal_area:pikachu#1>pikachu#1:7 8000:periodic_heal_area:pikachu#1>zubat#1:3]",
	"PROC deep_sea_tooth seed=1 holder=pikachu#1 result=WIN time=12200 hp0=257 hp1=0 ievents=6 isum=45 first=[1100:on_attack_pp:pikachu#1>pikachu#1:5 2160:on_attack_pp:pikachu#1>pikachu#1:5 3220:on_attack_pp:pikachu#1>pikachu#1:5 6140:on_attack_pp:pikachu#1>pikachu#1:5]",
	"PROC shiny_charm seed=4 holder=zubat#1 result=WIN time=15300 hp0=195 hp1=0 ievents=0 isum=0 first=[]",
	"PROC razor_fang seed=1 holder=pikachu#1 result=WIN time=12200 hp0=263 hp1=0 ievents=9 isum=18000 first=[1020:armor_break_on_hit:pikachu#1>enemy_2:2000 2000:armor_break_on_hit:pikachu#1>enemy_2:2000 2980:armor_break_on_hit:pikachu#1>enemy_2:2000 3960:armor_break_on_hit:pikachu#1>enemy_2:2000]",
	"PROC loaded_dice seed=1 holder=pikachu#1 result=WIN time=14060 hp0=198 hp1=0 ievents=3 isum=15 first=[2000:splash_attack:pikachu#1>enemy_5:5 3960:splash_attack:pikachu#1>enemy_5:5 4940:splash_attack:pikachu#1>enemy_5:5]",
	"PROC muscle_band seed=1 holder=pikachu#1 result=WIN time=11800 hp0=270 hp1=0 ievents=8 isum=72 first=[1220:damage_stacks:pikachu#1>pikachu#1:2 1920:damage_stacks:pikachu#1>pikachu#1:4 2440:damage_stacks:pikachu#1>pikachu#1:6 3240:damage_stacks:pikachu#1>pikachu#1:8]",
	"PROC wonder_box seed=1 holder=pikachu#1 result=WIN time=11760 hp0=285 hp1=0 ievents=6 isum=28 first=[0:wonder_box:pikachu#1>pikachu#1:0 0:wonder_box:pikachu#1>pikachu#1:0 2780:chain_lightning:pikachu#1>enemy_2:8 2780:chain_lightning:pikachu#1>enemy_5:8]",
	"PROC smoke_ball seed=1 holder=zubat#1 result=WIN time=13380 hp0=253 hp1=0 ievents=0 isum=0 first=[]",
	"PROC sticky_barb seed=1 holder=pikachu#1 result=WIN time=11420 hp0=264 hp1=0 ievents=8 isum=40 first=[740:retaliate_melee:pikachu#1>enemy_5:5 1220:retaliate_melee:pikachu#1>enemy_2:5 1920:retaliate_melee:pikachu#1>enemy_5:5 2440:retaliate_melee:pikachu#1>enemy_2:5]",
	"PROC max_revive seed=6 holder=zubat#1 result=WIN time=13140 hp0=172 hp1=0 ievents=1 isum=50 first=[5220:resurrect:enemy_0>zubat#1:50]",
	"PROC black_belt seed=1 holder=geodude#1 result=WIN time=13720 hp0=262 hp1=0 ievents=3 isum=6 first=[2440:crit_shield:geodude#1>geodude#1:2 3660:crit_shield:geodude#1>geodude#1:2 4880:crit_shield:geodude#1>geodude#1:2]",
	"PROC mach_ribbon seed=1 holder=pikachu#1 result=WIN time=13260 hp0=267 hp1=0 ievents=4 isum=80 first=[3000:periodic_stat:pikachu#1>pikachu#1:20 6000:periodic_stat:pikachu#1>pikachu#1:20 9000:periodic_stat:pikachu#1>pikachu#1:20 12000:periodic_stat:pikachu#1>pikachu#1:20]",
	"PROC explosive_band seed=1 holder=pikachu#1 result=WIN time=11100 hp0=324 hp1=0 ievents=1 isum=25 first=[4320:shield_explode:pikachu#1>pikachu#1:25]",
	"PROC cover_band seed=6 holder=gastly#1 result=WIN time=13140 hp0=189 hp1=0 ievents=1 isum=30 first=[5220:cover_ally:zubat#1>gastly#1:30]",
	"ROW none start: zubat#1(sh=0 spd=67 pp=0/100 safe=0) pikachu#1(sh=0 spd=54 pp=0/100 safe=0) geodude#1(sh=0 spd=39 pp=0/100 safe=0) gastly#1(sh=0 spd=60 pp=0/90 safe=0) enemy_0(sh=0 spd=43 pp=0/100 safe=0) enemy_1(sh=0 spd=63 pp=0/50 safe=0) | result=WIN time=10240 hp0=208 hp1=0 ievents=0",
	"ROW ability_shield start: zubat#1(sh=10 spd=67 pp=0/100 safe=5000) pikachu#1(sh=12 spd=54 pp=0/100 safe=5000) geodude#1(sh=14 spd=39 pp=0/100 safe=5000) gastly#1(sh=0 spd=60 pp=0/90 safe=0) enemy_0(sh=0 spd=43 pp=0/100 safe=0) enemy_1(sh=0 spd=63 pp=0/50 safe=0) | result=WIN time=10240 hp0=235 hp1=0 ievents=2",
	"ROW gracidea_flower start: zubat#1(sh=0 spd=87 pp=0/100 safe=0) pikachu#1(sh=0 spd=74 pp=0/100 safe=0) geodude#1(sh=0 spd=59 pp=0/100 safe=0) gastly#1(sh=0 spd=60 pp=0/90 safe=0) enemy_0(sh=0 spd=43 pp=0/100 safe=0) enemy_1(sh=0 spd=63 pp=0/50 safe=0) | result=WIN time=9580 hp0=210 hp1=0 ievents=0",
	"ROW efficient_bandanna start: zubat#1(sh=0 spd=67 pp=0/85 safe=0) pikachu#1(sh=15 spd=54 pp=15/85 safe=0) geodude#1(sh=0 spd=39 pp=0/85 safe=0) gastly#1(sh=0 spd=60 pp=0/90 safe=0) enemy_0(sh=0 spd=43 pp=0/100 safe=0) enemy_1(sh=0 spd=63 pp=0/50 safe=0) | result=WIN time=7180 hp0=246 hp1=0 ievents=0",
	"ROW kings_rock start: zubat#1(sh=0 spd=67 pp=0/100 safe=0) pikachu#1(sh=32 spd=54 pp=0/100 safe=0) geodude#1(sh=0 spd=39 pp=0/100 safe=0) gastly#1(sh=0 spd=60 pp=0/90 safe=0) enemy_0(sh=0 spd=43 pp=0/100 safe=0) enemy_1(sh=0 spd=63 pp=0/50 safe=0) | result=WIN time=10240 hp0=326 hp1=0 ievents=0",
	"OVERLAY blue_orb now=2980 n=2 CHAIN|blue_orb|(432.0,196.0)|a=1.000|#ffb347 CHAIN|blue_orb|(528.0,196.0)|a=1.000|#ffb347",
	"OVERLAY blue_orb now=3200 n=2 CHAIN|blue_orb|(432.0,189.6)|a=0.756|#ffb347 CHAIN|blue_orb|(528.0,189.6)|a=0.756|#ffb347",
	"OVERLAY blue_orb now=3880 n=2 CHAIN|blue_orb|(432.0,170.0)|a=0.000|#ffb347 CHAIN|blue_orb|(528.0,170.0)|a=0.000|#ffb347",
	"OVERLAY blue_orb now=3881 n=0 ",
	"OVERLAY blue_orb now=7980 n=2 CHAIN|blue_orb|(336.0,12.0)|a=0.200|#ffb347 CHAIN|blue_orb|(528.0,175.2)|a=0.200|#ffb347",
	"OVERLAY blue_orb now=8500 n=0 ",
	"WONDER seed=1 item_rng_seed=9101 pikachu=blue_orb,punching_glove zubat=kings_rock,soul_dew,heavy_duty_boots unit_items=wonder_box pik_stats(hp=60 atk=8 sd=2 ap=0 spd=74 sh=0 pp=15)",
	"WONDER seed=2 item_rng_seed=9102 pikachu=gracidea_flower,shell_bell zubat=kings_rock,power_lens,max_revive unit_items=wonder_box pik_stats(hp=60 atk=10 sd=7 ap=0 spd=74 sh=0 pp=0)",
	"WONDER seed=3 item_rng_seed=9103 pikachu=wide_lens,shell_bell zubat=kings_rock,star_dust,loaded_dice unit_items=wonder_box pik_stats(hp=60 atk=10 sd=10 ap=0 spd=54 sh=0 pp=0)",
	"WONDER seed=42 item_rng_seed=9142 pikachu=shell_bell,sticky_barb zubat=kings_rock,loaded_dice,xray_vision unit_items=wonder_box pik_stats(hp=75 atk=10 sd=7 ap=0 spd=54 sh=0 pp=0)",
	"WONDER seed=7001 item_rng_seed=16101 pikachu=punching_glove,deep_sea_tooth zubat=kings_rock,pokemonomicon,upgrade unit_items=wonder_box pik_stats(hp=60 atk=15 sd=2 ap=0 spd=64 sh=0 pp=15)",
	"GRANT board=0 plain={\"DRAGON\":1,\"ELECTRIC\":1,\"FAIRY\":1,\"FIELD\":1,\"FIRE\":1,\"WATER\":1} granted={\"DRAGON\":1,\"ELECTRIC\":1,\"FAIRY\":1,\"FIELD\":1,\"FIRE\":1,\"WATER\":1} entity_types=charmander#1=DRAGON/FIRE squirtle#1=WATER/FIELD pikachu#1=ELECTRIC/FAIRY enemy_0=FIGHTING/HUMAN",
	"GRANT board=1 plain={\"DRAGON\":1,\"ELECTRIC\":1,\"FAIRY\":1,\"FIELD\":1,\"FIRE\":1,\"WATER\":1} granted={\"DRAGON\":1,\"ELECTRIC\":1,\"FAIRY\":1,\"FIELD\":1,\"FIRE\":1,\"WATER\":2} entity_types=charmander#1=DRAGON/FIRE/WATER squirtle#1=WATER/FIELD pikachu#1=ELECTRIC/FAIRY enemy_0=FIGHTING/HUMAN",
	"GRANT board=2 plain={\"DRAGON\":1,\"FIELD\":1,\"FIRE\":1,\"WATER\":1} granted={\"DRAGON\":1,\"FIELD\":1,\"FIRE\":1,\"WATER\":2} entity_types=charmander#1=DRAGON/FIRE/WATER charmander#2=DRAGON/FIRE/WATER squirtle#1=WATER/FIELD enemy_0=FIGHTING/HUMAN",
	"GRANT board=3 plain={\"DRAGON\":1,\"FIRE\":1,\"FLORA\":1,\"GRASS\":1,\"POISON\":1} granted={\"DRAGON\":1,\"FIRE\":1,\"FLORA\":1,\"GRASS\":1,\"POISON\":1,\"WATER\":1} entity_types=charmander#1=DRAGON/FIRE/WATER charmander#2=DRAGON/FIRE bulbasaur#1=GRASS/POISON/FLORA enemy_0=FIGHTING/HUMAN",
	"GRANT board=4 plain={\"FIGHTING\":1,\"HUMAN\":2,\"PSYCHIC\":1} granted={\"FIGHTING\":1,\"HUMAN\":2,\"ICE\":1,\"NORMAL\":1,\"PSYCHIC\":1} entity_types=machop#1=FIGHTING/HUMAN/ICE/NORMAL abra#1=PSYCHIC/HUMAN enemy_0=FIGHTING/HUMAN",
	"GRANT board=5 plain={\"DARK\":1,\"FIELD\":1,\"GROUND\":1,\"MONSTER\":1,\"NORMAL\":1,\"ROCK\":2} granted={\"DARK\":1,\"ELECTRIC\":1,\"FAIRY\":1,\"FIELD\":1,\"FOSSIL\":1,\"GROUND\":1,\"MONSTER\":1,\"NORMAL\":1,\"ROCK\":2} entity_types=geodude#1=GROUND/ROCK/FOSSIL larvitar#1=DARK/MONSTER/ROCK/FAIRY/ELECTRIC eevee#1=NORMAL/FIELD enemy_0=FIGHTING/HUMAN",
	"MAIN none placed=bulbasaur,charmander,nest,pikachu entities=pikachu: bulbasaur: charmander: nest: enemy_0: enemy_1: counts={\"DRAGON\":1,\"ELECTRIC\":1,\"FAIRY\":1,\"FIRE\":1,\"FLORA\":1,\"GRASS\":1,\"POISON\":1} result=WIN time=5340 hp0=298 hp1=0 ievents=0 first=[] | plain_main result=WIN time=5340 hp0=298",
	"MAIN blue_orb+kings_rock placed=bulbasaur,charmander,nest,pikachu entities=pikachu: bulbasaur:blue_orb charmander:kings_rock nest: enemy_0: enemy_1: counts={\"DRAGON\":1,\"ELECTRIC\":1,\"FAIRY\":1,\"FIRE\":1,\"FLORA\":1,\"GRASS\":1,\"POISON\":1} result=WIN time=4280 hp0=400 hp1=0 ievents=2 first=[3020:chain_lightning:bulbasaur>enemy_0:5 3020:chain_lightning:bulbasaur>enemy_1:9] | plain_main result=WIN time=5340 hp0=398",
	"MAIN red_orb+muscle_band placed=bulbasaur,charmander,nest,pikachu entities=pikachu: bulbasaur:red_orb charmander: nest:muscle_band enemy_0: enemy_1: counts={\"DRAGON\":1,\"ELECTRIC\":1,\"FAIRY\":1,\"FIRE\":1,\"FLORA\":1,\"GRASS\":1,\"POISON\":1} result=WIN time=4280 hp0=300 hp1=0 ievents=0 first=[] | plain_main result=WIN time=4280 hp0=300",
	"MAIN water_stone+charcoal placed=bulbasaur,charmander,nest,pikachu entities=pikachu: bulbasaur: charmander:water_stone,charcoal nest: enemy_0: enemy_1: counts={\"DRAGON\":1,\"ELECTRIC\":1,\"FAIRY\":1,\"FIRE\":1,\"FLORA\":1,\"GRASS\":1,\"POISON\":1,\"WATER\":1} result=WIN time=4800 hp0=298 hp1=0 ievents=0 first=[] | plain_main result=WIN time=4800 hp0=298",
	"MAIN wonder_box placed=bulbasaur,charmander,nest,pikachu entities=pikachu: bulbasaur:blue_orb,punching_glove charmander: nest: enemy_0: enemy_1: counts={\"DRAGON\":1,\"ELECTRIC\":1,\"FAIRY\":1,\"FIRE\":1,\"FLORA\":1,\"GRASS\":1,\"POISON\":1} result=WIN time=3840 hp0=300 hp1=0 ievents=2 first=[0:wonder_box:bulbasaur>bulbasaur:0 0:wonder_box:bulbasaur>bulbasaur:0] | plain_main result=WIN time=5340 hp0=298",
	"MAIN shiny_charm+max_revive placed=bulbasaur,charmander,nest,pikachu entities=pikachu: bulbasaur:shiny_charm,max_revive charmander:max_revive nest: enemy_0: enemy_1: counts={\"DRAGON\":1,\"ELECTRIC\":1,\"FAIRY\":1,\"FIRE\":1,\"FLORA\":1,\"GRASS\":1,\"POISON\":1} result=WIN time=5340 hp0=298 hp1=0 ievents=0 first=[] | plain_main result=WIN time=5340 hp0=298",
]


func check(ok: bool, message: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error("FAIL: " + message)

# Reproduce the reference print arguments without normalising whitespace.
func _gold(parts: Array) -> void:
	var line: String = ""
	for part in parts:
		line += str(part)
	print(line)
	check(line in GOLDENS, "Golden mismatch: " + line)
	seen_goldens[line] = true

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	root.size = Vector2i(1920, 1080)
	root.content_scale_size = Vector2i(1920, 1080)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	await process_frame
	for path in PINS:
		check(FileAccess.get_sha256("res://" + str(path)) == PINS[path], "SHA-256 " + str(path))
	cfg = ItemEffectsData.load_config()
	check(not cfg.is_empty() and ItemEffectsData.validate(cfg), "Valid item effects data")
	if not cfg.is_empty():
		evo = EvolutionData.load_config()
		syn = SynergyModel.load_config()
		_data_checks()
		_equivalence()
		_per_item()
		_procs()
		_rows()
		_overlay_goldens()
		_wonder_box()
		_grants()
		await _overlay_checks()
		await _main_goldens()
		for line in GOLDENS:
			check(seen_goldens.has(line), "Expected reference line reproduced: " + str(line))
	EmeraData.active_params = {}
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)

func _configure(c: CombatModel) -> void:
	c.star_stats = evo.get("star_stats", {})
	c.star_no_merge = evo.get("no_merge", [])
	c.star_max_stars = int(evo.get("max_stars", 3))
	c.use_synergies = true
	c.synergy_config = syn
	c.synergy_context = {"ground_depth": 0}

func _hp(c: CombatModel, team: int) -> int:
	var s := 0
	for e in c.entities:
		if e.team == team:
			s += maxi(0, e.hp)
	return s

func _species() -> Array[String]:
	var stats := CombatData.load_stats()
	var out: Array[String] = []
	for k in stats:
		if bool(stats[k].get("enabled", true)) and not bool(stats[k].get("passive", false)):
			out.append(str(k))
	out.sort()
	return out

func _random_fight(r: RandomNumberGenerator, species: Array[String], with_items: bool, neutral: Array[String]) -> Array:
	var players: Array[UnitData] = []
	var used := {}
	var n := r.randi_range(1, 6)
	for i in range(n):
		var sp: String = species[r.randi_range(0, species.size() - 1)]
		var x := r.randi_range(0, 7)
		var y := r.randi_range(1, 3)
		var key := "%d,%d" % [x, y]
		if used.has(key):
			continue
		used[key] = true
		var u := UnitData.new("%s#%d" % [sp, i], sp.capitalize(), "Common", r.randi_range(1, 3), x, y)
		if with_items:
			var k := r.randi_range(0, 3)
			for j in range(k):
				var it: String = neutral[r.randi_range(0, neutral.size() - 1)]
				if it not in u.items:
					u.items.append(it)
		players.append(u)
	var enemies: Array = []
	used.clear()
	var m := r.randi_range(1, 6)
	for i in range(m):
		var sp: String = species[r.randi_range(0, species.size() - 1)]
		var x := r.randi_range(0, 7)
		var y := r.randi_range(1, 3)
		var key := "%d,%d" % [x, y]
		if used.has(key):
			continue
		used[key] = true
		var d := {"species": sp, "x": x, "y": y, "stars": r.randi_range(1, 3)}
		if with_items:
			var its: Array = []
			for j in range(r.randi_range(0, 2)):
				var it: String = neutral[r.randi_range(0, neutral.size() - 1)]
				if it not in its:
					its.append(it)
			d["items"] = its
		enemies.append(d)
	return [players, enemies]

func _equivalence() -> void:
	var species := _species()
	var neutral: Array[String] = []
	for id in cfg.items:
		var st := str(cfg.items[id].status)
		if st == "stats_only" or st == "base":
			neutral.append(str(id))
	_gold(["EQ neutral items (", neutral.size(), "): ", ",".join(neutral)])
	for with_items in [false, true]:
		var r := RandomNumberGenerator.new()
		r.seed = 777 if not with_items else 778
		var same := 0
		var total := 0
		var digest := 0
		for k in range(300):
			var f := _random_fight(r, species, with_items, neutral)
			var seed := 1 + k
			var a := CombatModel.new(seed, true)
			_configure(a)
			a.setup(f[0], f[1])
			a.run_until_finished(CombatData.LIMIT)
			var b := ItemCombatModel.new(seed, true)
			b.effects_config = cfg
			_configure(b)
			b.setup(f[0], f[1])
			b.run_until_finished(CombatData.LIMIT)
			total += 1
			var eq := JSON.stringify(a.events) == JSON.stringify(b.events) and a.result == b.result and a.time_ms == b.time_ms and b.item_events.is_empty()
			check(eq, "Base event equivalence %s seed %d" % [with_items, seed])
			if eq:
				same += 1
			else:
				print("EQ DIFF k=", k)
			digest = (digest * 31 + a.events.size() + a.time_ms) % 1000000007
		_gold(["EQ with_items=", with_items, " same=", same, "/", total, " digest=", digest])
		check(same == total, "equivalence")

const S_PLAYERS := [["zubat", 1, 1, 1], ["pikachu", 3, 1, 2], ["geodude", 5, 1, 1], ["gastly", 2, 2, 1], ["bulbasaur", 4, 2, 1], ["squirtle", 6, 2, 1]]
const S_ENEMIES := [["charmander", 1, 1, 2], ["litwick", 3, 1, 1], ["larvitar", 5, 1, 1], ["horsea", 2, 2, 1], ["abra", 4, 2, 1], ["machop", 6, 2, 1]]

func _scenario(holder: String, items: Array, enemy_holder: int = -1, enemy_items: Array = [], seed: int = 1) -> ItemCombatModel:
	var c := ItemCombatModel.new(seed, true)
	c.effects_config = cfg
	_configure(c)
	var players: Array[UnitData] = []
	for d in S_PLAYERS:
		var u := UnitData.new("%s#1" % d[0], str(d[0]).capitalize(), "Common", int(d[3]), int(d[1]), int(d[2]))
		if u.id == holder:
			for it in items:
				u.items.append(str(it))
		players.append(u)
	var enemies: Array = []
	for i in range(S_ENEMIES.size()):
		var d: Array = S_ENEMIES[i]
		var def := {"species": d[0], "x": d[1], "y": d[2], "stars": d[3]}
		if i == enemy_holder:
			def["items"] = enemy_items
		enemies.append(def)
	c.setup(players, enemies)
	return c

func _run_fight(c: CombatModel) -> void:
	var guard := 0
	while not c.finished and guard < 5000:
		c.step(20)
		guard += 1

func _ev_str(ev: Dictionary) -> String:
	return "%d:%s:%s>%s:%d" % [int(ev.t), str(ev.op), str(ev.src), str(ev.dst), int(ev.amount)]

func _per_item() -> void:
	var base := _scenario("", [])
	_run_fight(base)
	_gold(["ITEM none result=", base.result, " time=", base.time_ms, " hp0=", _hp(base, 0), " hp1=", _hp(base, 1)])
	var holders: Array[String] = ["pikachu#1"]
	for holder in holders:
		for id in cfg.items:
			var c := _scenario(holder, [id])
			var start := c._entity_by_id(holder)
			var s0 := "hp=%d atk=%d def=%d sd=%d ap=%d spd=%d pp=%d/%d sh=%d rng=%d dodge=%.2f luck=%d types=%s items=%s" % [start.max_hp, start.atk, start.def, start.spe_def, start.ap, start.speed, start.pp, start.max_pp, start.shield, start.range, start.dodge, start.luck_bonus, ",".join(start.types), ",".join(start.items)]
			_run_fight(c)
			var firsts: Array[String] = []
			for i in range(mini(3, c.item_events.size())):
				firsts.append(_ev_str(c.item_events[i]))
			var sum := 0
			for ev in c.item_events:
				sum += int(ev.amount)
			_gold(["ITEM ", holder, " ", id, " start(", s0, ") result=", c.result, " time=", c.time_ms, " hp0=", _hp(c, 0), " hp1=", _hp(c, 1), " ievents=", c.item_events.size(), " isum=", sum, " first=[", " ".join(firsts), "]"])

func _wonder_box() -> void:
	for seed in [1, 2, 3, 42, 7001]:
		var c := ItemCombatModel.new(seed, true)
		c.effects_config = cfg
		_configure(c)
		var u := UnitData.new("pikachu#1", "Pikachu", "Common", 1, 3, 1)
		u.items.append("wonder_box")
		var players: Array[UnitData] = [u]
		var u2 := UnitData.new("zubat#1", "Zubat", "Common", 1, 1, 1)
		u2.items.append("wonder_box")
		u2.items.append("kings_rock")
		players.append(u2)
		c.setup(players, [{"species": "machop", "x": 3, "y": 1}])
		var e0 := c._entity_by_id("pikachu#1")
		var e1 := c._entity_by_id("zubat#1")
		check(u.items == ["wonder_box"], "Wonder preserves player item")
		check(u2.items == ["wonder_box", "kings_rock"], "Wonder preserves second player items")
		check(e0.items.size() == 2 and e1.items.size() == 3, "Wonder respects capacity")
		check("wonder_box" not in e0.items and "wonder_box" not in e1.items, "Wonder replaced only in combat")
		check(int(c.item_rng.seed) == int(seed) + 9100, "Wonder RNG seed")
		_gold(["WONDER seed=", seed, " item_rng_seed=", c.item_rng.seed, " pikachu=", ",".join(e0.items), " zubat=", ",".join(e1.items), " unit_items=", ",".join(u.items), " pik_stats(hp=", e0.max_hp, " atk=", e0.atk, " sd=", e0.spe_def, " ap=", e0.ap, " spd=", e0.speed, " sh=", e0.shield, " pp=", e0.pp, ")"])

func _grants() -> void:
	var boards := [
		[["charmander#1", 1, 1, []], ["squirtle#1", 2, 1, []], ["pikachu#1", 3, 1, []]],
		[["charmander#1", 1, 1, ["water_stone"]], ["squirtle#1", 2, 1, []], ["pikachu#1", 3, 1, []]],
		[["charmander#1", 1, 1, ["water_stone"]], ["charmander#2", 2, 1, ["water_stone"]], ["squirtle#1", 3, 1, []]],
		[["charmander#1", 1, 1, ["water_stone"]], ["charmander#2", 2, 1, ["fire_stone"]], ["bulbasaur#1", 3, 1, ["leaf_stone"]]],
		[["machop#1", 1, 1, ["ice_stone", "friend_bow"]], ["abra#1", 2, 1, ["dawn_stone"]], ["gastly#1", 3, 0, ["dusk_stone"]]],
		[["geodude#1", 1, 1, ["old_amber"]], ["larvitar#1", 2, 1, ["moon_stone", "thunder_stone"]], ["eevee#1", 3, 1, ["friend_bow"]]]]
	for i in range(boards.size()):
		var units: Array[UnitData] = []
		for b in boards[i]:
			var u := UnitData.new(str(b[0]), str(b[0]).split("#")[0].capitalize(), "Common", 1, int(b[1]), int(b[2]))
			for it in b[3]:
				u.items.append(str(it))
			units.append(u)
		var plain := SynergyModel.compute_counts(units, syn)
		var granted := ItemCombatModel.compute_counts(units, syn, cfg)
		check(granted == ItemEffectsData.compute_counts(units, syn, cfg), "Grant-aware count helper board %d" % i)
		var stripped: Array[UnitData] = []
		for original in units:
			stripped.append(UnitData.new(original.id, original.id, "Common", original.stars, original.position_x, original.position_y))
		check(ItemEffectsData.compute_counts(stripped, syn, cfg) == plain, "No-grant counts board %d" % i)
		var c := ItemCombatModel.new(1, true)
		c.effects_config = cfg
		_configure(c)
		c.setup(units, [{"species": "machop", "x": 3, "y": 1}])
		var types: Array[String] = []
		for e in c.entities:
			types.append("%s=%s" % [e.id, "/".join(e.types)])
		_gold(["GRANT board=", i, " plain=", JSON.stringify(plain), " granted=", JSON.stringify(granted), " entity_types=", " ".join(types)])

func _procs() -> void:
	var cases: Array = [
		["soul_dew", 1, "pikachu#1"],
		["upgrade", 1, "pikachu#1"],
		["reaper_cloth", 5, "pikachu#1"],
		["power_lens", 1, "pikachu#1"],
		["pokemonomicon", 1, "geodude#1"],
		["aqua_egg", 1, "pikachu#1"],
		["blue_orb", 1, "pikachu#1"],
		["scope_lens", 1, "geodude#1"],
		["star_dust", 1, "pikachu#1"],
		["green_orb", 1, "pikachu#1"],
		["deep_sea_tooth", 1, "pikachu#1"],
		["shiny_charm", 4, "zubat#1"],
		["razor_fang", 1, "pikachu#1"],
		["loaded_dice", 1, "pikachu#1"],
		["muscle_band", 1, "pikachu#1"],
		["wonder_box", 1, "pikachu#1"],
		["smoke_ball", 1, "zubat#1"],
		["sticky_barb", 1, "pikachu#1"],
		["max_revive", 6, "zubat#1"],
		["black_belt", 1, "geodude#1"],
		["mach_ribbon", 1, "pikachu#1"],
		["explosive_band", 1, "pikachu#1"],
		["cover_band", 6, "gastly#1"],
	]
	for row in cases:
		var id: String = str(row[0])
		var seed: int = int(row[1])
		var holder: String = str(row[2])
		var c: ItemCombatModel = _scenario(holder, [id], -1, [], seed)
		_run_fight(c)
		var evs: Array[String] = []
		for i in range(mini(4, c.item_events.size())):
			evs.append(_ev_str(c.item_events[i]))
		var sum: int = 0
		for ev in c.item_events:
			sum += int(ev.amount)
		_gold(["PROC ", id, " seed=", seed, " holder=", holder, " result=", c.result, " time=", c.time_ms, " hp0=", _hp(c, 0), " hp1=", _hp(c, 1), " ievents=", c.item_events.size(), " isum=", sum, " first=[", " ".join(evs), "]"])
	for id in ["old_amber", "dawn_stone", "water_stone", "ability_shield", "red_orb"]:
		var c: ItemCombatModel = _scenario("pikachu#1", [id])
		_run_fight(c)
		check(c.item_events.is_empty(), "No item proc for " + str(id))

func _rows() -> void:
	# row board: zubat(2,1) pikachu(3,1) geodude(4,1) + gastly(3,2); holder pikachu
	for id in ["", "ability_shield", "gracidea_flower", "efficient_bandanna", "kings_rock"]:
		var c := ItemCombatModel.new(1, true)
		c.effects_config = cfg
		_configure(c)
		var players: Array[UnitData] = []
		for d in [["zubat", 2, 1], ["pikachu", 3, 1], ["geodude", 4, 1], ["gastly", 3, 2]]:
			var u := UnitData.new("%s#1" % d[0], str(d[0]).capitalize(), "Common", 1, int(d[1]), int(d[2]))
			if u.id == "pikachu#1" and id != "":
				u.items.append(id)
			players.append(u)
		c.setup(players, [{"species": "machop", "x": 3, "y": 1}, {"species": "abra", "x": 4, "y": 1}])
		var rows: Array[String] = []
		for e in c.entities:
			rows.append("%s(sh=%d spd=%d pp=%d/%d safe=%d)" % [e.id, e.shield, e.speed, e.pp, e.max_pp, e.safeguard_until])
		_run_fight(c)
		_gold(["ROW ", id if id != "" else "none", " start: ", " ".join(rows), " | result=", c.result, " time=", c.time_ms, " hp0=", _hp(c, 0), " hp1=", _hp(c, 1), " ievents=", c.item_events.size()])

func _overlay_goldens() -> void:
	var c := _scenario("pikachu#1", ["blue_orb"])
	_run_fight(c)
	for now in [2980, 3200, 3880, 3881, 7980, 8500]:
		var labels := ItemProcOverlay.label_entries(c.item_events, now, cfg)
		var parts: Array[String] = []
		for l in labels:
			var color: Color = l.color
			parts.append("%s|%s|(%.1f,%.1f)|a=%.3f|%s" % [l.text, l.item, l.pos.x, l.pos.y, l.alpha, "#" + color.to_html(false)])
		_gold(["OVERLAY blue_orb now=", now, " n=", labels.size(), " ", " ".join(parts)])
func _data_checks() -> void:
	check(int(cfg.version) == 1, "Data version")
	check(cfg.items.size() == 64 and ItemData.all_ids().size() == 64, "64 item entries")
	check(cfg.ops.size() == 38 and cfg.op_category.size() == 38, "38 operations and categories")
	check(int(cfg.rng.seed_offset) == 9100, "Independent item RNG offset")
	check(is_equal_approx(float(cfg.rules.base_crit_chance), 0.12), "Base crit chance")
	check(is_equal_approx(float(cfg.rules.base_crit_power), 1.5), "Base crit power")
	check(int(cfg.rules.melee_range) == 1 and bool(cfg.rules.luck_to_stat), "Other rules")
	var counts: Dictionary = {}
	for id in ItemData.all_ids():
		check(not ItemEffectsData.entry(cfg, id).is_empty(), "Entry " + id)
		var status: String = ItemEffectsData.status_of(cfg, id)
		counts[status] = int(counts.get(status, 0)) + 1
		for op in ItemEffectsData.ops_of(cfg, id):
			check(op.op in cfg.ops, "Known op " + str(op.op))
	var expected_counts: Dictionary = {"full": 23, "stats_only": 15, "partial": 11, "type_grant": 10, "base": 3, "base+": 2}
	check(counts == expected_counts, "Status totals")
	for op in cfg.ops:
		check(cfg.op_category.get(op) in cfg.overlay.colors, "Mapped op " + str(op))
	var expected_grants: Dictionary = {"old_amber": "FOSSIL", "dawn_stone": "PSYCHIC", "water_stone": "WATER", "thunder_stone": "ELECTRIC", "fire_stone": "FIRE", "moon_stone": "FAIRY", "dusk_stone": "DARK", "leaf_stone": "GRASS", "ice_stone": "ICE", "friend_bow": "NORMAL"}
	check(cfg.type_grants == expected_grants, "Exact type grants")
	for id in expected_grants:
		check(ItemEffectsData.grant_of(cfg, id) == expected_grants[id], "Grant " + str(id))
	var pool: Array[String] = []
	for id in ItemData.all_ids():
		if ItemData.is_crafted(id) and "silk_scarf" not in ItemData.recipe_of(id) and id not in expected_grants and id != "wonder_box":
			pool.append(id)
	check(pool.size() == 35 and cfg.wonder_box_pool == pool, "Wonder Box pool and order")
	var o: Dictionary = cfg.overlay
	var nums: Dictionary = {"label_ms": 900, "rise_px": 26, "line_ms": 300, "ring_ms": 400, "ring_radius": 72, "max_labels": 24, "icon_px": 20, "font_px": 15, "label_offset_y": -44, "min_label_y": 12}
	for key in nums:
		check(is_equal_approx(float(o[key]), float(nums[key])), "Overlay setting " + str(key))
	check(o.colors == {"offense": "#ffb347", "defense": "#8fd3ff", "support": "#9be37a", "utility": "#ffffff"}, "Overlay colours")
	check(o.line_ops == ["chain_lightning", "splash_attack", "reflect_special", "retaliate_melee"], "Line op list")
	check(o.ring_ops == ["shield_explode", "low_hp_smoke"], "Ring op list")
	check(cfg.not_ported.size() == 11, "Documented gaps")
	for note in cfg.not_ported:
		check(note is String and not str(note).is_empty(), "Nonempty gap")
	check(ItemEffectsData.label_text(cfg, "aqua_egg", 22) == "+22 PP", "Amount substitution")
	check(ItemEffectsData.label_text(cfg, "blue_orb", 0) == "CHAIN", "Literal label")
	check(ItemEffectsData.label_text(cfg, "gracidea_flower", 0) == "", "Icon-only label")
	check(ItemEffectsData.category_color(cfg, "chain_lightning") == Color("#ffb347"), "Offense colour")
	check(ItemEffectsData.category_color(cfg, "unknown") == Color.WHITE, "Unknown op colour")
	check(ItemEffectsData.entry(cfg, "unknown").is_empty() and ItemEffectsData.ops_of(cfg, "unknown").is_empty() and ItemEffectsData.status_of(cfg, "unknown") == "" and ItemEffectsData.grant_of(cfg, "unknown") == "", "Unknown item defaults")
	var copy_ops: Array = ItemEffectsData.ops_of(cfg, "blue_orb")
	copy_ops[0]["op"] = "bad"
	check(ItemEffectsData.ops_of(cfg, "blue_orb")[0].op == "chain_lightning", "Returned ops are independent")
	for n in range(12):
		var bad: Dictionary = cfg.duplicate(true)
		match n:
			0: bad.erase("rules")
			1: bad.items.erase("blue_orb")
			2: bad.items.blue_orb.status = "unknown"
			3: bad.items.blue_orb.ops[0].op = "unknown"
			4: bad.op_category.erase("chain_lightning")
			5: bad.type_grants.old_amber = "FIRE"
			6: bad.wonder_box_pool.append("wonder_box")
			7: bad.overlay.label_ms = 0
			8: bad.overlay.label_offset_y = 1
			9: bad.overlay.colors.offense = "not a colour"
			10: bad.overlay.line_ops.append("unknown")
			11: bad.not_ported = [""]
		check(not ItemEffectsData.validate(bad), "Reject malformed data case %d" % n)

func _overlay_checks() -> void:
	var c: ItemCombatModel = _scenario("pikachu#1", ["blue_orb"])
	_run_fight(c)
	var lines: Array = ItemProcOverlay.line_entries(c.item_events, 2980, cfg)
	check(lines.size() == 2, "Two chain beams")
	var i: int = 0
	for ev in c.item_events:
		if int(ev.t) != 2980:
			continue
		if i < lines.size():
			var line: Dictionary = lines[i]
			check(line["from"] == ItemEffectsLayout.cell_center(int(ev.sx), int(ev.sy)), "Line source")
			check(line.to == ItemEffectsLayout.cell_center(int(ev.x), int(ev.y)), "Line target")
			check(is_equal_approx(float(line.alpha), 1.0), "Line starts opaque")
			check(line.color == Color("#ffb347"), "Line colour")
		i += 1
	check(ItemProcOverlay.line_entries(c.item_events, 3281, cfg).is_empty(), "Lines expire")
	var blast: ItemCombatModel = _scenario("pikachu#1", ["explosive_band"])
	_run_fight(blast)
	for t in [4320, 4520]:
		var rings: Array = ItemProcOverlay.ring_entries(blast.item_events, t, cfg)
		check(rings.size() == 1, "Explosion ring at %d" % t)
		if not rings.is_empty():
			check(is_equal_approx(float(rings[0].radius), 18.0 if t == 4320 else 45.0), "Explosion radius")
			check(is_equal_approx(float(rings[0].alpha), 1.0 if t == 4320 else 0.5), "Explosion fade")
			check(rings[0].center == ItemEffectsLayout.cell_center(int(blast.item_events[0].x), int(blast.item_events[0].y)), "Explosion centre")
	check(ItemProcOverlay.ring_entries(blast.item_events, 4721, cfg).is_empty(), "Ring expires")
	var overlay: ItemProcOverlay = ItemProcOverlay.new()
	root.add_child(overlay)
	check(not overlay.visible, "Overlay starts hidden")
	overlay.begin(cfg)
	check(overlay.visible and overlay.get_global_rect() == ItemEffectsLayout.OVERLAY, "Overlay shows at exact rect")
	check(overlay.mouse_filter == Control.MOUSE_FILTER_IGNORE and overlay.clip_contents, "Overlay mouse transparency and clipping")
	check(ItemEffectsLayout.OVERLAY == WeatherLayout.OVERLAY and ItemEffectsLayout.OVERLAY == Rect2(624, 136, 768, 576), "Shared exact rectangle")
	check(ItemEffectsLayout.LINE_WIDTH == 3.0 and ItemEffectsLayout.RING_WIDTH == 3.0 and ItemEffectsLayout.OUTLINE_SIZE == 4 and ItemEffectsLayout.ICON_GAP == 2.0, "Draw constants")
	overlay.render(c.item_events, 2980, false)
	check(overlay.labels.size() == 2 and overlay.lines.size() == 2 and overlay.rings.is_empty(), "Render chain")
	await process_frame
	overlay.render(c.item_events, 2980, true)
	check(overlay.labels.is_empty() and overlay.lines.is_empty() and overlay.rings.is_empty(), "Finished render cleared")
	overlay.render(blast.item_events, 4320, false)
	check(overlay.rings.size() == 1 and not overlay.labels.is_empty(), "Render explosion")
	await process_frame
	overlay.end()
	check(not overlay.visible and overlay.labels.is_empty() and overlay.lines.is_empty() and overlay.rings.is_empty(), "End clears and hides")
	overlay.queue_free()
	await process_frame
	for y in range(6):
		for x in range(8):
			var local: Vector2 = ItemEffectsLayout.cell_center(x, y)
			check(local == WeatherLayout.cell_center(x, y) and Rect2(Vector2.ZERO, ItemEffectsLayout.OVERLAY.size).has_point(local), "Cell %d,%d mapped inside overlay" % [x, y])
	var cv: CombatView = CombatView.new()
	root.add_child(cv)
	var pinned_rects: Array[Rect2] = [WeatherLayout.BADGE, AdditionalPicksLayout.BADGE, HudLayout.ITEM_DOCK, HudLayout.STAGE, HudLayout.TIMER, HudLayout.SYNERGIES, HudLayout.SHOP, HudLayout.DEV, cv._result_banner_rect(), cv.return_button.get_global_rect()]
	for rect in pinned_rects:
		check(not ItemEffectsLayout.OVERLAY.intersects(rect), "Disjoint from " + str(rect))
	cv.queue_free()
	await process_frame
	var many: Array = []
	for j in range(30):
		many.append({"t": 100, "op": "cast_pp", "item": "aqua_egg", "x": 0, "y": 5, "sx": 0, "sy": 5, "amount": j})
	var capped: Array = ItemProcOverlay.label_entries(many, 100, cfg)
	check(capped.size() == 24 and capped[0].text == "+6 PP" and capped[23].text == "+29 PP", "Keep newest 24 in event order")
	check(ItemProcOverlay.label_entries(many, 99, cfg).is_empty(), "Skip future events")

# Same setup, placement order and gifts as the reference; use Main's actual
# enabled subclass and actual disabled base model rather than a detached copy.
func _make_main(mode: int, weather_on: bool = false):
	var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.item_effects_mode = mode
	main.carousel_mode = CarouselModel.MODE_OFF
	main.pve_mode = PveModel.MODE_OFF
	main.additional_picks_mode = AdditionalPicksModel.MODE_OFF
	main.area_selection_enabled = false
	main.weather_mode = WeatherModel.MODE_ON if weather_on else WeatherModel.MODE_OFF
	root.add_child(main)
	main.set_process(false)
	return main

func _main_place(main) -> Array[String]:
	main.board.model.level = 6
	var bench: Array[String] = []
	for u in main.board.model.units.values():
		if u.position_y == 0 and u.can_be_placed:
			bench.append(u.id)
	bench.sort()
	var slots: Array[Vector2i] = [Vector2i(1, 1), Vector2i(2, 1), Vector2i(5, 1), Vector2i(6, 1)]
	var placed: Array[String] = []
	for i in range(mini(slots.size(), bench.size())):
		if main.board.place_unit(bench[i], slots[i].x, slots[i].y):
			placed.append(bench[i])
	return placed

func _main_goldens() -> void:
	var automatic = _make_main(ItemEffectsData.MODE_AUTO)
	await process_frame
	check(not automatic.item_effects_on and not automatic.item_effects_enabled(), "AUTO off in script")
	check(automatic.item_proc_overlay == null and not automatic.has_node("ItemProcOverlay"), "AUTO creates no overlay")
	_main_place(automatic)
	automatic.start_fight()
	check(automatic.combat != null and not (automatic.combat is ItemCombatModel), "AUTO builds original combat")
	check(automatic.item_proc_events().is_empty(), "AUTO has no proc events")
	check(automatic._hud_synergy_counts() == SynergyModel.compute_counts(automatic.board.model.units.values(), automatic.synergy_config), "AUTO keeps original HUD counts")
	automatic.queue_free()
	await process_frame
	var setups: Array = [
		["none", {}],
		["blue_orb+kings_rock", {0: ["blue_orb"], 1: ["kings_rock"]}],
		["red_orb+muscle_band", {0: ["red_orb"], 2: ["muscle_band"]}],
		["water_stone+charcoal", {1: ["water_stone", "charcoal"]}],
		["wonder_box", {0: ["wonder_box"]}],
		["shiny_charm+max_revive", {0: ["shiny_charm", "max_revive"], 1: ["max_revive"]}]]
	for setup in setups:
		var line_parts: Array = []
		for mode in [ItemEffectsData.MODE_ON, ItemEffectsData.MODE_OFF]:
			var main = _make_main(mode)
			await process_frame
			var enabled: bool = mode == ItemEffectsData.MODE_ON
			check(main.item_effects_enabled() == enabled and main.item_effects_on == enabled, "Explicit gate " + str(mode))
			var placed: Array[String] = _main_place(main)
			check(placed == ["bulbasaur", "charmander", "nest", "pikachu"], "Reference placement")
			if placed.size() != 4:
				main.queue_free()
				await process_frame
				return
			var gifts: Dictionary = setup[1]
			for idx in gifts:
				var u: UnitData = main.board.model.units[placed[int(idx)]]
				for it in gifts[idx]:
					u.items.append(str(it))
			main.start_fight()
			var c: CombatModel = main.combat
			check(c != null and (c is ItemCombatModel) == enabled, "Main selected expected model")
			var ents: Array[String] = []
			for e in c.entities:
				ents.append("%s:%s" % [e.id, ",".join(e.items)])
			var counts: Dictionary = main._hud_synergy_counts()
			var plain_counts: Dictionary = SynergyModel.compute_counts(main.board.model.units.values(), main.synergy_config)
			if enabled:
				check(main.item_proc_overlay != null and main.item_proc_overlay.visible, "Combat overlay visible")
				check(main.item_proc_overlay.get_global_rect() == ItemEffectsLayout.OVERLAY and main.item_proc_overlay.z_index == 3, "Main overlay rect and order")
				check(counts == ItemEffectsData.compute_counts(main.board.model.units.values(), main.synergy_config, cfg), "Main HUD uses grant counts")
				if str(setup[0]) == "water_stone+charcoal":
					check(int(counts.get("WATER", 0)) == 1 and not plain_counts.has("WATER"), "Stone adds HUD synergy")
				else:
					check(counts == plain_counts, "No stone, unchanged HUD counts")
			else:
				check(main.item_proc_overlay == null and not main.has_node("ItemProcOverlay"), "OFF creates no overlay")
				check(counts == plain_counts, "OFF ignores grants")
			var guard: int = 0
			var saw_chain: bool = false
			while not c.finished and guard < 5000:
				main.advance_fight(20)
				guard += 1
				if enabled and str(setup[0]) == "blue_orb+kings_rock" and c.time_ms == 3020:
					saw_chain = main.item_proc_overlay.labels.size() == 2 and main.item_proc_overlay.lines.size() == 2
			check(c.finished, "Main fight completed")
			if enabled:
				var item_events: Array = main.item_proc_events()
				var firsts: Array[String] = []
				for i in range(mini(4, item_events.size())):
					firsts.append(_ev_str(item_events[i]))
				line_parts = ["MAIN ", str(setup[0]), " placed=", ",".join(placed), " entities=", " ".join(ents), " counts=", JSON.stringify(counts), " result=", c.result, " time=", c.time_ms, " hp0=", _hp(c, 0), " hp1=", _hp(c, 1), " ievents=", item_events.size(), " first=[", " ".join(firsts), "]"]
				check(main.item_proc_overlay.labels.is_empty() and main.item_proc_overlay.rings.is_empty() and main.item_proc_overlay.lines.is_empty(), "Finish clears overlay entries")
				if str(setup[0]) == "blue_orb+kings_rock":
					check(saw_chain, "Main chain visible at 3020 ms")
			else:
				line_parts.append_array([" | plain_main result=", c.result, " time=", c.time_ms, " hp0=", _hp(c, 0)])
				_gold(line_parts)
				check(main.item_proc_events().is_empty(), "OFF event accessor empty")
			main.end_fight()
			if enabled:
				check(not main.item_proc_overlay.visible, "Return hides overlay")
				if str(setup[0]) == "wonder_box":
					check(main.board.model.units[placed[0]].items == ["wonder_box"], "Main never consumes board Wonder Box")
			main.queue_free()
			await process_frame
	var layered = _make_main(ItemEffectsData.MODE_ON, true)
	await process_frame
	check(layered.weather_overlay != null and layered.item_proc_overlay != null, "Weather and item overlays coexist")
	if layered.weather_overlay != null and layered.item_proc_overlay != null:
		check(layered.weather_overlay.get_index() < layered.item_proc_overlay.get_index(), "Proc overlay added after weather")
		check(layered.weather_overlay.z_index == layered.item_proc_overlay.z_index, "Same z-index")
		_main_place(layered)
		layered.start_fight()
		check(layered.weather_overlay.get_global_rect() == layered.item_proc_overlay.get_global_rect(), "Both overlays share board rect")
		check(layered.item_proc_overlay.visible, "Item overlay visible with weather")
		layered.end_fight()
		check(not layered.item_proc_overlay.visible, "Item overlay hides on early Return")
	layered.queue_free()
	await process_frame
