local hudActive = false
local closeId = 0
local lastGunTime = 0
local COOLDOWN = 5000
local HUD_KEY = 20

local function isWeaponBlocked(weaponHash)
    if weaponHash == GetHashKey("WEAPON_UNARMED") then
        return false
    end

    local damageType = GetWeaponDamageType(weaponHash)
    return damageType == 1 or damageType == 2 or damageType == 3
end

local function isInGunfight()
    local ped = PlayerPedId()
    local weaponHash = GetSelectedPedWeapon(ped)

    if isWeaponBlocked(weaponHash) then
        lastGunTime = GetGameTimer()
        return true
    end

    if (GetGameTimer() - lastGunTime) < COOLDOWN then
        return true
    end

    return false
end

local function toggleHud()
    ExecuteCommand("§hud")
end

CreateThread(function()
    while true do
        Wait(0)

        if IsControlJustPressed(0, HUD_KEY) then
            if hudActive then
                -- Allow manual close: cancel the pending auto-close and close HUD
                closeId = closeId + 1
                toggleHud()
                hudActive = false
            elseif isInGunfight() then
                BeginTextCommandThefeedPost("STRING")
                AddTextComponentSubstringPlayerName("You cannot open the HUD right now.")
                EndTextCommandThefeedPostTicker(false, true)
            else
                hudActive = true
                toggleHud()

                local myId = closeId
                CreateThread(function()
                    Wait(5000)
                    if myId == closeId then
                        toggleHud()
                        hudActive = false
                    end
                end)
            end
        end
    end
end)