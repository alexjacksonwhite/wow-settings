# Contributing

This repo is a transfer buffer for World of Warcraft settings between the
Windows desktop and the Steam Deck. Nothing here is built or tested; the work is
keeping the copies accurate and the commits readable.

| Path | Contents |
|---|---|
| `_retail_/WTF/Account/IHATELALA/SavedVariables/` | Account-wide addon settings |
| `_retail_/Interface/AddOns/` | Addon folders |
| `sync.sh` | Copies both directories between a machine and this repo |

The repo mirrors the game directory: one top-level folder per client flavor,
named exactly like the folder in the WoW install (`_retail_`, `_classic_beta_`,
`_forever_`, and so on), holding the same `WTF` and `Interface` subpaths. Flavors
live side by side: `_forever_` does not replace `_classic_` or `_classic_era_`.
A flavor folder is added when it has data to store. `sync.sh` syncs every flavor
folder and every account it finds, and is POSIX `sh`.

## The sync script

```
./sync.sh pull {win|deck|mac}    # game install -> repo
./sync.sh push {win|deck|mac}    # repo -> game install
```

Add `--dry` (or `DRY=1` to `make`) to either command to list the files that differ
between source and destination without copying anything. On a box set up by the playground repo's
`make setup`, new shells export `WIN_ROOT` from its `machines.yaml` (the `/mnt` path under WSL). Elsewhere, set it by hand:
`WIN_ROOT=/mnt/f/games/"World of Warcraft" ./sync.sh pull win --dry`.

`--sv-only` and `--addons-only` limit either command to one half. Nothing checks whether WoW is running; quit it on the
target before a push, because it rewrites SavedVariables on logout. `push win`
copies `SavedVariables` only unless you pass `--addons-only`, which replaces each
non-Blizzard addon folder on Windows whole; `push deck` copies both. Windows
addons are otherwise owned outside this repo, the Deck's come from here. `mac` copies both and skips `Blizzard_*` addon folders, which the Mac install
lacks, replacing each addon folder whole. `WIN_ROOT` can be overridden from the environment; `DECK_ROOT` and `MAC_ROOT`
are hardcoded at the top of `sync.sh`. Edit them if an install moves.

## What syncs, and what does not

`pull` brings the account-wide `SavedVariables`, every per-character `SavedVariables` folder, and the `macros-*.txt` files
(account-wide and per character) into this repo. `push` sends both kinds of `SavedVariables` but never macros, which the
server keeps. On a fresh install, `push` creates the account, realm and character folders it needs (never a flavor folder,
so install the flavor first). Account-level `config-cache.wtf` and `bindings-cache.wtf`, and the other per-character files
(`AddOns.txt`, `layout-local.txt`, `config-cache.wtf`, keybinding and chat caches) are not synced.

SavedVariables copies never delete files, so a file removed on one machine stays
until removed by hand. Addon folders are the exception on `push win --addons-only`,
`push deck`, and `push mac`: each is replaced whole.

Before a `pull` or `push` replaces a SavedVariables or macro file, the old copy is saved to
`.scratch/backups/<time>-<platform>-<pid>/` (gitignored); restore by copying it back. A failed backup aborts the copy.
`push` never overwrites a SavedVariables file that is newer on the target: it lists it as `[NEWER]` and keeps it. After a
push, the script compares the target to the source and exits 6 if anything still differs, apart from those kept files.
A `push` from a stale checkout has fresh mtimes, so always `pull` from the machine
you last played on before pushing anywhere.

## From Windows to Steam Deck

Run after playing on the desktop, or after installing or updating addons there.

- On Windows, use Git Bash so the `/f/...` paths in `sync.sh` resolve; they do
  not work under WSL, where the drive is `/mnt/f`. Quit WoW first, as the client
  writes `SavedVariables` on logout and exit.
- `./sync.sh pull win`
- Review `git status`, then commit and push.
- On the Deck: `git pull`, quit WoW, then `./sync.sh push deck`.

## From Steam Deck to Windows

Run after playing on the Deck.

- On the Deck: quit WoW, then `./sync.sh pull deck`.
- Commit and push.
- On Windows: `git pull`, quit WoW, then `./sync.sh push win`. Only
  `SavedVariables` lands; `AddOns` is left alone by design.

If addons were installed on the Deck and should exist on Windows too, install
them the usual Windows way rather than pushing the folders across.

## Commit hygiene

- Quit the game before any `pull`. Settings captured mid-session are stale the
  moment you log out.
- Pull, commit, push, then sync the other machine. Editing on both machines
  before pushing produces conflicts in generated Lua not worth resolving by hand.
- Keep messages short and factual, for example
  `pull deck: WeakAuras and Details config after raid night`.
- These files are machine-generated. Do not hand-edit `SavedVariables/*.lua` to
  fix a setting; change it in-game and pull.
