-- เก็บข้อมูล prop ที่ติดอยู่
local MyAttachedProp = nil           -- prop ของตัวเอง
local OtherPlayerProps = {}          -- prop ของผู้เล่นคนอื่น
local MyLastPed = nil                -- เก็บ ped ล่าสุดเพื่อเช็คการเปลี่ยน ped

-- Cache loaded models เพื่อไม่ต้องโหลดซ้ำ
local LoadedModels = {}

---------------------------------------------------------------------------
-- Helper: โหลด Model พร้อม timeout
---------------------------------------------------------------------------
function LoadModel(modelHash, timeout)
    timeout = timeout or 5000 -- default 5 วินาที

    if LoadedModels[modelHash] then
        return true
    end

    if not IsModelValid(modelHash) then
        print("[mm_themonkey] Invalid model hash: " .. tostring(modelHash))
        return false
    end

    RequestModel(modelHash)

    local startTime = GetGameTimer()
    while not HasModelLoaded(modelHash) do
        if GetGameTimer() - startTime > timeout then
            print("[mm_themonkey] Model load timeout: " .. tostring(modelHash))
            return false
        end
        Wait(50)
    end

    LoadedModels[modelHash] = true
    return true
end

---------------------------------------------------------------------------
-- Helper: ปล่อย Model ที่ไม่ใช้แล้ว
---------------------------------------------------------------------------
function ReleaseModel(modelHash)
    if LoadedModels[modelHash] then
        SetModelAsNoLongerNeeded(modelHash)
        LoadedModels[modelHash] = nil
    end
end

---------------------------------------------------------------------------
-- Helper: สร้างและติด Prop กับ Ped (ใช้ local object)
---------------------------------------------------------------------------
function CreateAndAttachProp(ped, propData)
    if not DoesEntityExist(ped) then
        return nil
    end

    local modelHash = GetHashKey(propData.ObjectCode)

    if not LoadModel(modelHash) then
        return nil
    end

    local coords = GetEntityCoords(ped)

    -- สร้าง prop แบบ local (ไม่ networked) เพื่อลด entity pool usage
    local prop = CreateObject(modelHash, coords.x, coords.y, coords.z, false, false, false, false, false)

    if not prop or prop == 0 then
        print("[mm_themonkey] Failed to create object")
        ReleaseModel(modelHash)
        return nil
    end

    -- หา bone index
    local boneIndex = GetEntityBoneIndexByName(ped, propData.Attachment)

    -- ติด prop กับ ped
    AttachEntityToEntity(
        prop,
        ped,
        boneIndex,
        propData.x, propData.y, propData.z,
        propData.xRot, propData.yRot, propData.zRot,
        true, true, false, true, 1, true
    )

    -- ปล่อย model หลังสร้างเสร็จ
    ReleaseModel(modelHash)

    return prop
end

---------------------------------------------------------------------------
-- Helper: ลบ Prop อย่างปลอดภัย
---------------------------------------------------------------------------
function SafeDeleteProp(prop)
    if prop and DoesEntityExist(prop) then
        DetachEntity(prop, false, false)
        DeleteObject(prop)
    end
end

---------------------------------------------------------------------------
-- VORP Item Toggle Event
---------------------------------------------------------------------------
RegisterNetEvent('mm_themonkey:ToggleProp')
AddEventHandler('mm_themonkey:ToggleProp', function(itemName)
    if MyAttachedProp then
        DetachMyProp()
    else
        AttachMyProp(itemName)
    end
end)

---------------------------------------------------------------------------
-- ติด Prop บนตัวเอง
---------------------------------------------------------------------------
function AttachMyProp(propType)
    local propData = Config.PropList[propType]
    if not propData then
        print("[mm_themonkey] Prop type not found: " .. tostring(propType))
        return
    end

    -- ถ้ามี prop อยู่แล้ว ลบก่อน
    if MyAttachedProp then
        DetachMyProp()
    end

    local playerPed = PlayerPedId()
    local prop = CreateAndAttachProp(playerPed, propData)

    if not prop then
        return
    end

    -- บันทึกข้อมูล
    MyAttachedProp = {
        entity = prop,
        propType = propType,
        ped = playerPed
    }
    MyLastPed = playerPed

    -- แจ้ง server เพื่อ sync
    TriggerServerEvent('mm_themonkey:Server:AttachProp', propType)

    if Config.debug then
        print("[mm_themonkey] Attached prop: " .. propType)
    end
end

---------------------------------------------------------------------------
-- ถอด Prop ของตัวเอง
---------------------------------------------------------------------------
function DetachMyProp()
    if MyAttachedProp then
        SafeDeleteProp(MyAttachedProp.entity)
        MyAttachedProp = nil

        -- แจ้ง server เพื่อ sync
        TriggerServerEvent('mm_themonkey:Server:DetachProp')

        if Config.debug then
            print("[mm_themonkey] Detached my prop")
        end
    end
end

---------------------------------------------------------------------------
-- ติด Prop ใหม่บน Ped ใหม่ (กรณีตายแล้วเกิดใหม่)
---------------------------------------------------------------------------
function ReattachMyProp()
    if not MyAttachedProp then return end

    local propType = MyAttachedProp.propType
    local propData = Config.PropList[propType]
    if not propData then return end

    -- ลบ prop เก่า
    SafeDeleteProp(MyAttachedProp.entity)

    local playerPed = PlayerPedId()
    local prop = CreateAndAttachProp(playerPed, propData)

    if prop then
        MyAttachedProp.entity = prop
        MyAttachedProp.ped = playerPed
        MyLastPed = playerPed

        if Config.debug then
            print("[mm_themonkey] Reattached prop after ped change")
        end
    else
        -- ถ้าสร้างไม่ได้ ให้ถอดออกเลย
        MyAttachedProp = nil
    end
