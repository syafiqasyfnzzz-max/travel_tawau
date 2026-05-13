-- Quick fix: update sample destination images to working picsum placeholder URLs
-- Run this in phpMyAdmin if the old paths (images/*.jpg) are still in your DB

UPDATE destination_images SET image_url = 'https://picsum.photos/seed/tinagat1/800/600' WHERE destination_id = 1 AND is_hero_image = 1;
UPDATE destination_images SET image_url = 'https://picsum.photos/seed/tinagat2/800/600' WHERE destination_id = 1 AND display_order = 2;
UPDATE destination_images SET image_url = 'https://picsum.photos/seed/tinagat3/800/600' WHERE destination_id = 1 AND display_order = 3;
UPDATE destination_images SET image_url = 'https://picsum.photos/seed/beach1/800/600'   WHERE destination_id = 2 AND is_hero_image = 1;
UPDATE destination_images SET image_url = 'https://picsum.photos/seed/beach2/800/600'   WHERE destination_id = 2 AND display_order = 2;
UPDATE destination_images SET image_url = 'https://picsum.photos/seed/batu1/800/600'    WHERE destination_id = 3 AND is_hero_image = 1;
UPDATE destination_images SET image_url = 'https://picsum.photos/seed/batu2/800/600'    WHERE destination_id = 3 AND display_order = 2;
UPDATE destination_images SET image_url = 'https://picsum.photos/seed/hills1/800/600'   WHERE destination_id = 4 AND is_hero_image = 1;
UPDATE destination_images SET image_url = 'https://picsum.photos/seed/camp1/800/600'    WHERE destination_id = 5 AND is_hero_image = 1;
UPDATE destination_images SET image_url = 'https://picsum.photos/seed/island1/800/600'  WHERE destination_id = 6 AND is_hero_image = 1;
UPDATE destination_images SET image_url = 'https://picsum.photos/seed/forest1/800/600'  WHERE destination_id = 7 AND is_hero_image = 1;
UPDATE destination_images SET image_url = 'https://picsum.photos/seed/home1/800/600'    WHERE destination_id = 8 AND is_hero_image = 1;
UPDATE destination_images SET image_url = 'https://picsum.photos/seed/caves1/800/600'   WHERE destination_id = 9 AND is_hero_image = 1;
