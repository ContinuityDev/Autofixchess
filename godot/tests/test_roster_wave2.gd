extends SceneTree
# Wave 2: immutable baseline pins, both roster waves, real Main integration.
# Reference golden strings explicitly format numeric components for Godot 4.3/4.7.
var passed: int = 0
var failed: int = 0
var cfg: Dictionary
var golden_index: int = 0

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
	"data/BOTS_CREDITS.md": "0c2f08978eb613f866f9e3fc85080664a65f324c98308b226323c5dd5faf9187",
	"data/ability_gaps.md": "5a78d62360b199c9194cd2d2b4235f220f946e42ad206cae3ead7250c44bffc7",
	"scripts/berry_badge_layer.gd": "ff37dcdcabbb2334ff3932fb427c7051db967360b430e69f211db24d2604e513",
	"scripts/berry_combat_model.gd": "b7f48cc0630e0718ede02fd03b2619e1201811bfd724d3a2c33b50986c34f699",
	"scripts/berry_data.gd": "a11c656dcac4e4ead0e1ade681761f0204a90f94182dacaa4da709245d1100bd",
	"scripts/berry_layout.gd": "150f256aa0551ced49b291cf8c70e4eebbee5676e068a65768b0ad0a43008cfd",
	"scripts/berry_model.gd": "66b17deceedb4abd032b941ae9114c719567fc9bf49b570ccbaea9b1513e3135",
	"scripts/berry_panel.gd": "20f96ac1542e55ccb1430c74182e99535674788404298c77de613fba1ebb270a",
	"tests/test_berries.gd": "12c39ad5fea63adb7ce7e2594096dc3a8f02ad0bdc10ef8f54007bdf992d0c4c",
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
	"tests/test_eggs.gd": "5b40780dc30feda4cc1d8b5eb41482c28e0ed93c39a0382d53f72e7124779a5f",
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
	"scripts/evo_badge_layer.gd": "91ee453cba41ff43d8a4ad7f3cae39e04a92d7d395d42a7f3c46fc84470d080b",
	"scripts/evo_data.gd": "253d35c17a0e7e95de1569c2e7c67edd9301e61aeacafbe9e458567640167fab",
	"scripts/evo_layout.gd": "c3e54a60c0db54c7eed1182ce44a71d5392f16a332ca631fab9e2ca2489ebe50",
	"scripts/evo_model.gd": "1013c3b3f2fc3277f9aa3ae96a18f84f7cf6009135af1e58138902b1671dda16",
	"scripts/evo_panel.gd": "cf1525e2f68707003061c41ba19159039c546232e3af3dcd6476384a7ce3ce4c",
	"tests/test_evolutions.gd": "d9ca3610a33756e374b71322c814d97d974b71d6624aaae07ff6c22e37c4b83d",
	"data/roster/wave1.json": "ab09b61c2a929436487c9a60b40c3779892b59afd48b3ea5a40be70b95341e6f",
	"assets/roster/wave1_CREDITS.md": "dfbcc560a82a82e2ad92b9365e62dea11e0f6f637a35cc50e7426e3511330780",
	"assets/pokemon/mareep.png": "026f7ffe8c15ef7d86a69aaacb5354ccf1af10969adeaa81c856579e33410f47",
	"assets/pokemon/mareep_shadow.png": "095bf392d3f3f348edbbb097650e2e3a586976a53a26e73cfc438ac980e1280e",
	"assets/portraits/mareep.png": "1e68c0b532a986978c7d16c0cf64277bc69d0652122d01ac0a34c3affd93b791",
	"assets/pokemon/anim/mareep/anim.json": "283576fe5ed7c7f963698d7d79f415d1cd092ff2c2266c4226991d01f62d9a9f",
	"assets/pokemon/flaffy.png": "bf947ed1daec3a623b3768631eac628534456a27073b48b9db24f2f489d382ea",
	"assets/pokemon/flaffy_shadow.png": "4e15c76e32441c8d38b22ad9c43df76a2abd210bfc43ac8c648e99c8b6fa275f",
	"assets/portraits/flaffy.png": "35f9600896ec7ced5240e90db969a728b106662971e6d8147fa5f3e11923d0fb",
	"assets/pokemon/anim/flaffy/anim.json": "e2db2c1018482ae39b4255a8b52da59d9b6e3ef75a31908b37d2d56dd5530bfa",
	"assets/pokemon/ampharos.png": "462f548790c8c25beadb26467b5030ba6f576a2bed733c14a44e481de0eaeb8b",
	"assets/pokemon/ampharos_shadow.png": "71ed7bf9e8bdde5d618a40a7d75bbe9ce75084d3fc3bbca8a1cc35ab15e385b2",
	"assets/portraits/ampharos.png": "bf01c83cb9c4daa441015e869bcc15912592ea513197dfe2bc6cfb1b65bb3051",
	"assets/pokemon/anim/ampharos/anim.json": "348131c7ea6e341a683ea15885f879a2004e795a2408fb77dd629e3a3e42f2d9",
	"assets/pokemon/sewaddle.png": "2143ddb1f262a031031672dd2c870f47683a193f47bedad7ebead743e9469986",
	"assets/pokemon/sewaddle_shadow.png": "e84309ba656f3af008b066316818f7f387d63325c18dab254a20c18460903d6c",
	"assets/portraits/sewaddle.png": "0d84b5e73c93af50c5d44f779f9e9d35e15eede6c9d11ee2674b4d3cd8e428d2",
	"assets/pokemon/anim/sewaddle/anim.json": "3bf97f0e92ff0d35ada1485b7b74a837394a4a75674df281dccdd255bf259621",
	"assets/pokemon/swadloon.png": "f76e1bf0f93abbfe092bd63882648f584ea1ab633631776bf67eb1bb4caf9245",
	"assets/pokemon/swadloon_shadow.png": "095bf392d3f3f348edbbb097650e2e3a586976a53a26e73cfc438ac980e1280e",
	"assets/portraits/swadloon.png": "3162d8ce7cb0b7371e13fa91b3ae91cd5b6a1d35ba914b16ff73a5e9cec9fa2c",
	"assets/pokemon/anim/swadloon/anim.json": "5b04d231a2334c608fd5693b09a5b258a1e085107850def753bba919ee5e60e7",
	"assets/pokemon/leavanny.png": "86ba3548cdb95749dbbea42564da28814c68355ded3060afac8293398bd19bbe",
	"assets/pokemon/leavanny_shadow.png": "16be131bbff023b0955f05dcc42fafa29264c0fcb3369c2c2e88bd9f2a7e94bb",
	"assets/portraits/leavanny.png": "ec44e6e2cb287120568c142d188e45fc63f52aadf75fbf20688909942bed4cf6",
	"assets/pokemon/anim/leavanny/anim.json": "5b04d231a2334c608fd5693b09a5b258a1e085107850def753bba919ee5e60e7",
	"assets/pokemon/igglybuff.png": "60a1928b1bd9b4d06f2e5671645218c2f70e41f020db1a4b5651997ffdf302be",
	"assets/pokemon/igglybuff_shadow.png": "d75ea78f9e19cde91b101e59766f43a7a7e096f640abcfa460fd318a260df73f",
	"assets/portraits/igglybuff.png": "6fbca673a273015f0020cd0d1cc57047deae79075a2eefcc03dcb86909b63167",
	"assets/pokemon/anim/igglybuff/anim.json": "5fb572fb032dd6ef23223fffba1e726e400e855994e8952315fe962683ddc675",
	"assets/pokemon/jigglypuff.png": "5fba221bba49b6ddb5e05341cd950ec2a17d0e58b3707c9f03238c5499633d24",
	"assets/pokemon/jigglypuff_shadow.png": "16e5978f8a5fe53934f86f5f32e3b06b1468160443717c7621c718584f621f0e",
	"assets/portraits/jigglypuff.png": "2aa672368217d7ac9d466276db868e90f937ddf7b9dff676ca7455aaa20cd6d8",
	"assets/pokemon/anim/jigglypuff/anim.json": "0d1c05f030394adaaa2439f62c6c411aaf4cc3a35270bac898120631c0dd658d",
	"assets/pokemon/wigglytuff.png": "ddea2680f0bb88588d9d2629edc328c37a13c8282ac5270ff442f77047e0ccef",
	"assets/pokemon/wigglytuff_shadow.png": "4e15c76e32441c8d38b22ad9c43df76a2abd210bfc43ac8c648e99c8b6fa275f",
	"assets/portraits/wigglytuff.png": "95dfc23b22a87c86beac12a286730206b361554f77c5b579c82b3715682406d5",
	"assets/pokemon/anim/wigglytuff/anim.json": "9bb3e470633047571da7a979dfae697e70b8e98bce1a8f41fd398732deb7dc42",
	"assets/pokemon/duskull.png": "7faf8004245d4333916700f68926e907d988c1111e7f38afc06f55987dd54a30",
	"assets/pokemon/duskull_shadow.png": "cdbb2e89a6af45a432f3d473604ce7a502583d2188bd91ab3ba0ae1fe1048762",
	"assets/portraits/duskull.png": "db9d7ab6d58effc829940cf7c959b86ffb3b754ac9b2d53c967bb0de2ce17168",
	"assets/pokemon/anim/duskull/anim.json": "b35b402f040c96d2431f4baa0acfd1cbcf24fb4058248627c767d4d12e3f1e17",
	"assets/pokemon/dusclops.png": "cc6e7ae1cb1277b4859fec84352c7132c7e2f8d42351b1fdc1bde746a2b0ffb6",
	"assets/pokemon/dusclops_shadow.png": "65362c5b365cff72f097c2f1733833ef5fef52a67c9d72c34ceac735124bb4a7",
	"assets/portraits/dusclops.png": "22fa8327277ba879b92ff524eae4e6d99c50698a67d76b14ed02acf75369a05d",
	"assets/pokemon/anim/dusclops/anim.json": "9ca38e058a857948d49f7e2f2509f825ff1e51c4a47b2b2f5f1c4a17df1be338",
	"assets/pokemon/dusknoir.png": "d6fa2f0684fe430fcd293136d9e2ffa2eb3c115664220d0c21e7b8a37b45dc63",
	"assets/pokemon/dusknoir_shadow.png": "095875ee53ecf5069d6dce623335034933cc49a0f7fcfb88804cbc18cb5f6dda",
	"assets/portraits/dusknoir.png": "f9f3548dbb4657f90b87056b2f4a0a2f4d54b4db4bd63f5ee6f108ce475e7170",
	"assets/pokemon/anim/dusknoir/anim.json": "a7d0ef8f65f6c347b7941f5fffb415c171a91b6aeb72a0ccbf40b49417680c8a",
	"assets/pokemon/snivy.png": "ccaef7ada1d6bd8db3219fca2e44c920cfee996d992429d5548a207a1e4ebbe2",
	"assets/pokemon/snivy_shadow.png": "095bf392d3f3f348edbbb097650e2e3a586976a53a26e73cfc438ac980e1280e",
	"assets/portraits/snivy.png": "b5981173797097591fd612c712a2d013d3b39c4b26d3aa206517f971976fce23",
	"assets/pokemon/anim/snivy/anim.json": "616de6b12e2ebe4e6e49b86fa50882ddee3dd4582b2e92eeccb86733cdb5ea5b",
	"assets/pokemon/servine.png": "96738ed70c56093b5fb078e99a98f9ac3588aa9006e0b29024e7e3663b380e2c",
	"assets/pokemon/servine_shadow.png": "4e15c76e32441c8d38b22ad9c43df76a2abd210bfc43ac8c648e99c8b6fa275f",
	"assets/portraits/servine.png": "5b9ba94ba52ba513613156523197673edd181f2f83ca046d1db5d82e9818570d",
	"assets/pokemon/anim/servine/anim.json": "6f2e667da9e427f9e2855cb2baf3dae98ddc8152374b042a81c4cf960b8fe4b9",
	"assets/pokemon/serperior.png": "7684131fe737a10341adf0f67437b0eb882f8731cba4cf4bd30cb212c136af06",
	"assets/pokemon/serperior_shadow.png": "d637771a0dbddcf7d901cae71739df077a9b9e391de33ddd09890cb5fa6b63c8",
	"assets/portraits/serperior.png": "60f13130829b126b6e8e1e00498a2f05eea5648b6049c61f8d056f69af321504",
	"assets/pokemon/anim/serperior/anim.json": "71605b489a523a596d2abc11573c20131a7aa536483944b51600d0df75b63dc4",
	"assets/pokemon/togepi.png": "46c8ce836b9f059a02758e9ffc70d6ee0948d007803519ce856a36990792dbae",
	"assets/pokemon/togepi_shadow.png": "16e5978f8a5fe53934f86f5f32e3b06b1468160443717c7621c718584f621f0e",
	"assets/portraits/togepi.png": "cc9d3cea774519ba33e37cc58e3dcb809bc03b3980547f159c8e5cd92a16dcca",
	"assets/pokemon/anim/togepi/anim.json": "17e9ca72db48a72ef2e8aa0e4936fb2f9f9a62d3404a8fc3858d7d416d9dc575",
	"assets/pokemon/togetic.png": "2a7abdf3410614867896b4cad2a4bca72f96204cd87dcecb446b9bfb4ac16b54",
	"assets/pokemon/togetic_shadow.png": "e84309ba656f3af008b066316818f7f387d63325c18dab254a20c18460903d6c",
	"assets/portraits/togetic.png": "32f20d6178e609fa512892c823b608d6eadbe993edcb079130306079779719ce",
	"assets/pokemon/anim/togetic/anim.json": "eab0edf28d74af8dd33b039cbf8d04b6cd21e9c77fbdcb6bc3e47f730b4ef905",
	"assets/pokemon/togekiss.png": "048cb21b1ab87b0366f1b8c818ab6b5a7abfa93e4641e1bd0501bf3260ad2abb",
	"assets/pokemon/togekiss_shadow.png": "4e15c76e32441c8d38b22ad9c43df76a2abd210bfc43ac8c648e99c8b6fa275f",
	"assets/portraits/togekiss.png": "3cf88470e06c5d08afc8af9d873ec68eb2789e07287d324b823e45acad597692",
	"assets/pokemon/anim/togekiss/anim.json": "958fbcaea90d60a2f7e99de82f8069c7cc48cabc69b66cf545c21543e9dc5487",
	"assets/pokemon/magby.png": "134f02929cb86c2879cb082a630fc0288f4309ce9d00e126d779932ca3a1271a",
	"assets/pokemon/magby_shadow.png": "e84309ba656f3af008b066316818f7f387d63325c18dab254a20c18460903d6c",
	"assets/portraits/magby.png": "2a7b7300439370a429c407294edfc39e436e74b6c2a57f436eefcfe68e94a9ff",
	"assets/pokemon/anim/magby/anim.json": "8a918655808305b67fe6ec852a0acc2ec105f190723e00c1e5507c0768981edb",
	"assets/pokemon/magmar.png": "4ed2644aaf637b8ef7ef39050073359e8627a351a1d6d370d1aac3b0ace5ebc3",
	"assets/pokemon/magmar_shadow.png": "4e15c76e32441c8d38b22ad9c43df76a2abd210bfc43ac8c648e99c8b6fa275f",
	"assets/portraits/magmar.png": "c40e173a92189a784c1e32f84e0f271189bbfebce2938581320ecd042dbf0f7f",
	"assets/pokemon/anim/magmar/anim.json": "672dc2361b7f05dd311a0435d7a4f17dfa32d3a64242d4d2e698c4be32583a83",
	"assets/pokemon/magmortar.png": "91649aa584614c122ea86daa63b77b7b111fdc107ad59eb1e024e25e004871ef",
	"assets/pokemon/magmortar_shadow.png": "c8c3ccde1dfd5e3dd32c900daa49971e48c26a9c3186c56904794ccecc5b3741",
	"assets/portraits/magmortar.png": "8baee2fb1f510b3b5219d2249dc6b0f56bd8f4ea62185497162cfd5c87b3bae3",
	"assets/pokemon/anim/magmortar/anim.json": "d10139617b5f3067fcb41d7e4c44bb6bc2f89862d5a2147702eac6a957e7eccc",
	"assets/pokemon/whismur.png": "8504c09276efd4a207251aaa29a0f6dc3b12c7bcbd9181f52a12e947deb7051d",
	"assets/pokemon/whismur_shadow.png": "cdbb2e89a6af45a432f3d473604ce7a502583d2188bd91ab3ba0ae1fe1048762",
	"assets/portraits/whismur.png": "ea04dcf748ff2724f1df0e862192993aac1e5ba8102c0e4b05e71d62b1164543",
	"assets/pokemon/anim/whismur/anim.json": "4ee57da9d67d143b095e11069db524066c306b90d9e9438fb9ea3537a64add1a",
	"assets/pokemon/loudred.png": "440a2e37f2785eba6b16e48010dc985b88229641ac21a1ec6034e3fc2a1bfb13",
	"assets/pokemon/loudred_shadow.png": "cdbb2e89a6af45a432f3d473604ce7a502583d2188bd91ab3ba0ae1fe1048762",
	"assets/portraits/loudred.png": "75f1e2acd33750e3404aacc95e927f58964a3df7bc8de0df41b1554d0329ccac",
	"assets/pokemon/anim/loudred/anim.json": "a226a8a1926e8e08b90e6d7d6fec18fa8e01f4f24d0c34f1681ae6f54035c347",
	"assets/pokemon/exploud.png": "916cd502f57de2f27b4e49a890f08477f7bcccae4f394120757c0510e288d76b",
	"assets/pokemon/exploud_shadow.png": "b389c7d92cf686ad5d9e377c3b5db90389e576ca7ab60858da81c62782771690",
	"assets/portraits/exploud.png": "c397f82398d8e0577496d63ec54adb37f9287742c11a830fceefbdc158d37769",
	"assets/pokemon/anim/exploud/anim.json": "00895ba184dee7c4efd7d9a64c977ca486cb8956f3b17dc857be2f9a9b1bd1f6",
	"assets/pokemon/budew.png": "a85bbe762625e7cad7dec8a2d954014bfdffb6c843618522491b3bc0291b64dd",
	"assets/pokemon/budew_shadow.png": "2c924f6a37f91d3f5e8d2e4bf8cfd13688aef39d084bb66af494f6e3baa76f0d",
	"assets/portraits/budew.png": "fac5f1d71b41d9c79bb5b82b10d271ea7c7d475051d1b7fa43965544e825f27c",
	"assets/pokemon/anim/budew/anim.json": "204e7d5dea89a78c1a71a668a951a5da213f823f48e1b96240667dec579eff21",
	"assets/pokemon/roselia.png": "32086a89b0fe310a4114426093f61d60301249bd6d8232c02cb014690c2fe112",
	"assets/pokemon/roselia_shadow.png": "76e0524203af2d82172cf77844fe2f3aa3dcf66c91b5b65af765b93fdb9a67e8",
	"assets/portraits/roselia.png": "87a9842c6bd5594a22a25598bf6c3da1dbd616f41500d55b58112acb5c202f1b",
	"assets/pokemon/anim/roselia/anim.json": "f359f6d65c58fd08b7cfc6f72794e3ffdbb3aa18a38f2ad003c5b414d90d9dec",
	"assets/pokemon/roserade.png": "07c078f8f569144770c1469502750927a8ac93efc01c89722a2c42e285d3603a",
	"assets/pokemon/roserade_shadow.png": "4e15c76e32441c8d38b22ad9c43df76a2abd210bfc43ac8c648e99c8b6fa275f",
	"assets/portraits/roserade.png": "1157efa66f0b24f17aeabce7d0ee6b506da9e1cadfffd9af0bde238ed036abfe",
	"assets/pokemon/anim/roserade/anim.json": "2574d5db19f6a47cb39a44062e4262e84cdf6f8bd35f830634cb2f1f7b1a6b2f",
	"assets/pokemon/litten.png": "9f62804889b332f106eec35540c5c7bea0f07aa8dafc81dd6f04b6cd740ac076",
	"assets/pokemon/litten_shadow.png": "d75ea78f9e19cde91b101e59766f43a7a7e096f640abcfa460fd318a260df73f",
	"assets/portraits/litten.png": "8d32275b7e387eaa040f32e6d56bb1685df67d3d075d8b2ebdc2c8913cf26fc9",
	"assets/pokemon/anim/litten/anim.json": "5bbfe2669b9baefd79739ce20f9e1ddf91950fd64e31a5a7aecfcfbe82ec3a03",
	"assets/pokemon/torracat.png": "7835dcc6e2f0ac44cc9f6c6ccae2f45b212deb153b4de8dd0ca966c79ddc0170",
	"assets/pokemon/torracat_shadow.png": "65362c5b365cff72f097c2f1733833ef5fef52a67c9d72c34ceac735124bb4a7",
	"assets/portraits/torracat.png": "b00537d5fd1756ecd14f8b7e2949d5cf9f9b35be676927c4cfacb03fcc79f6e9",
	"assets/pokemon/anim/torracat/anim.json": "4ce127047626d51c3c421c0a31e5ee5131d4e22785a81cbe60345536d7f7ee36",
	"assets/pokemon/incineroar.png": "ca47982d5641713904d24b6f59fa9280c9ce7b5d0dfb2a9222ab605238f71464",
	"assets/pokemon/incineroar_shadow.png": "4e15c76e32441c8d38b22ad9c43df76a2abd210bfc43ac8c648e99c8b6fa275f",
	"assets/portraits/incineroar.png": "90de00e07c280cd7e01bcc499b5e7877487abaf71b791aa65e2624172535886e",
	"assets/pokemon/anim/incineroar/anim.json": "d82d612cd496dab0e71d744fba3ab60b7a7969624e5440f16260422a4c326135",
	"scripts/roster_data.gd": "b07bac1c6fc4d1a8015ee315671e777bbfd05693e85290b23ee841042f4f620f",
	"scripts/roster_detail_panel.gd": "8042f0d48b8f59d73eefab1b89be6bd0708c3d30758ccfd40a2bc5f571eb1d49",
	"tests/test_roster_wave1.gd": "1102a3aeef816a69aac92f70c27dcdc0fbe8ab37fad687c7a1ebde165203afcc",
	"tests/test_board_grid.gd": "cbf5cbe54ac02b60af63a9de46e83ca5ebf292f2077526526d7d2db2944ece2b",
	"data/roster/wave2.json": "15de7c3571f7110afa0781ae29a28b9bf36db0f5e8b051df14b5880b835c2395",
	"assets/roster/wave2_CREDITS.md": "22f6b6cc48cd6f70ccb91170ad66264caf35dad555058464988b75f31be3ea29",
	"assets/pokemon/aggron.png": "10cf597016fc37fc9d77f51af2bd1c3636971f82f3c82203263c14cfdf2b62e6",
	"assets/pokemon/aggron_shadow.png": "c8c3ccde1dfd5e3dd32c900daa49971e48c26a9c3186c56904794ccecc5b3741",
	"assets/portraits/aggron.png": "bf3b73a29bb7d69fbf0f75a3b5aec20c6420bfe604cf1299478bd81011ae3f65",
	"assets/pokemon/anim/aggron/anim.json": "48ab111fa024d90a73eba311c8e99dcaeea7352dab7be599c4d06ee7ca565464",
	"assets/pokemon/aron.png": "9135335109db645ce459561d74376450b861023e5b18fc0db9a93f8674a7a518",
	"assets/pokemon/aron_shadow.png": "16e5978f8a5fe53934f86f5f32e3b06b1468160443717c7621c718584f621f0e",
	"assets/portraits/aron.png": "8c82e0e5cd418df1a5c5d505295e807f0b250c119e7f798c9979ddc8a813f335",
	"assets/pokemon/anim/aron/anim.json": "2203ebda514a0d292754bda4396f46752869987f75f9c0ea52d1efdffc3462e9",
	"assets/pokemon/crocalor.png": "f0bbf27f0024d57e5151854ea47c453aa52fe3aa4783165f211fe8e063a88810",
	"assets/pokemon/crocalor_shadow.png": "4e15c76e32441c8d38b22ad9c43df76a2abd210bfc43ac8c648e99c8b6fa275f",
	"assets/portraits/crocalor.png": "fcc78f76b8722170e1ad85516508e76b80e6e5e29e1ba27a2f0090c0db8cce1d",
	"assets/pokemon/anim/crocalor/anim.json": "e5418ac5ca754f3980c344f810f58de991d7919b820c44adece900ce453e6d39",
	"assets/pokemon/duosion.png": "5c4efcd7d9102cdffe1d34d9f09b3fd6292db2e05c02fad0416ba81127b242ac",
	"assets/pokemon/duosion_shadow.png": "e84309ba656f3af008b066316818f7f387d63325c18dab254a20c18460903d6c",
	"assets/portraits/duosion.png": "8ec595b8489ed2d8c2980e3e94c18e8a05e1e5dec40d128507e1ed4619025802",
	"assets/pokemon/anim/duosion/anim.json": "802b90e3df604899ae1e16d99994860bb8597057ece33aded3a90fed8f15b5c6",
	"assets/pokemon/electabuzz.png": "9df8369b0168bc3516b0bb1e787122c551475dac9ca91e55cdf66ae4a07bf1fd",
	"assets/pokemon/electabuzz_shadow.png": "0ce951079b82b318ac0b9dad66eedfd18887419b6229da1cafc9398b3f16e5fb",
	"assets/portraits/electabuzz.png": "d9885ddbf0accad187dcd4e0eb4bbda0fb4d8f29bb3991ea86efcf1bcb1814d8",
	"assets/pokemon/anim/electabuzz/anim.json": "91d4ddc2fb472a8d6bf7243256ec4144b4d5a76a5c633c0d0befb9ba3fc49c56",
	"assets/pokemon/electivire.png": "fadefa6128b0998af95a0b8c88d6e60d87e04579edc3703c3a069c01ac73f58e",
	"assets/pokemon/electivire_shadow.png": "dca7dd6913b57b1d0ce3b9be9c2496a839a22f2cd2b5a998cab19cf9be66d682",
	"assets/portraits/electivire.png": "de3665ce5babd2354ed2b02be9fc5cc5ee1fcccdb2fa41f66a2291b8f1daf3f3",
	"assets/pokemon/anim/electivire/anim.json": "7bd822b9cbf18bec803faf0636cc2e4af762d9fa76687ba1ad69ff45593d43c6",
	"assets/pokemon/elekid.png": "a1b0cfd10379679f945c5bf8b140b7f54004ab4618b427bfd3e6950e091a2280",
	"assets/pokemon/elekid_shadow.png": "cdbb2e89a6af45a432f3d473604ce7a502583d2188bd91ab3ba0ae1fe1048762",
	"assets/portraits/elekid.png": "0f4f6148a88ddb6c6f1ab89ad8b83e24e8b5a0d379c31cba3c072187c5eab57e",
	"assets/pokemon/anim/elekid/anim.json": "7c7e70d84cd9c955b96d66937a643b195618d67db710514372b4497325365188",
	"assets/pokemon/fearow.png": "8beba14ac70b9e8f0393372f0084af9591eb1306cf9f51d42a6065eb725065b8",
	"assets/pokemon/fearow_shadow.png": "d837d7765ef4e5b654bbc1e9b831338eadf0c4abc27a3f9798b717c7169a11d7",
	"assets/portraits/fearow.png": "9759555ff7a6fc201a8bf9f05e267aada06dc8ddff1b00a9aa5117d6343c3aaf",
	"assets/pokemon/anim/fearow/anim.json": "564ef5ab3c0cef448bfa94d35d4e6c3248105d69f0dd285e58de2e16747e819d",
	"assets/pokemon/floragato.png": "b1d6c2b16d248f38d7d8f8420cc3a1a97ccd46aaacbccd3d27b1ff938f18cd87",
	"assets/pokemon/floragato_shadow.png": "a4642eb222116dbcc6ce1f0e523924969afa2545a7e58563d4dcb9e4952fc12c",
	"assets/portraits/floragato.png": "5b439d9546b96e23a069a9dff373ad917c7a32eef2d6947c108c649331ade6d0",
	"assets/pokemon/anim/floragato/anim.json": "3a8e41a181cd5321e45d56f92c9749c5bd8da942faa28771e5324e480c9d7fa8",
	"assets/pokemon/flygon.png": "8c5daa9dcd6c595f0bc2ea270747ef4a6ea45614cbda7fb9f314022e3cf377d9",
	"assets/pokemon/flygon_shadow.png": "a9b611b3a56ade018a035a082c72393b02425ea7d277db409ca3b8e30df29543",
	"assets/portraits/flygon.png": "320849ce8b8ded2eb5f54f529fc5e26ee2b65b3a2e87bd3893ef1cc0fba8f360",
	"assets/pokemon/anim/flygon/anim.json": "34f849a2d9ea737c31f730e97af307e205da16e1cd4751c1c0de8c277b36398a",
	"assets/pokemon/fuecoco.png": "7960fc2dd6c2720fc12117f81c11fa27ae99772a2c7d53eb4d5eb4a8f407c9c5",
	"assets/pokemon/fuecoco_shadow.png": "16e5978f8a5fe53934f86f5f32e3b06b1468160443717c7621c718584f621f0e",
	"assets/portraits/fuecoco.png": "d0a718a4935ce02ac18f2d95c69e0732eda695db912394534e89c80d70b58ba3",
	"assets/pokemon/anim/fuecoco/anim.json": "48b6d0243ae8819a5f81504438c029f139494563783b9ceb48daf6b38de7a90f",
	"assets/pokemon/lairon.png": "1f98c407efb952d3be5116c133be4973badb79c0761e7a9a8945a4077820b8a5",
	"assets/pokemon/lairon_shadow.png": "bd11413b9d4956482858beb7777e52eba539ff971eb5fa79ff31e724a358eba6",
	"assets/portraits/lairon.png": "8af4e0d13bbb0bfe65c6d94dee3bdd3e3774cff1257a5210fef5d3beb024f436",
	"assets/pokemon/anim/lairon/anim.json": "0d2e914b7fa98dc46e4e088e0facd851f1914db80c3ebc944c532e7331e48beb",
	"assets/pokemon/mamoswine.png": "bea3e9884873d6a7cf37f0bc05fcbca63e32b8c66e69801f69adcac420aed3db",
	"assets/pokemon/mamoswine_shadow.png": "29cc10922e2ec5b36921abeca63233b19758a0be136d2168b603653ece61f268",
	"assets/portraits/mamoswine.png": "45e9ca8866b72fa6f02aca437bd608f083460cd5270bc385d632c21a0c555411",
	"assets/pokemon/anim/mamoswine/anim.json": "4fa06abd1e5d0812f783d67dbcd5159864515f9a184196042cb89275ceebd8cb",
	"assets/pokemon/meowscarada.png": "56ff38a5fcacab11dca63881013035ab7ade3ec4fe65009c683c7ca550d7557f",
	"assets/pokemon/meowscarada_shadow.png": "0ce951079b82b318ac0b9dad66eedfd18887419b6229da1cafc9398b3f16e5fb",
	"assets/portraits/meowscarada.png": "64ad0496dcdf5c3c5561084da87ec04e88d75c12bad87db05270384e4f7b6021",
	"assets/pokemon/anim/meowscarada/anim.json": "a1b20f52d1ceee98360fc41bfb1d4b0099f23d5f85da66d0ec2d065260b0049f",
	"assets/pokemon/pawmi.png": "eabba512dcd55fbd1c04e4408a8c9683b69b95b12e1f348c8dd5211474d42a68",
	"assets/pokemon/pawmi_shadow.png": "a4642eb222116dbcc6ce1f0e523924969afa2545a7e58563d4dcb9e4952fc12c",
	"assets/portraits/pawmi.png": "c3f8d97a6282d04ee2a3b59225783608d32ddb095343042cf72aaba28699269d",
	"assets/pokemon/anim/pawmi/anim.json": "9d4d06ed03d1613d58093c017862f45fe661992a8e7e2bea6e45f0643b6506cc",
	"assets/pokemon/pawmo.png": "dec2d003a83b978d94d75f9db9614f9f37954e701b54b83948e79227a1c9f42e",
	"assets/pokemon/pawmo_shadow.png": "4e15c76e32441c8d38b22ad9c43df76a2abd210bfc43ac8c648e99c8b6fa275f",
	"assets/portraits/pawmo.png": "d7fa521c1d70e118f261b691cc275bcbf7ef8fd05e5b0bc8cae960a418e8b37b",
	"assets/pokemon/anim/pawmo/anim.json": "a42ccc8117cf536151f9d9dd45a64817f032349093f7c03114a38e0fe24cc9a3",
	"assets/pokemon/pawmot.png": "c7df4c23b86ec267bc2dde6e1a8ed7b7b5e2a3c85093545ddb161cf7a75bb4e8",
	"assets/pokemon/pawmot_shadow.png": "cdbb2e89a6af45a432f3d473604ce7a502583d2188bd91ab3ba0ae1fe1048762",
	"assets/portraits/pawmot.png": "585bdeea02ec39b9b77fddc161fbb2709319834242acb946e47d90d757cac241",
	"assets/pokemon/anim/pawmot/anim.json": "a42ccc8117cf536151f9d9dd45a64817f032349093f7c03114a38e0fe24cc9a3",
	"assets/pokemon/piloswine.png": "7017f414e04c3def5a30679a071c5e32ded752b1d12488b45531468cfff96d8b",
	"assets/pokemon/piloswine_shadow.png": "9f346cd32d658d5c2abaf4bbab390c9d9c5ae0a9e9351c59db890e1fa8198724",
	"assets/portraits/piloswine.png": "7a6b9c0042a34746de360918ec7305cb7d19d115363eeddd8d7bea866a05b6dc",
	"assets/pokemon/anim/piloswine/anim.json": "323b58f7b374ae801d2d83818c7928db1731610f5aa8ebdc279e2985664111c1",
	"assets/pokemon/reuniclus.png": "d6ea4ff915c703c9c2c75fb428fd7287f5c609da78cbf69c14baf27cbe1f08be",
	"assets/pokemon/reuniclus_shadow.png": "ac023aa1451d82d76e0f74ff7cca97ed3255f49209b7fa231354ad5ff9853223",
	"assets/portraits/reuniclus.png": "cca6ac4c43c961ae2a906436ee9616815163642b99e36ca3af98d203028f57a3",
	"assets/pokemon/anim/reuniclus/anim.json": "1d80a5a456adb5ce1cf7253c8ea5abf47efde6dc8174225a97339ba3f546467b",
	"assets/pokemon/skeledirge.png": "aef5b68a061433b9d3beb7adbec32b89f3d1d5576cd4b8c960cdcc41202f0d3e",
	"assets/pokemon/skeledirge_shadow.png": "dca7dd6913b57b1d0ce3b9be9c2496a839a22f2cd2b5a998cab19cf9be66d682",
	"assets/portraits/skeledirge.png": "6bce99ce1bbec2c5f2839759fd6c03a4cfbcb921ebc968f574f3ce48cb1027a1",
	"assets/pokemon/anim/skeledirge/anim.json": "e5418ac5ca754f3980c344f810f58de991d7919b820c44adece900ce453e6d39",
	"assets/pokemon/solosis.png": "bb8d2b77cdbb66f002deaf19814bf99807c3da0e6d3726dc8830241b88010462",
	"assets/pokemon/solosis_shadow.png": "4d808b15ae6a8c28d681b40ed233dfac2d54edafaf9c7f95b228623c022e6a45",
	"assets/portraits/solosis.png": "a12e75178429cfa5d441a359391d7ce8cc21012325b60f42c1ab918b08c237cf",
	"assets/pokemon/anim/solosis/anim.json": "95e8e24eda0c33cf5f83534817c81591d11b01f14d22d568c25245883c10e2c3",
	"assets/pokemon/spearow.png": "62498befebf681eaddabf3b65c804da0d9a8ec717819beb28ecc79724c5d779f",
	"assets/pokemon/spearow_shadow.png": "4d808b15ae6a8c28d681b40ed233dfac2d54edafaf9c7f95b228623c022e6a45",
	"assets/portraits/spearow.png": "1f538eb2473e28b00040bc518f91d1ba54c601617a54f7fd88cc674ebd410d8c",
	"assets/pokemon/anim/spearow/anim.json": "f8a7fb40a0f9e0ae758796e8d285c0f1106b1c33532f34eadaf04556fe8be539",
	"assets/pokemon/sprigatito.png": "5a73e0ea00d3f7c68887b5cd4dd09579e0a0d50463a953e195a39d71e6ef33e8",
	"assets/pokemon/sprigatito_shadow.png": "e84309ba656f3af008b066316818f7f387d63325c18dab254a20c18460903d6c",
	"assets/portraits/sprigatito.png": "43c3bbfe38b34875bcba866b0639c0d976b85aa02863ae648a7969401f6f0d5f",
	"assets/pokemon/anim/sprigatito/anim.json": "24ba2618fc3bdf994eb166e5a025a01fd3cf31d68d5cd61daf186b51725ecd5f",
	"assets/pokemon/swellow.png": "3379bf4ec6f724cf2854644b3f1e10b2ca67f2620d958d2b863c409291220e64",
	"assets/pokemon/swellow_shadow.png": "71ed7bf9e8bdde5d618a40a7d75bbe9ce75084d3fc3bbca8a1cc35ab15e385b2",
	"assets/portraits/swellow.png": "7fb1865b8e497189074866e11bbb0ab3f45e858fe1490c99422178a78e84311d",
	"assets/pokemon/anim/swellow/anim.json": "019cb1399c5ead59c719f0947fa1675f054ec3822eba9d6aa9c224322984b8cc",
	"assets/pokemon/swinub.png": "591f2053ff7525515c58565d74001511a2fd11ed9ab4c08407a84d86505331b9",
	"assets/pokemon/swinub_shadow.png": "d75ea78f9e19cde91b101e59766f43a7a7e096f640abcfa460fd318a260df73f",
	"assets/portraits/swinub.png": "0b6930df94681bfa793342c52f6a57fb41ca27024d7012c9c7fed043a14770ce",
	"assets/pokemon/anim/swinub/anim.json": "e0631efb091c8633b75908d08430f835f8e8343aaafea30294fd4d1f208f0794",
	"assets/pokemon/taillow.png": "9bee43221c76775e4b229db86e0599477f26f876e29a5de4a9caccc3af059f19",
	"assets/pokemon/taillow_shadow.png": "3290ad002590b945c2cbc0e08ee4e15c7cbe410d8c510ab869dcce865418b2da",
	"assets/portraits/taillow.png": "b5bcb486b89ba1284ca16c3a65911e1301c9ee5c392b2861399a1188d49b6c6d",
	"assets/pokemon/anim/taillow/anim.json": "62c7938bfad410439b83b3a8172e2ef717d1c13f9fbd12e70ee6ccfdf46bd72d",
	"assets/pokemon/trapinch.png": "d5252847c750215eaf7f1880a5e90b8f1a9de7f86205e09446efb676e05f93fe",
	"assets/pokemon/trapinch_shadow.png": "76e0524203af2d82172cf77844fe2f3aa3dcf66c91b5b65af765b93fdb9a67e8",
	"assets/portraits/trapinch.png": "960f8877bcc4c4b5c68533d84552405b6e98e464e0f877247e8c2734d0eb48e1",
	"assets/pokemon/anim/trapinch/anim.json": "d2b660b9050c721c49340db17e0b4963b5b483b46c74c72d9032a60a40013383",
	"assets/pokemon/vibrava.png": "5712ddaaa75ce992b615994ec974bcb1f297357e08bdf6facd75a3eb8396ad48",
	"assets/pokemon/vibrava_shadow.png": "65362c5b365cff72f097c2f1733833ef5fef52a67c9d72c34ceac735124bb4a7",
	"assets/portraits/vibrava.png": "137acdd72f75b3ce45331da89e7fa6a650df59183f89bc8683e3804688dd0c88",
	"assets/pokemon/anim/vibrava/anim.json": "2ffb8e8d7776bc27d0f06567bb6d9ab5d328070e16300526c771f08baa17e802",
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
	"assets/pokemon/anim/mareep": [46, "da5312d019c2460f7e51cb606446f8acfd593736f223ac72a884857372d9068a"],
	"assets/pokemon/anim/flaffy": [52, "a9a7e2401b30d66f014bd82b9c57a66c00fc99337763e8988ab9d096c23391b3"],
	"assets/pokemon/anim/ampharos": [52, "1ec378cf1215cccef6508decb1637d003d97e35944a4da16dbadf6554004c521"],
	"assets/pokemon/anim/sewaddle": [54, "8c49f79789700780dbf15e38b3d4fb8e467dca72e12a806b81850c45accb8ab5"],
	"assets/pokemon/anim/swadloon": [48, "eca58e9b23d08981410b8cecbdd642d98131ec9c1842518ea7621da13becbf54"],
	"assets/pokemon/anim/leavanny": [48, "96e22b7432eef83c1c21a6b5f2981dd7f3c21ffac9d08989a741d096dcbe9df1"],
	"assets/pokemon/anim/igglybuff": [46, "34fa6d7ff5ccbb4377686b15f1ec386362228a00b5c47b1786e77372373f36fd"],
	"assets/pokemon/anim/jigglypuff": [52, "a6636f1d8ce5d624508b50553d5d3e32c48ab6fe079e24b6f2ea8dc430d33cdc"],
	"assets/pokemon/anim/wigglytuff": [54, "4394595240ec2fd992ba5168efb17d31f92400677a97a7c74b89295abc086c78"],
	"assets/pokemon/anim/duskull": [68, "63993fe97be15004b8d4e1671e2f307bbf133ae512249c1da95ae2e07404b1e3"],
	"assets/pokemon/anim/dusclops": [50, "0f345820ca27647e58a6e1a135558ed725da148d3562803c707ae03d3d023e34"],
	"assets/pokemon/anim/dusknoir": [48, "e315c76d3e2c50361c6c3eaa198966e123409dee1648dc62909e497e7964b853"],
	"assets/pokemon/anim/snivy": [50, "63897dbf86bd474dbd8fcf938005eddc973028bf382749b52e5387de62a5012f"],
	"assets/pokemon/anim/servine": [48, "c569e97e9e7fde38d9d51ee19793de5004119cf70ba8a96086e4f49952e4131b"],
	"assets/pokemon/anim/serperior": [56, "b3b34842f05d75c49283bef5e335c32cd81a3aaa7ab84137076bf1accedd0f5b"],
	"assets/pokemon/anim/togepi": [54, "051604b3fcc221dd0b19dfb23cb4b92c6268ccca0c0afa2b8b5657ff3694abfe"],
	"assets/pokemon/anim/togetic": [56, "08f10fff44fe6ab8a99f991d0637a89a9ce5768822aaf4d192e2de0144b9487c"],
	"assets/pokemon/anim/togekiss": [74, "c54e5701802d528c8a9dc0cbc925897fceab8ac8c2b1279335b4de41dbf3e607"],
	"assets/pokemon/anim/magby": [48, "c3aabd7c6d5094d11efd1c395e1773a24d5ae8759178a50f1829f85d4dfc958f"],
	"assets/pokemon/anim/magmar": [52, "33631a8c8457c270378013ec82109b329724caf1e486ce8ef55ef5837154766a"],
	"assets/pokemon/anim/magmortar": [54, "cec0cf87b83d134270b22afeb23b1a7c7eb2db8acb7d2cd29b3188907444d156"],
	"assets/pokemon/anim/whismur": [68, "1537a7c947e46f088627a1ab12246048a500af9a77be3973695c7da0f9678b1f"],
	"assets/pokemon/anim/loudred": [64, "67a0d7e308fb00001d84a227aafaabfabdd592cab199004f8f2d8943246fe918"],
	"assets/pokemon/anim/exploud": [56, "68f5303faf7f4c00580c143d766296a4cdfb4421a33b0a6c91799bdbbb065122"],
	"assets/pokemon/anim/budew": [58, "0e0e906e5fa9cab04c6aa768ddc64d50d7d60bba385fde120467af279082b836"],
	"assets/pokemon/anim/roselia": [62, "7dd5c5f1b4eff5fb3c1a884650ba2bf573d9ab577697864c30cb458aa7f104bd"],
	"assets/pokemon/anim/roserade": [60, "4822ba2cc8a095ba657d5de37cbcfb31c11ee4d27fb7fdc8cf93ea3742437c8f"],
	"assets/pokemon/anim/litten": [62, "9456c45d50eb3e9bca9b37f636e738709b85cb999484b0fc41218c43697b309f"],
	"assets/pokemon/anim/torracat": [60, "81eee217b9f596037be7210eb73a961628ce1e697ecae341cf375fc22f509210"],
	"assets/pokemon/anim/incineroar": [62, "f41ee012c26d0cfd954e82a47d405aece45fe1ad693b4458db278961a92eff27"],
	"assets/pokemon/anim/aggron": [72, "2cb0c488f9ce22dbbd26d84b81297854fea34b749f57163f27a071bcfa16eed9"],
	"assets/pokemon/anim/aron": [48, "7c10df22fe568f13ecc75af65ead1309afe3403b08e61b31cc6cd416a84ec410"],
	"assets/pokemon/anim/crocalor": [52, "208ab6c562e630a4321dd247594168524f681457a08004dfefa58e4b85912184"],
	"assets/pokemon/anim/duosion": [68, "4563f21a19d7c7a9bd7a6ed8e510011f6e12e6b5b18a6cd85b524c7dc16c9c2a"],
	"assets/pokemon/anim/electabuzz": [56, "39d079de23a4ced7cd0dfe663e3e3ef1cec7f5d9e3e0dc5f4271a84f436fe332"],
	"assets/pokemon/anim/electivire": [52, "4e71c9613555374f25959aa501451f7d486a5cf45fb779f805b71d4a655a3d59"],
	"assets/pokemon/anim/elekid": [62, "cd5fec83f3f113ba804abed23e43c99192e7d03eb4322e1174d8cc053c0c66ff"],
	"assets/pokemon/anim/fearow": [72, "5a2e51a2b69392d25add3c29bf8a3fee38a80ec670f5cb00ab087124d26dcd1f"],
	"assets/pokemon/anim/floragato": [50, "872b86e4ca2160f54516a2dd58c39de87636a5014cac24509fa40ac321a76d78"],
	"assets/pokemon/anim/flygon": [48, "b43b09c17ec80ac10769446a69d95f5de70c0016aaf4e0c45a5aa5d8628f8c79"],
	"assets/pokemon/anim/fuecoco": [70, "e5fee65181069eb555edb85c2f68db28a7b79c2c328524be6f65d18231ff8e20"],
	"assets/pokemon/anim/lairon": [48, "590c7c27c9cb8929c763a8df57957c8627c805fc824517e670cc8863995c5619"],
	"assets/pokemon/anim/mamoswine": [64, "2c3c3f41c6087e2b1c01ce27d93aa19ad874a1fdcff41aaa42d8a253eb3ead43"],
	"assets/pokemon/anim/meowscarada": [46, "0c4819d5055a253b838313082e9af4b3b209413d33f7862ffe28a5774899bc46"],
	"assets/pokemon/anim/pawmi": [60, "0d6f2f266cc1d54c5ae104ba5d1a6903c2055af813309402a5e20143c8e33446"],
	"assets/pokemon/anim/pawmo": [54, "1fd4625f83ae19832c9c3c687dfab10b9c10c199db93b8d69c0734bf81834e32"],
	"assets/pokemon/anim/pawmot": [54, "8f9a9263af3b0c8e42097ffd51acef48eeefcf8ecea28d4415ed90e240ebb48a"],
	"assets/pokemon/anim/piloswine": [58, "f5a476fa0f59bec6f7810665b371e80baba5a3c4a710d7168cda9766cc508c32"],
	"assets/pokemon/anim/reuniclus": [60, "ab724e726a9131140d138479814ed0fa2f684f7b855f101f22e1cc6b443981c4"],
	"assets/pokemon/anim/skeledirge": [52, "074367852aa5c40d5c7db3fc1c0339f21bbe8779dad42128bc0d7cb133cc2926"],
	"assets/pokemon/anim/solosis": [58, "9a50d948b949cb19f143c5106e62373447306cbb5ff41f5898c7236386e3524a"],
	"assets/pokemon/anim/spearow": [66, "cf102d921f52f5e869c0e4ed8d33146e3b612a59f8b4c99e4fc327896a9a1c77"],
	"assets/pokemon/anim/sprigatito": [54, "d5a563bde8ab32988e01154bcc9fa6135e19fd2765860b02e7700f2b70eae52a"],
	"assets/pokemon/anim/swellow": [60, "5a9022c8edcd3aa77498cba3b75af34b976b37638001d295c425e8086cb0f25b"],
	"assets/pokemon/anim/swinub": [54, "167429890b39c1158e24dc1ae2bc87471cbe33903ec5c92339cd6a35460fa9ae"],
	"assets/pokemon/anim/taillow": [62, "3cc06b910371a1f4a9a32bb930f5fbe62e35617b18244776ae69d7659e366e01"],
	"assets/pokemon/anim/trapinch": [52, "103aa4827461b50559ad5aca8dece336c8df8175c01c4224e39cc08d83dfa623"],
	"assets/pokemon/anim/vibrava": [56, "785e7ec25f320f630b35dde78368f9031ca1fd80ef445aaa4a97bee0cc67b790"],
}

