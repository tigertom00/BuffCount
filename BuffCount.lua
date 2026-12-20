local ADDON = ...

local _, CLASS = UnitClass("player")

local MANA = CLASS ~= "WARRIOR" and CLASS ~= "ROGUE"
local TANK = CLASS == "WARRIOR" or CLASS == "DRUID" or CLASS == "PALADIN"
local PHYSICAL = CLASS == "WARRIOR" or CLASS == "ROGUE" or CLASS == "HUNTER"
    or CLASS == "PALADIN" or CLASS == "DRUID" or CLASS == "SHAMAN"

-- Buff categories counted on the panel. Each lists the rank-1 spell IDs of
-- the single and group versions (names are read from the client so they
-- match every rank and locale) plus English fallbacks.
local CATEGORIES = {
    { key = "fort",      label = "Fortitude",          default = true,
      ids = { 1243, 21562 },  names = { "Power Word: Fortitude", "Prayer of Fortitude" } },
    { key = "wild",      label = "Mark of the Wild",   default = true,
      ids = { 1126, 21849 },  names = { "Mark of the Wild", "Gift of the Wild" } },
    { key = "int",       label = "Arcane Intellect",   default = MANA,
      ids = { 1459, 23028 },  names = { "Arcane Intellect", "Arcane Brilliance" } },
    { key = "spirit",    label = "Divine Spirit",      default = MANA,
      ids = { 14752, 27681 }, names = { "Divine Spirit", "Prayer of Spirit" } },
    { key = "shadow",    label = "Shadow Protection",  default = false,
      ids = { 976, 27683 },   names = { "Shadow Protection", "Prayer of Shadow Protection" } },
    { key = "kings",     label = "Blessing of Kings",  default = true,
      ids = { 20217, 25898 }, names = { "Blessing of Kings", "Greater Blessing of Kings" } },
    { key = "might",     label = "Blessing of Might",  default = PHYSICAL,
      ids = { 19740, 25782 }, names = { "Blessing of Might", "Greater Blessing of Might" } },
    { key = "wisdom",    label = "Blessing of Wisdom", default = MANA,
      ids = { 19742, 25894 }, names = { "Blessing of Wisdom", "Greater Blessing of Wisdom" } },
    { key = "salv",      label = "Blessing of Salvation", default = CLASS ~= "WARRIOR",
      ids = { 1038, 25895 },  names = { "Blessing of Salvation", "Greater Blessing of Salvation" } },
    { key = "light",     label = "Blessing of Light",  default = false,
      ids = { 19977, 25890 }, names = { "Blessing of Light", "Greater Blessing of Light" } },
    { key = "sanctuary", label = "Blessing of Sanctuary", default = false,
      ids = { 20911, 25899 }, names = { "Blessing of Sanctuary", "Greater Blessing of Sanctuary" } },
    { key = "thorns",    label = "Thorns",             default = TANK,
      ids = { 467 },          names = { "Thorns" } },

    -- Everything below is off by default; turn on with /buffcount <key>
    { key = "battleshout", label = "Battle Shout",     default = false,
      ids = { 6673 },         names = { "Battle Shout" } },
    { key = "bloodpact", label = "Blood Pact",         default = false,
      ids = { 6307 },         names = { "Blood Pact" } },
    { key = "amplify",   label = "Amplify/Dampen Magic", default = false,
      ids = { 1008, 604 },    names = { "Amplify Magic", "Dampen Magic" } },
    -- Auras (named only: some aura buffs use a different spell ID than the ability)
    { key = "lotp",      label = "Leader of the Pack", default = false,
      ids = {},               names = { "Leader of the Pack" } },
    { key = "moonkin",   label = "Moonkin Aura",       default = false,
      ids = {},               names = { "Moonkin Aura" } },
    { key = "trueshot",  label = "Trueshot Aura",      default = false,
      ids = {},               names = { "Trueshot Aura" } },
    { key = "palaaura",  label = "Paladin aura",       default = false,
      ids = {},               names = { "Devotion Aura", "Retribution Aura", "Concentration Aura",
                                        "Sanctity Aura", "Shadow Resistance Aura",
                                        "Frost Resistance Aura", "Fire Resistance Aura" } },
    -- Shaman totems (buff names, with the totem names as well just in case)
    { key = "soe",       label = "Strength of Earth",  default = false,
      ids = {},               names = { "Strength of Earth", "Strength of Earth Totem" } },
    { key = "goa",       label = "Grace of Air",       default = false,
      ids = {},               names = { "Grace of Air", "Grace of Air Totem" } },
    { key = "stoneskin", label = "Stoneskin",          default = false,
      ids = {},               names = { "Stoneskin", "Stoneskin Totem" } },
    { key = "manaspring", label = "Mana Spring",       default = false,
      ids = {},               names = { "Mana Spring", "Mana Spring Totem" } },
    { key = "healstream", label = "Healing Stream",    default = false,
      ids = {},               names = { "Healing Stream", "Healing Stream Totem" } },
    { key = "tranquil",  label = "Tranquil Air",       default = false,
      ids = {},               names = { "Tranquil Air", "Tranquil Air Totem" } },
    { key = "windwall",  label = "Windwall",           default = false,
      ids = {},               names = { "Windwall", "Windwall Totem" } },
    { key = "resist",    label = "Resistance totem",   default = false,
      ids = {},               names = { "Fire Resistance", "Fire Resistance Totem",
                                        "Frost Resistance", "Frost Resistance Totem",
                                        "Nature Resistance", "Nature Resistance Totem" } },
}
local BY_KEY = {}
for _, c in ipairs(CATEGORIES) do BY_KEY[c.key] = c end

