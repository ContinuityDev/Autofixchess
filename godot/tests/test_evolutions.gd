extends SceneTree
# B12 regression suite: no compared output depends on Vector2, Rect2 or float str().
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
	"scripts/egg_data.gd": "1ae9d5ed0a3b00f567baa21e083e5a064bf727ea8f795ffbd9c1d95b3885d0be",
	"scripts/egg_model.gd": "250feef7a86b5ffa6e5ae17fd6693ad3c63c431913bcc6dc482677e2a4c23ca2",
	"scripts/egg_layout.gd": "91ac006620476c8ccce7c8b3391ce19f31fba6aaa924e5506c56cbbeafb10c93",
	"scripts/egg_panel.gd": "8c6db213e323cb406c42f2c0a62786c3a8ceb461c88867d0263377e6fa981246",
	"scripts/egg_badge_layer.gd": "87575040454137e20b1dc70fefdccf1c229699595a24cb033f0051f160cec927",
	"tests/test_eggs.gd": "9abc9a9c8e6568f75accdb739310c8e9d9e35416f72601052302c3f2a16ed8ad",
	"data/evolutions.json": "a33f522975c936138fe01b14a355962ae87554f6b2ec1c73a1aa974e188cfd70",
	"assets/evolutions/CREDITS.md": "2ccab17443fbb1a46cb20c42e310cadb1b571e15b4c413ddb2f910e5ddf3c324",
	"assets/evolutions/mega_stone.png": "36b4ca8c07b75cbce7db85b49a7fedbe92b165aa87290c54b004426278785c64",
	"assets/pokemon/mega_charizard_x.png": "7f58de495ab8a1c19f0c51d52815d3a748808516b2b4f1140bb46e88a6dfb692",
	"assets/pokemon/mega_charizard_x_shadow.png": "dca7dd6913b57b1d0ce3b9be9c2496a839a22f2cd2b5a998cab19cf9be66d682",
	"assets/portraits/mega_charizard_x.png": "aa28fda53221e8efbf0ba9db76169689cfc07e98b699751422f1bbc40a26fb99",
	"assets/pokemon/anim/mega_charizard_x/anim.json": "34ef26e6de5b3c8990ee90817608143b7bffca2b06fd1f80c882d9b65065653b",
	"assets/pokemon/mega_charizard_y.png": "561698f1e3e27255477d6f755f58660379e1f901b7ce9d0e764595ace56cd521",
	"assets/pokemon/mega_charizard_y_shadow.png": "298f67027736548fb1374d5e6b2799f0c940e95e10e736d6eec9798a2b99779b",
	"assets/portraits/mega_charizard_y.png": "50d7c872d7c245205c46e3bfa75f12e60ca32636dbe49d8ad23b97a8e07d3b8f",
	"assets/pokemon/anim/mega_charizard_y/anim.json": "852f832373ee5a91379b1bfb6493918f2e973cd5a14678c5100d4cc034d26c46",
	"assets/pokemon/mega_gengar.png": "b12d1742638a1286169ff0769a2417f293ac0944c87035bdfcbcca87ab40bdac",
	"assets/pokemon/mega_gengar_shadow.png": "b389c7d92cf686ad5d9e377c3b5db90389e576ca7ab60858da81c62782771690",
	"assets/portraits/mega_gengar.png": "bb0916733cc65e539188e856d560516e5f29bb0eb4bd67d7ae0a2f75e8d78d8d",
	"assets/pokemon/anim/mega_gengar/anim.json": "b51470221533b5e9b1ef6cb2deb7a6fa189b221ab3d8d8dd251de615ed3b5218",
	"assets/pokemon/mega_alakazam.png": "7c071c5d5d7fd61dae582715fe5aed0cce8cd0096d8e92d85943ba11fe93d97e",
	"assets/pokemon/mega_alakazam_shadow.png": "0a3a4b30de04d508ec3abda9a5ab118df367823b1c737cfd536fcc64f17d079a",
	"assets/portraits/mega_alakazam.png": "4405aa04315557d00ccc524389cc7f83220c923f10ec3bf5ef4c99bc44d43f85",
	"assets/pokemon/anim/mega_alakazam/anim.json": "a538c86a238b3ae621775a04179b1d26488a007b4375e7cf9e688eaa68b3ce17",
	"assets/pokemon/mega_tyranitar.png": "7937022538c7e4ed4af80248f6d4a15f6d47185767f637c9d1c900bd65986fc6",
	"assets/pokemon/mega_tyranitar_shadow.png": "0ce951079b82b318ac0b9dad66eedfd18887419b6229da1cafc9398b3f16e5fb",
	"assets/portraits/mega_tyranitar.png": "9261bc464d1e38d2e5bc655cdcc00ea88fc7397da47fcda97ee5fbdcbafdd820",
	"assets/pokemon/anim/mega_tyranitar/anim.json": "a7ca72ac97c3af44e71045bcf667012d51e8ed5b215d46e87c05306acebe9126",
	"assets/pokemon/vaporeon.png": "9627f44fd508aed6ea642a915ad93b3dfabc867e0ddb19b563e2fb5d1423c9d2",
	"assets/pokemon/vaporeon_shadow.png": "0ce951079b82b318ac0b9dad66eedfd18887419b6229da1cafc9398b3f16e5fb",
	"assets/portraits/vaporeon.png": "6487e2e12ca28e9e6017e25baa91aa9396863b058f9b29d18e831c73a7548479",
	"assets/pokemon/anim/vaporeon/anim.json": "699199e5e30148826ceb45cce511542fad0a877fccfa607236a8bf0458685ec1",
	"assets/pokemon/flareon.png": "b3d5dc9d9489dab638835056094a8f95d1d3bbb8aa395b988ef92d4a74c371b1",
	"assets/pokemon/flareon_shadow.png": "095bf392d3f3f348edbbb097650e2e3a586976a53a26e73cfc438ac980e1280e",
	"assets/portraits/flareon.png": "f013904cb043fb96e43144b4a5d233f5ea6d02eb5117f78b884bcc4006ab3297",
	"assets/pokemon/anim/flareon/anim.json": "824279cd4217c2ed94dbb33517219d322815e692e45fa3b1cd2a03622f9dc0bf",
	"assets/pokemon/jolteon.png": "fc0522ba9ba0fc7ad80afa09576ae575b7a51225c3cc2683bc73bab9ab95e8dd",
	"assets/pokemon/jolteon_shadow.png": "095bf392d3f3f348edbbb097650e2e3a586976a53a26e73cfc438ac980e1280e",
	"assets/portraits/jolteon.png": "7e8421830a34bce2d48ab1c7a608a094621a28afed10a524c45a298f47199151",
	"assets/pokemon/anim/jolteon/anim.json": "d28ad4b1fdc5c9fd00a4bf6461d93831a543fbf2a06e4069f9b7a26a99466411",
	"assets/pokemon/umbreon.png": "b74c2c0274929f1fb444fb420e22bd986b4c779ea21f26f5bc77151a4839c807",
	"assets/pokemon/umbreon_shadow.png": "e84309ba656f3af008b066316818f7f387d63325c18dab254a20c18460903d6c",
	"assets/portraits/umbreon.png": "9724a3dc6bc19ec8f8af7fbbaf7dfa546c0d3d08857bdbb428d319f5548e0b19",
	"assets/pokemon/anim/umbreon/anim.json": "78fc5c30a164b5b9d1a73b0c41b9b96ab59d40a03dee5f01dd10cdc1177334fb",
	"assets/pokemon/sylveon.png": "0e828a5aaf1bfd34f18b0ab3d70b42b5433b5935f89c8a0f147b2b90a88f7c23",
	"assets/pokemon/sylveon_shadow.png": "a55b6f7c76bc8889ae400446ed94d2e9ae174a787965f9f6936188a98331262a",
	"assets/portraits/sylveon.png": "2f8edaddfca4ddff81e650eac1c8c8d5a8461c803b64693f7bc337bbe327206c",
	"assets/pokemon/anim/sylveon/anim.json": "081ef22e7e0c0a372fc874177ae7caa48c13659f6f424208808ac3314ed84c95",
	"assets/pokemon/leafeon.png": "77e7d30bb612c14612388c0a377eee496db47e19ec2e376f75ace382ade4dfce",
	"assets/pokemon/leafeon_shadow.png": "4e15c76e32441c8d38b22ad9c43df76a2abd210bfc43ac8c648e99c8b6fa275f",
	"assets/portraits/leafeon.png": "e717f6669ec67440f76c0c554c59a0bfd347d49ba4cc86b64a34b0f581f07578",
	"assets/pokemon/anim/leafeon/anim.json": "bc8ebf8bd80b19ac2a935389ba7f8560fc0550ef9a16fb2e4b8135afc0b8fcb7",
	"assets/pokemon/espeon.png": "689bac80ead976b93c9f683efb7ef4ad903a02746fd5dee23ebe30a6fbda56f6",
	"assets/pokemon/espeon_shadow.png": "4e15c76e32441c8d38b22ad9c43df76a2abd210bfc43ac8c648e99c8b6fa275f",
	"assets/portraits/espeon.png": "8b3ef3f2b5b388c47051d76338342370ed2298c18905363cde726852b4c7b2da",
	"assets/pokemon/anim/espeon/anim.json": "621cf5ea3e3181acff5df5adffc205467cbcd5ae7380bd1be276d6fdd5455609",
	"assets/pokemon/glaceon.png": "0681c8b06f55e0a98bcce8cb8cb6c8964fcb472b1e38c493f7321747ddae363a",
	"assets/pokemon/glaceon_shadow.png": "095bf392d3f3f348edbbb097650e2e3a586976a53a26e73cfc438ac980e1280e",
	"assets/portraits/glaceon.png": "3914bf398e0340ac8ff6328cd78ca278e69648d33b37f1474a23f6d5e61c0fd1",
	"assets/pokemon/anim/glaceon/anim.json": "7c7d98cc28bf1efae9c159d8819e0418622c8287141149cb472238a17d0f7850",
	"assets/pokemon/gyarados.png": "3dc31fdcfa7c16fb4f1504007a4571faebad430539356e2055c7f8fe5f975204",
	"assets/pokemon/gyarados_shadow.png": "ebe3fd05676c30e57c6ddeebe8736a33da6d2bed374a782b08748f2e5164c4fc",
	"assets/portraits/gyarados.png": "27c04643260c74fb28ac53bdfa565f5d872c5aeb998294eb11fa7e70a586b3a1",
	"assets/pokemon/anim/gyarados/anim.json": "0353fe5a78ac2552cf2d07f296489e5e025907fdfb333af227209c835c7d097a",
}