const GOLDENS = [
	"WAVES numbers wave1.json=1 wave12.json=12 wave01.json=1 wave.json=0 wave0.json=0 wavex.json=0 notes.json=0 wave1.json.import=0 Wave2.json=0 wave-3.json=0",
	"WAVES paths_all=[res://data/roster/wave1.json,res://data/roster/wave2.json] paths_1=[res://data/roster/wave1.json] paths_0=[] dir_files=[wave1.json,wave2.json]",
	"WAVES config_2 waves=[1,2] species=20 order=mareep,sewaddle,igglybuff,duskull,snivy,togepi,magby,whismur,budew,litten,sprigatito,solosis,spearow,taillow,elekid,trapinch,swinub,aron,pawmi,fuecoco hatch=20 all_species=20 wave1_species=10 none_species=0 none_valid=false",
	"CACHE before sprite2=res://assets/pokemon/aron.png sprite3=res://assets/pokemon/aron.png shadow2=res://assets/pokemon/aron_shadow.png portrait3=res://assets/portraits/aron.png anim2=res://assets/pokemon/anim/aron name2=Aron name3=Aron tier=Common color=a0a0a0",
	"CACHE after sprite2=res://assets/pokemon/lairon.png sprite3=res://assets/pokemon/aggron.png shadow2=res://assets/pokemon/lairon_shadow.png portrait3=res://assets/portraits/aggron.png anim2=res://assets/pokemon/anim/lairon name2=Lairon name3=Aggron tier=Epic color=927fff",
	"CACHE existing bulbasaur2=res://assets/pokemon/ivysaur.png pikachu2=Raichu pikachu_tier=Common omanyte3=Omastar",
	"CACHE all forms=60/30",
	"DATA species=20 forms=60 paths=242 missing=0 tiers=Common:5,Uncommon:3,Rare:7,Epic:4,Ultra:1 hatch=true not_ported=5 stage_types=2 dropped=5 clamps=0",
	"DATA wave1_overlap wave1_ids=30 wave2_ids=30 overlap=0 clash_w1_form_passes_validate=true",
	"SPECIES mareep wave=1 tier=Common types=ELECTRIC,FIELD,LIGHT names=Mareep/Flaaffy/Ampharos forms=mareep/flaffy/ampharos pac=MAREEP/FLAFFY/AMPHAROS hp=60 atk=5 def=2 spdef=2 speed=43 pp=100 range=2 ability=THUNDER_SHOCK/single power=30",
	"STARS mareep 2:hp=1.83,atk=1.80,def=1.00,spdef=1.00 3:hp=3.67,atk=3.60,def=1.00,spdef=1.00",
	"SPECIES sewaddle wave=1 tier=Uncommon types=GRASS,BUG names=Sewaddle/Swadloon/Leavanny forms=sewaddle/swadloon/leavanny pac=SEWADDLE/SWADLOON/LEAVANNY hp=60 atk=5 def=3 spdef=2 speed=54 pp=100 range=1 ability=MANTIS_BLADES/single power=30",
	"STARS sewaddle 2:hp=1.83,atk=2.20,def=2.00,spdef=1.50 3:hp=3.17,atk=4.60,def=2.67,spdef=3.00",
	"SPECIES igglybuff wave=1 tier=Uncommon types=NORMAL,FAIRY,BABY names=Igglybuff/Jigglypuff/Wigglytuff forms=igglybuff/jigglypuff/wigglytuff pac=IGGLYBUFF/JIGGLYPUFF/WIGGLYTUFF hp=65 atk=5 def=2 spdef=2 speed=39 pp=100 range=2 ability=SING/single power=0 status=paralysis status_ms=2000",
	"STARS igglybuff 2:hp=1.85,atk=2.00,def=2.00,spdef=2.00 3:hp=3.85,atk=3.80,def=3.00,spdef=3.00",
	"SPECIES duskull wave=1 tier=Uncommon types=DARK,GHOST names=Duskull/Dusclops/Dusknoir forms=duskull/dusclops/dusknoir pac=DUSKULL/DUSCLOPS/DUSKNOIR hp=70 atk=6 def=4 spdef=4 speed=39 pp=100 range=2 ability=SHADOW_BALL/single power=30",
	"STARS duskull 2:hp=2.00,atk=2.00,def=1.75,spdef=1.75 3:hp=3.14,atk=4.33,def=3.00,spdef=3.00",
	"SPECIES snivy wave=1 tier=Rare types=GRASS,FIELD names=Snivy/Servine/Serperior forms=snivy/servine/serperior pac=SNIVY/SERVINE/SERPERIOR hp=75 atk=6 def=2 spdef=2 speed=61 pp=100 range=3 ability=MAGICAL_LEAF/line power=10",
	"STARS snivy 2:hp=2.00,atk=2.00,def=1.00,spdef=1.00 3:hp=3.20,atk=4.50,def=1.00,spdef=1.00",
	"SPECIES togepi wave=1 tier=Rare types=FAIRY,NORMAL,BABY names=Togepi/Togetic/Togekiss forms=togepi/togetic/togekiss pac=TOGEPI/TOGETIC/TOGEKISS hp=80 atk=5 def=2 spdef=2 speed=51 pp=100 range=2 ability=WISH/heal power=30",
	"STARS togepi 2:hp=1.88,atk=2.00,def=1.00,spdef=1.00 3:hp=3.25,atk=4.80,def=1.00,spdef=1.00",
	"SPECIES magby wave=1 tier=Rare types=FIRE,HUMAN,BABY names=Magby/Magmar/Magmortar forms=magby/magmar/magmortar pac=MAGBY/MAGMAR/MAGMORTAR hp=80 atk=6 def=2 spdef=4 speed=52 pp=80 range=2 ability=FLAMETHROWER/line power=30",
	"STARS magby 2:hp=1.75,atk=2.50,def=2.00,spdef=1.50 3:hp=3.50,atk=4.67,def=3.00,spdef=2.00",
	"SPECIES whismur wave=1 tier=Rare types=NORMAL,SOUND names=Whismur/Loudred/Exploud forms=whismur/loudred/exploud pac=WHISMUR/LOUDRED/EXPLOUD hp=90 atk=6 def=2 spdef=2 speed=47 pp=90 range=2 ability=UPROAR/area power=15 radius=2 origin=self",
	"STARS whismur 2:hp=1.67,atk=2.33,def=2.00,spdef=2.00 3:hp=3.33,atk=4.00,def=3.00,spdef=3.00",
	"SPECIES budew wave=1 tier=Epic types=GRASS,POISON,BABY names=Budew/Roselia/Roserade forms=budew/roselia/roserade pac=BUDEW/ROSELIA/ROSERADE hp=90 atk=5 def=2 spdef=2 speed=54 pp=100 range=3 ability=PETAL_DANCE/single power=60",
	"STARS budew 2:hp=1.44,atk=3.00,def=2.00,spdef=2.00 3:hp=2.56,atk=5.00,def=3.00,spdef=3.00",
	"SPECIES litten wave=1 tier=Epic types=FIRE,DARK,FIELD names=Litten/Torracat/Incineroar forms=litten/torracat/incineroar pac=LITTEN/TORRACAT/INCINEROAR hp=95 atk=8 def=8 spdef=8 speed=44 pp=80 range=1 ability=DARKEST_LARIAT/single power=32",
	"STARS litten 2:hp=1.89,atk=1.88,def=1.50,spdef=1.50 3:hp=3.16,atk=3.75,def=2.00,spdef=2.00",
	"SPECIES sprigatito wave=2 tier=Common types=GRASS,FLORA,DARK names=Sprigatito/Floragato/Meowscarada forms=sprigatito/floragato/meowscarada pac=SPRIGATITO/FLORAGATO/MEOWSCARADA hp=55 atk=5 def=2 spdef=2 speed=63 pp=100 range=2 ability=FLOWER_TRICK/area power=15 radius=1 origin=target",
	"STARS sprigatito 2:hp=1.91,atk=1.60,def=1.50,spdef=1.50 3:hp=3.27,atk=3.80,def=2.00,spdef=2.00",
	"SPECIES solosis wave=2 tier=Ultra types=PSYCHIC,AMORPHOUS names=Solosis/Duosion/Reuniclus forms=solosis/duosion/reuniclus pac=SOLOSIS/DUOSION/REUNICLUS hp=100 atk=6 def=4 spdef=5 speed=35 pp=90 range=2 ability=PSYCHIC/area power=40 radius=1 origin=target",
	"STARS solosis 2:hp=2.00,atk=1.67,def=1.50,spdef=1.40 3:hp=3.00,atk=3.33,def=2.00,spdef=2.00",
	"SPECIES spearow wave=2 tier=Common types=FLYING names=Spearow/Fearow/Fearow forms=spearow/fearow/fearow pac=SPEAROW/FEAROW hp=50 atk=4 def=2 spdef=2 speed=57 pp=100 range=1 ability=PECK/single power=10",
	"STARS spearow 2:hp=2.40,atk=2.00,def=2.00,spdef=2.00 3:hp=2.40,atk=2.00,def=2.00,spdef=2.00",
	"SPECIES taillow wave=2 tier=Rare types=FLYING names=Taillow/Swellow/Swellow forms=taillow/swellow/swellow pac=TAILLOW/SWELLOW hp=70 atk=7 def=6 spdef=5 speed=80 pp=80 range=1 ability=AIR_SLASH/single power=25",
	"STARS taillow 2:hp=2.43,atk=2.29,def=1.83,spdef=1.80 3:hp=2.43,atk=2.29,def=1.83,spdef=1.80",
	"SPECIES elekid wave=2 tier=Epic types=ELECTRIC,BABY names=Elekid/Electabuzz/Electivire forms=elekid/electabuzz/electivire pac=ELEKID/ELECTABUZZ/ELECTIVIRE hp=110 atk=5 def=8 spdef=8 speed=55 pp=100 range=1 ability=SHOCKWAVE/area power=30 radius=2 origin=self",
	"STARS elekid 2:hp=1.73,atk=3.00,def=1.50,spdef=1.50 3:hp=3.18,atk=5.20,def=2.00,spdef=2.00",
	"SPECIES trapinch wave=2 tier=Rare types=BUG,GROUND names=Trapinch/Vibrava/Flygon forms=trapinch/vibrava/flygon pac=TRAPINCH/VIBRAVA/FLYGON hp=70 atk=7 def=2 spdef=2 speed=57 pp=100 range=1 ability=DRAGON_TAIL/single power=30",
	"STARS trapinch 2:hp=1.71,atk=1.71,def=2.50,spdef=2.50 3:hp=2.71,atk=3.29,def=4.00,spdef=4.00",
	"SPECIES swinub wave=2 tier=Common types=GROUND names=Swinub/Piloswine/Mamoswine forms=swinub/piloswine/mamoswine pac=SWINUB/PILOSWINE/MAMOSWINE hp=65 atk=4 def=5 spdef=3 speed=51 pp=100 range=1 ability=ICICLE_CRASH/area power=20 radius=1 origin=target",
	"STARS swinub 2:hp=1.85,atk=2.00,def=1.60,spdef=2.00 3:hp=3.08,atk=3.25,def=3.20,spdef=4.00",
	"SPECIES aron wave=2 tier=Common types=MONSTER,ROCK names=Aron/Lairon/Aggron forms=aron/lairon/aggron pac=ARON/LAIRON/AGGRON hp=60 atk=4 def=4 spdef=4 speed=41 pp=100 range=1 ability=HEAVY_SLAM/area power=15 radius=1 origin=self",
	"STARS aron 2:hp=1.67,atk=2.25,def=2.00,spdef=1.50 3:hp=2.83,atk=5.00,def=3.00,spdef=2.50",
	"SPECIES pawmi wave=2 tier=Rare types=ELECTRIC,FIGHTING names=Pawmi/Pawmo/Pawmot forms=pawmi/pawmo/pawmot pac=PAWMI/PAWMO/PAWMOT hp=80 atk=6 def=6 spdef=6 speed=59 pp=100 range=1 ability=DOUBLE_SHOCK/single power=50",
	"STARS pawmi 2:hp=1.88,atk=2.17,def=1.33,spdef=1.33 3:hp=3.00,atk=5.17,def=1.67,spdef=1.67",
	"SPECIES fuecoco wave=2 tier=Epic types=FIRE,SOUND,GHOST names=Fuecoco/Crocalor/Skeledirge forms=fuecoco/crocalor/skeledirge pac=FUECOCO/CROCALOR/SKELEDIRGE hp=110 atk=5 def=4 spdef=2 speed=46 pp=80 range=3 ability=TORCH_SONG/area power=14 radius=8 origin=self",
	"STARS fuecoco 2:hp=1.55,atk=2.60,def=1.50,spdef=2.00 3:hp=3.18,atk=4.80,def=2.00,spdef=3.00",
	"FRAMES mareep n=46 sha=da5312d019c2460f7e51cb606446f8acfd593736f223ac72a884857372d9068a",
	"FRAMES flaffy n=52 sha=a9a7e2401b30d66f014bd82b9c57a66c00fc99337763e8988ab9d096c23391b3",
	"FRAMES ampharos n=52 sha=1ec378cf1215cccef6508decb1637d003d97e35944a4da16dbadf6554004c521",
	"FRAMES sewaddle n=54 sha=8c49f79789700780dbf15e38b3d4fb8e467dca72e12a806b81850c45accb8ab5",
	"FRAMES swadloon n=48 sha=eca58e9b23d08981410b8cecbdd642d98131ec9c1842518ea7621da13becbf54",
	"FRAMES leavanny n=48 sha=96e22b7432eef83c1c21a6b5f2981dd7f3c21ffac9d08989a741d096dcbe9df1",
	"FRAMES igglybuff n=46 sha=34fa6d7ff5ccbb4377686b15f1ec386362228a00b5c47b1786e77372373f36fd",
	"FRAMES jigglypuff n=52 sha=a6636f1d8ce5d624508b50553d5d3e32c48ab6fe079e24b6f2ea8dc430d33cdc",
	"FRAMES wigglytuff n=54 sha=4394595240ec2fd992ba5168efb17d31f92400677a97a7c74b89295abc086c78",
	"FRAMES duskull n=68 sha=63993fe97be15004b8d4e1671e2f307bbf133ae512249c1da95ae2e07404b1e3",
	"FRAMES dusclops n=50 sha=0f345820ca27647e58a6e1a135558ed725da148d3562803c707ae03d3d023e34",
	"FRAMES dusknoir n=48 sha=e315c76d3e2c50361c6c3eaa198966e123409dee1648dc62909e497e7964b853",
	"FRAMES snivy n=50 sha=63897dbf86bd474dbd8fcf938005eddc973028bf382749b52e5387de62a5012f",
	"FRAMES servine n=48 sha=c569e97e9e7fde38d9d51ee19793de5004119cf70ba8a96086e4f49952e4131b",
	"FRAMES serperior n=56 sha=b3b34842f05d75c49283bef5e335c32cd81a3aaa7ab84137076bf1accedd0f5b",
	"FRAMES togepi n=54 sha=051604b3fcc221dd0b19dfb23cb4b92c6268ccca0c0afa2b8b5657ff3694abfe",
	"FRAMES togetic n=56 sha=08f10fff44fe6ab8a99f991d0637a89a9ce5768822aaf4d192e2de0144b9487c",
	"FRAMES togekiss n=74 sha=c54e5701802d528c8a9dc0cbc925897fceab8ac8c2b1279335b4de41dbf3e607",
	"FRAMES magby n=48 sha=c3aabd7c6d5094d11efd1c395e1773a24d5ae8759178a50f1829f85d4dfc958f",
	"FRAMES magmar n=52 sha=33631a8c8457c270378013ec82109b329724caf1e486ce8ef55ef5837154766a",
	"FRAMES magmortar n=54 sha=cec0cf87b83d134270b22afeb23b1a7c7eb2db8acb7d2cd29b3188907444d156",
	"FRAMES whismur n=68 sha=1537a7c947e46f088627a1ab12246048a500af9a77be3973695c7da0f9678b1f",
	"FRAMES loudred n=64 sha=67a0d7e308fb00001d84a227aafaabfabdd592cab199004f8f2d8943246fe918",
	"FRAMES exploud n=56 sha=68f5303faf7f4c00580c143d766296a4cdfb4421a33b0a6c91799bdbbb065122",
	"FRAMES budew n=58 sha=0e0e906e5fa9cab04c6aa768ddc64d50d7d60bba385fde120467af279082b836",
	"FRAMES roselia n=62 sha=7dd5c5f1b4eff5fb3c1a884650ba2bf573d9ab577697864c30cb458aa7f104bd",
	"FRAMES roserade n=60 sha=4822ba2cc8a095ba657d5de37cbcfb31c11ee4d27fb7fdc8cf93ea3742437c8f",
	"FRAMES litten n=62 sha=9456c45d50eb3e9bca9b37f636e738709b85cb999484b0fc41218c43697b309f",
	"FRAMES torracat n=60 sha=81eee217b9f596037be7210eb73a961628ce1e697ecae341cf375fc22f509210",
	"FRAMES incineroar n=62 sha=f41ee012c26d0cfd954e82a47d405aece45fe1ad693b4458db278961a92eff27",
	"FRAMES sprigatito n=54 sha=d5a563bde8ab32988e01154bcc9fa6135e19fd2765860b02e7700f2b70eae52a",
	"FRAMES floragato n=50 sha=872b86e4ca2160f54516a2dd58c39de87636a5014cac24509fa40ac321a76d78",
	"FRAMES meowscarada n=46 sha=0c4819d5055a253b838313082e9af4b3b209413d33f7862ffe28a5774899bc46",
	"FRAMES solosis n=58 sha=9a50d948b949cb19f143c5106e62373447306cbb5ff41f5898c7236386e3524a",
	"FRAMES duosion n=68 sha=4563f21a19d7c7a9bd7a6ed8e510011f6e12e6b5b18a6cd85b524c7dc16c9c2a",
	"FRAMES reuniclus n=60 sha=ab724e726a9131140d138479814ed0fa2f684f7b855f101f22e1cc6b443981c4",
	"FRAMES spearow n=66 sha=cf102d921f52f5e869c0e4ed8d33146e3b612a59f8b4c99e4fc327896a9a1c77",
	"FRAMES fearow n=72 sha=5a2e51a2b69392d25add3c29bf8a3fee38a80ec670f5cb00ab087124d26dcd1f",
	"FRAMES fearow n=72 sha=5a2e51a2b69392d25add3c29bf8a3fee38a80ec670f5cb00ab087124d26dcd1f",
	"FRAMES taillow n=62 sha=3cc06b910371a1f4a9a32bb930f5fbe62e35617b18244776ae69d7659e366e01",
	"FRAMES swellow n=60 sha=5a9022c8edcd3aa77498cba3b75af34b976b37638001d295c425e8086cb0f25b",
	"FRAMES swellow n=60 sha=5a9022c8edcd3aa77498cba3b75af34b976b37638001d295c425e8086cb0f25b",
	"FRAMES elekid n=62 sha=cd5fec83f3f113ba804abed23e43c99192e7d03eb4322e1174d8cc053c0c66ff",
	"FRAMES electabuzz n=56 sha=39d079de23a4ced7cd0dfe663e3e3ef1cec7f5d9e3e0dc5f4271a84f436fe332",
	"FRAMES electivire n=52 sha=4e71c9613555374f25959aa501451f7d486a5cf45fb779f805b71d4a655a3d59",
	"FRAMES trapinch n=52 sha=103aa4827461b50559ad5aca8dece336c8df8175c01c4224e39cc08d83dfa623",
	"FRAMES vibrava n=56 sha=785e7ec25f320f630b35dde78368f9031ca1fd80ef445aaa4a97bee0cc67b790",
	"FRAMES flygon n=48 sha=b43b09c17ec80ac10769446a69d95f5de70c0016aaf4e0c45a5aa5d8628f8c79",
	"FRAMES swinub n=54 sha=167429890b39c1158e24dc1ae2bc87471cbe33903ec5c92339cd6a35460fa9ae",
	"FRAMES piloswine n=58 sha=f5a476fa0f59bec6f7810665b371e80baba5a3c4a710d7168cda9766cc508c32",
	"FRAMES mamoswine n=64 sha=2c3c3f41c6087e2b1c01ce27d93aa19ad874a1fdcff41aaa42d8a253eb3ead43",
	"FRAMES aron n=48 sha=7c10df22fe568f13ecc75af65ead1309afe3403b08e61b31cc6cd416a84ec410",
	"FRAMES lairon n=48 sha=590c7c27c9cb8929c763a8df57957c8627c805fc824517e670cc8863995c5619",
	"FRAMES aggron n=72 sha=2cb0c488f9ce22dbbd26d84b81297854fea34b749f57163f27a071bcfa16eed9",
	"FRAMES pawmi n=60 sha=0d6f2f266cc1d54c5ae104ba5d1a6903c2055af813309402a5e20143c8e33446",
	"FRAMES pawmo n=54 sha=1fd4625f83ae19832c9c3c687dfab10b9c10c199db93b8d69c0734bf81834e32",
	"FRAMES pawmot n=54 sha=8f9a9263af3b0c8e42097ffd51acef48eeefcf8ecea28d4415ed90e240ebb48a",
	"FRAMES fuecoco n=70 sha=e5fee65181069eb555edb85c2f68db28a7b79c2c328524be6f65d18231ff8e20",
	"FRAMES crocalor n=52 sha=208ab6c562e630a4321dd247594168524f681457a08004dfefa58e4b85912184",
	"FRAMES skeledirge n=52 sha=074367852aa5c40d5c7db3fc1c0339f21bbe8779dad42128bc0d7cb133cc2926",
	"FRAMES total=3402",
	"VALIDATE wave fresh=true version=false wave0=false order_short=false order_unknown=false tier=false names2=false form0=false types_empty=false combat_key=false ability_type=false star_below_1=false star3_below_2=false star_missing=false",
	"VALIDATE config fresh=true empty=false clash_species=false clash_form=false clash_evo=false clash_egg=false order_size=false hatch_unknown=false missing_keys=false",
	"INJECT economy before=22 after=42 fresh=22 sprigatito=Common elekid=Epic solosis=Ultra mareep=Common pikachu=Common",
	"INJECT types before=22 after=42 fresh=22 sprigatito=GRASS,FLORA,DARK solosis=PSYCHIC,AMORPHOUS trapinch=BUG,GROUND mareep=ELECTRIC,FIELD,LIGHT",
	"INJECT evolution before=18/19/18 after=38/39/38 no_merge=4 valid=true fuecoco_names=Fuecoco/Crocalor/Skeledirge fuecoco_forms=fuecoco/crocalor/skeledirge spearow_names=Spearow/Fearow/Fearow merge_valid=true",
	"INJECT merge names=38 aron=Aron/Lairon/Aggron empty_untouched=true",
	"INJECT hatch before=18 after=38 last=fuecoco tiers=38 elekid=Epic valid=true fresh=18",
	"INJECT species before=22 after=42 no_merge=0 pawmi_pp=100",
	"COMBAT mareep 1:hp=60,atk=5,def=2,spdef=2,speed=43,range=2,pp=100 2:hp=110,atk=9,def=2,spdef=2,speed=43,range=2,pp=100 3:hp=220,atk=18,def=2,spdef=2,speed=43,range=2,pp=100",
	"COMBAT sewaddle 1:hp=60,atk=5,def=3,spdef=2,speed=54,range=1,pp=100 2:hp=110,atk=11,def=6,spdef=3,speed=54,range=1,pp=100 3:hp=190,atk=23,def=8,spdef=6,speed=54,range=1,pp=100",
	"COMBAT igglybuff 1:hp=65,atk=5,def=2,spdef=2,speed=39,range=2,pp=100 2:hp=120,atk=10,def=4,spdef=4,speed=39,range=2,pp=100 3:hp=250,atk=19,def=6,spdef=6,speed=39,range=2,pp=100",
	"COMBAT duskull 1:hp=70,atk=6,def=4,spdef=4,speed=39,range=2,pp=100 2:hp=140,atk=12,def=7,spdef=7,speed=39,range=2,pp=100 3:hp=220,atk=26,def=12,spdef=12,speed=39,range=2,pp=100",
	"COMBAT snivy 1:hp=75,atk=6,def=2,spdef=2,speed=61,range=3,pp=100 2:hp=150,atk=12,def=2,spdef=2,speed=61,range=3,pp=100 3:hp=240,atk=27,def=2,spdef=2,speed=61,range=3,pp=100",
	"COMBAT togepi 1:hp=80,atk=5,def=2,spdef=2,speed=51,range=2,pp=100 2:hp=150,atk=10,def=2,spdef=2,speed=51,range=2,pp=100 3:hp=260,atk=24,def=2,spdef=2,speed=51,range=2,pp=100",
	"COMBAT magby 1:hp=80,atk=6,def=2,spdef=4,speed=52,range=2,pp=80 2:hp=140,atk=15,def=4,spdef=6,speed=52,range=2,pp=80 3:hp=280,atk=28,def=6,spdef=8,speed=52,range=2,pp=80",
	"COMBAT whismur 1:hp=90,atk=6,def=2,spdef=2,speed=47,range=2,pp=90 2:hp=150,atk=14,def=4,spdef=4,speed=47,range=2,pp=90 3:hp=300,atk=24,def=6,spdef=6,speed=47,range=2,pp=90",
	"COMBAT budew 1:hp=90,atk=5,def=2,spdef=2,speed=54,range=3,pp=100 2:hp=130,atk=15,def=4,spdef=4,speed=54,range=3,pp=100 3:hp=230,atk=25,def=6,spdef=6,speed=54,range=3,pp=100",
	"COMBAT litten 1:hp=95,atk=8,def=8,spdef=8,speed=44,range=1,pp=80 2:hp=180,atk=15,def=12,spdef=12,speed=44,range=1,pp=80 3:hp=300,atk=30,def=16,spdef=16,speed=44,range=1,pp=80",
	"COMBAT sprigatito 1:hp=55,atk=5,def=2,spdef=2,speed=63,range=2,pp=100 2:hp=105,atk=8,def=3,spdef=3,speed=63,range=2,pp=100 3:hp=180,atk=19,def=4,spdef=4,speed=63,range=2,pp=100",
	"COMBAT solosis 1:hp=100,atk=6,def=4,spdef=5,speed=35,range=2,pp=90 2:hp=200,atk=10,def=6,spdef=7,speed=35,range=2,pp=90 3:hp=300,atk=20,def=8,spdef=10,speed=35,range=2,pp=90",
	"COMBAT spearow 1:hp=50,atk=4,def=2,spdef=2,speed=57,range=1,pp=100 2:hp=120,atk=8,def=4,spdef=4,speed=57,range=1,pp=100 3:hp=120,atk=8,def=4,spdef=4,speed=57,range=1,pp=100",
	"COMBAT taillow 1:hp=70,atk=7,def=6,spdef=5,speed=80,range=1,pp=80 2:hp=170,atk=16,def=11,spdef=9,speed=80,range=1,pp=80 3:hp=170,atk=16,def=11,spdef=9,speed=80,range=1,pp=80",
	"COMBAT elekid 1:hp=110,atk=5,def=8,spdef=8,speed=55,range=1,pp=100 2:hp=190,atk=15,def=12,spdef=12,speed=55,range=1,pp=100 3:hp=350,atk=26,def=16,spdef=16,speed=55,range=1,pp=100",
	"COMBAT trapinch 1:hp=70,atk=7,def=2,spdef=2,speed=57,range=1,pp=100 2:hp=120,atk=12,def=5,spdef=5,speed=57,range=1,pp=100 3:hp=190,atk=23,def=8,spdef=8,speed=57,range=1,pp=100",
	"COMBAT swinub 1:hp=65,atk=4,def=5,spdef=3,speed=51,range=1,pp=100 2:hp=120,atk=8,def=8,spdef=6,speed=51,range=1,pp=100 3:hp=200,atk=13,def=16,spdef=12,speed=51,range=1,pp=100",
	"COMBAT aron 1:hp=60,atk=4,def=4,spdef=4,speed=41,range=1,pp=100 2:hp=100,atk=9,def=8,spdef=6,speed=41,range=1,pp=100 3:hp=170,atk=20,def=12,spdef=10,speed=41,range=1,pp=100",
	"COMBAT pawmi 1:hp=80,atk=6,def=6,spdef=6,speed=59,range=1,pp=100 2:hp=150,atk=13,def=8,spdef=8,speed=59,range=1,pp=100 3:hp=240,atk=31,def=10,spdef=10,speed=59,range=1,pp=100",
	"COMBAT fuecoco 1:hp=110,atk=5,def=4,spdef=2,speed=46,range=3,pp=80 2:hp=171,atk=13,def=6,spdef=4,speed=46,range=3,pp=80 3:hp=350,atk=24,def=8,spdef=6,speed=46,range=3,pp=80",
	"DUEL mareep result=LOSS time=6860 hp0=0 hp1=95 casts=1 first_cast=6200 first_cast_damage=25 first_cast_heal=0",
	"DUEL sewaddle result=LOSS time=7620 hp0=0 hp1=93 casts=1 first_cast=6000 first_cast_damage=23 first_cast_heal=0",
	"DUEL igglybuff result=LOSS time=8380 hp0=0 hp1=116 casts=1 first_cast=6400 first_cast_damage=0 first_cast_heal=0",
	"DUEL duskull result=LOSS time=6860 hp0=0 hp1=90 casts=1 first_cast=6400 first_cast_damage=25 first_cast_heal=0",
	"DUEL snivy result=LOSS time=6860 hp0=0 hp1=102 casts=1 first_cast=6300 first_cast_damage=8 first_cast_heal=0",
	"DUEL togepi result=LOSS time=10180 hp0=0 hp1=104 casts=1 first_cast=5800 first_cast_damage=0 first_cast_heal=30",
	"DUEL magby result=LOSS time=7820 hp0=0 hp1=85 casts=1 first_cast=4620 first_cast_damage=25 first_cast_heal=0",
	"DUEL whismur result=LOSS time=7820 hp0=0 hp1=80 casts=1 first_cast=6000 first_cast_damage=25 first_cast_heal=0",
	"DUEL budew result=WIN time=13020 hp0=8 hp1=0 casts=2 first_cast=5600 first_cast_damage=50 first_cast_heal=0",
	"DUEL litten result=LOSS time=13720 hp0=0 hp1=49 casts=2 first_cast=5380 first_cast_damage=25 first_cast_heal=0",
	"DUEL sprigatito result=LOSS time=6860 hp0=0 hp1=91 casts=1 first_cast=6180 first_cast_damage=25 first_cast_heal=0",
	"DUEL solosis result=LOSS time=10520 hp0=0 hp1=41 casts=1 first_cast=5420 first_cast_damage=64 first_cast_heal=0",
	"DUEL spearow result=LOSS time=6640 hp0=0 hp1=117 casts=1 first_cast=5880 first_cast_damage=8 first_cast_heal=0",
	"DUEL taillow result=LOSS time=8840 hp0=0 hp1=70 casts=2 first_cast=4060 first_cast_damage=19 first_cast_heal=0",
	"DUEL elekid result=LOSS time=14940 hp0=0 hp1=8 casts=2 first_cast=6000 first_cast_damage=48 first_cast_heal=0",
	"DUEL trapinch result=LOSS time=7820 hp0=0 hp1=87 casts=1 first_cast=5880 first_cast_damage=23 first_cast_heal=0",
	"DUEL swinub result=LOSS time=7620 hp0=0 hp1=90 casts=1 first_cast=6200 first_cast_damage=32 first_cast_heal=0",
	"DUEL aron result=LOSS time=7620 hp0=0 hp1=97 casts=1 first_cast=6740 first_cast_damage=25 first_cast_heal=0",
	"DUEL pawmi result=LOSS time=8840 hp0=0 hp1=65 casts=1 first_cast=5780 first_cast_damage=38 first_cast_heal=0",
	"DUEL fuecoco result=LOSS time=11360 hp0=0 hp1=58 casts=2 first_cast=4860 first_cast_damage=23 first_cast_heal=0",
	"SHOP pool species=38 Common:13/351 Uncommon:7/154 Rare:10/180 Epic:5/70 Ultra:3/30 wave_costs=mareep=1,sewaddle=2,igglybuff=2,duskull=2,snivy=3,togepi=3,magby=3,whismur=3,budew=4,litten=4,sprigatito=1,solosis=5,spearow=1,taillow=3,elekid=4,trapinch=3,swinub=1,aron=1,pawmi=3,fuecoco=4",
	"SHOP rolls L2=[litwick,zubat,pikachu,aron,pikachu,mareep | aron,caterpie,pikachu,azurill,litwick,squirtle | caterpie,caterpie,spearow,swinub,spearow,squirtle | swinub,mareep,zubat,swinub,caterpie,aron] L4=[spearow,charmander,taillow,azurill,geodude,trapinch | omanyte,litwick,duskull,aron,horsea,igglybuff | igglybuff,machop,charmander,pikachu,larvitar,duskull | geodude,snivy,sprigatito,sewaddle,togepi,machop] L6=[duskull,machop,taillow,horsea,abra,squirtle | machop,igglybuff,larvitar,whismur,charmander,litten | machop,sewaddle,omanyte,treecko,magby,togepi | horsea,whismur,bulbasaur,treecko,horsea,litten] L9=[taillow,trapinch,abra,fuecoco,squirtle,trapinch | zubat,omanyte,gible,fuecoco,togepi,fuecoco | larvitar,duskull,whismur,machop,togepi,elekid | whismur,magby,abra,abra,gible,timburr]",
	"SHOP share level6 rolls=200 offers=1200 wave=595",
	"MERGE aron grants=[aron,aron#1,aron,aron#1,aron#2,aron#1,aron#2,aron#3,aron] units=aron@0,0*3'Aggron' pool=27",
	"MERGE plain_names grants=[spearow,spearow#1,spearow] units=spearow@0,0*2'Spearow'",
	"EGGS draws charmander,whismur,budew,fuecoco,horsea,duskull,litten,litwick,togepi,aron,zubat,squirtle,igglybuff,treecko,larvitar,sprigatito,mareep,solosis,gible,abra,pikachu,spearow,pawmi,taillow,magby,elekid,omanyte,azurill,caterpie,swinub",
	"EGGS created=[egg>machop,egg#1>gastly,egg#2>snivy] make_unit=elekid'Elekid'Epic*1",
	"SYNERGY counts AMORPHOUS=1 BABY=1 BUG=1 DARK=1 ELECTRIC=3 FIELD=1 FIGHTING=1 FIRE=1 FLORA=2 FLYING=3 GHOST=1 GRASS=2 GROUND=2 HUMAN=1 LIGHT=1 MONSTER=1 POISON=2 PSYCHIC=2 ROCK=1 SOUND=2",
	"SYNERGY grass=2 berry_trees=3 golden=false babies=1 baby_tier_counts=elekid plain_grass=1",
	"DETAIL mareep*1 name='Mareep' rarity=Common color=a0a0a0 stars=1 stages=3 types=ELECTRIC,FIELD,LIGHT hp=60/60 pp=0/100 stats=DEF=2/2,ATK=5/5,CRIT_CHANCE=12%/12,AP=0/0,RANGE=2/2,SPE_DEF=2/2,SPEED=43/43,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Thunder Shock' desc='Deals 30 special damage to the target. Scales with AP.'",
	"DETAIL mareep*2 name='Flaaffy' rarity=Common color=a0a0a0 stars=2 stages=3 types=ELECTRIC,FIELD,LIGHT hp=110/110 pp=0/100 stats=DEF=2/2,ATK=9/5,CRIT_CHANCE=12%/12,AP=0/0,RANGE=2/2,SPE_DEF=2/2,SPEED=43/43,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Thunder Shock' desc='Deals 30 special damage to the target. Scales with AP.'",
	"DETAIL mareep*3 name='Ampharos' rarity=Common color=a0a0a0 stars=3 stages=3 types=ELECTRIC,FIELD,LIGHT hp=220/220 pp=0/100 stats=DEF=2/2,ATK=18/5,CRIT_CHANCE=12%/12,AP=0/0,RANGE=2/2,SPE_DEF=2/2,SPEED=43/43,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Thunder Shock' desc='Deals 30 special damage to the target. Scales with AP.'",
	"DETAIL sewaddle*1 name='Sewaddle' rarity=Uncommon color=3bc95e stars=1 stages=3 types=GRASS,BUG hp=60/60 pp=0/100 stats=DEF=3/3,ATK=5/5,CRIT_CHANCE=12%/12,AP=0/0,RANGE=1/1,SPE_DEF=2/2,SPEED=54/54,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Mantis Blades' desc='Deals 30 special damage to the target. Scales with AP.'",
	"DETAIL sewaddle*2 name='Swadloon' rarity=Uncommon color=3bc95e stars=2 stages=3 types=GRASS,BUG hp=110/110 pp=0/100 stats=DEF=6/3,ATK=11/5,CRIT_CHANCE=12%/12,AP=0/0,RANGE=1/1,SPE_DEF=3/2,SPEED=54/54,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Mantis Blades' desc='Deals 30 special damage to the target. Scales with AP.'",
	"DETAIL sewaddle*3 name='Leavanny' rarity=Uncommon color=3bc95e stars=3 stages=3 types=GRASS,BUG hp=190/190 pp=0/100 stats=DEF=8/3,ATK=23/5,CRIT_CHANCE=12%/12,AP=0/0,RANGE=1/1,SPE_DEF=6/2,SPEED=54/54,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Mantis Blades' desc='Deals 30 special damage to the target. Scales with AP.'",
	"DETAIL igglybuff*1 name='Igglybuff' rarity=Uncommon color=3bc95e stars=1 stages=3 types=NORMAL,FAIRY,BABY hp=65/65 pp=0/100 stats=DEF=2/2,ATK=5/5,CRIT_CHANCE=12%/12,AP=0/0,RANGE=2/2,SPE_DEF=2/2,SPEED=39/39,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Sing' desc='Deals 0 special damage to the target. Paralyses the target for 2 s (halves its speed). Scales with AP.'",
	"DETAIL igglybuff*2 name='Jigglypuff' rarity=Uncommon color=3bc95e stars=2 stages=3 types=NORMAL,FAIRY,BABY hp=120/120 pp=0/100 stats=DEF=4/2,ATK=10/5,CRIT_CHANCE=12%/12,AP=0/0,RANGE=2/2,SPE_DEF=4/2,SPEED=39/39,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Sing' desc='Deals 0 special damage to the target. Paralyses the target for 2 s (halves its speed). Scales with AP.'",
	"DETAIL igglybuff*3 name='Wigglytuff' rarity=Uncommon color=3bc95e stars=3 stages=3 types=NORMAL,FAIRY,BABY hp=250/250 pp=0/100 stats=DEF=6/2,ATK=19/5,CRIT_CHANCE=12%/12,AP=0/0,RANGE=2/2,SPE_DEF=6/2,SPEED=39/39,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Sing' desc='Deals 0 special damage to the target. Paralyses the target for 2 s (halves its speed). Scales with AP.'",
	"DETAIL duskull*1 name='Duskull' rarity=Uncommon color=3bc95e stars=1 stages=3 types=DARK,GHOST hp=70/70 pp=0/100 stats=DEF=4/4,ATK=6/6,CRIT_CHANCE=12%/12,AP=0/0,RANGE=2/2,SPE_DEF=4/4,SPEED=39/39,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Shadow Ball' desc='Deals 30 special damage to the target. Scales with AP.'",
	"DETAIL duskull*2 name='Dusclops' rarity=Uncommon color=3bc95e stars=2 stages=3 types=DARK,GHOST hp=140/140 pp=0/100 stats=DEF=7/4,ATK=12/6,CRIT_CHANCE=12%/12,AP=0/0,RANGE=2/2,SPE_DEF=7/4,SPEED=39/39,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Shadow Ball' desc='Deals 30 special damage to the target. Scales with AP.'",
	"DETAIL duskull*3 name='Dusknoir' rarity=Uncommon color=3bc95e stars=3 stages=3 types=DARK,GHOST hp=220/220 pp=0/100 stats=DEF=12/4,ATK=26/6,CRIT_CHANCE=12%/12,AP=0/0,RANGE=2/2,SPE_DEF=12/4,SPEED=39/39,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Shadow Ball' desc='Deals 30 special damage to the target. Scales with AP.'",
	"DETAIL snivy*1 name='Snivy' rarity=Rare color=41bfcc stars=1 stages=3 types=GRASS,FIELD hp=75/75 pp=0/100 stats=DEF=2/2,ATK=6/6,CRIT_CHANCE=12%/12,AP=0/0,RANGE=3/3,SPE_DEF=2/2,SPEED=61/61,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Magical Leaf' desc='Deals 10 special damage to every enemy in a line toward the target. Scales with AP.'",
	"DETAIL snivy*2 name='Servine' rarity=Rare color=41bfcc stars=2 stages=3 types=GRASS,FIELD hp=150/150 pp=0/100 stats=DEF=2/2,ATK=12/6,CRIT_CHANCE=12%/12,AP=0/0,RANGE=3/3,SPE_DEF=2/2,SPEED=61/61,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Magical Leaf' desc='Deals 10 special damage to every enemy in a line toward the target. Scales with AP.'",
	"DETAIL snivy*3 name='Serperior' rarity=Rare color=41bfcc stars=3 stages=3 types=GRASS,FIELD hp=240/240 pp=0/100 stats=DEF=2/2,ATK=27/6,CRIT_CHANCE=12%/12,AP=0/0,RANGE=3/3,SPE_DEF=2/2,SPEED=61/61,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Magical Leaf' desc='Deals 10 special damage to every enemy in a line toward the target. Scales with AP.'",
	"DETAIL togepi*1 name='Togepi' rarity=Rare color=41bfcc stars=1 stages=3 types=FAIRY,NORMAL,BABY hp=80/80 pp=0/100 stats=DEF=2/2,ATK=5/5,CRIT_CHANCE=12%/12,AP=0/0,RANGE=2/2,SPE_DEF=2/2,SPEED=51/51,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Wish' desc=''",
	"DETAIL togepi*2 name='Togetic' rarity=Rare color=41bfcc stars=2 stages=3 types=FAIRY,NORMAL,BABY hp=150/150 pp=0/100 stats=DEF=2/2,ATK=10/5,CRIT_CHANCE=12%/12,AP=0/0,RANGE=2/2,SPE_DEF=2/2,SPEED=51/51,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Wish' desc=''",
	"DETAIL togepi*3 name='Togekiss' rarity=Rare color=41bfcc stars=3 stages=3 types=FAIRY,NORMAL,BABY hp=260/260 pp=0/100 stats=DEF=2/2,ATK=24/5,CRIT_CHANCE=12%/12,AP=0/0,RANGE=2/2,SPE_DEF=2/2,SPEED=51/51,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Wish' desc=''",
	"DETAIL magby*1 name='Magby' rarity=Rare color=41bfcc stars=1 stages=3 types=FIRE,HUMAN,BABY hp=80/80 pp=0/80 stats=DEF=2/2,ATK=6/6,CRIT_CHANCE=12%/12,AP=0/0,RANGE=2/2,SPE_DEF=4/4,SPEED=52/52,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Flamethrower' desc='Deals 30 special damage to every enemy in a line toward the target. Scales with AP.'",
	"DETAIL magby*2 name='Magmar' rarity=Rare color=41bfcc stars=2 stages=3 types=FIRE,HUMAN,BABY hp=140/140 pp=0/80 stats=DEF=4/2,ATK=15/6,CRIT_CHANCE=12%/12,AP=0/0,RANGE=2/2,SPE_DEF=6/4,SPEED=52/52,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Flamethrower' desc='Deals 30 special damage to every enemy in a line toward the target. Scales with AP.'",
	"DETAIL magby*3 name='Magmortar' rarity=Rare color=41bfcc stars=3 stages=3 types=FIRE,HUMAN,BABY hp=280/280 pp=0/80 stats=DEF=6/2,ATK=28/6,CRIT_CHANCE=12%/12,AP=0/0,RANGE=2/2,SPE_DEF=8/4,SPEED=52/52,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Flamethrower' desc='Deals 30 special damage to every enemy in a line toward the target. Scales with AP.'",
	"DETAIL whismur*1 name='Whismur' rarity=Rare color=41bfcc stars=1 stages=3 types=NORMAL,SOUND hp=90/90 pp=0/90 stats=DEF=2/2,ATK=6/6,CRIT_CHANCE=12%/12,AP=0/0,RANGE=2/2,SPE_DEF=2/2,SPEED=47/47,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Uproar' desc='Deals 15 special damage to all enemies within 2 cells of the caster. Scales with AP.'",
	"DETAIL whismur*2 name='Loudred' rarity=Rare color=41bfcc stars=2 stages=3 types=NORMAL,SOUND hp=150/150 pp=0/90 stats=DEF=4/2,ATK=14/6,CRIT_CHANCE=12%/12,AP=0/0,RANGE=2/2,SPE_DEF=4/2,SPEED=47/47,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Uproar' desc='Deals 15 special damage to all enemies within 2 cells of the caster. Scales with AP.'",
	"DETAIL whismur*3 name='Exploud' rarity=Rare color=41bfcc stars=3 stages=3 types=NORMAL,SOUND hp=300/300 pp=0/90 stats=DEF=6/2,ATK=24/6,CRIT_CHANCE=12%/12,AP=0/0,RANGE=2/2,SPE_DEF=6/2,SPEED=47/47,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Uproar' desc='Deals 15 special damage to all enemies within 2 cells of the caster. Scales with AP.'",
	"DETAIL budew*1 name='Budew' rarity=Epic color=927fff stars=1 stages=3 types=GRASS,POISON,BABY hp=90/90 pp=0/100 stats=DEF=2/2,ATK=5/5,CRIT_CHANCE=12%/12,AP=0/0,RANGE=3/3,SPE_DEF=2/2,SPEED=54/54,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Petal Dance' desc='Deals 60 special damage to the target. Scales with AP.'",
	"DETAIL budew*2 name='Roselia' rarity=Epic color=927fff stars=2 stages=3 types=GRASS,POISON,BABY hp=130/130 pp=0/100 stats=DEF=4/2,ATK=15/5,CRIT_CHANCE=12%/12,AP=0/0,RANGE=3/3,SPE_DEF=4/2,SPEED=54/54,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Petal Dance' desc='Deals 60 special damage to the target. Scales with AP.'",
	"DETAIL budew*3 name='Roserade' rarity=Epic color=927fff stars=3 stages=3 types=GRASS,POISON,BABY hp=230/230 pp=0/100 stats=DEF=6/2,ATK=25/5,CRIT_CHANCE=12%/12,AP=0/0,RANGE=3/3,SPE_DEF=6/2,SPEED=54/54,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Petal Dance' desc='Deals 60 special damage to the target. Scales with AP.'",
	"DETAIL litten*1 name='Litten' rarity=Epic color=927fff stars=1 stages=3 types=FIRE,DARK,FIELD hp=95/95 pp=0/80 stats=DEF=8/8,ATK=8/8,CRIT_CHANCE=12%/12,AP=0/0,RANGE=1/1,SPE_DEF=8/8,SPEED=44/44,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Darkest Lariat' desc='Deals 32 special damage to the target. Scales with AP.'",
	"DETAIL litten*2 name='Torracat' rarity=Epic color=927fff stars=2 stages=3 types=FIRE,DARK,FIELD hp=180/180 pp=0/80 stats=DEF=12/8,ATK=15/8,CRIT_CHANCE=12%/12,AP=0/0,RANGE=1/1,SPE_DEF=12/8,SPEED=44/44,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Darkest Lariat' desc='Deals 32 special damage to the target. Scales with AP.'",
	"DETAIL litten*3 name='Incineroar' rarity=Epic color=927fff stars=3 stages=3 types=FIRE,DARK,FIELD hp=300/300 pp=0/80 stats=DEF=16/8,ATK=30/8,CRIT_CHANCE=12%/12,AP=0/0,RANGE=1/1,SPE_DEF=16/8,SPEED=44/44,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Darkest Lariat' desc='Deals 32 special damage to the target. Scales with AP.'",
	"DETAIL sprigatito*1 name='Sprigatito' rarity=Common color=a0a0a0 stars=1 stages=3 types=GRASS,FLORA,DARK hp=55/55 pp=0/100 stats=DEF=2/2,ATK=5/5,CRIT_CHANCE=12%/12,AP=0/0,RANGE=2/2,SPE_DEF=2/2,SPEED=63/63,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Flower Trick' desc='Deals 15 special damage to all enemies within 1 cell of the target. Scales with AP.'",
	"DETAIL sprigatito*2 name='Floragato' rarity=Common color=a0a0a0 stars=2 stages=3 types=GRASS,FLORA,DARK hp=105/105 pp=0/100 stats=DEF=3/2,ATK=8/5,CRIT_CHANCE=12%/12,AP=0/0,RANGE=2/2,SPE_DEF=3/2,SPEED=63/63,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Flower Trick' desc='Deals 15 special damage to all enemies within 1 cell of the target. Scales with AP.'",
	"DETAIL sprigatito*3 name='Meowscarada' rarity=Common color=a0a0a0 stars=3 stages=3 types=GRASS,FLORA,DARK hp=180/180 pp=0/100 stats=DEF=4/2,ATK=19/5,CRIT_CHANCE=12%/12,AP=0/0,RANGE=2/2,SPE_DEF=4/2,SPEED=63/63,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Flower Trick' desc='Deals 15 special damage to all enemies within 1 cell of the target. Scales with AP.'",
	"DETAIL solosis*1 name='Solosis' rarity=Ultra color=e53b3b stars=1 stages=3 types=PSYCHIC,AMORPHOUS hp=100/100 pp=0/90 stats=DEF=4/4,ATK=6/6,CRIT_CHANCE=12%/12,AP=0/0,RANGE=2/2,SPE_DEF=5/5,SPEED=35/35,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Psychic' desc='Deals 40 special damage to all enemies within 1 cell of the target. Scales with AP.'",
	"DETAIL solosis*2 name='Duosion' rarity=Ultra color=e53b3b stars=2 stages=3 types=PSYCHIC,AMORPHOUS hp=200/200 pp=0/90 stats=DEF=6/4,ATK=10/6,CRIT_CHANCE=12%/12,AP=0/0,RANGE=2/2,SPE_DEF=7/5,SPEED=35/35,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Psychic' desc='Deals 40 special damage to all enemies within 1 cell of the target. Scales with AP.'",
	"DETAIL solosis*3 name='Reuniclus' rarity=Ultra color=e53b3b stars=3 stages=3 types=PSYCHIC,AMORPHOUS hp=300/300 pp=0/90 stats=DEF=8/4,ATK=20/6,CRIT_CHANCE=12%/12,AP=0/0,RANGE=2/2,SPE_DEF=10/5,SPEED=35/35,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Psychic' desc='Deals 40 special damage to all enemies within 1 cell of the target. Scales with AP.'",
	"DETAIL spearow*1 name='Spearow' rarity=Common color=a0a0a0 stars=1 stages=3 types=FLYING hp=50/50 pp=0/100 stats=DEF=2/2,ATK=4/4,CRIT_CHANCE=12%/12,AP=0/0,RANGE=1/1,SPE_DEF=2/2,SPEED=57/57,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Peck' desc='Deals 10 special damage to the target. Scales with AP.'",
	"DETAIL spearow*2 name='Fearow' rarity=Common color=a0a0a0 stars=2 stages=3 types=FLYING hp=120/120 pp=0/100 stats=DEF=4/2,ATK=8/4,CRIT_CHANCE=12%/12,AP=0/0,RANGE=1/1,SPE_DEF=4/2,SPEED=57/57,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Peck' desc='Deals 10 special damage to the target. Scales with AP.'",
	"DETAIL spearow*3 name='Fearow' rarity=Common color=a0a0a0 stars=3 stages=3 types=FLYING hp=120/120 pp=0/100 stats=DEF=4/2,ATK=8/4,CRIT_CHANCE=12%/12,AP=0/0,RANGE=1/1,SPE_DEF=4/2,SPEED=57/57,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Peck' desc='Deals 10 special damage to the target. Scales with AP.'",
	"DETAIL taillow*1 name='Taillow' rarity=Rare color=41bfcc stars=1 stages=3 types=FLYING hp=70/70 pp=0/80 stats=DEF=6/6,ATK=7/7,CRIT_CHANCE=12%/12,AP=0/0,RANGE=1/1,SPE_DEF=5/5,SPEED=80/80,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Air Slash' desc='Deals 25 special damage to the target. Scales with AP.'",
	"DETAIL taillow*2 name='Swellow' rarity=Rare color=41bfcc stars=2 stages=3 types=FLYING hp=170/170 pp=0/80 stats=DEF=11/6,ATK=16/7,CRIT_CHANCE=12%/12,AP=0/0,RANGE=1/1,SPE_DEF=9/5,SPEED=80/80,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Air Slash' desc='Deals 25 special damage to the target. Scales with AP.'",
	"DETAIL taillow*3 name='Swellow' rarity=Rare color=41bfcc stars=3 stages=3 types=FLYING hp=170/170 pp=0/80 stats=DEF=11/6,ATK=16/7,CRIT_CHANCE=12%/12,AP=0/0,RANGE=1/1,SPE_DEF=9/5,SPEED=80/80,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Air Slash' desc='Deals 25 special damage to the target. Scales with AP.'",
	"DETAIL elekid*1 name='Elekid' rarity=Epic color=927fff stars=1 stages=3 types=ELECTRIC,BABY hp=110/110 pp=0/100 stats=DEF=8/8,ATK=5/5,CRIT_CHANCE=12%/12,AP=0/0,RANGE=1/1,SPE_DEF=8/8,SPEED=55/55,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Shockwave' desc='Deals 30 special damage to all enemies within 2 cells of the caster. Scales with AP.'",
	"DETAIL elekid*2 name='Electabuzz' rarity=Epic color=927fff stars=2 stages=3 types=ELECTRIC,BABY hp=190/190 pp=0/100 stats=DEF=12/8,ATK=15/5,CRIT_CHANCE=12%/12,AP=0/0,RANGE=1/1,SPE_DEF=12/8,SPEED=55/55,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Shockwave' desc='Deals 30 special damage to all enemies within 2 cells of the caster. Scales with AP.'",
	"DETAIL elekid*3 name='Electivire' rarity=Epic color=927fff stars=3 stages=3 types=ELECTRIC,BABY hp=350/350 pp=0/100 stats=DEF=16/8,ATK=26/5,CRIT_CHANCE=12%/12,AP=0/0,RANGE=1/1,SPE_DEF=16/8,SPEED=55/55,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Shockwave' desc='Deals 30 special damage to all enemies within 2 cells of the caster. Scales with AP.'",
	"DETAIL trapinch*1 name='Trapinch' rarity=Rare color=41bfcc stars=1 stages=3 types=BUG,GROUND hp=70/70 pp=0/100 stats=DEF=2/2,ATK=7/7,CRIT_CHANCE=12%/12,AP=0/0,RANGE=1/1,SPE_DEF=2/2,SPEED=57/57,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Dragon Tail' desc='Deals 30 special damage to the target. Scales with AP.'",
	"DETAIL trapinch*2 name='Vibrava' rarity=Rare color=41bfcc stars=2 stages=3 types=BUG,GROUND hp=120/120 pp=0/100 stats=DEF=5/2,ATK=12/7,CRIT_CHANCE=12%/12,AP=0/0,RANGE=1/1,SPE_DEF=5/2,SPEED=57/57,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Dragon Tail' desc='Deals 30 special damage to the target. Scales with AP.'",
	"DETAIL trapinch*3 name='Flygon' rarity=Rare color=41bfcc stars=3 stages=3 types=BUG,GROUND hp=190/190 pp=0/100 stats=DEF=8/2,ATK=23/7,CRIT_CHANCE=12%/12,AP=0/0,RANGE=1/1,SPE_DEF=8/2,SPEED=57/57,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Dragon Tail' desc='Deals 30 special damage to the target. Scales with AP.'",
	"DETAIL swinub*1 name='Swinub' rarity=Common color=a0a0a0 stars=1 stages=3 types=GROUND hp=65/65 pp=0/100 stats=DEF=5/5,ATK=4/4,CRIT_CHANCE=12%/12,AP=0/0,RANGE=1/1,SPE_DEF=3/3,SPEED=51/51,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Icicle Crash' desc='Deals 20 special damage to all enemies within 1 cell of the target. Scales with AP.'",
	"DETAIL swinub*2 name='Piloswine' rarity=Common color=a0a0a0 stars=2 stages=3 types=GROUND hp=120/120 pp=0/100 stats=DEF=8/5,ATK=8/4,CRIT_CHANCE=12%/12,AP=0/0,RANGE=1/1,SPE_DEF=6/3,SPEED=51/51,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Icicle Crash' desc='Deals 20 special damage to all enemies within 1 cell of the target. Scales with AP.'",
	"DETAIL swinub*3 name='Mamoswine' rarity=Common color=a0a0a0 stars=3 stages=3 types=GROUND hp=200/200 pp=0/100 stats=DEF=16/5,ATK=13/4,CRIT_CHANCE=12%/12,AP=0/0,RANGE=1/1,SPE_DEF=12/3,SPEED=51/51,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Icicle Crash' desc='Deals 20 special damage to all enemies within 1 cell of the target. Scales with AP.'",
	"DETAIL aron*1 name='Aron' rarity=Common color=a0a0a0 stars=1 stages=3 types=MONSTER,ROCK hp=60/60 pp=0/100 stats=DEF=4/4,ATK=4/4,CRIT_CHANCE=12%/12,AP=0/0,RANGE=1/1,SPE_DEF=4/4,SPEED=41/41,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Heavy Slam' desc='Deals 15 special damage to all enemies within 1 cell of the caster. Scales with AP.'",
	"DETAIL aron*2 name='Lairon' rarity=Common color=a0a0a0 stars=2 stages=3 types=MONSTER,ROCK hp=100/100 pp=0/100 stats=DEF=8/4,ATK=9/4,CRIT_CHANCE=12%/12,AP=0/0,RANGE=1/1,SPE_DEF=6/4,SPEED=41/41,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Heavy Slam' desc='Deals 15 special damage to all enemies within 1 cell of the caster. Scales with AP.'",
	"DETAIL aron*3 name='Aggron' rarity=Common color=a0a0a0 stars=3 stages=3 types=MONSTER,ROCK hp=170/170 pp=0/100 stats=DEF=12/4,ATK=20/4,CRIT_CHANCE=12%/12,AP=0/0,RANGE=1/1,SPE_DEF=10/4,SPEED=41/41,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Heavy Slam' desc='Deals 15 special damage to all enemies within 1 cell of the caster. Scales with AP.'",
	"DETAIL pawmi*1 name='Pawmi' rarity=Rare color=41bfcc stars=1 stages=3 types=ELECTRIC,FIGHTING hp=80/80 pp=0/100 stats=DEF=6/6,ATK=6/6,CRIT_CHANCE=12%/12,AP=0/0,RANGE=1/1,SPE_DEF=6/6,SPEED=59/59,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Double Shock' desc='Deals 50 special damage to the target. Scales with AP.'",
	"DETAIL pawmi*2 name='Pawmo' rarity=Rare color=41bfcc stars=2 stages=3 types=ELECTRIC,FIGHTING hp=150/150 pp=0/100 stats=DEF=8/6,ATK=13/6,CRIT_CHANCE=12%/12,AP=0/0,RANGE=1/1,SPE_DEF=8/6,SPEED=59/59,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Double Shock' desc='Deals 50 special damage to the target. Scales with AP.'",
	"DETAIL pawmi*3 name='Pawmot' rarity=Rare color=41bfcc stars=3 stages=3 types=ELECTRIC,FIGHTING hp=240/240 pp=0/100 stats=DEF=10/6,ATK=31/6,CRIT_CHANCE=12%/12,AP=0/0,RANGE=1/1,SPE_DEF=10/6,SPEED=59/59,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Double Shock' desc='Deals 50 special damage to the target. Scales with AP.'",
	"DETAIL fuecoco*1 name='Fuecoco' rarity=Epic color=927fff stars=1 stages=3 types=FIRE,SOUND,GHOST hp=110/110 pp=0/80 stats=DEF=4/4,ATK=5/5,CRIT_CHANCE=12%/12,AP=0/0,RANGE=3/3,SPE_DEF=2/2,SPEED=46/46,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Torch Song' desc='Deals 14 special damage to all enemies within 8 cells of the caster. Scales with AP.'",
	"DETAIL fuecoco*2 name='Crocalor' rarity=Epic color=927fff stars=2 stages=3 types=FIRE,SOUND,GHOST hp=171/171 pp=0/80 stats=DEF=6/4,ATK=13/5,CRIT_CHANCE=12%/12,AP=0/0,RANGE=3/3,SPE_DEF=4/2,SPEED=46/46,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Torch Song' desc='Deals 14 special damage to all enemies within 8 cells of the caster. Scales with AP.'",
	"DETAIL fuecoco*3 name='Skeledirge' rarity=Epic color=927fff stars=3 stages=3 types=FIRE,SOUND,GHOST hp=350/350 pp=0/80 stats=DEF=8/4,ATK=24/5,CRIT_CHANCE=12%/12,AP=0/0,RANGE=3/3,SPE_DEF=6/2,SPEED=46/46,CRIT_POWER=x1.5/1,LUCK=0/0 items= ability='Torch Song' desc='Deals 14 special damage to all enemies within 8 cells of the caster. Scales with AP.'",
	"DETAIL solosis_items name='Duosion' rarity=Ultra color=e53b3b stars=2 stages=3 types=PSYCHIC,AMORPHOUS hp=200/200 pp=0/90 stats=DEF=6/4,ATK=13/6,CRIT_CHANCE=12%/12,AP=0/0,RANGE=2/2,SPE_DEF=7/5,SPEED=45/35,CRIT_POWER=x1.5/1,LUCK=0/0 items=charcoal+magnet ability='Psychic' desc='Deals 40 special damage to all enemies within 1 cell of the target. Scales with AP.'",
	"DETAIL passthrough_same=true plain_unknown_empty=true",
	"MAIN shop start_level=2 opening=[litwick,zubat,pikachu,aron,pikachu,mareep] plain_opening=[geodude,caterpie,caterpie,zubat,zubat,azurill] pool=38",
	"MAIN shop level6 whismur,bulbasaur,azurill,budew,togepi,igglybuff | igglybuff,machop,machop,pawmi,bulbasaur,pikachu | taillow,horsea,snivy,charmander,litwick,sprigatito | spearow,charmander,litten,azurill,horsea,budew | togepi,litwick,machop,aron,abra,magby",
	"MAIN merge grants=[aron,aron#1,aron] unit=aron'Lairon'*2@0,0 sprite=res://assets/pokemon/lairon.png label_font=13 units=aron@0,0*2'Lairon' bulbasaur@1,1*1'Bulbasaur' charmander@2,1*1'Charmander' egg@4,0*1'Egg' nest@5,1*1'Bug Nest' pikachu@6,1*1'Pikachu' squirtle@3,0*1'Squirtle'",
	"MAIN fight_units round=6 aron@7,1*2'Lairon' bulbasaur@1,1*1'Bulbasaur' charmander@2,1*1'Charmander' egg@4,0*1'Egg' fuecoco@5,2*3'Skeledirge' mareep@2,2*1'Mareep' nest@5,1*1'Bug Nest' pikachu@6,1*1'Pikachu' solosis@4,2*2'Duosion' sprigatito@3,1*1'Sprigatito' squirtle@3,0*1'Squirtle'",
	"MAIN fight opponent=MgwDGGfCOBzMuFrvYZQky entities=10 wave=[aron*2:hp=100,atk=9,def=8,spdef=6,speed=41,range=1;fuecoco*3:hp=350,atk=24,def=8,spdef=6,speed=46,range=3;mareep*1:hp=60,atk=5,def=2,spdef=2,speed=43,range=2;solosis*2:hp=200,atk=10,def=6,spdef=7,speed=35,range=2;sprigatito*1:hp=55,atk=5,def=2,spdef=2,speed=63,range=2] result=WIN time=1440 hp0=1127 plain_entities=5",
	"MAIN fight2 opponent=19tbWLX-J3KooQQJpzLXm entities=11 wave=[aron*2:hp=100,atk=9,def=8,spdef=6,speed=41,range=1;fuecoco*3:hp=350,atk=24,def=8,spdef=6,speed=46,range=3;mareep*1:hp=60,atk=5,def=2,spdef=2,speed=43,range=2;solosis*2:hp=200,atk=10,def=6,spdef=7,speed=35,range=2;sprigatito*1:hp=55,atk=5,def=2,spdef=2,speed=63,range=2] result=WIN time=3000 hp0=1110 plain_entities=6",
	"MAIN eggs seed=9401 pool=38 eggs=[egg>solosis] babies=3 plain_babies=0",
	"MAIN berries grass=5 trees=3 golden=true plain_grass=1 plain_trees=2",
	"MAIN detail name='Vibrava' rarity=Rare color=41bfcc stars=2 stages=3 types=BUG,GROUND hp=120/120 pp=0/100 stats=DEF=5/2,ATK=15/7,CRIT_CHANCE=12%/12,AP=0/0,RANGE=1/1,SPE_DEF=5/2,SPEED=57/57,CRIT_POWER=x1.5/1,LUCK=0/0 items=charcoal ability='Dragon Tail' desc='Deals 30 special damage to the target. Scales with AP.'",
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

func _pins() -> void:
	check(PINS.size() + FOLDER_PINS.size() == 751, "751 immutable pins")
	for path in PINS:
		check(FileAccess.get_sha256("res://" + str(path)) == str(PINS[path]), "SHA-256 " + str(path))
	for path in FOLDER_PINS:
		var folder: String = "res://" + str(path)
		var files: Array[String] = []
		for filename in DirAccess.get_files_at(folder):
			if filename.ends_with(".png"):
				files.append(filename)
		files.sort()
		var content: String = ""
		for filename in files:
			content += "%s %s\n" % [filename, FileAccess.get_sha256(folder + "/" + filename)]
		var expected: Array = FOLDER_PINS[path]
		check(files.size() == int(expected[0]), "frame count " + str(path))
		check(content.sha256_text() == str(expected[1]), "folder SHA-256 " + str(path))

func _run() -> void:
	root.size = Vector2i(1920, 1080)
	_pins()
	cfg = RosterData.load_config(2)
	check(RosterData.validate(cfg), "config valid")
	_waves()
	_caches()
	_data()
	_frames()
	_validate()
	_inject()
	_combat()
	_duels()
	_shop()
	_merge()
	_eggs()
	_synergy()
	_detail()
	await _gates()
	await _main_goldens()
	await _live_layout()
	check(golden_index == GOLDENS.size(), "all reference lines compared")
	check(passed + failed >= 1500, "at least 1500 checks")
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)

