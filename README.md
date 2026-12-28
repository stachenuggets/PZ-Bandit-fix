# Living Hordes Bandit Fix

A Project Zomboid (Build 42) multiplayer patch for the Bandits mod, mainly for servers that also run Living Hordes.

[Steam Workshop page](https://steamcommunity.com/sharedfiles/filedetails/?id=3864098878) · Mod ID `BanditFix` · Workshop ID `3864098878`

## What it does

- **Stops bandits from despawning.** Living Hordes removes untagged zombies with empty mod data after 10 seconds, which includes bandits. The server tags each bandit so Living Hordes leaves it alone.
- **Keeps the spawn menu available.** If the Bandits right-click menu errors partway through, the missing "Spawn Bandit Clan" entry is added anyway. Players with the `admin` access level get it even when `isAdmin()` returns false.
- **Blocks spawns in safe zones.** Bandits cannot spawn inside safehouses or non-PvP zones. Friendly bandits being restored are exempt, so companions can return to their own safehouse.

## Requirements

- Project Zomboid Build 42
- Bandits (`Bandits2`), required
- Living Hordes (`ZombieMigration`), optional: the despawn fix is only needed with it

## Installation

Subscribe on the Workshop, then enable **Bandit Fix**. On a dedicated server, add the Workshop ID and mod ID to the server's `.ini` alongside your existing entries, then restart the server.

It loads after `Bandits2` and `ZombieMigration`.

## Layout

```
Workshop/BanditFix/
├── workshop.txt                  Workshop listing
├── preview.png                   Workshop thumbnail
└── Contents/mods/BanditFix/42/
    ├── mod.info
    └── media/lua/
        ├── client/BanditFix_Menu.lua      spawn menu fallback
        ├── server/BanditFix_Server.lua    despawn protection
        └── server/BanditFix_SafeZone.lua  safe zone spawn block
```

## Troubleshooting

The mod's log lines start with `[BanditFix]`:

| Message | Where | Meaning |
|---|---|---|
| `protected N bandit(s)` | server log | Bandits were tagged against despawning |
| `blocked a bandit spawn in a safe zone at X,Y` | server log | A spawn was refused |
| `menu check: ...` | client `console.txt` | Shows the debug, admin and access level values behind the menu |
| `Bandits menu failed: ...` | client `console.txt` | The original Bandits menu raised an error |

## Known limitations

- Living Hordes also purges zombies without `ZM_uid` when a square loads. This patch does not cover that path.
- Bandits are recognised by their stored data or a `Naked*` outfit name.

## Testing status

The despawn fix passed a solo test. The admin menu has not been confirmed in multiplayer, and the safe zone block has only had a simulated test.
