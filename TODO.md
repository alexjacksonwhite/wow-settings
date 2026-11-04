# TODO

## Forever: port retail settings after release

Blocked until `_forever_` is playable. The addons are installed but have never run, so there are no forever `SavedVariables` or character folders yet. Details live in the playground discovery `docs/artifacts/discovery/2026-11-02/1793670498-wow-addons-blizzard-directories.md`.

### After the first login with addons enabled

- [ ] Log in once per machine (Mac, Windows, Deck if installed), enable the addons per character, change a setting, quit fully
- [ ] `./sync.sh pull mac --dry`, then `./sync.sh pull mac`; commit the new `_forever_` SavedVariables
- [ ] Note the forever character names as `Realm-Character` and which of them exist per machine

### Port the settings

- [ ] OPie: build a pruned `OPie.lua` from retail (`ProfileStorage.myprofile`, chosen `RingKeeper` rings, new `CharProfiles` entries for forever characters); keep `_StoreVersion2`; check slices resolve in forever
- [ ] Safe as-is: Cull, Baganator, Capping, BigWigs, AdvancedInterfaceOptions, Plumber, ExtraQuestButton, idTip, WaypointUI, BugSack
- [ ] Port then check: DandersFrames (reselect profile), Details (reset retail history), Details_Streamer, Platynator, TomTom, HandyNotes
- [ ] Never port: Syndicator, Rarity, Details_DataStorage, !BugGrabber, every `Blizzard_*` file
- [ ] Push with `./sync.sh push <platform> --dry` first, WoW closed, before the next login

### WTF files outside SavedVariables

- [ ] `config-cache.wtf`: copy only the portable CVars (nameplates, `UnitName*`, loot, targeting, chat timestamps, `scriptErrors`); drop retail-only keys
- [ ] `chat-frontend-cache.txt`, selected macros, bindings with universal actions: port if the client accepts them
- [ ] Do not port: Edit Mode, `layout-local.txt`, `AddOns.txt`, `character-list-order.txt`, `cache.md5`, `cooldownmanager.txt`
- [ ] Check that `cache.md5` does not make the client discard hand-edited cache files
- [ ] Decide: manual one-time merge or a `--wtf` mode in `sync.sh` (update the header and check every direction)

### Windows and Deck

- [ ] Apply the Config.wtf sound and push-to-talk lines on Windows forever (done on Mac only; backup in `.scratch/backups/20261104-forever-wtf/`)
- [ ] Run `./sync.sh pull win --dry` from Git Bash and confirm no `Blizzard_*` stubs return
- [ ] Check whether the Deck has `_forever_`; `push deck` skips it until it does

### Docs and cleanup

- [ ] Trace the `src/lanes/forever/beta/Cull.toc` source named in the `_classic_beta_` Cull TOC, or drop the stale comment
- [ ] Decide whether `_xptr_` is still needed (WTF only now, absent on Mac)
- [ ] Point `README.md` at `CONTRIBUTING.md`
