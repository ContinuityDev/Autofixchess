extends SceneTree
# S1: only real Main and the shipped SynergyTooltip. No pixel reads or engine-specific float formatting.
var passed: int = 0
var failed: int = 0
var golden_index: int = 0

const PINS = {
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
	"assets/pokemon/anim/aggron/anim.json": "48ab111fa024d90a73eba311c8e99dcaeea7352dab7be599c4d06ee7ca565464",
	"assets/pokemon/anim/alakazam/anim.json": "11f91cafc063d364338b601f5a169f4dfdb2d672336956d45000c14814039b0b",
	"assets/pokemon/anim/ampharos/anim.json": "348131c7ea6e341a683ea15885f879a2004e795a2408fb77dd629e3a3e42f2d9",
	"assets/pokemon/anim/aron/anim.json": "2203ebda514a0d292754bda4396f46752869987f75f9c0ea52d1efdffc3462e9",
	"assets/pokemon/anim/azumarill/anim.json": "afe2f3a65a3ff003d1149d42d475e059ecbc166390946e7d912265685504653d",
	"assets/pokemon/anim/azurill/anim.json": "e6e271e9d9bf11205fc7dfac44ec33d26383f9fa5369559beeee4175a3871645",
	"assets/pokemon/anim/blastoise/anim.json": "97874c235b0ee476668cb2478eeba40200a17e37abdb672929cb8549e2f61f78",
	"assets/pokemon/anim/budew/anim.json": "204e7d5dea89a78c1a71a668a951a5da213f823f48e1b96240667dec579eff21",
	"assets/pokemon/anim/bulbasaur/anim.json": "215b58c2ba47907393568291c3dbbf6289b1b0727e5a2352147b0c3c077a0202",
	"assets/pokemon/anim/butterfree/anim.json": "eb1e84f9dab8910d89bebaf4e3100dc93f43065871f3e09c582da5c4100dfce0",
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
	"assets/pokemon/anim/horsea/anim.json": "666df7ae3665b7a4e6a57b5a790dbb4360c5af60af944f47780ff4245362e954",
	"assets/pokemon/anim/igglybuff/anim.json": "5fb572fb032dd6ef23223fffba1e726e400e855994e8952315fe962683ddc675",
	"assets/pokemon/anim/incineroar/anim.json": "d82d612cd496dab0e71d744fba3ab60b7a7969624e5440f16260422a4c326135",
	"assets/pokemon/anim/ivysaur/anim.json": "d3cf09a3288999bca99aef0ca2302cba5c85e13838edc9d17cb9312c6ab61d5b",
	"assets/pokemon/anim/jigglypuff/anim.json": "0d1c05f030394adaaa2439f62c6c411aaf4cc3a35270bac898120631c0dd658d",
	"assets/pokemon/anim/jolteon/anim.json": "d28ad4b1fdc5c9fd00a4bf6461d93831a543fbf2a06e4069f9b7a26a99466411",
	"assets/pokemon/anim/kadabra/anim.json": "79384da909716e158011d129b8f11ba1a6f1b0977041c98885732ec4b07ad255",
	"assets/pokemon/anim/kingdra/anim.json": "835d35a4ded337c4c2d4d02fd49eeab3ac0c7b0b38be764a2899415a884bb7cf",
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
	"assets/pokemon/anim/seadra/anim.json": "a5440e68a5c72303a1bd81761e7b6d9d5f0938cf1c39a4da091a0953ea48a9c4",
	"assets/pokemon/anim/serperior/anim.json": "71605b489a523a596d2abc11573c20131a7aa536483944b51600d0df75b63dc4",
	"assets/pokemon/anim/servine/anim.json": "6f2e667da9e427f9e2855cb2baf3dae98ddc8152374b042a81c4cf960b8fe4b9",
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
	"assets/pokemon/anim/umbreon/anim.json": "78fc5c30a164b5b9d1a73b0c41b9b96ab59d40a03dee5f01dd10cdc1177334fb",
	"assets/pokemon/anim/vaporeon/anim.json": "699199e5e30148826ceb45cce511542fad0a877fccfa607236a8bf0458685ec1",
	"assets/pokemon/anim/venusaur/anim.json": "64d24b68acfdae0f4d4ae25885bd8cc9e078433f60b817f1c07bec5d7621d8fa",
	"assets/pokemon/anim/vibrava/anim.json": "2ffb8e8d7776bc27d0f06567bb6d9ab5d328070e16300526c771f08baa17e802",
	"assets/pokemon/anim/wartortle/anim.json": "d8146842d1ae0ea232d1dd9c2a6522a52220d0899245c7934d1b06c35571e3c1",
	"assets/pokemon/anim/whismur/anim.json": "4ee57da9d67d143b095e11069db524066c306b90d9e9438fb9ea3537a64add1a",
	"assets/pokemon/anim/wigglytuff/anim.json": "9bb3e470633047571da7a979dfae697e70b8e98bce1a8f41fd398732deb7dc42",
	"assets/pokemon/anim/zubat/anim.json": "ef05ad9f755287f6fbb444d97615b153d3b5ff5007a22e15e256b92b7b0f4b23",
	"assets/portraits/CREDITS.md": "06baf74f523d6a62252c8734639bf996aa2b22929a243b563c1924e915753a97",
	"assets/roster/wave1_CREDITS.md": "dfbcc560a82a82e2ad92b9365e62dea11e0f6f637a35cc50e7426e3511330780",
	"assets/roster/wave2_CREDITS.md": "22f6b6cc48cd6f70ccb91170ad66264caf35dad555058464988b75f31be3ea29",
	"assets/ui/detail/CREDITS.md": "55121dcbba09ce9903e7fc6b5b3b4760f0faf0392e8044427be26a9554fc5147",
	"assets/weather/CREDITS.md": "029cba6431f28412ce256a9b9d51b619be18a1f3a45b9e125d944103d5dc8187",
	"data/BOTS_CREDITS.md": "0c2f08978eb613f866f9e3fc85080664a65f324c98308b226323c5dd5faf9187",
	"data/ability_gaps.md": "5a78d62360b199c9194cd2d2b4235f220f946e42ad206cae3ead7250c44bffc7",
	"data/additional_picks.json": "0edcb1327df0f642dc606cb7b6b0c5cdc6fbb80813c0aebe338dd19fdd827641",
	"data/areas.json": "f1b3de6478213f8e56d05110a2563f0277367e0b04fc939ef299c0b334ee3cbf",
	"data/berries.json": "1646d6720b2439acb8098df355ea1905d9b1a3bded973dc89a75f42497a93a7f",
	"data/bots.json": "17a272617aac8716a57fbe7d615041377521ba5c862ec0ef8219c8fb7bc31448",
	"data/carousel.json": "b13d997172f69df6cfc0dda01eb55906ac9d45ee6f039f38ef0027c3a3689621",
	"data/combat_stats.json": "1236f3578ad344e8183affd08e719e3f90a4cdf73cc3400f0ee28298dd54379e",
	"data/economy.json": "78b939a68e82c459bea7dc75c747afad9b4b0f6623b28a06f3636ed93996c6cb",
	"data/eggs.json": "46fe98048ec7fe12f870727e74ba2b2be7d55852dfc9459afb8875f202d6ad79",
	"data/emeras.json": "05b51b4a1a199d280d8deeba4268470a901bd0cec5e160874844ccc23e1f8f5d",
	"data/evolution.json": "9c42d21f480bc32e9377f2478db59d7d4628f1850f046d31dbb94d7e3a77592f",
	"data/evolutions.json": "a33f522975c936138fe01b14a355962ae87554f6b2ec1c73a1aa974e188cfd70",
	"data/item_effects.json": "342aa29843e1ef3730f5dd0ce8c59c0d20309126527ab230d780e626987b228f",
	"data/items.json": "7fdfff12cc1d23fecfa389cbd12719152da10b0cc42de6f64b33ebf14e276efa",
	"data/lobby.json": "dfbf3d3144092cfb9cbc3dfc2a4cab9241eb7a047a703949f43bc8e26ed5fbaa",
	"data/pve_stages.json": "dbd536a24623e15ab13388e0049ee1f03a7f85ed3214c2d6e6967d3c55019bb4",
	"data/roster/wave1.json": "ab09b61c2a929436487c9a60b40c3779892b59afd48b3ea5a40be70b95341e6f",
	"data/roster/wave2.json": "15de7c3571f7110afa0781ae29a28b9bf36db0f5e8b051df14b5880b835c2395",
	"data/stages.json": "c3a1e3b6833a4487f52651cb6a36a15ca34e5f6e1fe78426ed49bd16d3728a99",
	"data/synergies.json": "57326424a9bea00dc064562cba8565d4482a00a0c5a4c6dcc277101f0e4e6a3d",
	"data/synergy_text.json": "cd6b669fa6844f3e73a1aa16129009384765a002615c96ee64ff0a30e2463beb",
	"data/weather.json": "a00e4cde041972ba0e9caefb2b66485f31a4801312187b912b6b48e146edacee",
	"project.godot": "a7bf036f661296033d872f368963ecfedf7e624130710c6e06f315e23f4a02b5",
	"scenes/main.tscn": "71723f97eceb57cfc69a32020ea530fa031b294724a0869cd949afc102d50ccd",
	"scenes/unit.tscn": "de8cbafd658c1663c04f3cabdce1fa488787fff65c048610d9ca2b8327813477",
	"scripts/additional_picks_badge.gd": "9d6055f9ca45acfaee7d8c7c9a1c6b149a295fd2da29036396c8b15e2c324c50",
	"scripts/additional_picks_data.gd": "0b30b956b2c21593cefe202738882423296effdeecf8a423d97c760a23d034b3",
	"scripts/additional_picks_layout.gd": "6c6e29bc9ac3a05f0e49da523ec3f5baea75fc40377ac8939a2f84f3587d235e",
	"scripts/additional_picks_model.gd": "b611848714c9d8dfd4125ceb3a7c1cd92437d713b5fcd06025c18b1b9e62c492",
	"scripts/additional_picks_panel.gd": "43b4d625cfad0f62304999b30f35e3c080accb6449cba4021c4ad5ba38e36dd7",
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
	"scripts/merge_model.gd": "a8fd25a96f9ffd73ba4c35e30ef34393d065b56dd38e95cd231de19b19cf1c0e",
	"scripts/pve_data.gd": "ff507013281fa06ccfc446d4a8e1c21ed841c52ce0d69aced4ea33989beaccaa",
	"scripts/pve_layout.gd": "38a59e1c215089503987c9794235d3490f76c186542b94abfdf112364663e553",
	"scripts/pve_model.gd": "2597176b805a7248815a05dd15d05315aa8906113511576a9ad0a976535a1726",
	"scripts/pve_reward_panel.gd": "1579bf63185b02e67b0b44a674198f4494bab345d4a72a4a2356e85bfa10335a",
	"scripts/roster_data.gd": "b07bac1c6fc4d1a8015ee315671e777bbfd05693e85290b23ee841042f4f620f",
	"scripts/roster_detail_panel.gd": "8042f0d48b8f59d73eefab1b89be6bd0708c3d30758ccfd40a2bc5f571eb1d49",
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
	"scripts/weather_badge.gd": "7a4de4b7c46387f3cc6ad8a539db8aa3cb14913936f095e33eab938dbb6365bb",
	"scripts/weather_data.gd": "f8aaeef2d47dd35d12138ae3307c986c8a97a70337d2d82ffd726ccf151e7a10",
	"scripts/weather_layout.gd": "780dbfe0faada9879baed78b53ecd3b66ed9480e4bba84f18a7864c458deed57",
	"scripts/weather_model.gd": "d1f561f9e6f5f2ee32cc211871db70e691bf85230264ee71b62557aa06be0db5",
	"scripts/weather_overlay.gd": "20f70a9390fbd9c28f31fb2c84a0c2c9ae5c131ad5be9e888773504849b3a33e",
	"tests/test_additional_picks.gd": "f355c3f56ccbfceab5e1c9232307eba98bbd07e7759719fe086f8e79148f383f",
	"tests/test_area.gd": "e14f12924b500c04fd08b64be27f2e9d6f9fc6f7b9ffb9db71663b07e665c1d5",
	"tests/test_berries.gd": "b034afb88cff95ac8e68a2847e5380c07c8b186ccf0937876a97d5de9060f125",
	"tests/test_board.gd": "1fbf2d00428c8621351f169e478ccd5fae37776957ef6aacd81cfda8b2d81d4c",
	"tests/test_board_grid.gd": "cbf5cbe54ac02b60af63a9de46e83ca5ebf292f2077526526d7d2db2944ece2b",
	"tests/test_bots.gd": "245ada2f944c2dd53fddeefc130ab9ed628f289bfa8632257872be7743fe1b95",
	"tests/test_carousel.gd": "fa8446bace9bfba2fb7629f0b0b8d2ca6a3f46fdfe98b085a93deb9600194b99",
	"tests/test_combat.gd": "c8c7833daae801acf79c1d530d3942644e2f76d5449da10fefecf0362e8b95a1",
	"tests/test_eggs.gd": "9abc9a9c8e6568f75accdb739310c8e9d9e35416f72601052302c3f2a16ed8ad",
	"tests/test_emera.gd": "0a7185f00768bce5e5930a31c7666f850cde7f932ec9450bb86c4f81e7045d8e",
	"tests/test_evolutions.gd": "e8a3ff54ffd061bfeb5eb63849813f179d49918e7f157bb867c7c33e52bc204b",
	"tests/test_item_effects.gd": "d1b9adb7a853815bba54cc23f7d3595e52c6121f9e887e4eb9837500a40a22a2",
	"tests/test_items.gd": "14f4ea23f269c3a833d684726baff25746837068cc14c15bb4e73805dbb7f8e8",
	"tests/test_layout.gd": "0b24b6e3ddea95c4be0ec6d2a87f26b039242f37697198ca73f3f599426c6021",
	"tests/test_merge.gd": "432c3b2a52454444d060dbc944b65d3428df9c08d45fa4c1f55480978558d440",
	"tests/test_movement_anim.gd": "90abf8f2e4b09e0b97552b84d879647192b18ffb69f283171ed94f42d46d438d",
	"tests/test_polish2.gd": "04006f6865bf1c2201aac1336765a21756e9e63d4a88ceb91c6474fa8b6fda7f",
	"tests/test_polish3.gd": "c1f08ce6453a4620060bb06ea60381a8003febff4260c4c968f8b9f7813e6794",
	"tests/test_pve.gd": "68bb290a2bd3a29e234d5e76f1d2ffba2dbbacb6f09f824e4079f8a975f4136e",
	"tests/test_roster_evolve.gd": "3671d31ca16f51d09c3eb74539e352766b26320598cb4029d5b65346a04f7d90",
	"tests/test_roster_wave1.gd": "aad1dc8f82d9d1dd033021878be4bdeba6b376c0c09fa22353133bb724bc38a0",
	"tests/test_roster_wave2.gd": "a8be4f41ddd73d654ae937d4fa7d29997d4de321d3861c7859c5b88193ff31af",
	"tests/test_shop.gd": "eecc3b405fff51ae2ef0ce475c15104a999904a06f8ff77e8a56a98bd6e944a4",
	"tests/test_synergy.gd": "3cbbfcfdcffc4aa0486a0fd62a95d9e8538ecd66ba8e3af6f6eaa94184d185b4",
	"tests/test_timers.gd": "ba8f9d22122af3a94111f0fe00f34e3981211a6c3f4a48199f306e719792d005",
	"tests/test_ui_polish.gd": "5479fc89b721f02d5a51547cbb8c2fa60c7ecaf736e560ea0d1b4cdf4b5a6f4c",
	"tests/test_unit_detail.gd": "acf256a9b8a659c658446da91f8bab4a7b3ac353eb9d6320d84b3d5b669932d1",
	"tests/test_weather.gd": "22afeae0c4433107bb88db7dbf8ebe9ad377610823ac04545af0a551b995f3a0",
}

