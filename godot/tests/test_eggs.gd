extends SceneTree
# B11 regression suite. Numeric output is explicit for Godot 4.3 and 4.7.
var passed: int = 0
var failed: int = 0
var cfg: Dictionary
var syn: Dictionary
var evo: Dictionary
var golden_index: int = 0

const PINS = {
	"data/additional_picks.json": "0edcb1327df0f642dc606cb7b6b0c5cdc6fbb80813c0aebe338dd19fdd827641",
	"data/areas.json": "f1b3de6478213f8e56d05110a2563f0277367e0b04fc939ef299c0b334ee3cbf",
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
	"scripts/combat_view.gd": "87ec92758204c144f7f504b4ced36aeaa35dff154eb910e1f066afb2072b3200",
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
	"scripts/inventory_model.gd": "54e5bf0244daf18bdfbc54c318c927b6fba0455fb491478c77684e58b4bddeba",
	"scripts/item_data.gd": "cf9713e70b2a28e08c4a49b22a84bd7dc3d4c4fe2fb1716dca555f4a06fe9192",
	"scripts/item_dock.gd": "2134d8887b5e32feb0b9526f0cadecd323a4d43d52396be8bac5255002d563ad",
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
	"tests/test_area.gd": "e14f12924b500c04fd08b64be27f2e9d6f9fc6f7b9ffb9db71663b07e665c1d5",
	"tests/test_board.gd": "1fbf2d00428c8621351f169e478ccd5fae37776957ef6aacd81cfda8b2d81d4c",
	"tests/test_bots.gd": "245ada2f944c2dd53fddeefc130ab9ed628f289bfa8632257872be7743fe1b95",
	"tests/test_carousel.gd": "fa8446bace9bfba2fb7629f0b0b8d2ca6a3f46fdfe98b085a93deb9600194b99",
	"tests/test_combat.gd": "c8c7833daae801acf79c1d530d3942644e2f76d5449da10fefecf0362e8b95a1",
	"tests/test_emera.gd": "0a7185f00768bce5e5930a31c7666f850cde7f932ec9450bb86c4f81e7045d8e",
	"tests/test_items.gd": "14f4ea23f269c3a833d684726baff25746837068cc14c15bb4e73805dbb7f8e8",
	"tests/test_layout.gd": "0b24b6e3ddea95c4be0ec6d2a87f26b039242f37697198ca73f3f599426c6021",
	"tests/test_merge.gd": "432c3b2a52454444d060dbc944b65d3428df9c08d45fa4c1f55480978558d440",
	"tests/test_movement_anim.gd": "90abf8f2e4b09e0b97552b84d879647192b18ffb69f283171ed94f42d46d438d",
	"tests/test_pve.gd": "68bb290a2bd3a29e234d5e76f1d2ffba2dbbacb6f09f824e4079f8a975f4136e",
	"tests/test_roster_evolve.gd": "3671d31ca16f51d09c3eb74539e352766b26320598cb4029d5b65346a04f7d90",
	"tests/test_shop.gd": "eecc3b405fff51ae2ef0ce475c15104a999904a06f8ff77e8a56a98bd6e944a4",
	"tests/test_synergy.gd": "3cbbfcfdcffc4aa0486a0fd62a95d9e8538ecd66ba8e3af6f6eaa94184d185b4",
	"tests/test_timers.gd": "ba8f9d22122af3a94111f0fe00f34e3981211a6c3f4a48199f306e719792d005",
	"tests/test_ui_polish.gd": "5479fc89b721f02d5a51547cbb8c2fa60c7ecaf736e560ea0d1b4cdf4b5a6f4c",
	"tests/test_unit_detail.gd": "acf256a9b8a659c658446da91f8bab4a7b3ac353eb9d6320d84b3d5b669932d1",
	"scripts/additional_picks_badge.gd": "9d6055f9ca45acfaee7d8c7c9a1c6b149a295fd2da29036396c8b15e2c324c50",
	"scripts/additional_picks_data.gd": "0b30b956b2c21593cefe202738882423296effdeecf8a423d97c760a23d034b3",
	"scripts/additional_picks_layout.gd": "6c6e29bc9ac3a05f0e49da523ec3f5baea75fc40377ac8939a2f84f3587d235e",
	"scripts/additional_picks_model.gd": "b611848714c9d8dfd4125ceb3a7c1cd92437d713b5fcd06025c18b1b9e62c492",
	"scripts/additional_picks_panel.gd": "43b4d625cfad0f62304999b30f35e3c080accb6449cba4021c4ad5ba38e36dd7",
	"tests/test_additional_picks.gd": "f355c3f56ccbfceab5e1c9232307eba98bbd07e7759719fe086f8e79148f383f",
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
	"tests/test_weather.gd": "22afeae0c4433107bb88db7dbf8ebe9ad377610823ac04545af0a551b995f3a0",
	"data/item_effects.json": "342aa29843e1ef3730f5dd0ce8c59c0d20309126527ab230d780e626987b228f",
	"scripts/item_effects_data.gd": "2e81d4715eff31820ff14da537de5064f7af6ea45e30bc88f6447df463ccf5ea",
	"scripts/item_combat_model.gd": "35b35bee8817546b33a97473b72aca55d1f48c8dfe93f4a74589e3cdeba51571",
	"scripts/item_effects_layout.gd": "ba0476e4cb08041c24c34ab9f5f527b58f802ec400194804ab7ea09011faf99a",
	"scripts/item_proc_overlay.gd": "1fa7b183ff878ff61c6956106def017ccecb3fed7a43424b0fcddfb672708a17",
	"tests/test_item_effects.gd": "d1b9adb7a853815bba54cc23f7d3595e52c6121f9e887e4eb9837500a40a22a2",
	"data/berries.json": "1646d6720b2439acb8098df355ea1905d9b1a3bded973dc89a75f42497a93a7f",
	"assets/berries/CREDITS.md": "818f8382885c274c509fbe14303ddb7f770f7414fbcb29718667c287df651e41",
	"assets/berries/aguav_berry.png": "cd317102bbf4aae79799930cd0cbd346deab2e00ae1315a2d09e5026faa29d16",
	"assets/berries/apicot_berry.png": "126ce7bbc602666ba933dd769d5acade7edf44ddac825dd5393fc91f0f8d1bfb",
	"assets/berries/aspear_berry.png": "bf71af37812c7eee93219bbff5613382cc250a4f05b4ece08bb857a6b16739a6",
	"assets/berries/babiri_berry.png": "14d5e4c138cd39defd60e9f0ef84cf7a9eace1467d7cc92693df63023f865d8c",
	"assets/berries/cheri_berry.png": "d5b4c7e498bcd413dff5efcc679ef3503c961262fe0252da4b246142fa794d20",
	"assets/berries/chesto_berry.png": "1f20c94e5c46b4070c3cbbb523f9c966eb3e1fec4e7717b8e914a2145eefd213",
	"assets/berries/ganlon_berry.png": "74cd4726ca129652734d3ea3240f412e536ee6a5d9c3a2c74626052104ec1eca",
	"assets/berries/golden_nanab_berry.png": "1b4dffc7d26de9467a238b673ed1549694eab8e8230dcb7a42d09a3993773e86",
	"assets/berries/golden_pinap_berry.png": "edc45c2a09de0e169b3d1700d9778fae2eb3a92afffe470c2ed118e205f3934a",
	"assets/berries/golden_razz_berry.png": "24faa46501f66c5bf890fce0b12c95dcf9397e326964eb824399cece593f9480",
	"assets/berries/jaboca_berry.png": "c9a7fa9821584dee448b8163faf77d12460148ffc1c3d66078471369daae5b70",
	"assets/berries/lansat_berry.png": "8d368fad10a3bef5fb8f62d4e4b2b98e1b55fe4db2b1fa769616bda8db5a12d4",
	"assets/berries/leppa_berry.png": "9bbab6aeedd13e94d13e396d9c3d5e44f33b4e135f465029a1e42da1fc8a812b",
	"assets/berries/liechi_berry.png": "756d6459f9c8648eceb919657992e634778ad3288cf120ba48c0187c1cb55148",
	"assets/berries/lum_berry.png": "bb32c93a18de5f8fa5908724079b9008892d8430ef8ca75a01535149df2d35fe",
	"assets/berries/oran_berry.png": "1d6a64777479ec183f77b6dbc24aa1c3cf4ba27925e96b213758c6e3b18c4a86",
	"assets/berries/pecha_berry.png": "4ef0a84919aeab97e7b210e81bc2a5b5d9933618e9459fe87d11acb47edb29a1",
	"assets/berries/persim_berry.png": "e0d1d2e62c7cdd06db06727e7b6513da8d469ddbeb1d2e8701d235ab364e3d3b",
	"assets/berries/petaya_berry.png": "e7b156c1ef34a9a3b1d2e91c98fb3ae1b7d5bcde172908d8ac6676d78a36f9c5",
	"assets/berries/rawst_berry.png": "97e6c39b0f9d9f72a62edb28382d9e538ad524150dd83bf3aa69c62f0a9f7cf7",
	"assets/berries/rowap_berry.png": "87265825938f3c6b44adde643d7641592db85280ae29fbbeda6ffb9dcf0362da",
	"assets/berries/salac_berry.png": "5ade1703a3bb423bef604c78cecedf76cbdd61663716ad41f73c49be208fb784",
	"assets/berries/sitrus_berry.png": "a487ab4804c928851055aa9d6f937c13df6f1461d41a91b28efbc35949fcad2e",
	"assets/berries/trees/aguav_berry_1.png": "891aa15fbfc2729c22c6182007e11e68d4a9ebbc721b53188ebea3c43972d01a",
	"assets/berries/trees/aguav_berry_2.png": "d5aebe8d086f0dcb49c869caa6c4bf1cd8a8092b72e90b408a51df702ef1e9e8",
	"assets/berries/trees/aguav_berry_3.png": "84b7829ff2e4879b17dc39c3c36e4b4ea5c9e034c5dd07e78842f0628d28fc3f",
	"assets/berries/trees/aguav_berry_4.png": "99ab5bd3d511e5c19a75dcdfc7e23b801ebc8bf69bece217f2ec3b218a778a38",
	"assets/berries/trees/aguav_berry_5.png": "57ae65a2e45cbe08e8d83e4124bbb5da9244f811b213f9b92eafaa9fefcda0a3",
	"assets/berries/trees/aguav_berry_6.png": "3ad385c7551027bf7244bae378e0dc15a1cf0ef539b3fe8edd05c9f79f2bea25",
	"assets/berries/trees/apicot_berry_1.png": "aae93e589d9b7ae441e05524ae616e9fc6def8b1b1985c552da127072a9dfb33",
	"assets/berries/trees/apicot_berry_2.png": "232bd2b1f481c23cf47aa2468b9154f2519597959606b63e2b731fd824e4a5d0",
	"assets/berries/trees/apicot_berry_3.png": "ab8951ad82d63a042c65119242c6a9cf958f7cd7bda8e07dbbbd0da861e39793",
	"assets/berries/trees/apicot_berry_4.png": "28b718bfc833843a38d9ea7652cc2334374695917c1f4898e5ca2ca16eb18aca",
	"assets/berries/trees/apicot_berry_5.png": "c603faddf62f95c4c38854c13b506fd3d926b96d4f61244c1d69d61cd53ca671",
	"assets/berries/trees/apicot_berry_6.png": "c2da88a7c0ad4cb4b14887a9167d1b8b7e2c880bddcdba7d63aef3262b718c8e",
	"assets/berries/trees/aspear_berry_1.png": "521b399ad18468e3c23eef6c1fa4546927d99df16cc08c2841ab8cc2b7700b5a",
	"assets/berries/trees/aspear_berry_2.png": "856b6f71c332aa1d315b24e132b4ab6447e9b8ebe21dabe39b4df3955b09fa4f",
	"assets/berries/trees/aspear_berry_3.png": "9f12ce30c51f6e6911b99ffcc434501c7079cc6c59f57e427615e6fbc26d19bd",
	"assets/berries/trees/aspear_berry_4.png": "5e34a195c28ba73c1e7b1bac1d0c91d8409f032944354ea08342114e1f98fb9d",
	"assets/berries/trees/aspear_berry_5.png": "3db422c0f2f404e2ae47ed0c324a368440b808acac7ed2074d99d285b6a4a06a",
	"assets/berries/trees/aspear_berry_6.png": "81696700faf2d9a829cf1ecc4e173ed4b81b73f99793b39ce3a5949150d543b8",
	"assets/berries/trees/babiri_berry_1.png": "f71fb5a11b8e98598a426bf5b6a0bfcdef0b4e9bd30a1733bcd2db7266a90ad9",
	"assets/berries/trees/babiri_berry_2.png": "69cd0d039158d2f5f4ef9c2eaaa848d673c942c16c529a0e735ca6556dc92ec1",
	"assets/berries/trees/babiri_berry_3.png": "193475d3283f5261fe1168ab65f20ead57b4b2c1c40f18a3c2271d7a5cfa2072",
	"assets/berries/trees/babiri_berry_4.png": "7cd41e389609cd9cddabed211f09937a11880da8c1f174a0c4d284a74f5da13e",
	"assets/berries/trees/babiri_berry_5.png": "9b0803617d9a2a338ec6552dfd6f6452cbad1111209421783041d47d4bdef6bd",
	"assets/berries/trees/babiri_berry_6.png": "ee25e1e2499bf6a981155ec5e52e7226fa7f7b462cd1753f0dc2509b0449f00e",
	"assets/berries/trees/cheri_berry_1.png": "8fedc9663c8827a1eda4720df10ad29ad7623da9edeed7c5a7e68cb4c021da38",
	"assets/berries/trees/cheri_berry_2.png": "091ab5931f9accf6c5a7e12be69e430289c2643b16f9fefcea910d304247465c",
	"assets/berries/trees/cheri_berry_3.png": "d568b02ef4b1989f01d9283d487260b12d826687bb97bb4e7073701f3edf62f8",
	"assets/berries/trees/cheri_berry_4.png": "c3007f659047621e68f668b4758633673420a5de6e698eab94622141f9ef1c00",
	"assets/berries/trees/cheri_berry_5.png": "7c05fa9be2cffd13834bb7c6578a7949de8c29e1bf3ba082a8e8cf7cbb529a60",
	"assets/berries/trees/cheri_berry_6.png": "a065037776516340b6a46205002cc8c37d9bc663eac3765e9af5843eccac8e76",
	"assets/berries/trees/chesto_berry_1.png": "d39a829da9b07fa25550947dd7ee39ae14bdff1a6776fb2b305c1bbafee99fb2",
	"assets/berries/trees/chesto_berry_2.png": "a06f180a55636a0dbf01e447fe72b95baf3c542b145a1571d5e37d2c89d31a2b",
	"assets/berries/trees/chesto_berry_3.png": "84ef3bfd3e0b9d3d9e26798005618b8bdd6e8c83bf0881d002c46550ccebe2d0",
	"assets/berries/trees/chesto_berry_4.png": "3ebc41c36abc65b1e348a105f5fe32a25ceab78dea83883539248b86f451c584",
	"assets/berries/trees/chesto_berry_5.png": "1e5c5284ea8a72b3803105a5f9b169d4d5a38f2e6abb685dcc1a068abdb22303",
	"assets/berries/trees/chesto_berry_6.png": "2ec697a0121ab9f04213030b4011456d2bbf29a9171399ee4175c2979c304391",
	"assets/berries/trees/crop_1.png": "3d62209e94d999f61eee2afac6963a6d0d0319e741935793eb0e3e79e8879ba0",
	"assets/berries/trees/crop_2.png": "87932760add433b58c60c4babf6e590fa643f2e08faca2546bfdea36576881c2",
	"assets/berries/trees/ganlon_berry_1.png": "7a13b69248115b4d5cee340324f94ee29020165e65da274be3c8467d350de99a",
	"assets/berries/trees/ganlon_berry_2.png": "fb9efaae9c99352725fb7de62ba7169f6561c9bcc8d186a32b89d1471a7b9a56",
	"assets/berries/trees/ganlon_berry_3.png": "a143f5ad23badfa0ee24374b119f27cd882355cb6c8fe46958a4a564f6f19f33",
	"assets/berries/trees/ganlon_berry_4.png": "76b7e1dfcb63faf5f31d2be1e9fb6795fdd0795b45b27f29e2aa675f6810b9ec",
	"assets/berries/trees/ganlon_berry_5.png": "21b1981a37d2aa63b37308e6dbf070deeb864b83c17d29cbd3fb5560f955dcd8",
	"assets/berries/trees/ganlon_berry_6.png": "536a3448837cb09c29f30a2b5e2e04c3cf6bd70875e3f03ecb769401a6939f74",
	"assets/berries/trees/golden_nanab_berry_1.png": "541442ca7802345d3ab84fdc6809902019d3595d7e4572d2aa20350ce716035e",
	"assets/berries/trees/golden_nanab_berry_2.png": "bd465abea525b5d88d801290ea78b4b467401e7d0f7efc1ed69fd0289b0e41a5",
	"assets/berries/trees/golden_nanab_berry_3.png": "0ffd68a0aa0b35a213ca78185caee483a0e9c5656e1e75e915378a53557a15c0",
	"assets/berries/trees/golden_nanab_berry_4.png": "c9722a4cc479b08f19384e833ef4d99494928b024d30cad886c469e182061793",
	"assets/berries/trees/golden_nanab_berry_5.png": "a6632ffca657e7e38112fd9b38aaf089ba4981d74431654c3803eb24d47e6ee7",
	"assets/berries/trees/golden_nanab_berry_6.png": "b0b27f963d60c15debaf26b1ea5c00082212b12fa54a6b591d7a70fbce05db32",
	"assets/berries/trees/golden_pinap_berry_1.png": "c832ef545c22a1e2a2172a9b2359c156b81c45917f1e095d2f1e89610d613d33",
	"assets/berries/trees/golden_pinap_berry_2.png": "5f55541049257d6e165f0b65cbda98807048a7e321d43102c5870d1912a81b2e",
	"assets/berries/trees/golden_pinap_berry_3.png": "38487779e96e364e28a348f25e403df83c88a54c3f9bc0c6262f79e2a6bb07cd",
	"assets/berries/trees/golden_pinap_berry_4.png": "295b3427cc841e3814606e4c36353fb17da2621fd129736c6f7cf746df96f459",
	"assets/berries/trees/golden_pinap_berry_5.png": "0ea4ccffb2975bd994d793c7b6bcf29111cee174606137bc5ef1a037450715ae",
	"assets/berries/trees/golden_pinap_berry_6.png": "4b1156857f9c3117c957cef97f471cd58f219a6a6fdbe14ce6c55352a584303d",
	"assets/berries/trees/golden_razz_berry_1.png": "7285732ef832ad577035237ed420a393ca446befb13cc8ad053576d8d792def8",
	"assets/berries/trees/golden_razz_berry_2.png": "b35293dee5f5abed25a9debcec158b47fbe657aa3b444f35eee008c6e9123941",
	"assets/berries/trees/golden_razz_berry_3.png": "323ceb67564a4b744565bd06a07fa569969c74917d6a2b57002d69517df56fd7",
	"assets/berries/trees/golden_razz_berry_4.png": "9fb5991d1233b3c893e845cd0b65407ccea2c36b1578dd3a8b65329374c4cac3",
	"assets/berries/trees/golden_razz_berry_5.png": "452648e257521d1316c3016e47eb70f8422d0e775b8957621b6b574101fbe024",
	"assets/berries/trees/golden_razz_berry_6.png": "d2da25101448d35a4ebceb9e295b1f1539fa0810d14432ca6aa3137f636d97f9",
	"assets/berries/trees/jaboca_berry_1.png": "32ef93c3d0fc3ca28df1c1f44eb11382b3c85c19e58d015f8d3aa070718b134b",
	"assets/berries/trees/jaboca_berry_2.png": "840219dff9ef64d0ff85ff21632c22cdaa6d398164990c0a5d4b52f99ad37ccd",
	"assets/berries/trees/jaboca_berry_3.png": "514b7c6a9b33b6473b539bd4a2a4aab42751e1ac3ecdf1a52cf03dc3567fe6a0",
	"assets/berries/trees/jaboca_berry_4.png": "48e6975aaff6a2fc29f63367e0be8360e6b7e5c425f443133a017501cdbbd6bc",
	"assets/berries/trees/jaboca_berry_5.png": "6415ed52154c38799db6c7c0aed62585711566a25cb3240368a6649c4c35083a",
	"assets/berries/trees/jaboca_berry_6.png": "16f1b3bebdc0d4b4e4f9c3fbac86d41808f1921de38e9f6788a0cc6ea7b245e8",
	"assets/berries/trees/lansat_berry_1.png": "b900453a2dc86b9de2701e772adcb23fdd70df4fe4f9abbd95fa300b6768db5d",
	"assets/berries/trees/lansat_berry_2.png": "c4bff2af61d03e4cc4e71abf7b845158d8f4f1eaa6916e92676c05a3a4fd8a03",
	"assets/berries/trees/lansat_berry_3.png": "39eee44c6ed3b686e78e589ecc5a1b8bbb8d5c8e151aa84e37695d4ef5d80018",
	"assets/berries/trees/lansat_berry_4.png": "ba42ff0c9674b899b4d57d524795226788dcf0fe280cd85e99e054b2eae0bd02",
	"assets/berries/trees/lansat_berry_5.png": "938e2bdc1d10f851199577d7c379c5dbf84b3dc907bb45392ff38565ffe704cb",
	"assets/berries/trees/lansat_berry_6.png": "421808e53c579a17b1b4a4bd5045c1d6a258fd3e93c9d4d57c2e982922a27829",
	"assets/berries/trees/leppa_berry_1.png": "c85d25acf0361589cf68224de28431092cbf20591f5b54e7566d4343c1ec31a5",
	"assets/berries/trees/leppa_berry_2.png": "65f49c62ed4b861d2c48f4deaa2cd5e6119f5f9a53ffbebb2546ddc5f008880c",
	"assets/berries/trees/leppa_berry_3.png": "ebfc0c37743a09acf63131c0578f56ceb03b095cf21c06bbb2ed1d7676b2bdd8",
	"assets/berries/trees/leppa_berry_4.png": "005d722d8f6d1ff50cf201ea21ed8bd00a1c98ff6f7b479ddbfabbe9b0a84e36",
	"assets/berries/trees/leppa_berry_5.png": "a538bb2958d8aacff53db6941e832969acae4e81f6b14a0e566cfea3610036ea",
	"assets/berries/trees/leppa_berry_6.png": "6c7a6a91a2d116cf1465ba5e2232313d3404dc49a9c5491d3fac18b5bc66f842",
	"assets/berries/trees/liechi_berry_1.png": "a2915c085b43e5d2907d571151ecc70ec5a5f378d6ede2511d3b8810c99be999",
	"assets/berries/trees/liechi_berry_2.png": "89a23f5a2ed1263fa7a2f436c68c8e25fd1c7783f5496410157b49a79432106e",
	"assets/berries/trees/liechi_berry_3.png": "cad56966957e63e0b548b97c3abcd529d4b48ae1626e6ef33a8e463f2ade9abd",
	"assets/berries/trees/liechi_berry_4.png": "f80ad186db23a31064571f6041cf8ee9fdf3ee531d7f30b5d41699115be06b39",
	"assets/berries/trees/liechi_berry_5.png": "024ee12abfc2fd6d8107b3188ae8eda5d309c0d50da698a903999a0b8c55d228",
	"assets/berries/trees/liechi_berry_6.png": "e892084961fd8afc2b73389a3aeef3acae054336bed271c5fb36417a448640d5",
	"assets/berries/trees/lum_berry_1.png": "036227a8997f54c1501c6f397f05a383f09c657556438e5c307217675e60a52e",
	"assets/berries/trees/lum_berry_2.png": "1c75fa0781e622f63c11c3b986b5dc1511673cb6307f85fc6219dda508c3c0d4",
	"assets/berries/trees/lum_berry_3.png": "af81996c17929f79fd5ccda14d9137dda19b889ceeef0ec4dc340437bbdcaf6f",
	"assets/berries/trees/lum_berry_4.png": "4c601d4c132e6c36a87402c28f40574e006f362eefc60f4fffa22a0f7b229657",
	"assets/berries/trees/lum_berry_5.png": "121c2b247372d8e82df58e74f4054b0080071ecb136f6cf284a4b4a6c25902f1",
	"assets/berries/trees/lum_berry_6.png": "24ec3a0aa77ab024b0c3232aafd19604ebd60602c7f10f42c510ae23fdf6b50c",
	"assets/berries/trees/oran_berry_1.png": "cf7e5818cc5fd3b3ab67490d7c9e15c2f65b95c541b5dcdb90a93df162ea8004",
	"assets/berries/trees/oran_berry_2.png": "4b62fd086030d7f2a287a2d917b7f543eaf42d18b54f6d9eacb96dc22623cfe0",
	"assets/berries/trees/oran_berry_3.png": "e8ec3bc9472731ee6e8ed413f9c4b43f3dd16c46c9363493e11722a5d8c81639",
	"assets/berries/trees/oran_berry_4.png": "1735286f5edefe1fc62665314d68ed6eb588c99213ebc6f928d8783d73f8cfec",
	"assets/berries/trees/oran_berry_5.png": "29c90968fee6aee9582d6a532e850692485c49246beb63cba6a4939aa9b2339e",
	"assets/berries/trees/oran_berry_6.png": "609df87855979ce7e8460dea8ad64499398a658d4cca14f3d14cbc2056efa05a",
	"assets/berries/trees/pecha_berry_1.png": "be90d68849125e814f5e57e0480d88d0f8f7d54c66366b73babccfed208d3184",
	"assets/berries/trees/pecha_berry_2.png": "fcdfa06ff8a46538b203d429d99fb2d05f27f2977273c1f6ca9f6949df8b1ea1",
	"assets/berries/trees/pecha_berry_3.png": "edcfecb8f969dd080bf7b173d6783d7f2a7258915d2ad201240e15cd399420a2",
	"assets/berries/trees/pecha_berry_4.png": "23d79274db1f6127471c53bd138b2708fe13e74399e3bcbea6b79254643f1478",
	"assets/berries/trees/pecha_berry_5.png": "303ac4c5d64a1348afdd814997a5a4568f81319e7127ca7ceee516d263e03431",
	"assets/berries/trees/pecha_berry_6.png": "2d35fd18bbdd8541e690b97017f728a731051cfe1a0dfce22fab522156d263f7",
	"assets/berries/trees/persim_berry_1.png": "f2d1ab718b3c80cf3db70db7fe005cf9d6e52e4ad869a45c4b30f5f758bd224e",
	"assets/berries/trees/persim_berry_2.png": "edf2acad3a4e36eefd5c2fed752b23ec001e493b051a4edca02c7127c43fef19",
	"assets/berries/trees/persim_berry_3.png": "740f083f272d1860c2dad020c7c2e242a208e72da98b695481ef422da9095c05",
	"assets/berries/trees/persim_berry_4.png": "544eee3504302a7427f8d3efe660af99708dfe85fc0d39ed22989588f9f23d05",
	"assets/berries/trees/persim_berry_5.png": "fe1516950e543c654022567aad443ef02ed2d92d6b961bb3eab3a959427229e0",
	"assets/berries/trees/persim_berry_6.png": "6fd0b1a6e3837d4c0f9e47736e47e96720b0588485c1be52b5a9884158ba4831",
	"assets/berries/trees/petaya_berry_1.png": "612b81df7787806275bfd198bf76edac27912206616d544375ec2f864256ffd6",
	"assets/berries/trees/petaya_berry_2.png": "3d80edb613e91921f5af67ac6f6831f393baeef4e542011379ba16c307a87360",
	"assets/berries/trees/petaya_berry_3.png": "c5c1cae176badb21f6d2d0d6509d2d02b65ceb9684f69a2480fbdb7ab7c0c60c",
	"assets/berries/trees/petaya_berry_4.png": "a230ba3a4317435d1669a14359d6e297fe9028a55223f2f994ab6fef34cd1f32",
	"assets/berries/trees/petaya_berry_5.png": "cbe8b287aabc9f62fe1d6020da4d478ce41ac7fdae5cdb971318bab07001e303",
	"assets/berries/trees/petaya_berry_6.png": "4e11980e8bb629b0ab0227550caa41be5aa9a9cc805f75d5ff0f907744f09f3b",
	"assets/berries/trees/rawst_berry_1.png": "cb2df817925b1b7e2e0f65c5c94c8dbe4f90093e3a058c06ce2985f207722490",
	"assets/berries/trees/rawst_berry_2.png": "3e8581e48609e0acf012413335748b6064e59d97d7c078eabcc155aecb93ea86",
	"assets/berries/trees/rawst_berry_3.png": "73653d0256a885a2808c28c26a5e5c4a713d593fc518485c4a49c39133146058",
	"assets/berries/trees/rawst_berry_4.png": "121d6c9794d1fef18b53d0a79e32c02049261c156ee2abc0c2c3f9000b6078ef",
	"assets/berries/trees/rawst_berry_5.png": "bb5ef03a6e684c63a9e0c767d781b5aac1a30a81ca95df11e3233246a2e8c138",
	"assets/berries/trees/rawst_berry_6.png": "632bf64b0ec2a8a1897fc1311716579613b82939463a57a877403d7d535d3676",
	"assets/berries/trees/rowap_berry_1.png": "f7611a52b5b5da886283b7bbe653b7b604fcca26ebd5c86d7d0f575ece09a8a3",
	"assets/berries/trees/rowap_berry_2.png": "e6d3a1afa2de00fedcb791de5a336a8a57d4e34f2c49d686c6af0b99fa600a09",
	"assets/berries/trees/rowap_berry_3.png": "f4227da61480c467a06c250266292e863cee9ce5e4a80bb8b7453fa75ced1e4a",
	"assets/berries/trees/rowap_berry_4.png": "74ac487b0421d8013f26bb1dfeb5791babdbcbaf14c89aebe272ef45f928c47d",
	"assets/berries/trees/rowap_berry_5.png": "dd085ca246536bec013777bd62ee1e6175d2b1fd0eb51c196e499f81e6588acc",
	"assets/berries/trees/rowap_berry_6.png": "d54826b79c9fba76f812338ac44bdb7b9982fabb2683d661cfb826850f71ccc0",
	"assets/berries/trees/salac_berry_1.png": "b0d6ad90da906794cf39d3a4771294306f5b5677df4e4535e7df94faaf455ed0",
	"assets/berries/trees/salac_berry_2.png": "ddc255593abcc67a302910fb1b65f3eb9f032494f1dac919fec362fd33e3fa34",
	"assets/berries/trees/salac_berry_3.png": "f70d53f1cdcb836355598b8b47e995d80a9196d085dd733f6cc13be32a343975",
	"assets/berries/trees/salac_berry_4.png": "bba381d1a9472d7e7c2f1d167ee000aff1eb07d6a1128fdfd3a191d0f76666f9",
	"assets/berries/trees/salac_berry_5.png": "95bbd91efd7c550c8519cd63f285a89ecb3e3e71560fcec0a326473e8711fb31",
	"assets/berries/trees/salac_berry_6.png": "e9ef07730526c5a0600964c4a042c018b040360c4d9e61f752467ab2f8b900c8",
	"assets/berries/trees/sitrus_berry_1.png": "060adf1285f3f90044b93c58701ce69370be95a9656d4dede9d86739feee823b",
	"assets/berries/trees/sitrus_berry_2.png": "996a44e5149ea979ea90d97759e709712579a112d50803ce8675d98cb1a7318d",
	"assets/berries/trees/sitrus_berry_3.png": "450f6d0d50955e7bfa2490cf9b020eb91aeed9264ea1dea64aa3611cd4b3209c",
	"assets/berries/trees/sitrus_berry_4.png": "b567467563ac6db979622015f543dce1f1dc5058c11d6e60b3f4b0ff05fb7b66",
	"assets/berries/trees/sitrus_berry_5.png": "4e70733491e82e927de06decc7216f70ecc2d9c1d01a754b2d86a8eacf365771",
	"assets/berries/trees/sitrus_berry_6.png": "bec40dd7356574d376ec31af1948f7cb4d57f7e6ce8844d7ed4805d00c26e485",
	"data/BOTS_CREDITS.md": "0c2f08978eb613f866f9e3fc85080664a65f324c98308b226323c5dd5faf9187",
	"data/ability_gaps.md": "5a78d62360b199c9194cd2d2b4235f220f946e42ad206cae3ead7250c44bffc7",
	"scripts/berry_badge_layer.gd": "ff37dcdcabbb2334ff3932fb427c7051db967360b430e69f211db24d2604e513",
	"scripts/berry_combat_model.gd": "b7f48cc0630e0718ede02fd03b2619e1201811bfd724d3a2c33b50986c34f699",
	"scripts/berry_data.gd": "a11c656dcac4e4ead0e1ade681761f0204a90f94182dacaa4da709245d1100bd",
	"scripts/berry_layout.gd": "150f256aa0551ced49b291cf8c70e4eebbee5676e068a65768b0ad0a43008cfd",
	"scripts/berry_model.gd": "66b17deceedb4abd032b941ae9114c719567fc9bf49b570ccbaea9b1513e3135",
	"scripts/berry_panel.gd": "20f96ac1542e55ccb1430c74182e99535674788404298c77de613fba1ebb270a",
	"tests/test_berries.gd": "b034afb88cff95ac8e68a2847e5380c07c8b186ccf0937876a97d5de9060f125",
	"assets/eggs/CREDITS.md": "736a22cbca6d622d3b01e29712912af34c2317a549633b8e23c5371949ba4fd2",
	"assets/eggs/egg_for_sell.png": "544041c68146a2217f6ae871bcf6faa5a3c9e9f9257a6f7f03d663d40c07ba34",
	"assets/eggs/mystery_box.png": "08cf138791b87c3aa9bbda67e584daedcd44c8d0e14f8c5262f4305bcf686fd9",
	"assets/pokemon/anim/melmetal/ability_down_0.png": "9445f3f8ce016debe4fe4c5bcc2c1ee106bc5b40cb75a7d54602354b3fe88984",
	"assets/pokemon/anim/melmetal/ability_down_1.png": "bd089f67212064574ba21ea5acaf7542df9e09c242d10e1f12fa8c8541c8561e",
	"assets/pokemon/anim/melmetal/ability_down_10.png": "d9fde2af076b5628bc9b21c79da3572ff2550760c421330e0598c9cf1e87a5ee",
	"assets/pokemon/anim/melmetal/ability_down_11.png": "cc8877cf4befe6a3cbcbcbe185cbaaa0d7de662abb5965499c8673714f0a48b0",
	"assets/pokemon/anim/melmetal/ability_down_12.png": "d9fde2af076b5628bc9b21c79da3572ff2550760c421330e0598c9cf1e87a5ee",
	"assets/pokemon/anim/melmetal/ability_down_13.png": "cc8877cf4befe6a3cbcbcbe185cbaaa0d7de662abb5965499c8673714f0a48b0",
	"assets/pokemon/anim/melmetal/ability_down_14.png": "aa372a60ed81a0e969a2a03142a882d2e37d0da3235b85f04475fd459e0106f7",
	"assets/pokemon/anim/melmetal/ability_down_15.png": "7e2f834b41fc133ffb80c37cc35ba60454ffdfd5d4ab8d84ca9a8755bef0aae6",
	"assets/pokemon/anim/melmetal/ability_down_2.png": "e5f7dd8f1acea7c5d8261d7b941e3e13dc952f505a85e2cc9133b63c105d2494",
	"assets/pokemon/anim/melmetal/ability_down_3.png": "5b914e7a3e9cb917825a3f982903c957bb61d304e866a3ab2ac43bad075fb1a1",
	"assets/pokemon/anim/melmetal/ability_down_4.png": "fbd2f22a68ff8916bf72ef00b87bddd4b075bd0530de80b046681cbf5b764de9",
	"assets/pokemon/anim/melmetal/ability_down_5.png": "8680b57b8dde4699e637c8f31d138e72bf7a6f0041315043b6b15119e9d8dda3",
	"assets/pokemon/anim/melmetal/ability_down_6.png": "2d7b81fe890981297ff84a5db445b836bc25b733a536a096122e7bca9021a04c",
	"assets/pokemon/anim/melmetal/ability_down_7.png": "fc2d328a649194f6c280cbf93e14b79d0db3784885f862be7e5dfe0781f92310",
	"assets/pokemon/anim/melmetal/ability_down_8.png": "e83145484653d5d597cb6406e5c00c27d092f2ac3ceb6161c763937fb8e41080",
	"assets/pokemon/anim/melmetal/ability_down_9.png": "cc8877cf4befe6a3cbcbcbe185cbaaa0d7de662abb5965499c8673714f0a48b0",
	"assets/pokemon/anim/melmetal/ability_up_0.png": "6b84a3a52cd5abb28a8b249da03fc02ff9c5883ab68961df4c1434bcbcf63a36",
	"assets/pokemon/anim/melmetal/ability_up_1.png": "a7342c8dbfc4b5f0553a005b2be214fb8d59590f780cd0e5c1726857e0d6b5c2",
	"assets/pokemon/anim/melmetal/ability_up_10.png": "b48c941b7296e36e13e5f3e910cf4ed8cd31af7bea3e1ff6c43c62dd8976eb0b",
	"assets/pokemon/anim/melmetal/ability_up_11.png": "e2df34088bc1359cd76dbfe1202e612538336b416f2c25ad29ff769d8c7c171a",
	"assets/pokemon/anim/melmetal/ability_up_12.png": "b48c941b7296e36e13e5f3e910cf4ed8cd31af7bea3e1ff6c43c62dd8976eb0b",
	"assets/pokemon/anim/melmetal/ability_up_13.png": "e2df34088bc1359cd76dbfe1202e612538336b416f2c25ad29ff769d8c7c171a",
	"assets/pokemon/anim/melmetal/ability_up_14.png": "3ab5d75037d64700e7f52434b6fd0142c44a3339ecb656fb5ff5350d28428c2e",
	"assets/pokemon/anim/melmetal/ability_up_15.png": "239bd0d27c55a88638062cf8a2330486e90f277c426e80929d7bff0376058c75",
	"assets/pokemon/anim/melmetal/ability_up_2.png": "1669cb3cfa0fa75caea9243d4adec2bf3b6dca141eafcd8558dc3c017d516a6f",
	"assets/pokemon/anim/melmetal/ability_up_3.png": "2298d1b6da9374545493cf38f784065effbfaa4d35d90eafa8b733f9ffc20e70",
	"assets/pokemon/anim/melmetal/ability_up_4.png": "79ba990c0db1471628124eaac5086ba5a970e18c362104a081f2844b8887b404",
	"assets/pokemon/anim/melmetal/ability_up_5.png": "6e2881211c283dac298620075c268a7792c7fe8008395963c70beec4163007fb",
	"assets/pokemon/anim/melmetal/ability_up_6.png": "6d88e95bb57a3d1d1e73895a7526439c25efa61712f53aa1d769c49881df4719",
	"assets/pokemon/anim/melmetal/ability_up_7.png": "b87156220a27c512d1b035e18c00c97f656721892b2ad81cd8318abbf8d74454",
	"assets/pokemon/anim/melmetal/ability_up_8.png": "5cfa284e881cd50d340f7c36af81864cd7472d0c703ff5a00bb43f8103bf7708",
	"assets/pokemon/anim/melmetal/ability_up_9.png": "e2df34088bc1359cd76dbfe1202e612538336b416f2c25ad29ff769d8c7c171a",
	"assets/pokemon/anim/melmetal/anim.json": "b1a8e56787c6b41302afe346698a9956710d4910acf0ae1662259a07b646f26c",
	"assets/pokemon/anim/melmetal/attack_down_0.png": "642465ab3b9e393ea1a82e0870e62c50d112e497be9c008222d9db9e868f9df7",
	"assets/pokemon/anim/melmetal/attack_down_1.png": "5df5b0e4d9e7a06d1b21136ab1eae5ade7b43eb605c55a4df94ef7689b3cec3a",
	"assets/pokemon/anim/melmetal/attack_down_10.png": "1fa1ab14d3dcc6dd04669028b3a79752cbe5b19dd7ccd44501eae5d9135a18e9",
	"assets/pokemon/anim/melmetal/attack_down_2.png": "b60c56536ae388ef985498b54735cba9fff43b8a658ada6b7e7ee3e4b3a41e81",
	"assets/pokemon/anim/melmetal/attack_down_3.png": "10a450609c62f4bdbe200d89e1456238379f7198a9055c920113b29fde96a64c",
	"assets/pokemon/anim/melmetal/attack_down_4.png": "ac2ab6744c72d7790a2be2d0bd62d0c4960267734f6b9f4f08f4136c55867278",
	"assets/pokemon/anim/melmetal/attack_down_5.png": "27601a24ebc90e7fd4d582b799e26f7580a8a1abc7452be2cefda7a1218fd609",
	"assets/pokemon/anim/melmetal/attack_down_6.png": "ac2ab6744c72d7790a2be2d0bd62d0c4960267734f6b9f4f08f4136c55867278",
	"assets/pokemon/anim/melmetal/attack_down_7.png": "27601a24ebc90e7fd4d582b799e26f7580a8a1abc7452be2cefda7a1218fd609",
	"assets/pokemon/anim/melmetal/attack_down_8.png": "ac2ab6744c72d7790a2be2d0bd62d0c4960267734f6b9f4f08f4136c55867278",
	"assets/pokemon/anim/melmetal/attack_down_9.png": "76241a54e4df610ca10e4615041a7bb05b38100f270c946deb2531b5ffebbea3",
	"assets/pokemon/anim/melmetal/attack_up_0.png": "9987d3cbf1b0833c39b14ac9065b2543ea4032eed2be3f2e36664ce8af05a5e1",
	"assets/pokemon/anim/melmetal/attack_up_1.png": "00a746db73011e104b8495d5b04f95f9712c6845bc7bd381a234cea0608fb2d2",
	"assets/pokemon/anim/melmetal/attack_up_10.png": "2d556c58deda52abaf5dee89fa81a0fdfc10909ad92b699fd678c5e667dcb908",
	"assets/pokemon/anim/melmetal/attack_up_2.png": "5220dcb7cf2de628e86f87ac9e0d82ac469e6fcd1a0fe9fc84519addb56d9c1d",
	"assets/pokemon/anim/melmetal/attack_up_3.png": "291d031659d9170af297b3eb88d1a8abab91c08fe4a3e964789b7297a4e0f17d",
	"assets/pokemon/anim/melmetal/attack_up_4.png": "4edf06c67b44e8bce815871866e8d7b2d5ef42cabd44997f4281fc62a8e944fb",
	"assets/pokemon/anim/melmetal/attack_up_5.png": "dfa604e0bb67a92a1654663d7cc9fab66904d495b65bf007f93ba31176aa1063",
	"assets/pokemon/anim/melmetal/attack_up_6.png": "4edf06c67b44e8bce815871866e8d7b2d5ef42cabd44997f4281fc62a8e944fb",
	"assets/pokemon/anim/melmetal/attack_up_7.png": "dfa604e0bb67a92a1654663d7cc9fab66904d495b65bf007f93ba31176aa1063",
	"assets/pokemon/anim/melmetal/attack_up_8.png": "4edf06c67b44e8bce815871866e8d7b2d5ef42cabd44997f4281fc62a8e944fb",
	"assets/pokemon/anim/melmetal/attack_up_9.png": "9649b958d9e384893a995b6cd8d68d72d9e332487e6283bb701c136d45feef9c",
	"assets/pokemon/anim/melmetal/walk_down_0.png": "7cbc243e214ef99f7cd52c8bc765071fee46d648bb5074bafb859e64af344f03",
	"assets/pokemon/anim/melmetal/walk_down_1.png": "61ff04c65c589931fdccb4b29ea39c9ef31c71976edff11435e569ef8ae55736",
	"assets/pokemon/anim/melmetal/walk_down_2.png": "7cbc243e214ef99f7cd52c8bc765071fee46d648bb5074bafb859e64af344f03",
	"assets/pokemon/anim/melmetal/walk_down_3.png": "296d8b3eb4ae93cb0b457ff05d58c4755002ebfe0f2972067488d910bbc3a6cf",
	"assets/pokemon/anim/melmetal/walk_up_0.png": "aa7494a3d33a4978a7ab01fb144d70922c0778b0d58d0c397045c67eed178347",
	"assets/pokemon/anim/melmetal/walk_up_1.png": "03d56addb7698b90836fc61feb2a235571293e4835dc6c858cc77deff027204c",
	"assets/pokemon/anim/melmetal/walk_up_2.png": "aa7494a3d33a4978a7ab01fb144d70922c0778b0d58d0c397045c67eed178347",
	"assets/pokemon/anim/melmetal/walk_up_3.png": "855ee833d8d1f73bb9202f3c61c4ccf8cf66c45f10793cc49b78e68424756363",
	"assets/pokemon/ditto.png": "30c5aedd9df0e03b81bc0af7a4e90765509e3647a65454d84393e8f94ea27570",
	"assets/pokemon/ditto_shadow.png": "46e56ea242689f353b67ea849afe6d59cd99fe2be1ba10fcffc4989d90b06b32",
	"assets/pokemon/golden_egg.png": "459aec1b7dfaacb3dd38097a61b2a7adc674cf4e04a3a466568f916476a9178b",
	"assets/pokemon/golden_egg_shadow.png": "2c924f6a37f91d3f5e8d2e4bf8cfd13688aef39d084bb66af494f6e3baa76f0d",
	"assets/pokemon/melmetal.png": "1c60555f03a9cb8ed7e6777ddb94e4540566b0279f046dd52397f31600682caa",
	"assets/pokemon/melmetal_shadow.png": "4b35d0cd3aa665fe7bc3bfd207d3bbe269792f8513d962eb35cb09133c467862",
	"assets/pokemon/meltan.png": "cd7fc0840d2c2c34205f7d98d43e726d1ac021c35b13eeb0d2ad6a7cde8ed071",
	"assets/pokemon/meltan_shadow.png": "16e5978f8a5fe53934f86f5f32e3b06b1468160443717c7621c718584f621f0e",
	"assets/portraits/ditto.png": "04f5f6c14ff79bf394a58de9c9720bfec036953b6e4555422dc70040f2939969",
	"assets/portraits/melmetal.png": "a6a87a3df26e6adc2c842c12e89ec102a5edaaf8f4636bd100056f69af9b1161",
	"assets/portraits/meltan.png": "c85c46195815dba3eff80a4d88450e8a7745e6f15559cd9694572ae6b2f88614",
	"data/eggs.json": "46fe98048ec7fe12f870727e74ba2b2be7d55852dfc9459afb8875f202d6ad79",
}

