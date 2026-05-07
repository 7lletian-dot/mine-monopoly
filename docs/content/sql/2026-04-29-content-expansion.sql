USE monopoly;
SET NAMES utf8mb4;

SET @add_role_description_sql = (
  SELECT IF(
    COUNT(*) = 0,
    'ALTER TABLE role ADD COLUMN description text NULL',
    'SELECT 1'
  )
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE()
    AND TABLE_NAME = 'role'
    AND COLUMN_NAME = 'description'
);
PREPARE add_role_description_stmt FROM @add_role_description_sql;
EXECUTE add_role_description_stmt;
DEALLOCATE PREPARE add_role_description_stmt;

SET @add_role_portrait_sql = (
  SELECT IF(
    COUNT(*) = 0,
    'ALTER TABLE role ADD COLUMN portraitUrl varchar(255) NULL',
    'SELECT 1'
  )
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE()
    AND TABLE_NAME = 'role'
    AND COLUMN_NAME = 'portraitUrl'
);
PREPARE add_role_portrait_stmt FROM @add_role_portrait_sql;
EXECUTE add_role_portrait_stmt;
DEALLOCATE PREPARE add_role_portrait_stmt;

DELETE FROM role
WHERE fileName = 'pipi'
  AND baseUrl = '/static/roles/pipi'
  AND roleName <> '皮皮';

UPDATE role
SET baseUrl = '/static/roles/pipi',
    fileName = 'pipi',
    color = '#D64536',
    description = '皮皮带着小旗子冲在前面，负责把气氛变热闹。',
    portraitUrl = '/content/characters/pipi.jpg'
WHERE roleName = '皮皮';

INSERT INTO role (id, roleName, baseUrl, fileName, color, description, portraitUrl)
SELECT UUID(), '皮皮', '/static/roles/pipi', 'pipi', '#D64536', '皮皮带着小旗子冲在前面，负责把气氛变热闹。', '/content/characters/pipi.jpg'
WHERE NOT EXISTS (SELECT 1 FROM role WHERE roleName = '皮皮');

UPDATE role
SET baseUrl = '/static/roles/33',
    fileName = '33',
    color = '#3F7EDB',
    description = '33拿着相机和地图，适合一起慢慢探索甜甜矿镇。',
    portraitUrl = '/content/characters/33.jpg'
WHERE roleName = '33';

INSERT INTO role (id, roleName, baseUrl, fileName, color, description, portraitUrl)
SELECT UUID(), '33', '/static/roles/33', '33', '#3F7EDB', '33拿着相机和地图，适合一起慢慢探索甜甜矿镇。', '/content/characters/33.jpg'
WHERE NOT EXISTS (SELECT 1 FROM role WHERE roleName = '33');

UPDATE role
SET baseUrl = '/static/roles/77',
    fileName = '77',
    color = '#2B2B2B',
    description = '77戴着墨镜拿相机，主打一个潇洒出发。',
    portraitUrl = '/content/characters/77.jpg'
WHERE roleName = '77';

INSERT INTO role (id, roleName, baseUrl, fileName, color, description, portraitUrl)
SELECT UUID(), '77', '/static/roles/77', '77', '#2B2B2B', '77戴着墨镜拿相机，主打一个潇洒出发。', '/content/characters/77.jpg'
WHERE NOT EXISTS (SELECT 1 FROM role WHERE roleName = '77');

INSERT INTO chance_card (id, name, `describe`, icon, color, type, effectCode)
SELECT 'card0001-0000-4000-8000-000000000001', '小狗银行券', '立刻获得2000块钱。', '', 'rgb(238, 190, 70)', 'ToSelf',
'await sourcePlayer.gain(2000);'
WHERE NOT EXISTS (SELECT 1 FROM chance_card WHERE id = 'card0001-0000-4000-8000-000000000001' OR name = '小狗银行券');

