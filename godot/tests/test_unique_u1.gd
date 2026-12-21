extends SceneTree
# Unique pool wave U1 regressions. The pins, folder digests and all 174 reference lines come from UNIQUE_U1_SPEC.md
# (Appendix A is the output of tools/unique_u1_reference.gd). Numbers are compared int/float-safe; no str() on
# Vector2, Rect2 or floats.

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
	"assets/pokemon/anim8/aron/anim8.json": "e78aea25f41e65b9d66bb263e720fc0c95295a95d3df8534aae7e6f014200a18",
	"assets/pokemon/anim8/azumarill/anim8.json": "ad4e71130fdf7d4d64e6ca56daadb45c815cb9d32bc38840cf970ea875c73039",
	"assets/pokemon/anim8/azurill/anim8.json": "fad66bc915c5048096da7c85b4a70e61a5e06244e2958dfe6997883aefd8d445",
	"assets/pokemon/anim8/blastoise/anim8.json": "4551ca21cedb620fb162ad9747da6f5dabfc1db8aba1cc3d015839eed32df4c9",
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
	"assets/pokemon/anim8/directions8.json": "9d68ae72264ccda2f6045eb27c5610c925c980ce5c5e9ab703afdde94502713b",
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
	"assets/pokemon/anim8/mimikyu/anim8.json": "970d11a0218312b8847bd1869a655fa3bb7cf8f8a4068c0c840ba5274ba567bd",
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
	"assets/pokemon/anim8/tyrogue/anim8.json": "a1142edfcb9c0ac9aac3713cbb01f5f837a4bef55a8c29270f1a327fae58051f",
	"assets/pokemon/anim8/umbreon/anim8.json": "c3ebe78723e9b6f8490644146e56abf7cdf028ccf31a9f3df1f73e43985cdf91",
	"assets/pokemon/anim8/unique_u1_directions8.json": "50d78bbf80f6b1a1d8db1ddbc59e06026596e0f9c4cde93dca200b2c711b85f9",
	"assets/pokemon/anim8/vaporeon/anim8.json": "0512ae38758069622d6d52986e7717201a76ef8a2fb8fb23f992842bf4a1c90b",
	"assets/pokemon/anim8/venusaur/anim8.json": "6b2ed74378cdb6c69c5c05ff065e5587bf3296c6be3b393dfbeb17c45506402f",
	"assets/pokemon/anim8/vibrava/anim8.json": "3a77710af2dc58eb0722a896f6da00df53fef76c13b6beda41cc62fdd0e487af",
	"assets/pokemon/anim8/wartortle/anim8.json": "aa5073a9e8420697eb4b903a72a161c8e06f0f6d8acc764edd8c7ab3e0e025b2",
	"assets/pokemon/anim8/whismur/anim8.json": "901d6fac5f191a9ebf2fd7e4cced25b98548334506520e71e56d31687c322cc4",
	"assets/pokemon/anim8/wigglytuff/anim8.json": "b1a0fafe09d7015bb4cd3497b4a4f5db4a157b5fb97d424af5d26655068ed5e8",
	"assets/pokemon/anim8/zangoose/anim8.json": "f78ff3118648ff037a26e3ceac635eb33feae26b44bad8e8ce1e0d318bb5867e",
	"assets/pokemon/anim8/zubat/anim8.json": "6f6ead3d5c7e222ecf98bc23e7e1878b81b62854dabf8fcdb02e7692c33a295e",
	"assets/portraits/CREDITS.md": "06baf74f523d6a62252c8734639bf996aa2b22929a243b563c1924e915753a97",
	"assets/roster/wave1_CREDITS.md": "dfbcc560a82a82e2ad92b9365e62dea11e0f6f637a35cc50e7426e3511330780",
	"assets/roster/wave2_CREDITS.md": "22f6b6cc48cd6f70ccb91170ad66264caf35dad555058464988b75f31be3ea29",
	"assets/ui/detail/CREDITS.md": "55121dcbba09ce9903e7fc6b5b3b4760f0faf0392e8044427be26a9554fc5147",
	"assets/unique/u1_CREDITS.md": "2a5c599629adfd2664a6052a0ef281845e9b86bdeb1f2243ad7534c3c041349b",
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
	"scripts/combat_view8.gd": "5bd446396b3112686630ca9cc39702fbf4313c5600bda917d64e4e6fccec645c",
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
	"scripts/main.gd": "6d816afdc0c4b962135431207921593a52e07708f5217bd43ad61e64941b6888",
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
	"scripts/sprite_animator8.gd": "0da8b1763e248bf5cdd6fc78058a44fd6b4a64660f6e6cd6ca291c95cd8214e0",
	"scripts/stage_timer_model.gd": "0834e7f9dede0beccf4ff6ad43450baf75cd8396dc25f57d66de997d087957eb",
	"scripts/stages_data.gd": "bec26c46c02649cf1f1f8d6646e2c37425f8292896420c69283759ea7ee8834b",
	"scripts/star_badge.gd": "68a7ca7bf4eb94ca83f619a7fc029ffd1e052a2a4659e78df7c8aa45708e4fe8",
	"scripts/synergy_model.gd": "0991b831968fb2645939c97f388cec86c835b431986549d5fc010028da85f6e0",
	"scripts/synergy_panel.gd": "37073f3aee9dba643ae4240df180cfa8fef77e85c354d21143556faf29a50907",
	"scripts/synergy_tooltip.gd": "a3812c696a6ed5f1fb660bff55565b60a918e57800028e820788994c0b6d53d2",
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
	"tests/test_directions8.gd": "58863acaa51faf2026435ceddc0ff2d3d4372c8a0436acaa253fea4a0290ff5a",
	"tests/test_eggs.gd": "9abc9a9c8e6568f75accdb739310c8e9d9e35416f72601052302c3f2a16ed8ad",
	"tests/test_emera.gd": "0a7185f00768bce5e5930a31c7666f850cde7f932ec9450bb86c4f81e7045d8e",
	"tests/test_evolutions.gd": "e8a3ff54ffd061bfeb5eb63849813f179d49918e7f157bb867c7c33e52bc204b",
	"tests/test_item_effects.gd": "d1b9adb7a853815bba54cc23f7d3595e52c6121f9e887e4eb9837500a40a22a2",
	"tests/test_items.gd": "14f4ea23f269c3a833d684726baff25746837068cc14c15bb4e73805dbb7f8e8",
	"tests/test_layout.gd": "0b24b6e3ddea95c4be0ec6d2a87f26b039242f37697198ca73f3f599426c6021",
	"tests/test_merge.gd": "432c3b2a52454444d060dbc944b65d3428df9c08d45fa4c1f55480978558d440",
	"tests/test_movement_anim.gd": "90abf8f2e4b09e0b97552b84d879647192b18ffb69f283171ed94f42d46d438d",
	"tests/test_polish2.gd": "04006f6865bf1c2201aac1336765a21756e9e63d4a88ceb91c6474fa8b6fda7f",
	"tests/test_polish3.gd": "edb2e25837db36e0d31b7d5223b244f13c0eba62062bc7d4039a81a549227355",
	"tests/test_pve.gd": "68bb290a2bd3a29e234d5e76f1d2ffba2dbbacb6f09f824e4079f8a975f4136e",
	"tests/test_roster_evolve.gd": "3671d31ca16f51d09c3eb74539e352766b26320598cb4029d5b65346a04f7d90",
	"tests/test_roster_wave1.gd": "aad1dc8f82d9d1dd033021878be4bdeba6b376c0c09fa22353133bb724bc38a0",
	"tests/test_roster_wave2.gd": "a8be4f41ddd73d654ae937d4fa7d29997d4de321d3861c7859c5b88193ff31af",
	"tests/test_shop.gd": "eecc3b405fff51ae2ef0ce475c15104a999904a06f8ff77e8a56a98bd6e944a4",
	"tests/test_synergy.gd": "3cbbfcfdcffc4aa0486a0fd62a95d9e8538ecd66ba8e3af6f6eaa94184d185b4",
	"tests/test_synergy_tooltip.gd": "d26b911e31fe3f76d06b526b1041268d4cca0f41ca7a18575897b05102e59992",
	"tests/test_timers.gd": "ba8f9d22122af3a94111f0fe00f34e3981211a6c3f4a48199f306e719792d005",
	"tests/test_ui_polish.gd": "5479fc89b721f02d5a51547cbb8c2fa60c7ecaf736e560ea0d1b4cdf4b5a6f4c",
	"tests/test_unit_detail.gd": "acf256a9b8a659c658446da91f8bab4a7b3ac353eb9d6320d84b3d5b669932d1",
	"tests/test_weather.gd": "22afeae0c4433107bb88db7dbf8ebe9ad377610823ac04545af0a551b995f3a0",
	"tools/build_unique_u1.py": "8b1c542f4b49f86883018592f64f9b0baee800fcd0e09ec684fd64a091d91ab2",
	"tools/directions8_reference.gd": "69eb7924d5f2276b709b5922879bdce90fcb1787101fe0b4d2950d8c8ed87476",
	"tools/extract_directions8.py": "0cb2bf96d432eaef9fb5807eb25fb7a4758d7227a5ab5c66379a5240e96b5f65",
	"tools/unique_u1_reference.gd": "9a8f2fb7a28d529019df0c6a9ef72b7fea263278d6ebb695e31b53071d74cc6f",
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
	"assets/pokemon": [341, "40a3b73ff2d8541a942babaacf2df657d8dec3a66ec32bc4ae23ca75d43a3005"],
	"assets/pokemon/anim/abra": [62, "c0bd51c569811558e043022ef413d63121e66f4982ab3707e11604d99693045a"],
	"assets/pokemon/anim/absol": [56, "87785642aa22d3bcd81e05f2edf7f122ec8bdc6e57e369b6a9ce1f535902ec41"],
	"assets/pokemon/anim/aerodactyl": [60, "d6f7e0e978732aa491617efca50654c876041c2d2156a0f82a534013fdc5e36a"],
	"assets/pokemon/anim/aggron": [72, "2cb0c488f9ce22dbbd26d84b81297854fea34b749f57163f27a071bcfa16eed9"],
	"assets/pokemon/anim/alakazam": [52, "83c9a0854c87a78c81d7c985242694c8e1ea4aea8d6a2b7541f239b242f76dd5"],
	"assets/pokemon/anim/ampharos": [52, "1ec378cf1215cccef6508decb1637d003d97e35944a4da16dbadf6554004c521"],
	"assets/pokemon/anim/aron": [48, "7c10df22fe568f13ecc75af65ead1309afe3403b08e61b31cc6cd416a84ec410"],
	"assets/pokemon/anim/azumarill": [62, "75f2881f2c3ab96da9a8228a9f1dc06fb5ddafc7a3f3e047a22acd251bc23760"],
	"assets/pokemon/anim/azurill": [52, "f6180b8746c7722dac7809a42c14c2ebfc216d7a475f3119ded494c3bee731da"],
	"assets/pokemon/anim/blastoise": [54, "250995b19bac35709fa016fbf669b19d38c45db2b1444241c43f9e6cef05205b"],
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
	"assets/pokemon/anim/mimikyu": [56, "3e4dd26f2b56e590f9dae0ec665bdfb0e9df0bba20005b78d7d5297b6a575b44"],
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
	"assets/pokemon/anim/tyrogue": [48, "53c4e4ff47657230f39d015830d566dcc18db65e7e2f3f16c9e9efcfdf108ccf"],
	"assets/pokemon/anim/umbreon": [46, "28ab518ef6fe1792e84c3d7b9e7fb0ba7991f6b20eaf6c1ec29ad5a880e3fa0e"],
	"assets/pokemon/anim/vaporeon": [54, "61fda9fd4c8e3038940a95a577dba656471dcbdea5ff006139e499d6dd9d1e11"],
	"assets/pokemon/anim/venusaur": [42, "c983dfae8cf012a31b7118a2139dfbe1041ec9e775d8d2c1ad9c85b32f7944c3"],
	"assets/pokemon/anim/vibrava": [56, "785e7ec25f320f630b35dde78368f9031ca1fd80ef445aaa4a97bee0cc67b790"],
	"assets/pokemon/anim/wartortle": [60, "dc300f1cdaef612df2ad5a6ba7b63c19b2e5b62e0aff28bab393c0316d9dd3b8"],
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
	"assets/pokemon/anim8/aron": [192, "78ff3c6e9c9eb0fe67e721e85df68ecffe0aefdf9e78de220dbd14701934c636"],
	"assets/pokemon/anim8/azumarill": [248, "5f53c72064172d7a8647b4e7e08fa10880ce01e81c6fbca67a8dbc52da3f4ccc"],
	"assets/pokemon/anim8/azurill": [208, "2f59b1def43137bed232800583212f70136dfd0de579e96930177858da030238"],
	"assets/pokemon/anim8/blastoise": [216, "a45d3b55a683711a46986db27790186906e043f5bbb3fbc6b777794d34e2b2a9"],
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
	"assets/pokemon/anim8/mimikyu": [224, "aac6cd231aa3bbac331f04d2a1b4338d21ff3ed0223227bda2e584a35a52a1c7"],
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
	"assets/pokemon/anim8/tyrogue": [192, "b9a7b1e2b4842789a73162f50ffdded1bc199d35b045410fccfce53f87e720f7"],
	"assets/pokemon/anim8/umbreon": [184, "771238aa67a18db2c2cbf6700460a34f6720c430c0562fedd42604eb74521eb5"],
	"assets/pokemon/anim8/vaporeon": [216, "7aeebd7db8c958d92ade5c29a37c1133b46acd02526fbc513f8540bf0236700e"],
	"assets/pokemon/anim8/venusaur": [168, "ccc8cb59dcbf427fa7b58d716c041438624e104f28c3f736355329aecb39698a"],
	"assets/pokemon/anim8/vibrava": [224, "70be801b01ad803d9e0d0daf63a86145a5939d8607f05b75d898a244699cd989"],
	"assets/pokemon/anim8/wartortle": [240, "cd5dc0109d602270d9d25847886a8447ee0b98cefa3ef8ce4063691055c9c329"],
	"assets/pokemon/anim8/whismur": [272, "63ede21b2139d74474e2895648d005fbcdea68ae7f9aba0e5801456ea8959462"],
	"assets/pokemon/anim8/wigglytuff": [216, "bb1a307c99dbb7b64529a59ab93b04e8e5c4b12104f5b1e00ab78f5ebd2ad7d7"],
	"assets/pokemon/anim8/zangoose": [248, "0d9178f74953468fb9abbf22e4f2fb052a1304c4cf5276b263ff085618651ef8"],
	"assets/pokemon/anim8/zubat": [272, "74d26c66065b39c0ae118a7acf5b5f290f95ed7f62224c9063c12c80f3f88b76"],
	"assets/portraits": [170, "e89753930e12236f2d354250532849bd72a756c64904a86bdf0af2e895ebf9b7"],
	"assets/types": [32, "12105e0af0a54566fff2d5200c32b887deab16660e67d0e1021082080c3146ed"],
	"assets/ui": [4, "4391344d947f3bafdfa847432a25b99a5a5a03fa83885541595e33bc845be7c7"],
	"assets/ui/detail": [14, "14181de3c61b65691222c6af890f815dca74a20ff73748a712ff763eee47cc97"],
	"assets/weather": [13, "703abfdd32f287b9e872c5ea2ce0e3ed17228de7608bc345ee237c898948daab"],
}