const GOLDENS = [
	"DATA hatch=18 species=abra,azurill,bulbasaur,caterpie,charmander,gastly,geodude,gible,horsea,larvitar,litwick,machop,omanyte,pikachu,squirtle,timburr,treecko,zubat seed_offset=9400",
	"DATA hatch_stages=5 breeder=1 egg_chance=0.100 golden_chance=0.100 thresholds=1,2,3",
	"DATA ditto base=0.0050 per_reroll=0.0001 min_round=6 slots=6 no_clone=ditto,egg,golden_egg,melmetal,nest legendary_round=20 meltan_hp=50",
	"DATA textures=16 missing=0 anim=res://assets/pokemon/anim/melmetal",
	"DATA sizes golden_egg=24x32 melmetal=56x64 portrait=40x40 icon=90x90",
	"HATCHDRAW seed=9401 timburr,treecko,bulbasaur,larvitar,machop,squirtle,geodude,charmander,litwick,horsea,omanyte,gible,pikachu,zubat,caterpie,azurill,gastly,abra,geodude,azurill",
	"HATCHDRAW seed=9402 azurill,machop,gible,zubat,treecko,geodude,squirtle,caterpie,timburr,charmander,omanyte,abra,litwick,bulbasaur,gastly,pikachu,larvitar,horsea,timburr,horsea",
	"HATCHDRAW seed=1 timburr,gible,squirtle,treecko,gastly,bulbasaur,azurill,abra,charmander,machop,geodude,zubat,larvitar,horsea,litwick,caterpie,omanyte,pikachu,abra,squirtle",
	"CREATE adopt=true adopt_again=false adopt_non_egg=false",
	"CREATE ids=egg#1,egg#2,egg#3,golden_egg,egg#4,egg#5,, units=egg@2,0*1 egg#1@1,0*1 egg#2@3,0*1 egg#3@4,0*1 egg#4@6,0*1 egg#5@7,0*1 golden_egg@5,0*1 pikachu@0,0*1",
	"CREATE eggs=[egg:s0:timburr,egg#1:s0:treecko,egg#2:s0:bulbasaur,egg#3:s0:larvitar,egg#4:s0:squirtle,egg#5:s0:geodude,golden_egg:s0:G:machop] given=timburr,treecko,bulbasaur,larvitar,machop,squirtle,geodude chance=0.00/0.00 offer=- rerolls=0 melmetal=[] legendary=false",
	"BABY tier0 lll t0 b0 f0 g0 e[] c0.00/0.00 ; t0 b0 f0 g0 e[] c0.00/0.00 ; t0 b0 f0 g0 e[] c0.00/0.00 | azurill@0,0*1 pikachu@1,1*1",
	"BABY tier0 lwl t0 b0 f0 g0 e[] c0.00/0.00 ; t0 b0 f0 g0 e[] c0.00/0.00 ; t0 b0 f0 g0 e[] c0.00/0.00 | azurill@0,0*1 pikachu@1,1*1",
	"BABY tier0 lpl t0 b0 f0 g0 e[] c0.00/0.00 ; t0 b0 f0 g0 e[] c0.00/0.00 ; t0 b0 f0 g0 e[] c0.00/0.00 | azurill@0,0*1 pikachu@1,1*1",
	"BABY tier0 l5 t0 b0 f0 g0 e[] c0.00/0.00 ; t0 b0 f0 g0 e[] c0.00/0.00 ; t0 b0 f0 g0 e[] c0.00/0.00 ; t0 b0 f0 g0 e[] c0.00/0.00 ; t0 b0 f0 g0 e[] c0.00/0.00 | azurill@0,0*1 pikachu@1,1*1",
	"BABY tier1 lll t1 b1 f0 g0 e[] c0.10/0.00 ; t1 b1 f0 g0 e[] c0.20/0.00 ; t1 b1 f0 g0 e[] c0.30/0.00 | azurill@1,1*1 pikachu@2,1*1",
	"BABY tier1 lwl t1 b1 f0 g0 e[] c0.10/0.00 ; t1 b1 f0 g0 e[] c0.00/0.00 ; t1 b1 f0 g0 e[] c0.10/0.00 | azurill@1,1*1 pikachu@2,1*1",
	"BABY tier1 lpl t1 b1 f0 g0 e[] c0.10/0.00 ; t1 b1 f0 g0 e[] c0.10/0.00 ; t1 b1 f0 g0 e[] c0.20/0.00 | azurill@1,1*1 pikachu@2,1*1",
	"BABY tier1 l5 t1 b1 f0 g0 e[] c0.10/0.00 ; t1 b1 f0 g0 e[] c0.20/0.00 ; t1 b1 f0 g0 e[] c0.30/0.00 ; t1 b1 f1 g0 e[egg] c0.00/0.00 ; t1 b1 f0 g0 e[] c0.10/0.00 | azurill@1,1*1 egg@0,0*1 pikachu@2,1*1",
	"BABY tier2 lll t2 b2 f1 g0 e[egg] c0.00/0.00 ; t2 b2 f1 g0 e[egg#1] c0.00/0.00 ; t2 b2 f1 g0 e[egg#2] c0.00/0.00 | azurill@1,1*1 azurill#1@2,1*1 egg@0,0*1 egg#1@1,0*1 egg#2@2,0*1",
	"BABY tier2 lwl t2 b2 f1 g0 e[egg] c0.00/0.00 ; t2 b2 f0 g0 e[] c0.00/0.00 ; t2 b2 f1 g0 e[egg#1] c0.00/0.00 | azurill@1,1*1 azurill#1@2,1*1 egg@0,0*1 egg#1@1,0*1",
	"BABY tier2 lpl t2 b2 f1 g0 e[egg] c0.00/0.00 ; t2 b2 f0 g0 e[] c0.00/0.00 ; t2 b2 f1 g0 e[egg#1] c0.00/0.00 | azurill@1,1*1 azurill#1@2,1*1 egg@0,0*1 egg#1@1,0*1",
	"BABY tier2 l5 t2 b2 f1 g0 e[egg] c0.00/0.00 ; t2 b2 f1 g0 e[egg#1] c0.00/0.00 ; t2 b2 f1 g0 e[egg#2] c0.00/0.00 ; t2 b2 f1 g0 e[egg#3] c0.00/0.00 ; t2 b2 f1 g0 e[egg] c0.00/0.00 | azurill@1,1*1 azurill#1@2,1*1 egg@4,0*1 egg#2@2,0*1 egg#3@3,0*1 larvitar@1,0*1 timburr@0,0*1",
	"BABY tier3 lll t3 b3 f1 g0 e[egg] c0.00/0.30 ; t3 b3 f1 g1 e[golden_egg] c0.00/0.00 ; t3 b3 f1 g1 e[golden_egg#1] c0.00/0.00 | azurill@1,1*1 azurill#1@2,1*1 azurill#2@3,1*2 egg@0,0*1 golden_egg@1,0*1 golden_egg#1@2,0*1",
	"BABY tier3 lwl t3 b3 f1 g0 e[egg] c0.00/0.30 ; t3 b3 f0 g0 e[] c0.00/0.00 ; t3 b3 f1 g0 e[egg#1] c0.00/0.30 | azurill@1,1*1 azurill#1@2,1*1 azurill#2@3,1*2 egg@0,0*1 egg#1@1,0*1",
	"BABY tier3 lpl t3 b3 f1 g0 e[egg] c0.00/0.30 ; t3 b3 f0 g0 e[] c0.00/0.30 ; t3 b3 f1 g1 e[golden_egg] c0.00/0.00 | azurill@1,1*1 azurill#1@2,1*1 azurill#2@3,1*2 egg@0,0*1 golden_egg@1,0*1",
	"BABY tier3 l5 t3 b3 f1 g0 e[egg] c0.00/0.30 ; t3 b3 f1 g1 e[golden_egg] c0.00/0.00 ; t3 b3 f1 g1 e[golden_egg#1] c0.00/0.00 ; t3 b3 f1 g0 e[egg#1] c0.00/0.30 ; t3 b3 f1 g1 e[golden_egg#2] c0.00/0.00 | azurill@1,1*1 azurill#1@2,1*1 azurill#2@3,1*2 egg#1@3,0*1 golden_egg#1@2,0*1 golden_egg#2@4,0*1 timburr@1,0*1 treecko@0,0*1",
	"BABYSEEDS tier=1 seeds=200 with_egg=16 golden=0",
	"BABYSEEDS tier=2 seeds=200 with_egg=200 golden=0",
	"BABYSEEDS tier=3 seeds=200 with_egg=200 golden=51",
	"BABYFULL found=1 eggs=0 eggs=[] given= chance=0.00/0.00 offer=- rerolls=0 melmetal=[] legendary=false",
	"BABYABORT tier=0 found=0 eggs=[] given= chance=0.00/0.00 offer=- rerolls=0 melmetal=[] legendary=false",
	"HATCH babies=0 r1 t0 hatched[] emera=0 ; r2 t0 hatched[] emera=0 ; r3 t0 hatched[] emera=0 ; r4 t0 hatched[] emera=0 ; r5 t0 hatched[egg->timburr@4,0,golden_egg->treecko@0,0 G] emera=1 ; r6 t0 hatched[] emera=0 | timburr@4,0*1 treecko@0,0*1 | eggs=[] given=timburr,treecko chance=0.00/0.00 offer=- rerolls=0 melmetal=[] legendary=false",
	"HATCH babies=2 r1 t2 hatched[] emera=0 ; r2 t2 hatched[] emera=0 ; r3 t2 hatched[] emera=0 ; r4 t2 hatched[egg->timburr@4,0,golden_egg->treecko@0,0 G] emera=1 ; r5 t2 hatched[] emera=0 ; r6 t2 hatched[] emera=0 | azurill@1,1*1 azurill#1@2,1*1 timburr@4,0*1 treecko@0,0*1 | eggs=[] given=timburr,treecko chance=0.00/0.00 offer=- rerolls=0 melmetal=[] legendary=false",
	"HATCHMERGE egg->timburr#2 merged=timburr",
	"HATCHMERGE units=timburr@1,1*2",
	"HATCHGONE hatched=0 eggs=[] given=timburr chance=0.00/0.00 offer=- rerolls=0 melmetal=[] legendary=false",
	"OFFER rounds 1..39 (cleared after each hit): 20:melmetal,34:ditto eggs=[] given= chance=0.00/0.00 offer=- rerolls=0 melmetal=[] legendary=true",
	"OFFER manual 2000 rerolls at round 6: hits=84 first=27 rerolls_left=34",
	"OFFER seed1 owns_melmetal_from_200: 30:ditto,53:ditto,83:ditto,101:ditto,135:ditto,160:ditto,163:ditto,164:ditto,170:ditto,209:meltan,252:meltan,257:meltan,277:meltan,300:meltan,342:meltan,382:meltan",
	"OFFER locked offer=ditto draws=none",
	"OFFER legendary eggs=[] given= chance=0.00/0.00 offer=melmetal rerolls=1 melmetal=[] legendary=true",
	"OFFER legendary_once offer=melmetal",
	"BUY poor=- ditto=ditto meltan=meltan fight_phase=- autogrant=melmetal again=- gold=0 units=ditto@1,0*1 melmetal@3,0*3 meltan@2,0*1 pikachu@0,0*1",
	"BUY full_bench autogrant=- offer=-",
	"BUY melmetal name=Melmetal rarity=Legendary stars=3 placed=true ditto_placed=false owns=true",
	"DROP ditto->1,1 PICK ok=false kind=- unit=- target=melmetal items= merged=",
	"DROP ditto->4,0 PICK ok=false kind=- unit=- target=nest items= merged=",
	"DROP ditto->5,0 PICK ok=false kind=- unit=- target=egg items= merged=",
	"DROP ditto->0,2 PICK ok=false kind=- unit=- target=- items= merged=",
	"DROP ditto->7,0 PICK ok=false kind=- unit=- target=- items= merged=",
	"DROP ditto->2,1 FIGHT ok=false kind=- unit=- target=- items= merged=",
	"DROP ditto->3,0 FIGHT ok=true kind=clone unit=pikachu#1 target=pikachu items=magnet merged=",
	"DROP ditto#1->2,1 PICK ok=true kind=clone unit=charmander#2 target=charmander items= merged=charmander",
	"DROP meltan->3,0 PICK ok=false kind=- unit=- target=pikachu items= merged=",
	"DROP meltan->1,1 FIGHT ok=false kind=- unit=- target=- items= merged=",
	"DROP meltan->1,1 PICK ok=true kind=merge unit=melmetal target=melmetal items=charcoal,heart_scale merged=",
	"DROP pikachu->1,1 PICK ok=false kind=- unit=- target=melmetal items= merged=",
	"DROP ditto->3,1 PICK ok=false kind=- unit=- target=- items= merged=",
	"DROP units=charmander@2,1*2 eevee@3,1*1 egg@5,0*1 melmetal@1,1*3 nest@4,0*1 pikachu@3,0*1 pikachu#1@0,0*1 eggs=[] given= chance=0.00/0.00 offer=- rerolls=0 melmetal=[melmetal:+50] legendary=false",
	"SELL egg(Special,1*)=1+1 golden_egg(Special,1*)=1+9 ditto(Special,1*)=1+4 meltan(Special,1*)=1-1 melmetal(Legendary,3*)=7+3 pikachu(Common,1*)=1+0 egg(Epic,1*)=4-2",
	"COMBAT plain entities=6 melmetal hp=320/320 atk=35 speed=36 bonus=0 converted=0 result=WIN time=10860 alive0=2 no_merge_unchanged=true",
	"COMBAT bonus100 entities=6 melmetal hp=420/420 atk=35 speed=36 bonus=100 converted=0 result=WIN time=10860 alive0=2 no_merge_unchanged=true",
	"COMBAT magnet entities=6 melmetal hp=370/370 atk=40 speed=36 bonus=50 converted=5 result=WIN time=9600 alive0=2 no_merge_unchanged=true",
	"COMBAT xray entities=6 melmetal hp=320/320 atk=60 speed=36 bonus=0 converted=25 result=WIN time=9180 alive0=2 no_merge_unchanged=true",
	"COMBAT without_inject entities=0",
	"TEXT baby n=0 tier=0 'Babies 0: need 1 for Hatcher'",
	"TEXT baby n=1 tier=1 'Babies 1: Hatcher'",
	"TEXT baby n=2 tier=2 'Babies 2: Breeder'",
	"TEXT baby n=3 tier=3 'Babies 3: Golden Eggs'",
	"TEXT baby n=4 tier=3 'Babies 4: Golden Eggs'",
	"TEXT eggs 'Eggs 2: next hatch in 4' 'Eggs 2: next hatch in 3' 'Eggs 0'",
	"TEXT offer=- gold=0 name='No offer' price='' can_buy=false art=res://assets/eggs/egg_for_sell.png hint='Ditto, Meltan and legendary offers appear here.'",
	"TEXT offer=- gold=5 name='No offer' price='' can_buy=false art=res://assets/eggs/egg_for_sell.png hint='Ditto, Meltan and legendary offers appear here.'",
	"TEXT offer=ditto gold=0 name='Ditto' price='5 gold' can_buy=false art=res://assets/portraits/ditto.png hint='Drop Ditto on a unit to copy it (1 star). Not Legendary, Egg or Ditto.'",
	"TEXT offer=ditto gold=5 name='Ditto' price='5 gold' can_buy=true art=res://assets/portraits/ditto.png hint='Drop Ditto on a unit to copy it (1 star). Not Legendary, Egg or Ditto.'",
	"TEXT offer=meltan gold=0 name='Meltan' price='Free' can_buy=true art=res://assets/portraits/meltan.png hint='Drop Meltan on Melmetal: +50 permanent max HP.'",
	"TEXT offer=meltan gold=5 name='Meltan' price='Free' can_buy=true art=res://assets/portraits/meltan.png hint='Drop Meltan on Melmetal: +50 permanent max HP.'",
	"TEXT offer=melmetal gold=0 name='Melmetal' price='Free' can_buy=true art=res://assets/portraits/melmetal.png hint='Legendary, free. Taken automatically when the fight starts.'",
	"TEXT offer=melmetal gold=5 name='Melmetal' price='Free' can_buy=true art=res://assets/portraits/melmetal.png hint='Legendary, free. Taken automatically when the fight starts.'",
	"BADGE egg egg text=4 golden=false center=1080,782",
	"BADGE egg golden_egg text=4 golden=true center=696,782",
	"BADGE melmetal melmetal text=+50 HP at=834,614",
	"BADGE tier2 egg egg text=3 golden=false center=1080,782",
	"BADGE tier2 egg golden_egg text=3 golden=true center=696,782",
	"BADGE tier2 melmetal melmetal text=+50 HP at=834,614",
	"BADGE fight egg egg text=4 golden=false center=1080,782",
	"BADGE fight egg golden_egg text=4 golden=true center=696,782",
	"LAYOUT panel=340,320 270x204 inside=10/10 overlaps=[] hud_hits=[]",
	"LAYOUT rects BABY_ICON=12,142 26x26 BABY_TEXT=44,142 214x26 BUY=166,50 92x28 EGG_ICON=12,172 26x26 EGG_TEXT=44,172 214x26 HINT=12,98 246x40 OFFER_ART=12,30 64x64 OFFER_NAME=84,30 174x20 OFFER_PRICE=84,52 74x20 TITLE=12,4 246x22",
	"MAIN start lobby_seed=1 placed_units=bulbasaur@1,1*1 charmander@2,1*1 egg@4,0*1 golden_egg@0,0*1 nest@5,1*1 pikachu@6,1*1 squirtle@3,0*1 golden=golden_egg eggs=[egg:s0:timburr,golden_egg:s0:G:treecko] given=timburr,treecko chance=0.00/0.00 offer=- rerolls=0 melmetal=[] legendary=false",
	"MAIN fight1 result=WIN round=2 tier=0 hatched=[] emera_gain=0 eggs=[egg:s1:timburr,golden_egg:s1:G:treecko] given=timburr,treecko chance=0.00/0.00 offer=- rerolls=0 melmetal=[] legendary=false",
	"MAIN fight2 result=WIN round=3 tier=0 hatched=[] emera_gain=0 eggs=[egg:s2:timburr,golden_egg:s2:G:treecko] given=timburr,treecko chance=0.00/0.00 offer=- rerolls=0 melmetal=[] legendary=false",
	"MAIN fight3 result=WIN round=4 tier=0 hatched=[] emera_gain=0 eggs=[egg:s3:timburr,golden_egg:s3:G:treecko] given=timburr,treecko chance=0.00/0.00 offer=- rerolls=0 melmetal=[] legendary=false",
	"MAIN fight4 result=LOSS round=5 tier=0 hatched=[] emera_gain=0 eggs=[egg:s4:timburr,golden_egg:s4:G:treecko] given=timburr,treecko chance=0.00/0.00 offer=- rerolls=0 melmetal=[] legendary=false",
	"MAIN fight5 result=LOSS round=6 tier=0 hatched=[egg->timburr@4,0,golden_egg->treecko@0,0 G] emera_gain=1 eggs=[] given=timburr,treecko chance=0.00/0.00 offer=- rerolls=0 melmetal=[] legendary=false",
	"MAIN after5 units=bulbasaur@1,1*1 charmander@2,1*1 nest@5,1*1 pikachu@6,1*1 squirtle@3,0*1 timburr@4,0*1 treecko@0,0*1 plain_emera=0 expected_emera=1 gold=45",
	"MAIN baby result=LOSS round=13 tier=3 babies=3 found=1 golden=false eggs=egg#1 units=azurill@3,1*1 azurill#1@4,1*1 azurill#2@7,1*2 bulbasaur@1,1*1 charmander@2,1*1 egg@4,0*1 egg#1@0,0*1 nest@5,1*1 pikachu@6,1*1 squirtle@3,0*1 eggs=[egg:s1:timburr,egg#1:s1:zubat] given=timburr,zubat chance=0.00/0.30 offer=- rerolls=0 melmetal=[] legendary=false",
	"MAIN ditto bought=ditto gold=7 drop=true kind=clone unit=pikachu#1 units=bulbasaur@1,1*1 charmander@2,1*1 egg@4,0*1 nest@5,1*1 pikachu@6,1*1 pikachu#1@0,0*1 squirtle@3,0*1",
	"MAIN ditto2 bought=ditto gold=2 drop_on_nest=false nest_at=5,1",
	"MAIN melmetal bought=melmetal at=3,1 meltan=meltan,meltan merges=true,true equip_magnet=true eggs=[egg:s0:timburr] given=timburr chance=0.00/0.00 offer=- rerolls=1 melmetal=[melmetal:+100] legendary=false units=bulbasaur@1,1*1 charmander@2,1*1 ditto@1,0*1 egg@4,0*1 melmetal@3,1*3 nest@5,1*1 pikachu@6,1*1 pikachu#1@0,0*1 squirtle@3,0*1",
	"MAIN melmetal_fight opponent=pve entities=7 melmetal hp=420/420 atk=40 speed=36 bonus=100 converted=5 result=WIN time=2520 hp0=722 plain_entities=6",
	"MAIN sell ditto:true plain=+1 expected=+5 melmetal:true plain=+7 expected=+10 egg:true plain=+4 expected=+2",
]