func f2(v: Variant) -> String:
	return "%.2f" % float(v)

func _hex(c: Color) -> String:
	return c.to_html(false)

func _unit(id: String, x: int, y: int, stars := 1, items: Array = []) -> UnitData:
	var u := UnitData.new(id, RosterData.species_of(id).capitalize(), "Common", stars, x, y)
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
		parts.append("%s@%d,%d*%d'%s'%s" % [id, u.position_x, u.position_y, u.stars, u.unit_name, it])
	return " ".join(parts)

func _syn() -> Dictionary:
	var s := SynergyModel.load_config()
	RosterData.inject_types(cfg, s)
	return s

func _evo() -> Dictionary:
	var e := EvolutionData.load_config()
	RosterData.inject_evolution(cfg, e)
	return e

func _eco() -> Dictionary:
	var e := EconomyData.load_config()
	RosterData.inject_economy(cfg, e)
	return e

func _waves() -> void:
	var names := ["wave1.json", "wave12.json", "wave01.json", "wave.json", "wave0.json", "wavex.json", "notes.json", "wave1.json.import", "Wave2.json", "wave-3.json"]
	var parts: Array[String] = []
	for n in names:
		parts.append("%s=%d" % [n, RosterData.wave_number(n)])
	_gold(["WAVES numbers ", " ".join(parts)])
	_gold(["WAVES paths_all=[%s] paths_1=[%s] paths_0=[%s] dir_files=[%s]" % [",".join(RosterData.wave_paths()), ",".join(RosterData.wave_paths(1)), ",".join(RosterData.wave_paths(0)), ",".join(DirAccess.get_files_at(RosterData.DIR))]])
	var all := RosterData.load_config()
	var none := RosterData.load_config(0)
	var one := RosterData.load_config(1)
	_gold(["WAVES config_2 waves=%s species=%d order=%s hatch=%d all_species=%d wave1_species=%d none_species=%d none_valid=%s" % [_waves_text(cfg.waves), (cfg.species as Dictionary).size(), ",".join(cfg.order), (cfg.hatch as Array).size(), (all.species as Dictionary).size(), (one.species as Dictionary).size(), (none.species as Dictionary).size(), RosterData.validate(none)]])

