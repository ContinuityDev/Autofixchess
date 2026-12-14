extends SceneTree

var passed: int = 0
var failed: int = 0
var cfg: Dictionary
var icfg: Dictionary
var evo: Dictionary
var syn: Dictionary
var seen: Dictionary = {}

const PINS = {
	"data/additional_picks.json": "0edcb1327df0f642dc606cb7b6b0c5cdc6fbb80813c0aebe338dd19fdd827641",
	"data/areas.json": "9d23a63f756e6cbf358d76acb121a223d0072997817f364ebe3b3203a5272d97",
	"data/bots.json": "17a272617aac8716a57fbe7d615041377521ba5c862ec0ef8219c8fb7bc31448",
	"data/carousel.json": "b13d997172f69df6cfc0dda01eb55906ac9d45ee6f039f38ef0027c3a3689621",
	"data/combat_stats.json": "652f19dd56a2d76d8ab8df57ead611124909cd2a0bf0340f749586c33372ae00",
	"data/economy.json": "78b939a68e82c459bea7dc75c747afad9b4b0f6623b28a06f3636ed93996c6cb",
	"data/emeras.json": "05b51b4a1a199d280d8deeba4268470a901bd0cec5e160874844ccc23e1f8f5d",
	"data/evolution.json": "34f8c4e5134ce10072b95926f284818d2fe7bd8531cc055c1a087135b1285b99",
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
	"scripts/board_view.gd": "857bebcc37ba0dc4986207b389712c9aa7fb1c3fffe8bf82ec13a7d6b9a96362",
	"scripts/bot_data.gd": "78b1fd82479e238a2db0d318102aaca31aa630ee8de27525cca3922da30566e7",
	"scripts/carousel_data.gd": "99e9006fa286d44721943fe73356c9492df4487a73a59b696225d443af3aa20a",
	"scripts/carousel_layout.gd": "d87f6d2cca0e934e74e76f6bd05aed8d98803672972ba138a67781f6180d7527",
	"scripts/carousel_model.gd": "fba6eeb1fa6808bb49b4fe4fe1206302f09487e036272fb88d76f8b3153bc823",
	"scripts/carousel_view.gd": "c50247d9fbb0d9eefe37ae365f022398c5cac4eef2b9773771588ae918770ee8",
	"scripts/combat_data.gd": "17ad5253b7256d0fe9e25742904ca60022bd5a2734b60114e6443a22aa246f03",
	"scripts/combat_entity.gd": "14e78ad968c8773749e24881aad6479dd6fa407bf84c5e91edae5b8e18aed3dc",
	"scripts/combat_model.gd": "e2bc08bd0c8572fb06422e777fbf86c751a90ac24551c68496df0fcc83253cd1",
	"scripts/combat_view.gd": "f9b084ac911b9379e16809c720dc0c5a52791dff481edc4835fe716f2e037c6a",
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
	"scripts/unit_detail_panel.gd": "be97c6d14e41297614c5f64b675064abf2d1a0dbbd9b186940be5223f4356b25",
	"scripts/unit_view.gd": "6273fc37261a8adb7a569cc83cef4581053577ce6e3aaafadb61cd7e753ea6a7",
	"tests/test_area.gd": "c9057f4a81296ef5426938e122fb30420dd5b93e916d169f64154997fd97d524",
	"tests/test_board.gd": "1fbf2d00428c8621351f169e478ccd5fae37776957ef6aacd81cfda8b2d81d4c",
	"tests/test_bots.gd": "05c02973caddb7d65ec7f367d5a64684f471e7af03bab9fcabbe7f2a205d7453",
	"tests/test_carousel.gd": "15076025eb73533e8a4fb9f052c05310eefb4ea06c84a61d92b02cb9f4b14dc9",
	"tests/test_combat.gd": "c8c7833daae801acf79c1d530d3942644e2f76d5449da10fefecf0362e8b95a1",
	"tests/test_emera.gd": "55db15008b9d0ac55ce4a666505875bc85b4703bac643750c3f1bb5aa31e8634",
	"tests/test_items.gd": "14f4ea23f269c3a833d684726baff25746837068cc14c15bb4e73805dbb7f8e8",
	"tests/test_layout.gd": "0b24b6e3ddea95c4be0ec6d2a87f26b039242f37697198ca73f3f599426c6021",
	"tests/test_merge.gd": "97cc1f67ab783175362f4a553fdcacfd75abdbd64becc4561a24a68dbb1a5d9a",
	"tests/test_movement_anim.gd": "90abf8f2e4b09e0b97552b84d879647192b18ffb69f283171ed94f42d46d438d",
	"tests/test_pve.gd": "07ca542100525d401f8638724537fbe29f5d82e717650b6b01d60e549d464aed",
	"tests/test_roster_evolve.gd": "ebe4b05f64b89dcf481606768062e1b8f6c066bcfbdb81daabf75990263b8cd6",
	"tests/test_shop.gd": "eecc3b405fff51ae2ef0ce475c15104a999904a06f8ff77e8a56a98bd6e944a4",
	"tests/test_synergy.gd": "3cbbfcfdcffc4aa0486a0fd62a95d9e8538ecd66ba8e3af6f6eaa94184d185b4",
	"tests/test_timers.gd": "08f4083fecd94158d5281618d272b7ddeb99553f057ad5eda3c0418dd85dbd6c",
	"tests/test_ui_polish.gd": "5479fc89b721f02d5a51547cbb8c2fa60c7ecaf736e560ea0d1b4cdf4b5a6f4c",
	"tests/test_unit_detail.gd": "a2440dd373437b3d8c995b32649c39030b1dd08854e0061ba1d6018f7ac104e5",
	"scripts/additional_picks_badge.gd": "9d6055f9ca45acfaee7d8c7c9a1c6b149a295fd2da29036396c8b15e2c324c50",
	"scripts/additional_picks_data.gd": "0b30b956b2c21593cefe202738882423296effdeecf8a423d97c760a23d034b3",
	"scripts/additional_picks_layout.gd": "6c6e29bc9ac3a05f0e49da523ec3f5baea75fc40377ac8939a2f84f3587d235e",
	"scripts/additional_picks_model.gd": "b611848714c9d8dfd4125ceb3a7c1cd92437d713b5fcd06025c18b1b9e62c492",
	"scripts/additional_picks_panel.gd": "43b4d625cfad0f62304999b30f35e3c080accb6449cba4021c4ad5ba38e36dd7",
	"tests/test_additional_picks.gd": "93995ee77f26913018c5e608c7021581bdbc692fc358058c8a7180544db97b78",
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
	"tests/test_weather.gd": "a64905f52cb6f1b0a28d91c5defa3810e080283c1ef6960d0b5e7098a5430d69",
	"data/item_effects.json": "342aa29843e1ef3730f5dd0ce8c59c0d20309126527ab230d780e626987b228f",
	"scripts/item_effects_data.gd": "2e81d4715eff31820ff14da537de5064f7af6ea45e30bc88f6447df463ccf5ea",
	"scripts/item_combat_model.gd": "35b35bee8817546b33a97473b72aca55d1f48c8dfe93f4a74589e3cdeba51571",
	"scripts/item_effects_layout.gd": "ba0476e4cb08041c24c34ab9f5f527b58f802ec400194804ab7ea09011faf99a",
	"scripts/item_proc_overlay.gd": "1fa7b183ff878ff61c6956106def017ccecb3fed7a43424b0fcddfb672708a17",
	"tests/test_item_effects.gd": "40fd0158837ab84c7bf636a5a553732c9925dc5094df7817e695db52dd12895a",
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
}

