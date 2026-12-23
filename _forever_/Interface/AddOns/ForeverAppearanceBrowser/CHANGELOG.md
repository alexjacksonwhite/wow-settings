# Changelog

## 1.9.2

- **Search fix:** searching and then switching to another slot could show an empty grid until the search text was changed.
- **Hidden appearances stay listed:** whole pages of uncollected appearances (items the game hides until you meet a requirement) could disappear after browsing other slots, until the window was reopened.
- **Filter reset button:** the filter button always showed its reset "x", even with no filters changed. It now only shows when Collected, Not Collected or a Sources filter is changed, and clicking it turns them all back on.
- **Hidden appearances are remembered between sessions,** so they show right away after logging in or /reload instead of after the background scan. The list is rebuilt automatically after a game patch.

## 1.9.1

- **View on Wowhead:** right-click an uncollected appearance to get its Wowhead link. It follows the item you picked with Tab. Addons can't open a browser, so a box shows the link ready to copy with Ctrl+C.
- **Sets tab:** right-click an uncollected piece icon in a set's details for that item's Wowhead link.
- **One tile per armor type:** a look shared by items of different armor types now shows one tile per armor type, and the tooltip lists only that type's items.
- **Off-hand weapons** follow Forever's class rules (for example, Shamans can't dual-wield).
- **Sets tab loading** pauses during tooltips, loot, rolls and combat, so tooltips no longer flicker or vanish. Sets start caching shortly after login.
- **Sets tab dressing fixes:** no more model freezes from items that haven't loaded, late pieces go straight onto the model, a note shows when only part of a set can be shown, and piece icons are evenly spaced.