-- Submenus of the right-click menu
local GROUPS = {
    { label = "Priest, Mage & Druid", keys = { "fort", "wild", "int", "spirit", "shadow", "thorns", "amplify" } },
    { label = "Paladin blessings",    keys = { "kings", "might", "wisdom", "salv", "light", "sanctuary" } },
    { label = "Auras",                keys = { "palaaura", "lotp", "moonkin" } },
    { label = "Shaman totems",        keys = { "soe", "goa", "stoneskin", "manaspring", "healstream", "tranquil", "windwall", "resist" } },
    { label = "Party buffs",          keys = { "battleshout", "bloodpact", "trueshot" } },
}

---------------------------------------------------------------------------
-- Consumables (second Titan button). Matched by buff name only.
---------------------------------------------------------------------------
local MELEE = CLASS == "WARRIOR" or CLASS == "ROGUE"
local PHYS_DPS = MELEE or CLASS == "HUNTER"
local CASTER = CLASS == "MAGE" or CLASS == "WARLOCK"
local HEALER = CLASS == "PRIEST" or CLASS == "DRUID" or CLASS == "PALADIN" or CLASS == "SHAMAN"

local function WeaponCheck(offhand)
    return function()
        if not GetWeaponEnchantInfo then return nil end
        local hasMH, mhMs, _, _, hasOH, ohMs = GetWeaponEnchantInfo()
        local has, ms, slot = hasMH, mhMs, 16
        if offhand then has, ms, slot = hasOH, ohMs, 17 end
        if not has then return nil end
        return {
            name = offhand and "Off-hand enchant" or "Main-hand enchant",
            icon = GetInventoryItemTexture("player", slot),
            expires = ms and (GetTime() + ms / 1000) or 0,
        }
    end
end

