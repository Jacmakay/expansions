-- Bunnillin Wota Mod - Gurren (Rush Duel)
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,1))
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
-- Named slots from CreationPack and the Rush catalogue, in printed order.
-- Function-based Fusion procedures need not expose these through .material.
-- Do not turn a generic Type, Attribute or Level into a selectable name.
local printed={
 [160011639]={160009002,160009019,160010101}, -- Ultimate Trinity Stargazer
 [160017799]={160018006}, -- Omega Transcend Dragon
 [190019001]={160458001,160018003}, -- Dark Matter Linker
 [190019006]={160458001}, -- Fuden Transcendence Linker
 [190019016]={160010025}, -- Voidvelg Diabolical Requiem
 [190019021]={160010025,160317012}, -- Voidvelg Garlandolf's Requiem
 [190019026]={160317015,160205048}, -- Voidvelg Protostar Asura
 [190019041]={190019008}, -- Red-Eyes Maximum Violet Dragon, The Darkness in Purple
 [190019042]={190019008}, -- Blue-Eyes Maximum Violet Dragon, The Pride of Purple
 [190019050]={160211009}, -- Overlimit Yggdrago Venom Wing
 [190019051]={190019046}, -- Heaven's End Drasela
 [190019055]={160005000}, -- The Ultimate Endbringer
 [190019056]={160018006,160018003,160458001}, -- Dark Matter Empress - Dimensional Transcendence
 [190019057]={160005000}, -- Maximum Violet Paladin
 [190019059]={160006013}, -- U-T-W Seraphim Fonix Mode Two
 [190019065]={190019064}, -- Astro Gear Fenrir Unbound
 [190019066]={160212004}, -- Ancient Gear Ultimate Golem
 [190019069]={190019039}, -- Einreilia Zero
 [190019082]={160216046}, -- Harbinger of Tyranny and Trickery
 [190019088]={190019074}, -- Transam U-T-S Crisis
 [190019093]={190019091,190019092}, -- Proclaimed One True Ruler
 [190019106]={190019100,190019101}, -- The Shinigami of Twin Realms - Zangetsu Unleashed
 [190019115]={190019102,190019103,190019104}, -- True Bankai Blood Chained Ichigo
 [190019127]={190019121}, -- Luffy - Gear Fifth: Sun God Nika
 [190019153]={190019151,190019142}, -- Naruto Uzumaki — Kurama Chakra Avatar
 [190019154]={190019151,190019152}, -- Naruto Uzumaki — Baryon Mode
 [190019158]={190019155,190019214}, -- Yhwach — Blade of the Almighty
 [190019161]={190019156,190019164}, -- Aizen — Transcendent Evolution
 [190019163]={190019199,190019100}, -- Dawn — Rebirth of Destruction Zero
 [190019166]={190019165}, -- Winda F.C.W Fonix
 [190019167]={190019165}, -- El Shaddoll Winda
 [190019181]={190019180,190019214}, -- Terminus Servitor — Yamato Eclipse
 [190019186]={190019180,190019184}, -- Vergil: Sin Devil Trigger
 [190019192]={190019216}, -- U-T-S Santari — Harbinger of the Final Cosmos
 [190019196]={190019121}, -- Monkey D. Luffy - Gear Fifth Sage Mode
 [190019197]={190019100}, -- Ichigo Bankai Sage Mode
 [190019198]={190019141}, -- Naruto - The Ninja Sage of the Outer Dimensions
 [190019205]={190019201,190019200}, -- Jupiter the Arisen Heart
 [190019206]={190019201,190019200}, -- Maximum Purple Transcend Dragon
 [190019207]={160001000,190019201}, -- Neo Blue-Eyes Hyper Ultimate Dragon
 [190019215]={190019213,190019214}, -- Enforcer of the Harbinger System Terminus Proxy
 [190019237]={190019235}, -- Gou the Abyss Knight
 [190019238]={190019235}, -- Greater Titan Gou: Seraphim Tetra Tsu
 [190019244]={190019242}, -- Dragonridge the Father That Never Was
 [190019249]={190019246}, -- Enjin the Flaming Paladin
 [190019252]={190019246}, -- Enjin the Final Flame of Time
 [190019258]={190019253,160401001}, -- Sineater Witch
 [190019259]={190019253,160401001}, -- Knightmare Overlimit Sineater Witch
 [190019262]={190019253,160401001,190019254}, -- Sineater Heart Iblee the Key Bearer
 [190019266]={190019264,190019265}, -- Timaeus X Legendary Dragon of the Cosmos
 [190019276]={160010025,190019275}, -- Voidvelg God From Another World
 [190019282]={190019281}, -- Over Limit Acnologia Hypernova
 [190019284]={190019283}, -- Eto Cal Venos
 [190019289]={190019288}, -- Nozett The Ultimate Soul
 [190019296]={190019289}, -- Nozett The Ultimate Dragon
 [190019298]={190019289}, -- Nozett The Ultimate Sage
 [190019299]={190019289}, -- Nozett The Ultimate Paladin
 [190019314]={160302001,160204026}, -- Lugh - The Greater Titan of All Dragonkind
 [190019319]={160302001}, -- U-T-W Lugh's Weapons Mode: IF
 [190019321]={190019320,160010025}, -- Renthoske The Dual Authority God
 [190019324]={160317007}, -- Voidvelg Gehennamagia of Eternal Peace and War
 [190019329]={190019336}, -- Twilight Servitor Creation Glacies: The Crimson Blade Master
 [190019331]={190019330}, -- Yubel Shade of Abyss Eternal Nightmare
 [190019334]={190019333,190019330,160017043}, -- The Shade Monarch
 [190019335]={190019330,160017043}, -- Yubel Weapons Mode: Garzett
 [190019343]={190019478,190019336}, -- Harbinger of Twilight: Almighty Eclipse
 [190019359]={190019357,190019358,190019216}, -- U-T-S Zarc — Supreme Emperor of Corruption
 [190019366]={190019283}, -- Versailles: Soul of the Banshee
 [190019375]={190019372,190019371}, -- Endbringer 96 Series Loli — Full Release
 [190019391]={190019477,190019039}, -- Harbinger of Parabellum — No Longer a Cry Baby
 [190019398]={190019093,190019095}, -- Dominus Emperor – Ascended Finality
 [190019409]={190019410}, -- Harbinger of Tides - Heart of Eternal Terminus
 [190019419]={190019412}, -- Infinity Servitor Alditia
 [190019420]={190019412}, -- Infinity Servitor Vagrada
 [190019421]={190019416,190019412,190019415}, -- Crimson Nova Transcendent Servitor of Infinity
 [190019455]={190019217}, -- Harbinger of Fortune Cielo — Wheel of Destiny
 [190019479]={190019477,190019478}, -- Harbinger of Twilight Parabellum N.O.U.S.
 [190019497]={190019489,190019214,190019488}, -- Transcend Dragon: Destroyer of All Beings
 [190019501]={190019502}, -- I-A-G Deus Machina
 [190019505]={190019504}, -- I-A-G Delta Striker
 [190019516]={160424007}, -- Harpie Lady — Divine Tempest
 [190019517]={190019512,190019515}, -- Zeph — God Bringer Full Release
 [190019520]={160458001}, -- Arilion - Finality Dimension Linker
 [190019521]={190019201,160001000,190019200}, -- Endless Darkness Ultimas
 [190019522]={160006013,160022012,190019307}, -- Handy - SM2 Even Further Beyond!
 [190019523]={190019601,190019600}, -- Ori Ultimate Mode The Yoiten
 [190019531]={160213076}, -- Overlimit Red-Eyes Meteor Black Dragon
 [190019547]={190019540,190019542}, -- Deity of Seven Treasures - Amaterasu Divine Ascension
 [190019551]={190019549,190019550}, -- Dominus Elite Darkguard
 [190019556]={190019548,190019555}, -- Nefertari Wota Actualization — Sphinxara
 [190019558]={190019450,190019367}, -- Juragen — Harbinger of Thunderous Knowledge
 [190019570]={190019289}, -- Nozett — Ultimate Soul Singularity
 [190019572]={190019580}, -- Blade Master: Eclipse Shogun!!
 [190019576]={160001000,190019201}, -- Blue-Eyes Bright Dragoon
 [190019578]={190019201,190019577}, -- Ultimecia the Arisen Heart
 [190019585]={160019029}, -- Justiciar of the Eternal Dragon Stream
 [190019588]={190019217}, -- Harbinger of Fortune Cielo — Showdown!
 [190019590]={160458001,190019589}, -- Dimension Linker — Eclipse Drive
 [190019591]={160211009}, -- Amazoness the Greater Titan of the Heavenly Titans
 [190019592]={190019230,190019231,190019227}, -- Rainbow Equilibrium Dragon
 [190019593]={190019235,190019246}, -- Endbringer Greater Titan Chimera
 [190019594]={160018006,160024037}, -- Dark Matter Isyria — Eclipse of the Supreme Sun
 [190019595]={160425001,190019478}, -- Transam Zero Destruction Luminescent
 [190019600]={190019602}, -- Quintet Magician — Authority of Absolution
 [190019610]={160003025,190019609}, -- Dark Dragias — Abyssal Overdrive
 [190019615]={160022008,160017792}, -- OuTerverSe Sovereign of Two Eternities
 [190019627]={190019625,190019626}, -- Dominusteer Rosepamela — Seraphim Xtrella
 [190019644]={190019643,190019642}, -- Xtrella Mode WOTA — Sineater Ascension
 [190019664]={160010025,190019525}, -- Voiuzem — Void Endbringer Full Release
 [190019673]={190019670}, -- Drytron Duality Dark Matter Draconids
 [190019676]={160208025,160208031}, -- Grand Symphony the Music Princess
 [190019679]={160208031}, -- Boton the Supreme Symphony Princess
 [190019688]={190019680,190019687}, -- Saber, The Lion King
 [190019690]={190019611}, -- Vex Transcendent Ryu Force: Zerogaigias Curse
 [190019693]={190019691,190019692}, -- Cronimus The God of Unified Time
 [190019694]={160009019,160027037}, -- Jointech Lupus Rex
 [190019698]={190019696}, -- Niva, Seraphim of Arcane Earth
 [190019809]={190019808}, -- El Shaddoll Shekhinaga
 [190019811]={190019808,190019812}, -- Kruhoax Construct
 [190019813]={190019167,190019812}, -- Kruhoax Winda
 [190019818]={190019199,160301001}, -- Majesty Zero of Destruction
 [190019819]={190019199,160425001}, -- Transam Buster Zero of Destruction
 [190019825]={190019199,190019824}, -- Endbringer of Absolute Zero
 [190019830]={160317012,160024006}, -- Voidalvelg Pandora
 [190019838]={190019831,190019835}, -- Edo Ulquiorra Cifer — Azamina Resurrección
 [190019856]={190019850,190019851}, -- Terminus Agent Sinbad — Djinn Equip Baal
 [190019857]={190019850,190019852}, -- Terminus Agent Sinbad — Djinn Equip Focalor
 [190019858]={190019850,190019214}, -- Terminus Agent Sinbad: Blade of the Seven Seas
 [190019891]={190019833,190019892}, -- Edo Ulquiorra Cifer — Tercera Etapa: Yggdrasil
 [160007034]={160001022,160301005}, -- Raidacross Ash, Hero of Chaos
 [160007035]={160005002,160007014}, -- CAN:D LIVE
 [160007036]={160001029,160007001}, -- Yamiterasu the Divine Ruler
 [160007037]={160003032,160003002}, -- Newsflash the Journalistic Juggernaut
 [160007038]={160003033,160007008}, -- Meat Spice the Special Noodle Ninja
 [160007039]={160007009,160007008}, -- Miso Instant the Special Noodle Ninja
 [160007040]={160004012,160201022}, -- Hunter of Titans
 [160007041]={160308004,160308009}, -- Fenrirewritter Sol
 [160008032]={160301001,160401001}, -- Master of the Sevens Road
 [160008033]={160003025,160204026}, -- Hazy Strike Dragon Miragiastar F
 [160008034]={160201028,160002023}, -- Endless Romance Blitz
 [160008035]={160305015}, -- Hero of the Assist
 [160008036]={160004020,160007001}, -- Semeterasu the Divine Ruler
 [160008037]={160005029}, -- Meika Etraynze the Shadow Flower Venus
 [160008038]={160005032,160005007}, -- Durga the Shadow Flower Submarine
 [160008039]={160204006,160008002}, -- Metarion King Cobrastar
 [160008040]={160008007,160008006}, -- Poseigyon Advencharger
 [160008041]={160008025,160008006}, -- Showering Seaferno
 [160008042]={160006004,160006005}, -- Prime Roast Beef Horseman
 [160008043]={160006025,160007008}, -- Hormone GunMcQueen, the Magnificent Shichirin
 [160008044]={160204043,160421022}, -- Ether Fast Striker
 [160009037]={160301001,160302001}, -- Sevensgias the Magical Dragon Knight
 [160009038]={160004002,160004025}, -- Constructor Ridge Wyrm Handtoolon
 [160009039]={160005029}, -- Meika Etraynzeyes the Shadow Flower Lunatic
 [160009040]={160305015,160009007}, -- Hero of the Sweep
 [160009041]={160201007,160009009}, -- Samurai of the Wooden Sword
 [160009042]={160005010}, -- Surge Vortex Dragoon
 [160010043]={160428042,160428037}, -- Diabearical Lilith
 [160010044]={160303019}, -- Splendid Floor Master
 [160011037]={160005028,160005007}, -- Doushin Kaika the Shadow Flower Full Moon
 [160011038]={160005032,160005007}, -- Javelin Dux the Shadow Flower Piercer
 [160011039]={160009029,160010037}, -- Kuzuha the Talismanic Supreme Sage
 [160012030]={160425001,160301001}, -- Transam Road Linac
 [160012031]={160316017,160316018}, -- Melel the Beautiful Flame Spirit of the Lamp
 [160012032]={160010020,160316023}, -- Alchemicalize Salamandra
 [160012033]={160317015,160205048}, -- Voidvelg Protostar
 [160012034]={160012002}, -- Double Ray Dragons
 [160012035]={160012003}, -- The Dragiastar
 [160012036]={160012016,160012004}, -- Star Cat Straynya
 [160012037]={160012016,160012005}, -- Star Cat Destronya
 [160012038]={160012024,160012020}, -- Solcier the Skysavior Lightflash
 [160012039]={160012024,160012021}, -- Altierra the Skysavior Transience
 [160012040]={160012025,160012020}, -- Digrace the Skysavior Radiance
 [160012041]={160012025,160012021}, -- Drukmoor the Skysavior Phantom
 [160013034]={160205043}, -- Galactiara Fuse Eve
 [160013035]={160009002}, -- Eternal Galactica Oblivion
 [160013036]={160010101,160312023}, -- Tamabot Burst Dragon
 [160013037]={160010101,160013004}, -- Blue-Fang Enhanced Burst Dragon
 [160013038]={160315001,160013004}, -- Red-Boot Enhanced Boost Dragon
 [160013039]={160013008,160205048}, -- Voidvelg Theogonia
 [160013040]={160010025,160013008}, -- Voidvelg Gigantomachia
 [160013041]={160013012,160013011}, -- Celeb Rose Fabulous Magician
 [160013042]={160013012,160013011}, -- Celeb Rose Luxury Magicians
 [160013043]={160301001,160013013}, -- Sevens Chariot the Magical Knight
 [160013044]={160205022,160205024}, -- Cyber Tactical Dragon
 [160013045]={160013031}, -- Space Fusion - EXTRAplasmer
 [160014043]={160312010}, -- Jointech Fighter
 [160014044]={160014006,160014007}, -- Jointech Killer Stinger
 [160014045]={160009019,160010101}, -- Jointech Burst Dragon
 [160014046]={160014000,160430001}, -- Gaia, Conqueror of Champions
 [160015035]={160015003}, -- Darkness Doom Giant
 [160015036]={160009002,160015003}, -- Darkness Galactica Oblivion
 [160015037]={160315001,160015001}, -- Red Reboot Enhanced Boost Dragon
 [160015038]={160013011,160015009}, -- Celeb Rose Gossip Witch
 [160015039]={160013012,160015009}, -- Celeb Rose Gossip Magician
 [160015040]={160208040,160015010}, -- Demolition Meltdown Dragon Darkness Blasthamut
 [160015041]={160011022,160015012}, -- Bluegrass High Stealer
 [160015042]={160011026,160015012}, -- Bandiva the Ballistic Battle Ballad
 [160015043]={160402025,160015012}, -- Plectclive the Dynamauve Deadly Dirge
 [160015044]={160002032,160015016}, -- Dark Hydro Cannon Neutron Bluefin
 [160015045]={160015022,160015017}, -- Pitch-Dark Surging-Wave Swordsman Onimaru Kunituna
 [160015046]={160206029,160015028}, -- Meteor Swarm Dragon
 [160015047]={160213076,160015028}, -- Meteor Black Drake
 [160015048]={160213076,160206029}, -- Meteor Black Mars Dragon
 [160015049]={160012022,160012020}, -- Galflare the Skysavior Shine
 [160016000]={160003000,160213076}, -- Black Skull Dragon (Rush)
 [160016037]={160016001}, -- Praime Pierce Giant
 [160016038]={160016004}, -- Praime Cat Straynya
 [160016039]={160016008,160425001}, -- Transam Praime Full Armor Nova
 [160016040]={160425001,160010025}, -- Transamvelg Linac
 [160016041]={160016017}, -- Jointech Tridynabase
 [160016042]={160012001,160316023}, -- Super Graphagas Archer
 [160016043]={160011024,160015012}, -- Prophecy Flail of the Colors of the Wind, Butterflies and Flowers
 [160016044]={160210050,160015008}, -- Celeb Rose Influencers
 [160016045]={160210072,160005007}, -- Murin Duke the Shadow Flower Wave
 [160016046]={160012023,160012021}, -- Nelkrita the Skysavior Hadal
 [160016047]={160430001}, -- Swift Gaia the Dragon Champion
 [160017044]={160010101,160009019}, -- Bluetech Burst Rex
 [160017045]={160401001}, -- Sevens Road Ultima Witch
 [160017046]={160017014,160017013}, -- Cybersepice Queen Cinnamon
 [160017047]={160017019,160017017}, -- Cybersepice Curry Bread Pandora Drapery
 [160017048]={160018005}, -- Dark Matter Enigmata
 [160017049]={160017025,160018005}, -- Dark Matter Enigknight Sieger
 [160017050]={160001000}, -- Blue-Eyes Blazing Bright Dragon
 [160017145]={160401001}, -- Sevens Road Ultima Witch
 [160018000]={160320001,160320005}, -- Elemental HERO Shining Flare Wingman (Rush)
 [160018038]={160018006,160018003}, -- Dark Matter Emperor Dragon
 [160018039]={160010025,160018001}, -- Dark Matter Requiem
 [160018040]={160010025,160018002}, -- Dark Matter Requiem Omega
 [160018041]={160018004,160018005}, -- Dark Matter Enigmight Geodiver
 [160018042]={160015014,160015012}, -- Plandolin-a-la-Mode
 [160018043]={160012016,160012017}, -- Star Cat Ace Nyanbuster
 [160018044]={160017015,160017013}, -- Cybersepice Queen Turmeric
 [160018045]={160208043}, -- Demolition Emperor Blastkaiser
 [160018046]={160004005,160208031}, -- Tune Flutomahawk the Music Princess
 [160018047]={160015028}, -- Meteor Swarm Entry Dragon
 [160018048]={160205031,160205034}, -- Executie Lumiere Frontiere
 [160018049]={160014035,160428092}, -- Spectress of Heaven's Eternity
 [160018050]={160015021}, -- Cyber Osteus
 [160018065]={160320004,160018017}, -- Elemental HERO Pulse Neos
 [160018066]={160320004,160018018}, -- Elemental HERO Heat Neos
 [160018148]={160205031,160205034}, -- Executie Lumiere Frontiere
 [160018149]={160014035,160428092}, -- Spectress of Heaven's Eternity
 [160019035]={160425001}, -- Transam Assault Linac
 [160019036]={160425001}, -- Transam Buster Linac
 [160019038]={160012001,160210065}, -- Super Graphagas Plasma Saber
 [160019039]={160010020}, -- Volcalizing Salamandeus
 [160019040]={160016016,160019007}, -- Dicemite Gyame Double-Up Chirori
 [160019041]={160013012,160013011}, -- Celeb Rose Incognito Magician
 [160019042]={160301001,160204021}, -- Roadstar Gladimagia
 [160019043]={160317001,160018001}, -- Dark Matter Elysium
 [160019044]={160018006,160018003}, -- Dark Matter Transcend Dragon
 [160019045]={160018038,160018003}, -- Dark Matter Galaxy Dragon
 [160019046]={160204006,160019001}, -- Metarion Armarostar
 [160019047]={160320009,160320008}, -- Elemental HERO Mariner (Rush)
 [160019066]={160320004,160019021}, -- Elemental HERO Sky Neos
 [160019140]={160016016,160019007}, -- Dicemite Gyame Double-Up Chirori
 [160019141]={160013012,160013011}, -- Celeb Rose Incognito Magician
 [160020042]={160009002}, -- Galactica Lost Oblivion
 [160020043]={160009002,160010025}, -- Galactica Chaos Oblivion
 [160020044]={160010025,160317012}, -- Voidvelg Forbidden Requiem
 [160020045]={160211067,160019007}, -- Dicemite Gyame Fire Laps
 [160020046]={160017017,160017013}, -- Wheatcloth Demeter Hotpot
 [160020047]={160001018}, -- Whispurring Fairy
 [160020048]={160003000}, -- Archfiend's Manifestation (Rush)
 [160020049]={160211030}, -- Beta the Magnet Cavalry
 [160020050]={160213069}, -- Pliage the Stylish Sacred Shooting Star
 [160020065]={160320005,160320008}, -- Elemental HERO Voltic Wingman
 [160020145]={160211067,160019007}, -- Dicemite Gyame Fire Laps
 [160204001]={160204006,160204009}, -- Metarion Ashurastar
 [160204002]={160204006,160204008}, -- Metarion Vritrastar
 [160204003]={160204006,160204010}, -- Metarion Eraclestar
 [160204004]={160204006,160204007}, -- Metarion Ladonstar
 [160204015]={160301001,160204021}, -- Sevens Paladin
 [160204016]={160003014,160001018}, -- Whispark Fairy Girl
 [160204017]={160301010}, -- Straynge Cats
 [160204018]={160001017,160005035}, -- Kuribotorero
 [160204022]={160302001,160204026}, -- Hyperstrike Dragon Dragiastar F
 [160204023]={160302004,160302008}, -- Full Moon Dragon Umbralancer F
 [160204024]={160001025,160002020}, -- Sportsdragon Kickbase Master
 [160204029]={160201031,160201035}, -- Amusi Howling Performer
 [160204030]={160204031,160004017}, -- Chemical Cure Purple
 [160204033]={160201007,160305015}, -- Kengo Shogun of the Crescent Moon
 [160204034]={160307004,160201020}, -- Fearstute Followl
 [160204035]={160202014,160203022}, -- Permillind Hicrotron
 [160204036]={160005037,160309011}, -- Winged Celestial Dragon of Weal and Woe
 [160204037]={160002029,160203010}, -- Hyper Upstart King Rex
 [160204038]={160006024,160204039}, -- Worker Warrior - Sinister Chairman
 [160204040]={160204042,160204041}, -- Labyrinth Tank (Rush)
 [160205019]={160205024}, -- Cyber End Dragon (Rush)
 [160205020]={160205024}, -- Cyber Twin Dragon (Rush)
 [160205021]={160205024}, -- Cyber Rush Dragon
 [160205047]={160317012,160205048}, -- Voidvelg Apocalypse
 [160205119]={160205024}, -- Cyber End Dragon (Rush)
 [160205120]={160205024}, -- Cyber Twin Dragon (Rush)
 [160205121]={160205024}, -- Cyber Rush Dragon
 [160205147]={160317012,160205048}, -- Voidvelg Apocalypse
 [160206000]={160213076,160206029}, -- Meteor Black Dragon (Rush)
 [160208018]={160004029,160208031}, -- Divinebreath the Orchestral Music Fiend
 [160208019]={160004028,160208031}, -- Full Orchestra the Music Fiend
 [160208020]={160208025,160208031}, -- Axetion Melody the Music Princess
 [160208038]={160208040,160208043}, -- Demolition Charge Dragon Dangerous Blasthamut
 [160208039]={160208046,160208043}, -- Demolition Charge Expert Warning Heavy Shock
 [160209040]={160201001,160007001}, -- Kimeterasu the Divine Ruler
 [160209042]={160008014,160007001}, -- Hagoromo the Cloudle-Handling Celestial Seamstress
 [160210019]={160010025}, -- Voidvelg Chaosmachia
 [160210020]={160003000,160213076}, -- Black Dragon Skull Archfiend
 [160211007]={160211009}, -- Deep Space Yggdrago
 [160211008]={160211009}, -- Dual Space Yggdrago
 [160211024]={160211029,160211030,160211031}, -- Valkyrion the Magna Wings
 [160211025]={160211029,160211030,160211031}, -- Valkyrion the Unity Warrior
 [160211026]={160211029}, -- Alpha the Magnet Cavalry
 [160211058]={160425001}, -- Transam Power Linac
 [160211062]={160401001}, -- Sevens Road Charm Witch
 [160211063]={160012001,160210064}, -- Super Graphagas Vapor Lancer
 [160212016]={160204006}, -- Fullmetarion Ashurastar
 [160212017]={160204006,160204002}, -- Fullmetarion Vritrastar
 [160212018]={160204006,160212027}, -- Metarion Medustar
 [160212019]={160204006,160212026}, -- Metarion Geniustar
 [160213006]={160003000}, -- Meteor Skull Archfiend
 [160213037]={160213047,160213046}, -- Bracchio-raidus (Rush)
 [160214002]={160002000,160005000}, -- Dark Paladin (Rush)
 [160214025]={160301001,160302001}, -- Sevens Knight the Multistrike Dragon Knight
 [160214026]={160012003}, -- The Perfect Dragiastar
 [160214028]={160002000}, -- Dark Cavalry (Rush)
 [160214029]={160320005,160320008,160320007}, -- Elemental HERO Heliosphere
 [160214031]={160205024}, -- Chimeratech Crush Dragon
 [160214032]={160424007}, -- Harpie Lady 1 & 2 & 3
 [160214033]={160205037,160205032}, -- Executie Prouty Frontiere
 [160214039]={160446003}, -- Harpie Cielo Light Skirt
 [160319001]={160001000}, -- Blue-Eyes Ultimate Dragon (Rush)
 [160320001]={160320008,160320007}, -- Elemental HERO Flame Wingman (Rush)
 [160320002]={160320008,160320007}, -- Elemental HERO Burst Wingman
 [160320003]={160320005,160320006}, -- Elemental HERO Thunder Giant (Rush)
 [160321001]={160205024}, -- Chimeratech Overdragon (Rush)
 [160322001]={160208002}, -- Harpie Lady Sisters Triangle Beauty
 [160322002]={160424007}, -- Harpie Lady Feather Duster
 [160322003]={160208005}, -- Harpie Lady 2 & 3
 [160322004]={160208008}, -- Harpie Regina Splendid Armor
 [160322005]={160208009}, -- Harpie Cara Charming Dress
 [160401006]={160005002,160007014}, -- CAN:D LIVE
 [160401016]={160018005}, -- Dark Matter Enigmata
 [160401017]={160425001}, -- Transam Assault Linac
 [160402010]={160406002}, -- Mach Mega Falcon
 [160402011]={160004038,160421038}, -- Douma the Talismanic Supreme Sage
 [160402031]={160012003}, -- The Trinity Dragiastar
 [160402042]={160320009,160320006}, -- Elemental HERO Mudballman (Rush)
 [160402043]={160001017}, -- Bikuribot
 [160402046]={160010101,160013004}, -- Blue-Fang Concurrent Burst Dragon
 [160402048]={160010025,160317007}, -- Voidvelg Gehennamagia
 [160409003]={160409001,160409002}, -- Void Strike Dragon Zerogaigias
 [160409006]={160425001}, -- Transam Valuable Linac
 [160419001]={160419007,160419009}, -- Flame Swordsman (Rush)
 [160421011]={160007017,160007001}, -- Kimeterasu the Rising Luna
 [160421014]={160004024,160421037}, -- Infinite Constructor Wyrm Buildream
 [160421111]={160007017,160007001}, -- Kimeterasu the Rising Luna
 [160421114]={160004024,160421037}, -- Infinite Constructor Wyrm Buildream
 [160423001]={160003007,160421035}, -- Alligator's Sword Dragon (Rush)
 [160428004]={160006017,160204026}, -- Sturdy Strike Dragon Metagiastar F
 [160428005]={160301001,160428006}, -- Magician of Dark Sevens
 [160428024]={160001028,160428042}, -- Omega Guitarna the Shining Megastar
 [160428025]={160001028,160428042}, -- Princess Omega the Shining Megastar
 [160428027]={160005002,160428037}, -- CAN:D ALL
 [160433001]={160014000,160430001}, -- Gaia the Dragon Champion (Rush)
 [160436003]={160312023}, -- Nikotamabot
 [160441003]={160009002}, -- Eternal Galactica Oblivion
 [160445003]={160014000,160430001}, -- Gaia the Dragon Champion (Rush)
 [160446001]={160446002,160003007}, -- Thousand Dragon (Rush)
 [160449004]={160424008,160437008}, -- Kaiser Dragon (Rush)
 [160452010]={160206029,160015028}, -- Meteor Swarm Dragon
 [160452019]={160015028}, -- Meteor Swarm Entry Dragon
}
-- Equivalent printings of the same name. Use the code registered by the
-- summon procedure when possible, showing one selectable printing.
local canonical={
 [6368038]=160014000,
 [8471389]=160204042,
 [11384280]=160204041,
 [11549357]=160211031,
 [17955766]=160018017,
 [20315854]=160437008,
 [20721928]=160320005,
 [21844576]=160320008,
 [27927359]=160208005,
 [28279543]=160430001,
 [30655537]=160406002,
 [32393580]=160015021,
 [34460851]=160419007,
 [35809262]=160320001,
 [38289717]=160213046,
 [39256679]=160211030,
 [44287299]=160419009,
 [46986414]=160002000,
 [54959865]=160019021,
 [58932615]=160320007,
 [64271667]=160206029,
 [64428736]=160421035,
 [70095154]=160205024,
 [70781052]=160003000,
 [71625222]=160446002,
 [74677422]=160213076,
 [76812113]=160424007,
 [78193831]=160005000,
 [79979666]=160320009,
 [83104731]=160212004,
 [84327329]=160320006,
 [87796900]=160424008,
 [88819587]=160003007,
 [89621922]=160018018,
 [89631139]=160001000,
 [89943723]=160320004,
 [94119974]=160213047,
 [99785935]=160211029,
 [160012066]=160302001,
 [160013000]=160401001,
 [160014135]=160014035,
 [160015121]=160015021,
 [160016116]=160016016,
 [160020000]=160003000,
 [160202004]=160001017,
 [160204019]=160001017,
 [160205001]=160001000,
 [160205002]=160009002,
 [160205003]=160301001,
 [160205131]=160205031,
 [160205132]=160205032,
 [160205143]=160205043,
 [160208044]=160004024,
 [160209025]=160302001,
 [160209043]=160001029,
 [160209060]=160001028,
 [160210001]=160002000,
 [160213169]=160213069,
 [160214018]=160002023,
 [160401003]=160004024,
 [160401004]=160005002,
 [160401005]=160007017,
 [160401007]=160401001,
 [160401009]=160011024,
 [160401010]=160012016,
 [160401012]=160013012,
 [160401013]=160013011,
 [160403001]=160014000,
 [160404001]=160213076,
 [160410001]=160301001,
 [160410002]=160302001,
 [160410003]=160401001,
 [160410004]=160003025,
 [160416001]=160301001,
 [160416002]=160401001,
 [160416005]=160001017,
 [160416006]=160001017,
 [160416007]=160001017,
 [160418001]=160001000,
 [160421001]=160301001,
 [160421002]=160302001,
 [160421003]=160001028,
 [160421004]=160001029,
 [160421007]=160004024,
 [160421015]=160002000,
 [160421016]=160213076,
 [160424001]=160401001,
 [160424002]=160003025,
 [160428009]=160301001,
 [160428010]=160401001,
 [160431001]=160425001,
 [160431002]=160009002,
 [160431003]=160009019,
 [160431004]=160010101,
 [160431005]=160010020,
 [160431006]=160010025,
 [160432004]=160213076,
 [160435001]=160205031,
 [160439007]=160312023,
 [160440001]=160005000,
 [160440003]=160003000,
 [160440005]=160428092,
 [160443001]=160301001,
 [160443002]=160302001,
 [160443003]=160001028,
 [160443004]=160009002,
 [160443005]=160009019,
 [160443006]=160010101,
 [160445001]=160014000,
 [160445002]=160430001,
 [160445004]=160320008,
 [160445005]=160320007,
 [160445006]=160320005,
 [160446011]=160301001,
 [160446012]=160302001,
 [160446013]=160005002,
 [160446014]=160007017,
 [160446016]=160425001,
 [160446018]=160315001,
 [160448002]=160005002,
 [160452001]=160301010,
 [160452002]=160012001,
 [160452006]=160208031,
 [160452007]=160001017,
 [160452011]=160425001,
 [160452014]=160317001,
 [160452016]=160001018,
 [160452018]=160016004,
 [160452021]=160302004,
 [160453001]=160401001,
 [160453002]=160001029,
 [160453004]=160425001,
 [160453005]=160010025,
 [160453006]=160316023,
 [190019991]=190019091,
 [190019998]=190019288,
 [190019999]=190019199,

}
local function registered(c)
 local meta=c.material or (_G["c"..c:GetOriginalCode()] or {}).material
 local result={}
 if type(meta)=="table" then
  for k,v in pairs(meta) do
   local n=type(v)=="number" and v or (v==true and k or nil)
   if type(n)=="number" and n>0 and n<=0xffffffff and n%1==0 then
    result[canonical[n] or n]=n
   end
  end
 end
 return result