func _caches() -> void:
	# Before any injection: the pinned caches fall back to the species id; after inject_caches the wave forms and names appear.
	var before := "sprite2=%s sprite3=%s shadow2=%s portrait3=%s anim2=%s name2=%s name3=%s tier=%s color=%s" % [EvolutionData.sprite_path("aron", 2), EvolutionData.sprite_path("aron", 3), EvolutionData.shadow_path("aron", 2), EvolutionData.portrait_path("aron", 3), EvolutionData.anim_dir("aron", 2), UnitView.display_name("aron", 2), UnitView.display_name("aron", 3), HudStyle.rarity_tier("elekid"), _hex(HudStyle.rarity_color("elekid"))]
	_gold(["CACHE before ", before])
	RosterData.inject_caches(cfg)
	RosterData.inject_caches(cfg)
	var after := "sprite2=%s sprite3=%s shadow2=%s portrait3=%s anim2=%s name2=%s name3=%s tier=%s color=%s" % [EvolutionData.sprite_path("aron", 2), EvolutionData.sprite_path("aron", 3), EvolutionData.shadow_path("aron", 2), EvolutionData.portrait_path("aron", 3), EvolutionData.anim_dir("aron", 2), UnitView.display_name("aron", 2), UnitView.display_name("aron", 3), HudStyle.rarity_tier("elekid"), _hex(HudStyle.rarity_color("elekid"))]
	_gold(["CACHE after ", after])
	_gold(["CACHE existing bulbasaur2=%s pikachu2=%s pikachu_tier=%s omanyte3=%s" % [EvolutionData.sprite_path("bulbasaur", 2), UnitView.display_name("pikachu", 2), HudStyle.rarity_tier("pikachu"), UnitView.display_name("omanyte", 3)]])
	var forms := 0
	for sid in cfg.order:
		for star in range(1, 4):
			if EvolutionData.sprite_path(str(sid), star) == "res://assets/pokemon/%s.png" % str(cfg.species[sid].forms[star - 1]) and UnitView.display_name(str(sid), star) == str(cfg.species[sid].names[star - 1]):
				forms += 1
	check(forms == 60, "all 60 species/star entries resolve (58 unique forms)")
	# The reference intentionally retains the wave-1 /30 suffix.
	_gold(["CACHE all forms=%d/30" % forms])