func check(condition: bool, message: String) -> void:
	if condition:
		passed += 1
	else:
		failed += 1
		print("FAIL ", message)
		push_error(message)

func _gold(parts: Array) -> void:
	var actual: String = ""
	for part in parts:
		# All parts are preformatted strings, integers or booleans.
		match typeof(part):
			TYPE_STRING:
				actual += str(part)
			TYPE_INT:
				actual += "%d" % int(part)
			TYPE_BOOL:
				actual += "true" if bool(part) else "false"
			_:
				check(false, "unformatted golden part at line %d" % golden_index)
				return
	var expected: String = GOLDENS[golden_index] if golden_index < GOLDENS.size() else "<no golden>"
	check(actual == expected, "golden %d: expected %s; got %s" % [golden_index, expected, actual])
	golden_index += 1

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	root.size = Vector2i(1920, 1080)
	cfg = EggData.load_config()
	syn = SynergyModel.load_config()
	evo = EvolutionData.load_config()
	check(PINS.size() == 368, "pin count")
	for path in PINS:
		check(FileAccess.get_sha256("res://" + str(path)) == str(PINS[path]), "SHA-256 " + str(path))
	check(EggData.validate(cfg), "config valid")
	_data()
	_hatch_draws()
	_baby()
	_hatching()
	_offers()
	_drops()
	_sell()
	_combat()
	_texts()
	_layout()
	_direct_checks()
	await _main_goldens()
	await _main_ui()
	check(golden_index == GOLDENS.size(), "all reference lines compared")
	check(passed + failed >= 500, "at least 500 checks")
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)

