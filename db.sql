
---


/*M!999999- enable the sandbox mode */
-- MariaDB dump 10.19-11.8.5-MariaDB, for debian-linux-gnu (x86_64)
-- Host: localhost    Database: madifu_saas_db
-- Server version	11.8.5-MariaDB-4 from Debian
-- 
-- Complete Multi-Tenant SaaS Schema with Soft Delete on ALL Tables
-- All PKs use UUID (CHAR(36)) for global uniqueness
-- Created: 2026-02-01
/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*M!100616 SET @OLD_NOTE_VERBOSITY=@@NOTE_VERBOSITY, NOTE_VERBOSITY=0 */;

--
-- Drop existing tables in reverse dependency order
--
DROP TABLE IF EXISTS `webhook_logs`;
DROP TABLE IF EXISTS `wallet_transactions`;
DROP TABLE IF EXISTS `user_points`;
DROP TABLE IF EXISTS `user_kyc`;
DROP TABLE IF EXISTS `user_verifications`;
DROP TABLE IF EXISTS `translations`;
DROP TABLE IF EXISTS `system_logs`;
DROP TABLE IF EXISTS `support_tickets`;
DROP TABLE IF EXISTS `supply_records`;
DROP TABLE IF EXISTS `subscriptions`;
DROP TABLE IF EXISTS `sms_verifications`;
DROP TABLE IF EXISTS `security_events`;
DROP TABLE IF EXISTS `riders`;
DROP TABLE IF EXISTS `restaurants`;
DROP TABLE IF EXISTS `restaurant_subscriptions`;
DROP TABLE IF EXISTS `restaurant_staff`;
DROP TABLE IF EXISTS `restaurant_opening_hours`;
DROP TABLE IF EXISTS `restaurant_ingredients`;
DROP TABLE IF EXISTS `restaurant_category`;
DROP TABLE IF EXISTS `restaurant_categories`;
DROP TABLE IF EXISTS `refund_requests`;
DROP TABLE IF EXISTS `profiles`;
DROP TABLE IF EXISTS `products`;
DROP TABLE IF EXISTS `product_versions`;
DROP TABLE IF EXISTS `product_category`;
DROP TABLE IF EXISTS `product_categories`;
DROP TABLE IF EXISTS `orders`;
DROP TABLE IF EXISTS `order_status_logs`;
DROP TABLE IF EXISTS `order_items`;
DROP TABLE IF EXISTS `order_deliverers`;
DROP TABLE IF EXISTS `offers`;
DROP TABLE IF EXISTS `media`;
DROP TABLE IF EXISTS `message_status`;
DROP TABLE IF EXISTS `invoices`;
DROP TABLE IF EXISTS `ingredients`;
DROP TABLE IF EXISTS `email_verifications`;
DROP TABLE IF EXISTS `device_tokens`;
DROP TABLE IF EXISTS `customer_transactions`;
DROP TABLE IF EXISTS `customers`;
DROP TABLE IF EXISTS `chat_sessions`;
DROP TABLE IF EXISTS `chat_members`;
DROP TABLE IF EXISTS `baskets`;
DROP TABLE IF EXISTS `analytics_snapshots`;
DROP TABLE IF EXISTS `account_balance`;
DROP TABLE IF EXISTS `users`;

-- IPSAS Accounting
DROP TABLE IF EXISTS `financial_audit_logs`;
DROP TABLE IF EXISTS `je_lines`;
DROP TABLE IF EXISTS `journal_entries`;
DROP TABLE IF EXISTS `accounts`;

-- Accommodation
DROP TABLE IF EXISTS `room_bookings`;
DROP TABLE IF EXISTS `rooms`;
DROP TABLE IF EXISTS `floors`;
DROP TABLE IF EXISTS `buildings`;

-- HR & Staff Management
DROP TABLE IF EXISTS `staff_training_attendees`;
DROP TABLE IF EXISTS `staff_training`;
DROP TABLE IF EXISTS `staff_leave_requests`;
DROP TABLE IF EXISTS `staff_leave_balances`;
DROP TABLE IF EXISTS `staff_leave_types`;
DROP TABLE IF EXISTS `staff_attendance`;
DROP TABLE IF EXISTS `staff_contracts`;
DROP TABLE IF EXISTS `staff`;
DROP TABLE IF EXISTS `staff_positions`;
DROP TABLE IF EXISTS `staff_departments`;

-- Payroll
DROP TABLE IF EXISTS `payroll_payments`;
DROP TABLE IF EXISTS `payroll_record_components`;
DROP TABLE IF EXISTS `payroll_records`;
DROP TABLE IF EXISTS `staff_payroll_components`;
DROP TABLE IF EXISTS `payroll_components`;
DROP TABLE IF EXISTS `payroll_periods`;

-- Expenditure
DROP TABLE IF EXISTS `expenditures`;
DROP TABLE IF EXISTS `expenditure_categories`;

-- POS System
DROP TABLE IF EXISTS `pos_settings`;
DROP TABLE IF EXISTS `pos_cash_drawer`;
DROP TABLE IF EXISTS `pos_receipt_items`;
DROP TABLE IF EXISTS `pos_receipts`;
DROP TABLE IF EXISTS `pos_sessions`;
DROP TABLE IF EXISTS `pos_terminals`;

-- Multi-tenancy Core
DROP TABLE IF EXISTS `tenants`;

-- ========================================
-- CORE INFRASTRUCTURE
-- ========================================

