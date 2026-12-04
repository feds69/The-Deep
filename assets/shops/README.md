# Villa shops (Dec 4)
Four Harbour/coral villas re-blended in Blender with an open ground-floor stall (no shopkeeper). Walk into the glowing box in front to use the shop.

| Shop | Asset ID | Replaces | Opens |
|---|---|---|---|
| Trade | 97529533088351 | Villa 7 (Harbour Town) | trade lobby (DistrictEvt "trade") |
| Breed | 135702341532168 | Villa 2 + desk/tanks (Breeding Lab) | breeding (DistrictEvt "breed") |
| Gear | 121515738764677 | Palm Shack + Leilani | OpenWindow("Gear") |
| Sell | 129738152756838 | Clam Shop + Finn | Remotes.Sell |

- Models in Workspace.Island.Shops; each has GlowBox, Pad (tag ShopPad, attr Kind), NameAnchor (BillboardGui name).
- Trading Plaza villa (Villa 5) and its Trading Ledger removed. Everything removed is in ServerStorage.OldBuildings_Backup.ShopSwap_Dec4.
- Ocean.MineHere: 90x110 blue glow zone over the reef pit with a "Mine Here" name.
- NPCDialogue disabled (no NPCs). Selling range now = within 30 studs of the Sell pad.
- Source: TheDeep_VillaShops.blend (~/Pictures/TheDeepIcons/storefronts).