const GOLDENS = [
	"DATA order=aerodactyl,absol,farfetch_d,scyther,zangoose,bruxish,heracross,seviper,mimikyu,tyrogue,kubfu,carnivine stage=10 count=6 sell=10 stars=1",
	"SPECIES aerodactyl name=Aerodactyl dex=0142 pac_stars=3 types=ROCK,FLYING,FOSSIL pac_types=ROCK,FLYING,FOSSIL hp=200 atk=14 def=6 spdef=6 speed=67 pp=80 range=1 ability=ROCK_SLIDE/single/30",
	"SPECIES absol name=Absol dex=0359 pac_stars=3 types=DARK pac_types=WILD,DARK hp=200 atk=19 def=10 spdef=10 speed=49 pp=100 range=1 ability=NIGHT_SLASH/single/15",
	"SPECIES farfetch_d name=Farfetch'd dex=0083 pac_stars=3 types=FLYING,NORMAL pac_types=FLYING,GOURMET,NORMAL hp=200 atk=20 def=8 spdef=8 speed=0 pp=60 range=1 ability=RAZOR_WIND/single/20",
	"SPECIES scyther name=Scyther dex=0123 pac_stars=3 types=BUG,FLYING pac_types=BUG,FLYING hp=170 atk=17 def=10 spdef=10 speed=59 pp=80 range=1 ability=X_SCISSOR/single/20",
	"SPECIES zangoose name=Zangoose dex=0335 pac_stars=3 types=NORMAL pac_types=WILD,NORMAL hp=250 atk=18 def=4 spdef=4 speed=54 pp=100 range=1 ability=FACADE/single/20",
	"SPECIES bruxish name=Bruxish dex=0779 pac_stars=3 types=WATER,PSYCHIC pac_types=WATER,PSYCHIC hp=200 atk=18 def=10 spdef=10 speed=54 pp=100 range=1 ability=PSYCHIC_FANGS/single/20",
	"SPECIES heracross name=Heracross dex=0214 pac_stars=3 types=BUG,FIGHTING pac_types=BUG,FIGHTING hp=190 atk=21 def=6 spdef=6 speed=52 pp=100 range=1 ability=CLOSE_COMBAT/single/30",
	"SPECIES seviper name=Seviper dex=0336 pac_stars=3 types=POISON,MONSTER pac_types=POISON,MONSTER hp=180 atk=22 def=8 spdef=4 speed=46 pp=70 range=1 ability=VENOSHOCK/single/30",
	"SPECIES mimikyu name=Mimikyu dex=0778 pac_stars=3 types=GHOST,FAIRY,AMORPHOUS pac_types=GHOST,FAIRY,AMORPHOUS hp=180 atk=14 def=10 spdef=12 speed=56 pp=40 range=1 ability=SHADOW_SNEAK/single/25",
	"SPECIES tyrogue name=Tyrogue dex=0236 pac_stars=2 types=FIGHTING,HUMAN,BABY pac_types=FIGHTING,HUMAN,BABY hp=150 atk=11 def=6 spdef=6 speed=36 pp=100 range=1 ability=MACH_PUNCH/single/25",
	"SPECIES kubfu name=Kubfu dex=0891 pac_stars=2 types=FIGHTING,BABY pac_types=FIGHTING,BABY hp=150 atk=15 def=8 spdef=6 speed=50 pp=90 range=1 ability=MACH_PUNCH/single/25",
	"SPECIES carnivine name=Carnivine dex=0455 pac_stars=3 types=MONSTER,GRASS,FLORA pac_types=MONSTER,GRASS,FLORA hp=180 atk=21 def=6 spdef=6 speed=40 pp=100 range=2 ability=POWER_WHIP/single/69",
	"ART aerodactyl walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:13/13/13/13/13/13/13/13 ability=Attack:oriented:13/13/13/13/13/13/13/13 anim_files=60 anim_digest=d6f7e0e97873 anim8_files=240 anim8_digest=3412da93d682",
	"ART absol walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=QuickStrike:oriented:11/11/11/11/11/11/11/11 ability=SpAttack:oriented:13/13/13/13/13/13/13/13 anim_files=56 anim_digest=87785642aa22 anim8_files=224 anim8_digest=caabf502d78f",
	"ART farfetch_d walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:13/13/13/13/13/13/13/13 ability=Attack:oriented:10/10/10/10/10/10/10/10 anim_files=54 anim_digest=0ef5734d1d6d anim8_files=216 anim8_digest=caf8554cf0ce",
	"ART scyther walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Slice:oriented:13/13/13/13/13/13/13/13 anim_files=54 anim_digest=61e6152047c1 anim8_files=216 anim8_digest=6399473743e7",
	"ART zangoose walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=MultiScratch:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:13/13/13/13/13/13/13/13 anim_files=62 anim_digest=c7287accc7af anim8_files=248 anim8_digest=0d9178f74953",
	"ART bruxish walk=Walk:oriented:12/12/12/12/12/12/12/12 attack=Bite:oriented:12/12/12/12/12/12/12/12 ability=Shoot:oriented:11/11/11/11/11/11/11/11 anim_files=70 anim_digest=1656b8f2af94 anim8_files=280 anim8_digest=6cc58245b684",
	"ART heracross walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:14/14/14/14/14/14/14/14 ability=Slam:oriented:13/13/13/13/13/13/13/13 anim_files=62 anim_digest=fcd573be4e98 anim8_files=248 anim8_digest=d7ab4fd4a614",
	"ART seviper walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Bite:oriented:12/12/12/12/12/12/12/12 ability=Shoot:oriented:11/11/11/11/11/11/11/11 anim_files=54 anim_digest=32bbdea79260 anim8_files=216 anim8_digest=5a0daa7914ec",
	"ART mimikyu walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Strike:oriented:13/13/13/13/13/13/13/13 ability=Shoot:oriented:11/11/11/11/11/11/11/11 anim_files=56 anim_digest=3e4dd26f2b56 anim8_files=224 anim8_digest=aac6cd231aa3",
	"ART tyrogue walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Attack:oriented:10/10/10/10/10/10/10/10 anim_files=48 anim_digest=53c4e4ff4765 anim8_files=192 anim8_digest=b9a7b1e2b484",
	"ART kubfu walk=Walk:oriented:4/4/4/4/4/4/4/4 attack=Attack:oriented:10/10/10/10/10/10/10/10 ability=Strike:oriented:9/9/9/9/9/9/9/9 anim_files=46 anim_digest=48aded9b9404 anim8_files=184 anim8_digest=f6357c3f17d6",
	"ART carnivine walk=Walk:oriented:9/9/9/9/9/9/9/9 attack=Attack:oriented:14/14/14/14/14/14/14/14 ability=Shoot:oriented:12/12/12/12/12/12/12/12 anim_files=70 anim_digest=f2c0aba939c1 anim8_files=280 anim8_digest=57807079a35f",
	"ART_TOTAL forms=12 anim8_frames=2768 updown_same=692 updown_differ=0",
	"MANIFEST forms=166 anim8_dirs=166 u1_listed=12",
	"FRAME aerodactyl down idle=aerodactyl.png#0 walk=anim8/aerodactyl/walk_down_1.png#1 attack=anim8/aerodactyl/attack_down_2.png#2 ability=anim8/aerodactyl/ability_down_2.png#2",
	"FRAME aerodactyl downright idle=anim8/aerodactyl/walk_downright_0.png#0 walk=anim8/aerodactyl/walk_downright_1.png#1 attack=anim8/aerodactyl/attack_downright_2.png#2 ability=anim8/aerodactyl/ability_downright_2.png#2",
	"FRAME aerodactyl right idle=anim8/aerodactyl/walk_right_0.png#0 walk=anim8/aerodactyl/walk_right_1.png#1 attack=anim8/aerodactyl/attack_right_2.png#2 ability=anim8/aerodactyl/ability_right_2.png#2",
	"FRAME aerodactyl upright idle=anim8/aerodactyl/walk_upright_0.png#0 walk=anim8/aerodactyl/walk_upright_1.png#1 attack=anim8/aerodactyl/attack_upright_2.png#2 ability=anim8/aerodactyl/ability_upright_2.png#2",
	"FRAME aerodactyl up idle=anim8/aerodactyl/walk_up_0.png#0 walk=anim8/aerodactyl/walk_up_1.png#1 attack=anim8/aerodactyl/attack_up_2.png#2 ability=anim8/aerodactyl/ability_up_2.png#2",
	"FRAME aerodactyl upleft idle=anim8/aerodactyl/walk_upleft_0.png#0 walk=anim8/aerodactyl/walk_upleft_1.png#1 attack=anim8/aerodactyl/attack_upleft_2.png#2 ability=anim8/aerodactyl/ability_upleft_2.png#2",
	"FRAME aerodactyl left idle=anim8/aerodactyl/walk_left_0.png#0 walk=anim8/aerodactyl/walk_left_1.png#1 attack=anim8/aerodactyl/attack_left_2.png#2 ability=anim8/aerodactyl/ability_left_2.png#2",
	"FRAME aerodactyl downleft idle=anim8/aerodactyl/walk_downleft_0.png#0 walk=anim8/aerodactyl/walk_downleft_1.png#1 attack=anim8/aerodactyl/attack_downleft_2.png#2 ability=anim8/aerodactyl/ability_downleft_2.png#2",
	"FRAME absol down idle=absol.png#0 walk=anim8/absol/walk_down_1.png#1 attack=anim8/absol/attack_down_1.png#1 ability=anim8/absol/ability_down_2.png#2",
	"FRAME absol downright idle=anim8/absol/walk_downright_0.png#0 walk=anim8/absol/walk_downright_1.png#1 attack=anim8/absol/attack_downright_1.png#1 ability=anim8/absol/ability_downright_2.png#2",
	"FRAME absol right idle=anim8/absol/walk_right_0.png#0 walk=anim8/absol/walk_right_1.png#1 attack=anim8/absol/attack_right_1.png#1 ability=anim8/absol/ability_right_2.png#2",
	"FRAME absol upright idle=anim8/absol/walk_upright_0.png#0 walk=anim8/absol/walk_upright_1.png#1 attack=anim8/absol/attack_upright_1.png#1 ability=anim8/absol/ability_upright_2.png#2",
	"FRAME absol up idle=anim8/absol/walk_up_0.png#0 walk=anim8/absol/walk_up_1.png#1 attack=anim8/absol/attack_up_1.png#1 ability=anim8/absol/ability_up_2.png#2",
	"FRAME absol upleft idle=anim8/absol/walk_upleft_0.png#0 walk=anim8/absol/walk_upleft_1.png#1 attack=anim8/absol/attack_upleft_1.png#1 ability=anim8/absol/ability_upleft_2.png#2",
	"FRAME absol left idle=anim8/absol/walk_left_0.png#0 walk=anim8/absol/walk_left_1.png#1 attack=anim8/absol/attack_left_1.png#1 ability=anim8/absol/ability_left_2.png#2",
	"FRAME absol downleft idle=anim8/absol/walk_downleft_0.png#0 walk=anim8/absol/walk_downleft_1.png#1 attack=anim8/absol/attack_downleft_1.png#1 ability=anim8/absol/ability_downleft_2.png#2",
	"FRAME farfetch_d down idle=farfetch_d.png#0 walk=anim8/farfetch_d/walk_down_1.png#1 attack=anim8/farfetch_d/attack_down_2.png#2 ability=anim8/farfetch_d/ability_down_1.png#1",
	"FRAME farfetch_d downright idle=anim8/farfetch_d/walk_downright_0.png#0 walk=anim8/farfetch_d/walk_downright_1.png#1 attack=anim8/farfetch_d/attack_downright_2.png#2 ability=anim8/farfetch_d/ability_downright_1.png#1",
	"FRAME farfetch_d right idle=anim8/farfetch_d/walk_right_0.png#0 walk=anim8/farfetch_d/walk_right_1.png#1 attack=anim8/farfetch_d/attack_right_2.png#2 ability=anim8/farfetch_d/ability_right_1.png#1",
	"FRAME farfetch_d upright idle=anim8/farfetch_d/walk_upright_0.png#0 walk=anim8/farfetch_d/walk_upright_1.png#1 attack=anim8/farfetch_d/attack_upright_2.png#2 ability=anim8/farfetch_d/ability_upright_1.png#1",
	"FRAME farfetch_d up idle=anim8/farfetch_d/walk_up_0.png#0 walk=anim8/farfetch_d/walk_up_1.png#1 attack=anim8/farfetch_d/attack_up_2.png#2 ability=anim8/farfetch_d/ability_up_1.png#1",
	"FRAME farfetch_d upleft idle=anim8/farfetch_d/walk_upleft_0.png#0 walk=anim8/farfetch_d/walk_upleft_1.png#1 attack=anim8/farfetch_d/attack_upleft_2.png#2 ability=anim8/farfetch_d/ability_upleft_1.png#1",
	"FRAME farfetch_d left idle=anim8/farfetch_d/walk_left_0.png#0 walk=anim8/farfetch_d/walk_left_1.png#1 attack=anim8/farfetch_d/attack_left_2.png#2 ability=anim8/farfetch_d/ability_left_1.png#1",
	"FRAME farfetch_d downleft idle=anim8/farfetch_d/walk_downleft_0.png#0 walk=anim8/farfetch_d/walk_downleft_1.png#1 attack=anim8/farfetch_d/attack_downleft_2.png#2 ability=anim8/farfetch_d/ability_downleft_1.png#1",
	"FRAME scyther down idle=scyther.png#0 walk=anim8/scyther/walk_down_1.png#1 attack=anim8/scyther/attack_down_1.png#1 ability=anim8/scyther/ability_down_2.png#2",
	"FRAME scyther downright idle=anim8/scyther/walk_downright_0.png#0 walk=anim8/scyther/walk_downright_1.png#1 attack=anim8/scyther/attack_downright_1.png#1 ability=anim8/scyther/ability_downright_2.png#2",
	"FRAME scyther right idle=anim8/scyther/walk_right_0.png#0 walk=anim8/scyther/walk_right_1.png#1 attack=anim8/scyther/attack_right_1.png#1 ability=anim8/scyther/ability_right_2.png#2",
	"FRAME scyther upright idle=anim8/scyther/walk_upright_0.png#0 walk=anim8/scyther/walk_upright_1.png#1 attack=anim8/scyther/attack_upright_1.png#1 ability=anim8/scyther/ability_upright_2.png#2",
	"FRAME scyther up idle=anim8/scyther/walk_up_0.png#0 walk=anim8/scyther/walk_up_1.png#1 attack=anim8/scyther/attack_up_1.png#1 ability=anim8/scyther/ability_up_2.png#2",
	"FRAME scyther upleft idle=anim8/scyther/walk_upleft_0.png#0 walk=anim8/scyther/walk_upleft_1.png#1 attack=anim8/scyther/attack_upleft_1.png#1 ability=anim8/scyther/ability_upleft_2.png#2",
	"FRAME scyther left idle=anim8/scyther/walk_left_0.png#0 walk=anim8/scyther/walk_left_1.png#1 attack=anim8/scyther/attack_left_1.png#1 ability=anim8/scyther/ability_left_2.png#2",
	"FRAME scyther downleft idle=anim8/scyther/walk_downleft_0.png#0 walk=anim8/scyther/walk_downleft_1.png#1 attack=anim8/scyther/attack_downleft_1.png#1 ability=anim8/scyther/ability_downleft_2.png#2",
	"FRAME zangoose down idle=zangoose.png#0 walk=anim8/zangoose/walk_down_1.png#1 attack=anim8/zangoose/attack_down_1.png#1 ability=anim8/zangoose/ability_down_2.png#2",
	"FRAME zangoose downright idle=anim8/zangoose/walk_downright_0.png#0 walk=anim8/zangoose/walk_downright_1.png#1 attack=anim8/zangoose/attack_downright_1.png#1 ability=anim8/zangoose/ability_downright_2.png#2",
	"FRAME zangoose right idle=anim8/zangoose/walk_right_0.png#0 walk=anim8/zangoose/walk_right_1.png#1 attack=anim8/zangoose/attack_right_1.png#1 ability=anim8/zangoose/ability_right_2.png#2",
	"FRAME zangoose upright idle=anim8/zangoose/walk_upright_0.png#0 walk=anim8/zangoose/walk_upright_1.png#1 attack=anim8/zangoose/attack_upright_1.png#1 ability=anim8/zangoose/ability_upright_2.png#2",
	"FRAME zangoose up idle=anim8/zangoose/walk_up_0.png#0 walk=anim8/zangoose/walk_up_1.png#1 attack=anim8/zangoose/attack_up_1.png#1 ability=anim8/zangoose/ability_up_2.png#2",
	"FRAME zangoose upleft idle=anim8/zangoose/walk_upleft_0.png#0 walk=anim8/zangoose/walk_upleft_1.png#1 attack=anim8/zangoose/attack_upleft_1.png#1 ability=anim8/zangoose/ability_upleft_2.png#2",
	"FRAME zangoose left idle=anim8/zangoose/walk_left_0.png#0 walk=anim8/zangoose/walk_left_1.png#1 attack=anim8/zangoose/attack_left_1.png#1 ability=anim8/zangoose/ability_left_2.png#2",
	"FRAME zangoose downleft idle=anim8/zangoose/walk_downleft_0.png#0 walk=anim8/zangoose/walk_downleft_1.png#1 attack=anim8/zangoose/attack_downleft_1.png#1 ability=anim8/zangoose/ability_downleft_2.png#2",
	"FRAME bruxish down idle=bruxish.png#0 walk=anim8/bruxish/walk_down_4.png#4 attack=anim8/bruxish/attack_down_1.png#1 ability=anim8/bruxish/ability_down_1.png#1",
	"FRAME bruxish downright idle=anim8/bruxish/walk_downright_0.png#0 walk=anim8/bruxish/walk_downright_4.png#4 attack=anim8/bruxish/attack_downright_1.png#1 ability=anim8/bruxish/ability_downright_1.png#1",
	"FRAME bruxish right idle=anim8/bruxish/walk_right_0.png#0 walk=anim8/bruxish/walk_right_4.png#4 attack=anim8/bruxish/attack_right_1.png#1 ability=anim8/bruxish/ability_right_1.png#1",
	"FRAME bruxish upright idle=anim8/bruxish/walk_upright_0.png#0 walk=anim8/bruxish/walk_upright_4.png#4 attack=anim8/bruxish/attack_upright_1.png#1 ability=anim8/bruxish/ability_upright_1.png#1",
	"FRAME bruxish up idle=anim8/bruxish/walk_up_0.png#0 walk=anim8/bruxish/walk_up_4.png#4 attack=anim8/bruxish/attack_up_1.png#1 ability=anim8/bruxish/ability_up_1.png#1",
	"FRAME bruxish upleft idle=anim8/bruxish/walk_upleft_0.png#0 walk=anim8/bruxish/walk_upleft_4.png#4 attack=anim8/bruxish/attack_upleft_1.png#1 ability=anim8/bruxish/ability_upleft_1.png#1",
	"FRAME bruxish left idle=anim8/bruxish/walk_left_0.png#0 walk=anim8/bruxish/walk_left_4.png#4 attack=anim8/bruxish/attack_left_1.png#1 ability=anim8/bruxish/ability_left_1.png#1",
	"FRAME bruxish downleft idle=anim8/bruxish/walk_downleft_0.png#0 walk=anim8/bruxish/walk_downleft_4.png#4 attack=anim8/bruxish/attack_downleft_1.png#1 ability=anim8/bruxish/ability_downleft_1.png#1",
	"FRAME heracross down idle=heracross.png#0 walk=anim8/heracross/walk_down_1.png#1 attack=anim8/heracross/attack_down_2.png#2 ability=anim8/heracross/ability_down_2.png#2",
	"FRAME heracross downright idle=anim8/heracross/walk_downright_0.png#0 walk=anim8/heracross/walk_downright_1.png#1 attack=anim8/heracross/attack_downright_2.png#2 ability=anim8/heracross/ability_downright_2.png#2",
	"FRAME heracross right idle=anim8/heracross/walk_right_0.png#0 walk=anim8/heracross/walk_right_1.png#1 attack=anim8/heracross/attack_right_2.png#2 ability=anim8/heracross/ability_right_2.png#2",
	"FRAME heracross upright idle=anim8/heracross/walk_upright_0.png#0 walk=anim8/heracross/walk_upright_1.png#1 attack=anim8/heracross/attack_upright_2.png#2 ability=anim8/heracross/ability_upright_2.png#2",
	"FRAME heracross up idle=anim8/heracross/walk_up_0.png#0 walk=anim8/heracross/walk_up_1.png#1 attack=anim8/heracross/attack_up_2.png#2 ability=anim8/heracross/ability_up_2.png#2",
	"FRAME heracross upleft idle=anim8/heracross/walk_upleft_0.png#0 walk=anim8/heracross/walk_upleft_1.png#1 attack=anim8/heracross/attack_upleft_2.png#2 ability=anim8/heracross/ability_upleft_2.png#2",
	"FRAME heracross left idle=anim8/heracross/walk_left_0.png#0 walk=anim8/heracross/walk_left_1.png#1 attack=anim8/heracross/attack_left_2.png#2 ability=anim8/heracross/ability_left_2.png#2",
	"FRAME heracross downleft idle=anim8/heracross/walk_downleft_0.png#0 walk=anim8/heracross/walk_downleft_1.png#1 attack=anim8/heracross/attack_downleft_2.png#2 ability=anim8/heracross/ability_downleft_2.png#2",
	"FRAME seviper down idle=seviper.png#0 walk=anim8/seviper/walk_down_1.png#1 attack=anim8/seviper/attack_down_2.png#2 ability=anim8/seviper/ability_down_1.png#1",
	"FRAME seviper downright idle=anim8/seviper/walk_downright_0.png#0 walk=anim8/seviper/walk_downright_1.png#1 attack=anim8/seviper/attack_downright_2.png#2 ability=anim8/seviper/ability_downright_1.png#1",
	"FRAME seviper right idle=anim8/seviper/walk_right_0.png#0 walk=anim8/seviper/walk_right_1.png#1 attack=anim8/seviper/attack_right_2.png#2 ability=anim8/seviper/ability_right_1.png#1",
	"FRAME seviper upright idle=anim8/seviper/walk_upright_0.png#0 walk=anim8/seviper/walk_upright_1.png#1 attack=anim8/seviper/attack_upright_2.png#2 ability=anim8/seviper/ability_upright_1.png#1",
	"FRAME seviper up idle=anim8/seviper/walk_up_0.png#0 walk=anim8/seviper/walk_up_1.png#1 attack=anim8/seviper/attack_up_2.png#2 ability=anim8/seviper/ability_up_1.png#1",
	"FRAME seviper upleft idle=anim8/seviper/walk_upleft_0.png#0 walk=anim8/seviper/walk_upleft_1.png#1 attack=anim8/seviper/attack_upleft_2.png#2 ability=anim8/seviper/ability_upleft_1.png#1",
	"FRAME seviper left idle=anim8/seviper/walk_left_0.png#0 walk=anim8/seviper/walk_left_1.png#1 attack=anim8/seviper/attack_left_2.png#2 ability=anim8/seviper/ability_left_1.png#1",
	"FRAME seviper downleft idle=anim8/seviper/walk_downleft_0.png#0 walk=anim8/seviper/walk_downleft_1.png#1 attack=anim8/seviper/attack_downleft_2.png#2 ability=anim8/seviper/ability_downleft_1.png#1",
	"FRAME mimikyu down idle=mimikyu.png#0 walk=anim8/mimikyu/walk_down_1.png#1 attack=anim8/mimikyu/attack_down_2.png#2 ability=anim8/mimikyu/ability_down_1.png#1",
	"FRAME mimikyu downright idle=anim8/mimikyu/walk_downright_0.png#0 walk=anim8/mimikyu/walk_downright_1.png#1 attack=anim8/mimikyu/attack_downright_2.png#2 ability=anim8/mimikyu/ability_downright_1.png#1",
	"FRAME mimikyu right idle=anim8/mimikyu/walk_right_0.png#0 walk=anim8/mimikyu/walk_right_1.png#1 attack=anim8/mimikyu/attack_right_2.png#2 ability=anim8/mimikyu/ability_right_1.png#1",
	"FRAME mimikyu upright idle=anim8/mimikyu/walk_upright_0.png#0 walk=anim8/mimikyu/walk_upright_1.png#1 attack=anim8/mimikyu/attack_upright_2.png#2 ability=anim8/mimikyu/ability_upright_1.png#1",
	"FRAME mimikyu up idle=anim8/mimikyu/walk_up_0.png#0 walk=anim8/mimikyu/walk_up_1.png#1 attack=anim8/mimikyu/attack_up_2.png#2 ability=anim8/mimikyu/ability_up_1.png#1",
	"FRAME mimikyu upleft idle=anim8/mimikyu/walk_upleft_0.png#0 walk=anim8/mimikyu/walk_upleft_1.png#1 attack=anim8/mimikyu/attack_upleft_2.png#2 ability=anim8/mimikyu/ability_upleft_1.png#1",
	"FRAME mimikyu left idle=anim8/mimikyu/walk_left_0.png#0 walk=anim8/mimikyu/walk_left_1.png#1 attack=anim8/mimikyu/attack_left_2.png#2 ability=anim8/mimikyu/ability_left_1.png#1",
	"FRAME mimikyu downleft idle=anim8/mimikyu/walk_downleft_0.png#0 walk=anim8/mimikyu/walk_downleft_1.png#1 attack=anim8/mimikyu/attack_downleft_2.png#2 ability=anim8/mimikyu/ability_downleft_1.png#1",
	"FRAME tyrogue down idle=tyrogue.png#0 walk=anim8/tyrogue/walk_down_1.png#1 attack=anim8/tyrogue/attack_down_1.png#1 ability=anim8/tyrogue/ability_down_1.png#1",
	"FRAME tyrogue downright idle=anim8/tyrogue/walk_downright_0.png#0 walk=anim8/tyrogue/walk_downright_1.png#1 attack=anim8/tyrogue/attack_downright_1.png#1 ability=anim8/tyrogue/ability_downright_1.png#1",
	"FRAME tyrogue right idle=anim8/tyrogue/walk_right_0.png#0 walk=anim8/tyrogue/walk_right_1.png#1 attack=anim8/tyrogue/attack_right_1.png#1 ability=anim8/tyrogue/ability_right_1.png#1",
	"FRAME tyrogue upright idle=anim8/tyrogue/walk_upright_0.png#0 walk=anim8/tyrogue/walk_upright_1.png#1 attack=anim8/tyrogue/attack_upright_1.png#1 ability=anim8/tyrogue/ability_upright_1.png#1",
	"FRAME tyrogue up idle=anim8/tyrogue/walk_up_0.png#0 walk=anim8/tyrogue/walk_up_1.png#1 attack=anim8/tyrogue/attack_up_1.png#1 ability=anim8/tyrogue/ability_up_1.png#1",
	"FRAME tyrogue upleft idle=anim8/tyrogue/walk_upleft_0.png#0 walk=anim8/tyrogue/walk_upleft_1.png#1 attack=anim8/tyrogue/attack_upleft_1.png#1 ability=anim8/tyrogue/ability_upleft_1.png#1",
	"FRAME tyrogue left idle=anim8/tyrogue/walk_left_0.png#0 walk=anim8/tyrogue/walk_left_1.png#1 attack=anim8/tyrogue/attack_left_1.png#1 ability=anim8/tyrogue/ability_left_1.png#1",
	"FRAME tyrogue downleft idle=anim8/tyrogue/walk_downleft_0.png#0 walk=anim8/tyrogue/walk_downleft_1.png#1 attack=anim8/tyrogue/attack_downleft_1.png#1 ability=anim8/tyrogue/ability_downleft_1.png#1",
	"FRAME kubfu down idle=kubfu.png#0 walk=anim8/kubfu/walk_down_1.png#1 attack=anim8/kubfu/attack_down_1.png#1 ability=anim8/kubfu/ability_down_1.png#1",
	"FRAME kubfu downright idle=anim8/kubfu/walk_downright_0.png#0 walk=anim8/kubfu/walk_downright_1.png#1 attack=anim8/kubfu/attack_downright_1.png#1 ability=anim8/kubfu/ability_downright_1.png#1",
	"FRAME kubfu right idle=anim8/kubfu/walk_right_0.png#0 walk=anim8/kubfu/walk_right_1.png#1 attack=anim8/kubfu/attack_right_1.png#1 ability=anim8/kubfu/ability_right_1.png#1",
	"FRAME kubfu upright idle=anim8/kubfu/walk_upright_0.png#0 walk=anim8/kubfu/walk_upright_1.png#1 attack=anim8/kubfu/attack_upright_1.png#1 ability=anim8/kubfu/ability_upright_1.png#1",
	"FRAME kubfu up idle=anim8/kubfu/walk_up_0.png#0 walk=anim8/kubfu/walk_up_1.png#1 attack=anim8/kubfu/attack_up_1.png#1 ability=anim8/kubfu/ability_up_1.png#1",
	"FRAME kubfu upleft idle=anim8/kubfu/walk_upleft_0.png#0 walk=anim8/kubfu/walk_upleft_1.png#1 attack=anim8/kubfu/attack_upleft_1.png#1 ability=anim8/kubfu/ability_upleft_1.png#1",
	"FRAME kubfu left idle=anim8/kubfu/walk_left_0.png#0 walk=anim8/kubfu/walk_left_1.png#1 attack=anim8/kubfu/attack_left_1.png#1 ability=anim8/kubfu/ability_left_1.png#1",
	"FRAME kubfu downleft idle=anim8/kubfu/walk_downleft_0.png#0 walk=anim8/kubfu/walk_downleft_1.png#1 attack=anim8/kubfu/attack_downleft_1.png#1 ability=anim8/kubfu/ability_downleft_1.png#1",
	"FRAME carnivine down idle=carnivine.png#0 walk=anim8/carnivine/walk_down_3.png#3 attack=anim8/carnivine/attack_down_2.png#2 ability=anim8/carnivine/ability_down_2.png#2",
	"FRAME carnivine downright idle=anim8/carnivine/walk_downright_0.png#0 walk=anim8/carnivine/walk_downright_3.png#3 attack=anim8/carnivine/attack_downright_2.png#2 ability=anim8/carnivine/ability_downright_2.png#2",
	"FRAME carnivine right idle=anim8/carnivine/walk_right_0.png#0 walk=anim8/carnivine/walk_right_3.png#3 attack=anim8/carnivine/attack_right_2.png#2 ability=anim8/carnivine/ability_right_2.png#2",
	"FRAME carnivine upright idle=anim8/carnivine/walk_upright_0.png#0 walk=anim8/carnivine/walk_upright_3.png#3 attack=anim8/carnivine/attack_upright_2.png#2 ability=anim8/carnivine/ability_upright_2.png#2",
	"FRAME carnivine up idle=anim8/carnivine/walk_up_0.png#0 walk=anim8/carnivine/walk_up_3.png#3 attack=anim8/carnivine/attack_up_2.png#2 ability=anim8/carnivine/ability_up_2.png#2",
	"FRAME carnivine upleft idle=anim8/carnivine/walk_upleft_0.png#0 walk=anim8/carnivine/walk_upleft_3.png#3 attack=anim8/carnivine/attack_upleft_2.png#2 ability=anim8/carnivine/ability_upleft_2.png#2",
	"FRAME carnivine left idle=anim8/carnivine/walk_left_0.png#0 walk=anim8/carnivine/walk_left_3.png#3 attack=anim8/carnivine/attack_left_2.png#2 ability=anim8/carnivine/ability_left_2.png#2",
	"FRAME carnivine downleft idle=anim8/carnivine/walk_downleft_0.png#0 walk=anim8/carnivine/walk_downleft_3.png#3 attack=anim8/carnivine/attack_downleft_2.png#2 ability=anim8/carnivine/ability_downleft_2.png#2",
	"FRAME_TOTAL from_anim8=288 other=0",
	"LEGACY walk frames from anim/=24",
	"PROPS seed=1 symbols=[] -> [tyrogue,heracross,carnivine,zangoose,absol,aerodactyl]",
	"PROPS seed=1 symbols=[BUG,FLYING] -> [heracross,aerodactyl,carnivine,bruxish,farfetch_d,absol]",
	"PROPS seed=1 symbols=[FIGHTING,HUMAN,FOSSIL] -> [heracross,tyrogue,aerodactyl,absol,mimikyu,scyther]",
	"PROPS seed=1 symbols=[WILD,ELECTRIC,BABY] -> [tyrogue,heracross,kubfu,zangoose,bruxish,mimikyu]",
	"PROPS seed=1 symbols=[WATER,PSYCHIC,FAIRY] -> [bruxish,heracross,mimikyu,aerodactyl,tyrogue,farfetch_d]",
	"PROPS seed=1 symbols=[ROCK,GHOST,NORMAL,DARK,BUG,FIRE,GRASS] -> [carnivine,aerodactyl,heracross,mimikyu,zangoose,scyther]",
	"PROPS seed=2 symbols=[] -> [kubfu,seviper,tyrogue,farfetch_d,heracross,absol]",
	"PROPS seed=2 symbols=[BUG,FLYING] -> [scyther,farfetch_d,kubfu,zangoose,mimikyu,absol]",
	"PROPS seed=2 symbols=[FIGHTING,HUMAN,FOSSIL] -> [tyrogue,seviper,aerodactyl,zangoose,heracross,absol]",
	"PROPS seed=2 symbols=[WILD,ELECTRIC,BABY] -> [kubfu,seviper,tyrogue,scyther,bruxish,aerodactyl]",
	"PROPS seed=2 symbols=[WATER,PSYCHIC,FAIRY] -> [bruxish,scyther,mimikyu,zangoose,farfetch_d,seviper]",
	"PROPS seed=2 symbols=[ROCK,GHOST,NORMAL,DARK,BUG,FIRE,GRASS] -> [farfetch_d,scyther,aerodactyl,heracross,absol,mimikyu]",
	"PROPS seed=7 symbols=[] -> [carnivine,scyther,tyrogue,kubfu,mimikyu,absol]",
	"PROPS seed=7 symbols=[BUG,FLYING] -> [heracross,farfetch_d,kubfu,carnivine,tyrogue,absol]",
	"PROPS seed=7 symbols=[FIGHTING,HUMAN,FOSSIL] -> [kubfu,tyrogue,aerodactyl,farfetch_d,heracross,scyther]",
	"PROPS seed=7 symbols=[WILD,ELECTRIC,BABY] -> [carnivine,scyther,tyrogue,kubfu,mimikyu,absol]",
	"PROPS seed=7 symbols=[WATER,PSYCHIC,FAIRY] -> [bruxish,scyther,mimikyu,absol,seviper,farfetch_d]",
	"PROPS seed=7 symbols=[ROCK,GHOST,NORMAL,DARK,BUG,FIRE,GRASS] -> [scyther,mimikyu,tyrogue,zangoose,aerodactyl,carnivine]",
	"MODEL picks=1 history=1 done=[10]",
	"GATE mode=-1 on=false model=false panel=false detail_unique=false",
	"GATE mode=0 on=false model=false panel=false detail_unique=false",
	"GATE mode=1 on=true model=true panel=true detail_unique=true",
	"FLOW d8=0 area=amp_plains symbols=[WILD,ELECTRIC,BABY] open=true offers=[tyrogue,heracross,kubfu,zangoose,bruxish,mimikyu] panel=true",
	"FLOW d8=0 picked=kubfu bench=[kubfu:Kubfu:Unique:1@7,0] open=false",
	"COMBAT d8=0 kubfu stars=1 hp=150 atk=15 def=8 spdef=6 speed=50 range=1 pp=90 ability=MACH_PUNCH/25 types=FIGHTING,BABY",
	"VIEW d8=0 view8=false",
	"SELL d8=0 kubfu gold 5 -> 15",
	"FLOW d8=1 area=amp_plains symbols=[WILD,ELECTRIC,BABY] open=true offers=[tyrogue,heracross,kubfu,zangoose,bruxish,mimikyu] panel=true",
	"FLOW d8=1 picked=kubfu bench=[kubfu:Kubfu:Unique:1@7,0] open=false",
	"COMBAT d8=1 kubfu stars=1 hp=150 atk=15 def=8 spdef=6 speed=50 range=1 pp=90 ability=MACH_PUNCH/25 types=FIGHTING,BABY",
	"VIEW d8=1 view8=true",
	"FACING d8=1 kubfu facing=upright state=idle",
	"SELL d8=1 kubfu gold 5 -> 15",
	"FORCED offers=[heracross,scyther,kubfu,bruxish,seviper,tyrogue] picked=tyrogue reason=forced bench=[tyrogue:Tyrogue:Unique:1@7,0]",
	"PENDING picked=zangoose pending=[zangoose]",
	"PENDING after_free bench=[zangoose:Zangoose:Unique:1@7,0] pending=[]",
	"DETAIL aerodactyl name=Aerodactyl rarity=Unique hp=200 types=ROCK,FLYING,FOSSIL ability=Rock Slide",
	"DETAIL absol name=Absol rarity=Unique hp=200 types=DARK ability=Night Slash",
	"DETAIL farfetch_d name=Farfetch'd rarity=Unique hp=200 types=FLYING,NORMAL ability=Razor Wind",
	"DETAIL scyther name=Scyther rarity=Unique hp=170 types=BUG,FLYING ability=X Scissor",
	"DETAIL zangoose name=Zangoose rarity=Unique hp=250 types=NORMAL ability=Facade",
	"DETAIL bruxish name=Bruxish rarity=Unique hp=200 types=WATER,PSYCHIC ability=Psychic Fangs",
	"DETAIL heracross name=Heracross rarity=Unique hp=190 types=BUG,FIGHTING ability=Close Combat",
	"DETAIL seviper name=Seviper rarity=Unique hp=180 types=POISON,MONSTER ability=Venoshock",
	"DETAIL mimikyu name=Mimikyu rarity=Unique hp=180 types=GHOST,FAIRY,AMORPHOUS ability=Shadow Sneak",
	"DETAIL tyrogue name=Tyrogue rarity=Unique hp=150 types=FIGHTING,HUMAN,BABY ability=Mach Punch",
	"DETAIL kubfu name=Kubfu rarity=Unique hp=150 types=FIGHTING,BABY ability=Mach Punch",
	"DETAIL carnivine name=Carnivine rarity=Unique hp=180 types=MONSTER,GRASS,FLORA ability=Power Whip",
	"REFERENCE fails=0",
]

