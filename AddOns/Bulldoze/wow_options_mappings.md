# WoW Option Mappings (Retail 12.0.0 / 120000)

## Format
- **Menu**: path in Game Menu
- **Label**: UI label
- **System**: CVar / API / Settings
- **Read**: function / key used to read current state
- **Write**: function used to set
- **On / Off args**: arguments used
- **/run**: debug commands (manual validation)

---

## Gameplay->Controls

### Auto Loot
- System: CVar
- Read: C_CVar.GetCVar("autoLootDefault")
- Write: C_CVar.SetCVar("autoLootDefault", value)
- On args: ("autoLootDefault","1")
- Off args: ("autoLootDefault","0")
- /run on:  /run C_CVar.SetCVar("autoLootDefault","1")
- /run off: /run C_CVar.SetCVar("autoLootDefault","0")

### Enable Interact Key
- System: CVar (enum)
- Read: C_CVar.GetCVar("SoftTargetInteract")
- Write: C_CVar.SetCVar("SoftTargetInteract", value)
- On args: ("SoftTargetInteract","3")
- Off args: ("SoftTargetInteract","0")
- /run on:  /run C_CVar.SetCVar("SoftTargetInteract","3")
- /run off: /run C_CVar.SetCVar("SoftTargetInteract","0")

---

## Gameplay->Interface->Display

### Tutorials
- System: CVar
- Read: C_CVar.GetCVar("showTutorials")
- Write: C_CVar.SetCVar("showTutorials", value)
- On args: ("showTutorials","1")
- Off args: ("showTutorials","0")

### Tutorials (NPE)
- System: CVar
- Read: C_CVar.GetCVar("showNPETutorials")
- Write: C_CVar.SetCVar("showNPETutorials", value)
- On args: ("showNPETutorials","1")
- Off args: ("showNPETutorials","0")

### Replace Player Frame Portraits
- System: UNKNOWN (needs in-game verification)
- Notes: do not guess; capture the actual mapping when identified

### Replace My Frame Portrait
- System: UNKNOWN (needs in-game verification)
- Notes: do not guess; capture the actual mapping when identified

---

## Unmapped / Unknown (needs in-game verification)
- Gameplay->Social: Real Time Chat Filtering (“No one”)
- Gameplay->Social: Restrict Calendar Invites
- Gameplay->Ping System: Enable Pings / Ping Mode / Ping Sounds / Show Pings in Chat
- Gameplay->Gameplay Enhancements: Assisted Highlight / Cooldown Manager / Damage Meter
- Gameplay->Action Bars: prefer Settings proxy keys or SetActionBarToggles; record the actual source of truth you settle on