INSERT INTO chance_card (id, name, `describe`, icon, color, type, effectCode)
SELECT 'card0002-0000-4000-8000-000000000002', '甜品分享', '指定一名玩家获得1500块钱，自己获得800块钱。', '', 'rgb(247, 148, 164)', 'ToOtherPlayer',
'await target.gain(1500, sourcePlayer);
await sourcePlayer.gain(800, target);'
WHERE NOT EXISTS (SELECT 1 FROM chance_card WHERE id = 'card0002-0000-4000-8000-000000000002' OR name = '甜品分享');

INSERT INTO chance_card (id, name, `describe`, icon, color, type, effectCode)
SELECT 'card0003-0000-4000-8000-000000000003', '暖心红包', '你和目标玩家各获得1200块钱。', '', 'rgb(240, 111, 91)', 'ToOtherPlayer',
'await sourcePlayer.gain(1200, target);
await target.gain(1200, sourcePlayer);'
WHERE NOT EXISTS (SELECT 1 FROM chance_card WHERE id = 'card0003-0000-4000-8000-000000000003' OR name = '暖心红包');

INSERT INTO chance_card (id, name, `describe`, icon, color, type, effectCode)
SELECT 'card0004-0000-4000-8000-000000000004', '奶茶补给', '获得1000乘以当前倍率的块钱。', '', 'rgb(184, 128, 78)', 'ToSelf',
'await sourcePlayer.gain(1000 * gameProcess.currentMultiplier);'
WHERE NOT EXISTS (SELECT 1 FROM chance_card WHERE id = 'card0004-0000-4000-8000-000000000004' OR name = '奶茶补给');

INSERT INTO chance_card (id, name, `describe`, icon, color, type, effectCode)
SELECT 'card0005-0000-4000-8000-000000000005', '散步卡', '向前走3步，并触发落点效果。', '', 'rgb(101, 168, 111)', 'ToSelf',
'await sourcePlayer.walk(3);
await gameProcess.handleArriveEvent(sourcePlayer);'
WHERE NOT EXISTS (SELECT 1 FROM chance_card WHERE id = 'card0005-0000-4000-8000-000000000005' OR name = '散步卡');

INSERT INTO chance_card (id, name, `describe`, icon, color, type, effectCode)
SELECT 'card0006-0000-4000-8000-000000000006', '回头看看', '后退1步，并触发落点效果。', '', 'rgb(101, 139, 203)', 'ToSelf',
'await sourcePlayer.walk(-1);
await gameProcess.handleArriveEvent(sourcePlayer);'
WHERE NOT EXISTS (SELECT 1 FROM chance_card WHERE id = 'card0006-0000-4000-8000-000000000006' OR name = '回头看看');

INSERT INTO chance_card (id, name, `describe`, icon, color, type, effectCode)
SELECT 'card0007-0000-4000-8000-000000000007', '换位卡', '和目标玩家交换位置，并各自触发落点效果。', '', 'rgb(190, 110, 222)', 'ToOtherPlayer',
'const sourcePositionIndex = sourcePlayer.getPositionIndex();
await sourcePlayer.tp(target.getPositionIndex());
await gameProcess.handleArriveEvent(sourcePlayer);
await target.tp(sourcePositionIndex);
await gameProcess.handleArriveEvent(target);'
WHERE NOT EXISTS (SELECT 1 FROM chance_card WHERE id = 'card0007-0000-4000-8000-000000000007' OR name = '换位卡');

INSERT INTO chance_card (id, name, `describe`, icon, color, type, effectCode)
SELECT 'card0008-0000-4000-8000-000000000008', '装修券', '提升目标地皮1级，满级时无法使用。', '', 'rgb(116, 190, 84)', 'ToProperty',
'if (target.getBuildingLevel() >= 2) throw Error("这块地已经满级啦");
target.setBuildingLevel(target.getBuildingLevel() + 1);'
WHERE NOT EXISTS (SELECT 1 FROM chance_card WHERE id = 'card0008-0000-4000-8000-000000000008' OR name = '装修券');

SET @sweet_map_id = '20260429-0000-4000-8000-000000000001';

