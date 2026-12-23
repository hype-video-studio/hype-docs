-- Hype Video Studio / 09 DB Schema / 2026-12-23
-- MySQL 8.4 / hype-be 8dc0b92 / Flyway V1-V30
-- 빈 데이터베이스를 선택한 후 한 번만 실행한다. 기존 테이블을 삭제하지 않는다.
-- 14 tables, 124 columns, 11 foreign keys. No seed, user, session or Flyway history records.
-- SQL 검토 전용 독립 경로다. 애플리케이션은 별도의 빈 DB에서 Flyway로 초기화한다.
SET NAMES utf8mb4;

-- 1. 계정과 인증
CREATE TABLE `users` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `google_sub` varchar(255) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL,
  `email` varchar(320) DEFAULT NULL,
  `is_admin` tinyint NOT NULL DEFAULT '0',
  `guest_number` char(7) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL,
  `guest_name` varchar(40) DEFAULT NULL,
  `guest_password_hash` varchar(60) CHARACTER SET ascii COLLATE ascii_general_ci DEFAULT NULL,
  `video_completed_on` date DEFAULT NULL,
  `pending_video` char(36) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL,
  `video_lease_until` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `google_sub` (`google_sub`),
  UNIQUE KEY `guest_number` (`guest_number`),
  CONSTRAINT `chk_users_identity` CHECK ((((`google_sub` is not null) and (`email` is not null) and (`guest_number` is null) and (`guest_name` is null) and (`guest_password_hash` is null)) or ((`google_sub` is null) and (`email` is null) and (`guest_number` is not null) and (`guest_name` is not null) and (`guest_password_hash` is not null)))),
  CONSTRAINT `users_chk_1` CHECK ((`is_admin` in (0,1)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `SPRING_SESSION` (
  `PRIMARY_ID` char(36) NOT NULL,
  `SESSION_ID` char(36) NOT NULL,
  `CREATION_TIME` bigint NOT NULL,
  `LAST_ACCESS_TIME` bigint NOT NULL,
  `MAX_INACTIVE_INTERVAL` int NOT NULL,
  `EXPIRY_TIME` bigint NOT NULL,
  `PRINCIPAL_NAME` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`PRIMARY_ID`),
  UNIQUE KEY `SPRING_SESSION_IX1` (`SESSION_ID`),
  KEY `SPRING_SESSION_IX2` (`EXPIRY_TIME`),
  KEY `SPRING_SESSION_IX3` (`PRINCIPAL_NAME`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ROW_FORMAT=DYNAMIC;

CREATE TABLE `SPRING_SESSION_ATTRIBUTES` (
  `SESSION_PRIMARY_ID` char(36) NOT NULL,
  `ATTRIBUTE_NAME` varchar(200) NOT NULL,
  `ATTRIBUTE_BYTES` blob NOT NULL,
  PRIMARY KEY (`SESSION_PRIMARY_ID`,`ATTRIBUTE_NAME`),
  CONSTRAINT `SPRING_SESSION_ATTRIBUTES_FK` FOREIGN KEY (`SESSION_PRIMARY_ID`) REFERENCES `SPRING_SESSION` (`PRIMARY_ID`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ROW_FORMAT=DYNAMIC;


-- 2. 관광 근거 자료
CREATE TABLE `tourism_places` (
  `content_id` int unsigned NOT NULL,
  `content_type_id` tinyint unsigned NOT NULL,
  `title` varchar(255) NOT NULL,
  `region_code` varchar(10) DEFAULT NULL,
  `district_code` varchar(10) DEFAULT NULL,
  `category_1` varchar(16) DEFAULT NULL,
  `category_2` varchar(16) DEFAULT NULL,
  `category_3` varchar(16) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `address_detail` varchar(255) DEFAULT NULL,
  `zipcode` varchar(16) DEFAULT NULL,
  `longitude` decimal(22,18) DEFAULT NULL,
  `latitude` decimal(22,18) DEFAULT NULL,
  `phone` varchar(255) DEFAULT NULL,
  `homepage` text,
  `overview` text,
  `image_url` text,
  `thumbnail_url` text,
  `image_license` varchar(32) DEFAULT NULL,
  `source_modified_at` datetime NOT NULL,
  `snapshot_date` date NOT NULL,
  `source_listing` json NOT NULL,
  `common_details` json DEFAULT NULL,
  `visit_info` json DEFAULT NULL,
  `additional_info` json DEFAULT NULL,
  `images` json DEFAULT NULL,
  PRIMARY KEY (`content_id`),
  KEY `idx_tourism_places_region` (`region_code`,`district_code`,`content_type_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


-- 3. 프로젝트와 제작
CREATE TABLE `flow` (
  `id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `prompt` mediumtext NOT NULL,
  `user_id` bigint DEFAULT NULL,
  `ideas` json DEFAULT NULL,
  `created_at` datetime(6) DEFAULT NULL,
  `deleted_at` datetime(6) DEFAULT NULL,
  `display_name` varchar(100) DEFAULT NULL,
  `edited_at` datetime(6) DEFAULT NULL,
  `planning_thread` json DEFAULT NULL,
  `planning_token` char(36) DEFAULT NULL,
  `planning_until` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `owner_library` (`user_id`,`deleted_at`,`edited_at`),
  CONSTRAINT `fk_flow_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `flow_studio` (
  `flow_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `status` varchar(24) NOT NULL,
  `selection` json NOT NULL,
  `script` json DEFAULT NULL,
  `assets` json DEFAULT NULL,
  `error_code` varchar(32) DEFAULT NULL,
  `audio_upload` char(36) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL,
  `next_run` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `lease_until` datetime(6) DEFAULT NULL,
  `lease_token` char(36) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL,
  `script_provider` varchar(80) DEFAULT NULL,
  `render_id` char(36) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL,
  `published_render_id` char(36) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL,
  `replaced_segments` json DEFAULT NULL,
  `previous_photo` json DEFAULT NULL,
  `changed_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `provider_draft` json DEFAULT NULL,
  `production` json DEFAULT NULL,
  `production_due` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`flow_id`),
  KEY `idx_studio_work` (`status`,`next_run`),
  KEY `production_queue` (`production_due`),
  CONSTRAINT `fk_studio_flow` FOREIGN KEY (`flow_id`) REFERENCES `flow` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `studio_video_version` (
  `flow_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `legacy` tinyint(1) NOT NULL,
  `selection` json NOT NULL,
  `script` json NOT NULL,
  `assets` json NOT NULL,
  `audio_upload` char(36) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL,
  `replaced_segments` json DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`flow_id`,`id`),
  CONSTRAINT `fk_studio_video_version` FOREIGN KEY (`flow_id`) REFERENCES `flow_studio` (`flow_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `studio_external_video` (
  `sequence_id` bigint NOT NULL AUTO_INCREMENT,
  `id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `source_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `request_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `snapshot` json NOT NULL,
  `phase` varchar(16) NOT NULL,
  `position_idx` smallint NOT NULL DEFAULT '0',
  `revision` bigint NOT NULL DEFAULT '0',
  `ticket` varchar(100) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL,
  `error_code` varchar(32) DEFAULT NULL,
  `touched_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`sequence_id`),
  UNIQUE KEY `id` (`id`),
  UNIQUE KEY `external_approval` (`source_id`,`request_id`),
  KEY `external_latest` (`source_id`,`sequence_id`),
  CONSTRAINT `studio_external_video_ibfk_1` FOREIGN KEY (`source_id`) REFERENCES `flow` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


-- 4. 미디어와 편집
CREATE TABLE `studio_audio_media` (
  `flow_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `name` varchar(160) NOT NULL,
  `duration_frames` int unsigned NOT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`flow_id`,`id`),
  CONSTRAINT `studio_audio_media_ibfk_1` FOREIGN KEY (`flow_id`) REFERENCES `flow` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `studio_visual_media` (
  `flow_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `name` varchar(140) NOT NULL,
  `kind` varchar(12) NOT NULL,
  `duration_frames` int unsigned NOT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`flow_id`,`id`),
  CONSTRAINT `fk_studio_visual_media_flow` FOREIGN KEY (`flow_id`) REFERENCES `flow` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `studio_audio_edit` (
  `flow_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `revision` bigint NOT NULL,
  `keep_original` tinyint(1) NOT NULL,
  `clips` json NOT NULL,
  PRIMARY KEY (`flow_id`),
  CONSTRAINT `studio_audio_edit_ibfk_1` FOREIGN KEY (`flow_id`) REFERENCES `flow` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `studio_picture_timeline` (
  `flow_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `source_key` varchar(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `revision` bigint NOT NULL,
  `clips` json NOT NULL,
  `markers` json NOT NULL,
  `captions` json DEFAULT NULL,
  `visuals` json DEFAULT NULL,
  PRIMARY KEY (`flow_id`,`source_key`),
  CONSTRAINT `studio_picture_timeline_ibfk_1` FOREIGN KEY (`flow_id`) REFERENCES `flow` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `studio_edit_request` (
  `owner_id` bigint NOT NULL,
  `request_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  PRIMARY KEY (`owner_id`,`request_id`),
  CONSTRAINT `studio_edit_request_ibfk_1` FOREIGN KEY (`owner_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `studio_export_history` (
  `flow_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `id` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `saved_at` timestamp(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `snapshot` json NOT NULL,
  PRIMARY KEY (`flow_id`,`id`),
  KEY `export_order` (`flow_id`,`saved_at`,`id`),
  CONSTRAINT `studio_export_history_ibfk_1` FOREIGN KEY (`flow_id`) REFERENCES `flow` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