const GOLDENS = [
	"DATA berries=23 pool=20 golden=golden_razz_berry,golden_nanab_berry,golden_pinap_berry seed_offset=9300.0 capacity=6.0",
	"DATA ops=51 missing_textures=0",
	"DATA sizes oran_tree=(23, 35) golden_razz_tree=(22, 32) icon=(90, 90)",
	"MODEL seed=9301 types=aspear_berry,oran_berry,babiri_berry stages=[1, 1, 1]",
	"MODEL seed=9302 types=aguav_berry,cheri_berry,aspear_berry stages=[1, 1, 1]",
	"MODEL seed=9342 types=petaya_berry,lum_berry,apicot_berry stages=[1, 1, 1]",
	"MODEL seed=1 types=rowap_berry,rawst_berry,pecha_berry stages=[1, 1, 1]",
	"MODEL unlock grass=0 count=1 golden=false berries=aspear_berry,oran_berry,babiri_berry",
	"MODEL unlock grass=1 count=2 golden=false berries=aspear_berry,oran_berry,babiri_berry",
	"MODEL unlock grass=2 count=3 golden=false berries=aspear_berry,oran_berry,babiri_berry",
	"MODEL unlock grass=3 count=3 golden=true berries=golden_razz_berry,golden_nanab_berry,golden_pinap_berry",
	"MODEL unlock grass=5 count=3 golden=true berries=golden_razz_berry,golden_nanab_berry,golden_pinap_berry",
	"MODEL growth g0:[2, 1, 1]:[] g0:[0, 1, 1]:[0=aspear_berry] g1:[1, 2, 1]:[] g2:[2, 0, 2]:[1=oran_berry] g2:[0, 1, 0]:[0=aspear_berry,2=babiri_berry] g3:[1, 2, 1]:[] g0:[2, 2, 1]:[] pouch=aspear_berry,oran_berry,aspear_berry,babiri_berry",
	"MODEL feed r=[true, true, false, false, true, true, false]",
	"MODEL feed s1={\"held\":{\"pikachu#1\":\"oran_berry\"},\"pouch\":[\"sitrus_berry\",\"lum_berry\"],\"stages\":[1,1,1],\"tree_types\":[\"aspear_berry\",\"oran_berry\",\"babiri_berry\"]}",
	"MODEL feed s2={\"held\":{\"pikachu#1\":\"lum_berry\"},\"pouch\":[\"sitrus_berry\",\"oran_berry\"],\"stages\":[1,1,1],\"tree_types\":[\"aspear_berry\",\"oran_berry\",\"babiri_berry\"]}",
	"MODEL feed s3={\"held\":{\"pikachu#1\":\"lum_berry\",\"zubat#1\":\"sitrus_berry\"},\"pouch\":[\"oran_berry\"],\"stages\":[1,1,1],\"tree_types\":[\"aspear_berry\",\"oran_berry\",\"babiri_berry\"]}",
	"MODEL feed s4={\"held\":{\"zubat#1\":\"sitrus_berry\"},\"pouch\":[\"oran_berry\",\"lum_berry\"],\"stages\":[1,1,1],\"tree_types\":[\"aspear_berry\",\"oran_berry\",\"babiri_berry\"]}",
	"MODEL reconcile dropped=[\"z#1\"] snap={\"held\":{\"y#1\":\"lum_berry\"},\"pouch\":[\"a\",\"b\",\"c\",\"d\",\"e\",\"oran_berry\"],\"stages\":[1,1,1],\"tree_types\":[\"aspear_berry\",\"oran_berry\",\"babiri_berry\"]}",
	"MODEL full can_pick=false pick='' stages=[3, 3, 3]",
	"MODEL locked pick tree2 at grass1='' tree1='oran_berry' stages=[3, 0, 3]",
	"EQ mode=plain same=200/200 digest=859487151",
	"EQ mode=items same=200/200 digest=560288572",
	"BERRY none result=WIN time=11800 hp0=371 hp1=0",
	"BERRY geodude#1 aguav_berry result=WIN time=11800 hp0=409 hp1=0 eaten=[10300:geodude#1:aguav_berry:low_hp:38] bevents=1 first=[10300:berry_eat:geodude#1>geodude#1:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY geodude#1 apicot_berry result=WIN time=11800 hp0=409 hp1=0 eaten=[10300:geodude#1:apicot_berry:low_hp:38] bevents=1 first=[10300:berry_eat:geodude#1>geodude#1:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY geodude#1 aspear_berry result=WIN time=11800 hp0=409 hp1=0 eaten=[10300:geodude#1:aspear_berry:low_hp:38] bevents=1 first=[10300:berry_eat:geodude#1>geodude#1:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY geodude#1 babiri_berry result=WIN time=10920 hp0=424 hp1=0 eaten=[6280:geodude#1:babiri_berry:crit_received:10] bevents=1 first=[6280:berry_eat:geodude#1>geodude#1:10] rewards={\"components\":0,\"gold\":0}",
	"BERRY geodude#1 cheri_berry result=WIN time=10820 hp0=427 hp1=0 eaten=[10300:geodude#1:cheri_berry:low_hp:38] bevents=1 first=[10300:berry_eat:geodude#1>geodude#1:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY geodude#1 chesto_berry result=WIN time=11800 hp0=409 hp1=0 eaten=[10300:geodude#1:chesto_berry:low_hp:38] bevents=1 first=[10300:berry_eat:geodude#1>geodude#1:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY geodude#1 ganlon_berry result=WIN time=11800 hp0=409 hp1=0 eaten=[10300:geodude#1:ganlon_berry:low_hp:38] bevents=1 first=[10300:berry_eat:geodude#1>geodude#1:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY geodude#1 jaboca_berry result=WIN time=11800 hp0=409 hp1=0 eaten=[10300:geodude#1:jaboca_berry:low_hp:38] bevents=2 first=[10300:berry_eat:geodude#1>geodude#1:38 10300:spike_armor:geodude#1>enemy_4:1] rewards={\"components\":0,\"gold\":0}",
	"BERRY geodude#1 lansat_berry result=WIN time=11800 hp0=409 hp1=0 eaten=[10300:geodude#1:lansat_berry:low_hp:38] bevents=1 first=[10300:berry_eat:geodude#1>geodude#1:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY geodude#1 leppa_berry result=WIN time=11800 hp0=391 hp1=0 eaten=[7320:geodude#1:leppa_berry:cast:20] bevents=1 first=[7320:berry_eat:geodude#1>geodude#1:20] rewards={\"components\":0,\"gold\":0}",
	"BERRY geodude#1 liechi_berry result=WIN time=10820 hp0=427 hp1=0 eaten=[10300:geodude#1:liechi_berry:low_hp:38] bevents=1 first=[10300:berry_eat:geodude#1>geodude#1:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY geodude#1 lum_berry result=WIN time=11800 hp0=409 hp1=0 eaten=[10300:geodude#1:lum_berry:low_hp:38] bevents=1 first=[10300:berry_eat:geodude#1>geodude#1:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY geodude#1 oran_berry result=WIN time=11800 hp0=409 hp1=0 eaten=[10300:geodude#1:oran_berry:low_hp:38] bevents=1 first=[10300:berry_eat:geodude#1>geodude#1:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY geodude#1 pecha_berry result=WIN time=11800 hp0=409 hp1=0 eaten=[10300:geodude#1:pecha_berry:low_hp:38] bevents=1 first=[10300:berry_eat:geodude#1>geodude#1:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY geodude#1 persim_berry result=WIN time=11800 hp0=409 hp1=0 eaten=[10300:geodude#1:persim_berry:low_hp:38] bevents=1 first=[10300:berry_eat:geodude#1>geodude#1:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY geodude#1 petaya_berry result=WIN time=11800 hp0=409 hp1=0 eaten=[10300:geodude#1:petaya_berry:low_hp:38] bevents=1 first=[10300:berry_eat:geodude#1>geodude#1:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY geodude#1 rawst_berry result=WIN time=11800 hp0=409 hp1=0 eaten=[10300:geodude#1:rawst_berry:low_hp:38] bevents=1 first=[10300:berry_eat:geodude#1>geodude#1:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY geodude#1 rowap_berry result=WIN time=11800 hp0=409 hp1=0 eaten=[10300:geodude#1:rowap_berry:low_hp:38] bevents=1 first=[10300:berry_eat:geodude#1>geodude#1:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY geodude#1 salac_berry result=WIN time=11800 hp0=409 hp1=0 eaten=[10300:geodude#1:salac_berry:low_hp:38] bevents=1 first=[10300:berry_eat:geodude#1>geodude#1:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY geodude#1 sitrus_berry result=WIN time=11800 hp0=409 hp1=0 eaten=[10300:geodude#1:sitrus_berry:low_hp:38] bevents=1 first=[10300:berry_eat:geodude#1>geodude#1:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY geodude#1 golden_razz_berry result=WIN time=11800 hp0=409 hp1=0 eaten=[10300:geodude#1:golden_razz_berry:low_hp:38] bevents=1 first=[10300:berry_eat:geodude#1>geodude#1:38] rewards={\"components\":0,\"gold\":6}",
	"BERRY geodude#1 golden_nanab_berry result=WIN time=11800 hp0=409 hp1=0 eaten=[10300:geodude#1:golden_nanab_berry:low_hp:38] bevents=1 first=[10300:berry_eat:geodude#1>geodude#1:38] rewards={\"components\":0,\"gold\":5}",
	"BERRY geodude#1 golden_pinap_berry result=WIN time=11800 hp0=409 hp1=0 eaten=[10300:geodude#1:golden_pinap_berry:low_hp:38] bevents=1 first=[10300:berry_eat:geodude#1>geodude#1:38] rewards={\"components\":3,\"gold\":0}",
	"BERRY zubat#1 aguav_berry result=WIN time=11800 hp0=384 hp1=0 eaten=[4180:zubat#1:aguav_berry:low_hp:28] bevents=1 first=[4180:berry_eat:zubat#1>zubat#1:28] rewards={\"components\":0,\"gold\":0}",
	"BERRY zubat#1 apicot_berry result=WIN time=11800 hp0=391 hp1=0 eaten=[4180:zubat#1:apicot_berry:low_hp:28] bevents=1 first=[4180:berry_eat:zubat#1>zubat#1:28] rewards={\"components\":0,\"gold\":0}",
	"BERRY zubat#1 aspear_berry result=WIN time=12980 hp0=383 hp1=0 eaten=[4180:zubat#1:aspear_berry:low_hp:28] bevents=1 first=[4180:berry_eat:zubat#1>zubat#1:28] rewards={\"components\":0,\"gold\":0}",
	"BERRY zubat#1 babiri_berry result=WIN time=11800 hp0=384 hp1=0 eaten=[4180:zubat#1:babiri_berry:low_hp:28] bevents=1 first=[4180:berry_eat:zubat#1>zubat#1:28] rewards={\"components\":0,\"gold\":0}",
	"BERRY zubat#1 cheri_berry result=WIN time=10520 hp0=398 hp1=0 eaten=[4180:zubat#1:cheri_berry:low_hp:28] bevents=1 first=[4180:berry_eat:zubat#1>zubat#1:28] rewards={\"components\":0,\"gold\":0}",
	"BERRY zubat#1 chesto_berry result=WIN time=11800 hp0=384 hp1=0 eaten=[4180:zubat#1:chesto_berry:low_hp:28] bevents=1 first=[4180:berry_eat:zubat#1>zubat#1:28] rewards={\"components\":0,\"gold\":0}",
	"BERRY zubat#1 ganlon_berry result=WIN time=11800 hp0=386 hp1=0 eaten=[4180:zubat#1:ganlon_berry:low_hp:28] bevents=1 first=[4180:berry_eat:zubat#1>zubat#1:28] rewards={\"components\":0,\"gold\":0}",
	"BERRY zubat#1 jaboca_berry result=WIN time=11800 hp0=384 hp1=0 eaten=[4180:zubat#1:jaboca_berry:low_hp:28] bevents=2 first=[4180:berry_eat:zubat#1>zubat#1:28 4180:spike_armor:zubat#1>enemy_0:1] rewards={\"components\":0,\"gold\":0}",
	"BERRY zubat#1 lansat_berry result=WIN time=11100 hp0=402 hp1=0 eaten=[4180:zubat#1:lansat_berry:low_hp:28] bevents=1 first=[4180:berry_eat:zubat#1>zubat#1:28] rewards={\"components\":0,\"gold\":0}",
	"BERRY zubat#1 leppa_berry result=WIN time=12100 hp0=389 hp1=0 eaten=[4180:zubat#1:leppa_berry:low_hp:28] bevents=1 first=[4180:berry_eat:zubat#1>zubat#1:28] rewards={\"components\":0,\"gold\":0}",
	"BERRY zubat#1 liechi_berry result=WIN time=10520 hp0=396 hp1=0 eaten=[4180:zubat#1:liechi_berry:low_hp:28] bevents=1 first=[4180:berry_eat:zubat#1>zubat#1:28] rewards={\"components\":0,\"gold\":0}",
	"BERRY zubat#1 lum_berry result=WIN time=11800 hp0=384 hp1=0 eaten=[4180:zubat#1:lum_berry:low_hp:28] bevents=1 first=[4180:berry_eat:zubat#1>zubat#1:28] rewards={\"components\":0,\"gold\":0}",
	"BERRY zubat#1 oran_berry result=WIN time=11800 hp0=402 hp1=0 eaten=[4180:zubat#1:oran_berry:low_hp:28] bevents=1 first=[4180:berry_eat:zubat#1>zubat#1:28] rewards={\"components\":0,\"gold\":0}",
	"BERRY zubat#1 pecha_berry result=WIN time=11800 hp0=384 hp1=0 eaten=[4180:zubat#1:pecha_berry:low_hp:28] bevents=1 first=[4180:berry_eat:zubat#1>zubat#1:28] rewards={\"components\":0,\"gold\":0}",
	"BERRY zubat#1 persim_berry result=WIN time=11800 hp0=389 hp1=0 eaten=[4180:zubat#1:persim_berry:low_hp:28] bevents=1 first=[4180:berry_eat:zubat#1>zubat#1:28] rewards={\"components\":0,\"gold\":0}",
	"BERRY zubat#1 petaya_berry result=WIN time=11800 hp0=384 hp1=0 eaten=[4180:zubat#1:petaya_berry:low_hp:28] bevents=1 first=[4180:berry_eat:zubat#1>zubat#1:28] rewards={\"components\":0,\"gold\":0}",
	"BERRY zubat#1 rawst_berry result=WIN time=11800 hp0=385 hp1=0 eaten=[4180:zubat#1:rawst_berry:low_hp:28] bevents=1 first=[4180:berry_eat:zubat#1>zubat#1:28] rewards={\"components\":0,\"gold\":0}",
	"BERRY zubat#1 rowap_berry result=WIN time=11100 hp0=416 hp1=0 eaten=[4180:zubat#1:rowap_berry:low_hp:28] bevents=2 first=[4180:berry_eat:zubat#1>zubat#1:28 8340:magic_bounce:zubat#1>enemy_4:6] rewards={\"components\":0,\"gold\":0}",
	"BERRY zubat#1 salac_berry result=WIN time=11200 hp0=420 hp1=0 eaten=[4180:zubat#1:salac_berry:low_hp:28] bevents=1 first=[4180:berry_eat:zubat#1>zubat#1:28] rewards={\"components\":0,\"gold\":0}",
	"BERRY zubat#1 sitrus_berry result=WIN time=11800 hp0=384 hp1=0 eaten=[4180:zubat#1:sitrus_berry:low_hp:28] bevents=1 first=[4180:berry_eat:zubat#1>zubat#1:28] rewards={\"components\":0,\"gold\":0}",
	"BERRY zubat#1 golden_razz_berry result=WIN time=11800 hp0=384 hp1=0 eaten=[4180:zubat#1:golden_razz_berry:low_hp:28] bevents=1 first=[4180:berry_eat:zubat#1>zubat#1:28] rewards={\"components\":0,\"gold\":6}",
	"BERRY zubat#1 golden_nanab_berry result=WIN time=11800 hp0=384 hp1=0 eaten=[4180:zubat#1:golden_nanab_berry:low_hp:28] bevents=1 first=[4180:berry_eat:zubat#1>zubat#1:28] rewards={\"components\":0,\"gold\":5}",
	"BERRY zubat#1 golden_pinap_berry result=WIN time=11800 hp0=384 hp1=0 eaten=[4180:zubat#1:golden_pinap_berry:low_hp:28] bevents=1 first=[4180:berry_eat:zubat#1>zubat#1:28] rewards={\"components\":3,\"gold\":0}",
	"BERRY enemy_2 aguav_berry result=WIN time=12900 hp0=353 hp1=0 eaten=[2440:enemy_2:aguav_berry:low_hp:38] bevents=1 first=[2440:berry_eat:enemy_2>enemy_2:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY enemy_2 apicot_berry result=WIN time=12900 hp0=353 hp1=0 eaten=[2440:enemy_2:apicot_berry:low_hp:38] bevents=1 first=[2440:berry_eat:enemy_2>enemy_2:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY enemy_2 aspear_berry result=WIN time=12720 hp0=350 hp1=0 eaten=[2440:enemy_2:aspear_berry:low_hp:38] bevents=1 first=[2440:berry_eat:enemy_2>enemy_2:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY enemy_2 babiri_berry result=WIN time=13960 hp0=342 hp1=0 eaten=[2440:enemy_2:babiri_berry:low_hp:38] bevents=1 first=[2440:berry_eat:enemy_2>enemy_2:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY enemy_2 cheri_berry result=WIN time=12900 hp0=326 hp1=0 eaten=[2440:enemy_2:cheri_berry:low_hp:38] bevents=1 first=[2440:berry_eat:enemy_2>enemy_2:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY enemy_2 chesto_berry result=WIN time=13440 hp0=324 hp1=0 eaten=[2440:enemy_2:chesto_berry:low_hp:38] bevents=1 first=[2440:berry_eat:enemy_2>enemy_2:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY enemy_2 ganlon_berry result=WIN time=13960 hp0=342 hp1=0 eaten=[2440:enemy_2:ganlon_berry:low_hp:38] bevents=1 first=[2440:berry_eat:enemy_2>enemy_2:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY enemy_2 jaboca_berry result=WIN time=12900 hp0=335 hp1=0 eaten=[2440:enemy_2:jaboca_berry:low_hp:38] bevents=8 first=[2440:berry_eat:enemy_2>enemy_2:38 2440:spike_armor:enemy_2>geodude#1:3 3220:spike_armor:enemy_2>pikachu#1:2] rewards={\"components\":0,\"gold\":0}",
	"BERRY enemy_2 lansat_berry result=WIN time=12900 hp0=350 hp1=0 eaten=[2440:enemy_2:lansat_berry:low_hp:38] bevents=1 first=[2440:berry_eat:enemy_2>enemy_2:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY enemy_2 leppa_berry result=WIN time=12900 hp0=350 hp1=0 eaten=[2440:enemy_2:leppa_berry:low_hp:38] bevents=1 first=[2440:berry_eat:enemy_2>enemy_2:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY enemy_2 liechi_berry result=WIN time=12900 hp0=315 hp1=0 eaten=[2440:enemy_2:liechi_berry:low_hp:38] bevents=1 first=[2440:berry_eat:enemy_2>enemy_2:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY enemy_2 lum_berry result=WIN time=13420 hp0=336 hp1=0 eaten=[2440:enemy_2:lum_berry:low_hp:38] bevents=1 first=[2440:berry_eat:enemy_2>enemy_2:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY enemy_2 oran_berry result=WIN time=15200 hp0=329 hp1=0 eaten=[2440:enemy_2:oran_berry:low_hp:38] bevents=1 first=[2440:berry_eat:enemy_2>enemy_2:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY enemy_2 pecha_berry result=WIN time=12900 hp0=353 hp1=0 eaten=[2440:enemy_2:pecha_berry:low_hp:38] bevents=1 first=[2440:berry_eat:enemy_2>enemy_2:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY enemy_2 persim_berry result=WIN time=12900 hp0=353 hp1=0 eaten=[2440:enemy_2:persim_berry:low_hp:38] bevents=1 first=[2440:berry_eat:enemy_2>enemy_2:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY enemy_2 petaya_berry result=WIN time=13720 hp0=317 hp1=0 eaten=[2440:enemy_2:petaya_berry:low_hp:38] bevents=1 first=[2440:berry_eat:enemy_2>enemy_2:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY enemy_2 rawst_berry result=WIN time=14100 hp0=339 hp1=0 eaten=[2440:enemy_2:rawst_berry:low_hp:38] bevents=1 first=[2440:berry_eat:enemy_2>enemy_2:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY enemy_2 rowap_berry result=WIN time=12900 hp0=353 hp1=0 eaten=[2440:enemy_2:rowap_berry:low_hp:38] bevents=1 first=[2440:berry_eat:enemy_2>enemy_2:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY enemy_2 salac_berry result=WIN time=12420 hp0=333 hp1=0 eaten=[2440:enemy_2:salac_berry:low_hp:38] bevents=1 first=[2440:berry_eat:enemy_2>enemy_2:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY enemy_2 sitrus_berry result=WIN time=12900 hp0=353 hp1=0 eaten=[2440:enemy_2:sitrus_berry:low_hp:38] bevents=1 first=[2440:berry_eat:enemy_2>enemy_2:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY enemy_2 golden_razz_berry result=WIN time=12900 hp0=353 hp1=0 eaten=[2440:enemy_2:golden_razz_berry:low_hp:38] bevents=1 first=[2440:berry_eat:enemy_2>enemy_2:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY enemy_2 golden_nanab_berry result=WIN time=12900 hp0=353 hp1=0 eaten=[2440:enemy_2:golden_nanab_berry:low_hp:38] bevents=1 first=[2440:berry_eat:enemy_2>enemy_2:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY enemy_2 golden_pinap_berry result=WIN time=12900 hp0=353 hp1=0 eaten=[2440:enemy_2:golden_pinap_berry:low_hp:38] bevents=1 first=[2440:berry_eat:enemy_2>enemy_2:38] rewards={\"components\":0,\"gold\":0}",
	"BERRY pikachu#1 babiri_berry result=WIN time=11800 hp0=421 hp1=0 eaten=[5300:pikachu#1:babiri_berry:crit_received:50] bevents=1 first=[5300:berry_eat:pikachu#1>pikachu#1:50] rewards={\"components\":0,\"gold\":0}",
	"BERRY pikachu#1 leppa_berry result=WIN time=10520 hp0=439 hp1=0 eaten=[5340:pikachu#1:leppa_berry:cast:50] bevents=1 first=[5340:berry_eat:pikachu#1>pikachu#1:50] rewards={\"components\":0,\"gold\":0}",
	"TRIGGER rawst_berry burn t=240 hp_before=30 eaten=[220:geodude#1:rawst_berry:burn:40] after1(burn=0 poison=0 par=0) after2(burn=0 poison=0 par=0) atk=4 def=14",
	"TRIGGER pecha_berry poison t=240 hp_before=30 eaten=[220:geodude#1:pecha_berry:poison:40] after1(burn=0 poison=0 par=0) after2(burn=0 poison=0 par=0) atk=4 def=4",
	"TRIGGER cheri_berry paralysis t=240 hp_before=30 eaten=[220:geodude#1:cheri_berry:paralysis:40] after1(burn=0 poison=0 par=0) after2(burn=0 poison=0 par=0) atk=14 def=4",
	"TRIGGER oran_berry burn t=240 hp_before=30 eaten=[] after1(burn=3200 poison=0 par=0) after2(burn=3220 poison=0 par=0) atk=4 def=4",
	"TRIGGER leppa t=1100 eaten=[1100:pikachu#1:leppa_berry:cast:4] pp=50/100",
	"TRIGGER babiri seed=1 eaten=[6280:geodude#1:babiri_berry:crit_received:10] protect_until=8280 result=WIN time=10920 hp=70",
	"TRIGGER sitrus max_hp=500 hp=140 eaten=[0:geodude#1:sitrus_berry:test:130]",
	"TRIGGER sitrus later heal 10 -> hp=153",
	"TRIGGER lum t=100 hp=20/70 eaten=[100:geodude#1:lum_berry:test:0] burn=0 poison=0/0 par=0 fat=0 curse=0 wound=0 armor=0 safeguard=5100",
	"TRIGGER lum_wounded hp=20 eaten=[0:geodude#1:lum_berry:test:0] wound=0",
	"TRIGGER golden golden_razz_berry max_hp=300 hp=151 enemy_hp=51/75 rewards={\"components\":0,\"gold\":6} eaten=[0:geodude#1:golden_razz_berry:test:150 0:enemy_2:golden_razz_berry:test:50]",
	"TRIGGER golden golden_nanab_berry max_hp=300 hp=151 enemy_hp=51/75 rewards={\"components\":0,\"gold\":5} eaten=[0:geodude#1:golden_nanab_berry:test:150 0:enemy_2:golden_nanab_berry:test:50]",
	"TRIGGER golden golden_pinap_berry max_hp=300 hp=151 enemy_hp=51/75 rewards={\"components\":3,\"gold\":0} eaten=[0:geodude#1:golden_pinap_berry:test:150 0:enemy_2:golden_pinap_berry:test:50]",
	"TRIGGER double first=true second=false shield=80 eaten=1",
	"RETALIATE jaboca_berry geodude#1 stars=1 def=4 ap=0 events=2 sum=4 first=[5460:spike_armor:geodude#1>enemy_5:2 6640:spike_armor:geodude#1>enemy_5:2] result=WIN time=11800 hp0=371 hp1=0",
	"RETALIATE jaboca_berry zubat#1 stars=1 def=2 ap=0 events=4 sum=4 first=[1060:spike_armor:zubat#1>enemy_0:1 2100:spike_armor:zubat#1>enemy_0:1 3140:spike_armor:zubat#1>enemy_0:1] result=WIN time=11800 hp0=371 hp1=0",
	"RETALIATE rowap_berry geodude#1 stars=1 def=4 ap=0 events=1 sum=7 first=[7820:magic_bounce:geodude#1>enemy_5:7] result=WIN time=11800 hp0=386 hp1=0",
	"RETALIATE rowap_berry zubat#1 stars=1 def=2 ap=0 events=1 sum=6 first=[8340:magic_bounce:zubat#1>enemy_4:6] result=WIN time=11100 hp0=403 hp1=0",
	"RETALIATE direct jaboca def=4 stars=1 expect_power=2 attacker_hp 75->73 wound_until=2000 spe_def=4",
	"RETALIATE direct rowap got_special=0 holder_hp 70->37 src_hp 90->76 expect_back_power=20 src_spe_def=8 phys_dealt=33",
	"OVERLAY items=87 (item_effects 64) line_ops=chain_lightning,splash_attack,reflect_special,retaliate_melee,spike_armor,magic_bounce cat=support/offense/defense",
	"OVERLAY label oran 50='ORAN 50' golden_razz 120='G.RAZZ 120' color=9be37a",
	"OVERLAY labels=ORAN 50@(336, 385.1111) JABOCA 34@(336, 289.6889) lines=1",
	"LAYOUT panel=[P: (340, 532), S: (270, 288)] inside=12/12 overlaps=[] hud_hits=[]",
	"MAIN none round=12 opponent=MgwDGGfCOBzMuFrvYZQky placed=bulbasaur,charmander,nest,pikachu held={} grass=1 lobby_seed=1 gold0=5 result=LOSS time=8720 hp0=0 hp1=590 eaten=[] bevents=0 rewards={\"components\":0,\"gold\":0} components= after={\"held\":{},\"pouch\":[],\"stages\":[2,2,1],\"tree_types\":[\"aspear_berry\",\"oran_berry\",\"babiri_berry\"]} | plain result=LOSS time=8720 hp0=0 plain_gold_after=10 same_outcome=true plain_inventory=magnet,charcoal,heart_scale,twisted_spoon capacity=10 expected_gold_after=10 expected_added= grass_after=1",
	"MAIN oran+sitrus round=12 opponent=MgwDGGfCOBzMuFrvYZQky placed=bulbasaur,charmander,nest,pikachu held={\"bulbasaur\":\"oran_berry\",\"charmander\":\"sitrus_berry\",\"nest\":\"oran_berry\",\"pikachu\":\"sitrus_berry\"} grass=1 lobby_seed=1 gold0=5 result=LOSS time=11300 hp0=99 hp1=493 eaten=[1400:bulbasaur:oran_berry:low_hp:50 4840:charmander:sitrus_berry:low_hp:35 8000:pikachu:sitrus_berry:low_hp:71 8720:nest:oran_berry:low_hp:50] bevents=4 rewards={\"components\":0,\"gold\":0} components= after={\"held\":{},\"pouch\":[],\"stages\":[2,2,1],\"tree_types\":[\"aspear_berry\",\"oran_berry\",\"babiri_berry\"]} | plain result=LOSS time=8720 hp0=0 plain_gold_after=10 same_outcome=true plain_inventory=magnet,charcoal,heart_scale,twisted_spoon capacity=10 expected_gold_after=10 expected_added= grass_after=1",
	"MAIN_OVERLAY oran+sitrus now=1400 labels=ORAN 50",
	"MAIN golden_nanab round=12 opponent=MgwDGGfCOBzMuFrvYZQky placed=bulbasaur,charmander,nest,pikachu held={\"bulbasaur\":\"golden_nanab_berry\",\"charmander\":\"golden_nanab_berry\",\"nest\":\"golden_nanab_berry\",\"pikachu\":\"golden_nanab_berry\"} grass=1 lobby_seed=1 gold0=5 result=LOSS time=12240 hp0=0 hp1=567 eaten=[1400:bulbasaur:golden_nanab_berry:low_hp:50 3800:charmander:golden_nanab_berry:low_hp:44 7300:nest:golden_nanab_berry:low_hp:50 7900:pikachu:golden_nanab_berry:low_hp:60] bevents=4 rewards={\"components\":0,\"gold\":20} components= after={\"held\":{},\"pouch\":[],\"stages\":[2,2,1],\"tree_types\":[\"aspear_berry\",\"oran_berry\",\"babiri_berry\"]} | plain result=LOSS time=8720 hp0=0 plain_gold_after=10 same_outcome=true plain_inventory=magnet,charcoal,heart_scale,twisted_spoon capacity=10 expected_gold_after=30 expected_added= grass_after=1",
	"MAIN golden_pinap+razz round=12 opponent=MgwDGGfCOBzMuFrvYZQky placed=bulbasaur,charmander,nest,pikachu held={\"bulbasaur\":\"golden_pinap_berry\",\"charmander\":\"golden_razz_berry\",\"nest\":\"golden_pinap_berry\",\"pikachu\":\"golden_razz_berry\"} grass=1 lobby_seed=1 gold0=5 result=LOSS time=12240 hp0=0 hp1=567 eaten=[1400:bulbasaur:golden_pinap_berry:low_hp:50 3800:charmander:golden_razz_berry:low_hp:44 7300:nest:golden_pinap_berry:low_hp:50 7900:pikachu:golden_razz_berry:low_hp:60] bevents=4 rewards={\"components\":6,\"gold\":12} components=never_melt_ice,miracle_seed,magnet,never_melt_ice,never_melt_ice,mystic_water after={\"held\":{},\"pouch\":[],\"stages\":[2,2,1],\"tree_types\":[\"aspear_berry\",\"oran_berry\",\"babiri_berry\"]} | plain result=LOSS time=8720 hp0=0 plain_gold_after=10 same_outcome=true plain_inventory=magnet,charcoal,heart_scale,twisted_spoon capacity=10 expected_gold_after=22 expected_added=never_melt_ice,miracle_seed,magnet,never_melt_ice,never_melt_ice,mystic_water grass_after=1",
	"MAIN jaboca+rowap+leppa+lum round=12 opponent=MgwDGGfCOBzMuFrvYZQky placed=bulbasaur,charmander,nest,pikachu held={\"bulbasaur\":\"jaboca_berry\",\"charmander\":\"rowap_berry\",\"nest\":\"leppa_berry\",\"pikachu\":\"lum_berry\"} grass=1 lobby_seed=1 gold0=5 result=LOSS time=12240 hp0=0 hp1=563 eaten=[1400:bulbasaur:jaboca_berry:low_hp:50 3800:charmander:rowap_berry:low_hp:44 7300:nest:leppa_berry:low_hp:50 7900:pikachu:lum_berry:low_hp:50] bevents=6 rewards={\"components\":0,\"gold\":0} components= after={\"held\":{},\"pouch\":[],\"stages\":[2,2,1],\"tree_types\":[\"aspear_berry\",\"oran_berry\",\"babiri_berry\"]} | plain result=LOSS time=8720 hp0=0 plain_gold_after=10 same_outcome=true plain_inventory=magnet,charcoal,heart_scale,twisted_spoon capacity=10 expected_gold_after=10 expected_added= grass_after=1",
]


