// OMT turrets and bases: their usual EnderIO-set recipe, with scrap and the tier's custom parts swapped in for the
// cheapest slots (IO buses, redstone, empty corners). The parts only come from bosses, crates and supply drops, so
// turrets can't be mass-produced.
//   T1: scrap   T2: scrap, LCD   T3: scrap, LCD, chip   T4: scrap, chip, GPU   T5: scrap, GPU
// Every OMT turret and base recipe is removed here, not in another script, so load order can't wipe these.
val s = <contenttweaker:scrap_metal>;
val lcd = <contenttweaker:lcd_display>;
val chip = <contenttweaker:chip>;
val gpu = <contenttweaker:Graphics_Card>;
val io = <openmodularturrets:ioBus>;
val cob = <minecraft:cobblestone>;
val red = <minecraft:redstone>;
val plank = <ore:plankWood>;
val es = <ore:ingotElectricalSteel>;
val ds = <ore:ingotDarkSteel>;
val sou = <ore:ingotSoularium>;
val dia = <ore:gemDiamond>;
val eye = <minecraft:ender_eye>;
val obs = <minecraft:obsidian>;
val vc = <EnderIO:itemMaterial:6>;
val robs = <EnderIO:blockReinforcedObsidian>;
val b1 = <openmodularturrets:barrelTierOne>;
val c1 = <openmodularturrets:chamberTierOne>;
val b2 = <openmodularturrets:barrelTierTwo>;
val c2 = <openmodularturrets:chamberTierTwo>;
val b3 = <openmodularturrets:barrelTierThree>;
val c3 = <openmodularturrets:chamberTierThree>;
val b4 = <openmodularturrets:barrelTierFour>;
val b5 = <openmodularturrets:barrelTierFive>;
val c5 = <openmodularturrets:chamberTierFive>;

// Bases: the IO buses become the custom parts; scrap takes a corner.
recipes.remove(<openmodularturrets:baseTierWood>);
recipes.addShaped(<openmodularturrets:baseTierWood>, [[cob, plank, cob], [plank, <openmodularturrets:sensorTierOneItem>, plank], [cob, s, cob]]);
recipes.remove(<openmodularturrets:baseTierOneBlock>);
recipes.addShaped(<openmodularturrets:baseTierOneBlock>, [[es, <ThermalExpansion:capacitor:2>, es], [s, <openmodularturrets:sensorTierTwoItem>, lcd], [es, <EnderIO:itemBasicCapacitor>, es]]);
recipes.remove(<openmodularturrets:baseTierTwoBlock>);
recipes.addShaped(<openmodularturrets:baseTierTwoBlock>, [[<ore:ingotElectrum>, <ThermalExpansion:Frame:6>, <ore:ingotElectrum>], [lcd, <openmodularturrets:sensorTierThreeItem>, chip], [s, <EnderIO:itemBasicCapacitor:1>, <ore:ingotElectrum>]]);
recipes.remove(<openmodularturrets:baseTierThreeBlock>);
recipes.addShaped(<openmodularturrets:baseTierThreeBlock>, [[dia, <openmodularturrets:sensorTierFourItem>, dia], [chip, <ThermalExpansion:Frame:8>, gpu], [s, <EnderIO:itemBasicCapacitor:2>, dia]]);
recipes.remove(<openmodularturrets:baseTierFourBlock>);
recipes.addShaped(<openmodularturrets:baseTierFourBlock>, [[robs, <ThermalExpansion:Frame:10>, robs], [gpu, <openmodularturrets:sensorTierFiveItem>, io], [s, <EnderIO:itemBasicCapacitor:2>, robs]]);

// T1: scrap in an empty slot or for a redstone.
recipes.remove(<openmodularturrets:disposeItemTurret>);
recipes.addShaped(<openmodularturrets:disposeItemTurret>, [[s, b1, null], [cob, c1, cob], [cob, red, cob]]);
recipes.remove(<openmodularturrets:potatoCannonTurret>);
recipes.addShaped(<openmodularturrets:potatoCannonTurret>, [[cob, b1, cob], [cob, b1, cob], [red, c1, s]]);

// T2: an LCD for an IO bus, scrap in an empty slot or for an electrical steel.
recipes.remove(<openmodularturrets:machineGunTurret>);
recipes.addShaped(<openmodularturrets:machineGunTurret>, [[s, b2, null], [es, b2, es], [lcd, c2, io]]);
recipes.remove(<openmodularturrets:incendiaryTurret>);
recipes.addShaped(<openmodularturrets:incendiaryTurret>, [[b2, s, b2], [c2, es, c2], [lcd, es, io]]);

// T3: LCD + chip, scrap for the IO bus.
recipes.remove(<openmodularturrets:grenadeTurret>);
recipes.addShaped(<openmodularturrets:grenadeTurret>, [[lcd, b3, chip], [ds, c3, ds], [ds, s, ds]]);
recipes.remove(<openmodularturrets:relativisticTurret>);
recipes.addShaped(<openmodularturrets:relativisticTurret>, [[ds, <minecraft:ender_pearl>, ds], [lcd, <openmodularturrets:sensorTierThreeItem>, chip], [ds, s, ds]]);

// T4: chip + GPU, scrap for the IO bus. (OMT's rocket takes two T4 barrels and no chamber.)
recipes.remove(<openmodularturrets:rocketTurret>);
recipes.addShaped(<openmodularturrets:rocketTurret>, [[sou, b4, sou], [sou, b4, sou], [chip, s, gpu]]);
recipes.remove(<openmodularturrets:teleporterTurret>);
recipes.addShaped(<openmodularturrets:teleporterTurret>, [[eye, dia, eye], [chip, <openmodularturrets:sensorTierFourItem>, gpu], [eye, s, eye]]);

// T5: a GPU for an IO bus, scrap for an obsidian.
recipes.remove(<openmodularturrets:laserTurret>);
recipes.addShaped(<openmodularturrets:laserTurret>, [[vc, b5, vc], [obs, c5, obs], [gpu, s, io]]);
recipes.remove(<openmodularturrets:railGunTurret>);
recipes.addShaped(<openmodularturrets:railGunTurret>, [[vc, b5, vc], [s, b5, obs], [gpu, c5, io]]);