const FOLDER_PINS = {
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
	"assets/pokemon": [265, "323773d5d0d57eb22f881805a9630161b09325cb6e845d381552c0ebb736d144"],
	"assets/pokemon/anim/abra": [62, "c0bd51c569811558e043022ef413d63121e66f4982ab3707e11604d99693045a"],
	"assets/pokemon/anim/aggron": [72, "2cb0c488f9ce22dbbd26d84b81297854fea34b749f57163f27a071bcfa16eed9"],
	"assets/pokemon/anim/alakazam": [52, "83c9a0854c87a78c81d7c985242694c8e1ea4aea8d6a2b7541f239b242f76dd5"],
	"assets/pokemon/anim/ampharos": [52, "1ec378cf1215cccef6508decb1637d003d97e35944a4da16dbadf6554004c521"],
	"assets/pokemon/anim/aron": [48, "7c10df22fe568f13ecc75af65ead1309afe3403b08e61b31cc6cd416a84ec410"],
	"assets/pokemon/anim/azumarill": [62, "75f2881f2c3ab96da9a8228a9f1dc06fb5ddafc7a3f3e047a22acd251bc23760"],
	"assets/pokemon/anim/azurill": [52, "f6180b8746c7722dac7809a42c14c2ebfc216d7a475f3119ded494c3bee731da"],
	"assets/pokemon/anim/blastoise": [54, "250995b19bac35709fa016fbf669b19d38c45db2b1444241c43f9e6cef05205b"],
	"assets/pokemon/anim/budew": [58, "0e0e906e5fa9cab04c6aa768ddc64d50d7d60bba385fde120467af279082b836"],
	"assets/pokemon/anim/bulbasaur": [46, "26c310018168b636161f74b40fb5068219e375a2b88b4f3945f24231a0625778"],
	"assets/pokemon/anim/butterfree": [84, "9cfd2a0405bc94fd6f46dadfbb4f10b11dde16dcc5865d10384e17991a0f347c"],
	"assets/pokemon/anim/caterpie": [44, "21149e6560d72f98e41673c186cb783fc12a41552ed20a4320401d3ea8ad6a1a"],
	"assets/pokemon/anim/chandelure": [64, "14e8791bdb0e505634ebb598ea45a6382c07ac6065ad9fc8581ae975dfe32098"],
	"assets/pokemon/anim/charizard": [56, "e9f7e32ed0ac662e418218c18902b6dbcf5be1f714e9fcda371332bde54a58da"],
	"assets/pokemon/anim/charmander": [48, "b4a3a0088f41f49535752808b14abcccd5c2230aa45cc75cdd4d6c03e0525a97"],
	"assets/pokemon/anim/charmeleon": [52, "0b4cb84dcc775a33bd21f617cfff06b2751b2d352d29add5ee910ee602f4a0a4"],
	"assets/pokemon/anim/conkeldurr": [58, "7ae05be0899a1825bae1d88801f3e634170f9971967b6a2bab8d5b3d044201fa"],
	"assets/pokemon/anim/crobat": [64, "fccf5ab6cf570279d631d177e6593f2b0e7b064205e9f6abbd630725812b3deb"],
	"assets/pokemon/anim/crocalor": [52, "208ab6c562e630a4321dd247594168524f681457a08004dfefa58e4b85912184"],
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
	"assets/pokemon/anim/grovyle": [50, "84942ecbd8173c71b04b4f728ff39f5ed1f032e77d63cb31125905b62814d91d"],
	"assets/pokemon/anim/gurdurr": [48, "2095404f068d4a559c6b4440edf631248bcf43089a288ae0386e1eea4ad5a4c3"],
	"assets/pokemon/anim/gyarados": [52, "99e5943e74fae8689844a2635e9c58071ead9d8c9319b2c07cbb1e3710333682"],
	"assets/pokemon/anim/haunter": [64, "1c54b728e29e24e1d58f6d33eb0d174857bc1b599e5a938a9e36838137db8dc8"],
	"assets/pokemon/anim/horsea": [50, "9a63f662d2a37b0d39a33d41f13f063a6b34a9f4e56574801bcf0ffd7fbb4294"],
	"assets/pokemon/anim/igglybuff": [46, "34fa6d7ff5ccbb4377686b15f1ec386362228a00b5c47b1786e77372373f36fd"],
	"assets/pokemon/anim/incineroar": [62, "f41ee012c26d0cfd954e82a47d405aece45fe1ad693b4458db278961a92eff27"],
	"assets/pokemon/anim/ivysaur": [38, "bb392748688efd296e9513c74e7a2c9563ec3a040d6bc7524ac9d0a26a438fba"],
	"assets/pokemon/anim/jigglypuff": [52, "a6636f1d8ce5d624508b50553d5d3e32c48ab6fe079e24b6f2ea8dc430d33cdc"],
	"assets/pokemon/anim/jolteon": [52, "068779524c9d71e20b65d260a0e0a51dd31b323c4e62db130a6e136d6af9c5bd"],
	"assets/pokemon/anim/kadabra": [54, "0fa7363fe60a89c51f67d55270db5d6d099f8ea2fb6f0f45220247846d2d59ca"],
	"assets/pokemon/anim/kingdra": [52, "b73d317f402c760e4a493112f5b104dceacd20d22f7ab17128eeb87c009cbb05"],
	"assets/pokemon/anim/lairon": [48, "590c7c27c9cb8929c763a8df57957c8627c805fc824517e670cc8863995c5619"],
	"assets/pokemon/anim/lampent": [64, "2f958ea24f60eec4915f8da57c3c219dc009f5dbf7291205a106583ddfa4c019"],
	"assets/pokemon/anim/larvitar": [50, "ff1a339b92292aa93c14ff298e05aca1918539c8f474b62d9a9486d9ae2691d7"],
	"assets/pokemon/anim/leafeon": [54, "415ad1813963654bb90c4231afeb943f123b91f0f543ce036f18e09fbf61e658"],
	"assets/pokemon/anim/leavanny": [48, "96e22b7432eef83c1c21a6b5f2981dd7f3c21ffac9d08989a741d096dcbe9df1"],
	"assets/pokemon/anim/litten": [62, "9456c45d50eb3e9bca9b37f636e738709b85cb999484b0fc41218c43697b309f"],
	"assets/pokemon/anim/litwick": [38, "ef77659ddd0f77e0fe833fc4e0d7a7d7f665a2e01d73e371281525e090a8c3d6"],
	"assets/pokemon/anim/loudred": [64, "67a0d7e308fb00001d84a227aafaabfabdd592cab199004f8f2d8943246fe918"],
	"assets/pokemon/anim/machamp": [56, "5bd75640ca24b61fa210278e4eeb31ad38991c50916817d17ca422056111668a"],
	"assets/pokemon/anim/machoke": [50, "c9300726a1c892858a6d7ac69cc52d1432f2dd923439be77a0feacc1e3b10da9"],
	"assets/pokemon/anim/machop": [48, "9da9e9825ae46ddfe861be27f14dda8cddaf660ec4c18979f573331e4e3f5257"],
	"assets/pokemon/anim/magby": [48, "c3aabd7c6d5094d11efd1c395e1773a24d5ae8759178a50f1829f85d4dfc958f"],
	"assets/pokemon/anim/magikarp": [64, "3bc43dd9e5f4945ee875cf1523143f02d79e79c9e263be3873b65c58934e4d67"],
	"assets/pokemon/anim/magmar": [52, "33631a8c8457c270378013ec82109b329724caf1e486ce8ef55ef5837154766a"],
	"assets/pokemon/anim/magmortar": [54, "cec0cf87b83d134270b22afeb23b1a7c7eb2db8acb7d2cd29b3188907444d156"],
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
	"assets/pokemon/anim/metapod": [66, "24ded4505c72f06140205d033276a406455c45440ed516b8d19ad000780f7817"],
	"assets/pokemon/anim/omanyte": [62, "c02c179cb19ac1da0581ed23c39e8ec80a94b58a29488b9be6d0ff100902c3e7"],
	"assets/pokemon/anim/omastar": [62, "2d0789c94a54b75617b1194b62a075e50ca2cc6358bb80e9a5e0c38b5e37d316"],
	"assets/pokemon/anim/pawmi": [60, "0d6f2f266cc1d54c5ae104ba5d1a6903c2055af813309402a5e20143c8e33446"],
	"assets/pokemon/anim/pawmo": [54, "1fd4625f83ae19832c9c3c687dfab10b9c10c199db93b8d69c0734bf81834e32"],
	"assets/pokemon/anim/pawmot": [54, "8f9a9263af3b0c8e42097ffd51acef48eeefcf8ecea28d4415ed90e240ebb48a"],
	"assets/pokemon/anim/pichu": [62, "989e920c9477f19160568644fddf25eb84205a29bc34193182c1f68a68305f3a"],
	"assets/pokemon/anim/pikachu": [54, "ddbca97394a2843c853db68de6f02813bb436401d6f424a52231f42eeb0c1e18"],
	"assets/pokemon/anim/piloswine": [58, "f5a476fa0f59bec6f7810665b371e80baba5a3c4a710d7168cda9766cc508c32"],
	"assets/pokemon/anim/pupitar": [54, "575b56d16320b6fa70c812620b3e1b57bc58e1f3ee79a859bf5614c7694dccc1"],
	"assets/pokemon/anim/raichu": [54, "8aa5bc4a41ecbb6bba87740f9e8dfd8433158afc7be0e62c5d4ff78d715decda"],
	"assets/pokemon/anim/reuniclus": [60, "ab724e726a9131140d138479814ed0fa2f684f7b855f101f22e1cc6b443981c4"],
	"assets/pokemon/anim/roselia": [62, "7dd5c5f1b4eff5fb3c1a884650ba2bf573d9ab577697864c30cb458aa7f104bd"],
	"assets/pokemon/anim/roserade": [60, "4822ba2cc8a095ba657d5de37cbcfb31c11ee4d27fb7fdc8cf93ea3742437c8f"],
	"assets/pokemon/anim/sceptile": [52, "e91e10c9773c5078723afab224cbe51f8b7e1e74919ae5968140a19c9ca05f75"],
	"assets/pokemon/anim/seadra": [52, "3fc56f4969edf2c7cb51a05165ea849e6f5e95442650aaad69b1fcde78ee8c63"],
	"assets/pokemon/anim/serperior": [56, "b3b34842f05d75c49283bef5e335c32cd81a3aaa7ab84137076bf1accedd0f5b"],
	"assets/pokemon/anim/servine": [48, "c569e97e9e7fde38d9d51ee19793de5004119cf70ba8a96086e4f49952e4131b"],
	"assets/pokemon/anim/sewaddle": [54, "8c49f79789700780dbf15e38b3d4fb8e467dca72e12a806b81850c45accb8ab5"],
	"assets/pokemon/anim/skeledirge": [52, "074367852aa5c40d5c7db3fc1c0339f21bbe8779dad42128bc0d7cb133cc2926"],
	"assets/pokemon/anim/snivy": [50, "63897dbf86bd474dbd8fcf938005eddc973028bf382749b52e5387de62a5012f"],
	"assets/pokemon/anim/solosis": [58, "9a50d948b949cb19f143c5106e62373447306cbb5ff41f5898c7236386e3524a"],
	"assets/pokemon/anim/spearow": [66, "cf102d921f52f5e869c0e4ed8d33146e3b612a59f8b4c99e4fc327896a9a1c77"],
	"assets/pokemon/anim/sprigatito": [54, "d5a563bde8ab32988e01154bcc9fa6135e19fd2765860b02e7700f2b70eae52a"],
	"assets/pokemon/anim/squirtle": [48, "da27912c067e6faeb807bedd74fc454d949d4d5c6e66d39e23c912b500f12278"],
	"assets/pokemon/anim/swadloon": [48, "eca58e9b23d08981410b8cecbdd642d98131ec9c1842518ea7621da13becbf54"],
	"assets/pokemon/anim/swellow": [60, "5a9022c8edcd3aa77498cba3b75af34b976b37638001d295c425e8086cb0f25b"],
	"assets/pokemon/anim/swinub": [54, "167429890b39c1158e24dc1ae2bc87471cbe33903ec5c92339cd6a35460fa9ae"],
	"assets/pokemon/anim/sylveon": [50, "d00e81ff254550b5b6e1327482a9554d11de0904932a13bdb527e40a75d00ba9"],
	"assets/pokemon/anim/taillow": [62, "3cc06b910371a1f4a9a32bb930f5fbe62e35617b18244776ae69d7659e366e01"],
	"assets/pokemon/anim/timburr": [48, "ba0703f30450c59de69967f929635f2f2193dbae6b6f0a3b32794d1ca46efab8"],
	"assets/pokemon/anim/togekiss": [74, "c54e5701802d528c8a9dc0cbc925897fceab8ac8c2b1279335b4de41dbf3e607"],
	"assets/pokemon/anim/togepi": [54, "051604b3fcc221dd0b19dfb23cb4b92c6268ccca0c0afa2b8b5657ff3694abfe"],
	"assets/pokemon/anim/togetic": [56, "08f10fff44fe6ab8a99f991d0637a89a9ce5768822aaf4d192e2de0144b9487c"],
	"assets/pokemon/anim/torracat": [60, "81eee217b9f596037be7210eb73a961628ce1e697ecae341cf375fc22f509210"],
	"assets/pokemon/anim/trapinch": [52, "103aa4827461b50559ad5aca8dece336c8df8175c01c4224e39cc08d83dfa623"],
	"assets/pokemon/anim/treecko": [32, "1e485254568e588744e19458a2f4b983723468bf5dd8e33981fb3f13fc9415c3"],
	"assets/pokemon/anim/tyranitar": [56, "e751de51d6c9d895614fb211184265a85e8c1103fcc84f571e2729cff612b2e7"],
	"assets/pokemon/anim/umbreon": [46, "28ab518ef6fe1792e84c3d7b9e7fb0ba7991f6b20eaf6c1ec29ad5a880e3fa0e"],
	"assets/pokemon/anim/vaporeon": [54, "61fda9fd4c8e3038940a95a577dba656471dcbdea5ff006139e499d6dd9d1e11"],
	"assets/pokemon/anim/venusaur": [42, "c983dfae8cf012a31b7118a2139dfbe1041ec9e775d8d2c1ad9c85b32f7944c3"],
	"assets/pokemon/anim/vibrava": [56, "785e7ec25f320f630b35dde78368f9031ca1fd80ef445aaa4a97bee0cc67b790"],
	"assets/pokemon/anim/wartortle": [60, "dc300f1cdaef612df2ad5a6ba7b63c19b2e5b62e0aff28bab393c0316d9dd3b8"],
	"assets/pokemon/anim/whismur": [68, "1537a7c947e46f088627a1ab12246048a500af9a77be3973695c7da0f9678b1f"],
	"assets/pokemon/anim/wigglytuff": [54, "4394595240ec2fd992ba5168efb17d31f92400677a97a7c74b89295abc086c78"],
	"assets/pokemon/anim/zubat": [68, "94df960bfe549d4b6781ac251f5093b653ca47c90c6853c28125b26e3367f48c"],
	"assets/portraits": [132, "010072916971cfd6d15e80dec61e35737d24c26da869af93f678828b5b095ac4"],
	"assets/types": [32, "12105e0af0a54566fff2d5200c32b887deab16660e67d0e1021082080c3146ed"],
	"assets/ui": [4, "4391344d947f3bafdfa847432a25b99a5a5a03fa83885541595e33bc845be7c7"],
	"assets/ui/detail": [14, "14181de3c61b65691222c6af890f815dca74a20ff73748a712ff763eee47cc97"],
	"assets/weather": [13, "703abfdd32f287b9e872c5ea2ce0e3ed17228de7608bc345ee237c898948daab"],
}

