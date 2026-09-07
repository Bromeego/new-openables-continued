# NOP Next changes

This branch is an incremental modernization of New Openables that preserves existing profiles and the default single-button workflow.

## Player-facing changes

 - Blizzard Edit Mode placement with per-layout positions, mouse dragging, keyboard nudging, and legacy-position migration.
 - Optional two-to-eight button openable queue with direction, spacing, and mouseover controls.
 - Category filters for containers, collectibles, housing decor, recipes, profession items, reputation, quest starters, curios, and other learnables.
 - Cooldown-aware selection so another eligible item can take the button.
 - Custom item manager with quantity, category, enabled state, removal, and import/export.
 - `/nop explain <itemID>` diagnostics for hidden and eligible items.
 - Correct toy-known detection and `/nop tspell` diagnostics.
 - Learnable transmog tokens remain eligible when their armour class is shown in red for the current character.
 - Opt-in-only anonymous analytics, disabled by default.

## Item data

 - Midnight profession treatises with weekly completion checks.
 - Midnight Dawncrest packs and Rattling Bag o' Gold.
 - All 12.1 Mistcrest downgrade, upgrade, and Warbound packs.
 - The War Within Season 3 community suggestions, including 100 Coffer Key Shards.
 - Legion Remix community contribution from upstream PR #47.
 - Brightly Colored Egg for Noblegarden.
 - Multi-item requirements, initially used for Key Framing plus 30 Key Fragments.

## Maintenance

 - Named, documented item-rule schema layered over the legacy positional tables.
 - Automatic migration of existing `/nop add` entries.
 - Expansion and event data split into focused modules under `Data/`.
 - HereBeDragons removed in favor of Blizzard's `C_Map` API.
 - Action-button frame handling corrected for Midnight's updated template.
 - Tooltip anchoring allows external tooltip addons to apply their hooks.
 - CI now checks Lua 5.1 syntax, rule data, rule-engine behavior, and whitespace.
 - Release workflow dependencies updated and pinned.

AI-assisted development was used for implementation, review, tests, and documentation. All changes still require in-game validation because secure-button and tooltip behavior cannot be fully reproduced outside the WoW client.