func _data() -> void:
	var missing := 0
	var paths: Array[String] = []
	for sid in cfg.order:
		for f in cfg.species[sid].forms:
			paths.append("res://assets/pokemon/%s.png" % f)
			paths.append("res://assets/pokemon/%s_shadow.png" % f)
			paths.append("res://assets/portraits/%s.png" % f)
			paths.append("res://assets/pokemon/anim/%s/anim.json" % f)
	paths.append("res://assets/roster/wave1_CREDITS.md")
	paths.append("res://assets/roster/wave2_CREDITS.md")
	for p in paths:
		if not ResourceLoader.exists(p) and not FileAccess.file_exists(p):
			missing += 1
			check(false, "missing " + p)
	var w := RosterData.load_wave("res://data/roster/wave2.json")
	var tiers := {}
	for sid in cfg.order:
		tiers[str(cfg.species[sid].tier)] = int(tiers.get(str(cfg.species[sid].tier), 0)) + 1
	_gold(["DATA species=%d forms=%d paths=%d missing=%d tiers=Common:%d,Uncommon:%d,Rare:%d,Epic:%d,Ultra:%d hatch=%s not_ported=%d stage_types=%d dropped=%d clamps=%d" % [(cfg.order as Array).size(), (cfg.order as Array).size() * 3, paths.size(), missing, int(tiers.get("Common", 0)), int(tiers.get("Uncommon", 0)), int(tiers.get("Rare", 0)), int(tiers.get("Epic", 0)), int(tiers.get("Ultra", 0)), w.hatch, (w.not_ported as Array).size(), (w.stage_types as Dictionary).size(), (w.dropped_types as Dictionary).size(), (w.star_clamps as Array).size()]])
	check(missing == 0, "art present")
	# Wave 2 ids must not reuse a wave 1 id (RosterData.validate only knows the pinned data, not earlier waves;
	# tools/build_roster_wave.py keeps them apart, and this check proves it for the shipped files).
	var w1 := RosterData.load_wave("res://data/roster/wave1.json")
	var w1_ids: Dictionary = {}
	for sid1 in w1.order:
		for f1 in w1.species[str(sid1)].forms:
			w1_ids[str(f1)] = true
	var overlap := 0
	var w2_ids := 0
	for sid2 in w.order:
		for f2 in w.species[str(sid2)].forms:
			w2_ids += 1
			if w1_ids.has(str(f2)):
				overlap += 1
	_gold(["DATA wave1_overlap wave1_ids=%d wave2_ids=%d overlap=%d clash_w1_form_passes_validate=%s" % [w1_ids.size(), w2_ids, overlap, RosterData.validate(clash_w1_probe())]])
	check(overlap == 0, "wave 2 ids distinct from wave 1")
	for sid in cfg.order:
		var s: Dictionary = cfg.species[sid]
		var c: Dictionary = s.combat
		var a: Dictionary = c.ability
		var extra := ""
		for k in ["radius", "origin", "status", "status_ms"]:
			if a.has(k):
				extra += " %s=%s" % [k, str(a[k]) if a[k] is String else "%d" % int(a[k])]
		_gold(["SPECIES %s wave=%d tier=%s types=%s names=%s forms=%s pac=%s hp=%d atk=%d def=%d spdef=%d speed=%d pp=%d range=%d ability=%s/%s power=%d%s" % [sid, int(s.wave), s.tier, ",".join(s.types), "/".join(s.names), "/".join(s.forms), "/".join(s.pac), int(c.hp), int(c.atk), int(c.defense), int(c.special_defense), int(c.speed), int(c.max_pp), int(c.range), a.name, a.type, int(a.get("power", 0)), extra]])
		var ss: Array[String] = []
		for star in ["2", "3"]:
			var b: Dictionary = s.star_stats[star]
			ss.append("%s:hp=%s,atk=%s,def=%s,spdef=%s" % [star, f2(b.hp), f2(b.atk), f2(b.defense), f2(b.special_defense)])
		_gold(["STARS %s %s" % [sid, " ".join(ss)]])

