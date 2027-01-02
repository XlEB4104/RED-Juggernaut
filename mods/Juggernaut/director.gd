extends Node
# RED Juggernaut Host HP 2.7.3 32P: only the lobby host installs this edition.
const HUNTER = 1  # Zelenomash side
const JUGG = 2    # SMOG side
var round_seconds := 360   # set by the tweak sliders
var wins_needed := 10

# name, description, primary, secondary, extras (max 4)
# Each juggernaut class has its own weapon type and its own trick.
const JUGG_KITS = [
	["The Lumberjack", "Saw that never runs dry. Fast. FRENZY: heals and toughens up when you're close.",
		"circular_saw", "", ["stimulants", "stimulants", "frag_grenade", "frag_grenade"]],
	["The Bulwark", "Drum-fed RPD. UNSTOPPABLE: shrugs off damage, smashes through doors.",
		"bubenka", "tt", ["bandage", "medkit", "stimulants"]],
	["The Fumigator", "Kiparis SMG. GAS CLOUD every 30s when hunters close in.",
		"kiparis", "pm", ["gasmask", "tear_gas_grenade", "tear_gas_grenade", "bandage"]],
	["The Butcher", "Pump shotgun. BLOODLUST: kills heal, reload and speed you up.",
		"izh", "sw", ["medkit", "flash_grenade", "flash_grenade", "bandage"]],
	["The Marksman", "Scoped hunting rifle. BLAST ROUNDS: every shot explodes, in a small blast.",
		"hunter", "", ["bandage", "medkit", "smoke_grenade", "flash_grenade"]],
	["The Pyromaniac", "Double barrel. FIRE PUDDLES: every shell leaves flames.",
		"toz", "snubnose", ["bandage", "medkit", "molotov"]],
	["The Surgeon", "Kiparis SMG. DRUNK ROUNDS: his hits make you stagger.",
		"kiparis", "", ["medkit", "bandage", "stimulants"]],
	["The Spartan", "Bayonet, double barrel, shield. SPARTAN KICK: launches and stuns.",
		"bayonet", "toz", ["shield_bzt", "medkit", "bandage", "stimulants"]],
	["The Gravedigger", "Devyatka and a pistol. RAISE DEAD: his kills rise as zombies.",
		"devyatka", "pb", ["bandage", "medkit"]],
	["The Demolisher", "Groza with launcher and 4 frags. Blow them out of cover.",
		"groza", "pm", ["frag_grenade", "frag_grenade", "frag_grenade", "frag_grenade", "bandage"]],
	["The Terminator", "SMG, sawed-off, one RPG (pull its pin). RELOAD ON KILL.",
		"pps", "toz", ["rpg", "bandage", "medkit"]],
	["The Gambler", "Kedr SMG and a gamble. ROULETTE: a random boon every 10s.",
		"kedr", "", ["bandage"]],
	["The Twins", "A Kedr each. DOUBLE TROUBLE: a random survivor is forced onto SMOG as a second Juggernaut.",
		"kedr", "", ["bandage", "medkit"]],
	["The Executioner", "SVD marksman rifle. EXECUTION ROUNDS: a hit kills instantly, tears off every limb and sends the body flying.",
		"svds", "pm", ["bandage", "medkit", "stimulants"]],
	["The Ram", "Sledgehammer. Sprint, smash doors and launch hunters with a kick.", "kuvalda", "", ["stimulants", "stimulants", "smoke_grenade", "bandage"]],
	["The Sentinel", "RPK. After 6s without damage, the next hit deals 80% less.", "rpk", "tt", ["medkit", "bandage"]],
	["The Phoenix", "Saiga. Once per round, lethal HP damage leaves you at 15% instead.", "saiga", "", ["flash_grenade", "stimulants", "bandage"]],
	["The Mender", "PPN. After 5s unharmed, recover 8 HP/s. Reserve: 200 HP.", "ppn", "pm", ["medkit", "medkit", "smoke_grenade"]],
	["The Sapper", "AKMS. Take 75% less grenade and burn damage to boss HP.", "akms", "", ["frag_grenade", "molotov", "gasmask", "bandage"]],
	["The Wraith", "PB and blade. Every 12s: 3s of speed and half damage.", "pb", "knife_B", ["smoke_grenade", "smoke_grenade", "flash_grenade", "stimulants"]],
	["The Hound", "Suchka. Ping nearest hunter every 8s. Sprint if within 12 m.", "suchka", "bayonet", ["stimulants", "flash_grenade", "bandage"]],
	["The Collector", "AKS. Each kill banks 40 shield points, up to 120.", "aks", "revolver", ["medkit", "bandage"]],
	["The Vampire", "PB + bayonet. Drain 25% of blood damage. Blood Moon: 50% for 6s every 24s. Cap 300.", "pb", "bayonet", ["smoke_grenade", "stimulants", "bandage"]],
	["The Smoke Artist", "Kiparis. Every 18s vanish into smoke with a 4s sprint.", "kiparis", "knife_A", ["smoke_grenade", "gasmask", "bandage"]],
	["The Pub Owner", "Shotgun + broken bottle. Every 22s drop two beers and sprint for 5s.", "izh", "broken_bottle", ["beer", "beer", "medkit"]],
	["The Pinata", "RPK. Drop first aid and sprint for 3s at 75%, 50% and 25% HP.", "rpk", "bat", ["bandage", "bandage", "medkit"]],
	["The Rewinder", "AS VAL. Remember HP at 12s, restore up to 80 lost HP 6s later. Repeats.", "devyatka", "tt", ["camera", "bandage", "medkit"]],
	["The Traffic Cop", "AKS + baton. Red: 4s half damage. Green: 4s sprint. Starts after 8s.", "aks", "baton", ["megaphone", "flash_grenade", "bandage"]],
	["The Taxman", "Saiga + revolver. Collect 25% of blood damage as shield. Cap 100.", "saiga", "revolver", ["megaphone", "bandage"]],
	["The Berserker", "AKMS + hammer. Once at 30% HP: sprint and 40% less damage for 10s.", "akms", "hammer_B", ["stimulants", "stimulants", "bandage"]],
	["The Bad Santa", "RPD. Every 20s: aid for all, smoke or a 6s sleigh sprint. No repeats.", "bubenka", "snubnose", ["beer", "medkit", "smoke_grenade"]],
	["The Inspector", "PP-90 and a clipboard substitute. Cancel every fifth damage packet.", "ppn", "hammer_A", ["camera", "megaphone", "bandage"]],
	["The Combo King", "Suchka. Kills within 10s heal 20, 40, then 60 HP. Sprint on a streak.", "suchka", "sw", ["flash_grenade", "stimulants", "medkit"]],
	["The DJ", "PPS + megaphone. Bass drop every 12s: 50 temporary shield and 3s sprint.", "pps", "bat", ["megaphone", "beer", "smoke_grenade"]],
]
const VAMP_KIT = 22
const SMOKE_ART_KIT = 23
const PUB_KIT = 24
const PINATA_KIT = 25
const REWIND_KIT = 26
const TRAFFIC_KIT = 27
const TAX_KIT = 28
const RAGE_KIT = 29
const SANTA_KIT = 30
const INSPECT_KIT = 31
const COMBO_KIT = 32
const DJ_KIT = 33
const RAM_KIT = 14
const SENTINEL_KIT = 15
const PHOENIX_KIT = 16
const MENDER_KIT = 17
const SAPPER_KIT = 18
const WRAITH_KIT = 19
const HOUND_KIT = 20
const COLLECTOR_KIT = 21
const NECRO_KIT = 8
const TERMINATOR_KIT = 10
const GAMBLER_KIT = 11
const TWINS_KIT = 12
const EXEC_KIT = 13
const EXEC_PUSH = 22.0      # launch speed of an execution round (the Spartan kick's own strength)
const EXEC_LIFT = 8.0
const EXEC_IMPULSE = 240.0   # one shove on the bone that was hit, as the kick does
const BULWARK_KIT = 1
const BUTCHER_KIT = 3
const ZOMBIE_MAX = 5
const ZOMBIE_LIFE = 45.0
var ZOMBIE_DAMAGE := 7.0  # tunable from the admin menu
const ZOMBIE_REACH = 2.6
const ZOMBIE_SWING = 1.1
const ZOMBIE_SKIN := Color(0.33, 0.62, 0.22)  # green (shows on the host's screen only)
const ZOMBIE_GRAB_RANGE = 1.5
const SAW_KITS = [0]
const SAW_FUEL = 60       # the saw is topped up to at least this much fuel
const SAW_WEIGHT = 1.0    # kg: the saw counts as this at most, on the host's own character (a bullet knocks a held item out with a chance of 0.16 + 0.06 x its weight)
const HUNTER_KITS = [
	["Scout", "Fast SMG, light kit.", "kedr", "", ["bandage"], 1],
	["Sheriff", "Revolver and a plank.", "revolver", "plank", ["bandage"]],
	["Medic", "Pistol, two stimulants and a full set of healing supplies.", "pm", "", ["stimulants", "stimulants", "medkit", "medkit", "bandage", "bandage"]],
	["Handyman", "Nailgun and two dressings. Repairs on request.", "nailgun", "", ["bandage", "bandage"], 2],
	["Hunter", "Bolt-action hunting rifle and nothing else. One spare magazine, so make every shot count.", "hunter", "", ["bandage"], 1],
	["Arsonist", "APS pistol and a molotov.", "aps", "", ["molotov", "bandage"]],
	["Gunslinger", "Two revolvers, two spare magazines for each.", "revolver", "revolver", ["bandage"], 2],
	["Brawler", "Snubnose, two bandages and a stimulant.", "snubnose", "", ["bandage", "bandage", "stimulants"]],
	["Patrolman", "PM pistol and a bandage.", "pm", "", ["bandage"]],
	["Vagabond", "S&W revolver and a stimulant.", "sw", "", ["bandage", "stimulants"]],
	["Farmer", "Single-barrel shotgun. Two shots, then pray.", "toz", "", ["bandage"], 1],
	["Journalist", "Snubnose and a camera. Here for the story.", "snubnose", "", ["camera", "bandage"]],
	["Plumber", "S&W revolver and a bandage.", "sw", "", ["bandage"]],
	["Kamikaze", "No gun. A duffel bag. Open it and run.", "", "", ["duffel_bag"]],
	["Enforcer", "PM pistol and a riot shield.", "pm", "", ["shield_bzt", "bandage"]],
	["Loudmouth", "PM pistol and a megaphone to annoy the Juggernaut.", "pm", "", ["megaphone", "bandage"]],
	["Vape Addict", "PB and four smoke grenades.", "pb", "", ["smoke_grenade", "smoke_grenade", "smoke_grenade", "smoke_grenade"]],
	["Hobo", "Snubnose and a beer case. Drinking heals and speeds him up.", "snubnose", "", ["beer_case"]],
	["Smuggler", "Revolver and a supply bag. Open it to drop a gun and two heals.", "revolver", "", ["duffel_bag"], 2],
	["Trapper", "Pistol and a flashbang tripwire. Set it low, across a doorway or corridor.", "pm", "", ["tripwire", "bandage"]],
	["Amputee", "One leg gone, a double barrel. He limps but still fights.", "toz", "", ["bandage"], 1],
	["Tracker", "PB and smoke. Get the nearest boss range every 8s.", "pb", "", ["smoke_grenade", "bandage"], 1],
	["Analyst", "TT and camera. Read nearest boss HP every 8s.", "tt", "", ["camera", "bandage"], 1],
	["Paramedic", "Shield, two medkits and a stimulant. No gun.", "", "", ["shield_bzt", "medkit", "medkit", "stimulants"]],
	["Smokejumper", "APS, gas mask and two smokes. Cover a retreat.", "aps", "", ["gasmask", "smoke_grenade", "smoke_grenade"], 1],
	["Breacher", "Pump shotgun and one flash. Lead the entry.", "izh", "", ["flash_grenade", "bandage"], 1],
	["Riot Cop", "Shield, snubnose and a flash. Hold a chokepoint.", "snubnose", "", ["shield_bzt", "flash_grenade"], 1],
	["Saboteur", "PB, a charge and a detonator. Prepare an ambush.", "pb", "", ["explosive_charge", "detonator"], 1],
	["Hazmat", "Mask, tear gas and a pistol. Deny a corridor.", "pm", "", ["gasmask", "tear_gas_grenade", "bandage"], 1],
	["Duelist", "TT and revolver. Switch instead of reloading.", "tt", "revolver", ["stimulants"], 1],
	["Carpenter", "Nailgun and two planks for barricades.", "nailgun", "", ["plank", "plank", "bandage"], 2],
	["Ranger", "Hunting rifle and smoke. Fire and relocate.", "hunter", "", ["smoke_grenade"], 1],
	["Rescuer", "Kedr, medkit and smoke. Get a teammate out.", "kedr", "", ["medkit", "smoke_grenade"], 1],
	["Watchman", "S&W and flash. Every 8s, warn if a boss is within 18 m.", "sw", "", ["flash_grenade", "bandage"], 1],
	["Spotter", "PM and camera. Read boss HP and range within 25 m every 8s.", "pm", "", ["camera", "smoke_grenade"], 1],
	["Lookout", "Snubnose and mask. Check boss elevation every 8s.", "snubnose", "", ["gasmask"], 1],
	["Profiler", "PB and camera. Inspect boss helmet and shield every 8s.", "pb", "", ["camera", "bandage"], 1],
	["Pathfinder", "PPN, flash and smoke. Lead the advance.", "ppn", "", ["flash_grenade", "smoke_grenade"], 1],
	["Night Courier", "PB and a stimulant. Sprint between smoke screens.", "pb", "", ["stimulants", "smoke_grenade"], 1],
	["Bushwhacker", "Mask and shotgun. Wait out the gas.", "toz", "", ["gasmask", "bandage"], 1],
	["Pointman", "Kiparis and one flash. Travel light, enter first.", "kiparis", "", ["flash_grenade"], 1],
	["Reservist", "PPS and two dressings. Keep a lane covered.", "pps", "", ["bandage", "bandage"], 1],
	["Outrider", "Kiparis with smoke for breaking contact.", "kiparis", "", ["smoke_grenade"], 1],
	["Militiaman", "PPS-43 and one spare magazine. No sidearm.", "pps", "", ["bandage"], 1],
	["Locksmith", "Pump shotgun and a stimulant.", "izh", "", ["stimulants"], 1],
	["Poacher", "Hunting rifle with a pocket revolver for close calls.", "hunter", "snubnose", ["bandage"], 1],
	["Stormtrooper", "Saiga and one spare magazine. No grenades.", "saiga", "", ["bandage"], 1],
	["Rail Guard", "Double barrel, TT and flash. Hold the stairs.", "toz", "tt", ["flash_grenade"], 1],
	["Plainclothes", "APS with two spare magazines.", "aps", "", ["bandage"], 2],
	["Pursuer", "Kedr and a sprint dose for a moving fight.", "kedr", "", ["stimulants"], 1],
	["Field Nurse", "Pocket revolver. Two medkits under smoke cover.", "snubnose", "", ["medkit", "medkit", "smoke_grenade"], 1],
	["Trauma Tech", "No gun. Two medkits and two dressings.", "", "", ["medkit", "medkit", "bandage", "bandage"], 1],
	["Pharmacist", "PM and three stimulants to share.", "pm", "", ["stimulants", "stimulants", "stimulants", "bandage"], 1],
	["Lifeguard", "S&W, flash and rescue supplies. Clear a path out.", "sw", "", ["medkit", "stimulants", "flash_grenade"], 1],
	["Red Cross", "Masked medic with a PB and two dressings.", "pb", "", ["medkit", "bandage", "bandage", "gasmask"], 1],
	["Supply Clerk", "Carry spare PM, Kedr and APS mags plus a medkit.", "tt", "", ["magazine_pm", "magazine_kedr", "magazine_aps", "medkit"], 1],
	["Ammo Runner", "Kedr with extra ammo, plus Kiparis and PPS magazines.", "kedr", "", ["magazine_kiparis", "magazine_pps"], 3],
	["Quartermaster", "Revolver and spare ammo for the Hunter, IZH and TOZ.", "revolver", "", ["magazine_hunter", "magazine_izh", "magazine_toz", "bandage"], 1],
	["Stretcher Bearer", "PM, two smokes and field medicine.", "pm", "", ["smoke_grenade", "smoke_grenade", "medkit", "stimulants"], 1],
	["Fire Marshal", "Masked shotgun medic with a smoke screen.", "toz", "", ["gasmask", "medkit", "smoke_grenade"], 1],
	["Grenadier", "TT and one frag. Save it for a clear lane.", "tt", "", ["frag_grenade", "bandage"], 1],
	["Firestarter", "Pocket revolver, fire and smoke. Cut off a route.", "snubnose", "", ["molotov", "smoke_grenade"], 1],
	["Disruptor", "Two flashes and smoke. Blind the boss, then move.", "pm", "", ["flash_grenade", "flash_grenade", "smoke_grenade"], 1],
	["Fog Machine", "PB with three smoke grenades. Conceal the whole team.", "pb", "", ["smoke_grenade", "smoke_grenade", "smoke_grenade"], 1],
	["Gas Warden", "Mask and two gas grenades. No gun.", "", "", ["gasmask", "tear_gas_grenade", "tear_gas_grenade"], 1],
	["Firebug", "TT and two fire bottles. Block two approaches.", "tt", "", ["molotov", "molotov", "bandage"], 1],
	["Diversionist", "Make noise, flash the doorway and vanish in smoke.", "revolver", "", ["megaphone", "flash_grenade", "smoke_grenade"], 1],
	["Tunnel Rat", "Double barrel and gas for tight spaces.", "toz", "", ["gasmask", "tear_gas_grenade"], 1],
	["Flash Courier", "Snubnose, two flashes and a stimulant.", "snubnose", "", ["flash_grenade", "flash_grenade", "stimulants"], 1],
	["Demolition Crew", "PM, charge, detonator and smoke.", "pm", "", ["explosive_charge", "detonator", "smoke_grenade"], 1],
	["Shield Medic", "PM, shield and a medkit. Cover one teammate.", "pm", "", ["shield_bzt", "medkit"], 1],
	["Vanguard", "Shield and TT. Flash the entry before advancing.", "tt", "", ["shield_bzt", "flash_grenade"], 1],
	["Gladiator", "S&W, shield and a sprint dose.", "sw", "", ["shield_bzt", "stimulants", "bandage"], 1],
	["Wall", "Masked shield bearer with an S&W. Hold through gas.", "sw", "", ["shield_bzt", "gasmask"], 1],
	["Escort", "PB and shield. Walk a teammate through the smoke.", "pb", "", ["shield_bzt", "smoke_grenade"], 1],
	["Foreman", "Nailgun, three planks and a bandage.", "nailgun", "", ["plank", "plank", "plank", "bandage"], 1],
	["Boarding Crew", "Nailgun, planks and a flash to buy building time.", "nailgun", "", ["plank", "plank", "flash_grenade"], 2],
	["Caretaker", "PM, plank and medkit. Guard the barricade.", "pm", "", ["plank", "medkit"], 1],
	["Gatekeeper", "Shotgun and a plank. Defend a single entrance.", "toz", "", ["plank", "bandage"], 1],
	["Site Guard", "Pocket revolver, nailgun and a plank. Build under smoke.", "snubnose", "nailgun", ["plank", "smoke_grenade"], 1],
	["Wrecker", "Double barrel and two doses for a fast push.", "toz", "", ["stimulants", "stimulants", "bandage"], 1],
	["Fencer", "TT, flash and stimulant. Keep moving.", "tt", "", ["flash_grenade", "stimulants"], 1],
	["Pit Fighter", "S&W, medkit and stimulant.", "sw", "", ["medkit", "stimulants"], 1],
	["Machinist", "Nailgun, smoke and a bandage.", "nailgun", "", ["smoke_grenade", "bandage"], 1],
	["Woodcutter", "Revolver and a stimulant. No saw.", "revolver", "", ["stimulants", "bandage"], 1],
	["Street Racer", "Snub, two sprint doses and a quick smoke escape.", "snubnose", "", ["stimulants", "stimulants", "smoke_grenade"], 1],
	["Back Alley", "PB, smoke and flash. Disappear fast.", "pb", "", ["smoke_grenade", "flash_grenade"], 1],
	["Bailiff", "TT with a stimulant and a bandage.", "tt", "", ["stimulants", "bandage"], 1],
	["Heavy Hitter", "Pump shotgun, gas mask and tear gas.", "izh", "", ["gasmask", "tear_gas_grenade"], 1],
	["Sprinter", "PB, three doses and smoke.", "pb", "", ["stimulants", "stimulants", "stimulants", "smoke_grenade"], 1],
	["War Reporter", "Film the fight, announce it, then draw your revolver.", "revolver", "", ["camera", "megaphone"], 1],
	["Party Crasher", "Snubnose, two beers and a flash.", "snubnose", "", ["beer", "beer", "flash_grenade"], 1],
	["Paparazzi", "A camera, a snub and two much brighter flashes.", "snubnose", "", ["camera", "flash_grenade", "flash_grenade"], 1],
	["Bartender", "S&W, two beers and a bandage.", "sw", "", ["beer", "beer", "bandage"], 1],
	["Town Crier", "PM, shield and megaphone. Be the obvious target.", "pm", "", ["megaphone", "shield_bzt"], 1],
	["Twin Fangs", "Two pistols, a mask, smoke and a dose.", "pm", "pb", ["gasmask", "smoke_grenade", "stimulants"], 1],
	["Magician", "A revolver, two smoke screens and a disappearing act.", "revolver", "", ["smoke_grenade", "smoke_grenade", "flash_grenade"], 1],
	["Office Hero", "Snubnose, medkit and flash. Rescue a coworker.", "snubnose", "", ["medkit", "flash_grenade"], 1],
	["Cowboy", "Two different revolvers and two dressings. No smoke.", "sw", "snubnose", ["bandage", "bandage"], 1],
	["Last Witness", "Hunting rifle, camera and a megaphone. Watch the rooftops.", "hunter", "", ["camera", "megaphone"], 1],
	["Lag Detector", "Ping is fine. The boss is not. Get range every 8s.", "snubnose", "", ["camera", "smoke_grenade"], 1],
	["Accountant", "Audit boss HP and shield every 8s. No refunds.", "pm", "", ["camera", "bandage"], 1],
	["Angry Landlord", "Rent is due. Knock with the pump shotgun.", "izh", "", ["megaphone", "plank", "bandage"], 1],
	["Budget Ninja", "An APS and the entire smoke budget.", "aps", "", ["smoke_grenade", "smoke_grenade", "smoke_grenade"], 1],
	["Dental Plan", "S&W first. Ask about dental insurance later.", "sw", "", ["medkit", "bandage"], 1],
	["Wedding Guest", "Two beers, a camera and a shotgun. Catch the bouquet.", "toz", "", ["beer", "beer", "camera"], 1],
	["Tech Support", "Have you tried turning the boss off and on again?", "pm", "", ["flash_grenade", "smoke_grenade", "bandage"], 1],
	["Door Salesman", "Three planks. One nailgun. Build your own customer.", "nailgun", "", ["plank", "plank", "plank"], 1],
	["Mall Cop", "Shield and megaphone. A tiny gun for serious meetings.", "snubnose", "", ["shield_bzt", "megaphone", "bandage"], 1],
	["Speed Demons Anonymous", "Four stimulants. One snubnose. Zero meetings attended.", "snubnose", "", ["stimulants", "stimulants", "stimulants", "stimulants"], 1],
	["Family Doctor", "One shotgun. Three second opinions.", "izh", "", ["medkit", "medkit", "medkit"], 1],
	["Street DJ", "Two flashes and a megaphone. No requests.", "tt", "", ["megaphone", "flash_grenade", "flash_grenade"], 1],
	["Intern", "Bring the entire first aid cabinet. Forget the weapon.", "", "", ["medkit", "medkit", "stimulants", "bandage"], 1],
	["Birthday Clown", "Blow out the candles from a safe distance.", "revolver", "", ["molotov", "beer", "camera"], 1],
	["Pest Control", "Mask, two gas grenades and a very small automatic.", "kiparis", "", ["gasmask", "tear_gas_grenade", "tear_gas_grenade"], 1],
	["Grandpa", "The rifle is older than you. So is the beer.", "hunter", "", ["beer", "bandage"], 1],
	["Unpaid Actor", "Film the stunt. Do not forget the detonator.", "pb", "", ["camera", "explosive_charge", "detonator"], 1],
	["Fitness Coach", "Revolver, two stimulants and a motivational megaphone.", "revolver", "", ["megaphone", "stimulants", "stimulants"], 1],
	["Night Shift", "Kedr, gas mask, beer and a very short break.", "kedr", "", ["gasmask", "beer", "smoke_grenade"], 1],
	["Kitchen Disaster", "Two fire bottles. One medkit. The math is bad.", "tt", "", ["molotov", "molotov", "smoke_grenade", "medkit"], 1],
	["Pogo Pirate", "One leg. Hop forward while moving every 5s.", "toz", "", ["bandage", "stimulants", "smoke_grenade"], 1],
	["Jack in the Box", "Crouch for 1s, then stand to launch. Cooldown: 7s.", "kedr", "", ["gasmask", "flash_grenade"], 1],
	["Narcoleptic", "Stay still for 6s and fall asleep for 1.2s. Keep moving.", "pps", "", ["medkit", "stimulants", "smoke_grenade"], 1],
	["Butterfingers", "First time below 60 blood: drop what you are holding.", "tt", "", ["stimulants", "medkit", "bandage"], 1],
	["Panic Spring", "A boss inside 6 m makes you bounce away. Cooldown: 12s.", "snubnose", "", ["smoke_grenade", "smoke_grenade", "bandage"], 1],
	["Boss Magnet", "Get pulled toward the boss from 4 to 10 m away. Every 14s.", "izh", "", ["shield_bzt", "bandage"], 1],
	["Bad Brakes", "Run for 1s, stop suddenly and keep sliding.", "pm", "", ["stimulants", "stimulants", "smoke_grenade"], 1],
	["Human Airbag", "Drop fast and get an upward kick. Not a parachute.", "pb", "", ["gasmask", "medkit", "smoke_grenade"], 1],
	["Loose Pockets", "Lose 5 blood in one tick and spill a bandage. Three spills.", "nailgun", "", ["bandage", "bandage", "stimulants"], 1],
	["Squat Doctor", "Three squats trigger a medkit pulse if wounded. Three uses.", "tt", "", ["medkit", "medkit", "gasmask"], 1],
	["Hiccups", "Every 11s a hiccup sends you up and sideways.", "sw", "", ["beer", "smoke_grenade", "bandage"], 1],
	["Crouch Rocket", "Charge for 2s crouched. Stand and run to dash.", "aps", "", ["stimulants", "gasmask", "smoke_grenade"], 1],
	["Drama Queen", "First time the boss gets within 5 m: faint, then flee.", "revolver", "", ["camera", "medkit", "bandage"], 1],
	["Organ Donor", "Leave a medkit and a stimulant for the team on death.", "pm", "", ["medkit", "medkit", "camera"], 1],
	["Smoke Will", "Your last breath sets off a smoke grenade.", "kiparis", "", ["smoke_grenade", "gasmask", "medkit"], 1],
	["Marathon Man", "Run 35 m to drop a stimulant. Two prizes per life.", "pb", "", ["camera", "stimulants", "flash_grenade"], 1],
	["Double Propane", "Two propane tanks, one in each hand at round start. No gun.", "", "", [], 0],
]
const HEADLINES = [
	"UNHINGED LUNATIC ON THE LOOSE, REMAIN INDOORS.",
	"SMOG DENIES OFFICER HAS \"GONE A BIT FUNNY\".",
	"RESIDENTS ADVISED TO LOCK DOORS AND HIDE THE GOOD PLANKS.",
	"ARMOUR-PLATED MANIAC SIGHTED. DO NOT APPROACH.",
	"ZELENOMASH: \"WE ARE THE VICTIMS HERE, FOR ONCE.\"",
]
# Tags put in front of headlines, and short lines that just fill the banner.
const TAGS = [
	"BREAKING NEWS:", "BREAKING NEWS:", "DEVELOPING:", "LIVE FROM THE SCENE:", "EXCLUSIVE:",
	"WITNESS REPORT ROLLING IN:", "HOMELESS MAN OFFERS STATEMENT:", "LOCAL WOMAN SAYS:",
	"POLICE SPOKESMAN:", "EYEWITNESS:", "NEWS DESK:",
]
const FILLER = [
	"WITNESS REPORT: \"HE WAS WEARING A BUCKET. A BIG BUCKET.\"",
	"HOMELESS MAN OFFERS STATEMENT: \"I TOLD THEM. NOBODY LISTENS.\"",
	"TRAFFIC UPDATE: ALL ROADS CLOSED, MOSTLY BY BODIES.",
	"WEATHER: LIGHT SHOWERS, HEAVY GUNFIRE.",
	"STAY TUNED FOR MORE ON THIS DEVELOPING STORY.",
	"SMOG NEIGHBOURHOOD WATCH REMINDS YOU: IT IS NOT YOUR PROBLEM.",
	"LOCAL BAKERY REMAINS OPEN. SALES UP 300 PERCENT.",
	"PSYCHIATRIST: \"HE IS PROBABLY JUST MISUNDERSTOOD.\"",
	"RUMOUR: THE JUGGERNAUT HAS A MOTHER. SHE IS NOT RETURNING CALLS.",
	"PLANK SALES SURGE AS RESIDENTS ARM THEMSELVES.",
	"CITIZENS ASKED NOT TO FEED THE JUGGERNAUT.",
	"WITNESS REPORT ROLLING IN: \"IT JUST KEPT WALKING.\"",
	"MAYOR: \"WE ARE LOOKING INTO IT.\" MAYOR HAS NOT BEEN SEEN SINCE.",
	"HOTLINE OPEN: CALL IF YOU SEE ANYTHING LARGE.",
	"LOCAL MAN SWEARS HE SAW THE JUGGERNAUT EAT A WHOLE DOOR.",
	"HOMELESS MAN OFFERS STATEMENT: \"THE PIGEONS KNEW. THE PIGEONS ALWAYS KNOW.\"",
	"BREAKING: SOMEONE HAS STOLEN THE SECOND HALF OF THIS SENTENCE AND ALSO",
	"SCIENTISTS CONFIRM HE IS NOT A MAN, BUT A WEATHER EVENT.",
	"WITNESS REPORT ROLLING IN: \"I SAW A BEAR IN A HELMET. OR A MAN. HARD TO SAY.\"",
	"UNCONFIRMED: THE JUGGERNAUT WAS RAISED BY WASPS.",
	"LOCAL GRANDMOTHER HITS JUGGERNAUT WITH HANDBAG. HANDBAG DID NOT SURVIVE.",
	"PLEASE STOP CALLING THE HOTLINE TO ASK WHETHER HE IS SINGLE.",
	"MAN IN CHICKEN COSTUME CLAIMS HE \"CAN HANDLE THIS\". NO UPDATE.",
	"EXPERTS AGREE: THE STAIRS WERE A MISTAKE.",
	"HOMELESS MAN OFFERS STATEMENT: \"HE WAVED AT ME. I WAVED BACK. WE ARE FRIENDS NOW.\"",
	"DO NOT LOOK DIRECTLY AT THE JUGGERNAUT. OR INDIRECTLY. JUST DON'T.",
	"AREA MAN DISCOVERS PLANK IS NOT, IN FACT, A WEAPON.",
	"THE FOLLOWING STORY HAS BEEN CANCELLED BECAUSE THE REPORTER IS GONE.",
	"WITNESS: \"HE SAID 'HI' IN A VOICE LIKE A FRIDGE FALLING DOWN A WELL.\"",
	"CITY COUNCIL BANS RUNNING. COUNCIL THEN BANS WALKING. COUNCIL IS NOW HIDING.",
	"SMOG REMINDS RESIDENTS THAT SCREAMING DOES NOT HELP, BUT IT DOES NOT HURT.",
	"LOCAL DOG ENTIRELY UNBOTHERED. DOG IS THE ONLY ONE WHO KNOWS WHAT IS GOING ON.",
	"DEVELOPING: THE JUGGERNAUT HAS BEEN SEEN BUYING MILK. HE PAID. HE WAS POLITE.",
	"HOMELESS MAN OFFERS STATEMENT: \"I'M NOT EVEN HOMELESS, I'M JUST EARLY.\"",
	"RESIDENTS REPORT FEELING A DEEP, ANCIENT DREAD. OR IT'S THE BEANS.",
	"OFFICIAL ADVICE: BE FASTER THAN THE SLOWEST HUNTER.",
	"STUDY FINDS 9 OUT OF 10 HUNTERS ARE NOW BEING HUNTED.",
	"WITNESS REPORT ROLLING IN: \"HE'S NOT ANGRY. HE'S JUST VERY THOROUGH.\"",
]
const JOKE_CHANCE = 0.2   # chance per round that a joke photo and headline make the front page
const HEAD_JOKE = {
	"chaos_hop": ["Local Pirate Wins High Jump, Still Looking For His Other Shoe"],
	"chaos_jack": ["Man Stands Up Too Quickly, Reports Meeting Ceiling"],
	"chaos_nap": ["Hunter Takes Power Nap During Armed Pursuit"],
	"chaos_drop": ["Hands File For Early Retirement"],
	"chaos_panic": ["Local Athlete Breaks Record For Running Backwards"],
	"chaos_slide": ["Brakes Recalled After Hunter Passes Own Destination"],
	"chaos_faint": ["Critics Praise Performance, Question Timing"],
	"chaos_hiccup": ["One Hiccup Moves Man To Next Postcode"],
	"chaos_rocket": ["Witnesses Report Human Cannonball, No Cannon Found"],
	"hobo": ["Man Challenges Gravity, Gravity Wins, Man Continues Drinking", "Hobo Declared Mayor Of Everything He Is Leaning On", "Beer Industry Thanks Hobo For His Service", "Local Man Enjoys Beverage While City Burns", "Man Drinks Through Armed Siege, Declares It A Good Vintage", "Hobo Finds Courage In Bottom Of Bottle, Then Another Bottle", "Residents Shocked: Only One Man Was Having A Good Time"],
	"kamikaze": ["Man Mistakes Bag For Pillow, Pillow Responds", "Suitcase Full Of Surprises, Surprise Is Fire", "Bag Man Achieves Lifelong Dream Of Going Out With A Bang", "Man Opens Bag, Immediately Regrets It", "Bag Contents Not As Advertised", "Courier Delivers Package, Package Delivers Back", "Witnesses: \"He Looked Very Proud, Then Not At All\""],
	"gambler": ["Giant Bets Everything On Red, Lands On Wednesday", "Casino Bans Armoured Man For Excessive Luck, Then Insufficient Luck", "Juggernaut Takes A Gamble, House Wins", "Armoured Maniac Rolls The Dice, Rolls A One", "Lucky Day Ends In Tears For Gambling Giant"],
	"drunk": ["Floor Appears To Be Moving, Floor Denies It", "Man Hugs Wall, Says It Is His Best Friend", "Survivor Dances Like Nobody Is Shooting, Everyone Is Shooting", "Survivor Seen Leaning, Not On Anything", "Walking In A Straight Line No Longer Mandatory, Says Doctor", "Local Man Blames Surgeon For Unusual Gait"],
	"zombie": ["Local Corpse Wants To Speak To The Manager", "Deceased Resumes Duties, Pay Unchanged", "The Dead Are Back And Frankly Seem Fine About It", "The Dead Reportedly Get Up, Complain About The Hours", "Funeral Cancelled Due To Guest Of Honour Leaving", "Corpse Refuses To Stay Down, Union Notified"],
	"smuggler": ["Man Pulls Armoury From Bag Like A Magician, Crowd Wild", "Bag Of Holding Discovered In Back Alley, Insurance Confused", "Customs Baffled By Bag Full Of Guns And Bandages", "Black Market Supplier Opens For Business, Everyone Wins", "Man's Bag Found To Contain Everything He Needed"],
	"door": ["Door Pleads For Mercy, Armoured Man Does Not Knock", "Frame Left Wondering Where It All Went Wrong", "Man Who Has Never Heard Of A Handle Strikes Again", "Door Loses Argument With Armoured Man", "Home Security Industry Shaken By Man Who Ignores Doors", "Landlord Wants To Talk About The Door"],
	"flash": ["Man Sees The Light, Then Sees Nothing Else", "Photographers Flee Scene, Say Flash Was Rude", "Everyone Left With Spots Before Their Eyes And Regrets", "Burglar Alarm Goes Off In Everyone's Face", "Witnesses Report Seeing Absolutely Nothing", "Trap Works Perfectly, Everyone Blind To The Fact"],
	"amputee": ["Man Offered A Hand, Has One Fewer To Take It", "Limb Gone Missing, Search Party Not Optimistic", "Veteran Says He Can Still Win On One Leg, Arm, Or Spite", "Man Down A Limb But Not Out Of The Fight", "Doctors Unsure How He Is Still Running Around", "Veteran Reports It Was Only A Flesh Wound"],
}
const HEAD_GENERAL = [
	"Pigeons Reportedly Unionise After Gunfight, Demand Better Rooftops",
	"Scientist Confirms Floor Is Mostly Floor",
	"Man In Armour Allegedly Fears Stairs, Neighbours Unsurprised",
	"Mayor Declares Today A Day, Unspecified Which",
	"Local Cat Blamed For Everything, Pleads Not Guilty",
	"Tourism Board Embraces Chaos As Selling Point",
	"Anonymous Source Says Bullets Are Expensive, Not Cheap",
	"Study: Running Away Works Until It Does Not",
	"Man Discovers Doors Can Be Opened Instead Of Shot",
	"Bakery Closed, Owner Cites Ongoing Maniac",
	"Street Fight Closes Local Market For The Afternoon",
	"Residents Ask Why Nobody Called The Police, Remember The Police",
	"Councillor: \"The Violence Is Seasonal\"",
	"Armoured Man Seen Near Several Incidents, Say Neighbours",
	"Hunters Unite, Argue About Who Is In Charge",
	"Cleaners Union Demands Danger Pay",
	"Street Reopens After Brief Unscheduled Battle",
]
const HEAD_JUGG_WIPE = [
	"The Juggernaut Leaves No Survivors",
	"Hunting Party Wiped Out By One Man",
	"Total Slaughter As Juggernaut Prevails",
	"Nobody Left To Tell The Tale",
	"Giant Stands Alone Among The Fallen",
	"Hunting Party Becomes Hunted Party",
	"Nobody Told Them It Was A One-Man Job",
]
const HEAD_JUGG_TIME = [  # the clock ran out with the Juggernaut still standing: the survivors win
	"Survivors Hold Out Against Armoured Maniac",
	"Residents Outlast The Juggernaut, Police Arrive Late",
	"Time Runs Out On The Juggernaut",
	"Juggernaut Fails To Finish The Job, Survivors Cheer",
	"Hunters Win By Not Dying For Six Minutes",
	"Armoured Man Runs Out Of Time, Patience",
	"Survivors Hide Well, Giant Seeks Counselling",
]
const HEAD_HUNT_CLEAN = [
	"Juggernaut Felled, Hunters Unharmed",
	"Bloodless Takedown Of Armoured Maniac",
	"Giant Brought Down Without A Scratch On Hunters",
	"Hunters Report: \"We Barely Broke A Sweat\"",
	"Flawless Victory Over The Giant, Cleaners Disappointed",
]
const HEAD_HUNT_COSTLY = [
	"Juggernaut Finally Falls, Hunters Pay In Blood",
	"Giant Brought Down At Terrible Cost",
	"Streets Safe Again, Though Many Did Not Make It",
	"Giant Dead, Hunters Counting Their Own",
	"Victory Tastes Of Smoke And Regret",
]
const HEAD_HUNT_CLUTCH = [
	"Lone Hunter Fells The Juggernaut",
	"Last Man Standing Topples The Giant",
	"One Hunter, One Juggernaut, One Miracle",
	"The Last Survivor Does The Impossible",
	"Final Hunter Standing, Medics Standing Slightly Behind",
]
const HEAD_MUTUAL = [
	"Juggernaut And Hunters Wipe Each Other Out",
	"Everyone Lost, Authorities Confused",
	"Nobody Wins, Everyone Writes A Strongly Worded Letter",
]
const LAST_STAND_GUNS = ["pps", "kedr"]
const LOOT_GUNS = ["kedr", "kiparis", "pps", "suchka", "akms", "aks", "devyatka", "bubenka", "toz", "izh", "revolver", "tt", "aps", "sw", "pb"]  # anything but the Groza (launcher) and explosives
const HUNTER_LOOT_GUNS = ["kedr", "kiparis", "pps", "bubenka", "toz", "izh", "revolver", "tt", "aps", "sw", "pb"]
const LOOT_HEALS = ["bandage", "bandage", "bandage", "medkit", "stimulants"]
var head_armor := 300.0   # his helmet: soaks about eight rounds of headshots before it is gone


