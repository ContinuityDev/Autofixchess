extends SceneTree
# Eight-direction animation regressions. The pins and all 218 reference lines come from DIRECTIONS8_SPEC.md.
# Geometry uses explicit integer/fixed-point components; no version-dependent float printing.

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
	"assets/pokemon/anim8/abra/anim8.json": "5b7f059bb254f2d65562eb71dd2bd1a11e10851140e5bc0c1f056ed751a8e864",
	"assets/pokemon/anim8/aggron/anim8.json": "f4876fd7b0c7da74d0f3797bfa34cca10b42068691f5537c7c70eb01e3c4552e",
	"assets/pokemon/anim8/alakazam/anim8.json": "1ac19495860d98cb5ff12af732f099d359967c9bb4f79c9d964670ca265c5c4a",
	"assets/pokemon/anim8/ampharos/anim8.json": "ccd09c296a00a4e65eed93950a947b5f0adc9b08b774da9ce897f124287655f2",
	"assets/pokemon/anim8/aron/anim8.json": "e78aea25f41e65b9d66bb263e720fc0c95295a95d3df8534aae7e6f014200a18",
	"assets/pokemon/anim8/azumarill/anim8.json": "ad4e71130fdf7d4d64e6ca56daadb45c815cb9d32bc38840cf970ea875c73039",
	"assets/pokemon/anim8/azurill/anim8.json": "fad66bc915c5048096da7c85b4a70e61a5e06244e2958dfe6997883aefd8d445",
	"assets/pokemon/anim8/blastoise/anim8.json": "4551ca21cedb620fb162ad9747da6f5dabfc1db8aba1cc3d015839eed32df4c9",
	"assets/pokemon/anim8/budew/anim8.json": "22ac5dc41055ea2f3f78ea3c31d03e7dd475f32000fb3eae33d2ea899d81e42c",
	"assets/pokemon/anim8/bulbasaur/anim8.json": "20c1732cd2ae9254b028d828c538f1a59329e366f494cd89cd70978b01726509",
	"assets/pokemon/anim8/butterfree/anim8.json": "274e239b300b6a888eaff462f5e56cd1e26a7bbb6edb994f762ca16dc8d8056f",
	"assets/pokemon/anim8/caterpie/anim8.json": "a8f02bc09537239ef775e2a08dc10e7230c027ad431e1a6cc533db4fd0a19726",
	"assets/pokemon/anim8/chandelure/anim8.json": "b07f3af2ea9edfee2a216ccf612fb4fd40dbbfdeb41f066b52f430b70338b284",
	"assets/pokemon/anim8/charizard/anim8.json": "2650f219f9b0cb44ea3b7c12b82bef200f4f64cc1a9196922e3e66bc65338cc3",
	"assets/pokemon/anim8/charmander/anim8.json": "39eacf4682d90b1f662a1c79b91635017bcb42bdee56c52147e43b5de0eaeea4",
	"assets/pokemon/anim8/charmeleon/anim8.json": "3cb09952052c556b52cf55738e88b6b24c192e2a2bec6bb2160c6e229db2069b",
	"assets/pokemon/anim8/conkeldurr/anim8.json": "0cf38c5b06ea1afaee4d8b293ab264bb4c99ca733697e39f7532be5d31a6fa9b",
	"assets/pokemon/anim8/crobat/anim8.json": "cfbf80b81287ee4f9f3328d0b2104421312491b0adb64620b23a9415be2636f8",
	"assets/pokemon/anim8/crocalor/anim8.json": "9997a9b7f2d3898e6e98f21e25ce4f774c543843cee46f8d5f45df1ed50c7df2",
	"assets/pokemon/anim8/directions8.json": "10f25a13a128f2bd56e9b0bd4ba32f78eec61799bd165dd2e7a6739a969c8476",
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
	"assets/pokemon/anim8/grovyle/anim8.json": "b4c266025f9992279e49065e43b17099ee65ea0a307f30c120f2e481ae8bab9f",
	"assets/pokemon/anim8/gurdurr/anim8.json": "047e5c929e1b1d4dab948b00d0ab7f2ec82ed2a286af9d63bed80836d2ee3069",
	"assets/pokemon/anim8/gyarados/anim8.json": "382b9bfab879626da48db1cc2445a4045667f4cee10b2d0befe75ad9023865ad",
	"assets/pokemon/anim8/haunter/anim8.json": "ceb0088750b6bce1734d186d54f91333cb884d3f6b6d0df1d1b57f3d6c214720",
	"assets/pokemon/anim8/horsea/anim8.json": "f4d7bf30fffab77e4adb1544a6e470d3b536ff532cf7b3fff89a6ab46abd722d",
	"assets/pokemon/anim8/igglybuff/anim8.json": "6e5d0c61b4d2e9fd82393021f8d04097d9c7e55bc3088394d756d5eedc0f2c60",
	"assets/pokemon/anim8/incineroar/anim8.json": "3c0547b4021d9760f5dcb278c3aba8954d67e6d16779da241e678a2dbda1fbc5",
	"assets/pokemon/anim8/ivysaur/anim8.json": "70748fbbbf35baf34cc90e3e0d31cd1ea5690c75bc6fc6f0984f4f71bcb8a149",
	"assets/pokemon/anim8/jigglypuff/anim8.json": "c18cf9adb6c3676003bdbd363cae42a25fbc2a71d942693c941d90fe6f2f54a1",
	"assets/pokemon/anim8/jolteon/anim8.json": "da224a0af68bd182c396804d3740cd8ed55ba2c49a8114d3b4c7d980fe456d86",
	"assets/pokemon/anim8/kadabra/anim8.json": "17892ad9b7a593946674991ff75295d7e0591adaf0c54cc82ebd5624e01bc1dd",
	"assets/pokemon/anim8/kingdra/anim8.json": "f7930acec68dfcc30e844130935cc7d3316a7d047efa8c46af9a1d54a82b8a49",
	"assets/pokemon/anim8/lairon/anim8.json": "4df5bbec18447a8aff40b9c0a66bcc79757d26ffe26d212bfbf4f2c267eb91e6",
	"assets/pokemon/anim8/lampent/anim8.json": "b07f3af2ea9edfee2a216ccf612fb4fd40dbbfdeb41f066b52f430b70338b284",
	"assets/pokemon/anim8/larvitar/anim8.json": "79cbba3dd931f642bc361732cff82db1d3be7f05b36d29d9c36506ce3e4a6d86",
	"assets/pokemon/anim8/leafeon/anim8.json": "d237dad22f33f22c311559d319e02dd7bfc5e9fd9507df1c90e02dac19467ea4",
	"assets/pokemon/anim8/leavanny/anim8.json": "5c97a6dba388334e2b42e34593e50f536d33d0287608efd664f86b2f634011b6",
	"assets/pokemon/anim8/litten/anim8.json": "8395c95f39cf490cda71446b9c4834dfda1b181cbd5dd27a5c7b22e7df66eb47",
	"assets/pokemon/anim8/litwick/anim8.json": "1630b1fca68af1c8c863daef79cfb16774035d17990119b6418e634f92838f18",
	"assets/pokemon/anim8/loudred/anim8.json": "a37b0f894176dbbabb4c57792421ad10b7e75183327e8a2927221104379eb0c7",
	"assets/pokemon/anim8/machamp/anim8.json": "2b7e2c7c0745fabeab94b881d0da1212d24fc188bea8cd334d844d2d2777b44e",
	"assets/pokemon/anim8/machoke/anim8.json": "a428c91685d7e2a6757cad3dab328d7fd83704408cccb03be79b4c69eb7d3157",
	"assets/pokemon/anim8/machop/anim8.json": "fde23878457dd53bd969548267b0201adee262c62526f10c8cb51bb54c0c11fb",
	"assets/pokemon/anim8/magby/anim8.json": "d5dd871044ae2c2b69fb094dfa1c98dcf1c32ff0abc6d8a18082deda0a06f548",
	"assets/pokemon/anim8/magikarp/anim8.json": "8f6c6fda53393552d91496a2455fe7c56e5aedbd07c4f83690cb95c5875e6b79",
	"assets/pokemon/anim8/magmar/anim8.json": "ee0f01ddaee1c2b3bdd80507e0b65ae940ac14e502e49d666688de0fbfcda635",
	"assets/pokemon/anim8/magmortar/anim8.json": "6ff70c0d033de89470ce864584cc46e3402be07dc1ee68f47af1ea2fb24c7173",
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
	"assets/pokemon/anim8/metapod/anim8.json": "6c858d69314482b207c317b3fe5edc1336dd6f6e6ce35b37c9be69e660365d24",
	"assets/pokemon/anim8/omanyte/anim8.json": "a114fa872c93da93cc8785133211810ac80a415902481cac5e210120053827ef",
	"assets/pokemon/anim8/omastar/anim8.json": "04073ec0920e0021200d79bc45ec01b9ebbd612f7f485973ed4efff8b26287f9",
	"assets/pokemon/anim8/pawmi/anim8.json": "21233639dec226225d2fbaf8f39711e64d6ee23cbf446e0f65ae99fa65aa8a8a",
	"assets/pokemon/anim8/pawmo/anim8.json": "622fe3e12d4c94eb04d454bd6a08f24bb59f4ea4c558261ff0904077a9316a8e",
	"assets/pokemon/anim8/pawmot/anim8.json": "622fe3e12d4c94eb04d454bd6a08f24bb59f4ea4c558261ff0904077a9316a8e",
	"assets/pokemon/anim8/pichu/anim8.json": "8b2b3090b841ac3d1bfadf802f999891c5a22e5391ccb64ad47058a490569b79",
	"assets/pokemon/anim8/pikachu/anim8.json": "70a6462ff76347343a098ae92e42591b65bca1ef1eee80fe2c7a159be91b8eef",
	"assets/pokemon/anim8/piloswine/anim8.json": "08a27778e4f20e4218aea2500adef177e192f9585bb1cf8491daf69f62c76948",
	"assets/pokemon/anim8/pupitar/anim8.json": "c3e2dc430f53e0f1930ed47e1356c29d0812a1e3bbff34b095b9888976650b1b",
	"assets/pokemon/anim8/raichu/anim8.json": "622fe3e12d4c94eb04d454bd6a08f24bb59f4ea4c558261ff0904077a9316a8e",
	"assets/pokemon/anim8/reuniclus/anim8.json": "73842bbd81fa464ef325994d99f337f9ae236a28f7a5606c3b19f4c0c3da0454",
	"assets/pokemon/anim8/roselia/anim8.json": "d1fff058ba67861d0499c422c4484ba037e67141960f9b2ce14d4205cb078996",
	"assets/pokemon/anim8/roserade/anim8.json": "f6ef92bdc69935227328ae8289b16e105ccc8f85d1fe2eb0c5c6ed37aebcc34c",
	"assets/pokemon/anim8/sceptile/anim8.json": "7b9aa6705a2b16f55e58a16ae94144ff165e72194bdfdbab68cb0b72d560ad9e",
	"assets/pokemon/anim8/seadra/anim8.json": "09f3e1df8f636d0e7965c357b4d507b003d51c505c40b241bbbc2d6e622ff143",
	"assets/pokemon/anim8/serperior/anim8.json": "d08428f205e673e6e9e00176f8ea6929aca80e2bf38d1f873b8f5850283dd601",
	"assets/pokemon/anim8/servine/anim8.json": "091d24f72e9a425426c45dbe18bc3eb0b53cb7dca9728df3683b964a363d11a8",
	"assets/pokemon/anim8/sewaddle/anim8.json": "00ea80408f5f7721a71272b0ccd50ce6226477b1abe6458c6fa49a19b05c3f82",
	"assets/pokemon/anim8/skeledirge/anim8.json": "9997a9b7f2d3898e6e98f21e25ce4f774c543843cee46f8d5f45df1ed50c7df2",
	"assets/pokemon/anim8/snivy/anim8.json": "955e566d5939ae45cd695e14a19d39446c1d017d74a7cc2bdb24184a9c23cf91",
	"assets/pokemon/anim8/solosis/anim8.json": "94738c6b23aed3f7b959ec7eb48c4cc97469ca3138113e40baddf0b0640005a9",
	"assets/pokemon/anim8/spearow/anim8.json": "65040a8495fca3721ff173eca99725d8948196063012dba802e7362faf581f6c",
	"assets/pokemon/anim8/sprigatito/anim8.json": "6abdb3d3a339898e7fef41c6dbaf0979b4bff3cfac669a9f95662341072b4e33",
	"assets/pokemon/anim8/squirtle/anim8.json": "2b45ad5ecd4c99692fae1dd73ac27b3c249d68ee372c790d58e5698f4f702255",
	"assets/pokemon/anim8/swadloon/anim8.json": "5c97a6dba388334e2b42e34593e50f536d33d0287608efd664f86b2f634011b6",
	"assets/pokemon/anim8/swellow/anim8.json": "9f90d7009d9356b8d81c8ea51f965334956ecf5a0ea1b2012d98643b546c2739",
	"assets/pokemon/anim8/swinub/anim8.json": "8cfa9235e0c56124fcbbde1153c02655cf306b5e8492c868052ff926a291b94f",
	"assets/pokemon/anim8/sylveon/anim8.json": "97499daf63208ee96befb5c7597ef3ecc2e6f2bf5957cf02469b5967d0f6ae07",
	"assets/pokemon/anim8/taillow/anim8.json": "4b0b0c878e1ebcfa5e55b3c6812a1c9ac7344f364f21dd24d2d152b96efbdaf5",
	"assets/pokemon/anim8/timburr/anim8.json": "4b82e4ac7767e9a6b4cd1bfc8edd6c2fab1654be5f1e67af3686f1479d079cba",
	"assets/pokemon/anim8/togekiss/anim8.json": "6be584cca578ecad53636f713a6d67028f9ba8804cdb35708d9fe26b108e3462",
	"assets/pokemon/anim8/togepi/anim8.json": "9a29ee4feb309d15bacb0fbb9d778512d90200963e3e3a39fc47911d8c9e6026",
	"assets/pokemon/anim8/togetic/anim8.json": "01709a150d3ab759c472cbf4cdeb819178e134f2ed020165b10c1419973d922e",
	"assets/pokemon/anim8/torracat/anim8.json": "0068165a36b296fdb5473a64a111b0a140c4838f8e7748eae0ec45d995d93a15",
	"assets/pokemon/anim8/trapinch/anim8.json": "b10e02d4a9b5eb79bf30a2cc53fe4297225c30b02d0f5a588803ca1ae3030362",
	"assets/pokemon/anim8/treecko/anim8.json": "cd8f90325098a08e12c212afc99edbb253b10ca09d580a36aecec38dace024cb",
	"assets/pokemon/anim8/tyranitar/anim8.json": "4d3f70edf5465f53b16882894f9802a94289627fd38caa574e7bc12238938211",
	"assets/pokemon/anim8/umbreon/anim8.json": "c3ebe78723e9b6f8490644146e56abf7cdf028ccf31a9f3df1f73e43985cdf91",
	"assets/pokemon/anim8/vaporeon/anim8.json": "0512ae38758069622d6d52986e7717201a76ef8a2fb8fb23f992842bf4a1c90b",
	"assets/pokemon/anim8/venusaur/anim8.json": "6b2ed74378cdb6c69c5c05ff065e5587bf3296c6be3b393dfbeb17c45506402f",
	"assets/pokemon/anim8/vibrava/anim8.json": "3a77710af2dc58eb0722a896f6da00df53fef76c13b6beda41cc62fdd0e487af",
	"assets/pokemon/anim8/wartortle/anim8.json": "aa5073a9e8420697eb4b903a72a161c8e06f0f6d8acc764edd8c7ab3e0e025b2",
	"assets/pokemon/anim8/whismur/anim8.json": "901d6fac5f191a9ebf2fd7e4cced25b98548334506520e71e56d31687c322cc4",
	"assets/pokemon/anim8/wigglytuff/anim8.json": "b1a0fafe09d7015bb4cd3497b4a4f5db4a157b5fb97d424af5d26655068ed5e8",
	"assets/pokemon/anim8/zubat/anim8.json": "6f6ead3d5c7e222ecf98bc23e7e1878b81b62854dabf8fcdb02e7692c33a295e",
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
	"scripts/combat_model.gd": "9984832935a39c8f01045691bc5c03d519c8066d72c7e94aae3bfcdf394bba94",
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
	"scripts/main.gd": "0f0a7a9fc45154c40c764c5c20fc5483375118b0cac8f21d92eeaf3602950946",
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
	"tests/test_additional_picks.gd": "18654a7dbab4f6918f52ef5dec7f311fa9589b92795e48e28d72fde3325a92c0",
	"tests/test_area.gd": "e14f12924b500c04fd08b64be27f2e9d6f9fc6f7b9ffb9db71663b07e665c1d5",
	"tests/test_berries.gd": "d5d96ef4b3e91458dceadcfe234e1dc6abf72f00fd348fd64e6b7abc77aa12e0",
	"tests/test_board.gd": "1fbf2d00428c8621351f169e478ccd5fae37776957ef6aacd81cfda8b2d81d4c",
	"tests/test_board_grid.gd": "cbf5cbe54ac02b60af63a9de46e83ca5ebf292f2077526526d7d2db2944ece2b",
	"tests/test_bots.gd": "245ada2f944c2dd53fddeefc130ab9ed628f289bfa8632257872be7743fe1b95",
	"tests/test_carousel.gd": "89bfcc7cbfa75f653c0c04f0e879a84b27223d6232a8b0176f5f2bdd8840420d",
	"tests/test_combat.gd": "c8c7833daae801acf79c1d530d3942644e2f76d5449da10fefecf0362e8b95a1",
	"tests/test_eggs.gd": "790cf1f5ce767cb2526b9782ae45e78a9d09a8f72bd3e1e785477dad3f3e6a5c",
	"tests/test_emera.gd": "0a7185f00768bce5e5930a31c7666f850cde7f932ec9450bb86c4f81e7045d8e",
	"tests/test_evolutions.gd": "caf9e63cd8a35564e82ed113ac5bcefaf01db07be3a6c8e6fd5fc94dfb0f5279",
	"tests/test_item_effects.gd": "0ec4bbc04f31bfe46937b50b2d057a80866ee28c104de38332ab836b32b0d3af",
	"tests/test_items.gd": "14f4ea23f269c3a833d684726baff25746837068cc14c15bb4e73805dbb7f8e8",
	"tests/test_layout.gd": "0b24b6e3ddea95c4be0ec6d2a87f26b039242f37697198ca73f3f599426c6021",
	"tests/test_merge.gd": "432c3b2a52454444d060dbc944b65d3428df9c08d45fa4c1f55480978558d440",
	"tests/test_movement_anim.gd": "90abf8f2e4b09e0b97552b84d879647192b18ffb69f283171ed94f42d46d438d",
	"tests/test_polish2.gd": "04006f6865bf1c2201aac1336765a21756e9e63d4a88ceb91c6474fa8b6fda7f",
	"tests/test_polish3.gd": "4b5142560fe3b4f843e3e0ed4a594c34d3ad5d3524f823df0b502fa47419c389",
	"tests/test_pve.gd": "d3f083be645fdce8c5a0bd37b1590af6d19974683d3f27063ab67bef2062daa5",
	"tests/test_roster_evolve.gd": "3671d31ca16f51d09c3eb74539e352766b26320598cb4029d5b65346a04f7d90",
	"tests/test_roster_wave1.gd": "c074f23ff682592fb0104975477341709bca6158ebb26f06c467250a8141c0e0",
	"tests/test_roster_wave2.gd": "43d87b9139e52208e4d5fb8f1e8e5039e73679f822d608740e1b18fd6b499508",
	"tests/test_shop.gd": "eecc3b405fff51ae2ef0ce475c15104a999904a06f8ff77e8a56a98bd6e944a4",
	"tests/test_synergy.gd": "3cbbfcfdcffc4aa0486a0fd62a95d9e8538ecd66ba8e3af6f6eaa94184d185b4",
	"tests/test_synergy_tooltip.gd": "2b1807174489c1682fc1330a39e2ee9a49e5140108d689405578cda9f1839faa",
	"tests/test_timers.gd": "5b9c1c111a3688bc58fed391c0149e7fd35b00f55588c37cd6d908cc47d46b39",
	"tests/test_ui_polish.gd": "5479fc89b721f02d5a51547cbb8c2fa60c7ecaf736e560ea0d1b4cdf4b5a6f4c",
	"tests/test_unit_detail.gd": "acf256a9b8a659c658446da91f8bab4a7b3ac353eb9d6320d84b3d5b669932d1",
	"tests/test_weather.gd": "113e1cd2cca3078a33e1bddc3aa926b8ea6e2fc3c222e1f624eb972383c33566",
	"tools/extract_directions8.py": "0cb2bf96d432eaef9fb5807eb25fb7a4758d7227a5ab5c66379a5240e96b5f65",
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
	"assets/pokemon": [973, "bc9fe7303bc394d839dfd78fdac3ef421b462a588e78c0b6c888357e6c5caee1"],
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
	"assets/pokemon/anim8/abra": [248, "910a06b57299e3d3fbeb3490f93fa371a098c54cfb4e9d0d8e6a4d8b4ea41b0a"],
	"assets/pokemon/anim8/aggron": [288, "ef7104d2b647d7f3040080a70256c5d4ab88f032ca9a32de74ad53b51f67209e"],
	"assets/pokemon/anim8/alakazam": [208, "e809e2692040ed213c2ab3aa8ff58c481085da1f1f3cc7d1ce622718652a9f52"],
	"assets/pokemon/anim8/ampharos": [208, "5b6edf5298257df9d15239351de3d37017b8d9236b29c6af8d846a0158011de0"],
	"assets/pokemon/anim8/aron": [192, "78ff3c6e9c9eb0fe67e721e85df68ecffe0aefdf9e78de220dbd14701934c636"],
	"assets/pokemon/anim8/azumarill": [248, "5f53c72064172d7a8647b4e7e08fa10880ce01e81c6fbca67a8dbc52da3f4ccc"],
	"assets/pokemon/anim8/azurill": [208, "2f59b1def43137bed232800583212f70136dfd0de579e96930177858da030238"],
	"assets/pokemon/anim8/blastoise": [216, "a45d3b55a683711a46986db27790186906e043f5bbb3fbc6b777794d34e2b2a9"],
	"assets/pokemon/anim8/budew": [232, "fae9e53c8ba53b57185f1b3117977534dade3eab9a06394555ef6c0b336967d2"],
	"assets/pokemon/anim8/bulbasaur": [184, "3d958e6f58727ff049316c73f638194b4d6e9415f333ed53ba288bf349ee521c"],
	"assets/pokemon/anim8/butterfree": [336, "7f9ccb5237cf54f47adae121fd562edab46532f8f2071f9831ccc2432e883ed0"],
	"assets/pokemon/anim8/caterpie": [176, "2cc33671d1b32c901c5abdf52c9c337f09d4e97814dc1228371b46375b9e2078"],
	"assets/pokemon/anim8/chandelure": [256, "2d70c132b233a7c6270395b457ed1a2f4b1353117060aa7619b1e7798da67f8d"],
	"assets/pokemon/anim8/charizard": [224, "736eb7d235e609457b68654a9a34570be6c41018c9128899aa60a197668ef91c"],
	"assets/pokemon/anim8/charmander": [192, "88f9660a54167139bf339c99c5f33de4f9bbbc884bf4ba8f1e1272e0fa743ce6"],
	"assets/pokemon/anim8/charmeleon": [208, "8c82efa19c47f7923e659222ab0e49707cd5730458474a9b8397f3b51bf26156"],
	"assets/pokemon/anim8/conkeldurr": [232, "1f41adb8ccb32d61a37191dff08c7c98204f7755f38bf52250dfda40b00d2f40"],
	"assets/pokemon/anim8/crobat": [256, "7166272b474236182f8fe9f2c54c65d2939fa4b958006ad700b665821bd626b7"],
	"assets/pokemon/anim8/crocalor": [208, "b0834c34a5602ffe38e91b32bf2f96da6bdce06c69768036fda29e76e40a94dc"],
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
	"assets/pokemon/anim8/grovyle": [200, "fed16e42eacbf753c211b8ec6f536627e263d91f77aed83ba99863d753f7f4ac"],
	"assets/pokemon/anim8/gurdurr": [192, "6f015eece4f81ddada8bbca0c6168040940aacac56426b0b2ed244f2dd9006f1"],
	"assets/pokemon/anim8/gyarados": [208, "e299717a9a987a1fbb4566edbb86eebf8550c24cd5aa6c1fb7e4f9cb294609b5"],
	"assets/pokemon/anim8/haunter": [256, "4c170ad1ff3605c113299b231a2a7b38303eb44d2b9445244c70044324eac4a7"],
	"assets/pokemon/anim8/horsea": [200, "9b014e455afb419a381d3bd6376885141b6afe0233e284bd063ee7781a3f38d2"],
	"assets/pokemon/anim8/igglybuff": [184, "4b026fd15a887fe55a3a2bb0437f9533b8d170202adb45a6c2211633c256ace7"],
	"assets/pokemon/anim8/incineroar": [248, "082bd1335ad5888a243d33aea02233da82698ff7735ed136e18c54158021a1c9"],
	"assets/pokemon/anim8/ivysaur": [152, "d71216a5c50cbe2e9cf9b8a55ef1d54a8b2b62c814b298ff0df41f812b3a440e"],
	"assets/pokemon/anim8/jigglypuff": [208, "4f34c883796aca693aec869cf79cd860a0bd0ecf6be634e20fb539ef2f772c9f"],
	"assets/pokemon/anim8/jolteon": [208, "f49103ddd6cbd6fb42268eb7b89dbb2feb154d90d9a6c4440163129e950fd9f1"],
	"assets/pokemon/anim8/kadabra": [216, "7ebb4aafd172c83832971a935a0633ec2df94e2897a4cfddf6a5ed6df0af2cd5"],
	"assets/pokemon/anim8/kingdra": [208, "979ee9345216b980c6c881e897310e1768203f71ce177b951bef1a01ef3327d5"],
	"assets/pokemon/anim8/lairon": [192, "a50f74a976a1f524ebdd61be603e8b82e4c4d9d8c0edbc61f3d07675d0fb75b5"],
	"assets/pokemon/anim8/lampent": [256, "e841feefbfbb568da4734204116369bbb38b81693c6ab8c23a6492fb364f6eae"],
	"assets/pokemon/anim8/larvitar": [200, "a53036f96a8a40eadafc1e4f06938f705e394b44df5ddfcb4aee08c33c40e3fc"],
	"assets/pokemon/anim8/leafeon": [216, "084b71f93a542816bd30694dad34c0b97daee1d0d0cc8755fb6c1f5e5bcccfbc"],
	"assets/pokemon/anim8/leavanny": [192, "2a06d90d4ecdc2a7137997676d34748b674c0e57d0cf793a9bd23d330b7ac0ac"],
	"assets/pokemon/anim8/litten": [248, "eb5552b3351ae35521ece8de25748b8111eac37d3410b08f15180dbb84d21509"],
	"assets/pokemon/anim8/litwick": [152, "45adeaaa774ac033d44952f4c34faaf401e5c13a8bd70b24faec68560a491988"],
	"assets/pokemon/anim8/loudred": [256, "fa5bef80c7ea4292358ab1c201709dc78192b80a469eb18cb0d447080ab08281"],
	"assets/pokemon/anim8/machamp": [224, "b3130e6cd026d1820d02bc27e0f013b61400022dac88cd5fc388806b0cbef9e7"],
	"assets/pokemon/anim8/machoke": [200, "d3ddc1ba28d21700454427b4f0892ba6eda08c24ad75a779d5f5ac2c2c6f54d0"],
	"assets/pokemon/anim8/machop": [192, "97e3216aa232c051a7a226e376fb46d0e8c681578470b23f041e840cf5b99909"],
	"assets/pokemon/anim8/magby": [192, "6fcf48fb52f531c6464dc897b0cc7d8d574623c46b9bc7390662858b958f06fc"],
	"assets/pokemon/anim8/magikarp": [256, "621205b6ff02c69ea55eba7a9d3ed1713c7455f4d6838bd0ee9340572206afb8"],
	"assets/pokemon/anim8/magmar": [208, "8967c29a2b75bb722693b959f85738b91b37a4d8cf94dedd0bf02ef4d340f351"],
	"assets/pokemon/anim8/magmortar": [216, "d4fe1c48fbd2ca6639bc87535b143630f6829bf59d7bd6cb38b4182f1db7f7b4"],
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
	"assets/pokemon/anim8/metapod": [264, "637858cfead13281b437af9edc8171437bfb3d6a7cc7c4b4fb522c024f0805e3"],
	"assets/pokemon/anim8/omanyte": [248, "6a6a704efe263372285bc14679609c73b445ba64e1974fb5edd42de590e333c8"],
	"assets/pokemon/anim8/omastar": [248, "51dfb1609f557250fc84e0c1c5e12b9110e7f1785c0aa6744b37c13edd90a61e"],
	"assets/pokemon/anim8/pawmi": [240, "06a78ac501924c63dd674e86e6b278780f2e981aed90ad657d89a13cd9990337"],
	"assets/pokemon/anim8/pawmo": [216, "e50d2c2af40d86fb382645fec2b81e73afd135bf84b12e1ba837dca4ac4bfef6"],
	"assets/pokemon/anim8/pawmot": [216, "a68c68ec1835b9128a33134584a234a277bbb412fa93fa7c3cabd23375548e2c"],
	"assets/pokemon/anim8/pichu": [248, "c0adba2e3adf3f5d75d911de0fc6a75e6decd864fce39bb3bed4277aff14034c"],
	"assets/pokemon/anim8/pikachu": [216, "60fc0f9ee80cb33d6082df05415884f3e4ca2afba7533e14f388b5b8a5c4d04f"],
	"assets/pokemon/anim8/piloswine": [232, "555d28e8aa7406a91c515f1a8f05b7a14faab33aa4252084605934303c2add19"],
	"assets/pokemon/anim8/pupitar": [216, "4dd3bc7236f38e7ce8a7aec99465e92803223c865af9715524b64ba12912a90f"],
	"assets/pokemon/anim8/raichu": [216, "6464c3067ebf013abc9803e34971f0cb6ff107793d0a50e1273c88b978bfd7dc"],
	"assets/pokemon/anim8/reuniclus": [240, "f6103114a854a5c1cf95d130923cf314c37cb23dab520f1177df19e07c0d6745"],
	"assets/pokemon/anim8/roselia": [248, "572e03fd9a945e2caa4b7ac5495d7eeb825f63cdda1ef187c892f1b74e0be1f6"],
	"assets/pokemon/anim8/roserade": [240, "519e6ed93081e583c2b351ffed71e4f70a73c79aaec425236629e661b8d72f60"],
	"assets/pokemon/anim8/sceptile": [208, "b2caaf074e8956ba7785010d848d34a0f8b498141bb74293a042f34f20fdaa37"],
	"assets/pokemon/anim8/seadra": [208, "44ab9da726f8df2f5c358bc48843fe18b0ab48edc0c45e548eef6c0f43ae6f6e"],
	"assets/pokemon/anim8/serperior": [224, "c72053b461c00e9776c10d0a342e8cc28f2cd04ad8a84e987e3471add9e1a466"],
	"assets/pokemon/anim8/servine": [192, "2927aae10b7db5384d229f1dbd5a773bd427ea4b3a22554ae61ab18659cc6518"],
	"assets/pokemon/anim8/sewaddle": [216, "3b41cc8160fb2948754a370d04e28f553829d49d5b15795f7703e00d83a6a5c8"],
	"assets/pokemon/anim8/skeledirge": [208, "0d97c1bda4af4cc4d3e975fbb056f66e0e83a5aed1b4a151b1772da4f544f4c2"],
	"assets/pokemon/anim8/snivy": [200, "683bfa9fe85973ac330681f78d9f4ef87771254acf689423a4b6373d02b2cd32"],
	"assets/pokemon/anim8/solosis": [232, "6a8d695162c9753ff25227bd4321a892227fbfcf7152069cf5795351289bd095"],
	"assets/pokemon/anim8/spearow": [264, "afd3d0a6f3401a0abade1c0f73c0e641ff1c7ee70c9be5202a2e3a964771526c"],
	"assets/pokemon/anim8/sprigatito": [216, "4ebd00fa3b441e8be7b1c904d69adae54a80e8ef34c9a8a15bfc88fe99eaf384"],
	"assets/pokemon/anim8/squirtle": [192, "ac937da51d30a1f5332045f32a6f446bd247314098bd32f951786f4d68088c59"],
	"assets/pokemon/anim8/swadloon": [192, "e0549d6165380d7deda38b1df4304a6be98145e3ceceb05b43a2f45da2020f0b"],
	"assets/pokemon/anim8/swellow": [240, "1473f6b2e62564a6c92adf664a2f44434c04700e9f9141a0416a29c0fcdccab6"],
	"assets/pokemon/anim8/swinub": [216, "078a8839b0a29b60c0587521de65477b8b5cc4eee32d885bcaa5af1b26d59877"],
	"assets/pokemon/anim8/sylveon": [200, "8f2eb734e4ffe844e19b3b57af35f3c29485067fdee60acc2bb24df1fb996953"],
	"assets/pokemon/anim8/taillow": [248, "051a46a1820daab5e01f2d0779673de47b16044296be1ec101940a10c60be35f"],
	"assets/pokemon/anim8/timburr": [192, "6e1311fefd3f89ff89a317f68247fdf7bdfaa0001e798c3e62cc47035eeb5ed0"],
	"assets/pokemon/anim8/togekiss": [296, "284a2e02b20e63bfd412c69e5ccb4446df07c8f1a1ab64119afe0a0ce65c254a"],
	"assets/pokemon/anim8/togepi": [216, "8b9d84e63772e7bc1dc1382167e5384c7970124fba81de383d7682f70e61762c"],
	"assets/pokemon/anim8/togetic": [224, "1e42198fb1b5a175358bd57996db49ffc2a3b101459f40afef088d26c80e3de1"],
	"assets/pokemon/anim8/torracat": [240, "6f66ddc02b6ad6eec79b9c9beb486ee99503c974558583ba6dfadba80f5bbfba"],
	"assets/pokemon/anim8/trapinch": [208, "407b3218a92722e71f8a5425702d66c6d8f61eec438fb4190acc6c8a691e8da2"],
	"assets/pokemon/anim8/treecko": [128, "374d11dfcbdc5f7da716ab3b470763acf1f03830b79505ba5b088f393a1f025e"],
	"assets/pokemon/anim8/tyranitar": [224, "b2c2822dbf9b99ea5c079bf6217f3c8a05b84f01046585421d83baef949f427a"],
	"assets/pokemon/anim8/umbreon": [184, "771238aa67a18db2c2cbf6700460a34f6720c430c0562fedd42604eb74521eb5"],
	"assets/pokemon/anim8/vaporeon": [216, "7aeebd7db8c958d92ade5c29a37c1133b46acd02526fbc513f8540bf0236700e"],
	"assets/pokemon/anim8/venusaur": [168, "ccc8cb59dcbf427fa7b58d716c041438624e104f28c3f736355329aecb39698a"],
	"assets/pokemon/anim8/vibrava": [224, "70be801b01ad803d9e0d0daf63a86145a5939d8607f05b75d898a244699cd989"],
	"assets/pokemon/anim8/wartortle": [240, "cd5dc0109d602270d9d25847886a8447ee0b98cefa3ef8ce4063691055c9c329"],
	"assets/pokemon/anim8/whismur": [272, "63ede21b2139d74474e2895648d005fbcdea68ae7f9aba0e5801456ea8959462"],
	"assets/pokemon/anim8/wigglytuff": [216, "bb1a307c99dbb7b64529a59ab93b04e8e5c4b12104f5b1e00ab78f5ebd2ad7d7"],
	"assets/pokemon/anim8/zubat": [272, "74d26c66065b39c0ae118a7acf5b5f290f95ed7f62224c9063c12c80f3f88b76"],
	"assets/portraits": [486, "d42b981787cf12f228542181124a06f5075235a03758130593e9c9f5e03db798"],
	"assets/types": [32, "12105e0af0a54566fff2d5200c32b887deab16660e67d0e1021082080c3146ed"],
	"assets/ui": [4, "4391344d947f3bafdfa847432a25b99a5a5a03fa83885541595e33bc845be7c7"],
	"assets/ui/detail": [14, "14181de3c61b65691222c6af890f815dca74a20ff73748a712ff763eee47cc97"],
	"assets/weather": [13, "703abfdd32f287b9e872c5ea2ce0e3ed17228de7608bc345ee237c898948daab"],
}

