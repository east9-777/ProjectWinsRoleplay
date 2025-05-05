/*---------------------------------------------------------------------------------------------
 *  File: Miscellaneous/VehicleInfo.pwn
 *  Created at: 01/03/2025 16:35
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

new const kVehiclesVelocity[212] = {
    159, // Landstalker
    148, // Bravura
    188, // Buffalo
    111, // Linerunner
    134, // Perennial
    165, // Sentinel
    111, // Dumper
    150, // Firetruck
    101, // Trashmaster
    159, // Stretch
    131, // Manana
    223, // Infernus
    170, // Voodoo
    111, // Pony
    107, // Mule
    194, // Cheetah
    155, // Ambulance
    143, // Leviathan
    116, // Moonbeam
    150, // Esperanto
    146, // Taxi
    155, // Washington
    141, // Bobcat
    100, // Mr. Whoopee
    137, // BF Injection
    214, // Hunter
    175, // Premier
    167, // Enforcer
    158, // Securicar
    203, // Banshee
    184, // Predator
    131, // Bus
    95,  // Rhino
    112, // Barracks
    169, // Hotknife
    0,   // Article Trailer
    150, // Previon
    159, // Coach
    144, // Cabbie
    170, // Stallion
    137, // Rumpo
    76,  // RC Bandit
    140, // Romero
    127, // Packer
    111, // Monster
    165, // Admiral
    240, // Squallo
    145, // Seasparrow
    190, // Pizzaboy
    185, // Tram
    0,   // Article Trailer 2
    195, // Turismo
    183, // Speeder
    57,  // Reefer
    130, // Tropic
    159, // Flatbed
    107, // Yankee
    96,  // Caddy
    159, // Solair
    137, // Topfun Van (Berkley's RC)
    135, // Skimmer
    207, // PCJ-600
    190, // Faggio
    210, // Freeway
    45,  // RC Baron
    50,  // RC Raider
    148, // Glendale
    142, // Oceanic
    186, // Sanchez
    145, // Sparrow
    158, // Patriot
    111, // Quad
    125, // Coastguard
    107, // Dinghy
    150, // Hermes
    175, // Sabre
    220, // Rustler
    188, // ZR-350
    119, // Walton
    141, // Regina
    186, // Comet
    97,  // BMX
    158, // Burrito
    124, // Camper
    64,  // Marquis
    100, // Baggage
    65,  // Dozer
    181, // Maverick
    170, // News Chopper
    141, // Rancher
    158, // FBI Rancher
    150, // Virgo
    142, // Greenwood
    183, // Jetmax
    217, // Hotring Racer
    178, // Sandking
    164, // Blista Compact
    190, // Police Maverick
    109, // Boxville
    124, // Benson
    142, // Mesa
    30,  // RC Goblin
    217, // Hotring Racer A
    217, // Hotring Racer B
    175, // Bloodring Banger
    141, // Rancher (Lure)
    181, // Super GT
    167, // Elegant
    109, // Journey
    105, // Bike
    130, // Mountain Bike
    133, // Beagle
    115, // Cropduster
    151, // Stuntplane
    122, // Tanker
    144, // Roadtrain
    159, // Nebula
    159, // Majestic
    166, // Buccaneer
    272, // Shamal
    272, // Hydra
    209, // FCR-900
    209, // NRG-500
    197, // HPV1000
    131, // Cement Truck
    162, // Towtruck
    159, // Fortune
    150, // Cadrona
    178, // FBI Truck
    150, // Willard
    61,  // Forklift
    71,  // Tractor
    111, // Combine Harvester
    169, // Feltzer
    170, // Remington
    160, // Slamvan
    175, // Blade
    0,   // Freight
    0,   // Brown Streak
    101, // Vortex
    150, // Vincent
    205, // Bullet
    166, // Clover
    152, // Sadler
    150, // Firetruck (ladder variant)
    148, // Hustler
    150, // Intruder
    144, // Primo
    158, // Cargobob
    155, // Tampa
    146, // Sunrise
    159, // Merit
    122, // Utility Van
    193, // Nevada
    145, // Yosemite
    160, // Windsor
    111, // Monster A
    111, // Monster B
    157, // Uranus
    179, // Jester
    171, // Sultan
    155, // Stratum
    179, // Elegy
    160, // Raindance
    89,  // RC Tiger
    166, // Flash
    161, // Tahoma
    175, // Savanna
    148, // Bandito
    0,   // Freight Flat Trailer
    0,   // Brown Streak Trailer
    94,  // Kart
    61,  // Mower
    111, // Dune
    61,  // Sweeper
    159, // Broadway
    159, // Tornado
    250, // AT-400
    131, // DFT-30
    159, // Huntley
    154, // Stafford
    200, // BF-400
    137, // Newsvan
    86,  // Tug
    0,   // Petrol Trailer
    154, // Emperor
    211, // Wayfarer
    166, // Euros
    109, // Hotdog
    164, // Club
    0,   // Freight Box Trailer
    0,   // Article Trailer 3
    266, // Andromada
    135, // Dodo
    62,  // RC Cam
    118, // Launch
    177, // Police Car (LSPD)
    177, // Police Car (SFPD)
    177, // Police Car (LVPD)
    159, // Ranger
    152, // Picador
    111, // S.W.A.T.
    171, // Alpha
    173, // Phoenix
    148, // Glendale (destroyed)
    152, // Sadler (destroyed)
    0,   // Baggage Trailer A
    0,   // Baggage Trailer B
    0,   // Tug Stairs Trailer
    109, // Boxville (burglary)
    0,   // Farm Trailer
    0,   // Utility Trailer
};

new const kVehiclesName[212][] = {
    "Landstalker",
    "Bravura",
    "Buffalo",
    "Linerunner",
    "Perennial",
    "Sentinel",
    "Dumper",
    "Firetruck",
    "Trashmaster",
    "Stretch",
    "Manana",
    "Infernus",
    "Voodoo",
    "Pony",
    "Mule",
    "Cheetah",
    "Ambulance",
    "Leviathan",
    "Moonbeam",
    "Esperanto",
    "Taxi",
    "Washington",
    "Bobcat",
    "Mr. Whoopee",
    "BF Injection",
    "Hunter",
    "Premier",
    "Enforcer",
    "Securicar",
    "Banshee",
    "Predator",
    "Bus",
    "Rhino",
    "Barracks",
    "Hotknife",
    "Trailer",
    "Previon",
    "Coach",
    "Cabbie",
    "Stallion",
    "Rumpo",
    "RC Bandit",
    "Romero",
    "Packer",
    "Monster",
    "Admiral",
    "Squalo",
    "Seasparrow",
    "PizzaBoy",
    "Tram",
    "Trailer 2",
    "Turismo",
    "Speeder",
    "Reefer",
    "Tropic",
    "Flatbed",
    "Yankee",
    "Caddy",
    "Solair",
    "RC Van",
    "Skimmer",
    "PCJ-600",
    "Faggio",
    "Freeway",
    "RC Baron",
    "RC Raider",
    "Glendale",
    "Oceanic",
    "Sanchez",
    "Sparrow",
    "Patriot",
    "Quad",
    "Coastguard",
    "Dinghy",
    "Hermes",
    "Sabre",
    "Rustler",
    "ZR-350",
    "Walton",
    "Regina",
    "Comet",
    "BMX",
    "Burrito",
    "Camper",
    "Marquis",
    "Baggage",
    "Dozer",
    "Maverick",
    "News Chopper",
    "Rancher",
    "FBI Rancher",
    "Virgo",
    "Greenwood",
    "Jetmax",
    "Hotring C",
    "Sandking",
    "Blista Compact",
    "Police Maverick",
    "Boxville",
    "Benson",
    "Mesa",
    "RC Goblin",
    "Hotring A",
    "Hotring B",
    "Bloodring Banger",
    "Rancher Lure",
    "Super GT",
    "Elegant",
    "Journey",
    "Bike",
    "Mountain Bike",
    "Beagle",
    "Cropduster",
    "Stuntplane",
    "Tanker",
    "RoadTrain",
    "Nebula",
    "Majestic",
    "Buccaneer",
    "Shamal",
    "Hydra",
    "FCR-900",
    "NRG-500",
    "HPV1000",
    "Cement Truck",
    "Towtruck",
    "Fortune",
    "Cadrona",
    "FBI Truck",
    "Willard",
    "Forklift",
    "Tractor",
    "Combine Harvester",
    "Feltzer",
    "Remington",
    "Slamvan",
    "Blade",
    "Freight",
    "Brownstreak",
    "Vortex",
    "Vincent",
    "Bullet",
    "Clover",
    "Sadler",
    "FiretruckLA",
    "Hustler",
    "Intruder",
    "Primo",
    "Cargobob",
    "Tampa",
    "Sunrise",
    "Merit",
    "Utility Van",
    "Nevada",
    "Yosemite",
    "Windsor",
    "Monster A",
    "Monster B",
    "Uranus",
    "Jester",
    "Sultan",
    "Stratum",
    "Elegy",
    "Raindance",
    "RC Tiger",
    "Flash",
    "Tahoma",
    "Savanna",
    "Bandito",
    "Freight Trailer",
    "Streak Trailer",
    "Kart",
    "Mower",
    "Dune",
    "Sweeper",
    "Broadway",
    "Tornado",
    "AT400",
    "DFT-30",
    "Huntley",
    "Stafford",
    "BF-400",
    "Newsvan",
    "Tug",
    "Petrol Trailer",
    "Emperor",
    "Wayfarer",
    "Euros",
    "Hotdog",
    "Club",
    "Freight Trailer",
    "Trailer 3",
    "Andromada",
    "Dodo",
    "RC Cam",
    "Launch",
    "LSPD car",
    "SFPD car",
    "LVPD car",
    "Ranger",
    "Picador",
    "SWAT",
    "Alpha",
    "Phoenix",
    "Glendale damaged",
    "Sadler damaged",
    "Baggage Trailer A",
    "Baggage Trailer B",
    "Stairs Trailer",
    "Boxville",
    "Farm Trailer",
    "Utility Trailer"
};
