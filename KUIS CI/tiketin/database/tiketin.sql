-- TIKETIN database schema (PRD v1.0, section 8)
-- Target: MySQL 8.0.16+ / MariaDB 10.4+ (CHECK constraints are enforced from those versions)
-- Run once on an empty server. Tables are created in FK order.

CREATE DATABASE IF NOT EXISTS tiketin
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE tiketin;

-- 1. roles
CREATE TABLE roles (
  id          TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  role_name   VARCHAR(30)  NOT NULL,
  description VARCHAR(255) NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_roles_name (role_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. users
CREATE TABLE users (
  id         BIGINT UNSIGNED  NOT NULL AUTO_INCREMENT,
  role_id    TINYINT UNSIGNED NOT NULL,
  name       VARCHAR(100) NOT NULL,
  email      VARCHAR(150) NOT NULL,
  password   VARCHAR(255) NOT NULL COMMENT 'password_hash() output, never plain text',
  phone      VARCHAR(20)  NULL,
  status     ENUM('active','inactive') NOT NULL DEFAULT 'active',
  created_at DATETIME NULL,
  updated_at DATETIME NULL,
  deleted_at DATETIME NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_users_email (email),
  KEY idx_users_role (role_id),
  CONSTRAINT fk_users_role FOREIGN KEY (role_id) REFERENCES roles (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. event_categories
CREATE TABLE event_categories (
  id            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  category_name VARCHAR(100) NOT NULL,
  description   VARCHAR(255) NULL,
  created_at    DATETIME NULL,
  updated_at    DATETIME NULL,
  deleted_at    DATETIME NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_event_categories_name (category_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. events
CREATE TABLE events (
  id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  organizer_id BIGINT UNSIGNED NOT NULL,
  category_id  INT UNSIGNED    NOT NULL,
  event_name   VARCHAR(150) NOT NULL,
  slug         VARCHAR(180) NOT NULL,
  description  TEXT NULL,
  poster       VARCHAR(255) NULL COMMENT 'random file name under public/uploads',
  event_date   DATE NOT NULL,
  start_time   TIME NOT NULL,
  end_time     TIME NULL,
  venue        VARCHAR(150) NOT NULL,
  address      VARCHAR(255) NOT NULL,
  status       ENUM('draft','pending','published','archived') NOT NULL DEFAULT 'draft',
  created_at   DATETIME NULL,
  updated_at   DATETIME NULL,
  deleted_at   DATETIME NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_events_slug (slug),
  KEY idx_events_organizer (organizer_id),
  KEY idx_events_category (category_id),
  KEY idx_events_status_date (status, event_date),
  CONSTRAINT fk_events_organizer FOREIGN KEY (organizer_id) REFERENCES users (id),
  CONSTRAINT fk_events_category  FOREIGN KEY (category_id)  REFERENCES event_categories (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. ticket_categories
-- Available = quota - reserved_qty - sold_qty; the CHECK makes overselling impossible at DB level.
CREATE TABLE ticket_categories (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  event_id      BIGINT UNSIGNED NOT NULL,
  ticket_name   VARCHAR(100)  NOT NULL,
  price         DECIMAL(12,2) NOT NULL,
  quota         INT UNSIGNED  NOT NULL,
  reserved_qty  INT UNSIGNED  NOT NULL DEFAULT 0,
  sold_qty      INT UNSIGNED  NOT NULL DEFAULT 0,
  max_per_order SMALLINT UNSIGNED NOT NULL DEFAULT 5,
  sale_start    DATETIME NOT NULL,
  sale_end      DATETIME NOT NULL,
  status        ENUM('active','inactive') NOT NULL DEFAULT 'active',
  created_at    DATETIME NULL,
  updated_at    DATETIME NULL,
  deleted_at    DATETIME NULL,
  PRIMARY KEY (id),
  KEY idx_ticket_categories_event (event_id),
  CONSTRAINT fk_ticket_categories_event FOREIGN KEY (event_id) REFERENCES events (id),
  CONSTRAINT chk_tc_price CHECK (price >= 0),
  CONSTRAINT chk_tc_stock CHECK (reserved_qty + sold_qty <= quota),
  CONSTRAINT chk_tc_max   CHECK (max_per_order >= 1),
  CONSTRAINT chk_tc_sale  CHECK (sale_end > sale_start)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. bookings
CREATE TABLE bookings (
  id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  booking_code VARCHAR(30) NOT NULL,
  user_id      BIGINT UNSIGNED NOT NULL,
  event_id     BIGINT UNSIGNED NOT NULL,
  booking_date DATETIME NOT NULL,
  subtotal     DECIMAL(12,2) NOT NULL,
  admin_fee    DECIMAL(12,2) NOT NULL DEFAULT 0,
  discount     DECIMAL(12,2) NOT NULL DEFAULT 0,
  total_amount DECIMAL(12,2) NOT NULL COMMENT 'subtotal + admin_fee - discount',
  status       ENUM('pending','paid','expired','cancelled','refunded') NOT NULL DEFAULT 'pending',
  expired_at   DATETIME NOT NULL COMMENT 'booking_date + 15 min by default',
  created_at   DATETIME NULL,
  updated_at   DATETIME NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_bookings_code (booking_code),
  KEY idx_bookings_user (user_id),
  KEY idx_bookings_event (event_id),
  KEY idx_bookings_status_expiry (status, expired_at),
  CONSTRAINT fk_bookings_user  FOREIGN KEY (user_id)  REFERENCES users (id),
  CONSTRAINT fk_bookings_event FOREIGN KEY (event_id) REFERENCES events (id),
  CONSTRAINT chk_bookings_total CHECK (total_amount = subtotal + admin_fee - discount AND total_amount >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. booking_items (unit_price is the price snapshot at booking time)
CREATE TABLE booking_items (
  id                 BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  booking_id         BIGINT UNSIGNED NOT NULL,
  ticket_category_id BIGINT UNSIGNED NOT NULL,
  quantity           SMALLINT UNSIGNED NOT NULL,
  unit_price         DECIMAL(12,2) NOT NULL,
  subtotal           DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_booking_items (booking_id, ticket_category_id),
  KEY idx_booking_items_tc (ticket_category_id),
  CONSTRAINT fk_booking_items_booking FOREIGN KEY (booking_id)         REFERENCES bookings (id) ON DELETE CASCADE,
  CONSTRAINT fk_booking_items_tc      FOREIGN KEY (ticket_category_id) REFERENCES ticket_categories (id),
  CONSTRAINT chk_bi_qty      CHECK (quantity >= 1),
  CONSTRAINT chk_bi_subtotal CHECK (subtotal = unit_price * quantity)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 8. payments
-- Many attempts per booking allowed; paid_booking_id makes a 2nd 'paid' row for the same booking fail.
CREATE TABLE payments (
  id                BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  booking_id        BIGINT UNSIGNED NOT NULL,
  payment_reference VARCHAR(100) NOT NULL,
  payment_method    VARCHAR(30)  NOT NULL COMMENT 'va, qris, ewallet, bank_transfer, manual',
  amount            DECIMAL(12,2) NOT NULL,
  payment_status    ENUM('pending','paid','failed','expired','refunded') NOT NULL DEFAULT 'pending',
  paid_at           DATETIME NULL,
  created_at        DATETIME NULL,
  updated_at        DATETIME NULL,
  paid_booking_id   BIGINT UNSIGNED AS (IF(payment_status = 'paid', booking_id, NULL)) STORED,
  PRIMARY KEY (id),
  UNIQUE KEY uq_payments_reference (payment_reference),
  UNIQUE KEY uq_payments_one_paid (paid_booking_id),
  KEY idx_payments_booking (booking_id),
  KEY idx_payments_status (payment_status),
  CONSTRAINT fk_payments_booking FOREIGN KEY (booking_id) REFERENCES bookings (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 9. e_tickets (one row = one attendee = one check-in)
CREATE TABLE e_tickets (
  id              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  booking_item_id BIGINT UNSIGNED NOT NULL,
  ticket_code     VARCHAR(30)  NOT NULL,
  attendee_name   VARCHAR(100) NOT NULL,
  attendee_email  VARCHAR(150) NULL,
  qr_token        CHAR(64)     NOT NULL COMMENT 'bin2hex(random_bytes(32)), never sequential',
  status          ENUM('valid','used','cancelled') NOT NULL DEFAULT 'valid',
  issued_at       DATETIME NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_e_tickets_code (ticket_code),
  UNIQUE KEY uq_e_tickets_qr (qr_token),
  KEY idx_e_tickets_item (booking_item_id),
  CONSTRAINT fk_e_tickets_item FOREIGN KEY (booking_item_id) REFERENCES booking_items (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 10. check_ins (rejected scans are logged too; only one 'success' per ticket is allowed)
CREATE TABLE check_ins (
  id                BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  e_ticket_id       BIGINT UNSIGNED NOT NULL,
  officer_id        BIGINT UNSIGNED NOT NULL,
  checkin_time      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  status            ENUM('success','rejected') NOT NULL,
  success_ticket_id BIGINT UNSIGNED AS (IF(status = 'success', e_ticket_id, NULL)) STORED,
  PRIMARY KEY (id),
  UNIQUE KEY uq_check_ins_one_success (success_ticket_id),
  KEY idx_check_ins_ticket (e_ticket_id),
  KEY idx_check_ins_officer (officer_id),
  CONSTRAINT fk_check_ins_ticket  FOREIGN KEY (e_ticket_id) REFERENCES e_tickets (id),
  CONSTRAINT fk_check_ins_officer FOREIGN KEY (officer_id)  REFERENCES users (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 11. payment_logs (gateway_event_id unique = callback idempotency)
CREATE TABLE payment_logs (
  id               BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  payment_id       BIGINT UNSIGNED NULL COMMENT 'NULL when the callback matched no payment',
  gateway_event_id VARCHAR(100) NOT NULL,
  payload          JSON NOT NULL,
  signature_valid  TINYINT(1) NOT NULL DEFAULT 0,
  processed_at     DATETIME NULL,
  created_at       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_payment_logs_event (gateway_event_id),
  KEY idx_payment_logs_payment (payment_id),
  CONSTRAINT fk_payment_logs_payment FOREIGN KEY (payment_id) REFERENCES payments (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 12. activity_logs
CREATE TABLE activity_logs (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id     BIGINT UNSIGNED NULL,
  activity    VARCHAR(100) NOT NULL,
  description TEXT NULL,
  ip_address  VARCHAR(45) NULL,
  created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_activity_logs_user (user_id, created_at),
  CONSTRAINT fk_activity_logs_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 13. event_officers
CREATE TABLE event_officers (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  event_id    BIGINT UNSIGNED NOT NULL,
  officer_id  BIGINT UNSIGNED NOT NULL,
  assigned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_event_officers (event_id, officer_id),
  KEY idx_event_officers_officer (officer_id),
  CONSTRAINT fk_event_officers_event   FOREIGN KEY (event_id)   REFERENCES events (id) ON DELETE CASCADE,
  CONSTRAINT fk_event_officers_officer FOREIGN KEY (officer_id) REFERENCES users (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Seed: the four PRD roles (ids are relied on by the app)
INSERT INTO roles (id, role_name, description) VALUES
  (1, 'admin',     'Super Admin: full access'),
  (2, 'organizer', 'Event Organizer: own events only'),
  (3, 'officer',   'Ticket Officer: QR check-in for assigned events'),
  (4, 'customer',  'Customer: browse, book, pay, e-ticket');