--
-- Table structure for table `tenants`
--
CREATE TABLE `tenants` (
  `id` CHAR(36) NOT NULL,
  `name` VARCHAR(255) NOT NULL,
  `subdomain` VARCHAR(100) NOT NULL,
  `description` TEXT DEFAULT NULL,
  `email` VARCHAR(255) DEFAULT NULL,
  `phone` VARCHAR(20) DEFAULT NULL,
  `address` TEXT DEFAULT NULL,
  `logo_url` TEXT DEFAULT NULL,
  `ipsas_compliant` BOOLEAN DEFAULT FALSE,
  `currency` ENUM('KES','USD','EUR','UGX','TZS') DEFAULT 'KES',
  `timezone` VARCHAR(50) DEFAULT 'Africa/Nairobi',
  `status` ENUM('active','suspended','inactive') DEFAULT 'active',
  `subscription_tier` ENUM('free','basic','pro','enterprise') DEFAULT 'free',
  `max_users` INT DEFAULT 100,
  `max_restaurants` INT DEFAULT 10,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_subdomain` (`subdomain`),
  UNIQUE KEY `uk_email` (`email`),
  KEY `idx_status` (`status`),
  KEY `idx_subscription_tier` (`subscription_tier`),
  KEY `idx_is_deleted` (`is_deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- USER MANAGEMENT
-- ========================================

--
-- Table structure for table `users`
--
CREATE TABLE `users` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `email` VARCHAR(255) NOT NULL,
  `otp` VARCHAR(6) DEFAULT NULL,
  `is_verified` TINYINT(1) DEFAULT 0,
  `last_seen` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `last_login` TIMESTAMP NULL DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  `location` POINT DEFAULT NULL,
  `role` ENUM('user','restaurant','admin','deliverer','accountant','accommodation_manager','hr_manager','pos_cashier') DEFAULT 'user',
  `language` VARCHAR(10) DEFAULT 'en',
  `score` INT DEFAULT 0,
  `level` INT DEFAULT 1,
  `settings` LONGTEXT CHARACTER SET utf8mb4 COLLATE=utf8mb4_bin DEFAULT NULL CHECK (JSON_VALID(`settings`)),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_email` (`tenant_id`, `email`),
  KEY `idx_email` (`email`),
  KEY `idx_role` (`role`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_users_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `profiles`
--
CREATE TABLE `profiles` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `user_id` CHAR(36) NOT NULL,
  `name` VARCHAR(255) NOT NULL,
  `avatar` TEXT DEFAULT NULL,
  `phone` VARCHAR(20) DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_id` (`user_id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_profiles_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_profiles_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `account_balance`
--
CREATE TABLE `account_balance` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `user_id` CHAR(36) NOT NULL,
  `balance` DECIMAL(18,2) DEFAULT 0.00,
  `currency` ENUM('KES','USD','EUR','UGX','TZS') DEFAULT 'KES',
  `last_recharged` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_user` (`tenant_id`, `user_id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_account_balance_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_account_balance_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `device_tokens`
--
CREATE TABLE `device_tokens` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `user_id` CHAR(36) NOT NULL,
  `token` TEXT NOT NULL,
  `platform` ENUM('android','ios','web') DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_platform` (`platform`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_device_tokens_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_device_tokens_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `email_verifications`
--
CREATE TABLE `email_verifications` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `user_id` CHAR(36) NOT NULL,
  `email` VARCHAR(255) NOT NULL,
  `token` VARCHAR(255) NOT NULL,
  `verified` TINYINT(1) DEFAULT 0,
  `expires_at` TIMESTAMP NULL DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_token` (`token`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_email_verifications_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_email_verifications_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `sms_verifications`
--
CREATE TABLE `sms_verifications` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `user_id` CHAR(36) NOT NULL,
  `phone` VARCHAR(20) NOT NULL,
  `token` VARCHAR(255) NOT NULL,
  `verified` TINYINT(1) DEFAULT 0,
  `expires_at` TIMESTAMP NULL DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_token` (`token`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_sms_verifications_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_sms_verifications_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `user_points`
--
CREATE TABLE `user_points` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `user_id` CHAR(36) NOT NULL,
  `activity_type` ENUM('order','review','referral','login_streak','accommodation_booking') NOT NULL,
  `points` INT NOT NULL,
  `related_id` CHAR(36) DEFAULT NULL,
  `expires_at` TIMESTAMP NULL DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_activity_type` (`activity_type`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_user_points_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_user_points_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `wallet_transactions`
--
CREATE TABLE `wallet_transactions` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `user_id` CHAR(36) NOT NULL,
  `type` ENUM('deposit','payment','refund','withdrawal','transfer','bonus') NOT NULL,
  `amount` DECIMAL(18,2) NOT NULL,
  `reference` VARCHAR(100) DEFAULT NULL,
  `status` ENUM('success','failed','pending','reversed') DEFAULT 'pending',
  `description` TEXT DEFAULT NULL,
  `related_to` ENUM('order','subscription','recharge','accommodation','transfer','service') DEFAULT NULL,
  `related_id` CHAR(36) DEFAULT NULL,
  `transaction_fee` DECIMAL(10,2) DEFAULT 0.00,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_type` (`type`),
  KEY `idx_status` (`status`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_created_at` (`created_at`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_wallet_transactions_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_wallet_transactions_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `user_kyc`
--
CREATE TABLE `user_kyc` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `user_id` CHAR(36) NOT NULL,
  `kyc_level` ENUM('basic','intermediate','advanced') DEFAULT 'basic',
  `kyc_status` ENUM('incomplete','pending','approved','rejected') DEFAULT 'incomplete',
  `first_name` VARCHAR(100) DEFAULT NULL,
  `last_name` VARCHAR(100) DEFAULT NULL,
  `date_of_birth` DATE DEFAULT NULL,
  `nationality` VARCHAR(100) DEFAULT 'Kenyan',
  `id_type` ENUM('national_id','passport','drivers_license') DEFAULT NULL,
  `id_number` VARCHAR(50) DEFAULT NULL,
  `id_document_url` TEXT DEFAULT NULL,
  `selfie_url` TEXT DEFAULT NULL,
  `proof_of_address_url` TEXT DEFAULT NULL,
  `approved_by` CHAR(36) DEFAULT NULL,
  `approved_at` TIMESTAMP NULL DEFAULT NULL,
  `rejected_by` CHAR(36) DEFAULT NULL,
  `rejected_at` TIMESTAMP NULL DEFAULT NULL,
  `rejection_reason` TEXT DEFAULT NULL,
  `risk_rating` ENUM('low','medium','high') DEFAULT 'low',
  `notes` TEXT DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_id` (`user_id`),
  KEY `idx_kyc_status` (`kyc_status`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_user_kyc_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_user_kyc_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_user_kyc_approved_by` FOREIGN KEY (`approved_by`) REFERENCES `users`(`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_user_kyc_rejected_by` FOREIGN KEY (`rejected_by`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `user_verifications`
--
CREATE TABLE `user_verifications` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `user_id` CHAR(36) NOT NULL,
  `verification_type` ENUM('id_card','passport','drivers_license','business_registration','kra_pin','nhif','nssf') DEFAULT 'id_card',
  `verification_status` ENUM('pending','verified','rejected') DEFAULT 'pending',
  `document_url` TEXT NOT NULL,
  `document_number` VARCHAR(100) DEFAULT NULL,
  `expiry_date` DATE DEFAULT NULL,
  `verified_by` CHAR(36) DEFAULT NULL,
  `verified_at` TIMESTAMP NULL DEFAULT NULL,
  `rejection_reason` TEXT DEFAULT NULL,
  `notes` TEXT DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_verification_type` (`verification_type`),
  KEY `idx_verification_status` (`verification_status`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_user_verifications_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_user_verifications_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_user_verifications_verified_by` FOREIGN KEY (`verified_by`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- SECURITY & LOGGING
-- ========================================

--
-- Table structure for table `security_events`
--
CREATE TABLE `security_events` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `user_id` CHAR(36) NOT NULL,
  `event_type` ENUM('login_attempt','failed_login','password_reset','account_lockout','suspicious_activity','2fa_enabled','2fa_disabled') DEFAULT NULL,
  `ip_address` VARCHAR(45) DEFAULT NULL,
  `user_agent` TEXT DEFAULT NULL,
  `details` TEXT DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_event_type` (`event_type`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_created_at` (`created_at`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_security_events_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_security_events_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `system_logs`
--
CREATE TABLE `system_logs` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `user_id` CHAR(36) DEFAULT NULL,
  `action` TEXT DEFAULT NULL,
  `ip_address` VARCHAR(45) DEFAULT NULL,
  `user_agent` TEXT DEFAULT NULL,
  `table_affected` VARCHAR(50) DEFAULT NULL,
  `record_id` CHAR(36) DEFAULT NULL,
  `details` TEXT DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_table_affected` (`table_affected`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_created_at` (`created_at`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_system_logs_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_system_logs_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `webhook_logs`
--
CREATE TABLE `webhook_logs` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `service` ENUM('mpesa','email','sms','payment_gateway','stripe','paypal') DEFAULT NULL,
  `event_type` VARCHAR(50) DEFAULT NULL,
  `payload` LONGTEXT DEFAULT NULL,
  `response` LONGTEXT DEFAULT NULL,
  `status_code` INT DEFAULT NULL,
  `success` TINYINT(1) DEFAULT NULL,
  `retry_count` INT DEFAULT 0,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_service` (`service`),
  KEY `idx_event_type` (`event_type`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_success` (`success`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_webhook_logs_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- CHAT & COMMUNICATION
-- ========================================

--
-- Table structure for table `chat_sessions`
--
CREATE TABLE `chat_sessions` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `title` VARCHAR(100) DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_chat_sessions_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `chat_members`
--
CREATE TABLE `chat_members` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `user_id` CHAR(36) DEFAULT NULL,
  `session_id` VARCHAR(100) NOT NULL,
  `typing` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_session_id` (`session_id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_chat_members_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_chat_members_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `message_status`
--
CREATE TABLE `message_status` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `message_id` CHAR(36) DEFAULT NULL,
  `user_id` CHAR(36) DEFAULT NULL,
  `status` ENUM('sent','delivered','read') DEFAULT NULL,
  `read_at` TIMESTAMP NULL DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_message_id` (`message_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_message_status_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_message_status_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- RESTAURANT MANAGEMENT
-- ========================================

--
-- Table structure for table `restaurant_categories`
--
CREATE TABLE `restaurant_categories` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `name` VARCHAR(100) NOT NULL,
  `description` TEXT DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_name` (`tenant_id`, `name`),
  KEY `idx_name` (`name`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_restaurant_categories_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `restaurants`
--
CREATE TABLE `restaurants` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `user_id` CHAR(36) NOT NULL,
  `name` VARCHAR(255) NOT NULL,
  `email` VARCHAR(255) NOT NULL,
  `phone` VARCHAR(20) DEFAULT NULL,
  `website` TEXT DEFAULT NULL,
  `avatar` TEXT DEFAULT NULL,
  `location` POINT NOT NULL,
  `description` TEXT DEFAULT NULL,
  `rating` DECIMAL(3,1) DEFAULT 0.0,
  `total_reviews` INT DEFAULT 0,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  `delivery_radius` DECIMAL(10,2) DEFAULT 5.00,
  `delivery_area` GEOMETRY DEFAULT NULL COMMENT '(SRID 4326) Polygon',
  `settings` LONGTEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (JSON_VALID(`settings`)),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_email` (`tenant_id`, `email`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  KEY `idx_rating` (`rating`),
  SPATIAL KEY `idx_location` (`location`),
  SPATIAL KEY `idx_delivery_zone` (`delivery_area`),
  FULLTEXT KEY `name` (`name`, `description`),
  CONSTRAINT `fk_restaurants_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_restaurants_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `restaurant_category`
--
CREATE TABLE `restaurant_category` (
  `restaurant_id` CHAR(36) NOT NULL,
  `category_id` CHAR(36) NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`restaurant_id`, `category_id`),
  KEY `idx_restaurant_id` (`restaurant_id`),
  KEY `idx_category_id` (`category_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_restaurant_category_restaurant` FOREIGN KEY (`restaurant_id`) REFERENCES `restaurants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_restaurant_category_category` FOREIGN KEY (`category_id`) REFERENCES `restaurant_categories`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `restaurant_staff`
--
CREATE TABLE `restaurant_staff` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `restaurant_id` CHAR(36) NOT NULL,
  `name` VARCHAR(100) NOT NULL,
  `email` VARCHAR(255) NOT NULL,
  `phone` VARCHAR(20) DEFAULT NULL,
  `role` ENUM('cashier','chef','manager','waiter','admin') DEFAULT 'cashier',
  `password` VARCHAR(255) NOT NULL,
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_email` (`tenant_id`, `email`),
  KEY `idx_restaurant_id` (`restaurant_id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_restaurant_staff_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_restaurant_staff_restaurant` FOREIGN KEY (`restaurant_id`) REFERENCES `restaurants`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `restaurant_opening_hours`
--
CREATE TABLE `restaurant_opening_hours` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `restaurant_id` CHAR(36) NOT NULL,
  `day_of_week` ENUM('Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday') DEFAULT NULL,
  `open_time` TIME DEFAULT NULL,
  `close_time` TIME DEFAULT NULL,
  `is_closed` TINYINT(1) DEFAULT 0,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_restaurant_id` (`restaurant_id`),
  KEY `idx_day_of_week` (`day_of_week`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_restaurant_opening_hours_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_restaurant_opening_hours_restaurant` FOREIGN KEY (`restaurant_id`) REFERENCES `restaurants`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `subscriptions`
--
CREATE TABLE `subscriptions` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `name` VARCHAR(100) NOT NULL,
  `description` TEXT DEFAULT NULL,
  `cost` DECIMAL(18,2) NOT NULL,
  `duration_days` INT NOT NULL,
  `max_products` INT DEFAULT 0,
  `max_staff` INT DEFAULT 1,
  `max_users` INT DEFAULT 100,
  `features` LONGTEXT CHARACTER SET utf8mb4 COLLATE=utf8mb4_bin DEFAULT NULL CHECK (JSON_VALID(`features`)),
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_name` (`name`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_subscriptions_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `restaurant_subscriptions`
--
CREATE TABLE `restaurant_subscriptions` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `restaurant_id` CHAR(36) NOT NULL,
  `subscription_id` CHAR(36) NOT NULL,
  `start_date` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `expiry_date` TIMESTAMP NULL DEFAULT NULL,
  `status` ENUM('active','expired','trial','cancelled') DEFAULT 'trial',
  `auto_renew` TINYINT(1) DEFAULT 0,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_restaurant_id` (`restaurant_id`),
  KEY `idx_subscription_id` (`subscription_id`),
  KEY `idx_status` (`status`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_restaurant_subscriptions_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_restaurant_subscriptions_restaurant` FOREIGN KEY (`restaurant_id`) REFERENCES `restaurants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_restaurant_subscriptions_subscription` FOREIGN KEY (`subscription_id`) REFERENCES `subscriptions`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `riders`
--
CREATE TABLE `riders` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `user_id` CHAR(36) NOT NULL,
  `name` VARCHAR(255) NOT NULL,
  `email` VARCHAR(255) NOT NULL,
  `phone` VARCHAR(20) DEFAULT NULL,
  `last_seen` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `current_location` POINT DEFAULT NULL,
  `vehicle_type` ENUM('bike','motorcycle','car','van','bicycle') DEFAULT NULL,
  `avatar` TEXT DEFAULT NULL,
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  `settings` LONGTEXT CHARACTER SET utf8mb4 COLLATE=utf8mb4_bin DEFAULT NULL CHECK (JSON_VALID(`settings`)),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_id` (`user_id`),
  UNIQUE KEY `uk_tenant_email` (`tenant_id`, `email`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_vehicle_type` (`vehicle_type`),
  KEY `idx_is_active` (`is_active`),
  KEY `idx_is_deleted` (`is_deleted`),
  SPATIAL KEY `idx_current_location` (`current_location`),
  CONSTRAINT `fk_riders_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_riders_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- PRODUCT & INVENTORY MANAGEMENT
-- ========================================

--
-- Table structure for table `product_categories`
--
CREATE TABLE `product_categories` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `name` VARCHAR(100) NOT NULL,
  `description` TEXT DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_name` (`tenant_id`, `name`),
  KEY `idx_name` (`name`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_product_categories_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `products`
--
CREATE TABLE `products` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `restaurant_id` CHAR(36) NOT NULL,
  `name` VARCHAR(255) NOT NULL,
  `description` TEXT DEFAULT NULL,
  `price` DECIMAL(18,2) NOT NULL,
  `offer` DECIMAL(10,2) DEFAULT NULL,
  `quantity_available` INT DEFAULT 0,
  `flash_sale` TINYINT(1) DEFAULT 0,
  `is_available` TINYINT(1) DEFAULT 1,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_restaurant_id` (`restaurant_id`),
  KEY `idx_price` (`price`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  FULLTEXT KEY `name` (`name`, `description`),
  CONSTRAINT `fk_products_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_products_restaurant` FOREIGN KEY (`restaurant_id`) REFERENCES `restaurants`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `product_category`
--
CREATE TABLE `product_category` (
  `product_id` CHAR(36) NOT NULL,
  `category_id` CHAR(36) NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`product_id`, `category_id`),
  KEY `idx_product_id` (`product_id`),
  KEY `idx_category_id` (`category_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_product_category_product` FOREIGN KEY (`product_id`) REFERENCES `products`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_product_category_category` FOREIGN KEY (`category_id`) REFERENCES `product_categories`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `product_versions`
--
CREATE TABLE `product_versions` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `product_id` CHAR(36) NOT NULL,
  `name` VARCHAR(255) NOT NULL,
  `description` TEXT DEFAULT NULL,
  `price` DECIMAL(18,2) NOT NULL,
  `offer` DECIMAL(10,2) DEFAULT NULL,
  `quantity_available` INT DEFAULT 0,
  `is_available` TINYINT(1) DEFAULT 1,
  `version_number` INT NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_product_id` (`product_id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_product_versions_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_product_versions_product` FOREIGN KEY (`product_id`) REFERENCES `products`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `ingredients`
--
CREATE TABLE `ingredients` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `name` VARCHAR(100) NOT NULL,
  `unit` ENUM('kg','g','L','ml','pcs') NOT NULL,
  `description` TEXT DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_name` (`tenant_id`, `name`),
  KEY `idx_name` (`name`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_ingredients_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `restaurant_ingredients`
--
CREATE TABLE `restaurant_ingredients` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `restaurant_id` CHAR(36) NOT NULL,
  `ingredient_id` CHAR(36) NOT NULL,
  `quantity` DECIMAL(10,2) NOT NULL,
  `expiry_date` DATE DEFAULT NULL,
  `batch_number` VARCHAR(100) DEFAULT NULL,
  `low_stock_alert_threshold` DECIMAL(10,2) DEFAULT NULL,
  `last_restocked` DATE DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_restaurant_id` (`restaurant_id`),
  KEY `idx_ingredient_id` (`ingredient_id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_restaurant_ingredients_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_restaurant_ingredients_restaurant` FOREIGN KEY (`restaurant_id`) REFERENCES `restaurants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_restaurant_ingredients_ingredient` FOREIGN KEY (`ingredient_id`) REFERENCES `ingredients`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `supply_records`
--
CREATE TABLE `supply_records` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `restaurant_id` CHAR(36) NOT NULL,
  `ingredient_id` CHAR(36) NOT NULL,
  `quantity_supplied` DECIMAL(10,2) NOT NULL,
  `supplier_name` VARCHAR(255) DEFAULT NULL,
  `cost_per_unit` DECIMAL(10,2) DEFAULT NULL,
  `total_cost` DECIMAL(18,2) DEFAULT NULL,
  `invoice_number` VARCHAR(100) DEFAULT NULL,
  `supplied_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_restaurant_id` (`restaurant_id`),
  KEY `idx_ingredient_id` (`ingredient_id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_supply_records_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_supply_records_restaurant` FOREIGN KEY (`restaurant_id`) REFERENCES `restaurants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_supply_records_ingredient` FOREIGN KEY (`ingredient_id`) REFERENCES `ingredients`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- ORDER MANAGEMENT
-- ========================================

--
-- Table structure for table `orders`
--
CREATE TABLE `orders` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `user_id` CHAR(36) NOT NULL,
  `restaurant_id` CHAR(36) NOT NULL,
  `total_price` DECIMAL(18,2) NOT NULL,
  `delivery_fee` DECIMAL(10,2) DEFAULT 0.00,
  `discount` DECIMAL(10,2) DEFAULT 0.00,
  `payment_method` ENUM('wallet','mpesa','card','cash') DEFAULT 'wallet',
  `payment_status` ENUM('pending','paid','failed','refunded','partially_refunded') DEFAULT 'pending',
  `order_status` ENUM('created','accepted','preparing','ready','picked_up','en_route','delivered','cancelled') DEFAULT 'created',
  `address` TEXT DEFAULT NULL,
  `delivery_location` POINT DEFAULT NULL,
  `delivered_at` TIMESTAMP NULL DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_restaurant_id` (`restaurant_id`),
  KEY `idx_status` (`order_status`),
  KEY `idx_payment_status` (`payment_status`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_created_at` (`created_at`),
  KEY `idx_is_deleted` (`is_deleted`),
  SPATIAL KEY `idx_delivery_location` (`delivery_location`),
  CONSTRAINT `fk_orders_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_orders_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_orders_restaurant` FOREIGN KEY (`restaurant_id`) REFERENCES `restaurants`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `order_items`
--
CREATE TABLE `order_items` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `order_id` CHAR(36) NOT NULL,
  `product_id` CHAR(36) NOT NULL,
  `product_version_id` CHAR(36) DEFAULT NULL,
  `quantity` INT NOT NULL,
  `price` DECIMAL(18,2) NOT NULL,
  `subtotal` DECIMAL(18,2) NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_order_id` (`order_id`),
  KEY `idx_product_id` (`product_id`),
  KEY `idx_product_version_id` (`product_version_id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_order_items_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_order_items_order` FOREIGN KEY (`order_id`) REFERENCES `orders`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_order_items_product` FOREIGN KEY (`product_id`) REFERENCES `products`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_order_items_product_version` FOREIGN KEY (`product_version_id`) REFERENCES `product_versions`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `order_status_logs`
--
CREATE TABLE `order_status_logs` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `order_id` CHAR(36) NOT NULL,
  `status` ENUM('created','accepted','preparing','ready','picked_up','en_route','delivered','cancelled') NOT NULL,
  `changed_by` CHAR(36) DEFAULT NULL,
  `role` ENUM('admin','restaurant','deliverer','user') DEFAULT NULL,
  `timestamp` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_order_id` (`order_id`),
  KEY `idx_status` (`status`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_order_status_logs_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_order_status_logs_order` FOREIGN KEY (`order_id`) REFERENCES `orders`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_order_status_logs_changed_by` FOREIGN KEY (`changed_by`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `order_deliverers`
--
CREATE TABLE `order_deliverers` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `order_id` CHAR(36) NOT NULL,
  `deliverer_id` CHAR(36) NOT NULL,
  `assigned_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `picked_up` TINYINT(1) DEFAULT 0,
  `delivered` TINYINT(1) DEFAULT 0,
  `delivered_at` TIMESTAMP NULL DEFAULT NULL,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_order_id` (`order_id`),
  KEY `idx_deliverer_id` (`deliverer_id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_order_deliverers_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_order_deliverers_order` FOREIGN KEY (`order_id`) REFERENCES `orders`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_order_deliverers_deliverer` FOREIGN KEY (`deliverer_id`) REFERENCES `riders`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `baskets`
--
CREATE TABLE `baskets` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `user_id` CHAR(36) NOT NULL,
  `product_id` CHAR(36) NOT NULL,
  `quantity` INT NOT NULL DEFAULT 1,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_product_id` (`product_id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_baskets_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_baskets_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_baskets_product` FOREIGN KEY (`product_id`) REFERENCES `products`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `offers`
--
CREATE TABLE `offers` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `restaurant_id` CHAR(36) NOT NULL,
  `name` VARCHAR(100) NOT NULL,
  `description` TEXT DEFAULT NULL,
  `discount_type` ENUM('fixed','percentage') NOT NULL,
  `amount_or_percent` DECIMAL(10,2) NOT NULL,
  `valid_from` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `valid_to` TIMESTAMP NULL DEFAULT NULL,
  `min_order_amount` DECIMAL(10,2) DEFAULT NULL,
  `applies_to` ENUM('all_restaurants','specific_restaurant') DEFAULT 'specific_restaurant',
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_restaurant_id` (`restaurant_id`),
  KEY `idx_validity` (`valid_from`, `valid_to`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_offers_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_offers_restaurant` FOREIGN KEY (`restaurant_id`) REFERENCES `restaurants`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `refund_requests`
--
CREATE TABLE `refund_requests` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `user_id` CHAR(36) NOT NULL,
  `order_id` CHAR(36) NOT NULL,
  `amount` DECIMAL(18,2) NOT NULL,
  `reason` TEXT DEFAULT NULL,
  `status` ENUM('pending','approved','rejected','processed') DEFAULT 'pending',
  `processed_by` CHAR(36) DEFAULT NULL,
  `processed_at` TIMESTAMP NULL DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_order_id` (`order_id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_status` (`status`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_refund_requests_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_refund_requests_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_refund_requests_order` FOREIGN KEY (`order_id`) REFERENCES `orders`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_refund_requests_processed_by` FOREIGN KEY (`processed_by`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- INVOICING & BILLING
-- ========================================

--
-- Table structure for table `invoices`
--
CREATE TABLE `invoices` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `user_id` CHAR(36) NOT NULL,
  `title` VARCHAR(255) DEFAULT NULL,
  `amount` DECIMAL(18,2) DEFAULT NULL,
  `type` ENUM('subscription','order','refund','top_up','accommodation','service') DEFAULT NULL,
  `reference_id` CHAR(36) DEFAULT NULL,
  `status` ENUM('paid','pending','cancelled','overdue') DEFAULT NULL,
  `pdf_url` TEXT DEFAULT NULL,
  `due_date` DATE DEFAULT NULL,
  `paid_at` TIMESTAMP NULL DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_type` (`type`),
  KEY `idx_status` (`status`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_reference_id` (`reference_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_invoices_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_invoices_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- ANALYTICS
-- ========================================

--
-- Table structure for table `analytics_snapshots`
--
CREATE TABLE `analytics_snapshots` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `snapshot_type` ENUM('orders','users','earnings','revenue','expenses') DEFAULT NULL,
  `value` DECIMAL(18,2) DEFAULT NULL,
  `restaurant_id` CHAR(36) DEFAULT NULL,
  `captured_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `period_start` DATE DEFAULT NULL,
  `period_end` DATE DEFAULT NULL,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_snapshot_type` (`snapshot_type`),
  KEY `idx_restaurant_id` (`restaurant_id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_captured_at` (`captured_at`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_analytics_snapshots_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_analytics_snapshots_restaurant` FOREIGN KEY (`restaurant_id`) REFERENCES `restaurants`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- MEDIA MANAGEMENT
-- ========================================

--
-- Table structure for table `media`
--
CREATE TABLE `media` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `model_type` ENUM('Product','Restaurant','Review','Room','Building','User','Staff') NOT NULL,
  `model_id` CHAR(36) NOT NULL,
  `type` ENUM('image','video') NOT NULL,
  `url` TEXT NOT NULL,
  `is_primary` TINYINT(1) DEFAULT 0,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_model` (`model_type`, `model_id`),
  KEY `idx_type` (`type`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_media_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- TRANSLATIONS
-- ========================================

--
-- Table structure for table `translations`
--
CREATE TABLE `translations` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `model_type` ENUM('faq','product','restaurant','category','room','building','staff') NOT NULL,
  `model_id` CHAR(36) NOT NULL,
  `language_code` VARCHAR(10) NOT NULL,
  `field_name` VARCHAR(50) NOT NULL,
  `translated_text` TEXT NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_model_language` (`model_type`, `model_id`, `language_code`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_translations_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- SUPPORT & TICKETING
-- ========================================

--
-- Table structure for table `support_tickets`
--
CREATE TABLE `support_tickets` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `user_id` CHAR(36) NOT NULL,
  `subject` VARCHAR(255) DEFAULT NULL,
  `message` TEXT DEFAULT NULL,
  `status` ENUM('open','closed','resolved','pending') DEFAULT 'open',
  `priority` ENUM('low','medium','high','urgent') DEFAULT 'medium',
  `assigned_to` CHAR(36) DEFAULT NULL,
  `resolved_at` TIMESTAMP NULL DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_status` (`status`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_priority` (`priority`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_support_tickets_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_support_tickets_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_support_tickets_assigned_to` FOREIGN KEY (`assigned_to`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- IPSAS ACCOUNTING MODULE
-- ========================================

--
-- Table structure for table `accounts` (Chart of Accounts)
--
CREATE TABLE `accounts` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `code` VARCHAR(20) NOT NULL,
  `name` VARCHAR(255) NOT NULL,
  `type` ENUM('Asset','Liability','Equity','Revenue','Expense','ContraAsset','ContraRevenue') NOT NULL,
  `ipsas_category` VARCHAR(100) DEFAULT NULL COMMENT 'e.g., IPSAS 17: Property, Plant & Equipment',
  `parent_id` CHAR(36) DEFAULT NULL,
  `is_active` TINYINT(1) DEFAULT 1,
  `is_system` TINYINT(1) DEFAULT 0 COMMENT 'System accounts cannot be deleted',
  `description` TEXT DEFAULT NULL,
  `normal_balance` ENUM('debit','credit') NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_code` (`tenant_id`, `code`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_type` (`type`),
  KEY `idx_parent_id` (`parent_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_accounts_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_accounts_parent` FOREIGN KEY (`parent_id`) REFERENCES `accounts`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `journal_entries`
--
CREATE TABLE `journal_entries` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `je_number` VARCHAR(50) NOT NULL,
  `transaction_date` DATE NOT NULL,
  `posting_date` TIMESTAMP NULL DEFAULT NULL,
  `description` TEXT,
  `reference_type` ENUM('order','invoice','subscription','accommodation','manual','adjustment') DEFAULT NULL,
  `reference_id` CHAR(36) DEFAULT NULL,
  `status` ENUM('draft','posted','reversed','voided') DEFAULT 'draft',
  `created_by` CHAR(36) NOT NULL,
  `approved_by` CHAR(36) DEFAULT NULL,
  `posted_at` TIMESTAMP NULL DEFAULT NULL,
  `reversed_at` TIMESTAMP NULL DEFAULT NULL,
  `reversed_by` CHAR(36) DEFAULT NULL,
  `reversal_reason` TEXT DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_je_number` (`tenant_id`, `je_number`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_transaction_date` (`transaction_date`),
  KEY `idx_status` (`status`),
  KEY `idx_reference` (`reference_type`, `reference_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_journal_entries_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_journal_entries_created_by` FOREIGN KEY (`created_by`) REFERENCES `users`(`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_journal_entries_approved_by` FOREIGN KEY (`approved_by`) REFERENCES `users`(`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_journal_entries_reversed_by` FOREIGN KEY (`reversed_by`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `je_lines`
--
CREATE TABLE `je_lines` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `je_id` CHAR(36) NOT NULL,
  `account_id` CHAR(36) NOT NULL,
  `debit` DECIMAL(18,2) DEFAULT 0,
  `credit` DECIMAL(18,2) DEFAULT 0,
  `description` TEXT,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_je_id` (`je_id`),
  KEY `idx_account_id` (`account_id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_je_lines_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_je_lines_je` FOREIGN KEY (`je_id`) REFERENCES `journal_entries`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_je_lines_account` FOREIGN KEY (`account_id`) REFERENCES `accounts`(`id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_je_lines_debit_credit` CHECK ((`debit` > 0 AND `credit` = 0) OR (`debit` = 0 AND `credit` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `financial_audit_logs`
--
CREATE TABLE `financial_audit_logs` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `table_name` VARCHAR(50) NOT NULL,
  `record_id` CHAR(36) NOT NULL,
  `action` ENUM('CREATE','UPDATE','DELETE','REVERSE','APPROVE','POST') NOT NULL,
  `action_description` TEXT DEFAULT NULL,
  `old_values` LONGTEXT DEFAULT NULL,
  `new_values` LONGTEXT DEFAULT NULL,
  `performed_by` CHAR(36) NOT NULL,
  `performed_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `ip_address` VARCHAR(45) DEFAULT NULL,
  `user_agent` TEXT DEFAULT NULL,
  `transaction_id` CHAR(36) DEFAULT NULL COMMENT 'Links to journal_entries.id if applicable',
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_table_record` (`table_name`, `record_id`),
  KEY `idx_action` (`action`),
  KEY `idx_performed_at` (`performed_at`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_financial_audit_logs_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_financial_audit_logs_performed_by` FOREIGN KEY (`performed_by`) REFERENCES `users`(`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPRESSED;

-- ========================================
-- ACCOMMODATION MANAGEMENT MODULE
-- ========================================

--
-- Table structure for table `buildings`
--
CREATE TABLE `buildings` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `name` VARCHAR(255) NOT NULL,
  `code` VARCHAR(50) DEFAULT NULL,
  `address` TEXT,
  `location` POINT DEFAULT NULL,
  `description` TEXT DEFAULT NULL,
  `total_floors` INT DEFAULT 1,
  `total_rooms` INT DEFAULT 0,
  `building_type` ENUM('hostel','hotel','dormitory','apartment','office') DEFAULT 'hostel',
  `status` ENUM('active','maintenance','closed') DEFAULT 'active',
  `asset_value` DECIMAL(18,2) DEFAULT 0 COMMENT 'For IPSAS fixed asset accounting',
  `acquisition_date` DATE DEFAULT NULL,
  `depreciation_rate` DECIMAL(5,2) DEFAULT 0 COMMENT 'Annual depreciation %',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_building_type` (`building_type`),
  KEY `idx_status` (`status`),
  KEY `idx_is_deleted` (`is_deleted`),
  SPATIAL KEY `idx_location` (`location`),
  CONSTRAINT `fk_buildings_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `floors`
--
CREATE TABLE `floors` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `building_id` CHAR(36) NOT NULL,
  `name` VARCHAR(50) NOT NULL,
  `floor_number` INT NOT NULL,
  `description` TEXT DEFAULT NULL,
  `total_rooms` INT DEFAULT 0,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_building_id` (`building_id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_floor_number` (`floor_number`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_floors_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_floors_building` FOREIGN KEY (`building_id`) REFERENCES `buildings`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `rooms`
--
CREATE TABLE `rooms` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `building_id` CHAR(36) NOT NULL,
  `floor_id` CHAR(36) NOT NULL,
  `room_number` VARCHAR(20) NOT NULL,
  `name` VARCHAR(100) DEFAULT NULL,
  `type` ENUM('Single','Double','Triple','Dormitory','Suite','Executive','Presidential') NOT NULL,
  `capacity` INT DEFAULT 1,
  `status` ENUM('Available','Occupied','Maintenance','Blocked','Cleaning') DEFAULT 'Available',
  `price_per_night` DECIMAL(18,2) DEFAULT 0,
  `description` TEXT DEFAULT NULL,
  `amenities` LONGTEXT CHARACTER SET utf8mb4 COLLATE=utf8mb4_bin DEFAULT NULL CHECK (JSON_VALID(`amenities`)),
  `asset_value` DECIMAL(18,2) DEFAULT 0 COMMENT 'For IPSAS fixed asset tracking',
  `depreciation_rate` DECIMAL(5,2) DEFAULT 0,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_building_room` (`building_id`, `room_number`),
  KEY `idx_floor_id` (`floor_id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_status` (`status`),
  KEY `idx_type` (`type`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_rooms_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_rooms_building` FOREIGN KEY (`building_id`) REFERENCES `buildings`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_rooms_floor` FOREIGN KEY (`floor_id`) REFERENCES `floors`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `room_bookings`
--
CREATE TABLE `room_bookings` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `room_id` CHAR(36) NOT NULL,
  `guest_user_id` CHAR(36) NOT NULL,
  `booking_reference` VARCHAR(50) NOT NULL,
  `check_in` DATE NOT NULL,
  `check_out` DATE NOT NULL,
  `status` ENUM('Reserved','Confirmed','CheckedIn','CheckedOut','Cancelled','NoShow') DEFAULT 'Reserved',
  `total_amount` DECIMAL(18,2) NOT NULL,
  `paid_amount` DECIMAL(18,2) DEFAULT 0,
  `balance` DECIMAL(18,2) DEFAULT 0,
  `payment_method` ENUM('wallet','mpesa','card','cash','bank_transfer') DEFAULT 'wallet',
  `invoice_id` CHAR(36) DEFAULT NULL,
  `notes` TEXT DEFAULT NULL,
  `checked_in_at` TIMESTAMP NULL DEFAULT NULL,
  `checked_out_at` TIMESTAMP NULL DEFAULT NULL,
  `cancelled_at` TIMESTAMP NULL DEFAULT NULL,
  `cancelled_by` CHAR(36) DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_booking_reference` (`tenant_id`, `booking_reference`),
  KEY `idx_room_id` (`room_id`),
  KEY `idx_guest_user_id` (`guest_user_id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_status` (`status`),
  KEY `idx_check_in` (`check_in`),
  KEY `idx_check_out` (`check_out`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_room_bookings_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_room_bookings_room` FOREIGN KEY (`room_id`) REFERENCES `rooms`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_room_bookings_guest` FOREIGN KEY (`guest_user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_room_bookings_invoice` FOREIGN KEY (`invoice_id`) REFERENCES `invoices`(`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_room_bookings_cancelled_by` FOREIGN KEY (`cancelled_by`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- HR & STAFF MANAGEMENT MODULE
-- ========================================

--
-- Table structure for table `staff_departments`
--
CREATE TABLE `staff_departments` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `name` VARCHAR(100) NOT NULL,
  `code` VARCHAR(20) NOT NULL,
  `description` TEXT DEFAULT NULL,
  `parent_id` CHAR(36) DEFAULT NULL,
  `head_staff_id` CHAR(36) DEFAULT NULL,
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_code` (`tenant_id`, `code`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_parent_id` (`parent_id`),
  KEY `idx_is_active` (`is_active`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_staff_departments_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_staff_departments_parent` FOREIGN KEY (`parent_id`) REFERENCES `staff_departments`(`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_staff_departments_head` FOREIGN KEY (`head_staff_id`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `staff_positions`
--
CREATE TABLE `staff_positions` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `title` VARCHAR(100) NOT NULL,
  `code` VARCHAR(20) NOT NULL,
  `description` TEXT DEFAULT NULL,
  `grade_level` VARCHAR(20) DEFAULT NULL,
  `min_salary` DECIMAL(18,2) DEFAULT 0,
  `max_salary` DECIMAL(18,2) DEFAULT 0,
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_code` (`tenant_id`, `code`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_active` (`is_active`),
  KEY `idx_is_deleted` (`is_deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `staff`
--
CREATE TABLE `staff` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `user_id` CHAR(36) NOT NULL,
  `employee_id` VARCHAR(50) NOT NULL COMMENT 'Staff ID/Employee Number',
  `first_name` VARCHAR(100) NOT NULL,
  `middle_name` VARCHAR(100) DEFAULT NULL,
  `last_name` VARCHAR(100) NOT NULL,
  `date_of_birth` DATE DEFAULT NULL,
  `gender` ENUM('male','female','other') DEFAULT NULL,
  `national_id` VARCHAR(50) DEFAULT NULL,
  `passport_number` VARCHAR(50) DEFAULT NULL,
  `phone` VARCHAR(20) DEFAULT NULL,
  `alternative_phone` VARCHAR(20) DEFAULT NULL,
  `email` VARCHAR(255) NOT NULL,
  `address` TEXT DEFAULT NULL,
  `city` VARCHAR(100) DEFAULT NULL,
  `country` VARCHAR(100) DEFAULT 'Kenya',
  `emergency_contact_name` VARCHAR(255) DEFAULT NULL,
  `emergency_contact_phone` VARCHAR(20) DEFAULT NULL,
  `emergency_contact_relationship` VARCHAR(50) DEFAULT NULL,
  `next_of_kin_name` VARCHAR(255) DEFAULT NULL,
  `next_of_kin_phone` VARCHAR(20) DEFAULT NULL,
  `next_of_kin_relationship` VARCHAR(50) DEFAULT NULL,
  `next_of_kin_address` TEXT DEFAULT NULL,
  `department_id` CHAR(36) DEFAULT NULL,
  `position_id` CHAR(36) DEFAULT NULL,
  `employment_type` ENUM('full_time','part_time','contract','temporary','intern') DEFAULT 'full_time',
  `employment_status` ENUM('active','on_leave','suspended','terminated','resigned') DEFAULT 'active',
  `date_hired` DATE NOT NULL,
  `probation_end_date` DATE DEFAULT NULL,
  `contract_end_date` DATE DEFAULT NULL,
  `termination_date` DATE DEFAULT NULL,
  `termination_reason` TEXT DEFAULT NULL,
  `bank_name` VARCHAR(100) DEFAULT NULL,
  `bank_account_number` VARCHAR(50) DEFAULT NULL,
  `bank_branch` VARCHAR(100) DEFAULT NULL,
  `tax_pin` VARCHAR(50) DEFAULT NULL,
  `nhif_number` VARCHAR(50) DEFAULT NULL,
  `nssf_number` VARCHAR(50) DEFAULT NULL,
  `basic_salary` DECIMAL(18,2) DEFAULT 0,
  `profile_picture` TEXT DEFAULT NULL,
  `documents` LONGTEXT CHARACTER SET utf8mb4 COLLATE=utf8mb4_bin DEFAULT NULL CHECK (JSON_VALID(`documents`)),
  `notes` TEXT DEFAULT NULL,
  `created_by` CHAR(36) NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_employee_id` (`tenant_id`, `employee_id`),
  UNIQUE KEY `uk_user_id` (`user_id`),
  UNIQUE KEY `uk_email` (`email`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_department_id` (`department_id`),
  KEY `idx_position_id` (`position_id`),
  KEY `idx_employment_status` (`employment_status`),
  KEY `idx_date_hired` (`date_hired`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_staff_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_staff_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_staff_department` FOREIGN KEY (`department_id`) REFERENCES `staff_departments`(`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_staff_position` FOREIGN KEY (`position_id`) REFERENCES `staff_positions`(`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_staff_created_by` FOREIGN KEY (`created_by`) REFERENCES `users`(`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `staff_contracts`
--
CREATE TABLE `staff_contracts` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `staff_id` CHAR(36) NOT NULL,
  `contract_type` ENUM('permanent','fixed_term','probation','renewal') DEFAULT 'fixed_term',
  `start_date` DATE NOT NULL,
  `end_date` DATE DEFAULT NULL,
  `salary` DECIMAL(18,2) NOT NULL,
  `working_hours_per_week` INT DEFAULT 40,
  `leave_days_per_year` INT DEFAULT 21,
  `contract_document_url` TEXT DEFAULT NULL,
  `notes` TEXT DEFAULT NULL,
  `status` ENUM('active','expired','terminated') DEFAULT 'active',
  `created_by` CHAR(36) NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_staff_id` (`staff_id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_status` (`status`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_staff_contracts_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_staff_contracts_staff` FOREIGN KEY (`staff_id`) REFERENCES `staff`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_staff_contracts_created_by` FOREIGN KEY (`created_by`) REFERENCES `users`(`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `staff_attendance`
--
CREATE TABLE `staff_attendance` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `staff_id` CHAR(36) NOT NULL,
  `attendance_date` DATE NOT NULL,
  `check_in_time` TIMESTAMP NULL DEFAULT NULL,
  `check_out_time` TIMESTAMP NULL DEFAULT NULL,
  `check_in_location` POINT DEFAULT NULL,
  `check_out_location` POINT DEFAULT NULL,
  `check_in_method` ENUM('biometric','mobile_app','web','manual') DEFAULT 'mobile_app',
  `check_out_method` ENUM('biometric','mobile_app','web','manual') DEFAULT 'mobile_app',
  `status` ENUM('present','absent','late','half_day','on_leave','holiday') DEFAULT 'present',
  `hours_worked` DECIMAL(5,2) DEFAULT 0,
  `overtime_hours` DECIMAL(5,2) DEFAULT 0,
  `notes` TEXT DEFAULT NULL,
  `verified_by` CHAR(36) DEFAULT NULL,
  `verified_at` TIMESTAMP NULL DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_staff_date` (`staff_id`, `attendance_date`),
  KEY `idx_staff_id` (`staff_id`),
  KEY `idx_attendance_date` (`attendance_date`),
  KEY `idx_status` (`status`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_staff_attendance_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_staff_attendance_staff` FOREIGN KEY (`staff_id`) REFERENCES `staff`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_staff_attendance_verified_by` FOREIGN KEY (`verified_by`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `staff_leave_types`
--
CREATE TABLE `staff_leave_types` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `name` VARCHAR(100) NOT NULL,
  `code` VARCHAR(20) NOT NULL,
  `description` TEXT DEFAULT NULL,
  `days_allocated_per_year` INT DEFAULT 0,
  `is_paid` TINYINT(1) DEFAULT 1,
  `can_carry_forward` TINYINT(1) DEFAULT 0,
  `max_carry_forward_days` INT DEFAULT 0,
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_code` (`tenant_id`, `code`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Seed default leave types
INSERT INTO `staff_leave_types` (`id`, `tenant_id`, `name`, `code`, `description`, `days_allocated_per_year`, `is_paid`, `can_carry_forward`, `max_carry_forward_days`, `is_active`, `created_at`, `updated_at`, `deleted_at`, `is_deleted`) VALUES
(UUID(), '00000000-0000-0000-0000-000000000000', 'Annual Leave', 'ANNUAL', 'Annual vacation leave', 21, 1, 1, 5, 1, NOW(), NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'Sick Leave', 'SICK', 'Medical leave', 30, 1, 0, 0, 1, NOW(), NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'Maternity Leave', 'MATERNITY', 'Maternity leave', 98, 1, 0, 0, 1, NOW(), NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'Paternity Leave', 'PATERNITY', 'Paternity leave', 14, 1, 0, 0, 1, NOW(), NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'Compassionate Leave', 'COMPASS', 'Bereavement leave', 5, 1, 0, 0, 1, NOW(), NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'Unpaid Leave', 'UNPAID', 'Unpaid leave', 0, 0, 0, 0, 1, NOW(), NOW(), NULL, 0);

--
-- Table structure for table `staff_leave_balances`
--
CREATE TABLE `staff_leave_balances` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `staff_id` CHAR(36) NOT NULL,
  `leave_type_id` CHAR(36) NOT NULL,
  `year` INT NOT NULL,
  `allocated_days` DECIMAL(5,2) DEFAULT 0,
  `used_days` DECIMAL(5,2) DEFAULT 0,
  `balance_days` DECIMAL(5,2) DEFAULT 0,
  `carry_forward_days` DECIMAL(5,2) DEFAULT 0,
  `expires_at` DATE DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_staff_leave_year` (`staff_id`, `leave_type_id`, `year`),
  KEY `idx_staff_id` (`staff_id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_staff_leave_balances_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_staff_leave_balances_staff` FOREIGN KEY (`staff_id`) REFERENCES `staff`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_staff_leave_balances_leave_type` FOREIGN KEY (`leave_type_id`) REFERENCES `staff_leave_types`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `staff_leave_requests`
--
CREATE TABLE `staff_leave_requests` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `staff_id` CHAR(36) NOT NULL,
  `leave_type_id` CHAR(36) NOT NULL,
  `start_date` DATE NOT NULL,
  `end_date` DATE NOT NULL,
  `days_requested` DECIMAL(5,2) NOT NULL,
  `reason` TEXT NOT NULL,
  `supporting_document_url` TEXT DEFAULT NULL,
  `status` ENUM('pending','approved','rejected','cancelled','revoked') DEFAULT 'pending',
  `submitted_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `approved_by` CHAR(36) DEFAULT NULL,
  `approved_at` TIMESTAMP NULL DEFAULT NULL,
  `rejected_by` CHAR(36) DEFAULT NULL,
  `rejected_at` TIMESTAMP NULL DEFAULT NULL,
  `rejection_reason` TEXT DEFAULT NULL,
  `notes` TEXT DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_staff_id` (`staff_id`),
  KEY `idx_leave_type_id` (`leave_type_id`),
  KEY `idx_status` (`status`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_date_range` (`start_date`, `end_date`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_staff_leave_requests_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_staff_leave_requests_staff` FOREIGN KEY (`staff_id`) REFERENCES `staff`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_staff_leave_requests_leave_type` FOREIGN KEY (`leave_type_id`) REFERENCES `staff_leave_types`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_staff_leave_requests_approved_by` FOREIGN KEY (`approved_by`) REFERENCES `users`(`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_staff_leave_requests_rejected_by` FOREIGN KEY (`rejected_by`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `staff_training`
--
CREATE TABLE `staff_training` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `title` VARCHAR(255) NOT NULL,
  `description` TEXT DEFAULT NULL,
  `trainer_name` VARCHAR(255) DEFAULT NULL,
  `start_date` DATE NOT NULL,
  `end_date` DATE NOT NULL,
  `venue` VARCHAR(255) DEFAULT NULL,
  `cost` DECIMAL(18,2) DEFAULT 0,
  `status` ENUM('scheduled','ongoing','completed','cancelled') DEFAULT 'scheduled',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_status` (`status`),
  KEY `idx_is_deleted` (`is_deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `staff_training_attendees`
--
CREATE TABLE `staff_training_attendees` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `training_id` CHAR(36) NOT NULL,
  `staff_id` CHAR(36) NOT NULL,
  `attendance_status` ENUM('registered','attended','absent','excused') DEFAULT 'registered',
  `feedback` TEXT DEFAULT NULL,
  `certificate_url` TEXT DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_training_staff` (`training_id`, `staff_id`),
  KEY `idx_staff_id` (`staff_id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_staff_training_attendees_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_staff_training_attendees_training` FOREIGN KEY (`training_id`) REFERENCES `staff_training`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_staff_training_attendees_staff` FOREIGN KEY (`staff_id`) REFERENCES `staff`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- PAYROLL MANAGEMENT MODULE
-- ========================================

--
-- Table structure for table `payroll_periods`
--
CREATE TABLE `payroll_periods` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `period_name` VARCHAR(100) NOT NULL,
  `period_type` ENUM('monthly','bi-weekly','weekly','semi-monthly') DEFAULT 'monthly',
  `start_date` DATE NOT NULL,
  `end_date` DATE NOT NULL,
  `pay_date` DATE NOT NULL,
  `status` ENUM('draft','processing','completed','locked') DEFAULT 'draft',
  `processed_by` CHAR(36) DEFAULT NULL,
  `processed_at` TIMESTAMP NULL DEFAULT NULL,
  `locked_by` CHAR(36) DEFAULT NULL,
  `locked_at` TIMESTAMP NULL DEFAULT NULL,
  `notes` TEXT DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_period` (`tenant_id`, `start_date`, `end_date`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_status` (`status`),
  KEY `idx_pay_date` (`pay_date`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_payroll_periods_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_payroll_periods_processed_by` FOREIGN KEY (`processed_by`) REFERENCES `users`(`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_payroll_periods_locked_by` FOREIGN KEY (`locked_by`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `payroll_components`
--
CREATE TABLE `payroll_components` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `name` VARCHAR(100) NOT NULL,
  `code` VARCHAR(20) NOT NULL,
  `type` ENUM('earning','deduction','tax','benefit') NOT NULL,
  `calculation_type` ENUM('fixed','percentage','formula','hourly') DEFAULT 'fixed',
  `calculation_value` DECIMAL(18,2) DEFAULT 0 COMMENT 'Fixed amount or percentage',
  `is_taxable` TINYINT(1) DEFAULT 1,
  `is_mandatory` TINYINT(1) DEFAULT 0,
  `is_active` TINYINT(1) DEFAULT 1,
  `description` TEXT DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_code` (`tenant_id`, `code`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_type` (`type`),
  KEY `idx_is_deleted` (`is_deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Seed default payroll components
INSERT INTO `payroll_components` (`id`, `tenant_id`, `name`, `code`, `type`, `calculation_type`, `calculation_value`, `is_taxable`, `is_mandatory`, `is_active`, `description`, `created_at`, `updated_at`, `deleted_at`, `is_deleted`) VALUES
(UUID(), '00000000-0000-0000-0000-000000000000', 'Basic Salary', 'BASIC', 'earning', 'fixed', 0, 1, 1, 1, 'Basic monthly salary', NOW(), NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'House Allowance', 'HOUSE', 'earning', 'percentage', 15, 1, 0, 1, 'Housing allowance (15% of basic)', NOW(), NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'Transport Allowance', 'TRANS', 'earning', 'fixed', 3000, 1, 0, 1, 'Transport allowance', NOW(), NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'Medical Allowance', 'MEDICAL', 'earning', 'fixed', 5000, 1, 0, 1, 'Medical allowance', NOW(), NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'Overtime', 'OVERTIME', 'earning', 'hourly', 0, 1, 0, 1, 'Overtime pay', NOW(), NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'Bonus', 'BONUS', 'earning', 'fixed', 0, 1, 0, 1, 'Performance bonus', NOW(), NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'NSSF Employee', 'NSSF_EMP', 'deduction', 'fixed', 200, 0, 1, 1, 'NSSF employee contribution', NOW(), NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'NSSF Employer', 'NSSF_ER', 'deduction', 'fixed', 200, 0, 1, 1, 'NSSF employer contribution', NOW(), NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'NHIF', 'NHIF', 'deduction', 'fixed', 500, 0, 1, 1, 'NHIF contribution', NOW(), NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'PAYE', 'PAYE', 'tax', 'formula', 0, 0, 1, 1, 'Pay As You Earn tax', NOW(), NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'Personal Relief', 'RELIEF', 'deduction', 'fixed', 2400, 0, 0, 1, 'Personal tax relief', NOW(), NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'Pension', 'PENSION', 'deduction', 'percentage', 5, 0, 0, 1, 'Pension contribution (5% of basic)', NOW(), NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'Loan Repayment', 'LOAN', 'deduction', 'fixed', 0, 0, 0, 1, 'Staff loan repayment', NOW(), NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'Advance Salary', 'ADVANCE', 'deduction', 'fixed', 0, 0, 0, 1, 'Salary advance deduction', NOW(), NOW(), NULL, 0);

--
-- Table structure for table `staff_payroll_components`
--
CREATE TABLE `staff_payroll_components` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `staff_id` CHAR(36) NOT NULL,
  `component_id` CHAR(36) NOT NULL,
  `amount` DECIMAL(18,2) DEFAULT 0,
  `is_active` TINYINT(1) DEFAULT 1,
  `effective_from` DATE NOT NULL,
  `effective_to` DATE DEFAULT NULL,
  `notes` TEXT DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_staff_id` (`staff_id`),
  KEY `idx_component_id` (`component_id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_staff_payroll_components_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_staff_payroll_components_staff` FOREIGN KEY (`staff_id`) REFERENCES `staff`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_staff_payroll_components_component` FOREIGN KEY (`component_id`) REFERENCES `payroll_components`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `payroll_records`
--
CREATE TABLE `payroll_records` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `payroll_period_id` CHAR(36) NOT NULL,
  `staff_id` CHAR(36) NOT NULL,
  `staff_employee_id` VARCHAR(50) NOT NULL,
  `basic_salary` DECIMAL(18,2) DEFAULT 0,
  `gross_pay` DECIMAL(18,2) DEFAULT 0,
  `total_deductions` DECIMAL(18,2) DEFAULT 0,
  `total_tax` DECIMAL(18,2) DEFAULT 0,
  `net_pay` DECIMAL(18,2) DEFAULT 0,
  `payment_status` ENUM('pending','paid','failed','reversed') DEFAULT 'pending',
  `payment_date` DATE DEFAULT NULL,
  `payment_method` ENUM('bank_transfer','cash','mpesa','cheque') DEFAULT 'bank_transfer',
  `payment_reference` VARCHAR(100) DEFAULT NULL,
  `notes` TEXT DEFAULT NULL,
  `created_by` CHAR(36) NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_period_staff` (`payroll_period_id`, `staff_id`),
  KEY `idx_staff_id` (`staff_id`),
  KEY `idx_payroll_period_id` (`payroll_period_id`),
  KEY `idx_payment_status` (`payment_status`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_payroll_records_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_payroll_records_period` FOREIGN KEY (`payroll_period_id`) REFERENCES `payroll_periods`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_payroll_records_staff` FOREIGN KEY (`staff_id`) REFERENCES `staff`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_payroll_records_created_by` FOREIGN KEY (`created_by`) REFERENCES `users`(`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `payroll_record_components`
--
CREATE TABLE `payroll_record_components` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `payroll_record_id` CHAR(36) NOT NULL,
  `component_id` CHAR(36) NOT NULL,
  `component_name` VARCHAR(100) NOT NULL,
  `component_code` VARCHAR(20) NOT NULL,
  `component_type` ENUM('earning','deduction','tax','benefit') NOT NULL,
  `amount` DECIMAL(18,2) NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_payroll_record_id` (`payroll_record_id`),
  KEY `idx_component_id` (`component_id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_payroll_record_components_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_payroll_record_components_record` FOREIGN KEY (`payroll_record_id`) REFERENCES `payroll_records`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_payroll_record_components_component` FOREIGN KEY (`component_id`) REFERENCES `payroll_components`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `payroll_payments`
--
CREATE TABLE `payroll_payments` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `payroll_period_id` CHAR(36) NOT NULL,
  `payment_batch_number` VARCHAR(50) NOT NULL,
  `total_amount` DECIMAL(18,2) NOT NULL,
  `total_staff_paid` INT NOT NULL,
  `payment_date` DATE NOT NULL,
  `payment_method` ENUM('bank_transfer','cash','mpesa','cheque') DEFAULT 'bank_transfer',
  `payment_status` ENUM('processing','completed','failed','partially_completed') DEFAULT 'processing',
  `bank_reference` VARCHAR(100) DEFAULT NULL,
  `processed_by` CHAR(36) NOT NULL,
  `processed_at` TIMESTAMP NULL DEFAULT NULL,
  `notes` TEXT DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_batch_number` (`tenant_id`, `payment_batch_number`),
  KEY `idx_payroll_period_id` (`payroll_period_id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_payroll_payments_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_payroll_payments_period` FOREIGN KEY (`payroll_period_id`) REFERENCES `payroll_periods`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_payroll_payments_processed_by` FOREIGN KEY (`processed_by`) REFERENCES `users`(`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- EXPENDITURE MANAGEMENT MODULE
-- ========================================

--
-- Table structure for table `expenditure_categories`
--
CREATE TABLE `expenditure_categories` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `name` VARCHAR(100) NOT NULL,
  `code` VARCHAR(20) NOT NULL,
  `description` TEXT DEFAULT NULL,
  `parent_id` CHAR(36) DEFAULT NULL,
  `account_id` CHAR(36) DEFAULT NULL COMMENT 'Links to IPSAS accounts',
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_code` (`tenant_id`, `code`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_parent_id` (`parent_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_expenditure_categories_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_expenditure_categories_parent` FOREIGN KEY (`parent_id`) REFERENCES `expenditure_categories`(`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_expenditure_categories_account` FOREIGN KEY (`account_id`) REFERENCES `accounts`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Seed default expenditure categories
INSERT INTO `expenditure_categories` (`id`, `tenant_id`, `name`, `code`, `description`, `parent_id`, `account_id`, `is_active`, `created_at`, `updated_at`, `deleted_at`, `is_deleted`) VALUES
(UUID(), '00000000-0000-0000-0000-000000000000', 'Salaries & Wages', 'SALARY', 'Staff salaries and wages', NULL, NULL, 1, NOW(), NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'Office Supplies', 'OFFICE', 'Office stationery and supplies', NULL, NULL, 1, NOW(), NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'Utilities', 'UTIL', 'Electricity, water, internet', NULL, NULL, 1, NOW(), NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'Rent', 'RENT', 'Building and office rent', NULL, NULL, 1, NOW(), NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'Maintenance', 'MAINT', 'Equipment and facility maintenance', NULL, NULL, 1, NOW(), NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'Transport', 'TRANS', 'Transport and fuel costs', NULL, NULL, 1, NOW(), NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'Marketing', 'MARKET', 'Marketing and advertising', NULL, NULL, 1, NOW(), NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'Professional Fees', 'PROF', 'Legal, audit, consulting fees', NULL, NULL, 1, NOW(), NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'Insurance', 'INSUR', 'Insurance premiums', NULL, NULL, 1, NOW(), NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'Miscellaneous', 'MISC', 'Miscellaneous expenses', NULL, NULL, 1, NOW(), NOW(), NULL, 0);

--
-- Table structure for table `expenditures`
--
CREATE TABLE `expenditures` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `expenditure_number` VARCHAR(50) NOT NULL COMMENT 'Auto-generated like EXP-2026-001',
  `category_id` CHAR(36) NOT NULL,
  `description` TEXT NOT NULL,
  `amount` DECIMAL(18,2) NOT NULL,
  `currency` ENUM('KES','USD','EUR','UGX','TZS') DEFAULT 'KES',
  `payment_method` ENUM('cash','bank_transfer','mpesa','cheque','card') DEFAULT 'cash',
  `payment_reference` VARCHAR(100) DEFAULT NULL,
  `vendor_name` VARCHAR(255) DEFAULT NULL,
  `vendor_phone` VARCHAR(20) DEFAULT NULL,
  `vendor_email` VARCHAR(255) DEFAULT NULL,
  `receipt_document_url` TEXT DEFAULT NULL,
  `expenditure_date` DATE NOT NULL,
  `status` ENUM('pending','approved','rejected','paid','cancelled') DEFAULT 'pending',
  `requested_by` CHAR(36) NOT NULL,
  `requested_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `approved_by` CHAR(36) DEFAULT NULL,
  `approved_at` TIMESTAMP NULL DEFAULT NULL,
  `approval_notes` TEXT DEFAULT NULL,
  `paid_by` CHAR(36) DEFAULT NULL,
  `paid_at` TIMESTAMP NULL DEFAULT NULL,
  `invoice_id` CHAR(36) DEFAULT NULL,
  `journal_entry_id` CHAR(36) DEFAULT NULL COMMENT 'Links to IPSAS journal entry',
  `notes` TEXT DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_expenditure_number` (`tenant_id`, `expenditure_number`),
  KEY `idx_category_id` (`category_id`),
  KEY `idx_status` (`status`),
  KEY `idx_expenditure_date` (`expenditure_date`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_invoice_id` (`invoice_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_expenditures_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_expenditures_category` FOREIGN KEY (`category_id`) REFERENCES `expenditure_categories`(`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_expenditures_requested_by` FOREIGN KEY (`requested_by`) REFERENCES `users`(`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_expenditures_approved_by` FOREIGN KEY (`approved_by`) REFERENCES `users`(`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_expenditures_paid_by` FOREIGN KEY (`paid_by`) REFERENCES `users`(`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_expenditures_invoice` FOREIGN KEY (`invoice_id`) REFERENCES `invoices`(`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_expenditures_journal_entry` FOREIGN KEY (`journal_entry_id`) REFERENCES `journal_entries`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- POS (POINT OF SALE) MODULE
-- ========================================

--
-- Table structure for table `pos_terminals`
--
CREATE TABLE `pos_terminals` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `terminal_name` VARCHAR(100) NOT NULL,
  `terminal_code` VARCHAR(20) NOT NULL,
  `location` VARCHAR(255) DEFAULT NULL,
  `status` ENUM('active','inactive','maintenance') DEFAULT 'active',
  `last_sync_at` TIMESTAMP NULL DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_code` (`tenant_id`, `terminal_code`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `pos_sessions`
--
CREATE TABLE `pos_sessions` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `terminal_id` CHAR(36) NOT NULL,
  `cashier_user_id` CHAR(36) NOT NULL,
  `session_number` VARCHAR(50) NOT NULL,
  `opening_balance` DECIMAL(18,2) DEFAULT 0,
  `closing_balance` DECIMAL(18,2) DEFAULT 0,
  `expected_closing_balance` DECIMAL(18,2) DEFAULT 0,
  `variance` DECIMAL(18,2) DEFAULT 0,
  `start_time` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `end_time` TIMESTAMP NULL DEFAULT NULL,
  `status` ENUM('open','closed','suspended') DEFAULT 'open',
  `notes` TEXT DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_session_number` (`tenant_id`, `session_number`),
  KEY `idx_terminal_id` (`terminal_id`),
  KEY `idx_cashier_user_id` (`cashier_user_id`),
  KEY `idx_status` (`status`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_pos_sessions_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_pos_sessions_terminal` FOREIGN KEY (`terminal_id`) REFERENCES `pos_terminals`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_pos_sessions_cashier` FOREIGN KEY (`cashier_user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `pos_receipts` (INT AI for receipt numbers)
--
CREATE TABLE `pos_receipts` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Receipt Number',
  `uuid` CHAR(36) NOT NULL COMMENT 'Internal UUID for relationships',
  `tenant_id` CHAR(36) NOT NULL,
  `pos_session_id` CHAR(36) NOT NULL,
  `terminal_id` CHAR(36) NOT NULL,
  `cashier_user_id` CHAR(36) NOT NULL,
  `receipt_number` VARCHAR(50) NOT NULL COMMENT 'Formatted like REC-2026-000001',
  `receipt_type` ENUM('sale','return','void','layaway','quote') DEFAULT 'sale',
  `customer_name` VARCHAR(255) DEFAULT NULL,
  `customer_phone` VARCHAR(20) DEFAULT NULL,
  `customer_email` VARCHAR(255) DEFAULT NULL,
  `customer_id` CHAR(36) DEFAULT NULL COMMENT 'Links to users table if registered',
  `subtotal` DECIMAL(18,2) NOT NULL DEFAULT 0,
  `tax_amount` DECIMAL(18,2) DEFAULT 0,
  `discount_amount` DECIMAL(18,2) DEFAULT 0,
  `discount_type` ENUM('fixed','percentage') DEFAULT NULL,
  `discount_code` VARCHAR(50) DEFAULT NULL,
  `total_amount` DECIMAL(18,2) NOT NULL,
  `amount_tendered` DECIMAL(18,2) DEFAULT 0,
  `change_due` DECIMAL(18,2) DEFAULT 0,
  `payment_method` ENUM('cash','mpesa','card','wallet','cheque','bank_transfer','mixed') DEFAULT 'cash',
  `payment_status` ENUM('paid','partial','pending','voided') DEFAULT 'paid',
  `payment_reference` VARCHAR(100) DEFAULT NULL COMMENT 'M-Pesa code, card ref, etc.',
  `notes` TEXT DEFAULT NULL,
  `invoice_id` CHAR(36) DEFAULT NULL COMMENT 'Links to invoices for accounting',
  `order_id` CHAR(36) DEFAULT NULL COMMENT 'Links to orders if applicable',
  `room_booking_id` CHAR(36) DEFAULT NULL COMMENT 'Links to accommodation booking',
  `voided_by` CHAR(36) DEFAULT NULL,
  `voided_at` TIMESTAMP NULL DEFAULT NULL,
  `void_reason` TEXT DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_receipt_number` (`tenant_id`, `receipt_number`),
  UNIQUE KEY `uk_uuid` (`uuid`),
  KEY `idx_pos_session_id` (`pos_session_id`),
  KEY `idx_cashier_user_id` (`cashier_user_id`),
  KEY `idx_customer_id` (`customer_id`),
  KEY `idx_payment_status` (`payment_status`),
  KEY `idx_created_at` (`created_at`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_pos_receipts_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_pos_receipts_session` FOREIGN KEY (`pos_session_id`) REFERENCES `pos_sessions`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_pos_receipts_terminal` FOREIGN KEY (`terminal_id`) REFERENCES `pos_terminals`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_pos_receipts_cashier` FOREIGN KEY (`cashier_user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_pos_receipts_customer` FOREIGN KEY (`customer_id`) REFERENCES `users`(`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_pos_receipts_invoice` FOREIGN KEY (`invoice_id`) REFERENCES `invoices`(`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_pos_receipts_order` FOREIGN KEY (`order_id`) REFERENCES `orders`(`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_pos_receipts_room_booking` FOREIGN KEY (`room_booking_id`) REFERENCES `room_bookings`(`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_pos_receipts_voided_by` FOREIGN KEY (`voided_by`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `pos_receipt_items`
--
CREATE TABLE `pos_receipt_items` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `receipt_id` BIGINT UNSIGNED NOT NULL COMMENT 'Links to pos_receipts.id (INT AI)',
  `product_id` CHAR(36) DEFAULT NULL,
  `product_name` VARCHAR(255) NOT NULL,
  `product_sku` VARCHAR(50) DEFAULT NULL,
  `quantity` DECIMAL(10,2) NOT NULL DEFAULT 1,
  `unit_price` DECIMAL(18,2) NOT NULL,
  `discount_amount` DECIMAL(18,2) DEFAULT 0,
  `tax_rate` DECIMAL(5,2) DEFAULT 0,
  `tax_amount` DECIMAL(18,2) DEFAULT 0,
  `total_amount` DECIMAL(18,2) NOT NULL,
  `notes` TEXT DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_receipt_id` (`receipt_id`),
  KEY `idx_product_id` (`product_id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_pos_receipt_items_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_pos_receipt_items_receipt` FOREIGN KEY (`receipt_id`) REFERENCES `pos_receipts`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_pos_receipt_items_product` FOREIGN KEY (`product_id`) REFERENCES `products`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `pos_cash_drawer`
--
CREATE TABLE `pos_cash_drawer` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `pos_session_id` CHAR(36) NOT NULL,
  `terminal_id` CHAR(36) NOT NULL,
  `cashier_user_id` CHAR(36) NOT NULL,
  `transaction_type` ENUM('cash_in','cash_out','drop','pickup','opening','closing') DEFAULT 'cash_in',
  `amount` DECIMAL(18,2) NOT NULL,
  `description` TEXT DEFAULT NULL,
  `reference_number` VARCHAR(100) DEFAULT NULL,
  `created_by` CHAR(36) NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_pos_session_id` (`pos_session_id`),
  KEY `idx_terminal_id` (`terminal_id`),
  KEY `idx_transaction_type` (`transaction_type`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_pos_cash_drawer_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_pos_cash_drawer_session` FOREIGN KEY (`pos_session_id`) REFERENCES `pos_sessions`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_pos_cash_drawer_terminal` FOREIGN KEY (`terminal_id`) REFERENCES `pos_terminals`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_pos_cash_drawer_cashier` FOREIGN KEY (`cashier_user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_pos_cash_drawer_created_by` FOREIGN KEY (`created_by`) REFERENCES `users`(`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `pos_settings`
--
CREATE TABLE `pos_settings` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `setting_key` VARCHAR(100) NOT NULL,
  `setting_value` LONGTEXT CHARACTER SET utf8mb4 COLLATE=utf8mb4_bin DEFAULT NULL,
  `description` TEXT DEFAULT NULL,
  `updated_by` CHAR(36) DEFAULT NULL,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_key` (`tenant_id`, `setting_key`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_pos_settings_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_pos_settings_updated_by` FOREIGN KEY (`updated_by`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Seed default POS settings
INSERT INTO `pos_settings` (`id`, `tenant_id`, `setting_key`, `setting_value`, `description`, `updated_by`, `updated_at`, `deleted_at`, `is_deleted`) VALUES
(UUID(), '00000000-0000-0000-0000-000000000000', 'receipt_prefix', '"REC"', 'Receipt number prefix', NULL, NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'tax_rate', '16', 'Default tax rate in percentage', NULL, NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'enable_discounts', 'true', 'Enable discounts on POS', NULL, NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'max_discount_percent', '50', 'Maximum discount percentage allowed', NULL, NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'require_manager_approval', 'false', 'Require manager approval for voids', NULL, NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'auto_print_receipt', 'true', 'Auto-print receipt after sale', NULL, NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', 'receipt_footer', '"Thank you for your business!\\nVisit us again soon."', 'Receipt footer message', NULL, NOW(), NULL, 0);

-- ========================================
-- CUSTOMER MANAGEMENT
-- ========================================

--
-- Table structure for table `customers`
--
CREATE TABLE `customers` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `user_id` CHAR(36) DEFAULT NULL COMMENT 'Links to users if registered',
  `customer_number` VARCHAR(50) NOT NULL COMMENT 'Auto-generated like CUST-2026-001',
  `first_name` VARCHAR(100) NOT NULL,
  `last_name` VARCHAR(100) NOT NULL,
  `phone` VARCHAR(20) NOT NULL,
  `email` VARCHAR(255) DEFAULT NULL,
  `address` TEXT DEFAULT NULL,
  `city` VARCHAR(100) DEFAULT NULL,
  `country` VARCHAR(100) DEFAULT 'Kenya',
  `date_of_birth` DATE DEFAULT NULL,
  `gender` ENUM('male','female','other') DEFAULT NULL,
  `id_number` VARCHAR(50) DEFAULT NULL,
  `tax_pin` VARCHAR(50) DEFAULT NULL,
  `credit_limit` DECIMAL(18,2) DEFAULT 0,
  `current_balance` DECIMAL(18,2) DEFAULT 0,
  `loyalty_points` INT DEFAULT 0,
  `status` ENUM('active','inactive','blocked') DEFAULT 'active',
  `notes` TEXT DEFAULT NULL,
  `created_by` CHAR(36) NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_customer_number` (`tenant_id`, `customer_number`),
  UNIQUE KEY `uk_phone` (`tenant_id`, `phone`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_email` (`email`),
  KEY `idx_status` (`status`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_customers_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_customers_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_customers_created_by` FOREIGN KEY (`created_by`) REFERENCES `users`(`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Table structure for table `customer_transactions`
--
CREATE TABLE `customer_transactions` (
  `id` CHAR(36) NOT NULL,
  `tenant_id` CHAR(36) NOT NULL,
  `customer_id` CHAR(36) NOT NULL,
  `transaction_type` ENUM('sale','payment','credit','debit','refund','adjustment') DEFAULT 'sale',
  `amount` DECIMAL(18,2) NOT NULL,
  `running_balance` DECIMAL(18,2) NOT NULL,
  `receipt_id` BIGINT UNSIGNED DEFAULT NULL COMMENT 'Links to pos_receipts.id',
  `invoice_id` CHAR(36) DEFAULT NULL,
  `description` TEXT DEFAULT NULL,
  `created_by` CHAR(36) NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `deleted_at` TIMESTAMP NULL DEFAULT NULL,
  `is_deleted` TINYINT(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_customer_id` (`customer_id`),
  KEY `idx_transaction_type` (`transaction_type`),
  KEY `idx_receipt_id` (`receipt_id`),
  KEY `idx_tenant_id` (`tenant_id`),
  KEY `idx_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_customer_transactions_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `tenants`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_customer_transactions_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_customer_transactions_receipt` FOREIGN KEY (`receipt_id`) REFERENCES `pos_receipts`(`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_customer_transactions_invoice` FOREIGN KEY (`invoice_id`) REFERENCES `invoices`(`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_customer_transactions_created_by` FOREIGN KEY (`created_by`) REFERENCES `users`(`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- IPSAS CHART OF ACCOUNTS SEED DATA
-- ========================================

INSERT INTO `accounts` (`id`, `tenant_id`, `code`, `name`, `type`, `ipsas_category`, `parent_id`, `is_active`, `is_system`, `description`, `normal_balance`, `created_at`, `updated_at`, `deleted_at`, `is_deleted`) VALUES
(UUID(), '00000000-0000-0000-0000-000000000000', '1000', 'Assets', 'Asset', NULL, NULL, 1, 1, 'Main Asset Category', 'debit', NOW(), NOW(), NULL, 0),
(UUID(), '00000000-0000-0000-0000-000000000000', '1100', 'Current Assets', 'Asset', NULL, (SELECT id FROM accounts WHERE code='1000' AND tenant_id='00000000-0000-0000-0000-000000000000'), 1, 1, 'Current Assets', 'debit', NOW(), NOW(), NULL, 0);
