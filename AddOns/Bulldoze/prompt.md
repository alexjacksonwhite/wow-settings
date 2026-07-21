**Context**
We want to make an initializer script for new characters in World of Warcraft, Midnight Expansion so that their game configurations can be easily set.

**Ask 0**
Make files
1. `mappings.lua` File (empty for now, this will be where our data struct will live)
2. `bulldoze.lua` File (logic, empty for now, see below asks)
3. `bulldoze.toc` File
    ```lua
    ## Interface: 120000
    ## Title: bulldoze
    ## Notes: bulldoze
    ## Author: <name>
    ## Version: 0.0.1

    mappings.lua
    bulldoze.lua
    ```
4. `wow_options_mappings.md` File
    This should contain the CVar name and/or API name. This will help us later to avoid searching the internet again. The specific options should be anything I can find in the in game menu. Action Bars, Auto Loot, Class Colors, etc. Optionally, a link to where this was found.

**Ask 1**
Below is a single UI option labels verbatim in the World of Warcraft Game UI.
Return the exact Lua API or CVAR actually used by Blizzard to toggle it.
- Prefer frame APIs / secure functions (e.g. SetActionBarToggles) over CVARs when applicable.
- If the UI does not map to a CVAR, do not guess one.
- Output only working Lua, no explanations.
- If multiple systems are involved, return all required calls.
- Do not assume CVARs exist for UI toggles; verify the actual function path first.
- Do NOT include file references, contentReference, oaicite, or similar annotations.
- Use this data structure
```lua
BULLDOZE_MAPPINGS = {
    options = {
        {
            -- user specific
            is_user_enabled = true, -- user specific (some may want on, or off)
            user_desired_value = "1",

            -- project specific
            is_enabled = true,
            menu = "Gameplay->Controls",
            label = "Auto Loot",
            description_human = "Pickup Loot Automatically.",
            description_call = "CVar boolean stored as string (0=off, 1=on)",
            kind = "cvar",
            supported_values = { "0", "1" },
            read = { 
                path = { "C_CVar", "GetCVar" },
                args = { "autoLootDefault" },
                projection = nil,
                example_lua = "C_CVar.GetCVar('autoLootDefault')",
                dump_kv = "/dump C_CVar.GetCVar('autoLootDefault')",
            },
            write = {
                path = { "C_CVar", "SetCVar" },
                args = { "autoLootDefault" },
                example_run = "/run C_CVar.SetCVar('autoLootDefault','1')",
                example_lua = "C_CVar.SetCVar('autoLootDefault', '1')",
                post = nil,
            },
            
        },
        {
            -- user specific
            is_user_enabled = true, -- user specific, when false totally ignore this option
            user_desired_value = "D3D11",

            -- project specific
            is_enabled = true, -- when false, totally ignore this option
            menu = "System->Graphics",
            label = "Graphics API (DirectX 11)",
            description_human = "Pick which Graphics API to use.",
            description_call = "CVar enum stored as string (D3D11=DirectX 11, d3d12=DirectX 12, auto=Auto Detect).",
            kind = "cvar",
            supported_values = { "D3D11", "d3d12", "auto" },
            read = { 
                path = { "C_CVar", "GetCVar" },
                args = { "gxApi" },
                projection = nil,
                example_lua = "C_CVar.GetCVar('gxApi')",
                dump_kv = "/dump C_CVar.GetCVar('gxApi')",
            },
            write = {
                path = { "C_CVar", "SetCVar" },
                args = { "gxApi" },
                post = { 
                    path = { "RestartGx" }, 
                    args = {}
                },
                example_run = "/run C_CVar.SetCVar('gxApi','D3D11'); RestartGx()",
                example_lua = "C_CVar.SetCVar('gxApi','D3D11'); RestartGx()",
            },
        },
        {
            -- user specific
            is_user_enabled = true, -- user specific, when false totally ignore this option
            user_desired_value = 5,

            -- project specific
            is_enabled = true, -- when false, totally ignore this option
            menu = "Edit Mode",
            label = "Active Layout",
            description_human = "Set Edit Mode Layout to an existing named layout by using the specific id",
            description_call = "Resolve layout name -> id, then call C_EditMode.SetActiveLayout(id).",
            kind = "api",
            supported_values = "dynamic", -- the possible options here are keyed in by the user, we can never define them
            read = {
                path = { "C_EditMode", "GetLayouts" },
                args = {},
                projection = { field = "activeLayout" },
                example_lua = "C_EditMode.GetLayouts().activeLayout",
                dump_kv = "/dump C_EditMode.GetLayouts().activeLayout",
            },
            write = {
                path = { "C_EditMode", "GetLayouts" },
                args = {},
                example_run = "/run C_EditMode.SetActiveLayout(5)",
                example_lua = "C_EditMode.SetActiveLayout(5)",
                post = nil,
            },
        }
    }
}
```