const DIRS: Array[String] = ["down", "downright", "right", "upright", "up", "upleft", "left", "downleft"]
const CLIPS: Array[String] = ["walk", "attack", "ability"]
const U1: Array[String] = ["aerodactyl", "absol", "farfetch_d", "scyther", "zangoose", "bruxish", "heracross", "seviper", "mimikyu", "tyrogue", "kubfu", "carnivine"]
var passed: int = 0
var failed: int = 0
var golden_index: int = 0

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
	check(PINS.size() == 446, "446 file pins")
	check(FOLDER_PINS.size() == 297, "297 folder pins")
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

func _ints(a: Array) -> String:
	var parts: Array[String] = []
	for v in a:
		parts.append(str(int(v)))
	return "/".join(parts)

func _strs(a: Array) -> String:
	var parts: Array[String] = []
	for v in a:
		parts.append(str(v))
	return ",".join(parts)

func _new_main(mode: int, d8: int = 0):
	var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.unique_mode = mode
	main.directions8_mode = d8
	root.add_child(main)
	main.set_process(false)
	await settle()
	return main

func _to_round10_pick(main, offer_index: int) -> void:
	if main.area.is_open():
		main.area.pick_offer(0)
	await settle(1)
	if main.area.starter_pending:
		main.area.pick_starter(0)
	await settle(1)
	main.economy.round_number = 10
	main.area.begin_selection(10)
	await settle(1)
	main.area.pick_offer(offer_index)
	await settle(1)