const FOLDER_PINS = {
	"assets/pokemon/anim/mega_charizard_x": [58, "d18384bfea1dd13fc83ae63a5d0a3c6a8c6c2d71a8b9d9d2dc9421463811a517"],
	"assets/pokemon/anim/mega_charizard_y": [76, "198f3780e5e4969be27a4ebefacb1088d7a61bc24c2011d924c197f6a47f3d8c"],
	"assets/pokemon/anim/mega_gengar": [48, "e15684e60f5892d57eba54503c487327e7f59e15034a669fdd12ef50096c8e63"],
	"assets/pokemon/anim/mega_alakazam": [60, "8cca19dc10b7142dac1a7e135e56201af6fd494cef7e06725c0a002aa65267eb"],
	"assets/pokemon/anim/mega_tyranitar": [56, "78f1ff63789d742e56053c7d70d93938cb7d14d85de3fb6474358b552c269fb3"],
	"assets/pokemon/anim/vaporeon": [54, "61fda9fd4c8e3038940a95a577dba656471dcbdea5ff006139e499d6dd9d1e11"],
	"assets/pokemon/anim/flareon": [50, "a6e724669ff298088a90f4a869b13700d86f25b9a8f7d6639aaead80853503ce"],
	"assets/pokemon/anim/jolteon": [52, "068779524c9d71e20b65d260a0e0a51dd31b323c4e62db130a6e136d6af9c5bd"],
	"assets/pokemon/anim/umbreon": [46, "28ab518ef6fe1792e84c3d7b9e7fb0ba7991f6b20eaf6c1ec29ad5a880e3fa0e"],
	"assets/pokemon/anim/sylveon": [50, "d00e81ff254550b5b6e1327482a9554d11de0904932a13bdb527e40a75d00ba9"],
	"assets/pokemon/anim/leafeon": [54, "415ad1813963654bb90c4231afeb943f123b91f0f543ce036f18e09fbf61e658"],
	"assets/pokemon/anim/espeon": [52, "883d266c45ffcc5a6963840844e05586f704d346151d5c65e05c4328ba867e5c"],
	"assets/pokemon/anim/glaceon": [38, "69612106752364dfdb861cfadf14b312952488b1ebb6d340344fb3b600cafcf8"],
	"assets/pokemon/anim/gyarados": [52, "99e5943e74fae8689844a2635e9c58071ead9d8c9319b2c07cbb1e3710333682"],
}

