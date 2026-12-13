// Cocaine crates: 16 bricks packed into one item that sells in a single stack slot (forge-1.7.10-mods's market-shops.json).
// Empty Crate: 8 HDPE Sheets around any log.
recipes.addShaped(<contenttweaker:empty_crate>, [
    [<Mekanism:Polyethene:2>, <Mekanism:Polyethene:2>, <Mekanism:Polyethene:2>],
    [<Mekanism:Polyethene:2>, <ore:logWood>, <Mekanism:Polyethene:2>],
    [<Mekanism:Polyethene:2>, <Mekanism:Polyethene:2>, <Mekanism:Polyethene:2>]]);
// Packed in the Induction Smelter, like the bags and bricks before it.
mods.thermalexpansion.Smelter.addRecipe(10000, <contenttweaker:cocaine_brick> * 16, <contenttweaker:empty_crate> * 1, <contenttweaker:cocaine_crate>);
