-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: May 18, 2026 at 09:37 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `gym_db`
--

-- --------------------------------------------------------

--
-- Table structure for table `auth_group`
--

CREATE TABLE `auth_group` (
  `id` int(11) NOT NULL,
  `name` varchar(150) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `auth_group_permissions`
--

CREATE TABLE `auth_group_permissions` (
  `id` int(11) NOT NULL,
  `group_id` int(11) NOT NULL,
  `permission_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `auth_permission`
--

CREATE TABLE `auth_permission` (
  `id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `content_type_id` int(11) NOT NULL,
  `codename` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `auth_permission`
--

INSERT INTO `auth_permission` (`id`, `name`, `content_type_id`, `codename`) VALUES
(1, 'Can add log entry', 1, 'add_logentry'),
(2, 'Can change log entry', 1, 'change_logentry'),
(3, 'Can delete log entry', 1, 'delete_logentry'),
(4, 'Can view log entry', 1, 'view_logentry'),
(5, 'Can add permission', 2, 'add_permission'),
(6, 'Can change permission', 2, 'change_permission'),
(7, 'Can delete permission', 2, 'delete_permission'),
(8, 'Can view permission', 2, 'view_permission'),
(9, 'Can add group', 3, 'add_group'),
(10, 'Can change group', 3, 'change_group'),
(11, 'Can delete group', 3, 'delete_group'),
(12, 'Can view group', 3, 'view_group'),
(13, 'Can add content type', 4, 'add_contenttype'),
(14, 'Can change content type', 4, 'change_contenttype'),
(15, 'Can delete content type', 4, 'delete_contenttype'),
(16, 'Can view content type', 4, 'view_contenttype'),
(17, 'Can add session', 5, 'add_session'),
(18, 'Can change session', 5, 'change_session'),
(19, 'Can delete session', 5, 'delete_session'),
(20, 'Can view session', 5, 'view_session'),
(21, 'Can add user', 6, 'add_user'),
(22, 'Can change user', 6, 'change_user'),
(23, 'Can delete user', 6, 'delete_user'),
(24, 'Can view user', 6, 'view_user'),
(25, 'Can add member profile', 7, 'add_memberprofile'),
(26, 'Can change member profile', 7, 'change_memberprofile'),
(27, 'Can delete member profile', 7, 'delete_memberprofile'),
(28, 'Can view member profile', 7, 'view_memberprofile'),
(29, 'Can add membership plan', 8, 'add_membershipplan'),
(30, 'Can change membership plan', 8, 'change_membershipplan'),
(31, 'Can delete membership plan', 8, 'delete_membershipplan'),
(32, 'Can view membership plan', 8, 'view_membershipplan'),
(33, 'Can add trainer profile', 9, 'add_trainerprofile'),
(34, 'Can change trainer profile', 9, 'change_trainerprofile'),
(35, 'Can delete trainer profile', 9, 'delete_trainerprofile'),
(36, 'Can view trainer profile', 9, 'view_trainerprofile'),
(37, 'Can add subscription', 10, 'add_subscription'),
(38, 'Can change subscription', 10, 'change_subscription'),
(39, 'Can delete subscription', 10, 'delete_subscription'),
(40, 'Can view subscription', 10, 'view_subscription'),
(41, 'Can add payroll report', 11, 'add_payrollreport'),
(42, 'Can change payroll report', 11, 'change_payrollreport'),
(43, 'Can delete payroll report', 11, 'delete_payrollreport'),
(44, 'Can view payroll report', 11, 'view_payrollreport'),
(45, 'Can add payment', 12, 'add_payment'),
(46, 'Can change payment', 12, 'change_payment'),
(47, 'Can delete payment', 12, 'delete_payment'),
(48, 'Can view payment', 12, 'view_payment'),
(49, 'Can add gym class', 13, 'add_gymclass'),
(50, 'Can change gym class', 13, 'change_gymclass'),
(51, 'Can delete gym class', 13, 'delete_gymclass'),
(52, 'Can view gym class', 13, 'view_gymclass'),
(53, 'Can add booking', 14, 'add_booking'),
(54, 'Can change booking', 14, 'change_booking'),
(55, 'Can delete booking', 14, 'delete_booking'),
(56, 'Can view booking', 14, 'view_booking'),
(57, 'Can add trainer availability', 15, 'add_traineravailability'),
(58, 'Can change trainer availability', 15, 'change_traineravailability'),
(59, 'Can delete trainer availability', 15, 'delete_traineravailability'),
(60, 'Can view trainer availability', 15, 'view_traineravailability');

-- --------------------------------------------------------

--
-- Table structure for table `django_admin_log`
--

CREATE TABLE `django_admin_log` (
  `id` int(11) NOT NULL,
  `action_time` datetime(6) NOT NULL,
  `object_id` longtext DEFAULT NULL,
  `object_repr` varchar(200) NOT NULL,
  `action_flag` smallint(5) UNSIGNED NOT NULL CHECK (`action_flag` >= 0),
  `change_message` longtext NOT NULL,
  `content_type_id` int(11) DEFAULT NULL,
  `user_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `django_content_type`
--

CREATE TABLE `django_content_type` (
  `id` int(11) NOT NULL,
  `app_label` varchar(100) NOT NULL,
  `model` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `django_content_type`
--

INSERT INTO `django_content_type` (`id`, `app_label`, `model`) VALUES
(1, 'admin', 'logentry'),
(3, 'auth', 'group'),
(2, 'auth', 'permission'),
(4, 'contenttypes', 'contenttype'),
(14, 'gym', 'booking'),
(13, 'gym', 'gymclass'),
(7, 'gym', 'memberprofile'),
(8, 'gym', 'membershipplan'),
(12, 'gym', 'payment'),
(11, 'gym', 'payrollreport'),
(10, 'gym', 'subscription'),
(15, 'gym', 'traineravailability'),
(9, 'gym', 'trainerprofile'),
(6, 'gym', 'user'),
(5, 'sessions', 'session');

-- --------------------------------------------------------

--
-- Table structure for table `django_migrations`
--

CREATE TABLE `django_migrations` (
  `id` int(11) NOT NULL,
  `app` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `applied` datetime(6) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `django_migrations`
--

INSERT INTO `django_migrations` (`id`, `app`, `name`, `applied`) VALUES
(1, 'contenttypes', '0001_initial', '2026-05-18 16:53:31.025135'),
(2, 'contenttypes', '0002_remove_content_type_name', '2026-05-18 16:53:31.059136'),
(3, 'auth', '0001_initial', '2026-05-18 16:53:31.173811'),
(4, 'auth', '0002_alter_permission_name_max_length', '2026-05-18 16:53:31.205813'),
(5, 'auth', '0003_alter_user_email_max_length', '2026-05-18 16:53:31.208814'),
(6, 'auth', '0004_alter_user_username_opts', '2026-05-18 16:53:31.212813'),
(7, 'auth', '0005_alter_user_last_login_null', '2026-05-18 16:53:31.215814'),
(8, 'auth', '0006_require_contenttypes_0002', '2026-05-18 16:53:31.216814'),
(9, 'auth', '0007_alter_validators_add_error_messages', '2026-05-18 16:53:31.220319'),
(10, 'auth', '0008_alter_user_username_max_length', '2026-05-18 16:53:31.222323'),
(11, 'auth', '0009_alter_user_last_name_max_length', '2026-05-18 16:53:31.225323'),
(12, 'auth', '0010_alter_group_name_max_length', '2026-05-18 16:53:31.229896'),
(13, 'auth', '0011_update_proxy_permissions', '2026-05-18 16:53:31.232900'),
(14, 'auth', '0012_alter_user_first_name_max_length', '2026-05-18 16:53:31.234900'),
(15, 'gym', '0001_initial', '2026-05-18 16:53:31.559442'),
(16, 'admin', '0001_initial', '2026-05-18 16:53:31.614442'),
(17, 'admin', '0002_logentry_remove_auto_add', '2026-05-18 16:53:31.618444'),
(18, 'admin', '0003_logentry_add_action_flag_choices', '2026-05-18 16:53:31.623442'),
(19, 'sessions', '0001_initial', '2026-05-18 16:53:31.635444'),
(20, 'gym', '0002_traineravailability', '2026-05-18 17:35:53.454284'),
(21, 'gym', '0003_trainerprofile_hourly_rate', '2026-05-18 18:07:06.601223');

-- --------------------------------------------------------

--
-- Table structure for table `django_session`
--

CREATE TABLE `django_session` (
  `session_key` varchar(40) NOT NULL,
  `session_data` longtext NOT NULL,
  `expire_date` datetime(6) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `django_session`
--

INSERT INTO `django_session` (`session_key`, `session_data`, `expire_date`) VALUES
('6stznt8oc1avwiv52q241qnp7jsldw8a', '.eJxVjDsOwjAQBe_iGlkb_7Ap6TlDtN7d4ABypDipEHdHllJA-2bmvdWI-1bGvck6zqwualCn3y0jPaV2wA-s90XTUrd1zror-qBN3xaW1_Vw_w4KttJrJEpoBwZJks52Iu9IgNhEcACTAzEcrKCDHHwmsZ5MDEg2ciTn1ecLBjQ4gA:1wP2T4:ZDmH5U1NVhGVGuPfgoIeS5zb7H_mRDBUPs0X91isUdg', '2026-06-01 18:13:30.589954');

-- --------------------------------------------------------

--
-- Table structure for table `gym_booking`
--

CREATE TABLE `gym_booking` (
  `booking_id` int(11) NOT NULL,
  `booking_date` datetime(6) NOT NULL,
  `booking_status` varchar(50) NOT NULL,
  `gym_class_id` int(11) NOT NULL,
  `member_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `gym_booking`
--

INSERT INTO `gym_booking` (`booking_id`, `booking_date`, `booking_status`, `gym_class_id`, `member_id`) VALUES
(1, '2026-05-18 16:53:40.538362', 'Confirmed', 1, 1),
(2, '2026-05-18 16:53:40.539362', 'Confirmed', 2, 1),
(3, '2026-05-18 16:53:40.539362', 'Confirmed', 1, 2),
(4, '2026-05-18 17:00:20.088511', 'Confirmed', 3, 1),
(5, '2026-05-18 18:22:37.623850', 'Confirmed', 4, 4);

-- --------------------------------------------------------

--
-- Table structure for table `gym_gymclass`
--

CREATE TABLE `gym_gymclass` (
  `class_id` int(11) NOT NULL,
  `class_name` varchar(255) NOT NULL,
  `description` longtext NOT NULL,
  `schedule_date` date NOT NULL,
  `start_time` time(6) NOT NULL,
  `end_time` time(6) NOT NULL,
  `capacity` int(11) NOT NULL,
  `location` varchar(255) NOT NULL,
  `is_active` tinyint(1) NOT NULL,
  `trainer_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `gym_gymclass`
--

INSERT INTO `gym_gymclass` (`class_id`, `class_name`, `description`, `schedule_date`, `start_time`, `end_time`, `capacity`, `location`, `is_active`, `trainer_id`) VALUES
(1, 'Yoga Basics', 'Beginner yoga.', '2026-05-19', '09:00:00.000000', '10:00:00.000000', 20, 'Room A', 1, 1),
(2, 'HIIT Training', 'High intensity.', '2026-05-19', '18:00:00.000000', '19:00:00.000000', 15, 'Room B', 1, 2),
(3, 'Pilates', 'Core strength.', '2026-05-20', '10:00:00.000000', '11:00:00.000000', 20, 'Room A', 1, 1),
(4, 'Weight Lifting', 'Strength building.', '2026-05-20', '19:00:00.000000', '20:00:00.000000', 10, 'Gym Floor', 1, 2),
(5, 'Advanced Yoga', 'Advanced poses.', '2026-05-21', '08:00:00.000000', '10:30:00.000000', 15, 'Room A', 1, 1);

-- --------------------------------------------------------

--
-- Table structure for table `gym_memberprofile`
--

CREATE TABLE `gym_memberprofile` (
  `member_id` int(11) NOT NULL,
  `contact` varchar(50) DEFAULT NULL,
  `date_of_birth` date DEFAULT NULL,
  `join_date` date NOT NULL,
  `user_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `gym_memberprofile`
--

INSERT INTO `gym_memberprofile` (`member_id`, `contact`, `date_of_birth`, `join_date`, `user_id`) VALUES
(1, '1234567822', '1991-01-01', '2026-05-18', 4),
(2, '1234567892', '1992-01-01', '2026-05-18', 5),
(3, '1234567893', '1993-01-01', '2026-05-18', 6),
(4, '1122334455', '2000-05-12', '2026-05-18', 7);

-- --------------------------------------------------------

--
-- Table structure for table `gym_membershipplan`
--

CREATE TABLE `gym_membershipplan` (
  `plan_id` int(11) NOT NULL,
  `plan_name` varchar(100) NOT NULL,
  `description` longtext NOT NULL,
  `price` decimal(10,2) NOT NULL,
  `duration` int(11) NOT NULL,
  `is_active` tinyint(1) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `gym_membershipplan`
--

INSERT INTO `gym_membershipplan` (`plan_id`, `plan_name`, `description`, `price`, `duration`, `is_active`) VALUES
(1, 'Basic', 'Standard access', 30.00, 30, 1),
(2, 'Gold', 'Full access', 50.00, 30, 1),
(3, 'Platinum', 'VIP access', 80.00, 30, 1);

-- --------------------------------------------------------

--
-- Table structure for table `gym_payment`
--

CREATE TABLE `gym_payment` (
  `payment_id` int(11) NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `payment_date` datetime(6) NOT NULL,
  `payment_status` varchar(50) NOT NULL,
  `subscription_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `gym_payment`
--

INSERT INTO `gym_payment` (`payment_id`, `amount`, `payment_date`, `payment_status`, `subscription_id`) VALUES
(1, 30.00, '2026-05-18 16:53:40.532349', 'Completed', 1),
(2, 50.00, '2026-05-18 16:53:40.533350', 'Completed', 2),
(3, 80.00, '2026-05-18 16:53:40.535356', 'Completed', 3),
(4, 50.00, '2026-05-18 18:20:28.808171', 'Completed', 4);

-- --------------------------------------------------------

--
-- Table structure for table `gym_payrollreport`
--

CREATE TABLE `gym_payrollreport` (
  `report_id` int(11) NOT NULL,
  `report_month` varchar(50) NOT NULL,
  `total_hours` decimal(5,2) NOT NULL,
  `total_pay` decimal(10,2) NOT NULL,
  `date` date NOT NULL,
  `notes` longtext DEFAULT NULL,
  `trainer_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `gym_payrollreport`
--

INSERT INTO `gym_payrollreport` (`report_id`, `report_month`, `total_hours`, `total_pay`, `date`, `notes`, `trainer_id`) VALUES
(6, '2026-05', 4.50, 225.00, '2026-05-18', 'Calculated: 3 classes at $50.00/hr rate.', 1),
(7, '2026-05', 2.00, 70.00, '2026-05-18', 'Calculated: 2 classes at $35.00/hr rate.', 2);

-- --------------------------------------------------------

--
-- Table structure for table `gym_subscription`
--

CREATE TABLE `gym_subscription` (
  `subscription_id` int(11) NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `status` varchar(50) NOT NULL,
  `member_id` int(11) NOT NULL,
  `plan_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `gym_subscription`
--

INSERT INTO `gym_subscription` (`subscription_id`, `start_date`, `end_date`, `status`, `member_id`, `plan_id`) VALUES
(1, '2026-05-18', '2026-06-17', 'Active', 1, 1),
(2, '2026-05-18', '2026-06-17', 'Active', 2, 2),
(3, '2026-05-18', '2026-06-17', 'Active', 3, 3),
(4, '2026-05-18', '2026-06-17', 'Active', 4, 2);

-- --------------------------------------------------------

--
-- Table structure for table `gym_traineravailability`
--

CREATE TABLE `gym_traineravailability` (
  `availability_id` int(11) NOT NULL,
  `available_date` date NOT NULL,
  `start_time` time(6) NOT NULL,
  `end_time` time(6) NOT NULL,
  `is_available` tinyint(1) NOT NULL,
  `trainer_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `gym_trainerprofile`
--

CREATE TABLE `gym_trainerprofile` (
  `trainer_id` int(11) NOT NULL,
  `specialization` varchar(255) NOT NULL,
  `user_id` int(11) NOT NULL,
  `hourly_rate` decimal(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `gym_trainerprofile`
--

INSERT INTO `gym_trainerprofile` (`trainer_id`, `specialization`, `user_id`, `hourly_rate`) VALUES
(1, 'Yoga & Pilates', 2, 50.00),
(2, 'HIIT & Strength', 3, 35.00);

-- --------------------------------------------------------

--
-- Table structure for table `gym_user`
--

CREATE TABLE `gym_user` (
  `password` varchar(128) NOT NULL,
  `last_login` datetime(6) DEFAULT NULL,
  `is_superuser` tinyint(1) NOT NULL,
  `first_name` varchar(150) NOT NULL,
  `last_name` varchar(150) NOT NULL,
  `is_staff` tinyint(1) NOT NULL,
  `is_active` tinyint(1) NOT NULL,
  `date_joined` datetime(6) NOT NULL,
  `user_id` int(11) NOT NULL,
  `email` varchar(254) NOT NULL,
  `name` varchar(255) NOT NULL,
  `role` varchar(20) NOT NULL,
  `created_at` datetime(6) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `gym_user`
--

INSERT INTO `gym_user` (`password`, `last_login`, `is_superuser`, `first_name`, `last_name`, `is_staff`, `is_active`, `date_joined`, `user_id`, `email`, `name`, `role`, `created_at`) VALUES
('pbkdf2_sha256$600000$M0gM7H1nD4Xy1inATKIuGq$XEQLLHgn4gonvlkGxf3DUKjQl3YXvQq4GWfQd7CZo3M=', '2026-05-18 18:13:30.587953', 0, '', '', 0, 1, '2026-05-18 16:53:39.540019', 1, 'manager@gym.com', 'Gym Manager', 'manager', '2026-05-18 16:53:39.703018'),
('pbkdf2_sha256$600000$OwP2ngVqo8umdtIKqdCODx$JpH3pzpW9iUgT93BolmdYEv/BGt5AauFZzVQImVPlgw=', NULL, 0, '', '', 0, 1, '2026-05-18 16:53:39.713019', 2, 'trainer1@gym.com', 'John Smith', 'trainer', '2026-05-18 16:53:39.873827'),
('pbkdf2_sha256$600000$LXxBDrJOskLMJtBCROwoFz$AtjbAOuvM+Zob2k2SpoZ7AXrxtu9VcbSW+YEMSaO6HI=', NULL, 0, '', '', 0, 1, '2026-05-18 16:53:39.874828', 3, 'trainer2@gym.com', 'Sarah Connor', 'trainer', '2026-05-18 16:53:40.034348'),
('pbkdf2_sha256$600000$H6yTbcw461hilp6mg54kF8$qQJScBnLTZ2vlycydC/65z0mIP9YZtmHpJiS8zfcJRg=', '2026-05-18 17:36:22.190207', 0, '', '', 0, 1, '2026-05-18 16:53:40.036349', 4, 'member1@gym.com', 'John Doe', 'member', '2026-05-18 16:53:40.199349'),
('pbkdf2_sha256$600000$GDELLvMi8tuuRP2Z2WfW24$jeis6/ydFqAOumiSHUkfoNyX7U8SMWZ0PQRmdxSJzx4=', NULL, 0, '', '', 0, 1, '2026-05-18 16:53:40.201349', 5, 'member2@gym.com', 'Billy', 'member', '2026-05-18 16:53:40.364348'),
('pbkdf2_sha256$600000$KiJSg7vADN4b1TQ7yg1LOQ$rDKTeWpm4hRl0SwE3L1t6rk08Md2BTxRXTAB0+gyTL8=', NULL, 0, '', '', 0, 1, '2026-05-18 16:53:40.365349', 6, 'member3@gym.com', 'Roger', 'member', '2026-05-18 16:53:40.527348'),
('pbkdf2_sha256$600000$Lx0s4eGmF7KWQSqW6TR688$7bsAVb0yiRUiQ832BCJMrTN60i3RPMqAaKRSaUZ/mtA=', '2026-05-18 18:13:09.512759', 0, '', '', 0, 1, '2026-05-18 18:13:09.309811', 7, 'max@mail.com', 'Max', 'member', '2026-05-18 18:13:09.505758');

-- --------------------------------------------------------

--
-- Table structure for table `gym_user_groups`
--

CREATE TABLE `gym_user_groups` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `group_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `gym_user_user_permissions`
--

CREATE TABLE `gym_user_user_permissions` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `permission_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `auth_group`
--
ALTER TABLE `auth_group`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `name` (`name`);

--
-- Indexes for table `auth_group_permissions`
--
ALTER TABLE `auth_group_permissions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `auth_group_permissions_group_id_permission_id_0cd325b0_uniq` (`group_id`,`permission_id`),
  ADD KEY `auth_group_permissio_permission_id_84c5c92e_fk_auth_perm` (`permission_id`);

--
-- Indexes for table `auth_permission`
--
ALTER TABLE `auth_permission`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `auth_permission_content_type_id_codename_01ab375a_uniq` (`content_type_id`,`codename`);

--
-- Indexes for table `django_admin_log`
--
ALTER TABLE `django_admin_log`
  ADD PRIMARY KEY (`id`),
  ADD KEY `django_admin_log_content_type_id_c4bce8eb_fk_django_co` (`content_type_id`),
  ADD KEY `django_admin_log_user_id_c564eba6_fk_gym_user_user_id` (`user_id`);

--
-- Indexes for table `django_content_type`
--
ALTER TABLE `django_content_type`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `django_content_type_app_label_model_76bd3d3b_uniq` (`app_label`,`model`);

--
-- Indexes for table `django_migrations`
--
ALTER TABLE `django_migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `django_session`
--
ALTER TABLE `django_session`
  ADD PRIMARY KEY (`session_key`),
  ADD KEY `django_session_expire_date_a5c62663` (`expire_date`);

--
-- Indexes for table `gym_booking`
--
ALTER TABLE `gym_booking`
  ADD PRIMARY KEY (`booking_id`),
  ADD KEY `gym_booking_gym_class_id_d5d584e7_fk_gym_gymclass_class_id` (`gym_class_id`),
  ADD KEY `gym_booking_member_id_6b296c82_fk_gym_memberprofile_member_id` (`member_id`);

--
-- Indexes for table `gym_gymclass`
--
ALTER TABLE `gym_gymclass`
  ADD PRIMARY KEY (`class_id`),
  ADD KEY `gym_gymclass_trainer_id_6a0d46ea_fk_gym_train` (`trainer_id`);

--
-- Indexes for table `gym_memberprofile`
--
ALTER TABLE `gym_memberprofile`
  ADD PRIMARY KEY (`member_id`),
  ADD UNIQUE KEY `user_id` (`user_id`);

--
-- Indexes for table `gym_membershipplan`
--
ALTER TABLE `gym_membershipplan`
  ADD PRIMARY KEY (`plan_id`),
  ADD UNIQUE KEY `plan_name` (`plan_name`);

--
-- Indexes for table `gym_payment`
--
ALTER TABLE `gym_payment`
  ADD PRIMARY KEY (`payment_id`),
  ADD KEY `gym_payment_subscription_id_22713beb_fk_gym_subsc` (`subscription_id`);

--
-- Indexes for table `gym_payrollreport`
--
ALTER TABLE `gym_payrollreport`
  ADD PRIMARY KEY (`report_id`),
  ADD KEY `gym_payrollreport_trainer_id_b721f663_fk_gym_train` (`trainer_id`);

--
-- Indexes for table `gym_subscription`
--
ALTER TABLE `gym_subscription`
  ADD PRIMARY KEY (`subscription_id`),
  ADD KEY `gym_subscription_member_id_489725ed_fk_gym_membe` (`member_id`),
  ADD KEY `gym_subscription_plan_id_31cb37e7_fk_gym_membershipplan_plan_id` (`plan_id`);

--
-- Indexes for table `gym_traineravailability`
--
ALTER TABLE `gym_traineravailability`
  ADD PRIMARY KEY (`availability_id`),
  ADD KEY `gym_traineravailabil_trainer_id_24a4fd1c_fk_gym_train` (`trainer_id`);

--
-- Indexes for table `gym_trainerprofile`
--
ALTER TABLE `gym_trainerprofile`
  ADD PRIMARY KEY (`trainer_id`),
  ADD UNIQUE KEY `user_id` (`user_id`);

--
-- Indexes for table `gym_user`
--
ALTER TABLE `gym_user`
  ADD PRIMARY KEY (`user_id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Indexes for table `gym_user_groups`
--
ALTER TABLE `gym_user_groups`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `gym_user_groups_user_id_group_id_82959337_uniq` (`user_id`,`group_id`),
  ADD KEY `gym_user_groups_group_id_6803f18f_fk_auth_group_id` (`group_id`);

--
-- Indexes for table `gym_user_user_permissions`
--
ALTER TABLE `gym_user_user_permissions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `gym_user_user_permissions_user_id_permission_id_eac37047_uniq` (`user_id`,`permission_id`),
  ADD KEY `gym_user_user_permis_permission_id_4081d95d_fk_auth_perm` (`permission_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `auth_group`
--
ALTER TABLE `auth_group`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `auth_group_permissions`
--
ALTER TABLE `auth_group_permissions`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `auth_permission`
--
ALTER TABLE `auth_permission`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=61;

--
-- AUTO_INCREMENT for table `django_admin_log`
--
ALTER TABLE `django_admin_log`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `django_content_type`
--
ALTER TABLE `django_content_type`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- AUTO_INCREMENT for table `django_migrations`
--
ALTER TABLE `django_migrations`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=22;

--
-- AUTO_INCREMENT for table `gym_booking`
--
ALTER TABLE `gym_booking`
  MODIFY `booking_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `gym_gymclass`
--
ALTER TABLE `gym_gymclass`
  MODIFY `class_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `gym_memberprofile`
--
ALTER TABLE `gym_memberprofile`
  MODIFY `member_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `gym_membershipplan`
--
ALTER TABLE `gym_membershipplan`
  MODIFY `plan_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `gym_payment`
--
ALTER TABLE `gym_payment`
  MODIFY `payment_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `gym_payrollreport`
--
ALTER TABLE `gym_payrollreport`
  MODIFY `report_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `gym_subscription`
--
ALTER TABLE `gym_subscription`
  MODIFY `subscription_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `gym_traineravailability`
--
ALTER TABLE `gym_traineravailability`
  MODIFY `availability_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `gym_trainerprofile`
--
ALTER TABLE `gym_trainerprofile`
  MODIFY `trainer_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `gym_user`
--
ALTER TABLE `gym_user`
  MODIFY `user_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `gym_user_groups`
--
ALTER TABLE `gym_user_groups`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `gym_user_user_permissions`
--
ALTER TABLE `gym_user_user_permissions`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `auth_group_permissions`
--
ALTER TABLE `auth_group_permissions`
  ADD CONSTRAINT `auth_group_permissio_permission_id_84c5c92e_fk_auth_perm` FOREIGN KEY (`permission_id`) REFERENCES `auth_permission` (`id`),
  ADD CONSTRAINT `auth_group_permissions_group_id_b120cbf9_fk_auth_group_id` FOREIGN KEY (`group_id`) REFERENCES `auth_group` (`id`);

--
-- Constraints for table `auth_permission`
--
ALTER TABLE `auth_permission`
  ADD CONSTRAINT `auth_permission_content_type_id_2f476e4b_fk_django_co` FOREIGN KEY (`content_type_id`) REFERENCES `django_content_type` (`id`);

--
-- Constraints for table `django_admin_log`
--
ALTER TABLE `django_admin_log`
  ADD CONSTRAINT `django_admin_log_content_type_id_c4bce8eb_fk_django_co` FOREIGN KEY (`content_type_id`) REFERENCES `django_content_type` (`id`),
  ADD CONSTRAINT `django_admin_log_user_id_c564eba6_fk_gym_user_user_id` FOREIGN KEY (`user_id`) REFERENCES `gym_user` (`user_id`);

--
-- Constraints for table `gym_booking`
--
ALTER TABLE `gym_booking`
  ADD CONSTRAINT `gym_booking_gym_class_id_d5d584e7_fk_gym_gymclass_class_id` FOREIGN KEY (`gym_class_id`) REFERENCES `gym_gymclass` (`class_id`),
  ADD CONSTRAINT `gym_booking_member_id_6b296c82_fk_gym_memberprofile_member_id` FOREIGN KEY (`member_id`) REFERENCES `gym_memberprofile` (`member_id`);

--
-- Constraints for table `gym_gymclass`
--
ALTER TABLE `gym_gymclass`
  ADD CONSTRAINT `gym_gymclass_trainer_id_6a0d46ea_fk_gym_train` FOREIGN KEY (`trainer_id`) REFERENCES `gym_trainerprofile` (`trainer_id`);

--
-- Constraints for table `gym_memberprofile`
--
ALTER TABLE `gym_memberprofile`
  ADD CONSTRAINT `gym_memberprofile_user_id_96019224_fk_gym_user_user_id` FOREIGN KEY (`user_id`) REFERENCES `gym_user` (`user_id`);

--
-- Constraints for table `gym_payment`
--
ALTER TABLE `gym_payment`
  ADD CONSTRAINT `gym_payment_subscription_id_22713beb_fk_gym_subsc` FOREIGN KEY (`subscription_id`) REFERENCES `gym_subscription` (`subscription_id`);

--
-- Constraints for table `gym_payrollreport`
--
ALTER TABLE `gym_payrollreport`
  ADD CONSTRAINT `gym_payrollreport_trainer_id_b721f663_fk_gym_train` FOREIGN KEY (`trainer_id`) REFERENCES `gym_trainerprofile` (`trainer_id`);

--
-- Constraints for table `gym_subscription`
--
ALTER TABLE `gym_subscription`
  ADD CONSTRAINT `gym_subscription_member_id_489725ed_fk_gym_membe` FOREIGN KEY (`member_id`) REFERENCES `gym_memberprofile` (`member_id`),
  ADD CONSTRAINT `gym_subscription_plan_id_31cb37e7_fk_gym_membershipplan_plan_id` FOREIGN KEY (`plan_id`) REFERENCES `gym_membershipplan` (`plan_id`);

--
-- Constraints for table `gym_traineravailability`
--
ALTER TABLE `gym_traineravailability`
  ADD CONSTRAINT `gym_traineravailabil_trainer_id_24a4fd1c_fk_gym_train` FOREIGN KEY (`trainer_id`) REFERENCES `gym_trainerprofile` (`trainer_id`);

--
-- Constraints for table `gym_trainerprofile`
--
ALTER TABLE `gym_trainerprofile`
  ADD CONSTRAINT `gym_trainerprofile_user_id_7713f749_fk_gym_user_user_id` FOREIGN KEY (`user_id`) REFERENCES `gym_user` (`user_id`);

--
-- Constraints for table `gym_user_groups`
--
ALTER TABLE `gym_user_groups`
  ADD CONSTRAINT `gym_user_groups_group_id_6803f18f_fk_auth_group_id` FOREIGN KEY (`group_id`) REFERENCES `auth_group` (`id`),
  ADD CONSTRAINT `gym_user_groups_user_id_91749750_fk_gym_user_user_id` FOREIGN KEY (`user_id`) REFERENCES `gym_user` (`user_id`);

--
-- Constraints for table `gym_user_user_permissions`
--
ALTER TABLE `gym_user_user_permissions`
  ADD CONSTRAINT `gym_user_user_permis_permission_id_4081d95d_fk_auth_perm` FOREIGN KEY (`permission_id`) REFERENCES `auth_permission` (`id`),
  ADD CONSTRAINT `gym_user_user_permissions_user_id_3e00f7b3_fk_gym_user_user_id` FOREIGN KEY (`user_id`) REFERENCES `gym_user` (`user_id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
