# Console Port

## [3.3.17](https://github.com/seblindfors/ConsolePort/tree/3.3.17) (2026-11-28)
[Full Changelog](https://github.com/seblindfors/ConsolePort/compare/3.3.16...3.3.17) [Previous Releases](https://github.com/seblindfors/ConsolePort/releases)

- Merge pull request #337 from seblindfors/forever  
    Release 3.3.17  
- Bump version to 3.3.17  
- Merge pull request #335 from seblindfors/blizzard-bar-toggles  
    Add switches for hiding Blizzard's action bars 2 to 8  
- Switches for action bars 2 and 3 too, hidden by default  
- Merge pull request #334 from seblindfors/strict-modifiers  
    Add a strict modifier binding option  
- Describe the layer controller  
- Describe the row walk  
- Apply the row in one pass over its sources  
- Claim each strict combination once  
- Tidy the layer environment setup  
- Translate the strict modifier strings  
- Bindings: add a strict modifier binding option  
    Holding a modifier whose combination has no binding makes the game  
    drop the modifier and fire the unmodified button instead. The layer  
    controller now claims those combinations against an empty sink button  
    when the new Modifiers setting is on, so a held modifier always swaps  
    the binding set. The cluster flyout stops borrowing the main button's  
    icon for such a slot while the option is on.  
- Add switches for hiding Blizzard's action bars 4 to 8  
- Merge pull request #333 from blazze11/retail-interface-version  
    Update the Retail interface version to 120105  
- Update the Retail interface version to 120105  
- Reject catcher modifier taps that form no layer  
- Merge pull request #332 from seblindfors/forever  
    Read the global cooldown from the right spell on Forever  
- Invert the global cooldown spell check  
- Read the global cooldown from spell 29515 on Forever  
- Merge pull request #331 from seblindfors/cluster-redesign  
    Redesign cluster buttons, flyouts, and the Pet Ring  
- Guard swipe color compares, fall back to global item cooldown, fix V1 main icon key  
- Restore pet ring button fade as the default  
- Keep swings across bar hides, probe the cast frame by creating it, seed the editor state on load  
- Translate the cluster design strings in all locales  
- Bring cluster casting and cooldowns to house standard and fix their review defects  
- Read pet ring assets and shared constants from the model  
- Declare cluster designs, asset paths and shared constants in the model  
- Bring the pet ring to house standard and guard its secret reads  
- Ship the cluster and pet ring textures as BLP  
- Guard pet cooldown values against secrets  
- Leave the legacy swipe color out of the cluster migration  
- Redesign cluster buttons, flyouts, and the Pet Ring  
    - Refresh Round Silver and add four cluster designs with matching  
      presets: Beveled Silver, Round Gold, Hex Gold, and Squared Gold.  
    - Update preset spacing and give the Pet Ring new textures, autocast  
      and toggle animations, and borders that match the selected design.  
    - Add masked spellcast, channel, empower, and attack animations.  
      Update cooldown, GCD, and charge sweeps to fit each button shape.  
    - Fit proc bursts and looping glows to main buttons and flyouts.  
      Pulse the icon rim green while placing a ground-targeted spell.  
    - On Forever, show a swing timer on Attack and Auto Shot.  
- Merge pull request #330 from seblindfors/locale-all  
    Translate the strings the locale extractor missed, in all locales  
- Translate option names in all locales, drop dead zhCN keys  
- Keep all-caps option names in the locale filter  
- Translate the newly extracted strings in all locales  
- Pass bullet list topics as locale literals  
- Extract log, option, doc and composed strings for locales  
- Route hardcoded config and bar strings through the locale  
- zhCN: translate remaining config UI and add missing locale entries  