func _bench(main) -> String:
	var parts: Array[String] = []
	var ids: Array = main.board.model.units.keys()
	for id in ids:
		var u: UnitData = main.board.model.units[id]
		if UniqueData.has_species(main.unique_config, str(id).split("#")[0]):
			parts.append("%s:%s:%s:%d@%d,%d" % [str(id), u.unit_name, u.rarity, u.stars, u.position_x, u.position_y])
	return ",".join(parts)

func _num_eq(a: Variant, b: Variant) -> bool:
	return (a is int or a is float) and (b is int or b is float) and float(a) == float(b)

func _run() -> void:
	root.size = Vector2i(1920, 1080)
	await process_frame
	_check_pins()
	var c: Dictionary = UniqueData.load_config()
	check(not c.is_empty(), "data/unique/u1.json loads and validates")
	if c.is_empty():
		print("RESULT: %d passed, %d failed" % [passed, failed])
		quit(1)
		return
	var order: Array[String] = UniqueData.order(c)
	check(order == U1, "U1 order lists the 12 species")
	_check_data_contract(c)
	_gold("DATA order=%s stage=%d count=%d sell=%d stars=%d" % [_strs(order), int(c.pick.stage), int(c.pick.count), int(c.pick.sell_price), int(c.pick.unit_stars)])
	for sid in order:
		var s: Dictionary = c.species[sid]
		var st: Dictionary = s.combat
		var ab: Dictionary = st.ability
		check(str(s.tier) == "Unique", sid + " tier Unique")
		check(str(ab.type) == "single", sid + " ability is a single-target hit")
		_gold("SPECIES %s name=%s dex=%s pac_stars=%d types=%s pac_types=%s hp=%d atk=%d def=%d spdef=%d speed=%d pp=%d range=%d ability=%s/%s/%d" % [
			sid, str(s.name), str(s.dex), int(s.pac_stars), _strs(s.types), _strs(s.pac_types), int(st.hp), int(st.atk), int(st.defense),
			int(st.special_defense), int(st.speed), int(st.max_pp), int(st.range), str(ab.name), str(ab.type), int(ab.power)])
	# the unique species never enter the shop pool
	var eco: Dictionary = EconomyData.load_config()
	for sid in order:
		check(not eco.get("unit_tiers", {}).has(sid), sid + " not in economy.json unit_tiers")

	# ---- art
	var total8 := 0
	var same := 0
	var differ: Array[String] = []
	for sid in order:
		var dold := "res://assets/pokemon/anim/" + sid
		var d8 := "res://assets/pokemon/anim8/" + sid
		var meta: Variant = JSON.parse_string(FileAccess.get_file_as_string(d8 + "/anim8.json"))
		check(meta is Dictionary, sid + " anim8.json parses")
		check(FileAccess.file_exists(dold + "/anim.json"), sid + " anim.json exists")
		check(ResourceLoader.exists("res://assets/pokemon/%s.png" % sid), sid + " sprite exists")
		check(ResourceLoader.exists("res://assets/pokemon/%s_shadow.png" % sid), sid + " shadow exists")
		check(ResourceLoader.exists("res://assets/portraits/%s.png" % sid), sid + " portrait exists")
		var parts: Array[String] = []
		var old_count := 0
		for f in DirAccess.get_files_at(dold):
			if str(f).ends_with(".png"):
				old_count += 1
		if meta is Dictionary:
			for clip in CLIPS:
				var dirs: Dictionary = meta.get(clip, {})
				check(dirs.size() == 8, "%s %s has 8 directions" % [sid, clip])
				var counts: Array[String] = []
				var first: Dictionary = dirs.get("down", {})
				for dn in DIRS:
					var info: Dictionary = dirs.get(dn, {})
					var n := int(info.get("frames", 0))
					counts.append(str(n))
					for i in range(n):
						var p := "%s/%s_%s_%d.png" % [d8, clip, dn, i]
						if FileAccess.file_exists(p):
							total8 += 1
						else:
							check(false, "missing " + p)
						if dn in ["down", "up"]:
							var po := "%s/%s_%s_%d.png" % [dold, clip, dn, i]
							if FileAccess.file_exists(po) and FileAccess.get_sha256(p) == FileAccess.get_sha256(po):
								same += 1
							else:
								differ.append("%s/%s_%s_%d" % [sid, clip, dn, i])
				parts.append("%s=%s:%s:%s" % [clip, str(first.get("source_anim", "")), "oriented" if bool(first.get("oriented", true)) else "down_only", "/".join(counts)])
		var dg := _folder_digest(d8)
		var dgo := _folder_digest(dold)
		_gold("ART %s %s anim_files=%d anim_digest=%s anim8_files=%d anim8_digest=%s" % [sid, " ".join(parts), old_count, str(dgo[1]).substr(0, 12), int(dg[0]), str(dg[1]).substr(0, 12)])
	_gold("ART_TOTAL forms=%d anim8_frames=%d updown_same=%d updown_differ=%d" % [order.size(), total8, same, differ.size()])
	var manifest: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://assets/pokemon/anim8/directions8.json"))
	var all8: PackedStringArray = DirAccess.get_directories_at("res://assets/pokemon/anim8")
	check(manifest is Dictionary and (manifest as Dictionary).get("forms", {}).size() == all8.size(), "manifest lists every anim8 form")
	var listed := 0
	if manifest is Dictionary:
		for sid in order:
			if (manifest as Dictionary).get("forms", {}).has(sid):
				listed += 1
	_gold("MANIFEST forms=%d anim8_dirs=%d u1_listed=%d" % [(manifest as Dictionary).get("forms", {}).size() if manifest is Dictionary else -1, all8.size(), listed])

	var loaded := 0
	var other := 0
	for sid in order:
		for dn in DIRS:
			var parts: Array[String] = []
			for stt in [["idle", 0.0], ["walk", 300.0], ["attack", 150.0], ["ability", 150.0]]:
				var fr: Dictionary = SpriteAnimator8.sprite_frame8(sid, 1, str(stt[0]), dn, float(stt[1]), 800.0)
				parts.append("%s=%s#%d" % [str(stt[0]), str(fr.path).replace("res://assets/pokemon/", ""), int(fr.frame)])
			for clip in CLIPS:
				var fr2: Dictionary = SpriteAnimator8.sprite_frame8(sid, 1, clip, dn, 0.0, 800.0)
				if str(fr2.path).begins_with("res://assets/pokemon/anim8/%s/%s_%s_" % [sid, clip, dn]):
					loaded += 1
				else:
					other += 1
					check(false, "FRAME_OTHER %s %s %s -> %s" % [sid, clip, dn, str(fr2.path)])
			_gold("FRAME %s %s %s" % [sid, dn, " ".join(parts)])
	_gold("FRAME_TOTAL from_anim8=%d other=%d" % [loaded, other])
	var legacy := 0
	for sid in order:
		for dn in ["down", "up"]:
			var fr: Dictionary = SpriteAnimator.sprite_frame(sid, 1, "walk", dn, 0.0, 800.0)
			if str(fr.path) == "res://assets/pokemon/anim/%s/walk_%s_0.png" % [sid, dn]:
				legacy += 1
	_gold("LEGACY walk frames from anim/=%d" % legacy)

	# ---- propositions
	var symbol_sets: Array = [[], ["BUG", "FLYING"], ["FIGHTING", "HUMAN", "FOSSIL"], ["WILD", "ELECTRIC", "BABY"], ["WATER", "PSYCHIC", "FAIRY"], ["ROCK", "GHOST", "NORMAL", "DARK", "BUG", "FIRE", "GRASS"]]
	for seed in [1, 2, 7]:
		for syms in symbol_sets:
			var rng := RandomNumberGenerator.new()
			rng.seed = seed
			var props: Array[String] = UniqueModel.propositions(c, syms, rng)
			var uniq := {}
			for p in props:
				uniq[p] = true
			check(props.size() == 6 and uniq.size() == 6, "6 distinct propositions")
			# more than 6 symbols: PAC first draws 6 of them at random, so slot preferences are not checked there
			for i in range(mini(props.size(), syms.size()) if syms.size() <= 6 else 0):
				var wanted := str(syms[i])
				var any := false
				for sid in order:
					if (c.species[sid].types as Array).has(wanted) and not props.slice(0, i).has(sid):
						any = true
				if any:
					check((c.species[props[i]].types as Array).has(wanted), "slot %d prefers portal synergy %s" % [i, wanted])
			_gold("PROPS seed=%d symbols=[%s] -> [%s]" % [seed, _strs(syms), _strs(props)])
	var m := UniqueModel.new(3, c)
	check(not m.begin(9, []), "no unique pick at stage 9")
	check(m.begin(10, ["BUG"]), "unique pick at stage 10")
	check(not m.begin(10, ["BUG"]), "no second begin while open")
	check(m.pick(-1).is_empty() and m.is_open(), "negative index rejected while open")
	check(m.pick(m.offers.size()).is_empty() and m.is_open(), "out-of-range index rejected while open")
	var r1: Dictionary = m.pick(1)
	check(not r1.is_empty() and not m.is_open(), "pick closes")
	check(m.pick(0).is_empty(), "no pick when closed")
	check(not m.begin(10, []), "stage 10 pick only once")
	check(m.pick(7).is_empty(), "bad index rejected")
	_gold("MODEL picks=%d history=%d done=[%s]" % [1 if not r1.is_empty() else 0, m.history.size(), _ints(m.done_stages)])

	# ---- gate
	for mode in [-1, 0, 1]:
		var main = await _new_main(mode)
		check(bool(main.unique_on) == (mode == 1), "unique gate state %d" % mode)
		if mode != 1:
			check(main.get_node_or_null("UniquePanel") == null, "gate off creates no UniquePanel")
		_gold("GATE mode=%d on=%s model=%s panel=%s detail_unique=%s" % [mode, str(bool(main.unique_on)), str(main.unique != null), str(main.unique_panel != null), str(main.unit_detail is UniqueDetailPanel)])
		main.queue_free()
		await settle()
	var default_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	check(int(default_main.unique_mode) == -1, "unique_mode defaults to AUTO")
	default_main.free()

	# ---- stage 10 flow
	for d8 in [0, 1]:
		var main = await _new_main(1, d8)
		check(not main.unique.is_open(), "closed at start")
		# round 1 area choice does not open the unique pick
		if main.area.is_open():
			main.area.pick_offer(0)
		await settle(1)
		check(not main.unique.is_open(), "no unique pick after the round 1 area choice")
		await _to_round10_pick(main, 1)
		var syms: Array[String] = main.unique_area_symbols()
		check(main.unique.is_open(), "unique pick opens after the round 10 area choice")
		check(main.unique_panel.visible and main.unique_panel.mode == "offers", "unique panel shows the offers")
		var shown := 0
		for b in main.unique_panel.card_buttons:
			if b.visible:
				shown += 1
		check(shown == 6, "six cards shown")
		_check_offer_panel(main.unique_panel, main.unique, c)
		_gold("FLOW d8=%d area=%s symbols=[%s] open=%s offers=[%s] panel=%s" % [d8, main.area.current_area_id, _strs(syms), str(main.unique.is_open()), _strs(main.unique.offers), str(main.unique_panel.visible)])
		check(main.unique_pick(9) == "", "bad card index ignored")
		var want: String = main.unique.offers[2]
		var button: Button = main.unique_panel.card_buttons[2]
		button.pressed.emit()
		var got: String = str(main.last_unique_summary.get("species", ""))
		check(got == want, "card click picks the chosen species")
		check(not main.unique.is_open(), "pick closes the unique choice")
		var toast_panel: UniquePanel = main.unique_panel
		check(toast_panel.mode == "result" and toast_panel.visible, "selection gives a result toast")
		check(toast_panel.toast_portrait.texture != null and toast_panel.toast_title.text == "%s joined your bench" % str(c.species[got].name), "toast names the picked unit")
		toast_panel.advance(2.9)
		check(toast_panel.visible, "toast remains before three seconds")
		toast_panel.advance(0.2)
		check(not toast_panel.visible and toast_panel.mode == "none", "toast closes after three seconds")
		_gold("FLOW d8=%d picked=%s bench=[%s] open=%s" % [d8, got, _bench(main), str(main.unique.is_open())])
		var u: UnitData = main.board.model.units.get(got)
		check(u != null and u.rarity == "Unique" and u.stars == 1, "granted as a Unique 1-star unit")
		if u != null:
			u.position_x = 3
			u.position_y = 2
		main.board.refresh()
		main.start_fight()
		await settle(1)
		var found := false
		if main.combat != null:
			for e in main.combat.entities:
				if e.species == got and e.team == 0:
					found = true
					var types: Array = main.synergy_config.get("species_types", {}).get(got, [])
					var st: Dictionary = c.species[got].combat
					check(_num_eq(e.max_hp, st.hp) and _num_eq(e.atk, st.atk), "combat stats equal PAC stats (no star scaling)")
					_gold("COMBAT d8=%d %s stars=%d hp=%d atk=%d def=%d spdef=%d speed=%d range=%d pp=%d ability=%s/%d types=%s" % [d8, e.species, e.stars, e.max_hp, e.atk, e.def, e.spe_def, e.speed, e.range, e.max_pp, str(e.ability.get("name", "")), int(e.ability.get("power", 0)), _strs(types)])
		check(found, "unique unit fights with its stats")
		_gold("VIEW d8=%d view8=%s" % [d8, str(main.combat_view is CombatView8)])
		if d8 == 1 and main.combat != null and main.combat_view is CombatView8:
			var an = main.combat_view.animator
			for e in main.combat.entities:
				if e.species == got and e.team == 0:
					an.sync(main.combat)
					var v: Dictionary = an.visual(e, main.combat.time_ms)
					_gold("FACING d8=%d %s facing=%s state=%s" % [d8, e.species, str(v.facing), str(v.state)])
		main.end_fight()
		await settle(1)
		var g0: int = main.board.model.gold
		main.board.model.sell(got)
		check(main.board.model.gold - g0 == 10, "selling a unique unit gives 10 gold")
		_gold("SELL d8=%d %s gold %d -> %d" % [d8, got, g0, main.board.model.gold])
		main.queue_free()
		await settle()

	# ---- forced random pick when the fight starts with the panel open
	var main2 = await _new_main(1)
	await _to_round10_pick(main2, 0)
	check(main2.unique.is_open(), "open before forced fight")
	var offers_before: Array = main2.unique.offers.duplicate()
	main2.start_fight()
	await settle(1)
	var res: Dictionary = main2.last_unique_summary
	check(offers_before.has(str(res.get("species", ""))), "forced pick is one of the offers")
	check(not main2.unique.is_open(), "forced pick closes the choice")
	_gold("FORCED offers=[%s] picked=%s reason=%s bench=[%s]" % [_strs(offers_before), str(res.get("species", "")), str(res.get("reason", "")), _bench(main2)])
	main2.queue_free()
	await settle()

	# ---- full bench
	var main3 = await _new_main(1)
	await _to_round10_pick(main3, 2)
	for x in range(BoardModel.BOARD_WIDTH):
		if main3.board.model.get_unit_at(x, 0) == null:
			main3.board.model.add_unit(UnitData.new("filler_%d" % x, "Filler", "Common", 1, x, 0))
	var pick3: String = main3.unique_pick(0)
	check(main3.unique_pending.has(pick3), "full bench keeps the pick pending")
	_gold("PENDING picked=%s pending=[%s]" % [pick3, _strs(main3.unique_pending)])
	main3.board.model.units.erase("filler_7")
	main3.board.board_changed.emit()
	await settle(1)
	check(main3.unique_pending.is_empty(), "pending pick granted when bench space frees")
	_gold("PENDING after_free bench=[%s] pending=[%s]" % [_bench(main3), _strs(main3.unique_pending)])
	main3.queue_free()
	await settle()

	# ---- detail view
	var main4 = await _new_main(1)
	for sid in order:
		var unit: UnitData = UnitData.new(sid, str(c.species[sid].name), "Unique", 1, 0, 0)
		var view: Dictionary = UniqueData.view_of_unit(c, unit, EvolutionData.load_config(), main4.synergy_config)
		_gold("DETAIL %s name=%s rarity=%s hp=%d types=%s ability=%s" % [sid, str(view.get("name", "")), str(view.get("rarity", "")), int(view.get("hp", 0)), _strs(view.get("types", [])), str(view.get("ability", {}).get("name", ""))])
	await _check_detail_panel(main4, c)
	main4.queue_free()
	await settle()

	_gold("REFERENCE fails=%d" % failed)
	check(golden_index == GOLDENS.size() and GOLDENS.size() == 174, "all 174 golden lines compared")
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)