**Ask 2**
While the addon is loaded for the user within World of Warcraft, they should be able to type "/bulldoze" to execute the lua code we've made. We want to output the things we skipped, and what options were changed. This means we need some sort of "snapshot" of the before, and the "after" state. 
- We don't want a snapshot of ALL cvars or APIs, just the items we are attempting to set. 
- There should also be "h|H|help|HELP" arg support for "/bulldoze" , right now should just simply return a simple statement about what to expect. 
- Do not pre-list skipped items; determine status at runtime by checking API availability and diffing values before/after.


**Ask 3**
Once the user confirms it all works, let's add all the other options below.
There are a few fuzzy options that may or may not be in the UI, I will label those as "Other" and may include a brief description.

**Input**
Gameplay->Controls
- Auto Loot (enable)
- Enable Interact Key (enable)

Gameplay->Interface->Display
- Tutorials (disable)
- Replace Player Frame Portraits (enable)
- Replace My Frame Portrait (enable)

Gameplay->Interface->Raid Frames
- Display Power Bars (enable)
- Display Only Healer Power Bars (enable)
- Display Class Colors (enable)
- Display Main Tank and Assist (enable)

Gameplay->Interface->Arena Enemy Frames
- Display Power Bars (enable)
- Display Only Healer Power Bars (enable)
- Display Class Colors (enable)

Gameplay->Action Bars
- Action Bar 2,3,4,5,6 (enable)
- Action Bar 7, 8 (disable)

Gameplay->Combat
- Personal Resource Display (disable)
- Target of Target (enable)

Gameplay->Social
- Real Time Chat Filtering (set to "No one")
- Mature Language Filter (disable)
- Block Guild Invites (enable)
- Restrict Calendar Invites (enable)
- Online Friends (disable)
- Offline Friends (disable)
- Broadcast Updates (enable)
- Chat Timestamps (set to "15:27:32")

Gameplay->Ping System
- Enable Pings (enable)
- Ping Mode (set to "Quick Ping")
- Ping Sounds (enable, set to "100%")
- Show Pings in Chat (enable)

Gameplay->Gameplay Enhancements->Combat Assistant
- Assisted Highlight (disable)

Gameplay->Gameplay Enhancements->Cooldown Manager
- Enable Cooldown Manager (enable)

Gameplay->Gameplay Enhancements->Damage Meter
- Enable Damage Meter (enable)

Accessibility->Subtitles->Display
- Cinematic Subtitles (enable)

System->Graphics
- Graphics API (set to "DirectX 11")
- Max Background FPS (enable, set to "30 FPS")

System->Audio
- Master Volume (set to "30%")
- Music (set to "30%")
- Effects (set to "30%")
- Ambience (set to "30%")
- Dialog (set to "30%")
- Enable Pet Sounds (disable)
- Error Speech (disable)

Other
- Using a specific Edit Mode name.
- Floating Combat Text (enable): the numbers that appear when enemies take damage
- Minimap Townsfolk Tracking:
    Auctioneer (disable)
    Banker (disable)
    Barber (disable)
    Battlemaster (disable)
    Flight Master (disable)
    Food & Drink (disable)
    Innkeeper (disable)
    Item Upgrade (disable)
    Mailbox (enable)
    Profession Trainers (disable)
    Reagents (disable)
    Repair (enable)
    Stable Master (disable)
    Transmogrifier (disable)
- Minimap General Tracking (non-townsfolk):
    Ancient Mana nodes (enable/disable)
    Find Fish (enable/disable)
    Find Herbs (enable/disable)
    Find Minerals (enable/disable)
    Find Treasure (enable/disable)
    Gas Cloud Tracking (enable/disable)
    Infused Ruby Creatures & Objects (enable/disable)
    Points of Interest (enable/disable)
    Focus Target (enable/disable)
    Target (enable/disable)
    Track Digsites (enable/disable)
    Track Pets (enable/disable)
    Track Quest POIs (enable/disable)
    Track Warboards (enable/disable)
    Trivial Quests (enable/disable)
- Minimap Creature Tracking (class/other):
    Track Beasts (enable/disable) Hunter
    Track Demons (enable/disable) Hunter
    Track Dragonkin (enable/disable) Hunter
    Track Elementals (enable/disable) Hunter
    Track Giants (enable/disable) Hunter
    Track Hidden (enable/disable) Hunter
    Track Humanoids (enable/disable) Hunter
    Track Undead (enable/disable) Hunter
    Track Mechanicals (enable/disable) Hunter
    Sense Undead (enable/disable) Paladin
    Track Beasts (enable/disable) Druid (Cat Form)
    Track Humanoids (enable/disable) Druid (Cat Form)