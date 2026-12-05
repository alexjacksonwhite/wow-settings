# AllTheThings

## [5.5.0a](https://github.com/ATTWoWAddon/AllTheThings/tree/5.5.0a) (2026-12-02)
[Full Changelog](https://github.com/ATTWoWAddon/AllTheThings/compare/5.5.0...5.5.0a) [Previous Releases](https://github.com/ATTWoWAddon/AllTheThings/releases)

- [Forever] Show where to get the Vial of Earth Song Water.  
    - Rot and Regret (93404): the vial objective now lists the Earth Song  
      Splash (612179) it is looted from, with directions to the geyser in  
      the pool below Princess Theradras (Wowhead Forever comment).  
    - ObjectDB: name and model for the Earth Song Splash.  
    - Compiled the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- Fix a few minor errors  
- [Tooltip] Turn off secret unit matching on 12.1.7.  
    - 12.1.7 only takes secret values in C\_Intl.CompareStrings and  
      IsNormalized during untainted execution, which addon code never is,  
      so the secret-unit tooltip block can no longer select a candidate.  
    - It is now skipped on interface 120107+ instead of building candidates  
      on every hover only for the compare to be refused; secret units fall  
      back to the creatureID line as before.  
    Co-authored-by: ImUnicke <imunicke+github@gmail.com>  
    Assisted-by: claude-opus-5-5.  
- [Forever] Add the Tiny Azure Whelpling to Winterspring.  
    - Tiny Azure Whelpling (268503) drops from Cobalt Whelps, Broodlings  
      and Spell Eaters in Winterspring (Wowhead Forever); it was only  
      listed under the Black Market, where it is also sold.  
    - Compiled the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Hide Burninate's Thorium repeatables.  
    - Master Smith Burninate doesn't offer Gaining Acceptance (7737) or the  
      three Restoring Fiery Flux Supplies quests (7736, 8241, 8242) in  
      Forever yet (checked in game after What the Flux? at Neutral), so  
      they are commented out until confirmed, like Lokhtos's quests.  
    - Compiled the Forever DB.  
    Assisted-by: claude-opus-5-5.  
- [Tooltip] Skip spawn GUID fields on retail 12.1.7.  
    - Retail 12.1.7 obfuscates the server and spawn IDs in creature and  
      object GUIDs, like Forever already did, so Alive, Spawned and Layer  
      read garbage (or failed to parse) there.  
    - New app.SpawnGUIDsObfuscated (Forever, or interface 120107+) hides  
      those tooltip lines and their Information settings; NPC IDs are not  
      affected.  
    Fixes #2817  
    Assisted-by: claude-opus-5-5.  
- [Locale] Mark missing UI translations with TODOs.  
    Add commented placeholders for eight locales to seven UI strings in the canonical locale order.  
    Assisted-by: gpt-6.2-astra.  
- [Locale] Fill gaps in zhTW UI text.  
    * Translate quest notices, reagent details, TSM imports, and backup help.  
    * Clarify auction price limits and use Taiwan coin symbols in the examples.  
    * Localize related entries, clipboard feedback, and completed source locations.  
    Assisted-by: gpt-6.2-astra.  
- [Locale] Fill gaps in zhCN UI text (#2816).  
    * Translate settings, quest notices, reagent tooltips, and the TSM prompt.  
    * Clarify that auction limits use the price a vendor pays for an item.  
    * Use localized window names in command help and test the Debugger mapping.  
    * Reuse existing labels for Mount Mods, First Crafts, and Profession Nodes.  
    Assisted-by: deepseek-v4-flash.  
- [Tooltip] Skip secret name matches the client refuses.  
    - C\_Intl.CompareStrings only takes secret values in untainted execution;  
      when a unit tooltip is drawn from a tainted path (seen in raids), the  
      secret-unit block threw on every hover.  
    - The match now runs in pcall; if the client refuses it, the block is  
      skipped for that hover and the tooltip falls back to the usual lines.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Source Pattern: Dawn Armor in Feralas.  
    - Pattern: Dawn Armor (252892) drops from the Gordok Ogre-Mage (11443)  
      outside Dire Maul; moved from Unknown to Item in the Leatherworking  
      profession DB and pruned from the Missing DB.  
    Assisted-by: claude-opus-5-5.  
- [Forever] Cap More Unstable Magic at Honored.  
    - More Unstable Magic (98476, Earthen Ring; 96602, Kirin Tor) is no  
      longer offered once the faction reaches Honored (player report).  
    Assisted-by: claude-opus-5-5.  
- [DB] Rebuilt all DBs to sync with the released version for Git users.  
