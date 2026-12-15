# Catalog sources and licenses

**F.observed** — Forever Drop Tables contributors, https://github.com/valcheffnet/DropTables.
Counts from https://farm-ticker.vercel.app/data/loot.json are normalized into numeric indexes, with separate skinning and looting counts. Derived counts remain under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/). See LICENSE-DATA.txt and original import notices in Catalog.lua. The separate [Vulture Gizzard sample](https://guide.wow4ever.se/en/items/8396) is labelled as a single report.

**F.npcs and F.goods** — derived from [CMaNGOS classic-db](https://github.com/cmangos/classic-db/tree/199a4bb1c365c06c4e5d925b52ad6f3ffd4530be), GPL v3. See GPL-3.0.txt. We selected fields, matched Russian translations by ID, added the starter route zones and a five-stop Black Slayer loop. Rebuild with [tools/catalog.py](https://github.com/zergzorg/FarmSession/blob/v0.4.1/tools/catalog.py). The editable Lua tables themselves ship in the ZIP.

**Optional data** — tools/extended.py downloads Farm Ticker reference files on demand for local use. These additional tables are excluded from the public build. Please check upstream terms before redistributing any local builds.