const GOLDENS = [
	"ART abomasnow walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=RearUp:oriented:12/12/12/12/12/12/12/12 files=240 digest=b0cfe6758873",
	"ART abra walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Shoot:oriented:13/13/13/13/13/13/13/13 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=248 digest=910a06b57299",
	"ART absol walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=QuickStrike:oriented:11/11/11/11/11/11/11/11 ability=SpAttack:oriented:13/13/13/13/13/13/13/13 files=224 digest=caabf502d78f",
	"ART aegislash walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Special0:oriented:15/15/15/15/15/15/15/15 files=296 digest=12a9ec66ebc7",
	"ART aerodactyl walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Attack:oriented:13/13/13/13/13/13/13/13 files=240 digest=3412da93d682",
	"ART aggron walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=DigOut:down_only:22/22/22/22/22/22/22/22 files=288 digest=ef7104d2b647",
	"ART aipom walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Dance:oriented:12/12/12/12/12/12/12/12 files=240 digest=be20f07c2e7d",
	"ART alakazam walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:12/12/12/12/12/12/12/12 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=208 digest=e809e2692040",
	"ART ambipom walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=MultiStrike:oriented:15/15/15/15/15/15/15/15 ability=RearUp:oriented:16/16/16/16/16/16/16/16 files=312 digest=5929a39151fb",
	"ART ampharos walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:12/12/12/12/12/12/12/12 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=208 digest=5b6edf529825",
	"ART annihilape walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:12/12/12/12/12/12/12/12 ability=RearUp:oriented:12/12/12/12/12/12/12/12 files=224 digest=22c9d708b514",
	"ART anorith walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Shoot:oriented:13/13/13/13/13/13/13/13 ability=Scratch:oriented:12/12/12/12/12/12/12/12 files=264 digest=f38547b373b7",
	"ART arbok walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:13/13/13/13/13/13/13/13 files=232 digest=49d139490b41",
	"ART arcanine walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=232 digest=ddd95f49ed19",
	"ART archen walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=RearUp:oriented:16/16/16/16/16/16/16/16 files=272 digest=6d7986cfefce",
	"ART archeops walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:12/12/12/12/12/12/12/12 ability=Strike:oriented:12/12/12/12/12/12/12/12 files=224 digest=828e3b0bc182",
	"ART arctibax walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Scratch:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=232 digest=afdfde2ba1c0",
	"ART ariados walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:13/13/13/13/13/13/13/13 ability=Shoot:oriented:13/13/13/13/13/13/13/13 files=240 digest=4db1ba7b8f0c",
	"ART armaldo walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Scratch:oriented:14/14/14/14/14/14/14/14 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=224 digest=fffa43253ead",
	"ART aron walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Hop:oriented:10/10/10/10/10/10/10/10 files=192 digest=78ff3c6e9c9e",
	"ART azumarill walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:12/12/12/12/12/12/12/12 ability=Twirl:oriented:15/15/15/15/15/15/15/15 files=248 digest=5f53c7206417",
	"ART azurill walk=Walk:oriented:7/7/7/7/7/7/7/7 attack=Shoot:oriented:10/10/10/10/10/10/10/10 ability=Swing:oriented:9/9/9/9/9/9/9/9 files=208 digest=2f59b1def431",
	"ART bagon walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:11/11/11/11/11/11/11/11 ability=Bite:oriented:10/10/10/10/10/10/10/10 files=200 digest=c1d1bf9dc986",
	"ART baltoy walk=Walk:oriented:16/16/16/16/16/16/16/16 attack=Shoot:oriented:10/10/10/10/10/10/10/10 ability=Rotate:oriented:9/9/9/9/9/9/9/9 files=280 digest=69955d6e1d7e",
	"ART barbaracle walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:9/9/9/9/9/9/9/9 ability=Shoot:oriented:6/6/6/6/6/6/6/6 files=152 digest=63795915be5f",
	"ART bastiodon walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=232 digest=0065008bc04f",
	"ART baxcalibur walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Shoot:oriented:10/10/10/10/10/10/10/10 files=216 digest=d2b49161da15",
	"ART beartic walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=MultiStrike:oriented:13/13/13/13/13/13/13/13 ability=Shoot:oriented:13/13/13/13/13/13/13/13 files=240 digest=15a0067515a3",
	"ART beedrill walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Jab:oriented:14/14/14/14/14/14/14/14 ability=Attack:oriented:18/18/18/18/18/18/18/18 files=288 digest=4bf8f28e4a0b",
	"ART beldum walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Attack:oriented:17/17/17/17/17/17/17/17 ability=Shoot:oriented:10/10/10/10/10/10/10/10 files=280 digest=cd323db40bdb",
	"ART bewear walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Slap:oriented:13/13/13/13/13/13/13/13 ability=Shoot:oriented:13/13/13/13/13/13/13/13 files=240 digest=948f39088f03",
	"ART bibarel walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=216 digest=45b2a4626e09",
	"ART bidoof walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=192 digest=534d064ad46b",
	"ART binacle walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=RearUp:oriented:23/23/23/23/23/23/23/23 files=360 digest=db95dcd6c8f1",
	"ART bisharp walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:14/14/14/14/14/14/14/14 ability=Attack:oriented:13/13/13/13/13/13/13/13 files=248 digest=6be6e653de9c",
	"ART blastoise walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Ricochet:oriented:17/17/17/17/17/17/17/17 ability=Shoot:oriented:6/6/6/6/6/6/6/6 files=216 digest=a45d3b55a683",
	"ART blaziken walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Slam:oriented:19/19/19/19/19/19/19/19 ability=Kick:oriented:10/10/10/10/10/10/10/10 files=264 digest=66978f5c9c73",
	"ART blipbug walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=SpAttack:oriented:13/13/13/13/13/13/13/13 files=240 digest=48bcafa70900",
	"ART blissey walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=MultiStrike:oriented:15/15/15/15/15/15/15/15 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=248 digest=174a95c498b6",
	"ART boldore walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:9/9/9/9/9/9/9/9 files=184 digest=6dcf0df96c03",
	"ART bonsley walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:15/15/15/15/15/15/15/15 ability=Shoot:oriented:9/9/9/9/9/9/9/9 files=224 digest=0f628e8a956a",
	"ART bounsweet walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Hop:oriented:10/10/10/10/10/10/10/10 files=224 digest=fab28ea68e15",
	"ART braixen walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Appeal:oriented:8/8/8/8/8/8/8/8 ability=Hop:oriented:10/10/10/10/10/10/10/10 files=176 digest=39038f315a80",
	"ART braviary walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Attack:oriented:14/14/14/14/14/14/14/14 files=256 digest=08b8f79b592d",
	"ART bronzong walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Emit:oriented:15/15/15/15/15/15/15/15 files=288 digest=940e4d7f5ad9",
	"ART bronzor walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=SpAttack:oriented:16/16/16/16/16/16/16/16 files=288 digest=88eebb5aa542",
	"ART bruxish walk=Walk:oriented:12/12/12/12/12/12/12/12 attack=Bite:oriented:12/12/12/12/12/12/12/12 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=280 digest=6cc58245b684",
	"ART budew walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Shoot:oriented:12/12/12/12/12/12/12/12 ability=DeepBreath:down_only:9/9/9/9/9/9/9/9 files=232 digest=fae9e53c8ba5",
	"ART buizel walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=216 digest=33e77c082dd8",
	"ART bulbasaur walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Shoot:oriented:6/6/6/6/6/6/6/6 files=184 digest=3d958e6f5872",
	"ART butterfree walk=Walk:oriented:12/12/12/12/12/12/12/12 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:16/16/16/16/16/16/16/16 files=336 digest=7f9ccb5237cf",
	"ART cacnea walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=SpAttack:oriented:11/11/11/11/11/11/11/11 files=200 digest=a685d582a2b7",
	"ART cacturne walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=SpAttack:oriented:11/11/11/11/11/11/11/11 files=200 digest=d70b492f4ffb",
	"ART carnivine walk=Walk:oriented:9/9/9/9/9/9/9/9 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=280 digest=57807079a35f",
	"ART caterpie walk=Walk:oriented:3/3/3/3/3/3/3/3 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Shoot:oriented:8/8/8/8/8/8/8/8 files=176 digest=2cc33671d1b3",
	"ART centiskorch walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Shoot:oriented:13/13/13/13/13/13/13/13 files=224 digest=b220686b1332",
	"ART cetitan walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Swing:oriented:9/9/9/9/9/9/9/9 files=184 digest=d578c679de37",
	"ART cetoddle walk=Walk:oriented:17/17/17/17/17/17/17/17 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Swing:oriented:9/9/9/9/9/9/9/9 files=288 digest=45991c6aca99",
	"ART chandelure walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Emit:oriented:15/15/15/15/15/15/15/15 ability=Rotate:oriented:9/9/9/9/9/9/9/9 files=256 digest=2d70c132b233",
	"ART chansey walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=SpAttack:oriented:13/13/13/13/13/13/13/13 files=216 digest=715aaf7ef4fa",
	"ART charizard walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:13/13/13/13/13/13/13/13 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=224 digest=736eb7d235e6",
	"ART charmander walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Kick:oriented:11/11/11/11/11/11/11/11 ability=DeepBreath:down_only:9/9/9/9/9/9/9/9 files=192 digest=88f9660a5416",
	"ART charmeleon walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:13/13/13/13/13/13/13/13 ability=DeepBreath:down_only:9/9/9/9/9/9/9/9 files=208 digest=8c82efa19c47",
	"ART chesnaught walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Rumble:oriented:13/13/13/13/13/13/13/13 files=216 digest=b87108265435",
	"ART chespin walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=216 digest=706a985d8cc8",
	"ART chewtle walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=232 digest=23763e2279e2",
	"ART chinchou walk=Walk:oriented:7/7/7/7/7/7/7/7 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=240 digest=efeacee16cac",
	"ART clauncher walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:10/10/10/10/10/10/10/10 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=192 digest=80eae27f2087",
	"ART clawitzer walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=200 digest=5ab3915734a8",
	"ART claydol walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Shoot:oriented:11/11/11/11/11/11/11/11 ability=Rotate:oriented:9/9/9/9/9/9/9/9 files=224 digest=11482383374d",
	"ART clobbopus walk=Walk:oriented:5/5/5/5/5/5/5/5 attack=Strike:oriented:13/13/13/13/13/13/13/13 ability=MultiStrike:oriented:14/14/14/14/14/14/14/14 files=256 digest=080f1acd727d",
	"ART cloyster walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Withdraw:oriented:6/6/6/6/6/6/6/6 files=200 digest=e279c37d2f5d",
	"ART cofagrigus walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=208 digest=6a3157af6449",
	"ART combusken walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:13/13/13/13/13/13/13/13 ability=Attack:oriented:10/10/10/10/10/10/10/10 files=216 digest=e2736781434e",
	"ART conkeldurr walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Strike:oriented:11/11/11/11/11/11/11/11 files=232 digest=1f41adb8ccb3",
	"ART corviknight walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:15/15/15/15/15/15/15/15 ability=Shoot:oriented:13/13/13/13/13/13/13/13 files=272 digest=618caa214b82",
	"ART corvisquire walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:13/13/13/13/13/13/13/13 files=264 digest=410701e2b308",
	"ART crabominable walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:11/11/11/11/11/11/11/11 ability=Shoot:oriented:13/13/13/13/13/13/13/13 files=224 digest=6630cdcbbe6c",
	"ART crabrawler walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=224 digest=71722d2ef76b",
	"ART cranidos walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Attack:oriented:13/13/13/13/13/13/13/13 files=240 digest=c1bc7146a8a5",
	"ART croagunk walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:12/12/12/12/12/12/12/12 ability=Strike:oriented:12/12/12/12/12/12/12/12 files=224 digest=de44cdb4f999",
	"ART crobat walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Shoot:oriented:10/10/10/10/10/10/10/10 ability=Attack:oriented:14/14/14/14/14/14/14/14 files=256 digest=7166272b4742",
	"ART crocalor walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=208 digest=b0834c34a560",
	"ART cubchoo walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=232 digest=ae3a8ecf3b8e",
	"ART cubone walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:10/10/10/10/10/10/10/10 ability=SpAttack:oriented:5/5/5/5/5/5/5/5 files=152 digest=eaecaee1f5cd",
	"ART cutiefly walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:10/10/10/10/10/10/10/10 files=240 digest=e6b026d711d3",
	"ART cyndaquil walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:10/10/10/10/10/10/10/10 ability=Attack:oriented:10/10/10/10/10/10/10/10 files=192 digest=b28e3a09bc93",
	"ART darmanitan walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:12/12/12/12/12/12/12/12 ability=QuickStrike:oriented:14/14/14/14/14/14/14/14 files=240 digest=79cc51b7c28e",
	"ART darumaka walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Attack:oriented:10/10/10/10/10/10/10/10 files=224 digest=d0564a7db3c3",
	"ART deerling_spring walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=RearUp:oriented:6/6/6/6/6/6/6/6 files=184 digest=8cafe5cdcc17",
	"ART deino walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:12/12/12/12/12/12/12/12 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=208 digest=89e733cab881",
	"ART delphox walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:8/8/8/8/8/8/8/8 ability=Attack:oriented:13/13/13/13/13/13/13/13 files=200 digest=1a868de03edb",
	"ART dewgong walk=Walk:oriented:7/7/7/7/7/7/7/7 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:13/13/13/13/13/13/13/13 files=240 digest=07f102d8b186",
	"ART dewott walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Swing:oriented:9/9/9/9/9/9/9/9 files=184 digest=bb7e5a3c6c93",
	"ART diglett walk=Walk:oriented:3/3/3/3/3/3/3/3 attack=Attack:oriented:9/9/9/9/9/9/9/9 ability=DigIn:down_only:20/20/20/20/20/20/20/20 files=256 digest=0624d7aeeb3d",
	"ART dodrio walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Jab:oriented:16/16/16/16/16/16/16/16 ability=MultiStrike:oriented:15/15/15/15/15/15/15/15 files=280 digest=b7c6b4b1a74f",
	"ART doduo walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Jab:oriented:16/16/16/16/16/16/16/16 ability=MultiStrike:oriented:15/15/15/15/15/15/15/15 files=280 digest=88f20204303b",
	"ART donphan walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Special0:oriented:6/6/6/6/6/6/6/6 files=160 digest=8fb0dab80cc9",
	"ART dottler walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shake:oriented:15/15/15/15/15/15/15/15 files=232 digest=9f4ed1806c3f",
	"ART doublade walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Slice:oriented:13/13/13/13/13/13/13/13 ability=Swing:oriented:9/9/9/9/9/9/9/9 files=240 digest=4aab64805472",
	"ART drapion walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:12/12/12/12/12/12/12/12 ability=Jab:oriented:10/10/10/10/10/10/10/10 files=208 digest=2fe81e64a7a2",
	"ART drednaw walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Bite:oriented:14/14/14/14/14/14/14/14 files=256 digest=51acf62190a0",
	"ART drifblim walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:18/18/18/18/18/18/18/18 files=320 digest=e6157a292685",
	"ART drifloon walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Shoot:oriented:12/12/12/12/12/12/12/12 ability=Swell:oriented:9/9/9/9/9/9/9/9 files=232 digest=b6172818d1aa",
	"ART drizzile walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Shoot:oriented:10/10/10/10/10/10/10/10 files=200 digest=1ce03fb641d3",
	"ART drowzee walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:12/12/12/12/12/12/12/12 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=216 digest=d2a078029508",
	"ART dugtrio walk=Walk:oriented:3/3/3/3/3/3/3/3 attack=Attack:oriented:9/9/9/9/9/9/9/9 ability=DigIn:down_only:22/22/22/22/22/22/22/22 files=272 digest=60005e076d0e",
	"ART duosion walk=Walk:oriented:10/10/10/10/10/10/10/10 attack=Shoot:oriented:13/13/13/13/13/13/13/13 ability=SpAttack:oriented:11/11/11/11/11/11/11/11 files=272 digest=fe0a529a4ddf",
	"ART dusclops walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:10/10/10/10/10/10/10/10 ability=SpAttack:oriented:11/11/11/11/11/11/11/11 files=200 digest=87f32efa6497",
	"ART dusknoir walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:10/10/10/10/10/10/10/10 ability=SpAttack:oriented:10/10/10/10/10/10/10/10 files=192 digest=3462887de2c7",
	"ART duskull walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Shoot:oriented:11/11/11/11/11/11/11/11 ability=SpAttack:oriented:15/15/15/15/15/15/15/15 files=272 digest=6542053bfae1",
	"ART eevee walk=Walk:oriented:7/7/7/7/7/7/7/7 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=DeepBreath:down_only:9/9/9/9/9/9/9/9 files=216 digest=bd45efc9d22f",
	"ART ekans walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Shoot:oriented:13/13/13/13/13/13/13/13 files=240 digest=ab77ccedae52",
	"ART eldegoss walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:14/14/14/14/14/14/14/14 files=288 digest=d3e9d2801e21",
	"ART electabuzz walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Punch:oriented:13/13/13/13/13/13/13/13 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=224 digest=0ca8c378dcd5",
	"ART electivire walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:12/12/12/12/12/12/12/12 ability=Emit:oriented:10/10/10/10/10/10/10/10 files=208 digest=26a5abb887ee",
	"ART electrode walk=Walk:oriented:7/7/7/7/7/7/7/7 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Hurt:oriented:2/2/2/2/2/2/2/2 files=176 digest=369b9139b31b",
	"ART elekid walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Punch:oriented:13/13/13/13/13/13/13/13 ability=Shock:oriented:14/14/14/14/14/14/14/14 files=248 digest=af2e35244715",
	"ART empoleon walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=240 digest=63b122adfde4",
	"ART espeon walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:12/12/12/12/12/12/12/12 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=208 digest=61bb30e58d5f",
	"ART exploud walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:12/12/12/12/12/12/12/12 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=224 digest=9309efa211a8",
	"ART farfetch_d walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:13/13/13/13/13/13/13/13 ability=Attack:oriented:10/10/10/10/10/10/10/10 files=216 digest=caf8554cf0ce",
	"ART fearow walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:15/15/15/15/15/15/15/15 ability=Attack:oriented:15/15/15/15/15/15/15/15 files=288 digest=8729ab4b2fad",
	"ART fennekin walk=Walk:oriented:7/7/7/7/7/7/7/7 attack=Shoot:oriented:10/10/10/10/10/10/10/10 ability=Charge:oriented:4/4/4/4/4/4/4/4 files=168 digest=d73804f75a15",
	"ART flaffy walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:12/12/12/12/12/12/12/12 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=208 digest=587d87f4c2e3",
	"ART flareon walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=200 digest=2fe62def4d7a",
	"ART fletchinder walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Hover:oriented:16/16/16/16/16/16/16/16 files=256 digest=12a7401b57f3",
	"ART fletchling walk=Walk:oriented:5/5/5/5/5/5/5/5 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=248 digest=93acbba8ea89",
	"ART floatzel walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=216 digest=1a05fbc0d033",
	"ART floragato walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:9/9/9/9/9/9/9/9 ability=SpAttack:oriented:12/12/12/12/12/12/12/12 files=200 digest=8fc1e3f2a803",
	"ART flygon walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Swing:oriented:9/9/9/9/9/9/9/9 files=192 digest=bdfc4e7a0b9c",
	"ART frigibax walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=232 digest=9514ac5eda77",
	"ART froslass walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Shoot:oriented:10/10/10/10/10/10/10/10 ability=Attack:oriented:11/11/11/11/11/11/11/11 files=232 digest=94c408322ed6",
	"ART frosmoth walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:14/14/14/14/14/14/14/14 ability=Hop:oriented:10/10/10/10/10/10/10/10 files=224 digest=401b6603ccba",
	"ART fuecoco walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:17/17/17/17/17/17/17/17 files=280 digest=324eaedba66e",
	"ART gabite walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:17/17/17/17/17/17/17/17 files=280 digest=3910db26086b",
	"ART galvantula walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Shoot:oriented:13/13/13/13/13/13/13/13 files=224 digest=0f5290b5ea2c",
	"ART garbodor walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=200 digest=10c482126156",
	"ART garchomp walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=RearUp:oriented:16/16/16/16/16/16/16/16 files=272 digest=785bdae8eac3",
	"ART garganacl walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:9/9/9/9/9/9/9/9 files=184 digest=4fb444549b1a",
	"ART gastly walk=Walk:oriented:12/12/12/12/12/12/12/12 attack=Shoot:oriented:11/11/11/11/11/11/11/11 ability=Lick:oriented:12/12/12/12/12/12/12/12 files=280 digest=fd4b8db1fe63",
	"ART gastrodon_west_sea walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=232 digest=bab2ca2bbefa",
	"ART gengar walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:10/10/10/10/10/10/10/10 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=192 digest=8d4987d22aab",
	"ART geodude walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Punch:oriented:9/9/9/9/9/9/9/9 ability=Shoot:oriented:14/14/14/14/14/14/14/14 files=216 digest=2053a578c287",
	"ART gible walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:17/17/17/17/17/17/17/17 files=280 digest=8d2c8876a775",
	"ART gigalith walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=240 digest=e841b6845b1f",
	"ART glaceon walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:12/12/12/12/12/12/12/12 ability=Pose:down_only:3/3/3/3/3/3/3/3 files=152 digest=ea80bfbb83de",
	"ART glalie walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Shoot:oriented:11/11/11/11/11/11/11/11 ability=Bite:oriented:14/14/14/14/14/14/14/14 files=264 digest=94b8558e5b9e",
	"ART glameow walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=SpAttack:oriented:14/14/14/14/14/14/14/14 files=232 digest=cdaa26efd432",
	"ART gligar walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Strike:oriented:12/12/12/12/12/12/12/12 ability=MultiStrike:oriented:14/14/14/14/14/14/14/14 files=272 digest=07ad4dee3d5d",
	"ART gliscor walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=272 digest=11550537cba8",
	"ART golbat walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=232 digest=2ec63abcd9f6",
	"ART goldeen walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=RearUp:oriented:12/12/12/12/12/12/12/12 files=240 digest=4f56f4d6a132",
	"ART golem walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:15/15/15/15/15/15/15/15 ability=Shoot:oriented:13/13/13/13/13/13/13/13 files=256 digest=5671b2efc884",
	"ART golett walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:9/9/9/9/9/9/9/9 ability=Tumble:down_only:8/8/8/8/8/8/8/8 files=168 digest=6050d8f4fbc2",
	"ART golurk walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:9/9/9/9/9/9/9/9 ability=SpAttack:oriented:15/15/15/15/15/15/15/15 files=224 digest=4b13fcccc7f3",
	"ART gossifleur walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Attack:oriented:18/18/18/18/18/18/18/18 ability=Twirl:oriented:17/17/17/17/17/17/17/17 files=344 digest=e78c22e1b89c",
	"ART grapploct walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:17/17/17/17/17/17/17/17 files=280 digest=6a9ffcb3400c",
	"ART graveler walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Slam:oriented:12/12/12/12/12/12/12/12 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=224 digest=4e11ac256629",
	"ART grimer walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=248 digest=b666ae5894e1",
	"ART grimmsnarl walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Punch:oriented:11/11/11/11/11/11/11/11 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=200 digest=6fd267fbead8",
	"ART grookey walk=Walk:oriented:7/7/7/7/7/7/7/7 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=216 digest=552b5a74a58d",
	"ART grovyle walk=Walk:oriented:5/5/5/5/5/5/5/5 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Strike:oriented:9/9/9/9/9/9/9/9 files=200 digest=fed16e42eacb",
	"ART growlithe walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=232 digest=ed4e4bebf995",
	"ART grumpig walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Hop:oriented:10/10/10/10/10/10/10/10 files=200 digest=53b0a0214f37",
	"ART gurdurr walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Punch:oriented:10/10/10/10/10/10/10/10 files=192 digest=6f015eece4f8",
	"ART gyarados walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=208 digest=e299717a9a98",
	"ART hakamo_o walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:13/13/13/13/13/13/13/13 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=216 digest=34c9ac7b726b",
	"ART happiny walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Shake:oriented:8/8/8/8/8/8/8/8 files=240 digest=8829a5f3752e",
	"ART hariyama walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:12/12/12/12/12/12/12/12 ability=Attack:oriented:13/13/13/13/13/13/13/13 files=232 digest=eb30a9d95d7a",
	"ART hatenna walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:14/14/14/14/14/14/14/14 files=224 digest=dd22fe1e68a4",
	"ART hatterene walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:14/14/14/14/14/14/14/14 files=256 digest=03662b865a04",
	"ART hattrem walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:14/14/14/14/14/14/14/14 files=224 digest=11be8755ec58",
	"ART haunter walk=Walk:oriented:10/10/10/10/10/10/10/10 attack=Shoot:oriented:12/12/12/12/12/12/12/12 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=256 digest=4c170ad1ff36",
	"ART heliolisk walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Shock:oriented:13/13/13/13/13/13/13/13 files=248 digest=b5cf05fe6ca3",
	"ART helioptile walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=200 digest=6e136d88d07b",
	"ART heracross walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:14/14/14/14/14/14/14/14 ability=Slam:oriented:13/13/13/13/13/13/13/13 files=248 digest=d7ab4fd4a614",
	"ART herdier walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Shoot:oriented:13/13/13/13/13/13/13/13 files=224 digest=d45dde5fc3bf",
	"ART hippodown walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=240 digest=23a5f55f98ac",
	"ART hippopotas walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=240 digest=744faca5470a",
	"ART honchkrow walk=Walk:oriented:7/7/7/7/7/7/7/7 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:13/13/13/13/13/13/13/13 files=272 digest=285bc85bb323",
	"ART honedge walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Slice:oriented:13/13/13/13/13/13/13/13 ability=Swing:oriented:9/9/9/9/9/9/9/9 files=240 digest=d217523ea020",
	"ART hoothoot walk=Walk:oriented:5/5/5/5/5/5/5/5 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=200 digest=e65fcf257d56",
	"ART horsea walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:11/11/11/11/11/11/11/11 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=200 digest=9b014e455afb",
	"ART hydreigon walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Attack:oriented:13/13/13/13/13/13/13/13 files=256 digest=afad2290f200",
	"ART hypno walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:14/14/14/14/14/14/14/14 ability=SpAttack:oriented:22/22/22/22/22/22/22/22 files=320 digest=5e14a04b9b2d",
	"ART igglybuff walk=Walk:oriented:5/5/5/5/5/5/5/5 attack=Shoot:oriented:9/9/9/9/9/9/9/9 ability=Sing:down_only:9/9/9/9/9/9/9/9 files=184 digest=4b026fd15a88",
	"ART impidimp walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=200 digest=78546f7bf1a8",
	"ART incineroar walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Punch:oriented:9/9/9/9/9/9/9/9 ability=Ricochet:oriented:18/18/18/18/18/18/18/18 files=248 digest=082bd1335ad5",
	"ART inteleon walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=232 digest=15e28415d343",
	"ART ivysaur walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:9/9/9/9/9/9/9/9 ability=Shoot:oriented:6/6/6/6/6/6/6/6 files=152 digest=d71216a5c50c",
	"ART jangmo_o walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:11/11/11/11/11/11/11/11 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=200 digest=176ad81f9322",
	"ART jigglypuff walk=Walk:oriented:5/5/5/5/5/5/5/5 attack=Shoot:oriented:12/12/12/12/12/12/12/12 ability=DeepBreath:down_only:9/9/9/9/9/9/9/9 files=208 digest=4f34c883796a",
	"ART jolteon walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shock:oriented:13/13/13/13/13/13/13/13 ability=DeepBreath:down_only:9/9/9/9/9/9/9/9 files=208 digest=f49103ddd6cb",
	"ART joltik walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Shoot:oriented:13/13/13/13/13/13/13/13 files=224 digest=139374b63c4a",
	"ART jynx walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Slap:oriented:15/15/15/15/15/15/15/15 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=248 digest=d8ddebb3026b",
	"ART kabuto walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=200 digest=1f2099c6bd67",
	"ART kabutops walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=MultiStrike:oriented:11/11/11/11/11/11/11/11 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=232 digest=d473f30f00ba",
	"ART kadabra walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:13/13/13/13/13/13/13/13 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=216 digest=7ebb4aafd172",
	"ART kakuna walk=Walk:oriented:5/5/5/5/5/5/5/5 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=232 digest=5a7f049abec5",
	"ART kilowattrel walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:13/13/13/13/13/13/13/13 files=232 digest=37e06eb4f130",
	"ART kingambit walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Attack:oriented:14/14/14/14/14/14/14/14 files=272 digest=2a67bf6dc308",
	"ART kingdra walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:12/12/12/12/12/12/12/12 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=208 digest=979ee9345216",
	"ART kingler walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:16/16/16/16/16/16/16/16 ability=Strike:oriented:12/12/12/12/12/12/12/12 files=256 digest=c512ecd76cce",
	"ART kirlia walk=Walk:oriented:13/13/13/13/13/13/13/13 attack=Twirl:oriented:11/11/11/11/11/11/11/11 ability=Pose:down_only:3/3/3/3/3/3/3/3 files=216 digest=84f2b3ecf007",
	"ART klang walk=Walk:oriented:10/10/10/10/10/10/10/10 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:20/20/20/20/20/20/20/20 files=320 digest=4d63d377a14a",
	"ART klink walk=Walk:oriented:10/10/10/10/10/10/10/10 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:20/20/20/20/20/20/20/20 files=320 digest=4903231d39fa",
	"ART klinklang walk=Walk:oriented:10/10/10/10/10/10/10/10 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:20/20/20/20/20/20/20/20 files=320 digest=24c9705bc42d",
	"ART kommo_o walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:11/11/11/11/11/11/11/11 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=208 digest=f09bd256d70c",
	"ART krabby walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:16/16/16/16/16/16/16/16 ability=Slam:oriented:12/12/12/12/12/12/12/12 files=256 digest=26b292358e60",
	"ART kricketot walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Emit:oriented:12/12/12/12/12/12/12/12 files=240 digest=ddf7a1cd7f6a",
	"ART kricketune walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=MultiStrike:oriented:17/17/17/17/17/17/17/17 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=248 digest=53b55d2edb30",
	"ART kubfu walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Strike:oriented:9/9/9/9/9/9/9/9 files=184 digest=f6357c3f17d6",
	"ART lairon walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Hop:oriented:10/10/10/10/10/10/10/10 files=192 digest=a50f74a976a1",
	"ART lampent walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Emit:oriented:15/15/15/15/15/15/15/15 ability=Rotate:oriented:9/9/9/9/9/9/9/9 files=256 digest=e841feefbfbb",
	"ART lanturn walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=208 digest=e1cc0794d740",
	"ART larvesta walk=Walk:oriented:3/3/3/3/3/3/3/3 attack=Shoot:oriented:8/8/8/8/8/8/8/8 ability=Attack:oriented:11/11/11/11/11/11/11/11 files=176 digest=3ef9199b80f9",
	"ART larvitar walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=200 digest=a53036f96a8a",
	"ART leafeon walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=QuickStrike:oriented:14/14/14/14/14/14/14/14 ability=DeepBreath:down_only:9/9/9/9/9/9/9/9 files=216 digest=084b71f93a54",
	"ART leavanny walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Attack:oriented:10/10/10/10/10/10/10/10 files=192 digest=2a06d90d4ecd",
	"ART lickilicky walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:9/9/9/9/9/9/9/9 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=200 digest=f9d49745800a",
	"ART lickitung walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Lick:oriented:14/14/14/14/14/14/14/14 files=224 digest=5dfc5e51c54d",
	"ART liepard walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:13/13/13/13/13/13/13/13 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=216 digest=6cc80fccca24",
	"ART lillipup walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=216 digest=7a41ab9f6f5a",
	"ART linoone walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=224 digest=9d55a9cc4d9d",
	"ART litten walk=Walk:oriented:5/5/5/5/5/5/5/5 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=MultiScratch:oriented:15/15/15/15/15/15/15/15 files=248 digest=eb5552b3351a",
	"ART litwick walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Sink:down_only:12/12/12/12/12/12/12/12 ability=Pose:down_only:3/3/3/3/3/3/3/3 files=152 digest=45adeaaa774a",
	"ART lokix walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:12/12/12/12/12/12/12/12 ability=Attack:oriented:12/12/12/12/12/12/12/12 files=224 digest=08da11039e8f",
	"ART lombre walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:12/12/12/12/12/12/12/12 ability=Double:oriented:16/16/16/16/16/16/16/16 files=256 digest=e0828341ca0d",
	"ART lotad walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shake:oriented:10/10/10/10/10/10/10/10 ability=Double:oriented:16/16/16/16/16/16/16/16 files=240 digest=bd4a459bce4a",
	"ART loudred walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:12/12/12/12/12/12/12/12 ability=Appeal:oriented:16/16/16/16/16/16/16/16 files=256 digest=fa5bef80c7ea",
	"ART ludicolo walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:11/11/11/11/11/11/11/11 ability=Emit:oriented:13/13/13/13/13/13/13/13 files=224 digest=8d5586864c5a",
	"ART luxio walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=232 digest=78a11367f6d6",
	"ART luxray walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=232 digest=aff24c226bc4",
	"ART lycanroc_day walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Attack:oriented:10/10/10/10/10/10/10/10 files=192 digest=ead3431b9966",
	"ART machamp walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Kick:oriented:13/13/13/13/13/13/13/13 ability=Punch:oriented:11/11/11/11/11/11/11/11 files=224 digest=b3130e6cd026",
	"ART machoke walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Kick:oriented:12/12/12/12/12/12/12/12 ability=Punch:oriented:9/9/9/9/9/9/9/9 files=200 digest=d3ddc1ba28d2",
	"ART machop walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Kick:oriented:11/11/11/11/11/11/11/11 ability=Strike:oriented:9/9/9/9/9/9/9/9 files=192 digest=97e3216aa232",
	"ART magby walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:11/11/11/11/11/11/11/11 ability=DeepBreath:down_only:9/9/9/9/9/9/9/9 files=192 digest=6fcf48fb52f5",
	"ART magcargo walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:13/13/13/13/13/13/13/13 ability=Hurt:oriented:2/2/2/2/2/2/2/2 files=152 digest=de513c998b88",
	"ART magikarp walk=Walk:oriented:7/7/7/7/7/7/7/7 attack=Attack:oriented:15/15/15/15/15/15/15/15 ability=Hop:oriented:10/10/10/10/10/10/10/10 files=256 digest=621205b6ff02",
	"ART magmar walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:12/12/12/12/12/12/12/12 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=208 digest=8967c29a2b75",
	"ART magmortar walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:13/13/13/13/13/13/13/13 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=216 digest=d4fe1c48fbd2",
	"ART magnemite walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Shoot:oriented:7/7/7/7/7/7/7/7 ability=SpAttack:oriented:11/11/11/11/11/11/11/11 files=192 digest=6882457aecda",
	"ART magneton walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Shoot:oriented:7/7/7/7/7/7/7/7 ability=SpAttack:oriented:11/11/11/11/11/11/11/11 files=208 digest=1f1ff4b5132e",
	"ART magnezone walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Shoot:oriented:14/14/14/14/14/14/14/14 ability=SpAttack:oriented:16/16/16/16/16/16/16/16 files=288 digest=0ec4483d4a93",
	"ART makuhita walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:12/12/12/12/12/12/12/12 ability=Attack:oriented:13/13/13/13/13/13/13/13 files=232 digest=489b3e0cce23",
	"ART mamoswine walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=SpAttack:oriented:14/14/14/14/14/14/14/14 files=256 digest=e89d728508aa",
	"ART mankey walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=MultiStrike:oriented:16/16/16/16/16/16/16/16 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=272 digest=876a85c10055",
	"ART mareep walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Emit:oriented:9/9/9/9/9/9/9/9 ability=Attack:oriented:10/10/10/10/10/10/10/10 files=184 digest=9f0ec532440f",
	"ART marill walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:11/11/11/11/11/11/11/11 ability=Withdraw:oriented:13/13/13/13/13/13/13/13 files=224 digest=00e173c5167b",
	"ART marshtomp walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=SpAttack:oriented:12/12/12/12/12/12/12/12 files=208 digest=bc6668bc6638",
	"ART mega_alakazam walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Shoot:oriented:12/12/12/12/12/12/12/12 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=240 digest=203b3f68197a",
	"ART mega_charizard_x walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=232 digest=a18d530c2414",
	"ART mega_charizard_y walk=Walk:oriented:5/5/5/5/5/5/5/5 attack=Attack:oriented:15/15/15/15/15/15/15/15 ability=Shoot:oriented:18/18/18/18/18/18/18/18 files=304 digest=c1ecfd4a350b",
	"ART mega_gengar walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:10/10/10/10/10/10/10/10 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=192 digest=17c6955df07e",
	"ART mega_tyranitar walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Shoot:oriented:13/13/13/13/13/13/13/13 files=224 digest=fbcdb8f6672c",
	"ART melmetal walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:11/11/11/11/11/11/11/11 ability=Punch:oriented:16/16/16/16/16/16/16/16 files=248 digest=0547de64907e",
	"ART meowscarada walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:9/9/9/9/9/9/9/9 ability=Shoot:oriented:10/10/10/10/10/10/10/10 files=184 digest=97278234ffbe",
	"ART meowth walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=MultiStrike:oriented:13/13/13/13/13/13/13/13 ability=Pose:down_only:3/3/3/3/3/3/3/3 files=160 digest=85cc3e078d8e",
	"ART metagross walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Ricochet:oriented:16/16/16/16/16/16/16/16 files=272 digest=b7fbd90eb69a",
	"ART metang walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=MultiScratch:oriented:12/12/12/12/12/12/12/12 files=272 digest=ba98c79ef099",
	"ART metapod walk=Walk:oriented:10/10/10/10/10/10/10/10 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:13/13/13/13/13/13/13/13 files=264 digest=637858cfead1",
	"ART mienfoo walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:15/15/15/15/15/15/15/15 ability=Strike:oriented:9/9/9/9/9/9/9/9 files=224 digest=f4916e6fe77d",
	"ART mienshao walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:8/8/8/8/8/8/8/8 files=176 digest=790ec3fbe1dc",
	"ART mightyena walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Attack:oriented:11/11/11/11/11/11/11/11 files=208 digest=2ed55360a2f0",
	"ART mimikyu walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:13/13/13/13/13/13/13/13 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=224 digest=aac6cd231aa3",
	"ART misdreavus walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Shoot:oriented:13/13/13/13/13/13/13/13 ability=SpAttack:oriented:15/15/15/15/15/15/15/15 files=288 digest=20af1fd3e58a",
	"ART mismagius walk=Walk:oriented:9/9/9/9/9/9/9/9 attack=Shoot:oriented:12/12/12/12/12/12/12/12 ability=RearUp:oriented:11/11/11/11/11/11/11/11 files=256 digest=7ccc63767dd0",
	"ART morgrem walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=200 digest=428af9a93431",
	"ART mudbray walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=208 digest=d0f08289f2d0",
	"ART mudkip walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Twirl:oriented:15/15/15/15/15/15/15/15 files=248 digest=53a532c2d929",
	"ART mudsdale walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=208 digest=dcd635a0c5ca",
	"ART muk walk=Walk:oriented:5/5/5/5/5/5/5/5 attack=Attack:oriented:12/12/12/12/12/12/12/12 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=232 digest=0220ae94bfaf",
	"ART munchlax walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:12/12/12/12/12/12/12/12 ability=Attack:oriented:13/13/13/13/13/13/13/13 files=232 digest=1fe35ffc4b66",
	"ART munna walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=232 digest=6db6528652eb",
	"ART murkrow walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:13/13/13/13/13/13/13/13 files=232 digest=d7975fad9779",
	"ART musharna walk=Walk:oriented:12/12/12/12/12/12/12/12 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=280 digest=9c2b4864f113",
	"ART nacli walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Rotate:oriented:9/9/9/9/9/9/9/9 files=216 digest=3d4767830869",
	"ART naclstack walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Rotate:oriented:9/9/9/9/9/9/9/9 files=184 digest=4d84d0718cf2",
	"ART nickit walk=Walk:oriented:5/5/5/5/5/5/5/5 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Shoot:oriented:13/13/13/13/13/13/13/13 files=232 digest=5a17e5750ccc",
	"ART nidoking walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:13/13/13/13/13/13/13/13 ability=RearUp:oriented:14/14/14/14/14/14/14/14 files=248 digest=f546fea5adb8",
	"ART nidoranm walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Emit:oriented:12/12/12/12/12/12/12/12 files=224 digest=b6202673a79e",
	"ART nidorino walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Emit:oriented:12/12/12/12/12/12/12/12 files=216 digest=9374fd3403b0",
	"ART nincada walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=MultiScratch:oriented:12/12/12/12/12/12/12/12 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=216 digest=3df7a66005d7",
	"ART ninetales walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:13/13/13/13/13/13/13/13 ability=RearUp:oriented:13/13/13/13/13/13/13/13 files=240 digest=e3dc7147bff0",
	"ART ninjask walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=MultiScratch:oriented:12/12/12/12/12/12/12/12 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=216 digest=57ad2d1c61ed",
	"ART noctowl walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=192 digest=b91824a2881b",
	"ART nosepass walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Emit:oriented:13/13/13/13/13/13/13/13 files=216 digest=f87b23e1ed89",
	"ART nuzleaf walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:11/11/11/11/11/11/11/11 ability=Attack:oriented:11/11/11/11/11/11/11/11 files=208 digest=dae7931c420e",
	"ART nymble walk=Walk:oriented:7/7/7/7/7/7/7/7 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Attack:oriented:11/11/11/11/11/11/11/11 files=232 digest=e578414c9248",
	"ART omanyte walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:13/13/13/13/13/13/13/13 ability=Withdraw:oriented:14/14/14/14/14/14/14/14 files=248 digest=6a6a704efe26",
	"ART omastar walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:13/13/13/13/13/13/13/13 ability=Withdraw:oriented:14/14/14/14/14/14/14/14 files=248 digest=51dfb1609f55",
	"ART orbeetle walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=SpAttack:oriented:15/15/15/15/15/15/15/15 files=288 digest=6e048a988977",
	"ART oshawott walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Swing:oriented:9/9/9/9/9/9/9/9 files=192 digest=e1e1c9ea4383",
	"ART palossand walk=Walk:oriented:5/5/5/5/5/5/5/5 attack=Attack:oriented:12/12/12/12/12/12/12/12 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=224 digest=09232a7ada0a",
	"ART pancham walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Punch:oriented:13/13/13/13/13/13/13/13 ability=Strike:oriented:12/12/12/12/12/12/12/12 files=232 digest=f4c4c630e13d",
	"ART pangoro walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:12/12/12/12/12/12/12/12 ability=Strike:oriented:13/13/13/13/13/13/13/13 files=232 digest=351b97cf6ef9",
	"ART paras walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Shoot:oriented:15/15/15/15/15/15/15/15 files=256 digest=3b75103f6549",
	"ART parasect walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:19/19/19/19/19/19/19/19 ability=Shoot:oriented:15/15/15/15/15/15/15/15 files=304 digest=d3b9543207de",
	"ART patrat walk=Walk:oriented:7/7/7/7/7/7/7/7 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Rotate:oriented:9/9/9/9/9/9/9/9 files=208 digest=d259bd5ead56",
	"ART pawmi walk=Walk:oriented:7/7/7/7/7/7/7/7 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:13/13/13/13/13/13/13/13 files=240 digest=06a78ac50192",
	"ART pawmo walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shock:oriented:13/13/13/13/13/13/13/13 files=216 digest=e50d2c2af40d",
	"ART pawmot walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shock:oriented:13/13/13/13/13/13/13/13 files=216 digest=a68c68ec1835",
	"ART pawniard walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:9/9/9/9/9/9/9/9 ability=Attack:oriented:10/10/10/10/10/10/10/10 files=184 digest=cb85679bd596",
	"ART persian walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:13/13/13/13/13/13/13/13 ability=Attack:oriented:16/16/16/16/16/16/16/16 files=264 digest=fe64002b3a15",
	"ART phanpy walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=TumbleBack:down_only:10/10/10/10/10/10/10/10 files=216 digest=e7827955901a",
	"ART phantump walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Strike:oriented:20/20/20/20/20/20/20/20 ability=SpAttack:oriented:19/19/19/19/19/19/19/19 files=360 digest=567835be4491",
	"ART pichu walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Appeal:oriented:10/10/10/10/10/10/10/10 ability=Shock:oriented:13/13/13/13/13/13/13/13 files=248 digest=c0adba2e3adf",
	"ART pidgeot walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:11/11/11/11/11/11/11/11 ability=FlapAround:oriented:18/18/18/18/18/18/18/18 files=264 digest=cc16bb08617d",
	"ART pidgeotto walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:11/11/11/11/11/11/11/11 ability=FlapAround:oriented:18/18/18/18/18/18/18/18 files=264 digest=f7235dcfa5da",
	"ART pidgey walk=Walk:oriented:5/5/5/5/5/5/5/5 attack=Shoot:oriented:11/11/11/11/11/11/11/11 ability=FlapAround:oriented:18/18/18/18/18/18/18/18 files=272 digest=737274f41440",
	"ART pikachu walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shock:oriented:13/13/13/13/13/13/13/13 files=216 digest=60fc0f9ee80c",
	"ART piloswine walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:15/15/15/15/15/15/15/15 ability=Hop:oriented:10/10/10/10/10/10/10/10 files=232 digest=555d28e8aa74",
	"ART piplup walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Strike:oriented:14/14/14/14/14/14/14/14 files=256 digest=9ef5a9062058",
	"ART poliwag walk=Walk:oriented:5/5/5/5/5/5/5/5 attack=Shoot:oriented:13/13/13/13/13/13/13/13 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=224 digest=f1f705acb724",
	"ART poliwhirl walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=RearUp:oriented:6/6/6/6/6/6/6/6 ability=Rotate:oriented:9/9/9/9/9/9/9/9 files=152 digest=544998a6f207",
	"ART polteageist walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Shoot:oriented:13/13/13/13/13/13/13/13 ability=Hop:oriented:10/10/10/10/10/10/10/10 files=232 digest=fb09af1bd89f",
	"ART ponyta walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Walk:oriented:4/4/4/4/4/4/4/4 files=144 digest=d5946ba13bca",
	"ART poochyena walk=Walk:oriented:5/5/5/5/5/5/5/5 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Attack:oriented:11/11/11/11/11/11/11/11 files=216 digest=48ec57cf8f82",
	"ART porygon walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=RearUp:oriented:10/10/10/10/10/10/10/10 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=192 digest=f74be0cf7b1d",
	"ART porygon_2 walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=RearUp:oriented:10/10/10/10/10/10/10/10 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=192 digest=83037de79157",
	"ART porygon_z walk=Walk:oriented:7/7/7/7/7/7/7/7 attack=Shoot:oriented:15/15/15/15/15/15/15/15 ability=Swing:oriented:9/9/9/9/9/9/9/9 files=248 digest=8a479157893b",
	"ART primeape walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=MultiStrike:oriented:14/14/14/14/14/14/14/14 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=224 digest=b88ae1d80c63",
	"ART prinplup walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=240 digest=c2a1864cc6f4",
	"ART probopass walk=Walk:oriented:5/5/5/5/5/5/5/5 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Emit:oriented:18/18/18/18/18/18/18/18 files=296 digest=302dd939e600",
	"ART pupitar walk=Walk:oriented:5/5/5/5/5/5/5/5 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=216 digest=4dd3bc7236f3",
	"ART purrloin walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:9/9/9/9/9/9/9/9 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=184 digest=2e556de1ad7a",
	"ART purugly walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=SpAttack:oriented:14/14/14/14/14/14/14/14 files=224 digest=ddae112b67da",
	"ART quagsire walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=200 digest=66e8e14fcf8e",
	"ART quaquaval walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Swing:oriented:9/9/9/9/9/9/9/9 files=248 digest=6314ff833ea4",
	"ART quaxly walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Swing:oriented:9/9/9/9/9/9/9/9 files=192 digest=5b9c42c4d607",
	"ART quaxwell walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Kick:oriented:11/11/11/11/11/11/11/11 files=232 digest=e43f8b2bfcbb",
	"ART quilava walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:10/10/10/10/10/10/10/10 ability=Strike:oriented:14/14/14/14/14/14/14/14 files=224 digest=7eb69dab74fb",
	"ART quilladin walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=SpAttack:oriented:17/17/17/17/17/17/17/17 files=272 digest=67ddfc27ec12",
	"ART raichu walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shock:oriented:13/13/13/13/13/13/13/13 files=216 digest=6464c3067ebf",
	"ART ralts walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Appeal:oriented:8/8/8/8/8/8/8/8 ability=Pull:down_only:7/7/7/7/7/7/7/7 files=152 digest=cbe1e7054745",
	"ART rampardos walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Attack:oriented:13/13/13/13/13/13/13/13 files=240 digest=5f0744d9d048",
	"ART rapidash walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Walk:oriented:4/4/4/4/4/4/4/4 files=144 digest=6738ce40029d",
	"ART raticate walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=232 digest=9eb23e6fea05",
	"ART rattata walk=Walk:oriented:7/7/7/7/7/7/7/7 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=TailWhip:down_only:12/12/12/12/12/12/12/12 files=232 digest=071d0e82a800",
	"ART reuniclus walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Shoot:oriented:12/12/12/12/12/12/12/12 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=240 digest=f6103114a854",
	"ART revavroom walk=Walk:oriented:16/16/16/16/16/16/16/16 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Swing:oriented:9/9/9/9/9/9/9/9 files=280 digest=fd51cc2f3468",
	"ART rhydon walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:14/14/14/14/14/14/14/14 ability=Stomp:oriented:13/13/13/13/13/13/13/13 files=248 digest=c23a668e45f1",
	"ART rhyhorn walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:10/10/10/10/10/10/10/10 ability=Stomp:oriented:13/13/13/13/13/13/13/13 files=216 digest=5deb639f0eca",
	"ART rhyperior walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:11/11/11/11/11/11/11/11 ability=Rumble:oriented:12/12/12/12/12/12/12/12 files=216 digest=1f1ea2c24bac",
	"ART ribombee walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Strike:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=248 digest=b0b3f9dfd79c",
	"ART rillaboom walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=224 digest=632d0e65ba0c",
	"ART rockruff walk=Walk:oriented:7/7/7/7/7/7/7/7 attack=Attack:oriented:15/15/15/15/15/15/15/15 ability=Attack:oriented:15/15/15/15/15/15/15/15 files=296 digest=4bf9ee5f9717",
	"ART roggenrola walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:15/15/15/15/15/15/15/15 ability=Shoot:oriented:10/10/10/10/10/10/10/10 files=232 digest=e66426cc412d",
	"ART rookidee walk=Walk:oriented:5/5/5/5/5/5/5/5 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=240 digest=6579f64486b9",
	"ART roselia walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:10/10/10/10/10/10/10/10 ability=SpAttack:oriented:17/17/17/17/17/17/17/17 files=248 digest=572e03fd9a94",
	"ART roserade walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:12/12/12/12/12/12/12/12 ability=SpAttack:oriented:14/14/14/14/14/14/14/14 files=240 digest=519e6ed93081",
	"ART rufflet walk=Walk:oriented:5/5/5/5/5/5/5/5 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Attack:oriented:14/14/14/14/14/14/14/14 files=264 digest=cce223919f0e",
	"ART salamence walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Shoot:oriented:13/13/13/13/13/13/13/13 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=232 digest=2fb21d46dd05",
	"ART salandit walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:10/10/10/10/10/10/10/10 ability=Attack:oriented:10/10/10/10/10/10/10/10 files=192 digest=e8a24040c47f",
	"ART salazzle walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:10/10/10/10/10/10/10/10 ability=Attack:oriented:10/10/10/10/10/10/10/10 files=192 digest=1d7cfc023a6e",
	"ART sandaconda walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:13/13/13/13/13/13/13/13 files=232 digest=987a647db400",
	"ART sandshrew walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:13/13/13/13/13/13/13/13 ability=Attack:oriented:11/11/11/11/11/11/11/11 files=224 digest=166f587945af",
	"ART sandslash walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:13/13/13/13/13/13/13/13 ability=Attack:oriented:11/11/11/11/11/11/11/11 files=224 digest=dbd397c5d668",
	"ART sandygast walk=Walk:oriented:3/3/3/3/3/3/3/3 attack=Attack:oriented:9/9/9/9/9/9/9/9 ability=Shoot:oriented:10/10/10/10/10/10/10/10 files=176 digest=11bbdc77e0d0",
	"ART sawsbuck_spring walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Attack:oriented:11/11/11/11/11/11/11/11 files=224 digest=1a36790ab464",
	"ART sceptile walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Strike:oriented:12/12/12/12/12/12/12/12 files=208 digest=b2caaf074e89",
	"ART scolipede walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Strike:oriented:10/10/10/10/10/10/10/10 files=192 digest=ac4f30be294b",
	"ART scyther walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Slice:oriented:13/13/13/13/13/13/13/13 files=216 digest=6399473743e7",
	"ART seadra walk=Walk:oriented:5/5/5/5/5/5/5/5 attack=Shoot:oriented:11/11/11/11/11/11/11/11 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=208 digest=44ab9da726f8",
	"ART seaking walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=RearUp:oriented:12/12/12/12/12/12/12/12 files=208 digest=67587385aea9",
	"ART sealeo walk=Walk:oriented:5/5/5/5/5/5/5/5 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=208 digest=419c619910bc",
	"ART seedot walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Shoot:oriented:11/11/11/11/11/11/11/11 ability=Attack:oriented:10/10/10/10/10/10/10/10 files=232 digest=56ec80c0a94e",
	"ART seel walk=Walk:oriented:7/7/7/7/7/7/7/7 attack=Attack:oriented:12/12/12/12/12/12/12/12 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=240 digest=7262cf401179",
	"ART serperior walk=Walk:oriented:7/7/7/7/7/7/7/7 attack=Shoot:oriented:11/11/11/11/11/11/11/11 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=224 digest=c72053b461c0",
	"ART servine walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Slice:oriented:10/10/10/10/10/10/10/10 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=192 digest=2927aae10b7d",
	"ART seviper walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Bite:oriented:12/12/12/12/12/12/12/12 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=216 digest=5a0daa7914ec",
	"ART sewaddle walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=216 digest=3b41cc8160fb",
	"ART shelgon walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:12/12/12/12/12/12/12/12 ability=Attack:oriented:10/10/10/10/10/10/10/10 files=208 digest=e5016f7db78f",
	"ART shellder walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Withdraw:oriented:6/6/6/6/6/6/6/6 files=176 digest=ccadc502cca2",
	"ART shellos_west_sea walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=232 digest=5e6836a47330",
	"ART shieldon walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=232 digest=cddea30bb8aa",
	"ART shiftry walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=MultiStrike:oriented:12/12/12/12/12/12/12/12 ability=Attack:oriented:10/10/10/10/10/10/10/10 files=240 digest=ccd7d2d28481",
	"ART shinx walk=Walk:oriented:7/7/7/7/7/7/7/7 attack=Attack:oriented:15/15/15/15/15/15/15/15 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=272 digest=475661778ada",
	"ART silicobra walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Shoot:oriented:13/13/13/13/13/13/13/13 files=240 digest=2876fbc79c37",
	"ART sinistea walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Shoot:oriented:12/12/12/12/12/12/12/12 ability=Hop:oriented:10/10/10/10/10/10/10/10 files=240 digest=28df6f97ed10",
	"ART sizzlipede walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=232 digest=1d5f5708a1f6",
	"ART skeledirge walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=208 digest=0d97c1bda4af",
	"ART skorupi walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Jab:oriented:10/10/10/10/10/10/10/10 files=224 digest=ece1524c0d59",
	"ART skuntank walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=RearUp:oriented:12/12/12/12/12/12/12/12 files=216 digest=7b55e5981198",
	"ART slaking walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Punch:oriented:12/12/12/12/12/12/12/12 ability=Dance:oriented:12/12/12/12/12/12/12/12 files=224 digest=b5e3be1bb3a2",
	"ART slakoth walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Appeal:oriented:12/12/12/12/12/12/12/12 files=208 digest=308696d615d7",
	"ART slugma walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:13/13/13/13/13/13/13/13 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=216 digest=fa3132926e1b",
	"ART smoochum walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=200 digest=410cacd1b5c0",
	"ART sneasel walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=DeepBreath:down_only:9/9/9/9/9/9/9/9 files=184 digest=f1a727dd74ed",
	"ART snivy walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:9/9/9/9/9/9/9/9 ability=Appeal:oriented:12/12/12/12/12/12/12/12 files=200 digest=683bfa9fe859",
	"ART snom walk=Walk:oriented:3/3/3/3/3/3/3/3 attack=Shoot:oriented:8/8/8/8/8/8/8/8 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=168 digest=707f0ab44f98",
	"ART snorlax walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Stomp:oriented:14/14/14/14/14/14/14/14 files=224 digest=3ad225eabb70",
	"ART snorunt walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:11/11/11/11/11/11/11/11 ability=Strike:oriented:14/14/14/14/14/14/14/14 files=232 digest=875d43030687",
	"ART snover walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=RearUp:oriented:14/14/14/14/14/14/14/14 files=256 digest=9d723c20f54c",
	"ART sobble walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=208 digest=0d51eb89fa11",
	"ART solosis walk=Walk:oriented:10/10/10/10/10/10/10/10 attack=Shoot:oriented:10/10/10/10/10/10/10/10 ability=DeepBreath:down_only:9/9/9/9/9/9/9/9 files=232 digest=6a8d695162c9",
	"ART spearow walk=Walk:oriented:5/5/5/5/5/5/5/5 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Attack:oriented:14/14/14/14/14/14/14/14 files=264 digest=afd3d0a6f340",
	"ART spheal walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=216 digest=34a6baca4b57",
	"ART spinarak walk=Walk:oriented:3/3/3/3/3/3/3/3 attack=Shoot:oriented:13/13/13/13/13/13/13/13 ability=Shoot:oriented:13/13/13/13/13/13/13/13 files=232 digest=0e64fc2ab7e1",
	"ART spoink walk=Walk:oriented:12/12/12/12/12/12/12/12 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Hop:oriented:10/10/10/10/10/10/10/10 files=280 digest=e183f29e161c",
	"ART sprigatito walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=216 digest=4ebd00fa3b44",
	"ART squirtle walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:11/11/11/11/11/11/11/11 ability=DeepBreath:down_only:9/9/9/9/9/9/9/9 files=192 digest=ac937da51d30",
	"ART staraptor walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=224 digest=d6efc986cba9",
	"ART staravia walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=224 digest=e779346df01b",
	"ART starly walk=Walk:oriented:5/5/5/5/5/5/5/5 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=232 digest=b54ddeb14842",
	"ART starmie walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:12/12/12/12/12/12/12/12 ability=Attack:oriented:15/15/15/15/15/15/15/15 files=248 digest=c2ed7994a095",
	"ART staryu walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:9/9/9/9/9/9/9/9 ability=Attack:oriented:15/15/15/15/15/15/15/15 files=224 digest=9389b9d46792",
	"ART steenee walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Hop:oriented:10/10/10/10/10/10/10/10 files=216 digest=ab2cd728bc14",
	"ART stoutland walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Attack:oriented:11/11/11/11/11/11/11/11 files=208 digest=0da973949894",
	"ART stufful walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=SpAttack:oriented:12/12/12/12/12/12/12/12 files=232 digest=55514ddba217",
	"ART stunky walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=RearUp:oriented:12/12/12/12/12/12/12/12 files=216 digest=f7f267565a14",
	"ART sudowoodo walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Slam:oriented:13/13/13/13/13/13/13/13 files=224 digest=b92d157b5e2b",
	"ART sunflora walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:12/12/12/12/12/12/12/12 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=224 digest=f81b285fe60f",
	"ART sunkern walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Shoot:oriented:16/16/16/16/16/16/16/16 ability=Attack:oriented:11/11/11/11/11/11/11/11 files=280 digest=fe7ad8a56400",
	"ART swadloon walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Attack:oriented:10/10/10/10/10/10/10/10 files=192 digest=e0549d616538",
	"ART swampert walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=SpAttack:oriented:10/10/10/10/10/10/10/10 files=216 digest=cce4df4619d5",
	"ART swellow walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=240 digest=1473f6b2e625",
	"ART swinub walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:11/11/11/11/11/11/11/11 ability=Shake:oriented:12/12/12/12/12/12/12/12 files=216 digest=078a8839b0a2",
	"ART sylveon walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:12/12/12/12/12/12/12/12 ability=Rotate:oriented:9/9/9/9/9/9/9/9 files=200 digest=8f2eb734e4ff",
	"ART taillow walk=Walk:oriented:5/5/5/5/5/5/5/5 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=248 digest=051a46a1820d",
	"ART talonflame walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Hover:oriented:18/18/18/18/18/18/18/18 files=264 digest=73c2ec04ef3b",
	"ART tangela walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Shoot:oriented:6/6/6/6/6/6/6/6 files=184 digest=46265c535534",
	"ART tangrowth walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=240 digest=ceb5eea218c8",
	"ART teddiursa walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=MultiScratch:oriented:14/14/14/14/14/14/14/14 files=224 digest=84ae5aa6c1e2",
	"ART thievul walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:9/9/9/9/9/9/9/9 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=200 digest=a812d6893b3a",
	"ART thwackey walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Shoot:oriented:14/14/14/14/14/14/14/14 files=232 digest=bbf3a45ea6d3",
	"ART timburr walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Swing:oriented:9/9/9/9/9/9/9/9 files=192 digest=6e1311fefd3f",
	"ART togekiss walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Shoot:oriented:12/12/12/12/12/12/12/12 ability=Hover:oriented:17/17/17/17/17/17/17/17 files=296 digest=284a2e02b20e",
	"ART togepi walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Appeal:oriented:9/9/9/9/9/9/9/9 ability=Dance:oriented:12/12/12/12/12/12/12/12 files=216 digest=8b9d84e63772",
	"ART togetic walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Hover:oriented:15/15/15/15/15/15/15/15 ability=DeepBreath:down_only:9/9/9/9/9/9/9/9 files=224 digest=1e42198fb1b5",
	"ART torchic walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Hop:oriented:10/10/10/10/10/10/10/10 files=200 digest=edd1c84bf6f7",
	"ART torracat walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=MultiScratch:oriented:16/16/16/16/16/16/16/16 files=240 digest=6f66ddc02b6a",
	"ART toxel walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:16/16/16/16/16/16/16/16 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=248 digest=00afaef766cd",
	"ART toxicroak walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:11/11/11/11/11/11/11/11 ability=Strike:oriented:11/11/11/11/11/11/11/11 files=208 digest=e6e70cc72f81",
	"ART toxtricity walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shock:oriented:14/14/14/14/14/14/14/14 files=224 digest=d1172882fd5b",
	"ART trapinch walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Bite:oriented:13/13/13/13/13/13/13/13 ability=Swing:oriented:9/9/9/9/9/9/9/9 files=208 digest=407b3218a927",
	"ART treecko walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:9/9/9/9/9/9/9/9 ability=Pose:down_only:3/3/3/3/3/3/3/3 files=128 digest=374d11dfcbdc",
	"ART trevenant walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Punch:oriented:11/11/11/11/11/11/11/11 ability=Swing:oriented:9/9/9/9/9/9/9/9 files=192 digest=8ab30f52d9c8",
	"ART trubbish walk=Walk:oriented:5/5/5/5/5/5/5/5 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=208 digest=f4506df5a19d",
	"ART tsareena walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Kick:oriented:10/10/10/10/10/10/10/10 files=224 digest=5d5f9a3ac171",
	"ART tyranitar walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:11/11/11/11/11/11/11/11 ability=Shoot:oriented:13/13/13/13/13/13/13/13 files=224 digest=b2c2822dbf9b",
	"ART tyrantrum walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Attack:oriented:14/14/14/14/14/14/14/14 files=256 digest=d940f51ee9b0",
	"ART tyrogue walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Attack:oriented:10/10/10/10/10/10/10/10 files=192 digest=b9a7b1e2b484",
	"ART tyrunt walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Bite:oriented:15/15/15/15/15/15/15/15 files=264 digest=4f9b7c1f88bb",
	"ART umbreon walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=DeepBreath:down_only:9/9/9/9/9/9/9/9 files=184 digest=771238aa67a1",
	"ART ursaluna walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:11/11/11/11/11/11/11/11 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=216 digest=ab36d85c6867",
	"ART ursaring walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=MultiStrike:oriented:13/13/13/13/13/13/13/13 files=216 digest=68b09e078252",
	"ART vanillish walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Shoot:oriented:14/14/14/14/14/14/14/14 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=256 digest=78cf74ebdbe9",
	"ART vanillite walk=Walk:oriented:6/6/6/6/6/6/6/6 attack=Shoot:oriented:15/15/15/15/15/15/15/15 ability=Shoot:oriented:15/15/15/15/15/15/15/15 files=288 digest=cf34a18b40ec",
	"ART vanilluxe walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:11/11/11/11/11/11/11/11 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=200 digest=23a96d2f8787",
	"ART vaporeon walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:12/12/12/12/12/12/12/12 ability=RearUp:oriented:11/11/11/11/11/11/11/11 files=216 digest=7aeebd7db8c9",
	"ART varoom walk=Walk:oriented:5/5/5/5/5/5/5/5 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Swing:oriented:9/9/9/9/9/9/9/9 files=224 digest=498d0c017c0a",
	"ART venipede walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:12/12/12/12/12/12/12/12 ability=TumbleBack:down_only:10/10/10/10/10/10/10/10 files=208 digest=53ac16f9d682",
	"ART venusaur walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Shoot:oriented:6/6/6/6/6/6/6/6 files=168 digest=ccc8cb59dcbf",
	"ART vibrava walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Swing:oriented:9/9/9/9/9/9/9/9 files=224 digest=70be801b01ad",
	"ART vigoroth walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:11/11/11/11/11/11/11/11 ability=Dance:oriented:12/12/12/12/12/12/12/12 files=216 digest=ee0e6edaf95b",
	"ART volcarona walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:14/14/14/14/14/14/14/14 ability=Attack:oriented:11/11/11/11/11/11/11/11 files=232 digest=7e88833360a5",
	"ART voltorb walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Hurt:oriented:2/2/2/2/2/2/2/2 files=192 digest=b895e584f516",
	"ART vulpix walk=Walk:oriented:5/5/5/5/5/5/5/5 attack=Shoot:oriented:13/13/13/13/13/13/13/13 ability=RearUp:oriented:13/13/13/13/13/13/13/13 files=248 digest=74691682121d",
	"ART walrein walk=Walk:oriented:7/7/7/7/7/7/7/7 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=224 digest=b4a6d083dd0a",
	"ART wartortle walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Ricochet:oriented:17/17/17/17/17/17/17/17 ability=Shoot:oriented:9/9/9/9/9/9/9/9 files=240 digest=cd5dc0109d60",
	"ART watchog walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=MultiScratch:oriented:14/14/14/14/14/14/14/14 ability=Rotate:oriented:9/9/9/9/9/9/9/9 files=216 digest=2441febf1134",
	"ART wattrel walk=Walk:oriented:5/5/5/5/5/5/5/5 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=248 digest=c3aa47d8448c",
	"ART weavile walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:14/14/14/14/14/14/14/14 files=224 digest=643b3a9019c3",
	"ART weedle walk=Walk:oriented:3/3/3/3/3/3/3/3 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Strike:oriented:11/11/11/11/11/11/11/11 files=200 digest=94545f03ea13",
	"ART whirlipede walk=Walk:oriented:3/3/3/3/3/3/3/3 attack=Strike:oriented:14/14/14/14/14/14/14/14 ability=Attack:oriented:17/17/17/17/17/17/17/17 files=272 digest=0518b6716760",
	"ART whismur walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Shoot:oriented:14/14/14/14/14/14/14/14 ability=Appeal:oriented:16/16/16/16/16/16/16/16 files=272 digest=63ede21b2139",
	"ART wigglytuff walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:13/13/13/13/13/13/13/13 files=216 digest=bb1a307c99db",
	"ART wobbuffet walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Withdraw:oriented:7/7/7/7/7/7/7/7 files=168 digest=8dac028bf7dc",
	"ART wooper walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=224 digest=e5467d5f9306",
	"ART wynaut walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=248 digest=a32512e7bfa4",
	"ART yamask walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Strike:oriented:13/13/13/13/13/13/13/13 ability=Shoot:oriented:12/12/12/12/12/12/12/12 files=264 digest=8f395057c5e5",
	"ART yanma walk=Walk:oriented:16/16/16/16/16/16/16/16 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Shoot:oriented:14/14/14/14/14/14/14/14 files=320 digest=36141af152a6",
	"ART yanmega walk=Walk:oriented:16/16/16/16/16/16/16/16 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=QuickStrike:oriented:14/14/14/14/14/14/14/14 files=352 digest=27aba9897dd4",
	"ART zangoose walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=MultiScratch:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:13/13/13/13/13/13/13/13 files=248 digest=0d9178f74953",
	"ART zigzagoon walk=Walk:oriented:7/7/7/7/7/7/7/7 attack=Attack:oriented:12/12/12/12/12/12/12/12 ability=Shoot:oriented:11/11/11/11/11/11/11/11 files=240 digest=0fd5b3d46b8c",
	"ART zoroark walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Attack:oriented:13/13/13/13/13/13/13/13 files=240 digest=1fd19b9c46d0",
	"ART zorua walk=Walk:oriented:5/5/5/5/5/5/5/5 attack=Attack:oriented:11/11/11/11/11/11/11/11 ability=Attack:oriented:11/11/11/11/11/11/11/11 files=216 digest=d837d532ec63",
	"ART zubat walk=Walk:oriented:8/8/8/8/8/8/8/8 attack=Shoot:oriented:15/15/15/15/15/15/15/15 ability=Attack:oriented:11/11/11/11/11/11/11/11 files=272 digest=74d26c66065b",
	"ART zweilous walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Jab:oriented:16/16/16/16/16/16/16/16 ability=Charge:oriented:10/10/10/10/10/10/10/10 files=240 digest=c066b3a83afd",
	"ART_TOTAL forms=482 frames=110272 missing=0 updown_same_as_existing=27550 updown_differ=18",
	"ART_UPDOWN_DIFFER [glaceon/ability_up_0,glaceon/ability_up_1,glaceon/ability_up_2,igglybuff/ability_up_0,igglybuff/ability_up_1,igglybuff/ability_up_2,igglybuff/ability_up_3,igglybuff/ability_up_4,igglybuff/ability_up_5,igglybuff/ability_up_6,igglybuff/ability_up_7,igglybuff/ability_up_8,litwick/ability_up_0,litwick/ability_up_1,litwick/ability_up_2,treecko/ability_up_0,treecko/ability_up_1,treecko/ability_up_2]",
	"ART_DOWN_ONLY [aggron/ability:DigOut,budew/ability:DeepBreath,charmander/ability:DeepBreath,charmeleon/ability:DeepBreath,diglett/ability:DigIn,dugtrio/ability:DigIn,eevee/ability:DeepBreath,glaceon/ability:Pose,golett/ability:Tumble,igglybuff/ability:Sing,jigglypuff/ability:DeepBreath,jolteon/ability:DeepBreath,kirlia/ability:Pose,leafeon/ability:DeepBreath,litwick/ability:Pose,litwick/attack:Sink,magby/ability:DeepBreath,meowth/ability:Pose,phanpy/ability:TumbleBack,ralts/ability:Pull,rattata/ability:TailWhip,sneasel/ability:DeepBreath,solosis/ability:DeepBreath,squirtle/ability:DeepBreath,togetic/ability:DeepBreath,treecko/ability:Pose,umbreon/ability:DeepBreath,venipede/ability:TumbleBack]",
	"ORIENT dy=1 (-1,1)=upleft (0,1)=up (1,1)=upright",
	"ORIENT dy=0 (-1,0)=left (0,0)=keep (1,0)=right",
	"ORIENT dy=-1 (-1,-1)=downleft (0,-1)=down (1,-1)=downright",
	"ORIENT far (3,1)=upright (-2,-5)=downleft (0,4)=up (-7,0)=left (2,-2)=downright",
	"FLIP down>up downright>upright right>right upright>downright up>down upleft>downleft left>left downleft>upleft",
	"INITIAL team0=upright team1=downleft",
	"START team0 grid=(300,200)/100 state=idle facing=upright flip_h=false ms=0 total=0",
	"START team1 grid=(400,400)/100 state=idle facing=downleft flip_h=false ms=0 total=0",
	"MOVE to=(4,2) grid=(300,200)/100 state=walk facing=right flip_h=false ms=0 total=800",
	"MOVE to=(5,3) grid=(400,200)/100 state=walk facing=upright flip_h=false ms=0 total=800",
	"MOVE to=(5,4) grid=(500,300)/100 state=walk facing=up flip_h=false ms=0 total=800",
	"MOVE to=(4,5) grid=(500,400)/100 state=walk facing=upleft flip_h=false ms=0 total=800",
	"MOVE to=(3,5) grid=(400,500)/100 state=walk facing=left flip_h=false ms=0 total=800",
	"MOVE to=(2,4) grid=(300,500)/100 state=walk facing=downleft flip_h=false ms=0 total=800",
	"MOVE to=(1,4) grid=(200,400)/100 state=walk facing=left flip_h=false ms=0 total=800",
	"MOVE to=(0,3) grid=(100,400)/100 state=walk facing=downleft flip_h=false ms=0 total=800",
	"MOVE to=(0,3) grid=(0,300)/100 state=idle facing=downleft flip_h=false ms=0 total=0",
	"ATTACK target=(1,3) from=(0,3) grid=(0,300)/100 state=attack facing=right flip_h=false ms=0 total=1060",
	"CAST target=(1,4) from=(0,3) grid=(0,300)/100 state=ability facing=upright flip_h=false ms=0 total=558",
	"ATTACK target=(0,2) from=(0,3) grid=(0,300)/100 state=attack facing=down flip_h=false ms=0 total=1060",
	"CAST target=(0,3) from=(0,3) grid=(0,300)/100 state=ability facing=down flip_h=false ms=0 total=558",
	"ATTACK target=(1,2) from=(0,3) grid=(0,300)/100 state=attack facing=downright flip_h=false ms=0 total=1060",
	"SELFCAST grid=(0,300)/100 state=ability facing=downright flip_h=false ms=100 total=558",
	"IDLE later grid=(0,300)/100 state=idle facing=downright flip_h=false ms=0 total=0",
	"ENEMY later grid=(400,400)/100 state=idle facing=downleft flip_h=false ms=0 total=0",
	"FRAME pikachu down idle=pichu.png#0 walk=anim8/pichu/walk_down_3.png#3 attack=anim8/pichu/attack_down_1.png#1 ability=anim8/pichu/ability_down_0.png#0",
	"FRAME pikachu downright idle=anim8/pichu/walk_downright_0.png#0 walk=anim8/pichu/walk_downright_3.png#3 attack=anim8/pichu/attack_downright_1.png#1 ability=anim8/pichu/ability_downright_0.png#0",
	"FRAME pikachu right idle=anim8/pichu/walk_right_0.png#0 walk=anim8/pichu/walk_right_3.png#3 attack=anim8/pichu/attack_right_1.png#1 ability=anim8/pichu/ability_right_0.png#0",
	"FRAME pikachu upright idle=anim8/pichu/walk_upright_0.png#0 walk=anim8/pichu/walk_upright_3.png#3 attack=anim8/pichu/attack_upright_1.png#1 ability=anim8/pichu/ability_upright_0.png#0",
	"FRAME pikachu up idle=anim8/pichu/walk_up_0.png#0 walk=anim8/pichu/walk_up_3.png#3 attack=anim8/pichu/attack_up_1.png#1 ability=anim8/pichu/ability_up_0.png#0",
	"FRAME pikachu upleft idle=anim8/pichu/walk_upleft_0.png#0 walk=anim8/pichu/walk_upleft_3.png#3 attack=anim8/pichu/attack_upleft_1.png#1 ability=anim8/pichu/ability_upleft_0.png#0",
	"FRAME pikachu left idle=anim8/pichu/walk_left_0.png#0 walk=anim8/pichu/walk_left_3.png#3 attack=anim8/pichu/attack_left_1.png#1 ability=anim8/pichu/ability_left_0.png#0",
	"FRAME pikachu downleft idle=anim8/pichu/walk_downleft_0.png#0 walk=anim8/pichu/walk_downleft_3.png#3 attack=anim8/pichu/attack_downleft_1.png#1 ability=anim8/pichu/ability_downleft_0.png#0",
	"FRAME charmander down idle=charmander.png#0 walk=anim8/charmander/walk_down_1.png#1 attack=anim8/charmander/attack_down_1.png#1 ability=anim8/charmander/ability_down_0.png#0",
	"FRAME charmander downright idle=anim8/charmander/walk_downright_0.png#0 walk=anim8/charmander/walk_downright_1.png#1 attack=anim8/charmander/attack_downright_1.png#1 ability=anim8/charmander/ability_downright_0.png#0",
	"FRAME charmander right idle=anim8/charmander/walk_right_0.png#0 walk=anim8/charmander/walk_right_1.png#1 attack=anim8/charmander/attack_right_1.png#1 ability=anim8/charmander/ability_right_0.png#0",
	"FRAME charmander upright idle=anim8/charmander/walk_upright_0.png#0 walk=anim8/charmander/walk_upright_1.png#1 attack=anim8/charmander/attack_upright_1.png#1 ability=anim8/charmander/ability_upright_0.png#0",
	"FRAME charmander up idle=anim8/charmander/walk_up_0.png#0 walk=anim8/charmander/walk_up_1.png#1 attack=anim8/charmander/attack_up_1.png#1 ability=anim8/charmander/ability_up_0.png#0",
	"FRAME charmander upleft idle=anim8/charmander/walk_upleft_0.png#0 walk=anim8/charmander/walk_upleft_1.png#1 attack=anim8/charmander/attack_upleft_1.png#1 ability=anim8/charmander/ability_upleft_0.png#0",
	"FRAME charmander left idle=anim8/charmander/walk_left_0.png#0 walk=anim8/charmander/walk_left_1.png#1 attack=anim8/charmander/attack_left_1.png#1 ability=anim8/charmander/ability_left_0.png#0",
	"FRAME charmander downleft idle=anim8/charmander/walk_downleft_0.png#0 walk=anim8/charmander/walk_downleft_1.png#1 attack=anim8/charmander/attack_downleft_1.png#1 ability=anim8/charmander/ability_downleft_0.png#0",
	"FRAME glaceon down idle=glaceon.png#0 walk=anim8/glaceon/walk_down_1.png#1 attack=anim8/glaceon/attack_down_2.png#2 ability=anim8/glaceon/ability_down_0.png#0",
	"FRAME glaceon downright idle=anim8/glaceon/walk_downright_0.png#0 walk=anim8/glaceon/walk_downright_1.png#1 attack=anim8/glaceon/attack_downright_2.png#2 ability=anim8/glaceon/ability_downright_0.png#0",
	"FRAME glaceon right idle=anim8/glaceon/walk_right_0.png#0 walk=anim8/glaceon/walk_right_1.png#1 attack=anim8/glaceon/attack_right_2.png#2 ability=anim8/glaceon/ability_right_0.png#0",
	"FRAME glaceon upright idle=anim8/glaceon/walk_upright_0.png#0 walk=anim8/glaceon/walk_upright_1.png#1 attack=anim8/glaceon/attack_upright_2.png#2 ability=anim8/glaceon/ability_upright_0.png#0",
	"FRAME glaceon up idle=anim8/glaceon/walk_up_0.png#0 walk=anim8/glaceon/walk_up_1.png#1 attack=anim8/glaceon/attack_up_2.png#2 ability=anim8/glaceon/ability_up_0.png#0",
	"FRAME glaceon upleft idle=anim8/glaceon/walk_upleft_0.png#0 walk=anim8/glaceon/walk_upleft_1.png#1 attack=anim8/glaceon/attack_upleft_2.png#2 ability=anim8/glaceon/ability_upleft_0.png#0",
	"FRAME glaceon left idle=anim8/glaceon/walk_left_0.png#0 walk=anim8/glaceon/walk_left_1.png#1 attack=anim8/glaceon/attack_left_2.png#2 ability=anim8/glaceon/ability_left_0.png#0",
	"FRAME glaceon downleft idle=anim8/glaceon/walk_downleft_0.png#0 walk=anim8/glaceon/walk_downleft_1.png#1 attack=anim8/glaceon/attack_downleft_2.png#2 ability=anim8/glaceon/ability_downleft_0.png#0",
	"FRAME litwick down idle=litwick.png#0 walk=anim8/litwick/walk_down_1.png#1 attack=anim8/litwick/attack_down_2.png#2 ability=anim8/litwick/ability_down_0.png#0",
	"FRAME litwick downright idle=anim8/litwick/walk_downright_0.png#0 walk=anim8/litwick/walk_downright_1.png#1 attack=anim8/litwick/attack_downright_2.png#2 ability=anim8/litwick/ability_downright_0.png#0",
	"FRAME litwick right idle=anim8/litwick/walk_right_0.png#0 walk=anim8/litwick/walk_right_1.png#1 attack=anim8/litwick/attack_right_2.png#2 ability=anim8/litwick/ability_right_0.png#0",
	"FRAME litwick upright idle=anim8/litwick/walk_upright_0.png#0 walk=anim8/litwick/walk_upright_1.png#1 attack=anim8/litwick/attack_upright_2.png#2 ability=anim8/litwick/ability_upright_0.png#0",
	"FRAME litwick up idle=anim8/litwick/walk_up_0.png#0 walk=anim8/litwick/walk_up_1.png#1 attack=anim8/litwick/attack_up_2.png#2 ability=anim8/litwick/ability_up_0.png#0",
	"FRAME litwick upleft idle=anim8/litwick/walk_upleft_0.png#0 walk=anim8/litwick/walk_upleft_1.png#1 attack=anim8/litwick/attack_upleft_2.png#2 ability=anim8/litwick/ability_upleft_0.png#0",
	"FRAME litwick left idle=anim8/litwick/walk_left_0.png#0 walk=anim8/litwick/walk_left_1.png#1 attack=anim8/litwick/attack_left_2.png#2 ability=anim8/litwick/ability_left_0.png#0",
	"FRAME litwick downleft idle=anim8/litwick/walk_downleft_0.png#0 walk=anim8/litwick/walk_downleft_1.png#1 attack=anim8/litwick/attack_downleft_2.png#2 ability=anim8/litwick/ability_downleft_0.png#0",
	"FRAME aggron down idle=aggron.png#0 walk=anim8/aggron/walk_down_1.png#1 attack=anim8/aggron/attack_down_1.png#1 ability=anim8/aggron/ability_down_4.png#4",
	"FRAME aggron downright idle=anim8/aggron/walk_downright_0.png#0 walk=anim8/aggron/walk_downright_1.png#1 attack=anim8/aggron/attack_downright_1.png#1 ability=anim8/aggron/ability_downright_4.png#4",
	"FRAME aggron right idle=anim8/aggron/walk_right_0.png#0 walk=anim8/aggron/walk_right_1.png#1 attack=anim8/aggron/attack_right_1.png#1 ability=anim8/aggron/ability_right_4.png#4",
	"FRAME aggron upright idle=anim8/aggron/walk_upright_0.png#0 walk=anim8/aggron/walk_upright_1.png#1 attack=anim8/aggron/attack_upright_1.png#1 ability=anim8/aggron/ability_upright_4.png#4",
	"FRAME aggron up idle=anim8/aggron/walk_up_0.png#0 walk=anim8/aggron/walk_up_1.png#1 attack=anim8/aggron/attack_up_1.png#1 ability=anim8/aggron/ability_up_4.png#4",
	"FRAME aggron upleft idle=anim8/aggron/walk_upleft_0.png#0 walk=anim8/aggron/walk_upleft_1.png#1 attack=anim8/aggron/attack_upleft_1.png#1 ability=anim8/aggron/ability_upleft_4.png#4",
	"FRAME aggron left idle=anim8/aggron/walk_left_0.png#0 walk=anim8/aggron/walk_left_1.png#1 attack=anim8/aggron/attack_left_1.png#1 ability=anim8/aggron/ability_left_4.png#4",
	"FRAME aggron downleft idle=anim8/aggron/walk_downleft_0.png#0 walk=anim8/aggron/walk_downleft_1.png#1 attack=anim8/aggron/attack_downleft_1.png#1 ability=anim8/aggron/ability_downleft_4.png#4",
	"FRAME mega_charizard_x down idle=mega_charizard_x.png#0 walk=anim8/mega_charizard_x/walk_down_1.png#1 attack=anim8/mega_charizard_x/attack_down_2.png#2 ability=anim8/mega_charizard_x/ability_down_1.png#1",
	"FRAME mega_charizard_x downright idle=anim8/mega_charizard_x/walk_downright_0.png#0 walk=anim8/mega_charizard_x/walk_downright_1.png#1 attack=anim8/mega_charizard_x/attack_downright_2.png#2 ability=anim8/mega_charizard_x/ability_downright_1.png#1",
	"FRAME mega_charizard_x right idle=anim8/mega_charizard_x/walk_right_0.png#0 walk=anim8/mega_charizard_x/walk_right_1.png#1 attack=anim8/mega_charizard_x/attack_right_2.png#2 ability=anim8/mega_charizard_x/ability_right_1.png#1",
	"FRAME mega_charizard_x upright idle=anim8/mega_charizard_x/walk_upright_0.png#0 walk=anim8/mega_charizard_x/walk_upright_1.png#1 attack=anim8/mega_charizard_x/attack_upright_2.png#2 ability=anim8/mega_charizard_x/ability_upright_1.png#1",
	"FRAME mega_charizard_x up idle=anim8/mega_charizard_x/walk_up_0.png#0 walk=anim8/mega_charizard_x/walk_up_1.png#1 attack=anim8/mega_charizard_x/attack_up_2.png#2 ability=anim8/mega_charizard_x/ability_up_1.png#1",
	"FRAME mega_charizard_x upleft idle=anim8/mega_charizard_x/walk_upleft_0.png#0 walk=anim8/mega_charizard_x/walk_upleft_1.png#1 attack=anim8/mega_charizard_x/attack_upleft_2.png#2 ability=anim8/mega_charizard_x/ability_upleft_1.png#1",
	"FRAME mega_charizard_x left idle=anim8/mega_charizard_x/walk_left_0.png#0 walk=anim8/mega_charizard_x/walk_left_1.png#1 attack=anim8/mega_charizard_x/attack_left_2.png#2 ability=anim8/mega_charizard_x/ability_left_1.png#1",
	"FRAME mega_charizard_x downleft idle=anim8/mega_charizard_x/walk_downleft_0.png#0 walk=anim8/mega_charizard_x/walk_downleft_1.png#1 attack=anim8/mega_charizard_x/attack_downleft_2.png#2 ability=anim8/mega_charizard_x/ability_downleft_1.png#1",
	"FRAME melmetal down idle=melmetal.png#0 walk=anim8/melmetal/walk_down_1.png#1 attack=anim8/melmetal/attack_down_2.png#2 ability=anim8/melmetal/ability_down_2.png#2",
	"FRAME melmetal downright idle=anim8/melmetal/walk_downright_0.png#0 walk=anim8/melmetal/walk_downright_1.png#1 attack=anim8/melmetal/attack_downright_2.png#2 ability=anim8/melmetal/ability_downright_2.png#2",
	"FRAME melmetal right idle=anim8/melmetal/walk_right_0.png#0 walk=anim8/melmetal/walk_right_1.png#1 attack=anim8/melmetal/attack_right_2.png#2 ability=anim8/melmetal/ability_right_2.png#2",
	"FRAME melmetal upright idle=anim8/melmetal/walk_upright_0.png#0 walk=anim8/melmetal/walk_upright_1.png#1 attack=anim8/melmetal/attack_upright_2.png#2 ability=anim8/melmetal/ability_upright_2.png#2",
	"FRAME melmetal up idle=anim8/melmetal/walk_up_0.png#0 walk=anim8/melmetal/walk_up_1.png#1 attack=anim8/melmetal/attack_up_2.png#2 ability=anim8/melmetal/ability_up_2.png#2",
	"FRAME melmetal upleft idle=anim8/melmetal/walk_upleft_0.png#0 walk=anim8/melmetal/walk_upleft_1.png#1 attack=anim8/melmetal/attack_upleft_2.png#2 ability=anim8/melmetal/ability_upleft_2.png#2",
	"FRAME melmetal left idle=anim8/melmetal/walk_left_0.png#0 walk=anim8/melmetal/walk_left_1.png#1 attack=anim8/melmetal/attack_left_2.png#2 ability=anim8/melmetal/ability_left_2.png#2",
	"FRAME melmetal downleft idle=anim8/melmetal/walk_downleft_0.png#0 walk=anim8/melmetal/walk_downleft_1.png#1 attack=anim8/melmetal/attack_downleft_2.png#2 ability=anim8/melmetal/ability_downleft_2.png#2",
	"FRAME_TOTAL from_anim8=11568 other=0",
	"LEGACY walk frames from anim/=964",
	"GATE mode=-1 on=false view8=false animator8=false parent_is_main=true",
	"GATE mode=0 on=false view8=false animator8=false parent_is_main=true",
	"GATE mode=1 on=true view8=true animator8=true parent_is_main=true",
	"REFERENCE fails=0",
]