func _frames() -> void:
	var total := 0
	for sid in cfg.order:
		for f in cfg.species[sid].forms:
			# one digest per folder: sha256 of the sorted "<file> <sha256>\n" lines of its .png files
			var d := "res://assets/pokemon/anim/%s" % f
			var names: Array = []
			for n in DirAccess.get_files_at(d):
				if str(n).ends_with(".png"):
					names.append(str(n))
			names.sort()
			var text := ""
			for n in names:
				text += "%s %s\n" % [n, FileAccess.get_sha256(d + "/" + str(n))]
			total += names.size()
			_gold(["FRAMES %s n=%d sha=%s" % [f, names.size(), text.sha256_text()]])
	_gold(["FRAMES total=%d" % total])

func _broken(mut: Callable) -> bool:
	var w := RosterData.load_wave("res://data/roster/wave2.json")
	mut.call(w)
	return RosterData.validate_wave(w)

func clash_w1_probe() -> Dictionary:
	var c: Dictionary = cfg.duplicate(true)
	c.species.aron.forms[1] = "flaffy"
	return c

func _validate() -> void:
	var cases: Array[String] = []
	cases.append("fresh=%s" % RosterData.validate_wave(RosterData.load_wave("res://data/roster/wave2.json")))
	cases.append("version=%s" % _broken(func(w): w.version = 2))
	cases.append("wave0=%s" % _broken(func(w): w.wave = 0))
	cases.append("order_short=%s" % _broken(func(w): (w.order as Array).pop_back()))
	cases.append("order_unknown=%s" % _broken(func(w): w.order[0] = "nobody"))
	cases.append("tier=%s" % _broken(func(w): w.species.aron.tier = "Special"))
	cases.append("names2=%s" % _broken(func(w): (w.species.aron.names as Array).pop_back()))
	cases.append("form0=%s" % _broken(func(w): w.species.aron.forms[0] = "lairon"))
	cases.append("types_empty=%s" % _broken(func(w): w.species.aron.types = []))
	cases.append("combat_key=%s" % _broken(func(w): (w.species.aron.combat as Dictionary).erase("speed")))
	cases.append("ability_type=%s" % _broken(func(w): w.species.aron.combat.ability.type = "summon"))
	cases.append("star_below_1=%s" % _broken(func(w): w.species.aron.star_stats["2"].hp = 0.9))
	cases.append("star3_below_2=%s" % _broken(func(w): w.species.aron.star_stats["3"].atk = 1.1))
	cases.append("star_missing=%s" % _broken(func(w): (w.species.aron.star_stats as Dictionary).erase("3")))
	_gold(["VALIDATE wave ", " ".join(cases)])
	var clash: Dictionary = cfg.duplicate(true)
	clash.species.aron.forms[2] = "pikachu"
	var clash_form: Dictionary = cfg.duplicate(true)
	clash_form.species.aron.forms[2] = "raichu"
	var clash_evo: Dictionary = cfg.duplicate(true)
	clash_evo.species.aron.forms[1] = "flareon"
	var clash_egg: Dictionary = cfg.duplicate(true)
	clash_egg.species.aron.forms[2] = "melmetal"
	var dup: Dictionary = cfg.duplicate(true)
	dup.order.append("aron")
	var hatch_bad: Dictionary = cfg.duplicate(true)
	hatch_bad.hatch.append("nobody")
	_gold(["VALIDATE config fresh=%s empty=%s clash_species=%s clash_form=%s clash_evo=%s clash_egg=%s order_size=%s hatch_unknown=%s missing_keys=%s" % [RosterData.validate(cfg), RosterData.validate({}), RosterData.validate(clash), RosterData.validate(clash_form), RosterData.validate(clash_evo), RosterData.validate(clash_egg), RosterData.validate(dup), RosterData.validate(hatch_bad), RosterData.validate({"species": cfg.species, "order": cfg.order})]])

