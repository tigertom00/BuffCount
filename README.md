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

## Consumables button

BuffCount also adds a second Titan plugin, **BuffCount Consumables**, shown as `Consumes: 2/4`. It works the same way: hover for the list with timers, left-click to print what's missing, right-click to choose what counts. Consumables are matched by their English buff name.

| Key | Consumable | Counted by default for |
|---|---|---|
| `flask` | Flask (Titans, Distilled Wisdom, Supreme Power, Chromatic Resistance, Petrification) | off |
| `agility` | Agility elixir (Mongoose, Greater Agility, …) | Warrior, Rogue, Hunter |
| `strength` | Strength elixir (Giants, Juju Power) | Warrior, Rogue |
| `ap` | Attack power (Juju Might, Winterfall Firewater) | Warrior, Rogue, Hunter |
| `spell` | Spell power elixir (Greater Arcane, Shadow Power, Firepower, Frost Power) | Mage, Warlock |
| `manaregen` | Mana regen (Mageblood) | Priest, Druid, Paladin, Shaman, Hunter |
| `tankelix` | Health / armor (Fortitude, Superior Defense, Troll's Blood) | Warrior |
| `food` | Food buff (Well Fed etc.) | everyone |
| `alcohol` | Alcohol (Kreeg's Stout Beatdown, Gordok Green Grog, Rumsey Rum) | off |
| `zanza` | Zanza potion | off |
| `blasted` | Blasted Lands buff (R.O.I.D.S., Scorpok, …) | off |
| `mhenchant` | Main-hand weapon enchant (stone, oil, poison, imbue) | everyone |
| `ohenchant` | Off-hand weapon enchant | Rogue |

## Commands

| Command | Effect |
|---|---|
| `/buffcount` | Show which buffs and consumables are counted |
| `/buffcount <key>` | Turn a buff on or off, e.g. `/buffcount thorns` |
| `/buffcount reset` | Put both buttons back to the class defaults |

## Installation

Drop the `BuffCount` folder into `World of Warcraft/_forever_/Interface/AddOns/`, `/reload`, then add it in Titan: right-click the bar → **Plugins** → **BuffCount**.

## License

MIT — see [LICENSE](LICENSE).
