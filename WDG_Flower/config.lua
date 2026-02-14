Config = {}
Config.ScriptName = "WDG_Flower"
Config.debug = false

-- ใช้คำสั่ง /flower สำหรับทดสอบ (true = เปิด, false = ปิด)
Config.UseTestCommand = true

-- ตั้งค่า Item ที่ลงทะเบียนกับ VORP Inventory
Config.ItemName = "wdg_flower"

-- รายการ Prop ที่จะติดบนตัวละคร
Config.PropList = {
    ["wdg_flower"] = {
        ObjectCode = "nbx_flowerarng1x",   -- prop ดอกไม้ที่มีในเกม
        Attachment = "SKEL_L_Hand",          -- ติดที่มือซ้าย
        x = 0.0,
        y = 0.0,
        z = 0.0,
        xRot = 0.0,
        yRot = 0.0,
        zRot = 0.0
    },
}
