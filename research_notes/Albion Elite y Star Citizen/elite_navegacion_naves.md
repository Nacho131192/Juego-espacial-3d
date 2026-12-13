# Elite Dangerous: galactic navigation and ships (design research)

Research note, December 2026. Fandom wiki, elitedangerous.com update notes and the ED_LRR docs all refused direct fetches (HTTP 402/403). Most numbers below therefore come from search-result excerpts of those pages, Wikipedia, press articles and community guides. Wherever a figure rests on a single fan or community source, or sources disagree, the note says so.

## 1. The galaxy: scale, Stellar Forge, the Bubble, discovery and naming

### Takeaway
Elite simulates a 1:1 Milky Way of about 400 billion systems. Roughly 150,000 are real catalogued stars and the rest come from the procedural "Stellar Forge". Human activity is packed into a small "Bubble" of about 20,000 inhabited systems, 150-200 ly around Sol. After 10+ years, players have visited well under 1% of the galaxy. The scale is the selling point, but almost all of it is content players never meet.

### Cited Findings
- Frontier describes Stellar Forge as the system that generates "around 400 billion star systems" in a "1:1 scale Milky Way" — [elitedangerous.com/explore](https://www.elitedangerous.com/explore) (search excerpt); same count in [Guinness World Records](https://www.guinnessworldrecords.com/world-records/88877-most-star-systems-in-a-space-trading-videogame) and [PC Gamer (alpha announcement)](https://pcgamer.com/elite-dangerous-final-alpha-phase-landing-may-15th-contains-over-400-billion-star-systems)
- About 150,000 systems are based on real astronomical data. The rest come from Stellar Forge plus artistic direction — [Wikipedia](https://en.wikipedia.org/wiki/Elite_Dangerous)
- The Bubble holds about 20,000 inhabited systems and covers about 13.8 million cubic ly. The wiki disagrees with itself on the radius: about 150 ly ([Galaxy page](https://elite-dangerous.fandom.com/wiki/Galaxy)) vs. an ellipsoid of about 200 ly ([Core Systems page](https://elite-dangerous.fandom.com/wiki/Core_Systems)). Players informally put the edge at about 400-500 ly from Sol ([Steam](https://steamcommunity.com/app/359320/discussions/0/3109145219797849162)).
- Share of the galaxy explored, by date:
  - 2018: 112,863,791 systems discovered, about 0.028% — [Frontier forums](https://forums.frontier.co.uk/goto/post?id=6468749)
  - Earlier: PC Gamer reported about 0.003% (15.8M systems, from the EDSM database) — [PC Gamer](https://www.pcgamer.com/elite-dangerous-players-have-only-explored-0003-percent-of-the-galaxy)
  - About 11 years after launch: "less than 0.1%" per developer statistics — [Mein-MMO](https://mein-mmo.de/en/a-popular-scifi-mmo-has-been-around-for-almost-11-years-yet-players-have-explored-less-than-0-1-percent-of-the-galaxy,1530774)
- Discovery credit: the first commander to scan bodies (Discovery Scanner + FSS) and sell the data to Universal Cartographics gets "First Discovered By", shown on the system map. The first to fully map a body with the DSS and sell the data gets "First Mapped By" — [Fandom: Detailed Surface Scanner](https://elite-dangerous.fandom.com/wiki/Detailed_Surface_Scanner) (search excerpt)
- Players mostly met in-game content in the Bubble; remote "permit-locked" pockets also exist — [Inara logbook](https://inara.cz/elite/logbook/23978/)

### Inferences
- The "400 billion" figure is a marketing and immersion hook more than a gameplay resource. Exploration is fun because of discovery credit and the odds of finding rare bodies, not because of how many systems exist. A 20-30 system game can keep the "first to discover" feeling (log entries, names, rewards) without the empty space.
- Packing all content into a small dense "bubble", with an empty frontier around it, is a structure a small game can copy: a hub cluster plus a few remote frontier systems.

### Gaps
- Procedural naming scheme: sector names plus a letter/number code, e.g. "Sector XX-Y d1-23". I could not fetch a source with the exact format; this is from unverified recollection.
- No primary source for how Stellar Forge works internally (mass distribution, then star formation, then accretion into planets). Frontier talks/blogs would be needed.
- No official current (2026) explored-percentage figure.

## 2. Frame Shift Drive, hyperspace jumps, fuel, neutron boosts, route plotting, fleet carriers

### Takeaway
One module, the Frame Shift Drive (FSD), handles both hyperspace jumps between systems and supercruise within them. Jump range depends on ship mass, the FSD's class (size) and rating (quality), which set how much fuel one jump can burn, and on how much fuel is aboard. Range can be pushed further by:
- engineering
- a consumable "FSD injection" synthesised from materials (similar to the player-crafted jump fuel planned for this game)
- a risky 4x "supercharge" from neutron-star jets

Fuel is refilled by scooping certain star classes. Long hauls are done with neutron highways or 500 ly fleet-carrier jumps.

### Cited Findings
- Hyperspace jump range depends on total ship mass, including modules, cargo and fuel — [Fandom: Hyperspace](https://elite-dangerous.fandom.com/wiki/Hyperspace) (search excerpt); [Prima guide](https://primagames.com/?p=31534)
- The FSD's class and rating set a maximum fuel per jump, which caps range. Picking a target beyond it gives a "max fuel exceeded" message — [ED_LRR travel doc](https://gitdab.com/Earthnuker/ED_LRR/blame/commit/972e2c2900fa6c42680ad7e23a76c45902d22633/docs_mdbook/src/intro/ed_travel.md); [Steam](https://steamcommunity.com/app/359320/discussions/0/5717866822623020562)
- Engineering: the "Increased Range" FSD blueprint adds range but cuts integrity and raises mass and power draw — [Fandom](https://elite-dangerous.fandom.com/wiki/Increased_Range_Frame_Shift_Drive); [Inara blueprint](https://inara.cz/elite/blueprint/2). Experimental effects (community, anecdotal):
  - "Deep Charge" allows more fuel per jump
  - "Mass Manager" slightly improves range per unit of fuel
  — [Steam](https://steamcommunity.com/app/359320/discussions/0/3397428060598265975)
- Neutron-star supercharge: fly through a neutron star's polar jet in supercruise to boost the next jump. It damages the FSD slightly each time.
  - Neutron stars: x4
  - White dwarfs: sources conflict, x1.5 ([FSD Supercharging](https://elite-dangerous.fandom.com/wiki/FSD_Supercharging)) vs. x1.25 ([Fandom FSD excerpt](https://elite-dangerous.fandom.com/wiki/Frame_Shift_Drive)). newp.io lists "50% and 300%" boosts ([newp.io](https://newp.io/fuel-scooping)), i.e. x1.5 and x4.
- Players chain jumps between neutron stars ("neutron highways") — [FSD Supercharging](https://elite-dangerous.fandom.com/wiki/FSD_Supercharging)
- A supercharge cannot be stacked with an FSD Injection — [Fandom FSD](https://elite-dangerous.fandom.com/wiki/Frame_Shift_Drive) (search excerpt)
- The FSD makes some heat while charging, much more within star-scooping range — same source
- Fuel scooping:
  - Scoopable star classes follow the mnemonic "KGBFOAM" (K, G, B, F, O, A, M)
  - Not scoopable: brown dwarfs, T Tauri, white dwarfs, neutron stars, black holes, Wolf-Rayet, carbon, Herbig Ae/Be
  - It happens automatically in supercruise near the star; heat is the main limit
  - The scoop takes an optional internal slot
  — [newp.io](https://newp.io/fuel-scooping); [Steam](https://steamcommunity.com/app/359320/discussions/0/535150948613496830/)
- Running dry spawned a player-run rescue culture: the "Fuel Rats" deliver fuel to stranded commanders — [botfodder.com](http://botfodder.com/index.php/2017/08/03/elite-dangerous-how-to-not-be-a-fuelrat-client-and-what-to-do-if-you-become-one/)
- Fleet carriers (released April 2020):
  - Jumps of up to 500 ly, fuelled by Tritium (a minable or tradeable commodity)
  - About 68 t of Tritium per 500 ly jump for an empty carrier with no services; services and cargo raise consumption, and players report about 125 t for an "average" carrier
  - Range drops slightly at very high cargo, to a minimum of about 480 ly
  — [Frontier launch announcement](https://www.elitedangerous.com/news/fleet-carriers-update-launch-announcement); [TheGamer guide](https://www.thegamer.com/elite-dangerous-fleet-carriers-guide/); [everycalculators](https://everycalculators.com/elite-dangerous-fleet-carrier-calculator.html); [Steam](https://steamcommunity.com/app/359320/discussions/0/2445965520309154616)
- A carrier costs about 5 billion credits — [note.com guide](https://note.com/modern_mink4378/n/na0e6b88040b7?hl=en)
- Carriers can host services such as Universal Cartographics (selling exploration data) and repair/rearm — [Steam](https://steamcommunity.com/app/359320/discussions/0/3198116134624293592/?l=latam)

### Inferences
- Elite's travel layering, worth copying in small form:
  - a range stat tied to mass and drive quality (a trade-off between cargo and range)
  - a free but slow refuel (scooping, which needs the right star type, so star type matters)
  - a craftable consumable boost (FSD injection)
  - a risky environmental boost (neutron jets)
- The planned game's crafted jump fuel lines up with Elite's FSD injection ("jumponium"). In Elite that is an optional boost, though, and the baseline fuel is free from stars. If crafted fuel is the *only* way to jump, softlock risk goes up (Elite needed the Fuel Rats). Consider a free slow fallback or a rescue mechanic.
- Fleet carriers are a "mobile base" that solves long travel, at a very high price and with a refuelling chore.

### Gaps
- Exact jump-range formula (optimal mass, fuel multiplier, power constant per rating) and per-class numbers: ED_LRR and the Fandom FSD page were blocked.
- FSD injection grades (believed to be +25% / +50% / +100% range from basic/standard/premium synthesis, using materials such as polonium, arsenic and yttrium): **not verified**, as no reachable source confirmed the figures.
- FSD charge time, hyperspace tunnel duration, cooldown: not found.
- Galaxy-map route plotter details (fastest vs. economical routes, scoopable-only filter, neutron-routing tools such as Spansh): only indirect evidence ([Steam thread on filtering scoopable stars](https://steamcommunity.com/app/359320/discussions/0/3776868105345531084/)).

## 3. Supercruise: in-system travel, approach, interdiction, the boredom problem and the fixes

### Takeaway
Inside a system, ships fly in supercruise at up to about 2,000c (Wikipedia). Speed is limited near gravity wells, so arriving means throttling down so you neither overshoot nor drop out too fast. The community turned this into a ritual: full throttle until about 7 seconds (some say 6) from target, then 75% throttle. Long supercruise legs, sometimes over an hour to distant stars, are a classic complaint. Frontier added:
- the **Supercruise Assist** module, which auto-throttles and drops you at the target but is not full autopilot
- the **Supercruise Overcharge (SCO) FSD**, a boost-in-supercruise that greatly speeds in-system travel at the cost of heavy fuel use, heat, hull damage and control interference

### Cited Findings
- Supercruise speed reaches about 2,000x light speed in a system; hyperspace handles travel between systems — [Wikipedia](https://en.wikipedia.org/wiki/Elite_Dangerous)
- Speeds are shown in c or Mm/s (1c = 300 Mm/s) — [Fandom: Supercruise](https://elite-dangerous.fandom.com/wiki/Supercruise) (search excerpt)
- The "7-second rule": full throttle until the ETA reads 7 s, then 75% throttle. Several players argue 6 s is optimal, and a 2017 comparison video found "gravity braking" the fastest method — [Frontier forums](https://forums.frontier.co.uk/goto/post?id=8632353); [elitepve.com](https://elitepve.com/viewtopic.php?p=83705); [Steam](https://steamcommunity.com/app/359320/discussions/0/1620599015912949746)
- Complaint: "sitting and supercruising for over an hour is not fun" — [Steam](https://steamcommunity.com/app/359320/discussions/0/1620599015912949746/?ctp=2)
- Supercruise Assist (all player reports; the module's release update was not found):
  - handles the deceleration and drop near the target, but you still jump and roughly point the ship yourself
  - throttles to only about 75% on auto throttle
  - disengages if a planet blocks the target
  - can drop you faster than a manual drop allows
  — [Steam "Autopilot"](https://steamcommunity.com/app/359320/discussions/0/2265817650396299129/); [Steam](https://steamcommunity.com/app/359320/discussions/0/2279330983555437895/); [Frontier forums](https://forums.frontier.co.uk/threads/supercruise-assist-dropping-out-at-any-speed.511625/)
- SCO FSD introduction:
  - Update 18.02 (10 April 2024) added a new FSD with a "brand new feature" — [Frontier forums](https://forums.frontier.co.uk/threads/update-18-02-wednesday-10th-april.624395)
  - Update 18.04 added a full range of SCO FSDs in sizes 2-7, ratings E-A, lifted their jump-range safety limits, and fixed the Dolphin and Diamondback Scout running too cold while overcharging — [18.04 notes](https://www.elitedangerous.com/update-notes/4-0-18-04) (search excerpt)
  - Wikipedia files it under the 2023 Thargoid-war content, so the dates conflict. The patch notes (April 2024) are the more primary source.
- How SCO works:
  - Press boost in supercruise to overcharge
  - Acceleration of "up to 6,000 times" light speed depending on drive class/size, per a Steam guide ([Steam SCO guide](https://steamcommunity.com/sharedfiles/filedetails/?id=3445518261)). The Fandom excerpt says "100x" ([Fandom FSD (SCO)](https://elite-dangerous.fandom.com/wiki/Frame_Shift_Drive_(SCO))); the sources conflict.
  - Costs: great fuel use, severe heat (heatsinks or extra tanks help), control interference, overshooting, and damaging emergency drops if you hit a body
  - Turned off during interdiction
  - In-fiction Galnet reported "immense mechanical and thermal stress… severe hull damage" — [Galnet 9 May 3310](https://community.elitedangerous.com/galnet/09-MAY-3310)
- A later "Mk II" SCO FSD does not take the usual flat 1% damage when supercharging — [Fandom FSD (SCO)](https://elite-dangerous.fandom.com/wiki/Frame_Shift_Drive_(SCO)) (search excerpt)

### Inferences
- In-system distances that feel big but cost minutes are Elite's central tension. A small arcade game should get the *sense* of scale (big bodies, speed-up/slow-down near planets, a clear arrival moment) while keeping legs to seconds or tens of seconds.
- The "7-second rule" shows that a skill-based approach to a target was engaging for some players, but it was learned folklore and never explained in-game. If an approach mechanic is used, show it clearly (an ETA plus a "slow down now" cue).
- Even Frontier ended up selling a *risky boost* to make travel shorter (SCO). Building a "faster travel with a cost" button from the start (fuel, heat, risk) gives agency instead of passive waiting.

### Gaps
- Interdiction mechanics in detail (the tug-of-war minigame steering toward an escape vector; submitting leads to a shorter FSD cooldown) and glide-to-planet-surface details: no source fetched, recollection only.
- Exact top supercruise speed (2,001c is a common community figure) not confirmed in reachable sources; Wikipedia says "about 2,000".
- Release update of the Supercruise Assist module not found (thought to be 2019, unverified).

## 4. Galaxy map, system map, exploration scanning (FSS/DSS) and selling data

### Takeaway
The galaxy map shows star positions and classes, plus data on populated or already-reported systems; unvisited systems show little detail. Inside a system, the player uses:
- the Full Spectrum System Scanner (FSS), a tune-the-frequency minigame that reveals bodies
- the Detailed Surface Scanner (DSS), a probe-firing minigame that maps a body

Data is sold to Universal Cartographics for credits and "first discovered/mapped" credit. The FSS/DSS model arrived with *Beyond* (2018-era).

### Cited Findings
- Credit rules:
  - FSS identifies bodies; selling that data gives "First Discovered By"
  - DSS probes map a body; the first to map it and sell gives "First Mapped By"
  - You can still get first-mapped on bodies someone else discovered
  - Full mapping earns an efficiency bonus if done with few probes
  — [Fandom: DSS](https://elite-dangerous.fandom.com/wiki/Detailed_Surface_Scanner) (search excerpt); [DigiLabsPro](https://www.digilabspro.com/elite-dangerous-how-to-use-detailed-surface-scanner/) (low-quality source, payout numbers not used)
- Exploration data is sold to Universal Cartographics at stations, and at fleet carriers with the cartographics service — [Steam](https://steamcommunity.com/app/359320/discussions/0/3198116134624293592/?l=latam)
- An Explorer rank exists (up to Elite V), along with Combat, Trade, Mercenary and Exobiologist ranks — [Wikipedia](https://en.wikipedia.org/wiki/Elite_Dangerous)
- Community tools fill galaxy-map gaps (EDSM, EDAstro) — [EDAstro](https://edastro.com/exploration/)

### Inferences
- The before/after-visit info split (star class only, then a full body list after scanning) is a cheap, effective exploration loop. For 20-30 systems: show star type and rough danger on the galaxy map; reveal bodies, stations and resources only after arrival plus a scan minigame.
- Making scanning a short *active* minigame (FSS tuning, DSS probe placement) was seen as an improvement over the earlier passive "honk" scanner.

### Gaps
- Exact galaxy-map filters, and what the system map shows for unvisited vs. visited systems: no source fetched.
- Exploration payout values: not found in a reliable source.
- Exact release (Beyond Chapter Four, Dec 2018) of the FSS/DSS rework is unverified; no source reached.

## 5. Ships, modules, outfitting, rebuy, Engineering

### Takeaway
More than 45 flyable ships (plus carriers), each with:
- **core** internals (thrusters, FSD, power plant, power distributor, life support, sensors, fuel tank)
- **optional** internals (cargo, scoop, scanners, shield gen…)
- **hardpoints** (weapons) and **utility** mounts

Modules have a **class** (size, 1-8) and a **rating** (A-E quality) and must fit within the power and mass budget. Death costs a **rebuy** of about 5% of ship plus module value. **Engineering** improves modules with blueprints (grades 1-5) using collected materials and engineer reputation. It is the main grind source, though remote "pinned blueprint" engineering (2018) eased it.

### Cited Findings
- Over 45 flyable ships plus Drake and Javelin carriers. Flight model: "Newtonian physics with a fly-by-wire layer applied on top", flight assist on by default — [Wikipedia](https://en.wikipedia.org/wiki/Elite_Dangerous)
- Module categories:
  - Core modules are critical to operation (thrusters, power distributor, etc.)
  - Optional internals are add-ons (scanners, cargo racks)
  - Hardpoints are weapons; utility mounts hold defensive systems
  — [Medium outfitting guide](https://rodneyorpheus.medium.com/how-to-outfit-your-ship-in-elite-dangerous-6ac863f991b7); [Steam ship guide](https://steamcommunity.com/sharedfiles/filedetails/?id=740383249)
- Class means module size, and core modules should match slot size. Higher-rated modules can be limited by power draw — [Steam](https://steamcommunity.com/app/359320/discussions/0/611702631221517102)
- Rebuy:
  - Automatic, no purchase step; the cost is shown in the outfitting and right-hand panels
  - Commonly about 5% of ship plus module value — [Steam guide](https://steamcommunity.com/app/359320/discussions/0/485623406955626685/)
  - One thread says 10% of hull plus 5% of modules — [Steam](https://steamcommunity.com/app/359320/discussions/0/1639801448917278263)
  - Sources conflict; possibly a rule change or a misremembered figure
- Engineering:
  - Pin one blueprint per engineer, then apply it remotely at any station with outfitting or at a fleet carrier, up to unlocked grades
  - Experimental effects need an in-person visit
  - Remote crafts don't add engineer reputation
  - Materials are stored per commander, not in cargo
  - Remote Workshop came with Beyond Chapter One (3.0, early 2018)
  — [Fandom: Remote Workshop](https://elite-dangerous.fandom.com/wiki/Remote_Workshop) (search excerpt); [Steam "Engineers for dummies"](https://steamcommunity.com/app/359320/discussions/0/1694922345925816734/)
- How grindy engineering feels: one veteran says "I don't find it terribly grindy" if you know where to farm; newer players find material use heavy (anecdotal) — same thread
- Odyssey (May 2021) launched to a "Mostly Negative" Steam rating, with criticism of "a steep grind for instrumental resources" — [Wikipedia](https://en.wikipedia.org/wiki/Elite_Dangerous)

### Inferences
- The slot-size plus quality-rating grid, under power and mass budgets, is a compact, readable outfitting system. It suits a small game well: few slots, sizes 1-3, ratings C/B/A.
- Rebuy as a % of fitted value makes death sting in proportion to investment, without permadeath. A single-player game could use a lighter version (lose cargo plus a % fee).
- Engineering is where Elite's progression turns into a material-collection grind (random drops, caps, trading between grades). For a small game, crafting should use few materials with clear sources. The planned jump-fuel crafting should not depend on random-drop farming.

### Gaps
- Exact current rebuy % (a "5%" and an "insurance discount" exist in recollection); no official source reached.
- Max module size/class per ship, engineering grade numbers, material storage caps (believed 300/250/200/150/100 per grade, **unverified**).
- 2024-2026 ship additions (e.g. ARX-purchasable pre-built ships, Mandalay, Type-8, Python Mk II, etc.): not confirmed in reachable sources.

## 6. What feels good and what is criticised

### Takeaway
Praise centres on:
- the cockpit flight feel (Newtonian with fly-by-wire)
- breathtaking scale ("the most immersive… recreation of deep space")
- sound design
- VR (ship and SRV only)

Criticism, consistent for a decade:
- "broad but shallow" / "mile wide, inch deep"
- repetitive generic missions
- long dead time in travel ("long, shallow valleys of boredom")
- grind for ships and engineering

### Cited Findings
- Metacritic 80/100 PC (55 critics) — [Wikipedia](https://en.wikipedia.org/wiki/Elite_Dangerous)
- PC Gamer 86/100: "potentially a classic", but "broad but somewhat shallow foundations" — via [Wikipedia](https://en.wikipedia.org/wiki/Elite_Dangerous)
- Eurogamer 8/10: "probably the most immersive and compelling recreation of deep space ever seen in gaming", with some repetitive gameplay — via [Wikipedia](https://en.wikipedia.org/wiki/Elite_Dangerous)
- IGN 7.4/10: "long, shallow valleys of boredom" between intense moments — via [Wikipedia](https://en.wikipedia.org/wiki/Elite_Dangerous)
- Scale and VR: "the sense of scale as you drift up to a station, or supercruise past a ringed gas giant, is unmatched". Odyssey on-foot content is not VR (a flat panel) and Frontier said it isn't adding it; no VR motion controllers — [simracingcockpit.gg](https://simracingcockpit.gg/the-best-vr-flight-games-and-sims/); [VR Today](https://vrtodaymagazine.com/elite-dangeous-vr-review/)
- User reviews:
  - "huge galaxy with very few meaningful or fun ways to interact with it" — [Metacritic PS4 user reviews](https://www.metacritic.com/game/elite-dangerous/user-reviews/?platform=playstation-4&sort-by=score&num_items=30&page=1)
  - better ships need "thousands of hours"; grind "extremely repetitive" — [Metacritic PC user reviews](https://www.metacritic.com/game/elite-dangerous/user-reviews/?platform=pc&page=1)
- Counterpoints:
  - a long-time player says they can no longer call it "mile wide, inch deep", citing improved mining and engineers — [Steam](https://steamcommunity.com/app/359320/discussions/0/2293968408146742053/?ctp=4)
  - another "never really bought" the criticism — [ResetEra](https://www.resetera.com/threads/i-cant-bring-myself-to-play%E2%80%A6-elite-dangerous.963474/)
- EVE players' view: missions "generic", an "ungodly grind" for new ships — [EVE forums archive](https://forums-archive.eveonline.com/topic/458577/)
- Later content timeline (context for "current state"):
  - Horizons: Dec 2015, free from Oct 2020
  - Beyond: 2018
  - Fleet Carriers: Apr 2020
  - Odyssey: May 2021
  - Thargoid Titans war: 2023
  - System colonisation: announced Oct 2024, beta Feb 2025, full release 11 Nov 2025
  — [Wikipedia](https://en.wikipedia.org/wiki/Elite_Dangerous)

### Inferences
- What Elite proves works: tactile cockpit flight, audio that sells the scale, and memorable arrival moments (dropping out next to a planet or station).
- What it warns against: procedural breadth with few interaction types, travel time as padding, and progression gated behind repetitive material grind.
- Design rules for a 20-30-system arcade game:
  1. Every system needs a hand-made or strongly varied "reason to be there".
  2. Travel legs should be short or interactive (risk/reward boosts, events en route).
  3. Show the approach and slow-down clearly.
  4. Keep crafting loops (jump fuel) short and readable.

### Gaps
- Could not fetch full RPS, Eurogamer or PC Gamer retrospectives (2024-2026); only Wikipedia's summary of launch reviews.
- No 2025-2026 critical reappraisal of colonisation's effect on the "shallow" criticism was found.