# Tests beyond the reference: validate invalid inputs and verify injection is isolated.
func _check_data_contract(c: Dictionary) -> void:
	check(UniqueData.validate(c), "valid JSON accepted")
	check(not UniqueData.validate(null) and not UniqueData.validate([]), "non-dictionaries rejected")
	check(UniqueData.load_config("res://data/unique/missing.json").is_empty(), "missing file returns empty dictionary")
	var bad: Dictionary = c.duplicate(true)
	bad["version"] = 2
	check(not UniqueData.validate(bad), "bad version rejected")
	bad = c.duplicate(true)
	bad["order"] = []
	check(not UniqueData.validate(bad), "empty order rejected")
	bad = c.duplicate(true)
	bad["order"].append("not_a_species")
	check(not UniqueData.validate(bad), "missing species rejected")
	bad = c.duplicate(true)
	bad["species"]["kubfu"]["combat"]["hp"] = "150"
	check(not UniqueData.validate(bad), "non-numeric stat rejected")
	bad = c.duplicate(true)
	bad["pick"].erase("count")
	check(not UniqueData.validate(bad), "missing pick field rejected")
	check(UniqueData.has_species(c, "kubfu") and not UniqueData.has_species(c, "pikachu"), "species lookup")
	var combat: CombatModel = CombatModel.new(1)
	var original_pikachu: Dictionary = combat.stats["pikachu"].duplicate(true)
	UniqueData.inject_species(c, combat)
	check(combat.stats["pikachu"] == original_pikachu, "combat injection leaves original species untouched")
	check(int(combat.stats["kubfu"]["hp"]) == int(c.species.kubfu.combat.hp), "injected PAC HP")
	combat.stats["kubfu"]["hp"] = 1
	check(int(c.species.kubfu.combat.hp) == 150, "combat stats copy does not mutate source")
	var syn: Dictionary = {"species_types": {"pikachu": ["ELECTRIC"]}}
	UniqueData.inject_types(c, syn)
	check(syn.species_types.pikachu == ["ELECTRIC"], "type injection preserves pre-existing species")
	check(syn.species_types.kubfu == c.species.kubfu.types, "unique types injected")
	syn.species_types.kubfu.append("TEST")
	check(not c.species.kubfu.types.has("TEST"), "injected types copied")
	# Explicit random pick and history isolation, including the returned offer snapshot.
	var model: UniqueModel = UniqueModel.new(7, c)
	check(model.begin(10, ["FIGHTING"]), "auto-pick model begins")
	var offer_snapshot: Array = model.offers.duplicate()
	var result: Dictionary = model.auto_pick()
	check(not result.is_empty() and str(result.get("reason", "")) == UniqueModel.REASON_AUTO and offer_snapshot.has(str(result.get("species", ""))), "auto-pick returns a valid offer and reason")
	check(model.history.size() == 1 and model.done_stages.size() == 1 and not model.is_open(), "auto-pick recorded once")
	if not result.is_empty() and not model.history.is_empty():
		result["offers"].clear()
		check(model.history[0]["offers"].size() == offer_snapshot.size(), "history copies offered species")
	check(model.auto_pick().is_empty() and not model.begin(10, []), "closed stage cannot draw again")
	var unit: UnitData = UnitData.new("kubfu#1", "Kubfu", "Unique", 1, 0, 0)
	check(UniqueData.sell_adjust(c, unit) + unit.sell_price() == int(c.pick.sell_price), "sell adjustment accepts suffixed IDs")
	var base_unit: UnitData = UnitData.new("pikachu", "Pikachu", "Common", 1, 0, 0)
	check(UniqueData.sell_adjust(c, base_unit) == 0, "ordinary units get no unique sell top-up")

