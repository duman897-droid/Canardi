# Alageyik — V13 first-boss timing and counter
Base is the isolated `canardi_v13_alt_integrated/QA_alternate_route.gd.txt` snapshot of merged V13 progression, mastery, balance and art (SHA256 2d85745e3eee340da9e29f3a9cb246ea39e7650b9112bbf9705ac57231abffbb). Runtime-only `boss_tune.patch` SHA256 04ff5244090f1df05fae0d60314fb4ff506a6ac12cebded83a844258518ca7d9. No root source edited. Patch dry-run against root's integrated World.gd passed.

Changes only in Alageyik fight:
1. Main HP 520→940, not applied to normal enemies or other field champions.
2. During Alageyik windup, sword attacks facing the marked target meet its horn guard (37% impact). Side/rear attacks remain full; first blocked hit per turn tells player "Boynuz kalkanı: yandan vur!".
3. Every third attack during rage (<50% HP) marks a ground burst (104 radius, 0.92s warning) even versus ranged users. Other radial/projectile/close strikes unchanged. Avoid via movement/dash; no unavoidable scripted damage or invulnerability.
4. Against Alageyik only, a same-token Hunter projectile volley hits first at full impact, overlapping arrows at 55%; each basic shot has independent token, so basic attacks and multi-enemy crowd volleys remain unchanged. Existing use-based practice per activation unchanged.
5. Reward code untouched: boss 120 TP, 50 gold, equipment, quest stage; no other loot or XP grant modified.

## Fresh natural UI route QA
Three paths opened through Mina, first mandatory hunt with basic only, special learned via UI, forge and boss via actual movement + game/actions, then ultimate unlock. QA-only instrumentation counts combat-loop 60Hz ticks from actual quest fight entry, not human time, not physical FPS. No direct HP/XP/kill injection. Real user save untouched.

| starter | integrated baseline boss | tuned boss | boss portion potions used | deaths | final XP |
|---|---:|---:|---:|---:|---:|
| Sword | 317 / 5.28s | 602 / 10.03s | 1 | 0 | 220 |
| Hunter | 282 / 4.70s | 795 / 13.25s | 1 | 0 | 247 |
| Frost | 430 / 7.17s | 875 / 14.58s | 0 | 0 | 220 |

Hunter's longer kite route legitimately killed one additional roaming enemy (+27 XP); not a changed boss payout. All three finished q4, lvl3 and unlocked ultimate after victory. Final HP130/130/145 respectively is restored by existing level-up logic and does not prove no damage. Sword used 1 potion in first hunt (unchanged), 1 in boss; Hunter 1 in boss. Actual boss across all three emitted projectile and rage-area patterns. Frost and Hunter now see rage ground counter while ranged.

`logs/baseline_{0,1,2}.log`, `logs/candidate_{0,1,2}.log` are final. Prior 760/820/940-35% candidates retained as training/tuning evidence, not releases.

Legacy exact normal quest/test QA also passed (CANARDI_TEST=yes godot --headless -- --test): final q5, XP220, coin162, ore0, blade2, same item, pot0 (intentional increased difficulty vs earlier 2). Children return and QUEST_BOSS_REWARDS_RESPAWN_OK, 46 strikes. Log `logs/legacy_test.log`. No real GPU, physical Android performance or human TTK measured.