# ======================================================================
# Everything below runs on the HOST only. Other players need nothing
# installed: it only uses messages and items the game already has.
# ======================================================================

const PH := GamemodeManager.PHASE
const SPEED_KITS = [0, 7, RAM_KIT]
const SNIPER_KIT = 4
const FIRE_SECONDS = 2.5   # how long a Juggernaut burns before he is put out
const BLAST_RADIUS = 1.0      # metres
const BLAST_DAMAGE = 0.8      # the grenade launcher uses 1.25 at 3 m
const BLAST_ENV = 400.0       # damage to doors and props
const BLAST_PUSH = 2.0        # knockback multiplier (it shoves people as well as props)
const SURGEON_KIT = 6
const DRUNK_PER_HIT = 3.0     # seconds of stagger each hit adds
const DRUNK_MAX = 10.0        # most a survivor can hold at once
const DRUNK_PUSH = 5.0        # strength of the lurches at the worst; it builds with each hit and fades as the time runs out
const DRUNK_FULL = 8.0        # seconds of stagger left at which the lurches are at full strength
const FIRE_KITS = [5]
const KICK_KITS = [7, RAM_KIT]
const TIMED = {  # kit: [seconds between, action]
	2: [30.0, "gas"],    # Fumigator
	11: [10.0, "gamble"], # Gambler
}
const FRENZY_RANGE = 6.0   # metres
const FRENZY_HEAL = 5.0     # HP per second per survivor in reach (up to three)
const KIT_HELMET = {0: 1.6, 12: 0.7}  # the Lumberjack has a thicker helmet
const KIT_TOUGH = {1: 1.2, 0: 1.6, 12: 0.65}  # extra toughness per class: the Bulwark and the Lumberjack
const SPARTAN_STUN = 2.0
const FIRE_PUDDLES = 2   # puddles alight at once
const RAY_SOLID := 1 | 16 | 64 | 128 | 32768 | 65536 | 131072
const ORANGE = Color(1.0, 0.35, 0.0)

const SPARTAN_DAMAGE_BASE = 28.0
const SPARTAN_LAUNCH_BASE = 22.0
var SPARTAN_DAMAGE := 28.0
var SPARTAN_LAUNCH := 22.0
var BASE_RESIST := 10.0   # solo training dummies only
var ARMOR_SCALE := 3.0   # extra for each hunter
var SPEED_PUSH := 0.6    # strength of the speed nudges (Lumberjack, boosts, rage)

var mod: Node
var gm: Node
var hitlog = preload("res://mods/Juggernaut/hitlog.gd").new()
var host_feed = preload("res://mods/Juggernaut/host_feed.gd").new()

var jugg_id := -1
var twin_id := -1          # the second Juggernaut of the Twins class (a survivor swapped to SMOG), or -1
var twin_hel_for = null
var twin_hel_gone := 0.0
var last_jugg := 0
var jugg_kit := -1
var offered: Array = [0, 1, 2, 3]
var last_kit := -1          # the class the Juggernaut had last round: not offered again
# The native menu reports only a slot (0..3). Resolve it against this player's hand.
var personal_cards := true
var personal_check: CheckButton
var personal_round := false
var deal_serial := 0
var deal_pin := -1
var personal_decks := {}
var hands := {}
var hand_keys := {}
var personal_issued := {}
var card_cache := {}
var active_cards := {}
var hunter_offer: Array = []
var last_offered: Array = []         # the four Juggernaut cards of the previous round: none of them come back next round
var hunter_deck: Array = []
var forced_hunter := -1
var admin_hunter: OptionButton
var forced_jugg := 0
var forced_kit := -1
var solo_survivor := false
var game_ended := false
var setup_elapsed := 0.0
var setup_all_ready := 0.0
var setup_ended := false
var helmet_for = null      # the Juggernaut body the helmet was fitted to
var helmet_gone := 0.0     # how long the helmet has been destroyed
var last_stand := false
var round_clock := 0.0   # seconds into the round, counted here in case the game's timer cannot be read

var gimmick_clock := 0.0
var check_clock := 0.0
var started_hunters := 0
var round_ids := []        # every player in the lobby when the round started
var live_clock := 0.0
var comeback_done := false
var jugg_kills := 0
var last_fallen := ""
var slayer := ""
var wins_hunter := 0
var wins_jugg := 0
var zombies: Array = []   # [{"human", "born", "swing", "target"}]
var zombie_clock := 0.0
var boost_time := 0.0
var saw_drop_clock := 0.0   # how long his saw has been lying on the ground
var saw_missing := 0.0      # how long he has had no saw at all (negative = cooling down after a replacement)
var saw_returns := 0        # saws handed back this round
var kick_sound_prev := false
var kick_window := 0.0
var kick_landed := true
var armour_target = null  # host-side ballistic armour, separate from local resistance
var fire_spent: Dictionary = {}
var jugg_spawn = null        # where the Juggernaut starts this round
var jugg_spawn_last = null   # and last round, so it changes
var fire_groups: Array = []   # one array of flames per puddle, oldest first
var fire_clock := 0.0
var blast_seen := {}   # shots already given a blast
var dose_prev := {}   # survivor id -> total limb health last look
var dose_last := {}   # survivor id -> time of last hit counted
var drunk := {}       # survivor id -> seconds of stagger left
var dose_clock := 0.0
var trap_clock := 0.0
var trap_age := {}        # tripwire -> time it was first seen
var news_photos := []     # my own newspaper photos this round
var snap_busy := false
var joke_photos := []     # funny moments: the paper prints the latest of these first
var joke_kinds := {}      # kinds of joke photo already taken this round
var amputee_clock := 0.0
var amputee_done := {}    # human instance id -> the limb he lost this life
var door_clock := 0.0
var door_pos := Vector3.ZERO
var door_hit := {}        # door -> time it was last smashed
var hobo_clock := 0.0
var beer_prev := {}       # beer bottle -> how full it was at the last look
var hobo_heal := 0.0      # blood still owed from drinking (a medkit shot is worth 3)
var hobo_until := {}      # survivor id -> time the drinking speed boost ends
var hobo_pos := {}        # survivor id -> where he was at the last look
var duffel_clock := 0.0
var bag_clock := 0.0
var bag_tries := {}       # bag -> [times it was sent to a hand, time of the last try]
var iron_until := 0.0        # the Gambler's iron skin lasts until this time
var gamble_count := 0     # the last number of the Gambler countdown shown
var duffel_seen := {}     # bags already emptied of cash
var duffel_popped := {}   # bags that have already gone off
var dose_count := 0
var speed_clock := 0.0
var saw_refuels := 0
var saw_clock := 0.0
var frenzy := false   # a survivor is within reach of the Lumberjack
var saw_logged := false
var last_pos := Vector3.ZERO
var news_clock := 0.0
var last_news := -100.0
var banner_on := true
var drought := {}            # player id: rounds since they were last the Juggernaut
const DROUGHT_BONUS = 1.5
var teams_locked := false  # true from the moment teams are picked until the next waiting room

var admin: PanelContainer = null
var admin_target: int = 0
var admin_players: OptionButton = null
var admin_class: OptionButton = null
var admin_banner_check: CheckButton = null


func _log(msg: String) -> void:
	print("[JuggernautMod] " + msg)


func _team_screen() -> void:
	# One big Zelenomash button on the host's screen (other players still see both, see _watch_teams).
	# Applied every frame so nothing can put the SMOG button back.
	var sm = gm.police_join_button
	var bn = gm.bandit_join_button
	if sm and sm.visible:
		sm.visible = false
	if bn:
		bn.visible = true
		bn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if gm.smog_progress_label and gm.smog_progress_label.visible:
		gm.smog_progress_label.visible = false


func _kit_guard() -> void:
	# The game's default kit (a snubnose) is handed out the moment someone spawns and then marks them as
	# "already given a kit", which would skip their real class. Stop that.
	gm.default_kit = null
	if gm.current_phase != PH.SETUP:
		return
	for id in gm.get_all_player_ids():
		if personal_round and id > 0 and not hands.has(id) and not _is_jugg(id) and gm.get_player_stat(id, "team") == HUNTER:
			gm.set_player_stat(id, "kit_index", -1)
			_send_hunter_cards(id)
			Network.send(id, gm, "RPC_toggle_kit_buying", [true])
		if gm.get_player_stat(id, "kit_index") == -1:
			gm.distributed_kit_player_ids.erase(id)


func _ready() -> void:
	host_feed.start(self)
	hitlog.start(self)
	_kit_guard()
	_team_screen()
	# Take over the phase handlers, like the Zombie Mode mod does.
	for sig in [gm.phase_started, gm.phase_ended, gm.team_defeated]:
		for c in sig.get_connections():
			if c.callable.get_object() == gm:
				sig.disconnect(c.callable)
	gm.phase_started.connect(_on_phase_started)
	gm.phase_ended.connect(_on_phase_ended)
	Signalbuffer.human_killed.connect(_on_human_killed)
	_check_kits()
	_load_tweaks()  # also sets the round length and the wins needed
	gm.use_random_spawns = gm.level != null and gm.level.random_spawnpoints.get_child_count() > 0
	gm.kill_rewards = false
	gm.multipliers_enabled = false
	gm.police_armored = true
	gm.police_arrestable = false
	gm.bandit_arrestable = true  # survivors can be cuffed by a handcuff item; a cuffed survivor is out of the round
	Globals.additional_client_permissions = false  # no free item spawns for anybody
	_log("director ready")


func _exit_tree() -> void:
	hitlog.stop()
	host_feed.stop()
	_reset_hp()
	if Signalbuffer.human_killed.is_connected(_on_human_killed):
		Signalbuffer.human_killed.disconnect(_on_human_killed)


# No pre-round countdown: once every player has picked a class (and a few seconds have passed) the round starts. The 60 second setup length is only a safety net for anyone
# who never picks.
func _watch_setup(delta: float) -> void:
	if gm.current_phase != PH.SETUP:
		setup_elapsed = 0.0
		setup_all_ready = 0.0
		return
	setup_elapsed += delta
	if setup_elapsed < 3.0 or setup_ended:
		return
	var waiting := false
	for id in gm.get_all_player_ids():
		var team = gm.get_player_stat(id, "team")
		if (team == HUNTER or team == JUGG) and int(gm.get_player_stat(id, "kit_index")) == -1:
			waiting = true
			break
	if waiting:
		setup_all_ready = 0.0
		return
	setup_all_ready += delta
	if ready_wait > 0.0 and setup_all_ready >= ready_wait:
		setup_ended = true
		Network.send(0, gm, "RPC_premature_end_phase", [])


# ---------------------------------------------------------------- helpers

func _magazines(weapon_id: String, count: int) -> Array:
	var mags := []
	if weapon_id.is_empty() or count <= 0:
		return mags
	var item = Globals.object_list[weapon_id].instantiate()
	if item is Weapon and item.valid_magazine_ids.size() > 0:
		for i in count:
			mags.append(item.valid_magazine_ids[0])
	item.free()
	return mags


const SURVIVOR_SPARE = 2        # spare magazines for a survivor's main gun; shotgun, rifle and SMG classes list 1
const SURVIVOR_SPARE_SIDE = 2   # and for the sidearm
func _loadout(kit: Array, is_jugg: bool) -> Dictionary:
	var spare: int = 10 if is_jugg else (int(kit[5]) if kit.size() > 5 else SURVIVOR_SPARE)  # a survivor kit may list its own spare mags
	return {0: [kit[2], kit[3]], 1: _magazines(kit[2], spare),
		2: _magazines(kit[3], 4 if is_jugg else SURVIVOR_SPARE_SIDE), 3: kit[4].duplicate()}


# Stock loadout slot 0 stows both tanks on the belt. Slot -1 picks a free hand.
# Only ask for the second tank after the first attachment is visible on the host.
var propane_issued := {}
var propane_round := 0

func _propane_issue(h: Human) -> void:
	if not Network.is_host or game_ended or not is_instance_valid(gm) or gm.current_phase != PH.INGAME:
		return
	if not is_instance_valid(h) or not h.alive or h.team != HUNTER or h.id <= 0 or _is_jugg(h.id):
		return
	if propane_issued.has(h.id) or _kit_name(h) != "Double Propane":
		return
	if not is_instance_valid(h.armL_manager) or not is_instance_valid(h.armR_manager):
		return
	if h.armL_manager.attached_item or h.armR_manager.attached_item:
		return
	var epoch := propane_round
	var owner_id: int = h.id
	propane_issued[owner_id] = true
	Globals.spawn_and_equip_object("propane_tank", owner_id, h.get_path(), -1)
	for step in 31:
		if step > 0:
			await get_tree().create_timer(0.1).timeout
		if epoch != propane_round or not Network.is_host or game_ended or not is_instance_valid(gm) or gm.current_phase != PH.INGAME:
			return
		if not is_instance_valid(h) or not h.is_inside_tree() or not h.alive or h.id != owner_id or h.team != HUNTER or _is_jugg(owner_id):
			return
		var left = h.armL_manager.attached_item
		var right = h.armR_manager.attached_item
		if left and right:
			return
		var first = left if left else right
		if first:
			if first.id == "propane_tank" and _kit_name(h) == "Double Propane":
				Globals.spawn_and_equip_object("propane_tank", owner_id, h.get_path(), -1)
			return
	_log("Double Propane: first hand not confirmed for %s" % owner_id)


func _give(human: Human, item_id: String) -> void:
	# the duffel bag is too big to stow, so it goes straight into his hand (slot -1 = free hand)
	var slot := -1 if item_id == "duffel_bag" else 0
	Globals.spawn_and_equip_object(item_id, human.id, human.get_path(), slot)


func _news_text(text: String, team: int = 0) -> void:
	gm.context_menu.add_announcement_to_queue(text, team)


func _name_of(id: int) -> String:
	return Globals.get_displayname_by_id(id)


func _ray(from: Vector3, to: Vector3, mask: int, exclude: Array) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(from, to, mask, exclude)
	return get_viewport().world_3d.direct_space_state.intersect_ray(q)


func _bone_rids(h: Human) -> Array:
	var out := []
	for bone in h.bones.get_children():
		if bone is CollisionObject3D:
			out.append(bone.get_rid())
	return out


# ---------------------------------------------------------------- lobby / teams

func _is_jugg(id: int) -> bool:   # the Juggernaut, or the second one of the Twins
	return id == jugg_id or (twin_id >= 0 and id == twin_id)


# Other players still see both team buttons. If one picks SMOG, put them back with the hunters.
func _watch_teams() -> void:
	# Between rounds nobody may be SMOG. Once the teams are picked, only the Juggernaut may be.
	# (A player who clicked SMOG during the round used to stay SMOG and came back as a second officer.)
	var allowed: int = jugg_id if teams_locked else -2
	var in_round: bool = gm.current_phase == PH.SETUP or gm.current_phase == PH.INGAME
	var ids: Array = gm.get_all_player_ids()
	for id in ids:
		if gm.get_player_stat(id, "team") != JUGG or id == allowed or (twin_id >= 0 and id == twin_id):
			continue
		gm.set_player_stat(id, "team", HUNTER)
		Network.send(id, gm, "RPC_update_joined_team", [HUNTER])
		gm.update_team_member_lists()
		_log("%s tried to join SMOG and was put back with the survivors" % _name_of(id))
		var human = Globals.get_human_by_id(id)
		if gm.current_phase == PH.SETUP and human and human.team == JUGG:
			gm.respawn_player(id, _camp_spawns(1).slice(0, 1))  # already spawned as an officer: respawn as a survivor
	# Correct a team selection in place. Never replace a live or fallen boss.
	if teams_locked and in_round:
		for id in [jugg_id, twin_id]:
			if id > 0 and ids.has(id) and gm.get_player_stat(id, "team") != JUGG:
				gm.set_player_stat(id, "team", JUGG)
				Network.send(id, gm, "RPC_update_joined_team", [JUGG])
				gm.update_team_member_lists()


# The longer a player has gone without being the Juggernaut, the likelier they are to be picked.
# Each round missed adds 1.5 to their weight (a player who has never waited has a weight of 1).
func _weighted_pick(pool: Array) -> int:
	var total := 0.0
	var weights := []
	for id in pool:
		var w: float = 1.0 + DROUGHT_BONUS * int(drought.get(id, 0))
		weights.append(w)
		total += w
	var roll: float = randf() * total
	var chosen: int = pool[0]
	for i in pool.size():
		roll -= weights[i]
		if roll <= 0.0:
			chosen = pool[i]
			break
	var shown := []
	for i in pool.size():
		shown.append("%s: %d rounds, %.0f%%" % [_name_of(pool[i]), int(drought.get(pool[i], 0)), 100.0 * weights[i] / total])
	_log("Juggernaut odds: " + ", ".join(shown))
	return chosen


func _rotation_pick(players: Array) -> int:
	if players.has(forced_jugg):
		return forced_jugg
	var mode := int(_tweak_value("rotation"))
	var pool := players.duplicate()
	if mode != 0 and pool.size() > 1:
		pool.erase(last_jugg)
	if mode == 1:
		return _weighted_pick(pool)
	if mode == 2:
		var longest := -1
		var waiting := []
		for id in pool:
			var age := int(drought.get(id, 0))
			if age > longest:
				longest = age
				waiting.clear()
			if age == longest:
				waiting.append(id)
		return waiting.pick_random()
	return pool.pick_random()


func _pick_teams() -> void:
	twin_id = -1
	teams_locked = true  # the phase change lands a frame later; _watch_teams must not undo the pick
	var players := []
	for id in gm.get_all_player_ids():
		var team = gm.get_player_stat(id, "team")
		if team == HUNTER or team == JUGG:
			players.append(id)
	if players.is_empty():
		jugg_id = -1
		Globals.send_system_message(0, "Nobody joined Zelenomash, so there is no Juggernaut. Join the team, then start the round.")
		return
	if solo_survivor:
		jugg_id = -1
		for id in players:
			gm.set_player_stat(id, "team", HUNTER)
			Network.send(id, gm, "RPC_update_joined_team", [HUNTER])
		gm.update_team_member_lists()
		Globals.send_system_message(0, "SOLO TEST: you are a survivor. The Juggernaut is a dummy.")
		return
	jugg_id = _rotation_pick(players)
	forced_jugg = 0
	last_jugg = jugg_id
	for id in players:  # keep count of who has been waiting
		drought[id] = 0 if id == jugg_id else int(drought.get(id, 0)) + 1
	for id in players:
		var team = JUGG if id == jugg_id else HUNTER
		gm.set_player_stat(id, "team", team)
		Network.send(id, gm, "RPC_update_joined_team", [team])
	gm.update_team_member_lists()
	Globals.send_system_message(0, "%s is the Juggernaut!" % _name_of(jugg_id))


