# BuffCount

A Titan Panel plugin for **World of Warcraft: Forever** (interface `16001`). It shows how many of the usual buffs from other players you have, for example `Buffs: 5/9`, and lists all your buffs when you hover over it.

## Features

- The panel shows `have/total`. It's green when every tracked buff is up and red when none are.
- Hovering lists each tracked buff with the time left (yellow under 5 minutes) or **missing**. All your other buffs are listed below with their times.
- Left-clicking prints the missing buffs to chat.
- Right-clicking opens a menu with a submenu per group (Priest, Mage & Druid; Paladin blessings; Auras; Shaman totems; Party buffs), where you tick which buffs count. It also has a reset to class defaults.
- Single and group versions count as the same buff. Fortitude and Prayer of Fortitude are one buff, and a Blessing and its Greater Blessing are one.

## Tracked buffs

Which buffs count depends on your class. You can change it per character from the right-click menu or with `/buffcount`.

| Key | Buff | Counted by default for |
|---|---|---|
| `fort` | Power Word / Prayer of Fortitude | everyone |
| `wild` | Mark / Gift of the Wild | everyone |
| `int` | Arcane Intellect / Brilliance | mana users |
| `spirit` | Divine Spirit / Prayer of Spirit | mana users |
| `shadow` | Shadow Protection | off |
| `kings` | Blessing of Kings | everyone |
| `might` | Blessing of Might | Warrior, Rogue, Hunter, Paladin, Druid, Shaman |
| `wisdom` | Blessing of Wisdom | mana users |
| `salv` | Blessing of Salvation | everyone except Warriors |
| `light` | Blessing of Light | off |
| `sanctuary` | Blessing of Sanctuary | off |
| `thorns` | Thorns | Warrior, Druid, Paladin (classes that can tank) |
| `battleshout` | Battle Shout | off |
| `bloodpact` | Blood Pact | off |
| `amplify` | Amplify / Dampen Magic | off |
| `lotp` | Leader of the Pack | off |
| `moonkin` | Moonkin Aura | off |
| `trueshot` | Trueshot Aura | off |
| `palaaura` | Any Paladin aura (Devotion, Retribution, Concentration, Sanctity, resistance auras) | off |
| `soe` | Strength of Earth Totem | off |
| `goa` | Grace of Air Totem | off |
| `stoneskin` | Stoneskin Totem | off |
| `manaspring` | Mana Spring Totem | off |
| `healstream` | Healing Stream Totem | off |
| `tranquil` | Tranquil Air Totem | off |
| `windwall` | Windwall Totem | off |
| `resist` | Fire / Frost / Nature Resistance Totem | off |

Buffs that aren't counted still appear under "Other buffs" when you hover. Windfury Totem can't be tracked because it's a weapon enchant, not a buff.

## Camping buffs

The buff you get from a campfire, **Camp Benefits**, counts too. BuffCount reads which camp objects are in it and counts each as the class buff it stands in for, shown as `Blessing of Kings (Fish Bowl)`:

| Camp object | Counts as |
|---|---|
| Fish Bowl | Blessing of Kings |
| First Aid Kit | Fortitude |
| Enchanted Lute | Mark of the Wild |
| Incense Candle | Arcane Intellect |
| Faction Banner | Divine Spirit |
| Mana Well | Blessing of Wisdom |
| Lodestone | Blessing of Might |
| Sharpening Wheel | Strength of Earth |
| Camp Chair | Moonkin Aura |

Upgraded objects count the same. Turn it off with **Count camping buffs** in the right-click menu. `/buffcount camp` prints what the game says about your camp buff and what it was counted as.

## Consumables button

BuffCount also adds a second Titan plugin, **BuffCount Consumables**, shown as `Consumes: 2/4`. It works the same way: hover for the list with timers, left-click to print what's missing, right-click to choose what counts. Consumables are matched by their English buff name.

Each consumable is its own entry. Several don't stack with each other (Mongoose and Greater Agility, for example), so only tick the ones you use.

| Submenu | Consumables (key) | On by default for |
|---|---|---|
| Flasks | Titans (`titans`), Distilled Wisdom (`distilled`), Supreme Power (`supreme`), Chromatic Resistance (`chromatic`), Petrification (`petrify`) | off |
| Physical elixirs | Mongoose (`mongoose`) | Warrior, Rogue, Hunter |
| | Giants (`giants`) | Warrior, Rogue |
| | Juju Might (`jujumight`) | Warrior, Rogue, Hunter |
| | Greater Agility (`greateragi`), Agility (`agielixir`), Juju Power (`jujupower`), Winterfall Firewater (`firewater`) | off |
| Caster elixirs | Greater Arcane Elixir (`greaterarcane`) | Mage, Warlock |
| | Shadow Power (`shadowpower`) | Warlock |
| | Mageblood Potion or Greater Mageblood Elixir (`mageblood`) | Priest, Druid, Paladin, Shaman, Hunter |
| | Arcane Elixir (`arcaneelixir`), Greater Firepower (`firepower`), Frost Power (`frostpower`) | off |
| Tank elixirs | Fortitude (`fortitude`), Superior Defense (`superiordef`) | Warrior |
| | Major Troll's Blood (`trollsblood`) | off |
| Food & drink | Food buff, Well Fed etc. (`food`) | everyone |
| | Kreeg's Stout Beatdown (`kreegs`), Gordok Green Grog (`grog`), Rumsey Rum (`rumsey`) | off |
| Zanza | Spirit (`zanzaspirit`), Swiftness (`zanzaswift`), Sheen (`zanzasheen`) | off |
| Blasted Lands | R.O.I.D.S. (`roids`), Scorpok (`scorpok`), Lung Juice (`lungjuice`), Cerebral Cortex (`cortex`), Gizzard Gum (`gizzard`) | off |
| Weapon | Main-hand enchant: stone, oil, poison, imbue (`mhenchant`) | everyone |
| | Off-hand enchant (`ohenchant`) | Rogue |

## Dungeons and raids

Inside dungeons and raids the WoW Forever client hides some buffs from addons. BuffCount reads each buff separately and skips the hidden ones, so everything else keeps updating. If a tracked buff isn't among the readable ones, BuffCount asks the game for it by spell ID, using the IDs it saw on you out in the world. When the game still won't say, the buff shows as **hidden** instead of missing, and the panel shows something like `7/8 (1?)`.

## Commands

| Command | Effect |
|---|---|
| `/buffcount` | Show which buffs and consumables are counted |
| `/buffcount <key>` | Turn a buff on or off, e.g. `/buffcount thorns` |
| `/buffcount reset` | Put both buttons back to the class defaults |

## Installation

- **With [WowUp](https://wowup.io):** choose **Get Addons**, then **Install from URL**, and paste `https://github.com/tigertom00/BuffCount`. WowUp then keeps it up to date.
- **By hand:** download the zip of the [latest release](https://github.com/tigertom00/BuffCount/releases/latest) and unpack it in `World of Warcraft/_forever_/Interface/AddOns/`.

Restart the game if it's running, as it only finds new addons when it starts. Then add it in Titan: right-click the bar → **Plugins** → **BuffCount**.

## License

MIT — see [LICENSE](LICENSE).
