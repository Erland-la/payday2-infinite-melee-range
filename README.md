# payday2-infinite-melee-range
SuperBLT mod for Payday 2 (64-bit): every melee weapon can hit enemies at any distance, with an hit tracer. Damage, speed and animations stay vanilla.

# Infinite Melee Range

A lightweight [SuperBLT](https://superblt.znix.xyz/) mod for **PAYDAY 2 (64-bit)** that lets every melee weapon hit enemies at any distance, with an tracer showing where the hit landed.

## Features

- Unlimited melee attack range for **all** melee weapons, including DLC and modded ones.
- Only the hit distance changes. Damage, attack speed, charge time and animations stay vanilla.
- Hit tracer: a green line from your hand to the hit point, with a red marker at the impact (visible for 3 seconds).
- No permanent edits to `tweak_data`, so the in-game weapon stats screen stays unchanged.
- The range is only extended while a real melee swing is resolved, so other game systems keep vanilla behaviour.
- Wraps the original game function instead of replacing it, which keeps it compatible with other mods.
<img width="993" height="723" alt="image" src="https://github.com/user-attachments/assets/60587325-26f4-4bee-94fb-f467db860992" />

## Requirements

- PAYDAY 2 (64-bit)
- [SuperBLT](https://superblt.znix.xyz/) (64-bit)

## Installation

1. Install SuperBLT and launch the game once so the `mods/` folder is created.
2. Download the latest release `.zip` from the [Releases](../../releases) page.
3. Extract the `InfiniteMeleeRange` folder into `PAYDAY 2/mods/`.
4. Start the game. The log should contain `[InfiniteMeleeRange] loaded`.

The mod works automatically, with no options or keybinds. To disable it, remove the folder or turn it off in the BLT mod manager.

## Configuration

Tracer settings are at the top of `lua/infinite_melee.lua`:

```lua
InfiniteMeleeRange.settings = {
	tracer_enabled = true,
	tracer_duration = 3,  -- seconds
	max_tracers = 10
}
```

## How it works

Melee hits are detected by a single raycast in `PlayerStandard:_calc_melee_hit_ray`, which uses the equipped weapon's `stats.range`. The mod wraps this function and, only while a melee swing deals damage, temporarily sets the range to a very large value, calls the original function and restores the value. Hit detection is still a raycast, so walls and other geometry block it.

## Limitations

- Line of sight is required. The mod does not hit through walls.
- One target per swing, as in vanilla.

## Multiplayer notice

Melee hits are resolved client-side, so the mod also works in lobbies. In public games this is an unfair advantage. Please use it in solo play or with friends who agree to it.

## Disclaimer

This is an unofficial fan-made mod, not affiliated with Overkill or Starbreeze. Use at your own risk.

## License

[MIT](LICENSE)

