extends RefCounted
class_name CombatData

const WIDTH := 8
const HEIGHT := 6
const TICK := 20
const LIMIT := 45000
const ENEMY_ROSTER := [
	{"id":"geodude","x":3,"y":3}, {"id":"machop","x":4,"y":3},
	{"id":"gastly","x":3,"y":1}, {"id":"eevee","x":2,"y":3},
	{"id":"magikarp","x":5,"y":3}, {"id":"squirtle","x":2,"y":2},
	{"id":"abra","x":4,"y":1}, {"id":"charmander","x":1,"y":3},
	{"id":"bulbasaur","x":6,"y":3}
]

## Load combat stats. `speed` is the upstream PAC SPE value (used as
## `eff_speed()/100` in combat_model); no further conversion is applied.
##
## Ability schema (data-driven fields read by CombatModel.cast / _update):
##   type: single|area|line|heal|buff|teleport|noop|none
##   requires_target: bool — false enables MOVING-state no-target casts
##   jump_to: "farthest_enemy" — NUZZLE-style leap before the hit
##   next_attack_special / cast_cooldown — TELEPORT follow-up
##   status / status_ms / require_status / heal_ratio / on_kill_pp_ratio / origin / radius / power
static func load_stats() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/combat_stats.json"))
	if parsed is Dictionary:
		return parsed
	push_error("Invalid combat_stats.json")
	return {}
