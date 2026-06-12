-- Telegram File Sharing Bot Database Schema
-- Version 1.0

SET CHARACTER SET utf8mb4;
SET COLLATION_CONNECTION = utf8mb4_unicode_ci;

-- Configuration Table
CREATE TABLE IF NOT EXISTS `config` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `setting_key` VARCHAR(255) UNIQUE NOT NULL COMMENT 'تنظیمات',
  `setting_value` LONGTEXT COMMENT 'مقدار تنظیمات',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_setting_key` (`setting_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='تنظیمات ربات';

-- Admin Users Table
CREATE TABLE IF NOT EXISTS `admins` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `user_id` BIGINT UNIQUE NOT NULL COMMENT 'شناسه تلگرام مدیر',
  `username` VARCHAR(255) COMMENT 'نام کاربری تلگرام',
  `first_name` VARCHAR(255) COMMENT 'نام',
  `last_name` VARCHAR(255) COMMENT 'نام خانوادگی',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='مدیران ربات';

-- Channels Table
CREATE TABLE IF NOT EXISTS `channels` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `channel_id` BIGINT UNIQUE NOT NULL COMMENT 'شناسه کانال',
  `channel_username` VARCHAR(255) COMMENT 'نام کانال',
  `channel_title` VARCHAR(255) COMMENT 'عنوان کانال',
  `is_active` BOOLEAN DEFAULT TRUE COMMENT 'فعال/غیرفعال',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_channel_id` (`channel_id`),
  INDEX `idx_is_active` (`is_active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='کانال‌های مورد نیاز برای عضویت';

-- Users Table
CREATE TABLE IF NOT EXISTS `users` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `user_id` BIGINT UNIQUE NOT NULL COMMENT 'شناسه تلگرام',
  `username` VARCHAR(255) COMMENT 'نام کاربری',
  `first_name` VARCHAR(255) COMMENT 'نام',
  `last_name` VARCHAR(255) COMMENT 'نام خانوادگی',
  `phone_number` VARCHAR(20) COMMENT 'شماره تلفن',
  `is_banned` BOOLEAN DEFAULT FALSE COMMENT 'وضعیت بن',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_user_id` (`user_id`),
  INDEX `idx_is_banned` (`is_banned`),
  INDEX `idx_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='کاربران ربات';

-- Files Table
CREATE TABLE IF NOT EXISTS `files` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `unique_code` VARCHAR(255) UNIQUE NOT NULL COMMENT 'کد فایل منحصر به فرد',
  `file_id` VARCHAR(255) NOT NULL COMMENT 'شناسه فایل تلگرام',
  `file_type` VARCHAR(50) NOT NULL COMMENT 'نوع فایل',
  `file_name` VARCHAR(500) COMMENT 'نام فایل',
  `file_size` BIGINT COMMENT 'حجم فایل',
  `admin_id` BIGINT NOT NULL COMMENT 'شناسه مدیر آپلودکننده',
  `description` LONGTEXT COMMENT 'توضیحات فایل',
  `message_id_to_admin` INT COMMENT 'شناسه پیام برای مدیر',
  `is_deleted` BOOLEAN DEFAULT FALSE COMMENT 'وضعیت حذف',
  `downloads_count` INT DEFAULT 0 COMMENT 'تعداد دانلودها',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `expires_at` TIMESTAMP NULL COMMENT 'زمان انقضا',
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_unique_code` (`unique_code`),
  INDEX `idx_admin_id` (`admin_id`),
  INDEX `idx_expires_at` (`expires_at`),
  INDEX `idx_is_deleted` (`is_deleted`),
  INDEX `idx_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='فایل‌های اشتراکی';

-- User Channel Membership Table
CREATE TABLE IF NOT EXISTS `user_channel_status` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `user_id` BIGINT NOT NULL COMMENT 'شناسه کاربر',
  `channel_id` BIGINT NOT NULL COMMENT 'شناسه کانال',
  `is_member` BOOLEAN DEFAULT FALSE COMMENT 'وضعیت عضویت',
  `checked_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'آخرین بررسی',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX `idx_user_channel` (`user_id`, `channel_id`),
  INDEX `idx_is_member` (`is_member`),
  UNIQUE KEY `unique_user_channel` (`user_id`, `channel_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='وضعیت عضویت کاربران در کانال‌ها';

-- Download History Table
CREATE TABLE IF NOT EXISTS `download_history` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `user_id` BIGINT NOT NULL COMMENT 'شناسه کاربر',
  `file_id` INT NOT NULL COMMENT 'شناسه فایل',
  `downloaded_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'زمان دانلود',
  INDEX `idx_user_id` (`user_id`),
  INDEX `idx_file_id` (`file_id`),
  INDEX `idx_downloaded_at` (`downloaded_at`),
  FOREIGN KEY (`file_id`) REFERENCES `files`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='سابقه دانلودها';

-- Messages to Delete Table (for auto-deletion)
CREATE TABLE IF NOT EXISTS `messages_to_delete` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `user_id` BIGINT NOT NULL COMMENT 'شناسه کاربر',
  `message_id` INT NOT NULL COMMENT 'شناسه پیام',
  `chat_id` BIGINT NOT NULL COMMENT 'شناسه چت',
  `message_type` VARCHAR(50) NOT NULL COMMENT 'نوع پیام (file/warning)',
  `file_id` INT COMMENT 'شناسه فایل',
  `delete_at` TIMESTAMP NOT NULL COMMENT 'زمان حذف',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `is_deleted` BOOLEAN DEFAULT FALSE COMMENT 'وضعیت حذف',
  INDEX `idx_delete_at` (`delete_at`),
  INDEX `idx_is_deleted` (`is_deleted`),
  INDEX `idx_user_id` (`user_id`),
  INDEX `idx_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='پیام‌های قابل حذف اتوماتیک';

-- Logs Table
CREATE TABLE IF NOT EXISTS `logs` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `user_id` BIGINT COMMENT 'شناسه کاربر',
  `action` VARCHAR(255) NOT NULL COMMENT 'نوع عمل',
  `details` LONGTEXT COMMENT 'جزئیات',
  `ip_address` VARCHAR(45) COMMENT 'آدرس IP',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX `idx_user_id` (`user_id`),
  INDEX `idx_action` (`action`),
  INDEX `idx_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='لاگ فعالیت‌ها';

-- Indexes for Performance Optimization
CREATE INDEX idx_files_admin_created ON files(admin_id, created_at);
CREATE INDEX idx_users_created ON users(created_at);
CREATE INDEX idx_channels_active ON channels(is_active, created_at);