const GOLDENS = [
	"DATA forms=14 mega=5 item=8 stack=1 paths=59 missing=0 sprite_fallback=14/14 not_ported=11",
	"FORM mega_charizard_x name='Mega Charizard X' base=charmander kind=mega stars=3 rarity=keep types=DRAGON,FIRE,FLYING hp=360 atk=33 def=10 spdef=5 speed=57 pp=100 range=1 ability=INFERNO_X/area",
	"FORM mega_charizard_y name='Mega Charizard Y' base=charmander kind=mega stars=3 rarity=keep types=DRAGON,FIRE,FLYING hp=360 atk=25 def=8 spdef=13 speed=57 pp=100 range=1 ability=EXPLOSION_Y/area",
	"FORM mega_gengar name='Mega Gengar' base=gastly kind=mega stars=3 rarity=keep types=GHOST,POISON,AMORPHOUS hp=666 atk=44 def=12 spdef=8 speed=60 pp=90 range=2 ability=NIGHTMARE/area",
	"FORM mega_alakazam name='Mega Alakazam' base=abra kind=mega stars=3 rarity=keep types=PSYCHIC,HUMAN hp=350 atk=34 def=8 spdef=16 speed=63 pp=50 range=4 ability=TELEPORT/teleport",
	"FORM mega_tyranitar name='Mega Tyranitar' base=larvitar kind=mega stars=3 rarity=keep types=DARK,MONSTER,ROCK hp=360 atk=41 def=15 spdef=13 speed=39 pp=90 range=1 ability=PURSUIT/single",
	"FORM vaporeon name='Vaporeon' base=eevee kind=item stars=2 rarity=Special types=WATER,FIELD hp=150 atk=12 def=6 spdef=4 speed=43 pp=100 range=1 ability=HAPPY_HOUR/buff",
	"FORM flareon name='Flareon' base=eevee kind=item stars=2 rarity=Special types=FIRE,FIELD hp=150 atk=12 def=6 spdef=4 speed=43 pp=100 range=1 ability=HAPPY_HOUR/buff",
	"FORM jolteon name='Jolteon' base=eevee kind=item stars=2 rarity=Special types=ELECTRIC,FIELD hp=150 atk=8 def=6 spdef=4 speed=83 pp=120 range=1 ability=HAPPY_HOUR/buff",
	"FORM umbreon name='Umbreon' base=eevee kind=item stars=2 rarity=Special types=DARK,FIELD hp=150 atk=12 def=6 spdef=4 speed=43 pp=100 range=1 ability=HAPPY_HOUR/buff",
	"FORM sylveon name='Sylveon' base=eevee kind=item stars=2 rarity=Special types=FAIRY,FIELD hp=150 atk=12 def=6 spdef=4 speed=43 pp=100 range=1 ability=HAPPY_HOUR/buff",
	"FORM leafeon name='Leafeon' base=eevee kind=item stars=2 rarity=Special types=GRASS,FIELD hp=150 atk=9 def=6 spdef=4 speed=61 pp=100 range=1 ability=HAPPY_HOUR/buff",
	"FORM espeon name='Espeon' base=eevee kind=item stars=2 rarity=Special types=PSYCHIC,FIELD hp=150 atk=8 def=6 spdef=4 speed=70 pp=100 range=1 ability=HAPPY_HOUR/buff",
	"FORM glaceon name='Glaceon' base=eevee kind=item stars=2 rarity=Special types=FIELD hp=150 atk=12 def=6 spdef=4 speed=43 pp=100 range=1 ability=HAPPY_HOUR/buff",
	"FORM gyarados name='Gyarados' base=magikarp kind=stack stars=3 rarity=Special types=DRAGON,WATER,FLYING hp=300 atk=28 def=6 spdef=5 speed=51 pp=100 range=1 ability=DRAGON_RAGE/single",
	"FRAMES mega_charizard_x n=58 sha=d18384bfea1dd13fc83ae63a5d0a3c6a8c6c2d71a8b9d9d2dc9421463811a517",
	"FRAMES mega_charizard_y n=76 sha=198f3780e5e4969be27a4ebefacb1088d7a61bc24c2011d924c197f6a47f3d8c",
	"FRAMES mega_gengar n=48 sha=e15684e60f5892d57eba54503c487327e7f59e15034a669fdd12ef50096c8e63",
	"FRAMES mega_alakazam n=60 sha=8cca19dc10b7142dac1a7e135e56201af6fd494cef7e06725c0a002aa65267eb",
	"FRAMES mega_tyranitar n=56 sha=78f1ff63789d742e56053c7d70d93938cb7d14d85de3fb6474358b552c269fb3",
	"FRAMES vaporeon n=54 sha=61fda9fd4c8e3038940a95a577dba656471dcbdea5ff006139e499d6dd9d1e11",
	"FRAMES flareon n=50 sha=a6e724669ff298088a90f4a869b13700d86f25b9a8f7d6639aaead80853503ce",
	"FRAMES jolteon n=52 sha=068779524c9d71e20b65d260a0e0a51dd31b323c4e62db130a6e136d6af9c5bd",
	"FRAMES umbreon n=46 sha=28ab518ef6fe1792e84c3d7b9e7fb0ba7991f6b20eaf6c1ec29ad5a880e3fa0e",
	"FRAMES sylveon n=50 sha=d00e81ff254550b5b6e1327482a9554d11de0904932a13bdb527e40a75d00ba9",
	"FRAMES leafeon n=54 sha=415ad1813963654bb90c4231afeb943f123b91f0f543ce036f18e09fbf61e658",
	"FRAMES espeon n=52 sha=883d266c45ffcc5a6963840844e05586f704d346151d5c65e05c4328ba867e5c",
	"FRAMES glaceon n=38 sha=69612106752364dfdb861cfadf14b312952488b1ebb6d340344fb3b600cafcf8",
	"FRAMES gyarados n=52 sha=99e5943e74fae8689844a2635e9c58071ead9d8c9319b2c07cbb1e3710333682",
	"DATA inject_types before=22 after=36 glaceon=FIELD fresh_unchanged=true",
	"DOMINANT fire/flying 0/0:FLYING 1/0:FIRE 0/1:FLYING 1/1:FLYING 2/1:FIRE 2/2:FLYING 1/2:FLYING 3/2:FIRE 4/4:FLYING",
	"DOMINANT other water3/fire3=WATER water2/fire2=FIRE ghost1/fire1=GHOST",
	"ITEM stones water_stone=vaporeon fire_stone=flareon thunder_stone=jolteon dusk_stone=umbreon moon_stone=sylveon leaf_stone=leafeon dawn_stone=espeon ice_stone=glaceon",
	"ITEM other none= charcoal= two=sylveon pikachu= null=",
	"ITEM check reports=[eevee->flareon#1@2,0[fire_stone],eevee#1->vaporeon@3,2[charcoal+water_stone]] units=eevee#2@4,0*1 flareon@5,0*1 flareon#1@2,0*2[fire_stone] pikachu@6,0*1[leaf_stone] vaporeon@3,2*2[charcoal+water_stone] rarity=Special name='Vaporeon' placed=true stones=0 granted=false used=0 index=0 stacks=[] history=[eevee>flareon#1,eevee#1>vaporeon]",
	"ITEM again=0",
	"ITEM transform_missing=false bad_form=false",
	"MEGA candidates=[charmander=mega_charizard_x,gastly=mega_gengar,larvitar#1=mega_tyranitar] counts_fire=2 counts_flying=0",
	"MEGA no_stone=false stones=0 granted=false used=0 index=0 stacks=[] history=[]",
	"MEGA grant r14..16 r15=true r16=false stones=1 granted=true used=0 index=0 stacks=[] history=[]",
	"MEGA cycled current=gastly",
	"MEGA cycled3 current=charmander index=0",
	"MEGA in_fight=false",
	"MEGA used=charmander->mega_charizard_x@2,1 unit=abra@3,0*2 gastly@1,0*3 larvitar#1@6,0*3[leftovers] litwick@4,1*1 mega_charizard_x@2,1*3 zubat@5,0*1 name='Mega Charizard X' rarity=Common stars=3 stones=0 granted=true used=1 index=0 stacks=[] history=[charmander>mega_charizard_x]",
	"MEGA second=false",
	"MEGA divergent alone -> mega_charizard_x",
	"MEGA divergent zubat -> mega_charizard_y",
	"MEGA divergent zubat_litwick -> mega_charizard_x",
	"MEGA divergent zubat_bench -> mega_charizard_x",
	"MEGA low_stars candidates=0",
	"STACK f1:[magikarp,magikarp#2]{} f2:[magikarp,magikarp#2]{magikarp#2->gyarados@4,2} f3:[magikarp]{} f4:[]{} f5:[magikarp]{} f6:[magikarp]{} f7:[magikarp]{} f8:[magikarp]{} f9:[magikarp]{magikarp->gyarados#1@2,1}",
	"STACK end units=gyarados@4,2*3 gyarados#1@2,1*3 magikarp#1@3,0*1 pikachu@5,1*1 stones=0 granted=false used=0 index=0 stacks=[] history=[magikarp#2>gyarados,magikarp>gyarados#1]",
	"STACK gyarados name='Gyarados' rarity=Special stars=3",
	"STACK reconcile stones=0 granted=false used=0 index=0 stacks=[] history=[magikarp#2>gyarados,magikarp>gyarados#1]",
	"COMBAT mega_charizard_x entities=4 hp=360 atk=33 def=10 spdef=5 speed=57 range=1 pp=100 result=WIN time=10040",
	"COMBAT mega_charizard_y entities=4 hp=360 atk=25 def=8 spdef=13 speed=57 range=1 pp=100 result=WIN time=12120",
	"COMBAT mega_gengar entities=4 hp=666 atk=44 def=12 spdef=8 speed=60 range=2 pp=90 result=WIN time=7680",
	"COMBAT mega_alakazam entities=4 hp=350 atk=34 def=8 spdef=16 speed=63 range=4 pp=50 result=WIN time=7360",
	"COMBAT mega_tyranitar entities=4 hp=360 atk=41 def=15 spdef=13 speed=39 range=1 pp=90 result=WIN time=8080",
	"COMBAT vaporeon entities=4 hp=150 atk=12 def=6 spdef=4 speed=43 range=1 pp=100 result=LOSS time=8060",
	"COMBAT flareon entities=4 hp=150 atk=12 def=6 spdef=4 speed=43 range=1 pp=100 result=LOSS time=8060",
	"COMBAT jolteon entities=4 hp=150 atk=8 def=6 spdef=4 speed=83 range=1 pp=120 result=LOSS time=8560",
	"COMBAT umbreon entities=4 hp=150 atk=12 def=6 spdef=4 speed=43 range=1 pp=100 result=LOSS time=8060",
	"COMBAT sylveon entities=4 hp=150 atk=12 def=6 spdef=4 speed=43 range=1 pp=100 result=LOSS time=8060",
	"COMBAT leafeon entities=4 hp=150 atk=9 def=6 spdef=4 speed=61 range=1 pp=100 result=LOSS time=8060",
	"COMBAT espeon entities=4 hp=150 atk=8 def=6 spdef=4 speed=70 range=1 pp=100 result=LOSS time=8060",
	"COMBAT glaceon entities=4 hp=150 atk=12 def=6 spdef=4 speed=43 range=1 pp=100 result=LOSS time=8060",
	"COMBAT gyarados entities=4 hp=300 atk=28 def=6 spdef=5 speed=51 range=1 pp=100 result=WIN time=11700",
	"COMBAT without_inject entities=0 no_merge_unchanged=true",
	"TEXT mega 'Mega Stone at round 15' 'Mega Stone: 1' 'Mega Stone: 2' 'Mega Stone used'",
	"TEXT target 'Charizard: Mega Charizard X' 'No 3-star unit can Mega Evolve' 'No 3-star unit can Mega Evolve'",
	"TEXT rows 'Eevee x2: give it a stone' 'Magikarp: 5/8 fights' 'No Eevee' 'No Magikarp'",
	"TEXT fixed title='Evolutions' mega_button='Mega Evolve' next_button='Next' hint='Mega: 3-star Charizard, Gengar, Alakazam or Tyranitar. Eevee: give it a stone.'",
	"BADGE magikarp magikarp text=3/8 rect=942,605 36x18",
	"BADGE magikarp magikarp#1 text=5/8 rect=1038,749 36x18",
	"BADGE fight magikarp magikarp#1 text=5/8 rect=1038,749 36x18",
	"LAYOUT panel=1420,150 290x244 inside=11/11 overlaps=[] hud_hits=[] atlas_overlap=true",
	"LAYOUT rects EEVEE_ICON=12,116 26x26 EEVEE_TEXT=44,116 234x26 HINT=12,180 266x56 MAGIKARP_ICON=12,148 26x26 MAGIKARP_TEXT=44,148 234x26 MEGA_BUTTON=12,80 128x28 MEGA_ICON=12,32 40x40 MEGA_TARGET=60,52 218x20 MEGA_TEXT=60,30 218x20 NEXT_BUTTON=150,80 128x28 TITLE=12,4 266x22",
	"MAIN start units=bulbasaur@1,1*1 charmander@2,1*1 egg@4,0*1 nest@5,1*1 pikachu@6,1*1 squirtle@3,0*1 inventory=magnet,charcoal,heart_scale round=1",
	"MAIN eevee_equip evolved=[eevee->flareon@0,0,eevee#1->leafeon@3,1] units=bulbasaur@1,1*1 charmander@2,1*1 egg@4,0*1 flareon@0,0*2[fire_stone] leafeon@3,1*2[leaf_stone] nest@5,1*1 pikachu@6,1*1 squirtle@3,0*1 inventory=magnet,charcoal,heart_scale",
	"MAIN eevee_fight opponent=pve entities=7 forms=[leafeon:hp=180,atk=9,speed=61,range=1] result=WIN time=3380 hp0=482 plain_entities=6",
	"MAIN eevee_after evolved=[] round=2 units=bulbasaur@1,1*1 charmander@2,1*1 egg@4,0*1 flareon@0,0*2[fire_stone] leafeon@3,1*2[leaf_stone] nest@5,1*1 pikachu@6,1*1 squirtle@3,0*1 stones=0 granted=false used=0 index=0 stacks=[] history=[eevee>flareon,eevee#1>leafeon]",
	"MAIN eevee_fight2 opponent=pve entities=7 forms=[leafeon:hp=180,atk=9,speed=61,range=1] result=WIN time=7000 hp0=456 plain_entities=6",
	"MAIN mega_grant result=WIN round=15 granted=true candidates=[charmander=mega_charizard_x,gastly=mega_gengar] charmander=charmander@2,1 stones=1 granted=true used=0 index=0 stacks=[] history=[]",
	"MAIN mega_panel mega='Mega Stone: 1' target='Charizard: Mega Charizard X'",
	"MAIN mega_next target='Gengar: Mega Gengar'",
	"MAIN mega_use evolved=charmander->mega_charizard_x@2,1 units=bulbasaur@1,1*1 egg@4,0*1 gastly@0,0*3 mega_charizard_x@2,1*3 nest@5,1*1 pikachu@6,1*1 squirtle@3,0*1 mega='Mega Stone used' target='Gengar: Mega Gengar' stones=0 granted=true used=1 index=0 stacks=[] history=[charmander>mega_charizard_x]",
	"MAIN mega_fight opponent=19tbWLX-J3KooQQJpzLXm entities=6 forms=[mega_charizard_x:hp=360,atk=33,speed=57,range=1] result=WIN time=4560 hp0=584 plain_entities=5",
	"MAIN mega_second evolved=gastly->mega_gengar@0,0 stones=0 granted=true used=2 index=0 stacks=[] history=[charmander>mega_charizard_x,gastly>mega_gengar]",
	"MAIN mega_y counts_fire=1 counts_flying=1 evolved=charmander->mega_charizard_y@2,1 form=mega_charizard_y",
	"MAIN magikarp 1:WIN:Magikarp: 1/8 fights{} | 2:WIN:Magikarp: 2/8 fights{} | 3:WIN:Magikarp: 3/8 fights{} | 4:LOSS:Magikarp: 4/8 fights{} | 5:LOSS:Magikarp: 5/8 fights{} | 6:LOSS:Magikarp: 6/8 fights{} | 7:LOSS:Magikarp: 7/8 fights{} | 8:LOSS:Magikarp: 0/8 fights{magikarp->gyarados@3,1}",
	"MAIN magikarp_end round=9 units=bulbasaur@1,1*1 charmander@2,1*1 egg@4,0*1 gyarados@3,1*3 magikarp#1@0,0*1 nest@5,1*1 pikachu@6,1*1 squirtle@3,0*1 stones=0 granted=false used=0 index=0 stacks=[] history=[magikarp>gyarados]",
	"MAIN gyarados_fight opponent=2357ae72-32f2-4800-9879-b6290e5e670e entities=9 forms=[gyarados:hp=300,atk=28,speed=51,range=1] result=WIN time=16900 hp0=206 plain_entities=8",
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
	cfg = EvoData.load_config()
	syn = SynergyModel.load_config()
	evo = EvolutionData.load_config()
	check(PINS.size() + FOLDER_PINS.size() == 447, "pin count")
	for path in PINS:
		check(FileAccess.get_sha256("res://" + str(path)) == str(PINS[path]), "SHA-256 " + str(path))
	check(EvoData.validate(cfg), "config valid")
	_data()
	_dominant()
	_items()
	_mega()
	_stacks()
	_combat()
	_texts()
	_layout()
	_direct_checks()
	await _main_goldens()
	await _main_ui()
	await _integration_checks()
	check(golden_index == GOLDENS.size(), "all reference lines compared")
	check(passed + failed >= 450, "at least 450 checks")
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)

