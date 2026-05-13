-- phpMyAdmin SQL Dump
-- version 5.2.0
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Generation Time: May 08, 2026 at 10:23 AM
-- Server version: 8.0.30
-- PHP Version: 8.4.1

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `travel_tawau`
--

-- --------------------------------------------------------

--
-- Table structure for table `bookings`
--

CREATE TABLE `bookings` (
  `booking_id` int NOT NULL,
  `destination_id` int NOT NULL,
  `user_id` int NOT NULL,
  `booking_date` date NOT NULL,
  `number_of_people` int NOT NULL DEFAULT '1',
  `booking_status` enum('pending','confirmed','cancelled','completed') DEFAULT 'pending',
  `total_price` decimal(10,2) DEFAULT NULL,
  `special_requests` text,
  `booking_reference` varchar(50) NOT NULL,
  `confirmed_at` timestamp NULL DEFAULT NULL,
  `cancelled_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `bookings`
--

INSERT INTO `bookings` (`booking_id`, `destination_id`, `user_id`, `booking_date`, `number_of_people`, `booking_status`, `total_price`, `special_requests`, `booking_reference`, `confirmed_at`, `cancelled_at`, `created_at`, `updated_at`) VALUES
(1, 1, 2, '2026-02-15', 4, 'confirmed', '200.00', NULL, 'BK20260211001', NULL, NULL, '2026-05-07 23:25:20', '2026-05-07 23:25:20'),
(2, 2, 3, '2026-02-18', 2, 'confirmed', '100.00', NULL, 'BK20260211002', NULL, NULL, '2026-05-07 23:25:20', '2026-05-07 23:25:20'),
(3, 8, 4, '2026-02-20', 2, 'confirmed', '300.00', NULL, 'BK20260211003', '2026-05-08 00:02:00', NULL, '2026-05-07 23:25:20', '2026-05-08 00:02:00'),
(4, 6, 2, '2026-02-22', 6, 'confirmed', '600.00', NULL, 'BK20260211004', NULL, NULL, '2026-05-07 23:25:20', '2026-05-07 23:25:20'),
(5, 5, 3, '2026-02-25', 4, 'confirmed', '400.00', NULL, 'BK20260211005', '2026-05-08 00:02:07', NULL, '2026-05-07 23:25:20', '2026-05-08 00:02:07'),
(6, 2, 8, '2026-05-09', 4, 'confirmed', '100.00', NULL, 'TWC5DC1A57', '2026-05-08 00:06:11', NULL, '2026-05-08 00:03:33', '2026-05-08 00:06:11'),
(7, 1, 8, '2026-05-09', 1, 'pending', '25.00', NULL, 'TW1095ED04', NULL, NULL, '2026-05-08 00:03:49', '2026-05-08 00:03:49'),
(8, 1, 8, '2026-05-09', 1, 'pending', '25.00', NULL, 'TWE61DE0D5', NULL, NULL, '2026-05-08 06:31:24', '2026-05-08 06:31:24');

-- --------------------------------------------------------

--
-- Table structure for table `categories`
--

CREATE TABLE `categories` (
  `category_id` int NOT NULL,
  `category_name` varchar(100) NOT NULL,
  `category_icon` varchar(255) DEFAULT NULL,
  `description` text,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `categories`
--

INSERT INTO `categories` (`category_id`, `category_name`, `category_icon`, `description`, `created_at`) VALUES
(1, 'Hiking Trails', '🏔️', 'Mountain trails and hiking destinations', '2026-05-07 23:24:48'),
(2, 'Beach', '🏖️', 'Coastal areas and beaches', '2026-05-07 23:24:48'),
(3, 'Camping Site', '🏕️', 'Camping sites and outdoor adventures', '2026-05-07 23:24:48'),
(5, 'Homestay', '🏠', 'Local homestays and accommodations', '2026-05-07 23:24:48');

-- --------------------------------------------------------

--
-- Table structure for table `destinations`
--

CREATE TABLE `destinations` (
  `destination_id` int NOT NULL,
  `destination_name` varchar(255) NOT NULL,
  `category_id` int NOT NULL,
  `difficulty_level` enum('Easy','Medium','Hard') DEFAULT 'Medium',
  `description` text NOT NULL,
  `duration` varchar(50) DEFAULT NULL,
  `distance` varchar(50) DEFAULT NULL,
  `whatsapp_contact` varchar(20) DEFAULT NULL,
  `location_lat` decimal(10,8) DEFAULT NULL,
  `location_lng` decimal(11,8) DEFAULT NULL,
  `address` text,
  `is_verified` tinyint(1) DEFAULT '0',
  `status` enum('Open Now','Closed','Temporarily Closed') DEFAULT 'Open Now',
  `created_by` int DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `destinations`
--

INSERT INTO `destinations` (`destination_id`, `destination_name`, `category_id`, `difficulty_level`, `description`, `duration`, `distance`, `whatsapp_contact`, `location_lat`, `location_lng`, `address`, `is_verified`, `status`, `created_by`, `created_at`, `updated_at`) VALUES
(1, 'Bukit Tinagat Hiking Trail', 1, 'Hard', 'Experience the breathtaking views from Bukit Tinagat, one of Tawau\'s most challenging yet rewarding hiking destinations. The trail winds through lush rainforest and offers stunning panoramic views of the surrounding landscape.', '3-4 hrs', '8.5 km', '+60123456789', '4.24470000', '117.88140000', NULL, 1, 'Open Now', 1, '2026-05-07 23:25:20', '2026-05-07 23:25:20'),
(2, 'Tawau Beach', 2, 'Easy', 'Beautiful beach with crystal clear water. Great for swimming and relaxing. Highly recommended!', '2-3 hrs', '5 km', '+60198765432', '4.25100000', '117.89300000', NULL, 1, 'Open Now', 1, '2026-05-07 23:25:20', '2026-05-07 23:25:20'),
(3, 'Batu Payung Rock Formation', 2, 'Easy', 'A unique umbrella-shaped rock formation that stands as one of Tawau\'s most photographed natural wonders. Located along the coast, this geological marvel is best visited during low tide.', '1-2 hrs', '3 km', '+60187654321', '4.23890000', '117.87560000', NULL, 1, 'Open Now', 1, '2026-05-07 23:25:20', '2026-05-08 06:18:35'),
(4, 'Tawau Hills National Park', 1, 'Medium', 'Explore the diverse ecosystem of Tawau Hills with trails leading to waterfalls, hot springs, and stunning viewpoints. Home to various wildlife and rich biodiversity.', '4-5 hrs', '12 km', '+60123456780', '4.38920000', '117.82340000', NULL, 1, 'Open Now', 1, '2026-05-07 23:25:20', '2026-05-07 23:25:20'),
(5, 'Bukit Gemuk Camping Site', 3, 'Medium', 'Perfect camping destination with facilities for overnight stays. Enjoy stargazing and bonfire activities with friends and family.', 'Overnight', '6 km', '+60192345678', '4.25670000', '117.89010000', NULL, 1, 'Open Now', 1, '2026-05-07 23:25:20', '2026-05-07 23:25:20'),
(6, 'Sebangkat Island', 2, 'Easy', 'A pristine island paradise just off the coast of Tawau. Perfect for snorkeling, diving, and beach picnics. Crystal clear waters and white sandy beaches.', 'Full Day', '15 km', '+60183456789', '4.21560000', '117.92340000', NULL, 1, 'Open Now', 1, '2026-05-07 23:25:20', '2026-05-07 23:25:20'),
(7, 'Tawau Forest Reserve', 1, 'Hard', 'Dense rainforest with challenging trails for experienced hikers. Spot rare birds and wildlife while trekking through pristine jungle.', '5-6 hrs', '15 km', '+60123456781', '4.26780000', '117.85670000', NULL, 1, 'Open Now', 1, '2026-05-07 23:25:20', '2026-05-07 23:25:20'),
(8, 'Kampung Merintaman Homestay', 5, 'Easy', 'Experience authentic local life in a traditional village homestay. Enjoy home-cooked meals and cultural activities with friendly local hosts.', '1-3 days', '8 km', '+60198765433', '4.24450000', '117.88230000', NULL, 1, 'Open Now', 1, '2026-05-07 23:25:20', '2026-05-07 23:25:20'),
(9, 'Madai Caves', 1, 'Medium', 'Historic limestone caves home to thousands of swiftlets. Famous for bird\'s nest harvesting. Explore ancient cave formations and local wildlife.', '2-3 hrs', '45 km', '+60187654322', '4.37890000', '118.12340000', NULL, 1, 'Open Now', 1, '2026-05-07 23:25:20', '2026-05-08 06:18:35');

-- --------------------------------------------------------

--
-- Table structure for table `destination_images`
--

CREATE TABLE `destination_images` (
  `image_id` int NOT NULL,
  `destination_id` int NOT NULL,
  `image_url` varchar(500) NOT NULL,
  `is_hero_image` tinyint(1) DEFAULT '0',
  `display_order` int DEFAULT '0',
  `uploaded_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `destination_images`
--

INSERT INTO `destination_images` (`image_id`, `destination_id`, `image_url`, `is_hero_image`, `display_order`, `uploaded_at`) VALUES
(1, 1, 'https://picsum.photos/seed/tinagat1/800/600', 1, 1, '2026-05-07 23:25:20'),
(2, 1, 'https://picsum.photos/seed/tinagat2/800/600', 0, 2, '2026-05-07 23:25:20'),
(3, 1, 'https://picsum.photos/seed/tinagat3/800/600', 0, 3, '2026-05-07 23:25:20'),
(4, 2, 'https://picsum.photos/seed/beach1/800/600', 1, 1, '2026-05-07 23:25:20'),
(5, 2, 'https://picsum.photos/seed/beach2/800/600', 0, 2, '2026-05-07 23:25:20'),
(6, 3, 'https://picsum.photos/seed/batu1/800/600', 1, 1, '2026-05-07 23:25:20'),
(7, 3, 'https://picsum.photos/seed/batu2/800/600', 0, 2, '2026-05-07 23:25:20'),
(8, 4, 'https://picsum.photos/seed/hills1/800/600', 1, 1, '2026-05-07 23:25:20'),
(9, 5, 'https://picsum.photos/seed/camp1/800/600', 1, 1, '2026-05-07 23:25:20'),
(10, 6, 'https://picsum.photos/seed/island1/800/600', 1, 1, '2026-05-07 23:25:20'),
(11, 7, 'https://picsum.photos/seed/forest1/800/600', 1, 1, '2026-05-07 23:25:20'),
(12, 8, 'https://picsum.photos/seed/home1/800/600', 1, 1, '2026-05-07 23:25:20'),
(13, 9, 'https://picsum.photos/seed/caves1/800/600', 1, 1, '2026-05-07 23:25:20');

-- --------------------------------------------------------

--
-- Table structure for table `engagement_stats`
--

CREATE TABLE `engagement_stats` (
  `stat_id` int NOT NULL,
  `date` date NOT NULL,
  `total_views` int DEFAULT '0',
  `total_bookings` int DEFAULT '0',
  `total_reviews` int DEFAULT '0',
  `total_messages` int DEFAULT '0',
  `new_users` int DEFAULT '0',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `engagement_stats`
--

INSERT INTO `engagement_stats` (`stat_id`, `date`, `total_views`, `total_bookings`, `total_reviews`, `total_messages`, `new_users`, `created_at`) VALUES
(1, '2026-02-04', 145, 3, 12, 28, 5, '2026-05-07 23:25:20'),
(2, '2026-02-05', 189, 5, 15, 31, 7, '2026-05-07 23:25:20'),
(3, '2026-02-06', 156, 4, 10, 25, 4, '2026-05-07 23:25:20'),
(4, '2026-02-07', 178, 6, 18, 35, 6, '2026-05-07 23:25:20'),
(5, '2026-02-08', 203, 8, 20, 40, 8, '2026-05-07 23:25:20'),
(6, '2026-02-09', 167, 5, 14, 30, 5, '2026-05-07 23:25:20'),
(7, '2026-02-10', 198, 7, 17, 38, 7, '2026-05-07 23:25:20');

-- --------------------------------------------------------

--
-- Table structure for table `favorites`
--

CREATE TABLE `favorites` (
  `favorite_id` int NOT NULL,
  `user_id` int NOT NULL,
  `destination_id` int NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `favorites`
--

INSERT INTO `favorites` (`favorite_id`, `user_id`, `destination_id`, `created_at`) VALUES
(1, 2, 1, '2026-05-07 23:25:20'),
(2, 2, 2, '2026-05-07 23:25:20'),
(3, 2, 6, '2026-05-07 23:25:20'),
(4, 3, 1, '2026-05-07 23:25:20'),
(5, 3, 4, '2026-05-07 23:25:20'),
(6, 4, 2, '2026-05-07 23:25:20'),
(7, 4, 8, '2026-05-07 23:25:20'),
(8, 8, 3, '2026-05-08 00:03:54'),
(10, 8, 1, '2026-05-08 00:04:04');

-- --------------------------------------------------------

--
-- Table structure for table `messages`
--

CREATE TABLE `messages` (
  `message_id` int NOT NULL,
  `sender_id` int NOT NULL,
  `receiver_id` int NOT NULL,
  `destination_id` int DEFAULT NULL,
  `subject` varchar(255) DEFAULT NULL,
  `message_text` text NOT NULL,
  `is_read` tinyint(1) DEFAULT '0',
  `read_at` timestamp NULL DEFAULT NULL,
  `parent_message_id` int DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `messages`
--

INSERT INTO `messages` (`message_id`, `sender_id`, `receiver_id`, `destination_id`, `subject`, `message_text`, `is_read`, `read_at`, `parent_message_id`, `created_at`) VALUES
(1, 2, 1, 1, 'Question about Bukit Tinagat Trail', 'Hi, I would like to know if the trail is suitable for beginners? Also, is a guide necessary?', 0, NULL, NULL, '2026-05-07 23:25:20'),
(2, 1, 2, 1, 'RE: Question about Bukit Tinagat Trail', 'Hello! The trail is rated as Hard difficulty, so it might be challenging for complete beginners. We recommend going with an experienced hiker or hiring a guide for safety.', 0, NULL, NULL, '2026-05-07 23:25:20'),
(3, 3, 1, 8, 'Homestay Booking Inquiry', 'I\'m interested in booking the homestay for 3 nights starting February 20th. Is it available?', 0, NULL, NULL, '2026-05-07 23:25:20'),
(4, 4, 1, NULL, 'General Inquiry', 'Do you offer group discounts for bookings of more than 10 people?', 0, NULL, NULL, '2026-05-07 23:25:20');

-- --------------------------------------------------------

--
-- Table structure for table `notifications`
--

CREATE TABLE `notifications` (
  `notification_id` int NOT NULL,
  `user_id` int NOT NULL,
  `notification_type` enum('booking','review','message','system') NOT NULL,
  `title` varchar(255) NOT NULL,
  `message` text NOT NULL,
  `related_id` int DEFAULT NULL,
  `is_read` tinyint(1) DEFAULT '0',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `notifications`
--

INSERT INTO `notifications` (`notification_id`, `user_id`, `notification_type`, `title`, `message`, `related_id`, `is_read`, `created_at`) VALUES
(1, 2, 'booking', 'Booking Confirmed', 'Your booking for Bukit Tinagat Hiking Trail has been confirmed!', 1, 0, '2026-05-07 23:25:20'),
(2, 3, 'booking', 'Booking Confirmed', 'Your booking for Tawau Beach has been confirmed!', 2, 0, '2026-05-07 23:25:20'),
(3, 2, 'review', 'Review Approved', 'Your review for Tawau Beach has been approved and published.', 4, 0, '2026-05-07 23:25:20'),
(4, 1, 'message', 'New Message', 'You have received a new message from John Doe', 1, 0, '2026-05-07 23:25:20'),
(5, 4, 'booking', 'Booking Confirmed', 'Your booking BK20260211003 has been confirmed!', 3, 0, '2026-05-08 00:02:00'),
(6, 3, 'booking', 'Booking Confirmed', 'Your booking BK20260211005 has been confirmed!', 5, 0, '2026-05-08 00:02:07'),
(7, 8, 'booking', 'Booking Created', 'Your booking TWC5DC1A57 has been created and is pending confirmation.', 6, 0, '2026-05-08 00:03:33'),
(8, 8, 'booking', 'Booking Created', 'Your booking TW1095ED04 has been created and is pending confirmation.', 7, 0, '2026-05-08 00:03:49'),
(9, 8, 'booking', 'Booking Confirmed', 'Your booking TWC5DC1A57 has been confirmed!', 6, 0, '2026-05-08 00:06:11'),
(10, 8, 'booking', 'Booking Created', 'Your booking TWE61DE0D5 has been created and is pending confirmation.', 8, 0, '2026-05-08 06:31:25');

-- --------------------------------------------------------

--
-- Table structure for table `password_reset_tokens`
--

CREATE TABLE `password_reset_tokens` (
  `token_id` int NOT NULL,
  `user_id` int NOT NULL,
  `token` varchar(255) NOT NULL,
  `expires_at` timestamp NOT NULL,
  `used` tinyint(1) DEFAULT '0',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Table structure for table `reviews`
--

CREATE TABLE `reviews` (
  `review_id` int NOT NULL,
  `destination_id` int NOT NULL,
  `user_id` int NOT NULL,
  `rating` int NOT NULL,
  `review_text` text,
  `status` enum('pending','approved','rejected','spam') DEFAULT 'pending',
  `is_spam` tinyint(1) DEFAULT '0',
  `spam_reason` varchar(255) DEFAULT NULL,
  `moderated_by` int DEFAULT NULL,
  `moderated_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ;

--
-- Dumping data for table `reviews`
--

INSERT INTO `reviews` (`review_id`, `destination_id`, `user_id`, `rating`, `review_text`, `status`, `is_spam`, `spam_reason`, `moderated_by`, `moderated_at`, `created_at`, `updated_at`) VALUES
(1, 1, 2, 5, 'Absolutely stunning views and well-maintained trails. Perfect for a weekend adventure with family!', 'approved', 0, NULL, NULL, NULL, '2026-05-07 23:25:20', '2026-05-07 23:25:20'),
(2, 1, 3, 5, 'Challenging but worth it! The view from the top is breathtaking.', 'approved', 0, NULL, NULL, NULL, '2026-05-07 23:25:20', '2026-05-07 23:25:20'),
(3, 1, 4, 4, 'Great trail but quite steep. Make sure to bring enough water and wear proper hiking shoes.', 'approved', 0, NULL, NULL, NULL, '2026-05-07 23:25:20', '2026-05-07 23:25:20'),
(4, 2, 2, 5, 'Beautiful beach with crystal clear water. Great for swimming and relaxing. Highly recommended!', 'approved', 0, NULL, NULL, NULL, '2026-05-07 23:25:20', '2026-05-07 23:25:20'),
(5, 2, 3, 4, 'Nice beach, but can get crowded on weekends. Best to visit on weekdays.', 'approved', 0, NULL, NULL, NULL, '2026-05-07 23:25:20', '2026-05-07 23:25:20'),
(6, 3, 2, 5, 'Amazing natural formation! Great for photography and the sunset view is incredible.', 'approved', 0, NULL, NULL, NULL, '2026-05-07 23:25:20', '2026-05-07 23:25:20'),
(7, 1, 2, 1, 'Click here for FREE iPhone!!! www.scam.com', 'spam', 0, NULL, NULL, NULL, '2026-05-07 23:25:20', '2026-05-07 23:25:20'),
(8, 4, 3, 5, 'The hot springs are amazing after a long hike. Saw some wildlife too!', 'approved', 0, NULL, NULL, NULL, '2026-05-07 23:25:20', '2026-05-07 23:25:20'),
(9, 6, 4, 5, 'Paradise on earth! The water is so clear and the beach is pristine.', 'approved', 0, NULL, NULL, NULL, '2026-05-07 23:25:20', '2026-05-07 23:25:20'),
(10, 8, 2, 5, 'Wonderful cultural experience. The host family was very welcoming and the food was delicious!', 'pending', 0, NULL, NULL, NULL, '2026-05-07 23:25:20', '2026-05-07 23:25:20');

-- --------------------------------------------------------

--
-- Table structure for table `review_images`
--

CREATE TABLE `review_images` (
  `review_image_id` int NOT NULL,
  `review_id` int NOT NULL,
  `image_url` varchar(500) NOT NULL,
  `uploaded_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `user_id` int NOT NULL,
  `email` varchar(255) NOT NULL,
  `password` varchar(255) NOT NULL,
  `full_name` varchar(255) NOT NULL,
  `phone_number` varchar(20) DEFAULT NULL,
  `role` enum('tourist','admin') DEFAULT 'tourist',
  `profile_picture` varchar(500) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `last_login` timestamp NULL DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`user_id`, `email`, `password`, `full_name`, `phone_number`, `role`, `profile_picture`, `created_at`, `updated_at`, `last_login`, `is_active`) VALUES
(1, 'admin@tawau.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Admin Tawau', NULL, 'admin', NULL, '2026-05-07 23:24:48', '2026-05-07 23:24:48', NULL, 1),
(2, 'john.doe@email.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'John Doe', '+60123456789', 'tourist', NULL, '2026-05-07 23:25:20', '2026-05-07 23:25:20', NULL, 1),
(3, 'sarah.lee@email.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Sarah Lee', '+60198765432', 'tourist', NULL, '2026-05-07 23:25:20', '2026-05-07 23:25:20', NULL, 1),
(4, 'ahmad.ali@email.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Ahmad Ali', '+60187654321', 'tourist', NULL, '2026-05-07 23:25:20', '2026-05-07 23:25:20', NULL, 1),
(5, 'tourist@tawau.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Tourist User', '+60123456789', 'tourist', NULL, '2026-05-07 23:25:20', '2026-05-07 23:25:20', NULL, 1),
(7, 'admin@gmail.com', '$2y$12$mcysqdVFWe5bWpgUCFsR4egsaCKt4BQVmianuBSHUCQiIgfEj6aFq', 'admin', NULL, 'admin', NULL, '2026-05-07 23:59:05', '2026-05-07 23:59:05', NULL, 1),
(8, 'syafinaz@gmail.com', '$2y$12$n1bn0uihc5fxizELvclkse2iWz8spkU3SUAPgvUgGcb14np7e87tW', 'syafinaz', NULL, 'tourist', NULL, '2026-05-08 00:00:15', '2026-05-08 00:00:15', NULL, 1);

-- --------------------------------------------------------

--
-- Table structure for table `view_analytics`
--

CREATE TABLE `view_analytics` (
  `view_id` int NOT NULL,
  `destination_id` int NOT NULL,
  `user_id` int DEFAULT NULL,
  `view_date` date NOT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `view_analytics`
--

INSERT INTO `view_analytics` (`view_id`, `destination_id`, `user_id`, `view_date`, `ip_address`, `user_agent`, `created_at`) VALUES
(1, 1, 2, '2026-02-10', '192.168.1.1', NULL, '2026-05-07 23:25:20'),
(2, 1, 3, '2026-02-10', '192.168.1.2', NULL, '2026-05-07 23:25:20'),
(3, 1, 4, '2026-02-11', '192.168.1.3', NULL, '2026-05-07 23:25:20'),
(4, 2, 2, '2026-02-11', '192.168.1.1', NULL, '2026-05-07 23:25:20'),
(5, 3, 3, '2026-02-11', '192.168.1.2', NULL, '2026-05-07 23:25:20'),
(6, 1, NULL, '2026-02-11', '192.168.1.4', NULL, '2026-05-07 23:25:20'),
(7, 2, NULL, '2026-02-11', '192.168.1.5', NULL, '2026-05-07 23:25:20');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `bookings`
--
ALTER TABLE `bookings`
  ADD PRIMARY KEY (`booking_id`),
  ADD UNIQUE KEY `booking_reference` (`booking_reference`),
  ADD KEY `idx_user` (`user_id`),
  ADD KEY `idx_destination` (`destination_id`),
  ADD KEY `idx_booking_date` (`booking_date`),
  ADD KEY `idx_status` (`booking_status`),
  ADD KEY `idx_reference` (`booking_reference`);

--
-- Indexes for table `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`category_id`);

--
-- Indexes for table `destinations`
--
ALTER TABLE `destinations`
  ADD PRIMARY KEY (`destination_id`),
  ADD KEY `created_by` (`created_by`),
  ADD KEY `idx_category` (`category_id`),
  ADD KEY `idx_difficulty` (`difficulty_level`),
  ADD KEY `idx_status` (`status`);

--
-- Indexes for table `destination_images`
--
ALTER TABLE `destination_images`
  ADD PRIMARY KEY (`image_id`),
  ADD KEY `idx_destination` (`destination_id`);

--
-- Indexes for table `engagement_stats`
--
ALTER TABLE `engagement_stats`
  ADD PRIMARY KEY (`stat_id`),
  ADD UNIQUE KEY `unique_date` (`date`);

--
-- Indexes for table `favorites`
--
ALTER TABLE `favorites`
  ADD PRIMARY KEY (`favorite_id`),
  ADD UNIQUE KEY `unique_favorite` (`user_id`,`destination_id`),
  ADD KEY `idx_user` (`user_id`),
  ADD KEY `idx_destination` (`destination_id`);

--
-- Indexes for table `messages`
--
ALTER TABLE `messages`
  ADD PRIMARY KEY (`message_id`),
  ADD KEY `destination_id` (`destination_id`),
  ADD KEY `parent_message_id` (`parent_message_id`),
  ADD KEY `idx_sender` (`sender_id`),
  ADD KEY `idx_receiver` (`receiver_id`),
  ADD KEY `idx_is_read` (`is_read`);

--
-- Indexes for table `notifications`
--
ALTER TABLE `notifications`
  ADD PRIMARY KEY (`notification_id`),
  ADD KEY `idx_user` (`user_id`),
  ADD KEY `idx_is_read` (`is_read`),
  ADD KEY `idx_type` (`notification_type`);

--
-- Indexes for table `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD PRIMARY KEY (`token_id`),
  ADD UNIQUE KEY `token` (`token`),
  ADD KEY `idx_token` (`token`),
  ADD KEY `idx_user` (`user_id`);

--
-- Indexes for table `reviews`
--
ALTER TABLE `reviews`
  ADD PRIMARY KEY (`review_id`),
  ADD KEY `moderated_by` (`moderated_by`),
  ADD KEY `idx_destination` (`destination_id`),
  ADD KEY `idx_user` (`user_id`),
  ADD KEY `idx_status` (`status`),
  ADD KEY `idx_rating` (`rating`);

--
-- Indexes for table `review_images`
--
ALTER TABLE `review_images`
  ADD PRIMARY KEY (`review_image_id`),
  ADD KEY `idx_review` (`review_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`user_id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD KEY `idx_email` (`email`),
  ADD KEY `idx_role` (`role`);

--
-- Indexes for table `view_analytics`
--
ALTER TABLE `view_analytics`
  ADD PRIMARY KEY (`view_id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `idx_destination` (`destination_id`),
  ADD KEY `idx_view_date` (`view_date`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `bookings`
--
ALTER TABLE `bookings`
  MODIFY `booking_id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `categories`
--
ALTER TABLE `categories`
  MODIFY `category_id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `destinations`
--
ALTER TABLE `destinations`
  MODIFY `destination_id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT for table `destination_images`
--
ALTER TABLE `destination_images`
  MODIFY `image_id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

--
-- AUTO_INCREMENT for table `engagement_stats`
--
ALTER TABLE `engagement_stats`
  MODIFY `stat_id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `favorites`
--
ALTER TABLE `favorites`
  MODIFY `favorite_id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `messages`
--
ALTER TABLE `messages`
  MODIFY `message_id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `notifications`
--
ALTER TABLE `notifications`
  MODIFY `notification_id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  MODIFY `token_id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `reviews`
--
ALTER TABLE `reviews`
  MODIFY `review_id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `review_images`
--
ALTER TABLE `review_images`
  MODIFY `review_image_id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `user_id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `view_analytics`
--
ALTER TABLE `view_analytics`
  MODIFY `view_id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `bookings`
--
ALTER TABLE `bookings`
  ADD CONSTRAINT `bookings_ibfk_1` FOREIGN KEY (`destination_id`) REFERENCES `destinations` (`destination_id`),
  ADD CONSTRAINT `bookings_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`);

--
-- Constraints for table `destinations`
--
ALTER TABLE `destinations`
  ADD CONSTRAINT `destinations_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `categories` (`category_id`),
  ADD CONSTRAINT `destinations_ibfk_2` FOREIGN KEY (`created_by`) REFERENCES `users` (`user_id`);

--
-- Constraints for table `destination_images`
--
ALTER TABLE `destination_images`
  ADD CONSTRAINT `destination_images_ibfk_1` FOREIGN KEY (`destination_id`) REFERENCES `destinations` (`destination_id`) ON DELETE CASCADE;

--
-- Constraints for table `favorites`
--
ALTER TABLE `favorites`
  ADD CONSTRAINT `favorites_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `favorites_ibfk_2` FOREIGN KEY (`destination_id`) REFERENCES `destinations` (`destination_id`) ON DELETE CASCADE;

--
-- Constraints for table `messages`
--
ALTER TABLE `messages`
  ADD CONSTRAINT `messages_ibfk_1` FOREIGN KEY (`sender_id`) REFERENCES `users` (`user_id`),
  ADD CONSTRAINT `messages_ibfk_2` FOREIGN KEY (`receiver_id`) REFERENCES `users` (`user_id`),
  ADD CONSTRAINT `messages_ibfk_3` FOREIGN KEY (`destination_id`) REFERENCES `destinations` (`destination_id`),
  ADD CONSTRAINT `messages_ibfk_4` FOREIGN KEY (`parent_message_id`) REFERENCES `messages` (`message_id`);

--
-- Constraints for table `notifications`
--
ALTER TABLE `notifications`
  ADD CONSTRAINT `notifications_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE;

--
-- Constraints for table `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD CONSTRAINT `password_reset_tokens_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE;

--
-- Constraints for table `reviews`
--
ALTER TABLE `reviews`
  ADD CONSTRAINT `reviews_ibfk_1` FOREIGN KEY (`destination_id`) REFERENCES `destinations` (`destination_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `reviews_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`),
  ADD CONSTRAINT `reviews_ibfk_3` FOREIGN KEY (`moderated_by`) REFERENCES `users` (`user_id`);

--
-- Constraints for table `review_images`
--
ALTER TABLE `review_images`
  ADD CONSTRAINT `review_images_ibfk_1` FOREIGN KEY (`review_id`) REFERENCES `reviews` (`review_id`) ON DELETE CASCADE;

--
-- Constraints for table `view_analytics`
--
ALTER TABLE `view_analytics`
  ADD CONSTRAINT `view_analytics_ibfk_1` FOREIGN KEY (`destination_id`) REFERENCES `destinations` (`destination_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `view_analytics_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE SET NULL;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