func _board(units: Array) -> BoardModel:
	# units: [id, x, y, stars]
	var b := BoardModel.new()
	b.level = 9
	for d in units:
		var species := EggData.species_of(str(d[0]))
		var u := EggData.make_unit(cfg, species, str(d[0]), int(d[1]), int(d[2]))
		if d.size() > 3:
			u.stars = int(d[3])
		b.add_unit(u)
	return b

func _units_str(b: BoardModel) -> String:
	var ids: Array = b.units.keys()
	ids.sort()
	var parts: Array[String] = []
	for id in ids:
		var u: UnitData = b.units[id]
		parts.append("%s@%d,%d*%d" % [id, u.position_x, u.position_y, u.stars])
	return " ".join(parts)

func _data() -> void:
	var missing := 0
	var paths: Array = []
	for k in cfg.art.icons:
		paths.append(cfg.art.icons[k])
	for k in cfg.art.portraits:
		paths.append(cfg.art.portraits[k])
	for k in cfg.art.sprites:
		paths.append(cfg.art.sprites[k])
	for s in ["golden_egg", "ditto", "meltan", "melmetal"]:
		paths.append(EvolutionData.sprite_path(s, 1))
		paths.append(EvolutionData.shadow_path(s, 1))
	for p in paths:
		if not ResourceLoader.exists(str(p), "Texture2D"):
			missing += 1
	_gold(["DATA hatch=", cfg.hatch.species.size(), " species=", ",".join(cfg.hatch.species), " seed_offset=%d" % int(cfg.rng.seed_offset)])
	_gold(["DATA hatch_stages=%d breeder=%d egg_chance=%.3f golden_chance=%.3f thresholds=%s" % [int(cfg.eggs.hatch_stages), int(cfg.eggs.breeder_stages_earlier), float(cfg.eggs.egg_chance), float(cfg.eggs.golden_egg_chance), ",".join(PackedStringArray(cfg.baby.unit_thresholds.map(func(v): return "%d" % int(v))))]])
	_gold(["DATA ditto base=%.4f per_reroll=%.4f min_round=%d slots=%d no_clone=%s legendary_round=%d meltan_hp=%d" % [float(cfg.ditto.base_rate), float(cfg.ditto.rate_per_reroll), int(cfg.ditto.min_round), int(cfg.ditto.shop_slots), ",".join(cfg.ditto.no_clone), int(cfg.legendary.round), int(cfg.meltan.melmetal_max_hp)]])
	_gold(["DATA textures=", paths.size(), " missing=", missing, " anim=", EvolutionData.anim_dir("melmetal", 3)])
	check(missing == 0, "textures")
	var s1 := load(str(cfg.art.sprites.golden_egg)) as Texture2D
	var s2 := load(EvolutionData.sprite_path("melmetal", 3)) as Texture2D
	var p1 := load(str(cfg.art.portraits.ditto)) as Texture2D
	var i1 := load(str(cfg.art.icons.egg)) as Texture2D
	_gold(["DATA sizes golden_egg=%dx%d melmetal=%dx%d portrait=%dx%d icon=%dx%d" % [s1.get_width(), s1.get_height(), s2.get_width(), s2.get_height(), p1.get_width(), p1.get_height(), i1.get_width(), i1.get_height()]])
	for s in cfg.hatch.species:
		check(syn.species_types.has(str(s)) and CombatData.load_stats().has(str(s)), "hatch species known " + str(s))
	for s in ["egg", "golden_egg", "ditto", "meltan", "melmetal"]:
		check(not CombatData.load_stats().has(s) or s == "egg", "not in combat stats " + s)

