-- MySQL Workbench Forward Engineering

SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0;
SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0;
SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';

-- -----------------------------------------------------
-- Schema mydb
-- -----------------------------------------------------
-- -----------------------------------------------------
-- Schema animators_db
-- -----------------------------------------------------
DROP SCHEMA IF EXISTS `animators_db` ;

-- -----------------------------------------------------
-- Schema animators_db
-- -----------------------------------------------------
CREATE SCHEMA IF NOT EXISTS `animators_db` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci ;
USE `animators_db` ;

-- -----------------------------------------------------
-- Table `animators_db`.`addresses`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `animators_db`.`addresses` (
  `address_id` INT NOT NULL AUTO_INCREMENT,
  `city` VARCHAR(50) NOT NULL,
  `street` VARCHAR(100) NOT NULL,
  `building` VARCHAR(20) NOT NULL,
  `place_name` VARCHAR(100) NULL DEFAULT NULL,
  PRIMARY KEY (`address_id`),
  INDEX `idx_addresses_city` (`city` ASC) VISIBLE)
ENGINE = InnoDB
AUTO_INCREMENT = 8
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_unicode_ci;


-- -----------------------------------------------------
-- Table `animators_db`.`agencies`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `animators_db`.`agencies` (
  `agency_id` INT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(100) NOT NULL,
  `phone` VARCHAR(20) NOT NULL,
  `email` VARCHAR(100) NULL DEFAULT NULL,
  `city` VARCHAR(50) NOT NULL,
  PRIMARY KEY (`agency_id`),
  UNIQUE INDEX `uq_agencies_name` (`name` ASC) VISIBLE,
  UNIQUE INDEX `uq_agencies_phone` (`phone` ASC) VISIBLE)
ENGINE = InnoDB
AUTO_INCREMENT = 6
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_unicode_ci;


-- -----------------------------------------------------
-- Table `animators_db`.`animators`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `animators_db`.`animators` (
  `animator_id` INT NOT NULL AUTO_INCREMENT,
  `first_name` VARCHAR(50) NOT NULL,
  `last_name` VARCHAR(50) NOT NULL,
  `phone` VARCHAR(20) NOT NULL,
  `email` VARCHAR(100) NULL DEFAULT NULL,
  `hourly_rate` DECIMAL(8,2) NOT NULL,
  PRIMARY KEY (`animator_id`),
  UNIQUE INDEX `uq_animators_phone` (`phone` ASC) VISIBLE,
  INDEX `idx_animators_name` (`last_name` ASC, `first_name` ASC) VISIBLE)
ENGINE = InnoDB
AUTO_INCREMENT = 9
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_unicode_ci;