INSERT INTO map (id, name, background, indexList, inUse, houseModelLv0Id, houseModelLv1Id, houseModelLv2Id)
SELECT @sweet_map_id, '甜甜矿镇', source.background, '', 1, source.houseModelLv0Id, source.houseModelLv1Id, source.houseModelLv2Id
FROM (SELECT background, houseModelLv0Id, houseModelLv1Id, houseModelLv2Id FROM map WHERE name = '小镇富翁' LIMIT 1) source
WHERE NOT EXISTS (SELECT 1 FROM map WHERE name = '甜甜矿镇');

SET @sweet_map_id = COALESCE((SELECT id FROM map WHERE name = '甜甜矿镇' LIMIT 1), @sweet_map_id);

INSERT INTO street (id, name, increase, mapId)
SELECT 'smt00001-0000-4000-8000-000000000001', '早安公园街区', 1, @sweet_map_id
WHERE NOT EXISTS (SELECT 1 FROM street WHERE id = 'smt00001-0000-4000-8000-000000000001');

INSERT INTO street (id, name, increase, mapId)
SELECT 'smt00002-0000-4000-8000-000000000002', '午茶街区', 1, @sweet_map_id
WHERE NOT EXISTS (SELECT 1 FROM street WHERE id = 'smt00002-0000-4000-8000-000000000002');

INSERT INTO street (id, name, increase, mapId)
SELECT 'smt00003-0000-4000-8000-000000000003', '星光街区', 1, @sweet_map_id
WHERE NOT EXISTS (SELECT 1 FROM street WHERE id = 'smt00003-0000-4000-8000-000000000003');

DROP TEMPORARY TABLE IF EXISTS sweet_mine_tiles;
CREATE TEMPORARY TABLE sweet_mine_tiles (
  n int NOT NULL PRIMARY KEY,
  item_id varchar(36) NOT NULL,
  tile_key varchar(255) NOT NULL,
  x int NOT NULL,
  y int NOT NULL,
  rotation int NOT NULL,
  type_id varchar(36) NOT NULL,
  property_id varchar(36) NULL,
  property_name varchar(255) NULL,
  sell_cost int NULL,
  build_cost int NULL,
  cost_lv0 int NULL,
  cost_lv1 int NULL,
  cost_lv2 int NULL,
  street_id varchar(36) NULL,
  event_id varchar(36) NULL
) DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci;