func _hatch_draws() -> void:
	for seed in [9401, 9402, 1]:
		var m := EggModel.new(seed, cfg)
		var out: Array[String] = []
		for i in range(20):
			out.append(m._draw_hatch())
		_gold(["HATCHDRAW seed=%d %s" % [seed, ",".join(out)]])
	# create_egg placement and full bench
	var b := _board([["pikachu", 0, 0], ["egg", 2, 0]])
	var m := EggModel.new(9401, cfg)
	_gold(["CREATE adopt=", m.adopt(b, "egg"), " adopt_again=", m.adopt(b, "egg"), " adopt_non_egg=", m.adopt(b, "pikachu")])
	var made: Array[String] = []
	for i in range(8):
		made.append(m.create_egg(b, i == 3))
	_gold(["CREATE ids=", ",".join(made), " units=", _units_str(b)])
	_gold(["CREATE ", m.snapshot()])

func _baby() -> void:
	# boards: azurill units on the battle rows; bench units never count
	var setups := [
		["tier0", [["pikachu", 1, 1], ["azurill", 0, 0]]],
		["tier1", [["azurill", 1, 1], ["pikachu", 2, 1]]],
		["tier2", [["azurill", 1, 1], ["azurill#1", 2, 1]]],
		["tier3", [["azurill", 1, 1], ["azurill#1", 2, 1], ["azurill#2", 3, 1, 2]]]]
	var seqs := {
		"lll": [[true, false], [true, false], [true, false]],
		"lwl": [[true, false], [false, false], [true, false]],
		"lpl": [[true, false], [false, true], [true, false]],
		"l5": [[true, false], [true, false], [true, false], [true, false], [true, false]]}
	for s in setups:
		for q in ["lll", "lwl", "lpl", "l5"]:
			var b := _board(s[1])
			var m := EggModel.new(9401, cfg)
			var log: Array[String] = []
			for step in seqs[q]:
				var r := m.after_fight(b, null, syn, {"completed": true, "lost": step[0], "pve": step[1]})
				log.append("t%d b%d f%d g%s e[%s] c%.2f/%.2f" % [int(r.tier), int(r.babies), int(r.found), "1" if bool(r.golden) else "0", ",".join(r.eggs), m.egg_chance, m.golden_chance])
			_gold(["BABY %s %s %s | %s" % [s[0], q, " ; ".join(log), _units_str(b)]])
	# many seeds, tier 1 single loss: how often an egg appears
	for tier in [1, 2, 3]:
		var hits := 0
		var goldens := 0
		for seed in range(1, 201):
			var units: Array = [["azurill", 1, 1]]
			if tier >= 2:
				units.append(["azurill#1", 2, 1])
			if tier >= 3:
				units.append(["azurill#2", 3, 1, 2])
			var b := _board(units)
			var m := EggModel.new(seed, cfg)
			var r := m.after_fight(b, null, syn, {"completed": true, "lost": true, "pve": false})
			hits += 1 if int(r.found) > 0 else 0
			goldens += 1 if bool(r.golden) else 0
		_gold(["BABYSEEDS tier=%d seeds=200 with_egg=%d golden=%d" % [tier, hits, goldens]])
	# full bench: eggs found but not given; not completed: nothing
	var b2 := _board([["azurill", 1, 1], ["azurill#1", 2, 1], ["p0", 0, 0], ["p1", 1, 0], ["p2", 2, 0], ["p3", 3, 0], ["p4", 4, 0], ["p5", 5, 0], ["p6", 6, 0], ["p7", 7, 0]])
	var m2 := EggModel.new(9401, cfg)
	var r2 := m2.after_fight(b2, null, syn, {"completed": true, "lost": true, "pve": false})
	_gold(["BABYFULL found=%d eggs=%d %s" % [int(r2.found), r2.eggs.size(), m2.snapshot()]])
	var r3 := m2.after_fight(b2, null, syn, {"completed": false, "lost": true, "pve": false})
	_gold(["BABYABORT tier=%d found=%d %s" % [int(r3.tier), int(r3.found), m2.snapshot()]])

