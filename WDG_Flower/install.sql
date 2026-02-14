-- เพิ่ม Item ดอกไม้ใน VORP Inventory
-- รัน SQL นี้ใน database ของคุณ

INSERT INTO `items` (`item`, `label`, `limit`, `can_remove`, `type`, `usable`, `desc`) 
VALUES ('wdg_flower', 'Flower Arrangement', 1, 1, 'item_standard', 1, 'A beautiful flower arrangement');
