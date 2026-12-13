# Elite Dangerous: professions, piracy, economy and overall design (research notes, Dec 2026)

> Method note: the Elite Dangerous Fandom wiki (HTTP 402), Frontier's own site/dev logs (403), MassivelyOP (403), SteamDB (403) and Frontier forums (403) all refused automated fetches during this session. Many findings below therefore come from search-result snippets of those pages, not full reads. Items marked **[BK]** are well-known community knowledge from the researcher's background that could NOT be verified against a fetched source in this session. Treat them as plausible but unverified, and keep them out of anything presented as cited fact.

## Trading (markets, economy types, supply/demand, routes, rare goods)

### Takeaway
Trading is a supply/demand arbitrage loop: each station's economy type sets what it exports cheaply and imports expensively, and players shuttle goods between complementary economies. The friction (finding routes) was largely solved by third-party tools, so in practice the loop is "look up a route, fly it, repeat". Rare goods are a separate niche: small fixed allocations that sell better the farther you carry them.

### Cited Findings
- Prices follow supply and demand: buy where supply is high, sell where demand is high. Each of the 8 economy types has a high-demand commodity assigned, and population, productivity and tech level also have some influence. One guide advises reading demand rather than supply and running agricultural-to-industrial loops. — [Alioth wiki: Demand Driven Economy](https://wiki.alioth.net/index.php/Demand_Driven_Economy); [Twinfinite trading guide](https://twinfinite.net/ps4/elite-dangerous-guide-trade-profitably-space/)
- Economies depend on each other. Frontier's getting-started guide says Military and High Tech economies "rely to a large degree on Refinery economies". — [Frontier: Getting Started](https://www.elitedangerous.com/news/getting-started-elite-dangerous)
- Example import/export profile: Extraction systems import food, consumer items, explosives, mineral-extractor machinery and H.E. suits, and export technology and consumer tech. Terraforming and Tourism are also economy types. — [Community trading guide (Google Doc)](https://docs.google.com/document/d/1DUUMRpSCZYQTZ_amTd2hQfh4dnXOL3jzKIRQF4hokRE/export?format=pdf) (snippet only)
- Frontier explained the trading system before launch, at Alpha 4 in April 2014. — [PC Gamer](https://pcgamer.com/elite-dangerouss-trading-systems-detailed-by-frontier); [GameWatcher](https://www.gamewatcher.com/2014-29-04-frontier-explains-trading-system-in-elite-dangerous-due-with-alpha-4)
- Rare goods are bought in small amounts at specific stations and "do not fall under the normal rules of the economy", so players restock and resell them repeatedly. — [Prima Games: Bulletin Boards and Rare Trading](https://primagames.com/tips/elite-dangerous-bulletin-boards-and-rare-trading-guide)

### Inferences
- [BK] Each station has finite supply and demand. A large sale pushes the sell price down, and stock regenerates over time. Rare goods become more valuable the farther they travel from their source, with a sweet spot of roughly 150+ ly. These two points are the classic levers; the 150 ly figure was not confirmed by any source here.
- [BK] Community tools (Inara, EDDB in the past, Spansh) receive market data uploaded by players. Route-finding therefore turns into a lookup, which shows that if trade info is fully transparent the "skill" leaves trading. A small single-player game could keep partial information, such as market rumours, a news board, or prices known only at stations you have visited, so that discovery stays part of the loop.
- Economy interdependence (Refinery feeds High Tech and Military) is a cheap way to make a map feel logical. The idea fits a farming/home-base game well: the player's farm can be one node in a producer/consumer chain.

### Gaps
- Exact price-elasticity formulas and regeneration rates were not found. Fandom's Commodities page was blocked.
- The rare-goods distance curve (the ~150 ly figure) is unconfirmed.

## Mining (laser, core, sub-surface, limpets, hotspots, payouts)

### Takeaway
Mining has three or four sub-modes with very different feel. Laser mining in overlapping hotspots is the reliable top earner. Core (deep-core) mining with seismic charges and sub-surface mining with abrasion blasters are more engaging but usually earn less per hour. Hotspot discoveries and market quirks produced boom periods (hundreds of millions of credits per hour) that Frontier later reined in.

### Cited Findings
- The detailed surface scanner reveals ring hotspots. The pulse wave analyser finds asteroids with fissures (core) or sub-surface deposits. — [Frontier forums thread (snippet)](https://forums.frontier.co.uk/goto/post?id=8543747); [TheGamer mining guide](https://www.thegamer.com/elite-dangerous-guide-to-mining/)
- Laser mining platinum earns more credits per hour, but core mining is described as "more engaged and less tedious". One estimate puts a well-equipped laser ship at 200-300+ tons per hour. — [r/EliteMiners (mirror, undated)](https://nyc1.lr.ggtyler.dev/r/eliteminers)
- Before the fleet carrier patch (2020), laser mining Low Temperature Diamonds in the Borann triple hotspot reportedly earned 300M+ credits per hour. Another player reported about 30-40M per hour core mining in a random hotspot. — [Inara squadron mining guide (snippet)](https://inara.cz/elite/squadron-document/7746/2315); [Steam discussion](https://steamcommunity.com/app/359320/discussions/0/2572068292093371426)
- A forum thread title argues that "Core mining and SSD mining are unique/interesting forms of gameplay that are unfortunately not worth the players time", which is a direct balance criticism. — [Frontier forums](https://forums.frontier.co.uk/goto/post?id=8870223)
- A 2025 site claims well-run laser and core loops can exceed 100M per hour in pristine rings. The site sells credits, so treat the figure cautiously. — [GladiatorBoost](https://gladiatorboost.com/news/elite-dangerous-14-proven-credit-making-strategies-every-commander-should-know/)

### Inferences
- [BK] Minute-to-minute laser loop: drop into a ring hotspot, fire a prospector limpet at an asteroid to see its composition and percentage, fire mining lasers, fragments float off, collector limpets (or manual scooping) bring them to the refinery, which fills bins until whole tons reach cargo. Sell at a station with high demand. Some high-value commodities historically had demand caps or price crashes at sale time.
- [BK] Core mining: use the pulse wave analyser to spot glowing core asteroids, place seismic charges on fissures, manage detonation strength, then the asteroid cracks open and releases big chunks (Void Opals, LTDs, Alexandrite...). Sub-surface: an abrasion blaster knocks deposits off the surface. Each mode adds a small skill puzzle on top of the same refinery and sell loop.
- [BK] Mining payouts were tuned several times: buffs around the 2018 mining rework (Beyond Chapter Four), the 2020 Borann LTD boom, and later changes to market demand. "Gold rush" moments drive strong community engagement, but they also inflate the credit economy.
- Lesson: deeper, more interactive sub-modes should pay as well as or better than the brainless mode. Otherwise optimisers ignore the fun content (this is the forum critique above).

### Gaps
- No verified, dated timeline of Frontier's mining nerfs/buffs (LTD/Void Opal price changes, demand mechanics) was found. Fandom's Mining page was blocked.
- No reliable current (2026) credits-per-hour figures were found.

## Exploration (scanning, Codex, first discovery/footfall, selling data)

### Takeaway
Exploration pays in money and in permanence: your name gets attached to bodies you are first to sell data on, or first to walk on, in a 400-billion-star galaxy. The loop is jump, honk/scan the system, map interesting bodies with probes, and survive the trip home, because dying loses all unsold data.

### Cited Findings
- "First Discovered" and "First Mapped" tags are recorded only when you sell the data to Universal Cartographics. "First Footfall" (Odyssey, 2021) is recorded immediately when you disembark on an unclaimed body, and only in unpopulated systems. — [TheGamer: First Footfall](https://www.thegamer.com/elite-dangerous-odyssey-first-footfall-system/); [MMOs.com](https://mmos.com/news/elite-dangerous-dives-into-odyssey-expansions-first-footfall-system)
- Selling cartographic data drives the Explorer rank with the Pilots Federation. — [Bitbucket Exploration 101](https://bitbucket.org/westokyo/anddiscovered/wiki/Elite:%20Dangerous%20-%20Exploration%20101%20-%20The%20New%20Explorer)
- If your ship is destroyed, all unsold exploration data is lost. — [Steam discussion](https://steamcommunity.com/app/359320/discussions/0/1643169167165327516)
- Players had explored only about 0.003% of the galaxy (PC Gamer report). — [PC Gamer](https://www.pcgamer.com/elite-dangerous-players-have-only-explored-0003-percent-of-the-galaxy)
- PC Gamer ran a first-person piece on the emotional payoff of being the first person ever to walk on a planet. — [PC Gamer](https://pcgamer.com/i-was-the-first-ever-person-to-walk-on-this-gross-wet-planet-in-elite-dangerous-odyssey)
- Community expeditions and a "Galactic Mapping Project" historical archive show that exploration produced player-made culture and history. — [Frontier forums](https://forums.frontier.co.uk/goto/post?id=9326305); [Expeditions poster thread](https://forums.frontier.co.uk/threads/expeditions-in-elite-dangerous-a-visual-history-printable-tribute-poster.376017)

### Inferences
- [BK] Since 3.3 (Beyond Chapter Four, Dec 2018) the loop has been: the FSS (Full Spectrum System Scanner) "honk" reveals bodies, a radio-tuning style minigame resolves them, and the DSS (surface probes) maps a body for bonus value. Mapping first and with efficiency pays more. Terraformable and Earth-like worlds and water worlds are the jackpots. The Codex logs biological and geological finds, and Odyssey exobiology (sampling plants on foot) became a major earner.
- What makes it satisfying: (1) your name is permanently stamped on the world, (2) risk accumulates on unbanked data, which makes the trip home tense, (3) rare-find jackpots work as a variable reward, (4) solitude and scenery. For a single-player game, item (1) can become a personal "catalogue/bestiary" with first-find bonuses. Item (2), unbanked loot at risk until you return home, maps directly onto a home-base loop.

### Gaps
- Current exploration payout values and Codex reward details could not be verified.

## Combat and bounty hunting (RES, CZ, wanted, interdictions, NPC pirates)

### Takeaway
PvE combat income comes mostly from killing wanted NPCs in Resource Extraction Sites and Nav Beacons, from Conflict Zones (war states), and above all from stacked massacre missions. Frontier roughly doubled solo combat mission pay in a November 2020 balance pass.

### Cited Findings
- A November 2020 update raised bounty pay and doubled solo massacre/assassination mission payouts on average. — [MassivelyOP 2020](https://massivelyop.com/2020/11/30/elite-dangerous-latest-game-balance-update-ramps-up-pay-for-bounties-and-solo-combat-missions/)
- Massacre stacking: if 4 factions each give a "kill 12 pirates of faction X" mission, killing 12 pirates completes all four at once. — [Steam discussion](https://steamcommunity.com/app/359320/discussions/0/4509877583652667355)

### Inferences
- [BK] Minute-to-minute: fly to a RES (asteroid field near a ring) or a Nav Beacon, use the Kill Warrant Scanner or a basic scan to find "Wanted" NPCs, fight them (system security ships help), and collect bounty vouchers. Cash them at a station of the issuing faction. Conflict Zones: pick a side in a war state and earn combat bonds per kill. Interdiction is a tug-of-war minigame that pulls a target out of supercruise; NPC pirates interdict traders and demand cargo.
- Massacre stacking is a textbook emergent exploit. Missions designed one at a time become multiplicative once a player can stack them, and it became the dominant combat earner. Lesson: either design stacking as an intended feature or cap it.

### Gaps
- Current (2026) bounty or combat values were not verified, and Thargoid war (AX combat, 2022-2024) economics were not researched.

## Smuggling and illegal goods (scans, fines, black markets, legality)

### Takeaway
Legality is per-faction or per-jurisdiction. Carrying illegal cargo risks a station or police scan, and a detected scan brings a fine or bounty. Black markets buy stolen or illegal goods. The December 2026 Law & Disorder update reworked this around criminal systems and visible scan progress.

### Cited Findings
- Law & Disorder (4.5.0.0, 9 Dec 2026): scans show progress bars and scanner indicators. New cockpit icons show wanted status, notoriety, illicit cargo and wanted passengers. Fines can be paid immediately at any starport. Highly wanted players may be refused docking, but can "sneak in". — [Starzen community guide](https://www.starzen.space/t/how-law-disorder-works-crime-piracy-pvp-guide-elite-dangerous/41375) (community summary of a video; unverified against official notes)
- Stolen goods are sold at Black Markets or in the new Criminal systems. — [Search snippet of the Frontier 4.5.0.0 notes / news](https://www.elitedangerous.com/news/updates/4-5-0-0) (not fetched in full)
- Criminal factions now operate like syndicates with their own enforcement and rules, can collect bounties, and affect the BGS. This differs from Anarchy systems, which have no governance. — [Starzen](https://www.starzen.space/t/how-law-disorder-works-crime-piracy-pvp-guide-elite-dangerous/41375)
- A new smuggling-themed ship, the Copperhead, launched with the update. — [MMOHuts](https://mmohuts.com/news/elite-dangerous-law-disorder-update-arrives-december-9-with-crime-rework-and-new-copperhead-ship); [TheBigMMORPGList](https://thebigmmorpglist.com/mmo-news/article/elite-dangerous-november-dev-log-copperhead-law-disorder/)
- A forum thread title argues that "Smuggling and piracy need to be readdressed", meaning pre-2026 dissatisfaction. — [Frontier forums](https://forums.frontier.co.uk/goto/post?id=9440507)

### Inferences
- [BK] Pre-2026 smuggling loop: buy illegal goods (or take smuggling missions), run silent (heat management), approach the station fast to beat the scan, and dock. Getting scanned means a fine plus confiscation. It was a fun skill moment (the "station run") but paid modestly.
- Visible scan progress is a good design pattern. It turns a hidden dice roll into a readable, skill-based tension window.

### Gaps
- Exact fine values, scan timing, and the Powerplay-legality interactions after 4.5 were not verified.

## Player piracy (mechanics, consequences, why weak, PvP vs PvE)

### Takeaway
Until December 2026, piracy was widely seen as the weakest career. Pirates had to disable a ship, shoot its cargo hatch or use hatch-breaker limpets (5-10 t per limpet), then chase drifting canisters, and the consequences outweighed what the stolen cargo was worth. The Law & Disorder update (9 Dec 2026) is Frontier's explicit attempt to make "crime actually pay". It adds stand-and-deliver cargo demands, unconfirmed bounties, notoriety attached to ships, record cleaners and criminal-system havens.

### Cited Findings
- Old system: players complained that hatch breakers eject only about 5-10 t, that disabled ships drift away and make looting impractical, and proposed 25-50 t per breaker with a jam cooldown. — [Frontier forums "Revisiting Piracy"](https://forums.frontier.co.uk/goto/post?id=5145825) (snippet)
- After trade-mission rebalances, traded goods became low-value, "which is why NPC pirating is so unrewarding for anything except mats" (engineering materials). A counter-claim: limpet runs against NPC Type-7s can make about 100M/hour. — [Frontier forums (snippets)](https://forums.frontier.co.uk/goto/post?id=7416491); [Frontier forums](https://forums.frontier.co.uk/goto/post?id=6444192)
- Old notoriety (introduced in Beyond Chapter One, 2018) was gained by violence against clean ships. Critics argued it punished law-abiding players more than criminals, who could repair at anarchy stations. — [Fandom: Notoriety (snippet)](https://elite-dangerous.fandom.com/wiki/Notoriety); [PC Gamer on Beyond Ch.1](https://pcgamer.com/elite-dangerous-beyond-chapter-one-goes-live-next-week)
- MassivelyOP framed the update as Elite "wants crime to actually pay for players". IXBT said fans had "waited 10 years". — [MassivelyOP Oct 2026](https://massivelyop.com/2026/10/15/elite-dangerous-wants-crime-to-actually-pay-for-players-with-its-december-law-and-disorder-update/); [IXBT](https://ixbt.games/en/news/2026/10/22/fanaty-elite-dangerous-zdali-10-let-razrabotciki-nakonec-prislusalis-k-igrokam.amp.html)
- New system (4.5.0.0, 9 Dec 2026):
  - Pirates can demand cargo from NPCs and players instead of needing hatch breakers. Threat, honour and strength affect how the target responds.
  - Crimes start as an Unconfirmed Bounty (UCB). It clears if the pirate leaves before being scanned. It becomes a real bounty if authorities, Omnipol or an on-foot radio report confirm it, and killing a UCB carrier pays out its value.
  - Notoriety moves from the commander to the ship and scales with bounty value.
  - Record Cleaners in criminal systems remove it, as do Administrative Contacts, Syndicate Administrators or surrendering.
  — [Search snippets of the Frontier 4.5.0.0 notes and Oct dev log](https://www.elitedangerous.com/en-US/news/elite-dangerous-october-dev-log-2026-law-disorder); [Starzen](https://www.starzen.space/t/how-law-disorder-works-crime-piracy-pvp-guide-elite-dangerous/41375); [MassivelyOP Dec 2026](https://massivelyop.com/2026/12/10/elite-dangerous-law-and-disorder-update-brings-sweeping-changes-to-crime-punishment-and-piracy/)
- PvP under 4.5: Powerplay kills between rival powers are "acts of war with no criminal penalties". Attacks on unpledged commanders in civilised space bring escalating Pilots Federation consequences, including station lockdowns. — [Starzen](https://www.starzen.space/t/how-law-disorder-works-crime-piracy-pvp-guide-elite-dangerous/41375)

### Inferences
- Why piracy was weak, in summary: (1) the cargo yield per encounter was tiny next to trading the same ship-time, (2) extraction was mechanically fiddly (canisters drift), (3) the punishments (bounties, notoriety, docking bans) were persistent and broad, (4) [BK] in mixed Open/Solo/Private Group play, player victims could simply play Solo, so human targets were scarce and the targets that did appear often fought rather than complied, and (5) NPC "victims" had no compliance logic. The 2026 rework addresses (2), (3) and (5) directly.
- [BK] Open/Solo/PG debate: all three modes share one galaxy and BGS. PvP players complain that rivals "hide" in Solo. PvE players defend Solo as protection from griefing. The result is that consensual piracy never had a reliable victim pool. A single-player game avoids this entirely, but must give NPC targets believable compliance and resistance AI (the honour/threat idea).
- Design lesson: piracy is fun when (a) the demand/comply/flee decision is legible, (b) the haul is meaningful relative to legal work, and (c) heat is temporary and can be shed through gameplay (the UCB escape window, record cleaners). Persistent, account-wide punishment kills it.

### Gaps
- Exact 4.5 numbers (demand success odds, record-cleaner costs, UCB timers) could not be read because the official pages returned 403. Early community reception of the update (days old at time of writing) is unknown.

## Missions and boards (types, rewards, criticisms)

### Takeaway
Missions are procedurally generated per faction on station boards: delivery/courier, source & return, passenger, massacre/assassination, salvage, smuggling, mining. They are the main way to earn reputation and BGS influence. Stackable missions such as massacre became the dominant earners.

### Cited Findings
- Solo massacre and assassination payouts roughly doubled in the Nov 2020 balance pass. — [MassivelyOP 2020](https://massivelyop.com/2020/11/30/elite-dangerous-latest-game-balance-update-ramps-up-pay-for-bounties-and-solo-combat-missions/)
- An August 2024 change meant mission rewards would "no longer be restricted to the 3 usual suspects" (engineering material rewards). — [Steam discussion snippet](https://steamcommunity.com/app/359320/discussions/0/4811511685065862218)
- Failing, abandoning or timing out missions does not affect a faction's influence. — [Fandom: Influence (snippet)](https://elite-dangerous.fandom.com/wiki/Influence)

### Inferences
- [BK] Common criticisms: missions are templated and repetitive ("deliver X to Y"), there is little narrative, boards refresh in ways that encourage "board flipping" (switching modes to reroll offers), rewards are poorly balanced between types, and passenger missions (VIP sightseeing, Beyond-era bulk passengers) had brief lucrative metas.
- Lesson: in a small game, fewer but hand-crafted or parameterised contracts with clear reward rationales beat infinite templated ones. If rerolling is possible, players will optimise it.

### Gaps
- Current per-mission reward ranges and passenger-mission specifics were not verified.

## Factions, reputation, Powerplay, BGS

### Takeaway
Every inhabited system has several minor factions that share influence in percentages. Player actions (missions, trade, bounties, combat bonds, exploration data sales) shift influence and trigger states (Boom, War, Election, Expansion, Famine...), which change markets, mission boards and who owns stations. Powerplay is a separate, higher-level layer of 12+ galactic powers.

### Cited Findings
- Frontier: the BGS is "a representation of how the actions of all players, no matter on which platform or mode, impact the galaxy", with factions battling for influence and control of starports. — [Frontier forums: BGS issues action](https://forums.frontier.co.uk/threads/elite-dangerous-action-taken-to-address-recent-bgs-issues.611225)
- Factions share influence in percentages. A faction can hold several states at once (introduced in Beyond Chapter Four). Player actions have a much larger effect than background drift, and some states lock out certain kinds of influence. — [Fandom: Influence (snippet)](https://elite-dangerous.fandom.com/wiki/Influence); [Inara logbook](https://inara.cz/elite/logbook/82996); [Gaming Nexus](https://www.gamingnexus.com/News/43299/Elite-Dangerous-update-to-combat-issues-that-keep-popping-up-in-Background-Simulation)
- Raising your faction often works by lowering others' influence, for example through ship kills. — [Steam discussion](https://steamcommunity.com/app/359320/discussions/0/1694920442961862234)
- Under 4.5 (2026), criminal factions can now influence the BGS and run their own enforcement. — [Starzen](https://www.starzen.space/t/how-law-disorder-works-crime-piracy-pvp-guide-elite-dangerous/41375)

### Inferences
- [BK] Influence resolves at a daily "tick". Player groups ("player minor factions") adopt systems and push them, which produced long-term goals for squadrons. The system is opaque, though: nobody in-game explains what moved the numbers, so it relies on external tools (Inara, EliteBGS).
- [BK] Powerplay 2.0 (Oct 2024) reworked Powerplay around merit-earning activities and system control tiers. (Reference: the Epic Store 2025 recap, [Epic](https://store.epicgames.com/news/2025-was-huge-for-elite-dangerous-here-s-what-2026-has-to-offer?lang=da), was found but not read.)
- Lesson for a small game: a scaled-down BGS (3-5 factions, each with visible influence bars and states that change prices and contracts) gives "my actions matter" feedback cheaply. It MUST explain cause and effect in-game, which is Elite's biggest failing here.

### Gaps
- Tick mechanics, the Powerplay 2.0 details and influence formulas were not verified.

## Overall design analysis (sandbox, grind, credits, retention, lessons)

### Takeaway
Elite is consistently praised for feel (flight, docking, sound, scale) and criticised as "a mile wide and an inch deep". It has a huge galaxy but repetitive interactions, few goals, and a grind toward expensive ships and engineering. The careers are good loops, but they are poorly balanced against each other, and money metas (mining booms, massacre stacking) dominate player choices.

### Cited Findings
- Expert Reviews: "boundless ambition and scope – but precious little fun", blaming manual tedium. — [Expert Reviews](https://www.expertreviews.co.uk/frontier-developments/elite-dangerous)
- PC Gamer (launch review): praised docking, station detail and "utterly extraordinary sound design", and called the foundations "broad but somewhat shallow". — [PC Gamer review](https://www.pcgamer.com/elite-dangerous-review)
- Gamereactor: "not a lot of depth" within the player-driven roles. — [Gamereactor](https://www.gamereactor.eu/elite-dangerous-review/)
- Player reviews: "mile wide inch deep", repetitive stations, missions and planets, and endgame "hidden behind a repetitive grind". — [Metacritic user reviews](https://legacy.prod.metacritic.com/game/pc/elite-dangerous/user-reviews); [Steam review](https://steamcommunity.com/id/vexwerewolf/recommended/359320/)
- Bit-tech defended the uncompromising scale as essential to its nature. — [Bit-tech](https://www.bit-tech.net/reviews/gaming/pc/elite-dangerous-review/1/)
- Frontier is still shipping major systemic updates in 2026 (Law & Disorder, new ships), roughly 12 years after launch. — [MMOHuts](https://mmohuts.com/news/elite-dangerous-law-disorder-update-arrives-december-9-with-crime-rework-and-new-copperhead-ship)

### Inferences
- Lessons for a smaller single-player space game with a farming/home base:
  1. **Balance careers by fun-per-hour, not just credits-per-hour.** Elite's interesting sub-modes (core mining, piracy, smuggling) went unused because they paid worse.
  2. **Watch out for multiplicative stacking and gold rushes.** Massacre stacking and LTD hotspots collapsed every other career. Cap them, or rotate demand deliberately (e.g. market saturation that recovers over time).
  3. **Make the economy legible in-game.** Elite's economy and BGS depend on third-party tools. Show supply/demand trends, faction states and cause and effect.
  4. **Keep risk on unbanked value.** Exploration data lost on death, and cargo at risk from pirates, create tension. A home base is the natural "bank" that ties every career back to the farm.
  5. **Leave a legible trace.** First-discovery tags show how cheaply permanence can motivate players.
  6. **Crime needs a way out.** Temporary heat, escape windows and laundering services make outlaw play viable (the 2026 lesson). Persistent, global punishment makes it a trap.
  7. **Give direction.** A "galaxy with no goals" sandbox works for self-motivated players but loses others. A small game should layer goals (ship/base upgrades, faction arcs) over the sandbox.
  8. **Interconnect economies.** Refinery-to-High-Tech style chains, with the player's farm as a producer node, make trading meaningful and tie the farming loop to space.

### Gaps
- No high-quality 2024-2026 critical retrospective (e.g. a video essay) was read. Most critic quotes are from 2014-2015 launch reviews.
- No player-count or retention data was gathered.