func _hatching() -> void:
	# tier 0: 5 rounds; tier 2: 4 rounds; golden egg gives emera; merge on hatch
	for tier_units in [[], [["azurill", 1, 1], ["azurill#1", 2, 1]]]:
		var units: Array = [["egg", 4, 0]]
		units.append_array(tier_units)
		var b := _board(units)
		var m := EggModel.new(9401, cfg)
		m.adopt(b, "egg")
		m.create_egg(b, true)
		var log: Array[String] = []
		for i in range(6):
			var r := m.after_fight(b, null, syn, {"completed": true, "lost": false, "pve": false})
			var hs: Array[String] = []
			for h in r.hatched:
				hs.append("%s->%s@%d,%d%s" % [h.egg, h.unit, int(h.x), int(h.y), " G" if bool(h.golden) else ""])
			log.append("r%d t%d hatched[%s] emera=%d" % [i + 1, int(r.tier), ",".join(hs), int(r.emera)])
		_gold(["HATCH babies=%d %s | %s | %s" % [tier_units.size(), " ; ".join(log), _units_str(b), m.snapshot()]])
	# merge: two 1-star copies of the hatch species already owned
	var probe := EggModel.new(9401, cfg)
	var first := probe._draw_hatch()
	var b2 := _board([["egg", 4, 0], [first, 1, 1], [first + "#1", 0, 0]])
	var merge := MergeModel.new(b2, evo)
	var m2 := EggModel.new(9401, cfg)
	m2.adopt(b2, "egg")
	for i in range(5):
		var r := m2.after_fight(b2, merge, syn, {"completed": true, "lost": false, "pve": false})
		for h in r.hatched:
			_gold(["HATCHMERGE %s->%s merged=%s" % [h.egg, h.unit, ",".join(h.merged)]])
	_gold(["HATCHMERGE units=", _units_str(b2)])
	# a sold egg is forgotten; reconcile drops eggs that left the board
	var b3 := _board([["egg", 4, 0]])
	var m3 := EggModel.new(9401, cfg)
	m3.adopt(b3, "egg")
	b3.remove_unit("egg")
	var r3 := m3.after_fight(b3, null, syn, {"completed": true, "lost": false, "pve": false})
	_gold(["HATCHGONE hatched=%d %s" % [r3.hatched.size(), m3.snapshot()]])

func _offers() -> void:
	var m := EggModel.new(9401, cfg)
	var log: Array[String] = []
	for r in range(1, 40):
		m.on_round_advanced(r, false, false)
		if not m.offer.is_empty():
			log.append("%d:%s" % [r, m.offer])
			m.offer = ""
	_gold(["OFFER rounds 1..39 (cleared after each hit): ", ",".join(log), " ", m.snapshot()])
	var m2 := EggModel.new(9401, cfg)
	var hits := 0
	var first := -1
	for i in range(1, 2001):
		m2.roll_offer(6, false, true, false)
		if not m2.offer.is_empty():
			hits += 1
			if first < 0:
				first = i
			m2.offer = ""
	_gold(["OFFER manual 2000 rerolls at round 6: hits=%d first=%d rerolls_left=%d" % [hits, first, m2.rerolls_since_ditto]])
	var m3 := EggModel.new(1, cfg)
	var seq: Array[String] = []
	for i in range(400):
		m3.roll_offer(10, i >= 200, true, false)
		if not m3.offer.is_empty():
			seq.append("%d:%s" % [i, m3.offer])
			m3.offer = ""
	_gold(["OFFER seed1 owns_melmetal_from_200: ", ",".join(seq)])
	# locked keeps the offer, no draws; melmetal offer survives rolls
	var m4 := EggModel.new(9401, cfg)
	m4.offer = "ditto"
	var before := m4.rng.state
	m4.roll_offer(10, false, false, true)
	_gold(["OFFER locked offer=%s draws=%s" % [m4.offer, "none" if m4.rng.state == before else "some"]])
	m4.on_round_advanced(20, false, false)
	m4.on_round_advanced(21, false, false)
	m4.roll_offer(21, false, true, false)
	_gold(["OFFER legendary ", m4.snapshot()])
	m4.on_round_advanced(20, false, false)
	_gold(["OFFER legendary_once offer=%s" % m4.offer])
	# buying
	var b := _board([["pikachu", 0, 0]])
	b.gold = 4
	var m5 := EggModel.new(9401, cfg)
	m5.offer = "ditto"
	var a := m5.buy_offer(b)
	b.gold = 5
	var a2 := m5.buy_offer(b)
	m5.offer = "meltan"
	b.gold = 0
	var a3 := m5.buy_offer(b)
	m5.offer = "melmetal"
	b.phase = BoardModel.PHASE_FIGHT
	var a4 := m5.buy_offer(b)
	b.phase = BoardModel.PHASE_PICK
	var a5 := m5.on_fight_start(b)
	var a6 := m5.on_fight_start(b)
	_gold(["BUY poor=%s ditto=%s meltan=%s fight_phase=%s autogrant=%s again=%s gold=%d units=%s" % [a if not a.is_empty() else "-", a2, a3, a4 if not a4.is_empty() else "-", a5, a6 if not a6.is_empty() else "-", b.gold, _units_str(b)]])
	var fb := _board([["p0", 0, 0], ["p1", 1, 0], ["p2", 2, 0], ["p3", 3, 0], ["p4", 4, 0], ["p5", 5, 0], ["p6", 6, 0], ["p7", 7, 0]])
	var m6 := EggModel.new(9401, cfg)
	m6.offer = "melmetal"
	var lost := m6.on_fight_start(fb)
	_gold(["BUY full_bench autogrant=%s offer=%s" % [lost if not lost.is_empty() else "-", m6.offer if not m6.offer.is_empty() else "-"]])
	var u := b.get_unit("melmetal")
	_gold(["BUY melmetal name=%s rarity=%s stars=%d placed=%s ditto_placed=%s owns=%s" % [u.unit_name, u.rarity, u.stars, u.can_be_placed, b.get_unit("ditto").can_be_placed, m5.owns_melmetal(b)]])