const GOLDENS = [
	"TEXT AMORPHOUS name=Amorphous defined=true icon=res://assets/types/AMORPHOUS.png tiers=3:FLUID:C 5:SHAPELESS:C 7:ETHEREAL:C",
	"TEXT AQUATIC name=Aquatic defined=false icon=res://assets/types/AQUATIC.png tiers=2:SWIFT_SWIM:M 4:HYDRATION:M 6:WATER_VEIL:M 8:SURGE_SURFER:M",
	"TEXT ARTIFICIAL name=Artificial defined=false icon=res://assets/types/ARTIFICIAL.png tiers=2:DUBIOUS_DISC:M 4:LINK_CABLE:M 6:GOOGLE_SPECS:M",
	"TEXT BABY name=Baby defined=true icon=res://assets/types/BABY.png tiers=3:HATCHER:D 5:BREEDER:D 7:GOLDEN_EGGS:D",
	"TEXT BUG name=Bug defined=true icon=res://assets/types/BUG.png tiers=2:COCOON:M 4:INFESTATION:M 6:HORDE:M 8:HEART_OF_THE_SWARM:M",
	"TEXT DARK name=Dark defined=true icon=res://assets/types/DARK.png tiers=3:HONE_CLAWS:M 5:ASSURANCE:M 7:BEAT_UP:M",
	"TEXT DRAGON name=Dragon defined=true icon=res://assets/types/DRAGON.png tiers=3:DRAGON_ENERGY:M 5:DRAGON_SCALES:D 7:DRAGON_DANCE:D",
	"TEXT ELECTRIC name=Electric defined=true icon=res://assets/types/ELECTRIC.png tiers=3:RISING_VOLTAGE:C 5:POWER_SURGE:C 7:SUPERCHARGED:C",
	"TEXT FAIRY name=Fairy defined=true icon=res://assets/types/FAIRY.png tiers=2:AROMATIC_MIST:M 4:FAIRY_AURA:M 6:PIXILATE:M 8:MOON_FORCE:M",
	"TEXT FIELD name=Field defined=true icon=res://assets/types/FIELD.png tiers=3:BULK_UP:C 6:RAGE:C 9:ANGER_POINT:C",
	"TEXT FIGHTING name=Fighting defined=true icon=res://assets/types/FIGHTING.png tiers=2:GUTS:D 4:STURDY:D 6:DEFIANT:D 8:COACHING:D",
	"TEXT FIRE name=Fire defined=true icon=res://assets/types/FIRE.png tiers=2:FLAME_BODY:C 4:WILDFIRE:C 6:BLAZE:C 8:DESOLATE_LAND:D",
	"TEXT FLORA name=Flora defined=true icon=res://assets/types/FLORA.png tiers=3:COTTONWEED:M 4:FLYCATCHER:M 5:FRAGRANT:M 6:FLOWER_POWER:M",
	"TEXT FLYING name=Flying defined=true icon=res://assets/types/FLYING.png tiers=2:TAILWIND:M 4:FEATHER_DANCE:M 6:MAX_AIRSTREAM:M 8:SKYDIVE:M",
	"TEXT FOSSIL name=Fossil defined=true icon=res://assets/types/FOSSIL.png tiers=2:ANCIENT_POWER:M 4:ELDER_POWER:M 6:FORGOTTEN_POWER:M",
	"TEXT GHOST name=Ghost defined=true icon=res://assets/types/GHOST.png tiers=2:CURSE_OF_VULNERABILITY:D 4:CURSE_OF_WEAKNESS:D 6:CURSE_OF_TORMENT:D 8:CURSE_OF_FATE:D",
	"TEXT GOURMET name=Gourmet defined=false icon=res://assets/types/GOURMET.png tiers=3:APPETIZER:M 4:LUNCH_BREAK:M 5:BANQUET:M",
	"TEXT GRASS name=Grass defined=true icon=res://assets/types/GRASS.png tiers=3:INGRAIN:C 5:GROWTH:C 7:SPORE:C 9:OVERGROW:D",
	"TEXT GROUND name=Ground defined=true icon=res://assets/types/GROUND.png tiers=2:TILLER:D 4:DIGGER:D 6:DRILLER:D 8:DEEP_MINER:D",
	"TEXT HUMAN name=Human defined=true icon=res://assets/types/HUMAN.png tiers=2:MEDITATE:C 4:FOCUS_ENERGY:C 6:CALM_MIND:C",
	"TEXT ICE name=Ice defined=false icon=res://assets/types/ICE.png tiers=2:CHILLY:M 4:FROSTY:M 6:FREEZING:M 8:SHEER_COLD:M",
	"TEXT LIGHT name=Light defined=true icon=res://assets/types/LIGHT.png tiers=2:SHINING_RAY:M 3:LIGHT_PULSE:M 4:ETERNAL_LIGHT:M 5:MAX_ILLUMINATION:M",
	"TEXT MONSTER name=Monster defined=true icon=res://assets/types/MONSTER.png tiers=2:PURSUIT:M 4:BRUTAL_SWING:M 6:POWER_TRIP:M 8:MERCILESS:M",
	"TEXT NORMAL name=Normal defined=true icon=res://assets/types/NORMAL.png tiers=3:STAMINA:C 5:STRENGTH:C 7:ENDURE:C 9:PURE_POWER:D",
	"TEXT POISON name=Poison defined=true icon=res://assets/types/POISON.png tiers=3:POISONOUS:C 5:VENOMOUS:C 7:TOXIC:C",
	"TEXT PSYCHIC name=Psychic defined=true icon=res://assets/types/PSYCHIC.png tiers=3:PRECOGNITION:C 5:AURA:C 7:TRANSCENDENCE:C",
	"TEXT ROCK name=Rock defined=true icon=res://assets/types/ROCK.png tiers=2:BATTLE_ARMOR:C 4:MOUTAIN_RESISTANCE:C 6:DIAMOND_STORM:C",
	"TEXT SOUND name=Sound defined=true icon=res://assets/types/SOUND.png tiers=2:LARGO:M 4:ALLEGRO:M 6:PRESTO:M",
	"TEXT STEEL name=Steel defined=false icon=res://assets/types/STEEL.png tiers=2:STEEL_SURGE:M 4:STEEL_SPIKE:M 6:CORKSCREW_CRASH:M 8:MAX_MELTDOWN:M",
	"TEXT STELLAR name=Stellar defined=false icon=res://assets/types/STELLAR.png tiers=1:TERASTAL:M 2:TERA_RAID:M 3:TERASTAL_FESTIVAL:M",
	"TEXT WATER name=Water defined=true icon=res://assets/types/WATER.png tiers=3:RAIN_DANCE:C 6:DRIZZLE:C 9:PRIMORDIAL_SEA:C",
	"TEXT WILD name=Wild defined=false icon=res://assets/types/WILD.png tiers=2:QUICK_FEET:M 4:RUN_AWAY:M 6:HUSTLE:M 9:BERSERK:M",
	"TEXT_TOTAL types=32 tiers=112 C=33 D=20 M=59 notes=|Partly active|Not yet active",
	"DESC ELECTRIC ELECTRIC Pokémon basic attacks can trigger two additional attacks.",
	"  TIERTEXT RISING_VOLTAGE Every 4 attacks, perform a triple attack",
	"  TIERTEXT POWER_SURGE Every 3 attacks, perform a triple attack",
	"  TIERTEXT SUPERCHARGED Triple attacks also burn 10 PP of the target and charge a CELL_BATTERY by 5%",
	"DESC GRASS GRASS Pokémon heal and produce berries over time. 40% of overheal is gained as max HP.",
	"  TIERTEXT INGRAIN Restore 5 HP every 2s. Get a berry tree.",
	"  TIERTEXT GROWTH Restore 15 HP every 2s. Get another berry tree.",
	"  TIERTEXT SPORE Restore 25 HP every 2s. Get a third berry tree.",
	"  TIERTEXT OVERGROW Your berry trees turn golden. When consuming a berry, gain 50 AP.",
	"DESC DARK DARK Pokémon's critical hits are more powerful and more frequent. Melee Dark Pokémon DASH to the farthest target reachable.",
	"  TIERTEXT HONE_CLAWS Gain +30% CRIT_CHANCE and +40% CRIT_POWER",
	"  TIERTEXT ASSURANCE Gain +40% CRIT_CHANCE and +60% CRIT_POWER",
	"  TIERTEXT BEAT_UP Gain +50% CRIT_CHANCE and +100% CRIT_POWER",
	"DESC STEEL STEEL Pokémon deal a percentage of their damage as TRUE and give 3 DEF to your whole team when activated.",
	"  TIERTEXT STEEL_SURGE Deal 33% of ATK as TRUE",
	"  TIERTEXT STEEL_SPIKE Deal 66% of ATK as TRUE",
	"  TIERTEXT CORKSCREW_CRASH Deal 100% of ATK as TRUE",
	"  TIERTEXT MAX_MELTDOWN Deal 125% of ATK as TRUE",
	"DESC GOURMET GOURMET Pokémon can be equipped with a CHEF_HAT. Chefs will cook up their Signature Dish between fights and feed ADJACENT allies, giving them various buffs and effects.",
	"  TIERTEXT APPETIZER Gain 1 CHEF_HAT. Cook 1 Signature Dish after every round and feed the STRONGEST ADJACENT ally.",
	"  TIERTEXT LUNCH_BREAK The Chef cook 2 dishes and feed the 2 STRONGEST ADJACENT allies after every round.",
	"  TIERTEXT BANQUET Have 2 CHEF_HAT in total.",
	"DESC BABY BABY Pokémon have a chance to bring you Pokémon Eggs to comfort you after a defeat. Chance stacks with losing streaks.",
	"  TIERTEXT HATCHER Each BABY has a 10% chance to find an EGG_FOR_SELL.",
	"  TIERTEXT BREEDER Get at least one EGG_FOR_SELL after each defeat against a player. Eggs hatch 1 stage earlier.",
	"  TIERTEXT GOLDEN_EGGS Each BABY has a 10% chance to find a Golden Egg. Golden eggs can be sold for 10 GOLD or give an EMERA when hatched.",
	"DESC FIGHTING FIGHTING Pokémon block a flat amount of damage on every hit received. After 10 hits blocked, throw the melee target away, destroying their SHIELD.",
	"  TIERTEXT GUTS Blocks 3 damage",
	"  TIERTEXT STURDY Blocks 6 damage",
	"  TIERTEXT DEFIANT Blocks 9 damage",
	"  TIERTEXT COACHING Blocks 12 damage. Get a Training Bag. Each stage, FIGHTING Pokémon on the bench with a training bag or a pillar on their left will train and gain 4 ATK and 10% BASE max HP permanently.",
	"GATE auto_headless mode=-1 on=false node=false",
	"GATE off mode=0 on=false node=false",
	"GATE on mode=1 on=true node=true parent_is_main=true",
	"ROWS BABY:4/1 ELECTRIC:3/1 FIRE:2/1 BUG:2/1 GRASS:2/0 DARK:2/0 FIELD:2/0 HUMAN:1/0 AMORPHOUS:1/0 GHOST:1/0 FIGHTING:1/0 FAIRY:1/0 POISON:1/0 NORMAL:1/0 LIGHT:1/0",
	"UNITS budew(6,1) bulbasaur(1,0) caterpie(2,3) charmander(2,0) duskull(7,3) egg(4,0) elekid(3,1) igglybuff(0,2) litten(0,1) machop(6,0) magby(7,1) mareep(1,1) nest(5,0) pawmi(5,2) pikachu(0,0) sewaddle(4,3) squirtle(3,0)",
	"POPUP AMORPHOUS tier=0 open=true x=330 w=520",
	"  ICON present res://assets/types/AMORPHOUS.png",
	"  TITLE Amorphous",
	"  DESC AMORPHOUS Pokémon are extremely flexible and lack their own shape. Your team gains HP and SPEED by activating a wide variety of synergies.",
	"  Tier1 active=false head=(3) Fluid note=- text=Ally team gains 1 SPEED and 3 HP per unique active synergy",
	"  Tier2 active=false head=(5) Shapeless note=- text=Ally team gains 3 SPEED and 6 HP per unique active synergy",
	"  Tier3 active=false head=(7) Ethereal note=- text=Ally team gains 5 SPEED and 10 HP per unique active synergy",
	"  HOLDERS caterpie highlighted=caterpie",
	"  OUTLINES 1 ok",
	"  INV controls=12 outside_popup=0 inside_view=true right_of_panel=true blocks=3 stacked=true labels=4 unfit=0",
	"POPUP AQUATIC tier=1 open=true x=330 w=520",
	"  ICON present res://assets/types/AQUATIC.png",
	"  TITLE Aquatic",
	"  DESC AQUATIC Pokémon mitigate status afflictions for all your team. After 7s, a TIDAL_WAVE cleans up negative status and field effects, heals your AQUATIC allies, and knocks back and damages enemies.",
	"  Tier1 active=true head=(2) Swift Swim note=Not yet active text=-30% negative status duration and damage. Wave heals 10% max HP and deal 5% max HP as TRUE.",
	"  Tier2 active=false head=(4) Hydration note=Not yet active text=-50% negative status duration and damage. Wave heals 20% max HP and deal 10% max HP as TRUE.",
	"  Tier3 active=false head=(6) Water Veil note=Not yet active text=-70% negative status duration and damage. Wave heals 30% max HP and deal 15% max HP as TRUE. A second wave hits after 14s.",
	"  Tier4 active=false head=(8) Surge Surfer note=Not yet active text=Waves hit every 7s for the rest of combat. After the first wave, a Surfing Pikachu joins you in battle.",
	"  HOLDERS  highlighted=",
	"  OUTLINES 0 ok",
	"  INV controls=23 outside_popup=0 inside_view=true right_of_panel=true blocks=4 stacked=true labels=9 unfit=0",
	"POPUP ARTIFICIAL tier=1 open=true x=330 w=520",
	"  ICON present res://assets/types/ARTIFICIAL.png",
	"  TITLE Artificial",
	"  DESC ARTIFICIAL Pokémon give tools and gain ATK, AP and SHIELD when holding items.",
	"  Tier1 active=true head=(2) Dubious Disc note=Not yet active text=Get a tool. It is removed when losing the synergy.",
	"  Tier2 active=false head=(4) Link Cable note=Not yet active text=Per held item, gain +5% BASE ATK, +5 AP and SHIELD equal to 5% of max HP. Get another tool.",
	"  Tier3 active=false head=(6) Goggle Specs note=Not yet active text=Per held item, gain +10% BASE ATK, +10 AP and SHIELD equal to 10% of max HP. Get another tool.",
	"  HOLDERS  highlighted=",
	"  OUTLINES 0 ok",
	"  INV controls=18 outside_popup=0 inside_view=true right_of_panel=true blocks=3 stacked=true labels=7 unfit=0",
	"POPUP BABY tier=1 open=true x=330 w=520",
	"  ICON present res://assets/types/BABY.png",
	"  TITLE Baby",
	"  DESC BABY Pokémon have a chance to bring you Pokémon Eggs to comfort you after a defeat. Chance stacks with losing streaks.",
	"  Tier1 active=true head=(3) Hatcher note=Partly active text=Each BABY has a 10% chance to find an EGG_FOR_SELL.",
	"  Tier2 active=false head=(5) Breeder note=Partly active text=Get at least one EGG_FOR_SELL after each defeat against a player. Eggs hatch 1 stage earlier.",
	"  Tier3 active=false head=(7) Golden Eggs note=Partly active text=Each BABY has a 10% chance to find a Golden Egg. Golden eggs can be sold for 10 GOLD or give an EMERA when hatched.",
	"  HOLDERS budew,elekid,igglybuff,magby highlighted=budew,elekid,igglybuff,magby",
	"  OUTLINES 4 ok",
	"  INV controls=18 outside_popup=0 inside_view=true right_of_panel=true blocks=3 stacked=true labels=7 unfit=0",
	"POPUP BUG tier=1 open=true x=330 w=520",
	"  ICON present res://assets/types/BUG.png",
	"  TITLE Bug",
	"  DESC At the start of combat spawns a copy of your STRONGEST BUG Pokémon.",
	"  Tier1 active=true head=(2) Cocoon note=Not yet active text=Copy 1 BUG Pokémon",
	"  Tier2 active=false head=(4) Infestation note=Not yet active text=Copy 2 BUG Pokémon",
	"  Tier3 active=false head=(6) Horde note=Not yet active text=Copy 3 BUG Pokémon",
	"  Tier4 active=false head=(8) Heart Of The Swarm note=Not yet active text=Copy 4 BUG Pokémon and get a Bug Nest. If you have space on bench, a copy of your lowest rarity and not fully evolved BUG Pokémon will spawn each round.",
	"  HOLDERS caterpie,sewaddle highlighted=caterpie,sewaddle",
	"  OUTLINES 2 ok",
	"  INV controls=23 outside_popup=0 inside_view=true right_of_panel=true blocks=4 stacked=true labels=9 unfit=0",
	"POPUP DARK tier=0 open=true x=330 w=520",
	"  ICON present res://assets/types/DARK.png",
	"  TITLE Dark",
	"  DESC DARK Pokémon's critical hits are more powerful and more frequent. Melee Dark Pokémon DASH to the farthest target reachable.",
	"  Tier1 active=false head=(3) Hone Claws note=Not yet active text=Gain +30% CRIT_CHANCE and +40% CRIT_POWER",
	"  Tier2 active=false head=(5) Assurance note=Not yet active text=Gain +40% CRIT_CHANCE and +60% CRIT_POWER",
	"  Tier3 active=false head=(7) Beat Up note=Not yet active text=Gain +50% CRIT_CHANCE and +100% CRIT_POWER",
	"  HOLDERS duskull,litten highlighted=duskull,litten",
	"  OUTLINES 2 ok",
	"  INV controls=18 outside_popup=0 inside_view=true right_of_panel=true blocks=3 stacked=true labels=7 unfit=0",
	"POPUP DRAGON tier=1 open=true x=330 w=520",
	"  ICON present res://assets/types/DRAGON.png",
	"  TITLE Dragon",
	"  DESC DRAGON Pokémon amplify synergies and gain more stats when fully evolved.",
	"  Tier1 active=true head=(3) Dragon Energy note=Not yet active text=Dragon's second synergy counts double (not the third)",
	"  Tier2 active=false head=(5) Dragon Scales note=Partly active text=Dragons gain 5 SHIELD for each STAR of all your DRAGON units on board",
	"  Tier3 active=false head=(7) Dragon Dance note=Partly active text=Dragons gain 1 SPEED and 1 AP for each STAR of all your DRAGON units on board",
	"  HOLDERS charmander highlighted=charmander",
	"  OUTLINES 1 ok",
	"  INV controls=18 outside_popup=0 inside_view=true right_of_panel=true blocks=3 stacked=true labels=7 unfit=0",
	"POPUP ELECTRIC tier=1 open=true x=330 w=520",
	"  ICON present res://assets/types/ELECTRIC.png",
	"  TITLE Electric",
	"  DESC ELECTRIC Pokémon basic attacks can trigger two additional attacks.",
	"  Tier1 active=true head=(3) Rising Voltage note=- text=Every 4 attacks, perform a triple attack",
	"  Tier2 active=false head=(5) Power Surge note=- text=Every 3 attacks, perform a triple attack",
	"  Tier3 active=false head=(7) Supercharged note=- text=Triple attacks also burn 10 PP of the target and charge a CELL_BATTERY by 5%",
	"  HOLDERS elekid,mareep,pawmi,pikachu highlighted=elekid,mareep,pawmi,pikachu",
	"  OUTLINES 4 ok",
	"  INV controls=12 outside_popup=0 inside_view=true right_of_panel=true blocks=3 stacked=true labels=4 unfit=0",
	"POPUP FAIRY tier=0 open=true x=330 w=520",
	"  ICON present res://assets/types/FAIRY.png",
	"  TITLE Fairy",
	"  DESC FAIRY Pokémon use wands to deal additional SPECIAL and various effects with their attacks.",
	"  Tier1 active=false head=(2) Aromatic Mist note=Not yet active text=Pick one of 3 wands among BLAST_WAND, HP_SWAP_WAND, SPIRIT_WAND, LONG_WAND",
	"  Tier2 active=false head=(4) Fairy Aura note=Not yet active text=Pick one of 3 wands among CONFUSE_WAND, PETRIFY_WAND, SLOW_WAND, SLUMBER_WAND",
	"  Tier3 active=false head=(6) Pixilate note=Not yet active text=Pick one of 3 wands among GUIDING_WAND, SURROUND_WAND, POUNCE_WAND, TWO_EDGED_WAND",
	"  Tier4 active=false head=(8) Moon Force note=Not yet active text=Pick one of 3 wands among WARP_WAND, SWITCHER_WAND, WHIRLWIND_WAND, TUNNEL_WAND. FAIRY Pokémon gain 5 LUCK.",
	"  HOLDERS igglybuff,pikachu highlighted=igglybuff,pikachu",
	"  OUTLINES 2 ok",
	"  INV controls=23 outside_popup=0 inside_view=true right_of_panel=true blocks=4 stacked=true labels=9 unfit=0",
	"POPUP FIELD tier=0 open=true x=330 w=520",
	"  ICON present res://assets/types/FIELD.png",
	"  TITLE Field",
	"  DESC When a FIELD Pokémon is KO'd, all the other FIELD Pokémon are healed and gain SPEED",
	"  Tier1 active=false head=(3) Bulk Up note=- text=Heal 30 HP and gain 15 SPEED",
	"  Tier2 active=false head=(6) Rage note=- text=Heal 40 HP and gain 20 SPEED",
	"  Tier3 active=false head=(9) Anger Point note=- text=Heal 50 HP and gain 25 SPEED",
	"  HOLDERS litten,mareep,squirtle highlighted=litten,mareep,squirtle",
	"  OUTLINES 3 ok",
	"  INV controls=12 outside_popup=0 inside_view=true right_of_panel=true blocks=3 stacked=true labels=4 unfit=0",
	"POPUP FIGHTING tier=0 open=true x=330 w=520",
	"  ICON present res://assets/types/FIGHTING.png",
	"  TITLE Fighting",
	"  DESC FIGHTING Pokémon block a flat amount of damage on every hit received. After 10 hits blocked, throw the melee target away, destroying their SHIELD.",
	"  Tier1 active=false head=(2) Guts note=Partly active text=Blocks 3 damage",
	"  Tier2 active=false head=(4) Sturdy note=Partly active text=Blocks 6 damage",
	"  Tier3 active=false head=(6) Defiant note=Partly active text=Blocks 9 damage",
	"  Tier4 active=false head=(8) Coaching note=Partly active text=Blocks 12 damage. Get a Training Bag. Each stage, FIGHTING Pokémon on the bench with a training bag or a pillar on their left will train and gain 4 ATK and 10% BASE max HP permanently.",
	"  HOLDERS machop,pawmi highlighted=machop,pawmi",
	"  OUTLINES 2 ok",
	"  INV controls=23 outside_popup=0 inside_view=true right_of_panel=true blocks=4 stacked=true labels=9 unfit=0",
	"POPUP FIRE tier=1 open=true x=330 w=520",
	"  ICON present res://assets/types/FIRE.png",
	"  TITLE Fire",
	"  DESC FIRE Pokémon have a chance to BURN their enemies ON_HIT, and gain ATK after every attack. They also have 50% BURN damage resistance.",
	"  Tier1 active=true head=(2) Flame Body note=- text=Attacks have 30% chance to inflict BURN for 3s",
	"  Tier2 active=false head=(4) Wildfire note=- text=+1 ATK ON_ATTACK",
	"  Tier3 active=false head=(6) Blaze note=- text=+2 ATK ON_ATTACK",
	"  Tier4 active=false head=(8) Desolate Land note=Partly active text=+3 ATK ON_ATTACK. After 10 seconds, the whole board is set on fire and BURN all Pokémon, allies and enemies, and your FIRE Pokémon gain 15 SPEED.",
	"  HOLDERS charmander,litten,magby highlighted=charmander,litten,magby",
	"  OUTLINES 3 ok",
	"  INV controls=17 outside_popup=0 inside_view=true right_of_panel=true blocks=4 stacked=true labels=6 unfit=0",
	"POPUP FLORA tier=1 open=true x=330 w=520",
	"  ICON present res://assets/types/FLORA.png",
	"  TITLE Flora",
	"  DESC When a FLORA Pokémon is KO'd, a Flower Pot blossoms and you collect RICH_MULCH. Higher STAR units give more mulch, which can be used to evolve your Flower Pots.",
	"  Tier1 active=true head=(3) Cottonweed note=Not yet active text=Get an Hoppip Flower Pot",
	"  Tier2 active=false head=(4) Flycatcher note=Not yet active text=Get a Bellsprout Flower Pot",
	"  Tier3 active=false head=(5) Fragrant note=Not yet active text=Get a Chikorita Flower Pot",
	"  Tier4 active=false head=(6) Flower Power note=Not yet active text=Get an Oddish Flower Pot. If all your pots are fully grown, get a Bellossom Flower Pot and receive AMAZE_MULCH instead.",
	"  HOLDERS bulbasaur highlighted=bulbasaur",
	"  OUTLINES 1 ok",
	"  INV controls=23 outside_popup=0 inside_view=true right_of_panel=true blocks=4 stacked=true labels=9 unfit=0",
	"POPUP FLYING tier=1 open=true x=330 w=520",
	"  ICON present res://assets/types/FLYING.png",
	"  TITLE Flying",
	"  DESC FLYING Pokémon FLY_AWAY and dodge damage that would have dropped them below a certain HP threshold, unless affected by PARALYSIS, FREEZE, LOCKED or SLEEP.",
	"  Tier1 active=true head=(2) Tailwind note=Not yet active text=FLY_AWAY once under 20% HP",
	"  Tier2 active=false head=(4) Feather Dance note=Not yet active text=Gain a 100% chance to dodge attack damage for 2s after FLY_AWAY",
	"  Tier3 active=false head=(6) Max Airstream note=Not yet active text=FLY_AWAY twice when under 50% HP and 20% HP",
	"  Tier4 active=false head=(8) Sky Dive note=Not yet active text=Now perform skydive attacks after the FLY_AWAY, dealing 200% PHYSICAL ATK on landing on their target",
	"  HOLDERS  highlighted=",
	"  OUTLINES 0 ok",
	"  INV controls=23 outside_popup=0 inside_view=true right_of_panel=true blocks=4 stacked=true labels=9 unfit=0",
	"POPUP FOSSIL tier=1 open=true x=330 w=520",
	"  ICON present res://assets/types/FOSSIL.png",
	"  TITLE Fossil",
	"  DESC At 30% HP, FOSSIL Pokemon awaken their primordial power, gaining SHIELD and ATK.",
	"  Tier1 active=true head=(2) Ancient Power note=Not yet active text=Gain 40% BASE max HP as SHIELD and +40% BASE ATK",
	"  Tier2 active=false head=(4) Elder Power note=Not yet active text=Gain 70% BASE max HP as SHIELD and +70% BASE ATK",
	"  Tier3 active=false head=(6) Forgotten Power note=Not yet active text=Gain 100% BASE max HP as SHIELD and +100% BASE ATK",
	"  HOLDERS  highlighted=",
	"  OUTLINES 0 ok",
	"  INV controls=18 outside_popup=0 inside_view=true right_of_panel=true blocks=3 stacked=true labels=7 unfit=0",
	"POPUP GHOST tier=0 open=true x=330 w=520",
	"  ICON present res://assets/types/GHOST.png",
	"  TITLE Ghost",
	"  DESC GHOST applies various curses on opposing Pokémon. GHOST Pokémon have 15% chance to dodge attacks and apply SILENCE ON_HIT when synergy active.",
	"  Tier1 active=false head=(2) Curse of Vulnerability note=Partly active text=The enemy with the highest DEF + SPE_DEF lose 5 of it and is FLINCH",
	"  Tier2 active=false head=(4) Curse of Weakness note=Partly active text=Also, the enemy with the highest ATK lose 20% of it and is PARALYSIS",
	"  Tier3 active=false head=(6) Curse of Torment note=Partly active text=Also, the enemy with the highest AP lose 30 of it and is FATIGUE",
	"  Tier4 active=false head=(8) Curse of Fate note=Partly active text=Also, the STRONGEST enemy is CURSE and will be KO after 8s",
	"  HOLDERS duskull highlighted=duskull",
	"  OUTLINES 1 ok",
	"  INV controls=23 outside_popup=0 inside_view=true right_of_panel=true blocks=4 stacked=true labels=9 unfit=0",
	"POPUP GOURMET tier=1 open=true x=330 w=520",
	"  ICON present res://assets/types/GOURMET.png",
	"  TITLE Gourmet",
	"  DESC GOURMET Pokémon can be equipped with a CHEF_HAT. Chefs will cook up their Signature Dish between fights and feed ADJACENT allies, giving them various buffs and effects.",
	"  Tier1 active=true head=(3) Appetizer note=Not yet active text=Gain 1 CHEF_HAT. Cook 1 Signature Dish after every round and feed the STRONGEST ADJACENT ally.",
	"  Tier2 active=false head=(4) Lunch Break note=Not yet active text=The Chef cook 2 dishes and feed the 2 STRONGEST ADJACENT allies after every round.",
	"  Tier3 active=false head=(5) Banquet note=Not yet active text=Have 2 CHEF_HAT in total.",
	"  HOLDERS  highlighted=",
	"  OUTLINES 0 ok",
	"  INV controls=18 outside_popup=0 inside_view=true right_of_panel=true blocks=3 stacked=true labels=7 unfit=0",
	"POPUP GRASS tier=0 open=true x=330 w=520",
	"  ICON present res://assets/types/GRASS.png",
	"  TITLE Grass",
	"  DESC GRASS Pokémon heal and produce berries over time. 40% of overheal is gained as max HP.",
	"  Tier1 active=false head=(3) Ingrain note=- text=Restore 5 HP every 2s. Get a berry tree.",
	"  Tier2 active=false head=(5) Growth note=- text=Restore 15 HP every 2s. Get another berry tree.",
	"  Tier3 active=false head=(7) Spore note=- text=Restore 25 HP every 2s. Get a third berry tree.",
	"  Tier4 active=false head=(9) Overgrow note=Partly active text=Your berry trees turn golden. When consuming a berry, gain 50 AP.",
	"  HOLDERS budew,bulbasaur,sewaddle highlighted=budew,bulbasaur,sewaddle",
	"  OUTLINES 3 ok",
	"  INV controls=17 outside_popup=0 inside_view=true right_of_panel=true blocks=4 stacked=true labels=6 unfit=0",
	"POPUP GROUND tier=1 open=true x=330 w=520",
	"  ICON present res://assets/types/GROUND.png",
	"  TITLE Ground",
	"  DESC GROUND Pokémon dig holes on board in between stages, and gain stats based on the depth of the hole they start in. They sometimes find buried items at max depth (5 stages).",
	"  Tier1 active=true head=(2) Tiller note=Partly active text=Gain from +1 to +5 DEF and SPE_DEF and +3 ATK at max depth",
	"  Tier2 active=false head=(4) Digger note=Partly active text=Gain from +2 to +10 DEF and SPE_DEF and +5 ATK at max depth",
	"  Tier3 active=false head=(6) Driller note=Partly active text=Gain from +3 to +15 DEF and SPE_DEF and +8 ATK at max depth",
	"  Tier4 active=false head=(8) Deep Miner note=Partly active text=Gain 5 extra DEF and SPE_DEF for each fully dug row and +8 ATK when your half of the board is fully dug",
	"  HOLDERS  highlighted=",
	"  OUTLINES 0 ok",
	"  INV controls=23 outside_popup=0 inside_view=true right_of_panel=true blocks=4 stacked=true labels=9 unfit=0",
	"POPUP HUMAN tier=0 open=true x=330 w=520",
	"  ICON present res://assets/types/HUMAN.png",
	"  TITLE Human",
	"  DESC HUMAN Pokémon heal for a percentage of the damage they deal with attacks and abilities, and can learn a new ability with TMs.",
	"  Tier1 active=false head=(2) Meditate note=- text=Heal for 25% HP of the damage. Get a random bronze TM.",
	"  Tier2 active=false head=(4) Focus Energy note=- text=Heal for 35% HP of the damage. Get a random silver TM.",
	"  Tier3 active=false head=(6) Calm Mind note=- text=Heal for 50% HP of the damage. Get a random gold TM.",
	"  HOLDERS machop,magby highlighted=machop,magby",
	"  OUTLINES 2 ok",
	"  INV controls=12 outside_popup=0 inside_view=true right_of_panel=true blocks=3 stacked=true labels=4 unfit=0",
	"POPUP ICE tier=1 open=true x=330 w=520",
	"  ICON present res://assets/types/ICE.png",
	"  TITLE Ice",
	"  DESC ICE Pokémon have 20% chance to FREEZE the enemy for 2s ON_HIT and give SPE_DEF to your whole team.",
	"  Tier1 active=true head=(2) Chilly note=Not yet active text=+4 SPE_DEF",
	"  Tier2 active=false head=(4) Frosty note=Not yet active text=+12 SPE_DEF",
	"  Tier3 active=false head=(6) Freezing note=Not yet active text=+25 SPE_DEF",
	"  Tier4 active=false head=(8) Sheer Cold note=Not yet active text=+50 SPE_DEF, frozen enemies take 30% additional damage",
	"  HOLDERS  highlighted=",
	"  OUTLINES 0 ok",
	"  INV controls=23 outside_popup=0 inside_view=true right_of_panel=true blocks=4 stacked=true labels=9 unfit=0",
	"POPUP LIGHT tier=0 open=true x=330 w=520",
	"  ICON present res://assets/types/LIGHT.png",
	"  TITLE Light",
	"  DESC LIGHT Pokémon reveal a spotlight on the battlefield. The Pokémon standing in the spotlight at the start of combat gains unique bonuses.",
	"  Tier1 active=false head=(2) Shining Ray note=Not yet active text=Increase AP by 20 and BASE ATK by 20%",
	"  Tier2 active=false head=(3) Light Pulse note=Not yet active text=Also give +8 PP per second",
	"  Tier3 active=false head=(4) Eternal Light note=Not yet active text=Also increase BASE DEF and SPE_DEF by 50% and give SAFEGUARD for 8s",
	"  Tier4 active=false head=(5) Max Illumination note=Not yet active text=Also give 100 SHIELD and RESURRECTION",
	"  HOLDERS mareep highlighted=mareep",
	"  OUTLINES 1 ok",
	"  INV controls=23 outside_popup=0 inside_view=true right_of_panel=true blocks=4 stacked=true labels=9 unfit=0",
	"POPUP MONSTER tier=1 open=true x=330 w=520",
	"  ICON present res://assets/types/MONSTER.png",
	"  TITLE Monster",
	"  DESC MONSTER Pokémon can FLINCH their opponents for 3s ON_ATTACK. Every time they get a KO, they gain stats, heal and grow in size.",
	"  Tier1 active=true head=(2) Pursuit note=Not yet active text=30% chance to FLINCH. When knocking out a target, gain 3 ATK, 10 AP and 20% of its max HP.",
	"  Tier2 active=false head=(4) Brutal Swing note=Not yet active text=When knocking out a target, gain 6 ATK, 20 AP and 40% of its max HP",
	"  Tier3 active=false head=(6) Power Trip note=Not yet active text=When knocking out a target, gain 10 ATK, 30 AP and 60% of its max HP",
	"  Tier4 active=false head=(8) Merciless note=Not yet active text=MONSTER always target the lowest health unit and can target allies with 10 HP or less. When knocking out the last enemy on the board, permanently gain 3 ATK, 10 AP and 10 max HP.",
	"  HOLDERS  highlighted=",
	"  OUTLINES 0 ok",
	"  INV controls=23 outside_popup=0 inside_view=true right_of_panel=true blocks=4 stacked=true labels=9 unfit=0",
	"POPUP NORMAL tier=0 open=true x=330 w=520",
	"  ICON present res://assets/types/NORMAL.png",
	"  TITLE Normal",
	"  DESC NORMAL Pokémon and their ADJACENT allies gain SHIELD when combat starts, and can craft various scarves.",
	"  Tier1 active=false head=(3) Stamina note=- text=Gain 15 SHIELD. Get a SILK_SCARF.",
	"  Tier2 active=false head=(5) Strength note=- text=Gain 20 SHIELD. Get a second SILK_SCARF.",
	"  Tier3 active=false head=(7) Endure note=- text=Gain 25 SHIELD. Get a third SILK_SCARF.",
	"  Tier4 active=false head=(9) Pure Power note=Partly active text=Gain 30 SHIELD. Get a fourth SILK_SCARF. All NORMAL SILK_SCARF-made item holders gain 30% BASE ATK and 30 AP.",
	"  HOLDERS igglybuff highlighted=igglybuff",
	"  OUTLINES 1 ok",
	"  INV controls=17 outside_popup=0 inside_view=true right_of_panel=true blocks=4 stacked=true labels=6 unfit=0",
	"POPUP POISON tier=0 open=true x=330 w=520",
	"  ICON present res://assets/types/POISON.png",
	"  TITLE Poison",
	"  DESC POISON Pokémon have a chance to POISONED their target for 4s ON_HIT. Poison inflicts TRUE over time",
	"  Tier1 active=false head=(3) Poisonous note=- text=30% chance to POISONED",
	"  Tier2 active=false head=(5) Venomous note=- text=60% chance to POISONED. Max stacks of POISONED +1",
	"  Tier3 active=false head=(7) Toxic note=- text=100% chance to POISONED. Max stacks of POISONED +2",
	"  HOLDERS budew,bulbasaur highlighted=budew,bulbasaur",
	"  OUTLINES 2 ok",
	"  INV controls=12 outside_popup=0 inside_view=true right_of_panel=true blocks=3 stacked=true labels=4 unfit=0",
	"POPUP PSYCHIC tier=1 open=true x=330 w=520",
	"  ICON present res://assets/types/PSYCHIC.png",
	"  TITLE Psychic",
	"  DESC PSYCHIC Pokémon gain additional AP and attract Unowns.",
	"  Tier1 active=true head=(3) Precognition note=- text=+50 AP. A Unown appears every 5 shops.",
	"  Tier2 active=false head=(5) Aura note=- text=+100 AP. A Unown appears every 3 shops.",
	"  Tier3 active=false head=(7) Transcendence note=- text=+150 AP. Get a Unown shop and a free shop reroll after every fight and every 10 shop rerolls.",
	"  HOLDERS  highlighted=",
	"  OUTLINES 0 ok",
	"  INV controls=12 outside_popup=0 inside_view=true right_of_panel=true blocks=3 stacked=true labels=4 unfit=0",
	"POPUP ROCK tier=1 open=true x=330 w=520",
	"  ICON present res://assets/types/ROCK.png",
	"  TITLE Rock",
	"  DESC ROCK Pokémon gain DEF, better resist to critical attacks, and can adapt to weather.",
	"  Tier1 active=true head=(2) Battle Armor note=- text=Gain 10 DEF, receive -30% critical damage from attacks. Collect 1 weather rock when the weather changes.",
	"  Tier2 active=false head=(4) Mountain Resistance note=- text=Gain 25 DEF, receive -50% critical damage from attacks. Collect up to 2 weather rocks.",
	"  Tier3 active=false head=(6) Diamond Storm note=- text=Gain 50 DEF, receive -70% critical damage from attacks. Collect up to 3 weather rocks.",
	"  HOLDERS  highlighted=",
	"  OUTLINES 0 ok",
	"  INV controls=12 outside_popup=0 inside_view=true right_of_panel=true blocks=3 stacked=true labels=4 unfit=0",
	"POPUP SOUND tier=1 open=true x=330 w=520",
	"  ICON present res://assets/types/SOUND.png",
	"  TITLE Sound",
	"  DESC SOUND Pokémon emit a cry when they use their abilities, waking up sleeping allies and giving them bonus stats.",
	"  Tier1 active=true head=(2) Largo note=Not yet active text=With each cry, ally team gains +2 ATK",
	"  Tier2 active=false head=(4) Allegro note=Not yet active text=With each cry, ally team gains +1 ATK and +5 SPEED",
	"  Tier3 active=false head=(6) Presto note=Not yet active text=With each cry, ally team gains +1 ATK, +5 SPEED and 3 PP",
	"  HOLDERS  highlighted=",
	"  OUTLINES 0 ok",
	"  INV controls=18 outside_popup=0 inside_view=true right_of_panel=true blocks=3 stacked=true labels=7 unfit=0",
	"POPUP STEEL tier=1 open=true x=330 w=520",
	"  ICON present res://assets/types/STEEL.png",
	"  TITLE Steel",
	"  DESC STEEL Pokémon deal a percentage of their damage as TRUE and give 3 DEF to your whole team when activated.",
	"  Tier1 active=true head=(2) Steel Surge note=Not yet active text=Deal 33% of ATK as TRUE",
	"  Tier2 active=false head=(4) Steel Spike note=Not yet active text=Deal 66% of ATK as TRUE",
	"  Tier3 active=false head=(6) Corkscrew Crash note=Not yet active text=Deal 100% of ATK as TRUE",
	"  Tier4 active=false head=(8) Max Meltdown note=Not yet active text=Deal 125% of ATK as TRUE",
	"  HOLDERS  highlighted=",
	"  OUTLINES 0 ok",
	"  INV controls=23 outside_popup=0 inside_view=true right_of_panel=true blocks=4 stacked=true labels=9 unfit=0",
	"POPUP STELLAR tier=1 open=true x=330 w=520",
	"  ICON present res://assets/types/STELLAR.png",
	"  TITLE Stellar",
	"  DESC STELLAR Pokémon are considered to have all types and benefit from the effects of all active synergies",
	"  Tier1 active=true head=(1) Terastal note=Not yet active text=+1 to all active synergies levels",
	"  Tier2 active=false head=(2) Tera Raid note=Not yet active text=+2 to all active synergies levels",
	"  Tier3 active=false head=(3) Terastal Festival note=Not yet active text=Activates all synergies to their full potential.",
	"  HOLDERS  highlighted=",
	"  OUTLINES 0 ok",
	"  INV controls=18 outside_popup=0 inside_view=true right_of_panel=true blocks=3 stacked=true labels=7 unfit=0",
	"POPUP WATER tier=1 open=true x=330 w=520",
	"  ICON present res://assets/types/WATER.png",
	"  TITLE Water",
	"  DESC WATER Pokémon generate more PP and can be fished with a rod.",
	"  Tier1 active=true head=(3) Rain Dance note=- text=+4 PP per second. Get an Old Rod.",
	"  Tier2 active=false head=(6) Drizzle note=- text=+8 PP per second. Get a Good Rod.",
	"  Tier3 active=false head=(9) Primordial Sea note=- text=+12 PP per second. Get a Super Rod.",
	"  HOLDERS squirtle highlighted=squirtle",
	"  OUTLINES 1 ok",
	"  INV controls=12 outside_popup=0 inside_view=true right_of_panel=true blocks=3 stacked=true labels=4 unfit=0",
	"POPUP WILD tier=1 open=true x=330 w=520",
	"  ICON present res://assets/types/WILD.png",
	"  TITLE Wild",
	"  DESC WILD Pokémon are only found during PvE encounters stages when synergy is not active (6% base chance). Their attacks have 25% chance to inflict WOUND for 3s.",
	"  Tier1 active=true head=(2) Quick Feet note=Not yet active text=WILD Pokémon get +20 SPEED, and can now be found in shops at every stage (6% base chance + 0.5% for each WILD STAR on board).",
	"  Tier2 active=false head=(4) Run Away note=Not yet active text=+40 SPEED.",
	"  Tier3 active=false head=(6) Hustle note=Not yet active text=+40 SPEED and +40% BASE ATK",
	"  Tier4 active=false head=(9) Berserk note=Not yet active text=Once below 30% HP, gain 30 SHIELD and double these ATK and SPEED buffs for 3s.",
	"  HOLDERS  highlighted=",
	"  OUTLINES 0 ok",
	"  INV controls=23 outside_popup=0 inside_view=true right_of_panel=true blocks=4 stacked=true labels=9 unfit=0",
	"HIDE open=false shown= highlighted=0",
	"POLL t0 open=false pending=ELECTRIC",
	"POLL t0.05 open=false",
	"POLL t0.11 open=true shown=ELECTRIC tier=1 highlighted=elekid,mareep,pawmi,pikachu",
	"POLL bug_t0 open=false",
	"POLL bug_t0.1 open=true shown=BUG tier=1 highlighted=caterpie,sewaddle",
	"POLL leave open=false shown= highlighted=0",
	"SCROLL 107,221 202x620 clipped_rows=8 clipped_hits=0 row_at_away=false",
	"ITEMS effects_on=true caterpie_items=thunder_stone ELECTRIC=caterpie,pikachu BUG=caterpie AMORPHOUS=caterpie highlighted=caterpie,pikachu",
	"REFERENCE fails=0",
]