func _unit(id: String, x: int, y: int, stars := 1, items: Array = []) -> UnitData:
	var u := UnitData.new(id, EvoData.species_of(id).capitalize(), "Common", stars, x, y)
	u.items.assign(items)
	return u

func _board(units: Array) -> BoardModel:
	var b := BoardModel.new()
	b.level = 9
	for u in units:
		b.add_unit(u)
	return b

func _units_str(b: BoardModel) -> String:
	var ids: Array = b.units.keys()
	ids.sort()
	var parts: Array[String] = []
	for id in ids:
		var u: UnitData = b.units[id]
		var it := ""
		if not u.items.is_empty():
			it = "[" + "+".join(u.items) + "]"
		parts.append("%s@%d,%d*%d%s" % [id, u.position_x, u.position_y, u.stars, it])
	return " ".join(parts)

func _rep(r: Dictionary) -> String:
	if not bool(r.get("ok", false)):
		return "none"
	return "%s->%s@%d,%d" % [r.old, r.new, int(r.x), int(r.y)]

func _data() -> void:
	var missing := 0
	var frame_total: int = 0
	var paths: Array = []
	for k in cfg.art.icons:
		paths.append(cfg.art.icons[k])
	var forms: Array = cfg.forms.keys()
	for f in forms:
		paths.append("res://assets/pokemon/%s.png" % f)
		paths.append("res://assets/pokemon/%s_shadow.png" % f)
		paths.append("res://assets/portraits/%s.png" % f)
		paths.append("res://assets/pokemon/anim/%s/anim.json" % f)
	for p in paths:
		if not ResourceLoader.exists(str(p)) and not FileAccess.file_exists(str(p)):
			missing += 1
			print("MISSING ", p)
	var sprite_ok := 0
	for f in forms:
		var correct: bool = EvolutionData.sprite_path(str(f), int(cfg.forms[f].stars), evo) == "res://assets/pokemon/%s.png" % f
		check(correct, "sprite fallback " + str(f))
		if correct:
			sprite_ok += 1
	var kinds: Dictionary = {}
	for f in forms:
		kinds[str(cfg.forms[f].kind)] = int(kinds.get(str(cfg.forms[f].kind), 0)) + 1
	_gold(["DATA forms=%d mega=%d item=%d stack=%d paths=%d missing=%d sprite_fallback=%d/%d not_ported=%d" % [forms.size(), int(kinds.get("mega", 0)), int(kinds.get("item", 0)), int(kinds.get("stack", 0)), paths.size(), missing, sprite_ok, forms.size(), (cfg.not_ported as Array).size()]])
	check(missing == 0, "art present")
	for f in forms:
		var d: Dictionary = cfg.forms[f]
		var s: Dictionary = cfg.combat[f]
		_gold(["FORM %s name='%s' base=%s kind=%s stars=%d rarity=%s types=%s hp=%d atk=%d def=%d spdef=%d speed=%d pp=%d range=%d ability=%s/%s" % [f, d.name, d.base, d.kind, int(d.stars), d.rarity, ",".join(d.types), int(s.hp), int(s.atk), int(s.defense), int(s.special_defense), int(s.speed), int(s.max_pp), int(s.range), s.ability.name, s.ability.type]])
	for f in forms:
		# anim frames are pinned as one digest per folder: sha256 of the sorted "<file> <sha256>\n" lines of its .png files
		var d := "res://assets/pokemon/anim/%s" % f
		var names: Array = []
		for n in DirAccess.get_files_at(d):
			if str(n).ends_with(".png"):
				names.append(str(n))
		names.sort()
		var text: String = ""
		for n in names:
			text += "%s %s\n" % [n, FileAccess.get_sha256(d + "/" + str(n))]
		frame_total += names.size()
		var digest: String = text.sha256_text()
		var expected: Array = FOLDER_PINS["assets/pokemon/anim/%s" % f]
		check(names.size() == int(expected[0]), "frame count " + str(f))
		check(digest == str(expected[1]), "folder SHA-256 " + str(f))
		_gold(["FRAMES %s n=%d sha=%s" % [f, names.size(), digest]])
	check(frame_total == 746, "total frame count")
	var syn2 := SynergyModel.load_config()
	var before: int = (syn2.species_types as Dictionary).size()
	EvoData.inject_types(cfg, syn2)
	_gold(["DATA inject_types before=%d after=%d glaceon=%s fresh_unchanged=%s" % [before, (syn2.species_types as Dictionary).size(), ",".join(syn2.species_types.glaceon), (SynergyModel.load_config().species_types as Dictionary).size() == before]])

func _dominant() -> void:
	var cases := [{}, {"FIRE": 1}, {"FLYING": 1}, {"FIRE": 1, "FLYING": 1}, {"FIRE": 2, "FLYING": 1}, {"FIRE": 2, "FLYING": 2}, {"FIRE": 1, "FLYING": 2}, {"FIRE": 3, "FLYING": 2}, {"FIRE": 4, "FLYING": 4}]
	var parts: Array[String] = []
	for c in cases:
		parts.append("%d/%d:%s" % [int(c.get("FIRE", 0)), int(c.get("FLYING", 0)), EvoData.dominant(c, ["FLYING", "FIRE"], syn)])
	_gold(["DOMINANT fire/flying ", " ".join(parts)])
	# a tier tie broken by order with unequal thresholds: WATER thresholds 3,6,9 vs FIRE 2,4,6,8
	_gold(["DOMINANT other water3/fire3=%s water2/fire2=%s ghost1/fire1=%s" % [EvoData.dominant({"WATER": 3, "FIRE": 3}, ["WATER", "FIRE"], syn), EvoData.dominant({"WATER": 2, "FIRE": 2}, ["WATER", "FIRE"], syn), EvoData.dominant({"GHOST": 1, "FIRE": 1}, ["FIRE", "GHOST"], syn)]])

