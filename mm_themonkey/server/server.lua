local VORPcore = exports.vorp_core:GetCore()

-- เก็บข้อมูลผู้เล่นที่ติด prop อยู่
local PlayersWithProp = {}

-- ลงทะเบียน Item กับ VORP Inventory
exports.vorp_inventory:registerUsableItem(Config.ItemName, function(data)
    local source = data.source
    local serverId = source

    -- ส่ง event ไปให้ client toggle prop
    TriggerClientEvent('mm_themonkey:ToggleProp', source, Config.ItemName)
end)

-- รับ event เมื่อผู้เล่นติด prop (sync ไปหาทุกคน)
RegisterNetEvent('mm_themonkey:Server:AttachProp')
AddEventHandler('mm_themonkey:Server:AttachProp', function(propType)
    local source = source
    
    -- บันทึกว่าผู้เล่นคนนี้ติด prop
    PlayersWithProp[source] = propType
    
    -- ส่งไปให้ผู้เล่นคนอื่นทุกคนสร้าง prop บน ped นี้
    TriggerClientEvent('mm_themonkey:Client:SyncAttachProp', -1, source, propType)
    
    if Config.debug then
        print("[mm_themonkey] Player " .. source .. " attached prop: " .. propType)
    end
end)

-- รับ event เมื่อผู้เล่นถอด prop (sync ไปหาทุกคน)
RegisterNetEvent('mm_themonkey:Server:DetachProp')
AddEventHandler('mm_themonkey:Server:DetachProp', function()
    local source = source
    
    -- ลบข้อมูลผู้เล่นคนนี้
    PlayersWithProp[source] = nil
    
    -- ส่งไปให้ผู้เล่นคนอื่นทุกคนลบ prop
    TriggerClientEvent('mm_themonkey:Client:SyncDetachProp', -1, source)
    
    if Config.debug then
        print("[mm_themonkey] Player " .. source .. " detached prop")
    end
end)

-- เมื่อผู้เล่นใหม่เข้ามา ส่งข้อมูล prop ทั้งหมดที่มีอยู่ให้
RegisterNetEvent('mm_themonkey:Server:RequestSync')
AddEventHandler('mm_themonkey:Server:RequestSync', function()
    local source = source
    
    -- ส่งข้อมูลผู้เล่นทุกคนที่ติด prop อยู่
    for playerId, propType in pairs(PlayersWithProp) do
        if playerId ~= source then
            TriggerClientEvent('mm_themonkey:Client:SyncAttachProp', source, playerId, propType)
        end
    end
end)

-- เมื่อผู้เล่นออกจากเกม ลบ prop และแจ้งทุกคน
AddEventHandler('playerDropped', function(reason)
    local source = source
    
    if PlayersWithProp[source] then
        PlayersWithProp[source] = nil
        TriggerClientEvent('mm_themonkey:Client:SyncDetachProp', -1, source)
        
        if Config.debug then
            print("[mm_themonkey] Player " .. source .. " dropped, removing prop")
        end
    end
end)