func check(condition: bool, message: String) -> void:
	if condition:
		passed += 1
	else:
		failed += 1
		print("FAIL ", message)
		push_error(message)

func _gold(actual: String) -> void:
	var expected: String = GOLDENS[golden_index] if golden_index < GOLDENS.size() else "<no golden>"
	check(actual == expected, "golden %d: expected %s; got %s" % [golden_index + 1, expected, actual])
	golden_index += 1

func _pins() -> void:
	check(PINS.size() == 280 and FOLDER_PINS.size() == 145, "425 immutable entries")
	for path in PINS:
		check(FileAccess.get_sha256("res://" + str(path)) == str(PINS[path]), "SHA-256 " + str(path))
	for path in FOLDER_PINS:
		var folder: String = "res://" + str(path)
		var names: Array[String] = []
		for file in DirAccess.get_files_at(folder):
			if file.ends_with(".png"):
				names.append(file)
		names.sort()
		var content: String = ""
		for file in names:
			content += "%s %s\n" % [file, FileAccess.get_sha256(folder + "/" + file)]
		var expected: Array = FOLDER_PINS[path]
		check(names.size() == int(expected[0]), "PNG count " + str(path))
		check(content.sha256_text() == str(expected[1]), "folder SHA-256 " + str(path))

func _finish() -> void:
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)