# Class cards (the game's own kit screen). There is no shop, so everybody starts with no cash.
# Each hunter has a private hand by default. Classic and weighted draws both support shared mode.
# An optional host pick occupies one slot, never a forced kit for every player.
# Stable English names also identify special abilities. Translate only the displayed description.
const CLASS_RU := {
	"Scout": "Скорострельный «Кедр» и лёгкое снаряжение.",
	"Sheriff": "Револьвер и доска.",
	"Medic": "Пистолет, два стимулятора и полный набор медикаментов.",
	"Handyman": "Гвоздомёт и два бинта. Ремонт по заявкам.",
	"Hunter": "Охотничья винтовка с ручной перезарядкой. Запасной магазин один — целься точнее.",
	"Arsonist": "Пистолет АПС и коктейль Молотова.",
	"Gunslinger": "Два револьвера и по два комплекта запасных патронов к каждому.",
	"Brawler": "Короткоствольный револьвер, два бинта и стимулятор.",
	"Patrolman": "Пистолет Макарова и бинт.",
	"Vagabond": "Револьвер S&W и стимулятор.",
	"Farmer": "Дробовик ТОЗ. Два выстрела, а дальше только молиться.",
	"Journalist": "Короткоствольный револьвер и камера. В погоне за сюжетом.",
	"Plumber": "Револьвер S&W и бинт.",
	"Kamikaze": "Вместо оружия — сумка. Открой и беги.",
	"Enforcer": "Пистолет Макарова и полицейский щит.",
	"Loudmouth": "ПМ и мегафон, чтобы действовать джаггернауту на нервы.",
	"Vape Addict": "ПБ и четыре дымовые гранаты.",
	"Hobo": "Короткий револьвер и ящик пива. Пиво лечит и ускоряет.",
	"Smuggler": "Револьвер и сумка. Открой её, чтобы получить оружие и два лечебных предмета.",
	"Trapper": "Пистолет и светошумовая растяжка. Ставь её низко поперёк прохода.",
	"Amputee": "Одна нога и дробовик ТОЗ. Хромает, но продолжает бой.",
	"Tracker": "ПБ и дымовая граната. Каждые 8 с узнаёшь расстояние до ближайшего босса.",
	"Analyst": "ТТ и камера. Каждые 8 с видишь запас HP ближайшего босса.",
	"Paramedic": "Щит, две аптечки и стимулятор. Без оружия.",
	"Smokejumper": "АПС, противогаз и две дымовые гранаты. Прикрой отход.",
	"Breacher": "Помповый дробовик и светошумовая граната. Врывайся первым.",
	"Riot Cop": "Щит, короткий револьвер и светошумовая граната. Удерживай узкий проход.",
	"Saboteur": "ПБ, заряд и детонатор. Устрой засаду.",
	"Hazmat": "Противогаз, слезоточивый газ и пистолет. Перекрой коридор.",
	"Duelist": "ТТ и револьвер. Меняй оружие вместо перезарядки.",
	"Carpenter": "Гвоздомёт и две доски для баррикад.",
	"Ranger": "Охотничья винтовка и дымовая граната. Выстрелил — смени позицию.",
	"Rescuer": "«Кедр», аптечка и дымовая граната. Вытащи товарища из-под огня.",
	"Watchman": "S&W и светошумовая граната. Раз в 8 с получаешь предупреждение, если босс в радиусе 18 м.",
	"Spotter": "ПМ и камера. Раз в 8 с узнаёшь HP и дистанцию до босса в радиусе 25 м.",
	"Lookout": "Короткий револьвер и противогаз. Раз в 8 с узнаёшь, выше или ниже тебя босс.",
	"Profiler": "ПБ и камера. Каждые 8 с проверяешь состояние шлема и щита босса.",
	"Pathfinder": "ППН, светошумовая и дымовая гранаты. Веди отряд вперёд.",
	"Night Courier": "ПБ и стимулятор. Перебегай от одной дымовой завесы к другой.",
	"Bushwhacker": "Противогаз и дробовик. Пережди газ в засаде.",
	"Pointman": "«Кипарис» и одна светошумовая граната. Налегке идёшь первым.",
	"Reservist": "ППС и два бинта. Держи проход под прицелом.",
	"Outrider": "«Кипарис» и дымовая граната, чтобы оторваться от погони.",
	"Militiaman": "ППС-43 и один запасной магазин. Без пистолета.",
	"Locksmith": "Помповый дробовик и стимулятор.",
	"Poacher": "Охотничья винтовка и карманный револьвер для ближнего боя.",
	"Stormtrooper": "«Сайга» и один запасной магазин. Без гранат.",
	"Rail Guard": "Двустволка, ТТ и светошумовая граната. Удерживай лестницу.",
	"Plainclothes": "АПС с двумя запасными магазинами.",
	"Pursuer": "«Кедр» и стимулятор для боя на ходу.",
	"Field Nurse": "Карманный револьвер и две аптечки. Лечи под прикрытием дыма.",
	"Trauma Tech": "Две аптечки и два бинта. Без оружия.",
	"Pharmacist": "ПМ и три стимулятора. Поделись с товарищами.",
	"Lifeguard": "S&W, светошумовая граната и медикаменты. Расчисти путь для отхода.",
	"Red Cross": "Медик в противогазе с ПБ и двумя бинтами.",
	"Supply Clerk": "Запасные магазины для ПМ, «Кедра» и АПС, а также аптечка.",
	"Ammo Runner": "«Кедр» с запасом патронов и магазины для «Кипариса» и ППС.",
	"Quartermaster": "Револьвер и запас патронов для охотничьей винтовки, ИЖ и ТОЗ.",
	"Stretcher Bearer": "ПМ, две дымовые гранаты и медикаменты.",
	"Fire Marshal": "Дробовик, противогаз и медикаменты. Лечи под дымовой завесой.",
	"Grenadier": "ТТ и одна осколочная граната. Дождись, пока союзники отойдут.",
	"Firestarter": "Карманный револьвер, огонь и дым. Отрежь путь противнику.",
	"Disruptor": "Две светошумовые гранаты и дымовая. Ослепи босса и смени позицию.",
	"Fog Machine": "ПБ и три дымовые гранаты. Спрячь в дыму всю команду.",
	"Gas Warden": "Противогаз и две газовые гранаты. Без оружия.",
	"Firebug": "ТТ и две зажигательные бутылки. Перекрой два прохода.",
	"Diversionist": "Подними шум, ослепи врага в дверях и скройся в дыму.",
	"Tunnel Rat": "Двустволка и газ для тесных помещений.",
	"Flash Courier": "Короткий револьвер, две светошумовые гранаты и стимулятор.",
	"Demolition Crew": "ПМ, заряд, детонатор и дымовая граната.",
	"Shield Medic": "ПМ, щит и аптечка. Прикрой товарища.",
	"Vanguard": "Щит и ТТ. Перед штурмом брось светошумовую гранату.",
	"Gladiator": "Револьвер S&W, щит и стимулятор для рывка.",
	"Wall": "Щит, противогаз и S&W. Держи позицию даже в газу.",
	"Escort": "ПБ и щит. Проведи товарища сквозь дым.",
	"Foreman": "Гвоздомёт, три доски и бинт.",
	"Boarding Crew": "Гвоздомёт и доски. Светошумовая граната даст время на постройку.",
	"Caretaker": "ПМ, доска и аптечка. Охраняй баррикаду.",
	"Gatekeeper": "Дробовик и доска. Защищай один вход.",
	"Site Guard": "Карманный револьвер, гвоздомёт и доска. Строй под прикрытием дыма.",
	"Wrecker": "Двустволка и два стимулятора для быстрого прорыва.",
	"Fencer": "ТТ, светошумовая граната и стимулятор. Не останавливайся.",
	"Pit Fighter": "Револьвер S&W, аптечка и стимулятор.",
	"Machinist": "Гвоздомёт, дымовая граната и бинт.",
	"Woodcutter": "Револьвер и стимулятор. Пилу не выдали.",
	"Street Racer": "Короткий револьвер и два стимулятора. Уходи от погони под дымовой завесой.",
	"Back Alley": "ПБ, дымовая и светошумовая гранаты. Исчезай быстро.",
	"Bailiff": "ТТ, стимулятор и бинт.",
	"Heavy Hitter": "Помповый дробовик, противогаз и слезоточивый газ.",
	"Sprinter": "ПБ, три стимулятора и дымовая граната.",
	"War Reporter": "Сними бой на камеру, объяви об этом в мегафон и достань револьвер.",
	"Party Crasher": "Короткий револьвер, две бутылки пива и светошумовая граната.",
	"Paparazzi": "Камера, короткий револьвер и две очень яркие вспышки.",
	"Bartender": "S&W, две бутылки пива и бинт.",
	"Town Crier": "ПМ, щит и мегафон. Сделай так, чтобы тебя заметили первым.",
	"Twin Fangs": "Два пистолета, противогаз, дымовая граната и стимулятор.",
	"Magician": "Револьвер, две дымовые завесы и фокус с исчезновением.",
	"Office Hero": "Короткий револьвер, аптечка и светошумовая граната. Спаси коллегу.",
	"Cowboy": "Два разных револьвера и два бинта. Без дыма.",
	"Last Witness": "Охотничья винтовка, камера и мегафон. Следи за крышами.",
	"Lag Detector": "С пингом всё хорошо. С боссом — нет. Дистанция до него обновляется раз в 8 с.",
	"Accountant": "Проверяй HP и щит босса каждые 8 с. Возвратов нет.",
	"Angry Landlord": "Пора платить за квартиру. Постучи помповым дробовиком.",
	"Budget Ninja": "АПС и весь бюджет на дымовые гранаты.",
	"Dental Plan": "Сначала S&W. Про страховку на зубы спросишь потом.",
	"Wedding Guest": "Две бутылки пива, камера и дробовик. Лови букет.",
	"Tech Support": "А вы пробовали выключить джаггернаута и включить снова?",
	"Door Salesman": "Три доски и гвоздомёт. Нет клиентов? Заколоти кому-нибудь дверь.",
	"Mall Cop": "Щит и мегафон. Для серьёзных переговоров — маленький пистолет.",
	"Speed Demons Anonymous": "Четыре стимулятора, один короткий револьвер. Ни одного посещённого собрания.",
	"Family Doctor": "Один дробовик и три аптечки на случай, если диагноз неверный.",
	"Street DJ": "Две светошумовые гранаты и мегафон. Заявки не принимаю.",
	"Intern": "Принёс весь медицинский шкаф. Оружие забыл.",
	"Birthday Clown": "Задувай свечи с безопасного расстояния.",
	"Pest Control": "Противогаз, две газовые гранаты и крошечный пистолет-пулемёт.",
	"Grandpa": "Винтовка старше тебя. Пиво тоже.",
	"Unpaid Actor": "Сними трюк на камеру. Не забудь детонатор.",
	"Fitness Coach": "Револьвер, два стимулятора и мегафон для мотивации.",
	"Night Shift": "«Кедр», противогаз, пиво и очень короткий перерыв.",
	"Kitchen Disaster": "Две зажигательные бутылки. Одна аптечка. Что-то не сходится.",
	"Pogo Pirate": "Одна нога. В движении раз в 5 с прыгаешь вперёд.",
	"Jack in the Box": "Присядь на 1 с и встань, чтобы взлететь. Перезарядка: 7 с.",
	"Narcoleptic": "Стой без движения 6 с — уснёшь на 1,2 с. Не останавливайся.",
	"Butterfingers": "Когда запас крови впервые упадёт ниже 60, выронишь всё из рук.",
	"Panic Spring": "Если босс ближе 6 м, тебя отбрасывает от него. Перезарядка: 12 с.",
	"Boss Magnet": "Босс притягивает тебя с расстояния 4–10 м. Срабатывает раз в 14 с.",
	"Bad Brakes": "Пробеги 1 с и резко остановись. По инерции проскользишь дальше.",
	"Human Airbag": "При быстром падении тебя подбрасывает вверх. Это не парашют.",
	"Loose Pockets": "Потеряешь 5 ед. крови за один такт — выпадет бинт. Всего три бинта.",
	"Squat Doctor": "Если ранен, три приседания дают эффект аптечки. Три применения.",
	"Hiccups": "Каждые 11 с из-за икоты подпрыгиваешь вверх и вбок.",
	"Crouch Rocket": "Присядь на 2 с для зарядки. Встань и беги, чтобы совершить рывок.",
	"Drama Queen": "Когда босс впервые окажется в пределах 5 м, упадёшь в обморок, а затем отскочишь.",
	"Organ Donor": "После смерти оставляешь команде аптечку и стимулятор.",
	"Smoke Will": "В момент смерти срабатывает дымовая граната.",
	"Marathon Man": "За каждые 35 м бега выпадает стимулятор. Не более двух за жизнь.",
	"Double Propane": "В начале боя в каждой руке по баллону пропана. Без оружия.",
	"The Lumberjack": "Бензопила с бесконечным топливом и высокая скорость. Вблизи охотников лечишься и получаешь меньше урона.",
	"The Bulwark": "РПД с барабаном. Получаешь меньше урона и вышибаешь двери.",
	"The Fumigator": "ПП «Кипарис». Если охотники рядом, раз в 30 с выпускаешь облако газа.",
	"The Butcher": "Помповый дробовик. Убийство лечит, перезаряжает оружие и ускоряет тебя.",
	"The Marksman": "Охотничья винтовка с оптикой. Каждое попадание вызывает небольшой взрыв.",
	"The Pyromaniac": "Двустволка. Каждый выстрел оставляет на земле огонь.",
	"The Surgeon": "ПП «Кипарис». При попадании охотника начинает шатать, как пьяного.",
	"The Spartan": "Штык, двустволка и щит. Удар ногой отбрасывает и оглушает врагов.",
	"The Gravedigger": "«Девятка» и пистолет. Убитые тобой охотники восстают в виде зомби.",
	"The Demolisher": "«Гроза» с подствольником и четыре осколочные гранаты. Выкури врагов из укрытия.",
	"The Terminator": "Пистолет-пулемёт, обрез и один РПГ (выдерни чеку). Убийство перезаряжает оружие.",
	"The Gambler": "ПП «Кедр» и рулетка. Каждые 10 с получаешь случайный бонус.",
	"The Twins": "По «Кедру» на каждого. Случайный охотник переходит в SMOG и становится вторым боссом с 200 HP.",
	"The Executioner": "СВД. Попадание мгновенно убивает, отрывает конечности и отбрасывает тело.",
	"The Ram": "Кувалда. Беги, вышибай двери и отправляй охотников в полёт ударом ноги.",
	"The Sentinel": "РПК. После 6 с без урона следующий удар наносит на 80% меньше урона.",
	"The Phoenix": "«Сайга». Раз за раунд вместо смертельной потери HP у тебя остаётся 15% здоровья.",
	"The Mender": "ППН. После 5 с без урона восстанавливаешь 8 HP/с. Запас лечения — 200 HP.",
	"The Sapper": "АКМС. Гранаты и огонь наносят на 75% меньше урона запасу HP босса.",
	"The Wraith": "ПБ и клинок. Каждые 12 с на 3 с получаешь ускорение и вдвое меньше урона.",
	"The Hound": "«Сучка». Раз в 8 с находишь ближайшего охотника. Если он в пределах 12 м, ускоряешься.",
	"The Collector": "АКС. За каждое убийство получаешь 40 ед. щита. Максимум — 120.",
	"The Vampire": "ПБ и штык. Лечишься на 25% отнятой крови. Каждые 24 с на 6 с доля растёт до 50%. Лимит — 300 HP.",
	"The Smoke Artist": "«Кипарис». Каждые 18 с скрываешься в дыму и ускоряешься на 4 с.",
	"The Pub Owner": "Дробовик и разбитая бутылка. Каждые 22 с роняешь две бутылки пива и ускоряешься на 5 с.",
	"The Pinata": "РПК. При 75%, 50% и 25% HP роняешь медикаменты и ускоряешься на 3 с.",
	"The Rewinder": "АС «Вал». Через 12 с запоминаешь запас HP, ещё через 6 с возвращаешь до 80 потерянных HP. Цикл повторяется.",
	"The Traffic Cop": "АКС и дубинка. Через 8 с включается светофор: красный — вдвое меньше урона, зелёный — ускорение. По 4 с.",
	"The Taxman": "«Сайга» и револьвер. 25% отнятой крови превращается в щит. Максимум — 100.",
	"The Berserker": "АКМС и молоток. Один раз при 30% HP на 10 с получаешь ускорение и на 40% меньше урона.",
	"The Bad Santa": "РПД. Каждые 20 с — помощь всем, дым или ускорение на 6 с. Дважды подряд одно и то же не выпадает.",
	"The Inspector": "ПП-90 и кое-что вместо планшета. Каждый пятый удар не наносит урона.",
	"The Combo King": "«Сучка». Убийства с интервалом до 10 с лечат на 20, 40, затем 60 HP. Серия даёт ускорение.",
	"The DJ": "ППС и мегафон. Каждые 12 с басы дают 50 ед. временного щита и ускорение на 3 с."
}


func _class_description(kit: Array) -> String:
	return CLASS_RU[kit[0]] + "\n" + kit[1]


# The catalog uses the existing hunter indices. Gear and role names stay untouched.
const TIER_NAMES := ["Common", "Uncommon", "Rare", "Epic", "Legendary"]
const TIER_COLORS := [Color("d9dde4"), Color("81e395"), Color("77bcff"), Color("d0a0ff"), Color("ffd260")]
const HUNTER_RARITY := [
	0, 0, 0, 0, 0, 0, 0, 0, 0, 0,  # 001-010
	0, 0, 0, 2, 0, 0, 1, 4, 2, 2,  # 011-020
	2, 1, 3, 2, 1, 1, 1, 2, 0, 1,  # 021-030
	1, 1, 1, 2, 3, 2, 3, 1, 0, 0,  # 031-040
	1, 0, 1, 0, 0, 2, 3, 1, 0, 0,  # 041-050
	0, 0, 0, 1, 1, 1, 1, 2, 0, 1,  # 051-060
	2, 1, 1, 1, 2, 1, 0, 0, 1, 3,  # 061-070
	2, 1, 1, 1, 0, 1, 1, 0, 0, 2,  # 071-080
	0, 0, 0, 0, 0, 0, 0, 0, 2, 1,  # 081-090
	0, 0, 0, 0, 0, 3, 1, 0, 2, 1,  # 091-100
	2, 3, 2, 0, 0, 0, 0, 0, 1, 2,  # 101-110
	3, 0, 0, 3, 2, 0, 3, 0, 1, 3,  # 111-120
	3, 4, 2, 2, 3, 3, 2, 4, 2, 4,  # 121-130
	2, 4, 3, 4, 4, 3, 4,  # 131-137
]
# Relative frequencies per unpinned slot. Preset zero is the legacy deck.
const TIER_WEIGHTS := [[], [50, 28, 15, 6, 1], [46, 27, 17, 8, 2], [42, 25, 18, 11, 4]]
var tier_rng := RandomNumberGenerator.new()
var tier_bags := [[], [], [], [], []]
var last_deal_mode := -1


func _tier_roll(mode: int, ticket: int) -> int:
	for tier in TIER_NAMES.size():
		ticket -= int(TIER_WEIGHTS[mode][tier])
		if ticket < 0:
			return tier
	push_error("[JuggernautMod] Invalid rarity ticket or weights")
	return 0


func _tier_card(tier: int, blocked: Array, bags: Array = []) -> int:
	# Each tier has at least eight cards. The previous hand + three slots block at most seven.
	var bag: Array = tier_bags[tier] if bags.is_empty() else bags[tier]
	var eligible: Array = []
	for id in bag:
		if not blocked.has(id):
			eligible.append(id)
	if eligible.is_empty():
		bag.clear()
		for id in HUNTER_RARITY.size():
			if HUNTER_RARITY[id] == tier:
				bag.append(id)
				if not blocked.has(id):
					eligible.append(id)
	var pick := int(eligible[tier_rng.randi_range(0, eligible.size() - 1)])
	bag.erase(pick)
	return pick


func _draw_hunter_cards() -> Array:
	var mode := int(_tweak_value("rarity"))
	if mode != last_deal_mode:
		hunter_deck.clear()
		for bag in tier_bags:
			bag.clear()
		last_deal_mode = mode
	return _draw_hand(hunter_deck, tier_bags, hunter_offer, mode, _take_pin())


func _take_pin() -> int:
	var pin := forced_hunter
	forced_hunter = -1
	if is_instance_valid(admin_hunter):
		admin_hunter.select(0)
	return pin


func _draw_hand(deck: Array, bags: Array, previous: Array, mode: int, pin: int) -> Array:
	var draw := []
	var fresh := deck.is_empty()
	if pin >= 0 and pin < HUNTER_KITS.size():
		draw.append(pin)
		deck.erase(pin)
		if mode != 0:
			bags[HUNTER_RARITY[pin]].erase(pin)
	if mode != 0:
		while draw.size() < 4:
			var tier := _tier_roll(mode, tier_rng.randi_range(0, 99))
			draw.append(_tier_card(tier, previous + draw, bags))
		return draw
	while draw.size() < 4:
		if deck.is_empty():
			deck.append_array(range(HUNTER_KITS.size()))
			deck.shuffle()
			if fresh and not draw.is_empty():
				deck.erase(draw[0])
			# Cards just seen go to the far end of the new deck, not into this hand.
			for id in previous + draw:
				if deck.has(id):
					deck.erase(id)
					deck.push_front(id)
		draw.append(deck.pop_back())
	return draw


func _start_deal(ids: Array) -> void:
	deal_serial += 1
	hands.clear()
	hand_keys.clear()
	personal_issued.clear()
	active_cards.clear()
	if personal_cards != personal_round:
		hunter_deck.clear()
		tier_bags = [[], [], [], [], []]
		hunter_offer = []
		personal_decks.clear()
	personal_round = personal_cards
	if not personal_round:
		hunter_offer = _draw_hunter_cards()
		return
	last_deal_mode = int(_tweak_value("rarity"))
	deal_pin = _take_pin()
	for id in personal_decks.keys():
		if not ids.has(id):
			personal_decks.erase(id)
	for id in ids:
		if id > 0 and gm.get_player_stat(id, "team") == HUNTER:
			_personal_hand(id)


func _hand_key(cards: Array) -> String:
	var sorted := cards.duplicate()
	sorted.sort()
	return str(sorted)


func _personal_hand(id: int) -> Array:
	if hands.has(id):
		return hands[id]
	var state: Dictionary = personal_decks.get(id, {})
	if state.is_empty() or state.mode != last_deal_mode:
		state = {"mode": last_deal_mode, "deck": [], "bags": [[], [], [], [], []], "previous": state.get("previous", [])}
		personal_decks[id] = state
	var cards := _draw_hand(state.deck, state.bags, state.previous, last_deal_mode, deal_pin)
	# Don't mistake a different ordering of the same four cards for a different offer.
	if hand_keys.has(_hand_key(cards)):
		var old: int = cards[3]
		var candidates: Array = state.deck if last_deal_mode == 0 else range(HUNTER_KITS.size())
		var safe := []
		for other in candidates:
			if cards.has(other) or state.previous.has(other):
				continue
			if not hand_keys.has(_hand_key([cards[0], cards[1], cards[2], other])):
				safe.append(other)
		if not safe.is_empty():
			var same := []
			for other in safe:
				if HUNTER_RARITY[other] == HUNTER_RARITY[old]:
					same.append(other)
			var replacement: int = same.pick_random() if not same.is_empty() else safe.pick_random()
			if last_deal_mode == 0:
				state.deck.erase(replacement)
				state.deck.push_front(old)
			else:
				state.bags[HUNTER_RARITY[old]].append(old)
				state.bags[HUNTER_RARITY[replacement]].erase(replacement)
			cards[3] = replacement
	state.previous = cards.duplicate()
	hands[id] = cards
	hand_keys[_hand_key(cards)] = true
	for idx in cards:
		active_cards[idx] = true
	return cards


func _hunter_index(id: int) -> int:
	if id <= 0 or _is_jugg(id):
		return -1
	if personal_round and personal_issued.has(id):
		return int(personal_issued[id])
	var hand: Array = hands.get(id, []) if personal_round else hunter_offer
	if hand.is_empty():
		return -1
	var slot := int(gm.get_player_stat(id, "kit_index"))
	return int(hand[slot]) if slot >= 0 and slot < hand.size() else -1


func _hunter_loadout(index: int) -> Dictionary:
	# Discover valid magazines once per class, not once per player on every deal.
	if not card_cache.has(index):
		card_cache[index] = _loadout(HUNTER_KITS[index], false)
	return card_cache[index].duplicate(true)


func _send_hunter_cards(id: int) -> void:
	var hand: Array = _personal_hand(id) if personal_round else hunter_offer
	for slot in 4:
		var index: int = hand[slot]
		var kit: Array = HUNTER_KITS[index]
		var description := _class_description(kit)
		var tint := Color.KHAKI
		if last_deal_mode > 0:
			var tier := int(HUNTER_RARITY[index])
			description = "[%s] %s" % [TIER_NAMES[tier], description]
			tint = TIER_COLORS[tier]
		Network.send(id, gm, "RPC_set_kit_listing", [slot, _hunter_loadout(index), kit[0], description, tint])


func _issue_hunter(h: Human) -> bool:
	if not Network.is_host or not is_instance_valid(h) or not h.alive or h.team != HUNTER or h.id <= 0 or _is_jugg(h.id):
		return false
	if not personal_round or personal_issued.has(h.id) or gm.get_player_stat(h.id, "team") != HUNTER:
		return false
	var index := _hunter_index(h.id)
	if index < 0:
		return false
	var slot := int(gm.get_player_stat(h.id, "kit_index"))
	var saved = gm.loadouts[slot]
	# Native distribution reads the slot synchronously. Never yield with a private kit installed.
	personal_issued[h.id] = index
	gm.distributed_kit_player_ids.erase(h.id)
	gm.loadouts[slot] = [_hunter_loadout(index), saved[1]]
	gm.distribute_kit(h)
	gm.loadouts[slot] = saved
	if not gm.distributed_kit_player_ids.has(h.id):
		personal_issued.erase(h.id)
		return false
	return true


func _issue_round() -> void:
	if not personal_round:
		gm.distribute_kits()
		return
	for id in gm.get_all_player_ids():
		if id <= 0 or id == twin_id:
			continue
		var h = Globals.get_human_by_id(id)
		if id == jugg_id:
			if is_instance_valid(h) and h.alive and h.team == JUGG:
				gm.distribute_kit(h)
		elif gm.get_player_stat(id, "team") == HUNTER:
			_personal_hand(id)
			if not _issue_hunter(h):
				_give_kit_later(id)


func _setup_round_ui() -> void:
	var order := range(JUGG_KITS.size())
	order.shuffle()
	if order.size() > 4:
		order.erase(last_kit)  # never the same class twice in a row
	offered = order.slice(0, 4)
	for t in 10:   # never the same four cards two rounds running (any single card may come back)
		var a: Array = offered.duplicate()
		a.sort()
		if a != last_offered:
			break
		order.shuffle()
		offered = order.slice(0, 4)
	if forced_kit >= 0:
		offered.erase(forced_kit)
		offered = [forced_kit] + offered.slice(0, 3)
	var ids: Array = gm.get_all_player_ids()
	_start_deal(ids)
	last_offered = offered.duplicate()
	last_offered.sort()
	gm.distributed_kit_player_ids.clear()
	for i in 4:
		var jk: Array = JUGG_KITS[offered[i]]
		var jl := _loadout(jk, true)
		# No shared hunter loadout in Personal. The native boss half always stays intact.
		var hl: Dictionary = {0: ["", ""], 1: [], 2: [], 3: []} if personal_round else _hunter_loadout(hunter_offer[i])
		gm.loadouts[i] = [hl, jl]
		for id in ids:
			if gm.get_player_stat(id, "team") == JUGG:
				Network.send(id, gm, "RPC_set_kit_listing", [i, jl, jk[0], _class_description(jk), Color.ORANGE_RED])
	for id in ids:
		var team = gm.get_player_stat(id, "team")
		if team != HUNTER and team != JUGG:
			continue
		if team == HUNTER and id > 0:
			_send_hunter_cards(id)
		gm.set_player_stat(id, "kit_index", -1)
		Network.send(id, gm, "RPC_toggle_kit_buying", [true])
		var is_jugg: bool = id == jugg_id
		gm.set_player_stat(id, "cash", 0)  # no shop
		var title = "YOU ARE THE JUGGERNAUT" if is_jugg else "HUNT THE JUGGERNAUT"
		Network.send(id, gm.buy_menu, "RPC_set_briefing_info", [team, "arena_standard", title])
	# A forced class is simply given to the Juggernaut (the first card).
	if forced_kit >= 0 and jugg_id >= 0:
		gm.set_player_stat(jugg_id, "kit_index", 0)
		Network.send(jugg_id, gm, "RPC_toggle_kit_buying", [false])
	forced_kit = -1
	gm.initialize_equipment([], HUNTER)
	gm.initialize_equipment([], JUGG)


# The Juggernaut starts each round at a random spawn point anywhere on the map (never the one he used
# last round); the survivors are then placed far from wherever he landed.
func _pick_jugg_spawn():
	if gm.level == null:
		return null
	var all: Array = []
	for group in [gm.level.police_spawnpoints, gm.level.random_spawnpoints, gm.level.bandit_spawnpoints]:
		for sp in group.get_children():
			if not all.has(sp):
				all.append(sp)
	if all.is_empty():
		return null
	var options: Array = all.filter(func(sp): return sp != jugg_spawn_last)
	if options.is_empty():
		options = all
	jugg_spawn = options.pick_random()
	jugg_spawn_last = jugg_spawn
	return jugg_spawn


const JUGG_MIN_GAP = 25.0   # metres between his start point and the nearest survivor start
# Where the Juggernaut (and his twin) are, or start: survivors are never put near these.
# During a live round that is where they stand now, so a mid-round joiner can't appear beside him either.
func _jugg_points() -> Array:
	var pts: Array = []
	if is_instance_valid(jugg_spawn):
		pts.append(jugg_spawn.global_position)
	if gm.current_phase == PH.INGAME:
		for id in [jugg_id, twin_id]:
			if id < 0:
				continue
			var h = Globals.get_human_by_id(id)
			if h != null and h.alive:
				pts.append(h.global_position)
	return pts


func _closest(points: Array, sp) -> float:
	var best := 1.0e9
	for p in points:
		best = minf(best, p.global_position.distance_to(sp.global_position))
	return best


func _respawn_everyone() -> void:
	_pick_jugg_spawn()
	var hunters := 0
	for id in gm.get_all_player_ids():
		if id != jugg_id and gm.get_player_stat(id, "team") == HUNTER:
			hunters += 1
	var camp: Array = _camp_spawns(hunters)
	# The Juggernaut must never start beside the survivors: if any survivor spawn is closer than
	# JUGG_MIN_GAP to his, pick another start point (a few tries) and lay the survivors out again.
	for attempt in 20:
		if camp.is_empty() or not is_instance_valid(jugg_spawn) or _closest(camp, jugg_spawn) >= JUGG_MIN_GAP:
			break
		_pick_jugg_spawn()
		camp = _camp_spawns(hunters)
		_log("Juggernaut start was too close to the survivors, picked another (try %d)" % (attempt + 1))
	var n := 0
	for id in gm.get_all_player_ids():
		var pool: Array = []
		if id == jugg_id:  # the Juggernaut starts at his random spawn point for the round
			pool = [jugg_spawn] if is_instance_valid(jugg_spawn) else gm.level.police_spawnpoints.get_children()
		elif not camp.is_empty() and gm.get_player_stat(id, "team") == HUNTER:
			pool = [camp[n % camp.size()]]  # one real spawn point each, alternating between the two halves
			n += 1
		gm.respawn_player(id, pool)


# Survivors start split into two halves. The first half has a random spot, the second takes the spawn point
# farthest from it, and both are away from the Juggernaut's start; different spots every round. The list returned has one real spawn
# point per survivor, alternating between the halves (first survivor half A, second half B, third half A, ...),
# so a half is spread over the spawn points nearest its anchor and nobody is placed inside a wall.
func _camp_spawns(players: int) -> Array:
	if gm.level == null:
		return []
	# The Zelenomash spawn points are usually bunched in one corner, which makes two "halves" land side
	# by side. So the halves are chosen from every spawn point on the map instead.
	var pool: Array = []
	for group in [gm.level.bandit_spawnpoints, gm.level.random_spawnpoints, gm.level.police_spawnpoints]:
		for sp in group.get_children():
			if not pool.has(sp):
				pool.append(sp)
	var danger: Array = _jugg_points()
	if not danger.is_empty():
		var gap_of := func(sp) -> float:
			var d := 1.0e9
			for v in danger:
				d = minf(d, sp.global_position.distance_to(v))
			return d
		var distant: Array = pool.filter(func(sp): return gap_of.call(sp) >= JUGG_MIN_GAP)
		if distant.size() >= maxi(players, 2):
			pool = distant
		else:
			# not enough spots that far away: take the farthest half of the map instead of any spot at all
			pool.sort_custom(func(a, b): return gap_of.call(a) > gap_of.call(b))
			pool = pool.slice(0, maxi(maxi(players, 2), pool.size() / 2))
	if pool.is_empty():
		return []
	var halves: int = 2 if players >= 2 else 1
	var cand: Array = pool.duplicate()
	cand.shuffle()
	var anchors: Array = [cand[0]]  # first half: a random spot
	if halves == 2 and cand.size() > 1:  # second half: the spot farthest from the first, so they are really apart
		var best2 = null
		for sp in cand:
			if sp == anchors[0]:
				continue
			if best2 == null or sp.global_position.distance_to(anchors[0].global_position) > best2.global_position.distance_to(anchors[0].global_position):
				best2 = sp
		anchors.append(best2)
		_log("survivor halves are %.0f m apart" % anchors[0].global_position.distance_to(best2.global_position))
	# each half takes the unused spawn points nearest its anchor
	var taken: Array = anchors.duplicate()
	var lists: Array = []
	for i in anchors.size():
		var want: int = (players + anchors.size() - 1 - i) / anchors.size()  # 5 survivors -> 3 and 2
		var mine: Array = [anchors[i]]
		while mine.size() < want:
			var best = null
			for sp in pool:
				if taken.has(sp):
					continue
				if best == null or sp.global_position.distance_to(anchors[i].global_position) < best.global_position.distance_to(anchors[i].global_position):
					best = sp
			if best == null:
				best = anchors[i]  # fewer spawn points than survivors: share one
			else:
				taken.append(best)
			mine.append(best)
		lists.append(mine)
	var out: Array = []
	for k in range(players):
		var l: Array = lists[k % lists.size()]
		out.append(l[(k / lists.size()) % l.size()])
	_log("survivors start in %d halves (%d survivors)" % [anchors.size(), players])
	return out


# ---------------------------------------------------------------- phases

func _on_phase_started(prev_phase) -> void:
	if gm.current_phase != PH.INGAME:
		hitlog.finish_all()
		host_feed.reset_round()
	if gm.current_phase != PH.SETUP and gm.current_phase != PH.INGAME:
		_reset_hp()
	match gm.current_phase:
		PH.WAITINGROOM:
			teams_locked = false
			twin_id = -1
			# Everyone goes back to the Zelenomash lobby between rounds.
			for id in gm.get_all_player_ids():
				if gm.get_player_stat(id, "team") == JUGG:
					gm.set_player_stat(id, "team", HUNTER)
					Network.send(id, gm, "RPC_update_joined_team", [HUNTER])
			gm.update_team_member_lists()
			if prev_phase != PH.PREGAME:
				gm.respawn_all_players()
		PH.SETUP:
			teams_locked = true  # the teams were picked at the end of the pre-game: nobody may change them now
			_reset_hp()
			_respawn_everyone()
			started_hunters = 0
			frenzy = false
			iron_until = 0.0
			gm.toggle_all_buy_menus(true)
			gm.freeze_humans()
			await get_tree().create_timer(1.0).timeout
			if solo_survivor and gm.current_phase == PH.SETUP:
				_spawn_dummy(JUGG, true, true)
		PH.INGAME:
			gm.toggle_all_buy_menus(false)
			_start_round()
			gm.unfreeze_humans()
			_drop_loot()


func _on_phase_ended(_prev_phase) -> void:
	match gm.current_phase:
		PH.PREGAME:
			game_ended = false
			last_stand = false
			gimmick_clock = 0.0
			jugg_kit = -1
			_clear_zombies()
			gm.bandit_scenario_id = "arena_standard"
			gm.police_scenario_id = "arena_standard"
			gm.disable_setup_barriers()
			setup_ended = false
			_pick_teams()
			_setup_round_ui()
			Network.send(0, gm, "RPC_start_phase", [PH.SETUP, gm.setup_length, 1.5])
		PH.SETUP:
			gm.profit_logger.earnings_enabled = true
			# Anyone who did not pick a card gets a random one.
			for id in gm.get_all_player_ids():
				var team = gm.get_player_stat(id, "team")
				if (team == HUNTER or team == JUGG) and gm.get_player_stat(id, "kit_index") == -1:
					gm.set_player_stat(id, "kit_index", randi_range(0, 3))
					gm.distributed_kit_player_ids.erase(id)
			if jugg_id >= 0:
				var idx: int = gm.get_player_stat(jugg_id, "kit_index")
				if idx >= 0 and idx < offered.size():
					jugg_kit = offered[idx]
					last_kit = jugg_kit
			_make_twin()
			_issue_round()
			gm.toggle_all_buy_menus(false)
			Network.send(0, gm, "RPC_start_phase", [PH.INGAME, round_seconds])
		PH.INGAME:
			_end_round(HUNTER, true)  # time ran out: the survivors held out
		PH.WIN:
			gm.current_round += 1
			var h = gm.profit_logger.get_total_bandit_profits()
			var j = gm.profit_logger.get_total_police_profits()
			if h >= gm.target_profits or j >= gm.target_profits:
				Network.send(0, gm, "RPC_start_phase", [PH.FINALWIN, gm.win_length, 1.5])
				var winner = 1 if h > j else 2
				Network.send(0, gm.profit_logger, "RPC_play_final_win_sequence", [winner])
			else:
				Network.send(0, Globals.main.world, "RPC_reset", [])
				Globals.main.world.reset_objects()
				Network.send(0, gm, "RPC_start_phase", [PH.WAITINGROOM, 0.0, 1.5])
				Network.send(0, gm, "RPC_update_current_round", [gm.current_round])
		PH.FINALWIN:
			drought.clear()
			wins_hunter = 0
			wins_jugg = 0
			gm.return_to_lobby()


func _start_round() -> void:
	hitlog.new_round()
	host_feed.begin(Globals.get_all_humans())
	active_duration = round_seconds
	round_ids = gm.get_all_player_ids()
	started_hunters = 0
	for human in Globals.get_all_humans():
		if human.alive and human.team == HUNTER and human.id != 0:
			started_hunters += 1
	_begin_hp()
	for participant in Globals.get_all_humans():
		_propane_issue(participant)
	comeback_done = false
	round_clock = 0.0
	_rare_plan(rare_rng.randi_range(0, 99), rare_rng.randf())
	jugg_kills = 0
	last_fallen = ""
	slayer = ""
	boost_time = 0.0
	helmet_for = null
	helmet_gone = 0.0
	kick_sound_prev = false
	kick_window = 0.0
	kick_landed = true
	saw_logged = false
	frenzy = false
	saw_refuels = 0
	saw_returns = 0
	saw_drop_clock = 0.0
	saw_missing = 0.0
	armour_target = null
	fire_spent.clear()
	fire_groups.clear()
	blast_seen.clear()
	duffel_seen.clear()
	bag_tries.clear()
	duffel_popped.clear()
	beer_prev.clear()
	amputee_done.clear()
	hobo_until.clear()
	trap_age.clear()
	news_photos.clear()
	joke_photos.clear()
	joke_kinds.clear()
	hobo_pos.clear()
	hobo_heal = 0.0
	gamble_count = 0
	iron_until = 0.0
	dose_prev.clear()
	dose_last.clear()
	drunk.clear()
	dose_count = 0
	if jugg_kit < 0 or jugg_kit >= JUGG_KITS.size():
		return
	var kit: Array = JUGG_KITS[jugg_kit]
	if jugg_kit == TWINS_KIT and twin_id >= 0:
		_news_text("THE TWINS: %s AND %s" % [_name_of(jugg_id).to_upper(), _name_of(twin_id).to_upper()])
		Globals.send_system_message(0, "THE TWINS: %s (%d HP) and %s (%d HP)" % [_name_of(jugg_id), hp_limit, _name_of(twin_id), SECOND_TWIN_HP])
	else:
		_news_text("THE JUGGERNAUT IS %s" % kit[0].to_upper())
		Globals.send_system_message(0, "THE JUGGERNAUT: %s" % kit[0])


