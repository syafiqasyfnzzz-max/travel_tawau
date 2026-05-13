-- Sample Data for Travel Tawau Booking System
USE travel_tawau;

-- Insert Sample Tourist Users
INSERT INTO users (email, password, full_name, phone_number, role) VALUES
('john.doe@email.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'John Doe', '+60123456789', 'tourist'),
('sarah.lee@email.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Sarah Lee', '+60198765432', 'tourist'),
('ahmad.ali@email.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Ahmad Ali', '+60187654321', 'tourist'),
('tourist@tawau.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Tourist User', '+60123456789', 'tourist');

-- Insert Sample Destinations
INSERT INTO destinations (destination_name, category_id, difficulty_level, description, duration, distance, whatsapp_contact, location_lat, location_lng, is_verified, status, created_by) VALUES
('Bukit Tinagat Hiking Trail', 1, 'Hard', 'Experience the breathtaking views from Bukit Tinagat, one of Tawau''s most challenging yet rewarding hiking destinations. The trail winds through lush rainforest and offers stunning panoramic views of the surrounding landscape.', '3-4 hrs', '8.5 km', '+60123456789', 4.2447, 117.8814, TRUE, 'Open Now', 1),
('Tawau Beach', 2, 'Easy', 'Beautiful beach with crystal clear water. Great for swimming and relaxing. Highly recommended!', '2-3 hrs', '5 km', '+60198765432', 4.2510, 117.8930, TRUE, 'Open Now', 1),
('Batu Payung Rock Formation', 7, 'Easy', 'A unique umbrella-shaped rock formation that stands as one of Tawau''s most photographed natural wonders. Located along the coast, this geological marvel is best visited during low tide.', '1-2 hrs', '3 km', '+60187654321', 4.2389, 117.8756, TRUE, 'Open Now', 1),
('Tawau Hills National Park', 1, 'Medium', 'Explore the diverse ecosystem of Tawau Hills with trails leading to waterfalls, hot springs, and stunning viewpoints. Home to various wildlife and rich biodiversity.', '4-5 hrs', '12 km', '+60123456780', 4.3892, 117.8234, TRUE, 'Open Now', 1),
('Bukit Gemuk Camping Site', 3, 'Medium', 'Perfect camping destination with facilities for overnight stays. Enjoy stargazing and bonfire activities with friends and family.', 'Overnight', '6 km', '+60192345678', 4.2567, 117.8901, TRUE, 'Open Now', 1),
('Sebangkat Island', 2, 'Easy', 'A pristine island paradise just off the coast of Tawau. Perfect for snorkeling, diving, and beach picnics. Crystal clear waters and white sandy beaches.', 'Full Day', '15 km', '+60183456789', 4.2156, 117.9234, TRUE, 'Open Now', 1),
('Tawau Forest Reserve', 1, 'Hard', 'Dense rainforest with challenging trails for experienced hikers. Spot rare birds and wildlife while trekking through pristine jungle.', '5-6 hrs', '15 km', '+60123456781', 4.2678, 117.8567, TRUE, 'Open Now', 1),
('Kampung Merintaman Homestay', 5, 'Easy', 'Experience authentic local life in a traditional village homestay. Enjoy home-cooked meals and cultural activities with friendly local hosts.', '1-3 days', '8 km', '+60198765433', 4.2445, 117.8823, TRUE, 'Open Now', 1),
('Madai Caves', 6, 'Medium', 'Historic limestone caves home to thousands of swiftlets. Famous for bird''s nest harvesting. Explore ancient cave formations and local wildlife.', '2-3 hrs', '45 km', '+60187654322', 4.3789, 118.1234, TRUE, 'Open Now', 1);

-- Insert Destination Images
INSERT INTO destination_images (destination_id, image_url, is_hero_image, display_order) VALUES
(1, 'https://picsum.photos/seed/tinagat1/800/600', TRUE, 1),
(1, 'https://picsum.photos/seed/tinagat2/800/600', FALSE, 2),
(1, 'https://picsum.photos/seed/tinagat3/800/600', FALSE, 3),
(2, 'https://picsum.photos/seed/beach1/800/600', TRUE, 1),
(2, 'https://picsum.photos/seed/beach2/800/600', FALSE, 2),
(3, 'https://picsum.photos/seed/batu1/800/600', TRUE, 1),
(3, 'https://picsum.photos/seed/batu2/800/600', FALSE, 2),
(4, 'https://picsum.photos/seed/hills1/800/600', TRUE, 1),
(5, 'https://picsum.photos/seed/camp1/800/600', TRUE, 1),
(6, 'https://picsum.photos/seed/island1/800/600', TRUE, 1),
(7, 'https://picsum.photos/seed/forest1/800/600', TRUE, 1),
(8, 'https://picsum.photos/seed/home1/800/600', TRUE, 1),
(9, 'https://picsum.photos/seed/caves1/800/600', TRUE, 1);

-- Insert Sample Reviews
INSERT INTO reviews (destination_id, user_id, rating, review_text, status) VALUES
(1, 2, 5, 'Absolutely stunning views and well-maintained trails. Perfect for a weekend adventure with family!', 'approved'),
(1, 3, 5, 'Challenging but worth it! The view from the top is breathtaking.', 'approved'),
(1, 4, 4, 'Great trail but quite steep. Make sure to bring enough water and wear proper hiking shoes.', 'approved'),
(2, 2, 5, 'Beautiful beach with crystal clear water. Great for swimming and relaxing. Highly recommended!', 'approved'),
(2, 3, 4, 'Nice beach, but can get crowded on weekends. Best to visit on weekdays.', 'approved'),
(3, 2, 5, 'Amazing natural formation! Great for photography and the sunset view is incredible.', 'approved'),
(1, 2, 1, 'Click here for FREE iPhone!!! www.scam.com', 'spam'),
(4, 3, 5, 'The hot springs are amazing after a long hike. Saw some wildlife too!', 'approved'),
(6, 4, 5, 'Paradise on earth! The water is so clear and the beach is pristine.', 'approved'),
(8, 2, 5, 'Wonderful cultural experience. The host family was very welcoming and the food was delicious!', 'pending');

-- Insert Sample Bookings
INSERT INTO bookings (destination_id, user_id, booking_date, number_of_people, booking_status, total_price, booking_reference) VALUES
(1, 2, '2026-02-15', 4, 'confirmed', 200.00, 'BK20260211001'),
(2, 3, '2026-02-18', 2, 'confirmed', 100.00, 'BK20260211002'),
(8, 4, '2026-02-20', 2, 'pending', 300.00, 'BK20260211003'),
(6, 2, '2026-02-22', 6, 'confirmed', 600.00, 'BK20260211004'),
(5, 3, '2026-02-25', 4, 'pending', 400.00, 'BK20260211005');

-- Insert Sample Favorites
INSERT INTO favorites (user_id, destination_id) VALUES
(2, 1),
(2, 2),
(2, 6),
(3, 1),
(3, 4),
(4, 2),
(4, 8);

-- Insert Sample Messages
INSERT INTO messages (sender_id, receiver_id, destination_id, subject, message_text) VALUES
(2, 1, 1, 'Question about Bukit Tinagat Trail', 'Hi, I would like to know if the trail is suitable for beginners? Also, is a guide necessary?'),
(1, 2, 1, 'RE: Question about Bukit Tinagat Trail', 'Hello! The trail is rated as Hard difficulty, so it might be challenging for complete beginners. We recommend going with an experienced hiker or hiring a guide for safety.'),
(3, 1, 8, 'Homestay Booking Inquiry', 'I''m interested in booking the homestay for 3 nights starting February 20th. Is it available?'),
(4, 1, NULL, 'General Inquiry', 'Do you offer group discounts for bookings of more than 10 people?');

-- Insert Sample View Analytics
INSERT INTO view_analytics (destination_id, user_id, view_date, ip_address) VALUES
(1, 2, '2026-02-10', '192.168.1.1'),
(1, 3, '2026-02-10', '192.168.1.2'),
(1, 4, '2026-02-11', '192.168.1.3'),
(2, 2, '2026-02-11', '192.168.1.1'),
(3, 3, '2026-02-11', '192.168.1.2'),
(1, NULL, '2026-02-11', '192.168.1.4'),
(2, NULL, '2026-02-11', '192.168.1.5');

-- Insert Engagement Stats
INSERT INTO engagement_stats (date, total_views, total_bookings, total_reviews, total_messages, new_users) VALUES
('2026-02-04', 145, 3, 12, 28, 5),
('2026-02-05', 189, 5, 15, 31, 7),
('2026-02-06', 156, 4, 10, 25, 4),
('2026-02-07', 178, 6, 18, 35, 6),
('2026-02-08', 203, 8, 20, 40, 8),
('2026-02-09', 167, 5, 14, 30, 5),
('2026-02-10', 198, 7, 17, 38, 7);

-- Insert Sample Notifications
INSERT INTO notifications (user_id, notification_type, title, message, related_id) VALUES
(2, 'booking', 'Booking Confirmed', 'Your booking for Bukit Tinagat Hiking Trail has been confirmed!', 1),
(3, 'booking', 'Booking Confirmed', 'Your booking for Tawau Beach has been confirmed!', 2),
(2, 'review', 'Review Approved', 'Your review for Tawau Beach has been approved and published.', 4),
(1, 'message', 'New Message', 'You have received a new message from John Doe', 1);