func _items() -> void:
	var parts: Array[String] = []
	for stone in cfg.item.stones:
		parts.append("%s=%s" % [stone, EvoData.stone_form(cfg, _unit("eevee", 0, 0, 1, [stone]))])
	_gold(["ITEM stones ", " ".join(parts)])
	_gold(["ITEM other none=%s charcoal=%s two=%s pikachu=%s null=%s" % [EvoData.stone_form(cfg, _unit("eevee", 0, 0)), EvoData.stone_form(cfg, _unit("eevee", 0, 0, 1, ["charcoal"])),
		EvoData.stone_form(cfg, _unit("eevee#2", 0, 0, 1, ["charcoal", "moon_stone", "fire_stone"])), EvoData.stone_form(cfg, _unit("pikachu", 0, 0, 1, ["fire_stone"])), EvoData.stone_form(cfg, null)]])
	var b := _board([_unit("eevee", 2, 0, 1, ["fire_stone"]), _unit("eevee#1", 3, 2, 1, ["charcoal", "water_stone"]), _unit("eevee#2", 4, 0), _unit("flareon", 5, 0), _unit("pikachu", 6, 0, 1, ["leaf_stone"])])
	var m := EvoModel.new(cfg)
	m.stacks["eevee#1"] = 2
	var rs := m.check_items(b)
	var reps: Array[String] = []
	for r in rs:
		reps.append(_rep(r) + "[" + "+".join(r.items) + "]")
	var vap := b.get_unit("vaporeon")
	_gold(["ITEM check reports=[%s] units=%s rarity=%s name='%s' placed=%s %s" % [",".join(reps), _units_str(b), vap.rarity, vap.unit_name, vap.can_be_placed, m.snapshot()]])
	_gold(["ITEM again=%d" % m.check_items(b).size()])
	var before: String = _units_str(b) + m.snapshot()
	var bad := m.transform(b, "nobody", "vaporeon")
	var bad2 := m.transform(b, "pikachu", "not_a_form")
	_gold(["ITEM transform_missing=%s bad_form=%s" % [bad.ok, bad2.ok]])
	check(before == _units_str(b) + m.snapshot(), "invalid transforms do not mutate")

func _mega() -> void:
	var cz := _unit("charmander", 2, 1, 3)
	cz.unit_name = "Charizard"
	cz.rarity = "Common"
	var gs := _unit("gastly", 1, 0, 3)
	gs.unit_name = "Gengar"
	gs.rarity = "Rare"
	var ab := _unit("abra", 3, 0, 2)
	var b := _board([cz, gs, ab, _unit("litwick", 4, 1), _unit("zubat", 5, 0), _unit("larvitar#1", 6, 0, 3, ["leftovers"])])
	var m := EvoModel.new(cfg)
	var cands := m.mega_candidates(b, syn)
	var cs: Array[String] = []
	for c in cands:
		cs.append("%s=%s" % [c.unit, c.form])
	_gold(["MEGA candidates=[%s] counts_fire=%d counts_flying=%d" % [",".join(cs), int(SynergyModel.compute_counts(b.units.values(), syn).get("FIRE", 0)), int(SynergyModel.compute_counts(b.units.values(), syn).get("FLYING", 0))]])
	var before: String = _units_str(b) + m.snapshot()
	_gold(["MEGA no_stone=%s %s" % [m.use_mega(b, syn).ok, m.snapshot()]])
	check(before == _units_str(b) + m.snapshot(), "no stone no mutation")
	check(not m.on_round_advanced(14), "no grant at 14")
	var g15 := m.on_round_advanced(15)
	var g16 := m.on_round_advanced(16)
	_gold(["MEGA grant r14..16 r15=%s r16=%s %s" % [g15, g16, m.snapshot()]])
	m.cycle_mega(b, syn)
	_gold(["MEGA cycled current=%s" % str(m.current_mega(b, syn).get("unit", "-"))])
	m.cycle_mega(b, syn)
	m.cycle_mega(b, syn)
	_gold(["MEGA cycled3 current=%s index=%d" % [str(m.current_mega(b, syn).get("unit", "-")), m.mega_index]])
	b.phase = BoardModel.PHASE_FIGHT
	before = _units_str(b) + m.snapshot()
	_gold(["MEGA in_fight=%s" % m.use_mega(b, syn).ok])
	check(before == _units_str(b) + m.snapshot(), "in fight no mutation")
	b.phase = BoardModel.PHASE_PICK
	var r := m.use_mega(b, syn)
	var u := b.get_unit(str(r.new))
	_gold(["MEGA used=%s unit=%s name='%s' rarity=%s stars=%d %s" % [_rep(r), _units_str(b), u.unit_name, u.rarity, u.stars, m.snapshot()]])
	_gold(["MEGA second=%s" % m.use_mega(b, syn).ok])
	# X / Y on a fresh board: FIRE 1 vs FLYING 1 -> tie -> FLYING (later) -> Y; litwick makes FIRE 2 -> X
	for setup in [["alone", []], ["zubat", ["zubat"]], ["zubat_litwick", ["zubat", "litwick"]], ["zubat_bench", ["zubat@bench"]]]:
		var c2 := _unit("charmander#1", 2, 1, 3)
		var units := [c2]
		var x := 3
		for s in setup[1]:
			var bench := str(s).ends_with("@bench")
			units.append(_unit(str(s).replace("@bench", ""), x, 0 if bench else 1))
			x += 1
		var b2 := _board(units)
		var m2 := EvoModel.new(cfg)
		m2.mega_stones = 1
		var r2 := m2.use_mega(b2, syn)
		_gold(["MEGA divergent %s -> %s" % [setup[0], str(r2.get("form", "-"))]])
	var lo := _board([_unit("charmander", 2, 1, 2), _unit("gastly", 3, 1, 1), _unit("bulbasaur", 4, 1, 3)])
	_gold(["MEGA low_stars candidates=%d" % EvoModel.new(cfg).mega_candidates(lo, syn).size()])

func _stacks() -> void:
	var b := _board([_unit("magikarp", 2, 1), _unit("magikarp#1", 3, 0), _unit("magikarp#2", 4, 2), _unit("pikachu", 5, 1)])
	var m := EvoModel.new(cfg)
	m.stacks["magikarp#2"] = 6
	var lines: Array[String] = []
	for i in range(9):
		var r := m.after_fight(b, {"completed": i != 3})
		var ev: Array[String] = []
		for e in r.evolved:
			ev.append(_rep(e))
		lines.append("f%d:[%s]{%s}" % [i + 1, ",".join(r.stacked), ",".join(ev)])
	_gold(["STACK ", " ".join(lines)])
	_gold(["STACK end units=%s %s" % [_units_str(b), m.snapshot()]])
	var g := b.get_unit("gyarados")
	_gold(["STACK gyarados name='%s' rarity=%s stars=%d" % [g.unit_name, g.rarity, g.stars]])
	b.remove_unit("magikarp#1")
	m.stacks["magikarp#1"] = 3
	m.reconcile(b.units.keys())
	m.stacks["ghost"] = 1
	m.forget("ghost")
	_gold(["STACK reconcile %s" % m.snapshot()])

func _combat() -> void:
	for f in cfg.forms:
		var u := UnitData.new(str(f), str(cfg.forms[f].name), "Special", int(cfg.forms[f].stars), 3, 3)
		var players: Array[UnitData] = [u]
		var c := CombatModel.new()
		c.star_stats = evo.get("star_stats", {})
		c.star_no_merge = evo.get("no_merge", [])
		c.star_max_stars = int(evo.get("max_stars", 3))
		c.use_synergies = true
		var s2 := SynergyModel.load_config()
		EvoData.inject_types(cfg, s2)
		c.synergy_config = s2
		var before_no_merge: int = (evo.get("no_merge", []) as Array).size()
		EvoData.inject_species(cfg, c)
		check((evo.get("no_merge", []) as Array).size() == before_no_merge, "no_merge unchanged " + str(f))
		c.setup(players, CombatData.ENEMY_ROSTER.slice(0, 3))
		var e: CombatEntity = c.entities[0]
		var line := "%s entities=%d hp=%d atk=%d def=%d spdef=%d speed=%d range=%d pp=%d" % [f, c.entities.size(), e.max_hp, e.atk, e.def, e.spe_def, e.speed, e.range, e.max_pp]
		while not c.finished:
			c.step(20)
		_gold(["COMBAT %s result=%s time=%d" % [line, c.result, c.time_ms]])
	var c2 := CombatModel.new()
	var players2: Array[UnitData] = [UnitData.new("gyarados", "Gyarados", "Special", 3, 3, 3)]
	c2.setup(players2, [])
	_gold(["COMBAT without_inject entities=%d no_merge_unchanged=%s" % [c2.entities.size(), not ("gyarados" in evo.get("no_merge", []))]])

func _texts() -> void:
	_gold(["TEXT mega '%s' '%s' '%s' '%s'" % [EvoData.mega_line(cfg, 0, false), EvoData.mega_line(cfg, 1, true), EvoData.mega_line(cfg, 2, true), EvoData.mega_line(cfg, 0, true)]])
	var cz := _unit("charmander", 2, 1, 3)
	cz.unit_name = "Charizard"
	_gold(["TEXT target '%s' '%s' '%s'" % [EvoData.target_line(cfg, cz, "mega_charizard_x"), EvoData.target_line(cfg, null, ""), EvoData.target_line(cfg, cz, "")]])
	var b := _board([_unit("eevee", 1, 0), _unit("eevee#1", 2, 1), _unit("magikarp", 3, 1), _unit("magikarp#1", 4, 0)])
	var m := EvoModel.new(cfg)
	m.stacks["magikarp"] = 3
	m.stacks["magikarp#1"] = 5
	_gold(["TEXT rows '%s' '%s' '%s' '%s'" % [EvoData.eevee_line(cfg, b), EvoData.magikarp_line(cfg, b, m.stacks), EvoData.eevee_line(cfg, BoardModel.new()), EvoData.magikarp_line(cfg, BoardModel.new(), {})]])
	_gold(["TEXT fixed title='%s' mega_button='%s' next_button='%s' hint='%s'" % [cfg.text.title, cfg.text.mega_button, cfg.text.next_button, cfg.text.hint]])
	var view: BoardView = BoardView.new()
	root.add_child(view)
	view.model = b
	view.refresh()
	var layer: EvoBadgeLayer = EvoBadgeLayer.new()
	layer.board = view
	root.add_child(layer)
	for l in _badge_strings(layer, m):
		_gold(["BADGE ", l])
	b.phase = BoardModel.PHASE_FIGHT
	for l in _badge_strings(layer, m):
		_gold(["BADGE fight ", l])
	layer.queue_free()
	view.queue_free()

