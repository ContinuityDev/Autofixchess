extends RefCounted
class_name CombatEntity

var id: String
var species: String
var team: int
var x: int
var y: int
var hp: int
var max_hp: int
var pp := 0
var max_pp: int
var atk: int
var def: int
var spe_def: int
var range: int
var speed: int
var cooldown := 0
var one_sec := 1000
var state := "MOVING"
var target_id := ""
var paralysis := 0
var fatigue := 0
var commands: Array[Dictionary] = []
var passive: bool
var counts: bool
var ability: Dictionary
## Bonus special damage applied on the next basic attack (TELEPORT).
var next_attack_special := 0
## When true, the unit cannot cast until the pending next-attack bonus lands.
var ability_locked := false

# Optional fight-local synergy state. Defaults preserve the unmodified engine.
var stars := 1
var items: Array[String] = []
var gold_on_kill := 0
var pp_per_attack := 0
var speed_per_sec := 0
var safeguard_until := 0
var luck_bonus := 0
var crit_chance_bonus := 0.0
var crit_power_bonus := 0.0
var types: Array = []
var shield := 0
var ap := 0
var dodge := 0.0
var lifesteal := 0.0
var damage_block := 0
var crit_reduction := 0.0
var bonus_pp_per_sec := 0
var interval_heal := 0
var heal_interval_ms := 0
var next_heal_ms := 0
var overheal_ratio := 0.0
var on_hit_burn: Dictionary = {}
var on_hit_poison: Dictionary = {}
var atk_per_attack := 0
var triple_every := 0
var triple_extra := 0
var triple_drain := 0
var attack_counter := 0
var field_heal := 0
var field_speed := 0
var burn_until := 0
var burn_next := 0
var burn_source := ""
var poison_until := 0
var poison_next := 0
var poison_source := ""
var poison_stacks := 0
var curse_death_at := 0
var curse_source := ""

func _init(uid: String, kind: String, side: int, cell: Vector2i, stats: Dictionary) -> void:
	id = uid
	species = kind
	team = side
	x = cell.x
	y = cell.y
	max_hp = maxi(1, int(stats.get("hp", 100)))
	hp = max_hp
	ap = int(stats.get("ap", 0))
	atk = maxi(0, int(stats.get("atk", 10)))
	def = maxi(0, int(stats.get("defense", 0)))
	spe_def = maxi(0, int(stats.get("special_defense", 0)))
	range = clampi(int(stats.get("range", 1)), 1, 8)
	# PAC SPE is stored as-is; combat_model uses eff_speed()/100.
	speed = maxi(0, int(stats.get("speed", 50)))
	max_pp = maxi(0, int(stats.get("max_pp", 60)))
	passive = bool(stats.get("passive", false))
	counts = bool(stats.get("counts", true))
	ability = stats.get("ability", {"type":"none"}).duplicate(true)
	cooldown = 300

func cell() -> Vector2i:
	return Vector2i(x, y)

func add_pp(amount: int) -> void:
	if fatigue > 0:
		amount = roundi(amount * 0.5)
	pp = clampi(pp + amount, 0, max_pp)

func eff_speed() -> float:
	return speed * (0.5 if paralysis > 0 else 1.0)

func ability_requires_target() -> bool:
	if ability.has("requires_target"):
		return bool(ability.get("requires_target"))
	var kind := str(ability.get("type", "none"))
	return kind not in ["noop", "teleport"]