-- One entry per consumable. Several of these don't stack with each other
-- (e.g. Mongoose and Greater Agility), so only tick the ones you use.
local CONSUMES = {
    -- Flasks
    { key = "titans",    label = "Flask of the Titans",        default = false, names = { "Flask of the Titans" } },
    { key = "distilled", label = "Flask of Distilled Wisdom",  default = false, names = { "Distilled Wisdom" } },
    { key = "supreme",   label = "Flask of Supreme Power",     default = false, names = { "Supreme Power" } },
    { key = "chromatic", label = "Flask of Chromatic Resistance", default = false, names = { "Chromatic Resistance" } },
    { key = "petrify",   label = "Flask of Petrification",     default = false, names = { "Petrification" } },
    -- Physical elixirs
    { key = "mongoose",  label = "Elixir of the Mongoose",     default = PHYS_DPS, names = { "Elixir of the Mongoose" } },
    { key = "greateragi", label = "Elixir of Greater Agility", default = false, names = { "Greater Agility" } },
    { key = "agielixir", label = "Elixir of Agility",          default = false, names = { "Agility", "Lesser Agility" } },
    { key = "giants",    label = "Elixir of Giants",           default = MELEE, names = { "Elixir of the Giants", "Elixir of Giants" } },
    { key = "jujupower", label = "Juju Power",                 default = false, names = { "Juju Power" } },
    { key = "jujumight", label = "Juju Might",                 default = PHYS_DPS, names = { "Juju Might" } },
    { key = "firewater", label = "Winterfall Firewater",       default = false, names = { "Winterfall Firewater" } },
    -- Caster elixirs
    { key = "greaterarcane", label = "Greater Arcane Elixir",  default = CASTER, names = { "Greater Arcane Elixir" } },
    { key = "arcaneelixir",  label = "Arcane Elixir",          default = false, names = { "Arcane Elixir" } },
    { key = "shadowpower",   label = "Elixir of Shadow Power", default = CLASS == "WARLOCK", names = { "Shadow Power" } },
    { key = "firepower",     label = "Elixir of Greater Firepower", default = false, names = { "Greater Firepower", "Fire Power" } },
    { key = "frostpower",    label = "Elixir of Frost Power",  default = false, names = { "Frost Power" } },
    { key = "mageblood",     label = "Mageblood (Potion / Greater Elixir)", default = HEALER or CLASS == "HUNTER",
      ids = { 1250948 }, names = { "Mana Regeneration", "Greater Mageblood Elixir" } },
    -- Tank elixirs
    { key = "fortitude", label = "Elixir of Fortitude",        default = CLASS == "WARRIOR", names = { "Health II" } },
    { key = "superiordef", label = "Elixir of Superior Defense", default = CLASS == "WARRIOR", names = { "Greater Armor" } },
    { key = "trollsblood", label = "Major Troll's Blood Potion", default = false, names = { "Regeneration" } },
    -- Food & drink
    { key = "food",      label = "Food (Well Fed)",            default = true,
      names = { "Well Fed", "Increased Stamina", "Increased Intellect", "Increased Agility", "Increased Spirit" } },
    { key = "kreegs",    label = "Kreeg's Stout Beatdown",     default = false, names = { "Kreeg's Stout Beatdown" } },
    { key = "grog",      label = "Gordok Green Grog",          default = false, names = { "Gordok Green Grog" } },
    { key = "rumsey",    label = "Rumsey Rum Black Label",     default = false,
      names = { "Rumsey Rum Black Label", "Rumsey Rum Dark", "Rumsey Rum Light", "Rumsey Rum" } },
    -- Zanza
    { key = "zanzaspirit", label = "Spirit of Zanza",          default = false, names = { "Spirit of Zanza" } },
    { key = "zanzaswift",  label = "Swiftness of Zanza",       default = false, names = { "Swiftness of Zanza" } },
    { key = "zanzasheen",  label = "Sheen of Zanza",           default = false, names = { "Sheen of Zanza" } },
    -- Blasted Lands
    { key = "roids",     label = "R.O.I.D.S.",                 default = false, names = { "Rage of Ages" } },
    { key = "scorpok",   label = "Ground Scorpok Assay",       default = false, names = { "Strike of the Scorpok" } },
    { key = "lungjuice", label = "Lung Juice Cocktail",        default = false, names = { "Spirit of the Boar" } },
    { key = "cortex",    label = "Cerebral Cortex Compound",   default = false, names = { "Infallible Mind" } },
    { key = "gizzard",   label = "Gizzard Gum",                default = false, names = { "Spiritual Domination" } },
    -- Weapon
    { key = "mhenchant", label = "Main-hand enchant",          default = true, -- hunters use mana oil
      names = {}, check = WeaponCheck(false) },
    { key = "ohenchant", label = "Off-hand enchant",           default = CLASS == "ROGUE",
      names = {}, check = WeaponCheck(true) },
}
for _, c in ipairs(CONSUMES) do BY_KEY[c.key] = c end

