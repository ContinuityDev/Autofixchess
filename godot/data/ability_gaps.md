# Ability gaps (remaining)

Most ultimate behaviours from `docs/COMBAT_SPEC.md` / upstream `app/core/abilities` are now modelled via data-driven fields (`requires_target`, `jump_to`, `teleport`, `next_attack_special`, `cast_cooldown`, statuses, etc.).

| Unit | Ability | Remaining gap |
|------|---------|---------------|
| nest | SWARM | Spawns bug synergies from the player's board onto free cells near the nest — needs shop/board synergy state outside this combat slice. Left skipped (`passive`, ability `none`). |
| egg | — | Never enters combat (`enabled: false`) |
| gastly | NIGHTMARE | Upstream damages on any *negative status* (`hasNegativeStatus`); we only treat paralysis/fatigue as the status gate. |
| abra | TELEPORT | Upstream `getFlyAwayCell` also weighs enemy threat counts and prefers cells beyond current range; we use the COMBAT_SPEC simplification (max min-Chebyshev among in-range cells, scan-order ties). |

Closed in this pass: NUZZLE jump-to-farthest, TELEPORT reposition + next-attack special + no-target cast, MOVING-state no-target casts for NIGHTMARE / SPLASH / HAPPY_HOUR.
