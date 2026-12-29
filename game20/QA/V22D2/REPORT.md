# Çanardı V22 D2 — permanent specialization pilot

## Scope / actual game behavior
- New optional typed save field specialization: absent/0 = none; 1 = Atılım; 2 = Direnç. Strict integer 0..2 validation. No old records rewritten solely by loading, no class/oath/reward/gear/level rule changes. Missing field accepted as prior format.
- Natural requirement: Lv10 + completed own class teacher exam. Only physically near the actual own city teacher (within existing interact radius, outside combat and dungeon) can confirm. The existing oath panel shows Kalıcı uzmanlık at eligibility; selection opens original-style modal with two effects, explicit irreversible confirmation, back and close; village/remote view can inspect but not bind. No arbitrary stat grant at level threshold.
- Atılım: +6% dash-only speed/distance (normal speed/path bonuses, cooldown, invulnerability and other skills unaffected). Existing hunter path decreases cooldown, so this choice deliberately does not duplicate that path.
- Direnç: max 8% reduction of final actual damage *after* existing difficulty/protection/armor/path effects, ceili(d*0.92), minimum one damage. No low-hit rounding windfall. Sword oath's timed reduction preserved. Permanent character decision; existing path reset does not erase it, no free swapping. For legacy multi-class players a selected effect is active only when current class has earned its own exam; switching loadout cannot grant an unearned qualification.
- On actual save failure, selection rolled back, prior save untouched, pending choice remains for retry. No extra XP, item, gold or reward.
- Only World.gd, WorldHUD.gd, WorldCombat.gd, SaveStore.gd production hunks. No assets/package changes. Apply respective patches with -p1 from game20; tested isolated baseline exact verified V22 B. No APK.

## Godot 4.8 actual headless gameplay validation
- Real touch input for origin class choice, teacher exam opening, trial start, city teacher, selection/cancel/confirmation, exclusivity and reload.
- Controlled fixtures set XP/position and use ordinary game() basic attack against stationary high-HP enemy; real exam hit counts Sword 3, Hunter 5, Mage 4 via actual existing combat. Not a human playtime measurement.
- All three exact prelevel-nine class stat vectors (cap/basic power/each cooldown, 8-tick actual dash distance, actual incoming damage array, gear bonuses) compare identical to separate exact B baseline, even when synthetic ineligible choice field is present. No early stat changes.
- Actual 8 game ticks of unobstructed dash: 76.001953125 → 80.560546875 units (~5.998%); invulnerability .34, evade cooldown 1.55 same. Normal other combat/gear stats same. Atılım incoming hits [3,16,39,72,99] unchanged.
- Direnç actual hits after standard gear: [3,16,39,72,99]→[3,15,36,67,92]; no change to dash, cooldowns, health cap, basic power or gear; no reduction >8%.
- Sword/Hunter/Mage both options each tested with touch, selection cancellation, ineligible village denial, wrong-class exam denial, no choice before Lv10, exclusive confirmation, real file validation and actual process restart. 16:9 and 20:9 present within this matrix.
- Existing oath awards exactly 85 XP + one original heirloom once; reload verifies existing reward unchanged. Optional field rejects null, string, float, negative/out-of-range; absent accepts. Actual file failure induced by disposable .tmp directory on both ratios; no previous bytes lost, retry commits, Android back cancels without any save write, existing point reset confirms and persists specialization.
- Actual Godot software engine screenshots under same original HUD style, no native Android render/physical test. See proof/ selection, choice and reload files. 16:9 first screenshot inspected, 20:9 screenshots available. No production external asset.

## Limitations
Small D2 progression pilot, not a full skill tree / content expansion. Real phone touch/FPS/audio/thermal/long-run balance not measured. Test fixtures are controlled and never use user saves. No final release claim.

## Regression results
Targeted suite: 339 assertions, 0 failures. Oath-test, origin-test, pathtest and progressiontest proper invocation exit0 and no script error. Initial progressiontest run with CANARDI_TEST=yes was invalid: it changes intro_done, triggering pre-existing first assertion and preventing the scenario from starting; interrupted and rerun without that environment flag, passed hunt + smith + boss progression. Invalid original log retained separately, not counted as passed.
