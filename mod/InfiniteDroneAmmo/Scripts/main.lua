-- InfiniteDroneAmmo for Quarantine Zone: The Last Check
-- Keeps the magazines of drone weapons 1 and 2 full during drone missions.
-- Weapon 3 (1-round magazine) works normally.
-- Abilities (rockets, air support, etc.) are left alone.
-- Press F6 in game to turn it on or off.

local ENABLED_AT_START = true
local TOGGLE_KEY = Key.F6
local INTERVAL_MS = 100   -- how often magazines are refilled

-- The drone's guns: native base class plus the weapon blueprints.
-- Weapon 1: 200-round magazine. Weapon 2: 14-round magazine.
local WEAPON_CLASSES = {
    "QzDefenseWeapon",
    "BP_Weapon1_New_C",
    "BP_Weapon2_C",
}

-- Guns left to work normally. Weapon 3 has a 1-round magazine and reloads
-- after every shot, so it is left alone.
local SKIP_CLASSES = {
    BP_Weapon3_C = true,
}

local enabled = ENABLED_AT_START
local announced = {}

local function log(msg)
    print("[InfiniteDroneAmmo] " .. msg .. "\n")
end

local function refill(weapon)
    if not weapon or not weapon:IsValid() then return end
    local name = weapon:GetFName():ToString()
    if name:find("^Default__") then return end
    if SKIP_CLASSES[weapon:GetClass():GetFName():ToString()] then return end

    local data = weapon.WeaponData
    if not data or not data:IsValid() then return end

    local capacity = data.MagazineCapacity
    if type(capacity) ~= "number" or capacity <= 0 then return end

    if not announced[name] then
        announced[name] = true
        log(string.format("found %s (magazine %d, current %s)",
            name, capacity, tostring(weapon.CurrentAmmo)))
    end

    if weapon.CurrentAmmo < capacity then
        weapon.CurrentAmmo = capacity
    end
end

local function refillAll()
    for _, className in ipairs(WEAPON_CLASSES) do
        local weapons = FindAllOf(className)
        if weapons then
            for _, weapon in ipairs(weapons) do
                pcall(refill, weapon)
            end
        end
    end
end

LoopAsync(INTERVAL_MS, function()
    if enabled then
        ExecuteInGameThread(function() pcall(refillAll) end)
    end
    return false
end)

RegisterKeyBind(TOGGLE_KEY, function()
    enabled = not enabled
    log(enabled and "ON" or "OFF")
end)

log("loaded, " .. (enabled and "ON" or "OFF") .. " (F6 toggles)")