local CONSUME_GROUPS = {
    { label = "Flasks",          keys = { "titans", "distilled", "supreme", "chromatic", "petrify" } },
    { label = "Physical elixirs", keys = { "mongoose", "greateragi", "agielixir", "giants", "jujupower", "jujumight", "firewater" } },
    { label = "Caster elixirs",  keys = { "greaterarcane", "arcaneelixir", "shadowpower", "firepower", "frostpower", "mageblood" } },
    { label = "Tank elixirs",    keys = { "fortitude", "superiordef", "trollsblood" } },
    { label = "Food & drink",    keys = { "food", "kreegs", "grog", "rumsey" } },
    { label = "Zanza",           keys = { "zanzaspirit", "zanzaswift", "zanzasheen" } },
    { label = "Blasted Lands",   keys = { "roids", "scorpok", "lungjuice", "cortex", "gizzard" } },
    { label = "Weapon",          keys = { "mhenchant", "ohenchant" } },
}

---------------------------------------------------------------------------
-- Shared helpers
---------------------------------------------------------------------------
local issecret = issecretvalue or function() return false end

local function SpellName(id)
    if C_Spell and C_Spell.GetSpellName then return C_Spell.GetSpellName(id) end
    if GetSpellInfo then return (GetSpellInfo(id)) end
end

-- In dungeons and raids the Forever client hides some auras from addons:
-- reading one of those throws an error. Read each aura on its own so one
-- hidden aura doesn't spoil the rest.
local function Plain(v)
    if issecret(v) then return nil end
    return v
end

local function ReadAura(i)
    if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
        local a = C_UnitAuras.GetAuraDataByIndex("player", i, "HELPFUL")
        if not a then return nil end
        return a.name, a.icon, a.duration, a.expirationTime, a.spellId
    end
    local n, ic, _, _, d, e, _, _, _, id = UnitBuff("player", i)
    return n, ic, d, e, id
end

-- All readable helpful auras: { name, icon, expires, duration, spellId },
-- plus true when some of them were hidden by the game
local function GetBuffs()
    local list, partial = {}, false
    for i = 1, 40 do
        local ok, name, icon, duration, expires, spellId = pcall(ReadAura, i)
        if not ok then
            partial = true -- hidden aura: skip it, keep going
        elseif name == nil then
            break
        elseif issecret(name) then
            partial = true
        else
            list[#list + 1] = { name = name, icon = Plain(icon), duration = Plain(duration),
                                expires = Plain(expires), spellId = Plain(spellId) }
        end
    end
    return list, partial
end

-- Look up one buff by spell ID. Returns readable, buff|nil
local function LookupBuff(id)
    if not (C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID) then return false end
    if C_Secrets and C_Secrets.ShouldSpellAuraBeSecret then
        local ok, secret = pcall(C_Secrets.ShouldSpellAuraBeSecret, id)
        if not ok or issecret(secret) or secret ~= false then return false end
    end
    local ok, a = pcall(C_UnitAuras.GetPlayerAuraBySpellID, id)
    if not ok or issecret(a) then return false end
    if not a then return true, nil end
    local name = Plain(a.name)
    return true, { name = name or SpellName(id) or "?", icon = Plain(a.icon),
                   duration = Plain(a.duration), expires = Plain(a.expirationTime), spellId = id }