func ri(v: float) -> int:
	return int(roundf(v))

func rect_s(r: Rect2) -> String:
	return "%d,%d %dx%d" % [ri(r.position.x), ri(r.position.y), ri(r.size.x), ri(r.size.y)]

func settle(n := 6) -> void:
	for i in range(n):
		await process_frame

func _initialize() -> void:
	call_deferred("_run")

func _new_main(mode: int, items: bool = false) -> Node:
	var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.synergy_tooltip_mode = mode
	main.roster_mode = RosterData.MODE_ON
	if items:
		main.item_effects_mode = ItemEffectsData.MODE_ON
	root.add_child(main)
	main.set_process(false)
	if main.synergy_tooltip != null:
		main.synergy_tooltip.set_process(false)
	await settle()
	if main.area != null:
		main.area.pick_offer(0)
		await settle(20)
		for i in range(6):
			main.area.pick_starter(0)
			await settle(10)
	main.board.model.level = 8
	return main

func _add(main: Node, id: String, x: int, y: int) -> void:
	check(main.board.model.get_unit_at(x, y) == null, "free cell " + id)
	var ok: bool = main.board.model.add_unit(UnitData.new(id, id.capitalize(), "Common", 1, x, y))
	check(ok, "add_unit " + id)

func _label_text(n: Node) -> String:
	return (n as Label).text if n is Label else "<none>"

