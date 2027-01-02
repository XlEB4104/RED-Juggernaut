RED Juggernaut
Version 2.7.3 • Standard Procedures 1.0.10
Latest release: https://github.com/XlEB4104/RED-Juggernaut/releases/latest/download/RED-Juggernaut.zip

Original mod: Juggernaut - Modded Gamemode by RED (REDprocedure on Nexus Mods).
Original mod and author’s terms: https://www.nexusmods.com/standardprocedures/mods/22
- ArVi (UndefinedSignal) — Host HP 2.x development, Juggernaut health system, visual damage feedback, HP indicator, MVP system and shared round statistics (through version 2.4).
XlEB4104 maintains the unofficial Host HP edition.
Thanks to RED for the original mode, its mechanics and the source code.

No Melee: the mod no longer gives hunters melee weapons, including the drill
and saw. This does not affect fists or items found on the map.

Version 2.7.3 supports 32 players, 137 hunter classes, 34 boss classes and a
private HP bar. Use F7 → HP feedback to choose the display and F7 → Hit shake
to set camera movement on impact. The defaults are Bar + alerts and Normal.
The display accounts for The Collector’s shield, The Phoenix’s survival ability
and The Mender’s healing. It shows remaining HP, not HP plus shield points.

Updating from 2.0–2.7.2: close the game, back up the old mods\Juggernaut
folder outside the game directory and replace it with the one from the ZIP.
If both [autoload] entries are already present, leave override.cfg unchanged.
For a first installation or a switch from another mod, see HOST INSTALLATION.

HITLOG • 2.7.3

F7 → HitLog is a private host view and JSON Lines file at user://Juggernaut/hitlog.log. The
event stores time, attacker and victim names and IDs, sender ID separately, body part, damage
type, weapon if linked, and distance from attacker to hit bone at processing time when
available. A dash means unknown. Actual damage is net boss HP loss after shields and caps or
hunter blood loss, not the requested value. Unconfirmed loss is excluded from statistics.

Blue marks head hits. Orange marks at least three distinct targets in a rolling second.
Headshot percentage is per attacker over recorded positive-damage hits this round, excluding
self-damage. Counters reflect the time of each event. A series is not proof of cheating.
Reported attacker and message sender may differ.

Select a row and press По стрелку for an exact attacker filter or search by name, ID, weapon or
body part. Серии filters marked rows. The view holds the latest 250 entries. Clearing it leaves
the file intact. Toggle recording independently from AC225 and the injury feed. Папка логов
opens the folder. Rotation retains one .1 backup.

HOST FLAGS AND INJURY FEED • 2.7.2

