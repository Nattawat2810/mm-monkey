# MM The Monkey - Synced Prop for VORP

## คุณสมบัติ
- ✅ ใช้เป็น Item ผ่าน VORP Inventory
- ✅ กดใช้ครั้งแรก = ติด prop ลิงที่มือ
- ✅ กดใช้อีกครั้ง = ถอด prop ออก
- ✅ Sync กับผู้เล่นคนอื่นในเซิร์ฟเวอร์ (คนอื่นเห็น prop ของเรา)
- ✅ ลิงหายเมื่อออกเกม

## การติดตั้ง

### 1. เพิ่ม Item ใน Database
```sql
INSERT INTO `items` (`item`, `label`, `limit`, `can_remove`, `type`, `usable`, `desc`) 
VALUES ('toy_monkey', 'Toy Monkey', 1, 1, 'item_standard', 1, 'A cute toy monkey');
```

### 2. โครงสร้างโฟลเดอร์
```
mm_themonkey/
├── client/
│   └── client.lua
├── server/
│   └── server.lua
├── stream/
│   ├── p_pmonkey01.ydr
│   ├── p_pmonkey01.ytd
│   └── p_pmonkey01.ytyp
├── config.lua
└── fxmanifest.lua
```

### 3. วางไฟล์ Stream
ย้ายไฟล์ prop เข้าโฟลเดอร์ `stream/`:
- `p_pmonkey01.ydr`
- `p_pmonkey01.ytd`
- `p_pmonkey01.ytyp`

### 4. เพิ่มใน server.cfg
```
ensure vorp_core
ensure vorp_inventory
ensure mm_themonkey
```

## คำสั่งทดสอบ (ถ้าเปิดใน Config)
- `/themonkey` - ติด/ถอด prop
- `/Dthemonkey` - ถอด prop

## การตั้งค่า (config.lua)
```lua
Config.UseTestCommand = true  -- เปิด/ปิดคำสั่งทดสอบ
Config.ItemName = "toy_monkey"  -- ชื่อ item ใน database
Config.debug = false  -- เปิด/ปิด debug log
```

## การปรับตำแหน่ง Prop
แก้ไขใน `config.lua`:
```lua
Config.PropList = {
    ["toy_monkey"] = {
        ObjectCode = "p_pmonkey01",
        Attachment = "SKEL_R_Finger12",  -- กระดูกที่ติด
        x = 0.13,   -- ตำแหน่ง X
        y = 0.14,   -- ตำแหน่ง Y
        z = 0.05,   -- ตำแหน่ง Z
        xRot = 128.0,  -- มุม X
        yRot = 43.0,   -- มุม Y
        zRot = -6.0    -- มุม Z
    },
}
```

## Dependencies
- vorp_core
- vorp_inventory