func _inject() -> void:
	var eco := EconomyData.load_config()
	var b0: int = (eco.unit_tiers as Dictionary).size()
	RosterData.inject_economy(cfg, eco)
	RosterData.inject_economy(cfg, eco)
	var eco_fresh: int = (EconomyData.load_config().unit_tiers as Dictionary).size()
	_gold(["INJECT economy before=%d after=%d fresh=%d sprigatito=%s elekid=%s solosis=%s mareep=%s pikachu=%s" % [b0, (eco.unit_tiers as Dictionary).size(), eco_fresh, eco.unit_tiers.sprigatito, eco.unit_tiers.elekid, eco.unit_tiers.solosis, eco.unit_tiers.mareep, eco.unit_tiers.pikachu]])
	var syn := SynergyModel.load_config()
	var s0: int = (syn.species_types as Dictionary).size()
	RosterData.inject_types(cfg, syn)
	_gold(["INJECT types before=%d after=%d fresh=%d sprigatito=%s solosis=%s trapinch=%s mareep=%s" % [s0, (syn.species_types as Dictionary).size(), (SynergyModel.load_config().species_types as Dictionary).size(), ",".join(syn.species_types.sprigatito), ",".join(syn.species_types.solosis), ",".join(syn.species_types.trapinch), ",".join(syn.species_types.mareep)]])
	var evo := EvolutionData.load_config()
	var e0 := "%d/%d/%d" % [(evo.names as Dictionary).size(), (evo.star_stats as Dictionary).size(), (evo.forms as Dictionary).size()]
	RosterData.inject_evolution(cfg, evo)
	_gold(["INJECT evolution before=%s after=%d/%d/%d no_merge=%d valid=%s fuecoco_names=%s fuecoco_forms=%s spearow_names=%s merge_valid=%s" % [e0, (evo.names as Dictionary).size(), (evo.star_stats as Dictionary).size(), (evo.forms as Dictionary).size(), (evo.no_merge as Array).size(), EvolutionData.validate(evo), "/".join(evo.names.fuecoco), "/".join(evo.forms.fuecoco), "/".join(evo.names.spearow), EvolutionData.validate_merge_config(evo)]])
	var merge := EvolutionData.load_config()
	RosterData.inject_merge(cfg, merge)
	var empty_merge := {}
	RosterData.inject_merge(cfg, empty_merge)
	_gold(["INJECT merge names=%d aron=%s empty_untouched=%s" % [(merge.names as Dictionary).size(), "/".join(merge.names.aron), empty_merge.is_empty()]])
	var eggs := EggData.load_config()
	var h0: int = (eggs.hatch.species as Array).size()
	RosterData.inject_hatch(cfg, eggs)
	RosterData.inject_hatch(cfg, eggs)
	_gold(["INJECT hatch before=%d after=%d last=%s tiers=%d elekid=%s valid=%s fresh=%d" % [h0, (eggs.hatch.species as Array).size(), str(eggs.hatch.species[(eggs.hatch.species as Array).size() - 1]), (eggs.hatch.tiers as Dictionary).size(), eggs.hatch.tiers.elekid, EggData.validate(eggs), (EggData.load_config().hatch.species as Array).size()]])
	var combat := CombatModel.new()
	var c0: int = combat.stats.size()
	RosterData.inject_species(cfg, combat)
	_gold(["INJECT species before=%d after=%d no_merge=%d pawmi_pp=%d" % [c0, combat.stats.size(), combat.star_no_merge.size(), int(combat.stats.pawmi.max_pp)]])

func _entity(sid: String, stars: int, evo: Dictionary) -> CombatEntity:
	var c := CombatModel.new(1, false)
	c.star_stats = evo.star_stats
	RosterData.inject_species(cfg, c)
	var players: Array[UnitData] = [_unit(sid, 0, 1, stars)]
	c.setup(players, [])
	return c.entities[0] if not c.entities.is_empty() else null

func _combat() -> void:
	var evo := _evo()
	for sid in cfg.order:
		var parts: Array[String] = []
		for star in range(1, 4):
			var e := _entity(str(sid), star, evo)
			parts.append("%d:hp=%d,atk=%d,def=%d,spdef=%d,speed=%d,range=%d,pp=%d" % [star, e.max_hp, e.atk, e.def, e.spe_def, e.speed, e.range, e.max_pp])
		_gold(["COMBAT %s %s" % [sid, " ".join(parts)]])

func _duels() -> void:
	# 1-star wave unit at (3,2) against a 1-star Geodude at (3,3) and a Machop at (4,3), seed 7, no synergies, no crits
	var evo := _evo()
	for sid in cfg.order:
		var c := CombatModel.new(7, false)
		c.star_stats = evo.star_stats
		RosterData.inject_species(cfg, c)
		var players: Array[UnitData] = [_unit(str(sid), 3, 2)]
		c.setup(players, [{"id": "geodude", "x": 3, "y": 3}, {"id": "machop", "x": 4, "y": 3}])
		while not c.finished:
			c.step(20)
		var casts := 0
		var first_cast := -1
		var cast_damage := 0
		var heal := 0
		for ev in c.events:
			if str(ev.type) == "cast" and str(ev.src) == str(sid):
				casts += 1
				if first_cast < 0:
					first_cast = int(ev.t)
			if first_cast >= 0 and int(ev.t) == first_cast and str(ev.src) == str(sid):
				if str(ev.type) == "damage":
					cast_damage += int(ev.amount)
				elif str(ev.type) == "heal":
					heal += int(ev.amount)
		var hp0 := 0
		var hp1 := 0
		for e in c.entities:
			if e.team == 0:
				hp0 += maxi(0, e.hp)
			else:
				hp1 += maxi(0, e.hp)
		_gold(["DUEL %s result=%s time=%d hp0=%d hp1=%d casts=%d first_cast=%d first_cast_damage=%d first_cast_heal=%d" % [sid, c.result, c.time_ms, hp0, hp1, casts, first_cast, cast_damage, heal]])

func _shop() -> void:
	var eco := _eco()
	var b := BoardModel.new()
	var s := ShopModel.new(b, 1, eco)
	var per_tier: Array[String] = []
	for tier in eco.tiers:
		var n := 0
		var copies := 0
		for sid in s._species_by_tier[tier]:
			n += 1
			copies += int(s.pool[sid])
		per_tier.append("%s:%d/%d" % [tier, n, copies])
	_gold(["SHOP pool species=%d %s wave_costs=%s" % [s.pool.size(), " ".join(per_tier), ",".join(cfg.order.map(func(x): return "%s=%d" % [x, s.cost_of(str(x))]))]])
	var seq: Array[String] = []
	for level in [2, 4, 6, 9]:
		b.level = level
		var rolls: Array[String] = []
		for i in range(4):
			s.roll_all()
			rolls.append(",".join(s.slots))
		seq.append("L%d=[%s]" % [level, " | ".join(rolls)])
	_gold(["SHOP rolls ", " ".join(seq)])
	# how often wave species appear: 200 rolls at level 6 from a fresh shop
	var s2 := ShopModel.new(BoardModel.new(), 3, eco)
	s2.board.level = 6
	var wave_hits := 0
	var total := 0
	for i in range(200):
		s2.roll_all()
		for sl in s2.slots:
			total += 1
			if RosterData.has_species(cfg, sl):
				wave_hits += 1
	_gold(["SHOP share level6 rolls=200 offers=%d wave=%d" % [total, wave_hits]])

func _merge() -> void:
	var b := BoardModel.new()
	b.level = 9
	var merge_cfg := EvolutionData.load_config()
	RosterData.inject_merge(cfg, merge_cfg)
	var s := ShopModel.new(b, 1, _eco())
	s.merge = MergeModel.new(b, merge_cfg)
	var log: Array[String] = []
	for i in range(9):
		var id := s.grant_unit("aron", false)
		log.append(id)
	_gold(["MERGE aron grants=[%s] units=%s pool=%d" % [",".join(log), _units_str(b), int(s.pool.aron)]])
	var b2 := BoardModel.new()
	b2.level = 9
	var s3 := ShopModel.new(b2, 1, _eco())
	var log2: Array[String] = []
	for i in range(3):
		log2.append(s3.grant_unit("spearow", false))
	_gold(["MERGE plain_names grants=[%s] units=%s" % [",".join(log2), _units_str(b2)]])

func _eggs() -> void:
	var eggs := EggData.load_config()
	RosterData.inject_hatch(cfg, eggs)
	var m := EggModel.new(int(eggs.rng.seed_offset), eggs)
	var draws: Array[String] = []
	for i in range(30):
		draws.append(m._draw_hatch())
	_gold(["EGGS draws ", ",".join(draws)])
	var b := _board([])
	var made: Array[String] = []
	for i in range(3):
		var id := m.create_egg(b, false)
		made.append("%s>%s" % [id, str(m.eggs[id].hatch)])
	var u := EggData.make_unit(eggs, "elekid", "elekid", 0, 1)
	_gold(["EGGS created=[%s] make_unit=%s'%s'%s*%d" % [",".join(made), u.id, u.unit_name, u.rarity, u.stars]])

func _synergy() -> void:
	var syn := _syn()
	# wave 2 next to wave 1 and the original roster: FLORA, PSYCHIC, FLYING, GRASS (berries), BABY (eggs), GROUND, ROCK, FIGHTING, BUG, ELECTRIC
	var b := _board([_unit("sprigatito", 0, 1), _unit("solosis", 1, 1), _unit("spearow", 2, 1), _unit("taillow", 3, 1), _unit("elekid", 4, 1), _unit("trapinch", 5, 1), _unit("swinub", 6, 1), _unit("aron", 0, 2), _unit("pawmi", 1, 2), _unit("fuecoco", 2, 2), _unit("bulbasaur", 3, 2), _unit("zubat", 4, 2), _unit("abra", 5, 2), _unit("mareep", 6, 2), _unit("sewaddle", 0, 0), _unit("aron#1", 1, 0)])
	var counts := SynergyModel.compute_counts(b.units.values(), syn)
	var keys: Array = counts.keys()
	keys.sort()
	var parts: Array[String] = []
	for k in keys:
		parts.append("%s=%d" % [k, int(counts[k])])
	var berries := BerryModel.new(1, BerryData.load_config())
	var eggs := EggData.load_config()
	var grass := int(counts.get("GRASS", 0))
	_gold(["SYNERGY counts %s" % " ".join(parts)])
	_gold(["SYNERGY grass=%d berry_trees=%d golden=%s babies=%d baby_tier_counts=%s plain_grass=%d" % [grass, berries.unlocked_count(grass), berries.is_golden(grass), EggData.baby_ids(eggs, b, syn).size(), ",".join(EggData.baby_ids(eggs, b, syn)), int(SynergyModel.compute_counts(b.units.values(), SynergyModel.load_config()).get("GRASS", 0))]])

func _view_line(v: Dictionary) -> String:
	var st: Array[String] = []
	for s in v.stats:
		st.append("%s=%s/%d" % [s.stat, s.text, int(s.base)])
	return "name='%s' rarity=%s color=%s stars=%d stages=%d types=%s hp=%d/%d pp=%d/%d stats=%s items=%s ability='%s' desc='%s'" % [v.name, v.rarity, _hex(v.rarity_color), int(v.stars), int(v.stages), ",".join(v.types), int(v.hp), int(v.max_hp), int(v.pp), int(v.max_pp), ",".join(st), "+".join(v.items), str(v.ability.get("name", "")), str(v.ability.get("description", ""))]

func _detail() -> void:
	var evo := _evo()
	var syn := _syn()
	for sid in cfg.order:
		for star in range(1, 4):
			var u := _unit(str(sid), 0, 0, star)
			var v := RosterData.view_of_unit(cfg, u, evo, syn)
			_gold(["DETAIL %s*%d %s" % [sid, star, _view_line(v)]])
	var held := _unit("solosis", 0, 0, 2, ["charcoal", "magnet"])
	_gold(["DETAIL solosis_items %s" % _view_line(RosterData.view_of_unit(cfg, held, evo, syn))])
	var plain := _unit("bulbasaur", 0, 0, 2)
	_gold(["DETAIL passthrough_same=%s plain_unknown_empty=%s" % [RosterData.view_of_unit(cfg, plain, evo, syn) == UnitDetailPanel.view_of_unit(plain), UnitDetailPanel.view_of_unit(_unit("aron", 0, 0)).is_empty()]])



