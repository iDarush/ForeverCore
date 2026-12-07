-- Quest 94485 "Tears of the Lady" / "Девичьи слезы": Lady's Tear Moss (gameobject 619450) stayed on the tree after it was looted.
-- The object is a chest (type 3). In this core, a chest despawns on loot only when ChestFlags (Data20) has the Consumable bit
-- (GameObjectChestFlags::Consumable = 0x0001), see GameObjectTemplate::IsDespawnAtAction. The row had Data20 = 4096
-- (ForceSingleLooter only). Similar gather nodes at VerifiedBuild 70124 (Ripe Stormapple, Flutterfly Dust, Zephyrseed Cone)
-- use Data20 = 4097 (ForceSingleLooter | Consumable). Data3 is unused for chests here. Safe to run again.

UPDATE `gameobject_template` SET `Data20` = 4097 WHERE `entry` = 619450 AND `Data20` = 4096;