# Balance log: one line per round (also kept in user://juggernaut_balance.csv) with the Juggernaut class,
# who won, how long it took and which survivor classes were picked, so the class pool can be tuned from real matches.
func _log_balance(winner: int, kit_name: String, secs: int) -> void:
	var picks := []
	for human in Globals.get_all_humans():
		if human.id == 0 or human.team != HUNTER:
			continue
		var selected := _kit_name(human)
		if not selected.is_empty():
			picks.append(selected)
	var line := "%s,%s,%d,%d,%s" % [kit_name, "JUGGERNAUT" if winner == JUGG else "SURVIVORS", secs, jugg_kills, "|".join(picks)]
	print("[JuggernautMod] BALANCE class,winner,seconds,kills,survivor_classes: " + line)
	var f := FileAccess.open("user://juggernaut_balance.csv", FileAccess.READ_WRITE if FileAccess.file_exists("user://juggernaut_balance.csv") else FileAccess.WRITE)
	if f:
		f.seek_end()
		f.store_line(line)
		f.close()


# One round, both Twins. Only HP actually removed by an attributed hit counts.
var hunter_scores := {}
var boss_scores := {}
var observed_hits := {}
var scored_victims := {}


func _record_hunter(id: int) -> void:
	if id <= 0 or hunter_scores.has(id) or _is_jugg(id):
		return
	var nick := _name_of(id).replace("\n", " ").replace("\r", " ").replace("\t", " ").strip_edges().left(16)
	hunter_scores[id] = {"id": id, "nick": nick if nick != "" else "Hunter",
			"damage": 0.0, "hits": 0, "heads": 0, "order": 0}


func _observe_hit(bone: HumanBone, args: Array) -> void:
	var h = bone.human
	if not is_instance_valid(h) or h.team != HUNTER or h.id <= 0 or not h.alive or h.protected or args.size() < 3 or str(args[2]).is_empty():
		return
	var source = bone.get_node_or_null(NodePath(args[2]))
	if source is Player and boss_scores.has(source.id):
		observed_hits[h.get_instance_id()] = {"id":source.id, "before":clampf(h.blood, 0.0, 100.0)}


func _finish_hit(h: Human) -> void:
	hitlog.finish(h)
	var key := h.get_instance_id()
	if not observed_hits.has(key):
		return
	var hit: Dictionary = observed_hits[key]
	observed_hits.erase(key)
	var lost := maxf(0.0, hit.before - clampf(h.blood, 0.0, 100.0))
	boss_scores[hit.id].damage += lost
	_party_drain(hit.id, lost)


func _score_death(h: Human) -> void:
	_finish_hit(h)
	if boss_scores.has(h.id):
		if boss_scores[h.id].seconds < 0:
			boss_scores[h.id].seconds = int(round_clock)
		return
	if h.team != HUNTER or h.id <= 0 or h.death_contributors.is_empty() or scored_victims.has(h.get_instance_id()):
		return
	var killer: int = h.death_contributors[-1]
	if boss_scores.has(killer):
		scored_victims[h.get_instance_id()] = true
		boss_scores[killer].kills += 1
		_party_kill(killer)

var score_sequence := 0

func _credit_hunter(id: int, lost: float, head: bool) -> void:
	if id <= 0 or lost <= 0.0 or _is_jugg(id) or not (gm is GamemodeManager):
		return
	if not gm.player_stats.has(id) or gm.get_player_stat(id, "team") != HUNTER:
		return
	_record_hunter(id)
	var row: Dictionary = hunter_scores[id]
	row.damage += lost
	row.hits += 1
	if head:
		row.heads += 1
	score_sequence += 1
	row.order = score_sequence


func _higher_score(a: Dictionary, b: Dictionary) -> bool:
	# Round once, after summing, so the displayed totals and tie breaks agree.
	var da := roundi(a.damage * 10.0)
	var db := roundi(b.damage * 10.0)
	if da != db:
		return da > db
	if a.heads != b.heads:
		return a.heads > b.heads
	return a.order < b.order


func _round_stats() -> Dictionary:
	if not boss_scores.is_empty() and gm is GamemodeManager:
		for id in gm.player_stats:
			if gm.get_player_stat(id, "team") == HUNTER:
				_record_hunter(id)
	var rows := hunter_scores.values()
	rows.sort_custom(_higher_score)
	var lines := PackedStringArray()
	for boss in boss_scores.values():
		var secs := int(round_clock) if boss.seconds < 0 else int(boss.seconds)
		lines.append("JUGGERNAUT  %s" % boss.nick)
		lines.append("%d:%02d alive | K: %d | %.1f DMG" % [secs / 60, secs % 60, boss.kills, boss.damage])
	var total := 0.0
	for row in rows:
		total += row.damage
	var mvp := ""
	if total > 0.0:
		mvp = "HUNTER MVP: %s (%d%%)" % [rows[0].nick, roundi(100.0 * rows[0].damage / total)]
		lines.append(mvp)
	if not rows.is_empty():
		lines.append("HUNTERS  |  DMG  /  HITS  /  HS")
	for i in rows.size():
		var row: Dictionary = rows[i]
		lines.append("#%d %s  |  %.1f / %d / %d" % [i + 1, row.nick, row.damage, row.hits, row.heads])
	return {"mvp":mvp, "board":"\n".join(lines)}


func _send_round_stats(stats: Dictionary) -> void:
	if not Network.is_host or solo_survivor or not (gm is GamemodeManager) or stats.board.is_empty():
		return
	Globals.send_system_message(0, stats.board)
	_log(stats.board)


func _end_round(winner: int, timed_out := false) -> void:
	if game_ended:
		return
	game_ended = true
	var stats := _round_stats()
	_reset_hp()
	_kill_zombies()
	if winner == JUGG:
		wins_jugg += 1
	else:
		wins_hunter += 1
	_news_text("SURVIVORS %d  -  %d JUGGERNAUT.  FIRST TO %d." % [wins_hunter, wins_jugg, wins_needed])
	var secs: int = int(round_clock)
	var kit_name: String = JUGG_KITS[jugg_kit][0] if jugg_kit >= 0 else "Juggernaut"
	var report := "ROUND REPORT: %s | %d:%02d | Kills: %d." % [kit_name, secs / 60, secs % 60, jugg_kills]
	if winner == JUGG and last_fallen != "":
		report += " Last to fall: %s." % last_fallen
	elif timed_out:
		report += " Time ran out: the survivors held out."
	elif winner != JUGG and slayer != "" and slayer != "0":
		report += " Final blow: %s." % slayer
	Globals.send_system_message(0, report)
	_send_round_stats(stats)
	_log_balance(winner, kit_name, secs)
	if winner == JUGG:
		gm.profit_logger.add_police_profit(1000, "The Juggernaut survives!")
	else:
		gm.profit_logger.add_bandit_profit(1000, "The survivors held out!" if timed_out else "The Juggernaut is down!")
	gm.profit_logger.earnings_enabled = false
	await _prepare_newspaper()
	Network.send(0, gm, "RPC_start_phase", [PH.WIN, 0])
	gm.profit_logger.prepare_win_sequence(true)


# Same system the other modes use: a headline and two photos taken during the round.
func _prepare_newspaper() -> void:
	var alive_hunters := 0
	var dead_hunters := 0
	var jugg_alive := false
	for human in Globals.get_all_humans():
		if _is_jugg(human.id):
			jugg_alive = jugg_alive or human.alive
		elif human.team == HUNTER and human.id != 0:
			if human.alive:
				alive_hunters += 1
			else:
				dead_hunters += 1
	var headline: String
	if jugg_alive:
		headline = (HEAD_JUGG_WIPE if alive_hunters == 0 else HEAD_JUGG_TIME).pick_random()
	elif alive_hunters == 0:
		headline = HEAD_MUTUAL.pick_random()
	elif alive_hunters == 1 and dead_hunters > 0:
		headline = HEAD_HUNT_CLUTCH.pick_random()
	elif dead_hunters == 0:
		headline = HEAD_HUNT_CLEAN.pick_random()
	else:
		headline = HEAD_HUNT_COSTLY.pick_random()
	# The game's own kill photos are shot from random angles and often end up inside a wall or looking at
	# nothing, so the mod takes its own (see _snap) and only falls back on the game's when it has none.
	var joke = null   # now and then the paper prints one of the funny moments, with a headline to match
	if not joke_photos.is_empty() and randf() < JOKE_CHANCE:
		joke = joke_photos.pick_random()
		if HEAD_JOKE.has(joke["kind"]) and randf() < 0.8:
			headline = String(HEAD_JOKE[joke["kind"]].pick_random())
	elif randf() < 0.12:
		headline = String(HEAD_GENERAL.pick_random())
	if news_photos.size() + (1 if joke != null else 0) < 2:
		var jugg = Globals.get_human_by_id(jugg_id)
		if jugg != null:
			await _snap(jugg, jugg)   # a portrait of the Juggernaut himself
	var photos_data: Array = []
	var mine: Array = news_photos.duplicate()
	mine.reverse()   # the latest moments first
	if joke != null:
		mine.push_front(joke["img"])   # the funny moment gets the big photo
	for img in mine:
		if photos_data.size() < 2:
			photos_data.append(img.get_data())
	while photos_data.size() < 2:
		var photo: Image = gm.newspaper_manager.get_photo(NewspaperManager.PHOTOTYPE.KILL)
		if photo == null:
			photo = gm.newspaper_manager.get_photo(NewspaperManager.PHOTOTYPE.DUMMY)
		photos_data.append(photo.get_data())
	gm.newspaper_manager.current_headline = headline
	gm.newspaper_manager.current_photos_data = photos_data
	gm.newspaper_manager.clear()


func _check_winner() -> void:
	if game_ended or current_phase_not_ingame() or solo_survivor or jugg_id < 0:
		return
	var jugg_up := false
	var hunters_up := false
	for human in Globals.get_all_humans():
		if human.alive and not human.is_arrested:
			if _is_jugg(human.id):
				jugg_up = jugg_up or (boss_hp.has(human.id) and boss_hp[human.id].body == human)
			elif human.team == HUNTER and human.id != 0:
				hunters_up = true
	if not jugg_up:
		_end_round(HUNTER)
	elif not hunters_up and started_hunters > 0:
		_end_round(JUGG)


func current_phase_not_ingame() -> bool:
	return gm.current_phase != PH.INGAME


# The Juggernaut's helmet. This is the game's own armour system, and it works for any player as the
# Juggernaut. Bullet damage is not worked out on the victim's machine: the HOST runs the game's hit
# code (RPC_hit_humanbone) and sends the damage out, reading "armor" from the host's copy of the bone it
# hit. While a head has armour, a bullet that is not a rifle round does nothing to it at all, and the
# armour wears down by the damage the bullet would have done. So the host simply fits a helmet to the
# head: about eight rounds of headshots do nothing, then it is gone, and it comes back after 45 seconds.
# Precision rifle rounds ignore the helmet's protection, as they do for every armoured head in the game.
# The helmet grows with the crowd: a full lobby fires far more rounds at it than a small one.
func _helmet_value() -> float:
	return head_armor * KIT_HELMET.get(jugg_kit, 1.0) * clampf(started_hunters / 5.0, 1.0, 3.0)


func _helmet(delta: float, jugg) -> void:
	var head = jugg.head
	if helmet_for != jugg:
		helmet_for = jugg
		helmet_gone = 0.0
		head.armor = _helmet_value()
		_log("fitted a helmet to the Juggernaut (head armour %.0f)" % head.armor)
		return
	if head.armor > 0.0:
		helmet_gone = 0.0
		return
	if helmet_gone <= 0.0:
		_news_text("THE JUGGERNAUT'S HELMET HAS BEEN SHOT OFF.")
	helmet_gone += delta
	if _helmet_due(helmet_gone):
		head.armor = _helmet_value()
		helmet_gone = 0.0
		Globals.send_system_message(jugg_id, "Your helmet is back.")
		_news_text("THE JUGGERNAUT HAS FOUND A NEW HELMET.")


# Butcher: every kill heals him, speeds him up, tops up the magazine in his gun and hands him spare ammo.
func _kill_perk(victim = null) -> void:
	if jugg_kit == NECRO_KIT and victim != null:
		_raise_from_body(victim)
	elif jugg_kit == BUTCHER_KIT:
		_bloodlust()
	elif jugg_kit == TERMINATOR_KIT:
		_reload_on_kill()
	elif jugg_kit == COLLECTOR_KIT and boss_hp.has(jugg_id):
		var state: Dictionary = boss_hp[jugg_id]
		if state.hp > 0.0 and is_instance_valid(state.body) and state.body.alive:
			state.shield = minf(120.0, state.shield + 40.0)
			_hp_message(jugg_id, "COLLECTOR: %d shield" % ceili(state.shield))


# The Terminator: no healing, but every kill refills the guns he carries and hands him fresh magazines.
func _reload_on_kill() -> void:
	var jugg = Globals.get_human_by_id(jugg_id)
	if jugg == null or not jugg.alive:
		return
	boost_time = 4.0
	var n: int = _refill_guns(jugg)
	for gun in ["pps", "toz"]:
		for mag_id in _magazines(gun, 1):
			_give(jugg, mag_id)
	_log("terminator: refilling %d gun(s), spare magazines handed over" % n)
	Globals.send_system_message(jugg_id, "TARGET DOWN. Reloaded.")


func _bloodlust() -> void:
	var jugg = Globals.get_human_by_id(jugg_id)
	if jugg == null or not jugg.alive:
		return
	_heal_hp(jugg_id, 25.0)
	boost_time = 6.0
	var n: int = _refill_guns(jugg)
	for mag_id in _magazines("izh", 2):
		_give(jugg, mag_id)
	_log("bloodlust: healed, boosted, refilling %d gun(s), spare ammo handed over" % n)
	Globals.send_system_message(jugg_id, "BLOODLUST! Healed, faster, and reloaded.")


# The game has no message that simply sets a gun's ammo, so a gun is refilled the way a player would:
# a fresh magazine goes in (SMGs and rifles), or rounds are loaded from a fresh box with the game's own
# load message (pump shotguns, and the chambers of double barrels and revolvers). Returns how many guns
# are being refilled.
func _refill_guns(jugg) -> int:
	var n := 0
	for item in jugg.inventory.get_all_items():
		if not (item is Weapon) or item.valid_magazine_ids.is_empty():
			continue
		if item.get("chambers") != null:
			var empty := 0
			for ch in item.chambers.keys():
				if item.chambers[ch] != 1:  # not loaded
					empty += 1
			if empty > 0:
				_refill_chambers(item)
				n += 1
		elif item.get("is_shell_in_chamber") != null:
			if item.bullets_left < item.max_bullets:
				_refill_tube(item)
				n += 1
		else:
			var mag = item.find_attachment("magazine")
			if mag != null and mag.bullets_left < mag.max_bullets:
				_swap_magazine(item)
				n += 1
	return n


# SMG or rifle: spawn a full magazine, take the old one out and put the new one in.
func _swap_magazine(weapon) -> void:
	var old = weapon.find_attachment("magazine")
	var fresh = Globals.spawn_object(weapon.valid_magazine_ids[0], Network.steam_id, weapon.magazine_point.global_position)
	if fresh == null:
		return
	await get_tree().create_timer(0.5).timeout  # let the new magazine arrive on every machine
	if not is_instance_valid(weapon) or not is_instance_valid(fresh):
		return
	if is_instance_valid(old):
		Network.send(0, old, "RPC_detach", [])
		await get_tree().create_timer(0.2).timeout
		if is_instance_valid(old):
			Globals.remove_object(old)
	Network.send(0, fresh, "RPC_attach", [weapon.magazine_point.get_path(), weapon.get_path()])
	Network.send(0, weapon.weapon_mag_in, "RPC_play_networked", [])


# Pump shotgun: load shells one at a time from a fresh box, which is thrown away afterwards.
func _refill_tube(weapon) -> void:
	var box = Globals.spawn_object(weapon.valid_magazine_ids[0], Network.steam_id, weapon.global_position + Vector3(0.0, 0.3, 0.0))
	if box == null:
		return
	await get_tree().create_timer(0.5).timeout
	if not is_instance_valid(weapon) or not is_instance_valid(box):
		return
	for i in maxi(weapon.max_bullets - weapon.bullets_left, 0):
		Network.send(0, weapon, "RPC_load_ammo", [box.get_path()])
	await get_tree().create_timer(0.5).timeout
	if is_instance_valid(box):
		Globals.remove_object(box)


# Double barrel or revolver: put a round into every chamber that is empty or spent.
func _refill_chambers(weapon) -> void:
	var box = Globals.spawn_object(weapon.valid_magazine_ids[0], Network.steam_id, weapon.global_position + Vector3(0.0, 0.3, 0.0))
	if box == null:
		return
	await get_tree().create_timer(0.5).timeout
	if not is_instance_valid(weapon) or not is_instance_valid(box):
		return
	for ch in weapon.chambers.keys():
		if weapon.chambers[ch] != 1:
			Network.send(0, weapon, "RPC_load_ammo", [box.get_path(), ch.get_path()])
	await get_tree().create_timer(0.5).timeout
	if is_instance_valid(box):
		Globals.remove_object(box)


func _on_human_killed(human: Human) -> void:
	# Deaths are no longer announced on the banner; the kill still feeds the perks, the score and the newspaper photos.
	if not Network.is_host or gm.current_phase != PH.INGAME:
		return
	if _is_zombie(human):
		return
	host_feed.sample(human, Time.get_ticks_msec())
	if human.id == 0:  # an admin dummy (solo testing): the Butcher still gets his bloodlust from it
		if human.death_contributors.size() > 0 and _is_jugg(human.death_contributors[-1]):
			_kill_perk(human)
		return
	if not game_ended:
		_score_death(human)
		_quirk_last(human)
	_boss_died(human)
	var victim: String = _name_of(human.id)
	if human.id != jugg_id and human.team == HUNTER:
		last_fallen = victim
	if _is_jugg(human.id) and human.death_contributors.size() > 0:
		slayer = _name_of(human.death_contributors[-1])
	if _is_jugg(human.id):
		_kill_zombies()
	elif human.death_contributors.size() > 0 and _is_jugg(human.death_contributors[-1]):
		jugg_kills += 1
		_kill_perk(human)
	_news_photo(human)
	_check_winner()


# A photo for the paper a moment after each kill. The camera is the newspaper manager's own, placed by the
# mod: a few metres from the two people, looking at the pair, at a spot with a clear line of sight.
func _news_photo(victim) -> void:
	if not is_instance_valid(victim):
		return
	var killer = null
	if victim.death_contributors.size() > 0:
		killer = Globals.get_human_by_id(victim.death_contributors[-1])
	if killer == null or killer == victim:
		killer = Globals.get_human_by_id(jugg_id)
	await get_tree().create_timer(0.4).timeout   # let him land
	if is_instance_valid(victim):
		await _snap(victim, killer if is_instance_valid(killer) else victim)


# A funny moment for the paper (a Hobo mid-swig, a Kamikaze going off): one picture of that person.
func _joke_photo(human, delay: float, kind: String) -> void:
	if joke_kinds.has(kind) or not is_instance_valid(human):
		return
	joke_kinds[kind] = true   # one of each kind per round
	await get_tree().create_timer(delay).timeout
	if is_instance_valid(human) and is_instance_valid(gm) and gm.current_phase == PH.INGAME:
		await _snap(human, human, kind)


func _snap(a, b, joke_kind := "") -> void:
	var waited := 0.0
	while snap_busy and waited < 2.0:
		await get_tree().create_timer(0.1).timeout
		waited += 0.1
	if snap_busy or not is_instance_valid(gm) or gm.newspaper_manager == null:
		return
	if not is_instance_valid(a) or not is_instance_valid(b):
		return
	snap_busy = true
	var nm = gm.newspaper_manager
	var pa: Vector3 = a.hips.global_position
	var pb: Vector3 = b.hips.global_position
	if pa.distance_to(pb) > 7.0:
		pb = pa   # too far apart for one picture: just the first
	var target: Vector3 = (pa + pb) * 0.5 + Vector3(0.0, 0.7, 0.0)
	var spread: float = pa.distance_to(pb)
	var best := Vector3.ZERO
	var found := false
	var angles := [0.0, 45.0, 90.0, 135.0, 180.0, 225.0, 270.0, 315.0]
	angles.shuffle()
	for dist in [maxf(3.0, spread + 2.2), 2.2]:
		for ang in angles:
			var dir := Vector3(cos(deg_to_rad(ang)), 0.0, sin(deg_to_rad(ang)))
			var pos: Vector3 = target + dir * dist + Vector3(0.0, 0.8, 0.0)
			if _ray(target, pos + dir * 0.3, RAY_SOLID, []).is_empty():
				best = pos
				found = true
				break
		if found:
			break
	if not found:
		best = target + Vector3(0.0, 3.0, 1.0)
		if not _ray(target, best, RAY_SOLID, []).is_empty():
			snap_busy = false
			return
	nm.photo_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	nm.photo_camera.fov = 55.0
	nm.photo_camera.global_position = best
	nm.photo_camera.look_at(target)
	for i in 4:
		await get_tree().process_frame
		if not is_instance_valid(nm):
			snap_busy = false
			return
		nm.photo_camera.global_position = best
		nm.photo_camera.look_at(target)
	await RenderingServer.frame_post_draw
	var image: Image = nm.photo_viewport.get_texture().get_image()
	nm.photo_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	snap_busy = false
	if image == null or _image_empty(image):
		return
	var keep: Array = joke_photos if joke_kind != "" else news_photos
	keep.append({"img": image, "kind": joke_kind} if joke_kind != "" else image)
	if keep.size() > 8:
		keep.pop_front()
	_log("newspaper photo taken (%d kept)" % news_photos.size())


# A photo that is almost all black or one flat colour is not worth printing.
func _image_empty(image: Image) -> bool:
	var w: int = image.get_width()
	var h: int = image.get_height()
	if w < 8 or h < 8:
		return true
	var lo := 1.0
	var hi := 0.0
	var sum := 0.0
	var n := 0
	for ix in range(2, w, maxi(w / 14, 1)):
		for iy in range(2, h, maxi(h / 11, 1)):
			var l: float = image.get_pixel(ix, iy).get_luminance()
			lo = minf(lo, l)
			hi = maxf(hi, l)
			sum += l
			n += 1
	return n == 0 or sum / n < 0.04 or hi - lo < 0.06


# ---------------------------------------------------------------- main loop (host)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(gm):
		return
	host_feed.tick(delta)
	hitlog.tick(delta)
	_team_screen()
	_kit_guard()
	_watch_teams()
	_news(delta)
	_watch_setup(delta)
	for entry in zombies:
		_steer_zombie(entry, delta)
	if gm.current_phase != PH.INGAME or game_ended:
		return
	_duffel(delta)
	_hobo(delta)
	_bulwark_doors(delta)
	_amputee(delta)
	_tick_quirks(delta)
	_trapper(delta)
	_tick_hp(delta)
	_tick_intel(delta)
	_live_join(delta)
	var twin = Globals.get_human_by_id(twin_id) if twin_id >= 0 else null
	if twin and twin.alive:
		# A converted survivor can finish spawning after _begin_hp. Never refill a registered Twin.
		if jugg_kit == TWINS_KIT and twin.team == JUGG and not boss_hp.has(twin_id):
			_register_boss(twin)
		_twin_gear(delta, twin)
		_fireproof(delta, twin)
	var jugg = Globals.get_human_by_id(jugg_id) if jugg_id >= 0 else null
	if jugg and jugg.alive:
		_helmet(delta, jugg)
		if armour_target != jugg:
			armour_target = jugg
			_fit_body_armor(jugg)
		_fireproof(delta, jugg)
		_speed(delta, jugg)
		if jugg_kit == SNIPER_KIT:
			_sniper(jugg)
		if jugg_kit == EXEC_KIT:
			_executioner(jugg)
		if jugg_kit == SURGEON_KIT:
			_surgeon(delta, jugg)
		if KICK_KITS.has(jugg_kit):
			_spartan(jugg)
		if FIRE_KITS.has(jugg_kit):
			_fire(delta, jugg)
		if SAW_KITS.has(jugg_kit):
			_lumberjack(delta, jugg)
		if jugg_kit == NECRO_KIT:
			_necromancer(delta, jugg)
		gimmick_clock += delta
		_run_gimmick(jugg)
	check_clock += delta
	if check_clock >= 1.0:
		check_clock = 0.0
		_check_winner()
		if game_ended:
			return
		_comeback()
	round_clock += delta
	var left := _time_left() if not last_stand else 0.0
	if _last_due(left):
		_start_last_stand()
	if rare_due >= 0.0:
		_rare_tick(left)
	elif not rare_news.is_empty() and (last_stand or left <= 90.0):
		rare_news = ""


# One roll per round, never one roll per physics frame. Only a successful drop
# carries the rest flag through _reset_hp into the next round.
const RARE_NEWS := {
	"bandage": "FIRST AID: A SPARE BANDAGE WAS LEFT BEHIND.",
	"beer": "HAPPY HOUR: SOMEONE LEFT A BEER ON THE MAP.",
	"gasmask": "LOST AND FOUND: A SPARE GAS MASK IS UP FOR GRABS."
}
var rare_rng := RandomNumberGenerator.new()
var rare_due := -1.0
var rare_rest := false
var rare_news := ""
var rare_expires := -1.0


func _rare_cancel() -> void:
	rare_due = -1.0
	rare_news = ""
	rare_expires = -1.0


func _rare_plan(roll: int, timing: float) -> void:
	_rare_cancel()
	if rare_rest:
		rare_rest = false
		return
	if not Network.is_host or game_ended or gm.current_phase != PH.INGAME or last_stand:
		return
	if roll >= int(_tweak_value("rare_events")) or round_seconds <= 180:
		return
	rare_due = lerpf(90.0, minf(150.0, float(round_seconds) - 91.0), timing)


func _rare_spot(anchors: Array, occupied: Array):
	# Use only clear map markers over a solid floor. No fallback on top of players.
	var candidates := anchors.duplicate()
	for attempt in mini(12, candidates.size()):
		var marker = candidates.pop_at(rare_rng.randi_range(0, candidates.size() - 1))
		if not is_instance_valid(marker) or not (marker is Node3D) or not marker.is_inside_tree():
			continue
		var a: Vector3 = marker.global_position
		var hit := _ray(a + Vector3.UP, a + Vector3.DOWN * 3.0, RAY_SOLID, [])
		if hit.is_empty() or hit.normal.y < 0.85 or not (hit.collider is StaticBody3D or hit.collider is GridMap):
			continue
		var pos: Vector3 = hit.position + Vector3.UP * 0.35
		var clear := true
		for player_pos in occupied:
			if pos.distance_squared_to(player_pos) < 64.0:
				clear = false
				break
		if not clear:
			continue
		var shape := SphereShape3D.new()
		shape.radius = 0.3
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = shape
		q.transform = Transform3D(Basis.IDENTITY, pos)
		if get_viewport().world_3d.direct_space_state.intersect_shape(q, 1).is_empty():
			return pos
	return null


func _rare_tick(left: float) -> void:
	if rare_due < 0.0:
		return
	if not Network.is_host or game_ended or gm.current_phase != PH.INGAME or last_stand or left <= 90.0:
		_rare_cancel()
		return
	if round_clock < rare_due:
		return
	rare_due = -1.0
	if gm.level == null or int(_tweak_value("rare_events")) == 0:
		return
	var anchors: Array = []
	for group in [gm.level.random_spawnpoints, gm.level.bandit_spawnpoints, gm.level.police_spawnpoints]:
		if is_instance_valid(group):
			anchors.append_array(group.get_children())
	var occupied: Array = []
	for human in Globals.get_all_humans():
		if is_instance_valid(human) and is_instance_valid(human.hips):
			occupied.append(human.hips.global_position)
	var pos = _rare_spot(anchors, occupied)
	if pos == null:
		return
	var item: String = _tweak_value("rare_kind")
	if item == "mixed":
		item = RARE_NEWS.keys()[rare_rng.randi_range(0, RARE_NEWS.size() - 1)]
	if not RARE_NEWS.has(item) or not Globals.object_list.has(item):
		return
	var drop = Globals.spawn_object(item, Network.steam_id, pos)
	if not is_instance_valid(drop):
		return
	rare_rest = true
	if banner_on:
		rare_news = RARE_NEWS[item]
		rare_expires = round_clock + minf(18.0, left - 90.0)
	_log("RARE pickup: %s at %s" % [item, pos])


func _rare_headline() -> String:
	# Replace one ordinary filler line; never enqueue a separate announcement.
	var text := rare_news
	rare_news = ""
	if round_clock >= rare_expires or last_stand or game_ended or not banner_on or gm.current_phase != PH.INGAME:
		return ""
	return text


# The scrolling strip at the top is the game's own announcement banner, so everybody sees it.
func _news(delta: float) -> void:
	news_clock += delta
	if news_clock < 2.0:
		return
	news_clock = 0.0
	if not banner_on or (gm.current_phase != PH.SETUP and gm.current_phase != PH.INGAME):
		return
	var cm = gm.context_menu
	var now := Time.get_ticks_msec() / 1000.0
	if cm.announcing or not cm.announcement_queue.is_empty() or now - last_news < news_interval:
		return
	last_news = now
	var headline := _rare_headline()
	if not headline.is_empty():
		_news_text(headline)
		return
	var text: String
	if randf() < 0.5:
		text = "%s %s" % [TAGS.pick_random(), HEADLINES.pick_random()]
	else:
		text = FILLER.pick_random()
	_news_text(text)


# ---------------------------------------------------------------- tweak sliders (1 to 4)