end
function s.codes(c)
 local list=printed[c:GetOriginalCode()]
 if list then return list end
 -- Other packs and future cards use their own named material metadata.
 local out={}
 for n in pairs(registered(c)) do out[#out+1]=n end
 table.sort(out)
 return out
end
function s.copycode(fc,choice)
 local reg=registered(fc)
 -- Two same-name Hogyoku database entries have different types.
 if fc:GetOriginalCode()==190019161 and choice==190019164 and reg[190019160] and not reg[190019164] then
  return 190019160
 end
 return reg[choice] or choice
end
function s.named(c) return c:IsType(TYPE_FUSION) and #s.codes(c)>0 end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,e:GetHandler()) and Duel.IsExistingMatchingCard(s.named,tp,LOCATION_EXTRA,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,Card.IsAbleToGraveAsCost,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,2,e:GetHandler())
 e:SetLabel(Duel.SendtoGrave(g,REASON_COST))
end
-- Use only the controller's hand and Monster Zones, including set monsters.
-- The revealed Fusion still validates the complete combination.
function s.material_candidate(tc,e,fc)
 return tc:IsMonster() and tc:IsAbleToGrave() and not tc:IsImmuneToEffect(e)
  and tc:IsCanBeFusionMaterial(fc,SUMMON_TYPE_FUSION)
end
function s.op(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
 local g=Duel.SelectMatchingCard(tp,s.named,tp,LOCATION_EXTRA,0,1,1,nil)
 local fc=g:GetFirst()
 if not fc then return end
 Duel.ConfirmCards(1-tp,g)
 local codes=s.codes(fc)
 if #codes==0 then return end
 local code=s.pick(tp,codes,fc:GetOriginalCode())
 if not code then return end
 Duel.Hint(HINT_CODE,1-tp,code)
 local a=Effect.CreateEffect(c)
 a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_CHANGE_CODE) a:SetValue(s.copycode(fc,code))
 a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) c:RegisterEffect(a)
 if e:GetLabel()~=2 then return end
 Duel.BreakEffect()
 local mg=Duel.GetMatchingGroup(s.material_candidate,tp,LOCATION_HAND|LOCATION_MZONE,0,nil,e,fc)
 if not fc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false,POS_FACEUP) or not fc:CheckFusionMaterial(mg,nil,tp) then return end
 if not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return end
 local sg=Duel.SelectFusionMaterial(tp,fc,mg,nil,tp)
 if not sg or #sg==0 then return end
 fc:SetMaterial(sg)
 if Duel.SendtoGrave(sg,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)~=#sg then return end
 if Duel.SpecialSummon(fc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)>0 then
  fc:CompleteProcedure()
  local b=Effect.CreateEffect(c)
  b:SetType(EFFECT_TYPE_FIELD) b:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
  b:SetProperty(EFFECT_FLAG_PLAYER_TARGET) b:SetTargetRange(1,0)
  b:SetReset(RESET_PHASE|PHASE_END) Duel.RegisterEffect(b,tp)
 end