func _layout() -> void:
	var inside := 0
	var overlaps: Array[String] = []
	var LOCAL: Dictionary = EvoLayout.local_rects()
	var PANEL: Rect2 = EvoLayout.PANEL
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
		"B7_BADGE": AdditionalPicksLayout.BADGE, "DEV": HudLayout.DEV,
		"LIFE": HudLayout.LIFE, "GOLD": HudLayout.GOLD, "TEAM": HudLayout.TEAM, "SHOP": HudLayout.SHOP, "STAGE": HudLayout.STAGE,
		"TIMER": HudLayout.TIMER, "OVERLAY": WeatherLayout.OVERLAY, "WEATHER_BADGE": WeatherLayout.BADGE, "ORB": HudLayout.ORB,
		"B7_PANEL": AdditionalPicksLayout.PANEL, "CAROUSEL": CarouselLayout.PANEL, "GAME_OVER": GameOverView.PANEL,
		"BOARD_RIGHT_CELL": Rect2(1327.5, 194.5, 75, 75), "EGG_PANEL": EggLayout.PANEL, "BERRY_PANEL": BerryLayout.PANEL, "PLAYER_CELL_0": HudLayout.player_cell(0)}
	check(not PANEL.intersects(ItemEffectsLayout.OVERLAY), "B9 overlay clear")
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
	_gold(["LAYOUT panel=%s inside=%d/%d overlaps=[%s] hud_hits=[%s] atlas_overlap=%s" % [r2s(PANEL), inside, keys.size(), ",".join(overlaps), ",".join(hits), PANEL.intersects(HudLayout.ATLAS)]])
	_gold(["LAYOUT rects ", " ".join(listed)])
	check(inside == keys.size() and overlaps.is_empty() and hits.is_empty(), "layout")

func r2s(rect: Rect2) -> String:
	return "%d,%d %dx%d" % [roundi(rect.position.x), roundi(rect.position.y), roundi(rect.size.x), roundi(rect.size.y)]

func _badge_strings(layer: EvoBadgeLayer, m: EvoModel) -> Array[String]:
	layer.render(m)
	var out: Array[String] = []
	for entry in layer.badge_entries():
		out.append("magikarp %s text=%s rect=%s" % [entry.unit, entry.text, r2s(entry.rect)])
	return out


func _new_main(mode: int = EvoData.MODE_ON, place: bool = true, all_on: bool = false):
	var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.evolutions_mode = mode
	main.carousel_mode = CarouselModel.MODE_OFF
	main.pve_mode = PveModel.MODE_OFF
	main.additional_picks_mode = AdditionalPicksModel.MODE_OFF
	main.area_selection_enabled = false
	main.item_effects_mode = ItemEffectsData.MODE_ON if all_on else ItemEffectsData.MODE_OFF
	main.berries_mode = BerryData.MODE_ON if all_on else BerryData.MODE_OFF
	main.eggs_mode = EggData.MODE_ON if all_on else EggData.MODE_OFF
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
		check(main.board.place_unit(bench[i], slots[i].x, slots[i].y), "reference placement " + bench[i])
	return main

func _free_bench(bm: BoardModel) -> int:
	for x in range(BoardModel.BOARD_WIDTH):
		if bm.get_unit_at(x, 0) == null:
			return x
	return -1

func _fight(main) -> String:
	main.start_fight()
	while main.is_fight_running():
		main.advance_fight(20)
	var result: String = main.combat.result
	main.end_fight()
	return result

# The reference prints plain_entities as well as the injected fight. Build
# a plain comparison model only for that entity count; all other fields are
# obtained from the actual Main fight (not a parallel reference simulation).
func _fight_line(main) -> String:
	main.start_fight()
	var bm: BoardModel = main.board.model
	var players: Array[UnitData] = []
	for u in bm.units.values():
		if u.position_y > 0:
			players.append(u)
	var enemies: Array = []
	for d in main.current_opponent.get("enemies", []):
		enemies.append({"id": str(d.id), "x": int(d.x), "y": int(d.y), "stars": int(d.get("stars", 1))})
	var plain: CombatModel = CombatModel.new()
	plain.star_stats = main.evolution_config.get("star_stats", {})
	plain.star_no_merge = main.evolution_config.get("no_merge", [])
	plain.star_max_stars = int(main.evolution_config.get("max_stars", 3))
	plain.use_synergies = true
	plain.synergy_config = SynergyModel.load_config()
	plain.synergy_context = main.combat.synergy_context.duplicate()
	if not main.combat.emera_params.is_empty():
		plain.emera_params = main.combat.emera_params
	plain.setup(players, enemies)
	var c: CombatModel = main.combat
	var forms: Array[String] = []
	for e in c.entities:
		if e.team == 0 and EvoData.is_form(cfg, str(e.species)):
			forms.append("%s:hp=%d,atk=%d,speed=%d,range=%d" % [e.id, e.max_hp, e.atk, e.speed, e.range])
	forms.sort()
	while main.is_fight_running():
		main.advance_fight(20)
	var hp0: int = 0
	for e in c.entities:
		if e.team == 0:
			hp0 += maxi(0, e.hp)
	var line: String = "opponent=%s entities=%d forms=[%s] result=%s time=%d hp0=%d plain_entities=%d" % [str(main.current_opponent.get("opponent_id", "")), c.entities.size(), ";".join(forms), c.result, c.time_ms, hp0, plain.entities.size()]
	main.end_fight()
	return line

func _history_reps(m: EvoModel, bm: BoardModel, start: int) -> Array[String]:
	var reps: Array[String] = []
	for i in range(start, m.history.size()):
		var pair: PackedStringArray = m.history[i].split(">")
		var unit: UnitData = bm.get_unit(pair[1])
		check(unit != null, "history destination exists " + pair[1])
		if unit != null:
			reps.append("%s->%s@%d,%d" % [pair[0], unit.id, unit.position_x, unit.position_y])
	return reps