const SAVE_PATH = "user://juggernaut_mod.cfg"
const TWEAKS := [
	{"key": "setup_time", "title": "Kit selection", "tip": "Время выбора класса. Если все готовы, бой может начаться раньше.", "values": [30, 60, 90, 120], "shows": ["30 с", "60 с", "90 с", "120 с"], "later": true},
	{"key": "ready_wait", "title": "Ready delay", "tip": "После выбора последней карты. Полный таймер отключает досрочный старт.", "values": [1, 4, 8, 0], "shows": ["1 с", "4 с", "8 с", "Полный таймер"], "later": false},
	{"key": "win_time", "title": "Match results", "tip": "Сколько показывать финальные результаты матча.", "values": [6, 12, 20, 30], "shows": ["6 с", "12 с", "20 с", "30 с"], "later": true},
	{"key": "live_join", "title": "Late join", "tip": "До какого момента новый игрок может вступить в бой. В Last Stand вход закрыт.", "values": [0, 60, 120, 180], "shows": ["Выкл.", "60 с", "120 с", "180 с"], "later": false},
	{"key": "rotation", "title": "Boss rotation", "tip": "По умолчанию шанс растёт с ожиданием. Очередь даёт роль тому, кто дольше ждал. Назначение хоста важнее.", "values": [0, 1, 2, 3], "shows": ["Случайно", "С учётом ожидания", "Очередь", "Без повтора"], "later": true},
	{"key": "hp_auto", "title": "Auto HP", "tip": "Бонус к Boss HP за каждого живого охотника сверх четырёх на старте. Предел 3500. Второй Twins всегда 200 HP.", "values": [0, 25, 50, 75], "shows": ["Выкл.", "+25 HP", "+50 HP", "+75 HP"], "later": true},
	{"key": "helmet_back", "title": "Helmet return", "tip": "Через сколько вернётся сбитый шлем. Для обоих боссов.", "values": [0, 45, 60, 90], "shows": ["Выкл.", "45 с", "60 с", "90 с"], "later": false},
	{"key": "last_at", "title": "Last Stand", "tip": "Остаток времени для автоматической раздачи оружия. Вручную — на вкладке «Хост».", "values": [0, 30, 60, 90], "shows": ["Вручную", "30 с", "60 с", "90 с"], "later": false},
	{"key": "last_mags", "title": "Final magazines", "tip": "Количество запасных магазинов на выжившего в Last Stand.", "values": [1, 3, 4, 5], "shows": ["1", "3", "4", "5"], "later": false},
	{"key": "comeback", "title": "Comeback", "tip": "Когда осталось не больше указанной доли охотников, каждый получает бинт и стимулятор один раз. На старте — от трёх охотников.", "values": [0, 4, 3, 2], "shows": ["Выкл.", "1/4 отряда", "1/3 отряда", "1/2 отряда"], "later": false},
	{"key": "loot_guns", "title": "Starting guns", "tip": "Количество единиц оружия на карте при старте, без изменения личных комплектов.", "values": [0, 2, 4, 6], "shows": ["Выкл.", "2", "4", "6"], "later": true},
	{"key": "loot_heals", "title": "Medical piles", "tip": "Стартовые точки с двумя лечебными предметами в каждой.", "values": [0, 4, 6, 8], "shows": ["Выкл.", "4", "6", "8"], "later": true},
	{"key": "loot_mags", "title": "Magazines per gun", "tip": "По сколько магазинов оставлять рядом с каждым стартовым оружием на карте.", "values": [0, 1, 2, 3], "shows": ["0", "1", "2", "3"], "later": true},
	{"key": "news_gap", "title": "News interval", "tip": "Минимальный интервал фоновых заголовков. Важные сообщения матча не отключаются.", "values": [6, 12, 30, 60], "shows": ["6 с", "12 с", "30 с", "60 с"], "later": false},
	{"key": "boss_hp", "title": "Boss HP", "tip": "Primary boss HP next round. The second Twin always has 200 HP.",
		"values": [1000, 1250, 1500, 2000], "shows": ["1000 HP", "1250 HP", "1500 HP", "2000 HP"], "later": true},
	{"key": "impact", "title": "Hit shake", "tip": "Extra camera movement for the hit boss only. No physical push. Does not change vanilla explosions.",
		"values": [0.0, 0.7, 1.0, 1.4], "shows": ["Off", "Light", "Normal", "Strong"], "later": false},
	{"key": "hp_display", "title": "HP feedback", "tip": "Persistent personal HP display. Alerts at 50%, 25% and 10%. Cash is unchanged.",
		"values": [0, 1, 2, 3], "shows": ["Chat", "Bar + alerts", "Bar only", "Numbers + alerts"], "later": false},
	{"key": "rarity", "title": "Class rarity", "tip": "Hunter cards only. Classic: equal deck. Standard / Boosted / Party: 1% / 2% / 4% Legendary per random slot. No stat changes.",
		"values": [0, 1, 2, 3], "shows": ["Classic", "Standard", "Boosted", "Party"], "later": true},
	{"key": "rare_events", "title": "Rare events", "tip": "One optional pickup at most. The next round stays quiet. Off also cancels a pending event.",
		"values": [0, 10, 20, 30], "shows": ["Off", "10%", "20%", "30%"], "later": true},
	{"key": "rare_kind", "title": "Event pickup", "tip": "A single item on the map. No forced equipment, player effects or extra announcements.",
		"values": ["bandage", "mixed", "beer", "gasmask"], "shows": ["Bandage", "Random", "Beer", "Gas mask"], "later": false},
	{"key": "scale", "title": "Armour per survivor", "tip": "Extra torso armour for every hunter (up to ten).",
		"values": [1.5, 3.0, 4.5, 6.0], "shows": ["Less", "Normal", "More", "Lots"], "later": true},
	{"key": "helmet", "title": "Helmet strength", "tip": "How much headshot damage his helmet soaks before it is shot off.",
		"values": [150.0, 300.0, 500.0, 800.0], "shows": ["Thin (about 4 rounds)", "Normal (about 8 rounds)", "Thick (about 14 rounds)", "Extreme (about 22 rounds)"], "later": true},
	{"key": "speed", "title": "Speed boosts", "tip": "Strength of the Lumberjack and Spartan sprint, the Butcher bloodlust and the low health rage.",
		"values": [0.3, 0.6, 0.9, 1.3], "shows": ["Weak", "Normal", "Strong", "Very strong"], "later": false},
	{"key": "kick", "title": "Spartan kick", "tip": "Damage and launch of the Spartan's kick.",
		"values": [0.5, 1.0, 1.5, 2.0], "shows": ["Light", "Strong", "Brutal", "Absurd"], "later": false},
	{"key": "zombie", "title": "Zombie claws", "tip": "Damage of each Gravedigger zombie grab and claw.",
		"values": [3.5, 7.0, 10.5, 14.0], "shows": ["Scratches", "Normal", "Nasty", "Savage"], "later": false},
	{"key": "round", "title": "Round length", "tip": "How long each round lasts.",
		"values": [240, 360, 480, 600], "shows": ["4 minutes", "6 minutes", "8 minutes", "10 minutes"], "later": true},
	{"key": "wins", "title": "Rounds to win the match", "tip": "How many round wins a team needs to win the match.",
		"values": [5, 10, 15, 20], "shows": ["5", "10", "15", "20"], "later": false},
]
var join_window := 120.0
var ready_wait := 4.0
var last_trigger := 60.0
var comeback_ratio := 3
var helmet_delay := 45.0
var news_interval := 12.0
var active_duration := 360.0
var tweak_levels := {}      # key -> 1..4
var tweak_labels := {}      # key -> [slider, label]


func _tweak(key: String) -> Dictionary:
	for t in TWEAKS:
		if t["key"] == key:
			return t
	return {}


func _default_level(key: String) -> int:
	return 3 if key in ["impact", "rare_events", "live_join", "last_at", "comeback"] else (1 if key in ["boss_hp", "hp_auto"] else 2)


const HOST_PRESETS := {
	"Стандарт": {},
	"Блиц": {"setup_time": 1, "ready_wait": 1, "round": 1, "wins": 1, "live_join": 2, "last_at": 2, "win_time": 1},
	"Выживание": {"hp_auto": 3, "loot_guns": 1, "loot_heals": 1, "comeback": 1, "last_at": 1, "rare_events": 1, "live_join": 1},
	"Вечеринка": {"rotation": 3, "rarity": 4, "loot_guns": 3, "loot_heals": 3, "last_at": 4, "comeback": 4, "hp_auto": 2}
}
var admin_pages := []
var admin_tabs := []
var admin_status: Label
var admin_summary: Label
var slot_loaders := []
var slot_savers := []
var preset_picker: OptionButton
var preset_apply: Button
var preset_hint: Label
var pending_slot := 0
var overwrite_until := 0


func _config() -> ConfigFile:
	var cfg := ConfigFile.new()
	var err := cfg.load(SAVE_PATH)
	if err != OK and err != ERR_FILE_NOT_FOUND:
		push_warning("[Juggernaut] Settings read failed: " + error_string(err))
		return null
	return cfg


func _load_tweaks() -> void:
	var cfg := _config()
	if cfg == null:
		cfg = ConfigFile.new()
	for t in TWEAKS:
		var k: String = t.key
		var level = cfg.get_value("tweaks", k, _default_level(k))
		tweak_levels[k] = clampi(int(level), 1, 4) if level is int or level is float else _default_level(k)
	banner_on = cfg.get_value("display", "headlines", true) == true
	personal_cards = cfg.get_value("cards", "personal", true) == true
	host_feed.read_options(cfg)
	hitlog.configure(cfg)
	_apply_tweaks()
	_sync_controls()


func _write_config(cfg: ConfigFile) -> bool:
	var err := cfg.save(SAVE_PATH)
	if err != OK:
		push_warning("[Juggernaut] Settings save failed: " + error_string(err))
	return err == OK


func _save_tweaks() -> bool:
	var cfg := _config()
	if cfg == null:
		return false
	for t in TWEAKS:
		cfg.set_value("tweaks", t.key, tweak_levels.get(t.key, _default_level(t.key)))
	cfg.set_value("display", "headlines", banner_on)
	cfg.set_value("cards", "personal", personal_cards)
	host_feed.write_options(cfg)
	cfg.set_value("host_feed", "hitlog.log", hitlog.enabled)
	return _write_config(cfg)


func _feedback(message: String, failed := false) -> void:
	if is_instance_valid(admin_status):
		admin_status.text = message
		admin_status.add_theme_color_override("font_color", Color("ff876b") if failed else Color("d9c8b6"))


func _sync_controls() -> void:
	for k in tweak_labels:
		var pair: Array = tweak_labels[k]
		if is_instance_valid(pair[0]) and is_instance_valid(pair[1]):
			pair[0].set_value_no_signal(tweak_levels.get(k, _default_level(k)))
			pair[1].text = _tweak_text(k)
	if is_instance_valid(personal_check):
		personal_check.set_pressed_no_signal(personal_cards)
	if is_instance_valid(admin_banner_check):
		admin_banner_check.set_pressed_no_signal(banner_on)
	if is_instance_valid(admin_summary):
		admin_summary.text = "Босс: %d HP   ·   8 охотников: %d   ·   31: %d   ·   Twins II: 200" % [_primary_hp(0), _primary_hp(8), _primary_hp(31)]


func _commit_controls(message: String) -> void:
	pending_slot = 0
	_apply_tweaks()
	_sync_controls()
	if _save_tweaks():
		_feedback(message)
	else:
		_feedback("Настройки применены, но не записаны на диск.", true)


func _apply_preset(title: String) -> void:
	if not HOST_PRESETS.has(title):
		return
	var changes: Dictionary = HOST_PRESETS[title]
	for t in TWEAKS:
		tweak_levels[t.key] = changes.get(t.key, _default_level(t.key))
	banner_on = true
	personal_cards = true
	_commit_controls("Профиль «%s» применён. Личные слоты сохранены." % title)


func _store_profile(slot: int) -> bool:
	if slot < 1 or slot > 3:
		return false
	var cfg := _config()
	if cfg == null:
		_feedback("Не удалось открыть файл настроек.", true)
		return false
	var section := "profile_%d" % slot
	for t in TWEAKS:
		cfg.set_value(section, t.key, tweak_levels.get(t.key, _default_level(t.key)))
	cfg.set_value(section, "headlines", banner_on)
	cfg.set_value(section, "personal", personal_cards)
	if not _write_config(cfg):
		_feedback("Не удалось записать профиль.", true)
		return false
	if slot_loaders.size() >= slot:
		slot_loaders[slot - 1].disabled = false
	_feedback("Настройки записаны в слот %d." % slot)
	return true


func _ask_store(slot: int) -> void:
	var now := Time.get_ticks_msec()
	if not slot_loaders[slot - 1].disabled and (pending_slot != slot or now > overwrite_until):
		pending_slot = slot
		overwrite_until = now + 5000
		_feedback("Заменить слот %d? Нажми «Записать» ещё раз в течение 5 с." % slot)
		return
	pending_slot = 0
	_store_profile(slot)


func _load_profile(slot: int) -> bool:
	if slot < 1 or slot > 3:
		return false
	var cfg := _config()
	var section := "profile_%d" % slot
	if cfg == null or not cfg.has_section(section):
		_feedback("Слот %d недоступен." % slot, true)
		return false
	var values := {}
	for t in TWEAKS:
		var level = cfg.get_value(section, t.key, _default_level(t.key))
		if not (level is int) or level < 1 or level > 4:
			_feedback("В слоте %d неверные значения. Настройки не изменены." % slot, true)
			return false
		values[t.key] = level
	var headlines = cfg.get_value(section, "headlines", true)
	var personal = cfg.get_value(section, "personal", true)
	if not (headlines is bool) or not (personal is bool):
		_feedback("Ошибка профиля. Настройки не изменены.", true)
		return false
	tweak_levels = values
	banner_on = headlines
	personal_cards = personal
	_commit_controls("Загружен слот %d." % slot)
	return true


func _tweak_value(key: String):
	var t := _tweak(key)
	return t["values"][int(tweak_levels.get(key, _default_level(key))) - 1]


func _apply_tweaks() -> void:
	BASE_RESIST = float(_tweak_value("boss_hp")) / 100.0
	ARMOR_SCALE = float(_tweak_value("scale"))
	head_armor = float(_tweak_value("helmet"))
	SPEED_PUSH = float(_tweak_value("speed"))
	SPARTAN_DAMAGE = SPARTAN_DAMAGE_BASE * float(_tweak_value("kick"))
	SPARTAN_LAUNCH = SPARTAN_LAUNCH_BASE * float(_tweak_value("kick"))
	ZOMBIE_DAMAGE = float(_tweak_value("zombie"))
	round_seconds = int(_tweak_value("round"))
	wins_needed = int(_tweak_value("wins"))
	join_window = float(_tweak_value("live_join"))
	ready_wait = float(_tweak_value("ready_wait"))
	last_trigger = float(_tweak_value("last_at"))
	comeback_ratio = int(_tweak_value("comeback"))
	helmet_delay = float(_tweak_value("helmet_back"))
	news_interval = float(_tweak_value("news_gap"))
	if int(_tweak_value("rare_events")) == 0:
		_rare_cancel()
	if not banner_on:
		rare_news = ""
	if is_instance_valid(gm):
		gm.setup_length = int(_tweak_value("setup_time"))
		gm.win_length = int(_tweak_value("win_time"))
		gm.round_length = round_seconds
		gm.target_profits = wins_needed * 1000


func _tweak_text(key: String) -> String:
	var t := _tweak(key)
	var level := int(tweak_levels.get(key, _default_level(key)))
	return "%s  /  %s:  %s%s" % [SETTING_NAMES[key], t.title, t.shows[level - 1], "  ·  далее" if t.later else ""]


func _tweak_changed(value: float, key: String) -> void:
	tweak_levels[key] = clampi(int(value), 1, 4)
	var delayed: bool = _tweak(key).later and not (key == "rare_events" and value == 1.0)
	_commit_controls("Сохранено для следующего этапа." if delayed else "Настройка сохранена и применена.")


func _reset_tweaks() -> void:
	_apply_preset("Стандарт")


func _admin_tweak(parent: Control, t: Dictionary) -> void:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", 13)
	label.tooltip_text = t["tip"]
	label.mouse_filter = Control.MOUSE_FILTER_STOP
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(label)
	var slider := HSlider.new()
	slider.min_value = 1
	slider.max_value = 4
	slider.step = 1
	slider.tick_count = 4
	slider.ticks_on_borders = true
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.custom_minimum_size = Vector2(0, 19)
	slider.scrollable = false
	slider.tooltip_text = t["tip"]
	slider.set_value_no_signal(int(tweak_levels.get(t["key"], _default_level(t["key"]))))
	slider.value_changed.connect(_tweak_changed.bind(t["key"]))
	parent.add_child(slider)
	tweak_labels[t["key"]] = [slider, label]
	label.text = _tweak_text(t["key"])


# The kit numbers (SAW_KITS, KICK_KITS and so on) refer to classes by their place in JUGG_KITS. If the
# list is ever reordered and a number is missed, say so loudly instead of giving a class the wrong ability.
func _check_kits() -> void:
	var expect := {0: "Lumberjack", 1: "Bulwark", 2: "Fumigator", 3: "Butcher", 4: "Marksman", 5: "Pyromaniac",
			6: "Surgeon", 7: "Spartan", 8: "Gravedigger", 9: "Demolisher", 10: "Terminator", 11: "Gambler", 12: "Twins", 13: "Executioner",
			RAM_KIT: "Ram", SENTINEL_KIT: "Sentinel", PHOENIX_KIT: "Phoenix", MENDER_KIT: "Mender",
			SAPPER_KIT: "Sapper", WRAITH_KIT: "Wraith", HOUND_KIT: "Hound", COLLECTOR_KIT: "Collector",
			VAMP_KIT: "Vampire", SMOKE_ART_KIT: "Smoke Artist", PUB_KIT: "Pub Owner",
			PINATA_KIT: "Pinata", REWIND_KIT: "Rewinder", TRAFFIC_KIT: "Traffic Cop",
			TAX_KIT: "Taxman", RAGE_KIT: "Berserker", SANTA_KIT: "Bad Santa",
			INSPECT_KIT: "Inspector", COMBO_KIT: "Combo King", DJ_KIT: "DJ"}
	for i in expect:
		if i >= JUGG_KITS.size() or not String(JUGG_KITS[i][0]).contains(expect[i]):
			push_error("[JuggernautMod] class %d should be the %s, check JUGG_KITS and the kit number constants" % [i, expect[i]])
			_log("WARNING: class %d is not the %s" % [i, expect[i]])
	if NECRO_KIT != 8 or BUTCHER_KIT != 3 or not KICK_KITS.has(7) or not SAW_KITS.has(0):
		_log("WARNING: a kit number constant does not match the class list")


# ---------------------------------------------------------------- Juggernaut toughness

# One pool per participant, bound to one body for the entire round.
# The owner still simulates native vitality. Never overwrite a remote blood
# value, resend a discarded hit, or create a body in response to a death.
# Stock cash notifications begin fading at four seconds.
const HP_REFRESH := 3.5
var boss_hp := {}
const SECOND_TWIN_HP := 200
var hp_limit := 1000
var intel_clock := 0.0

func _reset_hp() -> void:
	hitlog.finish_all()
	_rare_cancel()
	propane_round += 1
	propane_issued.clear()
	quirk_lives.clear()
	quirk_clock = 0.0
	if Network.get("juggernaut_damage") == _host_hit:
		Network.set("juggernaut_damage", Callable())
	boss_hp.clear()
	hunter_scores.clear()
	boss_scores.clear()
	observed_hits.clear()
	scored_victims.clear()
	score_sequence = 0
	intel_clock = 0.0


func _primary_hp(hunters: int) -> int:
	var extra := maxi(hunters - 4, 0) * int(_tweak_value("hp_auto"))
	return clampi(int(_tweak_value("boss_hp")) + extra, 1000, 3500)


func _join_open(elapsed: float) -> bool:
	return not last_stand and elapsed < join_window


func _last_due(left: float) -> bool:
	return not last_stand and last_trigger > 0.0 and left <= last_trigger


func _comeback_due(alive_count: int) -> bool:
	return not comeback_done and started_hunters >= 3 and alive_count > 0 and comeback_ratio > 0 and alive_count * comeback_ratio <= started_hunters


func _helmet_due(elapsed: float) -> bool:
	return helmet_delay > 0.0 and elapsed >= helmet_delay


func _begin_hp() -> void:
	_reset_hp()
	if not Network.is_host or game_ended or gm.current_phase != PH.INGAME:
		return
	hp_limit = _primary_hp(started_hunters)
	for id in [jugg_id, twin_id]:
		if id <= 0 or boss_hp.has(id):
			continue
		var h = Globals.get_human_by_id(id)
		if not is_instance_valid(h) or h.team != JUGG or not h.alive:
			_log("HP: missing live SMOG body for %s" % id)
			continue
		_register_boss(h)
	if gm is GamemodeManager:
		for id in gm.player_stats:
			if gm.get_player_stat(id, "team") == HUNTER:
				_record_hunter(id)
	Network.set("juggernaut_damage", _host_hit)
	_log("HOST HP: primary=%d, second=%d, roles=%d" % [hp_limit, SECOND_TWIN_HP if jugg_kit == TWINS_KIT and twin_id > 0 else 0, boss_hp.size()])


func _register_boss(h: Human) -> void:
	var secondary := jugg_kit == TWINS_KIT and twin_id > 0 and h.id == twin_id and h.id != jugg_id
	var cap := SECOND_TWIN_HP if secondary else hp_limit
	var nick := _name_of(h.id).replace("\n"," ").replace("\r"," ").strip_edges().left(16)
	boss_scores[h.id] = {"nick": nick, "damage":0.0, "kills":0, "seconds":-1}
	boss_hp[h.id] = {"body": h, "max_hp": cap, "hp": float(cap), "blood": clampf(h.blood, 0.0, 100.0),
			"last": cap, "delay": 0.0, "refresh": 0.0, "display": 0, "warned": 100, "warning_delay": 0.0,
			"cooldown": 0.0, "impact": 0.0, "duration": 0.0,
			"quiet": 6.0, "reserve": 200.0, "shield": 0.0, "saved": false, "cycle": 0.0,
			"window": 0.0, "stage": 0, "chain": 0, "mark": -1.0, "budget": 300.0, "gift": ""}
	_hp_message(h.id, "JUGGERNAUT: %d HP. One life." % cap)
	var mode := _hp_mode(h.id)
	if mode != 0:
		_hp_display(h.id, boss_hp[h.id], cap, mode)


func _hp_message(id: int, message: String) -> void:
	if is_instance_valid(Globals.get_player_by_id(id)):
		Globals.send_system_message(id, message)


# Called before the original Network serializes a host damage broadcast.
# Bullets have already applied helmet / armour and chosen the damage type.
# Do not hit the vanilla bones as well: that would break the head or trigger
# a second, independent death on the victim's machine.
func _host_hit(bone: HumanBone, args: Array, method: String) -> bool:
	if not Network.is_host or game_ended or not is_instance_valid(gm) or gm.current_phase != PH.INGAME:
		return false
	var h = bone.human
	# Secondary bone calls are nested inside the original hit. Only the
	# outer call should measure the change in blood across the whole hit.
	if is_instance_valid(h) and h.team == HUNTER and args.size() > 3 and int(args[3]) <= 1:
		return false
	if method == "after_damage":
		if is_instance_valid(h):
			_finish_hit(h)
		return false
	if method == "RPC_take_damage" and is_instance_valid(h) and h.team == HUNTER:
		hitlog.begin_local(bone, args)
		_observe_hit(bone, args)
		return false
	if not is_instance_valid(h) or h.team != JUGG or not boss_hp.has(h.id) or args.is_empty():
		return false
	var state: Dictionary = boss_hp[h.id]
	if state.body != h or not h.alive:
		return false
	# A physical shove can cause a second impact against a wall, computed
	# locally by the owner. Keep the visual flinch but omit host bone impulses.
	if method == "RPC_remote_apply_impulse":
		return true
	if h.protected or state.hp <= 0.0 or (args.size() > 3 and int(args[3]) <= 1):
		return true
	var kind := int(args[1]) if args.size() > 1 else HumanBone.DAMAGETYPE.SHARP
	var damage := float(args[0]) * 0.8 * float(bone.blood_multiplier) / maxf(float(bone.damage_resistance), 0.001)
	match kind:
		HumanBone.DAMAGETYPE.BRUISE: damage *= 0.5
		HumanBone.DAMAGETYPE.GRENADE: damage *= 4.0
		HumanBone.DAMAGETYPE.TRAUMA: damage *= 0.125
		HumanBone.DAMAGETYPE.SHARP, HumanBone.DAMAGETYPE.GAS, HumanBone.DAMAGETYPE.BURN: pass
		_: return false
	if jugg_kit == SAPPER_KIT and kind in [HumanBone.DAMAGETYPE.GRENADE, HumanBone.DAMAGETYPE.BURN]:
		damage *= 0.25
	if h.is_vip:
		damage *= 0.5
	if not is_finite(damage) or damage < 0.0:
		return true
	_queue_impact(state, bone, kind, damage)
	if damage == 0.0:
		return true
	var source_id := 0
	if args.size() > 2 and not str(args[2]).is_empty():
		var shooter = bone.get_node_or_null(NodePath(args[2]))
		if shooter is Player and shooter.id > 0:
			source_id = shooter.id
			h.death_contributors.append(shooter.id)
			if bone.is_head:
				Globals.log_action(shooter.id, Globals.ACTION_TYPE.HEADSHOT, 1)
			Globals.log_action(h.id, Globals.ACTION_TYPE.HURT, 1)
	var before := float(state.hp)
	hitlog.begin_local(bone, args)
	_spend_hp(state, damage)
	hitlog.finish(h)
	_credit_hunter(source_id, before - float(state.hp), bone.is_head)
	return true


func _spend_hp(state: Dictionary, damage: float) -> void:
	if state.hp <= 0.0 or damage <= 0.0:
		return
	match jugg_kit:
		SENTINEL_KIT:
			if state.quiet >= 6.0:
				damage *= 0.2
		WRAITH_KIT:
			if state.cycle >= 12.0:
				damage *= 0.5
		TRAFFIC_KIT:
			if state.window > 0.0:
				damage *= 0.5
		RAGE_KIT:
			if state.window > 0.0:
				damage *= 0.6
		INSPECT_KIT:
			state.stage += 1
			if state.stage % 5 == 0:
				return
		COLLECTOR_KIT, TAX_KIT, DJ_KIT:
			var absorbed := minf(state.shield, damage)
			state.shield -= absorbed
			damage -= absorbed
		PHOENIX_KIT:
			if not state.saved and damage >= state.hp:
				state.saved = true
				state.hp = state.max_hp * 0.15
				_hp_message(state.body.id, "PHOENIX: last stand! %d HP" % ceili(state.hp))
				return
	state.quiet = 0.0
	state.hp = maxf(0.0, state.hp - damage)
	if state.hp <= 0.000001:
		state.hp = 0.0
		# Finish the original hit (including flinch) first.
		_finish_boss.call_deferred(state.body, state)


func _finish_boss(h, state: Dictionary) -> void:
	if not Network.is_host or not is_instance_valid(h) or not h.alive or game_ended:
		return
	if not is_instance_valid(gm) or gm.current_phase != PH.INGAME or not is_same(boss_hp.get(h.id), state):
		return
	if state.hp == 0.0 and state.body == h:
		# The stock TDM kill handler expects a still-connected contributor.
		while not h.death_contributors.is_empty() and not is_instance_valid(Globals.get_human_by_id(h.death_contributors[-1])):
			h.death_contributors.pop_back()
		_log("HOST HP: %s 0/%d, sending final kill" % [h.id, state.max_hp])
		Network.send(0, h, "RPC_kill")


# Resolve a batch of pellet or splash hits to the strongest single cue.
# This is a camera offset on the owner, never a physics impulse.
func _queue_impact(state: Dictionary, bone: HumanBone, kind: int, damage: float) -> void:
	if kind == HumanBone.DAMAGETYPE.BURN or kind == HumanBone.DAMAGETYPE.GAS:
		return
	var strength := 0.032 + 0.016 * clampf(damage / 120.0, 0.0, 1.0)
	var seconds := 0.20
	if kind == HumanBone.DAMAGETYPE.GRENADE:
		strength = 0.054
		seconds = 0.28
	elif damage <= 0.0 or kind == HumanBone.DAMAGETYPE.BRUISE or kind == HumanBone.DAMAGETYPE.TRAUMA:
		strength = 0.019
		seconds = 0.15
	elif bone.is_head:
		strength = 0.060
		seconds = 0.24
	if strength > state.impact:
		state.impact = strength
		state.duration = seconds


func _impact_tick(state: Dictionary, delta: float) -> void:
	state.cooldown = maxf(0.0, state.cooldown - delta)
	var strength := float(state.impact)
	state.impact = 0.0
	if strength <= 0.0 or state.cooldown > 0.0:
		return
	var scale := float(_tweak_value("impact"))
	if scale <= 0.0:
		return
	var h = state.body
	Network.send(h.id, h, "RPC_shake_screen", [float(state.duration), strength * scale])
	state.cooldown = maxf(0.16, float(state.duration))


func _hp_mode(id: int) -> int:
	if not (gm is GamemodeManager) or not gm.player_stats.has(id):
		return 0
	return int(_tweak_value("hp_display"))


func _hp_display(id: int, state: Dictionary, hp: int, mode: int) -> void:
	state.display = mode
	var cap := int(state.max_hp)
	if mode == 0:
		_hp_message(id, "JUGGERNAUT HP: %d/%d" % [hp, cap])
		state.delay = 2.0
		return
	var label := "HP %d/%d" % [hp, cap]
	if mode != 3:
		var filled := clampi(roundi(6.0 * hp / cap), 1, 6 if hp == cap else 5)
		label += " [" + "█".repeat(filled) + "░".repeat(6 - filled) + "]"
	# The stock popup appends its currency suffix to the signed delta. Send
	# the real cash balance unchanged. Never write into player_stats.
	var cash := int(gm.get_player_stat(id, "cash"))
	Network.send(id, gm, "RPC_update_player_cash", [cash, hp - int(state.last), label])
	state.refresh = HP_REFRESH
	# A neutral refresh should never delay the next actual hit.
	state.delay = 0.20 if hp != state.last else 0.0


func _warn_hp(id: int, state: Dictionary, hp: int) -> void:
	var mode := int(_tweak_value("hp_display"))
	if mode == 0 or mode == 2 or not (gm is GamemodeManager) or not is_instance_valid(gm.context_menu):
		return
	# One warning per threshold per body. A big hit skips stale higher alerts.
	var percent := 100.0 * hp / float(state.max_hp)
	var threshold := 10 if percent <= 10.0 else (25 if percent <= 25.0 else (50 if percent <= 50.0 else 100))
	if threshold < state.warned and state.warning_delay <= 0.0:
		state.warned = threshold
		state.warning_delay = 6.0
		var text := "CRITICAL HP" if threshold == 10 else "LOW HP"
		Network.send(id, gm.context_menu, "RPC_remote_add_announcement_to_queue", ["%s - %d%% OR LESS" % [text, threshold]])



# Party effects live on the registered body. Timers end with the HP pool.
const PARTY_BANNERS := {
	"moon":"BLOOD MOON! THE VAMPIRE DRAINS 50% FOR SIX SECONDS.",
	"smoke":"NOW YOU SEE HIM. SMOKE SCREEN AND FOUR SECONDS OF SPEED!",
	"pub":"HAPPY HOUR! TWO FREE BEERS. CATCH THE OWNER IF YOU CAN.",
	"pinata":"PINATA! FREE MEDICAL SUPPLIES AT THE BOSS. MIND THE BOSS.",
	"record":"REWIND POINT SAVED. SIX SECONDS TO FINISH THE JOB!",
	"rewind":"TIME SLIP! THE REWINDER RECOVERS UP TO 80 LOST HP.",
	"red":"RED LIGHT! HALF DAMAGE FOR FOUR SECONDS.",
	"green":"GREEN LIGHT! FULL DAMAGE AGAIN. HERE HE COMES!",
	"rage":"BERSERKER RAGE! TEN SECONDS OF SPEED AND DAMAGE RESISTANCE.",
	"candy":"SANTA DROPPED A MEDKIT. NO RECEIPT REQUIRED.",
	"coal":"YOU GOT COAL. INHALE RESPONSIBLY.",
	"sleigh":"SANTA FOUND THE SLEIGH. SIX SECONDS OF SPEED!",
	"bass":"BASS DROP! 50 SHIELD AND SPEED FOR THREE SECONDS."
}
const PARTY_DROPS := {"pub":["beer","beer"], "pinata":["bandage","stimulants"], "candy":["medkit"]}


func _party_drain(id: int, loss: float) -> void:
	if jugg_kit not in [VAMP_KIT, TAX_KIT] or loss <= 0.0 or not boss_hp.has(id):
		return
	var st: Dictionary = boss_hp[id]
	if st.hp <= 0.0 or not is_instance_valid(st.body) or not st.body.alive:
		return
	if jugg_kit == TAX_KIT:
		st.shield = minf(100.0, st.shield + loss * 0.25)
	else:
		var before := float(st.hp)
		_heal_hp(id, minf(st.budget, loss * (0.5 if st.window > 0.0 else 0.25)))
		st.budget = maxf(0.0, float(st.budget) - (float(st.hp) - before))


func _party_kill(id: int) -> void:
	if jugg_kit != COMBO_KIT or not boss_hp.has(id):
		return
	var st: Dictionary = boss_hp[id]
	if st.hp <= 0.0 or not is_instance_valid(st.body) or not st.body.alive:
		return
	st.chain = mini(3, st.chain + 1) if st.window > 0.0 else 1
	st.window = 10.0
	_heal_hp(id, 20.0 * st.chain)
	if st.chain > 1:
		boost_time = maxf(boost_time, 3.0)
	_hp_message(id, "COMBO x%d | Next kill within 10 seconds!" % st.chain)


func _party_step(st: Dictionary, delta: float) -> String:
	if st.hp <= 0.0:
		return ""
	st.cycle += delta
	var active := float(st.window) > 0.0
	st.window = maxf(0.0, float(st.window) - delta)
	match jugg_kit:
		VAMP_KIT:
			if st.cycle >= 24.0:
				st.cycle = 0.0
				st.window = 6.0
				return "moon"
		SMOKE_ART_KIT:
			if st.cycle >= 18.0:
				st.cycle = 0.0
				boost_time = maxf(boost_time, 4.0)
				return "smoke"
		PUB_KIT:
			if st.cycle >= 22.0:
				st.cycle = 0.0
				boost_time = maxf(boost_time, 5.0)
				return "pub"
		PINATA_KIT:
			if st.stage < 3 and st.hp <= hp_limit * (0.75 - 0.25 * st.stage) and st.window <= 0.0:
				st.stage += 1
				st.window = 1.0
				boost_time = maxf(boost_time, 3.0)
				return "pinata"
		REWIND_KIT:
			if st.mark < 0.0 and st.cycle >= 12.0:
				st.mark = st.hp
				st.cycle = 0.0
				return "record"
			if st.mark >= 0.0 and st.cycle >= 6.0:
				_heal_hp(st.body.id, clampf(st.mark - st.hp, 0.0, 80.0))
				st.mark = -1.0
				st.cycle = 0.0
				return "rewind"
		TRAFFIC_KIT:
			if active and st.window <= 0.0:
				boost_time = maxf(boost_time, 4.0)
				st.cycle = 0.0
				return "green"
			if st.cycle >= 8.0 and not active:
				st.window = 4.0
				return "red"
		RAGE_KIT:
			if not st.saved and st.hp <= hp_limit * 0.3:
				st.saved = true
				st.window = 10.0
				boost_time = maxf(boost_time, 10.0)
				return "rage"
		SANTA_KIT:
			if st.cycle >= 20.0:
				st.cycle = 0.0
				var gifts := ["candy", "coal", "sleigh"]
				gifts.erase(st.gift)
				st.gift = gifts.pick_random()
				if st.gift == "sleigh":
					boost_time = maxf(boost_time, 6.0)
				return st.gift
		DJ_KIT:
			if active and st.window <= 0.0:
				st.shield = 0.0
			if st.cycle >= 12.0:
				st.cycle = 0.0
				st.window = 3.0
				st.shield = 50.0
				boost_time = maxf(boost_time, 3.0)
				return "bass"
	return ""