# Geometry is reported only through layout invariants (INV lines), because headless font line
# heights differ between Godot 4.3 and 4.7 (and between headless and windowed runs).
func _dump_popup(tip) -> Array[String]:
	var out: Array[String] = []
	var popup: Control = tip.popup
	var pr: Rect2 = popup.get_global_rect()
	out.append("POPUP %s tier=%d open=%s x=%d w=%d" % [tip.shown_type, tip.active_tier, str(tip.is_open()), ri(pr.position.x), ri(pr.size.x)])
	var icon: Node = popup.get_node_or_null("Icon")
	var tex_ok: bool = icon is TextureRect and (icon as TextureRect).texture != null
	var tex_path := ""
	if tex_ok:
		tex_path = (icon as TextureRect).texture.resource_path
	out.append("  ICON %s %s" % ["present" if tex_ok else "missing", tex_path])
	out.append("  TITLE %s" % _label_text(popup.get_node_or_null("Title")))
	out.append("  DESC %s" % _label_text(popup.get_node_or_null("Description")))
	for i in range(tip.tier_blocks.size()):
		var b: Control = tip.tier_blocks[i]
		var note: Node = b.get_node_or_null("Note")
		var note_s := "-"
		if note != null:
			note_s = _label_text(note.get_node_or_null("NoteText"))
		out.append("  %s active=%s head=%s note=%s text=%s" % [b.name, str(bool(b.get_meta("active", false))),
			_label_text(b.get_node_or_null("Heading")), note_s, _label_text(b.get_node_or_null("Text"))])
	return out

