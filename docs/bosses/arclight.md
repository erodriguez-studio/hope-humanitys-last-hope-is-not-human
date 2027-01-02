# ARCLIGHT

The boss of [Stage 02](../stages/stage_02/stage.md): a slim maintenance mecha in blue and grey with yellow hazard marks, after `src/bosses/arclight/reference/arclight_concept.png`.

A visored head; a chest with vented breasts and a lit cyan core in a bolted ring; ribbed yellow cables down to the hips; two short Tesla coils in ceramic rings, set low on its back, crackling under their steel caps; boxed forearms with three fingered hands that arc between their lit tips; and long legs on broad feet. Worn painted metal and steel from `src/shared/rendering/plate.gdshader`, with the black outline.

It is in the [model viewer](../menus/model_viewer.md) with Floor, Orbs and Coils. Destroying it gives the Recharge [chip](../player/upgrade_chips.md).

## Entrance

It is in its arena from the start, unplugged: on its knees before the dock that charged it, its lights out, in the dark [control hall](../stages/arena/arena.md#decor). After the warning it wakes, in `arrival_time`: it jolts twice, gets to its feet as its lights catch, lifts both hands and lights the coils of the roof one after another, from the one over it to the far end. They all go off at once and the hall has its light back: the fight begins. Falling to it leaves the hall in the dark again, with ARCLIGHT asleep.

`waking/arclight_waking.gd` holds when each thing happens. `asleep` is what makes the encounter put it there before the warning. The [lab](../debug/lab.md) starts with it awake.

## Fight

It has `health` points (`gamedata/bosses/arclight/arclight.csv`) and follows the [common rhythm](bosses.md#fights). `size` scales its model and the box that hurts (1 is as modeled).

| Attack | What it does | How to answer it |
| --- | --- | --- |
| Floor | Leaps to the middle and electrifies the whole floor, wall to wall: the current crawls over it for `floor_warn` and then leaps for `floor_active`. It bites once | Get to a wall and hold on to it, jumping off it again until the floor dies down |
| Coils | Fires the coils of the roof straight down, `coils_strikes` rounds of them: the one over Hope and `coils_extra` more, never one next to it. The ones about to fire light up for `coils_warn` and shine on the stretch of floor they will strike; the lightning then fills the stretch under them for `coils_active`. The next round follows `coils_rest` later and the attack ends with the last one: it has no length of its own | Leave the lit stretch of floor before it fires |
| Orbs | From the end across from Hope, its coils let go three slow balls at once, one to each height (`orbs_low`, `orbs_mid`, `orbs_high`). The speeds are dealt among them anew each time, `orbs_speed_step` apart from `orbs_speed` up, so they arrive one by one | Jump the low one, dash under the middle one, stay down under the high one |

It picks each attack by its weight (`floor_weight`, `orbs_weight`, `coils_weight`: the higher, the more often), never the same one three times running, and never goes more than `orbs_gap` attacks without the balls.

It has no charge. It starts nothing new until its balls are gone (`orbs_rest` at least after the last), which is the time to shoot it.

Running into it takes `contact_damage`, and the current jumps into Hope and crackles over her for a moment (`shock/`).

The `coils_count` coils of the roof are its own, not the stage's: they hang there dark and have no collision.

## Animation

`animation/arclight_animator.gd` only says where its body, feet and hands want to be in each state; the shared `spring.gd` takes them there with weight and its coils trail behind. `arclight_limbs.gd` bends its legs to feet that stay planted, at the pace of `walk_speed`, and its arms to hands that reach the floor.

Rings of current climb the coils of its back from foot to orb, over and over: slow at rest, fast and bright as it charges an attack (`current/`).

| Moment | What it does |
| --- | --- |
| Asleep | On its knees, its head down and its knuckles on the floor |
| Waking | Pushes itself up onto one foot and stands, then lifts both hands to the roof and tears the current down |
| Idle | Breathes, shifts its weight and looks about; left alone, it lifts a hand to watch the current between its fingers |
| Leap | Springs off, gathers its legs and lands heavily in a cloud of dust |
| Floor | Rears up, drives both hands into the floor on one knee and shakes harder and harder while the current runs down its arms and out to the walls |
| Orbs | Leans back as three balls grow over its coils and whips forward to let them go |
| Coils | Raises both hands; an arc off its back lights each coil of the roof, and it tears the lightning down |

## Death

It shorts out: fits throw it about, arcs jump all over it, an arm goes dead, a coil melts over and its parts burst into sparks and char one after another, still alight at the edge of the soot. Its lights fail, its knees give way and it topples, never into a wall, and comes apart as it hits the floor. It has no fireball and not the shared explosion. `death/arclight_burnout.gd` holds which parts burn, how much and when; the soot is the `burnt` and `ember` of `plate.gdshader`, on materials of each part's own.

## Sounds

Its steps, its leaps and landings, the charge and the blow of each attack, the shock of touching it, its death and how it comes apart are heard (`src/bosses/arclight/audio/`; levels in `gamedata/bosses/arclight/audio.csv`). Its waking uses the same ones. All were generated on ElevenLabs, except the hum of its balls, which is [Dynamo](../enemies/dynamo.md)'s. A charge is timed to end as its blow lands.

## Values and files

`gamedata/bosses/arclight/arclight.csv`; its colors are the `arclight_*` rows of `gamedata/enemies/shared/palette.csv`, `energy` being its core and lightning and `ceramic` its coil rings. Code in `src/bosses/arclight/`: `arclight_visual.gd`, with `model/`, `materials/`, `animation/`, `audio/`, `current/` (the rings and arcs it carries), `lightning/` (the threads, volumes of lit air and sparks everything electric is drawn with), `effects/` (the floor), `roof/` (the coils of the roof and what they fire), `orbs/`, `shock/`, `waking/` and `death/`. The threads of lightning themselves are shared (`src/shared/rendering/lightning/`). The balls are drawn as [Dynamo](../enemies/dynamo.md)'s, in its own color.