func _party_event(h: Human, event: String) -> void:
	if not is_instance_valid(h.hips) or not h.hips.is_inside_tree():
		return
	_news_text(PARTY_BANNERS[event])
	var pos: Vector3 = h.hips.global_position + Vector3.UP * 0.55
	if event in ["smoke", "coal"]:
		_live_grenade("smoke_grenade", pos, h.player)
	elif PARTY_DROPS.has(event):
		var items: Array = PARTY_DROPS[event]
		for i in items.size():
			Globals.spawn_object(items[i], Network.steam_id, pos + Vector3(0.45 if i else -0.45, 0.0, 0.0))


func _tick_hp(delta: float) -> void:
	if not Network.is_host or game_ended or not is_instance_valid(gm) or gm.current_phase != PH.INGAME:
		return
	for id in boss_hp.keys():
		var state: Dictionary = boss_hp[id]
		var h = state.body
		if not is_instance_valid(h) or not h.alive or state.hp <= 0.0:
			if boss_scores.has(id) and boss_scores[id].seconds < 0:
				boss_scores[id].seconds = int(round_clock)
			continue
		# Account for observed native losses (e.g. falls). Clients can apply
		# these locally before any host callback. Do not count regeneration.
		var blood := clampf(h.blood, 0.0, 100.0)
		_spend_hp(state, float(state.blood) - blood)
		var hurt := blood < float(state.blood)
		state.blood = blood
		if state.hp <= 0.0:
			continue
		if jugg_kit == WRAITH_KIT:
			# Start with 12s of normal play, then 3s active every 12s.
			state.cycle += delta
			if state.cycle >= 15.0:
				state.cycle = 3.0 + fmod(state.cycle - 15.0, 12.0)
			if state.cycle >= 12.0 and state.cycle - delta < 12.0:
				boost_time = maxf(boost_time, 15.0 - state.cycle)
				_hp_message(id, "WRAITH: speed and half damage for 3s")
		elif not hurt and jugg_kit in [MENDER_KIT, SENTINEL_KIT]:
			state.quiet += delta
			if jugg_kit == MENDER_KIT and state.quiet > 5.0 and state.reserve > 0.0:
				var amount := minf(state.reserve, 8.0 * minf(delta, state.quiet - 5.0))
				var before: float = state.hp
				_heal_hp(id, amount)
				state.reserve -= state.hp - before
		if jugg_kit >= VAMP_KIT:
			var event := _party_step(state, delta)
			if not event.is_empty():
				_party_event(h, event)
		_impact_tick(state, delta)
		state.warning_delay = maxf(0.0, state.warning_delay - delta)
		if state.warning_delay <= 0.0 and state.hp <= state.max_hp * 0.5 and state.warned > 10:
			_warn_hp(id, state, ceili(state.hp))
		state.delay = maxf(0.0, state.delay - delta)
		var hp := ceili(state.hp)
		state.refresh = maxf(0.0, state.refresh - delta)
		var mode := _hp_mode(id)
		if mode != state.display:
			state.delay = 0.0
			state.refresh = 0.0
			state.display = mode
		var changed: bool = hp != state.last and state.delay <= 0.0
		if hp > 0 and (changed or (mode != 0 and state.refresh <= 0.0)):
			_hp_display(id, state, hp, mode)
			state.last = hp


func _hound_ping(distance: float) -> String:
	if distance <= 12.0:
		boost_time = maxf(boost_time, 4.0)
		return "HOUND: %d m. Sprint for 4s!" % roundi(distance)
	return "HOUND: nearest hunter %d m" % roundi(distance)


const INTEL_ROLES := ["Tracker", "Analyst", "Watchman", "Spotter", "Lookout", "Profiler", "Lag Detector", "Accountant"]

func _intel_text(role: String, distance: float, state: Dictionary, elevation := 0.0) -> String:
	match role:
		"Lag Detector": return "NOT LAG: boss %d m away" % roundi(distance)
		"Accountant": return "BALANCE: %d HP + %d shield" % [ceili(state.hp), ceili(state.shield)]
		"Watchman":
			return "WATCHMAN: boss within 18 m!" if distance <= 18.0 else ""
		"Spotter":
			if distance <= 25.0:
				return "SPOTTER: %d m, %d%% HP" % [roundi(distance), ceili(100.0 * state.hp / float(state.get("max_hp", hp_limit)))]
		"Lookout":
			if absf(elevation) < 2.0:
				return "LOOKOUT: boss at your height"
			return "LOOKOUT: boss %d m %s" % [roundi(absf(elevation)), "above" if elevation > 0.0 else "below"]
		"Profiler":
			var head = state.body.head
			var helmet := "on" if is_instance_valid(head) and head.armor > 0.0 else "off"
			return "PROFILER: helmet %s, shield %d" % [helmet, ceili(state.shield)]
		"Tracker": return "TRACKER: nearest boss %d m" % roundi(distance)
		"Analyst": return "ANALYST: nearest boss %d%% HP" % ceili(100.0 * state.hp / float(state.get("max_hp", hp_limit)))
	return ""


# One low-frequency sweep. Send only to the player who owns the perk.
func _tick_intel(delta: float) -> void:
	intel_clock += delta
	if intel_clock < 8.0:
		return
	intel_clock = 0.0
	var scan := jugg_kit == HOUND_KIT
	for index in (active_cards.keys() if personal_round else hunter_offer):
		if HUNTER_KITS[index][0] in INTEL_ROLES:
			scan = true
	if not scan or boss_hp.is_empty():
		return
	var closest := INF
	for hunter in Globals.get_all_humans():
		if hunter.id <= 0 or not hunter.alive or hunter.team != HUNTER or _is_zombie(hunter):
			continue
		var role := _kit_name(hunter)
		if jugg_kit != HOUND_KIT and role not in INTEL_ROLES:
			continue
		var nearest := INF
		var target := {}
		for state in boss_hp.values():
			var boss = state.body
			if not is_instance_valid(boss) or not boss.alive or state.hp <= 0.0:
				continue
			var distance: float = hunter.hips.global_position.distance_to(boss.hips.global_position)
			if distance < nearest:
				nearest = distance
				target = state
		if target.is_empty():
			continue
		closest = minf(closest, nearest)
		var report := _intel_text(role, nearest, target, target.body.hips.global_position.y - hunter.hips.global_position.y)
		if not report.is_empty():
			_hp_message(hunter.id, report)
	if jugg_kit == HOUND_KIT and is_finite(closest):
		_hp_message(jugg_id, _hound_ping(closest))


func _heal_hp(id: int, amount: float) -> void:
	if not boss_hp.has(id) or amount <= 0.0:
		return
	var state: Dictionary = boss_hp[id]
	if state.hp > 0.0 and is_instance_valid(state.body) and state.body.alive:
		state.hp = minf(float(state.max_hp), state.hp + amount)


func _boss_died(h: Human) -> void:
	if not boss_hp.has(h.id):
		return
	var state: Dictionary = boss_hp[h.id]
	if state.body != h:
		return
	if state.hp > 0.0:
		_log("NATIVE DEATH: %s had %.2f/%d host HP, blood %.2f, head disabled=%s" % [h.id, state.hp, state.max_hp, h.blood, h.head.disabled])
	state.hp = 0.0


func _fit_body_armor(h) -> void:
	for bone in h.bones.get_children():
		if bone is HumanBone and bone != h.head:
			bone.armor = 40.0
	for bone in [h.hips,h.tummy,h.midsection,h.shoulders]:
		bone.armor = 100.0 + 10.0 * (ARMOR_SCALE / 3.0) * mini(started_hunters,10)


# Lumberjack sprint, speed boosts and rage: small forward nudges sent with the game's own message.
func _speed(delta: float, jugg) -> void:
	boost_time = maxf(boost_time - delta, 0.0)
	speed_clock += delta
	if speed_clock < 0.1:
		return
	var dt := speed_clock
	speed_clock = 0.0
	var pos: Vector3 = jugg.hips.global_position
	var vel: Vector3 = (pos - last_pos) / dt
	last_pos = pos
	vel.y = 0.0
	var fraction := float(boss_hp[jugg.id].hp) / float(boss_hp[jugg.id].max_hp) if boss_hp.has(jugg.id) else 1.0
	var rage := clampf((0.7 - fraction) / 0.7, 0.0, 1.0)
	var strength: float = rage * 0.5
	if SPEED_KITS.has(jugg_kit):
		strength += 2.0  # heavy gear holds him back, so the fast classes need a real push
	if jugg_kit == 0:
		strength += 1.5 + (1.5 if frenzy else 0.0)  # the Lumberjack must be able to catch runners, and lunges when close
	if boost_time > 0.0:
		strength += 1.0
	if strength <= 0.0 or jugg.is_ragdoll or jugg.current_state != Human.STATE.STANDING:
		return
	var speed: float = vel.length()
	if speed < 0.6 or speed > 8.0:
		return
	Network.send(0, jugg, "RPC_apply_velocity", [vel.normalized() * SPEED_PUSH * strength, NodePath("")])


# ---------------------------------------------------------------- class gimmicks

func _run_gimmick(jugg) -> void:
	var data = TIMED.get(jugg_kit)
	if data != null and jugg_kit == GAMBLER_KIT and gimmick_clock < data[0]:
		var left: int = ceili(data[0] - gimmick_clock)   # a 10 ... 1 countdown in his chat between rolls
		if left >= 1 and left != gamble_count:
			gamble_count = left
			Globals.send_system_message(jugg_id, str(left))
	if data == null or gimmick_clock < data[0]:
		return
	gimmick_clock = 0.0
	gamble_count = 0
	match data[1]:
		"gas":
			var close := false
			for human in Globals.get_all_humans():
				if human != jugg and human.alive and human.team == HUNTER \
						and human.hips.global_position.distance_to(jugg.hips.global_position) <= 10.0:
					close = true
					break
			if not close:
				gimmick_clock = data[0] - 2.0  # nobody near: check again shortly
				return
			Globals.spawn_object("tear_gas_propagule", 1, jugg.hips.global_position + Vector3(0.0, 0.3, 0.0))
		"gamble":
			_gamble(jugg)


# Hunter Chaos: no global status edits. Decisions are per body, not per Steam ID.
const QUIRK_FIRST := 120
const QUIRK_COUNT := 16
const QUIRK_DROPS := {"donor":["medkit","stimulants"], "spill":["bandage"], "prize":["stimulants"]}
const QUIRK_PHOTOS := ["hop", "jack", "nap", "drop", "panic", "slide", "faint", "hiccup", "rocket"]
var quirk_clock := 0.0
var quirk_lives := {}


func _quirk_new(role: String, blood: float) -> Dictionary:
	return {"role":role, "used":0, "dead":false, "last":blood, "timer":0.0,
			"ready":0.0, "charge":0.0, "push":Vector3.ZERO, "dir":Vector3.ZERO, "count":0}


func _quirk_life(h: Human, role: String) -> Dictionary:
	var key := h.get_instance_id()
	if not quirk_lives.has(key):
		quirk_lives[key] = _quirk_new(role, h.blood)
	return quirk_lives[key]


func _quirk_role(h: Human) -> String:
	if h.id <= 0 or h.team != HUNTER or _is_zombie(h):
		return ""
	var idx := _hunter_index(h.id)
	if idx < QUIRK_FIRST or idx >= QUIRK_FIRST + QUIRK_COUNT:
		return ""
	return HUNTER_KITS[idx][0]


func _quirk_step(s: Dictionary, dt: float, vel: Vector3, pose: int, blood: float, toward: Vector3) -> String:
	if s.dead or blood <= 0.0:
		return ""
	var lost := float(s.last) - blood
	s.last = blood
	s.ready = maxf(0.0, float(s.ready) - dt)
	s.timer = maxf(0.0, float(s.timer) - dt)
	s.push = Vector3.ZERO
	var walking := pose == Human.STATE.STANDING
	var low := pose == Human.STATE.CROUCHING
	var flat := Vector3(vel.x, 0.0, vel.z)
	var speed := flat.length()
	var moving := walking and speed > 0.6 and speed < 9.0
	var distance := toward.length()
	var dir := Vector3(toward.x, 0.0, toward.z).normalized()
	match s.role:
		"Pogo Pirate":
			if s.used == 0:
				s.used = 1
				s.ready = 5.0
				return "leg"
			if moving and s.ready <= 0.0:
				s.ready = 5.0
				s.push = flat.normalized() * 2.0 + Vector3.UP * 2.6
				return "hop"
		"Jack in the Box", "Squat Doctor", "Crouch Rocket":
			if s.ready > 0.0:
				return ""
			if low:
				s.charge += dt
				return ""
			var held := float(s.charge)
			s.charge = 0.0
			if not walking:
				s.timer = 0.0
				return ""
			if s.role == "Jack in the Box" and held >= 1.0:
				s.push = Vector3.UP * 4.8
				s.ready = 7.0
				return "jack"
			if s.role == "Crouch Rocket":
				if held >= 2.0:
					s.timer = 1.0
				if moving and s.timer > 0.0:
					s.push = flat.normalized() * 4.2
					s.timer = 0.0
					s.ready = 9.0
					return "rocket"
			if s.role == "Squat Doctor" and held >= 0.2 and blood < 100.0 and s.used < 3:
				s.count += 1
				if s.count >= 3:
					s.count = 0
					s.used += 1
					s.ready = 6.0
					return "heal"
		"Narcoleptic":
			s.charge = s.charge + dt if (walking or low) and speed < 0.3 and s.ready <= 0.0 else 0.0
			if s.charge >= 6.0:
				s.charge = 0.0
				s.ready = 8.0
				return "nap"
		"Butterfingers":
			if blood < 60.0 and s.used == 0:
				s.used = 1
				return "drop"
		"Panic Spring", "Boss Magnet", "Drama Queen":
			if s.role == "Drama Queen" and s.used == 1 and s.timer <= 0.0 and walking:
				s.used = 2
				s.push = s.dir * 3.4
				return "escape"
			if not walking or s.ready > 0.0 or dir.is_zero_approx():
				return ""
			if s.role == "Panic Spring" and distance <= 6.0:
				s.ready = 12.0
				s.push = -dir * 3.8 + Vector3.UP * 1.5
				return "panic"
			if s.role == "Boss Magnet" and distance >= 4.0 and distance <= 10.0:
				s.ready = 14.0
				s.push = dir * 3.0
				return "magnet"
			if s.role == "Drama Queen" and s.used == 0 and distance <= 5.0:
				s.used = 1
				s.dir = -dir
				s.timer = 1.1
				return "faint"
		"Bad Brakes":
			if moving and speed >= 3.0 and s.ready <= 0.0:
				s.charge += dt
				s.dir = flat.normalized()
			else:
				var slip := walking and speed < 0.9 and float(s.charge) >= 1.0
				s.charge = 0.0
				if slip:
					s.ready = 6.0
					s.push = s.dir * 3.3
					return "slide"
		"Human Airbag":
			if pose == Human.STATE.FALLING and vel.y < -6.0 and vel.y > -35.0 and s.ready <= 0.0:
				s.ready = 8.0
				s.push = Vector3.UP * 4.0
				return "airbag"
		"Loose Pockets":
			if lost >= 5.0 and s.used < 3 and s.ready <= 0.0:
				s.used += 1
				s.ready = 3.0
				return "spill"
		"Hiccups":
			s.charge += dt
			if walking and s.charge >= 11.0:
				s.charge = 0.0
				s.count += 1
				s.push = Vector3(1.4 if s.count % 2 else -1.4, 2.2, 0.0)
				return "hiccup"
		"Marathon Man":
			if moving and s.used < 2:
				s.charge += speed * dt
				if s.charge >= 35.0:
					s.charge -= 35.0
					s.used += 1
					return "prize"
	return ""


func _quirk_death(s: Dictionary) -> String:
	if s.dead:
		return ""
	s.dead = true
	match s.role:
		"Organ Donor": return "donor"
		"Smoke Will": return "will"
	return ""


func _quirk_apply(h: Human, s: Dictionary, event: String) -> void:
	if event.is_empty() or not Network.is_host or game_ended or not is_instance_valid(h) or h.team != HUNTER or h.id <= 0:
		return
	if not is_instance_valid(gm) or gm.current_phase != PH.INGAME or _is_zombie(h):
		return
	if event not in ["donor", "will"] and (not h.alive or h.is_arrested or h.protected):
		return
	if event == "leg":
		if not h.severed_groups.get("legL",false) and not h.severed_groups.get("legR",false):
			_cut_limb(h, ["legL", "legR"].pick_random())
	elif event == "nap" or event == "faint":
		Network.send(0, h, "RPC_stun", [1.2 if event == "nap" else 0.9])
	elif event == "drop":
		Network.send(0, h, "RPC_disarm")
	elif event == "heal":
		Network.send(0, h.tummy, "RPC_heal", [HumanBone.HEALTYPE.MEDKIT, ""])
	elif event == "will" or QUIRK_DROPS.has(event):
		if not is_instance_valid(h.hips) or not h.hips.is_inside_tree():
			return
		var pos: Vector3 = h.hips.global_position + Vector3.UP * 0.45
		if event == "will":
			_live_grenade("smoke_grenade", pos, h.player)
		else:
			var items: Array = QUIRK_DROPS[event]
			for i in items.size():
				Globals.spawn_object(items[i], Network.steam_id, pos + Vector3(0.3 if i else -0.3, 0.0, 0.0))
	elif not s.push.is_zero_approx():
		Network.send(0, h, "RPC_apply_velocity", [s.push, NodePath("")])
	if event in QUIRK_PHOTOS and h.is_inside_tree():
		_joke_photo(h, 0.22, "chaos_" + event)


func _quirk_last(h: Human) -> void:
	if h.team != HUNTER or h.id <= 0:
		return
	var s: Dictionary = quirk_lives.get(h.get_instance_id(), {})
	if s.is_empty():
		var role := _quirk_role(h)
		if role not in ["Organ Donor", "Smoke Will"]:
			return
		s = _quirk_life(h, role)
	_quirk_apply(h, s, _quirk_death(s))


func _tick_quirks(delta: float) -> void:
	if not Network.is_host or game_ended or gm.current_phase != PH.INGAME:
		return
	quirk_clock += delta
	if quirk_clock < 0.2:
		return
	var dt := quirk_clock
	quirk_clock = 0.0
	var enabled := false
	for idx in (active_cards.keys() if personal_round else hunter_offer):
		if idx >= QUIRK_FIRST and idx < QUIRK_FIRST + QUIRK_COUNT:
			enabled = true
			break
	if not enabled:
		return
	for h in Globals.get_all_humans():
		if not h.alive or h.team != HUNTER or h.id <= 0 or not is_instance_valid(h.hips):
			continue
		var role := _quirk_role(h)
		if role.is_empty():
			continue
		var s := _quirk_life(h, role)
		var pos: Vector3 = h.hips.global_position
		var last: Vector3 = s.get("pos", pos)
		s.pos = pos
		if h.protected or h.is_arrested or h.is_ragdoll or dt > 0.8:
			s.last = h.blood
			s.charge = 0.0 if role != "Marathon Man" else s.charge
			continue
		var toward := Vector3.ZERO
		if role in ["Panic Spring", "Boss Magnet", "Drama Queen"]:
			var closest := INF
			for entry in boss_hp.values():
				var boss = entry.body
				if not is_instance_valid(boss) or not boss.alive or entry.hp <= 0.0 or not is_instance_valid(boss.hips):
					continue
				var diff: Vector3 = boss.hips.global_position - pos
				if diff.length_squared() < closest:
					closest = diff.length_squared()
					toward = diff
		var event := _quirk_step(s, dt, (pos - last) / dt, h.current_state, h.blood, toward)
		_quirk_apply(h, s, event)


# Amputee: one random leg is lost at the start of the round. (An arm was tried, but a severed arm glitched and
# shoved him around.) The limb comes off the way the game does it when a bone takes enough damage: a big damage
# message to the bone at the top of the limb (repeat = 1 means no blood loss from it). The game then marks every
# bone of that limb as severed and disabled on every machine, so the limb does not drag along. If the bone does
# not sever, the plain limb-loss message is sent instead.
func _cut_limb(human, limb: String) -> void:
	host_feed.expected(human,limb,_kit_name(human))
	var bone = {"armL": human.upper_arm_L, "armR": human.upper_arm_R, "legL": human.shin_L, "legR": human.shin_R}[limb]
	Network.send(0, bone, "RPC_take_damage", [800.0, HumanBone.DAMAGETYPE.GRENADE, "", 1])
	await get_tree().create_timer(1.5).timeout
	if is_instance_valid(human) and human.alive and not human.severed_groups[limb]:
		Network.send(0, human, "RPC_sever_limb", [limb, 0])
		_log("limb %s needed the fallback message" % limb)


func _amputee(delta: float) -> void:
	amputee_clock += delta
	if amputee_clock < 0.5:
		return
	amputee_clock = 0.0
	if gm.current_phase != PH.INGAME:
		return
	for human in Globals.get_all_humans():
		if human.id == 0 or not human.alive or human.team != HUNTER or _kit_name(human) != "Amputee":
			continue
		var key: int = human.get_instance_id()
		if amputee_done.has(key):
			continue
		var limb: String = ["legL", "legR"].pick_random()
		amputee_done[key] = limb
		_cut_limb(human, limb)
		_joke_photo(human, 1.5, "amputee")
		_log("%s lost %s" % [_name_of(human.id), limb])


# Bulwark: he walks through doors. A door in his way, with him moving at it, takes a huge hit and is thrown
# open (broken) along the way he is going. It uses the same damage and impulse messages as explosions do.
const DOOR_REACH = 1.7    # metres from his hips to the door
const DOOR_SPEED = 1.5    # he must actually be moving
func _bulwark_doors(delta: float) -> void:
	if jugg_kit not in [BULWARK_KIT, RAM_KIT] or gm.current_phase != PH.INGAME:
		return
	door_clock += delta
	if door_clock < 0.1:
		return
	var dt := door_clock
	door_clock = 0.0
	var jugg = Globals.get_human_by_id(jugg_id)
	if jugg == null or not jugg.alive:
		return
	var pos: Vector3 = jugg.hips.global_position
	var vel: Vector3 = (pos - door_pos) / dt
	door_pos = pos
	vel.y = 0.0
	if vel.length() < DOOR_SPEED or vel.length() > 12.0:
		return
	var heading: Vector3 = vel.normalized()
	var now := Time.get_ticks_msec() / 1000.0
	for node in get_tree().get_nodes_in_group("Door"):
		if not (node is Door):
			continue
		var body = node.door_body
		var to_door: Vector3 = body.global_position - pos
		to_door.y = 0.0
		if to_door.length() > DOOR_REACH * 1.6:
			to_door = node.doorknob.global_position - pos
			to_door.y = 0.0
		if to_door.length() > DOOR_REACH or to_door.normalized().dot(heading) < 0.3:
			continue
		if now - float(door_hit.get(node.get_instance_id(), -5.0)) < 1.0:
			continue
		door_hit[node.get_instance_id()] = now
		Network.send(0, body, "RPC_take_damage", [9999.0])
		Network.send(0, body, "RPC_remote_apply_impulse", [heading * 14.0 * body.mass, Vector3.ZERO])
		_log("the Bulwark smashed a door")
		_joke_photo(jugg, 0.5, "door")


# Live joining: a player who arrives while a round is running and the first minutes are not over is put
# on the survivors, spawned at a spawn point away from the Juggernaut and given one of the offered classes
# at random. Later arrivals watch until the next round (the game's own behaviour). The lobby list shows
# "ROUND n - LIVE JOIN" while joining is open.
func _live_join(delta: float) -> void:
	live_clock += delta
	if live_clock < 1.0:
		return
	live_clock = 0.0
	var in_round: bool = (gm.current_phase == PH.SETUP or gm.current_phase == PH.INGAME) and not game_ended and jugg_kit >= 0
	_set_mode_name(in_round)
	if gm.current_phase != PH.INGAME or game_ended or jugg_id < 0:
		return
	var open := _join_open(round_clock)
	_set_status(open)
	if not open:
		return
	for id in gm.get_all_player_ids():
		if round_ids.has(id) or _is_jugg(id) or id == 0:
			continue
		round_ids.append(id)
		var human = Globals.get_human_by_id(id)
		if human != null and human.alive:
			continue
		gm.set_player_stat(id, "team", HUNTER)
		Network.send(id, gm, "RPC_update_joined_team", [HUNTER])
		gm.update_team_member_lists()
		if personal_round:
			_personal_hand(id)
		gm.set_player_stat(id, "kit_index", randi() % 4)
		gm.distributed_kit_player_ids.erase(id)
		gm.respawn_player(id, _camp_spawns(1).slice(0, 1))
		_news_text("%s JOINS THE HUNT." % _name_of(id).to_upper(), HUNTER)
		Globals.send_system_message(id, "You joined mid-round as a survivor.")
		_log("live join: %s" % _name_of(id))
		_give_kit_later(id)


# The Twins: a random survivor (never the last one) is forced onto SMOG as a second Juggernaut. He is put on the
# SMOG team, respawned beside the first one and given the same class card; the kit follows once his body is there.
func _make_twin() -> void:
	twin_id = -1
	twin_hel_for = null
	twin_hel_gone = 0.0
	if jugg_kit != TWINS_KIT or solo_survivor or jugg_id < 0:
		return
	var pool: Array = []
	for id in gm.get_all_player_ids():
		if id != jugg_id and id != 0 and gm.get_player_stat(id, "team") == HUNTER:
			pool.append(id)
	if pool.size() < 2:
		Globals.send_system_message(0, "The Twins found nobody to swap, so he fights alone.")
		return
	twin_id = pool.pick_random()
	hands.erase(twin_id)
	gm.set_player_stat(twin_id, "team", JUGG)
	Network.send(twin_id, gm, "RPC_update_joined_team", [JUGG])
	gm.update_team_member_lists()
	gm.set_player_stat(twin_id, "kit_index", gm.get_player_stat(jugg_id, "kit_index"))
	if not gm.distributed_kit_player_ids.has(twin_id):
		gm.distributed_kit_player_ids.append(twin_id)   # the normal hand-out skips him, the kit comes below
	var spawn = jugg_spawn
	var best_d := 1.0e9
	for group in [gm.level.police_spawnpoints, gm.level.random_spawnpoints, gm.level.bandit_spawnpoints]:
		for sp in group.get_children():
			if is_instance_valid(jugg_spawn) and sp != jugg_spawn:
				var d: float = sp.global_position.distance_to(jugg_spawn.global_position)
				if d >= 1.5 and d < best_d:
					best_d = d
					spawn = sp
	gm.respawn_player(twin_id, [spawn] if is_instance_valid(spawn) else gm.level.police_spawnpoints.get_children())
	_log("the Twins: %s was swapped onto SMOG beside %s" % [_name_of(twin_id), _name_of(jugg_id)])
	Globals.send_system_message(twin_id, "You are the second Twin: 200 HP. Hunt the survivors.")
	_give_twin_kit(twin_id)


func _give_twin_kit(id: int) -> void:
	var serial := deal_serial
	await get_tree().create_timer(0.9).timeout
	if serial != deal_serial or gm.current_phase != PH.INGAME or id != twin_id:
		return
	var h = Globals.get_human_by_id(id)
	var j = Globals.get_human_by_id(jugg_id)
	if h != null and h.alive and j != null and j.alive:
		# the game's spawn point may be a different one (it avoids occupied points), so make sure he really
		# stands beside the first Juggernaut: if he is far away, send him over with the game's own teleport message
		var gap: float = h.hips.global_position.distance_to(j.hips.global_position)
		_log("the Twins: %s landed %.1f m from %s" % [_name_of(id), gap, _name_of(jugg_id)])
		if gap > 6.0:
			var side: Vector3 = j.hips.global_transform.basis.x.normalized() * 1.5
			Network.send(0, h, "RPC_teleport_to", [j.hips.global_position + side + Vector3(0.0, 0.5, 0.0), j.global_rotation])
			_log("the Twins: teleported %s to %s" % [_name_of(id), _name_of(jugg_id)])
	if h != null and h.alive:
		gm.distributed_kit_player_ids.erase(id)
		gm.distribute_kit(h)


# Fire: a burning body only goes out when it moves fast (the game takes speed off the flames), and every burn
# tick feeds the flames, so a Juggernaut who stands still burns for ever and bleeds to death. Both Juggernauts
# are put out after a short burn. When the host is the Juggernaut his bones are cleared directly; for anyone
# else the host hops him (the game's own velocity message, speed is what puts flames out) to help put out the fire.
var burn_time := {}
var burn_hop := {}
func _fireproof(delta: float, human) -> void:
	var burning := false
	for bone in human.bones.get_children():
		if bone is HumanBone and bone.on_fire:
			burning = true
			break
	var id: int = human.id
	if not burning:
		burn_time[id] = 0.0
		return
	burn_time[id] = float(burn_time.get(id, 0.0)) + delta
	if float(burn_time[id]) < FIRE_SECONDS:
		return
	if id == Network.steam_id:
		for bone in human.bones.get_children():
			if bone is HumanBone:
				bone.fire_duration = 0.0
		return
	burn_hop[id] = float(burn_hop.get(id, 0.0)) - delta
	if float(burn_hop[id]) <= 0.0:
		burn_hop[id] = 0.45
		Network.send(0, human, "RPC_apply_velocity", [Vector3(0.0, 4.5, 0.0), NodePath("")])


# The Juggernaut's own helmet and toughness, a slimmer copy of what the first one gets (his state is kept
# separately). The Twins have separate helmets and HP pools.
func _twin_gear(delta: float, twin) -> void:
	if twin_hel_for != twin:
		twin_hel_for = twin
		_fit_body_armor(twin)
		twin_hel_gone = 0.0
		twin.head.armor = _helmet_value()
	elif twin.head.armor <= 0.0:
		twin_hel_gone += delta
		if _helmet_due(twin_hel_gone):
			twin.head.armor = _helmet_value()
			twin_hel_gone = 0.0
	else:
		twin_hel_gone = 0.0


func _give_kit_later(id: int) -> void:
	var serial := deal_serial
	for attempt in 12:
		await get_tree().create_timer(0.9 if attempt == 0 else 0.2).timeout
		if serial != deal_serial or not is_instance_valid(gm) or gm.current_phase != PH.INGAME or game_ended or _is_jugg(id):
			return
		if not gm.get_all_player_ids().has(id) or gm.get_player_stat(id, "team") != HUNTER:
			return
		var h = Globals.get_human_by_id(id)
		if h == null or h.team != HUNTER:
			continue
		if not h.alive:
			return
		if personal_round:
			if personal_issued.has(id):
				return
			if not _issue_hunter(h):
				continue
		else:
			gm.distributed_kit_player_ids.erase(id)
			gm.distribute_kit(h)
		_propane_issue(h)
		return


# The lobby list's mode line: "Boss Fight: Lumberjack" while a round runs with that class, plain
# "Boss Fight" otherwise (the loader keeps the plain name and the director adds the class).
func _set_mode_name(in_round: bool) -> void:
	if Network.lobby_id <= 1:
		return
	var plain: String = mod.LIST_NAME
	var want: String = plain
	if in_round and jugg_kit >= 0:
		want = "%s: %s" % [plain, String(JUGG_KITS[jugg_kit][0]).trim_prefix("The ")]
	var current: String = Steam.getLobbyData(Network.lobby_id, "mode_name")
	if current != want and (current == plain or current.begins_with(plain + ":")):
		Steam.setLobbyData(Network.lobby_id, "mode_name", want)


func _set_status(open: bool) -> void:
	if Network.lobby_id == 0:
		return
	var text := "ROUND %s" % str(gm.current_round)
	if open:
		text += " - LIVE JOIN"
	else:
		text += " - SCORE %d-%d" % [wins_hunter, wins_jugg]   # survivors first, then the Juggernaut
	if Steam.getLobbyData(Network.lobby_id, "status") != text:   # the game rewrites this itself, so check each time
		Steam.setLobbyData(Network.lobby_id, "status", text)