INSERT INTO sweet_mine_tiles (n, item_id, tile_key, x, y, rotation, type_id, property_id, property_name, sell_cost, build_cost, cost_lv0, cost_lv1, cost_lv2, street_id, event_id) VALUES
(0, 'sm000000-0000-4000-8000-000000000000', 'sweet-mine-00', 4, 4, 1, '06325d8e-8bb1-4f41-b24a-61b0f73a1723', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(1, 'sm000001-0000-4000-8000-000000000001', 'sweet-mine-01', 5, 4, 1, '17c59746-eb39-4d41-99af-da55342c5225', 'smp00000-0000-4000-8000-000000000000', '晨光小道', 900, 500, 630, 1130, 2030, 'smt00001-0000-4000-8000-000000000001', NULL),
(2, 'sm000002-0000-4000-8000-000000000002', 'sweet-mine-02', 6, 4, 1, '7ff0f290-ada2-4c45-a174-109daf72fd03', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '05382484-e271-46ed-954a-54823f3f5447'),
(3, 'sm000003-0000-4000-8000-000000000003', 'sweet-mine-03', 7, 4, 1, '51bb9900-bb69-459a-ba1d-526836938edc', 'smp00001-0000-4000-8000-000000000001', '花漾洋房', 1100, 700, 770, 1470, 2570, 'smt00001-0000-4000-8000-000000000001', NULL),
(4, 'sm000004-0000-4000-8000-000000000004', 'sweet-mine-04', 8, 4, 1, '06325d8e-8bb1-4f41-b24a-61b0f73a1723', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(5, 'sm000005-0000-4000-8000-000000000005', 'sweet-mine-05', 9, 4, 1, '17c59746-eb39-4d41-99af-da55342c5225', 'smp00002-0000-4000-8000-000000000002', '青草小巷', 1300, 500, 909, 1409, 2309, 'smt00001-0000-4000-8000-000000000001', NULL),
(6, 'sm000006-0000-4000-8000-000000000006', 'sweet-mine-06', 10, 4, 1, '7ff0f290-ada2-4c45-a174-109daf72fd03', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(7, 'sm000007-0000-4000-8000-000000000007', 'sweet-mine-07', 11, 4, 1, '51bb9900-bb69-459a-ba1d-526836938edc', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '0b3c874a-0090-4bd2-ad78-ff68f05a2621'),
(8, 'sm000008-0000-4000-8000-000000000008', 'sweet-mine-08', 12, 4, 1, '06325d8e-8bb1-4f41-b24a-61b0f73a1723', 'smp00003-0000-4000-8000-000000000003', '奶茶铺旁', 900, 700, 630, 1330, 2430, 'smt00001-0000-4000-8000-000000000001', NULL),
(9, 'sm000009-0000-4000-8000-000000000009', 'sweet-mine-09', 13, 4, 1, '17c59746-eb39-4d41-99af-da55342c5225', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(10, 'sm000010-0000-4000-8000-000000000010', 'sweet-mine-10', 14, 4, 1, '7ff0f290-ada2-4c45-a174-109daf72fd03', 'smp00004-0000-4000-8000-000000000004', '星光大道', 1100, 500, 770, 1270, 2170, 'smt00001-0000-4000-8000-000000000001', NULL),
(11, 'sm000011-0000-4000-8000-000000000011', 'sweet-mine-11', 15, 4, 1, '51bb9900-bb69-459a-ba1d-526836938edc', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '350573c5-7af5-49a8-9949-5b3eea57f93f'),
(12, 'sm000012-0000-4000-8000-000000000012', 'sweet-mine-12', 16, 5, 0, '06325d8e-8bb1-4f41-b24a-61b0f73a1723', 'smp00005-0000-4000-8000-000000000005', '猫咪咖啡街', 1300, 700, 909, 1609, 2709, 'smt00001-0000-4000-8000-000000000001', NULL),
(13, 'sm000013-0000-4000-8000-000000000013', 'sweet-mine-13', 16, 6, 0, '17c59746-eb39-4d41-99af-da55342c5225', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(14, 'sm000014-0000-4000-8000-000000000014', 'sweet-mine-14', 16, 7, 0, '7ff0f290-ada2-4c45-a174-109daf72fd03', 'smp00006-0000-4000-8000-000000000006', '阳光草坪', 1600, 900, 1120, 2020, 3320, 'smt00002-0000-4000-8000-000000000002', NULL),
(15, 'sm000015-0000-4000-8000-000000000015', 'sweet-mine-15', 16, 8, 0, '51bb9900-bb69-459a-ba1d-526836938edc', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(16, 'sm000016-0000-4000-8000-000000000016', 'sweet-mine-16', 16, 9, 0, '06325d8e-8bb1-4f41-b24a-61b0f73a1723', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '3f85e39d-5910-4fa3-bc26-b29635c5c098'),
(17, 'sm000017-0000-4000-8000-000000000017', 'sweet-mine-17', 16, 10, 0, '17c59746-eb39-4d41-99af-da55342c5225', 'smp00007-0000-4000-8000-000000000007', '甜蜜公寓', 1800, 1100, 1260, 2360, 3860, 'smt00002-0000-4000-8000-000000000002', NULL),
(18, 'sm000018-0000-4000-8000-000000000018', 'sweet-mine-18', 16, 11, 0, '7ff0f290-ada2-4c45-a174-109daf72fd03', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(19, 'sm000019-0000-4000-8000-000000000019', 'sweet-mine-19', 16, 12, 0, '51bb9900-bb69-459a-ba1d-526836938edc', 'smp00008-0000-4000-8000-000000000008', '晚风小径', 2000, 900, 1400, 2300, 3600, 'smt00002-0000-4000-8000-000000000002', NULL),
(20, 'sm000020-0000-4000-8000-000000000020', 'sweet-mine-20', 16, 13, 0, '06325d8e-8bb1-4f41-b24a-61b0f73a1723', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(21, 'sm000021-0000-4000-8000-000000000021', 'sweet-mine-21', 16, 14, 0, '17c59746-eb39-4d41-99af-da55342c5225', 'smp00009-0000-4000-8000-000000000009', '黄昏码头', 1600, 1100, 1120, 2220, 3720, 'smt00002-0000-4000-8000-000000000002', NULL),
(22, 'sm000022-0000-4000-8000-000000000022', 'sweet-mine-22', 15, 15, 3, '7ff0f290-ada2-4c45-a174-109daf72fd03', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '749bae19-4f4a-420b-94ba-b0eb3932504a'),
(23, 'sm000023-0000-4000-8000-000000000023', 'sweet-mine-23', 14, 15, 3, '51bb9900-bb69-459a-ba1d-526836938edc', 'smp00010-0000-4000-8000-000000000010', '星星邮局', 1800, 900, 1260, 2160, 3460, 'smt00002-0000-4000-8000-000000000002', NULL),
(24, 'sm000024-0000-4000-8000-000000000024', 'sweet-mine-24', 13, 15, 3, '06325d8e-8bb1-4f41-b24a-61b0f73a1723', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(25, 'sm000025-0000-4000-8000-000000000025', 'sweet-mine-25', 12, 15, 3, '17c59746-eb39-4d41-99af-da55342c5225', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(26, 'sm000026-0000-4000-8000-000000000026', 'sweet-mine-26', 11, 15, 3, '7ff0f290-ada2-4c45-a174-109daf72fd03', 'smp00011-0000-4000-8000-000000000011', '月光广场', 2000, 1100, 1400, 2500, 4000, 'smt00002-0000-4000-8000-000000000002', NULL),
(27, 'sm000027-0000-4000-8000-000000000027', 'sweet-mine-27', 10, 15, 3, '51bb9900-bb69-459a-ba1d-526836938edc', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '7748876a-1a5f-4bbe-ba96-242fbb19198a'),
(28, 'sm000028-0000-4000-8000-000000000028', 'sweet-mine-28', 9, 15, 3, '06325d8e-8bb1-4f41-b24a-61b0f73a1723', 'smp00012-0000-4000-8000-000000000012', '彩虹桥畔', 1600, 900, 1120, 2020, 3320, 'smt00002-0000-4000-8000-000000000002', NULL),
(29, 'sm000029-0000-4000-8000-000000000029', 'sweet-mine-29', 8, 15, 3, '17c59746-eb39-4d41-99af-da55342c5225', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(30, 'sm000030-0000-4000-8000-000000000030', 'sweet-mine-30', 7, 15, 3, '7ff0f290-ada2-4c45-a174-109daf72fd03', 'smp00013-0000-4000-8000-000000000013', '银河书屋', 2600, 1500, 1819, 3319, 5219, 'smt00003-0000-4000-8000-000000000003', NULL),
(31, 'sm000031-0000-4000-8000-000000000031', 'sweet-mine-31', 6, 15, 3, '51bb9900-bb69-459a-ba1d-526836938edc', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(32, 'sm000032-0000-4000-8000-000000000032', 'sweet-mine-32', 5, 15, 3, '06325d8e-8bb1-4f41-b24a-61b0f73a1723', 'smp00014-0000-4000-8000-000000000014', '梦境花园', 2800, 1300, 1959, 3259, 4959, 'smt00003-0000-4000-8000-000000000003', NULL),
(33, 'sm000033-0000-4000-8000-000000000033', 'sweet-mine-33', 4, 15, 3, '17c59746-eb39-4d41-99af-da55342c5225', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'ad81242c-77fd-48f1-9eff-073a47716e6e'),
(34, 'sm000034-0000-4000-8000-000000000034', 'sweet-mine-34', 3, 14, 2, '7ff0f290-ada2-4c45-a174-109daf72fd03', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(35, 'sm000035-0000-4000-8000-000000000035', 'sweet-mine-35', 3, 13, 2, '51bb9900-bb69-459a-ba1d-526836938edc', 'smp00015-0000-4000-8000-000000000015', '云端别墅', 2400, 1500, 1680, 3180, 5080, 'smt00003-0000-4000-8000-000000000003', NULL),
(36, 'sm000036-0000-4000-8000-000000000036', 'sweet-mine-36', 3, 12, 2, '06325d8e-8bb1-4f41-b24a-61b0f73a1723', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(37, 'sm000037-0000-4000-8000-000000000037', 'sweet-mine-37', 3, 11, 2, '17c59746-eb39-4d41-99af-da55342c5225', 'smp00016-0000-4000-8000-000000000016', '暖暖被窝', 2600, 1300, 1819, 3119, 4819, 'smt00003-0000-4000-8000-000000000003', NULL),
(38, 'sm000038-0000-4000-8000-000000000038', 'sweet-mine-38', 3, 10, 2, '7ff0f290-ada2-4c45-a174-109daf72fd03', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(39, 'sm000039-0000-4000-8000-000000000039', 'sweet-mine-39', 3, 9, 2, '51bb9900-bb69-459a-ba1d-526836938edc', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'd0484a28-75c9-4b16-9058-fbb586962526'),
(40, 'sm000040-0000-4000-8000-000000000040', 'sweet-mine-40', 3, 8, 2, '06325d8e-8bb1-4f41-b24a-61b0f73a1723', 'smp00017-0000-4000-8000-000000000017', '永恒之塔', 2800, 1500, 1959, 3459, 5359, 'smt00003-0000-4000-8000-000000000003', NULL),
(41, 'sm000041-0000-4000-8000-000000000041', 'sweet-mine-41', 3, 7, 2, '17c59746-eb39-4d41-99af-da55342c5225', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(42, 'sm000042-0000-4000-8000-000000000042', 'sweet-mine-42', 3, 6, 2, '7ff0f290-ada2-4c45-a174-109daf72fd03', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(43, 'sm000043-0000-4000-8000-000000000043', 'sweet-mine-43', 3, 5, 2, '51bb9900-bb69-459a-ba1d-526836938edc', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);

INSERT INTO property (id, name, sellCost, buildCost, cost_lv0, cost_lv1, cost_lv2, effectCode, streetId, mapId)
SELECT property_id, property_name, sell_cost, build_cost, cost_lv0, cost_lv1, cost_lv2, NULL, street_id, @sweet_map_id
FROM sweet_mine_tiles
WHERE property_id IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM property WHERE property.id = sweet_mine_tiles.property_id);

INSERT INTO map_item (id, _id, x, y, rotation, typeId, linktoId, propertyId, arrivedEventId, mapId)
SELECT item_id, tile_key, x, y, rotation, type_id, NULL, property_id, event_id, @sweet_map_id
FROM sweet_mine_tiles
WHERE NOT EXISTS (SELECT 1 FROM map_item WHERE map_item.id = sweet_mine_tiles.item_id);

DROP TEMPORARY TABLE IF EXISTS sweet_mine_links;
DROP TEMPORARY TABLE IF EXISTS sweet_mine_tiles_copy;
CREATE TEMPORARY TABLE sweet_mine_tiles_copy
SELECT * FROM sweet_mine_tiles;

CREATE TEMPORARY TABLE sweet_mine_links
SELECT tile.item_id, next_tile.item_id AS next_item_id
FROM sweet_mine_tiles tile
JOIN sweet_mine_tiles_copy next_tile ON next_tile.n = MOD(tile.n + 1, 44);

UPDATE map_item mi
JOIN sweet_mine_links links ON links.item_id = mi.id
SET mi.linktoId = links.next_item_id
WHERE mi.mapId = @sweet_map_id;

DROP TEMPORARY TABLE IF EXISTS sweet_mine_links;
DROP TEMPORARY TABLE IF EXISTS sweet_mine_tiles_copy;

SET SESSION group_concat_max_len = 1000000;

UPDATE map
SET indexList = (SELECT GROUP_CONCAT(item_id ORDER BY n SEPARATOR ',') FROM sweet_mine_tiles),
    inUse = 1
WHERE id = @sweet_map_id;

INSERT IGNORE INTO itemtype_map (itemTypeId, mapId)
SELECT DISTINCT type_id, @sweet_map_id
FROM sweet_mine_tiles;

INSERT IGNORE INTO map_chance_card (chanceCardId, mapId)
SELECT id, @sweet_map_id
FROM chance_card;
