local VORPcore = exports.vorp_core:GetCore()

-- เก็บข้อมูลผู้เล่นที่ติด prop อยู่
local PlayersWithProp = {}

---------------------------------------------------------------------------
-- ลงทะเบียน Item กับ VORP Inventory
---------------------------------------------------------------------------
exports.vorp_inventory:registerUsableItem(Config.ItemName, function(data)
    local source = data.source

    -- ส่ง event ไปให้ client toggle prop
    TriggerClientEvent('WDG_Flower:ToggleProp', source, Config.ItemName)
end)

---------------------------------------------------------------------------
-- รับ event เมื่อผู้เล่นติด prop (sync ไปหาทุกคน)
---------------------------------------------------------------------------
RegisterNetEvent('WDG_Flower:Server:AttachProp')
AddEventHandler('WDG_Flower:Server:AttachProp', function(propType)
    local source = source

    -- บันทึกว่าผู้เล่นคนนี้ติด prop
    PlayersWithProp[source] = propType

    -- ส่งไปให้ผู้เล่นคนอื่นทุกคนสร้าง prop บน ped นี้
    TriggerClientEvent('WDG_Flower:Client:SyncAttachProp', -1, source, propType)

    if Config.debug then
        print("[" .. Config.ScriptName .. "] Player " .. source .. " attached prop: " .. propType)
    end
end)

---------------------------------------------------------------------------
-- รับ event เมื่อผู้เล่นถอด prop (sync ไปหาทุกคน)
---------------------------------------------------------------------------
RegisterNetEvent('WDG_Flower:Server:DetachProp')
AddEventHandler('WDG_Flower:Server:DetachProp', function()
    local source = source

    -- ลบข้อมูลผู้เล่นคนนี้
    PlayersWithProp[source] = nil

    -- ส่งไปให้ผู้เล่นคนอื่นทุกคนลบ prop
    TriggerClientEvent('WDG_Flower:Client:SyncDetachProp', -1, source)

    if Config.debug then
        print("[" .. Config.ScriptName .. "] Player " .. source .. " detached prop")
    end
end)

---------------------------------------------------------------------------
-- เมื่อผู้เล่นใหม่เข้ามา ส่งข้อมูล prop ทั้งหมดที่มีอยู่ให้
---------------------------------------------------------------------------
RegisterNetEvent('WDG_Flower:Server:RequestSync')
AddEventHandler('WDG_Flower:Server:RequestSync', function()
    local source = source

    -- ส่งข้อมูลผู้เล่นทุกคนที่ติด prop อยู่
    for playerId, propType in pairs(PlayersWithProp) do
        if playerId ~= source then
            TriggerClientEvent('WDG_Flower:Client:SyncAttachProp', source, playerId, propType)
        end
    end
end)

---------------------------------------------------------------------------
-- เมื่อผู้เล่นออกจากเกม ลบ prop และแจ้งทุกคน
---------------------------------------------------------------------------
AddEventHandler('playerDropped', function(reason)
    local source = source

    if PlayersWithProp[source] then
        PlayersWithProp[source] = nil
        TriggerClientEvent('WDG_Flower:Client:SyncDetachProp', -1, source)

        if Config.debug then
            print("[" .. Config.ScriptName .. "] Player " .. source .. " dropped, removing prop")
        end
    end
end)