func _drops() -> void:
	var b := _board([["ditto", 0, 0], ["ditto#1", 1, 0], ["meltan", 2, 0], ["pikachu", 3, 0], ["nest", 4, 0], ["egg", 5, 0], ["melmetal", 1, 1], ["charmander", 2, 1], ["charmander#1", 6, 0], ["eevee", 3, 1]])
	b.get_unit("ditto").items.assign(["magnet"])
	b.get_unit("meltan").items.assign(["charcoal", "heart_scale"])
	var merge := MergeModel.new(b, evo)
	var m := EggModel.new(9401, cfg)
	var tries := [["ditto", 1, 1, "PICK"], ["ditto", 4, 0, "PICK"], ["ditto", 5, 0, "PICK"], ["ditto", 0, 2, "PICK"], ["ditto", 7, 0, "PICK"],
		["ditto", 2, 1, "FIGHT"], ["ditto", 3, 0, "FIGHT"], ["ditto#1", 2, 1, "PICK"], ["meltan", 3, 0, "PICK"], ["meltan", 1, 1, "FIGHT"], ["meltan", 1, 1, "PICK"],
		["pikachu", 1, 1, "PICK"], ["ditto", 3, 1, "PICK"]]
	for t in tries:
		b.phase = str(t[3])
		var r := m.drop(b, merge, str(t[0]), int(t[1]), int(t[2]))
		_gold(["DROP %s->%d,%d %s ok=%s kind=%s unit=%s target=%s items=%s merged=%s" % [t[0], int(t[1]), int(t[2]), t[3], r.ok, r.kind if not str(r.kind).is_empty() else "-", r.unit if not str(r.unit).is_empty() else "-", r.target if not str(r.target).is_empty() else "-", ",".join(r.returned_items), ",".join(r.merged)]])
	b.phase = BoardModel.PHASE_PICK
	_gold(["DROP units=", _units_str(b), " ", m.snapshot()])

func _sell() -> void:
	var units: Array[UnitData] = []
	for s in ["egg", "golden_egg", "ditto", "meltan", "melmetal", "pikachu"]:
		units.append(EggData.make_unit(cfg, s, s, 0, 0))
	units.append(UnitData.new("egg", "Egg", "Epic", 1, 4, 0, false, true, true, true))
	var parts: Array[String] = []
	for u in units:
		parts.append("%s(%s,%d*)=%d%+d" % [u.id, u.rarity, u.stars, u.sell_price(), EggData.sell_adjust(cfg, u)])
	_gold(["SELL ", " ".join(parts)])

func _combat() -> void:
	var setups := [["plain", 0, []], ["bonus100", 100, []], ["magnet", 50, ["magnet"]], ["xray", 0, ["xray_vision"]]]
	for s in setups:
		var mel := EggData.make_unit(cfg, "melmetal", "melmetal", 3, 3)
		mel.items.assign(s[2])
		var pik := EggData.make_unit(cfg, "pikachu", "pikachu", 4, 3)
		var players: Array[UnitData] = [mel, pik]
		var c := CombatModel.new()
		c.star_stats = evo.get("star_stats", {})
		c.star_no_merge = evo.get("no_merge", [])
		c.star_max_stars = int(evo.get("max_stars", 3))
		c.use_synergies = true
		c.synergy_config = syn
		var before_no_merge: int = (evo.get("no_merge", []) as Array).size()
		EggData.inject_species(cfg, c)
		c.setup(players, CombatData.ENEMY_ROSTER.slice(0, 4))
		var lines := EggData.prepare_combat(cfg, c, {"melmetal": int(s[1])})
		while not c.finished:
			c.step(20)
		var alive := 0
		for e in c.entities:
			if e.team == 0 and e.hp > 0:
				alive += 1
		_gold(["COMBAT %s entities=%d %s result=%s time=%d alive0=%d no_merge_unchanged=%s" % [s[0], c.entities.size(), " ".join(lines), c.result, c.time_ms, alive, (evo.get("no_merge", []) as Array).size() == before_no_merge]])
	var c2 := CombatModel.new()
	var players2: Array[UnitData] = [EggData.make_unit(cfg, "melmetal", "melmetal", 3, 3)]
	c2.setup(players2, [])
	_gold(["COMBAT without_inject entities=%d" % c2.entities.size()])

func _texts() -> void:
	for n in [0, 1, 2, 3, 4]:
		_gold(["TEXT baby n=%d tier=%d '%s'" % [n, EggData.baby_tier(cfg, n), EggData.baby_line(cfg, n, EggData.baby_tier(cfg, n))]])
	var b := _board([["egg", 4, 0], ["melmetal", 2, 1]])
	var m := EggModel.new(9401, cfg)
	m.adopt(b, "egg")
	m.create_egg(b, true)
	m.after_fight(b, null, syn, {"completed": true, "lost": false, "pve": false})
	m.melmetal_hp["melmetal"] = 50
	_gold(["TEXT eggs '%s' '%s' '%s'" % [EggData.egg_line(m.all_rounds_left(0)), EggData.egg_line(m.all_rounds_left(2)), EggData.egg_line([])]])
	for o in ["", "ditto", "meltan", "melmetal"]:
		for gold in [0, 5]:
			var v := EggData.offer_view(cfg, o, gold)
			_gold(["TEXT offer=%s gold=%d name='%s' price='%s' can_buy=%s art=%s hint='%s'" % [o if not o.is_empty() else "-", gold, v.name, v.price, v.can_buy, v.art, v.hint]])
	var view: BoardView = BoardView.new()
	root.add_child(view)
	view.model = b
	view.refresh()
	var layer: EggBadgeLayer = EggBadgeLayer.new()
	layer.board = view
	root.add_child(layer)
	for l in _badge_strings(layer, m, 0):
		_gold(["BADGE ", l])
	for l in _badge_strings(layer, m, 2):
		_gold(["BADGE tier2 ", l])
	b.phase = BoardModel.PHASE_FIGHT
	for l in _badge_strings(layer, m, 0):
		_gold(["BADGE fight ", l])
	layer.queue_free()
	view.queue_free()

func _layout() -> void:
	var inside := 0
	var overlaps: Array[String] = []
	var LOCAL: Dictionary = EggLayout.rects()
	var PANEL: Rect2 = EggLayout.PANEL
	var keys: Array = LOCAL.keys()
	keys.sort()
	for k in keys:
		if Rect2(Vector2.ZERO, PANEL.size).encloses(LOCAL[k]):
			inside += 1
	for a in range(keys.size()):
		for b in range(a + 1, keys.size()):
			if (LOCAL[keys[a]] as Rect2).intersects(LOCAL[keys[b]]):
				overlaps.append("%s/%s" % [keys[a], keys[b]])
	var hud: Dictionary = {"SYNERGIES": HudLayout.SYNERGIES, "ITEM_DOCK": HudLayout.ITEM_DOCK,
		"B7_BADGE": AdditionalPicksLayout.BADGE, "DEV": HudLayout.DEV, "LIFE": HudLayout.LIFE,
		"GOLD": HudLayout.GOLD, "SHOP": HudLayout.SHOP, "STAGE": HudLayout.STAGE,
		"TIMELINE": TimerLayout.TIMELINE, "OVERLAY": WeatherLayout.OVERLAY,
		"WEATHER_BADGE": WeatherLayout.BADGE, "ORB": HudLayout.ORB, "ATLAS": HudLayout.ATLAS,
		"B7_PANEL": AdditionalPicksLayout.PANEL, "CAROUSEL": CarouselLayout.PANEL,
		"GAME_OVER": GameOverView.PANEL, "BOARD_CELL_0_0": Rect2(634.5, 770.5, 75, 75),
		"BERRY_PANEL": BerryLayout.PANEL}
	check(not PANEL.intersects(ItemEffectsLayout.OVERLAY), "item effect overlay clear")
	check(not PANEL.intersects(PveLayout.PANEL), "PvE panel clear")
	var hits: Array[String] = []
	var hk: Array = hud.keys()
	hk.sort()
	for k in hk:
		if PANEL.intersects(hud[k]):
			hits.append(k)
	var listed: Array[String] = []
	for k in keys:
		listed.append("%s=%s" % [k, r2s(LOCAL[k])])
	_gold(["LAYOUT panel=%s inside=%d/%d overlaps=[%s] hud_hits=[%s]" % [r2s(PANEL), inside, keys.size(), ",".join(overlaps), ",".join(hits)]])
	_gold(["LAYOUT rects ", " ".join(listed)])
	check(inside == keys.size() and overlaps.is_empty() and hits.is_empty(), "layout")

func r2s(r: Rect2) -> String:
	return "%d,%d %dx%d" % [roundi(r.position.x), roundi(r.position.y), roundi(r.size.x), roundi(r.size.y)]

func v2s(v: Vector2) -> String:
	return "%d,%d" % [roundi(v.x), roundi(v.y)]

func _badge_strings(layer: EggBadgeLayer, model: EggModel, tier: int) -> Array[String]:
	layer.render(model, tier)
	var out: Array[String] = []
	for entry in layer.badge_entries():
		if str(entry.kind) == "egg":
			out.append("egg %s text=%s golden=%s center=%s" % [entry.unit, entry.text, bool(entry.golden), v2s(entry.center)])
		else:
			out.append("melmetal %s text=%s at=%s" % [entry.unit, entry.text, v2s(entry.center)])
	return out

func _new_main(mode: int = EggData.MODE_ON, place: bool = true):
	var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.eggs_mode = mode
	main.carousel_mode = CarouselModel.MODE_OFF
	main.pve_mode = PveModel.MODE_OFF
	main.additional_picks_mode = AdditionalPicksModel.MODE_OFF
	main.area_selection_enabled = false
	root.add_child(main)
	main.set_process(false)
	await process_frame
	if not place:
		return main
	main.board.model.level = 6
	var bench: Array[String] = []
	for u in main.board.model.units.values():
		if u.position_y == 0 and u.can_be_placed:
			bench.append(u.id)
	bench.sort()
	var slots: Array[Vector2i] = [Vector2i(1, 1), Vector2i(2, 1), Vector2i(5, 1), Vector2i(6, 1)]
	for i in range(mini(slots.size(), bench.size())):
		main.board.place_unit(bench[i], slots[i].x, slots[i].y)
	return main

func _fight(main) -> String:
	main.start_fight()
	while main.is_fight_running():
		main.advance_fight(20)
	var result: String = main.combat.result
	main.end_fight()
	return result

func _main_goldens() -> void:
	# Run the plain baseline once, then test the actual gated Main lifecycle.
	var plain = await _new_main(EggData.MODE_OFF)
	# Pichu (60 HP, PAC base stats) is weaker than the old star-1 Pikachu, so the plain starter team now loses the two PvP fights.
	var plain_results: Array[String] = ["WIN", "WIN", "WIN", "LOSS", "LOSS"]
	for i in range(5):
		check(_fight(plain) == plain_results[i], "plain baseline result %d" % i)
	var plain_emera: int = int(plain.emera.emera)
	plain.queue_free()
	await process_frame
	var main = await _new_main()
	var lobby_seed: int = int(main.lobby.rng.seed)
	var m: EggModel = main.eggs
	var g: String = m.create_egg(main.board.model, true)
	main.board.refresh()
	_gold(["MAIN start lobby_seed=%d placed_units=%s golden=%s %s" % [lobby_seed, _units_str(main.board.model), g, m.snapshot()]])
	for i in range(5):
		var res: String = _fight(main)
		var r: Dictionary = main.last_egg_report
		var hs: Array[String] = []
		for h in r.hatched:
			hs.append("%s->%s@%d,%d%s" % [h.egg, h.unit, int(h.x), int(h.y), " G" if bool(h.golden) else ""])
		_gold(["MAIN fight%d result=%s round=%d tier=%d hatched=[%s] emera_gain=%d %s" % [i + 1, res, main.economy.round_number, int(r.tier), ",".join(hs), int(r.emera), m.snapshot()]])
	_gold(["MAIN after5 units=%s plain_emera=%d expected_emera=%d gold=%d" % [_units_str(main.board.model), plain_emera, int(main.emera.emera), main.board.model.gold]])
	check(int(main.emera.emera) == plain_emera + 1, "golden hatch grants real Emera")
	main.queue_free()
	await process_frame

	# 2. baby eggs after a loss at round 12 with three Azurill units on the board
	main = await _new_main()
	lobby_seed = int(main.lobby.rng.seed)
	m = main.eggs
	for d in [["azurill", 3, 1, 1], ["azurill#1", 4, 1, 1], ["azurill#2", 7, 1, 2]]:
		var u := UnitData.new(str(d[0]), "Azurill", "Common", int(d[3]), int(d[1]), int(d[2]))
		main.board.model.add_unit(u)
	main.board.refresh()
	for r in range(2, 13):
		main.lobby.advance_stage(r)
	main.economy.round_number = 12
	var res2: String = _fight(main)
	var r2: Dictionary = main.last_egg_report
	_gold(["MAIN baby result=%s round=%d tier=%d babies=%d found=%d golden=%s eggs=%s units=%s %s" % [res2, main.economy.round_number, int(r2.tier), int(r2.babies), int(r2.found), r2.golden, ",".join(r2.eggs), _units_str(main.board.model), m.snapshot()]])
	check(res2 == "LOSS", "baby scenario is a loss")
	main.queue_free()
	await process_frame

	# 3. Ditto, Meltan and Melmetal through the real Main public API
	main = await _new_main()
	lobby_seed = int(main.lobby.rng.seed)
	m = main.eggs
	var bm: BoardModel = main.board.model
	bm.gold = 12
	m.offer = "ditto"
	var d1: String = main.egg_buy_offer()
	var pik: UnitData = null
	for u in bm.units.values():
		if EggData.species_of(u.id) == "pikachu":
			pik = u
	var dr: Dictionary = main.egg_drop(d1, pik.position_x, pik.position_y)
	_gold(["MAIN ditto bought=%s gold=%d drop=%s kind=%s unit=%s units=%s" % [d1, bm.gold, dr.ok, dr.kind, dr.unit, _units_str(bm)]])
	m.offer = "ditto"
	var d2: String = main.egg_buy_offer()
	var nest_cell := Vector2i(-1, -1)
	for u in bm.units.values():
		if EggData.species_of(u.id) == "nest":
			nest_cell = Vector2i(u.position_x, u.position_y)
	var dn: Dictionary = main.egg_drop(d2, nest_cell.x, nest_cell.y)
	_gold(["MAIN ditto2 bought=%s gold=%d drop_on_nest=%s nest_at=%d,%d" % [d2, bm.gold, dn.ok, nest_cell.x, nest_cell.y]])
	m.offer = "melmetal"
	var mm: String = main.egg_buy_offer()
	var free_cell := Vector2i(3, 1)
	main.board.place_unit(mm, free_cell.x, free_cell.y)
	main.shop.refresh()
	m.offer = "meltan"
	var mt: String = main.egg_buy_offer()
	var mr: Dictionary = main.egg_drop(mt, free_cell.x, free_cell.y)
	m.offer = "meltan"
	var mt2: String = main.egg_buy_offer()
	var mr2: Dictionary = main.egg_drop(mt2, free_cell.x, free_cell.y)
	var magnet_index: int = main.inventory.items.find("magnet")
	var eq: Dictionary = main.inventory.equip(bm.get_unit(mm), magnet_index)
	_gold(["MAIN melmetal bought=%s at=%d,%d meltan=%s,%s merges=%s,%s equip_magnet=%s %s units=%s" % [mm, bm.get_unit(mm).position_x, bm.get_unit(mm).position_y, mt, mt2, mr.ok, mr2.ok, eq.ok, m.snapshot(), _units_str(bm)]])
	# fight: Main with eggs ON must reproduce this combat exactly
	main.start_fight()
	var players: Array[UnitData] = []
	for u in bm.units.values():
		if u.position_y > 0:
			players.append(u)
	var enemies: Array = []
	for d in main.current_opponent.get("enemies", []):
		enemies.append({"id": str(d.id), "x": int(d.x), "y": int(d.y), "stars": int(d.get("stars", 1))})
	var c := CombatModel.new()
	c.star_stats = main.evolution_config.get("star_stats", {})
	c.star_no_merge = main.evolution_config.get("no_merge", [])
	c.star_max_stars = int(main.evolution_config.get("max_stars", 3))
	c.use_synergies = true
	c.synergy_config = main.synergy_config
	c.synergy_context = main.combat.synergy_context.duplicate()
	if not main.combat.emera_params.is_empty():
		c.emera_params = main.combat.emera_params
	c.setup(players, enemies)
	var plain_count: int = c.entities.size()
	c = main.combat
	var lines: Array[String] = []
	for e in c.entities:
		if e.team == 0 and e.species == "melmetal":
			lines.append("%s hp=%d/%d atk=%d speed=%d bonus=%d converted=%d" % [e.id, e.hp, e.max_hp, e.atk, e.speed, int(m.melmetal_hp.get(e.id, 0)), e.atk - int(cfg.combat.melmetal.atk)])
	while main.is_fight_running():
		main.advance_fight(20)
	var hp0 := 0
	for e in c.entities:
		if e.team == 0:
			hp0 += maxi(0, e.hp)
	_gold(["MAIN melmetal_fight opponent=%s entities=%d %s result=%s time=%d hp0=%d plain_entities=%d" % [str(main.current_opponent.get("opponent_id", "")), c.entities.size(), " ".join(lines), c.result, c.time_ms, hp0, plain_count]])
	# selling with the PAC prices
	while main.is_fight_running():
		main.advance_fight(20)
	main.end_fight()
	var sells: Array[String] = []
	for id in [d2, mm, "egg"]:
		var u: UnitData = bm.get_unit(id)
		var before: int = bm.gold
		var plain_price: int = u.sell_price()
		var ok: bool = bm.sell(id)
		sells.append("%s:%s plain=%+d expected=%+d" % [id, ok, plain_price, bm.gold - before])
	_gold(["MAIN sell ", " ".join(sells)])
	main.queue_free()
	await process_frame