# Trapper: his tripwires flash instead of exploding. The game's tripwire object explodes when something
# crosses its wire after it is primed; for a Trapper's wire the host stops that priming and does the check
# itself, then sets off a flash (the same area a flashbang makes) where the wire is.
const TRAP_RADIUS = 6.0
const TRAP_ARM_TIME = 2.0   # seconds after placing before the wire is live
func _trapper(delta: float) -> void:
	trap_clock += delta
	if trap_clock < 0.1:
		return
	trap_clock = 0.0
	if gm.current_phase != PH.INGAME:
		return
	var now := Time.get_ticks_msec() / 1000.0
	for obj in Globals.get_all_objects():
		if not (obj is TripwireObject):
			continue
		var owner_player = obj.get_node_or_null(obj.faulted_player_path) if obj.faulted_player_path != "" else null
		if owner_player == null:
			continue
		var owner_human = Globals.get_human_by_id(owner_player.id)
		if owner_human == null or _kit_name(owner_human) != "Trapper":
			continue
		var key: int = obj.get_instance_id()
		if not trap_age.has(key):
			trap_age[key] = now
			var pt = obj.get_node_or_null("prime_timer")
			if pt:
				pt.stop()        # the vanilla frag charge never arms
			obj.primed = false
			obj.health = 99999   # a shot wire never gets as far as the vanilla frag; it is simply removed below
			continue
		if obj.health < 99999:
			trap_age.erase(key)
			Globals.remove_object(obj)
			_log("trapper wire shot out")
			continue
		if now - float(trap_age[key]) < TRAP_ARM_TIME:
			continue
		if obj.wire_cast.is_colliding():
			trap_age.erase(key)
			var flash = Globals.spawn_object("flash_area", 1, obj.explosion_point + Vector3(0.0, 0.5, 0.0))
			if flash:
				flash.initialize(TRAP_RADIUS, owner_player)
			Globals.spawn_effect("explosion", obj.explosion_point)
			Globals.remove_object(obj)
			var nearest = null
			var nd := TRAP_RADIUS
			for h in Globals.get_all_humans():
				if h.alive and h != owner_human:
					var dd: float = h.hips.global_position.distance_to(obj.explosion_point)
					if dd < nd:
						nd = dd
						nearest = h
			if nearest != null:
				_joke_photo(nearest, 0.2, "flash")
			_news_text("A TRIPWIRE FLASHES. SOMEONE WALKED INTO IT.", HUNTER)
			_log("trapper wire went off")


# Hobo: every drop of beer he drinks heals him and speeds him up for a few seconds. A bottle is
# drunk down on every machine, so the host can see how full each one the Hobo holds is; the heal is
# the game's own medkit message and the speed is the same small forward nudge the fast Juggernauts use.
const HOBO_HEAL_PER_BEER = 30.0   # blood from one full bottle
const HOBO_BOOST_TIME = 6.0       # seconds of speed after a swig
const HOBO_PUSH = 1.4
func _is_hobo(human) -> bool:
	if human.id == 0 or human.team != HUNTER:
		return false
	return _kit_name(human) == "Hobo"


func _hobo(delta: float) -> void:
	hobo_clock += delta
	if hobo_clock < 0.1:
		return
	var dt := hobo_clock
	hobo_clock = 0.0
	var now := Time.get_ticks_msec() / 1000.0
	for obj in Globals.get_all_objects():
		if not (obj is Beer) or not (obj.anchor_master is Arm):
			continue
		var human = obj.anchor_master.human
		if not human.alive or not _is_hobo(human):
			continue
		var key: int = obj.get_instance_id()
		var before: float = beer_prev.get(key, obj.contents)
		beer_prev[key] = obj.contents
		var drank: float = before - obj.contents
		if drank > 0.0005:
			hobo_heal += drank * HOBO_HEAL_PER_BEER
			hobo_until[human.id] = now + HOBO_BOOST_TIME
			_joke_photo(human, 0.7, "hobo")
	while hobo_heal >= 3.0:   # one medkit shot on his stomach is worth 3 blood
		hobo_heal -= 3.0
		for human in Globals.get_all_humans():
			if human.alive and _is_hobo(human) and hobo_until.has(human.id) and human.tummy.has_method("RPC_heal"):
				Network.send(0, human.tummy, "RPC_heal", [HumanBone.HEALTYPE.MEDKIT, ""])
	for human in Globals.get_all_humans():
		if not human.alive or not _is_hobo(human):
			continue
		var pos: Vector3 = human.hips.global_position
		var last: Vector3 = hobo_pos.get(human.id, pos)
		hobo_pos[human.id] = pos
		if now > float(hobo_until.get(human.id, 0.0)) or human.is_ragdoll or human.current_state != Human.STATE.STANDING:
			continue
		var vel: Vector3 = (pos - last) / dt
		vel.y = 0.0
		var speed: float = vel.length()
		if speed < 0.6 or speed > 8.0:
			continue
		Network.send(0, human, "RPC_apply_velocity", [vel.normalized() * HOBO_PUSH, NodePath("")])


# Kamikaze: his duffel bag holds no money. The first time it is opened (its cash label only shows while
# the bag is open, and that happens on every machine, host included) live grenades fall out of it.
func _duffel(delta: float) -> void:
	_bag_cleanup(delta)
	duffel_clock += delta
	if duffel_clock < 0.1:
		return
	duffel_clock = 0.0
	for obj in Globals.get_all_objects():
		if not (obj is DuffelBag):
			continue
		var key: int = obj.get_instance_id()
		if not duffel_seen.has(key):
			obj.cash = 0
			Network.send(0, obj, "RPC_set_cash", [0])   # no money in the bag
			duffel_seen[key] = Time.get_ticks_msec() / 1000.0
			continue
		var born: float = float(duffel_seen[key])
		if born > 1.0 and not (obj.anchor_master is Arm) and Time.get_ticks_msec() / 1000.0 - born < 4.0:
			var tries: Array = bag_tries.get(key, [0, -10.0])
			var tnow: float = Time.get_ticks_msec() / 1000.0
			if tries[0] < 3 and tnow - float(tries[1]) >= 1.2:   # a few tries, a pause between: never a flood of equip messages
				bag_tries[key] = [tries[0] + 1, tnow]
				_duffel_to_hand(obj)   # the game stows every kit item; the bag is too big for that and drops
		if not duffel_popped.has(key) and obj.cash_label.visible:
			duffel_popped[key] = true
			_duffel_pop(obj)


# Each Kamikaze or Smuggler gets exactly one bag. In the first seconds of a round any bag that is lying loose and has no
# such player to go with (a leftover from an earlier round or a swapped-out body, or a second copy next to a player
# who already has one) is removed, so a duplicated bag cannot give a second set of grenades or loot.
func _bag_cleanup(delta: float) -> void:
	bag_clock += delta
	if bag_clock < 1.0:
		return
	bag_clock = 0.0
	if round_clock > 10.0:
		return
	var owners: Array = []
	for human in Globals.get_all_humans():
		if human.alive and human.id != 0 and human.team == HUNTER and ["Kamikaze", "Smuggler"].has(_kit_name(human)):
			owners.append(human)
	var taken := []
	var loose := []
	for obj in Globals.get_all_objects():
		if not (obj is DuffelBag):
			continue
		if obj.anchor_master is Arm:
			taken.append(obj.anchor_master.human)
		else:
			loose.append(obj)
	for bag in loose:
		var best = null
		var best_d := 12.0
		for human in owners:
			if taken.has(human):
				continue
			var d: float = human.hips.global_position.distance_to(bag.global_position)
			if d < best_d:
				best_d = d
				best = human
		if best != null:
			taken.append(best)
		else:
			_log("removed a spare duffel bag")
			Globals.remove_object(bag)


# A bag spawned for a Kamikaze but not in a hand goes to the free hand of the nearest one with an empty hand.
func _duffel_to_hand(bag) -> void:
	var best = null
	var best_d := 6.0
	for human in Globals.get_all_humans():
		if not human.alive or human.id == 0 or human.team != HUNTER:
			continue
		if not ["Kamikaze", "Smuggler"].has(_kit_name(human)):
			continue
		if human.armR_manager.attached_item and human.armL_manager.attached_item:
			continue
		var d: float = human.hips.global_position.distance_to(bag.global_position)
		if d < best_d:
			best_d = d
			best = human
	if best:
		Network.send(best.id, best, "RPC_equip_item", [-1, bag.get_path()])


func _kit_name(human) -> String:
	var index := _hunter_index(human.id)
	return HUNTER_KITS[index][0] if index >= 0 else ""


# Smuggler: opening his bag spills a random gun with a spare magazine and two healing items at his feet.
func _smuggle_drop(bag, holder) -> void:
	var base: Vector3 = bag.global_position + Vector3(0.0, 0.4, 0.0)
	var pool: Array = HUNTER_LOOT_GUNS.filter(func(g): return g != "kiparis")
	var gun: String = pool.pick_random()
	var mags: Array = _magazines(gun, 1)
	for attempt in 8:
		if not mags.is_empty():
			break
		gun = pool.pick_random()   # a gun always comes with at least one magazine
		mags = _magazines(gun, 1)
	Globals.spawn_object(gun, Network.steam_id, base + Vector3(0.0, 0.2, 0.0))
	for mag in mags:
		Globals.spawn_object(mag, Network.steam_id, base + Vector3(0.3, 0.1, 0.2))
	for m in 2:
		Globals.spawn_object(LOOT_HEALS.pick_random(), Network.steam_id, base + Vector3(randf_range(-0.4, 0.4), 0.2 * m, randf_range(-0.4, 0.4)))
	_joke_photo(holder, 0.6, "smuggler")
	_news_text("%s OPENED A SUPPLY BAG. A GUN AND MEDICAL SUPPLIES SPILL OUT." % _name_of(holder.id).to_upper())
	_log("smuggler bag opened: %s and two heals" % gun)


const BAG_GRENADES = 2   # live grenades that fall out of the opened bag
# A used bag is cleared away a moment after it opens (long enough for the grenades or loot to spill out).
func _despawn_bag(bag) -> void:
	await get_tree().create_timer(1.5).timeout
	if is_instance_valid(bag) and not bag.is_queued_for_deletion():
		Globals.remove_object(bag)


func _duffel_pop(bag) -> void:
	_despawn_bag(bag)
	var holder = null
	if bag.anchor_master is Arm:
		holder = bag.anchor_master.human
	var shooter = holder.player if holder else null
	if holder != null and holder.id != 0 and _kit_name(holder) == "Smuggler":
		_smuggle_drop(bag, holder)
		return
	if holder != null:
		_joke_photo(holder, 5.5, "kamikaze")   # the grenades go off about five seconds after the bag opens
	var spin: float = randf() * TAU
	for i in BAG_GRENADES:
		var angle: float = spin + TAU * i / float(BAG_GRENADES) + randf_range(-0.4, 0.4)
		var pos: Vector3 = bag.global_position + Vector3(cos(angle) * 0.4, 0.3 + 0.15 * i, sin(angle) * 0.4)
		var g = Globals.spawn_object("frag_grenade", Network.steam_id, pos)
		if g:
			Network.send(0, g, "RPC_mount_action_sequence")   # the pin is out: it arms and its fuse starts as it lands
			g.faulted_player = shooter   # a kill is credited to whoever opened the bag
			var dir := Vector3(cos(angle), 0.0, sin(angle))   # each one is thrown out its own way
			var kick: Vector3 = (dir * randf_range(4.0, 8.0) + Vector3(0.0, randf_range(2.0, 4.0), 0.0)) * g.mass
			Network.send(0, g, "RPC_remote_apply_impulse", [kick, Vector3.ZERO])
	var who: String = _name_of(holder.id).to_upper() if holder and holder.id != 0 else "SOMEONE"
	_news_text("%s OPENED THE BAG. TWO LIVE GRENADES." % who)
	print("[JuggernautMod] duffel bag opened, %d grenades released" % BAG_GRENADES)


# Gambler: every roll is a random boon, announced on the banner. Guns and items go straight into his inventory.
const GAMBLE_ITEMS = ["frag_grenade", "flash_grenade", "smoke_grenade", "medkit", "stimulants", "bandage"]
func _live_grenade(id: String, pos: Vector3, shooter) -> void:
	var g = Globals.spawn_object(id, Network.steam_id, pos)
	if g:
		Network.send(0, g, "RPC_mount_action_sequence")   # pin out: it arms and its fuse runs once it lands
		g.faulted_player = shooter


func _gamble_survivor():
	var alive: Array = []
	for human in Globals.get_all_humans():
		if human.alive and human.team == HUNTER and not human.is_arrested:
			alive.append(human)
	return alive.pick_random() if not alive.is_empty() else null


func _gamble(jugg) -> void:
	var roll := randi() % 14
	var text := ""
	var target = _gamble_survivor()
	if roll <= 1:
		_heal_hp(jugg_id, 35.0)
		text = "A LUCKY PATCH-UP"
	elif roll == 2:
		boost_time = 10.0
		text = "A RUSH OF ADRENALINE"
	elif roll <= 4:
		var gun: String = LOOT_GUNS.pick_random()
		_give(jugg, gun)   # straight into his inventory, like the class kit
		for mag in _magazines(gun, 2):
			_give(jugg, mag)
		text = "A NEW GUN"
	elif roll <= 6:
		for k in 2:
			_give(jugg, GAMBLE_ITEMS.pick_random())
		text = "A HANDFUL OF SUPPLIES"
	elif roll <= 8:
		_refill_guns(jugg)
		for mag_id in _magazines("kedr", 2):
			_give(jugg, mag_id)
		text = "A FULL RELOAD"
	elif roll == 9:
		iron_until = Time.get_ticks_msec() / 1000.0 + 15.0
		_heal_hp(jugg_id, 100.0)
		text = "IRON SKIN FOR 15 SECONDS"
	elif roll == 10:
		_live_grenade("smoke_grenade", jugg.hips.global_position + Vector3(0.0, 0.6, 0.0), jugg.player)
		text = "A SMOKE SCREEN"
	elif roll == 11:
		jugg.head.armor = 0.0   # the helmet system notices and fits him a new one shortly
		_joke_photo(jugg, 0.8, "gambler")
		text = "BAD LUCK, HIS HELMET FLIES OFF"
	elif roll == 12 and target:
		_give(target, "medkit")
		_give(target, "stimulants")
		text = "BAD LUCK, %s FINDS SUPPLIES" % _name_of(target.id).to_upper()
	else:
		_heal_hp(jugg_id, 60.0)
		boost_time = 12.0
		_refill_guns(jugg)
		text = "JACKPOT"
	_news_text("THE GAMBLER ROLLS: %s" % text, JUGG)
	print("[JuggernautMod] gambler roll %d: %s" % [roll, text])


# Marksman: BLAST ROUNDS. Every shot of the scoped rifle is followed along its line to the first thing it
# would strike, and a small explosion (the game's own burst area, like a grenade) goes off
# there when the bullet arrives. Only the host does this, and only for his rifle.
func _sniper(jugg) -> void:
	if jugg.player == null:
		return
	var spawner = Globals.main.world.bullet_spawner
	for b in spawner.get_children():
		if not (b is Bullet) or b.stopped or b.owner_player != jugg.player or b.type == Bullet.TYPE.PELLET:
			continue
		if b.type == Bullet.TYPE.PISTOL:
			continue   # only the rifle blasts, not a pistol
		var key := "%d|%s" % [b.get_instance_id(), str(b.init_position)]
		if blast_seen.has(key):
			continue
		if blast_seen.size() > 300:
			blast_seen.clear()
		blast_seen[key] = true
		var dir: Vector3 = b.init_velocity.normalized()
		var speed: float = maxf(b.init_velocity.length(), 50.0)
		var hit := _ray(b.init_position, b.init_position + dir * 400.0, 0xFFFFFFFF, _bone_rids(jugg))
		if hit.is_empty():
			continue
		var pos: Vector3 = hit.position + hit.normal * 0.2
		var delay: float = b.init_position.distance_to(hit.position) / speed
		get_tree().create_timer(delay).timeout.connect(_blast.bind(pos, jugg))


# Executioner: every shot of the SVD is followed along its line to the first thing it would strike. If that is
# a survivor, when the bullet arrives he is launched with the game's own velocity and impulse messages and the
# limb that was hit is torn off the way the game does it (see _cut_limb).
func _executioner(jugg) -> void:
	if jugg.player == null:
		return
	var spawner = Globals.main.world.bullet_spawner
	for b in spawner.get_children():
		if not (b is Bullet) or b.stopped or b.owner_player != jugg.player or b.type == Bullet.TYPE.PELLET:
			continue
		if b.type == Bullet.TYPE.PISTOL:
			continue   # only the rifle, not his pistol
		var key := "%d|%s" % [b.get_instance_id(), str(b.init_position)]
		if blast_seen.has(key):
			continue
		if blast_seen.size() > 300:
			blast_seen.clear()
		blast_seen[key] = true
		var dir: Vector3 = b.init_velocity.normalized()
		var speed: float = maxf(b.init_velocity.length(), 50.0)
		var hit := _ray(b.init_position, b.init_position + dir * 400.0, 0xFFFFFFFF, _bone_rids(jugg))
		if hit.is_empty() or not (hit.collider is HumanBone):
			continue
		var bone: HumanBone = hit.collider
		if bone.human == jugg or bone.human.team != HUNTER or _is_zombie(bone.human):
			continue
		var delay: float = b.init_position.distance_to(hit.position) / speed
		get_tree().create_timer(delay).timeout.connect(_execute.bind(bone, dir, jugg))


func _execute(bone, dir: Vector3, jugg) -> void:
	if not is_instance_valid(gm) or gm.current_phase != PH.INGAME or game_ended:
		return
	if not is_instance_valid(bone) or not is_instance_valid(jugg) or not jugg.alive:
		return
	var human = bone.human
	if not is_instance_valid(human) or not human.alive:
		return
	# every limb is torn off with the game's own limb-loss message, then the killing blow lands (credited to the
	# Juggernaut), then the body is thrown the way the Spartan's kick throws people, along the line of the shot
	for limb in ["armL", "armR", "legL", "legR"]:
		if not human.severed_groups.get(limb, true):
			host_feed.expected(human,limb,"The Executioner")
			Network.send(0, human, "RPC_sever_limb", [limb, 0])
	var who: String = str(jugg.player.get_path()) if jugg.player else ""
	Network.send(0, human.head, "RPC_take_damage", [9999.0, HumanBone.DAMAGETYPE.SHARP, who, 2])
	Network.send(0, human.tummy, "RPC_take_damage", [9999.0, HumanBone.DAMAGETYPE.SHARP, who, 2])
	Globals.spawn_effect("impact_body_intense", bone.global_position, -dir)
	await get_tree().create_timer(0.1).timeout
	if not is_instance_valid(human) or not is_instance_valid(bone):
		return
	var d := Vector3(dir.x, maxf(dir.y, 0.0), dir.z).normalized()   # along the shot, but never down into the floor
	Network.send(0, human, "RPC_apply_velocity", [d * EXEC_PUSH + Vector3(0.0, EXEC_LIFT, 0.0), NodePath("")])
	Network.send(0, bone, "RPC_remote_apply_impulse", [d * EXEC_IMPULSE + Vector3(0.0, 80.0, 0.0), Vector3.ZERO])


func _blast(pos: Vector3, jugg) -> void:
	if not is_instance_valid(gm) or gm.current_phase != PH.INGAME or game_ended:
		return
	if not is_instance_valid(jugg) or not jugg.alive or jugg.player == null:
		return
	var burst = Globals.spawn_object("burst_area", 1, pos)
	if burst == null:
		return
	burst.environment_damage = BLAST_ENV
	burst.knockback_multiplier = BLAST_PUSH
	burst.player_damage = BLAST_DAMAGE
	burst.fragment_count = 0
	burst.initialize(BLAST_RADIUS, jugg.player)
	Globals.spawn_effect("explosion", pos)


# Surgeon: every hit on a survivor leaves them drunk for a few seconds. The drunk walk
# (the game's "dizziness") is set on the survivor's own machine and the host cannot change it
# there, so the host sends small sideways shoves with the game's own velocity message instead.
# That staggers and shakes them, and unlike stims it does nothing to stop them being knocked down.
func _surgeon(delta: float, jugg) -> void:
	dose_clock += delta
	if dose_clock < 0.1:
		return
	var dt := dose_clock
	dose_clock = 0.0
	var now := Time.get_ticks_msec() / 1000.0
	for human in Globals.get_all_humans():
		if human == jugg or not human.alive or human.team != HUNTER:
			continue
		var total := 0.0
		for bone in human.bones.get_children():
			if bone is HumanBone:
				total += bone.skin_health + bone.bone_health
		var before: float = dose_prev.get(human.id, total)
		dose_prev[human.id] = total
		if before - total >= 0.02 and now - float(dose_last.get(human.id, -10.0)) >= 0.3:
			dose_last[human.id] = now
			drunk[human.id] = minf(float(drunk.get(human.id, 0.0)) + DRUNK_PER_HIT, DRUNK_MAX)
			dose_count += 1
			print("[JuggernautMod] drunk hit #%d on %s" % [dose_count, _name_of(human.id)])
			_joke_photo(human, 1.2, "drunk")
		var left: float = float(drunk.get(human.id, 0.0))
		if left <= 0.0:
			continue
		drunk[human.id] = left - dt
		if human.is_ragdoll or human.current_state != Human.STATE.STANDING:
			continue
		var t: float = now * 2.2 + float(human.id % 97)
		var lurch := Vector3(sin(t) + 0.5 * sin(t * 2.7), 0.0, cos(t * 0.9) + 0.5 * cos(t * 3.1))
		lurch += Vector3(randf_range(-0.5, 0.5), 0.0, randf_range(-0.5, 0.5))   # the shakes
		Network.send(0, human, "RPC_apply_velocity", [lurch * DRUNK_PUSH * clampf(left / DRUNK_FULL, 0.1, 1.0), NodePath("")])


# Firebug: every shell leaves a burning puddle where he is aiming. The host sees a shot
# as one more spent shell in the double barrel (that happens on every machine).
func _spent_count(barrel) -> int:
	var n := 0
	for state in barrel.chambers.values():
		if state == Barrel.CHAMBER_STATE.SPENT:
			n += 1
	return n


func _fire(delta: float, jugg) -> void:
	fire_clock += delta
	if fire_clock >= 0.5:
		fire_clock = 0.0
		for obj in Globals.get_all_objects():
			if obj is Barrel and not fire_spent.has(obj.get_instance_id()):
				var holder = obj.anchor_master
				if holder == jugg or (holder is Arm and holder.human == jugg):
					fire_spent[obj.get_instance_id()] = _spent_count(obj)
	for key in fire_spent.keys():
		var barrel = instance_from_id(key)
		if not is_instance_valid(barrel):
			fire_spent.erase(key)
			continue
		var now: int = _spent_count(barrel)
		if now > fire_spent[key]:
			_fire_puddle(barrel, jugg)
		fire_spent[key] = now


func _fire_puddle(barrel, jugg) -> void:
	var ray: RayCast3D = barrel.crosshair_raycast
	var from: Vector3 = ray.global_position
	var to: Vector3 = from + ray.global_transform.basis.y * ray.target_position.y
	var exclude := _bone_rids(jugg)
	exclude.append(barrel.get_rid())
	var hit := _ray(from, to, 0xFFFFFFFF, exclude)
	var point: Vector3 = hit.position if not hit.is_empty() else to
	while fire_groups.size() >= FIRE_PUDDLES:  # two puddles at a time: the oldest goes out as a new one lights
		for old in fire_groups.pop_front():
			if is_instance_valid(old) and not old.is_queued_for_deletion():
				Globals.remove_object(old)
	var group: Array = []
	fire_groups.append(group)
	for i in 3:
		var angle: float = TAU * i / 3.0 + randf()
		var out := Vector3(cos(angle), 0.0, sin(angle))
		var flame = Globals.spawn_object("flammable_propagule", Network.steam_id, point + out * 0.4 + Vector3(0.0, 0.4, 0.0))
		if flame:
			group.append(flame)
			Network.send(0, flame, "RPC_initialize", [out * 1.2 + Vector3(0.0, 0.5, 0.0), 0.5])


# Spartan: his kick launches and stuns whoever it hits.
func _spartan(jugg) -> void:
	# What the host can really see of a kick made on another player's machine: the kick sound
	# (the game sends it to everybody) and where his feet are. So a kick = the sound starts, and
	# for the next half second a survivor's body touches one of his feet. If he is the host, the
	# game's own kick flags work too.
	var playing: bool = jugg.kick_sfx.playing
	if playing and not kick_sound_prev:
		kick_window = 0.5
		kick_landed = false
	kick_sound_prev = playing
	if kick_landed:
		return
	var body = null
	for leg in [jugg.legL_manager, jugg.legR_manager]:
		if leg.kick_hit and leg.kick_shapecast.is_colliding():
			var c = leg.kick_shapecast.get_collider(0)
			if c is HumanBone and c.human != jugg:
				body = c
	if body == null and kick_window > 0.0:
		kick_window -= get_physics_process_delta_time()
		body = _kick_target(jugg)
	if body == null or jugg.kick_fatigue >= 0.5:
		return
	kick_landed = true
	kick_window = 0.0
	var dir: Vector3 = body.global_position - jugg.hips.global_position
	dir.y = 0.0
	dir = dir.normalized()
	var who: String = str(jugg.player.get_path()) if jugg.player else ""
	Network.send(0, body, "RPC_take_damage", [SPARTAN_DAMAGE * 0.5, HumanBone.DAMAGETYPE.SHARP, who, 2])  # sharp does twice the blood damage and none to the bone, so a kick no longer snaps limbs
	Network.send(0, body.human, "RPC_apply_velocity", [dir * SPARTAN_LAUNCH + Vector3(0.0, 8.0, 0.0), NodePath("")])
	Network.send(0, body.human, "RPC_stun", [SPARTAN_STUN])
	Network.send(0, body, "RPC_remote_apply_impulse", [dir * 240.0 + Vector3(0.0, 80.0, 0.0), Vector3.ZERO])
	Globals.spawn_effect("impact_body_intense", body.global_position, -dir)


# The body part of a survivor (or dummy) touching one of the Juggernaut's feet, if any.
func _kick_target(jugg):
	var feet: Array = [jugg.legL_manager.foot.global_position, jugg.legR_manager.foot.global_position]
	var best = null
	var best_d := 0.95
	for human in Globals.get_all_humans():
		if human == jugg or not human.alive or human.team != HUNTER or _is_zombie(human):
			continue
		for bone in human.bones.get_children():
			if not (bone is HumanBone):
				continue
			for foot in feet:
				var d: float = foot.distance_to(bone.global_position)
				if d < best_d:
					best_d = d
					best = bone
	return best


# Lumberjack: the saw never runs out of fuel, and it does not weigh him down.
# Fuel: the saw sends a "one less" message every tick (from the Juggernaut's machine); the same
# game message can set it back, so the host tops it up before it hits empty.
# Weight: the game forces a walk when what he carries passes the limit. That is worked out on the
# Juggernaut's own machine, so the saw's weight can only be lowered when the host IS the Juggernaut;
# for anyone else the stronger speed nudges (see _speed) make up for it.
func _lumberjack(delta: float, jugg) -> void:
	# FRENZY: with survivors within reach he lunges faster, takes less damage and the saw heals him.
	var near := 0
	var here: Vector3 = jugg.hips.global_position
	for human in Globals.get_all_humans():
		if human.alive and human.team == HUNTER and human.id != 0 and human.hips.global_position.distance_to(here) < FRENZY_RANGE:
			near += 1
	frenzy = near > 0
	if near > 0:
		_heal_hp(jugg_id, FRENZY_HEAL * delta * mini(near, 3))
	saw_clock += delta
	if saw_clock < 0.25:
		return
	saw_clock = 0.0
	_saw_keeper(jugg)
	for obj in Globals.get_all_objects():
		if not (obj is CircularSaw):
			continue
		# His saw is the one he holds, or any saw his own machine is in charge of.
		var holder = obj.anchor_master
		var his: bool = holder == jugg or (holder is Arm and holder.human == jugg) or Network.get_authority(obj) == jugg.id
		if not his:
			continue
		var full: int = maxi(obj.max_bullets, SAW_FUEL)
		if obj.bullets_left < int(full * 0.8):
			Network.send(0, obj, "RPC_update_bullets", [full])
			if saw_refuels < 3:
				saw_refuels += 1
				_log("saw refuelled from %d to %d" % [obj.bullets_left, full])
		if jugg.id != Network.steam_id and obj.original_mass > 0.0:
			# The host rolls whether a bullet knocks a held item out of a hand: 0.16 + 0.06 x the item's weight.
			# Weighing it as nothing on the host's copy cuts the chance to the minimum; his own machine is unaffected.
			obj.original_mass = 0.0
		if jugg.id == Network.steam_id and obj.original_mass > SAW_WEIGHT:
			_log("saw weighed %.1f kg, now counts as %.1f kg" % [obj.original_mass, SAW_WEIGHT])
			obj.original_mass = SAW_WEIGHT
			jugg.inventory.update_weight()
		if not saw_logged:
			saw_logged = true
			_log("saw: fuel %d/%d, weight %.1f kg, host is Juggernaut: %s" % [obj.bullets_left, obj.max_bullets, obj.original_mass, str(jugg.id == Network.steam_id)])


# A saw that is shot out of his hand (or dropped) is taken away half a second later and a fresh one is put back
# on him with the game's own kit message, the same one that gave him the first. If he has no saw at all for
# two seconds (someone ran off with it), he is given another.
func _saw_keeper(jugg) -> void:
	var have := false
	var loose: Array = []
	for obj in Globals.get_all_objects():
		if not (obj is CircularSaw):
			continue
		var holder = obj.anchor_master
		if obj.is_attached and (holder == jugg or (holder is Arm and holder.human == jugg)):
			have = true
		elif not obj.is_attached and obj.global_position.distance_to(jugg.hips.global_position) < 8.0:
			loose.append(obj)
	if have:
		saw_missing = 0.0
		saw_drop_clock = 0.0
		for obj in loose:  # a spare lying about: he already has one
			Globals.remove_object(obj)
		return
	saw_missing += 0.25
	if not loose.is_empty():
		saw_drop_clock += 0.25
	if saw_drop_clock >= 0.5 or saw_missing >= 2.0:
		for obj in loose:
			Globals.remove_object(obj)
		_give(jugg, "circular_saw")
		saw_returns += 1
		saw_drop_clock = 0.0
		saw_missing = -2.0  # give the new saw time to attach before checking again
		_log("saw returned to the Lumberjack (%d this round)" % saw_returns)


# ---------------------------------------------------------------- Necromancer

func _necromancer(delta: float, jugg) -> void:
	zombie_clock += delta
	if zombie_clock < 0.25:
		return
	zombie_clock = 0.0
	var now := Time.get_ticks_msec() / 1000.0
	var survivors: Array = []
	for human in Globals.get_all_humans():
		if human.alive and human.team == HUNTER and not human.is_arrested and human.id != 0:
			survivors.append(human)
	for entry in zombies.duplicate():
		var z = entry["human"]
		if not is_instance_valid(z) or not z.alive:
			zombies.erase(entry)
			continue
		if now - entry["born"] > ZOMBIE_LIFE:
			Network.send(0, z, "RPC_kill")
			zombies.erase(entry)
			continue
		var target = null
		var best := 40.0
		for human in survivors:
			var d: float = z.hips.global_position.distance_to(human.hips.global_position)
			if d < best:
				best = d
				target = human
		entry["target"] = target
		if target and best <= ZOMBIE_REACH and now - entry["swing"] >= ZOMBIE_SWING:
			entry["swing"] = now
			var who: String = str(jugg.player.get_path()) if jugg.player else ""
			Network.send(0, target.tummy, "RPC_take_damage", [ZOMBIE_DAMAGE * 0.5, HumanBone.DAMAGETYPE.SHARP, who, 2])  # claws cut instead of breaking bones
			Globals.spawn_effect("impact_body_intense", target.tummy.global_position, Vector3.UP)


# Necromancer: a survivor he kills rises as a zombie where they fell, and the body is deleted.
const RAISE_DELAY = 5.0   # seconds the body lies there before it rises (and vanishes)
func _raise_from_body(victim) -> void:
	if not Network.is_host or gm.current_phase != PH.INGAME:
		return
	var centre: Vector3 = victim.hips.global_position
	var victim_id: int = victim.id
	await get_tree().create_timer(RAISE_DELAY).timeout   # the body lies there first
	if not is_instance_valid(gm) or gm.current_phase != PH.INGAME or game_ended:
		return
	var made := false
	if zombies.size() < ZOMBIE_MAX:
		var z: Human = Globals.spawn_human(0, JUGG)
		if z:
			z.enable_brainless = true
			Network.send(0, z, "RPC_setup", [false, false, false, false, false])
			Network.send(0, z, "RPC_set_vip", [randi()])  # the game's own civilian suit look, so nobody mistakes a zombie for the Juggernaut
			var angle: float = randf() * TAU
			Network.send(0, z, "RPC_teleport_to", [centre + Vector3(0.0, 0.8, 0.0), Vector3(0.0, angle, 0.0)])
			var now := Time.get_ticks_msec() / 1000.0
			zombies.append({"human": z, "born": now, "swing": now + 1.5, "target": null})
			_make_green(z)
			_joke_photo(z, 1.2, "zombie")
			made = true
	if made:
		_news_text("%s RISES AGAIN. THE DEAD WALK." % _name_of(victim_id).to_upper() if victim_id != 0 else "THE DEAD WALK.")
	if is_instance_valid(victim) and not victim.alive:
		var player = Globals.get_player_by_id(victim_id) if victim_id != 0 else null
		Network.send(0, victim, "RPC_disarm")
		if player:
			Network.send(0, player, "RPC_set_avatar", [""])
		Globals.remove_human(victim)
		if player and gm.has_method("make_player_spectator"):
			gm.make_player_spectator(victim_id)


