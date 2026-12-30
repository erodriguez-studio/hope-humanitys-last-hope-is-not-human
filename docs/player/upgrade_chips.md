# Upgrade Chips

Design only: not implemented yet. The [pause menu](../stages/pause/pause.md) lists them, all locked.

## Artwork

The pause menu draws the 512 × 512 transparent PNGs in `src/player/chips/icons/` at 52 × 52 pixels. Each module uses a distinct arrangement of integrated circuits, copper traces and soldered pins. The lock is a separate overlay. A locked icon is gray; an unlocked one is tinted with the chip's `color` from the same file and has no lock. Change `icon_path` in `gamedata/player/chips/chips.csv` to reuse a design while keeping the upgrade ID and description intact.

## Overview

Upgrade Chips are permanent hardware and software improvements that enhance Hope's existing capabilities.

Each of the eight main bosses rewards the player with a unique Upgrade Chip upon defeat. The introductory boss and the final three stages do not provide Upgrade Chips.

All upgrades are automatically integrated into Hope's system, remain permanently active, and can coexist without equipment restrictions.

## Chips

### 1. Damage Chip

Increases the damage dealt by Hope's primary weapon at all three charge levels. Additionally, upgrades the visual effects of the projectiles to reflect their increased power.

### 2. Defense Chip

Reduces incoming damage from enemies, improving Hope's survivability without increasing maximum health.

### 3. Recharge Chip

Reduces the time required to reach the partial and full weapon charge levels.

### 4. Life Chip

Increases the maximum number of lives from 3 to 5.

### 5. Stability Chip

Reduces knockback received from enemy damage by 80%, allowing Hope to maintain better control during combat.

### 6. Protection Chip

Increases the duration of temporary invulnerability after receiving damage.

### 7. Velocity Chip

Increases projectile speed by 25%, so shots reach enemies faster.

| Shot | Base speed | Upgraded |
| --- | --- | --- |
| Normal | 18 m/s | 22.5 m/s |
| Partial | 20 m/s | 25 m/s |
| Full | 22 m/s | 27.5 m/s |

### 8. Penetration Chip

Allows fully charged projectiles to penetrate two enemies and hit a third before disappearing.

Damage decreases with each consecutive impact:

- First enemy: 100% damage.
- Second enemy: 50% damage.
- Third enemy: 25% damage.

Each projectile can hit a maximum of three enemies, regardless of other upgrades.

Damage percentages are calculated using the current projectile damage, including the Damage Chip bonus.

## General Rules

- All eight Upgrade Chips are unique.
- Upgrades are permanent and cumulative.
- No equipment slots or manual activation are required.
- Upgrade Chips enhance existing capabilities rather than unlocking new weapons.
- Hope's core movement mechanics remain unchanged.
- Numerical values not explicitly defined remain subject to gameplay balancing.