const DIRS: Array[String] = ["down", "downright", "right", "upright", "up", "upleft", "left", "downleft"]
const CLIPS: Array[String] = ["walk", "attack", "ability"]
var passed: int = 0
var failed: int = 0
var golden_index: int = 0
var evolution: Dictionary

func check(ok: bool, message: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error("FAIL: " + message)

func _gold(actual: String) -> void:
	var expected: String = GOLDENS[golden_index] if golden_index < GOLDENS.size() else "<extra golden>"
	check(actual == expected, "golden %d: expected %s; got %s" % [golden_index + 1, expected, actual])
	golden_index += 1

func _check_pins() -> void:
	check(PINS.size() == 412, "412 file pins")
	check(FOLDER_PINS.size() == 273, "273 folder pins")
	for path in PINS:
		check(FileAccess.get_sha256("res://" + str(path)) == str(PINS[path]), "file SHA-256 " + str(path))
	for path in FOLDER_PINS:
		var actual: Array = _folder_digest("res://" + str(path))
		var expected: Array = FOLDER_PINS[path]
		check(int(actual[0]) == int(expected[0]), "PNG count " + str(path))
		check(str(actual[1]) == str(expected[1]), "folder SHA-256 " + str(path))

func settle(n: int = 3) -> void:
	for i in range(n):
		await process_frame

func _initialize() -> void:
	call_deferred("_run")

func _folder_digest(folder: String) -> Array:
	var names: Array[String] = []
	for f in DirAccess.get_files_at(folder):
		if str(f).ends_with(".png"):
			names.append(str(f))
	names.sort()
	var content := ""
	for f in names:
		content += "%s %s\n" % [f, FileAccess.get_sha256(folder + "/" + f)]
	return [names.size(), content.sha256_text()]

func _fight(species: String, enemy: String, player_cell: Vector2i, enemy_cell: Vector2i) -> CombatModel:
	var model := CombatModel.new(1)
	model.star_stats = evolution.star_stats
	var players: Array[UnitData] = [UnitData.new(species, species.capitalize(), "Common", 1, player_cell.x, player_cell.y + 1)]
	model.setup(players, [{"species": enemy, "x": enemy_cell.x, "y": 6 - enemy_cell.y, "stars": 1}])
	return model

func _event(model: CombatModel, kind: String, source: CombatEntity, target: CombatEntity, t: int) -> void:
	model.time_ms = t
	model.events.append({"t": t, "type": kind, "src": source.id, "dst": target.id, "amount": 0, "x": target.x, "y": target.y})

func _move(model: CombatModel, entity: CombatEntity, cell: Vector2i, t: int) -> void:
	entity.x = cell.x
	entity.y = cell.y
	_event(model, "move", entity, entity, t)

func _v(tag: String, v: Dictionary) -> void:
	var g: Vector2 = v.grid
	_gold("%s grid=(%d,%d)/100 state=%s facing=%s flip_h=%s ms=%d total=%d" % [tag, roundi(g.x * 100.0), roundi(g.y * 100.0),
		str(v.state), str(v.facing), str(bool(v.flip_h)), int(v.state_ms), int(v.state_total_ms)])

func _run() -> void:
	root.size = Vector2i(1920, 1080)
	await process_frame
	_check_pins()
	evolution = EvolutionData.load_config()

	# ---- art
	var forms: Array[String] = []
	for f in DirAccess.get_directories_at("res://assets/pokemon/anim8"):
		forms.append(str(f))
	forms.sort()
	var old_forms: Array[String] = []
	for f in DirAccess.get_directories_at("res://assets/pokemon/anim"):
		old_forms.append(str(f))
	old_forms.sort()
	check(forms == old_forms, "anim8 folders match anim folders")
	var total := 0
	var same_old := 0
	var differ_old: Array[String] = []
	var nonoriented: Array[String] = []
	var missing: Array[String] = []
	for form in forms:
		var d8 := "res://assets/pokemon/anim8/" + form
		var dold := "res://assets/pokemon/anim/" + form
		var meta: Variant = JSON.parse_string(FileAccess.get_file_as_string(d8 + "/anim8.json"))
		check(meta is Dictionary, form + " anim8.json parses")
		if not meta is Dictionary:
			continue
		var parts: Array[String] = []
		var count := 0
		for clip in CLIPS:
			var dirs: Dictionary = meta.get(clip, {})
			var counts: Array[String] = []
			var valid_meta: bool = dirs.size() == 8
			var baseline: Dictionary = dirs.get("down", {})
			var baseline_durations: Array = baseline.get("durations_ms", [])
			var baseline_oriented: bool = bool(baseline.get("oriented", true))
			for dn in DIRS:
				var info: Dictionary = dirs.get(dn, {})
				var n := int(info.get("frames", 0))
				counts.append(str(n))
				var durations: Array = info.get("durations_ms", [])
				valid_meta = valid_meta and n > 0 and durations.size() == n and n == int(baseline.get("frames", 0))
				valid_meta = valid_meta and bool(info.get("oriented", true)) == baseline_oriented
				valid_meta = valid_meta and str(info.get("source_direction", "")) == (str(DIRS.find(dn)) if baseline_oriented else "0")
				if durations.size() == baseline_durations.size():
					for k in range(durations.size()):
						valid_meta = valid_meta and int(durations[k]) > 0 and int(durations[k]) == int(baseline_durations[k])
				else:
					valid_meta = false
				for i in range(n):
					var p := "%s/%s_%s_%d.png" % [d8, clip, dn, i]
					if FileAccess.file_exists(p):
						count += 1
					else:
						missing.append(p)
				if dn in ["down", "up"]:
					for i in range(n):
						var p8 := "%s/%s_%s_%d.png" % [d8, clip, dn, i]
						var po := "%s/%s_%s_%d.png" % [dold, clip, dn, i]
						if FileAccess.file_exists(po) and FileAccess.get_sha256(p8) == FileAccess.get_sha256(po):
							same_old += 1
						else:
							differ_old.append("%s/%s_%s_%d" % [form, clip, dn, i])
				if not bool(info.get("oriented", true)) and not nonoriented.has("%s/%s:%s" % [form, clip, str(info.get("source_anim", ""))]):
					nonoriented.append("%s/%s:%s" % [form, clip, str(info.get("source_anim", ""))])
			check(valid_meta, "%s %s frame counts, timings and source directions" % [form, clip])
			var first: Dictionary = dirs.get("down", {})
			parts.append("%s=%s:%s:%s" % [clip, str(first.get("source_anim", "")), "oriented" if bool(first.get("oriented", true)) else "down_only", "/".join(counts)])
		var dg := _folder_digest(d8)
		total += count
		check(int(dg[0]) == count, form + " png count equals metadata")
		_gold("ART %s %s files=%d digest=%s" % [form, " ".join(parts), count, str(dg[1]).substr(0, 12)])
	nonoriented.sort()
	_gold("ART_TOTAL forms=%d frames=%d missing=%d updown_same_as_existing=%d updown_differ=%d" % [forms.size(), total, missing.size(), same_old, differ_old.size()])
	_gold("ART_UPDOWN_DIFFER [%s]" % ",".join(differ_old))
	_gold("ART_DOWN_ONLY [%s]" % ",".join(nonoriented))
	var manifest: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://assets/pokemon/anim8/directions8.json"))
	check(manifest is Dictionary and (manifest as Dictionary).get("forms", {}).size() == forms.size(), "manifest lists every form")

	# ---- orientation mapping (PAC core/board.ts orientation on grid deltas, grid y up)
	for dy in [1, 0, -1]:
		var row: Array[String] = []
		for dx in [-1, 0, 1]:
			var o := SpriteAnimator8.orientation_of(Vector2(dx, dy))
			row.append("(%d,%d)=%s" % [dx, dy, o if not o.is_empty() else "keep"])
		_gold("ORIENT dy=%d %s" % [dy, " ".join(row)])
	var far: Array[String] = []
	for d in [Vector2(3, 1), Vector2(-2, -5), Vector2(0, 4), Vector2(-7, 0), Vector2(2, -2)]:
		far.append("(%d,%d)=%s" % [int(d.x), int(d.y), SpriteAnimator8.orientation_of(d)])
	_gold("ORIENT far %s" % " ".join(far))
	var flips: Array[String] = []
	for dn in DIRS:
		flips.append("%s>%s" % [dn, SpriteAnimator8.view_orientation(dn, true)])
	_gold("FLIP %s" % " ".join(flips))
	_gold("INITIAL team0=%s team1=%s" % [SpriteAnimator8.initial_facing(0), SpriteAnimator8.initial_facing(1)])

	# ---- events
	var model := _fight("pikachu", "geodude", Vector2i(3, 2), Vector2i(4, 4))
	var a: CombatEntity = model.entities[0]
	var b: CombatEntity = model.entities[1]
	var an := SpriteAnimator8.new()
	an.reset(model)
	for e in model.entities:
		_v("START team%d" % e.team, an.visual(e, 0))
	var seq := [Vector2i(4, 2), Vector2i(5, 3), Vector2i(5, 4), Vector2i(4, 5), Vector2i(3, 5), Vector2i(2, 4), Vector2i(1, 4), Vector2i(0, 3), Vector2i(0, 3)]
	var t := 0
	for i in range(seq.size()):
		t += 2000
		_move(model, a, seq[i], t)
		an.sync(model)
		_v("MOVE to=(%d,%d)" % [seq[i].x, seq[i].y], an.visual(a, t))
	var here := Vector2i(a.x, a.y)
	var targets := [Vector2i(1, 3), Vector2i(1, 4), Vector2i(0, 2), Vector2i(0, 3), Vector2i(1, 2)]
	for i in range(targets.size()):
		t += 2000
		b.x = targets[i].x
		b.y = targets[i].y
		_event(model, "attack" if i % 2 == 0 else "cast", a, b, t)
		an.sync(model)
		_v("%s target=(%d,%d) from=(%d,%d)" % ["ATTACK" if i % 2 == 0 else "CAST", targets[i].x, targets[i].y, here.x, here.y], an.visual(a, t))
	t += 2000
	_event(model, "cast", a, a, t)
	an.sync(model)
	_v("SELFCAST", an.visual(a, t + 100))
	t += 3000
	_v("IDLE later", an.visual(a, t))
	var vb := an.visual(b, t)
	_v("ENEMY later", vb)

	# ---- frames
	for form in ["pikachu", "charmander", "glaceon", "litwick", "aggron", "mega_charizard_x", "melmetal"]:
		for dn in DIRS:
			var parts: Array[String] = []
			for st in [["idle", 0.0], ["walk", 300.0], ["attack", 150.0], ["ability", 150.0]]:
				var fr: Dictionary = SpriteAnimator8.sprite_frame8(form, 1, str(st[0]), dn, float(st[1]), 800.0)
				parts.append("%s=%s#%d" % [str(st[0]), str(fr.path).replace("res://assets/pokemon/", ""), int(fr.frame)])
			_gold("FRAME %s %s %s" % [form, dn, " ".join(parts)])
	# every form: each direction's walk/attack/ability frame loads and comes from anim8
	var loaded := 0
	var fallback := 0
	for form in forms:
		for dn in DIRS:
			for clip in CLIPS:
				var fr: Dictionary = SpriteAnimator8.sprite_frame8(form, 1, clip, dn, 0.0, 800.0)
				var want := "res://assets/pokemon/anim8/%s/%s_%s_" % [EvolutionData.anim_dir(form, 1).get_file(), clip, dn]
				if str(fr.path).begins_with(want):
					loaded += 1
				else:
					fallback += 1
					check(false, "FRAME_OTHER %s stars1 %s %s -> %s" % [form, clip, dn, str(fr.path)])
	_gold("FRAME_TOTAL from_anim8=%d other=%d" % [loaded, fallback])
	# legacy 2-direction frames unchanged through SpriteAnimator
	var legacy_same := 0
	for form in forms:
		for dn in ["down", "up"]:
			var fr: Dictionary = SpriteAnimator.sprite_frame(form, 1, "walk", dn, 0.0, 800.0)
			if str(fr.path) == "%s/walk_%s_0.png" % [EvolutionData.anim_dir(form, 1), dn]:
				legacy_same += 1
	_gold("LEGACY walk frames from anim/=%d" % legacy_same)

	# ---- gate
	for mode in [-1, 0, 1]:
		var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
		main.directions8_mode = mode
		root.add_child(main)
		main.set_process(false)
		await settle()
		var cv: CombatView = main.combat_view
		var is8: bool = cv is CombatView8
		var anim8: bool = cv.animator is SpriteAnimator8
		check(bool(main.directions8_on) == (mode == 1), "gate state %d" % mode)
		check(is8 == (mode == 1) and anim8 == (mode == 1), "gate view and animator types %d" % mode)
		if mode != 1:
			check(cv.get_script() == preload("res://scripts/combat_view.gd"), "off gate creates plain CombatView")
		_gold("GATE mode=%d on=%s view8=%s animator8=%s parent_is_main=%s" % [mode, str(bool(main.directions8_on)), str(is8), str(anim8), str(cv.get_parent() == main)])
		main.queue_free()
		await settle()

	await _check_behaviour()
	_gold("REFERENCE fails=%d" % failed)
	check(golden_index == GOLDENS.size() and GOLDENS.size() == 572, "all 572 golden lines compared")
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)

