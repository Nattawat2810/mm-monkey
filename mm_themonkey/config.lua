Config = {} 
Config.ScriptName = "mm_themonkey"
Config.debug = false

-- ใช้คำสั่ง /themonkey สำหรับทดสอบ (true = เปิด, false = ปิด)
Config.UseTestCommand = true

-- ตั้งค่า Item
Config.ItemName = "monkey_ss7"  -- ชื่อ item ใน database

-- รายการ Prop ที่จะติดบนตัวละคร
Config.PropList = {
    ["monkey_ss7"] = {
        ObjectCode = "p_pmonkey01",
        Attachment = "SKEL_R_Finger12",  -- ติดที่นิ้วมือขวา
        x = 0.13,
        y = 0.14,
        z = 0.05,
        xRot = 128.0,
        yRot = 43.0,
        zRot = -6.0
    },
}
