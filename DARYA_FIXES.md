# Darya's custom fixes

Branch `darya-fixes` on the fork [iDarush/ForeverCore](https://github.com/iDarush/ForeverCore) (upstream: [Karrz1/ForeverCore](https://github.com/Karrz1/ForeverCore), also known as `Karrz1/TrinityCore`). Based on `forever-bots` at `d997ff5b`.

These SQL files live in `sql/custom/world/` so a new worldserver image (see `docker/Dockerfile`) picks them up on first start after a rebuild. They are safe to run again. They do **not** apply themselves to an already-running database: apply them by hand, then reload the matching table in the worldserver console (no container restart).

## Mark of Akir stays on after the undercover quests

- **File:** `sql/custom/world/2026_12_06_00_world_forever_mark_of_akir_remove.sql`
- **Symptom:** After handing in *Among the Faithful* (92528) and taking *Havoc in the Highlands* (92550), the Mark of Akir aura (spell 1254832) stayed on the player. Al'Aketh Stormcallers and Living Lightning in Falaath Village stayed friendly, and the client showed "Нельзя применить к этой цели" when trying to attack them.
- **Fix:** Two `spell_area` rows with the AUTOREMOVE flag. TrinityCore drops the aura when the quest state no longer matches:
  - on rewarding 92528 to Constable Aonda (the mark is only the disguise for the infiltration);
  - on accepting 92550, as a safety net for characters who already had 92528 rewarded before this fix.
- **How to apply on a live server** (already done on the local Docker world DB on 2026-12-06):

```bash
mysql world < sql/custom/world/2026_12_06_00_world_forever_mark_of_akir_remove.sql
```

Then, in the worldserver console:

```
.reload spell_area
```

Players who still have the mark can right-click the buff off, or abandon and re-take 92550 (accepting it removes the aura). Do not ask Sania or Jasaan to restore the mark after 92528 is rewarded: the same rows also block recasting it.

A rollback script is kept next to the fix in `C:\Users\idaru\Projects\ForeverCore\db-fixes\` (not in this branch).
## Hunter pet heals too slowly out of combat (C++, needs a worldserver rebuild)

- **File:** `src/server/game/Entities/Creature/Creature.cpp`, `Creature::RegenerateHealth()`
- **Symptom:** After a fight a hunter pet took over a minute to heal from low health. It healed slower than the hunter herself.
- **Cause:** Controlled creatures still used the retail rule of 1.5% max health per 2 s tick (`0.015f`), truncated to an integer. Forever already moved player regen to the vanilla spirit formula (`Player::RegenerateHealth`), but never did the same for pets. In vanilla a hunter pet gets back about 10% a tick (about 300 a tick at level 60).
- **Fix:**
  - Hunter pets (`IsHunterPet()`) now regenerate `10% * MaxHealth * Rate.Health` a tick, rounded, minimum 1 (if the rate is above 0). From near zero that is about 20 s to full health, instead of about 67 s.
  - Warlock demons, guardians and charmed units keep the old 1.5%.
  - Regen still runs only out of combat (`!IsEngaged()`), and Rate.Health still scales it.
- **Apply:** Rebuild the worldserver image from this branch and restart worldserver. There is no DB part.

## Instant mail within a game account

Characters on the same game account receive new mail with items or gold immediately. The Classic baseline on this branch delayed those messages by one hour. Player mail with items or gold sent to another game account still uses `MailDeliveryDelay`.

Bots send crafted items through `PlayerbotAPI::mail_send_item`, which uses zero delay. Returned mail with items follows `MailDraft::SendReturnToSender` and can still use `MailDeliveryDelay`. The instant-delivery rule for new mail does not change delivery times already recorded in the database.

## Learn traded profession recipes in a group

Grouped bots can learn recipe items from their bags while standing still out of combat. Whisper `learnrecipe 5771` or `learnrecipe [recipe item link]` to ask a bot to use a specific recipe. The bot checks its bags, skill, and current activity before trying to use the item.

## Craft orders hand over every item, and `trade me` works from the group leader

- **Symptom:** `craft <bag> x3` made three non-stacking bags, but the trade window held only one. The other two stayed in the bot's bags. A whispered `trade me <item>` was then refused as "not the owner".
- **Cause:** The craft delivery (`TradeShop::StoreDelivery`) remembered only the item, and `Step` put one item in the window. An unowned companion also took only the "safe" orders from its group, and `trade me` was not among them.
- **Fix:**
  - The delivery now carries the ordered count. Each window gets up to that many tradeable items (at most six; a bigger order takes another window), and a finished trade takes what left the bags off the count. The bot's own stock of the item is not given away.
  - `trade me` and `trade me <item name or link>` are accepted from the player who controls the bot's group (`ControlsForGroupOrder`), as `learnrecipe` is. An ordinary group member still cannot. The item name now matches regardless of letter case in any language (`trade me красная льняная сумка`).
- **Apply:** Rebuild the worldserver image from this branch and restart worldserver. No DB part.

## Revive Pet brings back a pet that is not summoned

- **Symptom:** With the hunter pet dead and not in the world (after a relog, a ship or a teleport), Revive Pet finished its cast but the pet came back as a corpse at 0 health, and a second cast was needed.
- **Cause:** `Spell::EffectResurrectPet` summoned the dead pet from the database, but the load is asynchronous, so `GetPet()` was still empty and the effect returned before reviving anything.
- **Fix:** The cast now passes the revive health percent through `Player::SummonPet` into `Pet::LoadPetFromDB`. The load callback then brings the pet in alive at that percent of its max health (instead of `JUST_DIED`) and saves it at once. A dead pet that is already in the world is revived as before.
- **Apply:** Rebuild the worldserver image from this branch and restart worldserver. No DB part.
## Beast Training: no ghost ranks, and an "already learned" message

- **Symptom:** The Beast Training window kept offering pet abilities the pet already had, or had at a higher rank (Great Stamina rank 1 with rank 2 known). Pressing Learn did nothing and said nothing.
- **Cause:** The hunter's spell book kept every pet teaching spell it ever bought (4195 and 4196, 24547 and 24556). A pet that learns a higher rank loses the lower one, and the client marks a rank learned only for the exact ability the pet has, so the lower teaching spells always looked new. The cast then did nothing: `Pet::addSpell` silently ignores a lower rank.
- **Fix:**
  - `Player::RemoveSupersededPetTeachSpells` drops a hunter's pet teaching spell once the book holds a higher rank of the same pet ability (found through `Pet::GetTrainerTaughtPetSpell` and the spell ranks, no spell IDs listed). It runs when the hunter learns such a spell and on login, so characters that already have both ranks are cleaned up too. A spell that has a higher rank in the spell chain is left to the chain.
  - A pet trainer does not sell a rank again when the hunter has a higher one (`Trainer::GetSpellState` says Known).
  - `Spell::CheckCast` fails a pet-teaching cast (`LEARN_SPELL` / `LEARN_PET_SPELL` on the pet) with "You have already learned that spell" when the pet knows the ability or a higher rank.
- **Apply:** Rebuild the worldserver image from this branch and restart worldserver. No DB part: the extra rows leave `character_spell` at the next login.