func _check_behaviour() -> void:
	check(SpriteAnimator8.new() is SpriteAnimator, "eight-direction animator inherits SpriteAnimator")
	var view_source: String = FileAccess.get_file_as_string("res://scripts/combat_view8.gd")
	var animator_source: String = FileAccess.get_file_as_string("res://scripts/sprite_animator8.gd")
	check(view_source.contains("extends CombatView") and view_source.contains("SpriteAnimator8.sprite_frame8("), "eight-direction view draws new frames")
	check(animator_source.contains("extends SpriteAnimator"), "animator subclass source")
	var anim: SpriteAnimator8 = SpriteAnimator8.new()
	var model: CombatModel = _fight("pikachu", "geodude", Vector2i(3, 2), Vector2i(4, 4))
	var player: CombatEntity = model.entities[0]
	var enemy: CombatEntity = model.entities[1]
	anim.reset(model)
	check(str(anim.visual(player, 0).facing) == "upright", "initial player facing")
	check(str(anim.visual(enemy, 0).facing) == "downleft", "initial opponent facing")
	_move(model, player, Vector2i(2, 2), 2000)
	anim.sync(model)
	var walking: Dictionary = anim.visual(player, 2000)
	check(str(walking.facing) == "left" and not bool(walking.flip_h) and str(walking.state) == "walk", "left move is never mirrored")
	var later: Dictionary = anim.visual(player, 4000)
	check(str(later.facing) == "left" and not bool(later.flip_h) and str(later.state) == "idle", "idle keeps last facing")
	var left: Dictionary = SpriteAnimator8.sprite_frame8("pikachu", 1, "idle", "left", 0, 800)
	check(str(left.path) == "res://assets/pokemon/anim8/pichu/walk_left_0.png" and int(left.frame) == 0 and not bool(left.animated) and left.texture is Texture2D, "idle left uses directional frame zero")
	var down: Dictionary = SpriteAnimator8.sprite_frame8("pikachu", 1, "idle", "down", 0, 800)
	check(str(down.path) == EvolutionData.sprite_path("pikachu", 1) and down.texture is Texture2D and not bool(down.animated), "idle down uses static sprite")
	check(SpriteAnimator8.anim8_dir("pikachu", 1).ends_with("/pichu"), "star-one Pikachu resolves Pichu")
	check(SpriteAnimator8.anim8_dir("charmander", 2).ends_with("/charmeleon"), "evolved form resolves its own animation")

	# The generated non-oriented clips use copies of DOWN under each directional filename.
	var up: Dictionary = SpriteAnimator8.sprite_frame8("glaceon", 1, "ability", "up", 150, 800)
	down = SpriteAnimator8.sprite_frame8("glaceon", 1, "ability", "down", 150, 800)
	check(str(up.path).begins_with("res://assets/pokemon/anim8/glaceon/ability_up_") and up.texture is Texture2D, "non-oriented up uses anim8")
	check(int(up.frame) == int(down.frame) and FileAccess.get_sha256(str(up.path)) == FileAccess.get_sha256(str(down.path)), "Glaceon ability up is the DOWN artwork")
	check(FileAccess.get_sha256(str(up.path)) != FileAccess.get_sha256("res://assets/pokemon/anim/glaceon/ability_up_%d.png" % int(up.frame)), "corrected non-oriented frame differs from legacy up")

	# Exercise the fallback without altering any source or asset: inject a missing clip in the
	# new animator's in-memory cache and restore it before other cases.
	for facing in ["upleft", "downright"]:
		var dir: String = SpriteAnimator8.anim8_dir("charmander", 1)
		var key: String = "%s|walk|%s" % [dir, facing]
		var saved: Dictionary = SpriteAnimator8.clip_meta8("charmander", 1, "walk", facing)
		check(not saved.is_empty(), "existing eight-direction metadata " + facing)
		SpriteAnimator8._clip8_cache[key] = {}
		var fallback: Dictionary = SpriteAnimator8.sprite_frame8("charmander", 1, "walk", facing, 300, 800)
		var old_dir: String = "up" if facing == "upleft" else "down"
		var expected: Dictionary = SpriteAnimator.sprite_frame("charmander", 1, "walk", old_dir, 300, 800)
		check(str(fallback.path) == str(expected.path) and int(fallback.frame) == int(expected.frame) and fallback.texture is Texture2D, "missing directional clip falls back to legacy " + old_dir)
		SpriteAnimator8._clip8_cache[key] = saved

	var unknown: Dictionary = SpriteAnimator8.sprite_frame8("doesnotexist", 1, "attack", "upleft", 0, 800)
	check(unknown.texture == null and str(unknown.path).is_empty() and not bool(unknown.animated), "missing species safely returns empty idle")

	# Event batches must use the target cell recorded in the event, and not later positions.
	enemy.x = 1
	enemy.y = 3
	_event(model, "attack", player, enemy, 4000)
	enemy.x = 7
	enemy.y = 0
	anim.sync(model)
	check(str(anim.visual(player, 4000).facing) == "upleft", "attack uses its event-time target")
	_event(model, "cast", player, player, 6000)
	anim.sync(model)
	check(str(anim.visual(player, 6000).facing) == "upleft", "self-cast retains facing")
	# Same-coordinate target and unknown target must also preserve the previous facing.
	enemy.x = player.x
	enemy.y = player.y
	_event(model, "attack", player, enemy, 8000)
	anim.sync(model)
	check(str(anim.visual(player, 8000).facing) == "upleft", "zero-delta target retains facing")
	model.time_ms = 10000
	model.events.append({"t": 10000, "type": "cast", "src": player.id, "dst": "missing-target", "amount": 0, "x": 7, "y": 5})
	anim.sync(model)
	check(str(anim.visual(player, 10000).facing) == "upleft", "unknown target retains facing")

	# Instantiate the actual view and draw a model, not a mock view; this also exercises
	# the inherited model setter, animator dispatch, draw call and hit-testing.
	var view: CombatView8 = CombatView8.new()
	root.add_child(view)
	model = _fight("pikachu", "geodude", Vector2i(3, 2), Vector2i(4, 4))
	player = model.entities[0]
	view.model = model
	await settle()
	var v: Dictionary = view.visual_of(player)
	check(view.animator is SpriteAnimator8 and not bool(v.flip_h), "live view dispatches to the new animator")
	var grid: Vector2 = v.grid
	check(view.entity_at(CombatView.screen_pos(grid)) == player, "inherited hit-testing uses interpolated position")
	view.model = null
	await settle()
	view.queue_free()
	await settle()
