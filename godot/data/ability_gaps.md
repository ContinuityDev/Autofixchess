# Ability gaps (remaining)

Most ultimate behaviours from `docs/COMBAT_SPEC.md` / upstream `app/core/abilities` are now modelled via data-driven fields (`requires_target`, `jump_to`, `teleport`, `next_attack_special`, `cast_cooldown`, statuses, etc.).

| Unit | Ability | Remaining gap |
|------|---------|---------------|
| nest | SWARM | Spawns bug synergies from the player's board onto free cells near the nest — needs shop/board synergy state outside this combat slice. Left skipped (`passive`, ability `none`). |
| egg | — | Never enters combat (`enabled: false`) |
| gastly | NIGHTMARE | Upstream damages on any *negative status* (`hasNegativeStatus`); we only treat paralysis/fatigue as the status gate. |
| abra | TELEPORT | Upstream `getFlyAwayCell` also weighs enemy threat counts and prefers cells beyond current range; we use the COMBAT_SPEC simplification (max min-Chebyshev among in-range cells, scan-order ties). |
| caterpie | STRING_SHOT | Upstream slows the target's attack speed over an area; modelled as a single-target hit plus a 5 s paralysis. |
| azurill | PLAY_ROUGH | Upstream also lowers the target's attack; modelled as a single-target hit. |
| zubat | LEECH_LIFE | Upstream heals by the damage dealt; modelled with `heal_ratio` 1.0 (matches). |
| litwick | HEX | Upstream doubles damage against negative-status targets; modelled as a flat single-target hit. |
| horsea | WHIRLPOOL | Upstream damages and displaces/holds the target; modelled as a single-target hit. |
| treecko | LEAF_BLADE | Upstream hits with a chance of extra critical strikes; modelled as a flat single-target hit. |
| omanyte | ROCK_TOMB | Upstream damages and slows the target; modelled as a single-target hit. |
| larvitar | PURSUIT | Upstream bonus damage on low-health targets; modelled as a flat single-target hit. |
| gible | DRAGON_BREATH | Upstream is a cone of fire breath; modelled as the existing `line` ability. |
| timburr | COLUMN_CRUSH | Upstream summons several pillars of damage around the target; modelled as one big single-target hit. |

Closed in this pass: NUZZLE jump-to-farthest, TELEPORT reposition + next-attack special + no-target cast, MOVING-state no-target casts for NIGHTMARE / SPLASH / HAPPY_HOUR.