end

---------------------------------------------------------------------------
-- Sync Events - รับจาก Server
---------------------------------------------------------------------------

-- เมื่อผู้เล่นคนอื่นติด prop
RegisterNetEvent('mm_themonkey:Client:SyncAttachProp')
AddEventHandler('mm_themonkey:Client:SyncAttachProp', function(playerId, propType)
    -- ถ้าเป็นตัวเอง ไม่ต้องทำอะไร
    if GetPlayerServerId(PlayerId()) == playerId then
        return
    end

    local propData = Config.PropList[propType]
    if not propData then
        return
    end

    -- เก็บข้อมูลไว้ก่อน (สำหรับ distance check thread จะสร้างให้)
    -- ลบ prop เก่าถ้ามี
    if OtherPlayerProps[playerId] then
        SafeDeleteProp(OtherPlayerProps[playerId].entity)
    end

    OtherPlayerProps[playerId] = {
        entity = nil,
        propType = propType,
        visible = false
    }

    if Config.debug then
        print("[mm_themonkey] Registered synced prop for player: " .. playerId)
    end
end)

-- เมื่อผู้เล่นคนอื่นถอด prop
RegisterNetEvent('mm_themonkey:Client:SyncDetachProp')
AddEventHandler('mm_themonkey:Client:SyncDetachProp', function(playerId)
    if GetPlayerServerId(PlayerId()) == playerId then
        return
    end

    if OtherPlayerProps[playerId] then
        SafeDeleteProp(OtherPlayerProps[playerId].entity)
        OtherPlayerProps[playerId] = nil

        if Config.debug then
            print("[mm_themonkey] Removed synced prop for player: " .. playerId)
        end
    end
end)

---------------------------------------------------------------------------
-- Distance Check Thread - สร้าง/ลบ prop ตามระยะทาง
---------------------------------------------------------------------------
local SYNC_DISTANCE = 50.0  -- ระยะที่จะแสดง prop (เมตร)

CreateThread(function()
    while true do
        Wait(2000) -- เช็คทุก 2 วินาที (ไม่ต้องเช็คบ่อย)

        local myPed = PlayerPedId()
        local myCoords = GetEntityCoords(myPed)

        for playerId, data in pairs(OtherPlayerProps) do
            local targetPlayer = GetPlayerFromServerId(playerId)
            local targetPed = (targetPlayer ~= -1) and GetPlayerPed(targetPlayer) or 0

            if DoesEntityExist(targetPed) then
                local targetCoords = GetEntityCoords(targetPed)
                local dist = #(myCoords - targetCoords)

                if dist <= SYNC_DISTANCE then
                    -- อยู่ใกล้ -> สร้าง prop ถ้ายังไม่มี
                    if not data.visible or not data.entity or not DoesEntityExist(data.entity) then
                        local propData = Config.PropList[data.propType]
                        if propData then
                            local prop = CreateAndAttachProp(targetPed, propData)
                            if prop then
                                data.entity = prop
                                data.visible = true
                            end
                        end
                    end
                else
                    -- อยู่ไกล -> ลบ prop เพื่อประหยัด entity pool
                    if data.visible and data.entity then
                        SafeDeleteProp(data.entity)
                        data.entity = nil
                        data.visible = false
                    end
                end
            else
                -- ped ไม่อยู่ -> ลบ prop ถ้ามี
                if data.visible and data.entity then
                    SafeDeleteProp(data.entity)
                    data.entity = nil
                    data.visible = false
                end
            end
        end

        -- เช็คว่า ped ของตัวเองเปลี่ยนหรือไม่ (ตาย/เกิดใหม่)
        if MyAttachedProp and MyLastPed and MyLastPed ~= myPed then
            ReattachMyProp()
        end
    end
end)

---------------------------------------------------------------------------
-- Request Sync เมื่อเข้าเกม
---------------------------------------------------------------------------
CreateThread(function()
    Wait(5000) -- รอให้โหลดเสร็จ
    TriggerServerEvent('mm_themonkey:Server:RequestSync')
end)

---------------------------------------------------------------------------
-- Cleanup เมื่อ resource หยุด
---------------------------------------------------------------------------
AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        -- ลบ prop ของตัวเอง
        if MyAttachedProp then
            SafeDeleteProp(MyAttachedProp.entity)
            MyAttachedProp = nil
        end

        -- ลบ prop ของคนอื่น
        for _, data in pairs(OtherPlayerProps) do
            SafeDeleteProp(data.entity)
        end
        OtherPlayerProps = {}

        -- ปล่อย model ทั้งหมด
        for hash, _ in pairs(LoadedModels) do
            SetModelAsNoLongerNeeded(hash)
        end
        LoadedModels = {}
    end
end)

---------------------------------------------------------------------------
-- คำสั่งทดสอบ (ถ้าเปิดใน Config)
---------------------------------------------------------------------------
if Config.UseTestCommand then
    RegisterCommand("themonkey", function(source, args)
        if MyAttachedProp then
            DetachMyProp()
        else
            AttachMyProp("toy_monkey")
        end
    end, false)

    RegisterCommand("Dthemonkey", function(source, args)
        DetachMyProp()
    end, false)
end