end


-- All option labels are explicit client strings. Slot 0 belongs to the
-- material's effect and must never be used as its display name.
local labels={
 [160011639]={aux.Stringid(160011639,13),aux.Stringid(160011639,14),aux.Stringid(160011639,15)},
 [190019001]={aux.Stringid(190019001,13),aux.Stringid(190019001,14)},
 [190019021]={aux.Stringid(190019021,13),aux.Stringid(190019021,14)},
 [190019026]={aux.Stringid(190019026,13),aux.Stringid(190019026,14)},
 [190019056]={aux.Stringid(190019056,13),aux.Stringid(190019056,14),aux.Stringid(190019056,15)},
 [190019093]={aux.Stringid(190019093,13),aux.Stringid(190019093,14)},
 [190019106]={aux.Stringid(190019106,13),aux.Stringid(190019106,14)},
 [190019115]={aux.Stringid(190019115,13),aux.Stringid(190019115,14),aux.Stringid(190019115,15)},
 [190019153]={aux.Stringid(190019153,13),aux.Stringid(190019153,14)},
 [190019154]={aux.Stringid(190019154,13),aux.Stringid(190019154,14)},
 [190019158]={aux.Stringid(190019158,13),aux.Stringid(190019158,14)},
 [190019161]={aux.Stringid(190019161,13),aux.Stringid(190019161,14)},
 [190019163]={aux.Stringid(190019163,13),aux.Stringid(190019163,14)},
 [190019181]={aux.Stringid(190019181,13),aux.Stringid(190019181,14)},
 [190019186]={aux.Stringid(190019186,13),aux.Stringid(190019186,14)},
 [190019205]={aux.Stringid(190019205,13),aux.Stringid(190019205,14)},
 [190019206]={aux.Stringid(190019206,13),aux.Stringid(190019206,14)},
 [190019207]={aux.Stringid(190019207,13),aux.Stringid(190019207,14)},
 [190019215]={aux.Stringid(190019215,13),aux.Stringid(190019215,14)},
 [190019258]={aux.Stringid(190019258,13),aux.Stringid(190019258,14)},
 [190019259]={aux.Stringid(190019259,13),aux.Stringid(190019259,14)},
 [190019262]={aux.Stringid(190019262,13),aux.Stringid(190019262,14),aux.Stringid(190019262,15)},
 [190019266]={aux.Stringid(190019266,13),aux.Stringid(190019266,14)},
 [190019276]={aux.Stringid(190019276,13),aux.Stringid(190019276,14)},
 [190019314]={aux.Stringid(190019314,13),aux.Stringid(190019314,14)},
 [190019321]={aux.Stringid(190019321,13),aux.Stringid(190019321,14)},
 [190019334]={aux.Stringid(190019334,13),aux.Stringid(190019334,14),aux.Stringid(190019334,15)},
 [190019335]={aux.Stringid(190019335,13),aux.Stringid(190019335,14)},
 [190019343]={aux.Stringid(190019343,13),aux.Stringid(190019343,14)},
 [190019359]={aux.Stringid(190019359,13),aux.Stringid(190019359,14),aux.Stringid(190019359,15)},
 [190019375]={aux.Stringid(190019375,13),aux.Stringid(190019375,14)},
 [190019391]={aux.Stringid(190019391,13),aux.Stringid(190019391,14)},
 [190019398]={aux.Stringid(190019398,13),aux.Stringid(190019398,14)},
 [190019421]={aux.Stringid(190019421,13),aux.Stringid(190019421,14),aux.Stringid(190019421,15)},
 [190019479]={aux.Stringid(190019479,13),aux.Stringid(190019479,14)},
 [190019497]={aux.Stringid(190019497,13),aux.Stringid(190019497,14),aux.Stringid(190019497,15)},
 [190019517]={aux.Stringid(190019517,13),aux.Stringid(190019517,14)},
 [190019521]={aux.Stringid(190019521,13),aux.Stringid(190019521,14),aux.Stringid(190019521,15)},
 [190019522]={aux.Stringid(190019522,13),aux.Stringid(190019522,14),aux.Stringid(190019522,15)},
 [190019523]={aux.Stringid(190019523,13),aux.Stringid(190019523,14)},
 [190019547]={aux.Stringid(190019547,13),aux.Stringid(190019547,14)},
 [190019551]={aux.Stringid(190019551,13),aux.Stringid(190019551,14)},
 [190019556]={aux.Stringid(190019556,13),aux.Stringid(190019556,14)},
 [190019558]={aux.Stringid(190019558,13),aux.Stringid(190019558,14)},
 [190019576]={aux.Stringid(190019576,13),aux.Stringid(190019576,14)},
 [190019578]={aux.Stringid(190019578,13),aux.Stringid(190019578,14)},
 [190019590]={aux.Stringid(190019590,13),aux.Stringid(190019590,14)},
 [190019592]={aux.Stringid(190019592,13),aux.Stringid(190019592,14),aux.Stringid(190019592,15)},
 [190019593]={aux.Stringid(190019593,13),aux.Stringid(190019593,14)},
 [190019594]={aux.Stringid(190019594,13),aux.Stringid(190019594,14)},
 [190019595]={aux.Stringid(190019595,13),aux.Stringid(190019595,14)},
 [190019610]={aux.Stringid(190019610,13),aux.Stringid(190019610,14)},
 [190019615]={aux.Stringid(190019615,13),aux.Stringid(190019615,14)},
 [190019627]={aux.Stringid(190019627,13),aux.Stringid(190019627,14)},
 [190019644]={aux.Stringid(190019644,13),aux.Stringid(190019644,14)},
 [190019664]={aux.Stringid(190019664,13),aux.Stringid(190019664,14)},
 [190019676]={aux.Stringid(190019676,13),aux.Stringid(190019676,14)},
 [190019688]={aux.Stringid(190019688,13),aux.Stringid(190019688,14)},
 [190019693]={aux.Stringid(190019693,13),aux.Stringid(190019693,14)},
 [190019694]={aux.Stringid(190019694,13),aux.Stringid(190019694,14)},
 [190019811]={aux.Stringid(190019811,13),aux.Stringid(190019811,14)},
 [190019813]={aux.Stringid(190019813,13),aux.Stringid(190019813,14)},
 [190019818]={aux.Stringid(190019818,13),aux.Stringid(190019818,14)},
 [190019819]={aux.Stringid(190019819,13),aux.Stringid(190019819,14)},
 [190019825]={aux.Stringid(190019825,13),aux.Stringid(190019825,14)},
 [190019830]={aux.Stringid(190019830,13),aux.Stringid(190019830,14)},
 [190019838]={aux.Stringid(190019838,13),aux.Stringid(190019838,14)},
 [190019856]={aux.Stringid(190019856,13),aux.Stringid(190019856,14)},
 [190019857]={aux.Stringid(190019857,13),aux.Stringid(190019857,14)},
 [190019858]={aux.Stringid(190019858,13),aux.Stringid(190019858,14)},
 [190019891]={aux.Stringid(190019891,13),aux.Stringid(190019891,14)},
 [160007034]={aux.Stringid(190019000,10),aux.Stringid(190019000,11)},
 [160007035]={aux.Stringid(190019000,12),aux.Stringid(190019001,10)},
 [160007036]={aux.Stringid(190019001,11),aux.Stringid(190019001,12)},
 [160007037]={aux.Stringid(190019002,10),aux.Stringid(190019002,11)},
 [160007038]={aux.Stringid(190019002,12),aux.Stringid(190019003,10)},
 [160007039]={aux.Stringid(190019003,11),aux.Stringid(190019003,10)},
 [160007040]={aux.Stringid(190019003,12),aux.Stringid(190019004,10)},
 [160007041]={aux.Stringid(190019004,11),aux.Stringid(190019004,12)},
 [160008032]={aux.Stringid(190019005,10),aux.Stringid(190019005,11)},
 [160008033]={aux.Stringid(190019005,12),aux.Stringid(190019006,10)},
 [160008034]={aux.Stringid(190019006,11),aux.Stringid(190019006,12)},
 [160008036]={aux.Stringid(190019007,10),aux.Stringid(190019007,11)},
 [160008038]={aux.Stringid(190019007,12),aux.Stringid(190019008,10)},
 [160008039]={aux.Stringid(190019008,11),aux.Stringid(190019008,12)},
 [160008040]={aux.Stringid(190019009,10),aux.Stringid(190019009,11)},
 [160008041]={aux.Stringid(190019009,12),aux.Stringid(190019009,11)},
 [160008042]={aux.Stringid(190019010,10),aux.Stringid(190019010,11)},
 [160008043]={aux.Stringid(190019010,12),aux.Stringid(190019003,10)},
 [160008044]={aux.Stringid(190019011,10),aux.Stringid(190019011,11)},
 [160009037]={aux.Stringid(190019005,10),aux.Stringid(190019011,12)},
 [160009038]={aux.Stringid(190019012,10),aux.Stringid(190019012,11)},
 [160009040]={aux.Stringid(190019012,12),aux.Stringid(190019013,10)},
 [160009041]={aux.Stringid(190019013,11),aux.Stringid(190019013,12)},
 [160010043]={aux.Stringid(190019014,10),aux.Stringid(190019014,11)},
 [160011037]={aux.Stringid(190019014,12),aux.Stringid(190019008,10)},
 [160011038]={aux.Stringid(190019007,12),aux.Stringid(190019008,10)},
 [160011039]={aux.Stringid(190019015,10),aux.Stringid(190019015,11)},
 [160012030]={aux.Stringid(190019015,12),aux.Stringid(190019005,10)},
 [160012031]={aux.Stringid(190019016,10),aux.Stringid(190019016,11)},
 [160012032]={aux.Stringid(190019016,12),aux.Stringid(190019017,10)},
 [160012033]={aux.Stringid(190019017,11),aux.Stringid(190019017,12)},
 [160012036]={aux.Stringid(190019018,10),aux.Stringid(190019018,11)},
 [160012037]={aux.Stringid(190019018,10),aux.Stringid(190019018,12)},
 [160012038]={aux.Stringid(190019019,10),aux.Stringid(190019019,11)},
 [160012039]={aux.Stringid(190019019,10),aux.Stringid(190019019,12)},
 [160012040]={aux.Stringid(190019020,10),aux.Stringid(190019019,11)},
 [160012041]={aux.Stringid(190019020,10),aux.Stringid(190019019,12)},
 [160013036]={aux.Stringid(190019020,11),aux.Stringid(190019020,12)},
 [160013037]={aux.Stringid(190019020,11),aux.Stringid(190019021,10)},
 [160013038]={aux.Stringid(190019021,11),aux.Stringid(190019021,10)},
 [160013039]={aux.Stringid(190019021,12),aux.Stringid(190019017,12)},
 [160013040]={aux.Stringid(190019022,10),aux.Stringid(190019021,12)},
 [160013041]={aux.Stringid(190019022,11),aux.Stringid(190019022,12)},
 [160013042]={aux.Stringid(190019022,11),aux.Stringid(190019022,12)},
 [160013043]={aux.Stringid(190019005,10),aux.Stringid(190019023,10)},
 [160013044]={aux.Stringid(190019023,11),aux.Stringid(190019023,12)},
 [160014044]={aux.Stringid(190019024,10),aux.Stringid(190019024,11)},
 [160014045]={aux.Stringid(190019024,12),aux.Stringid(190019020,11)},
 [160014046]={aux.Stringid(190019025,10),aux.Stringid(190019025,11)},
 [160015036]={aux.Stringid(190019025,12),aux.Stringid(190019026,10)},
 [160015037]={aux.Stringid(190019026,11),aux.Stringid(190019026,12)},
 [160015038]={aux.Stringid(190019022,12),aux.Stringid(190019027,10)},
 [160015039]={aux.Stringid(190019022,11),aux.Stringid(190019027,10)},
 [160015040]={aux.Stringid(190019027,11),aux.Stringid(190019027,12)},
 [160015041]={aux.Stringid(190019028,10),aux.Stringid(190019028,11)},
 [160015042]={aux.Stringid(190019028,12),aux.Stringid(190019028,11)},
 [160015043]={aux.Stringid(190019029,10),aux.Stringid(190019028,11)},
 [160015044]={aux.Stringid(190019029,11),aux.Stringid(190019029,12)},
 [160015045]={aux.Stringid(190019030,10),aux.Stringid(190019030,11)},
 [160015046]={aux.Stringid(190019030,12),aux.Stringid(190019031,10)},
 [160015047]={aux.Stringid(190019031,11),aux.Stringid(190019031,10)},
 [160015048]={aux.Stringid(190019031,11),aux.Stringid(190019030,12)},
 [160015049]={aux.Stringid(190019031,12),aux.Stringid(190019019,11)},
 [160016000]={aux.Stringid(190019032,10),aux.Stringid(190019031,11)},
 [160016039]={aux.Stringid(190019032,11),aux.Stringid(190019015,12)},
 [160016040]={aux.Stringid(190019015,12),aux.Stringid(190019022,10)},
 [160016042]={aux.Stringid(190019032,12),aux.Stringid(190019017,10)},
 [160016043]={aux.Stringid(190019033,10),aux.Stringid(190019028,11)},
 [160016044]={aux.Stringid(190019033,11),aux.Stringid(190019033,12)},
 [160016045]={aux.Stringid(190019034,10),aux.Stringid(190019008,10)},
 [160016046]={aux.Stringid(190019034,11),aux.Stringid(190019019,12)},
 [160017044]={aux.Stringid(190019020,11),aux.Stringid(190019024,12)},
 [160017046]={aux.Stringid(190019034,12),aux.Stringid(190019035,10)},
 [160017047]={aux.Stringid(190019035,11),aux.Stringid(190019035,12)},
 [160017049]={aux.Stringid(190019036,10),aux.Stringid(190019036,11)},
 [160018000]={aux.Stringid(190019036,12),aux.Stringid(190019037,10)},
 [160018038]={aux.Stringid(190019037,11),aux.Stringid(190019037,12)},
 [160018039]={aux.Stringid(190019022,10),aux.Stringid(190019038,10)},
 [160018040]={aux.Stringid(190019022,10),aux.Stringid(190019038,11)},
 [160018041]={aux.Stringid(190019038,12),aux.Stringid(190019036,11)},
 [160018042]={aux.Stringid(190019039,10),aux.Stringid(190019028,11)},
 [160018043]={aux.Stringid(190019018,10),aux.Stringid(190019039,11)},
 [160018044]={aux.Stringid(190019039,12),aux.Stringid(190019035,10)},
 [160018046]={aux.Stringid(190019040,10),aux.Stringid(190019040,11)},
 [160018048]={aux.Stringid(190019040,12),aux.Stringid(190019041,10)},
 [160018049]={aux.Stringid(190019041,11),aux.Stringid(190019041,12)},
 [160018065]={aux.Stringid(190019042,10),aux.Stringid(190019042,11)},
 [160018066]={aux.Stringid(190019042,10),aux.Stringid(190019042,12)},
 [160018148]={aux.Stringid(190019040,12),aux.Stringid(190019041,10)},
 [160018149]={aux.Stringid(190019041,11),aux.Stringid(190019041,12)},
 [160019038]={aux.Stringid(190019032,12),aux.Stringid(190019043,10)},
 [160019040]={aux.Stringid(190019043,11),aux.Stringid(190019043,12)},
 [160019041]={aux.Stringid(190019022,11),aux.Stringid(190019022,12)},
 [160019042]={aux.Stringid(190019005,10),aux.Stringid(190019044,10)},
 [160019043]={aux.Stringid(190019044,11),aux.Stringid(190019038,10)},
 [160019044]={aux.Stringid(190019037,11),aux.Stringid(190019037,12)},
 [160019045]={aux.Stringid(190019044,12),aux.Stringid(190019037,12)},
 [160019046]={aux.Stringid(190019008,11),aux.Stringid(190019045,10)},
 [160019047]={aux.Stringid(190019045,11),aux.Stringid(190019045,12)},
 [160019066]={aux.Stringid(190019042,10),aux.Stringid(190019046,10)},
 [160019140]={aux.Stringid(190019043,11),aux.Stringid(190019043,12)},
 [160019141]={aux.Stringid(190019022,11),aux.Stringid(190019022,12)},
 [160020043]={aux.Stringid(190019025,12),aux.Stringid(190019022,10)},
 [160020044]={aux.Stringid(190019022,10),aux.Stringid(190019046,11)},
 [160020045]={aux.Stringid(190019046,12),aux.Stringid(190019043,12)},
 [160020046]={aux.Stringid(190019035,12),aux.Stringid(190019035,10)},
 [160020065]={aux.Stringid(190019037,10),aux.Stringid(190019045,12)},
 [160020145]={aux.Stringid(190019046,12),aux.Stringid(190019043,12)},
 [160204001]={aux.Stringid(190019008,11),aux.Stringid(190019047,10)},
 [160204002]={aux.Stringid(190019008,11),aux.Stringid(190019047,11)},
 [160204003]={aux.Stringid(190019008,11),aux.Stringid(190019047,12)},
 [160204004]={aux.Stringid(190019008,11),aux.Stringid(190019048,10)},
 [160204015]={aux.Stringid(190019005,10),aux.Stringid(190019044,10)},
 [160204016]={aux.Stringid(190019048,11),aux.Stringid(190019048,12)},
 [160204018]={aux.Stringid(190019049,10),aux.Stringid(190019049,11)},
 [160204022]={aux.Stringid(190019011,12),aux.Stringid(190019006,10)},
 [160204023]={aux.Stringid(190019049,12),aux.Stringid(190019050,10)},
 [160204024]={aux.Stringid(190019050,11),aux.Stringid(190019050,12)},
 [160204029]={aux.Stringid(190019051,10),aux.Stringid(190019051,11)},
 [160204030]={aux.Stringid(190019051,12),aux.Stringid(190019052,10)},
 [160204033]={aux.Stringid(190019013,11),aux.Stringid(190019012,12)},
 [160204034]={aux.Stringid(190019052,11),aux.Stringid(190019052,12)},
 [160204035]={aux.Stringid(190019053,10),aux.Stringid(190019053,11)},
 [160204036]={aux.Stringid(190019053,12),aux.Stringid(190019054,10)},
 [160204037]={aux.Stringid(190019054,11),aux.Stringid(190019054,12)},
 [160204038]={aux.Stringid(190019055,10),aux.Stringid(190019055,11)},
 [160204040]={aux.Stringid(190019055,12),aux.Stringid(190019056,10)},
 [160205047]={aux.Stringid(190019056,11),aux.Stringid(190019017,12)},
 [160205147]={aux.Stringid(190019056,11),aux.Stringid(190019017,12)},
 [160206000]={aux.Stringid(190019031,11),aux.Stringid(190019030,12)},
 [160208018]={aux.Stringid(190019056,12),aux.Stringid(190019040,11)},
 [160208019]={aux.Stringid(190019057,10),aux.Stringid(190019040,11)},
 [160208020]={aux.Stringid(190019057,11),aux.Stringid(190019040,11)},
 [160208038]={aux.Stringid(190019027,11),aux.Stringid(190019057,12)},
 [160208039]={aux.Stringid(190019058,10),aux.Stringid(190019057,12)},
 [160209040]={aux.Stringid(190019058,11),aux.Stringid(190019001,12)},
 [160209042]={aux.Stringid(190019058,12),aux.Stringid(190019001,12)},
 [160210020]={aux.Stringid(190019032,10),aux.Stringid(190019031,11)},
 [160211024]={aux.Stringid(190019059,10),aux.Stringid(190019059,11),aux.Stringid(190019059,12)},
 [160211025]={aux.Stringid(190019059,10),aux.Stringid(190019059,11),aux.Stringid(190019059,12)},
 [160211063]={aux.Stringid(190019032,12),aux.Stringid(190019060,10)},
 [160212017]={aux.Stringid(190019008,11),aux.Stringid(190019060,11)},
 [160212018]={aux.Stringid(190019008,11),aux.Stringid(190019060,12)},
 [160212019]={aux.Stringid(190019008,11),aux.Stringid(190019061,10)},
 [160213037]={aux.Stringid(190019061,11),aux.Stringid(190019061,12)},
 [160214002]={aux.Stringid(190019062,10),aux.Stringid(190019062,11)},
 [160214025]={aux.Stringid(190019005,10),aux.Stringid(190019011,12)},
 [160214029]={aux.Stringid(190019037,10),aux.Stringid(190019045,12),aux.Stringid(190019062,12)},
 [160214033]={aux.Stringid(190019063,10),aux.Stringid(190019063,11)},
 [160320001]={aux.Stringid(190019045,12),aux.Stringid(190019062,12)},
 [160320002]={aux.Stringid(190019045,12),aux.Stringid(190019062,12)},
 [160320003]={aux.Stringid(190019037,10),aux.Stringid(190019063,12)},
 [160401006]={aux.Stringid(190019000,12),aux.Stringid(190019001,10)},
 [160402011]={aux.Stringid(190019064,10),aux.Stringid(190019064,11)},
 [160402042]={aux.Stringid(190019045,11),aux.Stringid(190019063,12)},
 [160402046]={aux.Stringid(190019020,11),aux.Stringid(190019021,10)},
 [160402048]={aux.Stringid(190019022,10),aux.Stringid(190019064,12)},
 [160409003]={aux.Stringid(190019065,10),aux.Stringid(190019065,11)},
 [160419001]={aux.Stringid(190019065,12),aux.Stringid(190019066,10)},
 [160421011]={aux.Stringid(190019066,11),aux.Stringid(190019001,12)},
 [160421014]={aux.Stringid(190019066,12),aux.Stringid(190019067,10)},
 [160421111]={aux.Stringid(190019066,11),aux.Stringid(190019001,12)},
 [160421114]={aux.Stringid(190019066,12),aux.Stringid(190019067,10)},
 [160423001]={aux.Stringid(190019067,11),aux.Stringid(190019067,12)},
 [160428004]={aux.Stringid(190019068,10),aux.Stringid(190019006,10)},
 [160428005]={aux.Stringid(190019005,10),aux.Stringid(190019068,11)},
 [160428024]={aux.Stringid(190019068,12),aux.Stringid(190019014,10)},
 [160428025]={aux.Stringid(190019068,12),aux.Stringid(190019014,10)},
 [160428027]={aux.Stringid(190019000,12),aux.Stringid(190019014,11)},
 [160433001]={aux.Stringid(190019025,10),aux.Stringid(190019025,11)},
 [160445003]={aux.Stringid(190019025,10),aux.Stringid(190019025,11)},
 [160446001]={aux.Stringid(190019069,10),aux.Stringid(190019067,11)},
 [160449004]={aux.Stringid(190019069,11),aux.Stringid(190019069,12)},
 [160452010]={aux.Stringid(190019030,12),aux.Stringid(190019031,10)},
}
function s.pick(tp,codes,fid)
 if #codes==0 then return nil end
 if #codes==1 then return codes[1] end
 local opts=labels[fid]
 if opts and #opts==#codes then
  local index=Duel.SelectOption(tp,table.unpack(opts))
  if index and index>=0 and index<#codes then return codes[index+1] end
  return nil
 end
 -- Future Fusions without stored labels: use only the actual listed codes.
 local filter={}
 for i,v in ipairs(codes) do
  filter[#filter+1]=v
  filter[#filter+1]=OPCODE_ISCODE
  if i>1 then filter[#filter+1]=OPCODE_OR end
 end
 local choice=Duel.AnnounceCard(tp,table.unpack(filter))
 for _,v in ipairs(codes) do if choice==v then return v end end
end
