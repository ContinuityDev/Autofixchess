extends SceneTree

var passed: int = 0
var failed: int = 0
var data
var engine_script
var detail
var cfg: Dictionary = {}
var roster: Dictionary = {}

const GOLDENS: Array[String] = [
	"W12_CONFIG species=10 abilities=10 color=#d172ff background=res://assets/backgrounds/crystal_cave1.png",
	"W12_SPECIES ralts tier=Epic types=PSYCHIC,FAIRY,HUMAN forms=ralts>kirlia>kirlia hp=90/130/130 atk=6/15/15 def=4 spedef=8 speed=51 range=3 pp=100",
	"W12_ABILITY FUTURE_SIGHT species=ralts pattern=future_sight power=20/30/50 secondary=20/20/20 count=3/4/5 radius=1 interval=0 duration=2000",
	"W12_SCALE FUTURE_SIGHT star=1 base=20 ap0_50_100=20/30/40",
	"W12_SCALE FUTURE_SIGHT star=2 base=30 ap0_50_100=30/45/60",
	"W12_SCALE FUTURE_SIGHT star=3 base=50 ap0_50_100=50/75/100",
	"W12_SPECIES vanillite tier=Rare types=ICE,AMORPHOUS,GOURMET forms=vanillite>vanillish>vanilluxe hp=70/130/230 atk=6/12/24 def=4 spedef=4 speed=50 range=3 pp=100",
	"W12_ABILITY ICICLE_MISSILE species=vanillite pattern=icicle_missile power=50/50/50 secondary=2000/2000/2000 count=1/2/3 radius=0 interval=0 duration=1000",
	"W12_SCALE ICICLE_MISSILE star=1 base=50 ap0_50_100=50/75/100",
	"W12_SCALE ICICLE_MISSILE star=2 base=50 ap0_50_100=50/75/100",
	"W12_SCALE ICICLE_MISSILE star=3 base=50 ap0_50_100=50/75/100",
	"W12_SPECIES venipede tier=Ultra types=BUG,POISON,FIELD forms=venipede>whirlipede>scolipede hp=90/180/300 atk=12/24/36 def=6 spedef=4 speed=72 range=1 pp=85",
	"W12_ABILITY STEAMROLLER species=venipede pattern=steamroller power=40/80/150 secondary=50/50/50 count=1/1/1 radius=0 interval=0 duration=3000",
	"W12_SCALE STEAMROLLER star=1 base=40 ap0_50_100=40/60/80",
	"W12_SCALE STEAMROLLER star=2 base=80 ap0_50_100=80/120/160",
	"W12_SCALE STEAMROLLER star=3 base=150 ap0_50_100=150/225/300",
	"W12_SPECIES doduo tier=Epic types=WILD,FLYING,NORMAL forms=doduo>dodrio>dodrio hp=90/185/185 atk=10/24/24 def=6 spedef=4 speed=60 range=1 pp=85",
	"W12_ABILITY DRILL_PECK species=doduo pattern=drill_peck power=30/60/120 secondary=0/0/0 count=1/1/1 radius=0 interval=0 duration=0",
	"W12_SCALE DRILL_PECK star=1 base=30 ap0_50_100=30/45/60",
	"W12_SCALE DRILL_PECK star=2 base=60 ap0_50_100=60/90/120",
	"W12_SCALE DRILL_PECK star=3 base=120 ap0_50_100=120/180/240",
	"W12_SPECIES spoink tier=Rare types=PSYCHIC,FIELD forms=spoink>grumpig>grumpig hp=100/240/240 atk=5/9/9 def=8 spedef=12 speed=51 range=1 pp=100",
	"W12_ABILITY BOUNCE species=spoink pattern=bounce power=15/20/25 secondary=0/0/0 count=1/2/3 radius=1 interval=500 duration=0",
	"W12_SCALE BOUNCE star=1 base=15 ap0_50_100=15/23/30",
	"W12_SCALE BOUNCE star=2 base=20 ap0_50_100=20/30/40",
	"W12_SCALE BOUNCE star=3 base=25 ap0_50_100=25/38/50",
	"W12_SPECIES frigibax tier=Ultra types=DRAGON,ICE forms=frigibax>arctibax>baxcalibur hp=150/270/401 atk=15/30/45 def=6 spedef=6 speed=53 range=1 pp=100",
	"W12_ABILITY GLAIVE_RUSH species=frigibax pattern=glaive_rush power=50/100/200 secondary=6000/6000/6000 count=1/1/1 radius=0 interval=0 duration=6000",
	"W12_SCALE GLAIVE_RUSH star=1 base=50 ap0_50_100=50/75/100",
	"W12_SCALE GLAIVE_RUSH star=2 base=100 ap0_50_100=100/150/200",
	"W12_SCALE GLAIVE_RUSH star=3 base=200 ap0_50_100=200/300/400",
	"W12_SPECIES rookidee tier=Rare types=STEEL,FLYING forms=rookidee>corvisquire>corviknight hp=80/150/250 atk=8/14/28 def=8 spedef=4 speed=46 range=1 pp=90",
	"W12_ABILITY STEEL_WING species=rookidee pattern=steel_wing power=10/20/40 secondary=2/2/2 count=1/1/1 radius=0 interval=0 duration=0",
	"W12_SCALE STEEL_WING star=1 base=10 ap0_50_100=10/15/20",
	"W12_SCALE STEEL_WING star=2 base=20 ap0_50_100=20/30/40",
	"W12_SCALE STEEL_WING star=3 base=40 ap0_50_100=40/60/80",
	"W12_SPECIES fletchling tier=Ultra types=FLYING,FIRE forms=fletchling>fletchinder>talonflame hp=120/230/340 atk=12/25/37 def=6 spedef=6 speed=65 range=2 pp=85",
	"W12_ABILITY FIRESTARTER species=fletchling pattern=firestarter power=20/40/80 secondary=10/20/40 count=1/1/1 radius=0 interval=50 duration=2000",
	"W12_SCALE FIRESTARTER star=1 base=20 ap0_50_100=20/30/40",
	"W12_SCALE FIRESTARTER star=2 base=40 ap0_50_100=40/60/80",
	"W12_SCALE FIRESTARTER star=3 base=80 ap0_50_100=80/120/160",
	"W12_SPECIES varoom tier=Uncommon types=STEEL,ARTIFICIAL,POISON forms=varoom>revavroom>revavroom hp=70/150/150 atk=6/14/14 def=3 spedef=1 speed=40 range=1 pp=80",
	"W12_ABILITY SPIN_OUT species=varoom pattern=spin_out power=25/50/100 secondary=1000/1000/1000 count=1/1/1 radius=0 interval=100 duration=1000",
	"W12_SCALE SPIN_OUT star=1 base=25 ap0_50_100=25/38/50",
	"W12_SCALE SPIN_OUT star=2 base=50 ap0_50_100=50/75/100",
	"W12_SCALE SPIN_OUT star=3 base=100 ap0_50_100=100/150/200",
	"W12_SPECIES cetoddle tier=Uncommon types=ICE,SOUND,FIELD forms=cetoddle>cetitan>cetitan hp=90/190/190 atk=5/10/10 def=2 spedef=2 speed=48 range=1 pp=90",
	"W12_ABILITY ICE_SPINNER species=cetoddle pattern=ice_spinner power=15/30/60 secondary=500/500/500 count=1/1/1 radius=1 interval=100 duration=0",
	"W12_SCALE ICE_SPINNER star=1 base=15 ap0_50_100=15/23/30",
	"W12_SCALE ICE_SPINNER star=2 base=30 ap0_50_100=30/45/60",
	"W12_SCALE ICE_SPINNER star=3 base=60 ap0_50_100=60/90/120",
	"W12_ART forms=25 clips=600 frames=6024 flip_h=0",
	"W12_PORTRAIT pichu=res://assets/portraits/pichu.png",
	"W12_LAYOUT viewport=1920x1080 detail_width=320 detail_min_height=250",
	"W12_LAYOUT viewport=1280x720 detail_width=213 detail_min_height=167",
	"W12_SHINY forms=25",
	"W12_COMBAT emotion_portraits=0 sparkles=1",
	"REFERENCE fails=0",
]

const PINS: Dictionary = {
	"assets/alt_forms/portraits/abomasnow.png": "7b8426074094294cd03dbf23a795822e5932874a22d47fd95cd4252463335b1b",
	"assets/alt_forms/portraits/abra.png": "9ca3477094176ee9aaa05691b75cf96c4384b87231ac563a51acea35ce02f015",
	"assets/alt_forms/portraits/absol.png": "49f0955d94bb327bf7f57272eba07defef2cf6c85ef8b4bdd3beea3cc1c0b294",
	"assets/alt_forms/portraits/aerodactyl.png": "236aa11ed0067f2013305f8cbfa0d6b9aab28086a79eedd79e913024ff5a125e",
	"assets/alt_forms/portraits/aggron.png": "c2e526fe375c5962275295e256450166f98c01eedc80416ed119ac0b823586a1",
	"assets/alt_forms/portraits/aipom.png": "cf805073aad77deb0c76ee3484686db7ceb55c48efccfa3b96d119ad063f2e5e",
	"assets/alt_forms/portraits/alakazam.png": "55286fc5318b836d29ec19af0c1a16de6178da7fb93f6d7d73c1e94a7788b8aa",
	"assets/alt_forms/portraits/alolan_geodude.png": "c2d023ca11e2eb524c61d3654fbdea34bc496e0b1ff663d136eb6341a1540e03",
	"assets/alt_forms/portraits/alolan_golem.png": "02be872d3c58198e23fd9f3fe98b84a38c3b2af08bae86b430be0d1776fa6c2f",
	"assets/alt_forms/portraits/alolan_graveler.png": "2fffe6a6907ff68b509d47e7e660356d2a08f24b1110789c24fb9e91aed95029",
	"assets/alt_forms/portraits/alolan_raichu.png": "c2896a7f2b9b0e8d3e4ed0134e8f2b425f2bdc2efd07e7435292da2789210b38",
	"assets/alt_forms/portraits/ambipom.png": "fb25152fcf6c59465ad40791d322e66a0988c2a21524acb9aa52da8052015ea1",
	"assets/alt_forms/portraits/ampharos.png": "69acf860a8160a52939c16fac26738276bec477589c36a36da20eedd76423e12",
	"assets/alt_forms/portraits/annihilape.png": "70747e0c13616a24cda0a7229fab33ea13bf0562fb728ee348ceec3fd9002def",
	"assets/alt_forms/portraits/anorith.png": "77698fd0a00273bfea96870b5b810374c258a718fe5a3961ed8d54167caf216f",
	"assets/alt_forms/portraits/arbok.png": "136e158dea3a68f1c1b639bab5023ce4f499b0e3f937195412a1578e9be49441",
	"assets/alt_forms/portraits/arcanine.png": "eddcffe130c0028c52dacb26b522397e3fb8dcefb3e5f0f6f04c9897dc53e360",
	"assets/alt_forms/portraits/arctibax.png": "ecac0cce96dd3529eaf76c9ace9c3c6c0a9e41348440ceb5ab181ea6c896f3ec",
	"assets/alt_forms/portraits/ariados.png": "eb02958d68a7a41ed9bee12c7a033159eb0f0e9216e2527bb8e2461021cbf70c",
	"assets/alt_forms/portraits/armaldo.png": "86f27b21fa577cad2c3e397ac43b80506834d97fc36d7d6fb6b81a719c4cb78b",
	"assets/alt_forms/portraits/aron.png": "6811af28fc94e4309c28790cb4f73b7bb48a112b444cb79db4094954c58db8fe",
	"assets/alt_forms/portraits/azumarill.png": "0b40682b0859ba55f611cdcecff8e3d97a133bb276ef23bd27e46ed6e72beb8b",
	"assets/alt_forms/portraits/azurill.png": "a70edf348c619c21e21e17a91e3bb86533cb70d038f66a0dbe916b1ff7aaa54e",
	"assets/alt_forms/portraits/baxcalibur.png": "e779d32b6f966e340cf78639c8db059946e95d8acc806b8597b408876e2c35e8",
	"assets/alt_forms/portraits/beedrill.png": "a7a149a47fd48fdd8a73b50a8ee9a1b253374341d30167a526b551fd9c497181",
	"assets/alt_forms/portraits/beldum.png": "ab129675b54b32f485d6845cd25f58ac8d43c05a9a4f0e50127435b80a18c60e",
	"assets/alt_forms/portraits/bibarel.png": "ac0c7091fd409560ea977f6e5e028bf0e7df7acfca4efaa6e9c19b0229b02e3d",
	"assets/alt_forms/portraits/bidoof.png": "fe809680becbe95a84136012560642d2bcf54a2ffe1176e24fb9fe5caa92764d",
	"assets/alt_forms/portraits/bisharp.png": "b44f468468c5bdb924d5df19ed663beb6a292a7741fa476f6c34bd238c6a95f4",
	"assets/alt_forms/portraits/blastoise.png": "06f256c205fcb477080099880cc12c5eeec0c23ba0deeaa3f9085748f922543c",
	"assets/alt_forms/portraits/blipbug.png": "b9046a6e7387d42fbc5fa5a49a9763a7bb638462d65859c621ccc398a121fbcf",
	"assets/alt_forms/portraits/bounsweet.png": "9684ccda930f2d0ea2da89b0f77dc810619ea50e69802606552f20ce2f4bfff1",
	"assets/alt_forms/portraits/braviary.png": "b602315dda5806a95b9a459be7069a1a1d382897da8efa1f7a6145dcfcaf4796",
	"assets/alt_forms/portraits/bronzong.png": "9a2da7d213f5d38d469eb242256fdd94ac8a239d3690fac670c554c3de65dfed",
	"assets/alt_forms/portraits/bronzor.png": "7da53b7888af68e918ffb2acaecb86c54d7d33553d7f8ee05044056190d2e938",
	"assets/alt_forms/portraits/bruxish.png": "041ec374debd8ecd37de6b2fc0ee55d37566e7b734321eec64744313255abf07",
	"assets/alt_forms/portraits/budew.png": "42d06c5a3dcbdf6b8511f8439ffe72303239131f14eb7b4afa3061356ffa36ec",
	"assets/alt_forms/portraits/bulbasaur.png": "baed71a1402ba273b76394c3fc6aa8f9b1c82e3d10a38ab994d79c90dd740265",
	"assets/alt_forms/portraits/butterfree.png": "ede6cb5229cf5ef4c2c8541f039bcbbe6a503a1a9a307868caf4d9a8bda5e50d",
	"assets/alt_forms/portraits/carnivine.png": "eaef824c560492983e1a67fce629779c83a88ed786751bacbc280bb317461c57",
	"assets/alt_forms/portraits/caterpie.png": "b38c47f8537dd4c6ed17b540acb5cd4d1ae2e10e056403a6cf5bebc407fb6a08",
	"assets/alt_forms/portraits/centiskorch.png": "dc4d55dff33a887325beaef15a91b40e92cc42a347818767000161928d52c484",
	"assets/alt_forms/portraits/cetitan.png": "8a1cc4f3dfa62a89bbf1654521d5b2a4152569678b25f64f188d2bec8614111e",
	"assets/alt_forms/portraits/cetoddle.png": "2d94b0c149a08286c3cb925bc2f108f9dc302fd4562652c4b54f29c95ac18e08",
	"assets/alt_forms/portraits/chandelure.png": "3aba1ad4f91e25ae2f40a88a83d430821f964cdc8fd5dd27a3a77cc8620b5902",
	"assets/alt_forms/portraits/charizard.png": "8451a193388857edbb0f8e7d40c57c5cc809347b1bf60c5a3163b5d095720286",
	"assets/alt_forms/portraits/charmander.png": "5c1b34197d51e5024d28ac272282e725e7e39b8e7b916fe8e6ac4053156682dc",
	"assets/alt_forms/portraits/charmeleon.png": "21015872896582a355b1776492713eda5cf1bb584bff7974ddf4c7b258d4714a",
	"assets/alt_forms/portraits/chesnaught.png": "8920456c58cac2676093eaeed98e7f431fb605decb9e09f5200f276b5ebfa387",
	"assets/alt_forms/portraits/chespin.png": "6c9e6f005642788d8d0b05981c0644a75947f55107e3e90c3a4bc58366f44142",
	"assets/alt_forms/portraits/cloyster.png": "e0be9ee2090c83c7904e5dbb78f805dd5058e73a598220b4a1b4dd79c689783e",
	"assets/alt_forms/portraits/conkeldurr.png": "f2458752a0a5d9f8d6a03e947e8bde5270ef1ee35ae7937f666ea0d49854fec9",
	"assets/alt_forms/portraits/corviknight.png": "d6365610987fa7f9f4832f3dbe585f0feb9f2dbfa820c79edfeba232e0549ac8",
	"assets/alt_forms/portraits/corvisquire.png": "0ccf3c458631fdd36c42084d8354353352b6734bbfce28ca6889d902e1854bc6",
	"assets/alt_forms/portraits/crabominable.png": "6281faa09089199121b02aba6a9ac8e061b456b72d043de3eb1b95942b479add",
	"assets/alt_forms/portraits/crabrawler.png": "c54e4ff473e096c78a27077059629b26b4c3dbf989acfc2a6dd99825524c68cc",
	"assets/alt_forms/portraits/cranidos.png": "90087ddbf08a69565f77be0eefc30763d031513a891b4fcc3c0b8f7d8b9da5e9",
	"assets/alt_forms/portraits/crobat.png": "ba4d34186dc82b719ef3a8ab1148114f9922f7fe91b232377f5896fab9818a36",
	"assets/alt_forms/portraits/crocalor.png": "6e0b7c081a4332411f63adae3ebad5de79f17273633dfe77189dc925852c234c",
	"assets/alt_forms/portraits/cyndaquil.png": "46b7bdcd738a620b18923085e423f3f4207e2bfe8de2adb0bb497e63c44d7d2a",
	"assets/alt_forms/portraits/darmanitan.png": "c1051c777fc1fc4ff15bfe3212b31be3e4c9277683286c61f9d7da13780f0a3f",
	"assets/alt_forms/portraits/darmanitan_zen.png": "e829713c2cc72efc48b3bd1f539482579bc4d3b4e211a7c28c8bace87e239f29",
	"assets/alt_forms/portraits/darumaka.png": "299ecb16589b26a9b450b7f5d83731de2c518329b4095d8d648675f2d8c15eed",
	"assets/alt_forms/portraits/dewott.png": "b1c840018a0fb322b6c5449caad01d89b7c081705797ccfcbc83c84289c4914a",
	"assets/alt_forms/portraits/dodrio.png": "98e9cc9f8e2343f10376889d22f3aceff46df93060063d9a8deef2e0c1c4c650",
	"assets/alt_forms/portraits/doduo.png": "58530134c06d87d21b82be1811f2779b1111213d120a0ac76f73bab6886240e0",
	"assets/alt_forms/portraits/donphan.png": "12fff363cf71053a372141a098e00620c482df99e4d0e1af7342d2cffe2964b7",
	"assets/alt_forms/portraits/dottler.png": "723692f1148d287c8f2336685163cf05c8114165138fc17a3358eb921ab624bb",
	"assets/alt_forms/portraits/drifblim.png": "06668a7878307f7196799dfc06f8b731d12389326d43f77285a41a170da3a34e",
	"assets/alt_forms/portraits/drifloon.png": "c9445418c8e35108cfe541ba1c6159c599c9655a240133204177f07fef60ff6a",
	"assets/alt_forms/portraits/drizzile.png": "1bdfc180f6e3637bd8b566e263c50320ace405830560f1c4e77569219f2b0262",
	"assets/alt_forms/portraits/duosion.png": "1c863061a95a972337af042abeed8273a272dbfc8597e499f25598877633de87",
	"assets/alt_forms/portraits/dusclops.png": "5e591ac02b50b8b4f00299f3fcba91239a4416bc387d3fdf13b53d5865e6e0e4",
	"assets/alt_forms/portraits/dusknoir.png": "c76d7466154e5664a70ffee0834aa16e1a2f00b9b553c6b8dd6babcfdcbbf19a",
	"assets/alt_forms/portraits/duskull.png": "429e828bc013f4c78fec7e72430528340aeb43e31e1d83f095788a548a72883c",
	"assets/alt_forms/portraits/eevee.png": "2b445eb0357087555d2647be2caf8ba2852242732aeba19ef18238fa61ec862f",
	"assets/alt_forms/portraits/ekans.png": "2f3c1ba94030fd41e7d819fa6c72d2adb26b6febfb09e7783ebb1845b9c08891",
	"assets/alt_forms/portraits/electabuzz.png": "edb4c7484f2b4541aab4ac6f6dbec55aeb2f1b170d53ab771c55657ece3552ab",
	"assets/alt_forms/portraits/electivire.png": "211bfa6489170744fa2be321636e59f9770478f721d4947db3408001a55e6734",
	"assets/alt_forms/portraits/elekid.png": "0d88e288c4cacaeeebd6eddb8b4c8806944887f82e781d8c2dc21eda2cbf0cac",
	"assets/alt_forms/portraits/empoleon.png": "5043705863047ee634c71b2e793e056bb613372d7e69d53b00a419bc9fac7235",
	"assets/alt_forms/portraits/espeon.png": "715318f61998d004ae8105e3b29174a1afc039acb7ba7ee5f94b65f97f67c9ad",
	"assets/alt_forms/portraits/exploud.png": "e287e53ec1fe7907f012430f677413c2133cc7ff699936580d52eb28c5589602",
	"assets/alt_forms/portraits/farfetch_d.png": "4dbece61bfb6e4d41d69fc95157700419c0a9a0beca3041fbb1413335cacf568",
	"assets/alt_forms/portraits/fearow.png": "f8b2124dc087692c07a07190420a51ffaad648c4123b151c8e6d77880d9c6a02",
	"assets/alt_forms/portraits/flaffy.png": "b808d5ca4f99c2a5493d37bff27d866785c5764da9b7e19aee3eacfdb3d917a2",
	"assets/alt_forms/portraits/flareon.png": "dadd6819beab49dc617cadafc701e6a5bcf21a020fec6ac177f862acb83ed242",
	"assets/alt_forms/portraits/fletchinder.png": "0d6b70b0f04612298797fc1489c4442e4c3050058e66bf8b26c33008e788c328",
	"assets/alt_forms/portraits/fletchling.png": "b9fca4235b45bae2390fbcc03260d58ec0371b98ed350f9631e2826915e4d3b5",
	"assets/alt_forms/portraits/floragato.png": "6733a2210fdac37a67864687b899700a15813c380262f4c70ac5dd7a171d8502",
	"assets/alt_forms/portraits/flygon.png": "6b3d794b207a255577bb75a67f4a450b7ec01b811659e3c7b96a3f7667ce4811",
	"assets/alt_forms/portraits/frigibax.png": "de52d35c131f90c83ddbcc64ac4b5f18341a280aeeded6d557d8316b160d791f",
	"assets/alt_forms/portraits/fuecoco.png": "4607b155e444c7536d414781a29d0ad631ef85f474afcf0bc80ee71f3e17088a",
	"assets/alt_forms/portraits/gabite.png": "86d851f274e6d98868bbb5405f0d0033c8eecc4878f2909b94d403fe361d4226",
	"assets/alt_forms/portraits/galarian_darmanitan.png": "a3b0dcd3c2fabc71b5391356b2f6a83771ee18c1f9172dcc648a7d5daccf50ef",
	"assets/alt_forms/portraits/galarian_darmanitan_zen.png": "232bb90c8fd8e11e4225f0905c9562b6cc9eb47ab4dd3d74498088f57918a00e",
	"assets/alt_forms/portraits/galarian_darumaka.png": "170f85f8e4ba2ca8c30834910c0211a9ffe0b894c5dc4754f712760afd1bb6bf",
	"assets/alt_forms/portraits/galarian_farfetch_d.png": "64a121ca6651af7545881d571a58b4ea2528037794120c99fb4743dbd0e0a2f0",
	"assets/alt_forms/portraits/galvantula.png": "1756611ea79305ae989fa7bd06c2d6e628da6189352aa2ad1502cc087d00f47b",
	"assets/alt_forms/portraits/garchomp.png": "fe52a117d23f0f4e67df5fa2d19e8dc0e02f9a0ebbb8722c2043214a3aed0b4f",
	"assets/alt_forms/portraits/gastly.png": "9392695b5022b934af37ffe7c1eaa76064b65dd92325975e2bca8a09a5216dd3",
	"assets/alt_forms/portraits/gastrodon_west_sea.png": "9fe7b7c38c444a96e0f7b24b877689c4419b915b0d587b19bbbf39b786d6b0d5",
	"assets/alt_forms/portraits/gengar.png": "37ba924183c1bbbbca6f75208e2f9c2833ea5c8f8b591add36776ed686cf24ef",
	"assets/alt_forms/portraits/geodude.png": "b3ce877d0bae5c27e9aa2af227b516c56bfd60a4e397fb8a58e888fa3d7ee1e8",
	"assets/alt_forms/portraits/gible.png": "844c40444b787b3db8c56cf97ca541701a4e2fd80a56fea23c90d4dac3030343",
	"assets/alt_forms/portraits/glaceon.png": "4ed596629b31adc2ee4146a552baf183bea2055fd2a069beb3aa2b4a1d5c6287",
	"assets/alt_forms/portraits/golbat.png": "5ab2034174477809ef60714811abbc2a073ef1f8db2834be3d31d2dae7c56cbd",
	"assets/alt_forms/portraits/goldeen.png": "712b7f8fb0512b735c48164fff132cbdceeb99c588bd3ec9090794800bd8f242",
	"assets/alt_forms/portraits/golem.png": "36893e2f705e8628dcdb374de1acf065087a915fd759839a3a01781751978b31",
	"assets/alt_forms/portraits/graveler.png": "9785a0be02a4d77b4214e0d34f54d6cc12b4a93903f042e73b7aa3707065e405",
	"assets/alt_forms/portraits/grookey.png": "c0fc0bc154e4a88d06629b7bba7c150b7adb7ebf2e8f48cc3385c9a7438ef7a8",
	"assets/alt_forms/portraits/grovyle.png": "b16d2486f40ee5080027c1ba9a1b5941757c38261b20b2f39bbe6664ea0c4829",
	"assets/alt_forms/portraits/growlithe.png": "4c8ee2e5fc9d5f9ac8995ade20c0c1b189f8041ab070236b90fffdc68d4164ed",
	"assets/alt_forms/portraits/grumpig.png": "b6ba2a87530992dacdb8e1e449dfe08d33edd161bbed7249082bff68a234c882",
	"assets/alt_forms/portraits/gurdurr.png": "c051e81e778e5c534b0f442da138be159d84b7db6d4a261a767c0d10bef330b9",
	"assets/alt_forms/portraits/hariyama.png": "4da479bfc0b2c4289d776c2a0a1f77fb4a9f73963a9461f391b92ae7073a73f0",
	"assets/alt_forms/portraits/haunter.png": "960d9aaa69fae0e6176bcc8ba18185ffffb6e8114899036e428e3a91afbcb54c",
	"assets/alt_forms/portraits/heracross.png": "a276a9db5de778f1d5e0b0469fe0f74e0d434e5007e91aa35d13e05f140d0249",
	"assets/alt_forms/portraits/herdier.png": "057938fb8b6f00babf0616a66c9e2a290304900153ef249622f81e58d2ca4baa",
	"assets/alt_forms/portraits/hoothoot.png": "85b6b209129179b7ad6dcb2bc5cf7e66b67c05f19193498481a31af70d747a86",
	"assets/alt_forms/portraits/horsea.png": "67b1b7bb6c0f2fbafbeee0ed0fb77a2eff6ccfdfc35387895e8fa86620dec4a3",
	"assets/alt_forms/portraits/igglybuff.png": "0062687cb9fdaa36d45bd9dded86ff523df132906231527f62c0b861a06ea273",
	"assets/alt_forms/portraits/incineroar.png": "72b09e9dbd9ecc693c8436b5eb301ea652f7055216294d8e2206a8daf1f48b67",
	"assets/alt_forms/portraits/inteleon.png": "c2ddf4d02ca1d2287f9afac215823e66e51c7597f94a947308efc752dfc0f480",
	"assets/alt_forms/portraits/ivysaur.png": "027f018f5021a60f6f56c11156780a4d5a719217d3949c7a479f2e7b8ab8307f",
	"assets/alt_forms/portraits/jigglypuff.png": "c5322d558d68996c85eb7aa7fff52600f766b133ee83c74f726f8a4bc2df18a1",
	"assets/alt_forms/portraits/jolteon.png": "49ade446b56e0d53b6d79604f3ae802c5f477e89025fb0e1e59f440e3f7fac81",
	"assets/alt_forms/portraits/joltik.png": "a8574ab116285d0805801826fd359094fe36fbd2cca6bf3f23675a52561c5684",
	"assets/alt_forms/portraits/kabuto.png": "e4719024bb74893fb6a4b3eed6f437bc7bc34919bcbb06959c6ce23cf9ac2a7c",
	"assets/alt_forms/portraits/kabutops.png": "2f98dd7f9b6cdabc8671f26c11c79f5655170e8fabda41168b1ca84f721072aa",
	"assets/alt_forms/portraits/kadabra.png": "1fbe581172847ad540ff508350a51f5d4a40ed124e1b41725c81f152dc0b6be8",
	"assets/alt_forms/portraits/kakuna.png": "bad51db7a1ecc8684dd977c7f07212a5bf7b1d7890df21056d96f31f8cbfca1a",
	"assets/alt_forms/portraits/kingambit.png": "2cdf302db5f92ee9f0951b64f78a415178de8b055d2f8562bf035ac76e51ce0d",
	"assets/alt_forms/portraits/kingdra.png": "3ebb8ed04de377718616d61965d43909f2d9c5a06932766de927aaeb489a3e47",
	"assets/alt_forms/portraits/kingler.png": "94ab705c7765f06ce781eaa917e3b8bfc4ada030daaf0d65bd20d1dbc5d26d08",
	"assets/alt_forms/portraits/kirlia.png": "d6b5b0f28e9d96b3dacbde07f2a37126024abba1b76ed8f1afb0db5280599603",
	"assets/alt_forms/portraits/krabby.png": "9548980bb51027e69aff3606c662c170e3721cd21b5847976401d4c6875fed0f",
	"assets/alt_forms/portraits/kricketot.png": "27ca3c1429dc913a88cdfeefff5ac3e33143fa6393708f4a3b883f246af1f687",
	"assets/alt_forms/portraits/kricketune.png": "505080c0a457f98b8c89c297bffe2a5eb0bdb4122b4cedfd9f40ea3289e90fb2",
	"assets/alt_forms/portraits/kubfu.png": "fcf3b224f7c88676c144f156a744709f3c77c22eb9a210b60918fe36dd2a4d78",
	"assets/alt_forms/portraits/lairon.png": "f8db7fd4a340987c7ca1d26e9fd13da51d5ff7d8fc4e84c91012247fb3b5b556",
	"assets/alt_forms/portraits/lampent.png": "97fd04fd66ab8d411f0f8cbd40bbfd026964026a1ddc5d684e26706a1db8acb4",
	"assets/alt_forms/portraits/larvesta.png": "0ddcefdfc8cb8e6ef6cb41ee1e08eab48960f7f90c37b8a2530d1b459b94d342",
	"assets/alt_forms/portraits/larvitar.png": "c770e2804ca49307c811f8b55cec47a428b6d997b8eaf3cb7343394399b5fc3f",
	"assets/alt_forms/portraits/leafeon.png": "b6edf75b2cdb0e27875721a72638f23cea6f4b6951ba7e899f867ad31b85244c",
	"assets/alt_forms/portraits/leavanny.png": "c70596fcfed904d8bb65106aef9cde68b245b0fc4b4568467a1cc0f3136f25dc",
	"assets/alt_forms/portraits/liepard.png": "0dd712d0f78924f28f64c378dbb6072485170b9d836988973b5c1db2e7198471",
	"assets/alt_forms/portraits/lillipup.png": "b4d93acfddc93d5f3f6223c68ac160700db7f988ec5e93e9daf05115730a1440",
	"assets/alt_forms/portraits/linoone.png": "8a97708da65166b7674a589c983adebd272949da2f600b27035aa9d4c283a099",
	"assets/alt_forms/portraits/litten.png": "87496de71caca8838989b8a8bc72c210df18e6090ee7024f0c143ea3d97e6a50",
	"assets/alt_forms/portraits/litwick.png": "cd1c11397261e3e148bf04e907e71da670f0cc087e554788cb12b386fed9873b",
	"assets/alt_forms/portraits/loudred.png": "8d7e25275ee3e77e7fbd4624075d27c59f68cc0bf63591f2fb5a7657d6bdcf6c",
	"assets/alt_forms/portraits/lycanroc_day.png": "becde02328a431108f6a4613b81da186616159ef4f0d5b5d29998e83bc040313",
	"assets/alt_forms/portraits/lycanroc_dusk.png": "d888bc4a1c91d0bd9cda953796e9d339805767549887e3584d791693b463d052",
	"assets/alt_forms/portraits/lycanroc_night.png": "1e02ce740391fad5215226880769eb3c362c1c74e60149b30535eebd0affc0f7",
	"assets/alt_forms/portraits/machamp.png": "67ac86274ab34b6577eb75e9eb0f04e6aae71cbf049098db2c2248cdcc8c71df",
	"assets/alt_forms/portraits/machoke.png": "30326e98b0c977a8594eba35019b3bdf2d8b5c16d83d3cfdf10ff4ecf6c1648f",
	"assets/alt_forms/portraits/machop.png": "0ca05085b0aa5a13b525639b001f28228d2bdeaeb1fc043ba9ff30bd6abdd497",
	"assets/alt_forms/portraits/magby.png": "1f7534153614ede226de9d08fcc79cb99e4a63bed863c2d17328b7f483d119dd",
	"assets/alt_forms/portraits/magikarp.png": "8ec6783d517b4e733e54de38fe38dbd19497646ae25c40a4cd0c4cd211db334b",
	"assets/alt_forms/portraits/magmar.png": "2f1b053f6063c07bea56e68844794e7c50d4086153397e102fe0ee539ee66903",
	"assets/alt_forms/portraits/magmortar.png": "175f1f4f62802b8f30a80fcbb6e95b0f807bad3575c8f552128efb9d2c983ded",
	"assets/alt_forms/portraits/magnemite.png": "fdf5eb9b5bdfa29eade8c18ffe3105e9896b1536228289dcfdd244718c461918",
	"assets/alt_forms/portraits/magneton.png": "8951331c8388c0fe537e7167a4b4b7eddc400e972970c6bd72d56d6be89f176a",
	"assets/alt_forms/portraits/magnezone.png": "b0c89894f1dfd184e41f862baf9fa27d8f84099862d463a72f16789ec9bdf1cb",
	"assets/alt_forms/portraits/makuhita.png": "74dda9a2b532feadf1599bb87196422e5c0aa765fffed91e2fa9ce9ced7e328f",
	"assets/alt_forms/portraits/mamoswine.png": "bad5f3546056d156f2c44e37035507e2e4dedc1a3dd76a00094a2af761773f78",
	"assets/alt_forms/portraits/mankey.png": "d9158eedbfe2bc05315f29cabb8a726f2c64efa397e239c40a09f732da0e0c51",
	"assets/alt_forms/portraits/mareep.png": "582b7b17ec494743043bc581d9b5abc287babbaea7921d7d16047189c90e875a",
	"assets/alt_forms/portraits/marill.png": "714bd6d0bca95fb8afbb5b6f3358c8c5441d05bd3b3b26a8b3c356b8572b7137",
	"assets/alt_forms/portraits/marshtomp.png": "c5a02966860858869d3a61268e96759ffd6460c1038eab76a76303cc9befc737",
	"assets/alt_forms/portraits/mega_absol.png": "df8020ecaa964ccb13caed339392bcb655443a02d3b40d5607d02dbb50a3741a",
	"assets/alt_forms/portraits/mega_aerodactyl.png": "701d6141eeb482800e667ed866862bbbac0a330b065aa5d044b79939853be6c7",
	"assets/alt_forms/portraits/mega_alakazam.png": "1d364451db7ecf935fe31e512bd543b9fc5470a06d2ea7c6f5e6710c339496ac",
	"assets/alt_forms/portraits/mega_charizard_x.png": "545f7a0b2f298642a649fbc84fb859617c84e05f8e2e7569f81f4da5b7286b67",
	"assets/alt_forms/portraits/mega_charizard_y.png": "ba602f8c53041001ff09fda5887cd36559e980108d71463e8b5d27c0ae7deceb",
	"assets/alt_forms/portraits/mega_gengar.png": "d313ed11aba53a83576c15cb250bf5facb281bc4220a5a032afc1a26571f7f6d",
	"assets/alt_forms/portraits/mega_tyranitar.png": "34aa82af501af1805bf7b730a24928e214d46c0c8ededc1e89cdbfa9ef8a408b",
	"assets/alt_forms/portraits/meowscarada.png": "2f7ca176de9577cffb6b51d60350215de03c325fc9ff397d3bc6298484ba1a03",
	"assets/alt_forms/portraits/meowth.png": "df9afea258c8f92b64d24195cc66b9fe485b8f22d0de69711584c3af9baf9fc6",
	"assets/alt_forms/portraits/metagross.png": "99e249507a9f5fdbbbdab42997f1e8626cc484d59b30d6dd5e633d000bc4580a",
	"assets/alt_forms/portraits/metang.png": "396ab2bd9cee33b81431deee8eedc6b09d21b4d41014fdeee5124e27452c7aa8",
	"assets/alt_forms/portraits/metapod.png": "853512410558569ec54b9413fa279746248b8f2eccf8b703c4196844a37a1af5",
	"assets/alt_forms/portraits/mienfoo.png": "dd8a6e5c6a43078649f47e9500f4aac7a2d7e4f621a0dd828b44aa930a475308",
	"assets/alt_forms/portraits/mienshao.png": "d1a340ef513a4d9e1ce5bce284f4c37beeb53341d06436f047b3beb63b7a8230",
	"assets/alt_forms/portraits/mimikyu.png": "3676b3d473183106c502984c45693fdc1b29f94604a1f8e6c28e18764d8de643",
	"assets/alt_forms/portraits/mimikyu_busted.png": "3f57d74547558ea1203954d6f5b95062fddad9cf04685551cb9ea51b79209c3b",
	"assets/alt_forms/portraits/mudkip.png": "b7b13906935bdb45cb62e2418aae50217401c87b08913a7e8e87aacab4b46a94",
	"assets/alt_forms/portraits/munchlax.png": "9b325ded17ab968911476aa5920ea0997e5bf4c6462a8a6bcc2f514717b53d30",
	"assets/alt_forms/portraits/noctowl.png": "fbd0337b0c919cec747f0b4d94278806e72c061217887cb6eb2219a5f97e9795",
	"assets/alt_forms/portraits/nuzleaf.png": "2751c2b9e285ebc5511813e8a320ee795e4c99efd74fe9f6b9b2dbe9e7ec3917",
	"assets/alt_forms/portraits/omanyte.png": "ac0846f66a2222d0ad7a861e2376d7ef094a24ec18b6b3c9443c6efb1c9e59ef",
	"assets/alt_forms/portraits/omastar.png": "2b81e7514a033095e6cd0405f332609fa5f24ce61baffa200a776fdff6be0258",
	"assets/alt_forms/portraits/orbeetle.png": "49234ef07109bd6e8bca43e7f65667a9e08e30e9abc3dd3d6c040b275eae7854",
	"assets/alt_forms/portraits/oshawott.png": "54567b6f7a9e6f8912255c7d12006789602a48c2d620fe08bbf7bfadd049dadc",
	"assets/alt_forms/portraits/palossand.png": "6c27d4a3386530270e7c7161bfe6f15a05e0b4d4dc4c19b8e75bcf14c4b33d7e",
	"assets/alt_forms/portraits/patrat.png": "3f527172ebc356f3e73a3eeecafb3f2387eaaa8875f08cd9bf8e21e8425b0322",
	"assets/alt_forms/portraits/pawmi.png": "d6da38df54f46a671a27666c020de9cb7134cc0278a593a9801743ad6bce6992",
	"assets/alt_forms/portraits/pawmo.png": "c1e33e0ba9728048c578b51285c2e171181f7282d7876fc43b790c22c4bcf4fb",
	"assets/alt_forms/portraits/pawmot.png": "97fb43c1e7d8cbb6b229647159eb6994685b117020cf5a099a134975bd19858c",
	"assets/alt_forms/portraits/pawniard.png": "90fbeb96c3f8a78ba8450b62a65e70934d9531cfde771c1bf136481d804f0556",
	"assets/alt_forms/portraits/persian.png": "cdf30be7d31fe1fb4b4f65de0e41f3fad556cb04a9ff2fdd6527d001f4a2b99a",
	"assets/alt_forms/portraits/phanpy.png": "d0a1ad8b2f6c6d447b4e30b8266819ae06f3822ce5c7f1cf9f5794cf5bcd0a63",
	"assets/alt_forms/portraits/pichu.png": "3292ef32a7a77bbc4ae47ce931f3fcb97389464948d0c5175f202aed4e6f6149",
	"assets/alt_forms/portraits/pikachu.png": "80eab8ec2f746e49e6041de79e84aefff512fe9878af0b5dc9c76ee5976d4b23",
	"assets/alt_forms/portraits/pikachu_libre.png": "cdaf53cae3a43abdd26c9d674fabad7c9ccea782871f900e49e1e345f108870f",
	"assets/alt_forms/portraits/pikachu_surfer.png": "3ec92c20b788a29e7a021dbac628172ef372075d5351254800f1526c1c4fe083",
	"assets/alt_forms/portraits/piloswine.png": "90624344e46276a38b6b8389928240e0234564faaddfca687c1813ec65556f5a",
	"assets/alt_forms/portraits/piplup.png": "44cc686bab549aabc330aa2564d437a946621b1bb50c121bb7e9c9433d1632a1",
	"assets/alt_forms/portraits/polteageist.png": "2ea9e84145791265247833deeeed5eec254ebeee212f9c6aa568ebd15a9d612c",
	"assets/alt_forms/portraits/primeape.png": "f80c231f8c0162b0b0e810cc76d100bfe590d0fa91a9301c241383df55dcb933",
	"assets/alt_forms/portraits/prinplup.png": "86e2c7f280f31257c12ef840602f84692b8fc7634cd23cea49f1f26bf52f80f6",
	"assets/alt_forms/portraits/pupitar.png": "63dd7a5cddd36098ed7b829741b121aaaef10baa0f62606db52d762a3e7e1eab",
	"assets/alt_forms/portraits/purrloin.png": "604294b3d908bdee5a223c1d7513a3d5a26d9f66ddd2ba3bc4df4fe2c2d141ce",
	"assets/alt_forms/portraits/quagsire.png": "3f34bf73c5139578a92d7b6313f7f366f92a5d8c6cbd643553d5334acba30d15",
	"assets/alt_forms/portraits/quaquaval.png": "ad19cbf407522f8571ebf9afefa0f46800fface93edec88301f43e2a6e6fa8ac",
	"assets/alt_forms/portraits/quaxly.png": "8ca0d3fd786e43a7ee0a0c152af444f0c6d9d7b2e9e30f6b9488553c1ec6bb9a",
	"assets/alt_forms/portraits/quaxwell.png": "1b3125a479dd7c864272101ab35562b1ec34a4c25ca9db94554c31aa30b727c5",
	"assets/alt_forms/portraits/quilava.png": "ddb87822d1f9e4a5eae648058decd74bc2115868ac2aa9c8ecc9aa089a9932e2",
	"assets/alt_forms/portraits/quilladin.png": "932b15b8d2b6a2cb3b00238da4fff6677037d1c4b2219cf6b0aa96b3d22aca41",
	"assets/alt_forms/portraits/raichu.png": "a318b2d645de9e7ad06f9249bc0a42cfe2d3a0b3a720f08b55ac34aaeddecbe2",
	"assets/alt_forms/portraits/ralts.png": "a361aa87d09458bcfcebc4eb2694ee3c0b7d6804a219accc2c7a0e0514a451e0",
	"assets/alt_forms/portraits/rampardos.png": "a15990fc17b3576d19b3db95ccaf3e1bbdf835c23f02d1a5f6ef71a2319187fc",
	"assets/alt_forms/portraits/raticate.png": "3c528d86ca17253caac67cb9667314806ec422daf90fd9927a356aeea39cd241",
	"assets/alt_forms/portraits/rattata.png": "0829c7f293194f940189f4e3c232efdbee5bced8d34e08653d4c477778699a2e",
	"assets/alt_forms/portraits/reuniclus.png": "6a134bb0fb3179a3a904e25a17c9c3c5a047d66eec3710973f8f8bce328b5154",
	"assets/alt_forms/portraits/revavroom.png": "459b9448dd99af3b0b04f85c86d3b91e8553f24c61d24d624e7e547dd07658d9",
	"assets/alt_forms/portraits/rillaboom.png": "f3584646d371e31d0cef92e9358930f7ba3a0f56367060e8250816de5544350f",
	"assets/alt_forms/portraits/rockruff.png": "ad7091f5d168de687d9d035751afc12545ce47bf65412c7c0c2b376d4e4ba2dd",
	"assets/alt_forms/portraits/rookidee.png": "f3f65c400263b7affe211946c199c233af8eaa75bbfc6661d50b80c3076a3ea5",
	"assets/alt_forms/portraits/roselia.png": "c6d7008d5c6f02c3b9bac15bab9bc0099cbaf90284fdb6511d00a48d349a2834",
	"assets/alt_forms/portraits/roserade.png": "12d4da970b3cd0a36fcc4916b5dfa991e453d0a4b7105c4b2c68fb1f0a2e6fd4",
	"assets/alt_forms/portraits/rufflet.png": "bc65d6eefb8ce26ad03f61dc1ef5dc80f5a9c498c909939029a565ed9a7f48b4",
	"assets/alt_forms/portraits/sandshrew.png": "4e1697ee6137216e3fa29213d13f3614c04e657af8a327abbd805d02748f4799",
	"assets/alt_forms/portraits/sandslash.png": "6338e7c54e543b012600cb62f5304fe6b0b1806e0f12260f057fdd0860d0a62f",
	"assets/alt_forms/portraits/sandygast.png": "54749deef95d920a2197bc479983f0c6230ad65ff6ca043f1e1b614041750bee",
	"assets/alt_forms/portraits/sceptile.png": "8597e332c5a6073b4064e94761eb3d0e4c3ca5be884da6d0a2408cabcf29819e",
	"assets/alt_forms/portraits/scolipede.png": "d108dd2ed3d45f1b25b4ffea115d7732619eb1fdc0864479d426f9619428468f",
	"assets/alt_forms/portraits/scyther.png": "4c7d7550a3829bebceb5ee33c2a7b60c8d1c8702acde65eca51c452d74fec935",
	"assets/alt_forms/portraits/seadra.png": "4052ddc07ea6901b6cd9039c49855dacd5a7d010ecf4de5bbe0a488ac3e5b3ea",
	"assets/alt_forms/portraits/seaking.png": "d59bc2fa7b756fdf8044a8320c2b1387aa930c88b317921090360e5453bddab9",
	"assets/alt_forms/portraits/seedot.png": "f32e3875d871fae404d09af921d706a2bee38ca5654e50d865e61ac1682ef5a5",
	"assets/alt_forms/portraits/serperior.png": "17a1fa92a4f9daf37f79f5dadecc1cabd22b5cf7ddf78278a29399027bb47200",
	"assets/alt_forms/portraits/servine.png": "6a9a1c9e24f0fbdfc8f6d8b9cc7996f4a4295cf7dc262ce9ea14f1e17ed59ef9",
	"assets/alt_forms/portraits/seviper.png": "63df36490cdc7a4bfe4c45b32782ca94291cb9c42f4faebb62eedc1b2e4b692b",
	"assets/alt_forms/portraits/sewaddle.png": "c8c5bb2fd0831ad9f1371571b5f685f81659359615dfcce7b49bcec910f253a3",
	"assets/alt_forms/portraits/shellder.png": "116853b7425cbe02dbf7e87c96694792d0810bbc5c667cc1b06fb96680f81a7f",
	"assets/alt_forms/portraits/shellos_west_sea.png": "c0fe5bb9dcb2d0083e6063a66dd57783c0051967bbf5eddf40b63d6a81e4da10",
	"assets/alt_forms/portraits/shiftry.png": "c4c6986dcd7c481b0beae30ff16105a58652effb277ce289dc1a23b731fcccfe",
	"assets/alt_forms/portraits/sinistea.png": "01967d2cba2bcf39cc9754cee6165a93773392f6d7da8a4e781ab58bf8fc8541",
	"assets/alt_forms/portraits/sizzlipede.png": "e1ad0f8aa90b253a05787280f64c6b3a4a73a2bbe2383f3160750575402e8480",
	"assets/alt_forms/portraits/skeledirge.png": "0a52ea7aff9434232a668349f039d0e312f545494cbf72615e2dbbc03d7cd836",
	"assets/alt_forms/portraits/snivy.png": "5aabd5848176342e8f4cdf81ce6f696d484be8417b855091eb2e2b251622c93d",
	"assets/alt_forms/portraits/snorlax.png": "89c662e4cef85e58ecaa1c9a82f1bf2b8932ac4edbe7d9b02037cb063811c41c",
	"assets/alt_forms/portraits/snover.png": "bb42aed07c0484e49935dcc041567ef2e57415bce2046fe4338215fc32c1f0b6",
	"assets/alt_forms/portraits/sobble.png": "9612c2f4438b48bb97bc620599af783c144b07441e21c0f9ea87643c475ab051",
	"assets/alt_forms/portraits/solosis.png": "c9aeb6d4be8044b5f24c67100d0946f7e95dd6ee3fc60e14706af09c654eea52",
	"assets/alt_forms/portraits/spearow.png": "51e6c8548f455d3fa59aaebd218028347f5fef3048e8e6d1b59699a8c25a62d6",
	"assets/alt_forms/portraits/spinarak.png": "711219c00b142cca052369bc7114663f9d5bd4221e5cf1850ff41959ad742933",
	"assets/alt_forms/portraits/spoink.png": "da58a59a3b4b19c0f0027be09919844181c84603d3214eaa328ab83330df678d",
	"assets/alt_forms/portraits/sprigatito.png": "af3610636e9c44ac99b73cce15b947f07bdae6f4a993c8f15f7a8802dfd5f138",
	"assets/alt_forms/portraits/squirtle.png": "3f59570c82c6167a9c3fb3c3b47d05f8e182945285eda8d03f574b9af9f1411f",
	"assets/alt_forms/portraits/staraptor.png": "246ecaf4299ebbc3d2a4e5d5cff5c5119e839feecd8ef00918648332d34f9946",
	"assets/alt_forms/portraits/staravia.png": "bbb245308538004c48890244a5e675812aca396a3374801632cde8176a971075",
	"assets/alt_forms/portraits/starly.png": "d2c6aa9dd89d346ca4cab4b626752ebcb90fe5b5d56abdee6d2769302b2ba864",
	"assets/alt_forms/portraits/steenee.png": "da31623d8d04ec2a68979a7c2f63922787b49a1a956a451033f85d263c713075",
	"assets/alt_forms/portraits/stoutland.png": "0a145c463e2da7d35029835b28cd00ccb9588bfcfd2363f0a433e0c1f2e81760",
	"assets/alt_forms/portraits/swadloon.png": "5d2f78510ada2b91a4cbef9a3b01c7e7d196b226fa360a5b688393b8cf9c478f",
	"assets/alt_forms/portraits/swampert.png": "1106f278f22b6f2469293d719fb6b40740e9921d2f7540c8bc2e6f0938497f8d",
	"assets/alt_forms/portraits/swellow.png": "d44d12fdbf8bc0e938ea79d631223242985bd822edf62e2e17fd0c01eaf4657b",
	"assets/alt_forms/portraits/swinub.png": "bad5f7e3149189f5df189c96ec728b2305e3e1e305117cca2a0df33254bc5be9",
	"assets/alt_forms/portraits/sylveon.png": "b8ec1564b35138453c86eea82e7aa6143b35351e71bb488fe7a08186ca4cb22e",
	"assets/alt_forms/portraits/taillow.png": "7d413b028389e3a039d66ea45be5f1b421d2f2ba2f5aa506cc143d23852e81c8",
	"assets/alt_forms/portraits/talonflame.png": "dec762b3606c78c4c75c500d37e37cc12ab520255ef2ff14d5c99c8b090b8e81",
	"assets/alt_forms/portraits/tangela.png": "336e8740cc466de4ed099b448bbe5b8f516dd8596275158a95f6f818c303a2d4",
	"assets/alt_forms/portraits/tangrowth.png": "e1da0cae4a9c3be48743e1b724b982a8da445ed30db11c621444808388e3a3b3",
	"assets/alt_forms/portraits/teddiursa.png": "75a3a28d883d84a67c629db450fc5e8c600ece9a88d304156150f67bfbab12ca",
	"assets/alt_forms/portraits/thwackey.png": "57cab9dc9c181bfdb6f39cb335eb2ebaa8417a480cf1c1491dd9a0b885501af9",
	"assets/alt_forms/portraits/timburr.png": "fe7ab845ac59200b35308383589941cbac6ca88b41f1a79f11d7f768f482015a",
	"assets/alt_forms/portraits/togekiss.png": "c00a72b0443f76e5bf4fdaedd81d882669ee3dfbf6cf1197e9e92a87925410fa",
	"assets/alt_forms/portraits/togepi.png": "c8f12450888deb818d85cafb8273c7c097ca1a413f1ca99a139400816946ddf9",
	"assets/alt_forms/portraits/togetic.png": "4672109d628f3eeaf471542157aca21b2098f400aba8ad1d3cb3cc9547a44643",
	"assets/alt_forms/portraits/torracat.png": "9c86d818eaec61f66763c8cb0fa43456c81251367642ab22d04ea5e5a018fb97",
	"assets/alt_forms/portraits/toxel.png": "f154cd8432001a3a26ea25fe2bf00788e2373cb0231e193f656f7995e98b4590",
	"assets/alt_forms/portraits/toxtricity.png": "9c97a464631e09577b0bc4bb7f36acd179e47e604b9d40780db1bde62e1ec7f9",
	"assets/alt_forms/portraits/trapinch.png": "b92d9f7d7526bdcc8c2402a226be90ae5fb7656b9084883d63be6bd790b80c99",
	"assets/alt_forms/portraits/treecko.png": "02c49245f1542e501756520bbb34143778894391fc9e2649c271d54e7a33bab6",
	"assets/alt_forms/portraits/tsareena.png": "ed99ea609b6560da92c1a1e8f2041313a170431e5a5462fc8ba8c602d1bc68f1",
	"assets/alt_forms/portraits/tyranitar.png": "5a29f5686e94e1afd05ea7ab3dc3332ee92ae5ea171a1c428b42ecbf89a20558",
	"assets/alt_forms/portraits/tyrantrum.png": "6453ff4b987195b94878b31933d7ab57394dcc52c9c624ad0e5d647777e783f2",
	"assets/alt_forms/portraits/tyrogue.png": "10279304125fccc40b07667a1a12ed98fe664f89f55c8befd3ea6ab356e0ebde",
	"assets/alt_forms/portraits/tyrunt.png": "5f0fa0d99dc11b03af0a74bcc720a54b5552cbc742c28bb371c7907cba9ffa15",
	"assets/alt_forms/portraits/umbreon.png": "ab53129dcb348ab841165761fc0f5c19de45eec5c3e7eb88281bf7577b3c2134",
	"assets/alt_forms/portraits/ursaluna.png": "5ea8d228fbf890ee96458ffee4edbb8104167880098af9ffb1b61c6dec81acfa",
	"assets/alt_forms/portraits/ursaring.png": "72d0cf1323b0bd357507b771d1e87f4cc5bd44b015dada666d64b2260f61446b",
	"assets/alt_forms/portraits/vanillish.png": "5c99647896f37064293197efb199721220162ea6fe811e2e83a5eb651332965b",
	"assets/alt_forms/portraits/vanillite.png": "90b92773054b9f822e49b4280d2643b96cdc8c6024397b70c637b60ab79103d2",
	"assets/alt_forms/portraits/vanilluxe.png": "23b36a9e1ee4ecc8f838f4df827d861482e79b835e5aaadb67c458075f13706c",
	"assets/alt_forms/portraits/vaporeon.png": "5cb4919ce4b0d3b4fd06023b5d3cc63d55d5a84e801e11eead64a7d928099d20",
	"assets/alt_forms/portraits/varoom.png": "3ac0fdb7b6bfac8ce5effd7039611d44f0266b9a52dddb17f741af7748f5e431",
	"assets/alt_forms/portraits/venipede.png": "00421983bc6b0b41e61a4ffd231be4294c8da321f3331b9e3ae8765782571c85",
	"assets/alt_forms/portraits/venusaur.png": "174c0f36ccf844a06108c2289aa7286fe9ef96ccaf9eeab201800e0b1519e549",
	"assets/alt_forms/portraits/vibrava.png": "509bb7c5020a0c128c0690658bdbcac47dfa132e14c8a089656f3f9de9215060",
	"assets/alt_forms/portraits/volcarona.png": "a93356e0cb5c1f107b3f494926a3c06eb8aa3b129a59050261dbc74a8d1295ed",
	"assets/alt_forms/portraits/wartortle.png": "e0ddfcb80647ecd2917cd1d0e6638cb8a40ad1e120262d07a0aca4a38fcb14b8",
	"assets/alt_forms/portraits/watchog.png": "b8c90d1aef06210f5258f191aeec9af9751c77adcfd0f7a3241167dfa788cba6",
	"assets/alt_forms/portraits/weedle.png": "d08378f5c8b15ceff3ef4c498571e1bb32b85d1243cceae84c55c61c65ea4129",
	"assets/alt_forms/portraits/whirlipede.png": "b0c95621782eb47ca958749792eedce2c82c53d60718d12b647b3f73e9cc7498",
	"assets/alt_forms/portraits/whismur.png": "43f2c02094f97296cdab1c11deb381fd11bcb912680766933366ffb6c05c09c1",
	"assets/alt_forms/portraits/wigglytuff.png": "8d5f14ccfaba7204975cd2ab0b1e1529d3e6842835f4778afab276e82309b876",
	"assets/alt_forms/portraits/wooper.png": "f57461684c1264f84b5b2a66730c947fd61226c6d19a501400ab78e518afd320",
	"assets/alt_forms/portraits/yanma.png": "aa3a62cc51eac74d10a51cf3a8937e77a947f3230db2752ce8f3bc4f77628460",
	"assets/alt_forms/portraits/yanmega.png": "a217f05b36de4405e3d920b781f0bb1b76b040cdf10c94717af68ba1380a7d5e",
	"assets/alt_forms/portraits/zangoose.png": "cd2547ff98be7f913596c06e77af1c2e61adeff4823f4da5a17ae55efdc45ec6",
	"assets/alt_forms/portraits/zigzagoon.png": "45d6225dab02eed5d644d26788c19712dd05c8f420ecdbf03eb9d999978ab104",
	"assets/alt_forms/portraits/zubat.png": "315fe6206ecf7201e9269c37bd26f9e5f9f4470fb713fba3b77aeefa973000bc",
	"assets/alt_forms/sparkle.png": "a6bc839be2b4ecc25acf4c0c84627fd383669cb796596733aa4b39a70ab82e16",
	"assets/alt_forms/sprites/abomasnow_shiny.png": "799c238fdeef3fbf124cbc2d66ac23e1907b1d93c41676c7dcd05d8014edc034",
	"assets/alt_forms/sprites/abra_shiny.png": "81aabcc46109446e3c3b625db4d63f0a7aa1a5f815e7c2cddeb1e88ea038b74a",
	"assets/alt_forms/sprites/absol_shiny.png": "3fdb0362ad52e7e736458be2ac3f3053dce95a71c569077d8ee40efa179d413d",
	"assets/alt_forms/sprites/aerodactyl_shiny.png": "8a7a34e367240125b7ef271089d233e11f3cef168e4fc8463a1d9b003d0e9286",
	"assets/alt_forms/sprites/aggron_shiny.png": "13d0b21af8ca237515fbf2b0ffaa45f32975960c901ac7e4f11d953bb2b29f37",
	"assets/alt_forms/sprites/aipom_shiny.png": "a05d0dbc4b5c6ea5f06798a9df062f84246a94144a09b8d657b77187ca301236",
	"assets/alt_forms/sprites/alakazam_shiny.png": "4c26b6e099b2409bb9ead84d6e7a2d1a15ebe84a11e631d7b89aa0be39e1e283",
	"assets/alt_forms/sprites/alolan_geodude_normal.png": "f94582c5b57d11089ecb68d7bb92d307d83804ed83d33342c699977e2a9a68c7",
	"assets/alt_forms/sprites/alolan_geodude_shiny.png": "27964a4743ff44c70cc6a63baeda978d9cee51cf62a1fcdf8324a0fa4646d658",
	"assets/alt_forms/sprites/alolan_golem_normal.png": "49aab8773ca4ada2df22701006510eba5d5d7b20fe04a5d626776c286a8c4212",
	"assets/alt_forms/sprites/alolan_golem_shiny.png": "e761a5e7bdeb2966736f4480eae4cc3051fe4b19320adb1767c33edc6c609e9f",
	"assets/alt_forms/sprites/alolan_graveler_normal.png": "666ddd84a01473d8ef89b842fe13308d1a2fbf25e6a0365da4925fb7163d4751",
	"assets/alt_forms/sprites/alolan_graveler_shiny.png": "a22d0dc5a764316ba703ebd1dcc2f1ad540cedd8d9a53ee246479bc7641c817d",
	"assets/alt_forms/sprites/alolan_raichu_normal.png": "943185ed7461082e79a51891aec6bb348b863d5f940d77dc0d799dc4a725013c",
	"assets/alt_forms/sprites/alolan_raichu_shiny.png": "bd431d3f612c616fb0d8fbde054af77a5fc56a105fecb3ab6c63372dc9a0cece",
	"assets/alt_forms/sprites/ambipom_shiny.png": "0ade27ff7cffe94dc4ba94be16b3e898bd251de6d77a6a53997ec5420dcffe70",
	"assets/alt_forms/sprites/ampharos_shiny.png": "77e6d80a7c63227f3f522f89f777b520982ed69c4dfc4a01f45b2325668fae34",
	"assets/alt_forms/sprites/annihilape_shiny.png": "ad93a645bb127f51457ffc6e75987651285dd40f6b95f68695f13b71ca897763",
	"assets/alt_forms/sprites/anorith_shiny.png": "081d9a8a33d86ab6c67ade1e57741e310fb91bde880351688a8363cb140a1c17",
	"assets/alt_forms/sprites/arbok_shiny.png": "982aec1724bb5ad6e8c88e2e0c03dc91722e39d2d1acd6458a75bfa2070c5f2e",
	"assets/alt_forms/sprites/arcanine_shiny.png": "128d307f94d2f39429a44efedb0b42c351471d400cd9ad01c81fe85667523d19",
	"assets/alt_forms/sprites/arctibax_shiny.png": "c4a34435ec404f14ab4028b31e74b7601a8d10c179cd3aed4707060812ecb0d2",
	"assets/alt_forms/sprites/ariados_shiny.png": "5b4dbfd3e1149efc282aa404e3891951088f9355543b435c890dd4c8e29f7f97",
	"assets/alt_forms/sprites/armaldo_shiny.png": "8f10e446ef80349cf20df446de2fb17856a2ffa913667c6347820bdc3e4e6032",
	"assets/alt_forms/sprites/aron_shiny.png": "4f3bab00889990a27ed18fa6b94ed222ef5bee6701657b229a9c5fc15aaa647f",
	"assets/alt_forms/sprites/azumarill_shiny.png": "ae0241309a90cd9e93b4fa52b231752a1d50aa9b9552339b93109235bf3cbf48",
	"assets/alt_forms/sprites/azurill_shiny.png": "441b36227a3d074069df9499991d2f7e09f8b7427b4fac2a4716e0dd883c6f5e",
	"assets/alt_forms/sprites/baxcalibur_shiny.png": "8a1273859291eb59559b4c72fa1fd61785d3513a4d6a1e2a520b43e43de1d96f",
	"assets/alt_forms/sprites/beedrill_shiny.png": "385195c903ddcf14a6005e2e7d5199477fb302b461c53c4b3447b796af546a88",
	"assets/alt_forms/sprites/beldum_shiny.png": "5ca452d7d05c071c917696669e121080ca8ef3e55e6aa88f0fe14d5e40bfdeb3",
	"assets/alt_forms/sprites/bibarel_shiny.png": "35d5b04a2fc1adf75ce98390619ffa971523af07aaa615020c6045423ef2dcf0",
	"assets/alt_forms/sprites/bidoof_shiny.png": "a75eefccef217586214968355508340db297235c28d826f3c85d22c76efb3823",
	"assets/alt_forms/sprites/bisharp_shiny.png": "c5c72bbc8a0ad9433c1df1383cd586fc1569bce54377799f322c923577248403",
	"assets/alt_forms/sprites/blastoise_shiny.png": "8a271e29a9d0e43c25df2c2f77e4f2cd0ca73e5ad9a335507111ee0569756f77",
	"assets/alt_forms/sprites/blipbug_shiny.png": "b3abbf9b176499d7a0e178d9cc1f50b60003c6ec3b7850e438ce8947b364646a",
	"assets/alt_forms/sprites/bounsweet_shiny.png": "56053fa919af55fd6cb45111f4615c49c6f153065eef2a05da72069d50ff1138",
	"assets/alt_forms/sprites/braviary_shiny.png": "50f79c21b9accf1efef48da194d488048766b3e544f8177fe8bc61467924747d",
	"assets/alt_forms/sprites/bronzong_shiny.png": "013f8125d3e0d3f52719d76c2e79b8519a92dbb7ca6c19a37f7590dd5434c8c3",
	"assets/alt_forms/sprites/bronzor_shiny.png": "cc44fd870f0e0239a513f52d10c2a64926bfe9fbd9076b870744a3a9ed9d5f55",
	"assets/alt_forms/sprites/bruxish_shiny.png": "fcfab17eed589fa4ebf258ae0f5a52f120246e3ba81bd7be542ac06cbac56822",
	"assets/alt_forms/sprites/budew_shiny.png": "0c0e97f7b4b3151e8f8684b622b6f058885dc094011d447b4aaf1847a7794f3e",
	"assets/alt_forms/sprites/bulbasaur_shiny.png": "f6360cdd2c58a010c285f4aecedb3ca24a1e80756f14eb602df183ac64bf3c88",
	"assets/alt_forms/sprites/butterfree_shiny.png": "cc97d6b431b49e8229842a3f46197953adeabaca99f75a0b7e2e4e026d04a7a3",
	"assets/alt_forms/sprites/carnivine_shiny.png": "7f4ee67b8f977c47fedb500d4ddea745f46846688ed79e8061efe274af8d3436",
	"assets/alt_forms/sprites/caterpie_shiny.png": "aefbf7fd9cca4d3202d66e3ee7f9120b22b7145fe70329d79465cc91506988f3",
	"assets/alt_forms/sprites/centiskorch_shiny.png": "82b18cfa79832ac4f1999fd4cf8bf5ad3edeeccdba9071235afe7bb0ba14a2b8",
	"assets/alt_forms/sprites/cetitan_shiny.png": "90d055a359e16efa30d6fc02bee2a22bac43257e67656458f3f6ab7292e5b9dc",
	"assets/alt_forms/sprites/cetoddle_shiny.png": "e402e08c126bc33080579af7c1a4ce5fec24aee22c76ddaf49cfdef186a40f15",
	"assets/alt_forms/sprites/chandelure_shiny.png": "caa3591399e9799c0cd910f8f38290de1ba189c3209240376aa24da3378e44aa",
	"assets/alt_forms/sprites/charizard_shiny.png": "5ce2207befdca36ebe0b66e0d980934a06e7c642d30564cc51d2a56d50e0c0d6",
	"assets/alt_forms/sprites/charmander_shiny.png": "e2101cd99f2849089128fdd60e6f9c929e21e055c313b74d0559c98aed7a005d",
	"assets/alt_forms/sprites/charmeleon_shiny.png": "bee1b46d6c99ff814825b3ce416424b8c12705f4e1ec96beb8e113765d0a08c2",
	"assets/alt_forms/sprites/chesnaught_shiny.png": "3bbb4590510bbc5c57d13f2b9e3560e00f0803d2289f96222a2f4dd4a46b8ba8",
	"assets/alt_forms/sprites/chespin_shiny.png": "4ecb533130d8e1d94cee1ccbd546b9ee16c6b9c00336bd52ffae3fa271c556da",
	"assets/alt_forms/sprites/cloyster_shiny.png": "933ba7169bfdc67542f2e4cbb1cfa4b78bcad8b85b77da57b93118749e2c634f",
	"assets/alt_forms/sprites/conkeldurr_shiny.png": "f6a41e07d4c32ce857e1ae649af98d3cd66d3868a695438ef9437a15b1c21619",
	"assets/alt_forms/sprites/corviknight_shiny.png": "2992ca280cd57aabff4a58b5b7afce936fac4d80acc95278a4308dafd933548f",
	"assets/alt_forms/sprites/corvisquire_shiny.png": "b43cd2aa582d9fd2a8b31f5b9f6fbf827a2babaebec1ef03a5582d16e2d4bab2",
	"assets/alt_forms/sprites/crabominable_shiny.png": "f9ff7473fd5359efa777a04828fa905a75a5ccf240becfaeb0135dd589380afb",
	"assets/alt_forms/sprites/crabrawler_shiny.png": "99768a5df7c34730ffc7a80c05f0d9c4057b86ab9ab59be166a32bbfce99fde1",
	"assets/alt_forms/sprites/cranidos_shiny.png": "bc98dcc24530579c3ae40b8e3c97a444dbc710c8cd2cf9916c52cc28f02f103f",
	"assets/alt_forms/sprites/crobat_shiny.png": "611219ad74375ccd11bfca4c741ce8cae0ea77e4176f43fd9f83f285c7c87558",
	"assets/alt_forms/sprites/crocalor_shiny.png": "01ae582ad5be91dda580d48724a70ee31253a851b3882755ca9a717d4d0781d4",
	"assets/alt_forms/sprites/cyndaquil_shiny.png": "b224f2792672994a6c5c572c730516bc5193b896a2ea4cd602a30e08febbc2e0",
	"assets/alt_forms/sprites/darmanitan_shiny.png": "7fa7f951c897c55b9e41bc5d6f03d0c44cc758c73c0aebb759c46aedc24ffe48",
	"assets/alt_forms/sprites/darmanitan_zen_normal.png": "9d072de8f3a5953c1f702eee7b5b0ae0c87531fbb7f58ed3733a193b92139308",
	"assets/alt_forms/sprites/darmanitan_zen_shiny.png": "e8674edd53fc14e815f3aed97a2cbf9bde0cfbe94770366c5ee7fb3e461ffd80",
	"assets/alt_forms/sprites/darumaka_shiny.png": "352c511e5487b14777ac1a10e805e9dd7bf65bc5ab64fd052a4836a05b75d0a8",
	"assets/alt_forms/sprites/dewott_shiny.png": "da480c424d935591958c45349b3b423c412da3e929a3cce43dcb3c5d99a71ea2",
	"assets/alt_forms/sprites/dodrio_shiny.png": "24ac8de3901d4134e388421606c90e85c98d0bbfeca098cca7abd3401e5c9b16",
	"assets/alt_forms/sprites/doduo_shiny.png": "98107e219f8b5f52054cf0e268dc88917dd3d098e9610a96e8dbae2ba3db8e5c",
	"assets/alt_forms/sprites/donphan_shiny.png": "9b5ce507ed18dcc915461abd453bf01ace641f796a0eb58b6d74c09875eacdf5",
	"assets/alt_forms/sprites/dottler_shiny.png": "5453bec8158553e2ca4c958fb4a723e8cbba04a33b02ad6e5d0cc1995cf388b4",
	"assets/alt_forms/sprites/drifblim_shiny.png": "f19f6d773ea44e013b678b545eb02165b13cc3daa1e70b2ef936d0ecdf06bd4f",
	"assets/alt_forms/sprites/drifloon_shiny.png": "ab59eb1c9faca074f3df1f6bb5d8d3733da10de5fb62212b59c6ec5e94eb386d",
	"assets/alt_forms/sprites/drizzile_shiny.png": "1e6af6d0447873dce62adf865b923343c0c1d84c283fccfd55ac0a90f207ccfa",
	"assets/alt_forms/sprites/duosion_shiny.png": "fd953b5b6af6bb94f20ed7cde8143175c99360e4a07a364bc43af41b3c104d86",
	"assets/alt_forms/sprites/dusclops_shiny.png": "3b4369d834c4ad0cf6ea5bbcb958e670d54dd0d981ad48f95c9a8909399ea88c",
	"assets/alt_forms/sprites/dusknoir_shiny.png": "319eca7234c23407580b73ba9f73bdcba7a36248f0e3a6a78081330aac977121",
	"assets/alt_forms/sprites/duskull_shiny.png": "bb2460ad6075105bf79790c8294e72731dc96e81c6ed1ea308d11e8e15f758a2",
	"assets/alt_forms/sprites/eevee_shiny.png": "9aaa979c6a25d41221cbb70a5513d8ce1b7c3545938ae7b14de5af59e6b2cdce",
	"assets/alt_forms/sprites/ekans_shiny.png": "5c100859cd3db7de2af31fc3170235325e630b68d2404455a274a1511e909cc3",
	"assets/alt_forms/sprites/electabuzz_shiny.png": "a6cb8b989e164332f330272b7630322fc74f913e417f599729d4cecae6ebcd2a",
	"assets/alt_forms/sprites/electivire_shiny.png": "ab16f5215c44545872e9f8b60b95ad392d6177a50e932de94a9b76174ea20b89",
	"assets/alt_forms/sprites/elekid_shiny.png": "d94e0d448c6aeaab41e8b287a32582945407d28d9fcc2c5d63f96bcbf7f92112",
	"assets/alt_forms/sprites/empoleon_shiny.png": "9d14612579921529fe20328beb22f3db1d0698b7f959eecbe10c93cf682e6ccd",
	"assets/alt_forms/sprites/espeon_normal.png": "9b7ba1f8673fecb8dbdcf73305bc13bf07f029760705d5f3c9fedf6e87aed02b",
	"assets/alt_forms/sprites/espeon_shiny.png": "b21a4e885bff22e5eee45b34aa95910f4d22e3cbb4eb09e6bb95ea31e3e91ee8",
	"assets/alt_forms/sprites/exploud_shiny.png": "b515494cce4ae710de0a561aefe79c6ad0ea169c404ad4a5252e835fb0ba37c5",
	"assets/alt_forms/sprites/farfetch_d_shiny.png": "e698c0e273dfcfa26e4b2dc7671a2177c11b500034191cdc21edf1e04357a6a6",
	"assets/alt_forms/sprites/fearow_shiny.png": "bf0a96d60afd7bb01ecebb5352a0f8e69881fa739a22de9d47f6aae8ad604541",
	"assets/alt_forms/sprites/flaffy_shiny.png": "e7715d3e799d117f1d3656796bf1d1a21469fac58baebbd24f97f061c7deaa6a",
	"assets/alt_forms/sprites/flareon_normal.png": "bec509c322827d6e03522c172d8bee2a5d372d2f69c9736c235c56bbbbd19bc9",
	"assets/alt_forms/sprites/flareon_shiny.png": "2980b95a5c08f268209dc96931d1bea6ac4457199378418a6e9781ab8fc42e04",
	"assets/alt_forms/sprites/fletchinder_shiny.png": "5c489cdfdafb3c1bb00bff143a372927e0f60f60ee4d72390737bfa79bd914f2",
	"assets/alt_forms/sprites/fletchling_shiny.png": "d59bce4f81ee6ba9de8efba98ec5633bb60626957409f840f66a90b025353e27",
	"assets/alt_forms/sprites/floragato_shiny.png": "b3e7fc962f513ddaa380920a6a836e1c93062a568ceca639bfca7c6810dc9808",
	"assets/alt_forms/sprites/flygon_shiny.png": "cbc9630f86cb3dbb7296e63c32dcb76019878ef1e55242049674f96ff8fa93dd",
	"assets/alt_forms/sprites/frigibax_shiny.png": "968a96306f880cda9499a44ef8998b9b52bfc70cab9b44e9ce7ecaff7eae7871",
	"assets/alt_forms/sprites/fuecoco_shiny.png": "68dac9fcf120f3ba76a17049145dad824f4d78102a57302b12a50912d496a601",
	"assets/alt_forms/sprites/gabite_shiny.png": "53e2e8919255165807f356c46bdcd47612d24e68206d60866736a299a20e90e9",
	"assets/alt_forms/sprites/galarian_darmanitan_normal.png": "ff24b3760e9f1a63c74578242a597077004d3511a5d3b16d50078f01c072747d",
	"assets/alt_forms/sprites/galarian_darmanitan_shiny.png": "629047c70c58052c2669783724226b86863d81bd7af088d5f6ca195db529ebb2",
	"assets/alt_forms/sprites/galarian_darmanitan_zen_normal.png": "d90cf091e19ed820596f3f498fabb846cc6631aa297c79596b4492b457c51f43",
	"assets/alt_forms/sprites/galarian_darumaka_normal.png": "6b1fb9f5c55d63fbd5697085cb83a41badf353a20fddeebc33a08e4ea697ea90",
	"assets/alt_forms/sprites/galarian_farfetch_d_normal.png": "605a6170ce6ac557ed9d18811d417645f4148bb399a8243d79fa7043713558d7",
	"assets/alt_forms/sprites/galarian_farfetch_d_shiny.png": "0eba55018468cf2e5eac8e03f19837069cdf59708fbde3e38580cda63758548b",
	"assets/alt_forms/sprites/galvantula_shiny.png": "480a1d79695599004e38003e74477c592395323e9c85552ed972af046f905c5c",
	"assets/alt_forms/sprites/garchomp_shiny.png": "3d0da32ce4a5b95be392ee53e357d876885ef3eff703e084ef2b610c26a02842",
	"assets/alt_forms/sprites/gastly_shiny.png": "17f44abefb0f04ff7a128e20b0ab9b2095f9be707d7a34e6cac35bfcdadafdd2",
	"assets/alt_forms/sprites/gastrodon_west_sea_shiny.png": "8f3a292bfb5ff495f53ac31b10c5dc14e4a316dc275aca0767fb8a9da5b7a4da",
	"assets/alt_forms/sprites/gengar_shiny.png": "02755cffa4cdc1199de252ec0b29d45e5ccbc3889a919873617c11ff915ff1af",
	"assets/alt_forms/sprites/geodude_shiny.png": "9035d88784c19b39cf1802a230c8eddf0a3aca4471d208da7840e96da9fba0f8",
	"assets/alt_forms/sprites/gible_shiny.png": "55f7eb404a4e133c85790e9b4392bbd4c1150ebd54cd2090bee018797a647c28",
	"assets/alt_forms/sprites/glaceon_normal.png": "60d0c657a9ee4f8f82bf3221336bce48616e71ac18c4736b5bd8310c12e494f0",
	"assets/alt_forms/sprites/glaceon_shiny.png": "16fc09297a88bf116cd612c0b19372f967097998217397fad42a580c40afd67b",
	"assets/alt_forms/sprites/golbat_shiny.png": "2b296269277f4b64234a6128c9d418f3b3b7ab851610530dea9535ff15d70fa4",
	"assets/alt_forms/sprites/goldeen_shiny.png": "2d656540cdb5725a33c50affcf16888f766dd9627987ffa481e638983d244d87",
	"assets/alt_forms/sprites/golem_shiny.png": "283898949eb68eaba58f58e3c77ff6d236c9759af2b9b26c192b62807e0ecf51",
	"assets/alt_forms/sprites/graveler_shiny.png": "8ceff7f7333d477f0c666abc5bcfe44b89833e2dcc2616cc44ff92b564eca1ad",
	"assets/alt_forms/sprites/grookey_shiny.png": "d8feef00e301e274d53194bacd51467a31fe79593d3a7630e698e310a4f707a3",
	"assets/alt_forms/sprites/grovyle_shiny.png": "364e3ec03aaf986435035a7eb1d5ea19772f8546bdb2dd01c631fa4aaf295d99",
	"assets/alt_forms/sprites/growlithe_shiny.png": "59f59a9e3104304b4d7f184a46539ed0c93595cb20432124d3f53cb5e0a76903",
	"assets/alt_forms/sprites/grumpig_shiny.png": "9f667979c1c2ef1425261796ac000ced89b76d565ae7ab0f26bd0fc10c317517",
	"assets/alt_forms/sprites/gurdurr_shiny.png": "45c7102c9b8900101f6c8168352045b756771b2e558d2c58a22c01f60afd5e4d",
	"assets/alt_forms/sprites/hariyama_shiny.png": "2cb7af64aa87235ec91fe2ce1120fabaac4126348082cb0517b7d3349cfd3eb1",
	"assets/alt_forms/sprites/haunter_shiny.png": "4df391f10f413851ac1a1a806878b0534b4b7a45464ba92dc45e765950d0a80f",
	"assets/alt_forms/sprites/heracross_shiny.png": "274a89903d85ccfc4cd91a1c505a5003108af08431ee8c86c1fc4d7d70f03dda",
	"assets/alt_forms/sprites/herdier_shiny.png": "496f31ae7ec06d08cabe15f538c174db92b779aac85f8b97bb400261753e270f",
	"assets/alt_forms/sprites/hoothoot_shiny.png": "c9a0b6ff38e6477193997d9e594a5173f70acd797655762cee76ee40e39948d6",
	"assets/alt_forms/sprites/horsea_shiny.png": "af7f3e2d6d823e111a037d93943e05950597f1cc278165aea6e8dccbebfe2858",
	"assets/alt_forms/sprites/igglybuff_shiny.png": "3f225aa43a3cf0559e632ce4955e38dfbae416bc2c2258bfa185ce7e833080bf",
	"assets/alt_forms/sprites/inteleon_shiny.png": "7c9f5905ded8166fa21e51c467a6f424e4d46e2cd81e8814b8d1f663ee2d9f83",
	"assets/alt_forms/sprites/ivysaur_shiny.png": "bc25835a471f442ea9c98854095ba18a71c9452e9c47ba087b476f8e2c2ed42c",
	"assets/alt_forms/sprites/jigglypuff_shiny.png": "d2ca3946bbdde0d8e49f4a4a7d84ef165df74819c3c932afec23c029c6d3abbd",
	"assets/alt_forms/sprites/jolteon_normal.png": "6cd5a4cfb0f3e93bec9ba5d712784bb5303d1d56aca861aed19baa2cc9815d17",
	"assets/alt_forms/sprites/jolteon_shiny.png": "9093fef1d5366d1d6004fcee95c254840849745041e94ef4708a674fe579caa8",
	"assets/alt_forms/sprites/joltik_shiny.png": "6c03cc2c6e025640f413c61571a997a839e91a4b32b3ddacdc5d5e76afacf9d2",
	"assets/alt_forms/sprites/kabuto_shiny.png": "c05aa530773a0a678c6b2dabed4841e373189c1043f5dbc63983e655955e50f3",
	"assets/alt_forms/sprites/kabutops_shiny.png": "3d8379a816368dffcef3f2e86b3b973f01ef85bedd94d5600119f5e97d93853c",
	"assets/alt_forms/sprites/kadabra_shiny.png": "e9142ed4ee3bec02f24fe7565ff113abc196727a5932fe501b095b5efc482263",
	"assets/alt_forms/sprites/kakuna_shiny.png": "a92596548d9bc6be17bb52e1b7e8e1ff8290aa8ed81138392c4b465995ec38b3",
	"assets/alt_forms/sprites/kingambit_shiny.png": "e1d1a6cff62617bba359da84e972c93f919a9e6eb75ff6b9ba0ec27510ef790f",
	"assets/alt_forms/sprites/kingdra_shiny.png": "4ff1eaf6fcaf402c0f3973f2b5a39ca435ec8e727fef7af452026b7322c3cb43",
	"assets/alt_forms/sprites/kingler_shiny.png": "a30c72929567c783351bbc2c2ff601d9c2076e10dbd436ca50826f1d17dd70dd",
	"assets/alt_forms/sprites/kirlia_shiny.png": "d681a790cb70453226e93d8836273e1d6c54693dea5dec847dbda955bb6d47f0",
	"assets/alt_forms/sprites/krabby_shiny.png": "dcb4671087d9597a782d5d4cf7f344bce96d8c4aadf1b54e516a9b7b5a9f3cd8",
	"assets/alt_forms/sprites/kricketot_shiny.png": "6ff6c69413d01d7878c0697865c3a37b8a2d60625a95b1fed0015fa1131ae8ea",
	"assets/alt_forms/sprites/kricketune_shiny.png": "accbe3ab5bf9b8ba2cabe13666be62ca6239fe1045b7e0599fcf5b1c8a943ad4",
	"assets/alt_forms/sprites/kubfu_shiny.png": "b77cd3daf45197509b0f9b3a474ddac9f23c83cef27d63e57c6219fb22881cf4",
	"assets/alt_forms/sprites/lairon_shiny.png": "8edb5d2360b3d844a7a023d067a8e7c864e18354492fbef04dba27e3d0ba392c",
	"assets/alt_forms/sprites/lampent_shiny.png": "f54b89a731804a156eb6db143cc58b2c4efe719486f1f11f3fe14613cbc3744c",
	"assets/alt_forms/sprites/larvesta_shiny.png": "f6613383f6eb216ff32f7989b7824ca220693fc1def8fdc9766e3b918322a57e",
	"assets/alt_forms/sprites/larvitar_shiny.png": "1c593c313911eab636b4690626db6e946c83f762ca6ffe07db786c65e042f622",
	"assets/alt_forms/sprites/leafeon_normal.png": "e015c36e9f4056fcc7c6f52abc5f6bc1b7870a5206299cc38f8f20005b9ed34d",
	"assets/alt_forms/sprites/leafeon_shiny.png": "09636d7858d24e1a0b0a4ae1eea2a81ab9329fcba6c010cb91598ee2cee04808",
	"assets/alt_forms/sprites/leavanny_shiny.png": "a35b4aaba315a738494a5b42f1dfd7a634a3b5bb823549cf87fe53a2c7f2a7e7",
	"assets/alt_forms/sprites/liepard_shiny.png": "693a78f97003ea09b2ef320ae526411ee4e0ab664ccdcf384d650afdf6a81ea7",
	"assets/alt_forms/sprites/lillipup_shiny.png": "6b1daee01a44afadef54b566442eede1848e6b9555a9f2bfb468617c30861712",
	"assets/alt_forms/sprites/linoone_shiny.png": "26e0c2c913570f14554e3665117b8f54952efce603d3cf91ee4c339aeec38971",
	"assets/alt_forms/sprites/litten_shiny.png": "85009b2ae5a40fdf245f5b5700d1dfc454571d3391488984e3515e8cf78da158",
	"assets/alt_forms/sprites/litwick_shiny.png": "4dcd6990eee1e7c7d1613ee18647eda3e6ce7cdb9a536917f06cad39a04d69f3",
	"assets/alt_forms/sprites/loudred_shiny.png": "063c797f5c5f05a9c29a94d3444063deb6956b05afdefcd378907561310c7c7a",
	"assets/alt_forms/sprites/lycanroc_day_shiny.png": "7554003b1a595441f91734cd820c08ebaf6c36da1a07719d67268e936bc38a64",
	"assets/alt_forms/sprites/lycanroc_dusk_normal.png": "2a597ee96c5ce4f28ae40f208f4fc440bd3fdda4db1a4dfe140b5c8157efe53c",
	"assets/alt_forms/sprites/lycanroc_dusk_shiny.png": "7ab9ebe584f623c20e8b65bdfab5f58cbe4da8c91606e325e9d95316383f6727",
	"assets/alt_forms/sprites/lycanroc_night_normal.png": "247c7b403dc2055d67a04baea438a06b9fec0b532255413b80c98f14d1c9a700",
	"assets/alt_forms/sprites/lycanroc_night_shiny.png": "176c6e25e95eee57ca94c0881a43d67d91cfd0ea8043e2aa3f09b8568858ba64",
	"assets/alt_forms/sprites/machamp_shiny.png": "7ee5296b28cdc716c41bbd44585715520edea36d98b1bc30e0c453d1ac682feb",
	"assets/alt_forms/sprites/machoke_shiny.png": "4ff79eb06d05b620a4bd053129af352b3405424806c4629c965dbf32fc04319e",
	"assets/alt_forms/sprites/machop_shiny.png": "e3e3e7a1628377e79bc8b96194fc14ae8d94839fec04ec4d4d74c7ba02388fd0",
	"assets/alt_forms/sprites/magby_shiny.png": "63368ade4dc521ea41367d26cbb08af45a788e2e2cf15040f782ff0cc333e83e",
	"assets/alt_forms/sprites/magikarp_shiny.png": "de6f8b472eca6b774a6230faefb757d2d68470041951113453e2b78674beb90a",
	"assets/alt_forms/sprites/magmar_shiny.png": "9bc2c03bdbb95041bd1dcbdc1999679bdcffd20c69acce5fe9f73e5718042b19",
	"assets/alt_forms/sprites/magmortar_shiny.png": "c91e5659285336fa3961cebbe72616c94c3d780e475352eb9cc26dfd9f51a240",
	"assets/alt_forms/sprites/magnemite_shiny.png": "254db4cfa566ce3aac716213b2da48de916706579d6bdf4a7374ab74eee6d930",
	"assets/alt_forms/sprites/magneton_shiny.png": "2e4e4025d0cf513aa2ddfc8db203829c7033da85f0c28dcfd17644d31d13c6c8",
	"assets/alt_forms/sprites/magnezone_shiny.png": "8e2ddc0eaa08db5d0a8d009863159a1b9c0f5fccc4e210623941599376619e6e",
	"assets/alt_forms/sprites/makuhita_shiny.png": "32b30345d147a78edbc8a51856e73929c9ca1ca1aa89bcb33e7b408e76655b4d",
	"assets/alt_forms/sprites/mamoswine_shiny.png": "aceea55773d6ce2319fe372de2f86173731fb5fbd31b20d5877b89f84b400de0",
	"assets/alt_forms/sprites/mankey_shiny.png": "a3592ba0c992eb206ef8e886bad05f11ca743807f7bd99a8d11efa8b93395727",
	"assets/alt_forms/sprites/mareep_shiny.png": "e712c9ec58edf8d23783dddad85a50629999689d4ba74fa52fad8f3e4db001ed",
	"assets/alt_forms/sprites/marill_shiny.png": "cec8328c816cd1eb6908eabddd83a99b0b1c3beddad0aeea4e3688ce30ce74cd",
	"assets/alt_forms/sprites/marshtomp_shiny.png": "ae1cf409973d3636dfc498c74776259284ebe934c60f5394462af9930228d4d9",
	"assets/alt_forms/sprites/mega_absol_normal.png": "d25b0326abec6b59d3c984edec91cc40e01e94571381db9908420ed0a779621f",
	"assets/alt_forms/sprites/mega_absol_shiny.png": "730ba8d6d50b91b138fb5f5f5eb59e77a14e6810518a65a81a9be3d73efa7168",
	"assets/alt_forms/sprites/mega_aerodactyl_normal.png": "be7667f704be7fb4f1c4bd6626e8f54d9dc4afb02bbe3448f3f7cb48db2cfa80",
	"assets/alt_forms/sprites/mega_aerodactyl_shiny.png": "6c3f799444fdac7ada00ccc9262efc6c884163a880d538446c8767c501ef785f",
	"assets/alt_forms/sprites/mega_alakazam_normal.png": "b400a1cef96a8223a6f330d8b249c5d829100bda56ddd7bd9a526531558ab3f1",
	"assets/alt_forms/sprites/mega_alakazam_shiny.png": "e7bc16fe43f05d351358d1f4d99780fb211ca0a91f4a27f50add8f19da5a7cfb",
	"assets/alt_forms/sprites/mega_charizard_x_normal.png": "c1ce2fc413325bd355291f3c92368dc8d5deacc90d22a95f4c511d8530a26085",
	"assets/alt_forms/sprites/mega_charizard_x_shiny.png": "36b09e186e7f5ed6bb3b976af77617280320c139478d972f6683e462bfdad561",
	"assets/alt_forms/sprites/mega_charizard_y_normal.png": "eb93c052a2caa818f77b3c2d7efeb24291c884fd2ee4b6eca4216c5059c4c305",
	"assets/alt_forms/sprites/mega_gengar_normal.png": "482e1e9b247208e1839333819b3856d46a42aee03b94689571531b6284ab6eae",
	"assets/alt_forms/sprites/mega_gengar_shiny.png": "0119d0cd07c590687db98b4f3969722b47d4635e5e278cef8c416af07c182ada",
	"assets/alt_forms/sprites/mega_tyranitar_normal.png": "ff8ad434c4e3ce062946801a7f035ea05a58aee540b43f3224590337308c5f91",
	"assets/alt_forms/sprites/meowscarada_shiny.png": "9a8cda264aaca357a3d502ea806a7d14ee53b11f0d33c2ab660e2886d71f98f8",
	"assets/alt_forms/sprites/meowth_shiny.png": "df1b9a75a3e23e7166ee3e8d43003c7e3e05fa7baae3b24fef0b380d42b42ee0",
	"assets/alt_forms/sprites/metagross_shiny.png": "193def637c2bf357942fac7e0bff581f5c6d2fad500d6eace53176b427bd98cd",
	"assets/alt_forms/sprites/metang_shiny.png": "e93d81b969f823e422fbc3fc956ecbd9dc9410f08b69bda490bad1a617dc73bd",
	"assets/alt_forms/sprites/metapod_shiny.png": "a1f70c43dec72285cd7234feff67a6a2ca0348861ec526be663c9899ecf32326",
	"assets/alt_forms/sprites/mienfoo_shiny.png": "fc37f579d29fffa1a69fc62fd8d825e1aab84df1d9dbaab25e281ed0ac1732e9",
	"assets/alt_forms/sprites/mienshao_shiny.png": "aa8f9a1026cb1df0f5447c3ad338aa5c3f4c804adbc24726d47544f1af08aa23",
	"assets/alt_forms/sprites/mimikyu_busted_normal.png": "85a847b8124addec3fcf8004dedbcda103a61147dd7059f302783f2cebea9b1c",
	"assets/alt_forms/sprites/mimikyu_busted_shiny.png": "eb05453687819bb9452e997466be459084a63a48f71063ecfeff6f0ef2fe314f",
	"assets/alt_forms/sprites/mimikyu_shiny.png": "257da9c3d15c7e23bd84c7f84d076405e5c66c02c5a93941250c66469114358c",
	"assets/alt_forms/sprites/mudkip_shiny.png": "c1ddb863b7df531ac0455822cebf513c57c5522ae37e50ca6d6e8dd5797bd8d2",
	"assets/alt_forms/sprites/munchlax_shiny.png": "acd3e0f2ab56580735d6326cbdb6e5d05be5afbdd6bf76e826eb4f8e3b570b59",
	"assets/alt_forms/sprites/noctowl_shiny.png": "6ea56913b509b78551821ce84b892c059a6b067b398c29f625c736846d2b7115",
	"assets/alt_forms/sprites/nuzleaf_shiny.png": "0eb48168215663dc3c5ed00b6f6926c373c5a7654dd70d95cc1061055325c523",
	"assets/alt_forms/sprites/omanyte_shiny.png": "fefa597dd646259696ca65af94722a2d3af8ece2b8e8b47e187a5e0775ebf558",
	"assets/alt_forms/sprites/omastar_shiny.png": "243f5a5b1b5949396f737f8da7cbe4d4a2113c4e1e90fb054c7b508218b36d7c",
	"assets/alt_forms/sprites/orbeetle_shiny.png": "b61ead57e31e067256668ba3f9e0e2bdd673e8ff51504c961d3e3451d6507ae9",
	"assets/alt_forms/sprites/oshawott_shiny.png": "a96a37ff725c347947d06c06349e2911323f4d45b8c707932749b988e6b049f2",
	"assets/alt_forms/sprites/palossand_shiny.png": "befa29d943bf3275f2458a7b6e1483d4956db03299bee495912b465efa2ce2ee",
	"assets/alt_forms/sprites/patrat_shiny.png": "ce04e2ee2b6057c2d0888a6e04683a0fd9fb0a6bb84a092becd5c9cddced2d57",
	"assets/alt_forms/sprites/pawmi_shiny.png": "ba8185eb0c3bb07507117b8245d0166f2de9cd1650dee6d1a1875da66c6b7f31",
	"assets/alt_forms/sprites/pawmo_shiny.png": "2b30bbc5dfcf9cd2a2e073177a95b81e34ece2a04f59426d1e6c190abffa756c",
	"assets/alt_forms/sprites/pawmot_shiny.png": "8e33fba551908d2660621fbfb0ff1bf7959ca2203b6a3d5351568d153841e48c",
	"assets/alt_forms/sprites/pawniard_shiny.png": "b6e05f888b65561b68ce13c48ffc8ac2d6b00b3907059117879f9ac3329249c5",
	"assets/alt_forms/sprites/persian_shiny.png": "f25e7abb0e2ec1d1fbf4e47e0952cfb913201be3ab16f9a27e0ee8c58bb845fa",
	"assets/alt_forms/sprites/phanpy_shiny.png": "3fa74e3310f9b8f12af1ff2ac1632bcb124f7112cd845cddf711d20fb875b069",
	"assets/alt_forms/sprites/pichu_shiny.png": "e8fb853cbb89e677c2d20d3feb5b796806581362ea5cb1efd3c852e8508b27ff",
	"assets/alt_forms/sprites/pikachu_libre_normal.png": "973d4599243fa214768be9cd62187ab2263e946ed701432dd4ab3234ad3cf822",
	"assets/alt_forms/sprites/pikachu_libre_shiny.png": "719c5a04d1521418be3bbed7b73305437aad5267e188ffd8e44c4b935e2cb759",
	"assets/alt_forms/sprites/pikachu_shiny.png": "1fd9be49785c1a6c0c5bcac1472271acaba449a3e35de898529ba6181bf9da7e",
	"assets/alt_forms/sprites/pikachu_surfer_normal.png": "7e34df8e4240f32b8e06afec06ff6b5987d6101a69809e07f077b3d0d00f01b4",
	"assets/alt_forms/sprites/pikachu_surfer_shiny.png": "42cb83813e147e40aec2d1923b04b8dc442291233b99ed180ae8578e1066be7d",
	"assets/alt_forms/sprites/piloswine_shiny.png": "4505f04bad9f73f5afab9e5d5258357e90248f9d533c1e507a24dda6f1f0234c",
	"assets/alt_forms/sprites/piplup_shiny.png": "f9e5a2cc637cd393516e65059211c549ebb2c9023ec430e70f7b4f644e31a68e",
	"assets/alt_forms/sprites/polteageist_shiny.png": "03c71bbd645856713abc714c9cb9e98c9f59ac9b19e0d5d7040ce6a80f280e72",
	"assets/alt_forms/sprites/primeape_shiny.png": "51e447dffd71f5fe3083200236d8a2cdb97276e6493b01a9560c08a0813b6e35",
	"assets/alt_forms/sprites/prinplup_shiny.png": "5073006e882f17e9ccc6bc9c875241a930657f0a6e1edd77eee3f94622e76a83",
	"assets/alt_forms/sprites/pupitar_shiny.png": "7d9e86797134766cbe70bd10f6a4d81bf3602b64ebf628c18e4a27cef1e51c98",
	"assets/alt_forms/sprites/purrloin_shiny.png": "50e251a77a5a3d00d17c00f3aacf9004caeab843ca5dfdf753179b3387a91e49",
	"assets/alt_forms/sprites/quagsire_shiny.png": "03499fc3125917902d2076887762d6a7e0d92dd1fb58d780157457310e84fd75",
	"assets/alt_forms/sprites/quaquaval_shiny.png": "f7f361becc3fbe05a9d5b28b6b4ff744b316f122ed94a229d397c68920cf0f3b",
	"assets/alt_forms/sprites/quaxly_shiny.png": "f8629129143aee060385689817d4419de0e496918a544b7ae9b107733c32a2a4",
	"assets/alt_forms/sprites/quaxwell_shiny.png": "4d6f7d7d9e08c58ffebb1c9bfc719ad44e27eeb81c459cfff8b4351c026e9e3e",
	"assets/alt_forms/sprites/quilava_shiny.png": "d891e314e89d5d3b9c7a6b385c64a277993cef6f6cedc7999a12112121e12e60",
	"assets/alt_forms/sprites/quilladin_shiny.png": "b7a1908a83059566075ed9a81cb6f75acad603f5812e2a9ca8dcaad732c25799",
	"assets/alt_forms/sprites/raichu_shiny.png": "23c63dffe86bb87f5f57dae37720aef87c9b97cd8e07eff2a58508f2d6f867c0",
	"assets/alt_forms/sprites/ralts_shiny.png": "9db153a56f35437a8a545f619c13ac1301784dca6b95234b354880154150f4b7",
	"assets/alt_forms/sprites/rampardos_shiny.png": "5370299c0590bc41614028c3d0cc4e153c44f3b4d54599dc7bae6705c54afcf9",
	"assets/alt_forms/sprites/raticate_shiny.png": "395775919d91787f26fb6b4a38dc5c534503d2ef9ff8da4fa9a632597afb88f8",
	"assets/alt_forms/sprites/rattata_shiny.png": "1c6b5a2ad4bdf3935f1c6d5df679ea3d0341a45a449347d9dffe657812e24df3",
	"assets/alt_forms/sprites/reuniclus_shiny.png": "2e8627fdb6988e921b68c59f1744b94a21a248a1e729f8e3323e65855e661b96",
	"assets/alt_forms/sprites/revavroom_shiny.png": "4948f26221dbf6e668015b2f8b505501030e50a97437b80c7c849a5a48ff8ad2",
	"assets/alt_forms/sprites/rillaboom_shiny.png": "626785c0056ed366f4c4c6ab64328ca9d5e91daf82727dd2ee198b30dec5c04c",
	"assets/alt_forms/sprites/rockruff_shiny.png": "8b14bcb86805caa170dbb35c58c8baf37e9545f6442dd9b28ea955f43f9ba83c",
	"assets/alt_forms/sprites/rookidee_shiny.png": "39ee8140a2b9e25b36b62e7c3d380d4d65d297df1157a5d8853c3af2b56aabf3",
	"assets/alt_forms/sprites/roselia_shiny.png": "b7185b206091b08800880d5f62e3f9e2dcb66d82b3b9284681fc0f04f973bce6",
	"assets/alt_forms/sprites/roserade_shiny.png": "15adda084d6bb0804493520cd5239a84efc587652d1db22bc8f8f78190ec6042",
	"assets/alt_forms/sprites/rufflet_shiny.png": "3e9462fb751840a6fe7632eed58d609d7a1985d1870d1a0b9d3e9443473d900a",
	"assets/alt_forms/sprites/sandshrew_shiny.png": "c38f42c0691d3a30f643d26c66b525a39753cc7b0c85bcd5ec0acbe08a7f42ba",
	"assets/alt_forms/sprites/sandslash_shiny.png": "222579ba4ac6d6b8cfc96c356cab517f4064df8bb25e8de7178d0e425b2c2b92",
	"assets/alt_forms/sprites/sandygast_shiny.png": "a2504ed6307d13902d6c3972f9dfba3e1650ec36c9b1ac8f90a2767aca6ac0f3",
	"assets/alt_forms/sprites/sceptile_shiny.png": "5e03b429c77193fd67ecb06485392a4603dc5533dc689941ff8999f7dea67a96",
	"assets/alt_forms/sprites/scolipede_shiny.png": "b04e13471c5f1ca92d88493ad3dbe93f7e651fbbc30588ea235b50c046a0f10d",
	"assets/alt_forms/sprites/scyther_shiny.png": "ce1afddc78e33fe337e2fb7f7fc3802b0ce4bf6e0c8fe4d97f47dcc57126231f",
	"assets/alt_forms/sprites/seadra_shiny.png": "b279a6170b2549381ae9ab8f1d09bda383d98b300f2ee224cc5cdfe3ddd4d784",
	"assets/alt_forms/sprites/seaking_shiny.png": "edc20202304147d53f7ba7e503d586e0a58bf63b0c7158733372762ddd23d483",
	"assets/alt_forms/sprites/seedot_shiny.png": "0d1f955be4fe437ca937416a1534d956cde6878dd3904c8909fc48f703f4ee75",
	"assets/alt_forms/sprites/serperior_shiny.png": "f57e69f3b0830e407dd38c819316d2dc357b6eca08ebf8da67f3e71074e99e66",
	"assets/alt_forms/sprites/servine_shiny.png": "d80c4b302f91bc67b758853ea26df91d9c44e988d1d101321d5b155edd811a36",
	"assets/alt_forms/sprites/seviper_shiny.png": "ce4f21f36946b495d11d65fb3084c8d61310087326d9314293437c7b357aac4b",
	"assets/alt_forms/sprites/sewaddle_shiny.png": "92638fe2f3fa7d5a57baabaaf350e91b139e2b85e7f34c3fcf3e70e23a774395",
	"assets/alt_forms/sprites/shellder_shiny.png": "f209c2abca3804543f53de5bce5fa32f4081f4e539e3337b1fd7d1f1d5b7f5f0",
	"assets/alt_forms/sprites/shellos_west_sea_shiny.png": "01b0a40d1d6f530a4242fa8c45ba7e28fd914561837865c8f889114009ba5336",
	"assets/alt_forms/sprites/shiftry_shiny.png": "ed3bf2baec7a3c79d3131b56545eff0ce54c21561dc6c7145e8700dd50c3d671",
	"assets/alt_forms/sprites/sinistea_shiny.png": "9a66812eacb093d343312e901750baefe1763760dee728ebc27d84eaeb947d22",
	"assets/alt_forms/sprites/sizzlipede_shiny.png": "eb8e91bb097c934aaa82647f5dde902a9bfa89aacbcb88ba7054b6dccce69628",
	"assets/alt_forms/sprites/skeledirge_shiny.png": "f7099e039e71213b3d820e595b169e1004441fc932a10e6a4b03472be1ff5d04",
	"assets/alt_forms/sprites/snivy_shiny.png": "e83e3fa35c3e8bdffae6afadc3808782a5f6c886cb897d8c7594c531bae0c5ed",
	"assets/alt_forms/sprites/snorlax_shiny.png": "237bdb4824a57b3039e52a821f4c58a38543e4c3934b04ac917a402ab724166a",
	"assets/alt_forms/sprites/snover_shiny.png": "13f5a8d7fa5801909ff9cbe20bfd14e455117be4d2e64157d08b012c1a1b95fc",
	"assets/alt_forms/sprites/sobble_shiny.png": "02fb1b16a2938595bcd0854c33973c2940f2fda1790a7e10867337aab69ff851",
	"assets/alt_forms/sprites/solosis_shiny.png": "7146a263e97ddda2270eff7823e06c4d52eca3f7eddf7cad5a0a9fa0acc14032",
	"assets/alt_forms/sprites/spearow_shiny.png": "058e61334203191ce05ba9161f1b79e8c89bca2f5bae0e113f9e7b08652eff67",
	"assets/alt_forms/sprites/spinarak_shiny.png": "4c32e716acaee13d8d1ba4fefd3341ffdcfbdb53b636a94f7553b1a15317888f",
	"assets/alt_forms/sprites/spoink_shiny.png": "a798246bf0513e31f564a0d6810fd88556caf18fafdb75c877d1479363028ce4",
	"assets/alt_forms/sprites/sprigatito_shiny.png": "6cdd768431a47f08f06f86d8fe40689e7ab80f4972f70e988509bf933074d396",
	"assets/alt_forms/sprites/squirtle_shiny.png": "8052079e9302410586a38e496e1b93a8aafe75044ada216b41a150be5d7f7b64",
	"assets/alt_forms/sprites/staraptor_shiny.png": "80a2e6bedf3529f3ee1b75ef210cf05d2fb59e88418a25a9631bcd231825719e",
	"assets/alt_forms/sprites/staravia_shiny.png": "b944937641244a457bbdd6a6e2dc256a39c39976896ed69cf99a6412227871c3",
	"assets/alt_forms/sprites/starly_shiny.png": "310657335c9e8bd803211cbd23ece85fcd62cbba822c866083cb001c6eafc55d",
	"assets/alt_forms/sprites/steenee_shiny.png": "8fa6dd49e5c5d36a185cf77ed7363f904c4d1f9b130fdc446f67bbcd1a04784c",
	"assets/alt_forms/sprites/stoutland_shiny.png": "2eadadbe2307d3acde49b8e50980804b5f50c269e980af88277e6d190eeb264d",
	"assets/alt_forms/sprites/swadloon_shiny.png": "9314de0d9b1bc3d4086707a931cf55fa564b9b123110cb52d842ff7cd205b59b",
	"assets/alt_forms/sprites/swampert_shiny.png": "a59cdb4e87e26c2b107122b461a0bd39f53f1591b8c17e8d7d2e2b14c482115c",
	"assets/alt_forms/sprites/swellow_shiny.png": "b1ad213dc270a751a15c8a26212b462566c7bacaf407b6ff26fb654f27e5f672",
	"assets/alt_forms/sprites/swinub_shiny.png": "0c795966a6524571c4bea626ee8afa488f98ba0c3d38bf5095c6e6799ce7fbc5",
	"assets/alt_forms/sprites/sylveon_normal.png": "b6ca91e0c0dde062fa7776d54cd056609441bf236e8612a7295158657b6e7b2c",
	"assets/alt_forms/sprites/sylveon_shiny.png": "31f2fc0eaf60cf1fa7a1fee88463a447438e1cf330431fca03df03b2f41e4e21",
	"assets/alt_forms/sprites/taillow_shiny.png": "277340433d93ac03bfa2fba230bcbbdc71e3fd80a0fffae91aefefdc00eb7f84",
	"assets/alt_forms/sprites/talonflame_shiny.png": "d98e0a2dd0e07f1236c22331dca9961e0c78167fb1596ec3a24864b21d4bf79e",
	"assets/alt_forms/sprites/tangela_shiny.png": "618db13497acafb621eb74e2a906dd1b7074758e40d2c3df2751857a0e8f8365",
	"assets/alt_forms/sprites/tangrowth_shiny.png": "911e00069d1eadd9b0d5b15bc66630599fb23b707378637994f5e08d6e6866b4",
	"assets/alt_forms/sprites/teddiursa_shiny.png": "b7b012f471d0a6e807986733aac2773eba4db1cee7660db5466f34c051e7b0ae",
	"assets/alt_forms/sprites/thwackey_shiny.png": "0e5e426f7a3a696b4be2d0a16806f937725cafc9a502a1df10f0cb13950d7474",
	"assets/alt_forms/sprites/timburr_shiny.png": "9079944b8e45d8390f25d0534158af93c262e03a819d5f580428309ce9a227b3",
	"assets/alt_forms/sprites/togekiss_shiny.png": "eb55870f906f5cd8bfb41b8b5c6974e545d7950f6c2f6e5a3fa4532d87c545fc",
	"assets/alt_forms/sprites/togepi_shiny.png": "03d8a0bbf59dd6045e50660b921e03ac6353ae2125d58896d7170bc58a67e6b4",
	"assets/alt_forms/sprites/togetic_shiny.png": "3430414f759003689509fff6b865d4bfa6c147577eed3720ebc74d1da9a2af92",
	"assets/alt_forms/sprites/torracat_shiny.png": "a920181f7511d992d9ba12627ae49e45778901d5279ed35d0bc1a9627708e2d2",
	"assets/alt_forms/sprites/toxel_shiny.png": "96e827f777616b2a59a1d92bc7376d5af612fb238a25932e3ec47096b759c679",
	"assets/alt_forms/sprites/toxtricity_shiny.png": "c9e361751084cee8f10b7cbbccd6cac5f17084803292e684cf747e138bfb431f",
	"assets/alt_forms/sprites/trapinch_shiny.png": "f48ae11e59271fecf238e8600fdbf9578cb30d0bc06843abd6484853e916a007",
	"assets/alt_forms/sprites/treecko_shiny.png": "648d55d9946adeb7b85ab0718500e444861e4d8bb507195cc2a8bbacffaabe56",
	"assets/alt_forms/sprites/tsareena_shiny.png": "78f565477488a86d14d6c7bbf0d60322b902fc9669bc98923cad774b0113554e",
	"assets/alt_forms/sprites/tyranitar_shiny.png": "7486ebecd22fa26fd6f57a6e126b147c0a358ee3acac39fe0b1382b0efad0a47",
	"assets/alt_forms/sprites/tyrantrum_shiny.png": "1ae6835ac430b1c9234f52a48e021e4cfa03b566a28077ca8f549e07e8493c51",
	"assets/alt_forms/sprites/tyrogue_shiny.png": "6e891917f54378f8aebb6bfc975f13b7a144e3c5366fedf3e1fb5888d5ec4add",
	"assets/alt_forms/sprites/tyrunt_shiny.png": "7e2947bf44eba3882bbb61707fa6ef2fc508e3d422262299aec1e6baf23dfaa7",
	"assets/alt_forms/sprites/umbreon_normal.png": "7e27a5e458ecd70d7b58f19f8ebf810b4f4a75b9bb3f243945b8dff2368745c8",
	"assets/alt_forms/sprites/umbreon_shiny.png": "90794b27cf3813b4427aa502cd6989526e6447b60e905c41fc781fbcebc03ae7",
	"assets/alt_forms/sprites/ursaluna_shiny.png": "1be48bee4e6fa6a8d90aa4c5fdb637421794bbf8cd74213991bc0ec94e25afe7",
	"assets/alt_forms/sprites/ursaring_shiny.png": "c099b11cfd848ca64ed9213f39e1a518936760ba525ab876f72feb266fafad9b",
	"assets/alt_forms/sprites/vanillish_shiny.png": "260dc6ef4c49f607e317270a86d2920b2063a61b956a27fcc7142ed671776f82",
	"assets/alt_forms/sprites/vanillite_shiny.png": "97a784cf7dbdf4ff5c2ff94dd9d944e91663a420119df3d2c7987aa4d1c35a36",
	"assets/alt_forms/sprites/vanilluxe_shiny.png": "b0baf45abd28a99f7d043de3b764471c2d8ac94d2862d4a5a8145232c377924d",
	"assets/alt_forms/sprites/vaporeon_normal.png": "64d0e58858ce3c3d43a0710423fbce8152a7c2a9dbccd186a2c02275ca1f46e1",
	"assets/alt_forms/sprites/vaporeon_shiny.png": "fe9f73e2c56ca3b4ccffbcccafb01f72439edd641ca50c358b955dac494f2daf",
	"assets/alt_forms/sprites/varoom_shiny.png": "0e9b275bbaef04a30640a7a3107597575ab3e2dba3f5929b7c4b0e30958fed54",
	"assets/alt_forms/sprites/venipede_shiny.png": "aa4bf9c04dd67de16fb43ff7670505b8e393e17829b56301e4d14ea031d6c3b4",
	"assets/alt_forms/sprites/venusaur_shiny.png": "2150c1a6881c69dc19efebf9a1b7c1856bac5ce099c09660d79852c16106d15b",
	"assets/alt_forms/sprites/vibrava_shiny.png": "288a0a13ef823d66c0536abf65a51812c0ccc01e262470f67147bef91039a989",
	"assets/alt_forms/sprites/volcarona_shiny.png": "801d9da99c43beaedad2ac9eb76a745bd803638ffc12b465978a26b41584c3d8",
	"assets/alt_forms/sprites/wartortle_shiny.png": "a6f56055f28971966a9a3791013eadb98531b0f8946cce1f3383cc25db92855a",
	"assets/alt_forms/sprites/watchog_shiny.png": "e5a2a4bcbb06e844894bf4649746bab6c3e180243ef8a8b3ba550ff12b46914b",
	"assets/alt_forms/sprites/weedle_shiny.png": "531e8f338963bbf06847829f031d20d90ea31536fd35363f06bcd5952863f18c",
	"assets/alt_forms/sprites/whirlipede_shiny.png": "515818b210aa4c7a6bd0689925c7a7656267ca2643b8b0e73f1a8d119463d9a6",
	"assets/alt_forms/sprites/whismur_shiny.png": "5fa79d0f2ecca77553e83aceeedf2b8732656b283300c2e6e5f56ae528f6d5be",
	"assets/alt_forms/sprites/wigglytuff_shiny.png": "971339c2b6355638bf1c915b266b8ae111a24c29c0efdf5a16a8cf434e27f723",
	"assets/alt_forms/sprites/wooper_shiny.png": "96784b32cf4c32219a304b2bb640e70c5e30128bae9d51072fc003a3ac4d4f8f",
	"assets/alt_forms/sprites/yanma_shiny.png": "7d0522ea873dfe1ce4a6f503ce48121e1b46f8a5bac8059d54277fede974359a",
	"assets/alt_forms/sprites/yanmega_shiny.png": "7cf8872de8af47537381d9181d599994f0ab671026dbb2e1911830c5b17a9b9d",
	"assets/alt_forms/sprites/zangoose_shiny.png": "7343cc52c039607a8aa7af32d3f60a1cae42c5a19c8a937336619d9e6f64d3a2",
	"assets/alt_forms/sprites/zigzagoon_shiny.png": "2742cd4f3d8dfdbbd6dba278cda3923d442469f29600411ba8fe7f3e7161b92e",
	"assets/alt_forms/sprites/zubat_shiny.png": "0f88bab70598283de95803e01353abda7438c8735c27cad0664a9d8084636415",
	"assets/backgrounds/SOURCE.md": "56922a7ffa141b4a62fe62ceb23fd4497fad4307032d1e3993601a09ebf4a59a",
	"assets/backgrounds/crystal_cave1.png": "3b8dd6e30834b07700938ee9a6b94aa87cadef9f5de9c0b90d6f45a95ca9a817",
	"assets/berries/CREDITS.md": "818f8382885c274c509fbe14303ddb7f770f7414fbcb29718667c287df651e41",
	"assets/eggs/CREDITS.md": "736a22cbca6d622d3b01e29712912af34c2317a549633b8e23c5371949ba4fd2",
	"assets/emeras/CREDITS.md": "65959879ef73f6e23702a4c4a07b1191548fae4acef6238361893eb44ea56b85",
	"assets/emeras/sounds/emera.ogg": "7c655734421b7ca37a688e4bed932cc9a54bc650cb4cdf4f0e1423f3ac0a5a96",
	"assets/emeras/sounds/emera_error.ogg": "b15535c0510cc0d8568060a821f66052752fdeb404b3963ad9027234f4f0f37d",
	"assets/emeras/sounds/emera_major.ogg": "361f805479b79c100036263bc0edab3f65d46d806d89ce216f700aa9b71bdf19",
	"assets/evolutions/CREDITS.md": "2ccab17443fbb1a46cb20c42e310cadb1b571e15b4c413ddb2f910e5ddf3c324",
	"assets/fonts/Jost-VF.ttf": "1fdc10f5288f68a1925343a237550276082b4d6d53177142d251f696fb7d7d3c",
	"assets/pokemon/CREDITS.md": "8fcb251608107f829c750441dfb8236ee1eeef5e01d9082203896aac1f01630c",
	"assets/pokemon/abomasnow.png": "afa80458ef2bde9931548b796fc0b8c36196b1c3f0a50503939cfd728279efd7",
	"assets/pokemon/abomasnow_shadow.png": "b8df55c987b43cfc72d7a47721e2fbad2a14684c048098a91e081325d237e538",
	"assets/pokemon/aegislash.png": "f3f2c4564f7d868a35696b6fdefd0f6b1f149ded15bb19379b05633a2e4cf5e1",
	"assets/pokemon/aegislash_shadow.png": "fc9bca68ca69267dc546d86e4acaa846c309bdfed7c8f2a64e38244a45ecd6f3",
	"assets/pokemon/aipom.png": "d3cca34f382b9c132f7dff4a335e0aae945dd829765b41cd645cb416e30ff459",
	"assets/pokemon/aipom_shadow.png": "c74aa200b86c0cb11be0d247f0576fba44c661c3193f6ca17dc629b96aa32b5e",
	"assets/pokemon/ambipom.png": "474e3661e4ec5751146b8e55465f6102c4360732ed6208de24fa36bd77ef141f",
	"assets/pokemon/ambipom_shadow.png": "4465e1c0e4d50b233d26533cc6dae24bf2aef54be994796bf503b2bae5bc723e",
	"assets/pokemon/anim/abomasnow/anim.json": "1808cb5bf15157a2f1579cedeed8a4f6f9923bf534f5e29c752d1bd2bf928836",
	"assets/pokemon/anim/abra/anim.json": "660972fdf8b1a4f1ec023703aea7797b0b447b99a3089fbc14ba916eba263667",
	"assets/pokemon/anim/absol/anim.json": "f775c1ff69fbbf718ed7b439e00b86f93dab4029a1ab3358dfc72c68c2c1d05f",
	"assets/pokemon/anim/aegislash/anim.json": "e609475037fea42d60b72dc0275bf6f0a5b563b17a7a8c5da144f56c7c21f937",
	"assets/pokemon/anim/aerodactyl/anim.json": "37caf8b1acf822419c52ef52a2117749a0c2fb09024330b203435bdf43001fe2",
	"assets/pokemon/anim/aggron/anim.json": "48ab111fa024d90a73eba311c8e99dcaeea7352dab7be599c4d06ee7ca565464",
	"assets/pokemon/anim/aipom/anim.json": "2ed0e5e8dce523a17f22116fbec8d42b4d73aaf0f4010ff4d7e9c9ffcb8905b9",
	"assets/pokemon/anim/alakazam/anim.json": "11f91cafc063d364338b601f5a169f4dfdb2d672336956d45000c14814039b0b",
	"assets/pokemon/anim/ambipom/anim.json": "d961d4487ae1b90545ceb83ac20356f7a56d13c59666ede9661f5e3ac1c1bc2b",
	"assets/pokemon/anim/ampharos/anim.json": "348131c7ea6e341a683ea15885f879a2004e795a2408fb77dd629e3a3e42f2d9",
	"assets/pokemon/anim/annihilape/anim.json": "d2dc632423b41f07eef3c20b7f4486e4e59b04b8ec7e83ff7452886a60aefe72",
	"assets/pokemon/anim/anorith/anim.json": "02feebccef45a707acd45c5f966bfe73194f05575d45867e42f4507e0af59fd8",
	"assets/pokemon/anim/arbok/anim.json": "60d5fa5819873defdf18cc166732f580c51c6a3b9912aa1a8f2efe453e3ba858",
	"assets/pokemon/anim/arcanine/anim.json": "6aa99e11bb404c2db51c5f1c5b8d11009e5f38c0f0ed120f4b7c950f8c88a107",
	"assets/pokemon/anim/arctibax/anim.json": "956155ec6c8635db8e860dde8249e311c2a9efcedeb598cb3b848f386e640a62",
	"assets/pokemon/anim/ariados/anim.json": "a375d1964d2b0e23502533f6f4bc96da1d6a9927b19ab90be7539384e7ad46ec",
	"assets/pokemon/anim/armaldo/anim.json": "e116831b3241cee5dc2a334e11f257bb4ec289985a8f2cd0d4494ad4f5f274a2",
	"assets/pokemon/anim/aron/anim.json": "2203ebda514a0d292754bda4396f46752869987f75f9c0ea52d1efdffc3462e9",
	"assets/pokemon/anim/azumarill/anim.json": "afe2f3a65a3ff003d1149d42d475e059ecbc166390946e7d912265685504653d",
	"assets/pokemon/anim/azurill/anim.json": "e6e271e9d9bf11205fc7dfac44ec33d26383f9fa5369559beeee4175a3871645",
	"assets/pokemon/anim/bagon/anim.json": "987c6fb17cb81560346017e539c6b45eb7fa8240ba08835f6831ada94fafef98",
	"assets/pokemon/anim/bastiodon/anim.json": "a54e0944450fac2b34fc3dd92bb550b197382e1b767523b99a9e2d3bad70023c",
	"assets/pokemon/anim/baxcalibur/anim.json": "7241d5c494236028ebcd15f33b30f42ed2355fc49b71f48af95441d93f555326",
	"assets/pokemon/anim/beedrill/anim.json": "fc437dc43a42980c58f1f71fee91e2543502eeb3f6da50699c3f6b174dfb04bc",
	"assets/pokemon/anim/beldum/anim.json": "083367816cd9781970d2de782b8071bf4eef7b86b1069bafb71ae9971a5eb1b4",
	"assets/pokemon/anim/bibarel/anim.json": "202396db8bd7149dfcf07b8ce3f4688114b9ba35b3e5c8780b05b9a3a993a483",
	"assets/pokemon/anim/bidoof/anim.json": "2aea4bc1a6e2af37ade58b11353a816aaf0918e9e3c992cdeb99d4a1bf81410f",
	"assets/pokemon/anim/bisharp/anim.json": "5bf59909a83e2e578a3c5c5d7721312e6d011042f2a11eb6fa7de1c16569d2a7",
	"assets/pokemon/anim/blastoise/anim.json": "97874c235b0ee476668cb2478eeba40200a17e37abdb672929cb8549e2f61f78",
	"assets/pokemon/anim/blaziken/anim.json": "5724d1bc8e150586fccf06dd13912c7efa3cf2db570eb1c3f81e8022975b8c93",
	"assets/pokemon/anim/blipbug/anim.json": "846b21b2c258331029a0eea0e1c6aca76f129116fa74dec318b655325fd33b1d",
	"assets/pokemon/anim/blissey/anim.json": "b17be5f7464a0e83c8b07cc6f24f1fd5c73547a62dd6e188727f977614bb50a0",
	"assets/pokemon/anim/boldore/anim.json": "665e85f419bff08c1d9e49e9428463bb3d3390a29fe94f9b170202dc4d569f0b",
	"assets/pokemon/anim/bounsweet/anim.json": "0347903b33b54f401d66bed443b78ba5fc2bdbae5d7f4ad4f2851a0e265576d0",
	"assets/pokemon/anim/braviary/anim.json": "17d55ace722faf8519dd9180b78180ce26be101f4c87e9e2eb41a448a322ab65",
	"assets/pokemon/anim/bronzong/anim.json": "a5f762ef72ce7c35c93315deca1b2b7b241c7a75775768768be4d1fd8245a954",
	"assets/pokemon/anim/bronzor/anim.json": "18b3390b1ee8d804bb17f845002b6b4bd4e0cadf2b82c7aeb490df699ece457f",
	"assets/pokemon/anim/bruxish/anim.json": "a50d5618ce4bcb5ee56839c8ba37bfcdcb946aea985c93f12f0be086ac8b4464",
	"assets/pokemon/anim/budew/anim.json": "204e7d5dea89a78c1a71a668a951a5da213f823f48e1b96240667dec579eff21",
	"assets/pokemon/anim/bulbasaur/anim.json": "215b58c2ba47907393568291c3dbbf6289b1b0727e5a2352147b0c3c077a0202",
	"assets/pokemon/anim/butterfree/anim.json": "eb1e84f9dab8910d89bebaf4e3100dc93f43065871f3e09c582da5c4100dfce0",
	"assets/pokemon/anim/carnivine/anim.json": "88caceb86af2bce1effd7823e2e05e2332aa272ea3da962b486b1d38bfe4b9b3",
	"assets/pokemon/anim/caterpie/anim.json": "6e6238847467ef55ed93dc2ea8b6226fda731e4b9464563b6c29878136449379",
	"assets/pokemon/anim/centiskorch/anim.json": "26e8a9928bb92d850ce7ed1a8255cd27d9513380e3846177e57c47a148b58147",
	"assets/pokemon/anim/cetitan/anim.json": "8a9e59e9189ce1cf4c1a4e30c93644da04e38cdad0d05463d16c439d8cc15756",
	"assets/pokemon/anim/cetoddle/anim.json": "c1bf21188ccae33af9b23e74fb7d284ffdf590ea789cbeea0d60a50390ac9423",
	"assets/pokemon/anim/chandelure/anim.json": "d102ed79972bf9e612f5487e6de640b6279bead747d5b755d8de9d0e1879506f",
	"assets/pokemon/anim/chansey/anim.json": "5c34242981e966636ee4ca18606edf60060b72d781745e3612e13b2ad545e671",
	"assets/pokemon/anim/charizard/anim.json": "15952c04d9dc95fc4b457d112b5143be61e3d196b1a2483c6079e8ba9f97b43f",
	"assets/pokemon/anim/charmander/anim.json": "cb05dadfaee15634fc50d172ff71ac00d9ae5b15cf0cbc56396d4f0cd52eecb3",
	"assets/pokemon/anim/charmeleon/anim.json": "99202bc439dece1b59899dd29672a674e2a96c44ed1cc3a558023012459d87a3",
	"assets/pokemon/anim/chesnaught/anim.json": "28392f08caff897f78be49810b57d7d4749dad4f703353bff1c37b30ffd97d21",
	"assets/pokemon/anim/chespin/anim.json": "12d171e5b942eab3aa4e009ab6824e6923a9f338d68394426e00e6081d9828f9",
	"assets/pokemon/anim/cloyster/anim.json": "a5bddca50094b1775cac5098ceed3665edd2b956ae621e75593f43b97b817156",
	"assets/pokemon/anim/combusken/anim.json": "a20704f1f22cf35c4267102fcc58ad753c734fd8cb5ae1304fe6398da583d329",
	"assets/pokemon/anim/conkeldurr/anim.json": "c3b218d2aab4e0b67b1a116c202ca0c11ab2218b4882dfeefd5b0ab3d08a1bb4",
	"assets/pokemon/anim/corviknight/anim.json": "b1fbf5b3fac9967c0d2c62550635c9d2ef42d1f7610aa5d527689c99a41838d8",
	"assets/pokemon/anim/corvisquire/anim.json": "0389b391e1f87d7efc8566f977702df1223c5e19a93323e264576c6a60c9538e",
	"assets/pokemon/anim/crabominable/anim.json": "1ef28e5b04821441028bc591eb58ccde914fce2a8615ab2b6dbc9bab78d18661",
	"assets/pokemon/anim/crabrawler/anim.json": "ddeb33622471428eb038890f97a16b716be65658bccdaedc0f1f8f3c179aeb77",
	"assets/pokemon/anim/cranidos/anim.json": "8f918fe010dc022272f7eec50d99bc14c4af9de9aa018c7d87002c4d54272082",
	"assets/pokemon/anim/crobat/anim.json": "4b6ef8cc4e7f8002e1eb5e36be278cf3cad957913edebfb3cfe7638fcc5f8205",
	"assets/pokemon/anim/crocalor/anim.json": "e5418ac5ca754f3980c344f810f58de991d7919b820c44adece900ce453e6d39",
	"assets/pokemon/anim/cutiefly/anim.json": "4228e58825f3383db8710e385aa89a6ff9023576ce8e96f479ef8a099926e495",
	"assets/pokemon/anim/cyndaquil/anim.json": "2a8600d029ed5af407402d7d7db2dbf250dfca5ca3ff79affd4bab1bbd92e468",
	"assets/pokemon/anim/darmanitan/anim.json": "db9427c9405ebf32d0f979770fc6f73d2da9340c37394a0304c746631d507229",
	"assets/pokemon/anim/darumaka/anim.json": "aadc0757700f33794d2a3442cfef401c944e6d08d794028d78480f9f4bf7f707",
	"assets/pokemon/anim/deino/anim.json": "56c212adb47ffac849cbc8e58468370730b0005ecd697fcccef5f9b36a2c60cd",
	"assets/pokemon/anim/dewott/anim.json": "0c380cb24bbee97ea7070b747257b4a22b58bb6b0b8722cbf516f0e30ef34ac7",
	"assets/pokemon/anim/dodrio/anim.json": "16bff96e0abf5f44e683dfb619d84e9a65deb7bc9717495df88f27a4602d43c9",
	"assets/pokemon/anim/doduo/anim.json": "16bff96e0abf5f44e683dfb619d84e9a65deb7bc9717495df88f27a4602d43c9",
	"assets/pokemon/anim/donphan/anim.json": "98305e8cafe583d17c0d0836183bf71af41d73b957dfbfe2bdc3cd39f87610fe",
	"assets/pokemon/anim/dottler/anim.json": "76c4cbebc24e2651206fdc1b8477632bdb9b97554f455ead2633163a481d8514",
	"assets/pokemon/anim/doublade/anim.json": "6527c774edc33e628f12d608740a845db38477ccaeb39866abc82f09502e97f7",
	"assets/pokemon/anim/drifblim/anim.json": "fe883d917fa978b01c26de9d641772b8b912aa0d3b5d6316b188fb720e96a5f3",
	"assets/pokemon/anim/drifloon/anim.json": "e14cf1c8ff636c482b8c74bfeaa4a9037b88ccca2aa7e6c2ab6807d32fb3cc00",
	"assets/pokemon/anim/drizzile/anim.json": "dee08e545ee1c07174fdcb0acaccec9f02056e2bd2c59f348363b30a5287a767",
	"assets/pokemon/anim/drowzee/anim.json": "ff34520676a0dd921b1ada320c5cc63fb2bf5356eaac52bec6aa79f00d43ca92",
	"assets/pokemon/anim/duosion/anim.json": "802b90e3df604899ae1e16d99994860bb8597057ece33aded3a90fed8f15b5c6",
	"assets/pokemon/anim/dusclops/anim.json": "9ca38e058a857948d49f7e2f2509f825ff1e51c4a47b2b2f5f1c4a17df1be338",
	"assets/pokemon/anim/dusknoir/anim.json": "a7d0ef8f65f6c347b7941f5fffb415c171a91b6aeb72a0ccbf40b49417680c8a",
	"assets/pokemon/anim/duskull/anim.json": "b35b402f040c96d2431f4baa0acfd1cbcf24fb4058248627c767d4d12e3f1e17",
	"assets/pokemon/anim/eevee/anim.json": "9099b6288815fca98f0cd5a90eed218ecd96fe98b3209c77df7835b13c517dd5",
	"assets/pokemon/anim/ekans/anim.json": "2c0f87a877ce10756c64858c95989e2ffa79001ddfaa22f2dc5a37b2c4cca966",
	"assets/pokemon/anim/eldegoss/anim.json": "8e64e1a1219dbd93794bf125f3885b0125b8c725cd676dc727e65cde6195723e",
	"assets/pokemon/anim/electabuzz/anim.json": "91d4ddc2fb472a8d6bf7243256ec4144b4d5a76a5c633c0d0befb9ba3fc49c56",
	"assets/pokemon/anim/electivire/anim.json": "7bd822b9cbf18bec803faf0636cc2e4af762d9fa76687ba1ad69ff45593d43c6",
	"assets/pokemon/anim/elekid/anim.json": "7c7e70d84cd9c955b96d66937a643b195618d67db710514372b4497325365188",
	"assets/pokemon/anim/empoleon/anim.json": "37524c79227be1e003e4399d21a240a8b611002df73cd1d22c9b041d1f958b40",
	"assets/pokemon/anim/espeon/anim.json": "621cf5ea3e3181acff5df5adffc205467cbcd5ae7380bd1be276d6fdd5455609",
	"assets/pokemon/anim/exploud/anim.json": "00895ba184dee7c4efd7d9a64c977ca486cb8956f3b17dc857be2f9a9b1bd1f6",
	"assets/pokemon/anim/farfetch_d/anim.json": "cabab1be4695ed9c49acf5dd5fd87878d12ac541d3aac911dd99d89a7163f973",
	"assets/pokemon/anim/fearow/anim.json": "564ef5ab3c0cef448bfa94d35d4e6c3248105d69f0dd285e58de2e16747e819d",
	"assets/pokemon/anim/flaffy/anim.json": "e2db2c1018482ae39b4255a8b52da59d9b6e3ef75a31908b37d2d56dd5530bfa",
	"assets/pokemon/anim/flareon/anim.json": "824279cd4217c2ed94dbb33517219d322815e692e45fa3b1cd2a03622f9dc0bf",
	"assets/pokemon/anim/fletchinder/anim.json": "8a4e74f6848fd340f5adce4ca1ff409f6a05fe773c7a3a929e953e2b77184a8e",
	"assets/pokemon/anim/fletchling/anim.json": "cbf52aa24d87188c0ea34cd0c5914344020ed5d3708e7d91c8da86ef531ea677",
	"assets/pokemon/anim/floragato/anim.json": "3a8e41a181cd5321e45d56f92c9749c5bd8da942faa28771e5324e480c9d7fa8",
	"assets/pokemon/anim/flygon/anim.json": "34f849a2d9ea737c31f730e97af307e205da16e1cd4751c1c0de8c277b36398a",
	"assets/pokemon/anim/frigibax/anim.json": "c2dcee8e3f43ee2d7491ccd1904117abad5e95b8b7d0247a090e07d5b4745b6c",
	"assets/pokemon/anim/froslass/anim.json": "d008d8fa9c457054b19336e481f1d49d76943db5aa0952579926a27bbe3bc915",
	"assets/pokemon/anim/fuecoco/anim.json": "48b6d0243ae8819a5f81504438c029f139494563783b9ceb48daf6b38de7a90f",
	"assets/pokemon/anim/gabite/anim.json": "c7c80540898028b38e69210f6792c3368c6cec379995b830b73891f8fecf7d6f",
	"assets/pokemon/anim/galvantula/anim.json": "4c693ff0e3e53b2bbc612d29c63d50c6fe5980b8132271e391a992e9c3b5f498",
	"assets/pokemon/anim/garchomp/anim.json": "4813cddb288ef154a48b6a0249b8782fae03fb68651fd8986d4697ca6cfb9927",
	"assets/pokemon/anim/garganacl/anim.json": "665e85f419bff08c1d9e49e9428463bb3d3390a29fe94f9b170202dc4d569f0b",
	"assets/pokemon/anim/gastly/anim.json": "ba712522fa05ebe6096638d92f2f9e8d6f93e77cfc83bf81582d55bdadcdd467",
	"assets/pokemon/anim/gastrodon_west_sea/anim.json": "84f70ca75a8f962c5420a95bad31877b77744e0f5bbbf6ec9c302730fee18d88",
	"assets/pokemon/anim/gengar/anim.json": "b51470221533b5e9b1ef6cb2deb7a6fa189b221ab3d8d8dd251de615ed3b5218",
	"assets/pokemon/anim/geodude/anim.json": "0137937dd5dc132c362382d0c2c0da94fff0032afe8da8fbfd0c06c984fbb298",
	"assets/pokemon/anim/gible/anim.json": "48b6d0243ae8819a5f81504438c029f139494563783b9ceb48daf6b38de7a90f",
	"assets/pokemon/anim/gigalith/anim.json": "6ff752484810adb6e2119af67feda2d9ea5bcd1014758878173cac31067c39db",
	"assets/pokemon/anim/glaceon/anim.json": "7c7d98cc28bf1efae9c159d8819e0418622c8287141149cb472238a17d0f7850",
	"assets/pokemon/anim/glalie/anim.json": "6769266ea5fa2f3403304ede6ce68115b9b6d36954508b77457693f5a6527a90",
	"assets/pokemon/anim/golbat/anim.json": "cd195376325b59b8c2a8d73c1e1603ffd5919bc5404bb0b32ee5fbe0a6267a88",
	"assets/pokemon/anim/goldeen/anim.json": "96a2c1b9b1a88658608201f797ed8dc60d6299a39f716713488350172f3781f3",
	"assets/pokemon/anim/golem/anim.json": "9ebc6fd340ed99d67bcf3cd9d8bc35fa4114b8b735eb48eb28cd00b28ca9621d",
	"assets/pokemon/anim/gossifleur/anim.json": "83bd9203af902cea77001130f44d381aa57114e87f3624b58a18aff686cc5ce7",
	"assets/pokemon/anim/graveler/anim.json": "89dc565be8902f17e5d7084a5752c7c65902016adcfdf0fbe0ca0af9ab76266c",
	"assets/pokemon/anim/grimmsnarl/anim.json": "6fb648e064f95064d3b393e99f5e5b20b718884e487c57c9adcad2871486ee14",
	"assets/pokemon/anim/grookey/anim.json": "02f6317702c9a6249f9fce6858e48cc1c636268a97f46f980c6197c46e3243a9",
	"assets/pokemon/anim/grovyle/anim.json": "12c5809f84fee7eeb1bea8564d6a78fd98a4daad87dd0a88b796e46ee98bc578",
	"assets/pokemon/anim/growlithe/anim.json": "4f4f4c47d9ec6be859aed186f1526f910bd9cb148afd9745e14331e769c0825d",
	"assets/pokemon/anim/grumpig/anim.json": "abe505e0040e6ee6f607a1d52ba0a6704e6ce489e0b753bec64021c3515c1a23",
	"assets/pokemon/anim/gurdurr/anim.json": "8d431d89d62bd0a404971ce094d74639ff1b76f901de5485b3fd35bc429cabea",
	"assets/pokemon/anim/gyarados/anim.json": "0353fe5a78ac2552cf2d07f296489e5e025907fdfb333af227209c835c7d097a",
	"assets/pokemon/anim/hakamo_o/anim.json": "958553be2df1021308f55dd429f231a51682e0b54b4aaf716871717485f7aac3",
	"assets/pokemon/anim/happiny/anim.json": "02433652d25d8800955a4cd90749a2be4337701b10909dbd9e9c094bd62882cc",
	"assets/pokemon/anim/hariyama/anim.json": "96c0b6961f0e34895d893aa1d002d7e0875f999762c82dc9ecf7c2e00754aa70",
	"assets/pokemon/anim/hatenna/anim.json": "3e353ba51b1470fc15d3996a9b0afdc0d67df5940bc69aa496e7cc5c379a0e8c",
	"assets/pokemon/anim/hatterene/anim.json": "b21ae907703ad4331f08585f22489e42113450ca4802526ce222d8683e93979e",
	"assets/pokemon/anim/hattrem/anim.json": "fe761f3159c58150a1f235f903a82cb02116e253cbf07bdbedc73c5c374e91b9",
	"assets/pokemon/anim/haunter/anim.json": "98e11d86f7fa7cec403a325872611e48b8c441038fa942f830bcbd627d6f4a77",
	"assets/pokemon/anim/heliolisk/anim.json": "8c2af35d5a60ba5864d1f736fe3685585e711e21ec90d6b592a81ba762575b9c",
	"assets/pokemon/anim/helioptile/anim.json": "987e0b967afc0de37bcd1fb75d4de69932f2dcae5251d1f5075ee2f9e14e61f3",
	"assets/pokemon/anim/heracross/anim.json": "dd751a4ebb317e3abaca36bb15352f25ca90d03dbfa18f1935938dc26eba2fcc",
	"assets/pokemon/anim/herdier/anim.json": "5855ba0b26a7bb6301eb4250e39aca0a5c8582da5b9fcff27cb7f7253ab15056",
	"assets/pokemon/anim/honedge/anim.json": "6527c774edc33e628f12d608740a845db38477ccaeb39866abc82f09502e97f7",
	"assets/pokemon/anim/hoothoot/anim.json": "0a29bfd1d27bbc3fa1e0c49549dc1f12ec30963dfea82d6be25f28876b674665",
	"assets/pokemon/anim/horsea/anim.json": "666df7ae3665b7a4e6a57b5a790dbb4360c5af60af944f47780ff4245362e954",
	"assets/pokemon/anim/hydreigon/anim.json": "a39783044deda35b5298ba10de8340973df6b4798bd5526153f97f676fe5f28e",
	"assets/pokemon/anim/hypno/anim.json": "ee7c73ec58643c57914026563f814deea638d73dc317bedec5f3485bc16f1a8b",
	"assets/pokemon/anim/igglybuff/anim.json": "5fb572fb032dd6ef23223fffba1e726e400e855994e8952315fe962683ddc675",
	"assets/pokemon/anim/impidimp/anim.json": "8e348abde17cf900389aafd2644973268ca8240ec85721874c9bc34688597584",
	"assets/pokemon/anim/incineroar/anim.json": "d82d612cd496dab0e71d744fba3ab60b7a7969624e5440f16260422a4c326135",
	"assets/pokemon/anim/inteleon/anim.json": "78b3d45181e4788c50047994411879bb4cdd6b591afe0c7f44efe47866831e03",
	"assets/pokemon/anim/ivysaur/anim.json": "d3cf09a3288999bca99aef0ca2302cba5c85e13838edc9d17cb9312c6ab61d5b",
	"assets/pokemon/anim/jangmo_o/anim.json": "7b253e526159d23040319bf07f4427604aea2ed9263b79c45489c48542e875f9",
	"assets/pokemon/anim/jigglypuff/anim.json": "0d1c05f030394adaaa2439f62c6c411aaf4cc3a35270bac898120631c0dd658d",
	"assets/pokemon/anim/jolteon/anim.json": "d28ad4b1fdc5c9fd00a4bf6461d93831a543fbf2a06e4069f9b7a26a99466411",
	"assets/pokemon/anim/joltik/anim.json": "4c693ff0e3e53b2bbc612d29c63d50c6fe5980b8132271e391a992e9c3b5f498",
	"assets/pokemon/anim/kabuto/anim.json": "89dead18e5645a4afd3026802fd98ce499dce70aa7d2233af4fbcd1b25e605b9",
	"assets/pokemon/anim/kabutops/anim.json": "6d50087f7cefcb9a16777785c917698e826ff03940890ed971e1a5d7bad16d94",
	"assets/pokemon/anim/kadabra/anim.json": "79384da909716e158011d129b8f11ba1a6f1b0977041c98885732ec4b07ad255",
	"assets/pokemon/anim/kakuna/anim.json": "3ecf8a0f03db33a33c5252f87e2ff6fc975cdd726cd06c2d81fef31067a1e892",
	"assets/pokemon/anim/kingambit/anim.json": "6eec0c7e7d1348b92816fb4729cae43731bda871fd449b7d8360e2086e29bd8d",
	"assets/pokemon/anim/kingdra/anim.json": "835d35a4ded337c4c2d4d02fd49eeab3ac0c7b0b38be764a2899415a884bb7cf",
	"assets/pokemon/anim/kingler/anim.json": "fbaa987b3fea35822ddcaf39bac94227238219b8929367e613d5327ff31229d4",
	"assets/pokemon/anim/kirlia/anim.json": "e0972fc7a50e916c158349fac6d8a572fc4d1f86b091657247958cc1d7236bea",
	"assets/pokemon/anim/klang/anim.json": "1c2d779b932b862c7854a64e9d1bcc599d949115d699f60bb055ba18ca78d1dc",
	"assets/pokemon/anim/klink/anim.json": "1c2d779b932b862c7854a64e9d1bcc599d949115d699f60bb055ba18ca78d1dc",
	"assets/pokemon/anim/klinklang/anim.json": "1c2d779b932b862c7854a64e9d1bcc599d949115d699f60bb055ba18ca78d1dc",
	"assets/pokemon/anim/kommo_o/anim.json": "edf688faa3ea42655bb6c66b66df0e7b81e406a0978e8a5da70e5104d06618e1",
	"assets/pokemon/anim/krabby/anim.json": "03d22dc5e1364685947d585580ea03ad7e15f49fd23b0a76193a7056aeccc7bd",
	"assets/pokemon/anim/kricketot/anim.json": "ce0548ceea52ba6cfb0b5ef8c20dd6a8c9c4b84f067c39dce5315d23ded51504",
	"assets/pokemon/anim/kricketune/anim.json": "13ae976a7c6b3766efb67ad849f34950797122c053b7d05aa63face74a79f149",
	"assets/pokemon/anim/kubfu/anim.json": "a86dc2266a99aafc73c2a80bf3cf11623307c7af34807b9d0b72cf6ceadf5344",
	"assets/pokemon/anim/lairon/anim.json": "0d2e914b7fa98dc46e4e088e0facd851f1914db80c3ebc944c532e7331e48beb",
	"assets/pokemon/anim/lampent/anim.json": "d102ed79972bf9e612f5487e6de640b6279bead747d5b755d8de9d0e1879506f",
	"assets/pokemon/anim/larvesta/anim.json": "8435cd1b6226f757867301297b38e00ceb73b9a0d021b0382c0f6ea111837d1a",
	"assets/pokemon/anim/larvitar/anim.json": "e69d53c3bea5b1b228c2a16f125eb60402931936022a13c0b18c9907b0b2658a",
	"assets/pokemon/anim/leafeon/anim.json": "bc8ebf8bd80b19ac2a935389ba7f8560fc0550ef9a16fb2e4b8135afc0b8fcb7",
	"assets/pokemon/anim/leavanny/anim.json": "5b04d231a2334c608fd5693b09a5b258a1e085107850def753bba919ee5e60e7",
	"assets/pokemon/anim/lickilicky/anim.json": "ea934e6bf58fa792d0650486ec1954117e687c96fdeba64f412963fe4a293656",
	"assets/pokemon/anim/lickitung/anim.json": "eb9bef962850a9111ebb5f6c59a8788b747947244be1a6e5fe0d1d7909580945",
	"assets/pokemon/anim/liepard/anim.json": "5b3fcad2df306c187ecb0d2f8097e829e16abb2a586217a674a44b0b64a2ad8b",
	"assets/pokemon/anim/lillipup/anim.json": "22aa2b71c4e1f18e0dc161143284fa30ab85d405fbdb96400f6fbd6ce1af4bad",
	"assets/pokemon/anim/linoone/anim.json": "3b4ff37f9ff528144c1958ad70b55e4b7d69d6a42fc576a52ca8c2b1573a12db",
	"assets/pokemon/anim/litten/anim.json": "5bbfe2669b9baefd79739ce20f9e1ddf91950fd64e31a5a7aecfcfbe82ec3a03",
	"assets/pokemon/anim/litwick/anim.json": "6d680e9d9e3e3a51c4246975d313ce0048e71e93908119bd7fef14a217f3bb3c",
	"assets/pokemon/anim/lombre/anim.json": "0c1d71d7a9ab881a4d3498c9f86a4bdc0fd465289291beb25456731710148d26",
	"assets/pokemon/anim/lotad/anim.json": "7f348d4c8e536c16c1643add2bcf057e71d7181edc033d40897e47f8820f42d3",
	"assets/pokemon/anim/loudred/anim.json": "a226a8a1926e8e08b90e6d7d6fec18fa8e01f4f24d0c34f1681ae6f54035c347",
	"assets/pokemon/anim/ludicolo/anim.json": "a096f00287937f6f149f4960d6d0266a8bf6bd430a62f304927edb2991c81865",
	"assets/pokemon/anim/luxio/anim.json": "9070a16e3bb55b4c712d1d20aeed0f233678def0cc83155693a7dd5feeab41c4",
	"assets/pokemon/anim/luxray/anim.json": "d1148894c81f8e45aaaed238da60c0f734a5a9f31391ea3e8477c2e49c651278",
	"assets/pokemon/anim/lycanroc_day/anim.json": "18be910541aa33a0c9e1242f627d6a008978dc7940f1737ce125d7cfd8f39021",
	"assets/pokemon/anim/machamp/anim.json": "1993c21a8c2ade4345dfcb750803b1443e9251f8491b591f5ba4c41dac2bdf9f",
	"assets/pokemon/anim/machoke/anim.json": "002f7799d4867c33e7b4c049234123a2c89cf4458dbb7eb2da147108724a04f4",
	"assets/pokemon/anim/machop/anim.json": "378452fd522081aa9d0fb01dd21859ad5c87dae94eed2ee90b91502c794bcd99",
	"assets/pokemon/anim/magby/anim.json": "8a918655808305b67fe6ec852a0acc2ec105f190723e00c1e5507c0768981edb",
	"assets/pokemon/anim/magcargo/anim.json": "50e6ef516c7a2feaf339e4942569263696464c4c5afee09ece9b21e6130de1f8",
	"assets/pokemon/anim/magikarp/anim.json": "45d49d3471dfad477a53ef32c897f69e44a0ed7dcc76acde640c78270e87039e",
	"assets/pokemon/anim/magmar/anim.json": "672dc2361b7f05dd311a0435d7a4f17dfa32d3a64242d4d2e698c4be32583a83",
	"assets/pokemon/anim/magmortar/anim.json": "d10139617b5f3067fcb41d7e4c44bb6bc2f89862d5a2147702eac6a957e7eccc",
	"assets/pokemon/anim/magnemite/anim.json": "f04d26b03534b8414671f0f0b519ee5b89371023e8a4ab4c679b4791ce20826c",
	"assets/pokemon/anim/magneton/anim.json": "aaed39e4b8c3eb058d4e90bcd3d34b7d74e16d2986ef5ab97eae1292f477f527",
	"assets/pokemon/anim/magnezone/anim.json": "39e8c37c39b668ba16d028c56b4f0724c7d15f93fb2d3ae09cd3a958a3bb757d",
	"assets/pokemon/anim/makuhita/anim.json": "96c0b6961f0e34895d893aa1d002d7e0875f999762c82dc9ecf7c2e00754aa70",
	"assets/pokemon/anim/mamoswine/anim.json": "4fa06abd1e5d0812f783d67dbcd5159864515f9a184196042cb89275ceebd8cb",
	"assets/pokemon/anim/mankey/anim.json": "b3256259264e5607da6207c63c1cb2b40b7836f2cbe0a011fe1a05aa762dc61e",
	"assets/pokemon/anim/mareep/anim.json": "283576fe5ed7c7f963698d7d79f415d1cd092ff2c2266c4226991d01f62d9a9f",
	"assets/pokemon/anim/marill/anim.json": "542e725db5413cc247a8fd71e6f332912a0ce7ba09592bcdbc9480076df85bab",
	"assets/pokemon/anim/marshtomp/anim.json": "50285f420bb0f8fe658fd768307198a980b1e35f2cf0c9bcfb072cb0b8fe825f",
	"assets/pokemon/anim/mega_alakazam/anim.json": "a538c86a238b3ae621775a04179b1d26488a007b4375e7cf9e688eaa68b3ce17",
	"assets/pokemon/anim/mega_charizard_x/anim.json": "34ef26e6de5b3c8990ee90817608143b7bffca2b06fd1f80c882d9b65065653b",
	"assets/pokemon/anim/mega_charizard_y/anim.json": "852f832373ee5a91379b1bfb6493918f2e973cd5a14678c5100d4cc034d26c46",
	"assets/pokemon/anim/mega_gengar/anim.json": "b51470221533b5e9b1ef6cb2deb7a6fa189b221ab3d8d8dd251de615ed3b5218",
	"assets/pokemon/anim/mega_tyranitar/anim.json": "a7ca72ac97c3af44e71045bcf667012d51e8ed5b215d46e87c05306acebe9126",
	"assets/pokemon/anim/melmetal/anim.json": "b1a8e56787c6b41302afe346698a9956710d4910acf0ae1662259a07b646f26c",
	"assets/pokemon/anim/meowscarada/anim.json": "a1b20f52d1ceee98360fc41bfb1d4b0099f23d5f85da66d0ec2d065260b0049f",
	"assets/pokemon/anim/meowth/anim.json": "7fae6c96b7cd63c0a8bab9603e2546646054cfea035e43c013453cb5a815a8c5",
	"assets/pokemon/anim/metagross/anim.json": "5fe65ec9f2344e08c04d687aa63933fa356d4fdff6635ea2bc7e1516a548304e",
	"assets/pokemon/anim/metang/anim.json": "e230becc76c544af5afdfde60cd1add4b64681e8cb149b8133b32fff3bdf10c7",
	"assets/pokemon/anim/metapod/anim.json": "c4818eeb5a923a23cce2e66c6420bbd2f2e9fd1d59e97ab3578ba1b7311112ef",
	"assets/pokemon/anim/mienfoo/anim.json": "4da30f4d5806f512865f194b5c2c0c1a133cfdfc9a5eb633f952e54c02124576",
	"assets/pokemon/anim/mienshao/anim.json": "7e5f5ada08fc4afcaea65c65c1bc801fe5b7571f0c761b9b5b29ef92fad834e3",
	"assets/pokemon/anim/mightyena/anim.json": "8ddec0dd9a9f7103a80889fcaf4024918da79b42445342105e60d58fffec140c",
	"assets/pokemon/anim/mimikyu/anim.json": "d1de0a03fbb9aa0fa9b0e9c71e354ea0fccda9469ff03f532912ed31ff5a4ec5",
	"assets/pokemon/anim/misdreavus/anim.json": "e3f2e15928930763c76ffcf4091e82f842bef6661391a7aa5d654546f46d5fa8",
	"assets/pokemon/anim/mismagius/anim.json": "1f99fd742280d59e2fb0ae02f30c3325502f71c6feb034aab2d37ede7e3c7acf",
	"assets/pokemon/anim/morgrem/anim.json": "13f41b268b9e8e2d8fb70cc64252e1512bb2a4a5e14e1dad298eba4d3f0f8c11",
	"assets/pokemon/anim/mudkip/anim.json": "cefd83976d83a2bb317a2fd78f05f0b402b9ea5dbbed3f4cfd8def72571b9f91",
	"assets/pokemon/anim/munchlax/anim.json": "7c589d60eda6afb70be146fa344c273cb090bf83e5656b1bc6a34062448aa0eb",
	"assets/pokemon/anim/nacli/anim.json": "bf88451fc0fbf3d27a5e24ae1e094d7f080833449623a02467b8c9f57039f88c",
	"assets/pokemon/anim/naclstack/anim.json": "cb32cf7442e862b8f083433b511adcdc8b18a0e8f18bfc3899117944104e7201",
	"assets/pokemon/anim/nidoking/anim.json": "f07477de9e05021a380cb0d8f66348b5e740130fce4d52f76fbde549bd6babec",
	"assets/pokemon/anim/nidoranm/anim.json": "91781ba869a4b724a29b44d151c0356befeca051c617c480524a28c9878d02a8",
	"assets/pokemon/anim/nidorino/anim.json": "f44a1b028378d79e67136f85c0844693fea69fd942c52c9ee1d0b28d2e532513",
	"assets/pokemon/anim/noctowl/anim.json": "33a58605f2e34aea77f769f030469cf309f88859520836081fb3f0047845da6d",
	"assets/pokemon/anim/nuzleaf/anim.json": "b78a6f0d7a2c0d8168fce0c5650d745bc51e8d103e27d783b83a5bd1a0d30881",
	"assets/pokemon/anim/omanyte/anim.json": "3bd62b09862aee95fce8890ef8d987367f0903f7894db51475bad7ae3cfe2cc2",
	"assets/pokemon/anim/omastar/anim.json": "f7cf7f928652afcca9eda73195a6bad34baa7ad81de2a946b0d9cdca190f927d",
	"assets/pokemon/anim/orbeetle/anim.json": "3b3a45c48efa641069fba3e60b7710facd0aff37721497fff7a790126c64bcfc",
	"assets/pokemon/anim/oshawott/anim.json": "f6b44bea8be70ac907a6dace2eac60901b6cf08416e6d54cef7c87c58623c1c0",
	"assets/pokemon/anim/palossand/anim.json": "86f5fc6c8cf54f8d21e15239ba8ca5dca38ff67eba9ab8c83f98c6201d1e13ec",
	"assets/pokemon/anim/patrat/anim.json": "a111eb86d974d86c44d173588071263a0d471e01e5427c8143aa1340d537f01c",
	"assets/pokemon/anim/pawmi/anim.json": "9d4d06ed03d1613d58093c017862f45fe661992a8e7e2bea6e45f0643b6506cc",
	"assets/pokemon/anim/pawmo/anim.json": "a42ccc8117cf536151f9d9dd45a64817f032349093f7c03114a38e0fe24cc9a3",
	"assets/pokemon/anim/pawmot/anim.json": "a42ccc8117cf536151f9d9dd45a64817f032349093f7c03114a38e0fe24cc9a3",
	"assets/pokemon/anim/pawniard/anim.json": "bdde8909a558c13e51e09478b994f4bf8b83682b910b043e226d3d267b6aac23",
	"assets/pokemon/anim/persian/anim.json": "fef52280d641dd45a379422c9c5941ab2f72a4f9a8cf9f054ef09aa35ed00133",
	"assets/pokemon/anim/phanpy/anim.json": "ec42ec9500750ba5197e6dbd1db1f1966a0f95ad5e087eae6534fc8b56bc3974",
	"assets/pokemon/anim/pichu/anim.json": "cf8f0ebe47ff445d2a42e07f4538aa89806eefb12aa2cc4487035addfe565500",
	"assets/pokemon/anim/pidgeot/anim.json": "cfdf5a4bb55e28266d79ca783f8835f4a4a64125741ac206b9e18574fc1d9b16",
	"assets/pokemon/anim/pidgeotto/anim.json": "70bb31fbcf0e84c97098069a8734c80c949100f69f335e8ad7d91e6181090f39",
	"assets/pokemon/anim/pidgey/anim.json": "a0fe55cc7b99b015966a967154ca8fb3805709ee673750a76e5e7ed7974fe574",
	"assets/pokemon/anim/pikachu/anim.json": "32223c403043c92473f2f6f83f682bed1050462fcb055976f379f2d1fb201982",
	"assets/pokemon/anim/piloswine/anim.json": "323b58f7b374ae801d2d83818c7928db1731610f5aa8ebdc279e2985664111c1",
	"assets/pokemon/anim/piplup/anim.json": "d6002664340210812ec523fc3a1ae0e1ba12660ce04408b30ce7a1783ca84001",
	"assets/pokemon/anim/poliwag/anim.json": "1d8eb88b8761ef87116ce0ab869a18b25daa9988fc29ac4060da1794854dcd97",
	"assets/pokemon/anim/poliwhirl/anim.json": "27b5d004a1e18d9feb49e8b0151cb7ea3e6ee8b2dc7ee33ef5c8bfc6555dec49",
	"assets/pokemon/anim/polteageist/anim.json": "5901c60c7a691e5c801df0a904ba0a520deb6f43b166def31bf2982b2a8905ae",
	"assets/pokemon/anim/poochyena/anim.json": "f6155b4d08e39164a1bc80b591eb10033dffd530c103919e817dcef97a846d42",
	"assets/pokemon/anim/porygon/anim.json": "b1da88715a0f29878e607ee5a9f7e893eb0442c8f22eeeca95bc0104c3e526d1",
	"assets/pokemon/anim/porygon_2/anim.json": "e04a86eeaf3a33321b9175dde08a12d3a78d4f4d78786f0aeb8372f4aac6630c",
	"assets/pokemon/anim/porygon_z/anim.json": "ae04d27834e01e8262762e4df90b7142b7eb2329344e4c7fd4081002cc52865e",
	"assets/pokemon/anim/primeape/anim.json": "fcaedf3fa9678ff6f1363fd83348386d056f9b84c1a8f87911f73e5d47ffb7c5",
	"assets/pokemon/anim/prinplup/anim.json": "de129530253c4d20c3cd3df680ddae08b92f91393cce572fb735ae6e3af6f16b",
	"assets/pokemon/anim/pupitar/anim.json": "55ee52c0295e22b7103495a4431889680e1af2e498f2e0510d9f638706452e24",
	"assets/pokemon/anim/purrloin/anim.json": "c72f69404d74e88e58877956895816f55bf6b16d0030b7c3a9bd75e4b752bf87",
	"assets/pokemon/anim/quagsire/anim.json": "7407a585aec9f90c7e28c32f61eb1763507b101faed106e45f8149c53af954b7",
	"assets/pokemon/anim/quaquaval/anim.json": "0d53f2d345280e5ddcb881d2bb13f7dfde7d7602cbc612f40f2f8e05a671e4a6",
	"assets/pokemon/anim/quaxly/anim.json": "fc7e8f48bd2e58c48ea3566063431ea1e63f2bc30b05ff4afab954e1648e8df6",
	"assets/pokemon/anim/quaxwell/anim.json": "c166cfcd70390cae6027665654ddf740cecab2c2084d931aaa5a7b64b8157948",
	"assets/pokemon/anim/quilava/anim.json": "0fc3746389628d960519d3b8e0c9a6b519b584e2c08d7eaeaa1dc87cf1f8ff5a",
	"assets/pokemon/anim/quilladin/anim.json": "809481165ba7a714aedb98a9f27ae897be16f2c7764bc446423f9366bc7a5316",
	"assets/pokemon/anim/raichu/anim.json": "a42ccc8117cf536151f9d9dd45a64817f032349093f7c03114a38e0fe24cc9a3",
	"assets/pokemon/anim/ralts/anim.json": "97ae0b4d4fb8b3844aa193dfc17b464a94029c4ac9f8aec8f8a50cb33acffe04",
	"assets/pokemon/anim/rampardos/anim.json": "35a95a033f55d6e31f23f047bc484bcf73e5f6c5b2a2ab67e91a70f812e10e83",
	"assets/pokemon/anim/raticate/anim.json": "dae365b22f025fe2ff440bbee8ee90e8af661392efd8b291d3df8a943562ce24",
	"assets/pokemon/anim/rattata/anim.json": "11b2c0157b9ef927cbf22d28f1e806ce266987e2b30b0f1de1da318cf5a15062",
	"assets/pokemon/anim/reuniclus/anim.json": "1d80a5a456adb5ce1cf7253c8ea5abf47efde6dc8174225a97339ba3f546467b",
	"assets/pokemon/anim/revavroom/anim.json": "a6d230f359d1d98e268d9067c68d972344e649e2db4cb6f6d773ee761a92f516",
	"assets/pokemon/anim/rhydon/anim.json": "f69e6aef1159c628e376990d5d4f4a4f74234397b1ffaf4dee99755dd305f0ab",
	"assets/pokemon/anim/rhyhorn/anim.json": "5878bba9b1f5065b2f084a00e94794dcad96d505b22c5d6281697bf5887f18f6",
	"assets/pokemon/anim/rhyperior/anim.json": "c3c80928a51944cc7089645f0ac4ff3205ef7198684b565edd1656918dc48b2b",
	"assets/pokemon/anim/ribombee/anim.json": "413d59d24014d6cd8d955e38dbe600d417f1cfd89494f71194d4f4492759b77d",
	"assets/pokemon/anim/rillaboom/anim.json": "6b1f10ba8f739df54c03e929372dc3ff52b6b24caf3ed68a6f211f8fb6519a8b",
	"assets/pokemon/anim/rockruff/anim.json": "33d0662ee4cb6e6b22fd1a6f58c30f0704d16d5fbb379187d54069fe4d0d9c23",
	"assets/pokemon/anim/roggenrola/anim.json": "1d8e5e051a07813bc0d31068128dfc342e37976f1ca91dbccac844f88e5a75eb",
	"assets/pokemon/anim/rookidee/anim.json": "cc7ec99b03465e4d38cf962b6b8063aa982ec13f4a0002b9cf8834b11ee197ff",
	"assets/pokemon/anim/roselia/anim.json": "f359f6d65c58fd08b7cfc6f72794e3ffdbb3aa18a38f2ad003c5b414d90d9dec",
	"assets/pokemon/anim/roserade/anim.json": "2574d5db19f6a47cb39a44062e4262e84cdf6f8bd35f830634cb2f1f7b1a6b2f",
	"assets/pokemon/anim/rufflet/anim.json": "d97f6eaa527b7d30e9ba5f9037f9b6b18d0c2589d56c9ff1a997fc7cea771e76",
	"assets/pokemon/anim/salamence/anim.json": "5f019c6bcbb2ca53886601e35acf89761676cde2a2e4498fde53e0663d63e452",
	"assets/pokemon/anim/sandshrew/anim.json": "2f1dad8a4978b95305dafa3d76555c1dfcf8622d8e47e26ae83acd3783c2c24d",
	"assets/pokemon/anim/sandslash/anim.json": "fef1cd3fc033e1407da867bb4fb023c08e8d45367296f896f771e309bfec7287",
	"assets/pokemon/anim/sandygast/anim.json": "a38f2d87c568eede3408027524ef39dd3651f001d384ea1a04a54de7dcb6872f",
	"assets/pokemon/anim/sceptile/anim.json": "2b72a4da3ebd2eb130a5f546561afd1008e02845437c6462bc1fa929e7a8af0e",
	"assets/pokemon/anim/scolipede/anim.json": "6fa66e3da6a3632378af988ee922c942f727325e623558c0fc2efc16e84a198b",
	"assets/pokemon/anim/scyther/anim.json": "a057425ef10ae441638c6b3201c50e9c5ab43651027aa9a6cda88ab254df6a80",
	"assets/pokemon/anim/seadra/anim.json": "a5440e68a5c72303a1bd81761e7b6d9d5f0938cf1c39a4da091a0953ea48a9c4",
	"assets/pokemon/anim/seaking/anim.json": "56efb1b469cfdc0677cb1d4e581d3f0a683a78b826ef2802dd25bc25a3a4143b",
	"assets/pokemon/anim/sealeo/anim.json": "c0084653bece5713e4d1b60113f19326dd92cf5ba978772a5291aa8b4db118fb",
	"assets/pokemon/anim/seedot/anim.json": "d8fab5d9857366c479108e086a9e81112e498b27ee49d346086f421f9920ea09",
	"assets/pokemon/anim/serperior/anim.json": "71605b489a523a596d2abc11573c20131a7aa536483944b51600d0df75b63dc4",
	"assets/pokemon/anim/servine/anim.json": "6f2e667da9e427f9e2855cb2baf3dae98ddc8152374b042a81c4cf960b8fe4b9",
	"assets/pokemon/anim/seviper/anim.json": "939b8ba701966636075c2db9b4e95d4cf52e6e58c2db8268c05fb272d6bd83bb",
	"assets/pokemon/anim/sewaddle/anim.json": "3bf97f0e92ff0d35ada1485b7b74a837394a4a75674df281dccdd255bf259621",
	"assets/pokemon/anim/shelgon/anim.json": "56fa90ae673c63d8b5e167dcf8258d79ff3af983c78ed90cee63d6ac514d7e32",
	"assets/pokemon/anim/shellder/anim.json": "30951a7bfa246ae4c42055a957ce8fca34d95947fb7557bb46d3556b648dee5c",
	"assets/pokemon/anim/shellos_west_sea/anim.json": "45f0e055eb0cc0000d0743372666a2c9a0f8c43a7bf958ec6e036754d9dfa66f",
	"assets/pokemon/anim/shieldon/anim.json": "edf49a5ffe5e67833bd602d052e573f92b393d1064ad018f5db8f2cfa3755eaa",
	"assets/pokemon/anim/shiftry/anim.json": "95b35e34e10835cb433fcdc07140f51b53d7032ee34d84ce915cd68789718b22",
	"assets/pokemon/anim/shinx/anim.json": "796bf65d5379ec4bf73b9808a64b0387a91d7c7e5535dc34f33641a18c4298ff",
	"assets/pokemon/anim/sinistea/anim.json": "f595493a580d84daa281f09d35f5883796004e87e2603269f61340dfe6904e48",
	"assets/pokemon/anim/sizzlipede/anim.json": "c2dcee8e3f43ee2d7491ccd1904117abad5e95b8b7d0247a090e07d5b4745b6c",
	"assets/pokemon/anim/skeledirge/anim.json": "e5418ac5ca754f3980c344f810f58de991d7919b820c44adece900ce453e6d39",
	"assets/pokemon/anim/slaking/anim.json": "a185631d809d37dc8de84535640f87932ae5a887df0d3c6ea90de1392f82f6af",
	"assets/pokemon/anim/slakoth/anim.json": "0d3d7eb5af05f55cbf286b56116c6bdf3a91056b5e4870359d545ddf77e8b84c",
	"assets/pokemon/anim/slugma/anim.json": "5630d333f62d559c8c22605f0938754f3d09d128013feff1466d6b1c9828cece",
	"assets/pokemon/anim/snivy/anim.json": "616de6b12e2ebe4e6e49b86fa50882ddee3dd4582b2e92eeccb86733cdb5ea5b",
	"assets/pokemon/anim/snorlax/anim.json": "5e5ffb39a57a3cfd46671318f732e2fbc32eb04704b5c0034ec76cd76a0cfa51",
	"assets/pokemon/anim/snorunt/anim.json": "ec4e97da4d9170994344bbc73bddddecfa436afd2f1f293d510c1b8ff38ca1c2",
	"assets/pokemon/anim/snover/anim.json": "86b9a7acfdb6373cd98d1b5cf05e536777a4c27654e21f6ae9e7c7458517c20b",
	"assets/pokemon/anim/sobble/anim.json": "cf008f3642f9b4101729fa9e71c01f27864c68b27b3d9183dfda0d1d5777f617",
	"assets/pokemon/anim/solosis/anim.json": "95e8e24eda0c33cf5f83534817c81591d11b01f14d22d568c25245883c10e2c3",
	"assets/pokemon/anim/spearow/anim.json": "f8a7fb40a0f9e0ae758796e8d285c0f1106b1c33532f34eadaf04556fe8be539",
	"assets/pokemon/anim/spheal/anim.json": "7e9fe0a39b680b719aa386d38ef9df606e053ea21efa98aec81c9747bdbce075",
	"assets/pokemon/anim/spinarak/anim.json": "cd97fd6c2ed9296cc24b8c23159440a6cc1dfd378fa11b46532f27719b1e3fdf",
	"assets/pokemon/anim/spoink/anim.json": "d6d9639e343bf9abea937196b2429f84492a5caf50ceef87290acba9fc79d6bb",
	"assets/pokemon/anim/sprigatito/anim.json": "24ba2618fc3bdf994eb166e5a025a01fd3cf31d68d5cd61daf186b51725ecd5f",
	"assets/pokemon/anim/squirtle/anim.json": "202fa34455c7cf20d52918a98adff9360f1803cc01d96d926ea5c69a69589e67",
	"assets/pokemon/anim/staraptor/anim.json": "4c8b601c87000fec0afb2ecbfef0a70e4b85e0ac091f2f037aec568c1e4584af",
	"assets/pokemon/anim/staravia/anim.json": "4c8b601c87000fec0afb2ecbfef0a70e4b85e0ac091f2f037aec568c1e4584af",
	"assets/pokemon/anim/starly/anim.json": "bfadfae09cf968814e5c4d691586b36e6f77cd34fb8b2a3b4882218dfcfffbef",
	"assets/pokemon/anim/steenee/anim.json": "c9b5dc5852a69823b995e32de15f9feaa6b49ae1f24d54193296897c36f7d0e3",
	"assets/pokemon/anim/stoutland/anim.json": "caa3a7effcf4c5679a7bd8d692e12ece7a010f21458cb06325b4512abd2b72b0",
	"assets/pokemon/anim/swadloon/anim.json": "5b04d231a2334c608fd5693b09a5b258a1e085107850def753bba919ee5e60e7",
	"assets/pokemon/anim/swampert/anim.json": "ec306cf118579bc8e9e4412f4191ca1bceedfc9bd8816029cbf358bc46cc11e6",
	"assets/pokemon/anim/swellow/anim.json": "019cb1399c5ead59c719f0947fa1675f054ec3822eba9d6aa9c224322984b8cc",
	"assets/pokemon/anim/swinub/anim.json": "e0631efb091c8633b75908d08430f835f8e8343aaafea30294fd4d1f208f0794",
	"assets/pokemon/anim/sylveon/anim.json": "081ef22e7e0c0a372fc874177ae7caa48c13659f6f424208808ac3314ed84c95",
	"assets/pokemon/anim/taillow/anim.json": "62c7938bfad410439b83b3a8172e2ef717d1c13f9fbd12e70ee6ccfdf46bd72d",
	"assets/pokemon/anim/talonflame/anim.json": "f637386b81c0146e6dc699936a4d911c75b9b718bc9db353510494a2ffc2e8f9",
	"assets/pokemon/anim/tangela/anim.json": "502fabc223b1c8bc08f76e9ab0ffb787d26f02a275467b40ccffbd2b51c2acde",
	"assets/pokemon/anim/tangrowth/anim.json": "78ed5913eb77e87c89d5d3fcb39b4410e6308e883c12d8bfaa98ac13e989168c",
	"assets/pokemon/anim/teddiursa/anim.json": "b3836a81821869193cfd40b873c079a209958f3a2602049505640c4eed583a64",
	"assets/pokemon/anim/thwackey/anim.json": "2c3e4b5bf7917370108bb61d4e9c857a23f1a46649369b05a25ec8513bd05a82",
	"assets/pokemon/anim/timburr/anim.json": "a57c178a2d1e0ac8006c106934b07fa42ed4babf247eb0a4ac9545f31b3929d7",
	"assets/pokemon/anim/togekiss/anim.json": "958fbcaea90d60a2f7e99de82f8069c7cc48cabc69b66cf545c21543e9dc5487",
	"assets/pokemon/anim/togepi/anim.json": "17e9ca72db48a72ef2e8aa0e4936fb2f9f9a62d3404a8fc3858d7d416d9dc575",
	"assets/pokemon/anim/togetic/anim.json": "eab0edf28d74af8dd33b039cbf8d04b6cd21e9c77fbdcb6bc3e47f730b4ef905",
	"assets/pokemon/anim/torchic/anim.json": "1c1352c65e417e45edf7e57cb64fdef0ac38d807e21a3285b3f594db8f1d68e5",
	"assets/pokemon/anim/torracat/anim.json": "4ce127047626d51c3c421c0a31e5ee5131d4e22785a81cbe60345536d7f7ee36",
	"assets/pokemon/anim/toxel/anim.json": "a7d80b28510dc9de589d86a84abcbcedda533b64c2aa72230c44a4e943580855",
	"assets/pokemon/anim/toxtricity/anim.json": "dc7a51d5c4fd19b922689c360acbae67254ab090baad7a3a6453bcd05fedee7f",
	"assets/pokemon/anim/trapinch/anim.json": "d2b660b9050c721c49340db17e0b4963b5b483b46c74c72d9032a60a40013383",
	"assets/pokemon/anim/treecko/anim.json": "a1d5624cf9fbf478c5746d93a9fd30277bb1117b1022d6f48c0b6d6dd054089e",
	"assets/pokemon/anim/tsareena/anim.json": "428b0921d434845961ffd7fbb6cc4006d8de9cae90cd53c3da939eba77809cbe",
	"assets/pokemon/anim/tyranitar/anim.json": "ed5cc0570e9c4f2fb77faf490e6e6348abc13c0c3b5439ce64f9375e4d79875c",
	"assets/pokemon/anim/tyrantrum/anim.json": "bba6481e980d21c6cbb2fbdae58b249e21eec1ff8fa1a9912be9161883ac1f88",
	"assets/pokemon/anim/tyrogue/anim.json": "ff94fee3cc29845f04cabfb778e359f3fec111626dd07fafd91a7bd9a0324f6b",
	"assets/pokemon/anim/tyrunt/anim.json": "b4b8c8468425d745d306c81b0c6a16a8cb500e64628882376997cc50c9f2fac3",
	"assets/pokemon/anim/umbreon/anim.json": "78fc5c30a164b5b9d1a73b0c41b9b96ab59d40a03dee5f01dd10cdc1177334fb",
	"assets/pokemon/anim/ursaluna/anim.json": "d98882ae0acf9624f4239877ff4b4cdbc2b21214e4bec92c6a8d7fdd078a9592",
	"assets/pokemon/anim/ursaring/anim.json": "c2d59c9baca0da6b3cf6ab20aa61b188d4f730ab4da4b6f0ece5ff59fb841e3e",
	"assets/pokemon/anim/vanillish/anim.json": "df9aaa78a4220f7c4b4455e91d24028a10d5dae71c0fb5309b519228c3c70408",
	"assets/pokemon/anim/vanillite/anim.json": "425a6380e26a4fd1bb939630c503934699466f46f99bd66de1b5626f228783ff",
	"assets/pokemon/anim/vanilluxe/anim.json": "40e6511b7d1e1edfdcf6e7d02ed33e1979b8e2ca651f87122e8ffc3f440811c9",
	"assets/pokemon/anim/vaporeon/anim.json": "699199e5e30148826ceb45cce511542fad0a877fccfa607236a8bf0458685ec1",
	"assets/pokemon/anim/varoom/anim.json": "ade6249985cbc9408bda6831df9f68977bee1bc3775816d10fd96d4a65e1b2e9",
	"assets/pokemon/anim/venipede/anim.json": "e3d8f2421bcc939b23dcbe76849a827d83a3851d2f8b32a304b12993a1ed23ab",
	"assets/pokemon/anim/venusaur/anim.json": "64d24b68acfdae0f4d4ae25885bd8cc9e078433f60b817f1c07bec5d7621d8fa",
	"assets/pokemon/anim/vibrava/anim.json": "2ffb8e8d7776bc27d0f06567bb6d9ab5d328070e16300526c771f08baa17e802",
	"assets/pokemon/anim/vigoroth/anim.json": "846febc7b36f6815de308b9a45cb9acd6fdc0efdb8864136e8bf85a72ffec1ce",
	"assets/pokemon/anim/volcarona/anim.json": "5fe8d4ba36383cf98477660889d36ec7ef5e7ecfcaf7cf454a3875fb89dea1ca",
	"assets/pokemon/anim/walrein/anim.json": "1655f54fd915a8cad5ac6d2e9fa501904414755b3cb7808f4bf9826ffff2da15",
	"assets/pokemon/anim/wartortle/anim.json": "d8146842d1ae0ea232d1dd9c2a6522a52220d0899245c7934d1b06c35571e3c1",
	"assets/pokemon/anim/watchog/anim.json": "d2190ebf7dcbe83be75dd654c2907a57bf407ebb46e8c0245e970fcc2c4f935d",
	"assets/pokemon/anim/weedle/anim.json": "fc1e3a1eca8ee16dab557668d72850a988e743f35c373356df08e966bf08e685",
	"assets/pokemon/anim/whirlipede/anim.json": "c38af52b16c7c7d3b8f0637b414cae7b2cd5a8d8d85568ad631a08575f20f5ca",
	"assets/pokemon/anim/whismur/anim.json": "4ee57da9d67d143b095e11069db524066c306b90d9e9438fb9ea3537a64add1a",
	"assets/pokemon/anim/wigglytuff/anim.json": "9bb3e470633047571da7a979dfae697e70b8e98bce1a8f41fd398732deb7dc42",
	"assets/pokemon/anim/wooper/anim.json": "bb5265b01f977501d7a50acc37fef725fe72cce63288de9a0b0dccf9aafccb32",
	"assets/pokemon/anim/yanma/anim.json": "83c67c8d81879884a4e570542885f1a2b2fe182c549377489e6a83915846845c",
	"assets/pokemon/anim/yanmega/anim.json": "5c62158d7e403486119f973a4c97b6f90e7be2e291e8e9261eb10f4b20de03c7",
	"assets/pokemon/anim/zangoose/anim.json": "e24626107a20bc43e875d65ce145ee3a3ac071de52a8d7e7d8e535b7f1520202",
	"assets/pokemon/anim/zigzagoon/anim.json": "efee2c3a94f717c4e075539eed6018cba0764a5d57922f30e6729c37e22560c4",
	"assets/pokemon/anim/zubat/anim.json": "ef05ad9f755287f6fbb444d97615b153d3b5ff5007a22e15e256b92b7b0f4b23",
	"assets/pokemon/anim/zweilous/anim.json": "bad0422bdb1351dd2edfaa589a3baa273ba9ba3c9170d799a023b99d95a376c9",
	"assets/pokemon/anim8/abomasnow/anim8.json": "a1060bda8e5a68c16fcf09e4b00f1ff66a3b644b2931bd58289ca98fbc8de2b2",
	"assets/pokemon/anim8/abra/anim8.json": "5b7f059bb254f2d65562eb71dd2bd1a11e10851140e5bc0c1f056ed751a8e864",
	"assets/pokemon/anim8/absol/anim8.json": "ee483a4cd5e1293ad437da6ffa72866b691e3960c2d426c312b4597fe4ff6825",
	"assets/pokemon/anim8/aegislash/anim8.json": "27cc2ee4582fc6fcfbb1734432a528c97018c555f6acf957cc197b1991372c62",
	"assets/pokemon/anim8/aerodactyl/anim8.json": "09ddce6d1caef96ce908ad4b991f59486ece30049f288473a3739cd7e488b89b",
	"assets/pokemon/anim8/aggron/anim8.json": "f4876fd7b0c7da74d0f3797bfa34cca10b42068691f5537c7c70eb01e3c4552e",
	"assets/pokemon/anim8/aipom/anim8.json": "f5b247f918ce4a2ef46218ac95b2f83fb4d1af2019c329ee07cd210de4dec133",
	"assets/pokemon/anim8/alakazam/anim8.json": "1ac19495860d98cb5ff12af732f099d359967c9bb4f79c9d964670ca265c5c4a",
	"assets/pokemon/anim8/ambipom/anim8.json": "18f3ceb8b756a9f70f36943919567a2e0fecf2b7f893761e9ff8a2b202787108",
	"assets/pokemon/anim8/ampharos/anim8.json": "ccd09c296a00a4e65eed93950a947b5f0adc9b08b774da9ce897f124287655f2",
	"assets/pokemon/anim8/annihilape/anim8.json": "1dd148af2340cb776c3e5ef146eb17688e14789afac901a4fe9216059a6fe0a7",
	"assets/pokemon/anim8/anorith/anim8.json": "2305c726c5b2e0ee95d428cac4f62a8b7f76f21a29853408ab2a6d9a99378642",
	"assets/pokemon/anim8/arbok/anim8.json": "6f9cb206f8f4451c826d66cfd46b33470559c5e8662dc3aaecddb3d2b6c2091a",
	"assets/pokemon/anim8/arcanine/anim8.json": "9ff3ec55c1b26fb6607c5ceb4c658e85cfa13c2c6820ed60767763d36a1f5ce4",
	"assets/pokemon/anim8/arctibax/anim8.json": "d839733151c6979c9f4e91455967df0ceddecaffecfebde807c5531b88cdef0d",
	"assets/pokemon/anim8/ariados/anim8.json": "252e917814b5b09aca9ed6e65a109d446bef874c270f24c4e2f24b75c39e14d2",
	"assets/pokemon/anim8/armaldo/anim8.json": "a950510b6e7d38576b71610175362a84a36beff9bd65178577e8a20dd69461da",
	"assets/pokemon/anim8/aron/anim8.json": "e78aea25f41e65b9d66bb263e720fc0c95295a95d3df8534aae7e6f014200a18",
	"assets/pokemon/anim8/azumarill/anim8.json": "ad4e71130fdf7d4d64e6ca56daadb45c815cb9d32bc38840cf970ea875c73039",
	"assets/pokemon/anim8/azurill/anim8.json": "fad66bc915c5048096da7c85b4a70e61a5e06244e2958dfe6997883aefd8d445",
	"assets/pokemon/anim8/bagon/anim8.json": "a4b5b39ea14ed5c0b964e02fb0a3fcbacd32193ab2668b29a85292d3d3b1462d",
	"assets/pokemon/anim8/bastiodon/anim8.json": "85f65d660e7b9b44815ccc525976d29437b84951bbd98db68cac5747f8e0317c",
	"assets/pokemon/anim8/baxcalibur/anim8.json": "4a13490863ac3e377f777b0ad33ffe1438a4c9086d0514d51327b92b43f217f6",
	"assets/pokemon/anim8/beedrill/anim8.json": "96af16e75b176df3ffe3ef5850efd5fba350e718a534dfeac1ec74112cca97df",
	"assets/pokemon/anim8/beldum/anim8.json": "ce3b3f27a7f63dad4747b1678c128dcda10a326f6b0a3c8663e8ac737331a31a",
	"assets/pokemon/anim8/bibarel/anim8.json": "a19bf09564644ae4f2994c9ee8d45b01cebeb66366853301cb5b1efdf2c32758",
	"assets/pokemon/anim8/bidoof/anim8.json": "c0d62d921e4bc57c07f3df6da7240b90c6e4e660f46d06f5c51f26b28f5350b3",
	"assets/pokemon/anim8/bisharp/anim8.json": "6716a4042be0c3730ce929edaa72b5aa18d2b32193807f556bc0f95336b0811a",
	"assets/pokemon/anim8/blastoise/anim8.json": "4551ca21cedb620fb162ad9747da6f5dabfc1db8aba1cc3d015839eed32df4c9",
	"assets/pokemon/anim8/blaziken/anim8.json": "f3ca7e90ce63ad43a623137b4b694dd06cf16e2e979a875cd2c57a70576be635",
	"assets/pokemon/anim8/blipbug/anim8.json": "b57a6e3ebdd49e6ddf3e26094009cd17f32dc68fff6060a95dbaf2bb56d77625",
	"assets/pokemon/anim8/blissey/anim8.json": "2d4d4173e3195b42b4daba719b90f3119eda78895e05ab4260a1844b071ec9d1",
	"assets/pokemon/anim8/boldore/anim8.json": "1539a6d742adb8b1962b09a12552cad1b8fc05daef5e815064cf3d14cae645b7",
	"assets/pokemon/anim8/bounsweet/anim8.json": "ebb15f0947ab120443c906d03e065ca507ce1899a3ec3bbfc4b7aa307666fb66",
	"assets/pokemon/anim8/braviary/anim8.json": "169f5acb38925527838dfc1bf7a2224f83861d15aa105fbe150907565bc43dd8",
	"assets/pokemon/anim8/bronzong/anim8.json": "416e97d4172a96b710cfc95ee0f2bafde23927ce1c32ccbf637d6210373588d1",
	"assets/pokemon/anim8/bronzor/anim8.json": "7441ce68e7b5fa2c5c702514c74aba844ac0eec2e06ebfcc830811e493608f6e",
	"assets/pokemon/anim8/bruxish/anim8.json": "1d0bf8a2fdf486720731539bb8ab914658a408baeaa707d6653af53d9af95f8e",
	"assets/pokemon/anim8/budew/anim8.json": "22ac5dc41055ea2f3f78ea3c31d03e7dd475f32000fb3eae33d2ea899d81e42c",
	"assets/pokemon/anim8/bulbasaur/anim8.json": "20c1732cd2ae9254b028d828c538f1a59329e366f494cd89cd70978b01726509",
	"assets/pokemon/anim8/butterfree/anim8.json": "274e239b300b6a888eaff462f5e56cd1e26a7bbb6edb994f762ca16dc8d8056f",
	"assets/pokemon/anim8/carnivine/anim8.json": "1517e1826187e996a0d57029a2fedcca2c8176a48f211b2027ea087e1c19df84",
	"assets/pokemon/anim8/caterpie/anim8.json": "a8f02bc09537239ef775e2a08dc10e7230c027ad431e1a6cc533db4fd0a19726",
	"assets/pokemon/anim8/centiskorch/anim8.json": "eee1adc7671c82afb2e013546c40026b1ba81de8f5dc6a7c078af1e50bc3e16b",
	"assets/pokemon/anim8/cetitan/anim8.json": "1bac73ee4aa1676cad62ad4e18cbf062c33b35b4a60af0569841671caa4ae5ba",
	"assets/pokemon/anim8/cetoddle/anim8.json": "94a2a135ab671825f78a989b986dd236de87110b4a758ac71fc7601bbc19bf61",
	"assets/pokemon/anim8/chandelure/anim8.json": "b07f3af2ea9edfee2a216ccf612fb4fd40dbbfdeb41f066b52f430b70338b284",
	"assets/pokemon/anim8/chansey/anim8.json": "30122505419320c923b39637d7f1034b44abf3a6253f9b5d433d0dbe5ef8333f",
	"assets/pokemon/anim8/charizard/anim8.json": "2650f219f9b0cb44ea3b7c12b82bef200f4f64cc1a9196922e3e66bc65338cc3",
	"assets/pokemon/anim8/charmander/anim8.json": "39eacf4682d90b1f662a1c79b91635017bcb42bdee56c52147e43b5de0eaeea4",
	"assets/pokemon/anim8/charmeleon/anim8.json": "3cb09952052c556b52cf55738e88b6b24c192e2a2bec6bb2160c6e229db2069b",
	"assets/pokemon/anim8/chesnaught/anim8.json": "f7bef105aedcac8661564e6944ff15d0ed50708d99b01338fee290851ba98330",
	"assets/pokemon/anim8/chespin/anim8.json": "7b3d8eeeb57b1928b62506c35111fbcba8d2704ee172fb6bca2a1be3fa1ae5a4",
	"assets/pokemon/anim8/cloyster/anim8.json": "6287f08b82936d606f3848e88e8d8bc0716b00619121cc62c789d07c9c1219f2",
	"assets/pokemon/anim8/combusken/anim8.json": "030e3dd5c8588c4f928e188c86e8d3e7f836600b9573e8d57b03c0ff388d74ed",
	"assets/pokemon/anim8/conkeldurr/anim8.json": "0cf38c5b06ea1afaee4d8b293ab264bb4c99ca733697e39f7532be5d31a6fa9b",
	"assets/pokemon/anim8/corviknight/anim8.json": "fd09433c9bd55a7a5dac913e4f0558bec1031be1359c013d90dff5bd438832ce",
	"assets/pokemon/anim8/corvisquire/anim8.json": "a64db61c3a8894c0da97d1be259e6738601d922cb8c37b576e170db544c4c8fb",
	"assets/pokemon/anim8/crabominable/anim8.json": "5b5095317b44a6e85f2f8a138ac4305c1b3b2d8011c1d66e6481218c9fc76837",
	"assets/pokemon/anim8/crabrawler/anim8.json": "510520837e00e2611e4c51975a074d94e09f7dcc89e2a17d6a51ffa7c01e4fdb",
	"assets/pokemon/anim8/cranidos/anim8.json": "d6f64ab89001644b648f7b41cc12ffba372b12ab03a31f43316553d07ed05126",
	"assets/pokemon/anim8/crobat/anim8.json": "cfbf80b81287ee4f9f3328d0b2104421312491b0adb64620b23a9415be2636f8",
	"assets/pokemon/anim8/crocalor/anim8.json": "9997a9b7f2d3898e6e98f21e25ce4f774c543843cee46f8d5f45df1ed50c7df2",
	"assets/pokemon/anim8/cutiefly/anim8.json": "0d2fc06a9d52d06cdfac56f9345e27d2eb390274861d9449dd01669533f752ab",
	"assets/pokemon/anim8/cyndaquil/anim8.json": "facee4c1b2f43fea1451f3e17ca9b81a1c6831844cec92b967c050385cc74626",
	"assets/pokemon/anim8/darmanitan/anim8.json": "944db58488ca148ca06929621227ca7ff4e1a119efb639d399f51f3b84ae015b",
	"assets/pokemon/anim8/darumaka/anim8.json": "f7e4e3880cbebc82f87d9a2c23bc8b8142b42da829362d4a3e81150328ed3aad",
	"assets/pokemon/anim8/deino/anim8.json": "310c8c26399821d1eb0ec4902907869c7eba0d61eab696fbd65beda618496625",
	"assets/pokemon/anim8/dewott/anim8.json": "b0ab22e8b1bfea0b7eef174a54d071449700903929d59cc6212b89efeff63243",
	"assets/pokemon/anim8/directions8.json": "10f25a13a128f2bd56e9b0bd4ba32f78eec61799bd165dd2e7a6739a969c8476",
	"assets/pokemon/anim8/dodrio/anim8.json": "76843681960e81006333387d61c15a2790f303353623ae99f55cc07e51bee6e0",
	"assets/pokemon/anim8/doduo/anim8.json": "76843681960e81006333387d61c15a2790f303353623ae99f55cc07e51bee6e0",
	"assets/pokemon/anim8/donphan/anim8.json": "846635375db6f5acbb328bd937605fa95ab733f9523f99a656714b54621e552b",
	"assets/pokemon/anim8/dottler/anim8.json": "b8aa1863e5d02f609965e839c109903187d03b381d790f30fec2df81679c673b",
	"assets/pokemon/anim8/doublade/anim8.json": "bc0b9d6fc098423375986ffa7e585d5e5a393e64bb979025b9cc693ab964e22d",
	"assets/pokemon/anim8/drifblim/anim8.json": "6968e948922badc16401527b2079d9cd6f474903e016b7ca15c0a0a228154307",
	"assets/pokemon/anim8/drifloon/anim8.json": "a6666df170dab42c8f525d6ab33758f076d703ed50d2aaf7effa09687485a31e",
	"assets/pokemon/anim8/drizzile/anim8.json": "9b8374d5765d0719ecb557e3cff33189bfe943d348ae2c034ad17a2aae7cd881",
	"assets/pokemon/anim8/drowzee/anim8.json": "5d82242fa3f6e8577186d449a5f2078fc34f2b9239e2c68443a1c09afa604b07",
	"assets/pokemon/anim8/duosion/anim8.json": "9db859f26cc210cfbb9bb0f553f97e5d4adc10f8e0adb607bdadc1abd32b3428",
	"assets/pokemon/anim8/dusclops/anim8.json": "6fae9735af07bd40b35a5c801e5546371b765b6b800c45e3c0f0ff5a8beca4d7",
	"assets/pokemon/anim8/dusknoir/anim8.json": "cb11432888e4bbcf075fc11e4a42403606c6f56d9bc4b681a157eb6f0cf67a71",
	"assets/pokemon/anim8/duskull/anim8.json": "ebe99e13d0545231f98f70fa9e8798fded27b58bd4932bbc085ff9f3482f7c6f",
	"assets/pokemon/anim8/eevee/anim8.json": "41578c280424df77742cd00592556dc1ebbf85068ee6c0c3bbb14f785d76ddff",
	"assets/pokemon/anim8/ekans/anim8.json": "0882e1019b9f42831eb1c529e84a403f3182ea61a1b03e90c00f3e4ccdbeecea",
	"assets/pokemon/anim8/eldegoss/anim8.json": "2946436055c88a2daca7b60e1fcb1d6f58e5886994bd9f413579418a102d632e",
	"assets/pokemon/anim8/electabuzz/anim8.json": "22cba791769ac916451ee27bbe173c8c3d4a3b0f86466c0623224b9a843e6038",
	"assets/pokemon/anim8/electivire/anim8.json": "a5eaf7c6b855c9d92de3dc920dae29958e3dff9e7a3bc80f3e742fa52e7e63c2",
	"assets/pokemon/anim8/elekid/anim8.json": "8cb390745211f9ec9ecb6ca2c57ec8b723c03b9fd83687b41305b355874368c5",
	"assets/pokemon/anim8/empoleon/anim8.json": "a6beb40438700058c571faf525a65fea905d4f9f6ec29c88641c35118432fe55",
	"assets/pokemon/anim8/espeon/anim8.json": "75c91cf6ea59ffc4dd0424422fa95cefc9fa5d338857a16c1c1f36536df5e142",
	"assets/pokemon/anim8/exploud/anim8.json": "72ae757165c2b45590ac5b6830114e43472fbd5c99023cf8d65ad65fe64b0019",
	"assets/pokemon/anim8/farfetch_d/anim8.json": "f6b3dd032e59e9f494deec1eab8716cc005dbe66bb4aa0c5bf78e7551f32f181",
	"assets/pokemon/anim8/fearow/anim8.json": "75905a7a3ab2f52824d21218e16e56b031ed102c69752226f92e5668a6054ae9",
	"assets/pokemon/anim8/flaffy/anim8.json": "62088eb8df070e616b01b2dcd59e9d71d70fac317b4f4d156fccb3a2d5492c4a",
	"assets/pokemon/anim8/flareon/anim8.json": "5a2d958ad57486a637b6164d3a9e3e9a6561c9adc70c98a423fb726de7feb81b",
	"assets/pokemon/anim8/fletchinder/anim8.json": "efe6d5ddda8a161a0587253f50a1522bda5c13857b844542aba6aa304f0f3114",
	"assets/pokemon/anim8/fletchling/anim8.json": "0e382d316a8e9ff5b49648c7258dc0e00450bf9f90c12dbc868381a71e17b968",
	"assets/pokemon/anim8/floragato/anim8.json": "61063a3021537d5b942f5a43e31155ac65b2a581f62f5119e70ccc1743498f5b",
	"assets/pokemon/anim8/flygon/anim8.json": "e697b2eda5c4bee940f44a2bd21bd7c3a313d41e88bbb3500317553dd6fb2ebc",
	"assets/pokemon/anim8/frigibax/anim8.json": "be964d6d2df8ba03d106acdcd0cc1271cf362049faa3354631480e9011817c53",
	"assets/pokemon/anim8/froslass/anim8.json": "f11e25017fe39034ba020e6aa5456024276425ecddd49c6214905051c84dc6e9",
	"assets/pokemon/anim8/fuecoco/anim8.json": "6e7a81bbf3527cd5e78ea9cec8bf23113f62046aa968916900db98460e813638",
	"assets/pokemon/anim8/gabite/anim8.json": "c05b02689f47cf53867f0aea939076cd4c9244f5396554bb0a05bce9bdedba7b",
	"assets/pokemon/anim8/galvantula/anim8.json": "58ca6a5c5b0d7f0881e10ca74fff5e2690da0b5590c13d1ef7fc8c88ee75cb84",
	"assets/pokemon/anim8/garchomp/anim8.json": "90940bdfe5b560df83609a2f160809383f5f058a6d594047a04de2358a424079",
	"assets/pokemon/anim8/garganacl/anim8.json": "1539a6d742adb8b1962b09a12552cad1b8fc05daef5e815064cf3d14cae645b7",
	"assets/pokemon/anim8/gastly/anim8.json": "bc5d31dcb57309cd0d348eef800e0e1e20e7b8578f579c3450a28ba7e2c2aa6d",
	"assets/pokemon/anim8/gastrodon_west_sea/anim8.json": "ae15bfb61119ce3e1864903620ea6fcb307a4ddade87aa8a5b0254d999c39018",
	"assets/pokemon/anim8/gengar/anim8.json": "eddf2da68b37b9febcf4ec0cce27d0607e949c66da7c30f40305c67f677b7041",
	"assets/pokemon/anim8/geodude/anim8.json": "26ca14dbc98e01a55fcde439e73d39c7855190646cf55a96e9dae14f56a231bc",
	"assets/pokemon/anim8/gible/anim8.json": "6e7a81bbf3527cd5e78ea9cec8bf23113f62046aa968916900db98460e813638",
	"assets/pokemon/anim8/gigalith/anim8.json": "0137d5780348a0b55281ca0c286cd2ad3acd455bb918963fb7a849cb724cdd48",
	"assets/pokemon/anim8/glaceon/anim8.json": "48343418026140b44b74a917ab8363a000e9ff12dbd2ff15e860be9194b2802e",
	"assets/pokemon/anim8/glalie/anim8.json": "39eff53c0104265259dd4e8afcb52898a511e0ab18746edbf4c195c2280eca61",
	"assets/pokemon/anim8/golbat/anim8.json": "203a0047a1cfaa9e0328285d056ab0eb1c9cd5f7263402f65e1c4c59f1a8ee7c",
	"assets/pokemon/anim8/goldeen/anim8.json": "f4259c208ce8e4da26084658e145f0a2c44d7626d7c509cd423d5cf0bcbc280b",
	"assets/pokemon/anim8/golem/anim8.json": "9f9bdb5c7761fbfaa7f65345f0a662b7e95d493bec61ce364dac613fd6e515f4",
	"assets/pokemon/anim8/gossifleur/anim8.json": "004bfd01d4b4eff72d06478abab056358c4e6c24a872d898ec4ea4f621d28573",
	"assets/pokemon/anim8/graveler/anim8.json": "b2f2f4e502bc913bbc1acd774e8ca74a2fa6c4512fd888ed79641bed0d30234c",
	"assets/pokemon/anim8/grimmsnarl/anim8.json": "35393c4384044b2ffe516fb8faccab56a67a92942fb739dc6d846ef5db46a5c4",
	"assets/pokemon/anim8/grookey/anim8.json": "eae8897ca19ebeb9ddf15152b87a5851bac998bceb858ae2f9b21b028e47c02d",
	"assets/pokemon/anim8/grovyle/anim8.json": "b4c266025f9992279e49065e43b17099ee65ea0a307f30c120f2e481ae8bab9f",
	"assets/pokemon/anim8/growlithe/anim8.json": "21bc8f238297868610a1fe2da8351bf815825c67709af7edf65af1be38eaa5f4",
	"assets/pokemon/anim8/grumpig/anim8.json": "718056b1dc650573bcdc36f6a2351a94b5c1522672e4e018693e09a7dde413a1",
	"assets/pokemon/anim8/gurdurr/anim8.json": "047e5c929e1b1d4dab948b00d0ab7f2ec82ed2a286af9d63bed80836d2ee3069",
	"assets/pokemon/anim8/gyarados/anim8.json": "382b9bfab879626da48db1cc2445a4045667f4cee10b2d0befe75ad9023865ad",
	"assets/pokemon/anim8/hakamo_o/anim8.json": "1591b9ca6b4ee600a19e62b5548fd2116f212dc37527aee0dd28d2bed4fbaa94",
	"assets/pokemon/anim8/happiny/anim8.json": "cbd65dc05910dd625cd6030f587998dfc1829d59e864425d082f9edf15264257",
	"assets/pokemon/anim8/hariyama/anim8.json": "58d85d1dbe79aaa14510f4b87614480bd7698a8580d85d0be05b52f3c9fc808e",
	"assets/pokemon/anim8/hatenna/anim8.json": "a304345fddc97b63caff672d3322e30e44152935444fd8a93c40cdf5c9a8b9c1",
	"assets/pokemon/anim8/hatterene/anim8.json": "623adaf50f05ea9080ba0604565eabfff4fb0c3ba278b78bcbbc2d9051829dc2",
	"assets/pokemon/anim8/hattrem/anim8.json": "04c10c9a048330fb02b2e0dceb9f474037fffc4c831c00f8a53dde5b93db24b7",
	"assets/pokemon/anim8/haunter/anim8.json": "ceb0088750b6bce1734d186d54f91333cb884d3f6b6d0df1d1b57f3d6c214720",
	"assets/pokemon/anim8/heliolisk/anim8.json": "6a0daf65870aa755eda39126d72731d470bddefc7b8b4d3edde6d5c74e421ac0",
	"assets/pokemon/anim8/helioptile/anim8.json": "e33337d2dede46944338fc4b0086c857b61ea5e1ddbfc3cbc2a5e83a8fc363da",
	"assets/pokemon/anim8/heracross/anim8.json": "55515036fad97c16b3de39f2236b717f9aad14b62cd5cfe6e6a6938b3e38ed44",
	"assets/pokemon/anim8/herdier/anim8.json": "bf96a6c03dc597cb808cda5bd0bee5715f0cda1e0d5c3cabd0a3a866b2e60e9d",
	"assets/pokemon/anim8/honedge/anim8.json": "bc0b9d6fc098423375986ffa7e585d5e5a393e64bb979025b9cc693ab964e22d",
	"assets/pokemon/anim8/hoothoot/anim8.json": "e4dfaa5ad93ca8001f1bcc1aa77037f8c1d0abfe982f6b876e2ccdfd5e3243d8",
	"assets/pokemon/anim8/horsea/anim8.json": "f4d7bf30fffab77e4adb1544a6e470d3b536ff532cf7b3fff89a6ab46abd722d",
	"assets/pokemon/anim8/hydreigon/anim8.json": "7fcc96516db7fa28bdb327119e65ed3a557aa3e0b41d3bcb5632c515f372a736",
	"assets/pokemon/anim8/hypno/anim8.json": "25cfcf41945fc69b854ad5e6dd22a2781ee4354de5f948c5fdce4b0be61842bf",
	"assets/pokemon/anim8/igglybuff/anim8.json": "6e5d0c61b4d2e9fd82393021f8d04097d9c7e55bc3088394d756d5eedc0f2c60",
	"assets/pokemon/anim8/impidimp/anim8.json": "b62d3eab41ad08f59ddf7b39fdc35e99a7b627a447246c44f5414d12b93e051d",
	"assets/pokemon/anim8/incineroar/anim8.json": "3c0547b4021d9760f5dcb278c3aba8954d67e6d16779da241e678a2dbda1fbc5",
	"assets/pokemon/anim8/inteleon/anim8.json": "cb6f3b68fde5fb0faa53f3d35f7bb97aaaa6726603ed0c646e869d7167d3d5af",
	"assets/pokemon/anim8/ivysaur/anim8.json": "70748fbbbf35baf34cc90e3e0d31cd1ea5690c75bc6fc6f0984f4f71bcb8a149",
	"assets/pokemon/anim8/jangmo_o/anim8.json": "c5b912c995f7c856f710d024201f447b78a362924d0048541c6ef388299f13a4",
	"assets/pokemon/anim8/jigglypuff/anim8.json": "c18cf9adb6c3676003bdbd363cae42a25fbc2a71d942693c941d90fe6f2f54a1",
	"assets/pokemon/anim8/jolteon/anim8.json": "da224a0af68bd182c396804d3740cd8ed55ba2c49a8114d3b4c7d980fe456d86",
	"assets/pokemon/anim8/joltik/anim8.json": "58ca6a5c5b0d7f0881e10ca74fff5e2690da0b5590c13d1ef7fc8c88ee75cb84",
	"assets/pokemon/anim8/kabuto/anim8.json": "623e414f56ec1a12044e379b397576030dd795ff550b0a08c136363bb11f7bf6",
	"assets/pokemon/anim8/kabutops/anim8.json": "93fb3bcb19cb519b4b615d2627464d7f1fafdd7a1cf8ff2225bb425cf94b6261",
	"assets/pokemon/anim8/kadabra/anim8.json": "17892ad9b7a593946674991ff75295d7e0591adaf0c54cc82ebd5624e01bc1dd",
	"assets/pokemon/anim8/kakuna/anim8.json": "6d57cb9a768a41e8c568d52b7ca4e3651d61c3c18abf2ebde5c8f6fe5607ae11",
	"assets/pokemon/anim8/kingambit/anim8.json": "1e78fcc3fd6b258f8b385960d97cb66469643ac3e0172386b608a1ca5558cf16",
	"assets/pokemon/anim8/kingdra/anim8.json": "f7930acec68dfcc30e844130935cc7d3316a7d047efa8c46af9a1d54a82b8a49",
	"assets/pokemon/anim8/kingler/anim8.json": "bc1e474c5b47cacf36613104b5d123ea6194fb374f5a6fa9d2d77d82a6451b0b",
	"assets/pokemon/anim8/kirlia/anim8.json": "7796ec3ab6b4cd47d539c9d966ed4d1307281976c3d553135340c2d2f147a3e4",
	"assets/pokemon/anim8/klang/anim8.json": "91c894652a6c87a51a5671b7083ebcad55aa3548be9fa0cdc5bb0b0411d43188",
	"assets/pokemon/anim8/klink/anim8.json": "91c894652a6c87a51a5671b7083ebcad55aa3548be9fa0cdc5bb0b0411d43188",
	"assets/pokemon/anim8/klinklang/anim8.json": "91c894652a6c87a51a5671b7083ebcad55aa3548be9fa0cdc5bb0b0411d43188",
	"assets/pokemon/anim8/kommo_o/anim8.json": "4972f597ce73539bf5704856e5d1dd97f1fbc469c08ef4f0fc4d074b45568339",
	"assets/pokemon/anim8/krabby/anim8.json": "589cba8c6f5d547550930eb8f5ac7e45964e9a0e9480aca11f9a283a3ae21491",
	"assets/pokemon/anim8/kricketot/anim8.json": "78caf047381722f4a53bd8f27622f2027de1c8a50e839dcf233494767fa29318",
	"assets/pokemon/anim8/kricketune/anim8.json": "b633f2fc94e3c833c38ea9cdc2205ba93b3296e708d07c6fe8ed3f6b63d190a9",
	"assets/pokemon/anim8/kubfu/anim8.json": "27ad137deec19a596334580059d615b84644a1e83b104bafce20d48009adea17",
	"assets/pokemon/anim8/lairon/anim8.json": "4df5bbec18447a8aff40b9c0a66bcc79757d26ffe26d212bfbf4f2c267eb91e6",
	"assets/pokemon/anim8/lampent/anim8.json": "b07f3af2ea9edfee2a216ccf612fb4fd40dbbfdeb41f066b52f430b70338b284",
	"assets/pokemon/anim8/larvesta/anim8.json": "349af08407809bc9fd49ab3b5e644880075927dc362f47cc1b49ad90fc7351f3",
	"assets/pokemon/anim8/larvitar/anim8.json": "79cbba3dd931f642bc361732cff82db1d3be7f05b36d29d9c36506ce3e4a6d86",
	"assets/pokemon/anim8/leafeon/anim8.json": "d237dad22f33f22c311559d319e02dd7bfc5e9fd9507df1c90e02dac19467ea4",
	"assets/pokemon/anim8/leavanny/anim8.json": "5c97a6dba388334e2b42e34593e50f536d33d0287608efd664f86b2f634011b6",
	"assets/pokemon/anim8/lickilicky/anim8.json": "677d0daa9ce0b96eaa3eee360d6ea76d818a65c9e5130b02b3dcd5246f295ee5",
	"assets/pokemon/anim8/lickitung/anim8.json": "dc9c2b36168813ac61841a349046c18d664a200bb86f9036222f8447063da939",
	"assets/pokemon/anim8/liepard/anim8.json": "078d5a026dd5714774f255afc7d3d07f52d66a9170b8da50f8579269bfb6d7e9",
	"assets/pokemon/anim8/lillipup/anim8.json": "e02a8d360068d618e7be8699b778686c61fe97c367c3eddca2cfcb9db9820bf7",
	"assets/pokemon/anim8/linoone/anim8.json": "a47878ef0f026513ad74c9f910d731519fd7412220ec6992fdbf438964b99340",
	"assets/pokemon/anim8/litten/anim8.json": "8395c95f39cf490cda71446b9c4834dfda1b181cbd5dd27a5c7b22e7df66eb47",
	"assets/pokemon/anim8/litwick/anim8.json": "1630b1fca68af1c8c863daef79cfb16774035d17990119b6418e634f92838f18",
	"assets/pokemon/anim8/lombre/anim8.json": "cc21c76b6f350fe0418c7966b9a41981daeff8681fa13fe354ff419373825cea",
	"assets/pokemon/anim8/lotad/anim8.json": "0e6ae68bcce1907fb88ee5801a6948f80ea6051808084d0d394568261c059783",
	"assets/pokemon/anim8/loudred/anim8.json": "a37b0f894176dbbabb4c57792421ad10b7e75183327e8a2927221104379eb0c7",
	"assets/pokemon/anim8/ludicolo/anim8.json": "d9085455e8e5485e58c88f9101fa01d10aea08b225806fde58aa7b4e2916da68",
	"assets/pokemon/anim8/luxio/anim8.json": "091b896f69b102a83b2f477d80585e0039fdfb5c8075fd635b96a0ef2bf84b7f",
	"assets/pokemon/anim8/luxray/anim8.json": "892b6bbe1f9f6476b81f52610b3a096b41772275190035d8aac6286863cb392d",
	"assets/pokemon/anim8/lycanroc_day/anim8.json": "5ac2f6197c230c601250089ef2e177036e1e55b3e6e02762e5c467b81b7b181d",
	"assets/pokemon/anim8/machamp/anim8.json": "2b7e2c7c0745fabeab94b881d0da1212d24fc188bea8cd334d844d2d2777b44e",
	"assets/pokemon/anim8/machoke/anim8.json": "a428c91685d7e2a6757cad3dab328d7fd83704408cccb03be79b4c69eb7d3157",
	"assets/pokemon/anim8/machop/anim8.json": "fde23878457dd53bd969548267b0201adee262c62526f10c8cb51bb54c0c11fb",
	"assets/pokemon/anim8/magby/anim8.json": "d5dd871044ae2c2b69fb094dfa1c98dcf1c32ff0abc6d8a18082deda0a06f548",
	"assets/pokemon/anim8/magcargo/anim8.json": "8e98482f061787a405a7c61419c39129506a0e62162bc2f2ed340b9f1446df8b",
	"assets/pokemon/anim8/magikarp/anim8.json": "8f6c6fda53393552d91496a2455fe7c56e5aedbd07c4f83690cb95c5875e6b79",
	"assets/pokemon/anim8/magmar/anim8.json": "ee0f01ddaee1c2b3bdd80507e0b65ae940ac14e502e49d666688de0fbfcda635",
	"assets/pokemon/anim8/magmortar/anim8.json": "6ff70c0d033de89470ce864584cc46e3402be07dc1ee68f47af1ea2fb24c7173",
	"assets/pokemon/anim8/magnemite/anim8.json": "59cb373f8f77578cd6c1a285c0843c3c78051923fb729c911ea4bc700e99dd17",
	"assets/pokemon/anim8/magneton/anim8.json": "4d4f33427dde2a87c9a8744d1a7c3871571cffb70b813b105e8aee308321c952",
	"assets/pokemon/anim8/magnezone/anim8.json": "24e0cbebb42bb3ad558e3e8f3f18cee0ccb6f97d3bca3780e1d6fd1f6f4f949c",
	"assets/pokemon/anim8/makuhita/anim8.json": "58d85d1dbe79aaa14510f4b87614480bd7698a8580d85d0be05b52f3c9fc808e",
	"assets/pokemon/anim8/mamoswine/anim8.json": "edb5d30eb4791472a4ecab0a0cb70086e8cc2f9c67569935d0149288a730bf8d",
	"assets/pokemon/anim8/mankey/anim8.json": "e23b043185e42488dc1039df6f28065601ebb2702d00d5da60a3fce5315b0942",
	"assets/pokemon/anim8/mareep/anim8.json": "1d3d31ec1bf9a68e08ef8a6c2fda5b90b03cbfbf55d82da0ada702d1295867c8",
	"assets/pokemon/anim8/marill/anim8.json": "b4f6ebf25e7bd6359afe6bf0afbe9310611720d59db3762fbe50ca552fc8ef5f",
	"assets/pokemon/anim8/marshtomp/anim8.json": "35c1db285e46f893098a9ae21e75cf1672badc12e6c515f0f97c92f9a56f18e6",
	"assets/pokemon/anim8/mega_alakazam/anim8.json": "378633cdba4135974efd750d25093beeb5a457e5fc50a5945c8fd257598c47a1",
	"assets/pokemon/anim8/mega_charizard_x/anim8.json": "3f62314ca90502559ea5a6f77f73175cd8af4cd11b07039215913948b05fbf03",
	"assets/pokemon/anim8/mega_charizard_y/anim8.json": "b351b33c91e371b9f9efd6c6ded6891dcb6118c3f319d8871f9d7c1a3e2ca9e3",
	"assets/pokemon/anim8/mega_gengar/anim8.json": "eddf2da68b37b9febcf4ec0cce27d0607e949c66da7c30f40305c67f677b7041",
	"assets/pokemon/anim8/mega_tyranitar/anim8.json": "c5640d9c5ab92f411eb765e4dfb2a26ea3689da832587872e1ed09106978487c",
	"assets/pokemon/anim8/melmetal/anim8.json": "75c56b06d67339bb2530b9a00d5285a35f618454033a2ecf2211b4d4c8458807",
	"assets/pokemon/anim8/meowscarada/anim8.json": "10d77f5472518ff4be799a2e9e9c5f6876ab11d7f7d2b53d76f0252abdc54cde",
	"assets/pokemon/anim8/meowth/anim8.json": "1b12b610c5429d4de272ffc92cd3aab383023608d95f2a7e74b7601039de4a03",
	"assets/pokemon/anim8/metagross/anim8.json": "881d063559f1f32b5d9a46bc373daabd693e51c20ac79728cdd3b4dd6a50ba4f",
	"assets/pokemon/anim8/metang/anim8.json": "08c28d300f56de09933fbf449bde9318cc2b4544666dac8e6aaa2376b435b2da",
	"assets/pokemon/anim8/metapod/anim8.json": "6c858d69314482b207c317b3fe5edc1336dd6f6e6ce35b37c9be69e660365d24",
	"assets/pokemon/anim8/mienfoo/anim8.json": "efc36642fd49f7cd41bb1394f46500aca2ce653e3feb33af1caadf64c9629aee",
	"assets/pokemon/anim8/mienshao/anim8.json": "1df36d037d4705371ececfc46bfff3fa77d8a99bef7068f63243f1d80ff62f52",
	"assets/pokemon/anim8/mightyena/anim8.json": "8b5630479612b9ec74058bf235ec4210d96b78e9464ddf9c40631d2b55a8ae08",
	"assets/pokemon/anim8/mimikyu/anim8.json": "970d11a0218312b8847bd1869a655fa3bb7cf8f8a4068c0c840ba5274ba567bd",
	"assets/pokemon/anim8/misdreavus/anim8.json": "cbd4e174f9a584260611fbbc5a76617ba0988a56cc91ae632decb1a6e261b9fe",
	"assets/pokemon/anim8/mismagius/anim8.json": "0c24e10cee7c75eefacf8b1cdad32f9324c3b168ff70a047f77e5b6f7ff2d203",
	"assets/pokemon/anim8/morgrem/anim8.json": "70d4e32aa5f3ada4176125b25b16ef855fcea7bc11f3e2d36375a6e300c67bc6",
	"assets/pokemon/anim8/mudkip/anim8.json": "b7194e85a5c10326e8e50bad68f46ae93cc101f090d3839ba61bd554b50a8990",
	"assets/pokemon/anim8/munchlax/anim8.json": "3ee8a722f53675a526eb6d0a3e142eb2d5256428921d344a3058bec8ebbbc25c",
	"assets/pokemon/anim8/nacli/anim8.json": "2d8db9ab517e0797df93afbc2fe35a0819f0caec406824560ce8bad6ca11491d",
	"assets/pokemon/anim8/naclstack/anim8.json": "bdefb79deda1edca1c4d776541360bbc20847dfa46e37ae3bc93cb79da641d7d",
	"assets/pokemon/anim8/nidoking/anim8.json": "5e459ab2a7170bb836775804e2f9466bea754ca5060cba97d8ecddd134d5bc8a",
	"assets/pokemon/anim8/nidoranm/anim8.json": "31fa509429c246cbbd0ee4e7de64149fcc8693c51577312b22a93beda1745e54",
	"assets/pokemon/anim8/nidorino/anim8.json": "01014904aade88a1fe573fa2eec34dad3898afe20e6299d177712de7dc30d947",
	"assets/pokemon/anim8/noctowl/anim8.json": "95eed856665c271a73735caa2a9f62c1d95bfc910e5c8313c429b8780b66a2f2",
	"assets/pokemon/anim8/nuzleaf/anim8.json": "5e1cf3c40204dbabb6e98fa4a9abd53c5ef4fadd48d1041ab6b351cf0c706264",
	"assets/pokemon/anim8/omanyte/anim8.json": "a114fa872c93da93cc8785133211810ac80a415902481cac5e210120053827ef",
	"assets/pokemon/anim8/omastar/anim8.json": "04073ec0920e0021200d79bc45ec01b9ebbd612f7f485973ed4efff8b26287f9",
	"assets/pokemon/anim8/orbeetle/anim8.json": "8ee5619b60c1c23438088b65c574598c6b6fc30b8d07fde5fed6352db318b54a",
	"assets/pokemon/anim8/oshawott/anim8.json": "da85a9b6780860208365e1452a1fa8decb42855b081e36be402c817314961630",
	"assets/pokemon/anim8/palossand/anim8.json": "ba523a7ec8388fcde652753656ed6a2041564c5e68fe63337cd58cbb9cec2ccb",
	"assets/pokemon/anim8/patrat/anim8.json": "416fa1a477b53bc11a2188b8c119272d1528bd0fe0daa856a4e53b4cf3dc10e3",
	"assets/pokemon/anim8/pawmi/anim8.json": "21233639dec226225d2fbaf8f39711e64d6ee23cbf446e0f65ae99fa65aa8a8a",
	"assets/pokemon/anim8/pawmo/anim8.json": "622fe3e12d4c94eb04d454bd6a08f24bb59f4ea4c558261ff0904077a9316a8e",
	"assets/pokemon/anim8/pawmot/anim8.json": "622fe3e12d4c94eb04d454bd6a08f24bb59f4ea4c558261ff0904077a9316a8e",
	"assets/pokemon/anim8/pawniard/anim8.json": "2539b9130460c911360c6b977c8f5b0d7e838c026488dbfd3c23eee280971215",
	"assets/pokemon/anim8/persian/anim8.json": "97bf45172fb83bd60316a49564c8d8765a7a56678123e03e3fcd647d7c1ab328",
	"assets/pokemon/anim8/phanpy/anim8.json": "7b9f54d65ad5c2b9b49d896fece1ba21efaa126faf5d6cbed1b215179d898804",
	"assets/pokemon/anim8/pichu/anim8.json": "8b2b3090b841ac3d1bfadf802f999891c5a22e5391ccb64ad47058a490569b79",
	"assets/pokemon/anim8/pidgeot/anim8.json": "170315fbebf84797ba8c5bd33fb0e13f9eae79684a0480cac9f275d12ed056a5",
	"assets/pokemon/anim8/pidgeotto/anim8.json": "af80247f890d0f00ff119315e9ed4ace0b3e632776319e3bc457d1f3aa717474",
	"assets/pokemon/anim8/pidgey/anim8.json": "f4856b7991c65526b5da237f51f221cea5bcbc74110d94688d0552e909739ebf",
	"assets/pokemon/anim8/pikachu/anim8.json": "70a6462ff76347343a098ae92e42591b65bca1ef1eee80fe2c7a159be91b8eef",
	"assets/pokemon/anim8/piloswine/anim8.json": "08a27778e4f20e4218aea2500adef177e192f9585bb1cf8491daf69f62c76948",
	"assets/pokemon/anim8/piplup/anim8.json": "1eb7fe64df63b6fd34f85c8b5d96decd6f374c0ec4316838723b5da9b5b14c15",
	"assets/pokemon/anim8/poliwag/anim8.json": "f590506e205c211cf32e3702739587a98bc568179ffffb7756577714094f9388",
	"assets/pokemon/anim8/poliwhirl/anim8.json": "893b3dbea1477a364ca1718b8986b1713ab6820f55676ba256123ff96a063160",
	"assets/pokemon/anim8/polteageist/anim8.json": "7cfa75290c66564e17b0cf23d9bac902a10a226a6daadc6a336fdfe70859374b",
	"assets/pokemon/anim8/poochyena/anim8.json": "6cea4bd4c708aeafc3da12ad658c7aeb24a6c19952514eab81236f358231b9ad",
	"assets/pokemon/anim8/porygon/anim8.json": "dcef9a4a9db7f0abd59b64626a3c9d1d729cbd5ff67b4f65e211586a7489978c",
	"assets/pokemon/anim8/porygon_2/anim8.json": "48fde177fae154092e9334dadf6ac462b61eeb35fd772f60a22d23846cdd1cf2",
	"assets/pokemon/anim8/porygon_z/anim8.json": "3b70fe1ac658885bc9f2100773dd31e8d809d291db51afc36a01b9dcf7fe32c7",
	"assets/pokemon/anim8/primeape/anim8.json": "6046cda105ac319f596aed6d7568b64c4ddd3ef1f2822f1bd841d702ff277286",
	"assets/pokemon/anim8/prinplup/anim8.json": "88ce7b02b3e3bb36257654695fb4dc0ea62863624f7d9572a698e0071bcd76d0",
	"assets/pokemon/anim8/pupitar/anim8.json": "c3e2dc430f53e0f1930ed47e1356c29d0812a1e3bbff34b095b9888976650b1b",
	"assets/pokemon/anim8/purrloin/anim8.json": "e4b027bee42c2eeca67860b7bb573703b50aa14bf41d91fa5447b676cc0954cc",
	"assets/pokemon/anim8/quagsire/anim8.json": "84826ead477999955b80a8e1f97babbd9818a1233d077b939432e94cf124f6be",
	"assets/pokemon/anim8/quaquaval/anim8.json": "859e1267e36377892b33ab8be90f4a6b86520a0e1a8949b811d62072a5ef2c7e",
	"assets/pokemon/anim8/quaxly/anim8.json": "aea476756882c44b902d33d7e5185dab0cdf78d579644fcd5d5fb7506d0ceaff",
	"assets/pokemon/anim8/quaxwell/anim8.json": "87fe1647d552d8d7d204d39f2a8bc08b93346fcc00ac46006ff8ace47f72bbd2",
	"assets/pokemon/anim8/quilava/anim8.json": "aa09b92a413170629ba2cc1310ddc20f092916dfa6ef9142a2c4c7de9b695f2d",
	"assets/pokemon/anim8/quilladin/anim8.json": "e3d5837c7ac024faed0338c6ac90ce520cd5ebf4746f4e172922eeb969b5ad50",
	"assets/pokemon/anim8/raichu/anim8.json": "622fe3e12d4c94eb04d454bd6a08f24bb59f4ea4c558261ff0904077a9316a8e",
	"assets/pokemon/anim8/ralts/anim8.json": "a5a03b76b9c6b7e01e0e8da3bb8895cb3a745cdfa4435916c641b8bfa189cc19",
	"assets/pokemon/anim8/rampardos/anim8.json": "db87f201502c0bbf2d6820ee46bb9cc737f92a7526b510a82ec358bf3519ab90",
	"assets/pokemon/anim8/raticate/anim8.json": "96b965adc498ea52ef1999ed33f262e773b603147f2335d6bea66ce6aed11640",
	"assets/pokemon/anim8/rattata/anim8.json": "116d376f956e81d5e94732802d51dcb700a139c1f422993e6b599aa8cfdcec68",
	"assets/pokemon/anim8/reuniclus/anim8.json": "73842bbd81fa464ef325994d99f337f9ae236a28f7a5606c3b19f4c0c3da0454",
	"assets/pokemon/anim8/revavroom/anim8.json": "26b1adf8ac17334f58dc9541e249e8752be86ff92c334be0dba34ec7a1403f34",
	"assets/pokemon/anim8/rhydon/anim8.json": "aa0311f8705123d15e5dd69c5285fc695d97cb84c0f73cc6321569aaa574c8bf",
	"assets/pokemon/anim8/rhyhorn/anim8.json": "721fe5fa04a4d0b379f7aa94746e1c0e40c968756a7fbf207cae58c61f82639f",
	"assets/pokemon/anim8/rhyperior/anim8.json": "47ae99e473d64b8ce97ca14030f761ee9161d77feeb8490c276429834dbdffb4",
	"assets/pokemon/anim8/ribombee/anim8.json": "7bda229ba6b2a9c610b6a40cc9631306f7a837637ef249855458eb2e05a3e9a4",
	"assets/pokemon/anim8/rillaboom/anim8.json": "114353e374d19f28fbd05e087247afe0a92da8e90c3dc40934983af850f5bb48",
	"assets/pokemon/anim8/rockruff/anim8.json": "70eac06a15c78ccf35cd4d233f95fd4f919946c0f054cfb87cf0930849bc0f88",
	"assets/pokemon/anim8/roggenrola/anim8.json": "bd66d155faba1fb5d748d78cf3be2358020533438aae4ecac9830b92046bb017",
	"assets/pokemon/anim8/rookidee/anim8.json": "b746d21d77de17de59c43544eb9de2f0046bc23cca2beeeb8db9fa586af82afe",
	"assets/pokemon/anim8/roselia/anim8.json": "d1fff058ba67861d0499c422c4484ba037e67141960f9b2ce14d4205cb078996",
	"assets/pokemon/anim8/roserade/anim8.json": "f6ef92bdc69935227328ae8289b16e105ccc8f85d1fe2eb0c5c6ed37aebcc34c",
	"assets/pokemon/anim8/rufflet/anim8.json": "b3e990363f362b3520a8fa4c7a855b71058c839cda963d9d9ffd68be9cafbe98",
	"assets/pokemon/anim8/salamence/anim8.json": "f908eaa26785773456d11a534d7d28e380f0364a76caa402bfaef2d32473f64c",
	"assets/pokemon/anim8/sandshrew/anim8.json": "e1b092f194ad6e233ce5b94f1d790e32fad390e88d6bdeae01b34ae1b0c126fb",
	"assets/pokemon/anim8/sandslash/anim8.json": "1744b5b15a1f472a777da4d933da73640dee8f064dfc5bfc85a22d27f365da84",
	"assets/pokemon/anim8/sandygast/anim8.json": "71fcac805d093bb1aa07b8d5c2b63b2fffe301ab4b214619d7d6cb3f9879ba77",
	"assets/pokemon/anim8/sceptile/anim8.json": "7b9aa6705a2b16f55e58a16ae94144ff165e72194bdfdbab68cb0b72d560ad9e",
	"assets/pokemon/anim8/scolipede/anim8.json": "8cc904a62bfd75e2a34995cea07abc873de9a063c29b6249b1bd190e2e35ce72",
	"assets/pokemon/anim8/scyther/anim8.json": "c602fbc97b1983d4c85c9503850a084ab3e0fa638e84cb8f185f58b8517400c0",
	"assets/pokemon/anim8/seadra/anim8.json": "09f3e1df8f636d0e7965c357b4d507b003d51c505c40b241bbbc2d6e622ff143",
	"assets/pokemon/anim8/seaking/anim8.json": "7408c62440b76cd15b1fc5cbfa6350657e5c1ac423ce30c3fe646f167ba13014",
	"assets/pokemon/anim8/sealeo/anim8.json": "d7376c1ddb399dfce8b0c5769fef33eb72982bcb34f030b592d1986a0c71fb16",
	"assets/pokemon/anim8/seedot/anim8.json": "f78b505ff4dceb26538e99a8a7247a124424990f872f941c9f77d88280ac3eca",
	"assets/pokemon/anim8/serperior/anim8.json": "d08428f205e673e6e9e00176f8ea6929aca80e2bf38d1f873b8f5850283dd601",
	"assets/pokemon/anim8/servine/anim8.json": "091d24f72e9a425426c45dbe18bc3eb0b53cb7dca9728df3683b964a363d11a8",
	"assets/pokemon/anim8/seviper/anim8.json": "e8ed7ed9b7aecb6ec65c305fecca420b230844b54ed541cb171cbcb60bf76f74",
	"assets/pokemon/anim8/sewaddle/anim8.json": "00ea80408f5f7721a71272b0ccd50ce6226477b1abe6458c6fa49a19b05c3f82",
	"assets/pokemon/anim8/shelgon/anim8.json": "3849e6006c0f9b4ce5267f925ce2142ef4cf5fc29f59d9a3e823b8e5e5c2d591",
	"assets/pokemon/anim8/shellder/anim8.json": "2972c1008d21a523d4fca6dea563f69da1418ec747989b67459bad005e5a22b4",
	"assets/pokemon/anim8/shellos_west_sea/anim8.json": "22acfbad2709d0b3b43bec543cdc49d0fbded099cd67e4207314c065a7ee2eab",
	"assets/pokemon/anim8/shieldon/anim8.json": "efa09c1ca63786cf432afa463790011976901eeed8e15d21fede1d59f056ce96",
	"assets/pokemon/anim8/shiftry/anim8.json": "0b29bc435f30eca75af290d9b591f83256a4119bdf6fe4fdda3e46e57718d0f9",
	"assets/pokemon/anim8/shinx/anim8.json": "c0a9c9d3dd80832f9924013d08e0894b808345a3bcbbc6ef45e0560a87d663cd",
	"assets/pokemon/anim8/sinistea/anim8.json": "7c550e7524e3ff13c37b76b0d6b1d7772a34dee448a9e4cb9bcdb4d1460851d2",
	"assets/pokemon/anim8/sizzlipede/anim8.json": "be964d6d2df8ba03d106acdcd0cc1271cf362049faa3354631480e9011817c53",
	"assets/pokemon/anim8/skeledirge/anim8.json": "9997a9b7f2d3898e6e98f21e25ce4f774c543843cee46f8d5f45df1ed50c7df2",
	"assets/pokemon/anim8/slaking/anim8.json": "8799ebdaeeb0172b2de49faa9b29e6aa4acffcdaff89ca5e16da50c63e4b19a7",
	"assets/pokemon/anim8/slakoth/anim8.json": "df227b6f1321360b9b422047212989534037e16da77babaf13069c36cdce35e5",
	"assets/pokemon/anim8/slugma/anim8.json": "4425a1fd519aeeda6c761eaad9f88d6e2f4f3333377078a90f7396da7aeea2d5",
	"assets/pokemon/anim8/snivy/anim8.json": "955e566d5939ae45cd695e14a19d39446c1d017d74a7cc2bdb24184a9c23cf91",
	"assets/pokemon/anim8/snorlax/anim8.json": "4e18d32617d6e3ecf7609364b306de96eaedbabfeb30e46cda5f5535e8b2c174",
	"assets/pokemon/anim8/snorunt/anim8.json": "e9ce8a7fb6433149dbad691b4ab2bd13fd1762865fb72307847161bc3828b603",
	"assets/pokemon/anim8/snover/anim8.json": "a4383455db0715b7aecff501b634754db0ff9fc2c6b6c03455547000e2cdd92d",
	"assets/pokemon/anim8/sobble/anim8.json": "bb9a897530fcd6e4d5ea0d0b0d8045b8419173df1a3dcc6c73a0e954ad258cef",
	"assets/pokemon/anim8/solosis/anim8.json": "94738c6b23aed3f7b959ec7eb48c4cc97469ca3138113e40baddf0b0640005a9",
	"assets/pokemon/anim8/spearow/anim8.json": "65040a8495fca3721ff173eca99725d8948196063012dba802e7362faf581f6c",
	"assets/pokemon/anim8/spheal/anim8.json": "8f59d8e60aacaac7c78a981e4a2847e5edd0bf22879743d97fdb9235f482cf92",
	"assets/pokemon/anim8/spinarak/anim8.json": "6cea05e34eee100a3d2a8644e14b811265cc6a834572e9378073d55e8d5bbf79",
	"assets/pokemon/anim8/spoink/anim8.json": "779e45c0120d71f50f232493238cd41efa38bfd8369575788078ddfb675b9697",
	"assets/pokemon/anim8/sprigatito/anim8.json": "6abdb3d3a339898e7fef41c6dbaf0979b4bff3cfac669a9f95662341072b4e33",
	"assets/pokemon/anim8/squirtle/anim8.json": "2b45ad5ecd4c99692fae1dd73ac27b3c249d68ee372c790d58e5698f4f702255",
	"assets/pokemon/anim8/staraptor/anim8.json": "3dc7977888681cf8938505c9f48cb066b214ab74f8695692ac41d98e593b4ce0",
	"assets/pokemon/anim8/staravia/anim8.json": "3dc7977888681cf8938505c9f48cb066b214ab74f8695692ac41d98e593b4ce0",
	"assets/pokemon/anim8/starly/anim8.json": "ebc0b5d995fa3e59c13c3c94ad61f185b6a35e5c9ba886df00451896c37a9e8c",
	"assets/pokemon/anim8/steenee/anim8.json": "c5e841d811600d6e24dcda8ddd31ec060ffbaaf23857b60d479fcdd70bed6226",
	"assets/pokemon/anim8/stoutland/anim8.json": "d52ea5bca21dc37d42cad0986881cbe78bd1f64e99c4e5a6b9d4b7ce1a22fae9",
	"assets/pokemon/anim8/swadloon/anim8.json": "5c97a6dba388334e2b42e34593e50f536d33d0287608efd664f86b2f634011b6",
	"assets/pokemon/anim8/swampert/anim8.json": "fe3be2b7ec418cd315317dbd095f00ff04045b7657cab5c5395bf72b45f9eb0c",
	"assets/pokemon/anim8/swellow/anim8.json": "9f90d7009d9356b8d81c8ea51f965334956ecf5a0ea1b2012d98643b546c2739",
	"assets/pokemon/anim8/swinub/anim8.json": "8cfa9235e0c56124fcbbde1153c02655cf306b5e8492c868052ff926a291b94f",
	"assets/pokemon/anim8/sylveon/anim8.json": "97499daf63208ee96befb5c7597ef3ecc2e6f2bf5957cf02469b5967d0f6ae07",
	"assets/pokemon/anim8/taillow/anim8.json": "4b0b0c878e1ebcfa5e55b3c6812a1c9ac7344f364f21dd24d2d152b96efbdaf5",
	"assets/pokemon/anim8/talonflame/anim8.json": "9ec61c0a5d80c3663494d22d9acb0ce0d8b1019e3f28609c889e5ace6c017078",
	"assets/pokemon/anim8/tangela/anim8.json": "6a65ea31999471f0405b9ee59388c032ce257980d3720971e8a25bc9ef6c5885",
	"assets/pokemon/anim8/tangrowth/anim8.json": "121aac9b77961c62dcdc15c3b01494ac266f9172094de1a59cd9ecbe13ae933a",
	"assets/pokemon/anim8/teddiursa/anim8.json": "404f81322d21df8e56a7ac15587acfd23f24f8f4be096befdbf6fcde8f32e96a",
	"assets/pokemon/anim8/thwackey/anim8.json": "724f97492a41b795d5fbdbd18051a12a7ae76b9c7f2849370505551db99e8d18",
	"assets/pokemon/anim8/timburr/anim8.json": "4b82e4ac7767e9a6b4cd1bfc8edd6c2fab1654be5f1e67af3686f1479d079cba",
	"assets/pokemon/anim8/togekiss/anim8.json": "6be584cca578ecad53636f713a6d67028f9ba8804cdb35708d9fe26b108e3462",
	"assets/pokemon/anim8/togepi/anim8.json": "9a29ee4feb309d15bacb0fbb9d778512d90200963e3e3a39fc47911d8c9e6026",
	"assets/pokemon/anim8/togetic/anim8.json": "01709a150d3ab759c472cbf4cdeb819178e134f2ed020165b10c1419973d922e",
	"assets/pokemon/anim8/torchic/anim8.json": "178505031310982f0037fbcf728fea45f66e410cf3ca6e2ba558b4c9790b3b7d",
	"assets/pokemon/anim8/torracat/anim8.json": "0068165a36b296fdb5473a64a111b0a140c4838f8e7748eae0ec45d995d93a15",
	"assets/pokemon/anim8/toxel/anim8.json": "203f896842291a49d7d5eccc9cbf37803b61c0f105ab3b6045961c2f84e8e6ba",
	"assets/pokemon/anim8/toxtricity/anim8.json": "aeca42ba34bf4887ca5ed2a89948c9c44d82bbde8e6022fd9c59b44ae88234a4",
	"assets/pokemon/anim8/trapinch/anim8.json": "b10e02d4a9b5eb79bf30a2cc53fe4297225c30b02d0f5a588803ca1ae3030362",
	"assets/pokemon/anim8/treecko/anim8.json": "cd8f90325098a08e12c212afc99edbb253b10ca09d580a36aecec38dace024cb",
	"assets/pokemon/anim8/tsareena/anim8.json": "f682fc98088b2673ed08958c3aea2547d92d5237e7762f5ec0090baeff7e0396",
	"assets/pokemon/anim8/tyranitar/anim8.json": "4d3f70edf5465f53b16882894f9802a94289627fd38caa574e7bc12238938211",
	"assets/pokemon/anim8/tyrantrum/anim8.json": "e0ae804b6928482c9718f5c7c41e9a282823f347eeab96054f912576d91e1730",
	"assets/pokemon/anim8/tyrogue/anim8.json": "a1142edfcb9c0ac9aac3713cbb01f5f837a4bef55a8c29270f1a327fae58051f",
	"assets/pokemon/anim8/tyrunt/anim8.json": "f184241b582c03d1c6d43f2ab80b098a9e856d1530fa74f54118c79de2460a00",
	"assets/pokemon/anim8/umbreon/anim8.json": "c3ebe78723e9b6f8490644146e56abf7cdf028ccf31a9f3df1f73e43985cdf91",
	"assets/pokemon/anim8/unique_u1_directions8.json": "50d78bbf80f6b1a1d8db1ddbc59e06026596e0f9c4cde93dca200b2c711b85f9",
	"assets/pokemon/anim8/ursaluna/anim8.json": "48c0ebf91d4d7cf898adfa29dff70e90a89971e185770b3df4166aee6eee2b12",
	"assets/pokemon/anim8/ursaring/anim8.json": "2b1bf059032fc55780e2f6e6d005770dce97d9ab3bdeb7e0f121ed0645e349f7",
	"assets/pokemon/anim8/vanillish/anim8.json": "e4a421e3cd18c4d98b4cd3b484619217d6f899b9b2593f93aa6152de86b1050f",
	"assets/pokemon/anim8/vanillite/anim8.json": "6801d77ee856722daabd32d772858e3fd28b029a7f951a86bd70c9fa29d8be3f",
	"assets/pokemon/anim8/vanilluxe/anim8.json": "c9b8e7691bb6b518139d97325e92dea3adbf67b2924589b1894096f8d700e5bb",
	"assets/pokemon/anim8/vaporeon/anim8.json": "0512ae38758069622d6d52986e7717201a76ef8a2fb8fb23f992842bf4a1c90b",
	"assets/pokemon/anim8/varoom/anim8.json": "21dccdddf109e06cebd3fabf090c67e313d6a705a72c8e129b34578bf094f11a",
	"assets/pokemon/anim8/venipede/anim8.json": "6cd948d9ccd2bdfd1d3b6d7a395b6bbb8a2048e430063bd94f79517a12977631",
	"assets/pokemon/anim8/venusaur/anim8.json": "6b2ed74378cdb6c69c5c05ff065e5587bf3296c6be3b393dfbeb17c45506402f",
	"assets/pokemon/anim8/vibrava/anim8.json": "3a77710af2dc58eb0722a896f6da00df53fef76c13b6beda41cc62fdd0e487af",
	"assets/pokemon/anim8/vigoroth/anim8.json": "101d5a53d646495cd7aff979587e42926f954464fa8b4385308818ce2f74a7a9",
	"assets/pokemon/anim8/volcarona/anim8.json": "292ae2ea138ebf71a478959edf44bfbc0acf7897a112e568b0111a4996a2d1c9",
	"assets/pokemon/anim8/walrein/anim8.json": "22bcdbe2298092219ee4527bb0104013f8de2334f298e8b81fadfbdeb3dfe5c2",
	"assets/pokemon/anim8/wartortle/anim8.json": "aa5073a9e8420697eb4b903a72a161c8e06f0f6d8acc764edd8c7ab3e0e025b2",
	"assets/pokemon/anim8/watchog/anim8.json": "13a6c83bc8c0198302a94f921471839ca7d7e48d6439b92dc718e7223e7efe8e",
	"assets/pokemon/anim8/weedle/anim8.json": "c0e32454c92748fa1b69c85b96695f377178f081e324bfc833753ac6311fc85d",
	"assets/pokemon/anim8/whirlipede/anim8.json": "27709b7fe7bd493726db7597535233fd2d3cdc2814849f0d20dfd3f74762d5ce",
	"assets/pokemon/anim8/whismur/anim8.json": "901d6fac5f191a9ebf2fd7e4cced25b98548334506520e71e56d31687c322cc4",
	"assets/pokemon/anim8/wigglytuff/anim8.json": "b1a0fafe09d7015bb4cd3497b4a4f5db4a157b5fb97d424af5d26655068ed5e8",
	"assets/pokemon/anim8/wooper/anim8.json": "c39e3865f745f88089acfcba19b324445bafe26c208c70f28d5a89a998e953ed",
	"assets/pokemon/anim8/yanma/anim8.json": "0c714a9612d5f1f04d8679ecaec630d6f707a923512ae39077671fa1044359b1",
	"assets/pokemon/anim8/yanmega/anim8.json": "61be1c6e4f612618bb9d37c8ae7593cf0c43f39f6d18c9fc49a7ab66144f1556",
	"assets/pokemon/anim8/zangoose/anim8.json": "f78ff3118648ff037a26e3ceac635eb33feae26b44bad8e8ce1e0d318bb5867e",
	"assets/pokemon/anim8/zigzagoon/anim8.json": "a57ae9fada4489aef6c87faf9cbfae43b491ac5e1b554dd50019c028555549b2",
	"assets/pokemon/anim8/zubat/anim8.json": "6f6ead3d5c7e222ecf98bc23e7e1878b81b62854dabf8fcdb02e7692c33a295e",
	"assets/pokemon/anim8/zweilous/anim8.json": "2482cbb7bca4306042841d4447cc9579e8556cb220158a6103a30e37383534fd",
	"assets/pokemon/annihilape.png": "954df97e00045ba8fd3c7006bba80db4bd3e36aade64a7f9fc89cc734cdc6959",
	"assets/pokemon/annihilape_shadow.png": "95d4ffb3299adbfc5167a00dab2c5c1c2b6fd6d4c81e9725af4cc20d99b4dd91",
	"assets/pokemon/anorith.png": "3b65653a165464e9f7287ac49b0a31c9d3d0a01a95f95f585ed571da5187c4de",
	"assets/pokemon/anorith_shadow.png": "36dba2ed43ca06b0cd2b99a6d0ae289c3ffebcb1e0c1552ee0eb2aa1e982e9b5",
	"assets/pokemon/arbok.png": "32e5ba4f57c38061d5d3315be54b0320da378eafc350381b37bba782c9c41f68",
	"assets/pokemon/arbok_shadow.png": "720a19caac73e08ab35f1b25dc3e89474643c15feea7260e3d9c7637310256f9",
	"assets/pokemon/arcanine.png": "b93b485e4d8980fdfb942944d2393def60759e40f5fdcfdb585a7c028781d25f",
	"assets/pokemon/arcanine_shadow.png": "5bc9a0f6b68abcf0d005408d493b08dce5590469a60ca52a19e0da54af9c9b8e",
	"assets/pokemon/arctibax.png": "216160bf67b6f14913a73d073c7256df72d7651c2b3d9f6ce2ce7a92c774a54a",
	"assets/pokemon/arctibax_shadow.png": "f6452f77df72a1e7a24a3cee07ad0d83bf8481bf7aa752bc05f6a26beb665c53",
	"assets/pokemon/armaldo.png": "a11dd6c8cc04b6d0c5b9b48271a20ba129c9d94515f3f3c1fa38466416e7cec6",
	"assets/pokemon/armaldo_shadow.png": "83d9dc531f6de1e12d9fc01fdc954aaf52fd8ac601b3d6c9a6302c8e835bd115",
	"assets/pokemon/bagon.png": "586ba341a1b2ea3977cc5045293596ba073945054518367a7a76d175d94ae211",
	"assets/pokemon/bagon_shadow.png": "70a1bd3bc91b677fcbdc68e38cd2a51521c55381a5469eca0749cd1f1a467be3",
	"assets/pokemon/bastiodon.png": "63ff4693e93fbd4f17a64898f60f8473eb77f39b9d462858678cd12b480a9ae2",
	"assets/pokemon/bastiodon_shadow.png": "0d8b96e01fcac83d920e110726d63342081a706d8f89146e723088df852be22c",
	"assets/pokemon/baxcalibur.png": "1c1b5784c653bf9357d417fb4862bfb2e7d38c1479cd0a4ea511d124a745a147",
	"assets/pokemon/baxcalibur_shadow.png": "32524b262363219a0d498ddd6272b7b40315eac57ff026c0d7f94b8be7d74b4f",
	"assets/pokemon/bibarel.png": "592616c4ff521f99f4a3f8731ab28cddfea0227626d59bf36ae3b20ab6c64e44",
	"assets/pokemon/bibarel_shadow.png": "d9a75d87e35dc0284ef2898f5f0af340efb9c994679570382f8c2224f41ddd79",
	"assets/pokemon/bidoof.png": "1ee37b0b5efa50fbd78a3a9693a638f3b80a3ac73beab1cf36420dccf616d717",
	"assets/pokemon/bidoof_shadow.png": "437c38ac439025ad19a4f00e2cdb2abd25e203fbcd62f2147d2d458bbcc45522",
	"assets/pokemon/bisharp.png": "cffd79d10147e10ca0a271aa107fd36fc9c0d59447de225018e74697ceb23c1d",
	"assets/pokemon/bisharp_shadow.png": "f66f47954b6b57ebb67c37ec93eef4af19c4a87029fa64dc090ad0f2498a0d81",
	"assets/pokemon/blaziken.png": "f43d27823f4931302a2a392c97aa0ce810ef8355ef7d05b36361aebf26071723",
	"assets/pokemon/blaziken_shadow.png": "fc9bca68ca69267dc546d86e4acaa846c309bdfed7c8f2a64e38244a45ecd6f3",
	"assets/pokemon/blipbug.png": "79451283d4c82beecc60b30027574b5176bad6535c8a4136c7b295cb8507da43",
	"assets/pokemon/blipbug_shadow.png": "70a1bd3bc91b677fcbdc68e38cd2a51521c55381a5469eca0749cd1f1a467be3",
	"assets/pokemon/blissey.png": "f096d1ed3278c432549ccafcdc7be3ac4e0c9c19e7072689bd25f1264b792768",
	"assets/pokemon/blissey_shadow.png": "409073dac000e737d5308b0f914efa61be7244a261f1bd3248e3a71cc6938f71",
	"assets/pokemon/boldore.png": "adb3a5033ba3f5c57d4cec41e9053fe5101303c8299424f6201e4de8a925a199",
	"assets/pokemon/boldore_shadow.png": "409073dac000e737d5308b0f914efa61be7244a261f1bd3248e3a71cc6938f71",
	"assets/pokemon/braviary.png": "8a1864c4441e1074e13bb176c0b14c1b79053ec79a219f5fe4b3cae0a94736e1",
	"assets/pokemon/braviary_shadow.png": "f6452f77df72a1e7a24a3cee07ad0d83bf8481bf7aa752bc05f6a26beb665c53",
	"assets/pokemon/bronzong.png": "dfd380eead23d3d0636560c133ed7abddd65481d6e2c8708492197d80e91a5b2",
	"assets/pokemon/bronzong_shadow.png": "28d7c9ea52665b44b008b570d9318ffbb9ba93acdd91545e031c334d22c02eef",
	"assets/pokemon/bronzor.png": "f1d3683a40badb41dd0befd3aad18dd29eecc7e501958979ffacdf9a25aa998d",
	"assets/pokemon/bronzor_shadow.png": "2ae89b10ca765ce1a86a17fadcf1303f1968d204bba22e03c85f7027c4498adc",
	"assets/pokemon/centiskorch.png": "ecd64bb45e6dce1881af6c2cd01a867b53a729a7e98e7ee75e671fb797c59697",
	"assets/pokemon/centiskorch_shadow.png": "5ebd0cd11725439f6bfb71da112e34f149de7fe3a0b0f9fd53aa1c315c1faeb1",
	"assets/pokemon/cetitan.png": "5aeba3ab5d2a0e6764e07d5a3aff5582c1621550ad2df5f227291e2b098f5e95",
	"assets/pokemon/cetitan_shadow.png": "18b5810a50238e2d0572c2de2d88bf1ef0b477857c028ce75402ee3bd1cbf8c0",
	"assets/pokemon/cetoddle.png": "966e50fbcf9321ad565b0fb92673174f8382c305b32dd8b956325a154198eb2f",
	"assets/pokemon/cetoddle_shadow.png": "1d4925053e6b0d179d57dce8d5b1c33831f2bd448f7b6521347c8a8ec972b7d4",
	"assets/pokemon/chansey.png": "fd3084cb5dc330102c5705400bf406e67afbbe4081446036a5a4939dd5e78ab0",
	"assets/pokemon/chansey_shadow.png": "04405e1d7095c5ce498319c9da74d3c5b49fb978610cd433cf11eca2fc252fea",
	"assets/pokemon/chesnaught.png": "a9049a301d3e2d44000a6f76bef595ffb248af755ef1094b96bb8d0b7c6bcd91",
	"assets/pokemon/chesnaught_shadow.png": "b8df55c987b43cfc72d7a47721e2fbad2a14684c048098a91e081325d237e538",
	"assets/pokemon/chespin.png": "b84406bfe2abc739527c89ef34d65b4051f32e85bb3c31fac7461b50fbf59b16",
	"assets/pokemon/chespin_shadow.png": "70a1bd3bc91b677fcbdc68e38cd2a51521c55381a5469eca0749cd1f1a467be3",
	"assets/pokemon/cloyster.png": "7773c742b1e58007c6bf1c8cc3fd461339e7767b593e27a9563ad693d5e58349",
	"assets/pokemon/cloyster_shadow.png": "d9a75d87e35dc0284ef2898f5f0af340efb9c994679570382f8c2224f41ddd79",
	"assets/pokemon/combusken.png": "2e217724c2dcc07fbd0eb9471bf310075f012ebb4abcb50634048af9f0e81c47",
	"assets/pokemon/combusken_shadow.png": "2ae89b10ca765ce1a86a17fadcf1303f1968d204bba22e03c85f7027c4498adc",
	"assets/pokemon/corviknight.png": "23f924025207cb0a8894cce828277bf917e2e07b933afadd042e49c3312bc90b",
	"assets/pokemon/corviknight_shadow.png": "f6452f77df72a1e7a24a3cee07ad0d83bf8481bf7aa752bc05f6a26beb665c53",
	"assets/pokemon/corvisquire.png": "827e8fa4da4c8da3eedc67025c2f3cb589cf5d470d3649badc482a72b4afb80b",
	"assets/pokemon/corvisquire_shadow.png": "c74aa200b86c0cb11be0d247f0576fba44c661c3193f6ca17dc629b96aa32b5e",
	"assets/pokemon/crabominable.png": "1996a423e14b57a79815e0e4bdf0b42e35fc5b91fac1debea40c4d49ef64cd84",
	"assets/pokemon/crabominable_shadow.png": "f36da05e59eb12aa8d57241aee1f86de785c325d8afbadb77324249977b96e6c",
	"assets/pokemon/crabrawler.png": "5ae956154f3b290963952e36a3d46beaabdad81be9b52ed437716141b3e69af8",
	"assets/pokemon/crabrawler_shadow.png": "36dba2ed43ca06b0cd2b99a6d0ae289c3ffebcb1e0c1552ee0eb2aa1e982e9b5",
	"assets/pokemon/cranidos.png": "0529491e1eef0a1d515ce8bf6ee9862625dbf8eb8751d45d4b58fcf8a177c653",
	"assets/pokemon/cranidos_shadow.png": "fc9bca68ca69267dc546d86e4acaa846c309bdfed7c8f2a64e38244a45ecd6f3",
	"assets/pokemon/cutiefly.png": "ed15bd8290b46e47c3572b6b446fbd173d3e1a40d58fcab970476d84e8c7f43a",
	"assets/pokemon/cutiefly_shadow.png": "3fa6cf6f86dd4785082fcc1d78777d9dbc39efafca57b9f65fc90dde04aa3698",
	"assets/pokemon/cyndaquil.png": "a7c8f5415e5c5685871c7642ee4423a9929ee35c09f24f4838580519aacab192",
	"assets/pokemon/cyndaquil_shadow.png": "5d90a9f35d9302c892f89d41eb368abca75d84d0fcd658ad9c0855cf9d47b973",
	"assets/pokemon/deino.png": "c308cf619c7f34c41df2f3756e9c861dfb705de60558fc12b40e2cbb3d4d414c",
	"assets/pokemon/deino_shadow.png": "437c38ac439025ad19a4f00e2cdb2abd25e203fbcd62f2147d2d458bbcc45522",
	"assets/pokemon/dewott.png": "69d506cf8a2b8a409e45306abed3c001526c9b9bbdb281d074dc6304333bc3cf",
	"assets/pokemon/dewott_shadow.png": "2ae89b10ca765ce1a86a17fadcf1303f1968d204bba22e03c85f7027c4498adc",
	"assets/pokemon/dodrio.png": "96775eed438a5450f641ebe6ab4ab9e2b3d57949ef8690a677e58264b993276d",
	"assets/pokemon/dodrio_shadow.png": "28d7c9ea52665b44b008b570d9318ffbb9ba93acdd91545e031c334d22c02eef",
	"assets/pokemon/doduo.png": "9ad9af95690829214925cdd59ef56dc83f287ae95e10ddc563b0b1d57359d350",
	"assets/pokemon/doduo_shadow.png": "36dba2ed43ca06b0cd2b99a6d0ae289c3ffebcb1e0c1552ee0eb2aa1e982e9b5",
	"assets/pokemon/dottler.png": "ade73c44f0f888fc6a6052a44288295eaec5df3b6bf5fff03c149180015107b9",
	"assets/pokemon/dottler_shadow.png": "d487f1926dd86096195dd72dc8d656a5e26863665ee7921032d846f7feefb117",
	"assets/pokemon/doublade.png": "81e65eda8c31ee42f12bbd29a7833975183f94447fe0e61223af76ba62e44cc1",
	"assets/pokemon/doublade_shadow.png": "28d7c9ea52665b44b008b570d9318ffbb9ba93acdd91545e031c334d22c02eef",
	"assets/pokemon/drifblim.png": "96d48e986974cfba192dd4ad2ff2d65a89f7cf0307c450323a18856188b854e2",
	"assets/pokemon/drifblim_shadow.png": "fc9bca68ca69267dc546d86e4acaa846c309bdfed7c8f2a64e38244a45ecd6f3",
	"assets/pokemon/drifloon.png": "a7207c8865aeffa4e10df9716525e2bd0d773487a286afc427a09bc5e7489907",
	"assets/pokemon/drifloon_shadow.png": "a34f2a0d6be98e97166f502242537488fd2bfaa09fbfcd2c32618e30b8e073a3",
	"assets/pokemon/drizzile.png": "f79a8e11592ca330a3ba15e790c1a511ec0fcfdb5718e1b3f058ca78a4576105",
	"assets/pokemon/drizzile_shadow.png": "c74aa200b86c0cb11be0d247f0576fba44c661c3193f6ca17dc629b96aa32b5e",
	"assets/pokemon/drowzee.png": "d61568ea68f32ca3a08c6868c73fdf0a12de785bd730bc6eefc0a3a25784f7b3",
	"assets/pokemon/drowzee_shadow.png": "c74aa200b86c0cb11be0d247f0576fba44c661c3193f6ca17dc629b96aa32b5e",
	"assets/pokemon/ekans.png": "9f15ebba703db111b114e56d61702a4e45f5ce1f059e7619e7f76951db9c0039",
	"assets/pokemon/ekans_shadow.png": "f6452f77df72a1e7a24a3cee07ad0d83bf8481bf7aa752bc05f6a26beb665c53",
	"assets/pokemon/eldegoss.png": "a943cb72328bacfcdc4bd4aafdee2673cefef2928591e356b1f51e14e7eaa33b",
	"assets/pokemon/eldegoss_shadow.png": "5c31e13cbf9710fb982b79ef144ca3da6eb1c621bc1cded214d390fcb0455b33",
	"assets/pokemon/empoleon.png": "f5958317a72aecacd7f676a25000f25e2636079525118e6a72b99f8f540ec922",
	"assets/pokemon/empoleon_shadow.png": "720a19caac73e08ab35f1b25dc3e89474643c15feea7260e3d9c7637310256f9",
	"assets/pokemon/fletchinder.png": "6e228770aa6f86a5ad0af939ffd73001ef7edb9b12ac022f13d0ebfed60471ae",
	"assets/pokemon/fletchinder_shadow.png": "c74aa200b86c0cb11be0d247f0576fba44c661c3193f6ca17dc629b96aa32b5e",
	"assets/pokemon/fletchling.png": "6e395c4046c02acb1731ea741107553c8edd4e4c68a495d1fc7f1319001e2890",
	"assets/pokemon/fletchling_shadow.png": "437c38ac439025ad19a4f00e2cdb2abd25e203fbcd62f2147d2d458bbcc45522",
	"assets/pokemon/frigibax.png": "4c0348d712cf23f2fa1191c67b9190620a117282aa09a74a33d819abd4ac2c2a",
	"assets/pokemon/frigibax_shadow.png": "70a1bd3bc91b677fcbdc68e38cd2a51521c55381a5469eca0749cd1f1a467be3",
	"assets/pokemon/froslass.png": "7e3c2d70926a582dddec0e7ae6c535f1f4dc36c39b6021ddc79721ef86d50f03",
	"assets/pokemon/froslass_shadow.png": "c99979ff3caf9cce415a5c56dec6f14d43a6c4b99ce48a812f0f202012e7bd60",
	"assets/pokemon/galvantula.png": "686a321f95920fef9a36445b780f4478297c217edeb648ada9524275ef44c006",
	"assets/pokemon/galvantula_shadow.png": "36dba2ed43ca06b0cd2b99a6d0ae289c3ffebcb1e0c1552ee0eb2aa1e982e9b5",
	"assets/pokemon/garganacl.png": "3f541c13843ee26a9c859bec1828adde36be2a5fe530c6ed6e802189bedb88ab",
	"assets/pokemon/garganacl_shadow.png": "1a0198300f4166c6fee42c0930017b3087a49e031dfbcb54d6331762364b1e7b",
	"assets/pokemon/gastrodon_west_sea.png": "50f5e65ff1d94a5069cf3f41ddef6fd24d5a08d4a59b363b56f5391af390afdc",
	"assets/pokemon/gastrodon_west_sea_shadow.png": "c74aa200b86c0cb11be0d247f0576fba44c661c3193f6ca17dc629b96aa32b5e",
	"assets/pokemon/gigalith.png": "1936ac8f83f3eb2e8912626df89ff14ebda4ae592aae25d0c3b559d8309cbc59",
	"assets/pokemon/gigalith_shadow.png": "5bc9a0f6b68abcf0d005408d493b08dce5590469a60ca52a19e0da54af9c9b8e",
	"assets/pokemon/glalie.png": "e870e3ed1ae688878ad99ba57eeb039013523d063ac5d4f09d86f1e6f427a294",
	"assets/pokemon/glalie_shadow.png": "1a0198300f4166c6fee42c0930017b3087a49e031dfbcb54d6331762364b1e7b",
	"assets/pokemon/goldeen.png": "98a5c4e11e43ec09d7072eb4f23f011cf75df660aa11eb793d2f6e65c551337b",
	"assets/pokemon/goldeen_shadow.png": "c74aa200b86c0cb11be0d247f0576fba44c661c3193f6ca17dc629b96aa32b5e",
	"assets/pokemon/gossifleur.png": "8098a96b8096f0ccb8977d8636564d5e538c9d35c0908163b9592f01bb4ae2e7",
	"assets/pokemon/gossifleur_shadow.png": "c74aa200b86c0cb11be0d247f0576fba44c661c3193f6ca17dc629b96aa32b5e",
	"assets/pokemon/grimmsnarl.png": "76fb784f75c8f291fdda85a54a40fa534c8a71cbad2d986a8f777736d503cf47",
	"assets/pokemon/grimmsnarl_shadow.png": "34f450e6a007a1f1a24c2ab935a369e586d696c26457edcf7fe124a8132c2c49",
	"assets/pokemon/growlithe.png": "c0e1be6a7d227cd9ecc5b810d3c01018870c4a6a7eb1cef4392029a1b880300d",
	"assets/pokemon/growlithe_shadow.png": "28d7c9ea52665b44b008b570d9318ffbb9ba93acdd91545e031c334d22c02eef",
	"assets/pokemon/grumpig.png": "1d1fdcff29e32d8d4ce9d682e06e6298e817479219a47aaa2ba30171cc70c16a",
	"assets/pokemon/grumpig_shadow.png": "f6452f77df72a1e7a24a3cee07ad0d83bf8481bf7aa752bc05f6a26beb665c53",
	"assets/pokemon/hakamo_o.png": "cd13ea3d784274217ccfbd5b7c246c2ba8f41d292cbf9b2ebe4bc484a236b85a",
	"assets/pokemon/hakamo_o_shadow.png": "fc9bca68ca69267dc546d86e4acaa846c309bdfed7c8f2a64e38244a45ecd6f3",
	"assets/pokemon/happiny.png": "f2af4e23b9894525dd30b97aca24ae3a553fd9beedab48f292a2eb50ccea2355",
	"assets/pokemon/happiny_shadow.png": "c74aa200b86c0cb11be0d247f0576fba44c661c3193f6ca17dc629b96aa32b5e",
	"assets/pokemon/hariyama.png": "0357e960d3cb4d9b4b2bab6c89eaee24f17d3b0d549ec435f9778b153a08bda3",
	"assets/pokemon/hariyama_shadow.png": "b8df55c987b43cfc72d7a47721e2fbad2a14684c048098a91e081325d237e538",
	"assets/pokemon/hatenna.png": "b559930df00bd70dd99cc1bb16082ac3242736923049434807080d9953ce47cc",
	"assets/pokemon/hatenna_shadow.png": "f6452f77df72a1e7a24a3cee07ad0d83bf8481bf7aa752bc05f6a26beb665c53",
	"assets/pokemon/hatterene.png": "f275b17ca67f215d500c0ae6dddc1a9296b5a94c99471e4b80aaa7505782e26b",
	"assets/pokemon/hatterene_shadow.png": "f7b1f2c405124f8029ee11436d87869a3507731b8c64dbcf75c71342deaeceba",
	"assets/pokemon/hattrem.png": "aade105f940c4740e1d1f267b8be526593e127ebad2be75a18dcbf2391c860e6",
	"assets/pokemon/hattrem_shadow.png": "fc9bca68ca69267dc546d86e4acaa846c309bdfed7c8f2a64e38244a45ecd6f3",
	"assets/pokemon/heliolisk.png": "63c42755ace8153e8be69d5f92d1515806f00a88d61f334fe9a47fa5c9cb6127",
	"assets/pokemon/heliolisk_shadow.png": "28d7c9ea52665b44b008b570d9318ffbb9ba93acdd91545e031c334d22c02eef",
	"assets/pokemon/helioptile.png": "bece037e50768997e0c60235a7cadd8112ebd2e8cf0f171d7c7e43d48c889508",
	"assets/pokemon/helioptile_shadow.png": "5d90a9f35d9302c892f89d41eb368abca75d84d0fcd658ad9c0855cf9d47b973",
	"assets/pokemon/herdier.png": "0958cb6f35ce97d13f1c07bec42e4f20b552df36a0a50b75854be0d266b11a0e",
	"assets/pokemon/herdier_shadow.png": "83d9dc531f6de1e12d9fc01fdc954aaf52fd8ac601b3d6c9a6302c8e835bd115",
	"assets/pokemon/honedge.png": "29f4420aca320f4f1f4c881d8dfc73c132bb9e6cfeb14acabd2419f1a430e457",
	"assets/pokemon/honedge_shadow.png": "a4cd7cce2afc374dc23286eca5d2771b6c33e0aea3b6649a12da503d85b0f680",
	"assets/pokemon/hoothoot.png": "9baca1f80df97000b94842518064c85f64237d0bf6bd5eab1632cee68ea9985c",
	"assets/pokemon/hoothoot_shadow.png": "5d90a9f35d9302c892f89d41eb368abca75d84d0fcd658ad9c0855cf9d47b973",
	"assets/pokemon/hydreigon.png": "7ac3ee10a6c86dff2734cc17edf0bc4dfb83776524baad123ca3fc61a124f137",
	"assets/pokemon/hydreigon_shadow.png": "95d4ffb3299adbfc5167a00dab2c5c1c2b6fd6d4c81e9725af4cc20d99b4dd91",
	"assets/pokemon/hypno.png": "fc71330993f0114a7bc24e94d07fa8d4bfa60d02a7442548f51367b372911797",
	"assets/pokemon/hypno_shadow.png": "28d7c9ea52665b44b008b570d9318ffbb9ba93acdd91545e031c334d22c02eef",
	"assets/pokemon/impidimp.png": "5c57ece93a82921373a58f6a99db87f5cc6f98166d52cfa555c06890d4cca0a6",
	"assets/pokemon/impidimp_shadow.png": "70a1bd3bc91b677fcbdc68e38cd2a51521c55381a5469eca0749cd1f1a467be3",
	"assets/pokemon/inteleon.png": "415ca8b8ab4305ce2f0d1413f3923994c50f347bf045b93f769b253f445f76e0",
	"assets/pokemon/inteleon_shadow.png": "4465e1c0e4d50b233d26533cc6dae24bf2aef54be994796bf503b2bae5bc723e",
	"assets/pokemon/jangmo_o.png": "91520f3df0b99c0631b377257fb95c9b441fb92c08d744bee3f41a914b38b61f",
	"assets/pokemon/jangmo_o_shadow.png": "c74aa200b86c0cb11be0d247f0576fba44c661c3193f6ca17dc629b96aa32b5e",
	"assets/pokemon/joltik.png": "962d13ba29adf079494d1b11d90fe36d220312e0f444bd18d4fd704ce7ea41e0",
	"assets/pokemon/joltik_shadow.png": "e205345f85062be3ec5bdcc5ef52f020a13322ca42d2d9af5bfd64eada386653",
	"assets/pokemon/kabuto.png": "ce81b972b1485ea93e0b6bae64d08cb8d8495b705bf8a015f49a6242ee462fe1",
	"assets/pokemon/kabuto_shadow.png": "d487f1926dd86096195dd72dc8d656a5e26863665ee7921032d846f7feefb117",
	"assets/pokemon/kabutops.png": "b712082d5b424a2eea8aa41534796c6e0eeb7cf4591f7d57d51add3b8af8c8e1",
	"assets/pokemon/kabutops_shadow.png": "28d7c9ea52665b44b008b570d9318ffbb9ba93acdd91545e031c334d22c02eef",
	"assets/pokemon/kingambit.png": "64ab02edde489d26e0541c5e2ebed9dac768ad3334fb0fbea285f3db421bfe13",
	"assets/pokemon/kingambit_shadow.png": "4465e1c0e4d50b233d26533cc6dae24bf2aef54be994796bf503b2bae5bc723e",
	"assets/pokemon/kingler.png": "55f273538ea391660c00d97264e1875a5a771504f1ddb354c0858f64e38eec16",
	"assets/pokemon/kingler_shadow.png": "f6452f77df72a1e7a24a3cee07ad0d83bf8481bf7aa752bc05f6a26beb665c53",
	"assets/pokemon/kirlia.png": "fb4c7839f38df24885b70a7edef1a3b5f37f705db8e2f9b70534e5977a45ff47",
	"assets/pokemon/kirlia_shadow.png": "70a1bd3bc91b677fcbdc68e38cd2a51521c55381a5469eca0749cd1f1a467be3",
	"assets/pokemon/klang.png": "c81f10a2f6efaaa6895764b232409a3d35dc75a785cf83834d08028e345badf3",
	"assets/pokemon/klang_shadow.png": "28d7c9ea52665b44b008b570d9318ffbb9ba93acdd91545e031c334d22c02eef",
	"assets/pokemon/klink.png": "2d1f2f8a95ef30623df0ba0ff67abf353feef43c03b08bfe68b338ab21a681b7",
	"assets/pokemon/klink_shadow.png": "c74aa200b86c0cb11be0d247f0576fba44c661c3193f6ca17dc629b96aa32b5e",
	"assets/pokemon/klinklang.png": "0b8fa9d51e4b09d1791b24b4cd27b3aa455c66767b115f4a427d263ce83ae3b2",
	"assets/pokemon/klinklang_shadow.png": "f36da05e59eb12aa8d57241aee1f86de785c325d8afbadb77324249977b96e6c",
	"assets/pokemon/kommo_o.png": "6309882918de511ecea16128fee9bd2fdc17a9fd0395458fef45d70a0308b808",
	"assets/pokemon/kommo_o_shadow.png": "34f450e6a007a1f1a24c2ab935a369e586d696c26457edcf7fe124a8132c2c49",
	"assets/pokemon/krabby.png": "7566a7c63de8db35632f07579f4e5d77c3d85d925d0eddc56a345df5804c5346",
	"assets/pokemon/krabby_shadow.png": "70a1bd3bc91b677fcbdc68e38cd2a51521c55381a5469eca0749cd1f1a467be3",
	"assets/pokemon/kricketot.png": "105a6e25453e290aba838804cb094f48a0aef1fb2173505af76f50064b01f4f0",
	"assets/pokemon/kricketot_shadow.png": "70a1bd3bc91b677fcbdc68e38cd2a51521c55381a5469eca0749cd1f1a467be3",
	"assets/pokemon/kricketune.png": "51f09c77a85acab14f6d5f3105a18fb0b3b1765304d478c7243f503cf5486d57",
	"assets/pokemon/kricketune_shadow.png": "fc9bca68ca69267dc546d86e4acaa846c309bdfed7c8f2a64e38244a45ecd6f3",
	"assets/pokemon/larvesta.png": "5c88e2cc416d6dc3a721a40e200172f15d05a8fab6dfbf7d761bed9c27d650e4",
	"assets/pokemon/larvesta_shadow.png": "70a1bd3bc91b677fcbdc68e38cd2a51521c55381a5469eca0749cd1f1a467be3",
	"assets/pokemon/lickilicky.png": "0ad62d9db2da8217d9a76487efedfdda9bb27dfffb89c0029d89dd30506ace04",
	"assets/pokemon/lickilicky_shadow.png": "b8df55c987b43cfc72d7a47721e2fbad2a14684c048098a91e081325d237e538",
	"assets/pokemon/lickitung.png": "ccaf0290976dfc6f176eb2d4f8bbf5d0b90a2c20b1b1bcd1e04596bb3de7d9cf",
	"assets/pokemon/lickitung_shadow.png": "f36da05e59eb12aa8d57241aee1f86de785c325d8afbadb77324249977b96e6c",
	"assets/pokemon/liepard.png": "c5d004f389c362c0ccd4982ee3024513246a630902e75bbd35c7bb9a0d322fe5",
	"assets/pokemon/liepard_shadow.png": "83d9dc531f6de1e12d9fc01fdc954aaf52fd8ac601b3d6c9a6302c8e835bd115",
	"assets/pokemon/lillipup.png": "06e44f435fed82ed3a1fa4ee725abdf3aa8a0d8141c73ecd521fcecd5ff31db0",
	"assets/pokemon/lillipup_shadow.png": "70a1bd3bc91b677fcbdc68e38cd2a51521c55381a5469eca0749cd1f1a467be3",
	"assets/pokemon/linoone.png": "ce89669e62563b6d677176dcfac8cef09bb1cfe8d8c5bf447806f567fcf8a25a",
	"assets/pokemon/linoone_shadow.png": "1d4925053e6b0d179d57dce8d5b1c33831f2bd448f7b6521347c8a8ec972b7d4",
	"assets/pokemon/lombre.png": "71a346aa54984124fd9c1ccf504fd3e4649af459da972247c58e717b61d6ee09",
	"assets/pokemon/lombre_shadow.png": "f6452f77df72a1e7a24a3cee07ad0d83bf8481bf7aa752bc05f6a26beb665c53",
	"assets/pokemon/lotad.png": "0c9f0b644550b38c923d78060c183769dea4848a07a95bf8b310a3153602edef",
	"assets/pokemon/lotad_shadow.png": "d487f1926dd86096195dd72dc8d656a5e26863665ee7921032d846f7feefb117",
	"assets/pokemon/ludicolo.png": "871decba816d105afdf9d075a30383121054353472fb5d99bce3dc93bf4322ea",
	"assets/pokemon/ludicolo_shadow.png": "d9a75d87e35dc0284ef2898f5f0af340efb9c994679570382f8c2224f41ddd79",
	"assets/pokemon/luxio.png": "11c0c793b1f5820e930e8d150167332f262db28cec47ded77420a795a196ab39",
	"assets/pokemon/luxio_shadow.png": "c74aa200b86c0cb11be0d247f0576fba44c661c3193f6ca17dc629b96aa32b5e",
	"assets/pokemon/luxray.png": "ce28f735a1e7119b0db24c331a254e1467a1206bd6eff91ae98ab4fe2febe8ac",
	"assets/pokemon/luxray_shadow.png": "28d7c9ea52665b44b008b570d9318ffbb9ba93acdd91545e031c334d22c02eef",
	"assets/pokemon/magcargo.png": "ce2d6a8a5aa95c766b255d2a6b186c0462e91e935d5d440e09365bd599d55c73",
	"assets/pokemon/magcargo_shadow.png": "c74aa200b86c0cb11be0d247f0576fba44c661c3193f6ca17dc629b96aa32b5e",
	"assets/pokemon/makuhita.png": "75187b8bf29334bc3da06c100d5393657d7d622abea0be52c4889c4f4ab48864",
	"assets/pokemon/makuhita_shadow.png": "f6452f77df72a1e7a24a3cee07ad0d83bf8481bf7aa752bc05f6a26beb665c53",
	"assets/pokemon/mankey.png": "8ef0a58de14e201a212ef9711100310b8e1ecb6cf0e631024d00eea5b8e25b04",
	"assets/pokemon/mankey_shadow.png": "fc9bca68ca69267dc546d86e4acaa846c309bdfed7c8f2a64e38244a45ecd6f3",
	"assets/pokemon/marshtomp.png": "121f66d93502cdc218381851e5af5571994030212286fa4153ab0e8475a0cac4",
	"assets/pokemon/marshtomp_shadow.png": "5d90a9f35d9302c892f89d41eb368abca75d84d0fcd658ad9c0855cf9d47b973",
	"assets/pokemon/meowth.png": "a64adecc50921756361097dfeecd16e833719d0b9e107a617b877ad5f14a64cd",
	"assets/pokemon/meowth_shadow.png": "437c38ac439025ad19a4f00e2cdb2abd25e203fbcd62f2147d2d458bbcc45522",
	"assets/pokemon/mienfoo.png": "7b795ca437165b47d78c9d29d6893bc7a5133bf9b39cf6701a4796ee4623a35e",
	"assets/pokemon/mienfoo_shadow.png": "c74aa200b86c0cb11be0d247f0576fba44c661c3193f6ca17dc629b96aa32b5e",
	"assets/pokemon/mienshao.png": "e2b28c7126f42fd1831beffb38483917d97c434155614b06b021905c1ac1f376",
	"assets/pokemon/mienshao_shadow.png": "28d7c9ea52665b44b008b570d9318ffbb9ba93acdd91545e031c334d22c02eef",
	"assets/pokemon/mightyena.png": "d21f6ec54deca085a3316f48f78a2bf268d902550d945bcdbd2dbf91e03fac8c",
	"assets/pokemon/mightyena_shadow.png": "83d9dc531f6de1e12d9fc01fdc954aaf52fd8ac601b3d6c9a6302c8e835bd115",
	"assets/pokemon/misdreavus.png": "6677a9d1f4e7482369d7eabcb7b471495ae297f7af01d7a4b696c04d572653db",
	"assets/pokemon/misdreavus_shadow.png": "2ae89b10ca765ce1a86a17fadcf1303f1968d204bba22e03c85f7027c4498adc",
	"assets/pokemon/mismagius.png": "2efd8829d8e3330cac20574e68c91e76610315d4bdfb210d6bdf0314b1259734",
	"assets/pokemon/mismagius_shadow.png": "15cfbb0ea08f5e97c274787f51025bc3fcea93f600c15d522adf289a3916bddd",
	"assets/pokemon/morgrem.png": "ff48535bdeab7ad201a1939e18bd565388210bed403be6f8afed080d75ea9320",
	"assets/pokemon/morgrem_shadow.png": "2ae89b10ca765ce1a86a17fadcf1303f1968d204bba22e03c85f7027c4498adc",
	"assets/pokemon/mudkip.png": "747e54443d7b7cfdd2fe0d36d4083277acd2d8b0c9fc9ab80fb4901646a88d76",
	"assets/pokemon/mudkip_shadow.png": "70a1bd3bc91b677fcbdc68e38cd2a51521c55381a5469eca0749cd1f1a467be3",
	"assets/pokemon/munchlax.png": "3f572d8a65a16c186842307b07eeb007168d428c9651c3f2a609d0339215ac96",
	"assets/pokemon/munchlax_shadow.png": "70a1bd3bc91b677fcbdc68e38cd2a51521c55381a5469eca0749cd1f1a467be3",
	"assets/pokemon/nacli.png": "49fbe191282dea456b0e5440ddd8bd9a1bb5ad1e3b513b6044fbf9121c27d7ab",
	"assets/pokemon/nacli_shadow.png": "5d90a9f35d9302c892f89d41eb368abca75d84d0fcd658ad9c0855cf9d47b973",
	"assets/pokemon/naclstack.png": "29d1603924d57e4c5a7e5aae674c904c806ed7acb744979ff2f5c7bf8a930eda",
	"assets/pokemon/naclstack_shadow.png": "97d6f71bea80aba16e5a09bd974f977a0efcb7d88033108799397e0bf0993961",
	"assets/pokemon/nidoking.png": "19f4577907abc9bf22fdf6c4c348aa33a26944a9cd8dfae53b0fcce5eb300033",
	"assets/pokemon/nidoking_shadow.png": "d9a75d87e35dc0284ef2898f5f0af340efb9c994679570382f8c2224f41ddd79",
	"assets/pokemon/nidoranm.png": "9a858e54c646e0f300bff6058fc0c687384720b9232895cdd999364285dd279d",
	"assets/pokemon/nidoranm_shadow.png": "f6452f77df72a1e7a24a3cee07ad0d83bf8481bf7aa752bc05f6a26beb665c53",
	"assets/pokemon/nidorino.png": "857868600f363d6299f5c3170b1ef572bc52eb0ca27cdb371d280bd5446ed137",
	"assets/pokemon/nidorino_shadow.png": "0d8b96e01fcac83d920e110726d63342081a706d8f89146e723088df852be22c",
	"assets/pokemon/noctowl.png": "00045cbbf5b870871568453b51ea04669016f77869da7e5fa7f2bb8635385835",
	"assets/pokemon/noctowl_shadow.png": "4465e1c0e4d50b233d26533cc6dae24bf2aef54be994796bf503b2bae5bc723e",
	"assets/pokemon/nuzleaf.png": "3a2bcce401e7f3d2765576216952e0fbeaee90d784bd070695e14d76228a122d",
	"assets/pokemon/nuzleaf_shadow.png": "f6452f77df72a1e7a24a3cee07ad0d83bf8481bf7aa752bc05f6a26beb665c53",
	"assets/pokemon/orbeetle.png": "de5a74f9a8140e8e3a36b01b5d0cbcbf5ab922333b7516479e4d72a6adb4cb34",
	"assets/pokemon/orbeetle_shadow.png": "34f450e6a007a1f1a24c2ab935a369e586d696c26457edcf7fe124a8132c2c49",
	"assets/pokemon/oshawott.png": "fb67ae7c157547e96bc22e5afd42fad639dbbb6727240ccd0728cf77527cf4f4",
	"assets/pokemon/oshawott_shadow.png": "70a1bd3bc91b677fcbdc68e38cd2a51521c55381a5469eca0749cd1f1a467be3",
	"assets/pokemon/palossand.png": "573e95fe9292c34657f379bdab16a3adad679a1ddeb6e83b21d03accaf97856f",
	"assets/pokemon/palossand_shadow.png": "04c4d3117ab0be9a57b0609d1488fc235d83b72815eb2b4ab2856df8e17f1d17",
	"assets/pokemon/patrat.png": "905689c7ad22b4a1650d2dd4d44b6557613785ce308c61e4261e7246e5c4dcb9",
	"assets/pokemon/patrat_shadow.png": "437c38ac439025ad19a4f00e2cdb2abd25e203fbcd62f2147d2d458bbcc45522",
	"assets/pokemon/pawniard.png": "faed21f37b1578c25458f902aa1b982071fc3f07d959a57fd356969c4f17186f",
	"assets/pokemon/pawniard_shadow.png": "70a1bd3bc91b677fcbdc68e38cd2a51521c55381a5469eca0749cd1f1a467be3",
	"assets/pokemon/persian.png": "4d19f9b5e22fbb668ebdd480dc70d19c019e96a7773b833718e05c512c569ca4",
	"assets/pokemon/persian_shadow.png": "f6452f77df72a1e7a24a3cee07ad0d83bf8481bf7aa752bc05f6a26beb665c53",
	"assets/pokemon/pidgeot.png": "2b803bcd65c73012d6d8b06105eb4fd3e176661ae9dfcb1748d65391355fbed1",
	"assets/pokemon/pidgeot_shadow.png": "f6452f77df72a1e7a24a3cee07ad0d83bf8481bf7aa752bc05f6a26beb665c53",
	"assets/pokemon/pidgeotto.png": "0d302cbc2d70af12f06ab711bbb8f16016acab9af660c1f16cbda2d691efd608",
	"assets/pokemon/pidgeotto_shadow.png": "f6452f77df72a1e7a24a3cee07ad0d83bf8481bf7aa752bc05f6a26beb665c53",
	"assets/pokemon/pidgey.png": "05bf0d1831c405ad4716f4fbb713accd07ea9cb15d131c3bed2d88399739361a",
	"assets/pokemon/pidgey_shadow.png": "8ecd8edab751c109a8dded98d8ab7f6b19d9b2962060a957e361fee8e6456fbe",
	"assets/pokemon/piplup.png": "21dff7005ed6b031db6697ac25c6aeb6146f4811b46d058c9e987793711f1692",
	"assets/pokemon/piplup_shadow.png": "70a1bd3bc91b677fcbdc68e38cd2a51521c55381a5469eca0749cd1f1a467be3",
	"assets/pokemon/poliwag.png": "b53db82c3dcbfbddcd63e9d1c840db34148a96cd0220dd65f901437b0777a67e",
	"assets/pokemon/poliwag_shadow.png": "28d7c9ea52665b44b008b570d9318ffbb9ba93acdd91545e031c334d22c02eef",
	"assets/pokemon/poliwhirl.png": "557d90e05a749ab4cc4391084f97ee053b0a5fe401e8cea586416dbd0846031d",
	"assets/pokemon/poliwhirl_shadow.png": "c74aa200b86c0cb11be0d247f0576fba44c661c3193f6ca17dc629b96aa32b5e",
	"assets/pokemon/polteageist.png": "eaee0c97dfdd626477a24c43ab3eb33fa17bc66553c376be4012caf37648cfeb",
	"assets/pokemon/polteageist_shadow.png": "8ecd8edab751c109a8dded98d8ab7f6b19d9b2962060a957e361fee8e6456fbe",
	"assets/pokemon/poochyena.png": "cd5b5b681b219a57eeaa507595c2d40819886f381303e1e5bb8e0a2a0e2fc113",
	"assets/pokemon/poochyena_shadow.png": "70a1bd3bc91b677fcbdc68e38cd2a51521c55381a5469eca0749cd1f1a467be3",
	"assets/pokemon/porygon.png": "22e40780c1713da30767fd2b18a94734ec3164a2b928fa380cbd58dd3f36e1d7",
	"assets/pokemon/porygon_2.png": "973f8dd56779cbbbf7e9053011ccc6ffd5b3db28ad49d2907f5c58fff94af7da",
	"assets/pokemon/porygon_2_shadow.png": "c74aa200b86c0cb11be0d247f0576fba44c661c3193f6ca17dc629b96aa32b5e",
	"assets/pokemon/porygon_shadow.png": "c74aa200b86c0cb11be0d247f0576fba44c661c3193f6ca17dc629b96aa32b5e",
	"assets/pokemon/porygon_z.png": "4aea0f008833646b40ca4fb94a10f329c1f8d51b0edb76490add87519d01b875",
	"assets/pokemon/porygon_z_shadow.png": "a34f2a0d6be98e97166f502242537488fd2bfaa09fbfcd2c32618e30b8e073a3",
	"assets/pokemon/primeape.png": "4b414689d1e9b933cac95cb2b1a5cfb902d348e84c24844036e22a6e1c9a9ce8",
	"assets/pokemon/primeape_shadow.png": "fc9bca68ca69267dc546d86e4acaa846c309bdfed7c8f2a64e38244a45ecd6f3",
	"assets/pokemon/prinplup.png": "87003538d6936d00c7aade1369e1a765d544b9a69fdf3d9cd3161669b9f32b9d",
	"assets/pokemon/prinplup_shadow.png": "2ae89b10ca765ce1a86a17fadcf1303f1968d204bba22e03c85f7027c4498adc",
	"assets/pokemon/purrloin.png": "8b1e179e7655dd1f6f93f195ebe6e729e52af90bbc80555f4dc68b8eb127433a",
	"assets/pokemon/purrloin_shadow.png": "c74aa200b86c0cb11be0d247f0576fba44c661c3193f6ca17dc629b96aa32b5e",
	"assets/pokemon/quagsire.png": "6a04192c3e188c7a5c98baa818afa037b19a965098e7b0570c7d3cdd81940eb9",
	"assets/pokemon/quagsire_shadow.png": "5c31e13cbf9710fb982b79ef144ca3da6eb1c621bc1cded214d390fcb0455b33",
	"assets/pokemon/quilava.png": "d476c4b310b8fcd6d772b4d505cefc656dd50bab10363434b014e67c8fea87e1",
	"assets/pokemon/quilava_shadow.png": "c44620c905f4b6b6cf1cd21233c89cee183f99c5c80f45a03b22ac7040b79429",
	"assets/pokemon/quilladin.png": "013d8a854ec3c03a3fc3c1f094f8704154adbc63290e9623c60eb1304a514f45",
	"assets/pokemon/quilladin_shadow.png": "f6452f77df72a1e7a24a3cee07ad0d83bf8481bf7aa752bc05f6a26beb665c53",
	"assets/pokemon/ralts.png": "98ce2b7f07506e84b192cee7c12258198f9d715dd7b90599ce36bc8ff6d13315",
	"assets/pokemon/ralts_shadow.png": "437c38ac439025ad19a4f00e2cdb2abd25e203fbcd62f2147d2d458bbcc45522",
	"assets/pokemon/rampardos.png": "71ad1c6e41937ca791cf98f7f0b60573717f12872bfe8a216e7f5bfe3dc73a43",
	"assets/pokemon/rampardos_shadow.png": "720a19caac73e08ab35f1b25dc3e89474643c15feea7260e3d9c7637310256f9",
	"assets/pokemon/raticate.png": "97dc8554b9fe4b34cd6c16fb08b2d73b84a1f1497ce767fe7aa4b9956fd4157a",
	"assets/pokemon/raticate_shadow.png": "f6452f77df72a1e7a24a3cee07ad0d83bf8481bf7aa752bc05f6a26beb665c53",
	"assets/pokemon/rattata.png": "ef4f8d40712688f6fa308d65bbf83e7c6ccc00fefcb8b90e074561cf25a85abe",
	"assets/pokemon/rattata_shadow.png": "437c38ac439025ad19a4f00e2cdb2abd25e203fbcd62f2147d2d458bbcc45522",
	"assets/pokemon/revavroom.png": "3ead3ae02b2a9c791ebc3cf0f055e8959c7e754d9cbd5ba2b40532951ff037f2",
	"assets/pokemon/revavroom_shadow.png": "a82f721808219715903c627aea87252535db12130b96955589d505ab572f03ae",
	"assets/pokemon/rhydon.png": "5059a897b78ac5683a11d97ac9b94e7b2a6ab82779941954f6416e155c7faa4e",
	"assets/pokemon/rhydon_shadow.png": "f36da05e59eb12aa8d57241aee1f86de785c325d8afbadb77324249977b96e6c",
	"assets/pokemon/rhyhorn.png": "1ea1b2539594006e5aac6635f1c857fce316c350b91789953f827558cbac1b55",
	"assets/pokemon/rhyhorn_shadow.png": "04c4d3117ab0be9a57b0609d1488fc235d83b72815eb2b4ab2856df8e17f1d17",
	"assets/pokemon/rhyperior.png": "78b2427571fdaca6a994ac141736d708cdfb5df719ea7624028807ec1f5eee35",
	"assets/pokemon/rhyperior_shadow.png": "57493d24c57fe0e28357987a2f5ae8edded4d7bae908f5fdec05779b374d707d",
	"assets/pokemon/ribombee.png": "5c6390200ed3b7a0e4c295f42be8280142610b2befcd41d8a6c7192f7a9f6745",
	"assets/pokemon/ribombee_shadow.png": "3fa6cf6f86dd4785082fcc1d78777d9dbc39efafca57b9f65fc90dde04aa3698",
	"assets/pokemon/roggenrola.png": "0fb040b2659eb4c4dcc38892a14ddb5df00ad203d4b9131cc5586f4ed5ad0f47",
	"assets/pokemon/roggenrola_shadow.png": "3badce488717c4d17460ed3b5997fafc6d84d6302acb89dfd38f109e6e168d4e",
	"assets/pokemon/rookidee.png": "c947b6ecd19693df0311b6af9083f739835993567ed75fa7ea5fe74a3b0b9bad",
	"assets/pokemon/rookidee_shadow.png": "3badce488717c4d17460ed3b5997fafc6d84d6302acb89dfd38f109e6e168d4e",
	"assets/pokemon/rufflet.png": "4bc0199b94f36e3dad3de806d104016a18b0d6ff1257ef7ac3222e5b2e025a59",
	"assets/pokemon/rufflet_shadow.png": "3fa6cf6f86dd4785082fcc1d78777d9dbc39efafca57b9f65fc90dde04aa3698",
	"assets/pokemon/salamence.png": "6a3ad03eb4e90f37dbac733ac294af5b78e619462470f18cdbeeb121972c7672",
	"assets/pokemon/salamence_shadow.png": "f33d45021472686f6e5a17d5b2365365981a31b23bd6f25c3f539585b57924f6",
	"assets/pokemon/sandshrew.png": "405f91cdd06eb5a91d643afe2ea19ea1dba83c77220e887426abfb8fd250f067",
	"assets/pokemon/sandshrew_shadow.png": "c74aa200b86c0cb11be0d247f0576fba44c661c3193f6ca17dc629b96aa32b5e",
	"assets/pokemon/sandslash.png": "8f259163ed7f1c24977b16d8904e1a76f7df25a550e209447b53008c3894a257",
	"assets/pokemon/sandslash_shadow.png": "c74aa200b86c0cb11be0d247f0576fba44c661c3193f6ca17dc629b96aa32b5e",
	"assets/pokemon/sandygast.png": "3085bebd7c78109ee4a666ac56a42cd8e040f55701c6eda8bbfd2250b5baf5d5",
	"assets/pokemon/sandygast_shadow.png": "d487f1926dd86096195dd72dc8d656a5e26863665ee7921032d846f7feefb117",
	"assets/pokemon/scolipede.png": "092166b7b9d775f0a56ce4f7ad7e5c702d94f89f28fa55655e2e24bbd6bd2c63",
	"assets/pokemon/scolipede_shadow.png": "cb44e52d23eeb6457e7a97d8a3c21700245a660af0393937e4123aee12dd0c91",
	"assets/pokemon/seaking.png": "b12dd5d1f268e71f538edd0d71a61b6ba758b9cdfd545eaeeeead667dbcdf27c",
	"assets/pokemon/seaking_shadow.png": "f6452f77df72a1e7a24a3cee07ad0d83bf8481bf7aa752bc05f6a26beb665c53",
	"assets/pokemon/sealeo.png": "5dfa3e04ea430fec2d78173eac6edfaacac290ad41af3408998601c226b503f3",
	"assets/pokemon/sealeo_shadow.png": "36dba2ed43ca06b0cd2b99a6d0ae289c3ffebcb1e0c1552ee0eb2aa1e982e9b5",
	"assets/pokemon/seedot.png": "955931207a3c8ac32d7c38e7e084ed7aa5d203947516958303da82ecfcda67fe",
	"assets/pokemon/seedot_shadow.png": "5d90a9f35d9302c892f89d41eb368abca75d84d0fcd658ad9c0855cf9d47b973",
	"assets/pokemon/shelgon.png": "d6f8bf1057e1ec4796554394463232f6d87f34eb1155ac8a8e5b3f116840d268",
	"assets/pokemon/shelgon_shadow.png": "409073dac000e737d5308b0f914efa61be7244a261f1bd3248e3a71cc6938f71",
	"assets/pokemon/shellder.png": "4d5a5bf044cbda79e74f489551472b41e5e72e3ff460699d83df380db24f25e6",
	"assets/pokemon/shellder_shadow.png": "5d90a9f35d9302c892f89d41eb368abca75d84d0fcd658ad9c0855cf9d47b973",
	"assets/pokemon/shellos_west_sea.png": "e4dab275463de9785be1f5599caa3e4836fd21a36e4951f8755ae3b745fc58bb",
	"assets/pokemon/shellos_west_sea_shadow.png": "e205345f85062be3ec5bdcc5ef52f020a13322ca42d2d9af5bfd64eada386653",
	"assets/pokemon/shieldon.png": "3d91543e4f8abe0609b17d1145bcd45dd7765c18dc38aba7a1228c93e58a576a",
	"assets/pokemon/shieldon_shadow.png": "5d90a9f35d9302c892f89d41eb368abca75d84d0fcd658ad9c0855cf9d47b973",
	"assets/pokemon/shiftry.png": "9787bd85416b8a42f3dee54ff902b4a13b0c5651f73a4df301a2d4d015b73394",
	"assets/pokemon/shiftry_shadow.png": "b8df55c987b43cfc72d7a47721e2fbad2a14684c048098a91e081325d237e538",
	"assets/pokemon/shinx.png": "70b536e3983e5786d90a66e540d2210aa3a7afd696bd952f2b2d437e9cd13a0a",
	"assets/pokemon/shinx_shadow.png": "28d7c9ea52665b44b008b570d9318ffbb9ba93acdd91545e031c334d22c02eef",
	"assets/pokemon/sinistea.png": "4aa4dfd7e25a13054a47ec812b3f531d199abea5bdb84fe361e017fe6503847f",
	"assets/pokemon/sinistea_shadow.png": "70a1bd3bc91b677fcbdc68e38cd2a51521c55381a5469eca0749cd1f1a467be3",
	"assets/pokemon/sizzlipede.png": "de5146829b8bf946f85a48caa177c68baffabb687371b5073ad8506b382c5415",
	"assets/pokemon/sizzlipede_shadow.png": "437c38ac439025ad19a4f00e2cdb2abd25e203fbcd62f2147d2d458bbcc45522",
	"assets/pokemon/slaking.png": "22ed7a6f66848f6dd474000a460c5cb1ce79d9c65da561317986d6bbc80f1715",
	"assets/pokemon/slaking_shadow.png": "d9a75d87e35dc0284ef2898f5f0af340efb9c994679570382f8c2224f41ddd79",
	"assets/pokemon/slakoth.png": "334515d4b90075f5ff3cbfc57135e40b9e85a9dec0f27b438fe9b1ba6d3ce610",
	"assets/pokemon/slakoth_shadow.png": "04c4d3117ab0be9a57b0609d1488fc235d83b72815eb2b4ab2856df8e17f1d17",
	"assets/pokemon/slugma.png": "7926a7ebb56f8a39bc6e33128a3212b1b48270d3729b4d00f0e871bed5043884",
	"assets/pokemon/slugma_shadow.png": "c74aa200b86c0cb11be0d247f0576fba44c661c3193f6ca17dc629b96aa32b5e",
	"assets/pokemon/snorlax.png": "ccd9582f987044015a6aaab22db6d7d143bda89df00412ffb9033afd040350e7",
	"assets/pokemon/snorlax_shadow.png": "1a0198300f4166c6fee42c0930017b3087a49e031dfbcb54d6331762364b1e7b",
	"assets/pokemon/snorunt.png": "6d3436702a9a50d777fb1052aa4291ee3712ff8211cac265f6156bc9b54c5c9b",
	"assets/pokemon/snorunt_shadow.png": "70a1bd3bc91b677fcbdc68e38cd2a51521c55381a5469eca0749cd1f1a467be3",
	"assets/pokemon/snover.png": "59b6202f05acc04893b030981edccfb38ca6352aca32d00e0fca8f9ef1461d57",
	"assets/pokemon/snover_shadow.png": "c74aa200b86c0cb11be0d247f0576fba44c661c3193f6ca17dc629b96aa32b5e",
	"assets/pokemon/sobble.png": "c637128f052df90592ec0b7b6cc616e8d89dc608d369f02a21313efa7e0f45dd",
	"assets/pokemon/sobble_shadow.png": "70a1bd3bc91b677fcbdc68e38cd2a51521c55381a5469eca0749cd1f1a467be3",
	"assets/pokemon/spheal.png": "9026aef2ca25fa55ca98b18918a495d54ff3e89168f67eaf577db5e6c29ec470",
	"assets/pokemon/spheal_shadow.png": "437c38ac439025ad19a4f00e2cdb2abd25e203fbcd62f2147d2d458bbcc45522",
	"assets/pokemon/spoink.png": "39eda1bcd02e8fe1afa01aca994f4e2f1aad57c1545a49c93f4c1357bafaca90",
	"assets/pokemon/spoink_shadow.png": "064ec9ff7eb9ffab7e9b1c5de3428888812d0b278fab57af3d02b093f0a400bd",
	"assets/pokemon/staraptor.png": "769d5b8aa625ac866628273e3ef4c903c22fedbaa2d280ba8fe223c51bdf6f7f",
	"assets/pokemon/staraptor_shadow.png": "f6452f77df72a1e7a24a3cee07ad0d83bf8481bf7aa752bc05f6a26beb665c53",
	"assets/pokemon/staravia.png": "cb08f7b4347ed9797401d5edb01d06469a82ed1466483a755113b4ea2203b45a",
	"assets/pokemon/staravia_shadow.png": "c74aa200b86c0cb11be0d247f0576fba44c661c3193f6ca17dc629b96aa32b5e",
	"assets/pokemon/starly.png": "f99d5c9dd44d8ec5bc85abd6c1b33a35b093818869e61d3c35df78160751779b",
	"assets/pokemon/starly_shadow.png": "8ecd8edab751c109a8dded98d8ab7f6b19d9b2962060a957e361fee8e6456fbe",
	"assets/pokemon/stoutland.png": "a6c808834991741edd9231c9888b3b7469fa5a782d4522bb2cd8b2b5b1c5cadb",
	"assets/pokemon/stoutland_shadow.png": "32524b262363219a0d498ddd6272b7b40315eac57ff026c0d7f94b8be7d74b4f",
	"assets/pokemon/swampert.png": "22fca05bfa7aeb7fdb392885319ec3083cc77b3653022efb6441edfb0e82a5b0",
	"assets/pokemon/swampert_shadow.png": "1a0198300f4166c6fee42c0930017b3087a49e031dfbcb54d6331762364b1e7b",
	"assets/pokemon/talonflame.png": "911cfc07466e516c7880a7f7eb4fef313bd1ee9538229775b034add33e253cde",
	"assets/pokemon/talonflame_shadow.png": "4465e1c0e4d50b233d26533cc6dae24bf2aef54be994796bf503b2bae5bc723e",
	"assets/pokemon/tangela.png": "abaabead094436206703c6d637b0528d560ce3cc04526ccdee9b24505c1fd9a5",
	"assets/pokemon/tangela_shadow.png": "d9a75d87e35dc0284ef2898f5f0af340efb9c994679570382f8c2224f41ddd79",
	"assets/pokemon/tangrowth.png": "13b83d73d25c84a8024635b8aa3e77d6e465bab94494a771384782d0f2e9a365",
	"assets/pokemon/tangrowth_shadow.png": "d9a75d87e35dc0284ef2898f5f0af340efb9c994679570382f8c2224f41ddd79",
	"assets/pokemon/teddiursa.png": "e449351ebd4825e0eb223e84af799264b2a7b8208e99144914fd40ae449a0fb0",
	"assets/pokemon/teddiursa_shadow.png": "5d90a9f35d9302c892f89d41eb368abca75d84d0fcd658ad9c0855cf9d47b973",
	"assets/pokemon/torchic.png": "56050cfa486499984cc50b2f8da3fb06d4dd0ad453b7ead57551fc4ec9b160e8",
	"assets/pokemon/torchic_shadow.png": "70a1bd3bc91b677fcbdc68e38cd2a51521c55381a5469eca0749cd1f1a467be3",
	"assets/pokemon/toxel.png": "776fd6835a767a5bcb58b99e74bdde5e7861290dd25cc77afdfbfafac794e3f8",
	"assets/pokemon/toxel_shadow.png": "437c38ac439025ad19a4f00e2cdb2abd25e203fbcd62f2147d2d458bbcc45522",
	"assets/pokemon/toxtricity.png": "564ed3c62b498ee6cf16fab63f4fa062fe5a935e826f51e456b9a3dbcdf3d20e",
	"assets/pokemon/toxtricity_shadow.png": "c6f429851f454ee793433f299ee39ee5fb5071f4630e24956c939ef90258799d",
	"assets/pokemon/tyrantrum.png": "6a2512a4fcf1e35d2a3bc1a773ec01cd7e5e9f2c9e99e64cddb81c8df3a84b23",
	"assets/pokemon/tyrantrum_shadow.png": "342e115a612071550accf0a42dab4e4acc3f60dbb633d8e563603224564816e0",
	"assets/pokemon/tyrunt.png": "7699fbb7bce9971ccaeba2b1df0ca541ca961fddc4e183a32da1aed830fe39d6",
	"assets/pokemon/tyrunt_shadow.png": "f6452f77df72a1e7a24a3cee07ad0d83bf8481bf7aa752bc05f6a26beb665c53",
	"assets/pokemon/ursaluna.png": "5905edc99cea0d1dba5afd790a0cd320df6b3704bfebfcdbc68a61bcda944936",
	"assets/pokemon/ursaluna_shadow.png": "f36da05e59eb12aa8d57241aee1f86de785c325d8afbadb77324249977b96e6c",
	"assets/pokemon/ursaring.png": "0b06460ca97215fd58430a322db2252a0632425987337f80902f3c91fed75be2",
	"assets/pokemon/ursaring_shadow.png": "b8df55c987b43cfc72d7a47721e2fbad2a14684c048098a91e081325d237e538",
	"assets/pokemon/vanillish.png": "1be51f538ce145b3360a7a5127beb5dda2fe89abbce62c0897d295478b56103a",
	"assets/pokemon/vanillish_shadow.png": "cd081980dd5c37882d11eef448abc6ae4709d0c3d6ff3f0c3bc183815eb07b6e",
	"assets/pokemon/vanillite.png": "f1e221695668e00da48bea0a309500cb281dc4022263cccc6be605b314ae3bbf",
	"assets/pokemon/vanillite_shadow.png": "3badce488717c4d17460ed3b5997fafc6d84d6302acb89dfd38f109e6e168d4e",
	"assets/pokemon/vanilluxe.png": "006679ad6c39e4eea166a04dfa7bc3a764c355d4b95745ecdd8d60db0c10f789",
	"assets/pokemon/vanilluxe_shadow.png": "15cfbb0ea08f5e97c274787f51025bc3fcea93f600c15d522adf289a3916bddd",
	"assets/pokemon/varoom.png": "33e28fc0573cfcc6d14375bb931244b5c8053c0df029317364f3c0fbc6e5c3b5",
	"assets/pokemon/varoom_shadow.png": "28d7c9ea52665b44b008b570d9318ffbb9ba93acdd91545e031c334d22c02eef",
	"assets/pokemon/venipede.png": "63b5470015f8be388b6a3becc935a7cb7f0f53635ae17de623af1761104af1e5",
	"assets/pokemon/venipede_shadow.png": "c44620c905f4b6b6cf1cd21233c89cee183f99c5c80f45a03b22ac7040b79429",
	"assets/pokemon/vigoroth.png": "d56955f4d737c887d091391b2e22d2ebde8d5a9e931dd1bfed12123ce2db9c13",
	"assets/pokemon/vigoroth_shadow.png": "fc9bca68ca69267dc546d86e4acaa846c309bdfed7c8f2a64e38244a45ecd6f3",
	"assets/pokemon/volcarona.png": "5b2cddcbbd9bac5d719101a5dd979a022012203ee5aaae46feb148f876a2d08f",
	"assets/pokemon/volcarona_shadow.png": "32524b262363219a0d498ddd6272b7b40315eac57ff026c0d7f94b8be7d74b4f",
	"assets/pokemon/walrein.png": "6a9a950b0fd2e7a9de73268453bd9a036f82921c329a5008c11f21aa560b3545",
	"assets/pokemon/walrein_shadow.png": "5bc9a0f6b68abcf0d005408d493b08dce5590469a60ca52a19e0da54af9c9b8e",
	"assets/pokemon/watchog.png": "47c67893dfb3f8e27b545b3cc22e078ffef08c2f23954b085dddc33bbc4559a8",
	"assets/pokemon/watchog_shadow.png": "fc9bca68ca69267dc546d86e4acaa846c309bdfed7c8f2a64e38244a45ecd6f3",
	"assets/pokemon/whirlipede.png": "35085fc748009ec083891a4893ded04fece8ae8f966b9d4e7b6a49000229d57c",
	"assets/pokemon/whirlipede_shadow.png": "0d8b96e01fcac83d920e110726d63342081a706d8f89146e723088df852be22c",
	"assets/pokemon/wooper.png": "dd0193bf0b131926537f23f93832267ba75a8887288bb463fe5a8088f3a9dc0a",
	"assets/pokemon/wooper_shadow.png": "437c38ac439025ad19a4f00e2cdb2abd25e203fbcd62f2147d2d458bbcc45522",
	"assets/pokemon/yanma.png": "5a73b2a393c1a22f085eb7afcc6a7b5f52e0918bfcb8212aaaf852666fd17c5e",
	"assets/pokemon/yanma_shadow.png": "70a1bd3bc91b677fcbdc68e38cd2a51521c55381a5469eca0749cd1f1a467be3",
	"assets/pokemon/yanmega.png": "95b5967ae94fb902e4f672ef02420f16ca812b6b2ed037a23663e022a8d3050c",
	"assets/pokemon/yanmega_shadow.png": "fc9bca68ca69267dc546d86e4acaa846c309bdfed7c8f2a64e38244a45ecd6f3",
	"assets/pokemon/zigzagoon.png": "ee81f313e536dceea2c62d738d2965f00cc7f47a5fd52de3c9e3385a2b4867f9",
	"assets/pokemon/zigzagoon_shadow.png": "c74aa200b86c0cb11be0d247f0576fba44c661c3193f6ca17dc629b96aa32b5e",
	"assets/pokemon/zweilous.png": "7cf6bc74cacdaebb8ed80f82fcc4bcc1e1886c55372c5cc43e86e97f1d5c160f",
	"assets/pokemon/zweilous_shadow.png": "28d7c9ea52665b44b008b570d9318ffbb9ba93acdd91545e031c334d22c02eef",
	"assets/portraits/CREDITS.md": "06baf74f523d6a62252c8734639bf996aa2b22929a243b563c1924e915753a97",
	"assets/portraits/abomasnow.png": "69bde7bc330213adfe23e09ad39be2d1cf4646c45e5cd9d1944560bbe7725201",
	"assets/portraits/aegislash.png": "59d5e99941d5be0f24b1fdfdf928aaf3e664096a3876d55f7cf5993396fbe101",
	"assets/portraits/aipom.png": "4a4a6c5b3dafbaee025fcf124bbacb5e3908b198d9d86c8cb45462577e08f143",
	"assets/portraits/ambipom.png": "c0bc55ce7c5304bb83d4029e955fac912225ae70af7794876761bfc45d7e0103",
	"assets/portraits/annihilape.png": "2e10ccbe75a10232242915cc5b76507f43cfd7ac8ff0caec44d01d1b0b3835a4",
	"assets/portraits/anorith.png": "8e62f6c4d3b757d01cde174f159f39d9faaa76be3a84ede5d64dbb233e2a8e98",
	"assets/portraits/arbok.png": "740a27678a54a1feed4e8c42cf2c23858b101a4f18d3db11144245ceb86df921",
	"assets/portraits/arcanine.png": "ca862c03cc8a13cdf649fdd9f0dcaf118b0d408153b18c8628072dc7ce0f8370",
	"assets/portraits/arctibax.png": "05c46e827b2b64e1988b2ba3c7a2e1c7490d53839ad3e530d357948b450428b8",
	"assets/portraits/armaldo.png": "65733578b8401a6cf6a2df4f30520e115a2597cb2ab3f045ecbdc8c579fa60e8",
	"assets/portraits/bagon.png": "62af61628f5ed508bb33e5d8f292dfe71df5e717214661efe99cbe98a75f61c8",
	"assets/portraits/bastiodon.png": "ec17caa68c3b0dc21a11b9b3c146ca1890c8e2166de5b9bf986b37080be729b1",
	"assets/portraits/baxcalibur.png": "a45f82b937fab2ff07841249c305306d18db9c09bc29e3390db906676a378819",
	"assets/portraits/bibarel.png": "3da8fd8af82d0a83eec79751e07fe0aceae0660668f1acafe58dc1acb47403b7",
	"assets/portraits/bidoof.png": "78efa4b2c12c020037c6af711d881f8da1afafd3f23ba4f6e4a487d601061c43",
	"assets/portraits/bisharp.png": "b2f37c24c88212e325c4cbe96a1b1a571e71c55667c12b23ee583d59bdc9ac25",
	"assets/portraits/blaziken.png": "019d4e37ed0dadb5789d9e0f636cbfd0fe0da899972226fbcb25d8e91c091da7",
	"assets/portraits/blipbug.png": "5715bfc94cc46646475c0187bdc2844a6a6cfff8ab0d96e3fef48842de002acf",
	"assets/portraits/blissey.png": "276b9d8a178cc8fef4df1075b5c6126d7333821624fa2fcadecca2c50dfaf6a8",
	"assets/portraits/boldore.png": "df189f878d84b023149d7b8e06c41c8619b80ca3c15483faba5d347c6bfc55b9",
	"assets/portraits/braviary.png": "a7280e8d1dc1b84ed12d81912f6ab239a9d6f257b60aeca2bcd494d464f04326",
	"assets/portraits/bronzong.png": "98d2d5ff6b9803a86f36dc83c73cbfebc8af53c6673c0c88cc02bbf0ae919d41",
	"assets/portraits/bronzor.png": "81ea8624098f6f1b9fe952baa7ee02d0d6874c9b020f11fe51266ed83ba7e669",
	"assets/portraits/centiskorch.png": "01ef7ad49ed6d2dda69f301412098b793b9856abb6333b563d35b3d9581592cc",
	"assets/portraits/cetitan.png": "13016dea65e823eb07ec14322d029430b530877f38646fe34be6dae053e6c1dc",
	"assets/portraits/cetoddle.png": "35365c8be2254cef84ab17960d5a88df12d2e57f396dea40fd4265cf5ff675d2",
	"assets/portraits/chansey.png": "bf552fb07e1f1cc1f558a519977b0b0d5fe38592f846b718a167802ed33613ef",
	"assets/portraits/chesnaught.png": "d5a207bfe0c976c915064d2bf3342e86a5c632d3fe5eb6a024e2c9db1ba10a46",
	"assets/portraits/chespin.png": "295ac8ef1ff3bf35f2a044ea7c2c79da6161b7c7962ce8480b654f2bdc178be0",
	"assets/portraits/cloyster.png": "b003df3ee94a4f66c764804529e796cbd1c2641992d1278189be58da1e5460af",
	"assets/portraits/combusken.png": "3b5bb4ab049acf06c55620cdf7752c69bed15b1a7c649395c69d6c2e1791d0a7",
	"assets/portraits/corviknight.png": "d0d63672b33e1efec0a4040327f7c4bd337d566ac1b989efa10b87a61766ad4b",
	"assets/portraits/corvisquire.png": "5b9752cf06e2ce0805aa5f96ad6c7cf06d0de230fce42bfa7778a986fd01888f",
	"assets/portraits/crabominable.png": "93c01707111075527197673c61148f992c6b734c14556de28c9e2b137419dac8",
	"assets/portraits/crabrawler.png": "22ccde7094b4cad832b425cce485a198c8eddfb8d1721a7d55b339e424e024ee",
	"assets/portraits/cranidos.png": "3c82955270007d8042afc6e657071b70abcd147efb2705f8162816bcbf755175",
	"assets/portraits/cutiefly.png": "60894ee627bd21d1afe0ab2ba098b876c1a38afec048a9571ed9447d227e193d",
	"assets/portraits/cyndaquil.png": "725d434ffb7b83e1e51fed19a4f1d4cf1f8f286409630e526eed4d624a377f78",
	"assets/portraits/deino.png": "a789b53bc67d5e5853d057eb7c875e1e81843b2fbe2aa0bda66c4e05c314be7c",
	"assets/portraits/dewott.png": "daa090197c1e7baa6446c3926b7b0cd8e0b9af303ea597077f5b843bdbc59891",
	"assets/portraits/dodrio.png": "567c3c622fee4d91873109908dae43342671cb10da24456c00bce7b7c772a316",
	"assets/portraits/doduo.png": "af9b74c9341595c2ef9effc29be4ad6a47625d6753a3bdfe653d8fff70ae6f1e",
	"assets/portraits/dottler.png": "d52ada49b2fe4e79c4e18311b71cc191d2a597510c0ab7c6ba0d42edeabe965c",
	"assets/portraits/doublade.png": "2a3d692b9d771b23665e56df65769dd7a8e51acf95964997d97ccbc647652987",
	"assets/portraits/drifblim.png": "2b0dfceb6f5a2ee79e19a372c9513665c01545437bd503ebff81f75ec823e992",
	"assets/portraits/drifloon.png": "27e76a029d1d23d2fcd89a861bba2d915359cd7301d562a68864a1b5fc094279",
	"assets/portraits/drizzile.png": "dfc236d5a670a06371bc7131cb40d913a4990ee6b55e5fc9b6824408743ace57",
	"assets/portraits/drowzee.png": "8d97a0cce8bbf415a17709b9c91a439449833bcc3322be5286fa87abcaa07447",
	"assets/portraits/ekans.png": "917f2a3ea94b7677462bccd8eb3c76b1d4669db5f99c075febe00c3b79ca6b29",
	"assets/portraits/eldegoss.png": "74be574dff885c60346d330adb8c1ffe71ec34262ce58d5b9a62255d4f586a0d",
	"assets/portraits/empoleon.png": "da673a66f057f3f213e4e9108c21d656e15cd2100909b4088fe62a5dec90986b",
	"assets/portraits/fletchinder.png": "0ff8fe4ab72a5afe2004c2b0883af305272f9daa112c0dd7572fac4ff91345a2",
	"assets/portraits/fletchling.png": "2e62715f0c2d2e22b15c076348c8725c83f8083a6025aead23c0c096f9bfbf21",
	"assets/portraits/frigibax.png": "1b3320f18479d7e30c8bee52c6d0621fbc58d06033be1eab7b6c5dc16de7ee71",
	"assets/portraits/froslass.png": "be9443565bdaa986aaa8cd53c14bf5f56e972c0408a8752b154dc7a9868b7596",
	"assets/portraits/galvantula.png": "a197c4f79825ebfc3f87576446c90ad7f8bea9e40e6754991036a556be6ea9ad",
	"assets/portraits/garganacl.png": "e0f6b1215c84bfacc8f229dba9e05f6496ba9fc75582a92a061728a73a3b35a3",
	"assets/portraits/gastrodon_west_sea.png": "b67220a5070ce710384fc52b5f4e57d0cfe31aca41fb033e54989e4cf68d0a31",
	"assets/portraits/gigalith.png": "9715222dc0d3db3a7ffe5882a614308cb2556d910c6c228f6419739d38743aae",
	"assets/portraits/glalie.png": "fef1f2d00b2d6a4eae3ff57906ca0a9872bd67529a9bac4b5956c1ca412f6134",
	"assets/portraits/goldeen.png": "9e6265a78c80b56a854099b5c10208a486d49ebb06b2a2ede86f6fbf7d4c45e3",
	"assets/portraits/gossifleur.png": "e81671fa5aa03863758611e1879b7710d7c22e031f492d3aa8dedacf0a7717a7",
	"assets/portraits/grimmsnarl.png": "41e69707fc91b0274b8d92fa6c82a78b9d869b33d27ac097e15c59d69992c670",
	"assets/portraits/growlithe.png": "571c6a11b83c8622e0b77e45b879c86bab55f9067ca017b92faff20131a67bdc",
	"assets/portraits/grumpig.png": "7797c2901dc60b89721af816326e4a5de48e773c432fa96575dc52d326f18b42",
	"assets/portraits/hakamo_o.png": "a7b9810f950a5f1a2eae0c14b1df9fb99f5bade10b238d203b1bb5c926562c79",
	"assets/portraits/happiny.png": "0a6a3cc6ecd0cb86fddcd64da2f778cb7de5b19c69a40fd15184334fb4597d41",
	"assets/portraits/hariyama.png": "8d1f8bc8c32e151ecd00feb97219243154eb613ca27d02e8917327bfb1f40997",
	"assets/portraits/hatenna.png": "53e17de9b95737ea481e591a831d431db7e399393d684c7fd87a9325475b034a",
	"assets/portraits/hatterene.png": "0a5d365c30c17b9786242283940c52acd52170d1e82c86a66a0ff503d7b8037c",
	"assets/portraits/hattrem.png": "d87ed67abbbf35e7a81e86eda6da5cf0e7826239f9a10931fa3fff2c9e818bc9",
	"assets/portraits/heliolisk.png": "1d121f586fcb1050cd984b93570a15ddb0bfae2d85149b21e3810d39a04a141d",
	"assets/portraits/helioptile.png": "aaa309af26d28ad2bcbf59b714e1d680dcd6f4ec8a2d49e7b2c7e8eafac15d16",
	"assets/portraits/herdier.png": "d9130a32c362d8eea341f02e74be324f955a9dae7a118c299f8a642827afe058",
	"assets/portraits/honedge.png": "c4d412f1e9001a5113e14e92357c637f9922141adaf38d5609b70ba749aff426",
	"assets/portraits/hoothoot.png": "b5e6b6319432b31701badf1496f4bd85d7f33b0fa4c90d0617e74b82f208d0c2",
	"assets/portraits/hydreigon.png": "2f994e50026e62a1748401d41ad5b40427fe8bd1b7933b248c5e37fd1a9737a4",
	"assets/portraits/hypno.png": "7fa5cebbaab2adc55c82eebec9253fc7dd389f217a662058e84a2c4a5519da44",
	"assets/portraits/impidimp.png": "0c2849e7ea37e4c87c373731c90fe2235512df5b4ab9bf0a76dfa6c7ce1baf17",
	"assets/portraits/inteleon.png": "fbab26f740169944bbcfb5bf72369d5ff0c0aa0841af455c4b9ad9d5b531b582",
	"assets/portraits/jangmo_o.png": "d31c1b2672698636188ba0ad9c50b50f835a8be9897bc2757de464a03844110e",
	"assets/portraits/joltik.png": "71ac9587db47288a01b3db30f16601f82211b123985ee3c1ed878cc409b8d5cf",
	"assets/portraits/kabuto.png": "0cc6f6806f81ea0f23b52b3226456f4271ffec0c7727994fc6efce8c2c3edf16",
	"assets/portraits/kabutops.png": "3e4ffec18ae8f98c979c67f22b791888c5595cd4a479180d1914a514bbae220e",
	"assets/portraits/kingambit.png": "a9abb1e585741025a3c7685c7a0a095202b2c6a99457c091abff1b6f8526d2ca",
	"assets/portraits/kingler.png": "2b9ca3ee69935e25152877b51935ae25c75f63148bde2f79aae2e0aefd9e334b",
	"assets/portraits/kirlia.png": "9e31dcb74777ec5935626e4053ab43028a685875c398b507095fff7fb94a1d55",
	"assets/portraits/klang.png": "b0def322ba5e11a83db4aeecee4185f818ba618029a6f36ed52897b50d5a9521",
	"assets/portraits/klink.png": "ce0033109f736c1c58835442f7e66afd0a02863d03b1f3f3038602560cc36d37",
	"assets/portraits/klinklang.png": "dd9ca348124832accca2183e600773299fc6937214275f35fd6ab3ad85a7b4ec",
	"assets/portraits/kommo_o.png": "ad89f0b917c75c09f6cd45583627c37b502698fb6f9f592969dc384421908044",
	"assets/portraits/krabby.png": "c87829713b1c47909842120c975ea26de89c04e398edd9b8b072bef5e655e9b0",
	"assets/portraits/kricketot.png": "35548ff0775db839e3dbee3945073880d6117e3c1a753c9e1d414b6d3439b062",
	"assets/portraits/kricketune.png": "b6d16368138f6d1ae34a6f4a9576b95cf7a3f5913f06571d3714557bef1f4234",
	"assets/portraits/larvesta.png": "be6a506c88f2690438ce49a61470a5f5cc8b7801bc987be12efc5734985ca9d6",
	"assets/portraits/lickilicky.png": "ac97503f62805d41f7dd7153976e305eef4aae95ead7dbd59fa66d7ee3e5fce5",
	"assets/portraits/lickitung.png": "0c4019b0625a830eb5831ed45deb21c1028cabae9b0b0e39abcd8691a57e7de4",
	"assets/portraits/liepard.png": "7fadbcf92d7eecab1a9971fa319a682409955ce456163a2b17209948a75fffad",
	"assets/portraits/lillipup.png": "96cf4745e8dd4d6d477c755f204dcd312cf972809dd2be4ea6fdd694fe757995",
	"assets/portraits/linoone.png": "586227fabc928d961b7381e8c0716c3ee594770d81a2fd9adc9faa9b828e317b",
	"assets/portraits/lombre.png": "8e8d6209fbb2770bc9f8954c371c396a502031bee2aa6599a0c137bc15a504fa",
	"assets/portraits/lotad.png": "9b3dbb7ff40520e441c473d29ee5662367e6dbc30c853b71207b85e87e74259e",
	"assets/portraits/ludicolo.png": "f093a141126478325d4993646254e8766870b57533ea64aa7ee12534893f3489",
	"assets/portraits/luxio.png": "7762b0faec76ab227bf0f8f096f54091e6fba43d93c691dcc6b7e4ea8f6bfd0b",
	"assets/portraits/luxray.png": "3ba8e1bc95a7e5497b936b555f9a439c6fb04a5a88dbcefc195a627279d47a8f",
	"assets/portraits/magcargo.png": "b7be545bbea147a42763ac09d2f981fec37bd4e4bfc581f650ff246cb16ff613",
	"assets/portraits/makuhita.png": "464aeb70615292e73c498506e9aeee80027d9ae7c181716f0a97ca496a967d55",
	"assets/portraits/mankey.png": "14b16bd66557c988891f3085bc4b42b68c8daccbdd0cda09f4310db3ed12f3e7",
	"assets/portraits/marshtomp.png": "b85f92eb82c9344a9c98327d56e9558c2a64aa10188b1446a2021cfc91e66cc6",
	"assets/portraits/meowth.png": "43871b52d93a4fe8e91588c1baa0593c0fdfaccfd1ae7b1a3fe9faa6097212c8",
	"assets/portraits/mienfoo.png": "d7d5641d623e71124e2a0356376acf4b1603cdeb7b7bd3b9cc93de7024d4da3f",
	"assets/portraits/mienshao.png": "fb15bde23b29798a86f4aec517a8014e512820e9b4e688a9866bfde6e31acb77",
	"assets/portraits/mightyena.png": "212dcae7e97d9484524744312e2e9b065d92db5d4af8a44f4e65920b8341a54c",
	"assets/portraits/misdreavus.png": "584db54071801681d39d88e3a6e48030ad511d7301884112be446c837f4caf62",
	"assets/portraits/mismagius.png": "f9b56dbfd6cdc88246120326f41a74fd6650a6efe6e1c27693a6d5163f2df59d",
	"assets/portraits/morgrem.png": "624d90ccd29b819a298a8ed0b0e93c6ff0fcea8eacb75c1e8a80eb279820d72d",
	"assets/portraits/mudkip.png": "47f3e7ab84dadb7e61e94ddd6ca558bd9fb41c44e4ad2719c402f4eb32e63a5e",
	"assets/portraits/munchlax.png": "af528d45fb455d9b2d8d3963af1d804f4f2da165f24e3b14498dbd08d377e140",
	"assets/portraits/nacli.png": "745e0635f71ec08acc7fd3d18cc2d962736a45c49fa5827a97fb45fb44e02d0e",
	"assets/portraits/naclstack.png": "1076bb6063657a7312bd87151775a2fa57bd8932ef16a60fc2e27a1eec950ab2",
	"assets/portraits/nidoking.png": "e68ab68c35fc39345b41218feb472382f41f47836ad3b9027db25fc2e38afd87",
	"assets/portraits/nidoranm.png": "a3409a399ccf69008f46fbed196aada6c293d0a694c0a376989c94e465e09e65",
	"assets/portraits/nidorino.png": "06f9f2978f73f6755f646a9c39b044799c0c6eb5ed20816cd1e4fa945212d753",
	"assets/portraits/noctowl.png": "23488464d14706abaa57f6b47d356727c639abd631bfc9bbf7afeb975f92bff0",
	"assets/portraits/nuzleaf.png": "6960ddf3366c219a9765c31d8c247a147bae1a8c3f2cba377c7bf492c3436833",
	"assets/portraits/orbeetle.png": "d9fa77fd81864c4f7ce2a4b0a8101668503c7c7addea55fcd8fb447373f3f413",
	"assets/portraits/oshawott.png": "0fa1f13ac5895ea2970860315ea12cd1e12b4bd8ee7bb13c7f6756bc4fcdade0",
	"assets/portraits/palossand.png": "17e862c2078ff2f614c4a95eac334892761baab0791f0235965865532e1609a1",
	"assets/portraits/patrat.png": "3485dfa294e704587160964c25ad5c5654094627b8386a4dcdfdbe5ebf1d16d3",
	"assets/portraits/pawniard.png": "41790c4b2cebfd5f4947cdf349c2aa82bc40cdb89a66a78912d633fae4cdc073",
	"assets/portraits/persian.png": "91a70fed00965441a961117aea85842fc69fcae47e3c65f748368187905f0c45",
	"assets/portraits/pichu.png": "c52158746926f2337e246a87a89a65151c539d465a41aafd7561fa924bafea91",
	"assets/portraits/pidgeot.png": "dcef887c04360edb5d7687997e49212d6ea17f89627461bfd0fc9ec9e8b7befe",
	"assets/portraits/pidgeotto.png": "5ea09da2e7d45f840d1dc6d608211ad46f1b84ca22e9eb277198a552ad759422",
	"assets/portraits/pidgey.png": "690ae834990266ea66e4853dc95d3297f83328bf146524bdfd4c19c467cadd2f",
	"assets/portraits/piplup.png": "d45ace8b0e19cbab4d92940d41fcaca666400e222ab25304301300f8d138f261",
	"assets/portraits/poliwag.png": "c482c9d87d06d8b1dd398e25d8d3f6ff6d3fa8b78e29bbc63f9059deb1a649be",
	"assets/portraits/poliwhirl.png": "8841555e1e6dbeed9635086783800ddb51fa1ccd0e84d372d10569840b472aad",
	"assets/portraits/polteageist.png": "9cf18e8a286a91fefd6521b86d3952c3048802b0e234d7b319209787ced58039",
	"assets/portraits/poochyena.png": "0f1076a280f2ba14bdb2f6c9a5124378ce65a8ed46880ac176efdda76c1c191a",
	"assets/portraits/porygon.png": "d30e3eae5f209ec4c5afcf7369d5c3c38555386140eeddf90854c6099b1ec504",
	"assets/portraits/porygon_2.png": "262cd37d592297886ab948ac3cbe6cbe080dc8ffcfa633a83227ce0bf80adb7c",
	"assets/portraits/porygon_z.png": "310b2ce5c1455d6e56d87ad8e9d972dd08822f0f44d9067ab951e03d18e18ada",
	"assets/portraits/primeape.png": "4f07e75669e3b505dbbc3a311b7d58f8d457dc06ee6b97be5349a00237be378e",
	"assets/portraits/prinplup.png": "352f6503eeaf00c13655ff5ded82d3f06dd6480799635024fe3c2732836cce39",
	"assets/portraits/purrloin.png": "2cc970f11e89da4065fe12c5c3931c8dca2354306e57f4e6c9a3f0b3de2987e0",
	"assets/portraits/quagsire.png": "d75e007a64705bec0a645ae8a66c291f22221c2eb169eea6c34031aceb901f9d",
	"assets/portraits/quilava.png": "d06cf673296fffa8b9ef163f9d2f06fcfe8be38c579178de1192264e322afd86",
	"assets/portraits/quilladin.png": "3d0b19f2cc2b2fc521f4f2346c2616009a08772fc71d2fc6543e7b166e665f2a",
	"assets/portraits/ralts.png": "7671b11ab238eb6a8df544f2edaa3f419a8530b5c9683c8401cb93b6909e5e11",
	"assets/portraits/rampardos.png": "a9b48f1662edf566dfcdd4e0fbe6512feb564541cf53b1d2d5d62c0ecd131379",
	"assets/portraits/raticate.png": "56d1fd3191ab25fc43deb55c79e58301ae29906a4941ecb386ff03d70cd4c185",
	"assets/portraits/rattata.png": "d6dce854b5d7366a0506181aa6b613e4b5981d431579bf5488d2522cebc88ac1",
	"assets/portraits/revavroom.png": "b4de4dacb16457ce94feaf1360109a8eff7efe2ef205903935aa053ccf2067ac",
	"assets/portraits/rhydon.png": "91b07435835c509acc9eba478441a19ea697735eba42a625d81f49388c4cd2ed",
	"assets/portraits/rhyhorn.png": "710f9df7c7a3991eed993747b6b57c4c25eca49461b0cb83d73fa315d3a47a02",
	"assets/portraits/rhyperior.png": "1c2c4b1729bed6c8ada124d4c8939cbd48657b8b36a9c1d43295562797a5b68c",
	"assets/portraits/ribombee.png": "ffb6bd6347dc60f3dcffbf51f1f19dc6f8ad09941544c7a8052b14f566581c75",
	"assets/portraits/roggenrola.png": "b4cf28ce911bd0c301a70ad60d594e1882935aec3d222b9643303eb5cbf2e88e",
	"assets/portraits/rookidee.png": "ddb32dc1856a08185057553d84c3b24e33ea706a28dfad48d6bc6fabe40efe7d",
	"assets/portraits/rufflet.png": "961c80d11d29d2f01ebaaa75f28bc9ff1bec0d7eb376254115c767ef4b5b613d",
	"assets/portraits/salamence.png": "a625fcf713ea24ab92ad17b48aebf4a37b1a238d56e62084c3d8f931e9ea7f84",
	"assets/portraits/sandshrew.png": "aa3ca50a4b80a3e313a632949e69d317d3ba9175e0ab12aad7cc6acc30ca05a2",
	"assets/portraits/sandslash.png": "4d027527e77e1fa52afa57eb62dc665a91572a725ae48fdc62297a44200bc0ee",
	"assets/portraits/sandygast.png": "55c1a76f52971bcdf9af3a2390c32d7a689bd6efedda3e6f2ea26da6534e2a1a",
	"assets/portraits/scolipede.png": "31b6d90aa45d0459c1de5fbf8a59a444f528d3cbf5bae8ccd70a9e4471393b71",
	"assets/portraits/seaking.png": "2f6741710626347e168afb72aec7fcd87b6122f223e03e3bbf3241f19d5fbb6b",
	"assets/portraits/sealeo.png": "9cc59d247cc2e75e6d109a6f31bcdec880a68d19ae6d91287d887aa45e570104",
	"assets/portraits/seedot.png": "6c2f7329d0413923fa980b807e0633b9f19affca5857e806baf0a55a813718a6",
	"assets/portraits/shelgon.png": "aad7fd4bff78a2f838d44769c2264978eb661db3f64af394d52c464890bc259e",
	"assets/portraits/shellder.png": "971e4c5e3a93442b895f997d24cafb404b3d515676f7e1ecef46fbe7126922df",
	"assets/portraits/shellos_west_sea.png": "5ae6745caf40da5fd590287646509d946b6f556d57276de437b3b64cefcd432d",
	"assets/portraits/shieldon.png": "cf811f7d7623316e9b8350bd771e040eefae4b3a31239ca416a716ac465e253b",
	"assets/portraits/shiftry.png": "4a3b268d30898479830120940bce67570c731c8f1a1284ef837baed779df1056",
	"assets/portraits/shinx.png": "c1c57b577def612d5def47c38a16efb91effaae33bd18b418bb20a197ec2bad1",
	"assets/portraits/sinistea.png": "95a5ae3de8c74d141627c25d88db1de8b5167ec1d76bb2437072e90255673daa",
	"assets/portraits/sizzlipede.png": "638b49825cf1b1f537564d40866d7aff281d30eadbda3990fb0c187355303cd4",
	"assets/portraits/slaking.png": "f2368efbb81bb6a142426a27d7dcd1e9ab27e0182f88d08475a67f1fe9e64bea",
	"assets/portraits/slakoth.png": "9e8709c300d7f13d81c5a7d31df3a73ed9a27b7689ffede755e2f7998013a37a",
	"assets/portraits/slugma.png": "96eff940503c2a80a4b8d9a25a07665ad35a961668a774c0ffb7c53117bd0f2b",
	"assets/portraits/snorlax.png": "386c58dfc42381f25d2e490544cea21d52116febf42e39dc409d87a79e66ccba",
	"assets/portraits/snorunt.png": "e97c262fa4296d7fd19951eeaf01be9e5b850fb25dd32ba81bb2a82f02d9d898",
	"assets/portraits/snover.png": "74fc9d0e21ee2a14c12a5c6072a8b05dfdb5295b850de301cc7e5d2dba33b92b",
	"assets/portraits/sobble.png": "c3b357ef850a9caa24bb407b44739480623f5ac9aa2b3cc152053a2d7fbc667f",
	"assets/portraits/spheal.png": "9244d9b328349102843423d42e1a4997d3bac82be7abcacd114c9a426092c409",
	"assets/portraits/spoink.png": "b2e128b65a6f131081abace93dde51a3a2df00070ad4625b1503df99e28fdf6b",
	"assets/portraits/staraptor.png": "6f0bf6d50d2c11c0c7157b8d56ae81e2c5843153374762eb8d6dcc32d9ea0b03",
	"assets/portraits/staravia.png": "8e9a390c0fcac1c340bedff86ceb3b35196104bda3941dcbe6cbcf181f4b47ba",
	"assets/portraits/starly.png": "eb1154f3d2cd5a662bde0302ceb94ae99ef0b9bb51ee0320584fd293cd6e3186",
	"assets/portraits/stoutland.png": "18da921b15c5bffaf19f64f1ec98df4332df34e9e7a2a5f9f02600e2a92556a8",
	"assets/portraits/swampert.png": "c2f4bc38cc345e3894d539422c2705d9bb1cf438bbe9e6bb2b1eaeb5c7ce0d87",
	"assets/portraits/talonflame.png": "03c14b3b66fb1b667613eed1c2e73e38372cdaeaeb86c4a64b468c173f1cf168",
	"assets/portraits/tangela.png": "10883ff0d22ea1c52c2145c3df06b12868023f5e2064ed5ffeb0a00205734fb0",
	"assets/portraits/tangrowth.png": "8c9c32b886d0bc5d79ec99c88045597a026651243bd6f550e5139606ab135819",
	"assets/portraits/teddiursa.png": "71182ec630bbc48d0d06f205b0f6d7c11978d582d01fe8649f6c5e8dd173a3d8",
	"assets/portraits/torchic.png": "563cab61516f1cc30852e0f3beb125a8512d3c66be3e6afb3d6a720195bd48f1",
	"assets/portraits/toxel.png": "8124d791d3d234e9e89c2cfa5fc07e0cc65152a35e3c8d7ffbb0cf0198387483",
	"assets/portraits/toxtricity.png": "3914acd1b0b8decbdbc424725cd85dc5955c83867e38ef0701720737aea14d76",
	"assets/portraits/tyrantrum.png": "82eddc9846e0b9e49c25d172c3e0f1973ee94f9c16f07fe38ad90c1b4ba19aa8",
	"assets/portraits/tyrunt.png": "c3983f41879f3275c95bbbc936e2f2ec012070f8e132c9c44d889ed8a100e1a2",
	"assets/portraits/ursaluna.png": "d1d9b9358efa517eeb399c47c0bfb2894d8b25050017dc4d4df68f1f6357d407",
	"assets/portraits/ursaring.png": "3cfa82e762e80c87a834ac8471296bdacb8635121241257799f67b7715493d95",
	"assets/portraits/vanillish.png": "6889f72a57a379bd669472b626b3a740166daff065218f3baf78806aeaa38195",
	"assets/portraits/vanillite.png": "a36d5575fef1626c669182a219a00a4ced61983e115a0495dd5cf0c12f690df1",
	"assets/portraits/vanilluxe.png": "f4b46ad4f1457b544c5dc5f661170774caa0e1bec2bf3d2afadf04559a211eb3",
	"assets/portraits/varoom.png": "d0ea2cdbd103cabee422a5befc0a705329d790d3e652e48ee96b47bea9285460",
	"assets/portraits/venipede.png": "cad3249f134ad55d66c20429b772f043b55064e11591cf555a6cad5cb87c5175",
	"assets/portraits/vigoroth.png": "76a1d3e2f220009e156b717867223c77d4b8163e00f61ae0127ff6c81d1d0ca9",
	"assets/portraits/volcarona.png": "4e7b2839f1f0fe7704f81b5cfb5ab6d8f7db960903cdcf3c097625709978d90d",
	"assets/portraits/walrein.png": "c5fe5ad1e1074814eeb1beacf250f24d2520d35c37b4ad5b296323be53188293",
	"assets/portraits/watchog.png": "8965284d75f4e7cc08f5e25934e871f162bb4b06d1a84e1e56e893fe0c73ca39",
	"assets/portraits/whirlipede.png": "05008ca3b9b30b2360f626289a2710584ebe9b696a71a6aec664439a55487b97",
	"assets/portraits/wooper.png": "b221b628981f2c02bed68e5f39b874c752e9e5eb693dfdcdb5641312052e3c6e",
	"assets/portraits/yanma.png": "7f6ec96b9e90d5b99a4676f7f797109a5348e85e580d7060609c12e81fc41933",
	"assets/portraits/yanmega.png": "5c6c907f6cce353b0c1342d785c2f5d663e8ee5bc5e11ded86884a0f3726133c",
	"assets/portraits/zigzagoon.png": "19299a61405fdd9b2c870ff79c0f998733d9c27a97de7f130111764a6a9f3f2e",
	"assets/portraits/zweilous.png": "9927670c142e5d0613ec23a5f9ac804c44443cf14e32d6f97ab5ab6d7a9d46fb",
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
	"assets/wave10/shiny_portraits/arcanine.png": "b094b65b21c65bd79d28cfd24d460888e6f1d33bf750192d6ad1a298871f2406",
	"assets/wave10/shiny_portraits/bibarel.png": "2e8ac962ef55b87c5b25764726f496b1978a02826d975ecd86fa37625fc6a1ad",
	"assets/wave10/shiny_portraits/bidoof.png": "4c911c530af41c16c62e0985d74fb5e976a0c80a4d0dad3f578ad01de9d31339",
	"assets/wave10/shiny_portraits/braviary.png": "d828be648fe5a82290f5f7b77b1dfddd73e70f8e42c27935dd66982ecb2444d3",
	"assets/wave10/shiny_portraits/cloyster.png": "e43bff490427781079161538d3ef3c453f9e6a8048930a4df1a67a9a02d29d6f",
	"assets/wave10/shiny_portraits/crabominable.png": "a0c748c000be3f453078dd637a011e0cdce730c574f84a8dee99d3a79b828cf5",
	"assets/wave10/shiny_portraits/crabrawler.png": "454290071bf288fffb2456d83f1da6521b46c14cbef0fa14a512ee3421b25c5c",
	"assets/wave10/shiny_portraits/growlithe.png": "0103128de13b8643194b3ab862bb442ab28bdf7b41dfca02626d6e86339792a0",
	"assets/wave10/shiny_portraits/kabuto.png": "4983aa538efa9fa0576a7832ed7b7706de390af3210db6d50d95a897320d0bb4",
	"assets/wave10/shiny_portraits/kabutops.png": "0af542368c1faf9718e796f0e269fbe8053c48167efc5f05c3526758b0516eda",
	"assets/wave10/shiny_portraits/kricketot.png": "0c7c6764094eb0a3bd89a68e48f4c684981448d2a8d05d1e7d3f8b3815c52161",
	"assets/wave10/shiny_portraits/kricketune.png": "a1f9465f1d4cdf8665d3d6e70acb7b152e1b5e7c1d302237fb521638471d1dbe",
	"assets/wave10/shiny_portraits/mienfoo.png": "6682c20fb781e6bf8db9df0e7b9ba7f56a67290452c20754d4d1c802c99d7756",
	"assets/wave10/shiny_portraits/mienshao.png": "ee2fd251795ff056234e0772e772fc9c4729190a03b8b71d57e17ec2ba140f8c",
	"assets/wave10/shiny_portraits/rufflet.png": "0e19390088a6e9cc399346d0c8f86573e91dad6270d75391e5a48b6a3666c469",
	"assets/wave10/shiny_portraits/sandshrew.png": "60b94a2206830e0d1f4fc10a52c661485a767680235dcc952b4bfd023f9eee2d",
	"assets/wave10/shiny_portraits/sandslash.png": "1075073fbe539a26befba4652e53ba25c630a8e707507abd7a9008c8488fdace",
	"assets/wave10/shiny_portraits/shellder.png": "2cc6708d1ebd646111f7564114cd95e29d95991a312a114bc5b51116eb4b6cb6",
	"assets/wave10/shiny_portraits/tangela.png": "0429dfd7e6401b637ee0426ffc2a1ddb9045a6bbeb396482e114bb1ba80494bb",
	"assets/wave10/shiny_portraits/tangrowth.png": "0c83c39144b0a79dadfcdb65ec6b1dd660cea2e763420f38e334d7b25965122b",
	"assets/wave11/shiny_portraits/abomasnow.png": "6dc5aeb947f4fa9ebb8860e4bbe70cac5c8c7b2c5c8d94bc91b0821cfcb06a29",
	"assets/wave11/shiny_portraits/blipbug.png": "bc3b43f37eace4e2e3c1a8d5ed916bfa659cb781cb51261076b2f6c5a23b672f",
	"assets/wave11/shiny_portraits/chesnaught.png": "1c9e0f90d51df5a99cd2c67e97b026a0342c9dc05722dd54397db8bc05127d68",
	"assets/wave11/shiny_portraits/chespin.png": "f2d845dcf36f86f2342c36b4a81284e9ff4ac125b1cafdf4422eb7705d650e8a",
	"assets/wave11/shiny_portraits/cranidos.png": "2f1e4b0ad9ca7ef6b7dddab4f1b0920067ead74de6084d5d24cebd0a71df6ef2",
	"assets/wave11/shiny_portraits/dottler.png": "757b0a131caed77551d9546698e361c18a0f3e110f1e2fd6a47fec1a3fe95352",
	"assets/wave11/shiny_portraits/kingler.png": "e06ea3058f2236b9b15f5167b34a59f7c835cdd1af9866e7ff77bdd4150f00cc",
	"assets/wave11/shiny_portraits/krabby.png": "042056fb4633148837a53c903ea6a8919939afb2fed83fa045714e776e9d2de4",
	"assets/wave11/shiny_portraits/meowth.png": "3ed84baf91a54ecf782645b04f00d7f1a81ad62c7f7537bfcf7167eb195e38e6",
	"assets/wave11/shiny_portraits/munchlax.png": "f4cee7956e78e06a9d6a4d5d3ca23f3e11a2b053743bd8f343ec796b87cbbff3",
	"assets/wave11/shiny_portraits/orbeetle.png": "9aacc0ffac52c725c8f7254b635fdbf24803e2c9417d99109284033b39d2a08f",
	"assets/wave11/shiny_portraits/patrat.png": "62427a84957670cec17683fe0cf1d66e043236363a11b5e49163e3fe0bce15d2",
	"assets/wave11/shiny_portraits/persian.png": "ddfe81637e9ba9be6becbf0b6cfa21872f8eae972cff3324ed2c349cab2d2bdf",
	"assets/wave11/shiny_portraits/quilladin.png": "eace74ca0316c9653b1e219ce8026eff85c4968a221b0454f8ebfeabcce2ddc9",
	"assets/wave11/shiny_portraits/rampardos.png": "173573311f5df06d1dd288d5adf43f2029cba91c045b085f3203a18d3f8a407b",
	"assets/wave11/shiny_portraits/snorlax.png": "6d8c9818643a12e5477db50ecd8e85e349a84189f4ee575e9002663274240c76",
	"assets/wave11/shiny_portraits/snover.png": "2cdff6d18b5ed5967af19565c47db1ab42cac17e6bf99587a24e4d3516f65a04",
	"assets/wave11/shiny_portraits/staraptor.png": "409decea936a9ae9ee92483d786ae7a514d62acf8d4a2d40c0d0b14ab4af6004",
	"assets/wave11/shiny_portraits/staravia.png": "319e942c373e6d079ba625a201d589ca0676627b3f412f874d11310e67e5f5ad",
	"assets/wave11/shiny_portraits/starly.png": "8ed5f484d39972ac43cf9e854a0947997eca8e1d07f733679b8bf67ade4354cf",
	"assets/wave11/shiny_portraits/teddiursa.png": "9ce2c1e08004f299335719f5d2e5c87f397f8c2744b4e8f2566829dcc3356610",
	"assets/wave11/shiny_portraits/ursaluna.png": "b6753923e9e230ad4daf6196dd3069dacbf77c5b82d934c1ef609af9e58257b3",
	"assets/wave11/shiny_portraits/ursaring.png": "a9908444ba7cfc9ed5d6cf9da53da2bb74bfe4836c4993cb1448969544b5f4a3",
	"assets/wave11/shiny_portraits/watchog.png": "74635c4fd8b14d431e2eb50e5267bb3c63da1d7142ebef24a83a7c664f637325",
	"assets/wave12/shiny_portraits/arctibax.png": "e65f0293df7f8ea4e0d60cd85059c42249c8bc25b584e6b6e4a453e8dab0ecb5",
	"assets/wave12/shiny_portraits/baxcalibur.png": "cfabf27e6f0958c81163463c8882a79e190f740874bd28c0e946727a09944395",
	"assets/wave12/shiny_portraits/cetitan.png": "494ad9de660422a22aca4f6a9eab679d6c58f0c63ccfbc5beca9b0e1e2c369da",
	"assets/wave12/shiny_portraits/cetoddle.png": "33c79bbb7d3d4eadfa4f3087db0118f327ae272530515ec4fe4b9f67357669e2",
	"assets/wave12/shiny_portraits/corviknight.png": "1da0da90fa392fae3080797b103239ce4244b474f4f92c9cfb32869fbc59c19a",
	"assets/wave12/shiny_portraits/corvisquire.png": "d56c364dae269bbd7b0903e675227d6b961d2468cc3733ae76f012cd7cd74207",
	"assets/wave12/shiny_portraits/dodrio.png": "ed1d77911aed9604398b4f1510dee263c4c82ce23c6eda244449d4cb541aab6e",
	"assets/wave12/shiny_portraits/doduo.png": "38351f1af30de9b52d5b585ba578e8523aafa4c697693529f2aa58c6f2bebb92",
	"assets/wave12/shiny_portraits/fletchinder.png": "80544ddf87222358ed90127db1a2ca9848dac62e6bbd943e40e2e81f21a68380",
	"assets/wave12/shiny_portraits/fletchling.png": "c08df703d14bdb688cb677b1700f75c747c90109a3b8ea87e53d357097f0a888",
	"assets/wave12/shiny_portraits/frigibax.png": "d5a8a8015d52c78c3c425890e9564b9bd12f4e0e2099ea0ef5275eee872f1fa6",
	"assets/wave12/shiny_portraits/grumpig.png": "b9559d8e2eb1f55a358bd67c4562ab3151d2dbd5096eb0a1ba5fb7544fbbf940",
	"assets/wave12/shiny_portraits/kirlia.png": "d69e2b86040cd0884a0f787f630d2090a9d001448233f996ac01408315ae796f",
	"assets/wave12/shiny_portraits/ralts.png": "32c8a0658c661b98eb1fd2304f98b26cf43e072f4dc9bdce69d2c5f24652abb1",
	"assets/wave12/shiny_portraits/revavroom.png": "ff948e21cc14537c696ea9e6683edd5b56312284a6685f567b6c58b5b907a9a0",
	"assets/wave12/shiny_portraits/rookidee.png": "50090df34f58ba804d4426f3036c8231d82922d3aa979fe279f2c27721edc23f",
	"assets/wave12/shiny_portraits/scolipede.png": "85a5dda415e2bb2a0892e6a2371194e70b71641831a20743a43dd1dffaa2617a",
	"assets/wave12/shiny_portraits/spoink.png": "a81c85d39898852c2f058dfdc10924a2868c946f9feffe53213b4fa8afd14208",
	"assets/wave12/shiny_portraits/talonflame.png": "942e3bc88a33051adfb0d70ec2492fcb61e82cb28e8e016f3cddeaf150488cb8",
	"assets/wave12/shiny_portraits/vanillish.png": "c9a6a5874886bbb5c4f50dd2502704dc591e5da77706a9448051866a690e9388",
	"assets/wave12/shiny_portraits/vanillite.png": "9ca71e1d274261f32ae8883116c134610645b19a3f4efa8859489b6c780df87a",
	"assets/wave12/shiny_portraits/vanilluxe.png": "977dee63fe9665fb6761a6e828050054a00e14201217ca9986d24ada930597a8",
	"assets/wave12/shiny_portraits/varoom.png": "62dd59f97b588b90eb426136788c14e37f58da1a55658428b3daf23731733a98",
	"assets/wave12/shiny_portraits/venipede.png": "157c9dab46d4b321dfec8c7a71d1e81187f92e0b48603a1aa50b7efc93fe0aa6",
	"assets/wave12/shiny_portraits/whirlipede.png": "821a70a4114395b504624c4a640539f8afb98b9067bb00fb4af70b5d5963bd65",
	"assets/wave7/shiny_portraits/anorith.png": "79e5b2b57eb4e53fb5c0ef898039d50f241b09028b013bd8707c71745a9c9afb",
	"assets/wave7/shiny_portraits/arbok.png": "583181ddb51271a9b5540be585c7d67fab7219d0248a28270505a6b21e98b387",
	"assets/wave7/shiny_portraits/armaldo.png": "5cd9c8e2fe384c3c582f69de464cfd6ed55181eba5ae4001652c5b39edb4d927",
	"assets/wave7/shiny_portraits/centiskorch.png": "e0104312a16e78bbef5cdb4c27e0f12ddff65976646818d84ca646af64c81096",
	"assets/wave7/shiny_portraits/ekans.png": "c6cfb5f32da25c9f77fc183400fd92f42b73529fe5ba033ebdb6449df0ee26bc",
	"assets/wave7/shiny_portraits/empoleon.png": "e8e2837b38f040acc9ea65fd65c503aeca0295cff8a79853e5c046c944b9897b",
	"assets/wave7/shiny_portraits/galvantula.png": "ac9383c80cbdc9496a960384be0e80dbd088204339852992a4c102eb67b163c4",
	"assets/wave7/shiny_portraits/hoothoot.png": "9fa4f0ea4974393506a1d4801048e4fe70749d55604d4bb60eb50a0746f04c65",
	"assets/wave7/shiny_portraits/joltik.png": "5122ae77328e4ecf77e552dde2224ac524c7de7bd3c616c5a7dc874fd28511bf",
	"assets/wave7/shiny_portraits/liepard.png": "ab72c9552737826575dd2a18f57c0066385cd8761666b01ded5fc76c5864f849",
	"assets/wave7/shiny_portraits/noctowl.png": "4d52c31e783df36af6b50400a20881faf9cd206da9bded3d34ea775686f1eaac",
	"assets/wave7/shiny_portraits/palossand.png": "b7635d5684b6a1c006c8339ab16d47ea901c239a81ed7815b0c153975351da66",
	"assets/wave7/shiny_portraits/piplup.png": "e93e4551872d89f56c86c4f20af4ab2bea95bc3c5b7fa78359a881ad44ee5211",
	"assets/wave7/shiny_portraits/polteageist.png": "a5230cdedfa3240b4ed7d867c8ae3e78f0a9bdf8eb28df4f8192538e895d857c",
	"assets/wave7/shiny_portraits/prinplup.png": "62ab1be208bf06f46e39eff7bf3995570ed4947ae496105175f4dfb977ea7315",
	"assets/wave7/shiny_portraits/purrloin.png": "8cf4bf06eced97befe3dc022c9348e863eb32bb81591062a250eb1352b8bf218",
	"assets/wave7/shiny_portraits/sandygast.png": "cabd2a431600828564189977ba670313d0dbc5b4dddd6f09bdf5b424c54ba5ef",
	"assets/wave7/shiny_portraits/sinistea.png": "b96ff2712c8dc5bf960cf510d258057da6350776eb22f7c8238f2e910f7f89b2",
	"assets/wave7/shiny_portraits/sizzlipede.png": "9b855e3200ca29e605151dadd878d98200c809e2e9875a9bafedcc47c8bf981c",
	"assets/wave7/shiny_portraits/yanma.png": "93c278666f54ae869952e1d325dbf6a16e75e388ab6c3de191cd51c850b9e890",
	"assets/wave7/shiny_portraits/yanmega.png": "4a5a5219e4ce68d2bccaa4eae08002f09c162550ae568597454ec6c159ca80a9",
	"assets/wave8/shiny_portraits/aipom.png": "48f56660a91d622d0995e537799b5f5d95c03eecad4302d9ce4de3eee052a2f3",
	"assets/wave8/shiny_portraits/ambipom.png": "733fc6179ac4d2451664178c71ed12bb8304f0c894ca5f451ce093977825113a",
	"assets/wave8/shiny_portraits/annihilape.png": "92a7ed4c093c162635ad74955b9e017d01bca274fc147b772c014c89ffa05956",
	"assets/wave8/shiny_portraits/bisharp.png": "88a9efacaac60c9a83359689c4af43b0648a6a09572f11cd294dd108146ea7d5",
	"assets/wave8/shiny_portraits/cyndaquil.png": "8727190739f9e23446234687619963cd08398a747c09573a82bbeb84bb93b3bf",
	"assets/wave8/shiny_portraits/drizzile.png": "a1e742437396a94a0c2f0d321b53f426109f906e2c8b2ee3641892dcf3324905",
	"assets/wave8/shiny_portraits/herdier.png": "a52b5b4e0460c4176f131d0e5ea88ef44aa90b3e8fd51dfbd806177949f9f022",
	"assets/wave8/shiny_portraits/inteleon.png": "98e902d923122eba726920103d15e972d80801416cfdb98bc677bd01fb12e9d7",
	"assets/wave8/shiny_portraits/kingambit.png": "c2f9e5432ca02ea5ceddd97e1670cf87befe63b9fdfc8ef4b0c3d2b11512d209",
	"assets/wave8/shiny_portraits/larvesta.png": "ab6b0a278e689635eb1bf5ff6aa2d1db28a01d7d6b8659cf9b91b4e5de5e37f2",
	"assets/wave8/shiny_portraits/lillipup.png": "60f5dd2c8cf6c2061154f6c51d65a295f53229782e2e77813e09061975bda0e7",
	"assets/wave8/shiny_portraits/linoone.png": "254689664998992a91dbbfc579a50aa6616f405b0f4a38ef560a4f07a1b7e6af",
	"assets/wave8/shiny_portraits/mankey.png": "0f350b1d0bea12f06e5124af409529dda45e3a14f701c797a41c175733ed9f0b",
	"assets/wave8/shiny_portraits/marshtomp.png": "b1ebba71c89973dd64ff623ba459b0b0e72aa86e5ba610df0c3778661b5dc17e",
	"assets/wave8/shiny_portraits/mudkip.png": "01bdc6e85a28b1861e86728974d58c311d5ab3b4761db06af2af1cbb1886aeb7",
	"assets/wave8/shiny_portraits/pawniard.png": "c2401ca0e25700114a950f9b5c420165ca7b830a7fd82edfb1879a923d615276",
	"assets/wave8/shiny_portraits/primeape.png": "96e7ffcd5f1c685bc8616d9d8f326cea0622e6325ba7a257c368673357aa3289",
	"assets/wave8/shiny_portraits/quilava.png": "63ca11ac2679fc45c21449a35b456a00784136ffb871fa3d626237007df3e2c4",
	"assets/wave8/shiny_portraits/raticate.png": "9dd79d284df9f2c1778c7413e068fa561dc8f43c60eed6c8c6908b4a15410333",
	"assets/wave8/shiny_portraits/rattata.png": "83390dddcb10b1b2aa4734cb12958f3865c1b281cbb62ab75a21e65ff5c7cf70",
	"assets/wave8/shiny_portraits/sobble.png": "d11102026e4d0e405f1071aa9ae3301360170184380c014a34016a363cdb9fc7",
	"assets/wave8/shiny_portraits/stoutland.png": "7c94343410a6a82d78bff0dc91248d32360dcb72066f3bae066a0cab0d38e548",
	"assets/wave8/shiny_portraits/swampert.png": "7429e6881823fb66e5fdeac73299895ae3479c690f82ff64b2ce154b4883eb9c",
	"assets/wave8/shiny_portraits/volcarona.png": "406adb010ce44fc3b09ed7f800875e115ff44ede9a6c137e711af3ae9612f5f8",
	"assets/wave8/shiny_portraits/zigzagoon.png": "d584a05d7bfc14f3e701d09b28804c7432cc0d6cd96031acc9ca340454b17910",
	"assets/wave9/shiny_portraits/bronzong.png": "1acc6417a9eed358c5fa460f0c4803af6107e1a55a075dfd47744a18998bac83",
	"assets/wave9/shiny_portraits/bronzor.png": "a29a8b98c30967a47ad5d6e750b24a2cb79b303356c311e221593b33797ab18c",
	"assets/wave9/shiny_portraits/dewott.png": "8003029b3e9c8ab88ca67b39843c2dd68aa5f925fecd25e1e234f14a85996d31",
	"assets/wave9/shiny_portraits/drifblim.png": "36afe0890cd3c9e499114a93568bda49efdf3b1d15e7912377d6a4595bd5c5ae",
	"assets/wave9/shiny_portraits/drifloon.png": "3afb23ab03fec2d7fe63bafc380e5a20c591c72ff5919045a1d1403a168c4329",
	"assets/wave9/shiny_portraits/gastrodon_west_sea.png": "065c10529b73bc8fad99358ab0ab2441dd94b9984b18f088d1236823d213e437",
	"assets/wave9/shiny_portraits/goldeen.png": "45b2a04ef35101a4deb8314513eb8d81c23224502976359af6c5418041c0fd16",
	"assets/wave9/shiny_portraits/hariyama.png": "4303a3f2a81fe344b3438a8ecd4a042858c043a1cd8028a90a0c711d4000b8b0",
	"assets/wave9/shiny_portraits/makuhita.png": "bcbdd36ccf49fa937cdf126debe78bd600091cfee929088f6c020438b2db6cd0",
	"assets/wave9/shiny_portraits/nuzleaf.png": "1e63383e7e373fbc88f32bc1ecbb66c1192d7a7fc122c33f763f1614d92f7c4d",
	"assets/wave9/shiny_portraits/oshawott.png": "08cc34b5e9b0385fa3c863fce01525be35fb1d5dfbb44e083303eacbb6602496",
	"assets/wave9/shiny_portraits/quagsire.png": "e977e3dd2eedb96030dd83ace8a16497545a68927dd10ccfe1bd1af19d783753",
	"assets/wave9/shiny_portraits/seaking.png": "ad1af21d24de06548e3abd43436949374c2af392604e792306e4dfd465df7415",
	"assets/wave9/shiny_portraits/seedot.png": "284b3a50a4f41f2887c5d113b188f142726e8be53ebdf73d376e546f2fa1ec3b",
	"assets/wave9/shiny_portraits/shellos_west_sea.png": "4e0de1ffe4dda1a755357b7de9f02e19178041e78379d3eeb2c8fc04fca5e598",
	"assets/wave9/shiny_portraits/shiftry.png": "3d17056b5e0c50680e5c6026c49f7ebc159a60d620b49a6d27f42f35db4fdd01",
	"assets/wave9/shiny_portraits/toxel.png": "186193303885dc1cd270002a55fa1a23f247e08b55d97fe9ae4b8f294c1459d9",
	"assets/wave9/shiny_portraits/toxtricity.png": "47ce7e9816d993f50b45da333ca6afb21ddacaa6149efaecabd18ff6da31617d",
	"assets/wave9/shiny_portraits/tyrantrum.png": "c1bcc45dcaa3ccafff6514def28a7b770606725dc1bbe5e7003437cb3d0176dd",
	"assets/wave9/shiny_portraits/tyrunt.png": "ba191331c40a15e934131dd50fdab20af7888e6c7efca201dd2b180c6feed537",
	"assets/wave9/shiny_portraits/wooper.png": "a3ffec9fc18f2d0746079e84795d47a33c9d054d0f85604383b73feb11556662",
	"assets/weather/CREDITS.md": "029cba6431f28412ce256a9b9d51b619be18a1f3a45b9e125d944103d5dc8187",
	"data/BOTS_CREDITS.md": "0c2f08978eb613f866f9e3fc85080664a65f324c98308b226323c5dd5faf9187",
	"data/abilities_wave10/config.json": "b64dfa9224d77edb650d4ef4bbbe372564b62464aeb4dc64cff876ffd23376f3",
	"data/abilities_wave11/config.json": "9cc512546709851252889bc2e554846665078b8789e025a7187a00d001623a37",
	"data/abilities_wave12/config.json": "fe642277b15559e8c4ca02e35d0a132e7e97c98d27712c3bc5ba41a873e89866",
	"data/abilities_wave4/config.json": "de75d230d77adb398b82e066a940fa91c3882bf554fcac9277e9e8b51e1bfc50",
	"data/abilities_wave5/config.json": "d89d1f4abd058cf054d0d8d45839bd6429894f8b71ce1df4269b32dd95ba5e32",
	"data/abilities_wave6/config.json": "72a17541d4c4f2148199251d03c319499c3c96ea2e1b2c3e3a648bc56c4691f7",
	"data/abilities_wave7/config.json": "c3f0c47e54d35e79f28e9bcd745022c07dfe73bfd3d03f287f5c8a0f1b769828",
	"data/abilities_wave8/config.json": "f491621efbcedff8691682c286ba12bdb96d672e11423cab8dff4be2b6663cca",
	"data/abilities_wave9/config.json": "7a90c70027f9370cb705f8282c6205eba56c86ba2ee60271eafc57add5cce58a",
	"data/ability_gaps.md": "5a78d62360b199c9194cd2d2b4235f220f946e42ad206cae3ead7250c44bffc7",
	"data/additional_picks.json": "0edcb1327df0f642dc606cb7b6b0c5cdc6fbb80813c0aebe338dd19fdd827641",
	"data/after_game/config.json": "5e71e81d5dbc0402621f5156b3929ae8ccf17e5110df903ebf1e00f93fd61b50",
	"data/alt_forms/config.json": "9ca00371ee47c87b153126a7a3d95cc10cc89e3dbfedbb7a3f49ff9feb3eaf34",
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
	"data/roster_wave10/shiny.json": "ef25b43f970bd21163e90662105a16d331cbfe0123e3829e486903a38331dc46",
	"data/roster_wave10/wave10.json": "2174733c0d8177a31ba94465c25aca713b59e8fba174d451a666d9d9240f5a1c",
	"data/roster_wave11/shiny.json": "3d5dee58381de6bee601f1fc59da789855dc632cf261c324a6815a99f28ff944",
	"data/roster_wave11/wave11.json": "497e6eb53e408e19b7385748e5cff118ff9bc68c46ecdbc3deffcaca28e38969",
	"data/roster_wave12/shiny.json": "077ef420395195b128c7e9b6ca3fb56aead62f079715ab6b531c32661b6f8d19",
	"data/roster_wave12/wave12.json": "76c0a1aa1cad89107caaf7f526a8e728f9ed0e703e656cdc5caef51e3e9d3604",
	"data/roster_wave3/wave3.json": "7ed37d6be71113c6c12fc90dd04920bd9acf6f1d27e2f198c0e092589fcb4566",
	"data/roster_wave4/wave4.json": "b6bdc6851677a5bce521289fc812e53a572ca4c0ce66b10a17d9f92e2116a48c",
	"data/roster_wave5/wave5.json": "02b78596ffe44eb338085cc2a43cba63872b0be57e983015b95f0a3a7bdce2c8",
	"data/roster_wave6/wave6.json": "283386bf606183ce0eaf19833023d00964070330bf4b73002608b5e1ee78dde4",
	"data/roster_wave7/shiny.json": "6bc5f78cc082712fbd90fe97d21a5bb33513ffb54885b2dae37022d8d86b3d24",
	"data/roster_wave7/wave7.json": "4cceb07a30446544c34609af97b028c343e2123bd35312d7b2dd19fc4b5452ad",
	"data/roster_wave8/shiny.json": "9e47c7dfc033547e30c192c08d30592b3e7d5f3cd1af305442eaf8e4936751b6",
	"data/roster_wave8/wave8.json": "e25b7dcb0816daac4bf4b5dce1f048b815de89d352c37ed11e538cce41618474",
	"data/roster_wave9/shiny.json": "2e3efa11fdaf29d54445b167a7005f9113bb7076426fd6b940c03b74ae1f6a6b",
	"data/roster_wave9/wave9.json": "abccc5c22cc0c39beb75a5c9c9ac60286176aca34d027032d4fe5d0523cb34a1",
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
	"scripts/abilities_wave10_data.gd": "a966df02a7205b2140ae7db1bd3c3a65ab5fcc9b060e7346558a0f7b9361afb2",
	"scripts/abilities_wave10_detail.gd": "11c25ef4c2e02063a434807b71e4595dc5559c4580401710838f0e5ba4808705",
	"scripts/abilities_wave10_engine.gd": "738725d21ca86126c0b5b1882ae49b927a2b54cc99ec53019ee5d9c8a14cac4d",
	"scripts/abilities_wave11_data.gd": "ceec3c908b4d4b99be000437df3257174c81e3b1b03c16fc0fcd07c3cc98dd75",
	"scripts/abilities_wave11_detail.gd": "7fc89e7faf9d80e08a598f2ed9cc5dd7576ba5b1c5acab34121415da1974c41a",
	"scripts/abilities_wave11_engine.gd": "34bd15c9032a61a82adbdce2af5bea6ccbb28e3f3da24924d88fdaace4174d8c",
	"scripts/abilities_wave4_data.gd": "1a1aa315dc56112acfa37ec1bebf04249b8ddb87c32aac21ad051d8fd114d683",
	"scripts/abilities_wave4_detail.gd": "9512dc469af873fd0e4c77e5a7ed814531cbd09a19e8e371b5acf0d2577ed15e",
	"scripts/abilities_wave4_engine.gd": "9931fefc33ba1c0616a7b3bba16ef69087ce85ca9d532bba42e547eed29eaf36",
	"scripts/abilities_wave5_data.gd": "61621e1f4d461790d9109be4812af33a3b706d52e3036cee1dab0217a9698b5c",
	"scripts/abilities_wave5_detail.gd": "f12d301c5d740c1116aaac389adc9ddc7b55e88f307a944104a4192445207888",
	"scripts/abilities_wave5_engine.gd": "cdc54b6621435a2599b6d34e0574fb2b579761fc4dacb5b4e11f8ecf7d7bca59",
	"scripts/abilities_wave6_data.gd": "8a86bc2c2f87356ff61f5899191bd9653788e750590d91cfcafdf478669134e7",
	"scripts/abilities_wave6_detail.gd": "44e2f30ce508649da03880aac3c868615061520b8e220b2345912276fb124cff",
	"scripts/abilities_wave6_engine.gd": "75bda5c313ba0dd4220374211684600f1c36e51331ad95b31b345ccb90e86c9b",
	"scripts/abilities_wave7_data.gd": "ac9ee8b798d99a899e9182fa2aa3b2aeda4334091c020cb388fd205b88328d02",
	"scripts/abilities_wave7_detail.gd": "fd8a00b8fed938bed678df2c08dab1c1a9b8c0ad6a177c7467f58e55e0061949",
	"scripts/abilities_wave7_engine.gd": "3b6a022cfc999b597280aaa20f97c3d8b7e09191c621242a8f98abf4e5a2a274",
	"scripts/abilities_wave8_data.gd": "66b20218ce99004c4b88e30e8e26f5edb0902eb6ed8ebad83a23f5bf4cbf16b4",
	"scripts/abilities_wave8_detail.gd": "dd612ea943983ab8e219faa1fc8514e05bd5505405dbf04a6e3c1e298da79f25",
	"scripts/abilities_wave8_engine.gd": "5b8fcc3efc7437bac1d87db83a53b449b14eed2af72432224d3735e3db2fe23c",
	"scripts/abilities_wave9_data.gd": "5caa65ddb4c91ebec1fb134592cf7cd06ba6dd9ece75aa187fc13d785aa1b1a1",
	"scripts/abilities_wave9_detail.gd": "4ee93b0f82f976d691cb12182d671968f7d537fc8716100352350af98fcb454a",
	"scripts/abilities_wave9_engine.gd": "693945bc2c759987b256dadd5936d59abb05e1a17b243b80bb81a63bcc3cb92e",
	"scripts/additional_picks_badge.gd": "9d6055f9ca45acfaee7d8c7c9a1c6b149a295fd2da29036396c8b15e2c324c50",
	"scripts/additional_picks_data.gd": "0b30b956b2c21593cefe202738882423296effdeecf8a423d97c760a23d034b3",
	"scripts/additional_picks_layout.gd": "6c6e29bc9ac3a05f0e49da523ec3f5baea75fc40377ac8939a2f84f3587d235e",
	"scripts/additional_picks_model.gd": "b611848714c9d8dfd4125ceb3a7c1cd92437d713b5fcd06025c18b1b9e62c492",
	"scripts/additional_picks_panel.gd": "43b4d625cfad0f62304999b30f35e3c080accb6449cba4021c4ad5ba38e36dd7",
	"scripts/after_game_data.gd": "4d7005ac3b99b0fc50a7528964e82a934b53bd78376a87da98e54216206d577a",
	"scripts/after_game_layout.gd": "06cba64e1f970fa33f23c37346ecdea6de8cbd25ca790c9d486b2fd16778df5d",
	"scripts/after_game_model.gd": "14062eafddaa018a7066c0964c2a058614915f8557a63f13213c8cd605399920",
	"scripts/after_game_panel.gd": "1ec6eabc95829eeba2482148592aef078bd4e86636c7b8e60642edaa1fb466a6",
	"scripts/alt_forms_data.gd": "86028cbe8aa4d6bad25dd4619bb4f4eccdb25789bf7c6fa33b65e82284e8ae66",
	"scripts/alt_forms_layout.gd": "0d8b2ea7636e457b12934d7cc9e5380aefb8c5e16dce58c129a3be3a6cc0305f",
	"scripts/alt_forms_model.gd": "64f9ab0ff4471c25c5d11fe0435d639427a6144d58c6d6bdd4f4c72879763c14",
	"scripts/alt_forms_overlay.gd": "9cdcda9929f09022bcbde9761392b9aee4ad80944441be8fc77e369395167de9",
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
	"scripts/combat_model.gd": "9984832935a39c8f01045691bc5c03d519c8066d72c7e94aae3bfcdf394bba94",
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
	"scripts/main.gd": "0f0a7a9fc45154c40c764c5c20fc5483375118b0cac8f21d92eeaf3602950946",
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
	"scripts/synergy_s5_data.gd": "26a70d594aacbae9cabc26062a94b505f40627b6dab6c7209ab1f7a0d53220c4",
	"scripts/synergy_s5_layout.gd": "5f9051f54ee9a50c907ee38f530a9fcbc686b02e110eae7ec6b036203603cef7",
	"scripts/synergy_s5_model.gd": "f91bcba8a92fffe32c8f3b8c339270ca50de1f79d0e4e67a539775636090be64",
	"scripts/synergy_s5_overlay.gd": "e060fca5642086de018936f011679d7d56d1378b1f88392fb87a0c9d950ad159",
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
	"tests/test_additional_picks.gd": "18654a7dbab4f6918f52ef5dec7f311fa9589b92795e48e28d72fde3325a92c0",
	"tests/test_after_game.gd": "021c4c06c01d6f1bfd1849285b5d64a8b4a3ac1503f0bdd00b6567968bc40af0",
	"tests/test_alt_forms.gd": "e7599092e17960d7d9b251b6a30e8a5adf54ad231391ce00c005d5bfd28381d9",
	"tests/test_area.gd": "e14f12924b500c04fd08b64be27f2e9d6f9fc6f7b9ffb9db71663b07e665c1d5",
	"tests/test_berries.gd": "d5d96ef4b3e91458dceadcfe234e1dc6abf72f00fd348fd64e6b7abc77aa12e0",
	"tests/test_board.gd": "1fbf2d00428c8621351f169e478ccd5fae37776957ef6aacd81cfda8b2d81d4c",
	"tests/test_board_grid.gd": "cbf5cbe54ac02b60af63a9de46e83ca5ebf292f2077526526d7d2db2944ece2b",
	"tests/test_bot_editor.gd": "9bb30ae6e42a2d27aa443b202ad32bb3d522e3562a46596c83c97b8194320ef0",
	"tests/test_bots.gd": "245ada2f944c2dd53fddeefc130ab9ed628f289bfa8632257872be7743fe1b95",
	"tests/test_bots_v2.gd": "0f8196e3b966c2a509efe57a2f189aee174a1566547ae8190f128de621b213d0",
	"tests/test_carousel.gd": "89bfcc7cbfa75f653c0c04f0e879a84b27223d6232a8b0176f5f2bdd8840420d",
	"tests/test_combat.gd": "c8c7833daae801acf79c1d530d3942644e2f76d5449da10fefecf0362e8b95a1",
	"tests/test_combat_rules.gd": "cb542f42a31bbc6fe240511a5b40ae83bfb9f45bf3ba434495006fbd1c0df951",
	"tests/test_directions8.gd": "88c85bf493c51290bed31b9b1e91613b7286572696ec4e5c9bd77f7281c014d6",
	"tests/test_dps_meter.gd": "be14e4de3ce02547c2f93682944beb61cdf1c921a9bd658da094d35ebdb77493",
	"tests/test_eggs.gd": "790cf1f5ce767cb2526b9782ae45e78a9d09a8f72bd3e1e785477dad3f3e6a5c",
	"tests/test_emera.gd": "0a7185f00768bce5e5930a31c7666f850cde7f932ec9450bb86c4f81e7045d8e",
	"tests/test_evolutions.gd": "caf9e63cd8a35564e82ed113ac5bcefaf01db07be3a6c8e6fd5fc94dfb0f5279",
	"tests/test_item_effects.gd": "0ec4bbc04f31bfe46937b50b2d057a80866ee28c104de38332ab836b32b0d3af",
	"tests/test_items.gd": "14f4ea23f269c3a833d684726baff25746837068cc14c15bb4e73805dbb7f8e8",
	"tests/test_layout.gd": "0b24b6e3ddea95c4be0ec6d2a87f26b039242f37697198ca73f3f599426c6021",
	"tests/test_local_save.gd": "c4d5cf6cbda7b950424e1906b6723d6b4aeeb8934613eaa4adf54253ba21d640",
	"tests/test_merge.gd": "432c3b2a52454444d060dbc944b65d3428df9c08d45fa4c1f55480978558d440",
	"tests/test_movement_anim.gd": "90abf8f2e4b09e0b97552b84d879647192b18ffb69f283171ed94f42d46d438d",
	"tests/test_offline_menu.gd": "3026eadad5bfd75b4108ca11458b827ee4e44a16e283d8127af8fa7d9f4b09bd",
	"tests/test_pause_menu.gd": "e76de2efac10e1d754526c6f5efd697b3c14083dfcd49f34f270d4bb6b9f53ca",
	"tests/test_polish2.gd": "04006f6865bf1c2201aac1336765a21756e9e63d4a88ceb91c6474fa8b6fda7f",
	"tests/test_polish3.gd": "4b5142560fe3b4f843e3e0ed4a594c34d3ad5d3524f823df0b502fa47419c389",
	"tests/test_pve.gd": "d3f083be645fdce8c5a0bd37b1590af6d19974683d3f27063ab67bef2062daa5",
	"tests/test_roster_evolve.gd": "3671d31ca16f51d09c3eb74539e352766b26320598cb4029d5b65346a04f7d90",
	"tests/test_roster_wave1.gd": "c074f23ff682592fb0104975477341709bca6158ebb26f06c467250a8141c0e0",
	"tests/test_roster_wave10.gd": "862d01975d261dee802e8102d2cc772c9d16832c92494de1cd41e29ec7d9ae52",
	"tests/test_roster_wave11.gd": "aa9753ce721f77630517662d960decf6e89f6c452ed54333cee095f1c00dbda0",
	"tests/test_roster_wave2.gd": "43d87b9139e52208e4d5fb8f1e8e5039e73679f822d608740e1b18fd6b499508",
	"tests/test_roster_wave3.gd": "a02b3b986263ff57c2dad7fd49fcb04011a1feeb6235d0d0b1fc9773d4081505",
	"tests/test_roster_wave4.gd": "fdfc1588f39264d8cf77edc3ecdfa50227c2fdab4a9194dd5122321a634e8576",
	"tests/test_roster_wave5.gd": "8ce935498d3d55a5322d028a63565a6a907db521e1a4f58ed929f1ae92a61b65",
	"tests/test_roster_wave6.gd": "383fa43e7307d8b1a1650fea969c15babf2b6bfc0ee171e871954b727b72516c",
	"tests/test_roster_wave7.gd": "375e9d0ea0d54f3035adaa790cd29cc90d8cb50d1296de3ecb188c6caea7562d",
	"tests/test_roster_wave8.gd": "aa9d78b71b170ae9a09d766f5e4e23653f0e686e61e7a0efbf8a8ca3b12b68a3",
	"tests/test_roster_wave9.gd": "b33b383b38c250a71738307c0f6d62b31725ef893ea17baa2ea1e518acbe3316",
	"tests/test_shop.gd": "eecc3b405fff51ae2ef0ce475c15104a999904a06f8ff77e8a56a98bd6e944a4",
	"tests/test_side_mechanics.gd": "c86f4d687e5e6833b5e66620df1a824cf9627e5a8fbcf1f1a3a43f091b961d0c",
	"tests/test_special_rules.gd": "f635416219391c2685d38bfe4d782ff1a343290a4228a426d81091069610071f",
	"tests/test_stage_audio.gd": "22d4f682e8ccffcf9fbac8146cc72e77e2da913de66d10ee47d711866713b97d",
	"tests/test_synergy.gd": "3cbbfcfdcffc4aa0486a0fd62a95d9e8538ecd66ba8e3af6f6eaa94184d185b4",
	"tests/test_synergy_s2.gd": "4d5806a0404637e50adec5cd8e83c49e89fc8d36605de1a333d92d79b9794b47",
	"tests/test_synergy_s3.gd": "1bdc9c9bbd3953840634e727839b951a235bed5d14196bcfdcaeced5fd09d1e4",
	"tests/test_synergy_s4.gd": "09a3367c364a69cad4f1a88e4b2067912ee23608870d15540b85a364b90ddb37",
	"tests/test_synergy_s5.gd": "3d9555da9ecfa2857227f5c49051c4745c87b253e8e0bcb6e3a46ce752d146fe",
	"tests/test_synergy_tooltip.gd": "2b1807174489c1682fc1330a39e2ee9a49e5140108d689405578cda9f1839faa",
	"tests/test_team_planner.gd": "1acc59ab44e6ce3e47cd8291ec7422edd44a14ddd4a187ad155797f647ba515d",
	"tests/test_timers.gd": "5b9c1c111a3688bc58fed391c0149e7fd35b00f55588c37cd6d908cc47d46b39",
	"tests/test_town_encounters.gd": "b42fae2a07998197cbd4f9d417e653ec5b27d7948308a630e2277e0faca724d0",
	"tests/test_ui_polish.gd": "5479fc89b721f02d5a51547cbb8c2fa60c7ecaf736e560ea0d1b4cdf4b5a6f4c",
	"tests/test_unique_u1.gd": "4b13d29c468e8e1f60aea142a3dab3f0f7d14af2a521797478609ce931e1881e",
	"tests/test_unit_detail.gd": "acf256a9b8a659c658446da91f8bab4a7b3ac353eb9d6320d84b3d5b669932d1",
	"tests/test_weather.gd": "113e1cd2cca3078a33e1bddc3aa926b8ea6e2fc3c222e1f624eb972383c33566",
	"tools/after_game_reference.gd": "90a5ac0dd24869f6be6f9bcaaef5d965afd47c0aa9217d5137c373938b9305e7",
	"tools/alt_forms_reference.gd": "7ad15e21f1c1b0183bf100d1ea4ad5353d05c67a4ea0ab5711f29858c3e988c2",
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
	"tools/roster_wave10_reference.gd": "76e819732258780007ca42070518cf0d119dac2a030faaacc89cbf4b6038b396",
	"tools/roster_wave11_reference.gd": "13c04342e6de2bb91169896977088302c9cc956c7719ee1b424fb2d053877d70",
	"tools/roster_wave12_reference.gd": "64b4e403c76faea34b9408cdd538d49900cb7344615a47e5b275e90c3ad47ef5",
	"tools/roster_wave3_reference.gd": "1d63c3e96f923ffdc84f1ea422fd5ae998191871d64fd21bc9a4fd7e0bfcfbad",
	"tools/roster_wave4_reference.gd": "06448fc744507a5c6d60864d739a10fbf2ce9bb4c956f5fd42815c793345fc29",
	"tools/roster_wave5_reference.gd": "f1754bb016106a79025c8ff3397c239ca280ce80691d8d43cbdc641c3b04bb42",
	"tools/roster_wave6_reference.gd": "d065d02ae9b18a46171dda11f5167ba22562a85519836090a30cb92ae7192adf",
	"tools/roster_wave7_reference.gd": "a3fb5a72443398033079d98eeb1410f66afe4dbc4dc847cc22e651d808316332",
	"tools/roster_wave8_reference.gd": "a13532bda6f4d146a8446a444998322c33807403cdb0e19b5d964f573754c09c",
	"tools/roster_wave9_reference.gd": "8b17ef6b5eb7ff29d8a7c11b45d3907cfcde09ee370ea800d22bf907b9b23223",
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
	"assets/pokemon": [973, "bc9fe7303bc394d839dfd78fdac3ef421b462a588e78c0b6c888357e6c5caee1"],
	"assets/pokemon/anim/abomasnow": [60, "da684dc1b9a365b31e7301ada534df06f266f24c2ccc2f8ebc4f073fbe921492"],
	"assets/pokemon/anim/abra": [62, "c0bd51c569811558e043022ef413d63121e66f4982ab3707e11604d99693045a"],
	"assets/pokemon/anim/absol": [56, "87785642aa22d3bcd81e05f2edf7f122ec8bdc6e57e369b6a9ce1f535902ec41"],
	"assets/pokemon/anim/aegislash": [74, "7638a2ca66dd23f0d3918b6620d79585586a88c80e2f60e6f8b0f7b8ce653ff6"],
	"assets/pokemon/anim/aerodactyl": [60, "d6f7e0e978732aa491617efca50654c876041c2d2156a0f82a534013fdc5e36a"],
	"assets/pokemon/anim/aggron": [72, "2cb0c488f9ce22dbbd26d84b81297854fea34b749f57163f27a071bcfa16eed9"],
	"assets/pokemon/anim/aipom": [60, "ac3a04af2d9c0bdd783e26ae4b36f82b690316fa349e4ba9ed0d8927d0101a18"],
	"assets/pokemon/anim/alakazam": [52, "83c9a0854c87a78c81d7c985242694c8e1ea4aea8d6a2b7541f239b242f76dd5"],
	"assets/pokemon/anim/ambipom": [78, "c00baf3a5643eb962250e0d2e605f560dd165062c5fb59eb598f38a5587782ef"],
	"assets/pokemon/anim/ampharos": [52, "1ec378cf1215cccef6508decb1637d003d97e35944a4da16dbadf6554004c521"],
	"assets/pokemon/anim/annihilape": [56, "78df311a7e942cb53ec51744231ba2ced02d4afc4545ca21bdf42c00b5252f49"],
	"assets/pokemon/anim/anorith": [66, "02740d62c41e40fe4a7b3c743981fbd4726be45968860c755738113baa88f76c"],
	"assets/pokemon/anim/arbok": [58, "0df8b27e1596ed7b244cd110745181afd8e52af0c41fa00e063b3dced0f13a88"],
	"assets/pokemon/anim/arcanine": [58, "eaa2f0e86e891987e14371b796b7794f5702e6e07880410e395cf4e9d0c4e90a"],
	"assets/pokemon/anim/arctibax": [58, "53fde02431d92d3d999aebc2392c52c940f3f5c71ef08edffb784f1c204a1fa0"],
	"assets/pokemon/anim/ariados": [60, "9126ca4430f68f650943262d3e7703556a3677c8d0b88ced334dda55c35f1106"],
	"assets/pokemon/anim/armaldo": [56, "5aa92019efd01deb30ca3ebea084efdd79e419ab37cc33ede90c45f2b8d79479"],
	"assets/pokemon/anim/aron": [48, "7c10df22fe568f13ecc75af65ead1309afe3403b08e61b31cc6cd416a84ec410"],
	"assets/pokemon/anim/azumarill": [62, "75f2881f2c3ab96da9a8228a9f1dc06fb5ddafc7a3f3e047a22acd251bc23760"],
	"assets/pokemon/anim/azurill": [52, "f6180b8746c7722dac7809a42c14c2ebfc216d7a475f3119ded494c3bee731da"],
	"assets/pokemon/anim/bagon": [50, "f63394b2654d4a81202764583b525fac4a3222ee2008a21ef1429857f98289ea"],
	"assets/pokemon/anim/bastiodon": [58, "993e23743e7394cf9e7dfb7c3fa4ac10ea11bdbdc0a4549caa810ab20a42e8a1"],
	"assets/pokemon/anim/baxcalibur": [54, "c4000857a6e6bc010c1ae0dc3d6e02d25197b5853d25b7133fb59e5bf5b44dfd"],
	"assets/pokemon/anim/beedrill": [72, "18469548b0a2f14975b13db2bbd934d773a663f4c764fa0baba1fb2bf569bb2d"],
	"assets/pokemon/anim/beldum": [70, "5aa7a4eab716c8e7697cd7a268e1444b6c619100f364e689c59858b9497694e4"],
	"assets/pokemon/anim/bibarel": [54, "3e095114770dded6bca57675d931600c70c05f7b1a3a8b008ecbb44731b6c98d"],
	"assets/pokemon/anim/bidoof": [48, "b85f8d05d6812002d4cc2a9c82a9984c19561cdd741d2056c516eda990c68147"],
	"assets/pokemon/anim/bisharp": [62, "31356b7cb1266ce27388a750a36ce5a936b94538d6efc52faab18ef42c30023b"],
	"assets/pokemon/anim/blastoise": [54, "250995b19bac35709fa016fbf669b19d38c45db2b1444241c43f9e6cef05205b"],
	"assets/pokemon/anim/blaziken": [66, "99f1c7900289b853a219e3cc0fe271aada27e3109e299f289be58c09545c9d80"],
	"assets/pokemon/anim/blipbug": [60, "eab340440cf06cda792498eea0c0782304d25c4ce7fc59f5e3593542fea15543"],
	"assets/pokemon/anim/blissey": [62, "ba0ebd6e2a934bce7b0085bbcf62a9d49e090d8d73480c11a4ed528d89aacc5f"],
	"assets/pokemon/anim/boldore": [46, "7ae3560e7dab1694f4c244aea8bd08d9cdc35eaa9ca8197704fa65dbe9c0ff57"],
	"assets/pokemon/anim/bounsweet": [56, "91db6f68f039934c1cc74c8eb33a5de20a2c502a3c825c25a630043e0c5d8ca1"],
	"assets/pokemon/anim/braviary": [64, "6f1508e4c7f1d950de7668430cb1d75da0dd79321ed675042a2b13ca0718c73f"],
	"assets/pokemon/anim/bronzong": [72, "5cb4d8735b38e2bcbc5fe9e16940fa95d97cc4a44eeaac60ea8c748faceeace7"],
	"assets/pokemon/anim/bronzor": [72, "ab05acd2d2ae58db06c7d787766332d8454f47790bf7bf2ec3621cde0b474b4b"],
	"assets/pokemon/anim/bruxish": [70, "1656b8f2af94a5cd2e7d28f2e0a4e96edbf07233916c6c22ff2a2e9a78511477"],
	"assets/pokemon/anim/budew": [58, "0e0e906e5fa9cab04c6aa768ddc64d50d7d60bba385fde120467af279082b836"],
	"assets/pokemon/anim/bulbasaur": [46, "26c310018168b636161f74b40fb5068219e375a2b88b4f3945f24231a0625778"],
	"assets/pokemon/anim/butterfree": [84, "9cfd2a0405bc94fd6f46dadfbb4f10b11dde16dcc5865d10384e17991a0f347c"],
	"assets/pokemon/anim/carnivine": [70, "f2c0aba939c1641efe5891dd709d23097108fde2f5214c3abd6feaadde254036"],
	"assets/pokemon/anim/caterpie": [44, "21149e6560d72f98e41673c186cb783fc12a41552ed20a4320401d3ea8ad6a1a"],
	"assets/pokemon/anim/centiskorch": [56, "29bad16dd850eb43956df6bb361757a7dd255f0cb2fd23790f31f8508ef4f0d4"],
	"assets/pokemon/anim/cetitan": [46, "7e67cbdd7761f5148a6aab49408ce90c1d8b1919017027403a5ff0e59c3fa24b"],
	"assets/pokemon/anim/cetoddle": [72, "76779c191b63c7e2addf19a23edce1c13b4e06d1fc8dbc1dd2d9cdeafbb9a520"],
	"assets/pokemon/anim/chandelure": [64, "14e8791bdb0e505634ebb598ea45a6382c07ac6065ad9fc8581ae975dfe32098"],
	"assets/pokemon/anim/chansey": [54, "5e2050ccbeed8d37300844475e003bea181348b87bdf162a817b14f21014f22d"],
	"assets/pokemon/anim/charizard": [56, "e9f7e32ed0ac662e418218c18902b6dbcf5be1f714e9fcda371332bde54a58da"],
	"assets/pokemon/anim/charmander": [48, "b4a3a0088f41f49535752808b14abcccd5c2230aa45cc75cdd4d6c03e0525a97"],
	"assets/pokemon/anim/charmeleon": [52, "0b4cb84dcc775a33bd21f617cfff06b2751b2d352d29add5ee910ee602f4a0a4"],
	"assets/pokemon/anim/chesnaught": [54, "e2a89cc20c6c3683547eeedfb73ec61365b3bfdf3d9e0dbf9a01df5d245d7d1d"],
	"assets/pokemon/anim/chespin": [54, "35a670f2451751f87dd6d3df976d465299d41c7a4427809c71442b71c1cf858e"],
	"assets/pokemon/anim/cloyster": [50, "52324cddea706b99cbd2df0e08cc7a6c38e2543a2fdf0e0513213580baa2964a"],
	"assets/pokemon/anim/combusken": [54, "60b2c567aaa68751dabb03d11421b1c94e0c4fb075d82190846384816a7754bb"],
	"assets/pokemon/anim/conkeldurr": [58, "7ae05be0899a1825bae1d88801f3e634170f9971967b6a2bab8d5b3d044201fa"],
	"assets/pokemon/anim/corviknight": [68, "b30ed31a2b01cd1eaa4a9970b4993078268ba1a2f39491a81aabbbf26930b236"],
	"assets/pokemon/anim/corvisquire": [66, "df8d3a7853732dbf960836da24e4a7c8d3e7ea06d3ed272f79e4a25165a03f2a"],
	"assets/pokemon/anim/crabominable": [56, "0b296bb3cd1a7247eab9affac8ac1cdbf98d4c1dd2c51aa8ff73a3b8edc52d97"],
	"assets/pokemon/anim/crabrawler": [56, "0d384c90e33f09b2bac09ad51f3341a3d84e5c4e49b6eaa56daf25e210a005db"],
	"assets/pokemon/anim/cranidos": [60, "3393b39e7e2eedbff923d9f279ff7dd5a8d47940e7d27891458b8ede4c92482d"],
	"assets/pokemon/anim/crobat": [64, "fccf5ab6cf570279d631d177e6593f2b0e7b064205e9f6abbd630725812b3deb"],
	"assets/pokemon/anim/crocalor": [52, "208ab6c562e630a4321dd247594168524f681457a08004dfefa58e4b85912184"],
	"assets/pokemon/anim/cutiefly": [60, "a39c97e01c03a3cd23882203436b41ccd4a4400ad18be5e499961af9e957835c"],
	"assets/pokemon/anim/cyndaquil": [48, "528839d80b81fca32a30c5e2e0497a4be61b6ee419932c891a99952627783a96"],
	"assets/pokemon/anim/darmanitan": [60, "4c2d5a0539c7ca4041dac3448b586dc325e68d8835872116927fdc19ba2cfedd"],
	"assets/pokemon/anim/darumaka": [56, "7c6dbfc19886c18c7c0cf3cb443c5d22d9203626f46ed91b71595fde35713669"],
	"assets/pokemon/anim/deino": [52, "294e76d2c6dc2e5ea6150d501677f45dd8d70e2512a18f8d806e1b5afb5ab28b"],
	"assets/pokemon/anim/dewott": [46, "2087fb0334d1c5a1c18f703a6ce99a260d298e686b403e6498bc3a064f9908dd"],
	"assets/pokemon/anim/dodrio": [70, "6bea9ffe9268b4a7912da30b56c50c67c505fef7b4911ebc570783d5dac6b5f2"],
	"assets/pokemon/anim/doduo": [70, "23f0058a05b76a24cc2b8a8fff68c098c2ea0f634da5e18f31cd955eed2df915"],
	"assets/pokemon/anim/donphan": [40, "c1ef8234b82dec68f7680f0c71e985be8c5dafd798b9161ec9c619179acf13dc"],
	"assets/pokemon/anim/dottler": [58, "2be3f240f2b51cd11c763fdfc38d0d26ba4a1043d7bdf6f39159859ba1ba4272"],
	"assets/pokemon/anim/doublade": [60, "957887a75b397c31e86ca536ade9505067f5c6572f83b370668ee931854977d5"],
	"assets/pokemon/anim/drifblim": [80, "160c912525a3d627034d069a67fffcb7fdf2829957b6363c918bd7483a444430"],
	"assets/pokemon/anim/drifloon": [58, "3a6fcc39f9d27c8853f1c87dec6241ffd9ad7296060fa32a4a972f460551af7b"],
	"assets/pokemon/anim/drizzile": [50, "81a07524b3e45d070f30a8de89b4520343748e5660530d31ea4357f8f1418740"],
	"assets/pokemon/anim/drowzee": [54, "b89ddd416c0dee49dde52ee82b2558bff7b4efdbc3df3899dcafb3d2d5c43c7c"],
	"assets/pokemon/anim/duosion": [68, "4563f21a19d7c7a9bd7a6ed8e510011f6e12e6b5b18a6cd85b524c7dc16c9c2a"],
	"assets/pokemon/anim/dusclops": [50, "0f345820ca27647e58a6e1a135558ed725da148d3562803c707ae03d3d023e34"],
	"assets/pokemon/anim/dusknoir": [48, "e315c76d3e2c50361c6c3eaa198966e123409dee1648dc62909e497e7964b853"],
	"assets/pokemon/anim/duskull": [68, "63993fe97be15004b8d4e1671e2f307bbf133ae512249c1da95ae2e07404b1e3"],
	"assets/pokemon/anim/eevee": [54, "1adb7d67017b8aa55843701900abcb4afb19da1687b8963bc95b1a2f66291473"],
	"assets/pokemon/anim/ekans": [60, "c6029c25d9fb244fb899a7e930c071c0f99e573ed39f74118b402d1eb1802310"],
	"assets/pokemon/anim/eldegoss": [72, "516198ab4ce2d5de5dd756d6b32873a2f66b4e040712f66998fb00d69b9b2a53"],
	"assets/pokemon/anim/electabuzz": [56, "39d079de23a4ced7cd0dfe663e3e3ef1cec7f5d9e3e0dc5f4271a84f436fe332"],
	"assets/pokemon/anim/electivire": [52, "4e71c9613555374f25959aa501451f7d486a5cf45fb779f805b71d4a655a3d59"],
	"assets/pokemon/anim/elekid": [62, "cd5fec83f3f113ba804abed23e43c99192e7d03eb4322e1174d8cc053c0c66ff"],
	"assets/pokemon/anim/empoleon": [60, "624d4acc3299eca4659fc4e7e1149f7c77b953e400dacfa6e55e1c534894b696"],
	"assets/pokemon/anim/espeon": [52, "883d266c45ffcc5a6963840844e05586f704d346151d5c65e05c4328ba867e5c"],
	"assets/pokemon/anim/exploud": [56, "68f5303faf7f4c00580c143d766296a4cdfb4421a33b0a6c91799bdbbb065122"],
	"assets/pokemon/anim/farfetch_d": [54, "0ef5734d1d6dc49b10157f3db14a1c1b622295ae27772177384d4c5218da030c"],
	"assets/pokemon/anim/fearow": [72, "5a2e51a2b69392d25add3c29bf8a3fee38a80ec670f5cb00ab087124d26dcd1f"],
	"assets/pokemon/anim/flaffy": [52, "a9a7e2401b30d66f014bd82b9c57a66c00fc99337763e8988ab9d096c23391b3"],
	"assets/pokemon/anim/flareon": [50, "a6e724669ff298088a90f4a869b13700d86f25b9a8f7d6639aaead80853503ce"],
	"assets/pokemon/anim/fletchinder": [64, "d41ff91de903b88ab9ad3804004044bb7c7fcbe83076cc9aefbf325a9ef0848b"],
	"assets/pokemon/anim/fletchling": [62, "40581920258451de1219586f5004ca2b5cd12db940fefe48de12c70b2fc91cb2"],
	"assets/pokemon/anim/floragato": [50, "872b86e4ca2160f54516a2dd58c39de87636a5014cac24509fa40ac321a76d78"],
	"assets/pokemon/anim/flygon": [48, "b43b09c17ec80ac10769446a69d95f5de70c0016aaf4e0c45a5aa5d8628f8c79"],
	"assets/pokemon/anim/frigibax": [58, "d3c6d6f186d481d98c076fa2f604155e96c08e7b4691a79893ffb8c91f504c02"],
	"assets/pokemon/anim/froslass": [58, "e9218c71620dcb0234db434f501e19499fe4aeda8563fcd064ae25c511b118ae"],
	"assets/pokemon/anim/fuecoco": [70, "e5fee65181069eb555edb85c2f68db28a7b79c2c328524be6f65d18231ff8e20"],
	"assets/pokemon/anim/gabite": [70, "0d4c55d52e8b5d3af22fb90141fc7c3835f84d39707bf4c8bc53811a45ff0bbb"],
	"assets/pokemon/anim/galvantula": [56, "84fe1a02a61a8c538ebc0f5e42ef25d0b338e484f59c78a5d67e809acad539d5"],
	"assets/pokemon/anim/garchomp": [68, "3fb8f6582fd4ec6c528244eacdcefe178233d5bdb27e2413c921f80d625e2442"],
	"assets/pokemon/anim/garganacl": [46, "01893d57771b47643cb090262860af81dea7806fe07d7330416e3195722997b6"],
	"assets/pokemon/anim/gastly": [70, "d736d44e58191aade4e3d7fd515444db157b3c38f0767a9f9ec6acbfa3411a48"],
	"assets/pokemon/anim/gastrodon_west_sea": [58, "370b325e4338d5ab6693e0c57808ce769fb4cb32505d9e2970ffee7e0d06c327"],
	"assets/pokemon/anim/gengar": [48, "edd1167c67fd2c977246066290a8813999e4061cdc26e14dfa9a3357f589ae33"],
	"assets/pokemon/anim/geodude": [54, "254a7c398d9eca66e30a4ef954331389d0d2213b3f3ce10cf914fbd40a512cbc"],
	"assets/pokemon/anim/gible": [70, "6291e6812c0af78c3d3eab9ea10247030dc3b8d94cad975136adb06f9ebe2943"],
	"assets/pokemon/anim/gigalith": [60, "b7097fbbb9a669ec69370187f9541135bff7efd450f940b976403d29cabb2892"],
	"assets/pokemon/anim/glaceon": [38, "69612106752364dfdb861cfadf14b312952488b1ebb6d340344fb3b600cafcf8"],
	"assets/pokemon/anim/glalie": [66, "7b71f4010008306e8638c37cfa17d01a282e876dcbca03934dbbbf477b0b9fcc"],
	"assets/pokemon/anim/golbat": [58, "8266c24eb3489f34381c93c0d17f0c191f4d3996567f164925731bb2f1c7d005"],
	"assets/pokemon/anim/goldeen": [60, "37f2234b0e9d08238dcc4e263a62d888ea5f14baebfa66dca875d205ab1d6b30"],
	"assets/pokemon/anim/golem": [64, "395e9883d55d406f7cdd6f7abcb5f2a87340a4fc8c48738452997a71ec774d7e"],
	"assets/pokemon/anim/gossifleur": [86, "7eb2ab5f571ed20ccc8e03f71c81722df22717720b75d77d1f62ee1c369068bc"],
	"assets/pokemon/anim/graveler": [56, "27a31a3e37f53d90599537f8675c7e4aa9d6bc91d4d9ee3f45cb078d6259ff5b"],
	"assets/pokemon/anim/grimmsnarl": [50, "eb7b92c83fa8d2f8f5f6af66c724a12ce45777efac91f16f9222372761838d43"],
	"assets/pokemon/anim/grookey": [54, "d0756857987cec16b5a6896f6bde163731711d78a5ae2dd5a519dd41c25fafc4"],
	"assets/pokemon/anim/grovyle": [50, "84942ecbd8173c71b04b4f728ff39f5ed1f032e77d63cb31125905b62814d91d"],
	"assets/pokemon/anim/growlithe": [58, "a888dac8e56bc302e719455610b7fde8e3955d2cca560627abb4a89f36f3a9d3"],
	"assets/pokemon/anim/grumpig": [50, "c52e0ba92c615c6b559d2f565ffefe532551e794a41b439d0f2910455a6fc47c"],
	"assets/pokemon/anim/gurdurr": [48, "2095404f068d4a559c6b4440edf631248bcf43089a288ae0386e1eea4ad5a4c3"],
	"assets/pokemon/anim/gyarados": [52, "99e5943e74fae8689844a2635e9c58071ead9d8c9319b2c07cbb1e3710333682"],
	"assets/pokemon/anim/hakamo_o": [54, "b9e27c96471948059eed07a63a507b34887ffbfb2872695431a072f7eee5f560"],
	"assets/pokemon/anim/happiny": [60, "d9cf21f11e5f7d56c75382fa0d3b8e8ff1c92aa207e5f3e3b1e6908c213f78f6"],
	"assets/pokemon/anim/hariyama": [58, "8a969f30f8dd67653c4d052d2b8c30563f4dcbdc6a901b8a1a30914c91f78790"],
	"assets/pokemon/anim/hatenna": [56, "39ab0a85f077709ed61337a7e3b06bd8a9e173669f67ef959f6d002bbf877928"],
	"assets/pokemon/anim/hatterene": [64, "2df081a9f112e5d8015a9f8351d0c012a908f533f4179af37cbe0c548a66980e"],
	"assets/pokemon/anim/hattrem": [56, "b70d43fa4717101ef9a1c7334680e8362e3696e448869272b4d0eec73b1ab91e"],
	"assets/pokemon/anim/haunter": [64, "1c54b728e29e24e1d58f6d33eb0d174857bc1b599e5a938a9e36838137db8dc8"],
	"assets/pokemon/anim/heliolisk": [62, "2092f654cff5202198e12894c7657a135e07b1f2f735233f39dc452785eced7d"],
	"assets/pokemon/anim/helioptile": [50, "44cb1be4ff767afce01b6cbb1dbd55733bcc6e5bd2097142e33272ab0868b9f8"],
	"assets/pokemon/anim/heracross": [62, "fcd573be4e98df45f939fd5e43eeb9ee51ed7072d98e8d93b3ee3d51cf27aad5"],
	"assets/pokemon/anim/herdier": [56, "f33b81890b87991a2a4cb42e5e27102ade8c902e8aecc5428698306cac180187"],
	"assets/pokemon/anim/honedge": [60, "acf7d2e5603ef414036e3580a809f0e91364733763356febf217fcd84e35c4a1"],
	"assets/pokemon/anim/hoothoot": [50, "3734c32dba1b0469d8d365bf34e85dbfa86258774b3789d0e54996208e6ace6b"],
	"assets/pokemon/anim/horsea": [50, "9a63f662d2a37b0d39a33d41f13f063a6b34a9f4e56574801bcf0ffd7fbb4294"],
	"assets/pokemon/anim/hydreigon": [64, "9366019ae98726e1b2cb4b361465069056c9c86d5dca0312d3cf90f99e8e1663"],
	"assets/pokemon/anim/hypno": [80, "fe5c4830a0da571168ae4992b04b7c7929dba64361a88847f336ebb82659ed18"],
	"assets/pokemon/anim/igglybuff": [46, "34fa6d7ff5ccbb4377686b15f1ec386362228a00b5c47b1786e77372373f36fd"],
	"assets/pokemon/anim/impidimp": [50, "ecb59dde23cc7af13377f786cbef9bae9fa736d379c83fb63655a064ea6a8736"],
	"assets/pokemon/anim/incineroar": [62, "f41ee012c26d0cfd954e82a47d405aece45fe1ad693b4458db278961a92eff27"],
	"assets/pokemon/anim/inteleon": [58, "c6db12667c480c7b5a53cf6e7adc2b5b84dde48110336b88e957f8221bdfe773"],
	"assets/pokemon/anim/ivysaur": [38, "bb392748688efd296e9513c74e7a2c9563ec3a040d6bc7524ac9d0a26a438fba"],
	"assets/pokemon/anim/jangmo_o": [50, "0f37d2e3a4fc80cade940c5b8561592072261c52899531a22b26317dbb861bb2"],
	"assets/pokemon/anim/jigglypuff": [52, "a6636f1d8ce5d624508b50553d5d3e32c48ab6fe079e24b6f2ea8dc430d33cdc"],
	"assets/pokemon/anim/jolteon": [52, "068779524c9d71e20b65d260a0e0a51dd31b323c4e62db130a6e136d6af9c5bd"],
	"assets/pokemon/anim/joltik": [56, "9e55e2e6f167ef8fbfd5b9a91b4e70d842ffec0d0192e05c46fe89ff30489cf0"],
	"assets/pokemon/anim/kabuto": [50, "72a43bc0c36663b17a9a694a23cdcaf62e75438d8a79eb4c4a2402445e238a25"],
	"assets/pokemon/anim/kabutops": [58, "c71c728a2d646a1a0cb89e70d35bee1e9b8ccf56c445dc49252bbdf1f781a228"],
	"assets/pokemon/anim/kadabra": [54, "0fa7363fe60a89c51f67d55270db5d6d099f8ea2fb6f0f45220247846d2d59ca"],
	"assets/pokemon/anim/kakuna": [58, "7cbe0b7bdaf9dca46b92d7e3afd9482f4f684117a00e88f5c2a945ceaabf49e8"],
	"assets/pokemon/anim/kingambit": [68, "6e2d9c51d4c69fe5e8c06670dd4bd5e793162d6bc22a8bcf1ed7a5d7d74b1e99"],
	"assets/pokemon/anim/kingdra": [52, "b73d317f402c760e4a493112f5b104dceacd20d22f7ab17128eeb87c009cbb05"],
	"assets/pokemon/anim/kingler": [64, "427705aea107255510f9c3b0e849c0a85296eb2eeb7bcbd1aaac28d5a3cd7985"],
	"assets/pokemon/anim/kirlia": [54, "5fedeec31ae0d380e572ab2fb0cb62234a9ea0dd46d3c61542708fbc6f2d89f9"],
	"assets/pokemon/anim/klang": [80, "2e1449e1aa6077f8880edad3b3e5dba246829bbb9a0ff92da841e6db172b7ade"],
	"assets/pokemon/anim/klink": [80, "999632031ed80d8c3016459deb14bac935e0b8710ab1a88103c047b48414397e"],
	"assets/pokemon/anim/klinklang": [80, "2a61e7dfea4ad82e806fe7c7a592c7c45f99d1bd3a9f0de1fbb729e865204fe4"],
	"assets/pokemon/anim/kommo_o": [52, "ac3bc641c766c9c29351ad9683a4ac7c9ec28a81be7bd2e192891e0c0ed88d35"],
	"assets/pokemon/anim/krabby": [64, "75e1744781f585899616b63621801a06c2641d7c25fbcb90a91a3ff44a7f2bd3"],
	"assets/pokemon/anim/kricketot": [60, "30ced20998cbc99364610ca209f874a89f45f576f643360870fb8fcf04b5b7de"],
	"assets/pokemon/anim/kricketune": [62, "d33f322f02c2b5a870a0fc57639aebb2aa4e6b795665394ecd4f8780a7407ceb"],
	"assets/pokemon/anim/kubfu": [46, "48aded9b94045fe838e4f4fd2c2a3324689f7369119f447c0fc7a0461aad4ee2"],
	"assets/pokemon/anim/lairon": [48, "590c7c27c9cb8929c763a8df57957c8627c805fc824517e670cc8863995c5619"],
	"assets/pokemon/anim/lampent": [64, "2f958ea24f60eec4915f8da57c3c219dc009f5dbf7291205a106583ddfa4c019"],
	"assets/pokemon/anim/larvesta": [44, "88eae4bc7d0ae66da42347e2e2fe96637fc6e66c6b78c5c09826011a154324c3"],
	"assets/pokemon/anim/larvitar": [50, "ff1a339b92292aa93c14ff298e05aca1918539c8f474b62d9a9486d9ae2691d7"],
	"assets/pokemon/anim/leafeon": [54, "415ad1813963654bb90c4231afeb943f123b91f0f543ce036f18e09fbf61e658"],
	"assets/pokemon/anim/leavanny": [48, "96e22b7432eef83c1c21a6b5f2981dd7f3c21ffac9d08989a741d096dcbe9df1"],
	"assets/pokemon/anim/lickilicky": [50, "9107e8f2149117f5a4efb61af427fff5ac16c23c95176b36d2a1cfd167d87a1c"],
	"assets/pokemon/anim/lickitung": [56, "49a24c6ae83dc2db892bff13ec9f89306fba76d7ee48ecec01b4e882ff243798"],
	"assets/pokemon/anim/liepard": [54, "44e66cace0eccee07e807aaa3c8caefb80b6896604a882df5222042afbf1d911"],
	"assets/pokemon/anim/lillipup": [54, "daa215a446d37e27599c6d5b2aa55decbcca93506122b785ebd46f70cda2d4f8"],
	"assets/pokemon/anim/linoone": [56, "a6c769b73aa3bf8048778a088e426f29db0b1d883704dcf33a107b433ff59266"],
	"assets/pokemon/anim/litten": [62, "9456c45d50eb3e9bca9b37f636e738709b85cb999484b0fc41218c43697b309f"],
	"assets/pokemon/anim/litwick": [38, "ef77659ddd0f77e0fe833fc4e0d7a7d7f665a2e01d73e371281525e090a8c3d6"],
	"assets/pokemon/anim/lombre": [64, "f70c67974a1d18b8e5f6bdb199d67dbed810507e793a10375eb21ad64c828e22"],
	"assets/pokemon/anim/lotad": [60, "a9365db8f81e22daac419ab51a544945a87fda3e3d10ab391b638df09bd38d8d"],
	"assets/pokemon/anim/loudred": [64, "67a0d7e308fb00001d84a227aafaabfabdd592cab199004f8f2d8943246fe918"],
	"assets/pokemon/anim/ludicolo": [56, "3b7474ceb30743690698af42d61845e1541934674eb208338b5259b2a1e5ba10"],
	"assets/pokemon/anim/luxio": [58, "262a7180ae5f7d833ed0f9a21fa2aa7bd315c9c65d9f0a54abfc760da9726646"],
	"assets/pokemon/anim/luxray": [58, "e18e41662c1e4d7e17f1bf6866d69e7dc0eaa8e837b25d9a00db78d0d40320a0"],
	"assets/pokemon/anim/lycanroc_day": [48, "2d062c4a87d4622861d8763f5a2037a6de14f5c49800a775f5f1dfb395b44421"],
	"assets/pokemon/anim/machamp": [56, "5bd75640ca24b61fa210278e4eeb31ad38991c50916817d17ca422056111668a"],
	"assets/pokemon/anim/machoke": [50, "c9300726a1c892858a6d7ac69cc52d1432f2dd923439be77a0feacc1e3b10da9"],
	"assets/pokemon/anim/machop": [48, "9da9e9825ae46ddfe861be27f14dda8cddaf660ec4c18979f573331e4e3f5257"],
	"assets/pokemon/anim/magby": [48, "c3aabd7c6d5094d11efd1c395e1773a24d5ae8759178a50f1829f85d4dfc958f"],
	"assets/pokemon/anim/magcargo": [38, "90a123a22eac8ccd2d31a4d6e8fff706dd60fd05f531b8cd9c9c4466ff23494f"],
	"assets/pokemon/anim/magikarp": [64, "3bc43dd9e5f4945ee875cf1523143f02d79e79c9e263be3873b65c58934e4d67"],
	"assets/pokemon/anim/magmar": [52, "33631a8c8457c270378013ec82109b329724caf1e486ce8ef55ef5837154766a"],
	"assets/pokemon/anim/magmortar": [54, "cec0cf87b83d134270b22afeb23b1a7c7eb2db8acb7d2cd29b3188907444d156"],
	"assets/pokemon/anim/magnemite": [48, "361acd4b259b107ff89882620f585c10513c0554bb04fc958aa0207ed783ef14"],
	"assets/pokemon/anim/magneton": [52, "7b34a7d71256b4669d5cc1beacc22f29a929844260ae977100c470ee5c07c8ac"],
	"assets/pokemon/anim/magnezone": [72, "9904d0469980388980ad110dc91952b68bc116b6fca2a05695660c8bb7e1ceb8"],
	"assets/pokemon/anim/makuhita": [58, "e9f03c197856495745849cd492bf6c9ea62f2b1e191349ecede05b6523cc20b2"],
	"assets/pokemon/anim/mamoswine": [64, "2c3c3f41c6087e2b1c01ce27d93aa19ad874a1fdcff41aaa42d8a253eb3ead43"],
	"assets/pokemon/anim/mankey": [68, "d8b561deafd1ed7fc8f67082673632d042a82e1762b3c9e281f4ffd64da65207"],
	"assets/pokemon/anim/mareep": [46, "da5312d019c2460f7e51cb606446f8acfd593736f223ac72a884857372d9068a"],
	"assets/pokemon/anim/marill": [56, "d126c5a5177a7594d866121e15dcb8a5d08b3f2ac6444fb5c3a62e7ccad70d89"],
	"assets/pokemon/anim/marshtomp": [52, "d0425ad00b50cbd4c248e23aa67af45a1156555755738c357a5968d96f74e90e"],
	"assets/pokemon/anim/mega_alakazam": [60, "8cca19dc10b7142dac1a7e135e56201af6fd494cef7e06725c0a002aa65267eb"],
	"assets/pokemon/anim/mega_charizard_x": [58, "d18384bfea1dd13fc83ae63a5d0a3c6a8c6c2d71a8b9d9d2dc9421463811a517"],
	"assets/pokemon/anim/mega_charizard_y": [76, "198f3780e5e4969be27a4ebefacb1088d7a61bc24c2011d924c197f6a47f3d8c"],
	"assets/pokemon/anim/mega_gengar": [48, "e15684e60f5892d57eba54503c487327e7f59e15034a669fdd12ef50096c8e63"],
	"assets/pokemon/anim/mega_tyranitar": [56, "78f1ff63789d742e56053c7d70d93938cb7d14d85de3fb6474358b552c269fb3"],
	"assets/pokemon/anim/melmetal": [62, "4c0eae6a298f3d7509d81b623008f4d568cc61113a937e53b1d359c5d9e2f93f"],
	"assets/pokemon/anim/meowscarada": [46, "0c4819d5055a253b838313082e9af4b3b209413d33f7862ffe28a5774899bc46"],
	"assets/pokemon/anim/meowth": [40, "e078e7bfd87b812e75ed8a34430522144636ca57f49f3c0980cb258eed94f87c"],
	"assets/pokemon/anim/metagross": [68, "5a185c314332f8765c8f26836559239a8289dc34589a6d001d1bc1868c5a7a3f"],
	"assets/pokemon/anim/metang": [68, "649266658ca0acbcff40aa2d3ca790f4f75f469848bc095a8ed60684b92b83a4"],
	"assets/pokemon/anim/metapod": [66, "24ded4505c72f06140205d033276a406455c45440ed516b8d19ad000780f7817"],
	"assets/pokemon/anim/mienfoo": [56, "17dc0db3c9be9259176734d7c386bcaac75e36e31f3162a83da0b6437af418de"],
	"assets/pokemon/anim/mienshao": [44, "3124b1f74545de71baa0c049e21ddf4a8626bffc8337657c39ab73959c109c25"],
	"assets/pokemon/anim/mightyena": [52, "7739e142162e6e8c7eebffacb9c86218a4cbd125246b4fff416af766e1cc4f2b"],
	"assets/pokemon/anim/mimikyu": [56, "3e4dd26f2b56e590f9dae0ec665bdfb0e9df0bba20005b78d7d5297b6a575b44"],
	"assets/pokemon/anim/misdreavus": [72, "3ad53be3c017e544b004b21a16f29d74756993696e5cb9180f4d99ebee79eac6"],
	"assets/pokemon/anim/mismagius": [64, "0202370cb01ae42bff52efe25591717ac0d13d03f1c47d493d3aa744261907e5"],
	"assets/pokemon/anim/morgrem": [50, "3e8112607c60c8a494a9c7cf0ae21e6743e4e0a9916d42e90b264f6b61d95c5b"],
	"assets/pokemon/anim/mudkip": [62, "1481105f0603f58e5eb74037c2c2ec8579ab8ba1b096133142197b94bef4d98a"],
	"assets/pokemon/anim/munchlax": [58, "25f17fcf573cf365e82fb980da48d547412c9982bd1691032e7bc54934ddbb5e"],
	"assets/pokemon/anim/nacli": [54, "837ba4080eb794694020db7469eaaf40e341bf92948c0481a3f34d50595ad2ed"],
	"assets/pokemon/anim/naclstack": [46, "2e940be0dc0799b0874ba6c77a0aa01b3805cf055db2eeaaee62ee29423c93bc"],
	"assets/pokemon/anim/nidoking": [62, "0e805a0f76e0da305e27dd90bfda0943ab5352d594f1dc75c1c7b780a7caebfc"],
	"assets/pokemon/anim/nidoranm": [56, "a1bc82db3292d505e26f9a0a817da25d1576b54a0c0a666765ab91c919be6aec"],
	"assets/pokemon/anim/nidorino": [54, "5d2b6267e7023b68f87449ec77569a1c9025a4bdeba764123aac4116e28c34f3"],
	"assets/pokemon/anim/noctowl": [48, "3c80a4dd4a6edfb8aa900763f62ae374b0e514fe7bbcb7b207d5b02e37522c4d"],
	"assets/pokemon/anim/nuzleaf": [52, "fa101c9417a6ad2a67371c8383d910c113dfdcc6247791567e66db052fda38c4"],
	"assets/pokemon/anim/omanyte": [62, "c02c179cb19ac1da0581ed23c39e8ec80a94b58a29488b9be6d0ff100902c3e7"],
	"assets/pokemon/anim/omastar": [62, "2d0789c94a54b75617b1194b62a075e50ca2cc6358bb80e9a5e0c38b5e37d316"],
	"assets/pokemon/anim/orbeetle": [72, "862bd17517e325fbaf12adb89b2bddc20bef2ca1ca129df335b7a523fab156f7"],
	"assets/pokemon/anim/oshawott": [48, "ff4d1ab1d8c0c11f96ed085161500c1d320c0ef691b3c74236941d69cb97fa00"],
	"assets/pokemon/anim/palossand": [56, "2d81e70db086259c933cd142efba39c35d78cd5016503f23f2812626359975fc"],
	"assets/pokemon/anim/patrat": [52, "7d6daf8cadcfddafff583a535c280e37c151169ca36460533a50da5e57fc5aa6"],
	"assets/pokemon/anim/pawmi": [60, "0d6f2f266cc1d54c5ae104ba5d1a6903c2055af813309402a5e20143c8e33446"],
	"assets/pokemon/anim/pawmo": [54, "1fd4625f83ae19832c9c3c687dfab10b9c10c199db93b8d69c0734bf81834e32"],
	"assets/pokemon/anim/pawmot": [54, "8f9a9263af3b0c8e42097ffd51acef48eeefcf8ecea28d4415ed90e240ebb48a"],
	"assets/pokemon/anim/pawniard": [46, "c16ceef6e1454b60eb2bd09a74f12038e5fd0f4b7afc642422d1383443e7aceb"],
	"assets/pokemon/anim/persian": [66, "70edfe66eeab0bcd729cb99972dfeb82c70dade2a5785d51d5a38dac1553e75a"],
	"assets/pokemon/anim/phanpy": [54, "347955f1059abe5c7a042111fccf1a517c292f51b84cdc093db280a790e4b916"],
	"assets/pokemon/anim/pichu": [62, "989e920c9477f19160568644fddf25eb84205a29bc34193182c1f68a68305f3a"],
	"assets/pokemon/anim/pidgeot": [66, "fcf8abab3675cda2fb83929206df48fc1d7f4b507e9586f984922af87880c063"],
	"assets/pokemon/anim/pidgeotto": [66, "28c462aa3f2336f92b2bc496800f3715847d78d85921ce9d40b70982e6f01e7f"],
	"assets/pokemon/anim/pidgey": [68, "119399ba2cd9e06e666fc5a5112e73b548962ec3b5a8b67d75b903c790ed8a60"],
	"assets/pokemon/anim/pikachu": [54, "ddbca97394a2843c853db68de6f02813bb436401d6f424a52231f42eeb0c1e18"],
	"assets/pokemon/anim/piloswine": [58, "f5a476fa0f59bec6f7810665b371e80baba5a3c4a710d7168cda9766cc508c32"],
	"assets/pokemon/anim/piplup": [64, "01e3d6ab1c0220cf1e02dc4ed566f66c2daa69d71207d7de583a580c5a76ccd9"],
	"assets/pokemon/anim/poliwag": [56, "70267e6b014c0c5b42d95e6916454303bcce642404ce05f68cfd975cfdd5c6a6"],
	"assets/pokemon/anim/poliwhirl": [38, "8a7d90b9ce1c1b24a83af3656fd619677b6b8bf475453b6536d78a3422c2c85d"],
	"assets/pokemon/anim/polteageist": [58, "1028437e76455b244bfc4b5b06ff5ea60abcb095dda59d67eeb7d2cb4e4024df"],
	"assets/pokemon/anim/poochyena": [54, "ab04fe6cd5f18d5f50992bed107226ccf5d05965ab5d57f928357c2025a79c32"],
	"assets/pokemon/anim/porygon": [48, "053f5f879c45827837941b15f1af45a485fbbfca3802ab2be324030564b988e0"],
	"assets/pokemon/anim/porygon_2": [48, "a2b94ef4e0c589ef32746d882b27cc8a5f326257eaca59daa9a9f410d0c09527"],
	"assets/pokemon/anim/porygon_z": [62, "e3affe03e7586827e3e0d92f99e60693f32603e36bcc782ad5683c2e5d682262"],
	"assets/pokemon/anim/primeape": [56, "c310739d1f4e4ad22fe1d5d282b7bdfffff5ed487fb880491e4dd33d1a1f0142"],
	"assets/pokemon/anim/prinplup": [60, "9b641bae968aeb84f3d1ab857eb761ee56cbd5f66a00aef2b6b5018bdd70ce78"],
	"assets/pokemon/anim/pupitar": [54, "575b56d16320b6fa70c812620b3e1b57bc58e1f3ee79a859bf5614c7694dccc1"],
	"assets/pokemon/anim/purrloin": [46, "abe4ad5686b13e0d00e0eb79725243887b1e709725e870dcc3a27e8ba167b5ed"],
	"assets/pokemon/anim/quagsire": [50, "634d789b6652d346372165760ebde3872071dec2ce8d40b845bc287d4afc9218"],
	"assets/pokemon/anim/quaquaval": [62, "37432290223cd7a9b081d91c6bba36cccbf0749bf24f7ee0dc27bc2903aae528"],
	"assets/pokemon/anim/quaxly": [48, "0c8a4a4f13411a671850ba041ad3bc67233f6d8fb20e1b6b438bea47e77f4031"],
	"assets/pokemon/anim/quaxwell": [58, "f32a7d879ac0e562d7f619c34af45758b9424dc58dfa4ffd5febd7ff8511bd89"],
	"assets/pokemon/anim/quilava": [56, "40b29ae38259ff84cea1f7a7274871c2707a3f53852b855587791eac0d1b4700"],
	"assets/pokemon/anim/quilladin": [68, "5ccf75d1253b277cb4776ad18ce33a4bff20b312d421f0edfd478fa01126b5d2"],
	"assets/pokemon/anim/raichu": [54, "8aa5bc4a41ecbb6bba87740f9e8dfd8433158afc7be0e62c5d4ff78d715decda"],
	"assets/pokemon/anim/ralts": [38, "ec677e3ff4cc37d51769bee91e1fcfef03267f177424d91887a0a222d882a98f"],
	"assets/pokemon/anim/rampardos": [60, "f897a75fda9eba7365e94d3428dcdf2dfafd084865cf259eda8945f138541415"],
	"assets/pokemon/anim/raticate": [58, "b2e776f791b48f0a188d7e03b9d6156f41af708129112fdb31e52f6de7954d67"],
	"assets/pokemon/anim/rattata": [58, "ca471e56020ef4ef7e916cc0aab131876024548c81ab1fddc91567317d148a8a"],
	"assets/pokemon/anim/reuniclus": [60, "ab724e726a9131140d138479814ed0fa2f684f7b855f101f22e1cc6b443981c4"],
	"assets/pokemon/anim/revavroom": [70, "5368cbae4a488fd435792ce653eedf43601c1f1476182bfc7d6b2f126a0ba7e2"],
	"assets/pokemon/anim/rhydon": [62, "fd4cff96b2d250e5ca73497cbc78a87119be3cb442f694c42c1588951e18194e"],
	"assets/pokemon/anim/rhyhorn": [54, "1e10eac108feb738dbbc8b4792c87674164ac21d1f00d9dd1a38a9630c75b413"],
	"assets/pokemon/anim/rhyperior": [54, "7e9185b6908d40ed37f1fe40f9afe9b314ac17c578b10179320861752888dc18"],
	"assets/pokemon/anim/ribombee": [62, "d08a91b2bb3338727bd5cd024d41cdf60c80eea1c1a59a563c8799afaa8354a2"],
	"assets/pokemon/anim/rillaboom": [56, "7432ab3b41af4b7587fd69a5d7d2bdf12eb73ab134fccdf08c731a7c92d898d2"],
	"assets/pokemon/anim/rockruff": [74, "de18a7cc28422a8330e862c9c32ee43ac08dda1989f48dc7c7c386e07333dc56"],
	"assets/pokemon/anim/roggenrola": [58, "7021ae0ced1e2b56e8ce796a98dac8614f38e649076a304ca4ed8d77e76cfd45"],
	"assets/pokemon/anim/rookidee": [60, "fe2ce500d5954871eb2b745b3608a26b852c8117bcaa2674d50a92444f42f54f"],
	"assets/pokemon/anim/roselia": [62, "7dd5c5f1b4eff5fb3c1a884650ba2bf573d9ab577697864c30cb458aa7f104bd"],
	"assets/pokemon/anim/roserade": [60, "4822ba2cc8a095ba657d5de37cbcfb31c11ee4d27fb7fdc8cf93ea3742437c8f"],
	"assets/pokemon/anim/rufflet": [66, "3eb4c031848703e99bddfdc9e12d3bed50fb3768996f92f3fb1db88e1453b5b4"],
	"assets/pokemon/anim/salamence": [58, "54a5d5e74899032ec3d15b2f46fc7f62436f9ae8c48937ad0fbf346c646dd9f2"],
	"assets/pokemon/anim/sandshrew": [56, "de356e52fb7bd252dd595cacbac6b59365b7fbf3caaf05ec9365415a03f324fc"],
	"assets/pokemon/anim/sandslash": [56, "792de5c8de2617b898ca6e0e44d41ebaebd49c2af1e6c2b24b67fc8966a3cc5b"],
	"assets/pokemon/anim/sandygast": [44, "2a1aba05376a3e4e16af26d78f457c34a8020711e930ab55bc232c7fac994b5f"],
	"assets/pokemon/anim/sceptile": [52, "e91e10c9773c5078723afab224cbe51f8b7e1e74919ae5968140a19c9ca05f75"],
	"assets/pokemon/anim/scolipede": [48, "f642eef87b0f90fe25861d6865c407ce3d1e8937023d9ca700a297922634ffb8"],
	"assets/pokemon/anim/scyther": [54, "61e6152047c15f49619af13f1eb843aef0fe1a1e31fb5f34b76b9167909a1584"],
	"assets/pokemon/anim/seadra": [52, "3fc56f4969edf2c7cb51a05165ea849e6f5e95442650aaad69b1fcde78ee8c63"],
	"assets/pokemon/anim/seaking": [52, "262ab699d7ea4db43179c247d1d4cf1cd0b8674ea8a986a29afeb01c2357b6af"],
	"assets/pokemon/anim/sealeo": [52, "b07541da0c27904560d0500eb8eef32dfe2efea4e8047659e17cb198ef670cbc"],
	"assets/pokemon/anim/seedot": [58, "a0040f58118bf6b5b97ce21110af6e3abdc2c3ce4fbf82e88979e71f806fb0f3"],
	"assets/pokemon/anim/serperior": [56, "b3b34842f05d75c49283bef5e335c32cd81a3aaa7ab84137076bf1accedd0f5b"],
	"assets/pokemon/anim/servine": [48, "c569e97e9e7fde38d9d51ee19793de5004119cf70ba8a96086e4f49952e4131b"],
	"assets/pokemon/anim/seviper": [54, "32bbdea7926009daebc8baa876ba7738a8de638d37db9fe54e261612c3dd9568"],
	"assets/pokemon/anim/sewaddle": [54, "8c49f79789700780dbf15e38b3d4fb8e467dca72e12a806b81850c45accb8ab5"],
	"assets/pokemon/anim/shelgon": [52, "7962b2c36f42e5610d4e35517f36113646c2b15c86a6f2fdbb85a7da80090f01"],
	"assets/pokemon/anim/shellder": [44, "b1bd256dfab53bfdbc6e08f28bb2a1b61fa8e6e1b31d0f7f9c58593f6abeb63b"],
	"assets/pokemon/anim/shellos_west_sea": [58, "287d564af67fb8155faa71cc65bd0f9e2fcfe3ccff47c1a6c2330d2680508e79"],
	"assets/pokemon/anim/shieldon": [58, "72ac7152ce2b7dfcfc07b179cc4810d6f2c5da31d96935dda8177791d4eb52f8"],
	"assets/pokemon/anim/shiftry": [60, "50b48a6c8732d52f316e6cc9ee3b5bd0c483f19d51779f955952de8e4a457e14"],
	"assets/pokemon/anim/shinx": [68, "70a1020402eeb20850f255d8384ef3d1b82f9d903ec7debad229abeb9c74622d"],
	"assets/pokemon/anim/sinistea": [60, "25481e95b6dfd84f7b900bc64cba649454f1e1f0adb2f1fb6d8fe49c810109fc"],
	"assets/pokemon/anim/sizzlipede": [58, "49d14a9978f947edcf883e04384096ad46ef47ab961aba929c9685f47bd72a58"],
	"assets/pokemon/anim/skeledirge": [52, "074367852aa5c40d5c7db3fc1c0339f21bbe8779dad42128bc0d7cb133cc2926"],
	"assets/pokemon/anim/slaking": [56, "d34675f92b5c35f3a62da59b6fc13699250bded4bfd8d09a198e8e0f1d01ca4b"],
	"assets/pokemon/anim/slakoth": [52, "2bf2c183ff5a2b09720f8d9bb7bcc7d4dcd4e6f571db9d3f06d95829b2bd1f00"],
	"assets/pokemon/anim/slugma": [54, "c0f4ef748f08f9155aa4bdec3e46f9e36c6687cf0e33b7bdf8860e1ca6ef73f8"],
	"assets/pokemon/anim/snivy": [50, "63897dbf86bd474dbd8fcf938005eddc973028bf382749b52e5387de62a5012f"],
	"assets/pokemon/anim/snorlax": [56, "90fc96784a4a589c99d6626a94106d52423acd603ffcab0ddd0c7817ccfe775e"],
	"assets/pokemon/anim/snorunt": [58, "1f294f7a1e47bde68b296b8f271fcb9a6eeeb25e93a2300d11bbcf991700a0c0"],
	"assets/pokemon/anim/snover": [64, "af76caee76c2b907682c6353c0576669213edac4992fba68228aeac2ff4fa935"],
	"assets/pokemon/anim/sobble": [52, "6f2ea7c277c1fa7b8bf02be78d81652374706dee9f5cfeea4c312a47c86a7411"],
	"assets/pokemon/anim/solosis": [58, "9a50d948b949cb19f143c5106e62373447306cbb5ff41f5898c7236386e3524a"],
	"assets/pokemon/anim/spearow": [66, "cf102d921f52f5e869c0e4ed8d33146e3b612a59f8b4c99e4fc327896a9a1c77"],
	"assets/pokemon/anim/spheal": [54, "62cf598bb226396e757873ae9c72496641a0e11f660ffb5d7cf33bc51db2db12"],
	"assets/pokemon/anim/spinarak": [58, "8d87f79932799b92f35d52e95662dae8bb931bb73ef74ca280e0bf9780b81a59"],
	"assets/pokemon/anim/spoink": [70, "ea43044a256a1146d4c791baf9a2980144e3f935e91bbab6f985ca7038a4e89a"],
	"assets/pokemon/anim/sprigatito": [54, "d5a563bde8ab32988e01154bcc9fa6135e19fd2765860b02e7700f2b70eae52a"],
	"assets/pokemon/anim/squirtle": [48, "da27912c067e6faeb807bedd74fc454d949d4d5c6e66d39e23c912b500f12278"],
	"assets/pokemon/anim/staraptor": [56, "305892982a26cda1e46efc89fb6ec53d60eb81b2a132961b1f84ed120ac8fa80"],
	"assets/pokemon/anim/staravia": [56, "59ab0e47e9937e5c01844f552098830127b54c5a67aee32ece730f9692c9bca5"],
	"assets/pokemon/anim/starly": [58, "45a4cbcb11a4dc35ddcd8833689b4f4e49953ef251bbe0688ba51ae35255115b"],
	"assets/pokemon/anim/steenee": [54, "7f4055e9226f4019467406f84e46a6ac433101c54f2330368e67ee212109a66a"],
	"assets/pokemon/anim/stoutland": [52, "1f34ceac420f9e55b5138759b1139059a873bfbcc2aefac042cad0dfce457c0e"],
	"assets/pokemon/anim/swadloon": [48, "eca58e9b23d08981410b8cecbdd642d98131ec9c1842518ea7621da13becbf54"],
	"assets/pokemon/anim/swampert": [54, "42146ca71bba89cac064d6f47f530a73e7ab322f3833d8e5bfbfe2bf351214da"],
	"assets/pokemon/anim/swellow": [60, "5a9022c8edcd3aa77498cba3b75af34b976b37638001d295c425e8086cb0f25b"],
	"assets/pokemon/anim/swinub": [54, "167429890b39c1158e24dc1ae2bc87471cbe33903ec5c92339cd6a35460fa9ae"],
	"assets/pokemon/anim/sylveon": [50, "d00e81ff254550b5b6e1327482a9554d11de0904932a13bdb527e40a75d00ba9"],
	"assets/pokemon/anim/taillow": [62, "3cc06b910371a1f4a9a32bb930f5fbe62e35617b18244776ae69d7659e366e01"],
	"assets/pokemon/anim/talonflame": [66, "0b1e751b1863a17b58bb5336b756bc9cbd3a03d5589b47037c21dfcc706780a3"],
	"assets/pokemon/anim/tangela": [46, "562db505cb115a046120b60ce2307853c3773b34a960c90b8d72dc9eb38bf624"],
	"assets/pokemon/anim/tangrowth": [60, "4e913b738bf6449b1c87d7170e686e40305cebb4ca00d54c0bf55383302f2ab2"],
	"assets/pokemon/anim/teddiursa": [56, "1d5c8654d98e20898ca56e91050d07ef4f8352f8746c9bde08496b64e3b18321"],
	"assets/pokemon/anim/thwackey": [58, "99cc3e6e2c68cc4a4fed440628450e62ed27909ee010318670f6cbcbae855ff5"],
	"assets/pokemon/anim/timburr": [48, "ba0703f30450c59de69967f929635f2f2193dbae6b6f0a3b32794d1ca46efab8"],
	"assets/pokemon/anim/togekiss": [74, "c54e5701802d528c8a9dc0cbc925897fceab8ac8c2b1279335b4de41dbf3e607"],
	"assets/pokemon/anim/togepi": [54, "051604b3fcc221dd0b19dfb23cb4b92c6268ccca0c0afa2b8b5657ff3694abfe"],
	"assets/pokemon/anim/togetic": [56, "08f10fff44fe6ab8a99f991d0637a89a9ce5768822aaf4d192e2de0144b9487c"],
	"assets/pokemon/anim/torchic": [50, "71357fe03b8de630609e0161a2f6987330670e989f9696b161e36282ff8c700b"],
	"assets/pokemon/anim/torracat": [60, "81eee217b9f596037be7210eb73a961628ce1e697ecae341cf375fc22f509210"],
	"assets/pokemon/anim/toxel": [62, "0ca91a78a2362162f1cc9531b250a7500937836907e8c014c4d962fe3dcac594"],
	"assets/pokemon/anim/toxtricity": [56, "e3caaa46562f13bdf74445cf840872d3f28cf59629f6f23886f92cf7ed6a4622"],
	"assets/pokemon/anim/trapinch": [52, "103aa4827461b50559ad5aca8dece336c8df8175c01c4224e39cc08d83dfa623"],
	"assets/pokemon/anim/treecko": [32, "1e485254568e588744e19458a2f4b983723468bf5dd8e33981fb3f13fc9415c3"],
	"assets/pokemon/anim/tsareena": [56, "be8b0354e1473818beeb07960ed226083c5f7108425a316919d7df2e2306e6e6"],
	"assets/pokemon/anim/tyranitar": [56, "e751de51d6c9d895614fb211184265a85e8c1103fcc84f571e2729cff612b2e7"],
	"assets/pokemon/anim/tyrantrum": [64, "be2ec8f3b27545aa26653ac3acbca89ac4ad459ccbec5a96b16b0783faa33d06"],
	"assets/pokemon/anim/tyrogue": [48, "53c4e4ff47657230f39d015830d566dcc18db65e7e2f3f16c9e9efcfdf108ccf"],
	"assets/pokemon/anim/tyrunt": [66, "4ec1beebcec35935969322579d0d28cd7ea886c6c20ce332633e553a4cf46f6b"],
	"assets/pokemon/anim/umbreon": [46, "28ab518ef6fe1792e84c3d7b9e7fb0ba7991f6b20eaf6c1ec29ad5a880e3fa0e"],
	"assets/pokemon/anim/ursaluna": [54, "72e91e248c82a00b666031a68f42bc7b36a7d91f41dd9a2e4aaf830c5d908d83"],
	"assets/pokemon/anim/ursaring": [54, "01a00808c9461bd612768d544f7131df805111ab725bdf2dd2c7adba3ffc7cc2"],
	"assets/pokemon/anim/vanillish": [64, "f8ebf247c5eda4cc154373477dbd58c7f2bf322c8dd0a53f88a77693bbc93ba1"],
	"assets/pokemon/anim/vanillite": [72, "6289378a7a30716d08e56438f3cd6c69a5bf892b97ff9a42f844d53965df5ca8"],
	"assets/pokemon/anim/vanilluxe": [50, "a0410a61c150b92c0172dfc200bc4f1c43d3f38958e9ca63cb4ebebcc432eb24"],
	"assets/pokemon/anim/vaporeon": [54, "61fda9fd4c8e3038940a95a577dba656471dcbdea5ff006139e499d6dd9d1e11"],
	"assets/pokemon/anim/varoom": [56, "624545b9d0d7d8543847257643a8db7f45db427cef34f750fceca414fe41ea59"],
	"assets/pokemon/anim/venipede": [52, "b4dec64790028899544be77ea0a5fd7ca370d41e9107709a647db71ed72a5f19"],
	"assets/pokemon/anim/venusaur": [42, "c983dfae8cf012a31b7118a2139dfbe1041ec9e775d8d2c1ad9c85b32f7944c3"],
	"assets/pokemon/anim/vibrava": [56, "785e7ec25f320f630b35dde78368f9031ca1fd80ef445aaa4a97bee0cc67b790"],
	"assets/pokemon/anim/vigoroth": [54, "52b3bede9dbd6e355e30136185b107baa95d75dff77c9df0cc3a9aaaf3938c86"],
	"assets/pokemon/anim/volcarona": [58, "b6f11a622733e65166d4a4a5a036ee96b9c5502d0bbb3bc5d32a7839b973af49"],
	"assets/pokemon/anim/walrein": [56, "063b6cf9fa93aabeff29ed9c52a60b728af325569a918adc50a803030c376929"],
	"assets/pokemon/anim/wartortle": [60, "dc300f1cdaef612df2ad5a6ba7b63c19b2e5b62e0aff28bab393c0316d9dd3b8"],
	"assets/pokemon/anim/watchog": [54, "84a8e71ca61b834a8ae55f1d6e515c5879744e735b87f823560e53aeb8e8e24f"],
	"assets/pokemon/anim/weedle": [50, "5d68898753e09fe8d614ab4ef73f51b1bd5150b7787e090c1b619fda75c588e3"],
	"assets/pokemon/anim/whirlipede": [68, "13567650744115e79e5419aaafe2af7b621e562d0e850a604d58074249e614eb"],
	"assets/pokemon/anim/whismur": [68, "1537a7c947e46f088627a1ab12246048a500af9a77be3973695c7da0f9678b1f"],
	"assets/pokemon/anim/wigglytuff": [54, "4394595240ec2fd992ba5168efb17d31f92400677a97a7c74b89295abc086c78"],
	"assets/pokemon/anim/wooper": [56, "b7ab2a27d4fa76564fbf605160f52cfc470142a5d39e0d6938b7712fe8377d93"],
	"assets/pokemon/anim/yanma": [80, "468f9c97105736b43802aa5acfdf7c9aebf3c07278ea80d755fb77961fb5ab6d"],
	"assets/pokemon/anim/yanmega": [88, "1cc717f2948b219f6426e30410bfde8e751d75f911196b7bc2e1e8f6d5690c41"],
	"assets/pokemon/anim/zangoose": [62, "c7287accc7af7d419164795654cfb725f0877c09b3d4f2fe74867374c9677a6b"],
	"assets/pokemon/anim/zigzagoon": [60, "97da7750bfd81628bb230c35c2a6f9922da33f5367740bc8736c68117a13b8e1"],
	"assets/pokemon/anim/zubat": [68, "94df960bfe549d4b6781ac251f5093b653ca47c90c6853c28125b26e3367f48c"],
	"assets/pokemon/anim/zweilous": [60, "53db9b5dc42feb2ed320b932ca3d74f6506492cb364e8cd71e0a1fb723f9004e"],
	"assets/pokemon/anim8/abomasnow": [240, "b0cfe6758873463d4fe19041f428290b409cfce57bfeacf5ba129439aba5c04f"],
	"assets/pokemon/anim8/abra": [248, "910a06b57299e3d3fbeb3490f93fa371a098c54cfb4e9d0d8e6a4d8b4ea41b0a"],
	"assets/pokemon/anim8/absol": [224, "caabf502d78f888f06df6a96038f42e4af5fbfd02328ef38efc05133a4b8e2d9"],
	"assets/pokemon/anim8/aegislash": [296, "12a9ec66ebc7cab23f419e604a365b825dfbc4534eb2d10e3daa970ed56b1322"],
	"assets/pokemon/anim8/aerodactyl": [240, "3412da93d68201d55f99c2f4c9a2872448c1f0b390d79d630014be81f3620d4a"],
	"assets/pokemon/anim8/aggron": [288, "ef7104d2b647d7f3040080a70256c5d4ab88f032ca9a32de74ad53b51f67209e"],
	"assets/pokemon/anim8/aipom": [240, "be20f07c2e7d010286fbd34b071fc52dad99e42ec5f31ed5eb4cc5b103bcf5b8"],
	"assets/pokemon/anim8/alakazam": [208, "e809e2692040ed213c2ab3aa8ff58c481085da1f1f3cc7d1ce622718652a9f52"],
	"assets/pokemon/anim8/ambipom": [312, "5929a39151fb8d50a393c567088bc32d85cde5b5a451e3df8ad2b09cc3c16c9b"],
	"assets/pokemon/anim8/ampharos": [208, "5b6edf5298257df9d15239351de3d37017b8d9236b29c6af8d846a0158011de0"],
	"assets/pokemon/anim8/annihilape": [224, "22c9d708b5141bf6faf1171eb72e2c5ac368f3f74e78338d7beca8b29a362c79"],
	"assets/pokemon/anim8/anorith": [264, "f38547b373b7c27ac143e7df883ca5bdcc98ff33a3aee1e73c81430d2fa5c00a"],
	"assets/pokemon/anim8/arbok": [232, "49d139490b4146dae4f93b2352d53a43fbbbcb1bd37a28281985a9e829bd0d02"],
	"assets/pokemon/anim8/arcanine": [232, "ddd95f49ed1901b66db559e07b21e01d6ebafc1b7b6788f07a87dfec0e43b165"],
	"assets/pokemon/anim8/arctibax": [232, "afdfde2ba1c004a70b22f989e170647b66566bb2f272de83913eab6a3484262d"],
	"assets/pokemon/anim8/ariados": [240, "4db1ba7b8f0c41a25d373a9aa1e5b2acefae8426ef4c17a0aa553504f4506eb4"],
	"assets/pokemon/anim8/armaldo": [224, "fffa43253ead7c48a88127273239a04483e78e6e68f65fefd4f8bab1ef120ffa"],
	"assets/pokemon/anim8/aron": [192, "78ff3c6e9c9eb0fe67e721e85df68ecffe0aefdf9e78de220dbd14701934c636"],
	"assets/pokemon/anim8/azumarill": [248, "5f53c72064172d7a8647b4e7e08fa10880ce01e81c6fbca67a8dbc52da3f4ccc"],
	"assets/pokemon/anim8/azurill": [208, "2f59b1def43137bed232800583212f70136dfd0de579e96930177858da030238"],
	"assets/pokemon/anim8/bagon": [200, "c1d1bf9dc98693c94d79514859df8e890fd85bfbf451f8b27667cbd9035b39e9"],
	"assets/pokemon/anim8/bastiodon": [232, "0065008bc04f1d9df05a61466c351722209953f82310bf8f5396a8f39c9f0d1e"],
	"assets/pokemon/anim8/baxcalibur": [216, "d2b49161da1500c528527f7de6669773d7dfe6406f540fb3d637ae935ea4698c"],
	"assets/pokemon/anim8/beedrill": [288, "4bf8f28e4a0bf8b54e025589aae0b5ef85fe8f4bd0da1dbfdc38d518d399a23b"],
	"assets/pokemon/anim8/beldum": [280, "cd323db40bdb5e0bddc02519b6db4c7e1a5c817bc02a57aadbaedc51df34414f"],
	"assets/pokemon/anim8/bibarel": [216, "45b2a4626e094e335cb322ce3143d349db055914b145bfac677bcbd292375f9f"],
	"assets/pokemon/anim8/bidoof": [192, "534d064ad46b5cefd931e9e3a303811b09f270851aec15b8389cde0a63cdb5a9"],
	"assets/pokemon/anim8/bisharp": [248, "6be6e653de9c2fcfc58297a569dcd4c0a9b2ff187cccff9030717dcb2a22a0cc"],
	"assets/pokemon/anim8/blastoise": [216, "a45d3b55a683711a46986db27790186906e043f5bbb3fbc6b777794d34e2b2a9"],
	"assets/pokemon/anim8/blaziken": [264, "66978f5c9c7329489fc410239725f58a0eb03e7dc7aefa92ad037ff643b9f928"],
	"assets/pokemon/anim8/blipbug": [240, "48bcafa70900b8617cde0b2fd83d3a5243915152343c973ca1aef6889d5951a8"],
	"assets/pokemon/anim8/blissey": [248, "174a95c498b658303d0da173812eaf3bd69b2a086130ed8ebca53a3469ab97fd"],
	"assets/pokemon/anim8/boldore": [184, "6dcf0df96c03b3f5ccbcf4a64fc14ac32de1be447089bbbe482897595af73d6f"],
	"assets/pokemon/anim8/bounsweet": [224, "fab28ea68e15918e29583e5cbc0cd1dee8234c4373a49f2d8ee4567efdd1fed4"],
	"assets/pokemon/anim8/braviary": [256, "08b8f79b592d5272ab230af9a4e6107217d3cde484639f74c53ddc844252dab5"],
	"assets/pokemon/anim8/bronzong": [288, "940e4d7f5ad9dae648a987cbdf75f991962127039df999ff02ff447d52cfd7ca"],
	"assets/pokemon/anim8/bronzor": [288, "88eebb5aa5424c3e48a91cbf6470b194275004e8b95d89d1ebc14eb633fe9f30"],
	"assets/pokemon/anim8/bruxish": [280, "6cc58245b684a64247c417825aa8b15bdfde49cc7b3fbe2803d944f35939a496"],
	"assets/pokemon/anim8/budew": [232, "fae9e53c8ba53b57185f1b3117977534dade3eab9a06394555ef6c0b336967d2"],
	"assets/pokemon/anim8/bulbasaur": [184, "3d958e6f58727ff049316c73f638194b4d6e9415f333ed53ba288bf349ee521c"],
	"assets/pokemon/anim8/butterfree": [336, "7f9ccb5237cf54f47adae121fd562edab46532f8f2071f9831ccc2432e883ed0"],
	"assets/pokemon/anim8/carnivine": [280, "57807079a35f3a3a0f613958125897dc2a7c2b5695c86d5275972012cf56df7f"],
	"assets/pokemon/anim8/caterpie": [176, "2cc33671d1b32c901c5abdf52c9c337f09d4e97814dc1228371b46375b9e2078"],
	"assets/pokemon/anim8/centiskorch": [224, "b220686b133232a3d47cc3ca398f32ab4d0a7a319ce4e58aa10355dcc2e6e99e"],
	"assets/pokemon/anim8/cetitan": [184, "d578c679de37b997ee42bb49cf39e7c175fe0ce2af0d0a9b33cdf6df5a1a5856"],
	"assets/pokemon/anim8/cetoddle": [288, "45991c6aca99638b56b1a863a492a80286967ecfa881e7ce895a17acc744266b"],
	"assets/pokemon/anim8/chandelure": [256, "2d70c132b233a7c6270395b457ed1a2f4b1353117060aa7619b1e7798da67f8d"],
	"assets/pokemon/anim8/chansey": [216, "715aaf7ef4fa09d0053ba8545f3426a859d6bbc1c4231fdf75e113d74db2f101"],
	"assets/pokemon/anim8/charizard": [224, "736eb7d235e609457b68654a9a34570be6c41018c9128899aa60a197668ef91c"],
	"assets/pokemon/anim8/charmander": [192, "88f9660a54167139bf339c99c5f33de4f9bbbc884bf4ba8f1e1272e0fa743ce6"],
	"assets/pokemon/anim8/charmeleon": [208, "8c82efa19c47f7923e659222ab0e49707cd5730458474a9b8397f3b51bf26156"],
	"assets/pokemon/anim8/chesnaught": [216, "b871082654355a246e162a4d631cd139cb5119c5100c17edf94d2e70366d7b68"],
	"assets/pokemon/anim8/chespin": [216, "706a985d8cc8541ee1f0808511365d0c5ae56406129a6208d92f2e7ad70ec5b5"],
	"assets/pokemon/anim8/cloyster": [200, "e279c37d2f5dbdcdfa5fcb090fecbbd30f0f3585dbc932f690efa23a16893c0d"],
	"assets/pokemon/anim8/combusken": [216, "e2736781434eb0cf434098241205da1fe07032fe451acd68aee96e499447711f"],
	"assets/pokemon/anim8/conkeldurr": [232, "1f41adb8ccb32d61a37191dff08c7c98204f7755f38bf52250dfda40b00d2f40"],
	"assets/pokemon/anim8/corviknight": [272, "618caa214b8256173ffdff3a3d9dcc97cee733c29d031cfd555daa3c1b31672e"],
	"assets/pokemon/anim8/corvisquire": [264, "410701e2b308ea28aac37e06706e841b8e6cef3f90c25e2a3c64f4cd7f7f22be"],
	"assets/pokemon/anim8/crabominable": [224, "6630cdcbbe6cfff59fd5a4d0b62a4e6d17e0b3ff5a5c26122495ae6ebb657c87"],
	"assets/pokemon/anim8/crabrawler": [224, "71722d2ef76bb4950482f97e0f325650776f02a9c7e8b5c72f7421dd57db67dc"],
	"assets/pokemon/anim8/cranidos": [240, "c1bc7146a8a5601b1f0e4aac7bb45bf2240cce529400672e141e851fb51d8fb8"],
	"assets/pokemon/anim8/crobat": [256, "7166272b474236182f8fe9f2c54c65d2939fa4b958006ad700b665821bd626b7"],
	"assets/pokemon/anim8/crocalor": [208, "b0834c34a5602ffe38e91b32bf2f96da6bdce06c69768036fda29e76e40a94dc"],
	"assets/pokemon/anim8/cutiefly": [240, "e6b026d711d30cb4218ad8669eae3e2e713662e9660cdef54a0d38663952d3fe"],
	"assets/pokemon/anim8/cyndaquil": [192, "b28e3a09bc93f896c2dc779363edd08fdaae1ca29f1f519b3bcf1635cf33a2bf"],
	"assets/pokemon/anim8/darmanitan": [240, "79cc51b7c28e3993ae483202da1c2d19462484c36c3587713414461ad697127a"],
	"assets/pokemon/anim8/darumaka": [224, "d0564a7db3c3fc4b228e8c180c0452f5c876cecc3960e450fbc942eb5da20dbd"],
	"assets/pokemon/anim8/deino": [208, "89e733cab881cf6c949d571c9d2d367bfd253f23a35e5af3a570553e801d57dd"],
	"assets/pokemon/anim8/dewott": [184, "bb7e5a3c6c931155d013287c6f9c8797ba7d8c537fdce3ff9eb13503f46bd9ae"],
	"assets/pokemon/anim8/dodrio": [280, "b7c6b4b1a74f0e04b50dc028a42955ed250c03c48cadf995904f33871d8da5ea"],
	"assets/pokemon/anim8/doduo": [280, "88f20204303b2c549ddf65485ad2ebb644a75fed5577c14814c78d4e6229a30f"],
	"assets/pokemon/anim8/donphan": [160, "8fb0dab80cc976d6ac0eced96dd6a058eac77902971b57a0af1a9dc1447b4dcb"],
	"assets/pokemon/anim8/dottler": [232, "9f4ed1806c3f3fecffafbc32565ee9dd80639298589e1367899e16019fc052d7"],
	"assets/pokemon/anim8/doublade": [240, "4aab648054729e61f862c56d8b48a3b8a08bb388b1ebc25975562083545335f3"],
	"assets/pokemon/anim8/drifblim": [320, "e6157a292685364b9ff11d56a94139998cbf427c2667773930e0693ba5864c10"],
	"assets/pokemon/anim8/drifloon": [232, "b6172818d1aa58f13210b30d7f531026845c75a2cff69800fcd667fcd91d9bc1"],
	"assets/pokemon/anim8/drizzile": [200, "1ce03fb641d33c3f3a2cf09818251e2fe86cc82f2ecef038cc68edc67e9d94ab"],
	"assets/pokemon/anim8/drowzee": [216, "d2a078029508ddc4359a38fe0d61e199c928438b6410f85cf41fdd692caa4d9f"],
	"assets/pokemon/anim8/duosion": [272, "fe0a529a4ddf93a852549a8a71f9b675e5ebf0b739a99aff17844bca60d0cda9"],
	"assets/pokemon/anim8/dusclops": [200, "87f32efa64973c4fc86fc3ad68a5a7269f259fbc52b1da2a167342629a489c78"],
	"assets/pokemon/anim8/dusknoir": [192, "3462887de2c78f5721bcc03884c1c55ef71dba937533dcf67d3e69d184326989"],
	"assets/pokemon/anim8/duskull": [272, "6542053bfae13ca134f025a8c8b79612d8dd1f690e48f1f0ba2476f927d66c77"],
	"assets/pokemon/anim8/eevee": [216, "bd45efc9d22f8ef743c5b99f10ae048b1e9515f515b02c41ad5de2c6ff119b03"],
	"assets/pokemon/anim8/ekans": [240, "ab77ccedae52a8db784454366a27cbfa49ec7f79ee245a5f795bf3fa80553380"],
	"assets/pokemon/anim8/eldegoss": [288, "d3e9d2801e2160783a2009ba3f706c2e6fb4c0aeda424ef8f0f39bfd89793068"],
	"assets/pokemon/anim8/electabuzz": [224, "0ca8c378dcd55d6311c4cc50e5eece167ed5231f0b321d489b6b00648a2d9b5d"],
	"assets/pokemon/anim8/electivire": [208, "26a5abb887eebf4b2021a2ed0ceb13ccf8dcd6c8c05801288bd2a4020e19cc95"],
	"assets/pokemon/anim8/elekid": [248, "af2e35244715b7625dc91dadfc3d8fbdfce50e823d85addc07d6ba3baadcdf66"],
	"assets/pokemon/anim8/empoleon": [240, "63b122adfde4c08c590dac7d95db331f90d22b15513c745fabc1ad466aade45f"],
	"assets/pokemon/anim8/espeon": [208, "61bb30e58d5f1ba443e56f8d59e6e350c7b8dce503920bba3fb1ab8fb2e5216c"],
	"assets/pokemon/anim8/exploud": [224, "9309efa211a89cc3e6d9425e3b722d35216f7587c1d0401311b9eb41ac52519c"],
	"assets/pokemon/anim8/farfetch_d": [216, "caf8554cf0ce595e2eb2376d9a6e0791f35e6d1a0c920c4bf5355bd62b3e8083"],
	"assets/pokemon/anim8/fearow": [288, "8729ab4b2faddbd3dee63566d6657e7bca8dee3c8028c713cafc3dfc6d8bf6c4"],
	"assets/pokemon/anim8/flaffy": [208, "587d87f4c2e31b9cc45bd7a758bda8f949bcf190f763bb3467eeb94e3831db5e"],
	"assets/pokemon/anim8/flareon": [200, "2fe62def4d7ac087bebd47c2bf5be59792f4d81fe44f04171fb07537c3e15288"],
	"assets/pokemon/anim8/fletchinder": [256, "12a7401b57f3b36721bc921cfa9e8529bbce0ae2128592188b87134962e09a8f"],
	"assets/pokemon/anim8/fletchling": [248, "93acbba8ea89729764b2d0ce20d2f217815458989d8b9c96563b716fda75bf16"],
	"assets/pokemon/anim8/floragato": [200, "8fc1e3f2a803a567f96f1d34b2a726f02fde800cc9df00451fd7b4b5876798ef"],
	"assets/pokemon/anim8/flygon": [192, "bdfc4e7a0b9c30b98c74d4a62e40b26a490b7253a496f2d89650e528939d9e25"],
	"assets/pokemon/anim8/frigibax": [232, "9514ac5eda77075ed0984331613ee8c1c7052917b92b6070390afb3bd1b929af"],
	"assets/pokemon/anim8/froslass": [232, "94c408322ed6b38adcc138962dcefb0c72574e9bf5b125cddb8c2556aa82b4c6"],
	"assets/pokemon/anim8/fuecoco": [280, "324eaedba66ed2faa0be1376c9c9706782a14f2e797933e63f06615c088e036f"],
	"assets/pokemon/anim8/gabite": [280, "3910db26086bbe820d803e588619f3fdc79158432d79d3674dbe2b0cf31538ee"],
	"assets/pokemon/anim8/galvantula": [224, "0f5290b5ea2c398b865d621b50f8abc43a3c6586e600cdfc8089cfb760639a08"],
	"assets/pokemon/anim8/garchomp": [272, "785bdae8eac390b513f685229bc1ccf5e0828e253c0b7548cfdfabb986f516a4"],
	"assets/pokemon/anim8/garganacl": [184, "4fb444549b1aecd8e4f30389a86f05ddcbd4fb5bcbd1af147a853e4a658d002b"],
	"assets/pokemon/anim8/gastly": [280, "fd4b8db1fe633bce2ee3766b755b6bc05427e9a53e25fdbba9fa32383dca6b17"],
	"assets/pokemon/anim8/gastrodon_west_sea": [232, "bab2ca2bbefa42b38f0b5f50adf76a2625fdb150f3712be0f5a2a530705d60b2"],
	"assets/pokemon/anim8/gengar": [192, "8d4987d22aabb1294b15755b19399e2fcbb9c81e8fef2ba4ac74c7c4038b0019"],
	"assets/pokemon/anim8/geodude": [216, "2053a578c28798409c52676f47404ade956b85fb0bc22ef6e2bfcabbb430e30a"],
	"assets/pokemon/anim8/gible": [280, "8d2c8876a775adef80d1c79b4913ebc2d27b7627484367ef72a896343d6ef3d5"],
	"assets/pokemon/anim8/gigalith": [240, "e841b6845b1f0f00cb445d4febbd61fb615f34af2134b200e4a5a37f417313f0"],
	"assets/pokemon/anim8/glaceon": [152, "ea80bfbb83def601f7edb4fa5f9584b6c4f3fdf8017bfba4fd39e0441ce5f48e"],
	"assets/pokemon/anim8/glalie": [264, "94b8558e5b9e437dc5310cfa47ab88d871579f26abfa3a20ed4798896acd6650"],
	"assets/pokemon/anim8/golbat": [232, "2ec63abcd9f6592e2df4eb5e921fc03217501dd5d17fed07518b241449dfc6c7"],
	"assets/pokemon/anim8/goldeen": [240, "4f56f4d6a132d7759c3345e6c9c46b18831665d70c0f9412c1e2491dbff7e3f5"],
	"assets/pokemon/anim8/golem": [256, "5671b2efc88406ac9eed9f7eb45def21d00b5ec0c13bf553032e309209d740a2"],
	"assets/pokemon/anim8/gossifleur": [344, "e78c22e1b89c6233b2071ac91bbb7e0f99dca2d67394fc1e9bb11e53141d456f"],
	"assets/pokemon/anim8/graveler": [224, "4e11ac256629a224930c6ccd39cdcca7e22467940a6ffb5aa914cc0c42ae1e70"],
	"assets/pokemon/anim8/grimmsnarl": [200, "6fd267fbead87a5782748b6519946a674655dbec3e2269199fcc9db60c09cc8e"],
	"assets/pokemon/anim8/grookey": [216, "552b5a74a58dfc430357c34146002248dc6d00df97c16f08176fc24f19443c0e"],
	"assets/pokemon/anim8/grovyle": [200, "fed16e42eacbf753c211b8ec6f536627e263d91f77aed83ba99863d753f7f4ac"],
	"assets/pokemon/anim8/growlithe": [232, "ed4e4bebf995db2682a92c6e7cf89d66666722d6bbf705bc77f88f211237df72"],
	"assets/pokemon/anim8/grumpig": [200, "53b0a0214f3785542dfb33914c2052be6aeba35592894e6cc4e5e7b933842ecf"],
	"assets/pokemon/anim8/gurdurr": [192, "6f015eece4f81ddada8bbca0c6168040940aacac56426b0b2ed244f2dd9006f1"],
	"assets/pokemon/anim8/gyarados": [208, "e299717a9a987a1fbb4566edbb86eebf8550c24cd5aa6c1fb7e4f9cb294609b5"],
	"assets/pokemon/anim8/hakamo_o": [216, "34c9ac7b726b2034a9eb42593e42eb420b76ae54959d134c5ba7b513f4175e93"],
	"assets/pokemon/anim8/happiny": [240, "8829a5f3752ee7957fb1c7c27a441fd1706ab36db1786a08b7ff29a43bf8a1a3"],
	"assets/pokemon/anim8/hariyama": [232, "eb30a9d95d7a6ab32aa1762974d73cff5b104b04602148d92b78deca51dcb08c"],
	"assets/pokemon/anim8/hatenna": [224, "dd22fe1e68a4e61b81e64b8244e0f42e26dbe2cbb2f8c6f6faf1af9125a8185f"],
	"assets/pokemon/anim8/hatterene": [256, "03662b865a0486bfff6ba6e0d0b5ff9c9606ab0d6c81c37e2eed1f20bea6c251"],
	"assets/pokemon/anim8/hattrem": [224, "11be8755ec5858e901398a9aeaf9a29be6f37ec6fd570de5552a2a83d87e6098"],
	"assets/pokemon/anim8/haunter": [256, "4c170ad1ff3605c113299b231a2a7b38303eb44d2b9445244c70044324eac4a7"],
	"assets/pokemon/anim8/heliolisk": [248, "b5cf05fe6ca3a3c310d4105f55dd0e648b689965c09af7ba6ecb6abd393109ee"],
	"assets/pokemon/anim8/helioptile": [200, "6e136d88d07bad08a76ee950199b501b1db618d2185961276e116d7d067b16d4"],
	"assets/pokemon/anim8/heracross": [248, "d7ab4fd4a614cbc0b19800f104b7981adfac81fd0562871c512bf07e74def842"],
	"assets/pokemon/anim8/herdier": [224, "d45dde5fc3bfec57c0c3e33fdc8476a586de6bf7911c685038bdf6f09e780c17"],
	"assets/pokemon/anim8/honedge": [240, "d217523ea020b446cf6c927859c4fac805086570f91f6b914790fe5035bac1ca"],
	"assets/pokemon/anim8/hoothoot": [200, "e65fcf257d568b51b86d51457b5ae30f69ce963d9e3179dcb19b14226b6abe50"],
	"assets/pokemon/anim8/horsea": [200, "9b014e455afb419a381d3bd6376885141b6afe0233e284bd063ee7781a3f38d2"],
	"assets/pokemon/anim8/hydreigon": [256, "afad2290f20063d6a2343ec80ec4f1f22f51d30e328149a336a216afe1133575"],
	"assets/pokemon/anim8/hypno": [320, "5e14a04b9b2da3c50e8fb61fdc3d2855e9600f03bc1001da7c4d1d1a18b8b0e8"],
	"assets/pokemon/anim8/igglybuff": [184, "4b026fd15a887fe55a3a2bb0437f9533b8d170202adb45a6c2211633c256ace7"],
	"assets/pokemon/anim8/impidimp": [200, "78546f7bf1a8948231a3355b664bf6f6cffc1b1f5865402710e20df8bca43c2d"],
	"assets/pokemon/anim8/incineroar": [248, "082bd1335ad5888a243d33aea02233da82698ff7735ed136e18c54158021a1c9"],
	"assets/pokemon/anim8/inteleon": [232, "15e28415d343598648fc7299d7e27eeb4d009e6c5761ae4d468ec2c5f3442f45"],
	"assets/pokemon/anim8/ivysaur": [152, "d71216a5c50cbe2e9cf9b8a55ef1d54a8b2b62c814b298ff0df41f812b3a440e"],
	"assets/pokemon/anim8/jangmo_o": [200, "176ad81f9322de4c03c4d616c68746326b0b3c250b55d870854a92d94dc367b7"],
	"assets/pokemon/anim8/jigglypuff": [208, "4f34c883796aca693aec869cf79cd860a0bd0ecf6be634e20fb539ef2f772c9f"],
	"assets/pokemon/anim8/jolteon": [208, "f49103ddd6cbd6fb42268eb7b89dbb2feb154d90d9a6c4440163129e950fd9f1"],
	"assets/pokemon/anim8/joltik": [224, "139374b63c4a383a6c65ea8a28dff1570f14f252497596cb429c888c2830f312"],
	"assets/pokemon/anim8/kabuto": [200, "1f2099c6bd673a5e83c8b9e3ec5dcc00ca87ab2388ed46896e0c0432f1d7f905"],
	"assets/pokemon/anim8/kabutops": [232, "d473f30f00baffad9281050841daa4cd83710353af336d454911622d9ff67b2f"],
	"assets/pokemon/anim8/kadabra": [216, "7ebb4aafd172c83832971a935a0633ec2df94e2897a4cfddf6a5ed6df0af2cd5"],
	"assets/pokemon/anim8/kakuna": [232, "5a7f049abec59e4c6d432a9f43a6b81f483348e0766bdc2282684db12e4d6e2a"],
	"assets/pokemon/anim8/kingambit": [272, "2a67bf6dc308675d4c368a412874ba1c4fd07c50c5493747409771e43777aeb8"],
	"assets/pokemon/anim8/kingdra": [208, "979ee9345216b980c6c881e897310e1768203f71ce177b951bef1a01ef3327d5"],
	"assets/pokemon/anim8/kingler": [256, "c512ecd76cceb5a0938a0fd958756e04ad94d22fafca217ff3931b6d0c4aeafc"],
	"assets/pokemon/anim8/kirlia": [216, "84f2b3ecf007aa0792c0b8b9dd7858c6a2528aada11bc80926c0df987eb287fe"],
	"assets/pokemon/anim8/klang": [320, "4d63d377a14a740e69cd5be37380a1cc06bae3a81fb8dd7491378554271efa6e"],
	"assets/pokemon/anim8/klink": [320, "4903231d39fa25b6bf6192df3d73bc8dfec5fbe9fa57952a9a5fe6f567e7584a"],
	"assets/pokemon/anim8/klinklang": [320, "24c9705bc42d6f7d685595a8909a582a2ec9cf75c371d741e78904931b3de692"],
	"assets/pokemon/anim8/kommo_o": [208, "f09bd256d70cb7859169a85f5c42befd937fb1be67f37da8abbef1ea64fc869e"],
	"assets/pokemon/anim8/krabby": [256, "26b292358e6057e843a74d889e3501a41c673d9cea1a51ac42b288eb8023f617"],
	"assets/pokemon/anim8/kricketot": [240, "ddf7a1cd7f6a68eb549cd3465c49b11c4fc7b953cce62b9327ff329b240a5f5c"],
	"assets/pokemon/anim8/kricketune": [248, "53b55d2edb30d34aa544e746e652d5147b0b428cd09646cab70a8b049db1f6de"],
	"assets/pokemon/anim8/kubfu": [184, "f6357c3f17d6299b93874459e1ec0ec82d6309ad772fd0f2c977ba9876326da6"],
	"assets/pokemon/anim8/lairon": [192, "a50f74a976a1f524ebdd61be603e8b82e4c4d9d8c0edbc61f3d07675d0fb75b5"],
	"assets/pokemon/anim8/lampent": [256, "e841feefbfbb568da4734204116369bbb38b81693c6ab8c23a6492fb364f6eae"],
	"assets/pokemon/anim8/larvesta": [176, "3ef9199b80f9943a1a31e995b817505e8d415830b84ef0c1489bb56acaf3abf5"],
	"assets/pokemon/anim8/larvitar": [200, "a53036f96a8a40eadafc1e4f06938f705e394b44df5ddfcb4aee08c33c40e3fc"],
	"assets/pokemon/anim8/leafeon": [216, "084b71f93a542816bd30694dad34c0b97daee1d0d0cc8755fb6c1f5e5bcccfbc"],
	"assets/pokemon/anim8/leavanny": [192, "2a06d90d4ecdc2a7137997676d34748b674c0e57d0cf793a9bd23d330b7ac0ac"],
	"assets/pokemon/anim8/lickilicky": [200, "f9d49745800a98b5b956798528b10912f977f7c7b0244a5dd09780c7903d6953"],
	"assets/pokemon/anim8/lickitung": [224, "5dfc5e51c54d23530881ba4c51b630d2a4f4c96fa6c1222dea7ba2fd3e297675"],
	"assets/pokemon/anim8/liepard": [216, "6cc80fccca241ef8bad448f542b3b1fccfd3285a37050ebae03ab4274db2d8f2"],
	"assets/pokemon/anim8/lillipup": [216, "7a41ab9f6f5a270ff4d160f2bfedce0f5e754034f779c611faf2380677384239"],
	"assets/pokemon/anim8/linoone": [224, "9d55a9cc4d9d34325a4d1a702eff7a91853eb02c0fc26dfb47d6ef63d4b78c6a"],
	"assets/pokemon/anim8/litten": [248, "eb5552b3351ae35521ece8de25748b8111eac37d3410b08f15180dbb84d21509"],
	"assets/pokemon/anim8/litwick": [152, "45adeaaa774ac033d44952f4c34faaf401e5c13a8bd70b24faec68560a491988"],
	"assets/pokemon/anim8/lombre": [256, "e0828341ca0d0ae44fb2ea0db892095bfc0ce70a9536c1efe6684a53a26221a4"],
	"assets/pokemon/anim8/lotad": [240, "bd4a459bce4ad18ab11d1356e77fdd4078315a0fdd2d192459d42d59670cd2b8"],
	"assets/pokemon/anim8/loudred": [256, "fa5bef80c7ea4292358ab1c201709dc78192b80a469eb18cb0d447080ab08281"],
	"assets/pokemon/anim8/ludicolo": [224, "8d5586864c5a379fdfb8bdbb8a5492438dcd66e4913fc2f7b7b60f18fa58ccf2"],
	"assets/pokemon/anim8/luxio": [232, "78a11367f6d61041b20e36660ee7b8232c501d4d3f201cb7530a0479eb9427b8"],
	"assets/pokemon/anim8/luxray": [232, "aff24c226bc4f4c16733cc787c4364e5bbd17f02717a0a5ebdad76bc8e7fab39"],
	"assets/pokemon/anim8/lycanroc_day": [192, "ead3431b996688b3ffd16ee859d2c20000a5146076c0c36177504b292cdf96e7"],
	"assets/pokemon/anim8/machamp": [224, "b3130e6cd026d1820d02bc27e0f013b61400022dac88cd5fc388806b0cbef9e7"],
	"assets/pokemon/anim8/machoke": [200, "d3ddc1ba28d21700454427b4f0892ba6eda08c24ad75a779d5f5ac2c2c6f54d0"],
	"assets/pokemon/anim8/machop": [192, "97e3216aa232c051a7a226e376fb46d0e8c681578470b23f041e840cf5b99909"],
	"assets/pokemon/anim8/magby": [192, "6fcf48fb52f531c6464dc897b0cc7d8d574623c46b9bc7390662858b958f06fc"],
	"assets/pokemon/anim8/magcargo": [152, "de513c998b88d54e9de8d664020eb68505de318f61d5ebfd39e4bdc0a6a9231a"],
	"assets/pokemon/anim8/magikarp": [256, "621205b6ff02c69ea55eba7a9d3ed1713c7455f4d6838bd0ee9340572206afb8"],
	"assets/pokemon/anim8/magmar": [208, "8967c29a2b75bb722693b959f85738b91b37a4d8cf94dedd0bf02ef4d340f351"],
	"assets/pokemon/anim8/magmortar": [216, "d4fe1c48fbd2ca6639bc87535b143630f6829bf59d7bd6cb38b4182f1db7f7b4"],
	"assets/pokemon/anim8/magnemite": [192, "6882457aecdab628017f001d9b83c79fa3d133ccacf51428aa05f7615ac718d4"],
	"assets/pokemon/anim8/magneton": [208, "1f1ff4b5132ef872311e30e0337ca4575c6a57e2bc17bb9d60e29abd3a3873a9"],
	"assets/pokemon/anim8/magnezone": [288, "0ec4483d4a93c73819ba3cd772b99036837069834361ea4dec088c340009135c"],
	"assets/pokemon/anim8/makuhita": [232, "489b3e0cce2319e73f6c7c731ad18038cf725c7cd255d1db1aef5007eed0400c"],
	"assets/pokemon/anim8/mamoswine": [256, "e89d728508aa15f4134ef9668b17325318490b32e305da10074d5cde1a618344"],
	"assets/pokemon/anim8/mankey": [272, "876a85c10055ed5c70745531dda604495ecd669ab229cdf0ef5b70173904b15d"],
	"assets/pokemon/anim8/mareep": [184, "9f0ec532440f222ee95e1b7774b41d2e5c5ef341f27ef1b5ebd2366c54d0f6d2"],
	"assets/pokemon/anim8/marill": [224, "00e173c5167b00282b85fd03328817a2a5169c6d96cdd6201eeb41ba8abdbbfe"],
	"assets/pokemon/anim8/marshtomp": [208, "bc6668bc663847b54647da2de6a0506bd19d392996fa9ab568588dc5a8873e90"],
	"assets/pokemon/anim8/mega_alakazam": [240, "203b3f68197aa7e4bd6f0dda4083fd14cbae78771fc9882125304dcbaa05b330"],
	"assets/pokemon/anim8/mega_charizard_x": [232, "a18d530c2414407a86615c92ae54937d5b5115e6126d3b174c56d6b764db991f"],
	"assets/pokemon/anim8/mega_charizard_y": [304, "c1ecfd4a350b07561824c2b90d358c1985d1dbba01f26a4ad58f853ca26020f4"],
	"assets/pokemon/anim8/mega_gengar": [192, "17c6955df07ecb201111a8a78944289a01e4aca61841cee0dad41080f97ab535"],
	"assets/pokemon/anim8/mega_tyranitar": [224, "fbcdb8f6672c16c90e3aff74035336848117e7a4e93af005680933416d6d8d1c"],
	"assets/pokemon/anim8/melmetal": [248, "0547de64907e7f8176e41130898884079397903db79e876f530c28f1a3dab4d1"],
	"assets/pokemon/anim8/meowscarada": [184, "97278234ffbe3394cd1879b542750aa9998273d67023dafd05533635a42cd335"],
	"assets/pokemon/anim8/meowth": [160, "85cc3e078d8e1edad98eea22489bdb1089e16af00a9155343737ef64844e8f77"],
	"assets/pokemon/anim8/metagross": [272, "b7fbd90eb69a88067bc746e9a6f25ed5364dfde6a2f526bbb5c54c4e49c5115b"],
	"assets/pokemon/anim8/metang": [272, "ba98c79ef099fb6558cb29afcda8d44ac9082d482b2dedf0cc0b965caa6e313d"],
	"assets/pokemon/anim8/metapod": [264, "637858cfead13281b437af9edc8171437bfb3d6a7cc7c4b4fb522c024f0805e3"],
	"assets/pokemon/anim8/mienfoo": [224, "f4916e6fe77de3cf1aba20308ba242d2d685fbed4df71b398e37798e1984f58d"],
	"assets/pokemon/anim8/mienshao": [176, "790ec3fbe1dc677925290750af2f9cea876bf9fce2b68e8b092ffc3e3dc1a547"],
	"assets/pokemon/anim8/mightyena": [208, "2ed55360a2f0f13ba37b838bfcbf69de0158a547df254eeac9aab2889ed32857"],
	"assets/pokemon/anim8/mimikyu": [224, "aac6cd231aa3bbac331f04d2a1b4338d21ff3ed0223227bda2e584a35a52a1c7"],
	"assets/pokemon/anim8/misdreavus": [288, "20af1fd3e58ab64a8159acb5475081ba3f38f7f4bb4ceb2fea2e11e1cdbb6501"],
	"assets/pokemon/anim8/mismagius": [256, "7ccc63767dd0c33cc9c12da701c7ffb5a1ce1d258997027726da20b8c8cd02d7"],
	"assets/pokemon/anim8/morgrem": [200, "428af9a934311ea20a2a014561d3c89dece9d276f6500b11f657577635b5d91e"],
	"assets/pokemon/anim8/mudkip": [248, "53a532c2d92944e858527ee569ddcabc54d3b0c9b426b2b717a7e9bbef7b5112"],
	"assets/pokemon/anim8/munchlax": [232, "1fe35ffc4b6687d764954c2ee05137305144d7113f6185bce2828c738c218100"],
	"assets/pokemon/anim8/nacli": [216, "3d47678308696b05443221a571f24c0b3b70c132dcb77081af9c05ffe4401c0f"],
	"assets/pokemon/anim8/naclstack": [184, "4d84d0718cf287ff20d1fca25dc873c8c78cdf4809db8c25188c9db3040bd47f"],
	"assets/pokemon/anim8/nidoking": [248, "f546fea5adb886ff442d14c517ea9b4dafa6a8342997dc7234349c78b48b3783"],
	"assets/pokemon/anim8/nidoranm": [224, "b6202673a79ee673d8309690dbfad71a172724f654a73698fb1ccc9c7fd679a5"],
	"assets/pokemon/anim8/nidorino": [216, "9374fd3403b06e4010f5f719f4fc5ff3491079ce1e152d9d773a057961daa7ab"],
	"assets/pokemon/anim8/noctowl": [192, "b91824a2881ba4dd34bea890d9dec25b2f710b61ef7bbdc2411512a13f18a04a"],
	"assets/pokemon/anim8/nuzleaf": [208, "dae7931c420eec96c6bddd58d4a283252df8436e17746a4882ff023634cc89ab"],
	"assets/pokemon/anim8/omanyte": [248, "6a6a704efe263372285bc14679609c73b445ba64e1974fb5edd42de590e333c8"],
	"assets/pokemon/anim8/omastar": [248, "51dfb1609f557250fc84e0c1c5e12b9110e7f1785c0aa6744b37c13edd90a61e"],
	"assets/pokemon/anim8/orbeetle": [288, "6e048a988977a3b63ddca3c68dbb2a3d991edae2e3740b236549b7198d7de4bf"],
	"assets/pokemon/anim8/oshawott": [192, "e1e1c9ea43836777ed7fde716b22216ec771748939cf3280bc47ca13048ee6c4"],
	"assets/pokemon/anim8/palossand": [224, "09232a7ada0a05594821a92cd116e0313217da0ec0cacb640176ef6c0557fc98"],
	"assets/pokemon/anim8/patrat": [208, "d259bd5ead5650fc897d2bcbc1429abb14ffbcbd13293ec3f65367dfd9efcd45"],
	"assets/pokemon/anim8/pawmi": [240, "06a78ac501924c63dd674e86e6b278780f2e981aed90ad657d89a13cd9990337"],
	"assets/pokemon/anim8/pawmo": [216, "e50d2c2af40d86fb382645fec2b81e73afd135bf84b12e1ba837dca4ac4bfef6"],
	"assets/pokemon/anim8/pawmot": [216, "a68c68ec1835b9128a33134584a234a277bbb412fa93fa7c3cabd23375548e2c"],
	"assets/pokemon/anim8/pawniard": [184, "cb85679bd596b7714e4b0ae11ddb2ebc47b9e237d2420fbb41b22bef5ae29472"],
	"assets/pokemon/anim8/persian": [264, "fe64002b3a155ec2fa612f1c87661076112a946511ce00c92ee9cbc4f820a9f1"],
	"assets/pokemon/anim8/phanpy": [216, "e7827955901ab6f449fad66a01bf3186453f7a63991db63ed23ffcd75d1d7abd"],
	"assets/pokemon/anim8/pichu": [248, "c0adba2e3adf3f5d75d911de0fc6a75e6decd864fce39bb3bed4277aff14034c"],
	"assets/pokemon/anim8/pidgeot": [264, "cc16bb08617d743fc85336fdd7767dfbf55ed8a81a358d3f142b77534226a24d"],
	"assets/pokemon/anim8/pidgeotto": [264, "f7235dcfa5da2d62dbce02bd4fc788a4ba85cec0618fdb4b2b36a25877112de0"],
	"assets/pokemon/anim8/pidgey": [272, "737274f41440bfa7b33a72059adc8aabaadfdfe3a708f989ef878996bc9b4eb3"],
	"assets/pokemon/anim8/pikachu": [216, "60fc0f9ee80cb33d6082df05415884f3e4ca2afba7533e14f388b5b8a5c4d04f"],
	"assets/pokemon/anim8/piloswine": [232, "555d28e8aa7406a91c515f1a8f05b7a14faab33aa4252084605934303c2add19"],
	"assets/pokemon/anim8/piplup": [256, "9ef5a9062058f5976981fc8f5b0796494b3d677d8ab2b11f2bab4aca5a02edd7"],
	"assets/pokemon/anim8/poliwag": [224, "f1f705acb724f60938f47a43a25be4d603b554f20695d2fd129acd6a6615376f"],
	"assets/pokemon/anim8/poliwhirl": [152, "544998a6f2078d4f7b2672c3efa3906a5778d68d2246990165f6a256da1d5342"],
	"assets/pokemon/anim8/polteageist": [232, "fb09af1bd89fdfa1f0ae0e1f60707a5d16c30f277957d4d78a0d07017b05e581"],
	"assets/pokemon/anim8/poochyena": [216, "48ec57cf8f82769530cee6fdde058928b58124018b16a4d2e32ece7faca69b17"],
	"assets/pokemon/anim8/porygon": [192, "f74be0cf7b1d6160b40c3f282ce7c588251f600bd82e2f56218325aa05f1ee3b"],
	"assets/pokemon/anim8/porygon_2": [192, "83037de791571290c8410bb0bf406e6e218b90d01dc43e220399372cd4dd207a"],
	"assets/pokemon/anim8/porygon_z": [248, "8a479157893b56d58e3b3ae20f8be9658b2c56a2e471fb567f1670570dfe5efd"],
	"assets/pokemon/anim8/primeape": [224, "b88ae1d80c632ac0127be254614a864a86910655789d41de38dbcae0f9485bc3"],
	"assets/pokemon/anim8/prinplup": [240, "c2a1864cc6f4c02e8cd81244cabe41a4bb29d2536c90f7bd956e085c6c68cb9a"],
	"assets/pokemon/anim8/pupitar": [216, "4dd3bc7236f38e7ce8a7aec99465e92803223c865af9715524b64ba12912a90f"],
	"assets/pokemon/anim8/purrloin": [184, "2e556de1ad7aba939e786513f1c62f15a46ddeef40980a61281adbcd03ba9bd3"],
	"assets/pokemon/anim8/quagsire": [200, "66e8e14fcf8e31ab898fd0a25bbc5d1526dbb775520c5708604d75daa8c12c53"],
	"assets/pokemon/anim8/quaquaval": [248, "6314ff833ea459ce707e0bcce0337c2e5b62f491545852c2c05e62a2d43095ea"],
	"assets/pokemon/anim8/quaxly": [192, "5b9c42c4d607073ef32225972d963a9acc743714b23c6d1804febf55df381cc0"],
	"assets/pokemon/anim8/quaxwell": [232, "e43f8b2bfcbb82178b21c52f0ef73e02ded378db9d8e169154dda9c9c9b2451b"],
	"assets/pokemon/anim8/quilava": [224, "7eb69dab74fba876eba155624fba089d455170c8be9a457c1c1a651151651e3c"],
	"assets/pokemon/anim8/quilladin": [272, "67ddfc27ec12b90692c5ada28ab3894e19b9e60bbe94559317d477f9f65a0bb6"],
	"assets/pokemon/anim8/raichu": [216, "6464c3067ebf013abc9803e34971f0cb6ff107793d0a50e1273c88b978bfd7dc"],
	"assets/pokemon/anim8/ralts": [152, "cbe1e7054745e4d62457eca85ad24ac62c44ae8f5340aa5532d82a2de7fc4bd9"],
	"assets/pokemon/anim8/rampardos": [240, "5f0744d9d04890a2eae522d64e4a7244e9db7e51d80a79addf5f392e9fe24fd0"],
	"assets/pokemon/anim8/raticate": [232, "9eb23e6fea059ce87f56e23daf366294ea626856613c0c6754ca6d4572ebd2ca"],
	"assets/pokemon/anim8/rattata": [232, "071d0e82a80090594e15c0c0997cb0f50ceaf4a7476aaca5394862b0cbef7668"],
	"assets/pokemon/anim8/reuniclus": [240, "f6103114a854a5c1cf95d130923cf314c37cb23dab520f1177df19e07c0d6745"],
	"assets/pokemon/anim8/revavroom": [280, "fd51cc2f34686195d8d8828e14c6440e2b5bdd89a22412251cba81f2839b1da6"],
	"assets/pokemon/anim8/rhydon": [248, "c23a668e45f122b839d9a6000e427b77e0a1460fed8831efa7d54a0dd69ddecf"],
	"assets/pokemon/anim8/rhyhorn": [216, "5deb639f0ecafa566a25be7d25c2bbe4705d187c8b61c183aa0e7f07c6af89a6"],
	"assets/pokemon/anim8/rhyperior": [216, "1f1ea2c24bac38bfca2f4b9447615dcaa736ae3fd943fa60c5e477934665037d"],
	"assets/pokemon/anim8/ribombee": [248, "b0b3f9dfd79c7fa9bbef7fc1d9cae4456d9688fb06a2b77f7022b12ceac99c9d"],
	"assets/pokemon/anim8/rillaboom": [224, "632d0e65ba0c886436744916a7c62960295f0492a4745a5240d8400ca6049b45"],
	"assets/pokemon/anim8/rockruff": [296, "4bf9ee5f97173d1e60b3e0c8301c18f0b9e5f66b5bcadee1de532394419de2ef"],
	"assets/pokemon/anim8/roggenrola": [232, "e66426cc412db6ff60a7b828ba0f0775e05ab393ca18d056170bf36bb31ccfba"],
	"assets/pokemon/anim8/rookidee": [240, "6579f64486b907233826c916a312747261b7d755b96c3f9069912b6865fd905c"],
	"assets/pokemon/anim8/roselia": [248, "572e03fd9a945e2caa4b7ac5495d7eeb825f63cdda1ef187c892f1b74e0be1f6"],
	"assets/pokemon/anim8/roserade": [240, "519e6ed93081e583c2b351ffed71e4f70a73c79aaec425236629e661b8d72f60"],
	"assets/pokemon/anim8/rufflet": [264, "cce223919f0e36ae17be30b3112f2104d81d9674a873a505a0ba630a980c6b7d"],
	"assets/pokemon/anim8/salamence": [232, "2fb21d46dd0586d28f45582b0b8b64c3a14e6d8608a7af8cc1b2d71e408dd943"],
	"assets/pokemon/anim8/sandshrew": [224, "166f587945af0c3057a1def3528faec651966e2bbb9cf360853da5357535664d"],
	"assets/pokemon/anim8/sandslash": [224, "dbd397c5d668ef2d9e2dd65fd65f1fc9eed012ede5e09b99ff7a5d498b93b62e"],
	"assets/pokemon/anim8/sandygast": [176, "11bbdc77e0d0db4feaf98ff61af18cded9f0e666bf10c9c0e3c52dad199acc5d"],
	"assets/pokemon/anim8/sceptile": [208, "b2caaf074e8956ba7785010d848d34a0f8b498141bb74293a042f34f20fdaa37"],
	"assets/pokemon/anim8/scolipede": [192, "ac4f30be294b8bc93b98500876067e4889f802ad7cdc0645af48e3388c02c8e7"],
	"assets/pokemon/anim8/scyther": [216, "6399473743e787cccc5cc0f55847f9b9278273806375552b9344a9f2c4ce48b8"],
	"assets/pokemon/anim8/seadra": [208, "44ab9da726f8df2f5c358bc48843fe18b0ab48edc0c45e548eef6c0f43ae6f6e"],
	"assets/pokemon/anim8/seaking": [208, "67587385aea95b5b0988eb55ee87be659591c6d78101f6634c6d6df1aa877f4c"],
	"assets/pokemon/anim8/sealeo": [208, "419c619910bc52a3b1fc8732287df95e31d0e57ae0ce9d3c9a16603d20f4ed70"],
	"assets/pokemon/anim8/seedot": [232, "56ec80c0a94ebe6670973f5769900ba2391eca63e4f502fea4059d1803cea781"],
	"assets/pokemon/anim8/serperior": [224, "c72053b461c00e9776c10d0a342e8cc28f2cd04ad8a84e987e3471add9e1a466"],
	"assets/pokemon/anim8/servine": [192, "2927aae10b7db5384d229f1dbd5a773bd427ea4b3a22554ae61ab18659cc6518"],
	"assets/pokemon/anim8/seviper": [216, "5a0daa7914ecf948f4263f31f97938a47b5641087530ca5506192710a6eff1f0"],
	"assets/pokemon/anim8/sewaddle": [216, "3b41cc8160fb2948754a370d04e28f553829d49d5b15795f7703e00d83a6a5c8"],
	"assets/pokemon/anim8/shelgon": [208, "e5016f7db78f446787a5ee7eeacd70260cac307b17d70832574d81d9548cf682"],
	"assets/pokemon/anim8/shellder": [176, "ccadc502cca20eb7cc6b119c9bf0bd0dc6d1901ab67d6078e874c3689048ec2d"],
	"assets/pokemon/anim8/shellos_west_sea": [232, "5e6836a473304daa2d5d1a32f094bf6130641d9a025c09e9c54beb34622e95ec"],
	"assets/pokemon/anim8/shieldon": [232, "cddea30bb8aaec4fae743a1f64c76e3042c6ed18272019dc2b497000f1608472"],
	"assets/pokemon/anim8/shiftry": [240, "ccd7d2d2848149d9034c0f8c84031a2df11abb8253ee4cecb5cdc8e0823acc63"],
	"assets/pokemon/anim8/shinx": [272, "475661778ada657066eaed31223bc2f51fad5a80b952e3d8d4155e4a48a25e0c"],
	"assets/pokemon/anim8/sinistea": [240, "28df6f97ed1053c59da245ca52bd24411918eacb4a88649f404a03a2a1e46329"],
	"assets/pokemon/anim8/sizzlipede": [232, "1d5f5708a1f6fed88544996dab8636acd284057c30463bcba19aead2c4076817"],
	"assets/pokemon/anim8/skeledirge": [208, "0d97c1bda4af4cc4d3e975fbb056f66e0e83a5aed1b4a151b1772da4f544f4c2"],
	"assets/pokemon/anim8/slaking": [224, "b5e3be1bb3a2c4dcefab867a68c01eec65ef930a018857f6849086a061c59ae6"],
	"assets/pokemon/anim8/slakoth": [208, "308696d615d7b1b4dc4d6d6c90ba1276fd9bdf4d229a5ca85df004c1a8400197"],
	"assets/pokemon/anim8/slugma": [216, "fa3132926e1bad6f5992691fa93eb54ca718739962e5124e258839f32d785771"],
	"assets/pokemon/anim8/snivy": [200, "683bfa9fe85973ac330681f78d9f4ef87771254acf689423a4b6373d02b2cd32"],
	"assets/pokemon/anim8/snorlax": [224, "3ad225eabb708d04512d599755db765c9c09e0161ddd247afc819ca6be76861e"],
	"assets/pokemon/anim8/snorunt": [232, "875d430306872032d82c51f03dec8c899f60ac1e72e7efadaedb3a8e812416fd"],
	"assets/pokemon/anim8/snover": [256, "9d723c20f54cf257ad2f20b4860522833b89eeac5c293eac5a0d758118d0d26a"],
	"assets/pokemon/anim8/sobble": [208, "0d51eb89fa11e967296a195af3dc9d2b2e45f96bcbdecb8c12c647e18e1ab479"],
	"assets/pokemon/anim8/solosis": [232, "6a8d695162c9753ff25227bd4321a892227fbfcf7152069cf5795351289bd095"],
	"assets/pokemon/anim8/spearow": [264, "afd3d0a6f3401a0abade1c0f73c0e641ff1c7ee70c9be5202a2e3a964771526c"],
	"assets/pokemon/anim8/spheal": [216, "34a6baca4b57ee72a3fed855851aac187b199fef24a2997ee82142c320f1a7c3"],
	"assets/pokemon/anim8/spinarak": [232, "0e64fc2ab7e1a58ba7bb9ccda402c67f38d6f78b1ac82933ed369b81858665e4"],
	"assets/pokemon/anim8/spoink": [280, "e183f29e161c3aeb493e6001c48cef4473698d8aad86da964b99db0fc1715380"],
	"assets/pokemon/anim8/sprigatito": [216, "4ebd00fa3b441e8be7b1c904d69adae54a80e8ef34c9a8a15bfc88fe99eaf384"],
	"assets/pokemon/anim8/squirtle": [192, "ac937da51d30a1f5332045f32a6f446bd247314098bd32f951786f4d68088c59"],
	"assets/pokemon/anim8/staraptor": [224, "d6efc986cba9389fcede51e55f8af5a0112f0046364169f6fb592cac2bd19c32"],
	"assets/pokemon/anim8/staravia": [224, "e779346df01b0f9428d81963d196a879e39fc4c6c357d80a283af8f11ef40120"],
	"assets/pokemon/anim8/starly": [232, "b54ddeb1484215380a436e62540e97a0d18060b295df928a041cc718ad1c46c0"],
	"assets/pokemon/anim8/steenee": [216, "ab2cd728bc14725475ece924242420a3073f785bf23638445a5819100aff4610"],
	"assets/pokemon/anim8/stoutland": [208, "0da973949894a221fde19457cc842230b969108b68ba6f358938cbaddc390c7e"],
	"assets/pokemon/anim8/swadloon": [192, "e0549d6165380d7deda38b1df4304a6be98145e3ceceb05b43a2f45da2020f0b"],
	"assets/pokemon/anim8/swampert": [216, "cce4df4619d5bd6fb853f2d470d06ab85fcf47149443488351f553d4dfbd2932"],
	"assets/pokemon/anim8/swellow": [240, "1473f6b2e62564a6c92adf664a2f44434c04700e9f9141a0416a29c0fcdccab6"],
	"assets/pokemon/anim8/swinub": [216, "078a8839b0a29b60c0587521de65477b8b5cc4eee32d885bcaa5af1b26d59877"],
	"assets/pokemon/anim8/sylveon": [200, "8f2eb734e4ffe844e19b3b57af35f3c29485067fdee60acc2bb24df1fb996953"],
	"assets/pokemon/anim8/taillow": [248, "051a46a1820daab5e01f2d0779673de47b16044296be1ec101940a10c60be35f"],
	"assets/pokemon/anim8/talonflame": [264, "73c2ec04ef3b70a67182316a3337d9041d0540a87fb9a0a37c5d8eb025eb06b7"],
	"assets/pokemon/anim8/tangela": [184, "46265c5355345d6e1f098096d763d137da2a22f6b9b2594645cdea7ab31bb670"],
	"assets/pokemon/anim8/tangrowth": [240, "ceb5eea218c8251a68cc4f9fd966e411995a8434f65b03d6569cb3b9f2b9bdac"],
	"assets/pokemon/anim8/teddiursa": [224, "84ae5aa6c1e2c24d430a08b7769e4619b9bd7a20158c0f2c0022544a45f2aebd"],
	"assets/pokemon/anim8/thwackey": [232, "bbf3a45ea6d3dac9576077dead2d44f9125fa54dacb61643a7f55b6f95493123"],
	"assets/pokemon/anim8/timburr": [192, "6e1311fefd3f89ff89a317f68247fdf7bdfaa0001e798c3e62cc47035eeb5ed0"],
	"assets/pokemon/anim8/togekiss": [296, "284a2e02b20e63bfd412c69e5ccb4446df07c8f1a1ab64119afe0a0ce65c254a"],
	"assets/pokemon/anim8/togepi": [216, "8b9d84e63772e7bc1dc1382167e5384c7970124fba81de383d7682f70e61762c"],
	"assets/pokemon/anim8/togetic": [224, "1e42198fb1b5a175358bd57996db49ffc2a3b101459f40afef088d26c80e3de1"],
	"assets/pokemon/anim8/torchic": [200, "edd1c84bf6f706296424e7c9da8f4e39188e30073a1ee8c28eff9a56158e8f6b"],
	"assets/pokemon/anim8/torracat": [240, "6f66ddc02b6ad6eec79b9c9beb486ee99503c974558583ba6dfadba80f5bbfba"],
	"assets/pokemon/anim8/toxel": [248, "00afaef766cd1c8cfc09ee0b17b4a28c1763f5e3f4a2dc0878243c6821755e7e"],
	"assets/pokemon/anim8/toxtricity": [224, "d1172882fd5bf17280807c334826a4e36b4059bcccabc5b67649dad90c67aad5"],
	"assets/pokemon/anim8/trapinch": [208, "407b3218a92722e71f8a5425702d66c6d8f61eec438fb4190acc6c8a691e8da2"],
	"assets/pokemon/anim8/treecko": [128, "374d11dfcbdc5f7da716ab3b470763acf1f03830b79505ba5b088f393a1f025e"],
	"assets/pokemon/anim8/tsareena": [224, "5d5f9a3ac171a65adece57da91461123e2df84d53fa73adb1262c8eb4852e6d1"],
	"assets/pokemon/anim8/tyranitar": [224, "b2c2822dbf9b99ea5c079bf6217f3c8a05b84f01046585421d83baef949f427a"],
	"assets/pokemon/anim8/tyrantrum": [256, "d940f51ee9b0c1b1ded30471d35e55e2843ed1d7feb97ad458da3e2d37f13ff9"],
	"assets/pokemon/anim8/tyrogue": [192, "b9a7b1e2b4842789a73162f50ffdded1bc199d35b045410fccfce53f87e720f7"],
	"assets/pokemon/anim8/tyrunt": [264, "4f9b7c1f88bb6cdf072a68f05ff7badadb53d5cdfcd49d052a7afbbd4bcb0735"],
	"assets/pokemon/anim8/umbreon": [184, "771238aa67a18db2c2cbf6700460a34f6720c430c0562fedd42604eb74521eb5"],
	"assets/pokemon/anim8/ursaluna": [216, "ab36d85c686767ec7a23ca522c9e3eba898e844e4b953dbfe1c26061f849d8d3"],
	"assets/pokemon/anim8/ursaring": [216, "68b09e078252cc42b07b9d041bef881bd0f0278290cb8db8b685f9ecdde3e953"],
	"assets/pokemon/anim8/vanillish": [256, "78cf74ebdbe9b43531f38d43eb0ecebbc528946833a4044a59d20ab80814810a"],
	"assets/pokemon/anim8/vanillite": [288, "cf34a18b40ec77f2ceab67b2629de8f47899903f72fd2c7363a6e7f6e124fe5a"],
	"assets/pokemon/anim8/vanilluxe": [200, "23a96d2f8787f440e0d671b74098f1f8316474e9a4a0996c90550b3bf96daddd"],
	"assets/pokemon/anim8/vaporeon": [216, "7aeebd7db8c958d92ade5c29a37c1133b46acd02526fbc513f8540bf0236700e"],
	"assets/pokemon/anim8/varoom": [224, "498d0c017c0a311782c824e4a35c7ca3cdd1787ab19be1d15d8fd88f3a1a83a7"],
	"assets/pokemon/anim8/venipede": [208, "53ac16f9d6828f60193e12e8ae3476a848a6ddc926fba97465332ad856e91ebb"],
	"assets/pokemon/anim8/venusaur": [168, "ccc8cb59dcbf427fa7b58d716c041438624e104f28c3f736355329aecb39698a"],
	"assets/pokemon/anim8/vibrava": [224, "70be801b01ad803d9e0d0daf63a86145a5939d8607f05b75d898a244699cd989"],
	"assets/pokemon/anim8/vigoroth": [216, "ee0e6edaf95b9978a2c3a4bbb0a8e97dce993dc3562dea0774717ef9fb0e8f40"],
	"assets/pokemon/anim8/volcarona": [232, "7e88833360a50239d1b631de385447094b4492d0533dfd2a1acd6a2a88f74bc8"],
	"assets/pokemon/anim8/walrein": [224, "b4a6d083dd0a2c291996ca5345098e72d6b62ba381e0371c562647a5f066ff17"],
	"assets/pokemon/anim8/wartortle": [240, "cd5dc0109d602270d9d25847886a8447ee0b98cefa3ef8ce4063691055c9c329"],
	"assets/pokemon/anim8/watchog": [216, "2441febf1134ad96b841b092e3425ca1548292e09fe52fe1ea875c093f53e247"],
	"assets/pokemon/anim8/weedle": [200, "94545f03ea134bdf3d9a9c40634ab8f1caf24b80ce4c7c3123715fa1bf5662eb"],
	"assets/pokemon/anim8/whirlipede": [272, "0518b67167605de1512f8406b4a038ee294c691669b6ad583c124f395f18cb98"],
	"assets/pokemon/anim8/whismur": [272, "63ede21b2139d74474e2895648d005fbcdea68ae7f9aba0e5801456ea8959462"],
	"assets/pokemon/anim8/wigglytuff": [216, "bb1a307c99dbb7b64529a59ab93b04e8e5c4b12104f5b1e00ab78f5ebd2ad7d7"],
	"assets/pokemon/anim8/wooper": [224, "e5467d5f93060afe9bbe10c2b24dc265c5f87963e04fd3912f334240d061ec6c"],
	"assets/pokemon/anim8/yanma": [320, "36141af152a689da84d9559dc27a403053147caabbd436e85f0de4f8485f0494"],
	"assets/pokemon/anim8/yanmega": [352, "27aba9897dd47740bc3036500c3ef51406a8fbe2ebb9af3b273d1bec93ca2dcd"],
	"assets/pokemon/anim8/zangoose": [248, "0d9178f74953468fb9abbf22e4f2fb052a1304c4cf5276b263ff085618651ef8"],
	"assets/pokemon/anim8/zigzagoon": [240, "0fd5b3d46b8c261bef7fc8893ee80ba9e394d099abf451b8989af2e69fa6d264"],
	"assets/pokemon/anim8/zubat": [272, "74d26c66065b39c0ae118a7acf5b5f290f95ed7f62224c9063c12c80f3f88b76"],
	"assets/pokemon/anim8/zweilous": [240, "c066b3a83afd076d70d3fcf0cec5318353b81cbc08f0ff271a22f7c22fba2ac9"],
	"assets/portraits": [486, "d42b981787cf12f228542181124a06f5075235a03758130593e9c9f5e03db798"],
	"assets/types": [32, "12105e0af0a54566fff2d5200c32b887deab16660e67d0e1021082080c3146ed"],
	"assets/ui": [4, "4391344d947f3bafdfa847432a25b99a5a5a03fa83885541595e33bc845be7c7"],
	"assets/ui/detail": [14, "14181de3c61b65691222c6af890f815dca74a20ff73748a712ff763eee47cc97"],
	"assets/weather": [13, "703abfdd32f287b9e872c5ea2ce0e3ed17228de7608bc345ee237c898948daab"],
}

func check(ok: bool, message: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		printerr("FAIL: "+message)

func _check_pins() -> void:
	check(PINS.size()==2782,"2782 file pins")
	check(FOLDER_PINS.size()==781,"781 art folder pins")
	for path in PINS:
		check(FileAccess.get_sha256("res://"+str(path))==str(PINS[path]),"pin "+str(path))
	for path in FOLDER_PINS:
		var folder: String = "res://"+str(path)
		var names: Array[String] = []
		for file in DirAccess.get_files_at(folder):
			if file.ends_with(".png"):
				names.append(file)
		names.sort()
		var context: HashingContext = HashingContext.new()
		context.start(HashingContext.HASH_SHA256)
		for file in names:
			context.update(("%s %s\n" % [file,FileAccess.get_sha256(folder+"/"+file)]).to_utf8_buffer())
		var expected: Array = FOLDER_PINS[path]
		check(names.size()==int(expected[0]) and context.finish().hex_encode()==str(expected[1]),"folder "+str(path))

func _compare_reference() -> void:
	var output: Array = []
	var exit_code: int = OS.execute(OS.get_executable_path(),PackedStringArray(["--headless","--path",ProjectSettings.globalize_path("res://"),"--script",ProjectSettings.globalize_path("res://tools/roster_wave12_reference.gd")]),output,true)
	var transcript: String = "\n".join(PackedStringArray(output))
	check(exit_code==0,"reference process exited 0")
	for marker in ["SCRIPT ERROR","Parse Error","ERROR:"]:
		check(not transcript.contains(marker),"reference has no "+marker)
	var lines: Array[String] = []
	for raw in transcript.split("\n"):
		var line: String = raw.trim_suffix("\r")
		if line.is_empty() or line.begins_with("Godot Engine v"):
			continue
		lines.append(line)
	check(lines.size()==GOLDENS.size(),"reference line count")
	for i in range(mini(lines.size(),GOLDENS.size())):
		check(lines[i]==GOLDENS[i],"reference line %d: %s" % [i+1,lines[i]])
	if exit_code!=0 or lines.size()!=GOLDENS.size():
		print(transcript)

func _data_checks() -> void:
	var raw: Dictionary = data.parse_file(data.ROSTER_PATH)
	check(data.validate_roster(raw),"valid raw roster")
	check(data.validate_config(cfg,raw),"valid raw ability config")
	check(roster.order.size()==10 and roster.species.size()==10 and roster.hatch.size()==10 and data.same(roster.waves,[12]),"normalized wave")
	for invalid in [true,false,null,"1",1.25,INF,NAN,-1]:
		check(not data.is_int(invalid),"reject invalid integer")
	check(data.is_int(1.0) and data.is_int(1),"accept JSON integral values")
	check(data.same({"a":[1.0,2.0]},{"a":[1,2]}) and not data.same([true],[1]),"numeric-safe recursive equality")
	check(data.same(data.normalize({"n":[1.0,0.5]}),{"n":[1,0.5]}),"normalize numeric types")
	for key in ["schema_version","order","abilities","roster_path","ap_color","background","combat"]:
		var bad: Dictionary = cfg.duplicate(true)
		bad[key] = true
		check(not data.validate_config(bad,raw),"reject config "+key)
	for key in ["power","secondary","count","radius","duration_ms","interval_ms","species","name","source","description","status","requires_target","pattern"]:
		var bad: Dictionary = cfg.duplicate(true)
		bad.abilities.FUTURE_SIGHT[key] = null
		check(not data.validate_config(bad,raw),"reject ability "+key)
	var duplicate: Dictionary = cfg.duplicate(true)
	duplicate.abilities.ICICLE_MISSILE.pattern = "future_sight"
	check(not data.validate_config(duplicate,raw),"reject duplicate pattern")
	duplicate = raw.duplicate(true)
	duplicate.species.doduo.forms[1] = "pichu"
	duplicate.species.doduo.forms[2] = "pichu"
	check(not data.validate_roster(duplicate),"reject base form collision")
	duplicate = raw.duplicate(true)
	duplicate.species.doduo.forms[1] = "aerodactyl"
	duplicate.species.doduo.forms[2] = "aerodactyl"
	check(not data.validate_roster(duplicate),"reject unique collision")
	duplicate = raw.duplicate(true)
	duplicate.species.ralts.combat.hp = true
	check(not data.validate_roster(duplicate),"reject boolean hp")
	duplicate = raw.duplicate(true)
	duplicate.species.ralts.pac_stats[0].atk = 0.25
	check(not data.validate_roster(duplicate),"reject fractional PAC stat")
	duplicate = raw.duplicate(true)
	duplicate.species.doduo.forms[1] = "klink"
	duplicate.species.doduo.forms[2] = "klink"
	check(not data.validate_roster(duplicate),"reject Wave 4 collision")
	duplicate = raw.duplicate(true)
	duplicate.species.doduo.forms[1] = "shieldon"
	duplicate.species.doduo.forms[2] = "shieldon"
	check(not data.validate_roster(duplicate),"reject Wave 5 collision")
	duplicate = raw.duplicate(true)
	duplicate.species.doduo.forms[1] = "lickitung"
	duplicate.species.doduo.forms[2] = "lickitung"
	check(not data.validate_roster(duplicate),"reject Wave 6 collision")
	duplicate = raw.duplicate(true)
	duplicate.species.doduo.forms[1] = "sinistea"
	duplicate.species.doduo.forms[2] = "sinistea"
	check(not data.validate_roster(duplicate),"reject Wave 7 collision")
	duplicate = raw.duplicate(true)
	duplicate.species.doduo.forms[1] = "cyndaquil"
	duplicate.species.doduo.forms[2] = "cyndaquil"
	check(not data.validate_roster(duplicate),"reject Wave 8 collision")
	duplicate = raw.duplicate(true)
	duplicate.species.doduo.forms[1] = "seedot"
	duplicate.species.doduo.forms[2] = "seedot"
	check(not data.validate_roster(duplicate),"reject Wave 9 collision")
	duplicate = raw.duplicate(true)
	duplicate.species.doduo.forms[1] = "rufflet"
	duplicate.species.doduo.forms[2] = "rufflet"
	check(not data.validate_roster(duplicate),"reject Wave 10 collision")
	duplicate = raw.duplicate(true)
	duplicate.species.doduo.forms[1] = "starly"
	duplicate.species.doduo.forms[2] = "starly"
	check(not data.validate_roster(duplicate),"reject Wave 11 collision")
	duplicate = raw.duplicate(true)
	duplicate.species.ralts.forms[1] = "ralts"
	check(not data.validate_roster(duplicate),"reject repeated first form")
	check(data.load_config("res://missing_wave12.json").is_empty(),"missing config safe")
	check(data.load_roster("res://missing_wave12.json").is_empty(),"missing roster safe")
	var earlier: Dictionary = {"species":{"klink":{"sentinel":1}},"order":["klink"],"waves":[1,2,3,4,5,6,7,8,9,10,11],"hatch":[]}
	data.merge_into(roster,earlier)
	data.merge_into(roster,earlier)
	check(earlier.species.klink.has("sentinel") and earlier.order.size()==11 and earlier.waves.size()==12,"merge is additive and idempotent")
	check(data.star_value([10,20,30],0)==10 and data.star_value([10,20,30],4)==30,"clamp star values")
	check(data.scaled(35,50)==53 and data.scaled(20,-101)==0,"AP rounding and clamp")
	var steam: Dictionary = data.ability_for(cfg,"venipede")
	var spin: Dictionary = data.ability_for(cfg,"varoom")
	var steel: Dictionary = data.ability_for(cfg,"rookidee")
	check(data.base_power(steam,1,{"speed":72})==40 and data.base_power(spin,3,{"speed":100})==100 and data.base_power(steel,2,{"defense":20})==20,"displayed base is configured star power")
	check(data.displayed_value(steam,40,50)==60 and is_equal_approx(data.ap_factor("steamroller",-200),0.0),"AP factor and clamp")

	# Every production AP base and scale is also checked against the frozen
	# reference, rather than only comparing values calculated by the same helper.
	var golden_index: int = 3
	for sid in roster.order:
		var info: Dictionary = roster.species[sid]
		var ability: Dictionary = data.ability_for(cfg,sid)
		for star in range(1,4):
			var attack: int = int(info.combat.atk) if star==1 else roundi(float(info.combat.atk)*float(info.star_stats[str(star)].atk))
			var health: int = int(info.combat.hp) if star==1 else roundi(float(info.combat.hp)*float(info.star_stats[str(star)].hp))
			var base: int = data.base_power(ability,star,{"atk":attack,"hp":health})
			var values: PackedStringArray = []
			for ap in [0,50,100]:
				values.append("%d"%data.displayed_value(ability,base,ap))
			var line: String = "W12_SCALE %s star=%d base=%d ap0_50_100=%s" % [str(ability.id),star,base,"/".join(values)]
			check(line==GOLDENS[golden_index],"production scale "+str(ability.id))
			golden_index+=1
		golden_index+=2
	var detached: Dictionary = data.ability_for(cfg,"ralts")
	detached.power[0]=999
	check(int(cfg.abilities.FUTURE_SIGHT.power[0])==20,"ability_for returns a deep copy")

var atlas_sizes: Dictionary = {}

func _check_atlas_rect(rect: Array, path: String) -> void:
	var valid: bool = rect.size()==8
	for v in rect:
		valid = valid and data.is_int(v,-1000000,1000000)
	check(valid,"integral atlas rectangle "+path)
	if not valid:
		return
	if not atlas_sizes.has(path):
		var texture = load(path)
		atlas_sizes[path] = texture.get_size() if texture != null else Vector2.ZERO
	var size: Vector2 = atlas_sizes[path]
	check(int(rect[0])>=0 and int(rect[1])>=0 and int(rect[2])>0 and int(rect[3])>0 and int(rect[0])+int(rect[2])<=size.x and int(rect[1])+int(rect[3])<=size.y,"atlas rect within artwork "+path)

func _asset_checks() -> void:
	var forms: int = 0
	var seen: Dictionary = {}
	var clips: int = 0
	var frames: int = 0
	var p: String = "res://assets/pokemon/"
	var shiny: Dictionary = data.parse_file("res://data/roster_wave12/shiny.json")
	check(shiny.forms.size()==25 and shiny.shiny_portraits.size()==25,"shiny form and portrait coverage")
	for sid in roster.order:
		var s: Dictionary = roster.species[sid]
		for form in s.forms:
			if seen.has(form):
				continue
			seen[form] = true
			forms += 1
			for path in ["res://assets/portraits/%s.png"%form,p+str(form)+".png",p+str(form)+"_shadow.png",p+"anim/%s/anim.json"%form]:
				check(FileAccess.file_exists(path),"supplied art "+path)
			var sf: Dictionary = shiny.forms.get(form,{})
			check(not sf.is_empty(),"shiny metadata "+str(form))
			for path in ["res://assets/wave12/shiny_portraits/%s.png"%form,"res://assets/alt_forms/portraits/%s.png"%form,"res://assets/alt_forms/sprites/%s_shiny.png"%form,str(shiny.shiny_portraits.get(form,""))]:
				check(FileAccess.file_exists(path),"shiny art "+path)
			check(sf.portraits.shiny.has("Normal") and sf.portraits.normal.has("Normal"),"normal and shiny portrait atlas entries")
			_check_atlas_rect(sf.sprites.shiny.idle,str(sf.sprite_atlases.shiny))
			for variant in ["normal","shiny"]:
				for emotion in sf.portraits[variant]:
					_check_atlas_rect(sf.portraits[variant][emotion],str(sf.portrait_atlas))
			var directory: String = p+"anim8/%s/"%form
			var meta: Dictionary = data.parse_file(directory+"anim8.json")
			for clip in ["walk","attack","ability"]:
				for direction in ["down","downright","right","upright","up","upleft","left","downleft"]:
					var info: Dictionary = meta.get(clip,{}).get(direction,{})
					var n: int = int(info.get("frames",0))
					clips += 1
					check(n>0 and info.get("durations_ms",[]).size()==n,"metadata "+str(form)+" "+clip+" "+direction)
					var shiny_frames: Array = sf.sprites.shiny.get(clip,{}).get(direction,[])
					check(shiny_frames.size()==n,"shiny clip frame count "+str(form)+" "+clip+" "+direction)
					for i in range(n):
						frames += 1
						if i<shiny_frames.size():
							_check_atlas_rect(shiny_frames[i],str(sf.sprite_atlases.shiny))
						check(FileAccess.file_exists(directory+"%s_%s_%d.png"%[clip,direction,i]),"frame "+str(form)+" "+clip+" "+direction)
						check(float(info.durations_ms[i])>0.0,"positive frame time")
	check(forms==25 and clips==600 and frames==6024,"25 forms, 600 clips, 6024 frames")
	var showcase: Array = detail.showcase(cfg,roster,50)
	check(showcase.size()==10,"showcase has all ten abilities")
	for entry in showcase:
		check(str(entry.markup).contains("[color=#d172ff]") and bool(entry.c2),"purple showcase "+str(entry.name))
		check(FileAccess.file_exists(str(entry.portrait)),"showcase portrait")
	var container = detail.build_showcase(cfg,roster,50)
	check(container.get_child_count()==10,"one showcase label per ability")
	container.free()

func _make_entity(sid: String, stars: int, team: int, cell: Vector2i, uid: String):
	var stats: Dictionary = {"hp":10000,"atk":25,"defense":0,"special_defense":0,"speed":40,"max_pp":100,"range":1,"ability":{"type":"none"},"passive":true}
	if roster.species.has(sid):
		var entry: Dictionary = roster.species[sid]
		stats = entry.combat.duplicate(true)
		if stars>1:
			for key in ["hp","atk","defense","special_defense"]:
				stats[key] = roundi(float(stats[key])*float(entry.star_stats[str(stars)][key]))
	var e = load("res://scripts/combat_entity.gd").new(uid,sid,team,cell,stats)
	e.stars = stars
	e.passive = true
	return e

func _fixture(sid: String, stars: int, c4: bool, synergies: bool = false, crit: bool = false) -> Dictionary:
	var c = load("res://scripts/combat_model.gd").new(42,crit)
	c.use_synergies = synergies
	var u = _make_entity(sid,stars,0,Vector2i(2,2),"caster")
	var t = _make_entity("squirtle",1,1,Vector2i(3,2),"target")
	var second = _make_entity("gastly",1,1,Vector2i(4,2),"second")
	var third = _make_entity("charmander",1,1,Vector2i(7,2),"third")
	var off_line = _make_entity("charmander",1,1,Vector2i(3,3),"off_line")
	var upper = _make_entity("gastly",1,1,Vector2i(3,1),"upper")
	var edge = _make_entity("squirtle",1,1,Vector2i(6,3),"edge")
	var outside = _make_entity("gastly",1,1,Vector2i(6,4),"outside")
	var ally = _make_entity("pikachu",1,0,Vector2i(1,2),"ally")
	var other = _make_entity("bulbasaur",1,0,Vector2i(0,0),"other")
	u.ap = 50
	u.pp = u.max_pp
	u.hp = maxi(1,u.max_hp/2)
	for entity in [u,t,second,third,off_line,upper,edge,outside,ally,other]:
		c.entities.append(entity)
	var rules = null
	if c4:
		rules = load("res://scripts/combat_rules_model.gd").new(load("res://scripts/combat_rules_data.gd").load_config())
		check(rules.attach(c),"C4 attaches")
	var engine = engine_script.attach(c,cfg,roster)
	return {"combat":c,"u":u,"t":t,"second":second,"third":third,"off_line":off_line,"upper":upper,"edge":edge,"outside":outside,"ally":ally,"other":other,"rules":rules,"engine":engine}

func _count(history: Array, kind: String) -> int:
	var n: int = 0
	for ev in history:
		if str(ev.type)==kind:
			n+=1
	return n

func _ability_case(sid: String, stars: int, c4: bool, synergies: bool) -> Dictionary:
	var f: Dictionary = _fixture(sid,stars,c4,synergies)
	var c = f.combat
	var u = f.u
	var t = f.t
	var engine = f.engine
	check(engine!=null,"attach "+sid)
	if engine==null:
		return {}
	var a: Dictionary = data.ability_for(cfg,sid)
	var base: int = data.star_value(a.power,stars)
	var p: int = data.scaled(base,50)
	var secondary: int = data.star_value(a.secondary,stars)
	var count: int = data.star_value(a.count,stars)
	var title: String = "%s star %d C4 %s synergies %s" %[sid,stars,str(c4),str(synergies)]
	var stats: Dictionary = detail.format_ability(cfg,u,roster)
	check(int(stats.base)==base and int(stats.value)==p,title+" AP detail values")
	check(str(stats.markup).contains("[color=#d172ff]%d[/color]"%p),title+" AP purple")
	for rank in range(1,4):
		check(int(stats.star_values[rank-1])==data.scaled(data.star_value(a.power,rank),50),title+" star preview")
	var old_def: int = u.def
	var old_speed: int = u.speed
	var old_cooldown: int = t.cooldown
	t.def=5
	if sid=="rookidee":
		f.off_line.def=4
		f.outside.def=6
	check(engine.cast(u,t),title+" handled")
	check(_count(engine.history,"cast")==1 and _count(c.events,"cast")==1,title+" cast event")
	check(u.pp==(u.max_pp if sid=="doduo" else 0),title+" PP consumed or refunded")
	match sid:
		"ralts":
			check(engine.pending.size()==1 and str(engine.pending[0].kind)=="future_sight" and int(engine.pending[0].due)==2000,title+" delayed batch")
			var expected: Array = ["target","upper","second","off_line","third"]
			var targets: Array = engine.pending[0].targets
			check(targets==expected.slice(0,count),title+" Manhattan target order")
			c.time_ms=1999
			engine.tick()
			check(t.hp==10000,title+" waits until 2s")
			c.time_ms=2000
			engine.tick()
			var splash: int = data.scaled(roundi(base*0.2),50)
			check(t.hp==10000-p-splash*(3 if stars>=2 else 2),title+" overlapping primary and splash hits")
			check((f.third.hp==10000-p)==(stars==3) and f.ally.hp==10000,title+" distant and friendly units untouched unless selected")
		"vanillite":
			check(engine.pending.size()==count,title+" one icicle job per target")
			var cells: Array = [Vector2i(3,1),Vector2i(3,2),Vector2i(4,2)]
			for i in range(engine.pending.size()):
				var job: Dictionary = engine.pending[i]
				check(job.cell==cells[i] and int(job.due)==1000 and str(job.kind)=="icicle",title+" lower-y then lower-x priority")
			c.time_ms=999
			engine.tick()
			check(f.upper.hp==10000,title+" waits")
			c.time_ms=1000
			engine.tick()
			check(f.upper.hp==10000-p and engine.has_status(f.upper,"freeze"),title+" cell damage and Freeze")
			check((t.hp==10000-p)==(stars>=2),title+" additional slots")
			check((f.second.hp==10000-p)==(stars>=3),title+" third slot")
		"venipede":
			var damage: int = data.scaled(roundi(old_speed*base/100.0),50)
			check(u.cell()==Vector2i(7,5),title+" farthest neighbor")
			check(f.off_line.hp==10000-damage and f.outside.hp==10000-damage and t.hp==10000,title+" speed-based damage along path")
			check(_count(c.events,"move")==1 and _count(engine.history,"hit")==2,title+" path event count")
			for victim in [f.off_line,f.outside]:
				if engine.has_status(victim,"flinch") and c4:
					check(int(f.rules.remaining(victim,"flinch"))==3000,title+" Flinch duration")
		"doduo":
			check(t.hp==10000-p and u.cell()==Vector2i(2,2),title+" living target stays in its cell")
			check(u.pp==u.max_pp and str(engine.history.back().detail)=="pp",title+" directly behind restores PP")
		"spoink":
			check(engine.pending.size()==count and engine.pending[0].due==0,title+" bounce queue")
			for i in range(count):
				check(int(engine.pending[i].due)==i*500 and str(engine.pending[i].kind)=="bounce",title+" 500ms cadence")
			engine.tick()
			check(u.cell()==Vector2i(7,5) and f.outside.hp==10000-p,title+" first hop and adjacent hit")
			c.time_ms=499
			engine.tick()
			check(engine.pending.size()==count-1,title+" next hop not early")
			c.time_ms=1500
			engine.tick()
			check(_count(c.events,"move")==count,title+" each hop moves")
		"frigibax":
			check(u.cell()==Vector2i(2,5) and t.hp==10000-p,title+" closest back row cell, target fallback")
			check(engine.has_status(u,"armor_reduction") and engine.has_status(t,"armor_reduction"),title+" self and target armor reduction")
		"rookidee":
			var intended: int = roundi(base*1.5+2*old_def)
			var damage: int = data.scaled(roundi(intended/1.5),50)
			check(u.cell()==Vector2i(7,5) and u.def==old_def+2,title+" gains Defense for both enemies")
			check(f.off_line.hp==10000-damage and f.outside.hp==10000-damage and t.hp==10000,title+" compensation and path damage")
			check(f.off_line.def==3 and f.outside.def==5,title+" each path enemy loses one Defense")
		"fletchling":
			check(u.cell()==Vector2i(7,0) and t.hp==10000-p,title+" moves farthest from target")
			check(u.speed==mini(300,old_speed+data.scaled(secondary,50)) and engine.has_status(t,"burn"),title+" speed and burn")
		"varoom":
			var damage: int = data.scaled(roundi(old_speed*base/100.0),50)
			check(t.hp==10000-damage and engine.has_status(t,"blinded"),title+" speed damage and blind")
			check(engine.pending.size()==1 and str(engine.pending[0].kind)=="spin_retreat" and int(engine.pending[0].due)==100,title+" retreat delayed")
			c.time_ms=99
			engine.tick()
			check(u.cell()==Vector2i(2,2),title+" no early retreat")
			c.time_ms=100
			engine.tick()
			check(u.cell()==Vector2i(7,0),title+" farthest own-row cell")
		"cetoddle":
			check(engine.pending.size()==8 and t.hp==10000,title+" eight delayed adjacent cells")
			for i in range(8):
				var job: Dictionary = engine.pending[i]
				check(job.cell==u.cell()+engine_script.CLOCKWISE[i] and int(job.due)==i*100,title+" clockwise 100ms cadence")
			engine.tick()
			check(t.hp==10000,title+" empty first cell")
			c.time_ms=100
			engine.tick()
			check(f.upper.hp==10000-p and f.upper.cell()==Vector2i(4,0) and f.upper.cooldown==old_cooldown+500,title+" first enemy knocked away")
			c.time_ms=200
			engine.tick()
			check(t.hp==10000-p and t.cell()==Vector2i(3,2) and t.cooldown==old_cooldown,title+" occupied push destination")
			c.time_ms=700
			engine.tick()
			check(f.off_line.hp==10000-p and f.off_line.cell()==Vector2i(4,4) and f.off_line.cooldown==old_cooldown+500,title+" remaining diagonal push")
	check(engine.pending.is_empty(),title+" all scheduled effects resolved")
	return {"history":engine.history.duplicate(true),"events":c.events.duplicate(true),"rng":engine.rng.state}

func _engine_checks() -> void:
	for sid in roster.order:
		for stars in range(1,4):
			for c4 in [false,true]:
				for synergies in [false,true]:
					var first: Dictionary = _ability_case(str(sid),stars,c4,synergies)
					var again: Dictionary = _ability_case(str(sid),stars,c4,synergies)
					check(not first.is_empty() and data.same(first,again),"deterministic "+str(sid))
	# Check target identity vs. cell identity, current AP and stored crit.
	for c4 in [false,true]:
		var f: Dictionary = _fixture("ralts",1,c4,false,true)
		f.u.crit_chance_bonus=1.0
		f.engine.cast(f.u,null)
		check(bool(f.engine.pending[0].crit),"one stored cast critical")
		var after_roll: int = f.engine.rng.state
		f.t.x=0
		f.t.y=5
		f.u.ap=100
		f.combat.time_ms=2000
		f.engine.tick()
		check(f.t.hp==9940 and f.engine.rng.state==after_roll,"Future Sight follows entity and uses live AP, no reroll")
		f = _fixture("vanillite",1,c4)
		f.engine.cast(f.u,null)
		f.upper.x=0
		f.upper.y=5
		f.second.x=3
		f.second.y=1
		f.combat.time_ms=1000
		f.engine.tick()
		check(f.upper.hp==10000 and f.second.hp==9925 and f.engine.has_status(f.second,"freeze"),"Icicle hits replacement at original cell")
		f = _fixture("doduo",1,c4)
		f.t.hp=1
		f.engine.cast(f.u,f.t)
		check(f.t.hp==0 and f.u.cell()==Vector2i(3,2) and f.u.pp==f.u.max_pp,"Drill Peck moves onto killed target and refunds")
		f = _fixture("doduo",1,c4)
		f.second.hp=0
		f.engine.cast(f.u,f.t)
		check(f.u.pp==0,"no refund without behind-target enemy")
		f = _fixture("frigibax",1,c4)
		f.t.x=2
		f.t.y=3
		f.second.x=2
		f.second.y=4
		f.engine.cast(f.u,f.t)
		check(f.t.hp==9925 and f.second.hp==9925 and f.engine.has_status(f.second,"armor_reduction"),"Glaive Rush multiple enemies on line")
		f = _fixture("fletchling",3,c4)
		f.u.speed=295
		f.engine.cast(f.u,f.t)
		check(f.u.speed==300,"Firestarter speed clamp")
		f = _fixture("varoom",1,c4)
		f.u.team=1
		f.t.team=0
		f.engine.cast(f.u,f.t)
		f.combat.time_ms=100
		f.engine.tick()
		check(f.u.cell()==Vector2i(7,5),"team one retreats to y=5")
		f = _fixture("vanillite",2,c4)
		f.u.team=1
		f.t.team=0
		f.ally.team=0
		f.other.team=0
		f.engine.cast(f.u,null)
		check(f.engine.pending[0].cell==Vector2i(1,2) and f.engine.pending[1].cell==Vector2i(3,2),"team one icicle higher y, then x")
	# Flinch RNG is seeded, including the 50% probability.
	var sample: RandomNumberGenerator = RandomNumberGenerator.new()
	var f: Dictionary = _fixture("venipede",1,false)
	sample.seed=12054
	var first_expected: bool = sample.randf()<0.5
	var second_expected: bool = sample.randf()<0.5
	f.engine.cast(f.u,f.t)
	check(f.engine.has_status(f.off_line,"flinch")==first_expected and f.engine.has_status(f.outside,"flinch")==second_expected and f.engine.rng.state==sample.state,"Steamroller exactly one RNG draw per surviving path enemy")
	f = _fixture("ralts",1,false)
	f.engine.cast(f.u,null)
	f.u.hp=0
	f.combat.time_ms=2000
	f.engine.tick()
	check(f.engine.pending.is_empty() and f.t.hp==10000,"dead caster drops delayed cast")
	f = _fixture("spoink",1,false)
	for row in range(6):
		for column in range(8):
			if f.combat.entity_at(column,row)==null:
				f.combat.entities.append(_make_entity("gastly",1,1,Vector2i(column,row),"fill_%d_%d"%[column,row]))
	f.engine.cast(f.u,null)
	f.engine.tick()
	check(f.u.cell()==Vector2i(2,2) and f.engine.pending.is_empty(),"full board no invalid teleport")
	# Compatibility queue: stored critical, moved target, live AP.
	f = _fixture("doduo",1,false,false,true)
	f.u.crit_chance_bonus=1.0
	f.t.crit_reduction=0.5
	check(f.engine.cast(f.u,f.t) and _count(f.engine.history,"crit")==1,"guaranteed critical cast")
	var report: Dictionary = f.engine.hit(f.u,f.t,100,true,"TEST")
	check(int(report.damage)==188,"critical reduction and AP")
	f.t.dodge=1.0
	var hp: int = f.t.hp
	check(not bool(f.engine.hit(f.u,f.t,100,false,"DODGE").landed) and f.t.hp==hp,"guaranteed dodge")
	f.engine.apply_status(f.u,f.t,"paralysis",2000)
	check(bool(f.engine.hit(f.u,f.t,100,false,"PARALYSIS").landed),"paralysis blocks dodge")
	f.t.shield=40
	report = f.engine.hit(f.u,f.t,20,false,"SHIELD")
	check(int(report.absorbed)==30 and int(report.hp_loss)==0 and f.t.shield==10,"normal hit absorbs shield")
	f = _fixture("doduo",1,false,false,true)
	f.u.crit_chance_bonus=1.0
	var ability: Dictionary = data.ability_for(cfg,"doduo")
	var rolled: bool = f.engine.roll_crit(f.u)
	f.engine.schedule(f.u,f.t,ability,20,rolled,500)
	var rng_after_cast: int = f.engine.rng.state
	f.u.ap=100
	f.t.x=0
	f.t.y=4
	f.combat.time_ms=499
	f.engine.tick()
	check(f.t.hp==10000,"queued hit waits")
	f.combat.time_ms=500
	f.engine.tick()
	check(f.t.hp==9940 and f.second.hp==10000 and f.engine.rng.state==rng_after_cast and f.engine.pending.is_empty(),"stored crit and moved target, current AP without reroll")
	f = _fixture("doduo",1,false)
	f.engine.schedule(f.u,f.t,ability,20,false,500)
	f.t.hp=0
	f.combat.time_ms=500
	f.engine.tick()
	check(f.engine.pending.is_empty() and f.second.hp==10000,"dead target not retargeted")
	f = _fixture("doduo",1,false)
	f.engine.schedule(f.u,f.t,ability,20,false,500)
	f.u.hp=0
	f.combat.time_ms=100
	f.engine.tick()
	check(f.engine.pending.is_empty() and f.t.hp==10000,"dead caster drops pending job")
	f = _fixture("doduo",1,false)
	f.engine.schedule(f.u,f.t,ability,20,false,500)
	f.combat.finished=true
	f.engine.execute(f.engine.pending[0])
	check(f.t.hp==10000,"finished fight ignores pending job")
	f = _fixture("doduo",1,false)
	f.t.hp=0
	check(f.engine.cast(f.u,f.t) and f.upper.hp==9955 and f.off_line.hp==10000,"nearest tie uses ascending y then x")
	# Fallback protection, armor, locks, flinch, silence and healing.
	f = _fixture("cetoddle",1,false)
	var engine = f.engine
	var t = f.t
	t.range=4
	check(engine.apply_status(f.u,t,"locked",3000),"fallback lock")
	check(engine.apply_status(f.u,t,"locked",4000) and t.range==1,"lock refresh preserves original range")
	var old_cell: Vector2i = t.cell()
	f.combat._move(t,f.combat.alive(0))
	check(t.cell()==old_cell,"movement hook obeys lock")
	check(engine.cleanse(f.u,t)==1 and t.range==4,"cleanse restores range")
	engine.apply_status(f.u,t,"locked",3000)
	f.combat.time_ms=3000
	engine.tick()
	check(t.range==4 and not engine.fallback_locked(t),"expiry restores range")
	engine.apply_status(f.u,t,"locked",3000)
	engine.reset()
	check(t.range==4 and engine.history.is_empty() and engine.pending.is_empty() and engine.fallback.is_empty() and engine.rng.seed==12054,"reset restores range and seed")
	engine.apply_status(f.t,f.u,"flinch",3000)
	var pp: int = f.u.pp
	check(engine.cast(f.u,f.t) and f.u.pp==pp and engine.blocked_action(f.u),"fallback flinch blocks actions")
	f.combat.time_ms=4000
	engine.tick()
	check(engine.has_status(f.u,"flinch") and not engine.blocked_action(f.u),"flinch remains after 1s halt")
	engine.apply_status(f.t,f.u,"silence",1000)
	check(engine.cast(f.u,f.t) and f.u.pp==pp,"silence prevents casting")
	engine.apply_status(f.u,t,"protect",1000)
	check(engine.fallback_protected(t) and engine.true_hit(f.u,t,100,false,"TRUE")==0,"fallback protects true damage")
	f = _fixture("doduo",1,false)
	f.t.spe_def=20
	f.engine.apply_status(f.u,f.t,"armor_reduction",4000)
	check(int(f.engine.hit(f.u,f.t,40,false,"ARMOR").damage)==40 and f.t.spe_def==20,"fallback armor restored after hit")
	f.u.hp=1
	check(f.engine.heal(f.u,20)==20 and f.u.hp==21,"heal helper")
	for synergies in [true,false]:
		f = _fixture("doduo",1,true,synergies)
		check(f.engine.apply_status(f.u,f.t,"protect",1000),"C4 protect applied")
		check(f.engine.true_hit(f.u,f.t,100,false,"TRUE")==0 and f.t.hp==10000,"C4 protects true damage")
		f = _fixture("doduo",1,true,synergies)
		f.t.dodge=1.0
		f.t.spe_def=100
		f.t.shield=20
		check(f.engine.true_hit(f.u,f.t,100,false,"TRUE")==100 and f.t.hp==9920 and f.t.shield==0,"C4 true damage bypasses armor, AP and dodge but absorbs shield")
		f = _fixture("cetoddle",1,true,synergies)
		check(f.engine.apply_status(f.t,f.u,"burn",3000),"C4 burn applied")
		var before: int = f.u.hp
		var heal_amount: int = int(f.rules.heal_amount(f.u,15))
		check(f.engine.heal(f.u,15)==mini(f.u.max_hp-before,heal_amount) and f.u.hp==mini(f.u.max_hp,before+heal_amount),"C4 healing adjusted once")
	# Cross-wave status stores are visible and cleansed by the Wave 12 engine.
	f = _fixture("cetoddle",1,false)
	var earlier4 = load("res://scripts/abilities_wave4_engine.gd").attach(f.combat)
	var earlier5 = load("res://scripts/abilities_wave5_engine.gd").attach(f.combat)
	var earlier6 = load("res://scripts/abilities_wave6_engine.gd").attach(f.combat)
	var earlier7 = load("res://scripts/abilities_wave7_engine.gd").attach(f.combat)
	var earlier8 = load("res://scripts/abilities_wave8_engine.gd").attach(f.combat)
	var earlier9 = load("res://scripts/abilities_wave9_engine.gd").attach(f.combat)
	var earlier10 = load("res://scripts/abilities_wave10_engine.gd").attach(f.combat)
	var earlier11 = load("res://scripts/abilities_wave11_engine.gd").attach(f.combat)
	check(earlier4!=null and earlier5!=null and earlier6!=null and earlier7!=null and earlier8!=null and earlier9!=null and earlier10!=null and earlier11!=null,"earlier engines attach")
	if earlier4!=null and earlier5!=null and earlier6!=null and earlier7!=null and earlier8!=null and earlier9!=null and earlier10!=null and earlier11!=null:
		earlier4.apply_status(f.t,f.u,"paralysis",3000)
		earlier5.apply_status(f.t,f.u,"wound",3000)
		earlier6.apply_status(f.t,f.u,"burn",3000)
		f.u.range=3
		earlier7.apply_status(f.t,f.u,"locked",3000)
		earlier8.apply_status(f.t,f.u,"armor_reduction",3000)
		earlier9.apply_status(f.t,f.u,"confusion",3000)
		earlier10.apply_status(f.t,f.u,"fatigue",3000)
		earlier11.apply_status(f.u,f.u,"psychic_field",600000)
		earlier11.apply_status(f.t,f.u,"silence",3000)
		f.engine.apply_status(f.u,f.u,"spike_armor",3000)
		f.engine.apply_status(f.u,f.u,"psychic_field",600000)
		f.engine.apply_status(f.t,f.u,"locked",3000)
		earlier8.apply_status(f.u,f.u,"protect",3000)
		check(f.engine.has_status(f.u,"locked") and f.engine.has_status(f.u,"armor_reduction") and f.u.range==1,"sees Wave 7 and Wave 8 fallback")
		f.engine.cleanse(f.u,f.u)
		check(not f.engine.has_status(f.u,"silence") and not f.engine.has_status(f.u,"fatigue") and not f.engine.has_status(f.u,"confusion") and not f.engine.has_status(f.u,"paralysis") and not f.engine.has_status(f.u,"wound") and not f.engine.has_status(f.u,"burn") and not f.engine.has_status(f.u,"locked") and not f.engine.has_status(f.u,"armor_reduction") and f.u.range==3 and f.engine.fallback_protected(f.u) and f.engine.has_status(f.u,"spike_armor") and f.engine.has_status(f.u,"psychic_field"),"Wave 12 cross-wave cleanse restores range and preserves Protect")
		f.engine.apply_status(f.u,f.t,"burn",3000)
		check(earlier5.has_status(f.t,"burn") and not f.engine.fallback.has(f.t.id),"burn delegated to Wave 5")
	for sid in ["ralts","vanillite","spoink","doduo","cetoddle"]:
		f = _fixture(sid,1,false)
		for enemy in f.combat.alive(1):
			enemy.hp=0
		check(f.engine.cast(f.u,null),"handles cast with no enemies")
		var self_cast: bool = sid in ["ralts","vanillite","spoink"]
		check(_count(f.engine.history,"cast")==int(self_cast) and f.u.pp==(0 if self_cast else f.u.max_pp),"no-target contract "+sid)
	check(not f.engine.handles(f.ally) and detail.format_ability(cfg,f.ally,roster).is_empty(),"ordinary unit passthrough")
	check(data.same(engine_script.line_cells(Vector2i(0,0),Vector2i(3,1),false),[Vector2i(1,0),Vector2i(2,1),Vector2i(3,1)]),"line rounding")

func _settle(frames: int = 2) -> void:
	for i in range(frames):
		await process_frame

# The canvas_items stretch keeps the 1920x1080 logical layout. Scan actual
# global rectangles mapped to each target size, including clipped descendants.
func _scan(node: Node, viewport: Rect2, clip: Rect2, factor: Vector2, issues: Array[String], clipped: bool = false) -> int:
	if node is CanvasItem and not node.is_visible_in_tree():
		return 0
	var seen: int = 0
	var bound: Rect2 = clip
	var next_clipped: bool = clipped
	if node is Control:
		var ctl: Control = node as Control
		var logical: Rect2 = ctl.get_global_rect()
		var rect: Rect2 = Rect2(logical.position*factor,logical.size*factor)
		seen += 1
		var shown: Rect2 = rect.intersection(clip) if clipped else rect
		if shown.has_area() and not viewport.grow(1.0).encloses(shown):
			issues.append(str(node.get_path()))
		if ctl.clip_contents or ctl is ScrollContainer:
			bound = clip.intersection(rect)
			next_clipped = true
		if ctl is Label:
			var label: Label = ctl as Label
			if label.autowrap_mode==TextServer.AUTOWRAP_OFF and not label.text.is_empty():
				var face: Font = label.get_theme_font("font")
				var width: float = face.get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.get_theme_font_size("font_size")).x
				if width > label.size.x+1.0 and label.text_overrun_behavior==TextServer.OVERRUN_NO_TRIMMING:
					issues.append(str(label.get_path())+" text width")
	for child in node.get_children():
		seen += _scan(child,viewport,bound,factor,issues,next_clipped)
	return seen

func _layout_checks(game, panel_open: bool) -> void:
	for dimensions in [Vector2(1920,1080),Vector2(1280,720)]:
		var factor: Vector2 = dimensions/Vector2(1920,1080)
		var viewport: Rect2 = Rect2(Vector2.ZERO,dimensions)
		var issues: Array[String] = []
		var shop_rect: Rect2 = game.shop_view.get_global_rect()
		var shop_bound: Rect2 = Rect2(shop_rect.position*factor,shop_rect.size*factor)
		var count: int = _scan(game.shop_view,viewport,shop_bound,factor,issues)
		check(count>10 and issues.is_empty(),"shop %dx%d layout: %s"%[int(dimensions.x),int(dimensions.y),", ".join(issues)])
		# Card roots must not overlap one another. Decorations within a card
		# intentionally overlap its portrait and are not independent cards.
		for i in range(game.shop_view.cards.size()):
			var first: Rect2 = game.shop_view.cards[i].get_global_rect()
			for j in range(i+1,game.shop_view.cards.size()):
				var second: Rect2 = game.shop_view.cards[j].get_global_rect()
				check(not first.intersects(second),"shop cards don't overlap")
		if panel_open:
			var panel = game.unit_detail
			var r: Rect2 = panel.get_global_rect()
			var scaled_rect: Rect2 = Rect2(r.position*factor,r.size*factor)
			issues.clear()
			count = _scan(panel,scaled_rect,scaled_rect,factor,issues)
			check(count>10 and viewport.grow(1.0).encloses(scaled_rect) and issues.is_empty(),"detail %dx%d layout: %s"%[int(dimensions.x),int(dimensions.y),", ".join(issues)])
			var cells: Array = panel.stat_cells.values()
			for i in range(cells.size()):
				var first: Rect2 = cells[i].get_global_rect()
				for j in range(i+1,cells.size()):
					var second: Rect2 = cells[j].get_global_rect()
					check(not first.intersects(second),"detail stat cells do not overlap")
			if panel.ability_description_label!=null:
				var label = panel.ability_description_label
				check(label.get_content_height()<=label.size.y+1.0,"ability description fits")
				check(not panel.ability_name_label.get_global_rect().intersects(label.get_global_rect()),"ability title and text separated")

func _new_game(roster_mode: int, mode: int, wave4: int = 0, wave5: int = 0, wave6: int = 0, wave7: int = 0, wave8: int = 0, wave9: int = 0, wave10: int = 0, wave11: int = 0, collection: int = 0):
	var game = load("res://scenes/main.tscn").instantiate()
	game.area_selection_enabled=false
	game.roster_mode=roster_mode
	game.roster_wave3_mode=1 if roster_mode==1 else 0
	game.abilities_wave12_mode=mode
	game.abilities_wave4_mode=wave4
	game.abilities_wave5_mode=wave5
	game.abilities_wave6_mode=wave6
	game.abilities_wave7_mode=wave7
	game.abilities_wave8_mode=wave8
	game.abilities_wave9_mode=wave9
	game.abilities_wave10_mode=wave10
	game.abilities_wave11_mode=wave11
	game.alt_forms_mode=collection
	game.directions8_mode=1
	game.combat_rules_mode=1
	root.add_child(game)
	game.set_process(false)
	return game

func _main_checks() -> void:
	for gate in [[1,-1],[0,1],[1,0]]:
		var probe = _new_game(int(gate[0]),int(gate[1]))
		await _settle()
		check(not probe.abilities_wave12_on and probe.abilities_wave12_watcher==null and not probe.shop.pool.has("ralts"),"Wave 12 gate")
		probe.queue_free()
		await _settle()
	var independent = _new_game(1,1)
	await _settle()
	check(independent.abilities_wave12_on and not independent.abilities_wave4_on and not independent.abilities_wave5_on and not independent.abilities_wave6_on and not independent.abilities_wave7_on and not independent.abilities_wave8_on and not independent.abilities_wave9_on and not independent.abilities_wave10_on and not independent.abilities_wave11_on and independent.shop.pool.has("ralts") and not independent.shop.pool.has("klink") and not independent.shop.pool.has("shieldon") and not independent.shop.pool.has("lickitung") and not independent.shop.pool.has("sinistea") and not independent.shop.pool.has("cyndaquil") and not independent.shop.pool.has("drifloon") and not independent.shop.pool.has("rufflet") and not independent.shop.pool.has("starly"),"Wave 12 independent of Waves 4–11")
	independent.queue_free()
	await _settle()
	var game = _new_game(1,1,1,1,1,1,1,1,1,1)
	await _settle(4)
	check(game.roster_on and game.roster_wave3_on and game.abilities_wave12_on,"Wave 12 Main enabled")
	if not game.abilities_wave12_on:
		game.queue_free()
		await _settle()
		return
	check(game.abilities_wave4_on and game.abilities_wave5_on and game.abilities_wave6_on and game.abilities_wave7_on and game.abilities_wave8_on and game.abilities_wave9_on and game.abilities_wave10_on and game.abilities_wave11_on and game.shop.pool.has("klink") and game.shop.pool.has("shieldon") and game.shop.pool.has("lickitung") and game.shop.pool.has("sinistea") and game.shop.pool.has("cyndaquil") and game.shop.pool.has("drifloon") and game.shop.pool.has("rufflet") and game.shop.pool.has("starly"),"Waves 4–11 coexist")
	check(game.get_node("Background").texture.resource_path=="res://assets/backgrounds/crystal_cave1.png","Crystal Cave, no Town")
	for sid in roster.order:
		var s: Dictionary = roster.species[sid]
		check(game.shop.pool.has(sid) and str(game.shop.config.unit_tiers.get(sid,""))==str(s.tier),"shop pool "+str(sid))
		check(data.same(game.evolution_config.forms[sid],s.forms),"evolution forms "+str(sid))
		check(data.same(game.synergy_config.species_types[sid],s.types),"synergy types "+str(sid))
		check(game.eggs_config.hatch.species.has(sid),"egg hatching "+str(sid))
		check(game.shop.merge.config.names.has(sid),"merge names "+str(sid))
	game.shop.slots[0]="pikachu"
	game.shop.slots[1]="ralts"
	game._refresh_hud()
	await _settle()
	check(game.shop_view.sprites[0].texture.resource_path=="res://assets/portraits/pichu.png" and game.shop_view.cards[0].tooltip_text.begins_with("Pichu · "),"Pichu shop fix retained")
	check(game.shop_view.sprites[1].texture.resource_path=="res://assets/portraits/ralts.png","Wave 12 shop portrait")
	_layout_checks(game,false)
	var board = game.board.model
	board.units.clear()
	board.level=9
	var sample = load("res://scripts/unit_data.gd").new("ralts#fixture","Ralts","Epic",1,0,0)
	check(board.add_unit(sample),"place actual Wave 12 unit")
	game.board.refresh()
	game._refresh_hud()
	await _settle()
	var mouse: InputEventMouseButton = InputEventMouseButton.new()
	mouse.button_index=MOUSE_BUTTON_RIGHT
	mouse.pressed=true
	var node = game.board.unit_nodes.get(sample.id)
	check(node!=null,"right-click unit node exists")
	if node!=null:
		mouse.position=node.global_position+Vector2(36,36)
		game._input(mouse)
		await _settle()
		check(game.unit_detail.is_open() and str(game.unit_detail.view.get("ability",{}).get("name",""))=="Future Sight","right-click unit detail")
		game.unit_detail.close()
	# Check every star/form, anchored near the bottom right to exercise clamping.
	var index: int = 0
	for sid in roster.order:
		var s: Dictionary = roster.species[sid]
		for stars in range(1,4):
			var unit = load("res://scripts/unit_data.gd").new("%s#detail%d"%[sid,index],str(s.names[stars-1]),str(s.tier),stars,0,1)
			index += 1
			game.unit_detail.show_unit(unit,Rect2(1870,1020,42,42))
			game._abilities_wave12_sync()
			await _settle()
			var a: Dictionary = game.unit_detail.view.get("ability",{})
			check(bool(a.get("c2",false)) and str(a.get("name",""))==str(data.ability_for(cfg,str(sid)).name),"detail "+str(sid)+" star "+str(stars))
			check(str(a.get("markup","")).contains("#d172ff"),"AP purple")
			check(game.unit_detail.portrait_icon.texture.resource_path=="res://assets/portraits/%s.png"%str(s.forms[stars-1]),"detail form portrait")
			_layout_checks(game,true)
			game.unit_detail.close()
	# Wave 12 decoration must not replace the Wave 4 ability footer.
	var w4_unit = load("res://scripts/unit_data.gd").new("klink#w4","Klink","Common",1,5,2)
	game.unit_detail.show_unit(w4_unit,Rect2(900,300,75,75))
	game._abilities_wave4_sync()
	game._abilities_wave5_sync()
	game._abilities_wave6_sync()
	game._abilities_wave7_sync()
	game._abilities_wave8_sync()
	game._abilities_wave9_sync()
	game._abilities_wave10_sync()
	game._abilities_wave11_sync()
	game._abilities_wave12_sync()
	check(str(game.unit_detail.view.ability.get("name",""))=="Gear Grind","Wave 4 detail intact")
	game.unit_detail.close()
	check(board.add_unit(w4_unit),"Wave 4 board unit")
	var w5_unit = load("res://scripts/unit_data.gd").new("shieldon#w5","Shieldon","Rare",1,4,2)
	game.unit_detail.show_unit(w5_unit,Rect2(900,300,75,75))
	game._abilities_wave5_sync()
	game._abilities_wave6_sync()
	game._abilities_wave7_sync()
	game._abilities_wave8_sync()
	game._abilities_wave9_sync()
	game._abilities_wave10_sync()
	game._abilities_wave11_sync()
	game._abilities_wave12_sync()
	check(str(game.unit_detail.view.ability.get("name",""))=="Iron Defense","Wave 5 detail intact")
	game.unit_detail.close()
	check(board.add_unit(w5_unit),"Wave 5 board unit")
	var w6_unit = load("res://scripts/unit_data.gd").new("lickitung#w6","Lickitung","Uncommon",1,3,2)
	game.unit_detail.show_unit(w6_unit,Rect2(900,300,75,75))
	game._abilities_wave6_sync()
	game._abilities_wave7_sync()
	game._abilities_wave8_sync()
	game._abilities_wave9_sync()
	game._abilities_wave10_sync()
	game._abilities_wave11_sync()
	game._abilities_wave12_sync()
	check(str(game.unit_detail.view.ability.get("name",""))=="Lick","Wave 6 detail intact")
	game.unit_detail.close()
	check(board.add_unit(w6_unit),"Wave 6 board unit")
	var w7_unit = load("res://scripts/unit_data.gd").new("sinistea#w7","Sinistea","Uncommon",1,6,2)
	game.unit_detail.show_unit(w7_unit,Rect2(900,300,75,75))
	game._abilities_wave7_sync()
	game._abilities_wave8_sync()
	game._abilities_wave9_sync()
	game._abilities_wave10_sync()
	game._abilities_wave11_sync()
	game._abilities_wave12_sync()
	check(str(game.unit_detail.view.ability.get("name",""))=="Tea Time","Wave 7 detail intact")
	game.unit_detail.close()
	check(board.add_unit(w7_unit),"Wave 7 board unit")
	var w8_unit = load("res://scripts/unit_data.gd").new("cyndaquil#w8","Cyndaquil","Uncommon",1,7,2)
	game.unit_detail.show_unit(w8_unit,Rect2(900,300,75,75))
	game._abilities_wave8_sync()
	game._abilities_wave9_sync()
	game._abilities_wave10_sync()
	game._abilities_wave11_sync()
	game._abilities_wave12_sync()
	check(str(game.unit_detail.view.ability.get("name",""))=="Wheel of Fire","Wave 8 detail intact")
	game.unit_detail.close()
	check(board.add_unit(w8_unit),"Wave 8 board unit")
	var w9_unit = load("res://scripts/unit_data.gd").new("drifloon#w9","Drifloon","Rare",1,2,2)
	game.unit_detail.show_unit(w9_unit,Rect2(900,300,75,75))
	game._abilities_wave9_sync()
	game._abilities_wave10_sync()
	game._abilities_wave11_sync()
	game._abilities_wave12_sync()
	check(str(game.unit_detail.view.ability.get("name",""))=="Tailwind","Wave 9 detail intact")
	game.unit_detail.close()
	check(board.add_unit(w9_unit),"Wave 9 board unit")
	var w10_unit = load("res://scripts/unit_data.gd").new("kabuto#w10","Kabuto","Rare",2,0,1)
	game.unit_detail.show_unit(w10_unit,Rect2(900,300,75,75))
	game._abilities_wave10_sync()
	game._abilities_wave11_sync()
	game._abilities_wave12_sync()
	check(str(game.unit_detail.view.ability.get("name",""))=="Protect","Wave 10 detail intact")
	game.unit_detail.close()
	check(board.add_unit(w10_unit),"Wave 10 board unit")
	var w11_unit = load("res://scripts/unit_data.gd").new("blipbug#w11","Blipbug","Common",2,0,2)
	game.unit_detail.show_unit(w11_unit,Rect2(900,300,75,75))
	game._abilities_wave11_sync()
	game._abilities_wave12_sync()
	check(str(game.unit_detail.view.ability.get("name",""))=="Expanding Force","Wave 11 detail intact")
	game.unit_detail.close()
	check(board.add_unit(w11_unit),"Wave 11 board unit")
	# Use the real fight setup path with the C4 adapter attached first.
	var field_unit = load("res://scripts/unit_data.gd").new("vanillite#fight","Vanillite","Rare",2,1,2)
	check(board.add_unit(field_unit),"free fight cell vanillite")
	game.board.refresh()
	game.economy.round_number=6
	if game.lobby!=null:
		for stage in range(2,7):
			game.lobby.advance_stage(stage)
	game.start_fight()
	await _settle(3)
	var c = game.combat
	check(c!=null and c.abilities_wave12!=null and game.combat_rules!=null and c.abilities_wave4!=null and c.abilities_wave5!=null and c.abilities_wave6!=null and c.abilities_wave7!=null and c.abilities_wave8!=null and c.abilities_wave9!=null and c.abilities_wave10!=null and c.abilities_wave11!=null,"real Main attaches all nine C2 engines after C4")
	check(game.combat_view.get_script().resource_path=="res://scripts/combat_view8.gd" and game.combat_view.animator.get_script().resource_path=="res://scripts/sprite_animator8.gd","live 8-direction view")
	check(not game.board.grid_visible(),"battle grid hidden")
	if c!=null and c.abilities_wave12!=null:
		var sample_entity = null
		var wave4_entity = null
		var wave5_entity = null
		var wave6_entity = null
		var wave7_entity = null
		var wave8_entity = null
		var wave9_entity = null
		var wave10_entity = null
		var wave11_entity = null
		for entity in c.entities:
			if entity.team==0 and entity.species=="klink":
				wave4_entity=entity
			if entity.team==0 and entity.species=="shieldon":
				wave5_entity=entity
			if entity.team==0 and entity.species=="lickitung":
				wave6_entity=entity
			if entity.team==0 and entity.species=="sinistea":
				wave7_entity=entity
			if entity.team==0 and entity.species=="cyndaquil":
				wave8_entity=entity
			if entity.team==0 and entity.species=="drifloon":
				wave9_entity=entity
			if entity.team==0 and entity.species=="kabuto":
				wave10_entity=entity
			if entity.team==0 and entity.species=="blipbug":
				wave11_entity=entity
		game.combat_view.sync_animation()
		var sprite_script = load("res://scripts/sprite_animator8.gd")
		for e in c.entities:
			if e.team!=0 or not roster.species.has(e.species):
				continue
			if e.species=="vanillite":
				sample_entity=e
			var visual: Dictionary = game.combat_view.visual_of(e)
			var frame: Dictionary = sprite_script.sprite_frame8(e.species,e.stars,str(visual.state),str(visual.facing),float(visual.state_ms),float(visual.state_total_ms))
			check(not bool(visual.flip_h) and str(frame.get("path","")).begins_with("res://assets/pokemon/anim8/"),"anim8 + no flip "+e.id)
		check(sample_entity!=null,"Wave 12 combat unit present")
		if sample_entity!=null:
			game.unit_detail.show_entity(sample_entity,Rect2(900,300,75,75))
			game._abilities_wave12_sync()
			await _settle()
			check(bool(game.unit_detail.view.ability.get("c2",false)),"live combat entity detail")
			var old: int = int(game.unit_detail.view.ability.value)
			sample_entity.ap+=100
			game._refresh_unit_detail()
			check(int(game.unit_detail.view.ability.value)>old,"live AP refresh")
			_layout_checks(game,true)
			game.unit_detail.close()
			sample_entity.pp=sample_entity.max_pp
			c.cast(sample_entity,null)
			check(_count(c.abilities_wave12.history,"cast")>0,"real combat cast dispatch")
			if wave4_entity!=null:
				wave4_entity.pp=wave4_entity.max_pp
				c.cast(wave4_entity,null)
				check(_count(c.abilities_wave4.history,"cast")>0,"Wave 4 combat dispatch retained")
			if wave5_entity!=null:
				wave5_entity.pp=wave5_entity.max_pp
				c.cast(wave5_entity,null)
				check(_count(c.abilities_wave5.history,"cast")>0,"Wave 5 combat dispatch retained")
			if wave6_entity!=null:
				wave6_entity.pp=wave6_entity.max_pp
				c.cast(wave6_entity,null)
				check(_count(c.abilities_wave6.history,"cast")>0,"Wave 6 combat dispatch retained")
			if wave7_entity!=null:
				wave7_entity.pp=wave7_entity.max_pp
				c.cast(wave7_entity,null)
				check(_count(c.abilities_wave7.history,"cast")>0,"Wave 7 combat dispatch retained")
			if wave8_entity!=null:
				wave8_entity.pp=wave8_entity.max_pp
				c.cast(wave8_entity,null)
				check(_count(c.abilities_wave8.history,"cast")>0,"Wave 8 combat dispatch retained")
			if wave9_entity!=null:
				wave9_entity.pp=wave9_entity.max_pp
				c.cast(wave9_entity,null)
				check(_count(c.abilities_wave9.history,"cast")>0,"Wave 9 combat dispatch retained")
			if wave10_entity!=null:
				wave10_entity.pp=wave10_entity.max_pp
				c.cast(wave10_entity,null)
				check(_count(c.abilities_wave10.history,"cast")>0,"Wave 10 combat dispatch retained")
			if wave11_entity!=null:
				wave11_entity.pp=wave11_entity.max_pp
				c.cast(wave11_entity,null)
				check(_count(c.abilities_wave11.history,"cast")>0,"Wave 11 combat dispatch retained")
			game.advance_fight(260)
	var source: String = FileAccess.get_file_as_string("res://scripts/combat_view8.gd")
	check(source.contains("SpriteAnimator8.sprite_frame8(") and not source.contains("draw_arc(") and not source.contains("name_rect("),"unchanged combat view uses original anim8 drawing without rings/names")
	var collection: String = FileAccess.get_file_as_string("res://scripts/alt_forms_overlay.gd").split("class CollectionCombatView extends CombatView8:")[1]
	check(not collection.contains("portrait") and collection.contains("collection_model.config.art.sparkle"),"battle art has sparkles but no emotion portraits")
	game.queue_free()
	await _settle(4)
	var collections = _new_game(1,1,0,0,0,0,0,0,0,0,1)
	await _settle(4)
	check(collections.alt_forms_on and collections.alt_forms!=null,"collection gate alongside Wave 12")
	if collections.alt_forms!=null:
		for sid in roster.order:
			check(collections.alt_forms.config.species.has(sid),"collection includes Wave 12 "+str(sid))
			for form in roster.species[sid].forms:
				check(collections.alt_forms.config.forms.has(form) and collections.alt_forms.config.forms[form].portraits.shiny.has("Normal"),"collection includes shiny form "+str(form))
		# Resolve both artwork variants through the live collection's merged
		# config, without modifying or persisting the player's customizations.
		var alt_data = load("res://scripts/alt_forms_data.gd")
		for form in collections.roster_wave12_config.species.ralts.forms:
			for facing in ["down","downright","right","upright","up","upleft","left","downleft"]:
				var normal: Dictionary = alt_data.sprite(collections.alt_forms.config,str(form),false,"walk",facing,0.0,1000.0)
				var shiny: Dictionary = alt_data.sprite(collections.alt_forms.config,str(form),true,"walk",facing,0.0,1000.0)
				check(str(normal.get("path","")).begins_with("res://assets/pokemon/anim8/") and not bool(normal.get("flip_h",true)),"normal collection anim8")
				check(str(shiny.get("path","")).ends_with("_shiny.png") and bool(shiny.get("shiny",false)) and not bool(shiny.get("flip_h",true)) and alt_data.texture(shiny)!=null,"shiny collection anim8")
	collections.queue_free()
	await _settle(4)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	data = load("res://scripts/abilities_wave12_data.gd")
	engine_script = load("res://scripts/abilities_wave12_engine.gd")
	detail = load("res://scripts/abilities_wave12_detail.gd")
	_check_pins()
	_compare_reference()
	cfg = data.load_config()
	roster = data.load_roster()
	check(not cfg.is_empty() and not roster.is_empty(),"Wave 12 loads")
	if not cfg.is_empty() and not roster.is_empty():
		_data_checks()
		_asset_checks()
		_engine_checks()
		await _main_checks()
	cfg.clear()
	roster.clear()
	data=null
	engine_script=null
	detail=null
	await _settle(3)
	print("RESULT: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
