-- Mage Library turn-in books (Owen Thadd / Garion Wendell): ensure books are always lootable
-- regardless of active quest state (QuestRequired = 0) and drop with 100% chance.
UPDATE gameobject_loot_template
SET QuestRequired = 0, Chance = 100
WHERE (Entry = 119251 AND Item = 208185)  -- Apothecary Society Primer (GO 405879)
   OR (Entry = 119849 AND Item = 210177)  -- Ataeric: On Arcane Curiosities (GO 410299)
   OR (Entry = 119761 AND Item = 209846)  -- Secrets of the Dreamers (GO 409692)
   OR (Entry IN (119437, 407566) AND Item = 208800); -- Baxtan: On Destructive Magics (GO 407566)