# The game has no AI for NPCs; they only move when these input values are written.
func _steer_zombie(entry: Dictionary, delta: float) -> void:
	var z = entry["human"]
	var target = entry.get("target")
	if not is_instance_valid(z) or not z.alive or not is_instance_valid(target):
		return
	if z.is_ragdoll or z.current_state != Human.STATE.STANDING:
		z.input_dir = Vector3.ZERO
		z.input_holding_primary_item_action = false
		z.input_holding_alt_primary_item_action = false
		return
	var pos: Vector3 = z.hips.global_position
	var tpos: Vector3 = target.hips.global_position
	var flat := Vector3(tpos.x - pos.x, 0.0, tpos.z - pos.z)
	var dist := flat.length()
	var dir := _zombie_path(z, entry, flat.normalized(), delta)
	var yaw := atan2(dir.x, dir.z)
	z.pivot.global_rotation.y = lerp_angle(z.pivot.global_rotation.y, yaw, clampf(delta * 7.0, 0.0, 1.0))
	z.torso_bend = 0.0
	_zombie_hands(z, target, dist)
	if dist < 0.9:
		z.input_dir = Vector3.ZERO  # close enough to hold on
		return
	z.input_dir = dir.rotated(Vector3.UP, -z.pivot.global_rotation.y).normalized()
	z.input_movement_state = 0 if dist > 2.5 else 1
	z.is_moving = true
	var v: Vector3 = z.hips.linear_velocity
	if dist > 2.5 and Vector2(v.x, v.z).length() < 3.0:  # a little extra push so they keep up
		for bone in [z.hips, z.tummy, z.midsection, z.shoulders]:
			bone.linear_velocity += dir * 5.0 * delta


# Zombies reach out and grab: empty hands plus "primary action held" is the game's own grab.
# If a hand closes on a wall, a prop or another zombie, he lets go and tries again a moment later.
func _zombie_hands(z, target, dist: float) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	var holding := false
	for side in ["L", "R"]:
		var obj = z.get("grabbed_object_" + side)
		if obj != null and is_instance_valid(obj):
			if obj is HumanBone and is_instance_valid(obj.human) and obj.human.alive and obj.human.team == HUNTER:
				holding = true
			else:
				z.set_meta("grab_block", now + 0.6)
	var blocked: bool = now < float(z.get_meta("grab_block", 0.0))
	var want: bool = (dist < ZOMBIE_GRAB_RANGE or (holding and dist < 3.0)) and not blocked
	z.input_holding_primary_item_action = want
	z.input_holding_alt_primary_item_action = want
	if want:
		var eye: Vector3 = z.head.global_position
		var aim: Vector3 = target.tummy.global_position
		z.pivot.rotation.x = clampf(atan2(eye.y - aim.y, maxf(Vector2(aim.x - eye.x, aim.z - eye.z).length(), 0.5)), -1.2, 1.2)
	else:
		z.pivot.rotation.x = 0.0


# Green skin: the skin surfaces of every cosmetic layer. Clothes are chosen on each machine, so
# this shows on the host's screen only (other players see an ordinary-coloured zombie).
func _make_green(z) -> void:
	for pass_no in 3:
		await get_tree().create_timer(0.4 + 0.6 * pass_no).timeout
		if not is_instance_valid(z):
			return
		for layer in z.visual_layer_manager.visual_layers.get_children():
			var mi = layer.mesh_instance
			if mi == null or mi.mesh == null:
				continue
			for i in mi.get_surface_override_material_count():
				var nm = mi.mesh.get("surface_" + str(i) + "/name")
				if nm == "skin" or nm == "sbp_skin":
					var mat = mi.get_surface_override_material(i)
					if mat is StandardMaterial3D:
						mat.albedo_color = ZOMBIE_SKIN


# Zombie pathing. The game has no navigation for NPCs, so this feeds on rays only: it looks at
# three heights (shins, waist, head) across a fan of directions, steers towards the one that is
# open and closest to the target, remembers which side it chose so it does not dither, and when
# it has stopped making progress it jumps (low obstacles) or backs round the other way.
func _zombie_path(z, entry: Dictionary, want: Vector3, delta: float) -> Vector3:
	var now := Time.get_ticks_msec() / 1000.0
	var pos: Vector3 = z.hips.global_position
	# stuck check, twice a second
	if now >= float(entry.get("stuck_check", 0.0)):
		var last: Vector3 = entry.get("last_pos", pos)
		if entry.has("last_pos") and Vector2(pos.x - last.x, pos.z - last.z).length() < 0.3 and z.input_dir.length() > 0.1:
			entry["stuck"] = int(entry.get("stuck", 0)) + 1
			if z.has_method("jump"):
				z.jump()
			if int(entry["stuck"]) >= 2:
				entry["side"] = -int(entry.get("side", 1))
				entry["detour_until"] = now + 1.2
				entry["stuck"] = 0
		else:
			entry["stuck"] = 0
		entry["last_pos"] = pos
		entry["stuck_check"] = now + 0.5
	var cached: Vector3 = entry.get("steer", want)
	if now >= float(entry.get("path_check", 0.0)):
		entry["path_check"] = now + 0.1
		var ex := _bone_rids(z)
		var tgt = entry.get("target")
		if is_instance_valid(tgt):
			ex += _bone_rids(tgt)
		var best: Vector3 = want
		if now < float(entry.get("detour_until", 0.0)):
			best = want.rotated(Vector3.UP, 1.5 * int(entry.get("side", 1)))
		else:
			var best_score := -999.0
			var side: int = int(entry.get("side", 0))
			for ang in [0.0, 0.4, -0.4, 0.8, -0.8, 1.2, -1.2, 1.7, -1.7, 2.3, -2.3]:
				var v: Vector3 = want.rotated(Vector3.UP, ang)
				var open := _open_length(pos, v, ex)
				var score: float = minf(open, 3.0) - absf(ang) * 0.55
				if side != 0 and signf(ang) == float(side):
					score += 0.35  # keep going round the same way
				if score > best_score:
					best_score = score
					best = v
					if ang != 0.0:
						entry["side"] = 1 if ang > 0.0 else -1
			if _open_length(pos, want, ex) >= 3.0:
				entry["side"] = 0
		cached = best
	entry["steer"] = cached.normalized()
	return entry["steer"]


# How far a body could walk this way: the shortest of three rays (shin, waist, head height).
func _open_length(pos: Vector3, dir: Vector3, ex: Array) -> float:
	var shortest := 3.0
	for h in [-0.55, 0.0, 0.6]:
		var from: Vector3 = pos + Vector3(0.0, h, 0.0)
		var hit := _ray(from, from + dir * 3.0, RAY_SOLID, ex)
		if not hit.is_empty():
			shortest = minf(shortest, from.distance_to(hit["position"]))
	return shortest


func _is_zombie(human) -> bool:
	for entry in zombies:
		if entry["human"] == human:
			return true
	return false


func _kill_zombies() -> void:
	for entry in zombies:
		if is_instance_valid(entry["human"]) and entry["human"].alive:
			Network.send(0, entry["human"], "RPC_kill")
	zombies.clear()


func _clear_zombies() -> void:
	for entry in zombies:
		if is_instance_valid(entry["human"]):
			Globals.remove_human(entry["human"])
	zombies.clear()


# ---------------------------------------------------------------- rounds

# Once, when most survivors are gone, the stragglers find supplies.
func _comeback() -> void:
	if comeback_done or started_hunters < 3 or comeback_ratio == 0:
		return
	var alive: Array = []
	for human in Globals.get_all_humans():
		if human.alive and human.team == HUNTER and not human.is_arrested and human.id != 0:
			alive.append(human)
	if _comeback_due(alive.size()):
		comeback_done = true
		for human in alive:
			_give(human, "stimulants")
			_give(human, "bandage")
		Globals.send_system_message(0, "COMEBACK! The last survivors found supplies.")
		_news_text("THE SURVIVORS FIND SUPPLIES. THE HUNT IS NOT OVER.")


# At the start of the round a few SMGs, each with spare magazines, are left lying around the map,
# away from the Juggernaut. They are ordinary items, so every player can see and pick them up.
func _drop_loot() -> void:
	var gun_count := int(_tweak_value("loot_guns"))
	var heal_count := int(_tweak_value("loot_heals"))
	if gm.level == null or gun_count + heal_count == 0:
		return
	var anchors: Array = []
	for group in [gm.level.random_spawnpoints, gm.level.bandit_spawnpoints, gm.level.police_spawnpoints]:
		if is_instance_valid(group):
			anchors += group.get_children()
	if anchors.is_empty():
		return
	var jugg = Globals.get_human_by_id(jugg_id) if jugg_id >= 0 else null
	var spots: Array = []   # every item gets its own random place, so no two rounds look alike
	for k in gun_count + heal_count:
		spots.append(_loot_point(anchors, jugg))
	var guns: Array = HUNTER_LOOT_GUNS.duplicate()
	guns.shuffle()
	guns = guns.slice(0, gun_count)
	var n := 0
	for gun in guns:
		var pos: Vector3 = spots[n % spots.size()] + Vector3(0.0, 0.6, 0.0)
		n += 1
		Globals.spawn_object(gun, Network.steam_id, pos)
		for mag in _magazines(gun, int(_tweak_value("loot_mags"))):
			var spread := Vector3(randf_range(-0.4, 0.4), 0.2, randf_range(-0.4, 0.4))
			Globals.spawn_object(mag, Network.steam_id, pos + spread)
	for k in heal_count:
		var pos: Vector3 = spots[n % spots.size()] + Vector3(0.0, 0.6, 0.0)
		n += 1
		for m in 2:
			var heal: String = LOOT_HEALS.pick_random()
			var spread := Vector3(randf_range(-0.3, 0.3), 0.2 * m, randf_range(-0.3, 0.3))
			Globals.spawn_object(heal, Network.steam_id, pos + spread)
	_log("dropped %s and %d heal piles" % [str(guns), heal_count])
	Globals.send_system_message(0, "SUPPLY DROP: %d guns and %d medical piles on the map." % [guns.size(), heal_count])
	_news_text("SUPPLY DROP REPORTED. CHECK THE DISTRICT FOR SUPPLIES.", HUNTER)


# A random spot on the floor somewhere around a random spawn point: a few metres out in a random
# direction, dropped onto the ground, with headroom, and away from the Juggernaut. Falls back to
# the spawn point itself when nothing suitable is found.
func _loot_point(anchors: Array, jugg) -> Vector3:
	var anchor: Vector3 = anchors.pick_random().global_position
	for attempt in 12:
		var a: Vector3 = anchors.pick_random().global_position
		var angle: float = randf() * TAU
		var dist: float = randf_range(2.0, 24.0)
		var top := Vector3(a.x + cos(angle) * dist, a.y + 1.5, a.z + sin(angle) * dist)
		var hit := _ray(top, top + Vector3(0.0, -7.0, 0.0), RAY_SOLID, [])
		if hit.is_empty() or hit.normal.y < 0.7:
			continue
		var floor_pos: Vector3 = hit.position
		if not _ray(floor_pos + Vector3(0.0, 0.1, 0.0), floor_pos + Vector3(0.0, 1.6, 0.0), RAY_SOLID, []).is_empty():
			continue   # no headroom: inside a wall or under furniture
		if jugg != null and floor_pos.distance_to(jugg.hips.global_position) < 15.0:
			continue
		return floor_pos
	return anchor


# Seconds left in the round: the game's own timer when it is running (the admin menu can change it),
# otherwise worked out from the round length.
func _time_left() -> float:
	var t = gm.round_timer
	if t != null and not t.is_stopped() and t.time_left > 0.0:
		return t.time_left
	return active_duration - round_clock


func _start_last_stand() -> void:
	last_stand = true
	# The gun and its magazines land at each survivor's feet, the same way the floor loot does. (Equipping
	# straight into a holster slot that already holds his own gun is unreliable.)
	var given := 0
	for human in Globals.get_all_humans():
		if human.alive and human.team == HUNTER and human.id != 0:
			var gun: String = LAST_STAND_GUNS.pick_random()
			var pos: Vector3 = human.hips.global_position + Vector3(0.0, 0.5, 0.0)
			Globals.spawn_object(gun, Network.steam_id, pos)
			for mag in _magazines(gun, int(_tweak_value("last_mags"))):
				var spread := Vector3(randf_range(-0.4, 0.4), 0.2, randf_range(-0.4, 0.4))
				Globals.spawn_object(mag, Network.steam_id, pos + spread)
			Globals.send_system_message(human.id, "LAST STAND! A %s has landed at your feet, with spare magazines." % gun.to_upper())
			given += 1
	_log("last stand: %d survivors got a gun at their feet, %.1f seconds left" % [given, gm.round_timer.time_left])
	_news_text("LAST STAND. SUPPLIES DROPPED TO THE LAST OF THE SURVIVORS.", HUNTER)


# A brainless dummy, in front of you or at the SMOG spawn. An armoured one is a real tank:
# NPCs run on the host, so their toughness can be set directly.
func _spawn_dummy(team: int, armoured: bool, at_smog: bool) -> void:
	if not Network.is_host:
		return
	var human: Human = Globals.spawn_human(0, team)
	if not human:
		return
	human.enable_brainless = true
	Network.send(0, human, "RPC_setup", [false, false, false, false, armoured])
	var pos := Vector3.ZERO
	var rot := Vector3.ZERO
	var me = Globals.get_player_by_id(Network.steam_id)
	if at_smog:
		var spawns: Array = gm.level.police_spawnpoints.get_children()
		if not spawns.is_empty():
			var sp = spawns.pick_random()
			pos = sp.global_position + Vector3(0.0, 0.5, 0.0)
			rot = sp.global_rotation
	elif me:
		pos = me.get_front_pos()
		rot = me.camera.global_rotation
	Network.send(0, human, "RPC_teleport_to", [pos, rot])
	if armoured:
		var tough: float = clampf(BASE_RESIST + ARMOR_SCALE * 3.0, 1.0, 20.0)
		for bone in human.bones.get_children():
			if bone is HumanBone:
				bone.damage_resistance *= tough
				bone.sever_resistance *= 4.0
		human.head.damage_resistance *= 2.0


# ---------------------------------------------------------------- admin menu (host only)

func _input(event: InputEvent) -> void:
	if Network.is_host and event is InputEventKey and event.keycode == KEY_F7 and event.pressed and not event.echo:
		if not admin:
			_make_admin()
		else:
			admin.visible = not admin.visible
			pending_slot = 0
		if admin.visible:
			_admin_refresh()
		var me = Globals.get_player_by_id(Network.steam_id)
		if me:
			me.admin_menu_active = admin.visible

func _box(bg: Color, border: Color, width: int = 0) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.border_color = border
	box.set_border_width_all(width)
	box.set_corner_radius_all(2)
	box.content_margin_left = 8
	box.content_margin_right = 8
	box.content_margin_top = 4
	box.content_margin_bottom = 4
	return box

func _style_control(control: Control, size: int = 13):
	control.add_theme_font_size_override("font_size", size)
	control.add_theme_color_override("font_color", Color(0.95, 0.9, 0.8))
	control.add_theme_color_override("font_hover_color", Color.BLACK)
	control.add_theme_stylebox_override("normal", _box(Color(0.14, 0.14, 0.14), Color(0.3, 0.3, 0.3), 1))
	control.add_theme_stylebox_override("hover", _box(ORANGE, ORANGE, 1))
	control.add_theme_stylebox_override("pressed", _box(Color(0.7, 0.2, 0.0), ORANGE, 1))

func _admin_header(parent: Control, text: String):
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", ORANGE)
	parent.add_child(label)

func _admin_button(parent: Control, text: String, tip: String, action: String):
	var button := Button.new()
	button.text = text
	button.tooltip_text = tip
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_control(button)
	button.pressed.connect(_admin.bind(action))
	parent.add_child(button)

func _admin_row(parent: Control) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	parent.add_child(grid)
	return grid

const SETTING_NAMES := {
	"round": "Длительность",
	"wins": "Побед до конца матча",
	"setup_time": "Выбор класса",
	"ready_wait": "Старт после готовности",
	"win_time": "Итоги матча",
	"live_join": "Вход в бой",
	"rotation": "Выбор босса",
	"boss_hp": "Базовое здоровье",
	"hp_auto": "Бонус за охотников",
	"scale": "Броня за охотника",
	"helmet": "Прочность шлема",
	"helmet_back": "Возврат шлема",
	"speed": "Ускорение",
	"kick": "Удар спартанца",
	"zombie": "Урон зомби",
	"hp_display": "Индикация HP",
	"impact": "Тряска камеры",
	"news_gap": "Интервал новостей",
	"rare_events": "Шанс события",
	"rare_kind": "Предмет события",
	"rarity": "Редкость охотников",
	"loot_guns": "Оружие на карте",
	"loot_mags": "Магазины на оружие",
	"loot_heals": "Точки с медикаментами",
	"comeback": "Помощь выжившим",
	"last_at": "Финальная раздача",
	"last_mags": "Магазины в финале"
}
const PAGE_NAMES := ["Матч", "Босс", "Припасы", "Карты", "Профили", "Хост", "Флаги", "HitLog"]
const PRESET_TIPS := [
	"Исходный баланс: 6 мин, 1000 HP, редкость Standard и 20% на событие.",
	"4 минуты, 5 побед. Выбор за 30 с, старт через 1 с после готовности. Финальная раздача за 30 с.",
	"Без лута на карте, событий, позднего входа и автоматической помощи. Босс получает +50 HP за охотника сверх четырёх.",
	"Очередь боссов, редкость Party, больше припасов и помощь при потере половины отряда. События по-прежнему редкие."
]


func _page_label(parent: Control, text: String, size := 13) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", size)
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(label)
	return label


func _panel_button(parent: Control, text: String, callback: Callable) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_control(btn)
	btn.pressed.connect(callback)
	parent.add_child(btn)
	return btn


func _select_admin_page(index: int) -> void:
	if index == 6:
		host_feed.refresh()
	elif index == 7:
		hitlog.refresh()
	pending_slot = 0
	for i in admin_pages.size():
		admin_pages[i].visible = i == index
		admin_tabs[i].set_pressed_no_signal(i == index)
	_feedback("Автосохранение   ·   «далее» — со следующего этапа или раздачи.")


func _settings_group(box: VBoxContainer, heading: String, keys: Array) -> void:
	_admin_header(box, heading)
	for k in keys:
		_admin_tweak(box, _tweak(k))


func _show_preset(index: int) -> void:
	preset_hint.text = PRESET_TIPS[index]


func _use_preset() -> void:
	_apply_preset(preset_picker.get_item_text(preset_picker.selected))


func _profile_page(box: VBoxContainer) -> void:
	_admin_header(box, "ГОТОВЫЕ НАСТРОЙКИ")
	var row := _admin_row(box)
	preset_picker = OptionButton.new()
	_style_control(preset_picker)
	preset_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for title in HOST_PRESETS:
		preset_picker.add_item(title)
	row.add_child(preset_picker)
	preset_picker.item_selected.connect(_show_preset)
	preset_apply = _panel_button(row, "Применить", _use_preset)
	preset_hint = _page_label(box, "")
	preset_hint.custom_minimum_size.y = 56
	_show_preset(0)
	_admin_header(box, "МОИ НАСТРОЙКИ")
	var cfg := _config()
	for slot in range(1, 4):
		var bar := HBoxContainer.new()
		box.add_child(bar)
		_page_label(bar, "Слот %d" % slot)
		slot_savers.append(_panel_button(bar, "Записать", _ask_store.bind(slot)))
		var restore := _panel_button(bar, "Загрузить", _load_profile.bind(slot))
		restore.disabled = cfg == null or not cfg.has_section("profile_%d" % slot)
		slot_loaders.append(restore)
	_page_label(box, "В слоте сохраняются ползунки, режим карт и лента. Игроки, закреплённые классы и счёт в профиль не входят. Для замены занятого слота нажми «Записать» дважды.")
	_admin_button(box, "Сбросить настройки до стандартных", "Личные слоты не удаляются.", "reset_tweaks")


func _make_admin() -> void:
	admin = PanelContainer.new()
	admin_target = Network.steam_id
	admin.add_theme_stylebox_override("panel", _box(Color(0.045, 0.043, 0.04, 0.98), ORANGE, 2))
	gm.get_node("interface").add_child(admin)
	admin.position = Vector2(16, 22)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 7)
	root.custom_minimum_size = Vector2(526, clampf(get_viewport().get_visible_rect().size.y - 62.0, 368.0, 588.0))
	admin.add_child(root)
	var title := HBoxContainer.new()
	root.add_child(title)
	_page_label(title, "RED  /  JUGGERNAUT", 17)
	_panel_button(title, "Закрыть   F7", _hide_admin)
	var nav := HBoxContainer.new()
	nav.add_theme_constant_override("separation", 2)
	root.add_child(nav)
	for i in PAGE_NAMES.size():
		var tab := _panel_button(nav, PAGE_NAMES[i], _select_admin_page.bind(i))
		tab.add_theme_font_size_override("font_size",12)
		tab.toggle_mode = true
		admin_tabs.append(tab)
		var scroll := ScrollContainer.new()
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		scroll.follow_focus = true
		root.add_child(scroll)
		admin_pages.append(scroll)
		var content := VBoxContainer.new()
		content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		content.add_theme_constant_override("separation", 5)
		scroll.add_child(content)
	admin_status = _page_label(root, "")
	admin_status.custom_minimum_size.y = 22
	host_feed.mount(admin_pages[6].get_child(0))
	hitlog.mount(admin_pages[7].get_child(0))
	var box: VBoxContainer = admin_pages[0].get_child(0)
	_settings_group(box, "ХОД МАТЧА", ["round", "wins", "setup_time", "ready_wait", "win_time"])
	_settings_group(box, "ИГРОКИ", ["rotation", "live_join"])
	box = admin_pages[1].get_child(0)
	admin_summary = _page_label(box, "")
	admin_summary.add_theme_color_override("font_color", Color("ffbc88"))
	_settings_group(box, "ЗДОРОВЬЕ И ЗАЩИТА", ["boss_hp", "hp_auto", "scale", "helmet", "helmet_back"])
	_settings_group(box, "СПОСОБНОСТИ", ["speed", "kick", "zombie"])
	box = admin_pages[2].get_child(0)
	_settings_group(box, "СТАРТОВЫЕ ПРИПАСЫ", ["loot_guns", "loot_heals", "loot_mags"])
	_settings_group(box, "ПОМОЩЬ ОХОТНИКАМ", ["comeback", "last_at", "last_mags"])
	_settings_group(box, "РЕДКИЕ СОБЫТИЯ", ["rare_events", "rare_kind"])
	box = admin_pages[3].get_child(0)
	personal_check = CheckButton.new()
	personal_check.text = "Личные карты охотников / Personal cards"
	personal_check.tooltip_text = "Со следующей раздачи: у каждого свои 4 карты. Выключи для общей четвёрки. Закреплённая карта первая у всех."
	personal_check.add_theme_font_size_override("font_size", 13)
	personal_check.toggled.connect(_personal_toggled)
	box.add_child(personal_check)
	_make_boss_selector(box)
	_make_hunter_selector(box)
	_settings_group(box, "КАРТОЧКИ И ИНДИКАЦИЯ", ["rarity", "hp_display", "impact", "news_gap"])
	_admin_header(box, "ЛЕНТА НОВОСТЕЙ")
	admin_banner_check = CheckButton.new()
	admin_banner_check.text = "Фоновые заголовки"
	admin_banner_check.add_theme_font_size_override("font_size", 13)
	admin_banner_check.set_pressed_no_signal(banner_on)
	admin_banner_check.toggled.connect(_admin_banner_toggled)
	box.add_child(admin_banner_check)
	var line := LineEdit.new()
	line.placeholder_text = "Введи заголовок и нажми Enter"
	line.add_theme_font_size_override("font_size", 13)
	line.text_submitted.connect(_admin_message.bind(line))
	box.add_child(line)

	_profile_page(admin_pages[4].get_child(0))
	box = admin_pages[5].get_child(0)
	_admin_header(box, "PLAYER")
	admin_players = OptionButton.new()
	admin_players.fit_to_longest_item = false
	admin_players.clip_text = true
	admin_players.tooltip_text = "The player the buttons below will affect."
	_style_control(admin_players)
	admin_players.get_popup().add_theme_font_size_override("font_size", 13)
	admin_players.item_selected.connect(_admin_player_selected)
	box.add_child(admin_players)
	var row := _admin_row(box)
	_admin_button(row, "Make them the next Juggernaut", "They become the Juggernaut when the next round starts.", "next_jugg")
	_admin_button(row, "Kill them now", "Instantly kills a hunter. Bosses are protected.", "kill")

	_admin_header(box, "JUGGERNAUT")
	row = _admin_row(box)
	_admin_button(row, "Heal fully", "Restore HP for each living Juggernaut.", "heal")
	_admin_button(row, "Speed boost (15s)", "Gives the Juggernaut extra speed for 15 seconds.", "zoom")
	_admin_button(row, "Swap Juggernaut (random)", "Picks a different random player as Juggernaut and restarts the current round with a fresh setup. Score is kept.", "swap")

	_admin_header(box, "ROUND")
	row = _admin_row(box)
	_admin_button(row, "Juggernaut wins round", "Ends the round now with a Juggernaut win.", "jugg_win")
	_admin_button(row, "Survivors win round", "Ends the round now with a survivor win.", "hunt_win")
	_admin_button(row, "+1 minute", "Adds 60 seconds to the round timer.", "plus")
	_admin_button(row, "-1 minute", "Takes 60 seconds off the round timer.", "minus")
	_admin_button(row, "Start Last Stand now", "Gives hunters their bigger guns immediately.", "last")
	_admin_button(row, "Skip to next phase", "Ends the current phase early (setup, round and so on).", "skip")

	_admin_header(box, "FUN")
	row = _admin_row(box)
	_admin_button(row, "Slow motion", "Triggers the game's slow-motion effect.", "slow")
	_admin_button(row, "Launch everyone up", "Throws every player into the air.", "yeet")

	_admin_header(box, "SOLO TESTING")
	row = _admin_row(box)
	_admin_button(row, "Spawn dummy hunter", "Spawns a standing dummy survivor in front of you. Good target practice.", "dummy_hunter")
	_admin_button(row, "Spawn armoured dummy", "Spawns a dummy with Juggernaut armour and health, to test damage.", "dummy_jugg")
	_admin_button(row, "Play as survivor (toggle)", "Restarts the round with YOU as a survivor and a dummy Juggernaut. Press again to go back.", "solo_survivor")

	_sync_controls()
	_select_admin_page(0)


func _hide_admin() -> void:
	admin.hide()
	pending_slot = 0
	var me = Globals.get_player_by_id(Network.steam_id)
	if me:
		me.admin_menu_active = false


func _admin_refresh() -> void:
	host_feed.refresh()
	_sync_controls()
	admin_players.clear()
	var ids: Array = gm.get_all_player_ids()
	for id in ids:
		admin_players.add_item(_name_of(id))
		admin_players.set_item_metadata(admin_players.item_count - 1, id)
	var at: int = ids.find(admin_target)
	if at < 0 and not ids.is_empty():
		at = 0
		admin_target = ids[0]
	if at >= 0:
		admin_players.select(at)
	admin_class.select(forced_kit + 1)
	admin_hunter.select(forced_hunter + 1)
	admin_banner_check.set_pressed_no_signal(banner_on)


func _admin_player_selected(index: int) -> void:
	admin_target = admin_players.get_item_metadata(index)


func _make_boss_selector(box: VBoxContainer) -> void:
	_admin_header(box, "NEXT JUGGERNAUT CLASS (next round only)")
	admin_class = OptionButton.new()
	admin_class.tooltip_text = "Skips the class cards: the Juggernaut is simply given this class next round."
	_style_control(admin_class)
	admin_class.get_popup().add_theme_font_size_override("font_size", 13)
	admin_class.add_item("Normal: pick from 4 random classes")
	for i in JUGG_KITS.size():
		var kit: Array = JUGG_KITS[i]
		admin_class.add_item("Give the Juggernaut: " + kit[0])
		admin_class.get_popup().set_item_tooltip(i + 1, _class_description(kit))
	admin_class.item_selected.connect(_admin_class_selected)
	box.add_child(admin_class)


func _make_hunter_selector(box: VBoxContainer) -> void:
	_admin_header(box, "NEXT HUNTER CARD (one round)")
	admin_hunter = OptionButton.new()
	_style_control(admin_hunter)
	admin_hunter.tooltip_text = "Одна общая первая карта. В личном режиме три другие у каждого свои."
	var popup := admin_hunter.get_popup()
	popup.max_size = Vector2i(0, 420)
	popup.add_theme_font_size_override("font_size", 13)
	admin_hunter.add_item("Normal: draw 4 cards")
	for i in HUNTER_KITS.size():
		var kit: Array = HUNTER_KITS[i]
		admin_hunter.add_item("%03d  %s  [%s]" % [i + 1, kit[0], TIER_NAMES[HUNTER_RARITY[i]]])
		popup.set_item_tooltip(i + 1, _class_description(kit))
	admin_hunter.item_selected.connect(_admin_hunter_selected)
	box.add_child(admin_hunter)
	admin_hunter.select(forced_hunter + 1)


func _personal_toggled(enabled: bool) -> void:
	personal_cards = enabled
	_commit_controls("Следующая раздача: личные карты." if enabled else "Следующая раздача: общие карты.")


func _admin_hunter_selected(index: int) -> void:
	forced_hunter = index - 1


func _admin_class_selected(index: int) -> void:
	forced_kit = index - 1


func _admin_banner_toggled(pressed: bool) -> void:
	banner_on = pressed
	_commit_controls("Настройки ленты сохранены.")


func _admin_message(text: String, line: LineEdit) -> void:
	if not text.strip_edges().is_empty():
		_news_text(text.to_upper())
	line.clear()


func _admin_note(text: String) -> void:
	Globals.send_system_message(Network.steam_id, text)


func _restart_round() -> void:
	_reset_hp()
	Network.send(0, Globals.main.world, "RPC_reset", [])
	Globals.main.world.reset_objects()
	Network.send(0, gm, "RPC_start_phase", [PH.PREGAME, 4.0, 0.0])


func _admin(action: String) -> void:
	var ingame: bool = gm.current_phase == PH.INGAME
	var target_name: String = _name_of(admin_target)
	match action:
		"next_jugg":
			forced_jugg = admin_target
			_admin_note("%s will be the next Juggernaut." % target_name)
		"kill":
			if _is_jugg(admin_target):
				_admin_note("A Juggernaut must run out of HP.")
				return
			var human = Globals.get_human_by_id(admin_target)
			if human:
				Network.send(0, human, "RPC_kill")
			else:
				_admin_note("%s is not spawned." % target_name)
		"heal":
			for id in boss_hp:
				_heal_hp(id, boss_hp[id].max_hp)
		"zoom":
			boost_time = 15.0
		"reset_tweaks":
			_reset_tweaks()
		"swap":
			if gm.current_phase != PH.SETUP and gm.current_phase != PH.INGAME:
				_admin_note("Only works during setup or a round.")
				return
			var pool: Array = []
			for id in gm.get_all_player_ids():
				var team = gm.get_player_stat(id, "team")
				if (team == HUNTER or team == JUGG) and id != jugg_id:
					pool.append(id)
			if pool.is_empty():
				_admin_note("Need at least one other player to swap with.")
				return
			forced_jugg = pool.pick_random()
			_admin_note("Swapping Juggernaut to %s. Restarting the round..." % _name_of(forced_jugg))
			_restart_round()
		"jugg_win":
			if ingame:
				_end_round(JUGG)
			else:
				_admin_note("Only works during a round.")
		"hunt_win":
			if ingame:
				_end_round(HUNTER)
			else:
				_admin_note("Only works during a round.")
		"plus":
			if ingame:
				gm.round_timer.start(gm.round_timer.time_left + 60.0)
		"minus":
			if ingame:
				gm.round_timer.start(maxf(gm.round_timer.time_left - 60.0, 5.0))
		"last":
			if ingame and not last_stand:
				_start_last_stand()
			else:
				_admin_note("Only works during a round, once.")
		"skip":
			Network.send(0, gm, "RPC_premature_end_phase", [])
		"slow":
			Network.send(0, gm, "RPC_activate_slowmo", [])
		"yeet":
			for human in Globals.get_all_humans():
				Network.send(0, human, "RPC_apply_velocity", [Vector3(0.0, 9.0, 0.0), NodePath("")])
		"dummy_hunter":
			_spawn_dummy(HUNTER, false, false)
		"dummy_jugg":
			_spawn_dummy(JUGG, true, false)
		"solo_survivor":
			solo_survivor = not solo_survivor
			_admin_note("Solo test %s. Restarting the round..." % ("ON: you are a survivor" if solo_survivor else "OFF: normal juggernaut picking"))
			_restart_round()