func _main_goldens() -> void:
	# Eevee: the actual item-targeting route transforms both stone holders.
	var main = await _new_main()
	var bm: BoardModel = main.board.model
	var m: EvoModel = main.evolutions
	_gold(["MAIN start units=%s inventory=%s round=%d" % [_units_str(bm), ",".join(main.inventory.items), main.economy.round_number]])
	var ex: int = _free_bench(bm)
	check(bm.add_unit(UnitData.new("eevee", "Eevee", "Special", 1, ex, 0)), "add bench Eevee")
	var e2: UnitData = UnitData.new("eevee#1", "Eevee", "Special", 1, 3, 1)
	e2.items.assign(["leaf_stone"])
	check(bm.add_unit(e2), "add board Eevee")
	main.board.refresh()
	check(main.inventory.add("fire_stone"), "add fire stone")
	check(main.inventory.select(main.inventory.items.find("fire_stone")), "select fire stone")
	main._on_item_unit_clicked("eevee")
	var reps: Array[String] = _history_reps(m, bm, 0)
	_gold(["MAIN eevee_equip evolved=[%s] units=%s inventory=%s" % [",".join(reps), _units_str(bm), ",".join(main.inventory.items)]])
	check(bm.get_unit("eevee") == null and bm.get_unit("eevee#1") == null, "both Eevee replaced")
	check(bm.get_unit("flareon") != null and bm.get_unit("leafeon") != null, "both new forms present")
	var f1: String = _fight_line(main)
	_gold(["MAIN eevee_fight %s" % f1])
	var reps2: Array[String] = []
	for report in main.last_evo_report.evolved:
		reps2.append(_rep(report))
	_gold(["MAIN eevee_after evolved=[%s] round=%d units=%s %s" % [",".join(reps2), main.economy.round_number, _units_str(bm), m.snapshot()]])
	var f2: String = _fight_line(main)
	_gold(["MAIN eevee_fight2 %s" % f2])
	main.queue_free()
	await process_frame

	# Mega: grant through the real end_fight, cycle and use via UI signals.
	main = await _new_main()
	bm = main.board.model
	m = main.evolutions
	var cz: UnitData = bm.get_unit("charmander")
	cz.stars = 3
	cz.unit_name = "Charizard"
	check(bm.add_unit(UnitData.new("gastly", "Gengar", "Rare", 3, _free_bench(bm), 0)), "add Gengar")
	main.board.refresh()
	main.economy.round_number = 14
	var res: String = _fight(main)
	var granted: bool = bool(main.last_evo_report.granted)
	var msyn: Dictionary = main.synergy_config
	var cands: Array[Dictionary] = m.mega_candidates(bm, msyn)
	var cs: Array[String] = []
	for cand in cands:
		cs.append("%s=%s" % [cand.unit, cand.form])
	_gold(["MAIN mega_grant result=%s round=%d granted=%s candidates=[%s] charmander=%s@%d,%d %s" % [res, main.economy.round_number, granted, ",".join(cs), cz.id, cz.position_x, cz.position_y, m.snapshot()]])
	main._refresh_hud()
	var panel: EvoPanel = main.evo_panel
	check(not panel.mega_button.disabled and panel.next_button.visible, "grant shows enabled Mega and Next")
	_gold(["MAIN mega_panel mega='%s' target='%s'" % [panel.mega_label.text, panel.target_label.text]])
	panel.next_button.pressed.emit()
	_gold(["MAIN mega_next target='%s'" % panel.target_label.text])
	panel.next_button.pressed.emit()
	check(panel.target_label.text == "Charizard: Mega Charizard X", "Next cycles back")
	var before: int = m.history.size()
	panel.mega_button.pressed.emit()
	var mega_reports: Array[String] = _history_reps(m, bm, before)
	_gold(["MAIN mega_use evolved=%s units=%s mega='%s' target='%s' %s" % [",".join(mega_reports), _units_str(bm), panel.mega_label.text, panel.target_label.text, m.snapshot()]])
	check(panel.mega_button.disabled and not panel.next_button.visible, "stone consumed; one remaining candidate")
	var f3: String = _fight_line(main)
	_gold(["MAIN mega_fight %s" % f3])
	m.mega_stones = 1
	var mr2: Dictionary = main.evo_mega_evolve()
	check(bool(mr2.ok), "second Mega use")
	_gold(["MAIN mega_second evolved=%s %s" % [_rep(mr2), m.snapshot()]])
	main.queue_free()
	await process_frame

	# Mega Charizard Y: ties use later FLYING synergy.
	main = await _new_main()
	bm = main.board.model
	m = main.evolutions
	cz = bm.get_unit("charmander")
	cz.stars = 3
	cz.unit_name = "Charizard"
	check(bm.add_unit(UnitData.new("zubat", "Zubat", "Common", 1, 3, 1)), "add board Zubat")
	main.board.refresh()
	m.mega_stones = 1
	var counts3: Dictionary = SynergyModel.compute_counts(bm.units.values(), main.synergy_config)
	var my: Dictionary = main.evo_mega_evolve()
	_gold(["MAIN mega_y counts_fire=%d counts_flying=%d evolved=%s form=%s" % [int(counts3.get("FIRE", 0)), int(counts3.get("FLYING", 0)), _rep(my), str(my.form)]])
	main.queue_free()
	await process_frame

	# Magikarp: eight real staged fights, bench copy never gains stacks.
	main = await _new_main()
	bm = main.board.model
	m = main.evolutions
	check(bm.add_unit(UnitData.new("magikarp", "Magikarp", "Special", 1, 3, 1)), "add board Magikarp")
	check(bm.add_unit(UnitData.new("magikarp#1", "Magikarp", "Special", 1, _free_bench(bm), 0)), "add bench Magikarp")
	main.board.refresh()
	var lines: Array[String] = []
	for i in range(8):
		var rr: String = _fight(main)
		var st: Dictionary = main.last_evo_report
		var ev: Array[String] = []
		for report in st.evolved:
			ev.append(_rep(report))
		main._refresh_hud()
		var row: String = main.evo_panel.magikarp_label.text
		check(row == "Magikarp: %d/8 fights" % (i + 1 if i < 7 else 0), "live Magikarp row %d" % i)
		check(int(m.stacks.get("magikarp#1", 0)) == 0, "bench Magikarp stays at zero")
		lines.append("%d:%s:%s{%s}" % [i + 1, rr, row, ",".join(ev)])
	_gold(["MAIN magikarp ", " | ".join(lines)])
	_gold(["MAIN magikarp_end round=%d units=%s %s" % [main.economy.round_number, _units_str(bm), m.snapshot()]])
	var badges: Array = main.evo_badges.badge_entries()
	check(badges.size() == 1, "only bench Magikarp badge remains")
	if badges.size() == 1:
		check(str(badges[0].unit) == "magikarp#1" and str(badges[0].text) == "0/8", "remaining badge identity")
		check(r2s(badges[0].rect) == "654,749 36x18", "remaining badge geometry")
	var f4: String = _fight_line(main)
	_gold(["MAIN gyarados_fight %s" % f4])
	main.queue_free()
	await process_frame

func _direct_checks() -> void:
	for key in ["forms", "mega", "item", "stack", "combat", "art", "text"]:
		var broken: Dictionary = cfg.duplicate(true)
		broken.erase(key)
		check(not EvoData.validate(broken), "missing config block " + str(key))
	var broken: Dictionary = cfg.duplicate(true)
	broken.combat.erase("gyarados")
	check(not EvoData.validate(broken), "missing combat form rejected")
	broken = cfg.duplicate(true)
	broken.mega.targets.charmander = "missing"
	check(not EvoData.validate(broken), "invalid Mega form rejected")
	broken = cfg.duplicate(true)
	broken.item.stones.fire_stone = "missing"
	check(not EvoData.validate(broken), "invalid stone form rejected")
	broken = cfg.duplicate(true)
	broken.stack.form = "missing"
	check(not EvoData.validate(broken), "invalid stack form rejected")
	check(int(cfg.mega.required_stars) == 3, "Mega required stars")
	check(int(cfg.mega.grant_round) == 15, "Mega grant round")
	check(int(cfg.mega.stones_granted) == 1, "Mega grant amount")
	check(int(cfg.stack.stacks_required) == 8, "stack threshold")
	var expected: Dictionary = {"TITLE": Rect2(12, 4, 266, 22), "MEGA_ICON": Rect2(12, 32, 40, 40),
		"MEGA_TEXT": Rect2(60, 30, 218, 20), "MEGA_TARGET": Rect2(60, 52, 218, 20),
		"MEGA_BUTTON": Rect2(12, 80, 128, 28), "NEXT_BUTTON": Rect2(150, 80, 128, 28),
		"EEVEE_ICON": Rect2(12, 116, 26, 26), "EEVEE_TEXT": Rect2(44, 116, 234, 26),
		"MAGIKARP_ICON": Rect2(12, 148, 26, 26), "MAGIKARP_TEXT": Rect2(44, 148, 234, 26),
		"HINT": Rect2(12, 180, 266, 56)}
	check(EvoLayout.PANEL == Rect2(1420, 150, 290, 244), "exact panel rect")
	var rects: Dictionary = EvoLayout.local_rects()
	check(rects.size() == 11, "11 local rects")
	for key in expected:
		check(rects.get(key) == expected[key], "exact rect " + str(key))
	check(EvoLayout.BADGE_OFFSET == Vector2(0, -50), "badge offset")
	check(EvoLayout.BADGE_SIZE == Vector2(36, 18), "badge size")
	check(EvoLayout.BADGE_FILL == Color(0.10, 0.20, 0.45, 0.92), "badge fill")
	check(EvoLayout.badge_rect(Vector2(672, 808)) == Rect2(654, 749, 36, 18), "badge rect helper")

func _scan_outside(node: Node, panel: EvoPanel) -> void:
	if node == panel:
		return
	if node is Control and not node.is_ancestor_of(panel):
		var c: Control = node as Control
		var rect: Rect2 = c.get_global_rect()
		if c.is_visible_in_tree() and rect.has_area() and not rect.encloses(HudLayout.VIEWPORT):
			check(not rect.intersects(panel.get_global_rect()), "outside control clear: " + str(c.get_path()))
	for child in node.get_children():
		_scan_outside(child, panel)

func _scan_panel(panel: EvoPanel, context: String) -> void:
	var full: Rect2 = Rect2(Vector2.ZERO, EvoLayout.PANEL.size)
	var local: Dictionary = EvoLayout.local_rects()
	var actual: Array[Rect2] = []
	var nodes: Array[Control] = []
	check(panel.get_global_rect() == EvoLayout.PANEL, context + " panel geometry")
	# Every direct child is a Control. Background and last art layer are the
	# two deliberately full-size children. Check even the hidden Next button.
	for child in panel.get_children():
		check(child is Control, context + " panel child Control")
		if not child is Control:
			continue
		var control: Control = child as Control
		var rect: Rect2 = control.get_rect()
		check(rect == full or rect in local.values(), context + " child rect " + str(control.name) + " " + r2s(rect))
		if control.visible and rect != full:
			actual.append(rect)
			nodes.append(control)
		if control.visible and control is Label:
			var label: Label = control as Label
			var face: Font = label.get_theme_font("font")
			var width: float = face.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x
			var limit: float = label.size.x * 2.0 - 24.0 if label == panel.hint_label else label.size.x
			check(width <= limit, context + " label fits: " + label.text + " %.2f/%.2f" % [width, limit])
	for i in range(actual.size()):
		for j in range(i + 1, actual.size()):
			check(not actual[i].intersects(actual[j]), context + " pair clear " + str(nodes[i].name) + "/" + str(nodes[j].name))
	# Check each named member, not only membership in the set of rectangles.
	var by_member: Dictionary = {"TITLE": panel.title_label, "MEGA_TEXT": panel.mega_label,
		"MEGA_TARGET": panel.target_label, "MEGA_BUTTON": panel.mega_button, "NEXT_BUTTON": panel.next_button,
		"EEVEE_TEXT": panel.eevee_label, "MAGIKARP_TEXT": panel.magikarp_label, "HINT": panel.hint_label}
	for key in by_member:
		var control: Control = by_member[key]
		check(control.get_rect() == local[key], context + " exact member " + str(key))
	check(panel.mega_button.get_rect() == EvoLayout.MEGA_BUTTON, context + " Mega exact 128x28")
	check(panel.next_button.get_rect() == EvoLayout.NEXT_BUTTON, context + " Next exact 128x28")
	check(panel.mega_button.get_theme_font("font") is FontVariation, "Mega trimmed font")
	check(panel.next_button.get_theme_font("font") is FontVariation, "Next trimmed font")
	check(panel.art.get_rect() == full, context + " art full rect")
	check(panel.art == panel.get_child(panel.get_child_count() - 1), context + " art last child")
	check(panel.art.mouse_filter == Control.MOUSE_FILTER_IGNORE, context + " art mouse transparent")
	check(panel.art.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, context + " art nearest")
	check(panel.mouse_filter == Control.MOUSE_FILTER_STOP, context + " panel input stop")