-- -----------------------------------------------------
-- Table `animators_db`.`agency_animators`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `animators_db`.`agency_animators` (
  `agency_id` INT NOT NULL,
  `animator_id` INT NOT NULL,
  `cooperation_start` DATE NOT NULL,
  PRIMARY KEY (`agency_id`, `animator_id`),
  INDEX `fk_aa_animator` (`animator_id` ASC) VISIBLE,
  CONSTRAINT `fk_aa_agency`
    FOREIGN KEY (`agency_id`)
    REFERENCES `animators_db`.`agencies` (`agency_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT `fk_aa_animator`
    FOREIGN KEY (`animator_id`)
    REFERENCES `animators_db`.`animators` (`animator_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE)
ENGINE = InnoDB
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_unicode_ci;


-- -----------------------------------------------------
-- Table `animators_db`.`specializations`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `animators_db`.`specializations` (
  `specialization_id` INT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(50) NOT NULL,
  PRIMARY KEY (`specialization_id`),
  UNIQUE INDEX `uq_specializations_name` (`name` ASC) VISIBLE)
ENGINE = InnoDB
AUTO_INCREMENT = 7
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_unicode_ci;


-- -----------------------------------------------------
-- Table `animators_db`.`animator_specializations`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `animators_db`.`animator_specializations` (
  `animator_id` INT NOT NULL,
  `specialization_id` INT NOT NULL,
  PRIMARY KEY (`animator_id`, `specialization_id`),
  INDEX `fk_as_spec` (`specialization_id` ASC) VISIBLE,
  CONSTRAINT `fk_as_animator`
    FOREIGN KEY (`animator_id`)
    REFERENCES `animators_db`.`animators` (`animator_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT `fk_as_spec`
    FOREIGN KEY (`specialization_id`)
    REFERENCES `animators_db`.`specializations` (`specialization_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE)
ENGINE = InnoDB
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_unicode_ci;


-- -----------------------------------------------------
-- Table `animators_db`.`clients`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `animators_db`.`clients` (
  `client_id` INT NOT NULL AUTO_INCREMENT,
  `full_name` VARCHAR(100) NOT NULL,
  `phone` VARCHAR(20) NOT NULL,
  `email` VARCHAR(100) NULL DEFAULT NULL,
  PRIMARY KEY (`client_id`),
  UNIQUE INDEX `uq_clients_phone` (`phone` ASC) VISIBLE)
ENGINE = InnoDB
AUTO_INCREMENT = 8
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_unicode_ci;


-- -----------------------------------------------------
-- Table `animators_db`.`holiday_types`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `animators_db`.`holiday_types` (
  `holiday_type_id` INT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(50) NOT NULL,
  PRIMARY KEY (`holiday_type_id`),
  UNIQUE INDEX `uq_holiday_types_name` (`name` ASC) VISIBLE)
ENGINE = InnoDB
AUTO_INCREMENT = 7
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_unicode_ci;


-- -----------------------------------------------------
-- Table `animators_db`.`order_statuses`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `animators_db`.`order_statuses` (
  `status_id` INT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(30) NOT NULL,
  PRIMARY KEY (`status_id`),
  UNIQUE INDEX `uq_order_statuses_name` (`name` ASC) VISIBLE)
ENGINE = InnoDB
AUTO_INCREMENT = 5
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_unicode_ci;


-- -----------------------------------------------------
-- Table `animators_db`.`orders`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `animators_db`.`orders` (
  `order_id` INT NOT NULL AUTO_INCREMENT,
  `agency_id` INT NOT NULL,
  `client_id` INT NOT NULL,
  `holiday_type_id` INT NOT NULL,
  `address_id` INT NOT NULL,
  `status_id` INT NOT NULL,
  `event_date` DATE NOT NULL,
  `start_time` TIME NOT NULL,
  `duration_minutes` INT NOT NULL,
  `total_cost` DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (`order_id`),
  INDEX `fk_orders_agency` (`agency_id` ASC) VISIBLE,
  INDEX `fk_orders_client` (`client_id` ASC) VISIBLE,
  INDEX `fk_orders_holiday` (`holiday_type_id` ASC) VISIBLE,
  INDEX `fk_orders_address` (`address_id` ASC) VISIBLE,
  INDEX `fk_orders_status` (`status_id` ASC) VISIBLE,
  INDEX `idx_orders_event_date` (`event_date` ASC) VISIBLE,
  CONSTRAINT `fk_orders_address`
    FOREIGN KEY (`address_id`)
    REFERENCES `animators_db`.`addresses` (`address_id`),
  CONSTRAINT `fk_orders_agency`
    FOREIGN KEY (`agency_id`)
    REFERENCES `animators_db`.`agencies` (`agency_id`),
  CONSTRAINT `fk_orders_client`
    FOREIGN KEY (`client_id`)
    REFERENCES `animators_db`.`clients` (`client_id`),
  CONSTRAINT `fk_orders_holiday`
    FOREIGN KEY (`holiday_type_id`)
    REFERENCES `animators_db`.`holiday_types` (`holiday_type_id`),
  CONSTRAINT `fk_orders_status`
    FOREIGN KEY (`status_id`)
    REFERENCES `animators_db`.`order_statuses` (`status_id`))
ENGINE = InnoDB
AUTO_INCREMENT = 9
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_unicode_ci;


-- -----------------------------------------------------
-- Table `animators_db`.`roles`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `animators_db`.`roles` (
  `role_id` INT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(50) NOT NULL,
  PRIMARY KEY (`role_id`),
  UNIQUE INDEX `uq_roles_name` (`name` ASC) VISIBLE)
ENGINE = InnoDB
AUTO_INCREMENT = 7
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_unicode_ci;


-- -----------------------------------------------------
-- Table `animators_db`.`order_animators`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `animators_db`.`order_animators` (
  `order_id` INT NOT NULL,
  `animator_id` INT NOT NULL,
  `role_id` INT NOT NULL,
  `fee` DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (`order_id`, `animator_id`),
  INDEX `fk_oa_animator` (`animator_id` ASC) VISIBLE,
  INDEX `fk_oa_role` (`role_id` ASC) VISIBLE,
  CONSTRAINT `fk_oa_animator`
    FOREIGN KEY (`animator_id`)
    REFERENCES `animators_db`.`animators` (`animator_id`),
  CONSTRAINT `fk_oa_order`
    FOREIGN KEY (`order_id`)
    REFERENCES `animators_db`.`orders` (`order_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT `fk_oa_role`
    FOREIGN KEY (`role_id`)
    REFERENCES `animators_db`.`roles` (`role_id`))
ENGINE = InnoDB
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_unicode_ci;


-- -----------------------------------------------------
-- Table `animators_db`.`payment_methods`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `animators_db`.`payment_methods` (
  `method_id` INT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(30) NOT NULL,
  PRIMARY KEY (`method_id`),
  UNIQUE INDEX `uq_payment_methods_name` (`name` ASC) VISIBLE)
ENGINE = InnoDB
AUTO_INCREMENT = 4
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_unicode_ci;


-- -----------------------------------------------------
-- Table `animators_db`.`payments`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `animators_db`.`payments` (
  `payment_id` INT NOT NULL AUTO_INCREMENT,
  `order_id` INT NOT NULL,
  `method_id` INT NOT NULL,
  `amount` DECIMAL(10,2) NOT NULL,
  `paid_at` DATE NOT NULL,
  PRIMARY KEY (`payment_id`),
  INDEX `fk_pay_order` (`order_id` ASC) VISIBLE,
  INDEX `fk_pay_method` (`method_id` ASC) VISIBLE,
  INDEX `idx_payments_paid_at` (`paid_at` ASC) VISIBLE,
  CONSTRAINT `fk_pay_method`
    FOREIGN KEY (`method_id`)
    REFERENCES `animators_db`.`payment_methods` (`method_id`),
  CONSTRAINT `fk_pay_order`
    FOREIGN KEY (`order_id`)
    REFERENCES `animators_db`.`orders` (`order_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE)
ENGINE = InnoDB
AUTO_INCREMENT = 9
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_unicode_ci;


SET SQL_MODE=@OLD_SQL_MODE;
SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS;
SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS;
