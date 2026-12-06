-- Zephras Isle: Mark of Akir (1254832) stayed on the player for good, so the Al'Aketh cultists in Falaath Village stayed friendly and the
-- Stormcallers / Living Lightning for "Havoc in the Highlands" (92550) could not be attacked ("Нельзя применить к этой цели").
-- The mark is only the undercover disguise: it is given by "Falaath Village" (92529) and must be gone once "Among the Faithful" (92528)
-- is handed in to Constable Aonda ("now everyone there is hostile"). Nothing in the DB removed it.
-- Uses the stock spell_area mechanism (no C++ change, no restart): with the AUTOREMOVE flag (2) the core drops the aura whenever the
-- quest state stops fitting the row (Player::SendQuestUpdate, on accept / complete / reward / abandon). It also stops the mark being
-- cast again (Jasaan's "I lost my mark" option, Sania) while no row fits. Run `.reload spell_area` on the worldserver console to apply live.
--  row 1: fits while 92528 is not rewarded (status mask NONE|COMPLETE|INCOMPLETE|FAILED = 1+2+8+32 = 43)  -> removed when 92528 is rewarded
--  row 2: fits while 92550 is not yet taken (status mask NONE = 1)  -> removed when 92550 is accepted (for characters already past 92528)
-- Safe to run again.

DELETE FROM `spell_area` WHERE `spell` = 1254832 AND `area` = 0 AND `quest_start` IN (92528, 92550);
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `gender`, `flags`, `quest_start_status`, `quest_end_status`) VALUES
(1254832, 0, 92528, 0, 0, 0, 2, 2, 43, 11),
(1254832, 0, 92550, 0, 0, 0, 2, 2, 1, 11);