func _check_offer_panel(panel: UniquePanel, model: UniqueModel, c: Dictionary) -> void:
	check(panel.get_global_rect().is_equal_approx(UniquePanel.PANEL), "unique panel on specified rect")
	check(panel.title_label.text == "Unique Pick · Stage 10", "stage title")
	for i in range(model.offers.size()):
		var b: Button = panel.card_buttons[i]
		var sid: String = model.offers[i]
		var s: Dictionary = c.species[sid]
		check(b.get_rect().is_equal_approx(UniquePanel.card_rect(i)), "card layout %d" % i)
		check(panel.card_portraits[i].texture != null and panel.card_names[i].text == str(s.name), "card portrait and display name " + sid)
		check(panel.card_stats[i].text == "HP %d · ATK %d · Unique" % [int(s.combat.hp), int(s.combat.atk)], "card PAC stats " + sid)
		check(panel.card_abilities[i].text == str(s.combat.ability.name).capitalize(), "card ability name " + sid)
		var n: int = 0
		for icon in panel.card_types[i]:
			if icon.visible:
				check(icon.texture != null, "visible synergy icon " + sid)
				n += 1
		check(n == s.types.size(), "card synergy count " + sid)
		for child in b.get_children():
			if child is Control:
				var r: Rect2 = child.get_rect()
				check(Rect2(Vector2.ZERO, b.size).grow(0.5).encloses(r), "card child inside card " + sid)

