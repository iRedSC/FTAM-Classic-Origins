import mods.mfr.MiningLaser;
import mods.mfr.Harvester;

//Add BOP Flowers into harvestables
Harvester.addHarvestable(<BiomesOPlenty:flowers:*>,"tree");

//Drills

//Start from an empty drill: MFR fills it from the ore dictionary at weights up to 175,
//so anything not cleared here (like Mekanism's Raw Osmium, which is oreOsmium) drowns out this list
MiningLaser.removeOre(<*>);
for color in 0 .. 16 {
    //a lens MFR gave no ores has no list, and clearing it would throw and stop this script; adding one makes the list
    MiningLaser.addPreferredOre(color, <minecraft:stone>);
    MiningLaser.removePreferredOre(color, <*>);
}

//Ores the drill mines, as ore blocks, which processing multiplies; sky stone is a block already.
//.weight(n) is MFR's weight n; "% n" would be n/100 and round down to 0.
//Weights follow MFR's own defaults, so common ores come up often and gems rarely.
MiningLaser.addOre(<minecraft:coal_ore>.weight(175));
MiningLaser.addOre(<minecraft:iron_ore>.weight(150));
MiningLaser.addOre(<minecraft:redstone_ore>.weight(100));
MiningLaser.addOre(<ThermalFoundation:Ore:0>.weight(90));                   //copper
MiningLaser.addOre(<ThermalFoundation:Ore:1>.weight(85));                   //tin
MiningLaser.addOre(<minecraft:glowstone>.weight(80));
MiningLaser.addOre(<minecraft:lapis_ore>.weight(80));
MiningLaser.addOre(<minecraft:gold_ore>.weight(70));
MiningLaser.addOre(<minecraft:quartz_ore>.weight(70));
MiningLaser.addOre(<ThermalFoundation:Ore:3>.weight(60));                   //lead
MiningLaser.addOre(<minecraft:diamond_ore>.weight(55));
MiningLaser.addOre(<Mekanism:OreBlock:0>.weight(50));                       //osmium
MiningLaser.addOre(<appliedenergistics2:tile.OreQuartz>.weight(50));
MiningLaser.addOre(<ThermalFoundation:Ore:4>.weight(40));                   //nickel
MiningLaser.addOre(<minecraft:emerald_ore>.weight(35));
MiningLaser.addOre(<ThermalFoundation:Ore:2>.weight(30));                   //silver
MiningLaser.addOre(<appliedenergistics2:tile.BlockSkyStone>.weight(30));
MiningLaser.addOre(<appliedenergistics2:tile.OreQuartzCharged>.weight(15));
MiningLaser.addOre(<ThermalFoundation:Ore:5>.weight(15));                   //platinum
MiningLaser.addOre(<BigReactors:YelloriteOre>.weight(10));

//Lenses: each one boosts the ores it names
MiningLaser.addPreferredOre(0, <minecraft:quartz_ore>);

MiningLaser.addPreferredOre(1, <ThermalFoundation:Ore:0>);

MiningLaser.addPreferredOre(3, <minecraft:diamond_ore>);
MiningLaser.addPreferredOre(3, <Mekanism:OreBlock:0>);
MiningLaser.addPreferredOre(3, <ThermalFoundation:Ore:2>);

MiningLaser.addPreferredOre(4, <minecraft:glowstone>);
MiningLaser.addPreferredOre(4, <minecraft:gold_ore>);
MiningLaser.addPreferredOre(4, <BigReactors:YelloriteOre>);
MiningLaser.addPreferredOre(4, <ThermalFoundation:Ore:4>);

MiningLaser.addPreferredOre(5, <minecraft:emerald_ore>);

MiningLaser.addPreferredOre(8, <ThermalFoundation:Ore:1>);

MiningLaser.addPreferredOre(9, <appliedenergistics2:tile.OreQuartz>);
MiningLaser.addPreferredOre(9, <appliedenergistics2:tile.OreQuartzCharged>);

MiningLaser.addPreferredOre(10, <ThermalFoundation:Ore:3>);

MiningLaser.addPreferredOre(11, <minecraft:lapis_ore>);

MiningLaser.addPreferredOre(12, <minecraft:iron_ore>);

MiningLaser.addPreferredOre(14, <minecraft:redstone_ore>);

MiningLaser.addPreferredOre(15, <minecraft:coal_ore>);
