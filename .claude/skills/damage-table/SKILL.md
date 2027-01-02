---
name: damage-table
description: HOPE damage tables and enemy list in a fixed format. Use when the user asks for "tabla de daños", how much damage they deal, how many hits kill an enemy or boss, "de cuántos golpes muero", how much an attack takes from Hope, "dame la lista de enemigos", with or without chips, or types /damage-table.
---

# Damage tables

Read-only: answer in the chat, change no files and do not launch the game.

## Which table

| Request | Table |
|---|---|
| Damage Hope deals, hits to kill an enemy | A (default) |
| Hits that kill Hope ("muero", "me matan", "aguanto") | B |
| "Lista de enemigos" | C |

Enemies unless bosses are asked for; bosses go in their own table, with "Boss" as the first column followed by "Stage".

## Chips

A chip is always written `+<chip name>`, such as `+Damage` or `+Defense`: every column computed with it ends in that, and so does the table title. "+<chip name>" in a request asks for it. A chip other than those two adds its column the same way when it changes the numbers.

## Read the values every time

Never reuse numbers from an earlier answer.

- Enemies: `gamedata/enemies/<name>/<name>.csv`; bosses: `gamedata/bosses/<name>/<name>.csv` and `docs/bosses/`
- Hope's shots: `gamedata/player/weapon/shots.csv` (`normal` = normales, `partial` = Carga 1, `full` = Carga 2)
- Hope's health and damage taken: `gamedata/player/health/health.csv`, `gamedata/player/hit/hit.csv`
- Chips: `gamedata/player/chips/overrides.csv` and `gamedata/player/chips/<chip>/`

The code has rules the CSVs do not show: `take_damage` and `deflects` in `src/enemies/` and `src/bosses/` (immunities, multipliers), `Player.hurt` in `src/player/player.gd`, and every `hurt(` call for the attacks that reach Hope, projectiles included.

## Format

Reply in Spanish, but write the tables in English: titles, headers and cells, with the technical column names below (HP, DMG, CD, HTK = hits to kill). Enemy and boss names stay as in the game. Numbers right-aligned. Sort from lowest to highest (A and C by health, B by damage: weakest attack first, then strongest). Rows of one enemy go together.

Close with at most three short bullets for what the table cannot show. Nothing else.

### A. Hits to kill

Title "Shots to kill (HTK)". No chip columns unless the user asks for the chip; then the same table with its values, such as "HTK Normal +Damage".

| Enemy | HP | HTK Normal | HTK Charge 1 | HTK Charge 2 |
|---|---:|---:|---:|---:|

`ceil(health / shot damage)`, with the enemy's multiplier when it has one; that state gets its own row, such as "Mortar (exposed, 2x DMG)". A shot the armor turns away is "Immune".

### B. Hits that kill Hope

Title with Hope's max health.

| Enemy | Attack | Hits | DMG | HTK Hope | HTK Hope +Defense (35%) | HTK Hope +Defense +Shield (55%) |
|---|---|---:|---:|---:|---:|---:|

`ceil(max health / (damage × damage_taken))`; fractions accumulate between hits. The shield column assumes hits one `invulnerable_time` apart, the shield taking `shield_absorb` of the first and of every later one after `shield_cooldown`. Header percentages come from the CSVs. If only one chip state is asked for, keep only that column.

### C. Enemy list

| Enemy | Role | HP | Attack | Hits | DMG | CD | Purpose | HTK Hope | HTK Hope +Defense |
|---|---|---:|---|---:|---:|---:|---|---:|---:|

- Role, HP, CD and Purpose only on the enemy's first row; the name repeats.
- Role is position, movement and range, and Purpose is "Pressure", both from `docs/enemies/enemies.md`.
- CD is `attack_cooldown`, `cooldown` or `fire_interval`, in seconds.
- "HTK Hope" is the hits of that attack that kill Hope, counted as in B: without chip, then with Defense and no shield.

## Attacks (B and C)

- One row per attack, named by the attack.
- Leave out the contact damage all enemies share. An enemy whose contact is its attack, such as Spinner, gets it as "Dash".
- "DMG" is what one hit takes, never a range or total. "Hits" is "1", or "1–2" for a burst or flame lasting at least `invulnerable_time`; check its timing in the code.
