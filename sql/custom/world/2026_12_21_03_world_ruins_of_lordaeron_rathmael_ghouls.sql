-- Ruins of Lordaeron (map 2999), Rath'mael 250657: stop the out-of-combat ghoul raising
-- and remove 7 static Ghoul (250627) spawns that duplicated the summon points at the graves.
-- No creature_addon / formation / game_event / pool / spawn_group rows reference these guids.
DELETE FROM `creature` WHERE `guid` IN (21300154,21300152,21300144,21300153,21300142,21300155,21300143) AND `id` = 250627;
DELETE FROM `creature_addon` WHERE `guid` IN (21300154,21300152,21300144,21300153,21300142,21300155,21300143);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 250657 AND `source_type` = 0 AND `id` = 2;
DELETE FROM `smart_scripts` WHERE `entryorguid` BETWEEN 25065700 AND 25065706 AND `source_type` = 9;
