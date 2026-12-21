-- Ruins of Lordaeron (map 2999): The Abandoned and Viktor the Vile were summoned again after a kill.
-- The statue Stalker (spawn 21300268) and the Warm Kindling fire (gameobject 616225) keep "done" only as an in-memory
-- SmartAI phase. A grid unload/reload (or instance reload) resets them to phase 1, so the event ran again.
-- Fix: their start events only run while the instance boss state (ClassicDungeonEncounterTracker) is not DONE.
-- CONDITION_SOURCE_TYPE_SMART_EVENT (22): SourceGroup = event id + 1, SourceEntry = entryorguid, SourceId = source_type.
-- CONDITION_INSTANCE_INFO (13): Value1 = boss slot, Value2 = DONE (3), Value3 = INSTANCE_INFO_BOSS_STATE (2), negated.

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND ((`SourceGroup`=2 AND `SourceEntry`=-21300268 AND `SourceId`=0) OR (`SourceGroup`=2 AND `SourceEntry`=616225 AND `SourceId`=1));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,-21300268,0,0,13,1,3,3,2,1,0,0,'','Stalker (statue) - Player in range - only if The Abandoned (boss 3) is not DONE'),
(22,2,616225,1,0,13,1,5,3,2,1,0,0,'','Warm Kindling - On Use - only if Viktor the Vile (boss 5) is not DONE');
