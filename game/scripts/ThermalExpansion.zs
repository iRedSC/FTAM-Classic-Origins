mods.thermalexpansion.Smelter.addRecipe(3000, <psychedelicraft:tobaccoLeaf> * 3, <ThermalExpansion:material:516> * 1, <psychedelicraft:driedTobacco>);
mods.thermalexpansion.Smelter.addRecipe(3000, <psychedelicraft:driedTobacco> * 5, <contenttweaker:paper_stack> * 1, <psychedelicraft:cigar>);
mods.thermalexpansion.Smelter.addRecipe(3000, <psychedelicraft:driedTobacco> * 2, <minecraft:paper> * 1, <psychedelicraft:cigarette>);

mods.thermalexpansion.Smelter.addRecipe(3000, <minecraft:skull:1> * 64, <ThermalFoundation:material:76> * 64, <minecraft:nether_star>);


mods.thermalexpansion.Smelter.addRecipe(4200, <EnderIO:itemMaterial:2> * 8, <minecraft:gunpowder> * 64, <contenttweaker:industrial_powder>);
mods.thermalexpansion.Smelter.addRecipe(4200, <EnderIO:itemMaterial:2> * 8, <ThermalFoundation:material:17> * 64, <contenttweaker:potassium_nitrate>);

mods.thermalexpansion.Smelter.addRecipe(6500, <psychedelicraft:cannabisLeaf> * 5, <ThermalExpansion:material:516> * 3, <psychedelicraft:driedCannabisLeaves>);
mods.thermalexpansion.Smelter.addRecipe(6500, <psychedelicraft:cannabisBuds> * 5, <ThermalExpansion:material:516> * 3, <psychedelicraft:driedCannabisBuds>);
mods.thermalexpansion.Smelter.addRecipe(6500, <psychedelicraft:driedCannabisLeaves> * 9, <contenttweaker:bag> * 1, <contenttweaker:weed_bag>);
mods.thermalexpansion.Smelter.addRecipe(6500, <contenttweaker:weed_bag> * 9, <contenttweaker:clayandgravel> * 1, <contenttweaker:weed_brick>);
mods.thermalexpansion.Smelter.addRecipe(6500, <psychedelicraft:driedCannabisLeaves> * 4, <minecraft:paper> * 2, <psychedelicraft:joint>);

mods.thermalexpansion.Smelter.addRecipe(10000, <psychedelicraft:cocaLeaf> * 5, <ThermalExpansion:material:517> * 3, <psychedelicraft:driedCocaLeaves>);
mods.thermalexpansion.Smelter.addRecipe(10000, <contenttweaker:cocaine_bag> * 10, <contenttweaker:clayandgravel> * 1, <contenttweaker:cocaine_brick>);
mods.thermalexpansion.Smelter.addRecipe(10000, <psychedelicraft:cocaine_powder> * 5, <contenttweaker:bag> * 1, <contenttweaker:cocaine_bag>);
mods.thermalexpansion.Pulverizer.addRecipe(10000, <psychedelicraft:driedCocaLeaves> * 1, <psychedelicraft:cocaine_powder>);

mods.thermalexpansion.Pulverizer.addRecipe(500, <MineFactoryReloaded:rubberwood.log>, <MineFactoryReloaded:rubber.raw>);
mods.thermalexpansion.Pulverizer.addRecipe(500, <minecraft:dye:3>, <harvestcraft:cocoapowderItem>);
mods.thermalexpansion.Pulverizer.addRecipe(30000, <Mekanism:Polyethene:2>, <MineFactoryReloaded:plastic.raw> * 5);
mods.thermalexpansion.Pulverizer.removeRecipe(<minecraft:wool:*>);


mods.thermalexpansion.Pulverizer.addRecipe(3000, <BiomesOPlenty:gems:4>, <contenttweaker:potassium_nitrate> * 1, <contenttweaker:potassium_nitrate>, 15);

mods.thermalexpansion.Smelter.addRecipe(1000, <contenttweaker:clayandgravel> * 1, <MineFactoryReloaded:plastic.raw> * 1, <contenttweaker:polymer>);

mods.thermalexpansion.Furnace.removeRecipe(<roadstuff:itemBitumen>);
// Sky Stone without meteors: Obsidian + Ender Pearl in the Induction Smelter.
mods.thermalexpansion.Smelter.addRecipe(4000, <minecraft:obsidian>, <minecraft:ender_pearl>, <appliedenergistics2:tile.BlockSkyStone> * 4);

// Hardened walls: 32 of the tier below (stone bricks for tier 1) and 5 of the upgrade material make 32 of the next tier.
// 800 RF at the Smelter's 40 RF/t base power (cofh/thermalexpansion/common.cfg) is 20 ticks: one second per craft.
mods.thermalexpansion.Smelter.addRecipe(800, <minecraft:stonebrick> * 32, <BiomesOPlenty:misc> * 5, <openmodularturrets:hardWallTierOne> * 32);
mods.thermalexpansion.Smelter.addRecipe(800, <openmodularturrets:hardWallTierOne> * 32, <BigReactors:BRMetalBlock:2> * 5, <openmodularturrets:hardWallTierTwo> * 32);
mods.thermalexpansion.Smelter.addRecipe(800, <openmodularturrets:hardWallTierTwo> * 32, <EnderIO:itemAlloyEndergy> * 5, <openmodularturrets:hardWallTierThree> * 32);
mods.thermalexpansion.Smelter.addRecipe(800, <openmodularturrets:hardWallTierThree> * 32, <ExtraUtilities:decorativeBlock1:1> * 5, <openmodularturrets:hardWallTierFour> * 32);
mods.thermalexpansion.Smelter.addRecipe(800, <openmodularturrets:hardWallTierFour> * 32, <minecraft:iron_ingot> * 5, <openmodularturrets:hardWallTierFive> * 32);

// Hyper machines (Fixtures): 8 of TE's machine around a Superluminal Acceleration Card make one at 16x speed.
// Any tier of TE machine counts; the hyper one comes out basic.
recipes.addShaped(<fixtures:hyper_machine:1>, [[<ThermalExpansion:Machine:1>, <ThermalExpansion:Machine:1>, <ThermalExpansion:Machine:1>], [<ThermalExpansion:Machine:1>, <appliedenergistics2:item.ItemMultiMaterial:67>, <ThermalExpansion:Machine:1>], [<ThermalExpansion:Machine:1>, <ThermalExpansion:Machine:1>, <ThermalExpansion:Machine:1>]]);
recipes.addShaped(<fixtures:hyper_machine:3>, [[<ThermalExpansion:Machine:3>, <ThermalExpansion:Machine:3>, <ThermalExpansion:Machine:3>], [<ThermalExpansion:Machine:3>, <appliedenergistics2:item.ItemMultiMaterial:67>, <ThermalExpansion:Machine:3>], [<ThermalExpansion:Machine:3>, <ThermalExpansion:Machine:3>, <ThermalExpansion:Machine:3>]]);
