# New Openables - Continued

## One-click access to openable and learnable items in your bags

New Openables (NOP) scans your bags and places usable items on an action-style button. It can open containers, combine item stacks, learn collectibles, use reputation tokens, handle lockboxes, and surface quest items without searching through every bag.

This project continues the original [New Openables](https://www.curseforge.com/wow/addons/new-openables) and the later [srhinos maintenance fork](https://github.com/srhinos/new-openables).

### Features

 - Use the original single button or an optional queue of up to eight items.
 - Move the main button with Blizzard Edit Mode; positions are saved per Edit Mode layout.
 - Grow the queue left, right, up, or down, with adjustable spacing and optional mouseover expansion.
 - Detect openable containers and learnable pets, mounts, toys, appearances, recipes, housing decor, curios, and other usable items.
 - Filter detected items by category and hide items while they are on cooldown.
 - Add custom items with required stack counts and categories from the settings panel or slash commands.
 - Export and import custom item rules between characters or installations.
 - Explain why a particular item is eligible or hidden.
 - Right-click to skip an item for the current cycle, or Ctrl-right-click to blacklist it permanently.
 - Lockpick eligible lockboxes for rogues and show usable quest items on the optional quest bar.

### Included community data

Expansion and event entries live in small named rule modules, making seasonal updates safer than editing the scanner itself. Current modules include Midnight treatises, Dawncrest containers, the complete 12.1 Mistcrest pack family, The War Within Season 3 suggestions, Legion Remix contributions, and recurring event items.

### Useful commands

 - `/nop add <itemID> [quantity]` adds or updates a custom item.
 - `/nop remove <itemID>` removes a custom item.
 - `/nop explain <itemID>` reports the matching rule and why the item is shown or hidden.
 - `/nop export` prints a portable custom-rule string.
 - `/nop import <export string>` imports custom rules.
 - `/nop list` shows permanently blacklisted items.
 - `/nop unlist <itemID>` removes one permanent blacklist entry.
 - `/nop clear` clears permanent blacklists.
 - `/nop reset` restores the default button size and position.

### Upgrading

Existing profiles, blacklists, custom `/nop add` entries, and button positions are preserved. Legacy custom entries are migrated to named rules while retaining the compatibility table used by older versions. Edit Mode positions are stored separately for each Blizzard layout.

The original single-button behavior remains the default. Additional queue buttons can be enabled under **Options → AddOns → New Openables → Button → Openable queue**.

### Development

First-party Lua syntax, named item rules, rule-engine behavior, and whitespace are checked by GitHub Actions. Run `./tools/validate.sh` locally with Lua 5.1 installed.

Blizzard Edit Mode integration uses the included EditModeExpanded-1.0 library by Teelo. HereBeDragons is no longer required; current map detection uses Blizzard's `C_Map` API directly.

### Privacy

Anonymous Wago feature counters are disabled by default. They run only when the separate WagoAnalytics addon is installed and the player explicitly enables the option.

### Credits

The original single-button idea came from Driizt@BB_EU. The quest-item bar is based on Quest Item Bar by Nickenyfiken and ZidayaXis. This continuation includes work from the project's maintainers and community contributors.