func _descendants(n: Node, out: Array) -> void:
	for c in n.get_children():
		if c is Control:
			out.append(c)
		_descendants(c, out)

# Layout invariants for the open popup: every descendant Control inside the popup, the popup inside
# 1920x1080, tier blocks stacked top to bottom without overlap, single-line labels fitting their width,
# and the note chip inside its block and not overlapping the heading text.
func _invariants(tip) -> String:
	var popup: Control = tip.popup
	var pr: Rect2 = popup.get_global_rect()
	var kids: Array = []
	_descendants(popup, kids)
	var outside := 0
	var unfit := 0
	var labels := 0
	for k in kids:
		var c: Control = k
		if not pr.grow(0.5).encloses(c.get_global_rect()):
			outside += 1
		if c is Label and not bool(c.get_meta("wrap", false)):
			labels += 1
			var l: Label = c
			var w: float = l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x
			if w > l.size.x + 0.5:
				unfit += 1
	var stacked := true
	var prev_bottom := pr.position.y
	for b in tip.tier_blocks:
		var br: Rect2 = (b as Control).get_global_rect()
		if br.position.y < prev_bottom - 0.5:
			stacked = false
		prev_bottom = br.end.y
		var note: Control = (b as Control).get_node_or_null("Note")
		var head: Control = (b as Control).get_node_or_null("Heading")
		if note != null and head != null:
			var hl: Label = head
			var hw: float = hl.get_theme_font("font").get_string_size(hl.text, HORIZONTAL_ALIGNMENT_LEFT, -1, hl.get_theme_font_size("font_size")).x
			if hl.get_global_rect().position.x + hw > note.get_global_rect().position.x - 2.0:
				stacked = false
	var inside: bool = Rect2(0, 0, 1920, 1080).encloses(pr)
	var right_of_panel: bool = pr.position.x >= HudLayout.SYNERGIES.end.x
	return "  INV controls=%d outside_popup=%d inside_view=%s right_of_panel=%s blocks=%d stacked=%s labels=%d unfit=%d" % [kids.size(), outside, str(inside), str(right_of_panel), tip.tier_blocks.size(), str(stacked), labels, unfit]

# Every outline is the holder's UnitView rect grown by 3 px (81x81 for a 75x75 unit).
func _outlines_ok(tip) -> bool:
	for id in tip.highlighted_ids:
		var node: Control = main_board_node(str(id))
		var r: Rect2 = tip.highlight_rect(str(id))
		if node == null:
			if r.size.x > 0:
				return false
			continue
		var n: Rect2 = node.get_global_rect().grow(3.0)
		if ri(r.position.x) != ri(n.position.x) or ri(r.position.y) != ri(n.position.y) or ri(r.size.x) != ri(n.size.x) or ri(r.size.y) != ri(n.size.y):
			return false
	return true

var cur_main: Node = null

func main_board_node(id: String) -> Control:
	var n = cur_main.board.unit_nodes.get(id)
	return n if n != null and is_instance_valid(n) and n.visible else null

func _holders_s(ids: Array) -> String:
	var a: Array[String] = []
	for id in ids:
		a.append(str(id))
	a.sort()
	return ",".join(a)

func _run() -> void:
	root.size = Vector2i(1920, 1080)
	_pins()
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/synergy_text.json"))
	check(parsed is Dictionary, "valid text JSON")
	if not parsed is Dictionary:
		_finish()
		return
	var cfg: Dictionary = parsed
	_data_checks(cfg)
	var types: Dictionary = cfg["types"]
	var names: Array = types.keys()
	names.sort()
	var tiers_total := 0
	var st := {"C": 0, "D": 0, "M": 0}
	for t in names:
		var info: Dictionary = types[t]
		var parts: Array[String] = []
		for tier in info["tiers"]:
			tiers_total += 1
			st[str(tier["status"])] = int(st.get(str(tier["status"]), 0)) + 1
			parts.append("%d:%s:%s" % [int(tier["threshold"]), str(tier["key"]), str(tier["status"])])
		_gold("TEXT %s name=%s defined=%s icon=%s tiers=%s" % [t, str(info["name"]), str(bool(info["defined"])), str(info["icon"]), " ".join(parts)])
	_gold("TEXT_TOTAL types=%d tiers=%d C=%d D=%d M=%d notes=%s|%s|%s" % [names.size(), tiers_total, st["C"], st["D"], st["M"],
		str(cfg["status_notes"]["C"]), str(cfg["status_notes"]["D"]), str(cfg["status_notes"]["M"])])
	for t in ["ELECTRIC", "GRASS", "DARK", "STEEL", "GOURMET", "BABY", "FIGHTING"]:
		var info: Dictionary = types[t]
		_gold("DESC %s %s" % [t, str(info["description"])])
		for tier in info["tiers"]:
			_gold("  TIERTEXT %s %s" % [str(tier["key"]), str(tier["text"])])

	# gate: headless AUTO is off
	var off: Node = await _new_main(-1)
	_gold("GATE auto_headless mode=%d on=%s node=%s" % [int(off.synergy_tooltip_mode), str(bool(off.synergy_tooltip_on)), str(off.get_node_or_null("SynergyTooltip") != null)])
	check(not off.synergy_tooltip_on and off.get_node_or_null("SynergyTooltip") == null, "AUTO disabled in headless script")
	off.queue_free()
	await settle()
	var forced_off: Node = await _new_main(0)
	_gold("GATE off mode=%d on=%s node=%s" % [int(forced_off.synergy_tooltip_mode), str(bool(forced_off.synergy_tooltip_on)), str(forced_off.get_node_or_null("SynergyTooltip") != null)])
	check(not forced_off.synergy_tooltip_on and forced_off.get_node_or_null("SynergyTooltip") == null, "explicit OFF")
	forced_off.queue_free()
	await settle()

	var main: Node = await _new_main(1)
	_gold("GATE on mode=%d on=%s node=%s parent_is_main=%s" % [int(main.synergy_tooltip_mode), str(bool(main.synergy_tooltip_on)),
		str(main.get_node_or_null("SynergyTooltip") != null), str(main.get_node_or_null("SynergyTooltip") != null and main.get_node("SynergyTooltip").get_parent() == main)])
	var tip: SynergyTooltip = main.synergy_tooltip
	cur_main = main
	check(tip != null, "tooltip created")
	if tip == null:
		_finish()
		return
	check(tip.text_config == cfg, "tooltip loaded the pinned data")
	_check_root(tip)
	check(not tip.is_open() and tip.shown_type.is_empty() and tip.highlighted_ids.is_empty(), "initially closed")
	check(tip.pending_type.is_empty(), "initially no pending row")
	var bm: BoardModel = main.board.model
	var spots := [Vector2i(1, 1), Vector2i(3, 1), Vector2i(5, 2), Vector2i(2, 3), Vector2i(4, 3), Vector2i(6, 1), Vector2i(0, 2), Vector2i(7, 3), Vector2i(0, 1), Vector2i(7, 1)]
	var ids := ["mareep", "elekid", "pawmi", "caterpie", "sewaddle", "budew", "igglybuff", "duskull", "litten", "magby"]
	for i in range(ids.size()):
		_add(main, ids[i], spots[i].x, spots[i].y)
	main.board.refresh()
	main._refresh_hud()
	await settle()
	var rows: Array[String] = []
	for r in main.hud.synergy_panel.rows:
		rows.append("%s:%d/%d" % [str(r.get_meta("type")), int(r.get_meta("count")), int(r.get_meta("tier"))])
	_gold("ROWS " + " ".join(rows))
	var units: Array[String] = []
	var uk: Array = bm.units.keys()
	uk.sort()
	for id in uk:
		var u: UnitData = bm.units[id]
		units.append("%s(%d,%d)" % [str(id), u.position_x if "position_x" in u else -1, u.position_y])
	_gold("UNITS " + " ".join(units))

	_check_rows(tip)
	for t in names:
		var trow: Control = tip.row_for_type(str(t))
		var anchor: Control = trow if trow != null else main.hud.synergy_panel.rows[0]
		tip.show_type(str(t), anchor)
		await settle(3)
		_check_popup(tip, cfg, str(t), anchor)
		for line in _dump_popup(tip):
			_gold(line)
		_gold("  HOLDERS %s highlighted=%s" % [_holders_s(tip.holders(str(t))), _holders_s(tip.highlighted_ids)])
		var hl: Array[String] = []
		for id in tip.highlighted_ids:
			var r: Rect2 = tip.highlight_rect(str(id))
			if r.size.x > 0:
				hl.append(str(id))
		hl.sort()
		_gold("  OUTLINES %d %s" % [hl.size(), "ok" if _outlines_ok(tip) else "bad"])
		_gold(_invariants(tip))
	tip.hide_tooltip()
	_gold("HIDE open=%s shown=%s highlighted=%d" % [str(tip.is_open()), tip.shown_type, tip.highlighted_ids.size()])

	# hover polling: delay 0.1 s, leave closes
	var erow: Control = tip.row_for_type("ELECTRIC")
	var c := erow.get_global_rect().get_center()
	var away := Vector2(1500, 1000)
	tip.poll(c, 0.0)
	_gold("POLL t0 open=%s pending=%s" % [str(tip.is_open()), tip.pending_type])
	tip.poll(c, 0.05)
	_gold("POLL t0.05 open=%s" % str(tip.is_open()))
	tip.poll(c, 0.06)
	_gold("POLL t0.11 open=%s shown=%s tier=%d highlighted=%s" % [str(tip.is_open()), tip.shown_type, tip.active_tier, _holders_s(tip.highlighted_ids)])
	var brow: Control = tip.row_for_type("BUG")
	tip.poll(brow.get_global_rect().get_center(), 0.0)
	_gold("POLL bug_t0 open=%s" % str(tip.is_open()))
	tip.poll(brow.get_global_rect().get_center(), 0.1)
	_gold("POLL bug_t0.1 open=%s shown=%s tier=%d highlighted=%s" % [str(tip.is_open()), tip.shown_type, tip.active_tier, _holders_s(tip.highlighted_ids)])
	tip.poll(away, 0.0)
	_gold("POLL leave open=%s shown=%s highlighted=%d" % [str(tip.is_open()), tip.shown_type, tip.highlighted_ids.size()])
	# outside the scroll area but inside a row rect? scroll clip
	var sc: Rect2 = main.hud.synergy_panel.scroll.get_global_rect()
	# a row scrolled out of view (below the scroll rect) is not hoverable
	var clipped := 0
	var clipped_hit := 0
	for r in main.hud.synergy_panel.rows:
		var rc: Rect2 = r.get_global_rect()
		if rc.position.y >= sc.end.y:
			clipped += 1
			if tip.row_at(Vector2(rc.get_center().x, rc.position.y + 4.0)) != null:
				clipped_hit += 1
	_gold("SCROLL %s clipped_rows=%d clipped_hits=%d row_at_away=%s" % [rect_s(sc), clipped, clipped_hit, str(tip.row_at(away) != null)])
	await _check_row_rebuild(main, tip)
	main.queue_free()
	await settle()

	# item grants: a held stone adds its type to the holder (item effects on)
	var im: Node = await _new_main(1, true)
	cur_main = im
	var itip: SynergyTooltip = im.synergy_tooltip
	check(itip != null, "item scenario tooltip created")
	if itip != null:
		itip.set_process(false)
	var ibm: BoardModel = im.board.model
	check(ibm.add_unit(UnitData.new("caterpie", "Caterpie", "Common", 1, 0, 3)), "item add caterpie")
	var mu: UnitData = ibm.units.get("caterpie")
	if mu != null:
		mu.items.assign(["thunder_stone"])
	im.board.refresh()
	im._refresh_hud()
	await settle()
	if itip != null:
		var er: Control = itip.row_for_type("ELECTRIC")
		var anchor: Control = er if er != null else im.hud.synergy_panel.rows[0]
		itip.show_type("ELECTRIC", anchor)
		await settle(3)
		_check_popup(itip, cfg, "ELECTRIC", anchor)
		_gold("ITEMS effects_on=%s caterpie_items=%s ELECTRIC=%s BUG=%s AMORPHOUS=%s highlighted=%s" % [str(bool(im.item_effects_on)), ",".join(mu.items) if mu != null else "-",
			_holders_s(itip.holders("ELECTRIC")), _holders_s(itip.holders("BUG")), _holders_s(itip.holders("AMORPHOUS")), _holders_s(itip.highlighted_ids)])
		itip.hide_tooltip()
	im.queue_free()
	await settle()
	# Appendix A includes 414 scenario lines and the reference's final summary line.
	_gold("REFERENCE fails=%d" % failed)
	check(golden_index == GOLDENS.size() and GOLDENS.size() == 415, "all 415 reference lines compared")
	_finish()