func _check_detail_panel(main, c: Dictionary) -> void:
	var detail: UniqueDetailPanel = main.unit_detail
	var unit: UnitData = UnitData.new("kubfu", "Kubfu", "Unique", 1, 0, 0)
	detail.show_unit(unit, Rect2(700, 500, 72, 72))
	await settle()
	check(detail.is_open() and str(detail.view.name) == "Kubfu" and int(detail.view.stages) == 1, "actual unique detail panel shows unit")
	check(str(detail.view.rarity) == "Unique" and int(detail.view.max_hp) == int(c.species.kubfu.combat.hp), "detail rarity and HP")
	unit.items.append("charcoal")
	detail.refresh()
	check(detail.view.items.has("charcoal"), "detail refresh sees item change")
	var model: CombatModel = CombatModel.new(1, false)
	UniqueData.inject_species(c, model)
	var player: UnitData = UnitData.new("kubfu", "Kubfu", "Unique", 1, 0, 1)
	var players: Array[UnitData] = [player]
	model.setup(players, [])
	check(not model.entities.is_empty(), "unique standalone combat entity")
	if not model.entities.is_empty():
		var e: CombatEntity = model.entities[0]
		detail.show_entity(e, Rect2(700, 500, 72, 72))
		e.hp -= 10
		detail.refresh()
		check(detail.is_open() and int(detail.view.hp) == e.hp, "combat detail refreshes live HP")
	var base: UnitData = UnitData.new("pikachu", "Pikachu", "Common", 1, 0, 0)
	detail.show_unit(base, Rect2(700, 500, 72, 72))
	check(detail.is_open() and str(detail.view.species) == "pikachu", "base species passes through detail subclass")
	detail.close()