func _main_ui() -> void:
	# Headless / --script AUTO is disabled.
	var auto = await _new_main(EvoData.MODE_AUTO, false)
	check(not auto.evolutions_on, "AUTO disabled")
	check(auto.evolutions == null, "AUTO no model")
	check(auto.evo_panel == null and auto.get_node_or_null("EvoPanel") == null, "AUTO no panel")
	check(auto.evo_badges == null and auto.get_node_or_null("EvoBadgeLayer") == null, "AUTO no badges")
	check((auto.synergy_config.species_types as Dictionary).size() == 22, "AUTO original type roster")
	auto.queue_free()
	await process_frame

	# Enable all interacting features to catch actual HUD or panel overlap.
	var main = await _new_main(EvoData.MODE_ON, false, true)
	var panel: EvoPanel = main.evo_panel
	var model: EvoModel = main.evolutions
	var bm: BoardModel = main.board.model
	check(main.evolutions_on and model != null, "MODE_ON model")
	check(main.eggs_on and main.berries_on and main.item_effects_on, "B9/B10/B11 enabled for scan")
	check((main.synergy_config.species_types as Dictionary).size() == 36, "ON type roster")
	check(panel.z_index == 4, "panel z index")
	check(main.evo_badges.z_index == 3, "badge z index")
	check(panel.is_visible_in_tree(), "panel visible in PICK")
	check(panel.title_label.text == "Evolutions", "initial title")
	check(panel.mega_label.text == "Mega Stone at round 15", "initial mega text")
	check(panel.target_label.text == "No 3-star unit can Mega Evolve", "initial target")
	check(panel.eevee_label.text == "No Eevee", "initial Eevee text")
	check(panel.magikarp_label.text == "No Magikarp", "initial Magikarp text")
	check(panel.mega_button.disabled, "initial Mega disabled")
	check(not panel.next_button.visible, "initial Next hidden")
	main._refresh_hud()
	await process_frame
	await process_frame
	_scan_outside(main, panel)
	_scan_panel(panel, "no candidate")

	# Two candidates, both on the bench. The buttons must still fit when
	# Next becomes visible and real target text is rendered.
	var cz: UnitData = bm.get_unit("charmander")
	cz.stars = 3
	cz.unit_name = "Charizard"
	check(bm.add_unit(UnitData.new("gastly", "Gengar", "Rare", 3, _free_bench(bm), 0)), "layout Gengar added")
	model.mega_stones = 1
	main.board.refresh()
	main._refresh_hud()
	await process_frame
	await process_frame
	check(panel.next_button.visible and not panel.mega_button.disabled, "two candidates show both buttons")
	_scan_outside(main, panel)
	_scan_panel(panel, "two candidates")

	main.atlas_panel.show()
	main._process(0.016)
	check(not panel.visible, "open Atlas hides evolutions")
	main.atlas_panel.close()
	main._process(0.016)
	check(panel.visible, "closed Atlas restores evolutions")
	# Two badges in PICK, only bench badge in FIGHT.
	check(bm.add_unit(UnitData.new("magikarp", "Magikarp", "Special", 1, 3, 1)), "layout battle Magikarp")
	check(bm.add_unit(UnitData.new("magikarp#1", "Magikarp", "Special", 1, _free_bench(bm), 0)), "layout bench Magikarp")
	model.stacks["magikarp"] = 5
	model.stacks["magikarp#1"] = 2
	main.board.refresh()
	check(main.evo_badges.badge_entries().size() == 2, "two pick badges")
	main.start_fight()
	check(not panel.visible, "FIGHT hides evolutions")
	var entries: Array = main.evo_badges.badge_entries()
	check(entries.size() == 1, "FIGHT skips battle row badges")
	if entries.size() == 1:
		check(str(entries[0].unit) == "magikarp#1" and str(entries[0].text) == "2/8", "FIGHT bench badge retained")
	main.end_fight()
	check(panel.visible, "PICK restores evolutions")
	check(int(model.stacks.get("magikarp", 0)) == 5, "aborted fight does not stack")
	main.queue_free()
	await process_frame

func _integration_checks() -> void:
	var main = await _new_main(EvoData.MODE_ON, false, true)
	var bm: BoardModel = main.board.model
	var m: EvoModel = main.evolutions
	var x: int = _free_bench(bm)
	var eevee: UnitData = UnitData.new("eevee", "Eevee", "Special", 1, x, 0)
	eevee.items.assign(["fossil_stone"])
	check(bm.add_unit(eevee), "craft Eevee on free bench")
	main.board.refresh()
	check(ItemData.combine("charcoal", "fossil_stone") == "fire_stone", "fossil stone recipe")
	check(main.inventory.select(main.inventory.items.find("charcoal")), "craft select charcoal")
	main._on_item_unit_clicked("eevee")
	var flareon: UnitData = bm.get_unit("flareon")
	check(flareon != null and bm.get_unit("eevee") == null, "craft transforms immediately")
	if flareon != null:
		check(flareon.items == ["fire_stone"], "craft keeps only completed stone")
		check(flareon.position_x == x and flareon.position_y == 0, "craft retains cell")
	check(not main.inventory.items.has("charcoal"), "craft consumes charcoal")

	# Ditto cannot copy a form, but still clones an ordinary unit.
	var moon: UnitData = UnitData.new("eevee", "Eevee", "Special", 1, 3, 1)
	moon.items.assign(["moon_stone"])
	check(bm.add_unit(moon), "add moon Eevee to free battle cell")
	main.board.refresh()
	var reports: Array = main.evo_check_items()
	check(reports.size() == 1 and bm.get_unit("sylveon") != null, "moon transform")
	bm.gold = 20
	main.eggs.offer = "ditto"
	check(main.egg_buy_offer() == "ditto", "Ditto bought")
	var refused: Dictionary = main.egg_drop("ditto", 3, 1)
	check(not bool(refused.ok), "Ditto refused on Sylveon")
	check(bm.get_unit("ditto") != null, "refusal preserves Ditto")
	var pik: UnitData = bm.get_unit("pikachu")
	var cloned: Dictionary = main.egg_drop("ditto", pik.position_x, pik.position_y)
	check(bool(cloned.ok) and bm.get_unit("pikachu#1") != null, "Ditto still copies Pikachu")
	check(bm.get_unit("ditto") == null, "clone consumes Ditto")

	# Carry berry attachment across the replacement id.
	var berry_eevee: UnitData = UnitData.new("eevee#1", "Eevee", "Special", 1, 4, 1)
	check(bm.add_unit(berry_eevee), "berry Eevee added to free cell")
	main.board.refresh()
	main.berries.held["eevee#1"] = "aguav_berry"
	berry_eevee.items.assign(["thunder_stone"])
	reports = main.evo_check_items()
	check(reports.size() == 1 and bm.get_unit("jolteon") != null, "berry holder evolves")
	check(main.berries.held.size() == 1 and str(main.berries.held.get("jolteon", "")) == "aguav_berry", "berry carried exactly once")
	check(not main.berries.held.has("eevee#1"), "old berry mapping erased")

	check(bm.add_unit(UnitData.new("magikarp", "Magikarp", "Special", 1, 5, 1)), "sell Magikarp added")
	m.stacks["magikarp"] = 7
	main.board.refresh()
	check(bm.sell("magikarp"), "sell Magikarp")
	check(not m.stacks.has("magikarp") and m.snapshot().contains("stacks=[]"), "sale forgets stacks")
	main.queue_free()
	await process_frame

	var off = await _new_main(EvoData.MODE_OFF, false)
	check(not off.evolutions_on and off.evolutions == null, "MODE_OFF gate")
	check(off.get_node_or_null("EvoPanel") == null and off.get_node_or_null("EvoBadgeLayer") == null, "MODE_OFF no nodes")
	bm = off.board.model
	check(bm.add_unit(UnitData.new("eevee", "Eevee", "Special", 1, _free_bench(bm), 0)), "off Eevee on free cell")
	off.board.refresh()
	check(off.inventory.add("fire_stone"), "off fire stone added")
	check(off.inventory.select(off.inventory.items.find("fire_stone")), "off fire stone selected")
	off._on_item_unit_clicked("eevee")
	check(bm.get_unit("eevee") != null and bm.get_unit("flareon") == null, "MODE_OFF no transform")
	check(bm.get_unit("eevee").items == ["fire_stone"], "MODE_OFF stone remains")
	check(off.last_evo_report.is_empty(), "MODE_OFF no report")
	check(off.evo_check_items().is_empty(), "MODE_OFF explicit check inert")
	check(not bool(off.evo_mega_evolve().ok), "MODE_OFF explicit Mega inert")
	check((off.synergy_config.species_types as Dictionary).size() == 22, "MODE_OFF original types")
	off.queue_free()
	await process_frame
