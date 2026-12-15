<img src="docs/icon.png" width="88" alt="FarmSession">

# FarmSession · WoW Forever gold farming tracker

[Download the addon](https://github.com/zergzorg/FarmSession/releases/latest) · [Русский](README.ru.md) · [Report a bug](https://github.com/zergzorg/FarmSession/issues/new)

**Is this spot worth another lap?** Run a 15-minute trial, then compare gold per hour across routes. FarmSession tracks coins, vendor loot, auction estimates and skinning while you play. Built for World of Warcraft Forever, interface 16001. English and Russian. Optional Auctionator integration.

![What to farm — English UI mockup with simulated prices](docs/en.png)

*Interface preview rendered from a test session. Prices are illustrative. This is not an in-game screenshot.*

## First run

1. Download **FarmSession-0.4.2.zip** from Releases. Extract it into `_forever_/Interface/AddOns`. Check for `FarmSession/FarmSession.toc` and restart the game.
2. Run an Auctionator scan or paste a CSV under Prices. Without an auction quote the tracker uses an imported price, vendor value or an unpriced label.
3. Type `/fsfarm guide`. Pick Black Slayer in Blasted Lands and click **15 min trial**. For an unplanned trip use **Free farm** in `/fsfarm`.
4. Compare routes after the run. Use `/fsfarm hud` to hide the tracker without stopping it. Try compact or text-only mode from the tracker.

## Read the numbers

- **Gold per 100 kills** helps compare mobs before your first run. Gold per hour needs your measured pace. Skinning is shown separately.
- A drop in 1 of 1 looted corpses after 9 kills is a tiny sample. Check coverage alongside drop chance. Prices include a 5% auction cut where applicable. A listing is not a sale.
- The public catalog includes 1,926 NPCs, 2,934 item IDs and 20,480 loot/skinning links. Starter zones cover 18 mobs. Turn off **Open world** to include entries without zone metadata. The bundled map loop is for Black Slayer (`/fsfarm map 5982`). Paths are straight-line guidance only.
- Your routes and history stay local. The addon sends no network requests. Russian clients use ruRU, all others default to English. Existing saved names stay as entered.
- First public build. Group attribution, late loot, map APIs and FPS still need live-client checks. Compare with your bags before relying on a short run.

[Data credits](FarmSession/SOURCES.md) · [Build, tests and optional full atlas](docs/build.md) · [Changes](CHANGELOG.md)