end

local function TimeLeft(b)
    if issecret(b.expires) or not b.expires or b.expires == 0 then return "" end
    local s = b.expires - GetTime()
    if s <= 0 then return "" end
    local text
    if s >= 3600 then
        text = ("%dh %02dm"):format(s / 3600, (s % 3600) / 60)
    elseif s >= 600 then
        text = ("%dm"):format(s / 60)
    else
        text = ("%d:%02d"):format(s / 60, s % 60)
    end
    if s < 300 then return "|cffffd100" .. text .. "|r" end -- under 5 min
    return "|cffffffff" .. text .. "|r"
end

local function Icon(tex)
    if not tex then return "" end
    return "|T" .. tex .. ":14:14:0:0:64:64:5:59:5:59|t "
end

local function CountText(have, total, hidden)
    hidden = hidden or 0
    if total > 0 and hidden == total then return "|cff888888hidden|r" end
    if hidden > 0 then
        return "|cffffffff" .. have .. "/" .. total .. "|r |cff888888(" .. hidden .. "?)|r"
    end
    local color = "|cffffffff"
    if total > 0 and have == total then color = "|cff33ff33"
    elseif have == 0 and total > 0 then color = "|cffff3333" end
    return color .. have .. "/" .. total .. "|r"
end

---------------------------------------------------------------------------
-- Camping. Everything a campfire gives is in one buff, Camp Benefits; its
-- tooltip has a line for each camp object. Each of those does the same as a
-- class buff and doesn't stack with it, so it counts as that buff.
-- Category key -> spells named after the objects, the basic one first. An
-- upgraded object gives the same buff.
---------------------------------------------------------------------------
local CAMP_BENEFITS = 1229741
local CAMP_OBJECTS = {
    kings   = { 1229745, 1307245, 1307246, 1307247 },      -- Fish Bowl
    fort    = { 1230117, 1307244, 1307265, 1307396 },      -- First Aid Kit
    wild    = { 1230643, 1307176, 1307223, 1307234 },      -- Enchanted Lute
    int     = { 1229705, 1307248, 1307251 },               -- Incense Candle
    spirit  = { 1229504, 1307239, 1307240, 1307255, 1307393 }, -- Faction Banner
    wisdom  = { 1230564, 1307172, 1307242, 1307259 },      -- Mana Well
    might   = { 1230161, 1307254, 1307264, 1307386 },      -- Lodestone
    soe     = { 1230171, 1307175, 1307261, 1307392 },      -- Sharpening Wheel
    moonkin = { 1229517, 1307229, 1307243, 1307397 },      -- Camp Chair
}
local camp = {} -- what was read last: id, expires, at, icon, effects = { [key] = object name }