func _direct_checks() -> void:
	var broken: Dictionary = cfg.duplicate(true)
	broken.erase("hatch")
	check(not EggData.validate(broken), "missing hatch rejected")
	broken = cfg.duplicate(true)
	broken.hatch.species = []
	check(not EggData.validate(broken), "empty hatch species rejected")
	broken = cfg.duplicate(true)
	broken.baby.tier_names = ["Hatcher"]
	check(not EggData.validate(broken), "mismatched baby tiers rejected")
	broken = cfg.duplicate(true)
	broken.text = []
	check(not EggData.validate(broken), "bad text rejected")
	broken = cfg.duplicate(true)
	broken.baby.erase("tier_names")
	check(not EggData.validate(broken), "missing tier names rejected")
	var buy_prices: Dictionary = {"ditto": 5, "meltan": 0, "melmetal": 0}
	var sell_prices: Dictionary = {"egg": 2, "golden_egg": 10, "ditto": 5, "meltan": 0, "melmetal": 10}
	for species in buy_prices:
		check(int(cfg.prices.buy[species]) == int(buy_prices[species]), "buy price " + str(species))
	for species in sell_prices:
		check(int(cfg.prices.sell[species]) == int(sell_prices[species]), "sell price " + str(species))
		check(int(cfg.units[species].stars) == (3 if species == "melmetal" else 1), "stars " + str(species))
		check(bool(cfg.units[species].can_be_placed) == (species == "melmetal"), "placement " + str(species))
		var unit: UnitData = EggData.make_unit(cfg, str(species), str(species), 0, 0)
		check(unit.sell_price() + EggData.sell_adjust(cfg, unit) == int(sell_prices[species]), "adjusted sell price " + str(species))
		check(unit.rarity == ("Legendary" if species == "melmetal" else "Special"), "rarity " + str(species))
	for i in range(3):
		check(int(cfg.baby.unit_thresholds[i]) == i + 1, "baby threshold %d" % i)
	for tier in range(4):
		check(EggData.hatch_time(cfg, tier) == (5 if tier < 2 else 4), "hatch time tier %d" % tier)
	check(is_equal_approx(float(cfg.melmetal_passive.speed_to_atk), 0.5), "speed conversion")
	var m: EggModel = EggModel.new(9401, cfg)
	var before: int = m.rng.state
	check(not m.chance(0.0), "zero chance fails")
	check(m.rng.state == before, "zero chance consumes no RNG")
	var full: BoardModel = _board([])
	for x in range(8):
		full.add_unit(EggData.make_unit(cfg, "pikachu", "pikachu#%d" % x, x, 0))
	check(m.create_egg(full, false).is_empty(), "full bench rejects egg")
	check(m.rng.state == before, "full bench consumes no RNG")
	m.offer = "ditto"
	m.roll_offer(10, false, false, true)
	check(m.rng.state == before, "locked offer consumes no RNG")
	check(m.offer == "ditto", "locked offer preserved")
	var expected: Dictionary = {
		"TITLE": Rect2(12, 4, 246, 22), "OFFER_ART": Rect2(12, 30, 64, 64),
		"OFFER_NAME": Rect2(84, 30, 174, 20), "OFFER_PRICE": Rect2(84, 52, 74, 20),
		"BUY": Rect2(166, 50, 92, 28), "HINT": Rect2(12, 98, 246, 40),
		"BABY_ICON": Rect2(12, 142, 26, 26), "BABY_TEXT": Rect2(44, 142, 214, 26),
		"EGG_ICON": Rect2(12, 172, 26, 26), "EGG_TEXT": Rect2(44, 172, 214, 26)}
	check(EggLayout.PANEL == Rect2(340, 320, 270, 204), "panel rect")
	var local: Dictionary = EggLayout.rects()
	check(local.size() == expected.size(), "local rect count")
	for key in expected:
		check(local.get(key) == expected[key], "rect " + str(key))
		var rect: Rect2 = expected[key]
		check(EggLayout.to_global(rect) == Rect2(rect.position + Vector2(340, 320), rect.size), "global rect " + str(key))
	check(EggLayout.BADGE_OFFSET == Vector2(24, -26), "badge offset")
	check(is_equal_approx(EggLayout.BADGE_RADIUS, 12.0), "badge radius")
	check(EggLayout.HP_OFFSET == Vector2(-30, -50), "HP offset")
	check(EggLayout.GOLD_FILL == Color("#e6cb49"), "gold fill")
	check(EggLayout.DARK_FILL == Color("#1d2733"), "dark fill")

func _main_ui() -> void:
	for mode in [EggData.MODE_AUTO, EggData.MODE_OFF]:
		var off = await _new_main(mode, false)
		check(not off.eggs_on, "gate off %d" % mode)
		check(off.eggs == null, "model absent when off")
		check(off.egg_panel == null and off.get_node_or_null("EggPanel") == null, "no egg panel when off")
		check(off.egg_badges == null and off.get_node_or_null("EggBadgeLayer") == null, "no egg badges when off")
		var gold: int = int(off.board.model.gold)
		check(off.board.model.sell("egg"), "plain egg sell")
		check(int(off.board.model.gold) == gold + 4, "plain egg price untouched")
		check(off.last_egg_report.is_empty(), "no report when off")
		off.queue_free()
		await process_frame

	var main = await _new_main(EggData.MODE_ON, false)
	check(main.eggs_on, "gate ON")
	var m: EggModel = main.eggs
	var p: EggPanel = main.egg_panel
	var layer: EggBadgeLayer = main.egg_badges
	var bm: BoardModel = main.board.model
	check(m != null and p != null and layer != null, "egg nodes exist")
	check(p.visible and p.is_visible_in_tree(), "panel visible in PICK")
	check(p.get_global_rect() == EggLayout.PANEL, "live panel rect")
	check(p.z_index == 4, "panel z index")
	check(layer.z_index == 3, "badges z index")
	check(m.eggs.size() == 1 and m.eggs.has("egg"), "starting egg adopted once")
	check(str(m.eggs.egg.hatch) == "timburr", "starting hatch draw")
	check(int(m.eggs.egg.stacks) == 0, "starting stacks zero")
	check(p.title_label.text == "Eggs", "title")
	check(p.name_label.text == "No offer", "idle name")
	check(p.price_label.text.is_empty(), "idle price")
	check(p.hint_label.text == str(cfg.text.idle), "idle hint")
	check(p.baby_label.text == "Babies 0: need 1 for Hatcher", "baby label")
	check(p.egg_label.text == "Eggs 1: next hatch in 5", "egg label")
	check(not p.buy_button.visible and p.buy_button.disabled, "idle Take hidden")
	check(p.art == p.get_child(p.get_child_count() - 1), "art last child")
	check(p.art.mouse_filter == Control.MOUSE_FILTER_IGNORE, "art input transparent")
	check(p.art.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "art nearest")
	check(p.buy_button.text == "Take", "Take label")
	check(p.title_label.get_rect() == EggLayout.TITLE, "live title rect")
	check(p.name_label.get_rect() == EggLayout.OFFER_NAME, "live name rect")
	check(p.price_label.get_rect() == EggLayout.OFFER_PRICE, "live price rect")
	check(p.buy_button.get_rect() == EggLayout.BUY, "live Take rect")
	check(p.hint_label.get_rect() == EggLayout.HINT, "live hint rect")
	check(p.baby_label.get_rect() == EggLayout.BABY_TEXT, "live baby rect")
	check(p.egg_label.get_rect() == EggLayout.EGG_TEXT, "live egg rect")
	var entries: Array = layer.badge_entries()
	check(entries.size() == 1, "one starting badge")
	check(str(entries[0].unit) == "egg", "badge egg id")
	check(str(entries[0].text) == "5", "badge five")
	check(not bool(entries[0].golden), "normal badge")
	check(v2s(entries[0].center) == "1080,782", "badge center")
	check(main.shop.refresh(), "manual refresh")
	check(m.rerolls_since_ditto == 1, "manual refresh counts once")
	check(m.offer.is_empty(), "first round no offer")
	bm.gold = 4
	m.offer = "ditto"
	main._refresh_hud()
	check(p.name_label.text == "Ditto", "Ditto offer name")
	check(p.price_label.text == "5 gold", "Ditto offer price")
	check(p.hint_label.text == str(cfg.text.ditto), "Ditto hint")
	check(p.buy_button.visible and p.buy_button.disabled, "unaffordable offer")
	p.buy_button.pressed.emit()
	check(bm.get_unit("ditto") == null and bm.gold == 4 and m.offer == "ditto", "disabled offer cannot buy")
	check(main.inventory.select(0), "select item")
	main._on_item_unit_clicked("egg")
	check(bm.get_unit("egg").items.is_empty(), "egg cannot equip")
	check(main.inventory.selected_index == 0, "equip did not consume selection")
	m.offer = "melmetal"
	main.start_fight()
	check(bm.get_unit("melmetal") != null, "Melmetal autogranted")
	check(bm.get_unit("melmetal").position_y == 0, "Melmetal bench")
	check(bm.get_unit("melmetal").stars == 3, "Melmetal stars")
	check(m.offer.is_empty(), "Melmetal cleared")
	check(not p.visible and layer.visible, "fight visibility")
	check(layer.badge_entries().size() == 1, "fight bench badge")
	main.end_fight()
	check(int(m.eggs.egg.stacks) == 0, "aborted fight no hatch growth")
	check(int(main.last_egg_report.found) == 0, "aborted fight no reward")
	check(p.visible, "panel returns")
	bm.gold = 10
	m.offer = "ditto"
	main._refresh_hud()
	check(p.buy_button.visible and not p.buy_button.disabled, "affordable offer")
	p.buy_button.pressed.emit()
	check(bm.get_unit("ditto") != null and bm.gold == 5, "Take signal buys Ditto")
	check(m.offer.is_empty() and not p.buy_button.visible, "Take clears offer")
	var pik: UnitData = bm.get_unit("pikachu")
	main.board.dragging_id = "ditto"
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = false
	event.position = main.board.get_global_transform() * main.board.cell_center(pik.position_x, pik.position_y)
	main._input(event)
	check(bm.get_unit("ditto") == null, "mouse release consumes Ditto")
	check(bm.get_unit("pikachu#1") != null, "mouse release creates copy")
	check(bm.get_unit("pikachu#1").stars == 1 and bm.get_unit("pikachu#1").position_y == 0, "copy one star on bench")
	check(str(main.board.dragging_id).is_empty(), "drag cancelled")
	main.queue_free()
	await process_frame