func check(ok: bool, message: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error("FAIL: " + message)

func _gold(parts: Array) -> void:
	var line: String = ""
	for part in parts:
		line += str(part)
	print(line)
	check(line in GOLDENS, "Golden mismatch: " + line)
	seen[line] = true

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	root.size = Vector2i(1920, 1080)
	root.content_scale_size = Vector2i(1920, 1080)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	await process_frame
	for path in PINS:
		check(FileAccess.get_sha256("res://" + str(path)) == PINS[path], "SHA-256 " + str(path))
	cfg = BerryData.load_config()
	icfg = ItemEffectsData.load_config()
	check(not cfg.is_empty() and BerryData.validate(cfg), "Berry data validated")
	check(not icfg.is_empty(), "Item effects data loaded")
	if not cfg.is_empty() and not icfg.is_empty():
		evo = EvolutionData.load_config()
		syn = SynergyModel.load_config()
		_data()
		_extra_data()
		_model()
		_equivalence()
		_per_berry()
		_triggers()
		_retaliation()
		_overlay()
		_layout()
		await _ui_checks()
		await _main_goldens()
		for line in GOLDENS:
			check(seen.has(line), "Reference line covered: " + str(line))
	EmeraData.active_params = {}
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func _data() -> void:
	var ids: Array = cfg.berries.keys()
	_gold(["DATA berries=", ids.size(), " pool=", cfg.trees.pool.size(), " golden=", ",".join(cfg.trees.golden_types), " seed_offset=", "%.1f" % float(cfg.rng.seed_offset), " capacity=", "%.1f" % float(cfg.pouch_capacity)])
	var missing := 0
	var ops := 0
	for id in ids:
		var b: Dictionary = cfg.berries[id]
		for p in [b.icon] + b.tree_frames:
			if not ResourceLoader.exists(str(p), "Texture2D") or not (load(str(p)) is Texture2D):
				missing += 1
		for op in b.ops:
			ops += 1
			check(str(op.op) in cfg.op_set, "op in set " + id)
			if str(op.op) == "stat":
				check(str(op.stat) in cfg.stat_set, "stat in set " + id)
		for t in b.triggers:
			check(str(t) in cfg.trigger_set, "trigger in set " + id)
		check(str(b.label).contains("{amount}"), "label amount " + id)
		check(not ItemData.has_item(str(id)), "berry not an item " + id)
	for p in cfg.trees.crop_frames:
		if not ResourceLoader.exists(str(p), "Texture2D") or not (load(str(p)) is Texture2D):
			missing += 1
	_gold(["DATA ops=", ops, " missing_textures=", missing])
	check(missing == 0, "textures")
	check(ops == 51, "51 data operations")
	var t := load(str(cfg.berries.oran_berry.tree_frames[0])) as Texture2D
	var tg := load(str(cfg.berries.golden_razz_berry.tree_frames[0])) as Texture2D
	var ic := load(str(cfg.berries.oran_berry.icon)) as Texture2D
	_gold(["DATA sizes oran_tree=", t.get_size(), " golden_razz_tree=", tg.get_size(), " icon=", ic.get_size()])

func _model() -> void:
	for seed in [9301, 9302, 9342, 1]:
		var m := BerryModel.new(seed, cfg)
		_gold(["MODEL seed=", seed, " types=", ",".join(m.tree_types), " stages=", m.stages])
	for g in [0, 1, 2, 3, 5]:
		var m := BerryModel.new(9301, cfg)
		_gold(["MODEL unlock grass=", g, " count=", m.unlocked_count(g), " golden=", m.is_golden(g), " berries=", m.berry_of(0, g), ",", m.berry_of(1, g), ",", m.berry_of(2, g)])
	# growth / pick sequence
	var m := BerryModel.new(9301, cfg)
	var seq := [0, 0, 1, 2, 2, 3, 0]
	var log: Array[String] = []
	for g in seq:
		m.on_stage_start(g)
		var picked: Array[String] = []
		for i in range(3):
			var b := m.pick(i, g)
			if b != "":
				picked.append("%d=%s" % [i, b])
		log.append("g%d:%s:[%s]" % [g, str(m.stages), ",".join(picked)])
	_gold(["MODEL growth ", " ".join(log), " pouch=", ",".join(m.pouch)])
	# feed / swap / unfeed / reconcile / capacity
	var f := BerryModel.new(9301, cfg)
	f.pouch = ["oran_berry", "sitrus_berry", "lum_berry"] as Array[String]
	var r1 := f.feed(0, "pikachu#1")
	var s1 := JSON.stringify(f.snapshot())
	var r2 := f.feed(1, "pikachu#1")
	var s2 := JSON.stringify(f.snapshot())
	var r3 := f.feed(5, "zubat#1")
	var r4 := f.feed(0, "")
	var r5 := f.feed(0, "zubat#1")
	var s3 := JSON.stringify(f.snapshot())
	var r6 := f.unfeed("pikachu#1")
	var r7 := f.unfeed("nobody")
	var s4 := JSON.stringify(f.snapshot())
	check(r1 and r2 and not r3 and not r4 and r5 and r6 and not r7, "Feed swap and unfeed statuses")
	check(f.held == {"zubat#1": "sitrus_berry"} and f.pouch == ["oran_berry", "lum_berry"], "Feed final state")
	_gold(["MODEL feed r=", [r1, r2, r3, r4, r5, r6, r7]])
	_gold(["MODEL feed s1=", s1])
	_gold(["MODEL feed s2=", s2])
	_gold(["MODEL feed s3=", s3])
	_gold(["MODEL feed s4=", s4])
	var c := BerryModel.new(9301, cfg)
	c.pouch = ["a", "b", "c", "d", "e"] as Array[String]
	c.held = {"x#1": "oran_berry", "y#1": "lum_berry", "z#1": "rawst_berry"}
	var dropped := c.reconcile(["y#1"])
	check(dropped == ["z#1"] and c.pouch.size() == 6 and c.held == {"y#1": "lum_berry"}, "Reconcile overflow")
	_gold(["MODEL reconcile dropped=", dropped, " snap=", JSON.stringify(c.snapshot())])
	var p := BerryModel.new(9301, cfg)
	p.stages = [3, 3, 3] as Array[int]
	p.pouch = ["a", "b", "c", "d", "e", "f"] as Array[String]
	_gold(["MODEL full can_pick=", p.can_pick(0, 2), " pick=", "'" + p.pick(0, 2) + "'", " stages=", p.stages])
	check(p.pick(0, 2) == "" and p.stages[0] == 3, "full pouch")
	var u := BerryModel.new(9301, cfg)
	u.stages = [3, 3, 3] as Array[int]
	_gold(["MODEL locked pick tree2 at grass1='", u.pick(2, 1), "' tree1='", u.pick(1, 1), "' stages=", u.stages])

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

func _random_fight(r: RandomNumberGenerator, species: Array[String], items: Array[String]) -> Array:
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
		if not items.is_empty():
			for j in range(r.randi_range(0, 2)):
				var it: String = items[r.randi_range(0, items.size() - 1)]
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
		enemies.append({"species": sp, "x": x, "y": y, "stars": r.randi_range(1, 3)})
	return [players, enemies]

func _equivalence() -> void:
	# A BerryCombatModel with no held berries (or berries held only by absent ids) must match ItemCombatModel exactly.
	var species := _species()
	var all_items: Array[String] = []
	for id in icfg.items:
		all_items.append(str(id))
	all_items.sort()
	for mode in ["plain", "items"]:
		var r := RandomNumberGenerator.new()
		r.seed = 1010 if mode == "plain" else 1011
		var same := 0
		var total := 0
		var digest := 0
		for k in range(200):
			var f := _random_fight(r, species, [] as Array[String] if mode == "plain" else all_items)
			var a := ItemCombatModel.new(1 + k, true)
			a.effects_config = icfg
			_configure(a)
			a.setup(f[0], f[1])
			a.run_until_finished(CombatData.LIMIT)
			var b := BerryCombatModel.new(1 + k, true)
			b.effects_config = icfg
			b.berries_config = cfg
			b.held = {"nobody#9": "oran_berry"}
			_configure(b)
			b.setup(f[0], f[1])
			b.run_until_finished(CombatData.LIMIT)
			total += 1
			if JSON.stringify(a.events) == JSON.stringify(b.events) and JSON.stringify(a.item_events) == JSON.stringify(b.item_events) and a.result == b.result and a.time_ms == b.time_ms and b.eaten.is_empty():
				same += 1
			else:
				print("EQ DIFF ", mode, " k=", k)
			digest = (digest * 31 + a.events.size() + a.time_ms) % 1000000007
		_gold(["EQ mode=", mode, " same=", same, "/", total, " digest=", digest])
		check(same == total, "equivalence " + mode)

const S_PLAYERS := [["zubat", 1, 1, 1], ["pikachu", 3, 1, 2], ["geodude", 5, 1, 1], ["gastly", 2, 2, 1], ["bulbasaur", 4, 2, 1], ["squirtle", 6, 2, 1]]
const S_ENEMIES := [["charmander", 1, 1, 2], ["litwick", 3, 1, 1], ["larvitar", 5, 1, 1], ["horsea", 2, 2, 1], ["abra", 4, 2, 1], ["machop", 6, 2, 1]]

func _scenario(held: Dictionary, seed: int = 1) -> BerryCombatModel:
	var c := BerryCombatModel.new(seed, true)
	c.effects_config = icfg
	c.berries_config = cfg
	c.held = held
	_configure(c)
	var players: Array[UnitData] = []
	for d in S_PLAYERS:
		players.append(UnitData.new("%s#1" % d[0], str(d[0]).capitalize(), "Common", int(d[3]), int(d[1]), int(d[2])))
	var enemies: Array = []
	for d in S_ENEMIES:
		enemies.append({"species": d[0], "x": d[1], "y": d[2], "stars": d[3]})
	c.setup(players, enemies)
	return c

func _run_fight(c: CombatModel) -> void:
	var guard := 0
	while not c.finished and guard < 5000:
		c.step(20)
		guard += 1

func _ev_str(ev: Dictionary) -> String:
	return "%d:%s:%s>%s:%d" % [int(ev.t), str(ev.op), str(ev.src), str(ev.dst), int(ev.amount)]

func _eat_str(c: BerryCombatModel) -> String:
	var out: Array[String] = []
	for e in c.eaten:
		out.append("%d:%s:%s:%s:%d" % [int(e.t), str(e.id), str(e.berry), str(e.reason), int(e.healed)])
	return " ".join(out)

func _bevents(c: BerryCombatModel) -> Array[String]:
	var out: Array[String] = []
	for ev in c.item_events:
		if str(ev.op) in cfg.event_ops:
			out.append(_ev_str(ev))
	return out

func _per_berry() -> void:
	var base := _scenario({})
	_run_fight(base)
	_gold(["BERRY none result=", base.result, " time=", base.time_ms, " hp0=", _hp(base, 0), " hp1=", _hp(base, 1)])
	var ids: Array = cfg.berries.keys()
	for holder in ["geodude#1", "zubat#1", "enemy_2", "pikachu#1"]:
		for id in ids:
			if holder == "pikachu#1" and id not in ["leppa_berry", "babiri_berry"]:
				continue
			var c := _scenario({holder: id})
			_run_fight(c)
			var bev := _bevents(c)
			_gold(["BERRY ", holder, " ", id, " result=", c.result, " time=", c.time_ms, " hp0=", _hp(c, 0), " hp1=", _hp(c, 1), " eaten=[", _eat_str(c), "] bevents=", bev.size(), " first=[", " ".join(bev.slice(0, 3)), "] rewards=", JSON.stringify(c.rewards)])

func _setup_one(held_id: String, berry: String) -> BerryCombatModel:
	return _scenario({held_id: berry})

func _triggers() -> void:
	# direct status triggers: apply the status at t=200 then step one tick
	var cases := [["rawst_berry", "burn"], ["pecha_berry", "poison"], ["cheri_berry", "paralysis"], ["oran_berry", "burn"]]
	for cs in cases:
		var c := _setup_one("geodude#1", str(cs[0]))
		for i in range(10):
			c.step(20)
		var e := c._entity_by_id("geodude#1")
		e.hp = 30
		var hp0 := e.hp
		match str(cs[1]):
			"burn":
				e.burn_until = c.time_ms + 3000
				e.burn_next = c.time_ms + 1000
				e.burn_source = "enemy_0"
			"poison":
				e.poison_until = c.time_ms + 3000
				e.poison_next = c.time_ms + 1000
				e.poison_stacks = 1
				e.poison_source = "enemy_0"
			"paralysis":
				e.paralysis = 2000
		c.step(20)
		var after1 := "burn=%d poison=%d par=%d" % [e.burn_until, e.poison_until, e.paralysis]
		# reapply -> immunity clears it at the next tick
		e.burn_until = c.time_ms + 3000 if str(cs[1]) == "burn" else e.burn_until
		e.poison_until = c.time_ms + 3000 if str(cs[1]) == "poison" else e.poison_until
		e.paralysis = 2000 if str(cs[1]) == "paralysis" else e.paralysis
		c.step(20)
		var after2 := "burn=%d poison=%d par=%d" % [e.burn_until, e.poison_until, e.paralysis]
		if str(cs[0]) != "oran_berry":
			check(c.eaten.size() == 1 and str(c.eaten[0].reason) == str(cs[1]), "Status trigger")
			check(e.burn_until == 0 and e.poison_until == 0 and e.paralysis == 0, "Immunity on reapplication")
		_gold(["TRIGGER ", cs[0], " ", cs[1], " t=", c.time_ms, " hp_before=", hp0, " eaten=[", _eat_str(c), "] after1(", after1, ") after2(", after2, ") atk=", e.atk, " def=", e.def])
	# Leppa: cast trigger
	var l := _setup_one("pikachu#1", "leppa_berry")
	var le := l._entity_by_id("pikachu#1")
	le.pp = le.max_pp - 1
	var guard := 0
	while l.eaten.is_empty() and guard < 400:
		l.step(20)
		guard += 1
	_gold(["TRIGGER leppa t=", l.time_ms, " eaten=[", _eat_str(l), "] pp=", le.pp, "/", le.max_pp])
	# Babiri: first crit received (natural fight, search seeds)
	for seed in range(1, 21):
		var b := BerryCombatModel.new(seed, true)
		b.effects_config = icfg
		b.berries_config = cfg
		b.held = {"geodude#1": "babiri_berry"}
		_configure(b)
		var players: Array[UnitData] = []
		for d in S_PLAYERS:
			players.append(UnitData.new("%s#1" % d[0], str(d[0]).capitalize(), "Common", int(d[3]), int(d[1]), int(d[2])))
		var enemies: Array = []
		for d in S_ENEMIES:
			enemies.append({"species": d[0], "x": d[1], "y": d[2], "stars": d[3]})
		b.setup(players, enemies)
		_run_fight(b)
		if not b.eaten.is_empty() and str(b.eaten[0].reason) == "crit_received":
			var be := b._entity_by_id("geodude#1")
			_gold(["TRIGGER babiri seed=", seed, " eaten=[", _eat_str(b), "] protect_until=", b.fx["geodude#1"].protect_until, " result=", b.result, " time=", b.time_ms, " hp=", be.hp])
			break
	# Sitrus: heal buff applies to its own heal
	var s := _setup_one("geodude#1", "sitrus_berry")
	var se := s._entity_by_id("geodude#1")
	se.max_hp = 500
	se.hp = 10
	s.eat(se, "test")
	_gold(["TRIGGER sitrus max_hp=", se.max_hp, " hp=", se.hp, " eaten=[", _eat_str(s), "]"])
	check(se.hp == 140, "sitrus 130")
	s._heal_synergy(se, 10)
	_gold(["TRIGGER sitrus later heal 10 -> hp=", se.hp])
	check(se.hp == 153, "sitrus buff persists")
	# Lum: cures and safeguard
	var m := _setup_one("geodude#1", "lum_berry")
	for i in range(5):
		m.step(20)
	var me := m._entity_by_id("geodude#1")
	me.burn_until = 9000
	me.burn_next = 1000
	me.poison_until = 9000
	me.poison_next = 1000
	me.poison_stacks = 2
	me.paralysis = 900
	me.fatigue = 900
	me.curse_death_at = 9000
	m.fx["geodude#1"].wound_until = 9000
	m.fx["geodude#1"].armor_until = 9000
	me.hp = 20
	m.eat(me, "test")
	check(me.safeguard_until == m.time_ms + 5000, "Lum safeguard")
	_gold(["TRIGGER lum t=", m.time_ms, " hp=", me.hp, "/", me.max_hp, " eaten=[", _eat_str(m), "] burn=", me.burn_until, " poison=", me.poison_until, "/", me.poison_stacks, " par=", me.paralysis, " fat=", me.fatigue, " curse=", me.curse_death_at, " wound=", m.fx["geodude#1"].wound_until, " armor=", m.fx["geodude#1"].armor_until, " safeguard=", me.safeguard_until])
	# Wound blocks berry heal (Lum heals before it cures)
	var w := _setup_one("geodude#1", "lum_berry")
	var we := w._entity_by_id("geodude#1")
	w.fx["geodude#1"].wound_until = 5000
	we.hp = 20
	w.eat(we, "test")
	_gold(["TRIGGER lum_wounded hp=", we.hp, " eaten=[", _eat_str(w), "] wound=", w.fx["geodude#1"].wound_until])
	# goldens: team 0 rewards vs enemy
	for g in cfg.trees.golden_types:
		var gc := _scenario({"geodude#1": g, "enemy_2": g})
		var ge := gc._entity_by_id("geodude#1")
		var ee := gc._entity_by_id("enemy_2")
		ge.max_hp = 300
		ge.hp = 1
		ee.hp = 1
		gc.eat(ge, "test")
		var player_reward: Dictionary = gc.rewards.duplicate()
		gc.eat(ee, "test")
		check(gc.rewards == player_reward, "Enemy golden berry gives no reward")
		_gold(["TRIGGER golden ", g, " max_hp=", ge.max_hp, " hp=", ge.hp, " enemy_hp=", ee.hp, "/", ee.max_hp, " rewards=", JSON.stringify(gc.rewards), " eaten=[", _eat_str(gc), "]"])
	# double eat is refused
	var d := _setup_one("geodude#1", "oran_berry")
	var de := d._entity_by_id("geodude#1")
	var first: bool = d.eat(de, "test")
	var second: bool = d.eat(de, "test")
	check(first and not second and d.eaten.size() == 1, "Eat once")
	_gold(["TRIGGER double first=", first, " second=", second, " shield=", de.shield, " eaten=", d.eaten.size()])

func _retaliation() -> void:
	# Jaboca: eaten at t=0 on geodude (front row); count retaliation events in the natural fight
	for berry in ["jaboca_berry", "rowap_berry"]:
		for holder in ["geodude#1", "zubat#1"]:
			var c := _setup_one(holder, berry)
			var e := c._entity_by_id(holder)
			c.eat(e, "test")
			_run_fight(c)
			var n := 0
			var sum := 0
			var first: Array[String] = []
			for ev in c.item_events:
				if str(ev.op) == "spike_armor" or str(ev.op) == "magic_bounce":
					n += 1
					sum += int(ev.amount)
					if first.size() < 3:
						first.append(_ev_str(ev))
			_gold(["RETALIATE ", berry, " ", holder, " stars=", e.stars, " def=", e.def, " ap=", e.ap, " events=", n, " sum=", sum, " first=[", " ".join(first), "] result=", c.result, " time=", c.time_ms, " hp0=", _hp(c, 0), " hp1=", _hp(c, 1)])
	# direct formulas
	var j := _setup_one("geodude#1", "jaboca_berry")
	var je := j._entity_by_id("geodude#1")
	var at := j._entity_by_id("enemy_2")
	j.eat(je, "test")
	at.x = je.x
	at.y = je.y + 1
	var hp_before := at.hp
	j._after_attack(at, je, 10, false, false, 10, 0)
	_gold(["RETALIATE direct jaboca def=", je.def, " stars=", je.stars, " expect_power=", roundi(je.def * 0.6), " attacker_hp ", hp_before, "->", at.hp, " wound_until=", j.fx["enemy_2"].wound_until, " spe_def=", at.spe_def])
	var rb := _setup_one("geodude#1", "rowap_berry")
	var re := rb._entity_by_id("geodude#1")
	var src := rb._entity_by_id("enemy_4")
	rb.eat(re, "test")
	var h0 := re.hp
	var s0 := src.hp
	var got := rb._synergy_damage(src, re, 40, true, false)
	var phys := rb._synergy_damage(src, re, 40, false, false)
	_gold(["RETALIATE direct rowap got_special=", got, " holder_hp ", h0, "->", re.hp, " src_hp ", s0, "->", src.hp, " expect_back_power=", roundi(0.5 * 40), " src_spe_def=", src.spe_def, " phys_dealt=", phys])
	check(got == 0, "bounce blocks special")

func _overlay() -> void:
	var original: Dictionary = icfg.duplicate(true)
	var o: Dictionary = BerryData.overlay_config(icfg, cfg)
	_gold(["OVERLAY items=", o.items.size(), " (item_effects ", icfg.items.size(), ") line_ops=", ",".join(o.overlay.line_ops), " cat=", o.op_category.berry_eat, "/", o.op_category.spike_armor, "/", o.op_category.magic_bounce])
	_gold(["OVERLAY label oran 50='", ItemEffectsData.label_text(o, "oran_berry", 50), "' golden_razz 120='", ItemEffectsData.label_text(o, "golden_razz_berry", 120), "' color=", ItemEffectsData.category_color(o, "berry_eat").to_html(false)])
	check(JSON.stringify(icfg) == JSON.stringify(original), "overlay merge does not mutate")
	var ev := [{"t": 100, "item": "oran_berry", "op": "berry_eat", "src": "a", "dst": "a", "amount": 50, "x": 3, "y": 1, "sx": 3, "sy": 1},
		{"t": 120, "item": "jaboca_berry", "op": "spike_armor", "src": "a", "dst": "b", "amount": 34, "x": 3, "y": 2, "sx": 3, "sy": 1}]
	var labels := ItemProcOverlay.label_entries(ev, 200, o)
	var lines := ItemProcOverlay.line_entries(ev, 200, o)
	var lt: Array[String] = []
	for l in labels:
		lt.append("%s@%s" % [l.text, l.pos])
	_gold(["OVERLAY labels=", " ".join(lt), " lines=", lines.size()])

# ---------------------------------------------------------------- layout
const PANEL = BerryLayout.PANEL
func _layout() -> void:
	var rects: Dictionary = {"TITLE": BerryLayout.TITLE, "POUCH_LABEL": BerryLayout.POUCH_LABEL, "HINT": BerryLayout.HINT}
	for i in range(3):
		var slot: Rect2 = BerryLayout.tree_rect(i)
		check(slot == Rect2(12 + 86 * i, 38, 78, 140), "Tree slot")
		check(BerryLayout.status_rect(i) == Rect2(slot.position + Vector2(0, 94), Vector2(78, 20)), "Status rect")
		check(BerryLayout.preview_rect(i) == Rect2(slot.position + Vector2(27, 114), Vector2(24, 24)), "Preview rect")
		for k in range(3):
			check(BerryLayout.pip_center(i, k) == slot.position + Vector2(23 + 16 * k, 85), "Pip centre")
		rects["TREE_%d" % i] = slot
	for j in range(6):
		rects["POUCH_%d" % j] = BerryLayout.pouch_rect(j)
		check(BerryLayout.pouch_rect(j) == Rect2(12 + 42 * j, 206, 36, 36), "Pouch slot")
	var inside := 0
	var overlaps: Array[String] = []
	var keys: Array = rects.keys()
	for k in keys:
		if Rect2(Vector2.ZERO, PANEL.size).encloses(rects[k]):
			inside += 1
	for a in range(keys.size()):
		for b in range(a + 1, keys.size()):
			if (rects[keys[a]] as Rect2).intersects(rects[keys[b]]):
				overlaps.append("%s/%s" % [keys[a], keys[b]])
	var hud: Dictionary = {"SYNERGIES": HudLayout.SYNERGIES, "ITEM_DOCK": HudLayout.ITEM_DOCK, "B7_BADGE": AdditionalPicksLayout.BADGE, "DEV": HudLayout.DEV,
		"LIFE": HudLayout.LIFE, "GOLD": HudLayout.GOLD, "SHOP": HudLayout.SHOP, "STAGE": HudLayout.STAGE,
		"TIMELINE": TimerLayout.TIMELINE, "OVERLAY": ItemEffectsLayout.OVERLAY, "WEATHER_BADGE": WeatherLayout.BADGE, "ORB": HudLayout.ORB,
		"ATLAS": HudLayout.ATLAS, "B7_PANEL": AdditionalPicksLayout.PANEL, "CAROUSEL": CarouselLayout.PANEL, "GAME_OVER": GameOverView.PANEL,
		"BOARD_CELL_0_0": Rect2(634.5, 770.5, 75, 75)}
	var hits: Array[String] = []
	for k in hud:
		if PANEL.intersects(hud[k]):
			hits.append(k)
	_gold(["LAYOUT panel=", PANEL, " inside=", inside, "/", keys.size(), " overlaps=", overlaps, " hud_hits=", hits])
	check(inside == keys.size() and overlaps.is_empty() and hits.is_empty(), "layout")
	check(PANEL == Rect2(340, 532, 270, 288), "Exact panel")
	check(BerryLayout.TITLE == Rect2(12, 6, 246, 26), "Exact title")
	check(BerryLayout.POUCH_LABEL == Rect2(12, 184, 246, 18), "Exact pouch label")
	check(BerryLayout.HINT == Rect2(12, 248, 246, 32), "Exact hint")
	check(BerryLayout.tree_sprite_rect(0, Vector2(23, 35)) == Rect2(28, 44, 46, 70), "Normal tree art")
	check(BerryLayout.tree_sprite_rect(0, Vector2(22, 32)) == Rect2(29, 50, 44, 64), "Golden tree art")
	check(BerryLayout.badge_rect(Vector2(634.5, 770.5)) == Rect2(636.5, 772.5, 20, 20), "Badge rect")
	check(BerryLayout.to_global(BerryLayout.TITLE) == Rect2(352, 538, 246, 26), "Global rect")
	for k in hud:
		check(not PANEL.intersects(hud[k]), "Panel avoids " + str(k))
	check(not PANEL.intersects(WeatherLayout.OVERLAY) and not PANEL.intersects(PveLayout.PANEL), "Panel avoids weather and PvE")

func _extra_data() -> void:
	check(cfg.berries.size() == 23 and cfg.trees.pool.size() == 20, "Berry counts")
	check(int(cfg.version) == 1 and int(cfg.rng.seed_offset) == 9300 and int(cfg.pouch_capacity) == 6, "Version, RNG and capacity")
	check(int(cfg.trees.count) == 3 and int(cfg.trees.start_stage) == 1 and int(cfg.trees.ripe_stage) == 3 and int(cfg.trees.max_stage) == 3 and int(cfg.trees.golden_min_grass_count) == 3 and int(cfg.trees.frame_ms) == 500, "Tree numeric settings")
	check(is_equal_approx(float(cfg.rules.low_hp_ratio), 0.5) and bool(cfg.rules.crit_received_requires_alive), "Combat rules")
	var unlocks: Array[int] = []
	for n in cfg.trees.unlock_grass_counts:
		unlocks.append(int(n))
	check(unlocks == [0, 1, 2], "Unlock thresholds")
	check(cfg.trees.golden_types == ["golden_razz_berry", "golden_nanab_berry", "golden_pinap_berry"], "Golden types")
	check(cfg.trigger_set.size() == 6 and cfg.op_set.size() == 12 and cfg.stat_set.size() == 7 and cfg.status_set.size() == 7, "Closed set sizes")
	check(cfg.not_ported.size() == 6, "Documented substitutes")
	for note in cfg.not_ported:
		check(note is String and not str(note).is_empty(), "Documented substitute text")
	check(BerryData.name_of(cfg, "aspear_berry") == "Aspear Berry", "Berry name")
	check(BerryData.entry(cfg, "unknown").is_empty() and BerryData.name_of(cfg, "unknown") == "" and BerryData.icon_path(cfg, "unknown") == "", "Unknown berry")
	for id in cfg.berries:
		var b: Dictionary = BerryData.entry(cfg, id)
		check(BerryData.icon_path(cfg, id) == b.icon, "Icon path " + str(id))
		check(BerryData.name_of(cfg, id) == b.name, "Name " + str(id))
		for stage in range(4):
			for frame in range(2):
				var expected: String = str(cfg.trees.crop_frames[frame]) if stage == 0 else str(b.tree_frames[2 * (stage - 1) + frame])
				check(BerryData.tree_frame_path(cfg, id, stage, frame) == expected, "Frame %s %d/%d" % [id, stage, frame])
		for op in b.ops:
			if str(op.op) == "cure":
				for status in op.statuses:
					check(status in cfg.status_set, "Cure status " + str(status))
			if str(op.op) == "immunity":
				check(op.status in cfg.status_set, "Immunity status")
	for n in range(10):
		var bad: Dictionary = cfg.duplicate(true)
		match n:
			0: bad.berries.oran_berry.ops[0].op = "unknown"
			1: bad.berries.oran_berry.triggers.append("unknown")
			2: bad.berries.oran_berry.tree_frames.pop_back()
			3: bad.trees.count = 2
			4: bad.trees.pool[0] = "unknown"
			5: bad.berries.oran_berry.label = "ORAN"
			6: bad.pouch_capacity = 0
			7: bad.trees.unlock_grass_counts.pop_back()
			8: bad.berries.lum_berry.ops[1].statuses.append("unknown")
			9: bad.berries.oran_berry.icon = "res://missing.png"
		check(not BerryData.validate(bad), "Reject invalid data %d" % n)

func _make_main(berry_mode: int, item_mode: int = ItemEffectsData.MODE_ON):
	var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.berries_mode = berry_mode
	main.item_effects_mode = item_mode
	main.carousel_mode = CarouselModel.MODE_OFF
	main.pve_mode = PveModel.MODE_OFF
	main.additional_picks_mode = AdditionalPicksModel.MODE_OFF
	main.area_selection_enabled = false
	root.add_child(main)
	main.set_process(false)
	return main

func _place_reference(main) -> Array[String]:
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

func _advance_main(main) -> void:
	var guard: int = 0
	while not main.combat.finished and guard < 5000:
		main.advance_fight(20)
		guard += 1
	check(main.combat.finished, "Main fight finished")

func _ui_checks() -> void:
	for modes in [[BerryData.MODE_AUTO, ItemEffectsData.MODE_ON], [BerryData.MODE_ON, ItemEffectsData.MODE_OFF]]:
		var gated = _make_main(int(modes[0]), int(modes[1]))
		await process_frame
		check(not gated.berries_on and gated.berries == null, "Berry gate off")
		check(not gated.has_node("BerryPanel") and not gated.has_node("BerryBadgeLayer"), "No berry nodes when disabled")
		gated.start_fight()
		check(not (gated.combat is BerryCombatModel), "No BerryCombatModel when disabled")
		gated.queue_free()
		await process_frame
	var main = _make_main(BerryData.MODE_ON)
	await process_frame
	check(main.berries_on and main.berry_panel != null and main.berry_badges != null, "Explicit berry gate on")
	if not main.berries_on:
		main.queue_free()
		await process_frame
		return
	var panel: BerryPanel = main.berry_panel
	var badge: BerryBadgeLayer = main.berry_badges
	check(panel.visible and badge.visible, "Pick phase views visible")
	check(panel.get_global_rect() == BerryLayout.PANEL and panel.z_index == 4 and badge.z_index == 3, "Panel and badge geometry")
	check(main.berries.tree_types == ["aspear_berry", "oran_berry", "babiri_berry"], "Default tree draws")
	check(panel.title_label.text == "Berry Trees" and panel.pouch_label.text == "Pouch 0/6" and panel.hint_label.text == BerryLayout.HINT_IDLE, "Initial labels")
	check(panel.get_child(panel.get_child_count() - 1) == panel.art and panel.art.mouse_filter == Control.MOUSE_FILTER_IGNORE, "Art last and mouse transparent")
	check(panel.tree_buttons.size() == 3 and panel.pouch_buttons.size() == 6 and panel.pouch_icons.size() == 6, "Node counts")
	check(main.board.place_unit("bulbasaur", 1, 1), "Place grass unit")
	check(main.berry_grass_count() == 1, "Grass count")
	main.berries.stages.assign([3, 3, 3])
	main._berries_refresh()
	check(panel.tree_buttons[2].disabled and panel.status_labels[2].text == "LOCKED", "Third tree locked")
	panel.tree_buttons[2].pressed.emit()
	check(main.berries.pouch.is_empty() and main.berries.stages[2] == 3, "Locked press ignored")
	check(not panel.tree_buttons[0].disabled and panel.status_labels[0].text == "RIPE", "Ripe tree can pick")
	panel.tree_buttons[0].pressed.emit()
	check(main.berries.pouch == ["aspear_berry"] and main.berries.stages[0] == 0 and panel.status_labels[0].text == "PICKED", "Tree press picks and resets stage")
	check(panel.pouch_label.text == "Pouch 1/6" and panel.pouch_icons[0].texture != null, "Pouch displayed")
	check(main.berry_select(0) and main.board.item_targeting and panel.hint_label.text == "Give Aspear Berry: click a unit.", "Pouch selection targets unit")
	var box: StyleBoxFlat = panel.pouch_buttons[0].get_theme_stylebox("normal") as StyleBoxFlat
	check(box != null and box.border_color == HudStyle.GOLD, "Selected pouch gold border")
	main.inventory.select(0)
	check(main.berry_selected == -1 and main.board.item_targeting and panel.hint_label.text == BerryLayout.HINT_IDLE, "Item selection clears berry selection")
	panel.pouch_buttons[0].pressed.emit()
	check(main.inventory.selected_index == -1 and main.berry_selected == 0, "Berry selection clears item selection")
	main.board.unit_clicked.emit("pikachu")
	check(main.berries.held.get("pikachu") == "aspear_berry" and main.berries.pouch.is_empty() and main.berry_selected == -1 and not main.board.item_targeting, "Board signal feeds berry")
	var entries: Array = badge.badge_entries()
	check(entries.size() == 1, "One badge")
	if entries.size() == 1:
		var node: UnitView = main.board.unit_nodes["pikachu"]
		check(entries[0].unit == "pikachu" and entries[0].berry == "aspear_berry" and entries[0].rect == BerryLayout.badge_rect(node.global_position), "Badge data and geometry")
	await process_frame
	panel.tree_buttons[1].pressed.emit()
	check(main.berry_select(0), "Select second berry")
	main.board.unit_clicked.emit("pikachu")
	check(main.berries.held.get("pikachu") == "oran_berry" and main.berries.pouch == ["aspear_berry"], "Second berry swaps into original slot")
	check(main.board.model.sell("pikachu"), "Sell held berry unit")
	check(not main.berries.held.has("pikachu") and main.berries.pouch == ["aspear_berry", "oran_berry"], "Sale returns held berry")
	check(badge.badge_entries().is_empty(), "Sale removes badge")
	main.berry_select(0)
	main.board.item_targeting_cancelled.emit()
	check(main.berry_selected == -1 and not main.board.item_targeting and panel.hint_label.text == BerryLayout.HINT_IDLE, "Cancel signal")
	check(main.berry_select(0) and main.berry_select(0) and main.berry_selected == -1, "Same slot toggles")
	main.berries.stages.assign([1, 1, 1])
	main._berries_refresh()
	main.start_fight()
	check(main.combat is BerryCombatModel and not panel.visible and not badge.visible, "Fight hides berry controls")
	check(not main.berry_pick(0) and not main.berry_select(0) and not main.berry_feed("bulbasaur"), "Fight blocks berry interactions")
	main.end_fight()
	check(main.berries.stages == [1, 1, 1] and not bool(main.last_berry_report.grew), "Aborted fight does not grow")
	check(panel.visible and badge.visible, "Return restores panel")
	main.start_fight()
	_advance_main(main)
	check(not panel.visible and not badge.visible, "Result hides panel")
	main.end_fight()
	check(main.berries.stages == [2, 2, 1] and bool(main.last_berry_report.grew), "Completed fight grows unlocked trees")
	check(panel.visible and badge.visible, "Next PICK shows views")
	main._show_game_over(main.economy.round_number)
	check(not panel.visible and not badge.visible and main.berry_selected == -1, "Game over hides berry views")
	check(not main.berry_pick(0) and not main.berry_select(0) and not main.berry_feed("bulbasaur"), "Game over blocks interaction")
	main.queue_free()
	await process_frame

	# A full item dock still spends every Golden Pinap RNG draw.
	var overflow_main = _make_main(BerryData.MODE_ON)
	await process_frame
	check(overflow_main.berries_on, "Overflow setup enabled")
	if overflow_main.berries_on:
		check(overflow_main.board.place_unit("bulbasaur", 1, 1), "Place Pinap holder")
		overflow_main.berries.pouch.append("golden_pinap_berry")
		check(overflow_main.berry_select(0) and overflow_main.berry_feed("bulbasaur"), "Feed Pinap")
		while overflow_main.inventory.items.size() < overflow_main.inventory.capacity:
			overflow_main.inventory.give_back("magnet")
		var dock_before: Array = overflow_main.inventory.items.duplicate()
		var rng_copy: RandomNumberGenerator = RandomNumberGenerator.new()
		rng_copy.seed = overflow_main.berries.rng.seed
		rng_copy.state = overflow_main.berries.rng.state
		for i in range(3):
			ItemData.roll_component(rng_copy)
		overflow_main.start_fight()
		var bc: BerryCombatModel = overflow_main.combat as BerryCombatModel
		check(bc != null and bc.eat(bc._entity_by_id("bulbasaur"), "test"), "Direct Pinap eat")
		overflow_main.end_fight()
		check(overflow_main.inventory.items == dock_before, "Full dock discards only new payout")
		check(overflow_main.berries.rng.state == rng_copy.state, "Full dock still draws three components")
		check(overflow_main.last_berry_report.components.is_empty() and not overflow_main.berries.held.has("bulbasaur"), "Full dock report and consumption")
	overflow_main.queue_free()
	await process_frame

const ROUND = 12

func _main_goldens() -> void:
	var setups: Array = [
		["none", {}, ROUND],
		["oran+sitrus", {0: "oran_berry", 1: "sitrus_berry", 2: "oran_berry", 3: "sitrus_berry"}, ROUND],
		["golden_nanab", {0: "golden_nanab_berry", 1: "golden_nanab_berry", 2: "golden_nanab_berry", 3: "golden_nanab_berry"}, ROUND],
		["golden_pinap+razz", {0: "golden_pinap_berry", 1: "golden_razz_berry", 2: "golden_pinap_berry", 3: "golden_razz_berry"}, ROUND],
		["jaboca+rowap+leppa+lum", {0: "jaboca_berry", 1: "rowap_berry", 2: "leppa_berry", 3: "lum_berry"}, ROUND]]
	for setup in setups:
		# Run real Main with the gate off for the plain portion.
		var plain = _make_main(BerryData.MODE_OFF)
		await process_frame
		var plain_placed: Array[String] = _place_reference(plain)
		check(plain_placed == ["bulbasaur", "charmander", "nest", "pikachu"], "Reference plain placement")
		for r in range(2, int(setup[2]) + 1):
			plain.lobby.advance_stage(r)
		plain.economy.round_number = int(setup[2])
		plain.start_fight()
		check(plain.combat is ItemCombatModel and not (plain.combat is BerryCombatModel), "OFF builds B9 model")
		_advance_main(plain)
		var plain_result: String = str(plain.combat.result)
		var plain_time: int = int(plain.combat.time_ms)
		var plain_hp0: int = _hp(plain.combat, 0)
		plain.end_fight()
		var plain_gold_after: int = int(plain.board.model.gold)
		var plain_inv: Array = plain.inventory.items.duplicate()
		var cap: int = int(plain.inventory.capacity)
		plain.queue_free()
		await process_frame

		var main = _make_main(BerryData.MODE_ON)
		await process_frame
		var placed: Array[String] = _place_reference(main)
		check(placed == plain_placed and placed.size() == 4, "Same reference placement")
		if placed.size() != 4 or not main.berries_on:
			main.queue_free()
			await process_frame
			return
		var held: Dictionary = {}
		var gifts: Dictionary = setup[1]
		var keys: Array = gifts.keys()
		keys.sort()
		for idx in keys:
			var id: String = placed[int(idx)]
			var berry: String = str(gifts[idx])
			held[id] = berry
			main.berries.pouch.append(berry)
			check(main.berry_select(0) and main.berry_feed(id), "Feed reference berry " + id)
		var grass: int = main.berry_grass_count()
		var lobby_seed: int = int(main.lobby.rng.seed)
		var gold0: int = int(main.board.model.gold)
		for r in range(2, int(setup[2]) + 1):
			main.lobby.advance_stage(r)
		main.economy.round_number = int(setup[2])
		# Copy RNG state to verify every payout draw independently of the real Main.
		var payout_rng: RandomNumberGenerator = RandomNumberGenerator.new()
		payout_rng.seed = main.berries.rng.seed
		payout_rng.state = main.berries.rng.state
		main.start_fight()
		check(main.combat is BerryCombatModel and main.combat.held == held, "Main has reference held map")
		check(not main.berry_panel.visible and not main.berry_badges.visible, "Fight hides views")
		if not (main.combat is BerryCombatModel):
			main.queue_free()
			await process_frame
			return
		var c: BerryCombatModel = main.combat
		_advance_main(main)
		check(main.berries.held == held, "Combat never mutates board-held berries")
		var comps: Array[String] = []
		for n in range(int(c.rewards.components)):
			comps.append(ItemData.roll_component(payout_rng))
		var added: Array[String] = []
		var expected_inventory: Array = plain_inv.duplicate()
		for id in comps:
			if expected_inventory.size() < cap:
				added.append(id)
				expected_inventory.append(id)
		var expected_eaten: Array[String] = []
		var expected_held: Dictionary = held.duplicate()
		for e in c.eaten:
			if expected_held.get(str(e.id)) == e.berry:
				expected_eaten.append(str(e.id) + ":" + str(e.berry))
				expected_held.erase(str(e.id))
		var before_end_labels: Array[String] = []
		if str(setup[0]) == "oran+sitrus":
			for l in ItemProcOverlay.label_entries(main.item_proc_events(), 1400, main.item_proc_overlay.effects):
				before_end_labels.append(str(l.text))
		var opponent: String = str(main.current_opponent.get("opponent_id", ""))
		var bevents: Array[String] = _bevents(c)
		var result: String = c.result
		var ms: int = c.time_ms
		var hp0: int = _hp(c, 0)
		var hp1: int = _hp(c, 1)
		var eaten: String = _eat_str(c)
		var reward_gold: int = int(c.rewards.gold)
		var rewards: Dictionary = c.rewards.duplicate()
		main.end_fight()
		var grass_after: int = main.berry_grass_count()
		var report: Dictionary = main.last_berry_report
		check(main.board.model.gold == plain_gold_after + reward_gold, "Actual gold payout")
		check(main.inventory.items == expected_inventory, "Actual component payout and order")
		check(main.berries.rng.state == payout_rng.state, "Exact payout RNG state")
		check(report.eaten == expected_eaten and int(report.gold) == reward_gold and report.components == added and bool(report.grew), "Actual last berry report")
		check(main.berries.held == expected_held and main.berries.pouch.is_empty() and main.berries.stages == [2, 2, 1], "Actual held state and growth")
		check(main.berry_panel.visible and main.berry_badges.visible, "Views return")
		_gold(["MAIN ", setup[0], " round=", setup[2], " opponent=", opponent, " placed=", ",".join(placed), " held=", JSON.stringify(held), " grass=", grass, " lobby_seed=", lobby_seed, " gold0=", gold0,
			" result=", result, " time=", ms, " hp0=", hp0, " hp1=", hp1, " eaten=[", eaten, "] bevents=", bevents.size(),
			" rewards=", JSON.stringify(rewards), " components=", ",".join(comps), " after=", JSON.stringify(main.berries.snapshot()),
			" | plain result=", plain_result, " time=", plain_time, " hp0=", plain_hp0, " plain_gold_after=", plain_gold_after,
			" same_outcome=", plain_result == result, " plain_inventory=", ",".join(plain_inv), " capacity=", cap,
			" expected_gold_after=", int(main.board.model.gold), " expected_added=", ",".join(report.components), " grass_after=", grass_after])
		if str(setup[0]) == "oran+sitrus":
			_gold(["MAIN_OVERLAY oran+sitrus now=1400 labels=", ",".join(before_end_labels)])
		if str(setup[0]) == "none":
			check(result == plain_result and ms == plain_time and hp0 == plain_hp0, "No-berry Main equivalence")
		main.queue_free()
		await process_frame