func _data_checks(cfg: Dictionary) -> void:
	check(int(cfg.get("version", 0)) == 1, "text format version")
	var types: Dictionary = cfg.get("types", {})
	var notes: Dictionary = cfg.get("status_notes", {})
	check(types.size() == 32, "32 types")
	check(str(notes.get("C", "-")) == "", "C no note")
	check(str(notes.get("D", "")) == "Partly active", "D note")
	check(str(notes.get("M", "")) == "Not yet active", "M note")
	check(SynergyTooltip.type_text(cfg, "UNKNOWN_TYPE").is_empty(), "unknown type has empty data")
	var total: int = 0
	var counts: Dictionary = {"C": 0, "D": 0, "M": 0}
	for type in types:
		var info: Dictionary = types[type]
		var icon: String = str(info.get("icon", ""))
		var description: String = str(info.get("description", ""))
		check(SynergyTooltip.type_text(cfg, str(type)) == info, "type lookup " + str(type))
		check(icon == "res://assets/types/%s.png" % str(type), "canonical icon " + str(type))
		check(ResourceLoader.exists(icon) and UnitView._get_cached_texture(icon) != null, "type icon exists " + str(type))
		check(not description.contains("{{") and not description.contains("additionalInfo"), "description tokens resolved " + str(type))
		check(not str(info.get("name", "")).is_empty(), "type name " + str(type))
		for tier in info.get("tiers", []):
			total += 1
			var status: String = str(tier.get("status", ""))
			var key: String = str(tier.get("key", ""))
			var value: String = str(tier.get("text", ""))
			var threshold: int = int(tier.get("threshold", 0))
			check(counts.has(status), "tier status " + key)
			counts[status] = int(counts.get(status, 0)) + 1
			check(bool(tier.get("simulated", false)) == (status != "M"), "tier simulated flag " + key)
			check(not value.contains("{{") and not value.contains("additionalInfo"), "tier text tokens resolved " + key)
			check(SynergyTooltip.tier_heading(tier) == "(%d) %s" % [threshold, str(tier.get("name", ""))], "tier heading " + key)
			check(SynergyTooltip.note_for(cfg, tier) == str(notes.get(status, "")), "tier note " + key)
	check(total == 112, "112 tiers")
	check(int(counts.C) == 33 and int(counts.D) == 20 and int(counts.M) == 59, "status totals")
	for status in ["C", "D", "M"]:
		check(SynergyTooltip.note_for(cfg, {"status": status}) == str(notes[status]), "static note " + status)

func _check_root(tip: SynergyTooltip) -> void:
	check(tip.name == "SynergyTooltip", "tooltip node name")
	check(tip.z_index == 180, "tooltip z-index")
	check(tip.mouse_filter == Control.MOUSE_FILTER_IGNORE, "tooltip mouse transparent")
	check(tip.get_global_rect().is_equal_approx(Rect2(0, 0, 1920, 1080)), "tooltip covers viewport")
	check(tip.popup.name == "SynergyTooltipPopup", "popup child name")
	check(tip.popup.get_parent() == tip, "popup child")
	check(tip.popup.mouse_filter == Control.MOUSE_FILTER_IGNORE, "popup mouse transparent")
	check(tip.highlight.name == "SynergyHighlight", "highlight child name")
	check(tip.highlight.get_parent() == tip, "highlight child")
	check(tip.highlight.mouse_filter == Control.MOUSE_FILTER_IGNORE, "highlight mouse transparent")
	check(tip.highlight.get_global_rect().is_equal_approx(Rect2(0, 0, 1920, 1080)), "highlight covers viewport")

func _check_rows(tip: SynergyTooltip) -> void:
	var p: SynergyPanel = tip.panel()
	var clip: Rect2 = p.scroll.get_global_rect()
	var tested: int = 0
	for row in p.rows:
		var type: String = str(row.get_meta("type"))
		check(tip.row_for_type(type) == row, "row lookup " + type)
		check(tip.tier_of_type(type) == int(row.get_meta("tier")), "tier lookup " + type)
		var rect: Rect2 = row.get_global_rect()
		if clip.encloses(rect):
			tested += 1
			check(tip.row_at(rect.get_center()) == row, "visible row hit " + type)
	check(tested > 0, "visible rows exercised")
	check(tip.row_for_type("UNKNOWN_TYPE") == null and tip.tier_of_type("UNKNOWN_TYPE") == 0, "missing row")
	check(tip.row_at(Vector2(1500, 1000)) == null, "away is not a row")

func _check_popup(tip: SynergyTooltip, cfg: Dictionary, type: String, anchor: Control) -> void:
	var info: Dictionary = SynergyTooltip.type_text(cfg, type)
	var tiers: Array = info.get("tiers", [])
	var pop: Panel = tip.popup
	var pr: Rect2 = pop.get_global_rect()
	check(tip.is_open() and tip.shown_type == type, type + " popup open")
	check(_label_text(pop.get_node_or_null("Title")) == str(info.name), type + " title")
	check(_label_text(pop.get_node_or_null("Description")) == str(info.description), type + " description")
	var icon: TextureRect = pop.get_node_or_null("Icon") as TextureRect
	check(icon != null and icon.texture != null, type + " icon texture")
	if icon != null and icon.texture != null:
		check(icon.texture.resource_path == str(info.icon), type + " icon path")
		check(icon.size.is_equal_approx(Vector2(48, 48)), type + " 48px icon")
	check(tip.tier_blocks.size() == tiers.size(), type + " one block per tier")
	var active_count: int = 0
	for i in range(mini(tip.tier_blocks.size(), tiers.size())):
		var block: Panel = tip.tier_blocks[i]
		var tier: Dictionary = tiers[i]
		var is_active: bool = bool(block.get_meta("active", false))
		check(block.name == "Tier%d" % (i + 1), type + " named tier")
		check(int(block.get_meta("tier_index", 0)) == i + 1, type + " tier index")
		check(is_active == (tip.active_tier == i + 1), type + " tier active flag")
		if is_active:
			active_count += 1
		var style: StyleBoxFlat = block.get_theme_stylebox("panel") as StyleBoxFlat
		check(style != null, type + " tier style")
		if style != null:
			if is_active:
				check(style.border_width_left > 0 and style.border_color.is_equal_approx(HudStyle.GOLD) and style.bg_color.a > 0.0, type + " active gold border and fill")
			else:
				check(is_zero_approx(style.bg_color.a), type + " inactive transparent fill")
		check(_label_text(block.get_node_or_null("Heading")) == SynergyTooltip.tier_heading(tier), type + " tier heading")
		check(_label_text(block.get_node_or_null("Text")) == str(tier.text), type + " tier text")
		var note: Control = block.get_node_or_null("Note") as Control
		var expected_note: String = SynergyTooltip.note_for(cfg, tier)
		check((note != null) == (not expected_note.is_empty()), type + " note presence")
		if note != null:
			check(_label_text(note.get_node_or_null("NoteText")) == expected_note, type + " note text")
			check(block.get_global_rect().grow(0.5).encloses(note.get_global_rect()), type + " note inside tier")
			var heading: Label = block.get_node_or_null("Heading") as Label
			if heading != null:
				var width: float = heading.get_theme_font("font").get_string_size(heading.text, HORIZONTAL_ALIGNMENT_LEFT, -1, heading.get_theme_font_size("font_size")).x
				check(heading.get_global_rect().position.x + width <= note.get_global_rect().position.x - 2.0, type + " note clear of heading")
	check(active_count == (1 if tip.active_tier >= 1 else 0), type + " exactly one current tier or none")
	if is_instance_valid(anchor):
		check(tip.active_tier == int(anchor.get_meta("tier", 0)), type + " row tier")
		var y: float = clampf(anchor.get_global_rect().position.y, 8.0, 1080.0 - pr.size.y - 8.0)
		check(is_equal_approx(pr.position.y, y), type + " row-aligned/clamped")
	check(Rect2(0, 0, 1920, 1080).encloses(pr), type + " popup inside viewport")
	check(pr.position.x >= HudLayout.SYNERGIES.end.x and is_equal_approx(pr.position.x, 330.0), type + " right of panel")
	check(pr.position.y >= 7.5 and pr.end.y <= 1072.5, type + " vertical viewport margin")
	var descendants: Array = []
	_descendants(pop, descendants)
	for child in descendants:
		var control: Control = child
		var context: String = type + " " + str(pop.get_path_to(control))
		check(pr.grow(0.5).encloses(control.get_global_rect()), context + " contained")
		check(control.mouse_filter == Control.MOUSE_FILTER_IGNORE, context + " mouse transparent")
		if control is Label:
			var label: Label = control
			var face: Font = label.get_theme_font("font")
			var font_size: int = label.get_theme_font_size("font_size")
			if label.autowrap_mode == TextServer.AUTOWRAP_OFF:
				var width: float = face.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
				check(width <= label.size.x + 0.5, context + " single line fits")
			else:
				var wanted: float = ceilf(face.get_multiline_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, label.size.x, font_size).y)
				var line_height: float = face.get_height(font_size)
				check(label.size.y + 0.5 >= wanted, context + " wrapped text fits")
				check(label.size.y <= wanted + line_height + 0.5, context + " wrapped height not oversized")
	for i in range(tip.tier_blocks.size()):
		for j in range(i + 1, tip.tier_blocks.size()):
			var a: Rect2 = tip.tier_blocks[i].get_global_rect()
			var b: Rect2 = tip.tier_blocks[j].get_global_rect()
			check(not a.intersects(b), type + " tier blocks separated")
	check(_holders_s(tip.highlighted_ids) == _holders_s(tip.holders(type)), type + " all holders highlighted")
	for id in tip.holders(type):
		var unit: Control = main_board_node(id)
		check(unit != null, type + " holder view " + id)
		if unit != null:
			check(tip.highlight_rect(id).is_equal_approx(unit.get_global_rect().grow(3.0)), type + " outline rect " + id)

# Exercise the real HUD's row replacement, including replacement during the delay.
# Use the live panel after the reference POLL/SCROLL goldens so no reference values change.
func _check_row_rebuild(main: Node, tip: SynergyTooltip) -> void:
	var p: SynergyPanel = main.hud.synergy_panel
	var counts: Dictionary = {}
	for row in p.rows:
		counts[str(row.get_meta("type"))] = int(row.get_meta("count"))
	var baseline: Dictionary = counts.duplicate()
	var config: Dictionary = main.synergy_config
	tip.hide_tooltip()
	var electric: Control = tip.row_for_type("ELECTRIC")
	check(electric != null, "rebuild test electric row")
	if electric == null:
		return
	var first_id: int = electric.get_instance_id()
	var center: Vector2 = electric.get_global_rect().get_center()
	tip.poll(center, 0.05)
	check(not tip.is_open() and tip.pending_type == "ELECTRIC", "rebuild pending hover")
	counts["NORMAL"] = int(counts.get("NORMAL", 0)) + 1
	p.update_counts(counts, config)
	await settle(3)
	electric = tip.row_for_type("ELECTRIC")
	check(electric != null and electric.get_instance_id() != first_id, "HUD replaced pending row")
	if electric == null:
		return
	check(electric.get_global_rect().get_center().is_equal_approx(center), "pending row has same centre")
	tip.poll(electric.get_global_rect().get_center(), 0.06)
	check(tip.is_open() and tip.shown_type == "ELECTRIC", "delay survives row rebuild")
	await settle(3)
	if not tip.is_open() or tip.tier_blocks.is_empty():
		return
	var old_block: int = tip.tier_blocks[0].get_instance_id()
	electric.set_meta("tier", 2)
	tip.poll(electric.get_global_rect().get_center(), 0.0)
	await settle(3)
	check(tip.is_open() and tip.active_tier == 2, "live tier change immediately updates")
	check(tip.tier_blocks.size() >= 2 and bool(tip.tier_blocks[1].get_meta("active", false)), "new tier highlighted")
	check(tip.tier_blocks[0].get_instance_id() != old_block, "tier change rebuilds popup")
	old_block = tip.tier_blocks[0].get_instance_id()
	p.update_counts(baseline, config)
	await settle(3)
	electric = tip.row_for_type("ELECTRIC")
	if electric == null:
		check(false, "electric row after restore")
		return
	tip.poll(electric.get_global_rect().get_center(), 0.0)
	await settle(3)
	check(tip.is_open() and tip.active_tier == 1, "replacement row refreshes open popup")
	check(not tip.tier_blocks.is_empty() and tip.tier_blocks[0].get_instance_id() != old_block, "replacement rebuilds popup")
	center = electric.get_global_rect().get_center()
	var removed: Dictionary = baseline.duplicate()
	removed.erase("ELECTRIC")
	p.update_counts(removed, config)
	await settle(3)
	tip.poll(center, 0.0)
	check(not tip.is_open() and tip.highlighted_ids.is_empty(), "removed hovered row closes and clears outlines")
	tip.hide_tooltip()
	p.update_counts(baseline, config)
