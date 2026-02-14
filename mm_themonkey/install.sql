-- เพิ่ม Item ลิงใน VORP Inventory
-- รัน SQL นี้ใน database ของคุณ

INSERT INTO `items` (`item`, `label`, `limit`, `can_remove`, `type`, `usable`, `desc`) 
VALUES ('toy_monkey', 'Toy Monkey', 1, 1, 'item_standard', 1, 'A cute toy monkey');
