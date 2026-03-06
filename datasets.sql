CREATE DATABASE medtrack;
USE medtrack;

-- USERS TABLE
CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100),
    email VARCHAR(100),
    password VARCHAR(100)
);

-- HOSPITALS TABLE
CREATE TABLE hospitals (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100),
    total_beds INT,
    available_beds INT,
    price_per_day DECIMAL(10,2),
    city VARCHAR(100)
);

-- BOOKINGS TABLE
CREATE TABLE bookings (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    hospital_id INT,
    days INT,
    total_price DECIMAL(10,2)
);

SHOW TABLES;
INSERT INTO hospitals (name, total_beds, available_beds, price_per_day, city)
VALUES
('City Hospital', 100, 25, 2000, 'Mumbai'),
('Apollo Care', 80, 10, 3500, 'Delhi'),
('LifeLine Medical', 50, 5, 1500, 'Chennai');

ALTER TABLE bookings
ADD COLUMN booking_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP;

INSERT INTO hospitals (name, city, total_beds, available_beds, price_per_day) VALUES
('Manipal Hospital', 'Bengaluru', 120, 40, 3000),
('Fortis Hospital', 'Bengaluru', 100, 25, 3500),
('Apollo Hospital', 'Bengaluru', 150, 60, 4000),
('Narayana Health', 'Bengaluru', 200, 80, 2500),
('Columbia Asia Hospital', 'Bengaluru', 90, 30, 2800);

ALTER TABLE hospitals
ADD COLUMN icu_beds INT DEFAULT 0,
ADD COLUMN emergency_beds INT DEFAULT 0,
ADD COLUMN rating FLOAT DEFAULT 4.0;

UPDATE hospitals SET icu_beds=20, emergency_beds=15, rating=4.5 WHERE name='Manipal Hospital';
UPDATE hospitals SET icu_beds=15, emergency_beds=10, rating=4.3 WHERE name='Fortis Hospital';
UPDATE hospitals SET icu_beds=25, emergency_beds=20, rating=4.6 WHERE name='Apollo Hospital';
UPDATE hospitals SET icu_beds=30, emergency_beds=25, rating=4.4 WHERE name='Narayana Health';
UPDATE hospitals SET icu_beds=18, emergency_beds=12, rating=4.2 WHERE name='Columbia Asia Hospital';

ALTER TABLE users MODIFY password VARCHAR(255);

USE medtrack;
ALTER TABLE users MODIFY password VARCHAR(255);

SELECT DATABASE();

USE medtrack;   

DESCRIBE users;
USE hospital_db;

ALTER TABLE users
MODIFY COLUMN password VARCHAR(255) NOT NULL;

USE medtrack;

DROP TABLE users;

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100),
    password VARCHAR(255)
);
USE medtrack;
DELETE FROM users;

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100),
    password VARCHAR(255)
    );

DESCRIBE users;
SELECT * FROM users;
DELETE FROM users;
DELETE FROM users WHERE id > 0;

ALTER TABLE users ADD COLUMN role VARCHAR(20) NOT NULL DEFAULT 'USER';

INSERT INTO users (name, password, role)
VALUES ('admin', 'PASTE_HASH_HERE', 'ADMIN');

USE medtrack;
INSERT INTO users (name, password, role)
VALUES ('admin', '32768:8:1$96NUYKguAbOS6NC2$421c5cb221048e9b4151abd3200fc207f323c7d55f038e9e80133b930f5bfb2d5f1ab67f56811f89124a6047bb29b4e5d811721d44b2b42e6d1471e18ee11f88', 'ADMIN');

SELECT id, name, role FROM users;

USE medtrack;

DELETE FROM users;

SET SQL_SAFE_UPDATES = 0;
DELETE FROM users;

ALTER TABLE users
ADD COLUMN hospital_id INT;

SELECT id, name, role, hospital_id FROM users;
UPDATE users
SET hospital_id = 1
WHERE name = 'hospital1';

SELECT id, name, role, hospital_id FROM users;
UPDATE users
SET hospital_id = 1
WHERE id = 2;

USE medtrack;

SELECT id, name, role FROM users;