-- The name at the start of a line, whatever comes after it
local function StartsWith(line, name)
    if line:sub(1, #name) ~= name then return false end
    return not line:sub(#name + 1, #name + 1):find("[%w\128-\255]")
end

-- The lines of the buff's tooltip, or nil when the game hides them
local function CampLines(id)
    if not (C_TooltipInfo and C_TooltipInfo.GetUnitAuraByAuraInstanceID) then return nil end
    local ok, data = pcall(C_TooltipInfo.GetUnitAuraByAuraInstanceID, "player", id)
    if not ok or issecret(data) or not data or issecret(data.lines) or not data.lines then return nil end
    local out = {}
    for _, line in ipairs(data.lines) do
        local text = not issecret(line) and line.leftText
        if issecret(text) then return nil end
        for part in (text or ""):gmatch("[^\r\n]+") do
            part = part:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|cn[^:]*:", ""):gsub("|r", ""):gsub("|T.-|t", "")
            out[#out + 1] = part:gsub("^[%s%-]+", "")
        end
    end
    return out
end

-- Returns { [category key] = object name }, the buff's icon and when it ends
local function CampEffects()
    if not (C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID) then return end
    local ok, aura = pcall(C_UnitAuras.GetPlayerAuraBySpellID, CAMP_BENEFITS)
    if not ok or issecret(aura) or not aura then return end
    local id, expires = Plain(aura.auraInstanceID), Plain(aura.expirationTime)
    if not id then return end
    local now = GetTime()
    if camp.id ~= id or camp.expires ~= expires or now - camp.at > 10 then
        local lines = CampLines(id)
        if lines then
            local effects = {}
            for key, spells in pairs(CAMP_OBJECTS) do
                for _, spell in ipairs(spells) do
                    local name = SpellName(spell)
                    for _, line in ipairs(name and name ~= "" and lines or {}) do
                        if StartsWith(line, name) then effects[key] = name end
                    end
                end
            end
            camp = { id = id, expires = expires, at = now, icon = Plain(aura.icon), effects = effects }
        elseif camp.id ~= id then
            return -- hidden in here, and not seen before
        end
    end
    return camp.effects, camp.icon, expires
end

local function Enabled(c)
    local v = BuffCountDB and BuffCountDB.enabled[c.key]
    if v == nil then return c.default end
    return v
end

local trackers = {}

local function UpdateAll()
    for _, t in ipairs(trackers) do t:Update() end
end

local function SetEnabled(c, on)
    if on == c.default then
        BuffCountDB.enabled[c.key] = nil -- back to following the class default
    else
        BuffCountDB.enabled[c.key] = on
    end
    UpdateAll()
end

---------------------------------------------------------------------------
-- Tracker: one Titan button counting a list of categories
---------------------------------------------------------------------------
local LDB = LibStub("LibDataBroker-1.1")

local function NewTracker(o)
    -- o: id, label, icon, title, noun, categories, groups, showOthers
    local t = o
    t.nameToCat = {}

    function t:BuildNameMap()
        wipe(self.nameToCat)
        for _, c in ipairs(self.categories) do
            for _, n in ipairs(c.names) do self.nameToCat[n] = c end
            for _, id in ipairs(c.ids or {}) do
                local n = SpellName(id)
                if n then self.nameToCat[n] = c end
            end
        end
    end

    -- tracked { cat, buff|nil, hidden }, the other buffs (nil when restricted),
    -- have, total, hidden
    function t:Evaluate()
        local buffs, partial = GetBuffs()
        local found, others = {}, {}
        do
            local seen = BuffCountDB and BuffCountDB.seen
            for _, b in ipairs(buffs) do
                local c = self.nameToCat[b.name]
                if c then
                    -- remember the exact spell ID (rank) for lookups in instances
                    if seen and type(b.spellId) == "number" then
                        seen[c.key] = seen[c.key] or {}
                        seen[c.key][b.spellId] = true
                    end
                end
                if c and Enabled(c) then
                    found[c.key] = found[c.key] or b
                else
                    others[#others + 1] = b
                end
            end
        end
        local effects, campIcon, campExpires
        if self.camp and not (BuffCountDB and BuffCountDB.noCamp) then effects, campIcon, campExpires = CampEffects() end
        for _, c in ipairs(effects and self.categories or {}) do
            if effects[c.key] and not found[c.key] then
                found[c.key] = { name = ("%s (%s)"):format(c.label, effects[c.key]), icon = campIcon, expires = campExpires }
            end
        end
        local tracked, have, total, hidden = {}, 0, 0, 0
        for _, c in ipairs(self.categories) do
            if Enabled(c) then
                local isHidden = false
                if c.check then
                    found[c.key] = c.check()
                elseif partial and not found[c.key] then
                    -- some auras were hidden: try the known spell IDs one by one
                    local readable = false
                    local ids = {}
                    for _, id in ipairs(c.ids or {}) do ids[id] = true end
                    local seen = BuffCountDB and BuffCountDB.seen[c.key]
                    if seen then for id in pairs(seen) do ids[id] = true end end
                    for id in pairs(ids) do
                        local ok, b = LookupBuff(id)
                        if ok then readable = true end
                        if b then found[c.key] = b break end
                    end
                    isHidden = not found[c.key] and not readable
                end
                total = total + 1
                if found[c.key] then have = have + 1 end
                if isHidden then hidden = hidden + 1 end
                tracked[#tracked + 1] = { cat = c, buff = found[c.key], hidden = isHidden }
            end
        end
        return tracked, others, have, total, hidden, partial
    end

    function t:ShowMenu(owner)
        if not (MenuUtil and MenuUtil.CreateContextMenu) then
            print("BuffCount: menu not available on this client, use /buffcount <key>")
            return
        end
        local refresh = MenuResponse and MenuResponse.Refresh
        MenuUtil.CreateContextMenu(owner, function(_, root)
            root:CreateTitle(self.title .. ": " .. self.noun .. " to count")
            for _, g in ipairs(self.groups) do
                local on = 0
                for _, key in ipairs(g.keys) do
                    if Enabled(BY_KEY[key]) then on = on + 1 end
                end
                local sub = root:CreateButton(("%s  |cff888888(%d/%d)|r"):format(g.label, on, #g.keys))
                for _, key in ipairs(g.keys) do
                    local c = BY_KEY[key]
                    sub:CreateCheckbox(c.label,
                        function() return Enabled(c) end,
                        function()
                            SetEnabled(c, not Enabled(c))
                            return refresh -- keep the menu open
                        end)
                end
            end
            root:CreateDivider()
            if self.camp then
                root:CreateCheckbox("Count camping buffs", function() return not BuffCountDB.noCamp end, function()
                    BuffCountDB.noCamp = not BuffCountDB.noCamp or nil
                    UpdateAll()
                    return refresh
                end)
            end
            root:CreateButton("Reset to class defaults", function()
                for _, c in ipairs(self.categories) do BuffCountDB.enabled[c.key] = nil end
                UpdateAll()
                print("BuffCount: " .. self.noun .. " reset to class defaults")
            end)
        end)
    end

    t.broker = LDB:NewDataObject(t.id, {
        type = "data source",
        label = t.label,
        text = "",
        icon = t.icon,
        OnTooltipShow = function(tt)
            local tracked, others, have, total, hidden, partial = t:Evaluate()
            tt:AddDoubleLine(t.title, CountText(have, total, hidden))
            tt:AddLine(" ")
            if total == 0 then
                tt:AddLine("Nothing selected", 0.6, 0.6, 0.6)
            end
            for _, e in ipairs(tracked) do
                if e.buff then
                    tt:AddDoubleLine(Icon(e.buff.icon) .. e.buff.name, TimeLeft(e.buff), 0.2, 1, 0.2)
                elseif e.hidden then
                    tt:AddDoubleLine(e.cat.label, "hidden", 0.6, 0.6, 0.6, 0.5, 0.5, 0.5)
                else
                    tt:AddDoubleLine(e.cat.label, "missing", 0.6, 0.6, 0.6, 1, 0.2, 0.2)
                end
            end
            if t.showOthers and #others > 0 then
                tt:AddLine(" ")
                tt:AddLine("Other buffs", 1, 0.82, 0)
                for _, b in ipairs(others) do
                    tt:AddDoubleLine(Icon(b.icon) .. b.name, TimeLeft(b), 1, 1, 1)
                end
            end
            if partial then
                tt:AddLine(" ")
                tt:AddLine("Some buffs are hidden from addons here.", 0.6, 0.6, 0.6, true)
            end
            tt:AddLine(" ")
            tt:AddLine("|cffaaaaaaLeft-click: print missing " .. t.noun .. "|r")
            tt:AddLine("|cffaaaaaaRight-click: choose which " .. t.noun .. " count|r")
        end,
        OnClick = function(self, button)
            if button == "RightButton" then
                GameTooltip:Hide()
                t:ShowMenu(self)
                return
            end
            if button ~= "LeftButton" then return end
            local tracked = t:Evaluate()
            local missing = {}
            for _, e in ipairs(tracked) do
                if not e.buff and not e.hidden then missing[#missing + 1] = e.cat.label end
            end
            local hidden = 0
            for _, e in ipairs(tracked) do
                if e.hidden then hidden = hidden + 1 end
            end
            local note = hidden > 0 and (" (" .. hidden .. " hidden by the game here)") or ""
            if #missing == 0 then
                print(t.title .. ": nothing missing" .. note)
            else
                print(t.title .. ": missing " .. table.concat(missing, ", ") .. note)
            end
        end,
    })

    function t:Update()
        local _, _, have, total, hidden = self:Evaluate()
        self.broker.text = CountText(have, total, hidden)
    end

    trackers[#trackers + 1] = t
    return t
end

NewTracker({
    id = "BuffCount", label = "Buffs", title = "BuffCount", noun = "buffs",
    icon = "Interface\\Icons\\Spell_Holy_WordFortitude",
    categories = CATEGORIES, groups = GROUPS, showOthers = true, camp = true,
})

NewTracker({
    id = "BuffCount Consumables", label = "Consumes", title = "Consumables", noun = "consumables",
    icon = "Interface\\Icons\\INV_Potion_61",
    categories = CONSUMES, groups = CONSUME_GROUPS,
})

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
local ev = CreateFrame("Frame")
ev:RegisterEvent("ADDON_LOADED")
ev:RegisterEvent("PLAYER_LOGIN")
ev:RegisterUnitEvent("UNIT_AURA", "player")
ev:RegisterUnitEvent("UNIT_INVENTORY_CHANGED", "player") -- weapon enchants
ev:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 ~= ADDON then return end
        BuffCountDB = BuffCountDB or {}
        BuffCountDB.enabled = BuffCountDB.enabled or {}
        BuffCountDB.seen = BuffCountDB.seen or {}
        return
    end
    if event == "PLAYER_LOGIN" then
        for _, t in ipairs(trackers) do t:BuildNameMap() end
    end
    UpdateAll()
end)

-- Weapon enchants can expire without an event; recheck now and then
C_Timer.NewTicker(10, function()
    if BuffCountDB then UpdateAll() end
end)

---------------------------------------------------------------------------
-- Slash command
---------------------------------------------------------------------------
local function PrintSettings()
    print("BuffCount: /buffcount <key> to toggle, /buffcount reset for class defaults")
    for _, t in ipairs(trackers) do
        print("|cffffd100" .. t.title .. "|r")
        for _, c in ipairs(t.categories) do
            local on = Enabled(c)
            print(("  %s%s|r  %s (%s)"):format(on and "|cff33ff33" or "|cff888888",
                on and "on " or "off", c.label, c.key))
        end
    end
end

SLASH_BUFFCOUNT1 = "/buffcount"
SlashCmdList.BUFFCOUNT = function(msg)
    msg = strlower(strtrim(msg or ""))
    if msg == "camp" then -- what the game says, for when an object isn't recognised
        local effects = CampEffects()
        if not effects then
            print("BuffCount: no Camp Benefits buff, or the game hides it here")
            return
        end
        print("BuffCount: the Camp Benefits tooltip says:")
        for _, line in ipairs(CampLines(camp.id) or {}) do print("   " .. line) end
        for key, name in pairs(effects) do print(("  counts as %s: %s"):format(BY_KEY[key].label, name)) end
        return
    end
    if msg == "reset" then
        wipe(BuffCountDB.enabled)
        print("BuffCount: reset to class defaults")
        UpdateAll()
        return
    end
    local c = BY_KEY[msg]
    if c then
        SetEnabled(c, not Enabled(c))
        print(("BuffCount: %s %s"):format(c.label, Enabled(c) and "|cff33ff33on|r" or "|cff888888off|r"))
        return
    end
    PrintSettings()
end
