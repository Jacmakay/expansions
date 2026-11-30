-- Optional: apply to the CDB after adding these cards.
BEGIN TRANSACTION;
UPDATE texts SET str1='Recover Harbinger of Tides Truth Heart Aoi' WHERE id=190019404 AND name='Harbinger Blue Crystal Heart';
UPDATE texts SET str1='Special Summon an EARTH Machine or a Spellcaster', str2='Add Harbinger of Time Veda to your hand?' WHERE id=190019442 AND name='Time x Time';
UPDATE texts SET str1='Fusion Summon using two monsters from your opponent’s Graveyard' WHERE id=190019443 AND name='Dimension Force Soul Fusion';
UPDATE texts SET str1='Draw 2 cards and reveal them', str2='Shuffle up to 2 cards into the Deck?' WHERE id=190019455 AND name='Harbinger of Fortune Cielo — Wheel of Destiny';
UPDATE texts SET str1='Special Summon a Level 9 or higher monster' WHERE id=190019459 AND name='Encounter: The Final Light of O.T.E.S.';
UPDATE texts SET str1='Select a sealing effect', str2='Prevent Special Summons from the Graveyard', str3='Prevent adding cards from the Graveyard to the hand', str4='Prevent Special Summons of Level 8 or lower monsters from the Extra Deck' WHERE id=190019480 AND name='Harbinger of Sealing Tori';
UPDATE texts SET str1='Reveal a Fusion Monster and change a monster’s name' WHERE id=190019481 AND name='Harbinger of Stars Pliage';
UPDATE texts SET str1='Special Summon a LIGHT or DARK monster', str2='Add a monster of the opposite Attribute to your hand?' WHERE id=190019482 AND name='Gift of Sombre';
UPDATE texts SET str1='Special Summon a Level 1 monster', str2='Make this card Level 9?' WHERE id=190019483 AND name='Santari: its far from over Destruction';
UPDATE texts SET str1='Return the Special Summoned monster to the Deck', str2='Special Summon a Level 9 or higher monster?' WHERE id=190019484 AND name='Hmph! Silence Phara!';
UPDATE texts SET str1='Reverse the previous turn’s Fusion and Ritual Summons', str2='Draw 1 card?' WHERE id=190019485 AND name='Encounter: Ryu Force, Huh? I Like That Word.';
UPDATE texts SET str1='Special Summon and protect a Level 9 or higher monster' WHERE id=190019486 AND name='Fuden Finality Breaking';
UPDATE texts SET str1='Special Summon a named Fusion Material' WHERE id=190019487 AND name='Terminus Blade Phantom Blade';
UPDATE texts SET str1='Special Summon Terminus Blade or Terminus Dragon' WHERE id=190019488 AND name='Terminus Azalea';
UPDATE texts SET str1='Destroy a face-down card', str2='Fusion Summon a Galaxy Fusion Monster?' WHERE id=190019489 AND name='Terminus Dragon';
UPDATE texts SET str1='Special Summon a DIVINE Dragon monster' WHERE id=190019494 AND name='Boundary Release Celestigard Unsealing';
COMMIT;