SELECT id, name FROM hospitals;
UPDATE users
SET hospital_id = 1
WHERE id = 11;
SELECT id, name, role, hospital_id FROM users;
UPDATE users
SET hospital_id = 1
WHERE id = 11;

SELECT id, name, role, hospital_id FROM users;
UPDATE users SET hospital_id = 2 WHERE id = 12;
UPDATE users
SET hospital_id = 2
WHERE id = 12;

SELECT COUNT(*) FROM hospitals;

INSERT INTO hospitals (name, city, total_beds, available_beds, price_per_day, rating) VALUES
('Apollo Hospital - Bannerghatta', 'Bengaluru', 100, 45, 2500, 4),
('Fortis Hospital - Bannerghatta', 'Bengaluru', 80, 30, 2800, 5),
('Manipal Hospital - Old Airport Road', 'Bengaluru', 120, 60, 2200, 4),
('Narayana Health - Bommasandra', 'Bengaluru', 150, 70, 1800, 5),
('Aster CMI Hospital - Hebbal', 'Bengaluru', 90, 40, 2400, 4),
('Sakra World Hospital - Marathahalli', 'Bengaluru', 110, 55, 2600, 5);

ALTER TABLE hospitals ADD COLUMN area VARCHAR(100);

UPDATE hospitals SET area='Bannerghatta Road' WHERE name LIKE '%Apollo%';
UPDATE hospitals SET area='Bannerghatta Road' WHERE name LIKE '%Fortis%';
UPDATE hospitals SET area='Old Airport Road' WHERE name LIKE '%Manipal%';
UPDATE hospitals SET area='Bommasandra' WHERE name LIKE '%Narayana%';
UPDATE hospitals SET area='Hebbal' WHERE name LIKE '%Aster%';
UPDATE hospitals SET area='Marathahalli' WHERE name LIKE '%Sakra%';

INSERT INTO hospitals (name, city, area, total_beds, available_beds, price_per_day, rating) VALUES
('BGS Gleneagles Global Hospital', 'Bengaluru', 'Kengeri', 160, 80, 2400, 4),
('Ramaiah Memorial Hospital', 'Bengaluru', 'M.S. Ramaiah Nagar', 180, 85, 2100, 4),
('Cloudnine Hospital', 'Bengaluru', 'Jayanagar', 90, 40, 2000, 4),
('Vikram Hospital', 'Bengaluru', 'Millers Road', 100, 48, 2300, 4),
('Kauvery Hospital', 'Bengaluru', 'Marathahalli', 120, 60, 2500, 5),
('People Tree Hospital', 'Bengaluru', 'Yeshwanthpur', 95, 35, 1800, 4),
('Sparsh Hospital', 'Bengaluru', 'Yeshwanthpur', 110, 50, 2200, 4),
('Rainbow Children Hospital', 'Bengaluru', 'Marathahalli', 85, 30, 2600, 5),
('St Johns Medical College Hospital', 'Bengaluru', 'Koramangala', 200, 100, 1500, 4),
('Baptist Hospital', 'Bengaluru', 'Hebbal', 140, 70, 1900, 4),
('Hosmat Hospital', 'Bengaluru', 'Magrath Road', 90, 40, 2100, 4),
('Jain Hospital', 'Bengaluru', 'Vasanth Nagar', 100, 45, 2000, 4),
('Suguna Hospital', 'Bengaluru', 'Rajajinagar', 80, 35, 1700, 4);

ALTER TABLE hospitals ADD COLUMN hospital_type VARCHAR(50);
UPDATE hospitals SET hospital_type='Government'
WHERE name IN (
'St Johns Medical College Hospital',
'Ramaiah Memorial Hospital'
);

UPDATE hospitals SET hospital_type='Private'
WHERE hospital_type IS NULL;
DESCRIBE hospitals;
UPDATE hospitals SET icu_beds = 15, emergency_beds = 8 WHERE icu_beds IS NULL;
SELECT name, icu_beds, emergency_beds FROM hospitals;
UPDATE hospitals SET icu_beds = 15, emergency_beds = 8 WHERE icu_beds IS NULL;