F7 → Флаги. This local 2.7.3 build integrates only passive checks from Anti-Cheat for Hosts
0.9.3 (hakodev, https://www.nexusmods.com/standardprocedures/mods/225), including damage,
impulses, host authority, item ownership, kit and team selection. Do not run the standalone
mods/AntiCheat/mod.gd alongside this version: it enforces its own policy. The panel does not
kick, ban, block or announce. Native game validation remains in place.

The host can search by name, ID or description, switch the two streams on/off independently, or
open the logs folder. Flags: user://Juggernaut/ac225.log. Injuries:
user://Juggernaut/injuries.log. JSON Lines, local host time, IDs stored as strings. The UI
retains 200 entries per stream. One .1 backup after 2 MiB. Clearing a view does not delete
files.

Отрывы records a confirmed loss of an arm, leg or head, not a request alone. The event sender
is not necessarily the attacker. Recent hits are hints, not proof. Unknown or conflicting
sources use ID 0. Scripted injuries are labelled separately. СЕРИЯ means the same sender was
associated with at least three distinct victims in three seconds. This does not identify silent
aim.

PERSONAL CARDS • 2.7.1

Each hunter gets a personal draw of four random cards by default. Slot numbers refer to your
own hand: two players picking slot one get their own classes and abilities. Individual classes
may overlap across players. Next Hunter Card pins the first card for everyone for one deal;
the other three remain personal. Joining combat late assigns a random class from your own
hand.

F7 → Карты / Cards → Personal cards: turn off to share one hand. Changes take effect on the
next deal. Personal profile slots save this setting. Built-in presets enable personal cards.

HOST SETTINGS • F7 • 2.7.0

F7 opens eight tabs. All 27 sliders and the filler headlines toggle are saved automatically.
“Далее” means that the change applies when the relevant phase next starts, without restarting
the current fight.

- Матч / Match: round length, wins, kit selection (30/60/90/120 s), all-ready delay (1/4/8 s
  or full timer), final screen (6/12/20/30 s), late join (off/60/120/180 s). Last Stand always
  closes late join. Boss rotation: unrestricted random, weighted by rounds waited (default),
  longest wait with random ties, or random without an immediate repeat. Host assignments take
  priority.
- Босс / Boss: base HP, armour, helmet, speed, Spartan kick and zombie damage. Auto HP adds
  0/25/50/75 HP per living hunter beyond four at combat start, capped at 3500. Example: 1000
  base HP, +50 and 12 hunters give 1400 HP. Late joins and slider changes cannot change an
  active HP pool. The second Twin always gets 200 HP. Helmet return: off/45/60/90 s.
- Припасы / Supplies: starting guns (0/2/4/6), medical piles (0/4/6/8, two items per pile),
  magazines (0–3 per gun). Comeback gives a stimulant and a bandage once at 1/4, 1/3 or 1/2
  survivors if at least three hunters started, or can be switched off. Last Stand: manual or
  30/60/90 s before timeout with 1/3/4/5 spare magazines. Rare event controls are here too.
- Карты / Cards: next boss class and hunter card, rarity, HP feedback, camera shake and news.
  Filler intervals: 6/12/30/60 s.
- Профили / Profiles: Стандарт (Default), Блиц (Blitz), Выживание (Survival), Вечеринка
  (Party). Select and press Применить (Apply) to replace current settings. Записать (Save) or
  Загрузить (Load) one of three personal slots. Press Save twice within 5 s to overwrite.
  Reset keeps saved slots. Scores, players and one-shot assignments are excluded.
- Хост / Host: existing player and round actions, manual Last Stand, effects and solo testing.

BILINGUAL CARDS • 2.6.5

All 137 hunter and 34 boss cards show the Russian description above the original English
text. In F7, hover over a class in Next Hunter Card or Next Juggernaut Class to read both
versions. Class names are unchanged.

HUNTER RARITY • 2.6.4

Choose a draw mode in F7 → Class rarity. Standard is the default. The table shows the odds for
one random slot, not the whole set of four or a specific hunter. The game draws a rarity first,
then a class from that tier.

Rarity      Color         Classes    Standard   Boosted    Party
Common      gray               55         50%       46%      42%
Uncommon    green              33         28%       27%      25%
Rare        blue               25         15%       17%      18%
Epic        purple             16          6%        8%      11%
Legendary   gold                8          1%        2%       4%

Legendary: Hobo, Jack in the Box, Human Airbag, Squat Doctor, Crouch Rocket, Organ Donor, Smoke
Will, Double Propane.

Each card has a color and a rarity label in its description. Rarity does not change equipment,
health or abilities. All four classes are distinct. Random draws exclude the previous round’s
cards. The host can still pin any class in the first slot via Next Hunter Card, even if it just
appeared.

Classic restores the equal-frequency deck and card colors without rarity labels. The setting is
saved and takes effect on the next deal. Boss selection and event frequency are unchanged.

RARE EVENTS • 2.6.3

At most one item can appear at a clear spot on the map: a bandage, a beer or a gas mask.
Picking it up is optional. The event does not change anyone’s health, controls, weapons or
position. Class abilities and normal supply drops are unchanged.

Set F7 → Rare events to Off, 10%, 20% (default) or 30%. The host rolls once at round start.
After a successful drop, the next round is skipped. Off immediately cancels a pending drop
without removing an existing pickup. Other frequency changes apply next round.

The drop is scheduled 90–150 seconds into combat. It requires more than 90 seconds left and
cannot trigger during Last Stand. If no clear spot is available at least 8 m from players,
the event is skipped. When the news ticker is enabled, a short hint may replace one regular
headline. There is no extra announcement.

F7 → Event pickup: Random (default), Bandage, Beer or Gas mask. Both settings persist
between sessions. Changing the pickup does not increase the chance of an event.

CLASS FROM 2.6.2 • F7 → NEXT HUNTER CARD → 137  Double Propane
The host pins this card in the first slot for the next round. Hunters must
pick it themselves. Start with a propane tank in each hand and no weapon.

HUNTERS WITH QUIRKS • F7 → NEXT HUNTER CARD → 121–136

Select a card before the next round to make it appear first in the team menu.
Only hunters who pick it get the effect. Each has separate timers and charges.
If no one picks one of these cards, the quirks do not trigger. Amputee is still
card 021. A well-timed photo of a jump, faint or mishap may make the newspaper.
See the class directory at the end for loadouts and exact triggers. A squat
counts when you stand back up. Proximity effects use the nearest living boss,
even through walls. Movement and actions do not count during spawn protection.
Only the host needs the mod.

NEW BOSSES • F7 → NEXT JUGGERNAUT CLASS

Each effect belongs to the selected boss. Older classes do not trigger these
events. The Vampire and The Taxman benefit only from blood loss the host can
attribute to their hits, not absorbed damage or injuries the host cannot see.

23  The Vampire — PB and bayonet. Heals for 25% of the blood hunters actually lose. Every 24 s, a 6 s Blood Moon raises this to 50%. Healing is capped at 300 HP per round.
24  The Smoke Artist — Kiparis and knife. Every 18 s, drops smoke at their feet and gains speed for 4 s.
25  The Pub Owner — IZH and broken bottle. Every 22 s, drops two beers and gains speed for 5 s. Anyone can pick up the beer.
26  The Pinata — RPK and bat. At 75%, 50% and 25% HP, drops a bandage and a stimulant and gains speed for 3 s. Each threshold triggers once.
27  The Rewinder — AS VAL and TT. Records current HP at 12 s and restores up to 80 lost HP 6 s later. The cycle repeats but cannot revive a dead boss.
28  The Traffic Cop — AKS and baton. After 8 s, red light halves incoming damage for 4 s. Green light follows with a 4 s dash. A new red light starts every 12 s.
29  The Taxman — Saiga and revolver. Converts 25% of actual blood loss into a shield that can hold up to 100 points at a time.
30  The Berserker — AKMS and hammer. At 30% HP, enters a 10 s rage once per round, gaining speed and taking 40% less damage.
31  The Bad Santa — RPD and snub-nose revolver. Every 20 s, drops a medkit, releases smoke or gains speed for 6 s. The same effect never occurs twice in a row.
32  The Inspector — PP-90 and hammer. Cancels every fifth nonzero damage event. Shotgun pellets can count separately.
33  The Combo King — AKS-74U and revolver. Kills less than 10 s apart heal 20 HP, then 40, then 60 per kill. From the second kill onward, each also grants 3 s of extra speed.
34  The DJ — PPS-43, bat and megaphone. Every 12 s, the beat drops: 50 temporary shield points and a speed boost for 3 s. Unused shield points expire.

ROUND RESULTS • SINCE VERSION 2.4

Everyone receives the same scoreboard through the game’s system messages.
Each Juggernaut has a survival time in minutes and seconds, kills (K) and
damage dealt to hunters (DMG). The Twins have separate results. Time runs
from the start of combat until death or the end of the round.
A kill goes to the last player in death_contributors if that player is a boss.
The host measures damage by the blood lost when processing the hit. Damage
cannot exceed remaining health. Local injuries, later bleeding and hits from
unidentified attackers may be missing from the total.

HUNTER MVP shows the top hunter and their share of team damage. The hunter
table lists rank, name, HP removed (DMG), hits (HITS) and headshots (HS),
including players who dealt no damage. Pellets and individual body parts hit
by an explosion may count separately. Names are shortened to 16 characters.
In large lobbies, the table may be taller than the available screen space.

Scores include the actual HP removed from both Twins after damage reduction.
The final hit counts only up to the remaining HP. Healing does not undo points
already earned. The host counts only damage attributable to a specific hunter.
Local injuries, unattributed damage and fully absorbed hits do not count.
Death or disconnection does not erase a hunter’s contribution. If damage is
tied to one decimal place, the hunter with more headshots wins, followed by
whoever reached the score first. There is no MVP if no damage was credited.
Stats reset every round.

The Collector’s shield gives no points for absorbed damage. For The Phoenix,
only the actual HP lost after the survival ability triggers counts.

137 HUNTER CLASSES AND 34 BOSS CLASSES

Version 2.6 added 16 hunters without renumbering the first 120. The directory
at the end lists all 137 loadouts. Numbers match the F7 menu.

Each hunter chooses from four personal cards. In Classic mode, the deck deals
all 137 classes without repeats over 35 rounds. On round 35, three cards come
from the next shuffled deck. All classes are equally likely in Classic.
Restarting the mode creates a fresh deck.

To try a particular hunter, choose F7 → NEXT HUNTER CARD before the next draw.
The chosen class appears first, followed by three cards from the deck. Each
hunter still chooses freely. This setting resets after the draw. Manual picks
can cause repeats between rounds. Select Normal to cancel a pinned card.

Use F7 → NEXT JUGGERNAUT CLASS to pick a boss. This is a separate one-round
setting. Card names match the English names in the game.

Four recon classes get a private report on the nearest living boss every 8 s:
034 Watchman — a warning if the boss is within 18 m.
035 Spotter — distance and HP percentage if the boss is within 25 m.
036 Lookout — how far above or below you the boss is. Differences under 2 m are ignored.
037 Profiler — helmet status and The Collector’s remaining shield points.
The other classes in this group differ in gear, not hidden bonuses.

BOSSES ADDED IN VERSION 2.1

• The Ram — sledgehammer, extra speed and a stronger kick. Breaks doors on a running start.
• The Sentinel — RPK. The first hit and the first hit after 6 s without damage deal only 20% of normal damage. Bursts quickly overwhelm this defense.
• The Phoenix — Saiga. Once per round, a lethal hit leaves the boss at 15% of maximum HP. This is not a respawn: the body and inventory stay intact.
• The Mender — PPN. After 5 s without damage, regenerates 8 HP/s, up to 200 HP per round. A hit interrupts healing.
• The Sapper — AKMS. Takes 75% less host-processed grenade and fire damage. Bullet damage is unchanged.
• The Wraith — PB, knife and smoke. Every 12 s, gains speed and takes half damage for 3 s. The game announces the dash.
• The Hound — Suchka and bayonet. Every 8 s, learns the distance to the nearest living hunter. Gains speed for 4 s if that hunter is within 12 m.
• The Collector — AKS and revolver. Gains 40 shield points per kill, up to 120. Damage depletes the shield before HP.

HUNTERS ADDED IN VERSION 2.1

• Tracker — PB and smoke. Gets the distance to the nearest boss every 8 s.
• Analyst — TT and camera. Gets the nearest boss’s HP percentage every 8 s, excluding shields. Both Tracker and Analyst reports are private.
• Paramedic — shield, two medkits and a stimulant. No firearm.
• Smokejumper — APS, gas mask and two smoke grenades for retreating.
• Breacher — pump-action shotgun and flashbang for entry.
• Riot Cop — shield, snub-nose revolver and flashbang.
• Saboteur — PB, charge and detonator for ambushes.
• Hazmat — PM, gas mask and tear gas to block a passage.
• Duelist — TT, revolver and stimulant. Switch weapons instead of reloading.
• Carpenter — nail gun and two planks for barricades.
• Ranger — hunting rifle and smoke for repositioning.
• Rescuer — Kedr, medkit and smoke for reaching wounded teammates.

Boss defenses and healing affect the mod’s HP pool. As in 2.0, they do not
prevent instant death from a local injury on the player’s client.

32-PLAYER LOBBIES • INCLUDING THE HOST

Player Limit defaults to 32 instead of 8. Choose a lower number before pressing
START. Since the game mode is chosen later, the field changes for all new
lobbies created by the host while the mod is installed. Enable Modded Lobby
and press START. Friends should look for modded lobbies in the browser.
Recreate any existing lobby to change the limit. Then choose Team Deathmatch
and enable Juggernaut Mode. No separate player-limit mod is needed.
Only the host installs the mod. Guests can use the unmodified game.

HOW HOST HP WORKS

The main Twin gets the base F7 → Boss HP plus the Auto HP bonus. The second Twin, chosen
from the hunters, starts with 200 HP and cannot heal above that cap. The 50%,
25% and 10% warnings correspond to 100, 50 and 20 HP. If there is no second
Twin, the main boss keeps the normal HP pool.

The mod no longer respawns a dead boss, moves them back to their starting
position or issues another loadout after death. At zero HP, the host sends
the game’s normal death instruction once. If one Twin dies, the other keeps
fighting. The round timer still applies.

LIMITS OF HOST-SIDE HP

The zero-HP rule applies to damage handled by the host, including bullets and
standard grenade explosions. The game also tracks injuries locally. Severe
falls, collisions, hits from another client or saw attacks can kill a character
before the mod’s HP reaches zero. This has been observed in version 1.0.10.
The mod does not revive the player in that case. Enforcing the same rule for
every source of damage would require changes to the character owner’s logic
in the game itself or on every client.

HOST INSTALLATION

1. Close the game. In Steam, open the folder containing Standard_Procedures.exe.
2. Back up any existing mods\Juggernaut folder and override.cfg outside the
   game directory. Replace the entire Juggernaut folder with the one from the
   archive. Leave other mods intact.
3. If override.cfg does not exist, copy it from the ZIP next to the executable.
   If it already exists, merge the settings manually. There must be a single
   [autoload] section with each of the following entries exactly once:

   Network="*res://mods/Juggernaut/host_network.gd"
   JuggernautMod="*res://mods/Juggernaut/juggernaut_loader.gd"

   If another mod overrides Network, do not overwrite it. The two extensions
   need to be adapted to work together. Check that the file ends in .cfg and
   mods\Juggernaut contains director.gd, host_network.gd and juggernaut_loader.gd.
4. Launch the game, create a Team Deathmatch and enable Juggernaut Mode.
   Select 1000, 1250, 1500 or 2000 HP in F7 → Boss HP. Changes apply next round.
   The default is 1000 HP. The second Twin always has 200 HP. The old number
   of lives setting is no longer used.

READING THE HP DISPLAY

At round start, each Juggernaut gets a private message with their maximum HP.
During combat the HP line appears in the upper left. The host refreshes it
every 3.5 s when idle. A white bar and a zero currency change mean HP has not
changed. Chat mode has no periodic notifications. After death or the end of
combat, updates stop and the line fades. Red indicates damage, green indicates
healing. Changes are grouped into up to five updates per second. Each Twin
has a separate display.

The mod uses the game’s money notification. The number on the left is the real
balance. The game adds the currency symbol after the signed change on the right.
The change refers to HP, not money. A normal cash notification may temporarily
replace the HP display.

F7 → Hit shake adjusts extra camera movement on impact. Options: Off, Light,
Normal (default) and Strong. Armor hits cause less shake than headshots and
explosions. Rapid hits are rate-limited. Off keeps the game’s own effects.

F7 → HP feedback controls the display:
• Chat — system messages when HP changes, at most once every two seconds.
• Bar + alerts — colored bar with warnings (default).
• Bar only — bar without warnings.
• Numbers + alerts — numbers with warnings if the font cannot display blocks.

Only the affected player gets warnings at 50%, 25% and 10%. If one hit crosses
several thresholds, only the lowest one triggers. Game news shares the same
announcement queue, so messages can be delayed. Healing does not reset warnings
already shown in that round. F7 settings apply to the whole lobby.

The game’s body display tracks local injuries and blood on its own scale.
Helmet and armor protection apply before HP is deducted. For hits processed
by the host, the mod suppresses bone injuries and impulses to avoid secondary
wall impacts. Hit feedback remains. Class healing and F7 → Heal fully restore
the mod’s HP up to the living boss’s cap. Ordinary medkits still treat the body.
The mod tracks blood loss the host can see, but the host cannot measure exact
local damage between synchronization updates.

TESTING WITH FRIENDS

• Choose a player without the mod via F7 → Make them the next Juggernaut.
  Next round, wait for spawn protection to expire. Check the HP display and
  hit feedback on torso hits. After losing more than 100 HP, the boss should
  retain their position, body and gear. At zero HP, expect a single death.
• Repeat with the host. The Twins require at least three players. Compare the
  two HP pools and check that the first death does not end the other Twin’s fight.
• Separately test falls and melee hits between two guests. If a player dies
  early, save the [JuggernautMod] NATIVE DEATH, HOST HP and SCRIPT ERROR lines
  from the host’s %APPDATA%\Godot\app_userdata\Standard Procedures\logs\godot.log.
  The local tests did not include a live Steam match.

UNINSTALLATION

Close the game. Restore the backed-up override.cfg and the previous mod folder.
For a first installation, remove only the two added entries and mods\Juggernaut.
Remove override.cfg itself only if it was created solely for this mod.

HUNTER DIRECTORY • F7 → NEXT HUNTER CARD
Weapons and items are listed without standard spare magazines.
Farmer and Amputee have identical gear, but Amputee starts with one leg missing.

ORIGINAL HOST HP 2.1 CLASSES
001  Scout — [Common] Kedr, bandage.
002  Sheriff — [Common] revolver, plank, bandage.
003  Medic — [Common] PM, stimulant ×2, medkit ×2, bandage ×2.
004  Handyman — [Common] nail gun, bandage ×2.
005  Hunter — [Common] hunting rifle, bandage.
006  Arsonist — [Common] APS, Molotov cocktail, bandage.
007  Gunslinger — [Common] revolver ×2, bandage.
008  Brawler — [Common] snub-nose revolver, bandage ×2, stimulant.
009  Patrolman — [Common] PM, bandage.
010  Vagabond — [Common] S&W revolver, bandage, stimulant.
011  Farmer — [Common] TOZ, bandage.
012  Journalist — [Common] snub-nose revolver, camera, bandage.
013  Plumber — [Common] S&W revolver, bandage.
014  Kamikaze — [Rare] duffel bag.
015  Enforcer — [Common] PM, shield, bandage.
016  Loudmouth — [Common] PM, megaphone, bandage.
017  Vape Addict — [Uncommon] PB, smoke grenade ×4.
018  Hobo — [Legendary] snub-nose revolver, case of beer.
019  Smuggler — [Rare] revolver, duffel bag.
020  Trapper — [Rare] PM, tripwire, bandage.
021  Amputee — [Rare] TOZ, bandage.
022  Tracker — [Uncommon] PB, smoke grenade, bandage.
023  Analyst — [Epic] TT, camera, bandage.
024  Paramedic — [Rare] shield, medkit ×2, stimulant.
025  Smokejumper — [Uncommon] APS, gas mask, smoke grenade ×2.
026  Breacher — [Uncommon] pump-action shotgun, flashbang, bandage.
027  Riot Cop — [Uncommon] snub-nose revolver, shield, flashbang.
028  Saboteur — [Rare] PB, charge, detonator.
029  Hazmat — [Common] PM, gas mask, tear gas, bandage.
030  Duelist — [Uncommon] TT, revolver, stimulant.
031  Carpenter — [Uncommon] nail gun, plank ×2, bandage.
032  Ranger — [Uncommon] hunting rifle, smoke grenade.
033  Rescuer — [Uncommon] Kedr, medkit, smoke grenade.

RECON AND SURVEILLANCE
034  Watchman — [Rare] S&W revolver, flashbang, bandage.
035  Spotter — [Epic] PM, camera, smoke grenade.
036  Lookout — [Rare] snub-nose revolver, gas mask.
037  Profiler — [Epic] PB, camera, bandage.
038  Pathfinder — [Uncommon] PPN, flashbang, smoke grenade.
039  Night Courier — [Common] PB, stimulant, smoke grenade.
040  Bushwhacker — [Common] TOZ, gas mask, bandage.

RIFLEMEN AND ASSAULT
041  Pointman — [Uncommon] Kiparis, flashbang.
042  Reservist — [Common] PPS, bandage ×2.
043  Outrider — [Uncommon] Kiparis, smoke grenade.
044  Militiaman — [Common] PPS-43, bandage.
045  Locksmith — [Common] pump-action shotgun, stimulant.
046  Poacher — [Rare] hunting rifle, snub-nose revolver, bandage.
047  Stormtrooper — [Epic] Saiga, bandage.
048  Rail Guard — [Uncommon] TOZ, TT, flashbang.
049  Plainclothes — [Common] APS, bandage.
050  Pursuer — [Common] Kedr, stimulant.

MEDICAL AND SUPPLY
051  Field Nurse — [Common] snub-nose revolver, medkit ×2, smoke grenade.
052  Trauma Tech — [Common] medkit ×2, bandage ×2.
053  Pharmacist — [Common] PM, stimulant ×3, bandage.
054  Lifeguard — [Uncommon] S&W revolver, medkit, stimulant, flashbang.
055  Red Cross — [Uncommon] PB, medkit, bandage ×2, gas mask.
056  Supply Clerk — [Uncommon] TT, PM ammo, Kedr ammo, APS ammo, medkit.
057  Ammo Runner — [Uncommon] Kedr, Kiparis ammo, PPS ammo.
058  Quartermaster — [Rare] revolver, hunting rifle ammo, pump-action shotgun ammo, TOZ ammo, bandage.
059  Stretcher Bearer — [Common] PM, smoke grenade ×2, medkit, stimulant.
060  Fire Marshal — [Uncommon] TOZ, gas mask, medkit, smoke grenade.

AREA CONTROL
061  Grenadier — [Rare] TT, frag grenade, bandage.
062  Firestarter — [Uncommon] snub-nose revolver, Molotov cocktail, smoke grenade.
063  Disruptor — [Uncommon] PM, flashbang ×2, smoke grenade.
064  Fog Machine — [Uncommon] PB, smoke grenade ×3.
065  Gas Warden — [Rare] gas mask, tear gas ×2.
066  Firebug — [Uncommon] TT, Molotov cocktail ×2, bandage.
067  Diversionist — [Common] revolver, megaphone, flashbang, smoke grenade.
068  Tunnel Rat — [Common] TOZ, gas mask, tear gas.
069  Flash Courier — [Uncommon] snub-nose revolver, flashbang ×2, stimulant.
070  Demolition Crew — [Epic] PM, charge, detonator, smoke grenade.

SHIELDS AND FORTIFICATIONS
071  Shield Medic — [Rare] PM, shield, medkit.
072  Vanguard — [Uncommon] TT, shield, flashbang.
073  Gladiator — [Uncommon] S&W revolver, shield, stimulant, bandage.
074  Wall — [Uncommon] S&W revolver, shield, gas mask.
075  Escort — [Common] PB, shield, smoke grenade.
076  Foreman — [Uncommon] nail gun, plank ×3, bandage.
077  Boarding Crew — [Uncommon] nail gun, plank ×2, flashbang.
078  Caretaker — [Common] PM, plank, medkit.
079  Gatekeeper — [Common] TOZ, plank, bandage.
080  Site Guard — [Rare] snub-nose revolver, nail gun, plank, smoke grenade.

LIGHT LOADOUTS AND MOBILITY
081  Wrecker — [Common] TOZ, stimulant ×2, bandage.
082  Fencer — [Common] TT, flashbang, stimulant.
083  Pit Fighter — [Common] S&W revolver, medkit, stimulant.
084  Machinist — [Common] nail gun, smoke grenade, bandage.
085  Woodcutter — [Common] revolver, stimulant, bandage.
086  Street Racer — [Common] snub-nose revolver, stimulant ×2, smoke grenade.
087  Back Alley — [Common] PB, smoke grenade, flashbang.
088  Bailiff — [Common] TT, stimulant, bandage.
089  Heavy Hitter — [Rare] pump-action shotgun, gas mask, tear gas.
090  Sprinter — [Uncommon] PB, stimulant ×3, smoke grenade.

UNUSUAL ROLES
091  War Reporter — [Common] revolver, camera, megaphone.
092  Party Crasher — [Common] snub-nose revolver, beer ×2, flashbang.
093  Paparazzi — [Common] snub-nose revolver, camera, flashbang ×2.
094  Bartender — [Common] S&W revolver, beer ×2, bandage.
095  Town Crier — [Common] PM, megaphone, shield.
096  Twin Fangs — [Epic] PM, PB, gas mask, smoke grenade, stimulant.
097  Magician — [Uncommon] revolver, smoke grenade ×2, flashbang.
098  Office Hero — [Common] snub-nose revolver, medkit, flashbang.
099  Cowboy — [Rare] S&W revolver, snub-nose revolver, bandage ×2.
100  Last Witness — [Uncommon] hunting rifle, camera, megaphone.

PARTY LOADOUTS
101  Lag Detector — [Rare] snub-nose revolver, camera, smoke grenade. Every 8 s, learns the distance to the nearest boss.
102  Accountant — [Epic] PM, camera, bandage. Every 8 s, sees the nearest boss’s HP and shield points.
103  Angry Landlord — [Rare] pump-action shotgun, megaphone, plank, bandage.
104  Budget Ninja — [Common] APS, smoke grenade ×3.
105  Dental Plan — [Common] S&W revolver, medkit, bandage.
106  Wedding Guest — [Common] TOZ, beer ×2, camera.
107  Tech Support — [Common] PM, flashbang, smoke grenade, bandage.
108  Door Salesman — [Common] nail gun, plank ×3.
109  Mall Cop — [Uncommon] snub-nose revolver, shield, megaphone, bandage.
110  Speed Demons Anonymous — [Rare] snub-nose revolver, stimulant ×4.
111  Family Doctor — [Epic] pump-action shotgun, medkit ×3.
112  Street DJ — [Common] TT, megaphone, flashbang ×2.
113  Intern — [Common] medkit ×2, stimulant, bandage.
114  Birthday Clown — [Epic] revolver, Molotov cocktail, beer, camera.
115  Pest Control — [Rare] Kiparis, gas mask, tear gas ×2.
116  Grandpa — [Common] hunting rifle, beer, bandage.
117  Unpaid Actor — [Epic] PB, camera, charge, detonator.
118  Fitness Coach — [Common] revolver, megaphone, stimulant ×2.
119  Night Shift — [Uncommon] Kedr, gas mask, beer, smoke grenade.
120  Kitchen Disaster — [Epic] TT, Molotov cocktail ×2, smoke grenade, medkit.

HUNTERS WITH QUIRKS • HUNTER CHAOS

121  Pogo Pirate — [Epic] TOZ, bandage, stimulant, smoke grenade.
     Loses one leg like Amputee. Hops forward every 5 s while moving.

122  Jack in the Box — [Legendary] Kedr, gas mask, flashbang.
     Crouch for 1 s and stand up to launch yourself into the air. Cooldown: 7 s.

123  Narcoleptic — [Rare] PPS-43, medkit, stimulant, smoke grenade.
     Stand still for 6 s to fall asleep for 1.2 s. You stay awake for 8 s after waking up.

124  Butterfingers — [Rare] TT, stimulant, medkit, bandage.
     Drops held items the first time blood falls below 60.

125  Panic Spring — [Epic] snub-nose revolver, smoke grenade ×2, bandage.
     Bounces away when a boss gets closer than 6 m. Cooldown: 12 s.

126  Boss Magnet — [Epic] pump-action shotgun, shield, bandage.
     At 4–10 m, the boss pulls you closer. That shield will come in handy. Cooldown: 14 s.

127  Bad Brakes — [Rare] PM, stimulant ×2, smoke grenade.
     After running for 1 s, stopping abruptly sends you sliding forward. Cooldown: 6 s.

128  Human Airbag — [Legendary] PB, gas mask, medkit, smoke grenade.
     Gives you an upward push during a fast fall, at most once every 8 s. A soft landing is not
     guaranteed.

129  Loose Pockets — [Rare] nail gun, bandage ×2, stimulant.
     Losing 5 units of blood in one check drops a bandage. Up to three drops per life, at least 3 s
     apart.

130  Squat Doctor — [Legendary] TT, medkit ×2, gas mask.
     Complete three squats while wounded to trigger a burst of medkit healing. Three charges per
     life. Cooldown: 6 s.

131  Hiccups — [Rare] S&W revolver, beer, smoke grenade, bandage.
     Hiccups and hops sideways every 11 s, alternating left and right.

132  Crouch Rocket — [Legendary] APS, stimulant, gas mask, smoke grenade.
     Crouch for 2 s, stand up and start moving within 1 s to dash. Cooldown: 9 s.

133  Drama Queen — [Epic] revolver, camera, medkit, bandage.
     The first time a boss comes within 5 m, you faint for 0.9 s, then bounce away.

134  Organ Donor — [Legendary] PM, medkit ×2, camera.
     Leaves a medkit and a stimulant where you die.

135  Smoke Will — [Legendary] Kiparis, smoke grenade, gas mask, medkit.
     Releases a smoke grenade on death, which can cover the team’s retreat.

136  Marathon Man — [Epic] PB, camera, stimulant, flashbang.
     Drops a stimulant at your feet for every 35 m traveled on foot. Two drops per life.

137  Double Propane — [Legendary] two propane tanks, no weapon or ammunition.
     The second tank goes into the free hand once the first is confirmed. Dropped tanks are not
     replaced. This also applies if you join mid-round and draw this class at random. The host needs
     version 2.6.2 or later.