func _waves_text(waves: Array) -> String:
	var parts: Array[String] = []
	for wave in waves:
		parts.append("%d" % int(wave))
	return "[" + ",".join(parts) + "]"

func _new_main(mode: int = RosterData.MODE_ON, place: bool = true, eggs: bool = false, berries: bool = false, max_wave: int = 2):
	var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.roster_mode = mode
	# ALL_WAVES deliberately leaves the scene property at its real default.
	if max_wave != RosterData.ALL_WAVES:
		main.roster_max_wave = max_wave
	main.carousel_mode = CarouselModel.MODE_OFF
	main.pve_mode = PveModel.MODE_OFF
	main.additional_picks_mode = AdditionalPicksModel.MODE_OFF
	main.area_selection_enabled = false
	if eggs:
		main.eggs_mode = EggData.MODE_ON
	if berries:
		main.item_effects_mode = ItemEffectsData.MODE_ON
		main.berries_mode = BerryData.MODE_ON
	root.add_child(main)
	main.set_process(false)
	await process_frame
	# as in B12: level 6 and the first four placeable bench units on the battle rows
	if not place:
		return main
	main.board.model.level = 6
	var bench: Array[String] = []
	for u in main.board.model.units.values():
		if u.position_y == 0 and u.can_be_placed:
			bench.append(u.id)
	bench.sort()
	var slots := [Vector2i(1, 1), Vector2i(2, 1), Vector2i(5, 1), Vector2i(6, 1)]
	for i in range(mini(slots.size(), bench.size())):
		check(main.board.place_unit(bench[i], slots[i].x, slots[i].y), "reference placement " + bench[i])
	return main

func _free_bench(bm: BoardModel) -> int:
	for x in range(BoardModel.BOARD_WIDTH):
		if bm.get_unit_at(x, 0) == null:
			return x
	return -1


func _gates() -> void:
	var auto = await _new_main(RosterData.MODE_AUTO, false, true)
	check(not auto.roster_on, "AUTO is off under --script")
	check(auto.roster_config.is_empty(), "AUTO has no roster config")
	check(auto.unit_detail.get_script() == UnitDetailPanel, "AUTO uses plain detail panel")
	for sid in cfg.order:
		check(not auto.shop.pool.has(sid), "AUTO pool excludes " + str(sid))
		check(not auto.synergy_config.species_types.has(sid), "AUTO types exclude " + str(sid))
		check(not auto.evolution_config.names.has(sid), "AUTO names exclude " + str(sid))
	var index: int = auto.unit_detail.get_index()
	var child_count: int = auto.get_child_count()
	auto.queue_free()
	await process_frame

	var off = await _new_main(RosterData.MODE_OFF, false, true)
	check(not off.roster_on, "OFF gate")
	check(off.roster_config.is_empty(), "OFF has no roster config")
	check(off.unit_detail.get_script() == UnitDetailPanel, "OFF uses plain detail panel")
	check(off.shop.config.unit_tiers.size() == 22, "OFF economy tiers")
	check(off.eggs_config.hatch.species.size() == 18, "OFF hatch pool")
	for sid in cfg.order:
		check(not off.shop.pool.has(sid), "OFF pool excludes " + str(sid))
		check(not off.synergy_config.species_types.has(sid), "OFF types exclude " + str(sid))
		check(not off.evolution_config.names.has(sid), "OFF names exclude " + str(sid))
	off.queue_free()
	await process_frame

	var main = await _new_main(RosterData.MODE_ON, false, true)
	check(main.roster_on, "ON gate")
	check(main.roster_config.species.size() == 20, "ON wave species")
	check(_waves_text(main.roster_config.waves) == "[1,2]", "ON wave limit")
	check(main.shop.config.unit_tiers.size() == 42, "ON economy tiers")
	check(main.synergy_config.species_types.size() == 42, "ON synergy species")
	check(main.eggs_config.hatch.species.size() == 38, "ON hatch species")
	check(main.shop.pool.size() == 38, "both waves join the shop pool")
	check(int(main.shop.pool.budew) == 14, "Budew copies")
	check(not main.board.grid_visible(), "idle board grid hidden")
	for sid in cfg.order:
		check(main.evolution_config.names[sid] == cfg.species[sid].names, "evolution names " + str(sid))
		check(main.shop.merge.config.names[sid] == cfg.species[sid].names, "merge names " + str(sid))
		check(main.shop.config.unit_tiers[sid] == cfg.species[sid].tier, "shop tier " + str(sid))
		check(main.synergy_config.species_types[sid] == cfg.species[sid].types, "synergies " + str(sid))
	check(main.unit_detail is RosterDetailPanel, "ON detail subclass")
	var panel: RosterDetailPanel = main.unit_detail
	check(panel.name == "UnitDetailPanel", "unchanged panel name")
	check(main.get_node("UnitDetailPanel") == panel, "node lookup locates replacement")
	check(panel.get_index() == index, "same panel child index")
	check(main.get_child_count() == child_count, "same child count")
	check(panel.closed.is_connected(Callable(main, "_update_item_hover")), "closed signal connected")
	var panel_count: int = 0
	for child in main.get_children():
		if child is UnitDetailPanel:
			panel_count += 1
	check(panel_count == 1, "exactly one detail panel")
	check(is_same(panel.roster_config, main.roster_config), "shared roster config")
	check(is_same(panel.evolution_config, main.evolution_config), "shared evolution config")
	check(is_same(panel.synergy_config, main.synergy_config), "shared synergy config")
	var bulb: UnitData = main.board.model.get_unit("bulbasaur")
	panel.show_unit(bulb, _anchor_for(main, bulb.id))
	check(panel.is_open(), "plain Bulbasaur opens")
	check(panel.view == UnitDetailPanel.view_of_unit(bulb), "plain view unchanged")
	panel.refresh()
	check(panel.view == UnitDetailPanel.view_of_unit(bulb), "plain refresh unchanged")
	panel.close()
	main.queue_free()
	await process_frame

	# The shipped default, not an explicitly assigned wave limit, loads both waves.
	var all = await _new_main(RosterData.MODE_ON, false, true, false, RosterData.ALL_WAVES)
	check(int(all.roster_max_wave) == RosterData.ALL_WAVES, "actual default ALL_WAVES")
	check(all.roster_on, "default roster on")
	check(all.roster_config.species.size() == 20, "default loads both waves")
	check(_waves_text(all.roster_config.waves) == "[1,2]", "default wave list")
	check(all.shop.pool.size() == 38, "default pool count")
	check(all.shop.pool.has("aron") and all.shop.pool.has("mareep"), "default includes wave 1 and wave 2")
	check(all.eggs_config.hatch.species.size() == 38, "default hatch count")
	check(not all.board.grid_visible(), "default idle grid hidden")
	all.queue_free()
	await process_frame

	var one = await _new_main(RosterData.MODE_ON, false, true, false, 1)
	check(int(one.roster_max_wave) == 1, "wave 1 limit property")
	check(one.roster_on, "wave 1 limited roster on")
	check(one.roster_config.species.size() == 10, "wave 1 only")
	check(_waves_text(one.roster_config.waves) == "[1]", "limited wave list")
	check(one.shop.pool.size() == 28, "limited pool count")
	check(one.eggs_config.hatch.species.size() == 28, "limited hatch count")
	check(one.shop.pool.has("mareep"), "limited pool includes Mareep")
	for sid in cfg.order:
		var in_first: bool = int(cfg.species[sid].wave) == 1
		check(one.shop.pool.has(sid) == in_first, "limited shop pool " + str(sid))
		check(one.synergy_config.species_types.has(sid) == in_first, "limited synergy types " + str(sid))
		check(one.evolution_config.names.has(sid) == in_first, "limited evolution names " + str(sid))
		check((sid in one.eggs_config.hatch.species) == in_first, "limited hatch pool " + str(sid))
	one.queue_free()
	await process_frame

func _anchor_for(main, id: String) -> Rect2:
	var node: UnitView = main.board.unit_nodes[id]
	return Rect2(node.global_position, Vector2(75, 75))

func _add(main, id: String, name_: String, rarity: String, stars: int, x: int, y: int) -> UnitData:
	var b: BoardModel = main.board.model
	var u: UnitData = UnitData.new(id, name_, rarity, stars, x, y)
	check(b.get_unit_at(x, y) == null, "free cell for " + id)
	check(b.add_unit(u), "add " + id)
	return u

func _fight_setup(main) -> void:
	var bm: BoardModel = main.board.model
	bm.level = 9
	_add(main, "sprigatito", "Sprigatito", "Common", 1, 3, 1)
	_add(main, "solosis", "Duosion", "Ultra", 2, 4, 2)
	_add(main, "fuecoco", "Skeledirge", "Epic", 3, 5, 2)
	_add(main, "aron", "Lairon", "Common", 2, 7, 1)
	_add(main, "mareep", "Mareep", "Common", 1, 2, 2)
	main.board.refresh()
	main.economy.round_number = 6

func _finish(main) -> void:
	while main.is_fight_running():
		main.advance_fight(20)

func _check_live_detail(main) -> void:
	var aron: CombatEntity = null
	for e in main.combat.entities:
		if e.id == "aron" and e.team == 0:
			aron = e
			break
	check(aron != null, "live Lairon entity present")
	if aron == null:
		return
	var panel: UnitDetailPanel = main.unit_detail
	panel.show_entity(aron, Rect2(1100, 400, 75, 75))
	check(panel.is_open(), "live detail open")
	check(str(panel.view.name) == "Lairon", "live form name")
	check(int(panel.view.stages) == 3, "live form stages")
	check(str(panel.view.rarity) == "Common", "live form rarity")
	check(",".join(panel.view.types) == "MONSTER,ROCK", "live form types")
	check(panel.entity_source == aron, "live entity binding")
	panel.refresh()
	check(panel.is_open() and panel.entity_source == aron, "entity refresh stays open")
	panel.close()

func _fight_line(main, plain, with_detail: bool) -> String:
	main.start_fight()
	plain.start_fight()
	var c: CombatModel = main.combat
	check(c != null, "actual roster fight started")
	check(plain.combat != null, "plain comparison fight started")
	var plain_entities: int = plain.combat.entities.size()
	var wave: Array[String] = []
	for e in c.entities:
		if e.team == 0 and RosterData.has_species(cfg, str(e.species)):
			wave.append("%s*%d:hp=%d,atk=%d,def=%d,spdef=%d,speed=%d,range=%d" % [e.id, e.stars, e.max_hp, e.atk, e.def, e.spe_def, e.speed, e.range])
	wave.sort()
	check(wave.size() == 5, "all wave fighters present")
	if with_detail:
		_check_live_detail(main)
	_finish(main)
	var hp0: int = 0
	for e in c.entities:
		if e.team == 0:
			hp0 += maxi(0, e.hp)
	var line: String = "opponent=%s entities=%d wave=[%s] result=%s time=%d hp0=%d plain_entities=%d" % [str(main.current_opponent.get("opponent_id", "")), c.entities.size(), ";".join(wave), c.result, c.time_ms, hp0, plain_entities]
	_finish(plain)
	main.end_fight()
	plain.end_fight()
	return line

func _main_goldens() -> void:
	# 1. Actual Main's initial level-2 shop roll and subsequent level-6 refreshes.
	var main = await _new_main(RosterData.MODE_ON, false)
	var plain = await _new_main(RosterData.MODE_OFF, false)
	var bm: BoardModel = main.board.model
	var start_level: int = bm.level
	check(start_level == 2 and int(plain.board.model.level) == 2, "both shops open at level 2")
	var opening: String = ",".join(main.shop.slots)
	var plain_opening: String = ",".join(plain.shop.slots)
	bm.level = 6
	var refreshes: Array[String] = []
	for i in range(5):
		main.shop.roll_all()
		refreshes.append(",".join(main.shop.slots))
	_gold(["MAIN shop start_level=%d opening=[%s] plain_opening=[%s] pool=%d" % [start_level, opening, plain_opening, main.shop.pool.size()]])
	_gold(["MAIN shop level6 ", " | ".join(refreshes)])
	main.queue_free()
	plain.queue_free()
	await process_frame

	# 2. The real shop's merge config must already include the evolved names.
	main = await _new_main()
	bm = main.board.model
	var ids: Array[String] = []
	for i in range(3):
		ids.append(main.shop.grant_unit("aron", false))
	var sw: UnitData = bm.get_unit(ids[2])
	check(sw != null, "Aron merge survived")
	var sw_node: UnitView = main.board.unit_nodes[sw.id]
	check(sw_node.label_text() == "Lairon", "board shows evolved Aron")
	_gold(["MAIN merge grants=[%s] unit=%s'%s'*%d@%d,%d sprite=%s label_font=%d units=%s" % [",".join(ids), sw.id, sw.unit_name, sw.stars, sw.position_x, sw.position_y, EvolutionData.sprite_path("aron", sw.stars), UnitView.name_font_size(sw_node.label_text()), _units_str(bm)]])
	main.queue_free()
	await process_frame

	# 3. Two consecutive fights on an ON Main; compare an OFF Main's entity counts.
	main = await _new_main()
	plain = await _new_main(RosterData.MODE_OFF)
	_fight_setup(main)
	_fight_setup(plain)
	_gold(["MAIN fight_units round=%d %s" % [int(main.economy.round_number), _units_str(main.board.model)]])
	_gold(["MAIN fight %s" % _fight_line(main, plain, true)])
	_gold(["MAIN fight2 %s" % _fight_line(main, plain, false)])
	main.queue_free()
	plain.queue_free()
	await process_frame

	# 4. Opening egg adoption and BABY counts from the actual B11 system.
	main = await _new_main(RosterData.MODE_ON, true, true)
	plain = await _new_main(RosterData.MODE_OFF, true, true)
	var hatch: Array[String] = []
	var egg_ids: Array = main.eggs.eggs.keys()
	egg_ids.sort()
	for id in egg_ids:
		hatch.append("%s>%s" % [id, str(main.eggs.eggs[id].hatch)])
	for m in [main, plain]:
		_add(m, "elekid", "Elekid", "Epic", 1, 3, 1)
		_add(m, "igglybuff", "Igglybuff", "Uncommon", 1, 4, 2)
		_add(m, "togepi", "Togepi", "Rare", 1, 5, 2)
		m.board.refresh()
	_gold(["MAIN eggs seed=%d pool=%d eggs=[%s] babies=%d plain_babies=%d" % [int(main.eggs.rng.seed), main.eggs_config.hatch.species.size(), ",".join(hatch), main.egg_baby_count(), plain.egg_baby_count()]])
	main.queue_free()
	plain.queue_free()
	await process_frame

	# 5. GRASS counts feed the actual B10 berry tree rules.
	main = await _new_main(RosterData.MODE_ON, true, false, true)
	plain = await _new_main(RosterData.MODE_OFF, true, false, true)
	for m in [main, plain]:
		_add(m, "sprigatito", "Sprigatito", "Common", 1, 0, 2)
		_add(m, "sewaddle", "Sewaddle", "Uncommon", 1, 3, 1)
		_add(m, "snivy", "Snivy", "Rare", 1, 4, 2)
		_add(m, "budew", "Budew", "Epic", 1, 5, 2)
		m.board.refresh()
	var grass: int = main.berry_grass_count()
	var plain_grass: int = plain.berry_grass_count()
	_gold(["MAIN berries grass=%d trees=%d golden=%s plain_grass=%d plain_trees=%d" % [grass, main.berries.unlocked_count(grass), main.berries.is_golden(grass), plain_grass, plain.berries.unlocked_count(plain_grass)]])
	main.queue_free()
	plain.queue_free()
	await process_frame

	# 6. Open a real board unit, then refresh the existing panel after an item change.
	main = await _new_main()
	bm = main.board.model
	var trap: UnitData = _add(main, "trapinch", "Vibrava", "Rare", 2, _free_bench(bm), 0)
	trap.items.assign(["charcoal"])
	main.board.refresh()
	var panel: UnitDetailPanel = main.unit_detail
	panel.show_unit(trap, _anchor_for(main, trap.id))
	check(panel.is_open(), "Vibrava detail open")
	_gold(["MAIN detail %s" % _view_line(panel.view)])
	trap.items.append("magnet")
	panel.refresh()
	check(panel.is_open(), "unit refresh stays open")
	check(",".join(panel.view.items) == "charcoal,magnet", "refresh updates held items")
	check(panel.item_rows.size() == 2, "refresh builds both item rows")
	panel.close()
	main.queue_free()
	await process_frame

func _descendants(parent: Node, panel_rect: Rect2, context: String) -> void:
	for child in parent.get_children():
		if child is Control and child.is_visible_in_tree():
			var control: Control = child
			check(panel_rect.grow(0.5).encloses(control.get_global_rect()), context + " descendant inside: " + str(control.name))
			if control is Label and control.autowrap_mode == TextServer.AUTOWRAP_OFF:
				var label: Label = control
				var width: float = label.get_theme_font("font").get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x
				check(width <= label.size.x + 0.5, context + " label fits: " + label.text)
		_descendants(child, panel_rect, context)

func _live_layout() -> void:
	var main = await _new_main(RosterData.MODE_ON, false)
	var bm: BoardModel = main.board.model
	var panel: UnitDetailPanel = main.unit_detail
	var scanned: int = 0
	for sid in cfg.order:
		var entry: Dictionary = cfg.species[sid]
		for star in range(1, 4):
			var name_: String = str(entry.names[star - 1])
			var context: String = "%s*%d" % [sid, star]
			var x: int = _free_bench(bm)
			check(x >= 0, context + " free bench")
			var u: UnitData = _add(main, str(sid), name_, str(entry.tier), star, x, 0)
			if str(sid) == "fuecoco" and star == 3:
				u.items.assign(["charcoal", "magnet", "heart_scale"])
			main.board.refresh()
			var node: UnitView = main.board.unit_nodes[u.id]
			check(node.label_text() == name_, context + " board name")
			var font_size: int = UnitView.name_font_size(node.label_text())
			check(HudStyle.font().get_string_size(node.label_text(), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= 72.0, context + " board name fits")
			panel.show_unit(u, _anchor_for(main, u.id))
			await process_frame
			check(panel.is_open(), context + " detail opens")
			check(panel.name_label.text == name_, context + " panel name")
			var panel_rect: Rect2 = panel.get_global_rect()
			check(Rect2(0, 0, 1920, 1080).encloses(panel_rect), context + " panel inside viewport")
			check(is_equal_approx(panel_rect.size.x, float(UnitDetailPanel.WIDTH)), context + " panel width")
			_descendants(panel, panel_rect, context)
			check(panel.stat_cells.size() == 9, context + " nine stat cells")
			var cells: Array = panel.stat_cells.values()
			for a in range(cells.size()):
				for b in range(a + 1, cells.size()):
					var a_rect: Rect2 = cells[a].get_global_rect()
					var b_rect: Rect2 = cells[b].get_global_rect()
					check(not a_rect.intersects(b_rect), context + " separated stat cells %d/%d" % [a, b])
			check(panel.star_icons.size() == 3, context + " three stage stars")
			check(panel.portrait_icon.texture != null, context + " portrait loaded")
			if panel.portrait_icon.texture != null:
				check(panel.portrait_icon.texture.resource_path == "res://assets/portraits/%s.png" % str(entry.forms[star - 1]), context + " portrait form")
			if str(sid) == "fuecoco" and star == 3:
				check(panel.item_rows.size() == 3, context + " three item rows")
			panel.close()
			check(not panel.is_open(), context + " closes")
			check(bm.remove_unit(u.id), context + " remove")
			main.board.refresh()
			scanned += 1
			await process_frame
	check(scanned == 60, "all 60 species/star layouts scanned")
	main.queue_free()
	await process_frame
