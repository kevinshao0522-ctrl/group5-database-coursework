-- Group5.sql | Mike's Motorboats | MySQL 8.0
-- Run in the coursework database selected in your MySQL session.
-- D.1  Schema, sample data and table contents
SET NAMES utf8mb4;
DROP TABLE IF EXISTS DeliveryLine;
DROP TABLE IF EXISTS Delivery;
DROP TABLE IF EXISTS OrderLine;
DROP TABLE IF EXISTS PartOrder;
DROP TABLE IF EXISTS MaintenancePart;
DROP TABLE IF EXISTS Part;
DROP TABLE IF EXISTS Maintenance;
DROP TABLE IF EXISTS ReservationRental;
DROP TABLE IF EXISTS Boat;
DROP TABLE IF EXISTS BoatClassSize;
DROP TABLE IF EXISTS Customer;
DROP TABLE IF EXISTS ManufacturerSupplier;
DROP TABLE IF EXISTS Dealer;
CREATE TABLE Dealer (
    dealerID INT UNSIGNED PRIMARY KEY,
    dealerName VARCHAR(160) NOT NULL,
    dealerTel VARCHAR(32),
    dealerAddress VARCHAR(255),
    dealerPostcode VARCHAR(16),
    dealerEmail VARCHAR(254) UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE ManufacturerSupplier (
    manufactID INT UNSIGNED PRIMARY KEY,
    manufactName VARCHAR(160) NOT NULL,
    manufactTel VARCHAR(32),
    manufactAddress VARCHAR(255),
    manufactPostcode VARCHAR(16),
    manufactEmail VARCHAR(254) UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE Customer (
    custID INT UNSIGNED PRIMARY KEY,
    custFirstName VARCHAR(80) NOT NULL,
    custLastName VARCHAR(80) NOT NULL,
    custTel VARCHAR(32),
    custAddress VARCHAR(255),
    custPostcode VARCHAR(16),
    custEmail VARCHAR(254) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE BoatClassSize (
    classSizeID INT UNSIGNED PRIMARY KEY,
    boatClass VARCHAR(5) NOT NULL CHECK (boatClass IN ('Sail', 'Motor', 'Row')),
    boatSize VARCHAR(4) NOT NULL CHECK (boatSize IN ('VLrg', 'Lrg', 'Std', 'Sml')),
    fullDayPrice DECIMAL(10,2) NOT NULL CHECK (fullDayPrice >= 0),
    halfDayPrice DECIMAL(10,2) NOT NULL CHECK (halfDayPrice >= 0),
    UNIQUE (boatClass, boatSize)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE Boat (
    boatID INT UNSIGNED PRIMARY KEY,
    classSizeID INT UNSIGNED NOT NULL,
    manufactID INT UNSIGNED NOT NULL,
    dealerID INT UNSIGNED,
    boatModel VARCHAR(120) NOT NULL,
    purchaseDate DATE,
    purchasePrice DECIMAL(10,2) CHECK (purchasePrice >= 0),
    lastServiceDate DATE,
    saleDate DATE,
    salePrice DECIMAL(10,2) CHECK (salePrice >= 0),
    FOREIGN KEY (classSizeID) REFERENCES BoatClassSize (classSizeID),
    FOREIGN KEY (manufactID) REFERENCES ManufacturerSupplier (manufactID),
    FOREIGN KEY (dealerID) REFERENCES Dealer (dealerID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE ReservationRental (
    resID INT UNSIGNED PRIMARY KEY,
    custID INT UNSIGNED NOT NULL,
    classSizeID INT UNSIGNED NOT NULL,
    boatID INT UNSIGNED,
    rentDate DATE NOT NULL,
    rentPeriod DECIMAL(6,2) NOT NULL CHECK (rentPeriod > 0),
    dueDateBack DATE,
    actualDateBack DATE,
    hirePrice DECIMAL(10,2) NOT NULL CHECK (hirePrice >= 0),
    paid BOOLEAN CHECK (paid IN (0, 1)),
    FOREIGN KEY (custID) REFERENCES Customer (custID),
    FOREIGN KEY (classSizeID) REFERENCES BoatClassSize (classSizeID),
    FOREIGN KEY (boatID) REFERENCES Boat (boatID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE Maintenance (
    maintID INT UNSIGNED PRIMARY KEY,
    boatID INT UNSIGNED NOT NULL,
    refNo INT UNSIGNED,
    faultDetails TEXT,
    faultDate DATE,
    actionTaken TEXT,
    actionDate DATE,
    priority TINYINT UNSIGNED NOT NULL DEFAULT 2 CHECK (priority BETWEEN 1 AND 3),
    FOREIGN KEY (boatID) REFERENCES Boat (boatID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE Part (
    partID INT UNSIGNED PRIMARY KEY,
    manufactID INT UNSIGNED NOT NULL,
    altSupplierID INT UNSIGNED,
    partName VARCHAR(160) NOT NULL,
    stockQty INT UNSIGNED NOT NULL,
    CHECK (altSupplierID <> manufactID),
    FOREIGN KEY (manufactID) REFERENCES ManufacturerSupplier (manufactID),
    FOREIGN KEY (altSupplierID) REFERENCES ManufacturerSupplier (manufactID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE MaintenancePart (
    maintID INT UNSIGNED NOT NULL,
    partID INT UNSIGNED NOT NULL,
    qtyUsed INT UNSIGNED NOT NULL CHECK (qtyUsed > 0),
    PRIMARY KEY (maintID, partID),
    FOREIGN KEY (maintID) REFERENCES Maintenance (maintID),
    FOREIGN KEY (partID) REFERENCES Part (partID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE PartOrder (
    orderID INT UNSIGNED PRIMARY KEY,
    manufactID INT UNSIGNED NOT NULL,
    orderDate DATE NOT NULL,
    FOREIGN KEY (manufactID) REFERENCES ManufacturerSupplier (manufactID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE OrderLine (
    orderID INT UNSIGNED NOT NULL,
    partID INT UNSIGNED NOT NULL,
    qtyOrdered INT UNSIGNED NOT NULL CHECK (qtyOrdered > 0),
    PRIMARY KEY (orderID, partID),
    FOREIGN KEY (orderID) REFERENCES PartOrder (orderID),
    FOREIGN KEY (partID) REFERENCES Part (partID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE Delivery (
    deliveryID INT UNSIGNED PRIMARY KEY,
    orderID INT UNSIGNED NOT NULL,
    deliveryDate DATE NOT NULL,
    UNIQUE (deliveryID, orderID),
    FOREIGN KEY (orderID) REFERENCES PartOrder (orderID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE DeliveryLine (
    deliveryID INT UNSIGNED NOT NULL,
    orderID INT UNSIGNED NOT NULL,
    partID INT UNSIGNED NOT NULL,
    qtyDelivered INT UNSIGNED NOT NULL CHECK (qtyDelivered > 0),
    PRIMARY KEY (deliveryID, orderID, partID),
    FOREIGN KEY (deliveryID, orderID) REFERENCES Delivery (deliveryID, orderID),
    FOREIGN KEY (orderID, partID) REFERENCES OrderLine (orderID, partID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
START TRANSACTION;
INSERT INTO Dealer (dealerID, dealerName, dealerTel, dealerAddress, dealerPostcode,
        dealerEmail) VALUES
    (1, 'Dalis Vannoort', '07574137463', '77 A828, Appin', NULL, 'dvannoort0@salon.com'),
    (2, 'Joe''s Junk', '07365534221', '15 Back Lane, Buxton', 'BU27 3LP', 'JoesJunk@zdnet.com'),
    (3, 'Hoebart Kubera', '07874051869', '4 Finedon House, Marine Parade, Littlestone',
        NULL, 'hkubera2@who.int'),
    (4, 'Eva Iacomettii', '07880072148', '9 Hartlands, Onslow Road, Newent',
        NULL, 'eiacomettii3@admin.ch'),
    (5, 'Alley Pate', '07822040557', '07610 Arizona Alley', NULL, 'apate4@gnu.org'),
    (6, 'Korrie Legge', '07380018233', '1076 Evesham Road, Astwood Bank',
        NULL, 'klegge5@reference.com'),
    (7, 'Minne Hinkens', '07978390430', '53 Balby Road, Balby', NULL, 'mhinkens6@smh.com.au'),
    (8, 'Inigo MacAllaster', '07893419552', '1910 Farwell Plaza',
        NULL, 'imacallaster7@blogspot.com'),
    (9, 'Linell Skeeles', '07532931207', '57 Great Russell Street, London',
        NULL, 'lskeeles8@goo.gl'),
    (10, 'Sioux Drogan', '07417098738', '75 Thomas Parsons Square, Ely',
        NULL, 'sdrogan9@dropbox.com'),
    (101, 'Test Dealer 101', NULL, NULL, NULL, 'dealer-101@example.invalid'),
    (102, 'Test Dealer 102', NULL, NULL, NULL, 'dealer-102@example.invalid'),
    (103, 'Test Dealer 103', NULL, NULL, NULL, 'dealer-103@example.invalid'),
    (104, 'Test Dealer 104', NULL, NULL, NULL, 'dealer-104@example.invalid'),
    (105, 'Test Dealer 105', NULL, NULL, NULL, 'dealer-105@example.invalid');
INSERT INTO ManufacturerSupplier (manufactID, manufactName, manufactTel, manufactAddress,
        manufactPostcode, manufactEmail) VALUES
    (1, 'SuperBoat', '01772459666', 'Unit 7 Centurion Court, Leyland',
        'PR25 3UO', 'admin@superboat.co.uk'),
    (2, 'Explorer Boats UK', '01704807654', 'Meadow Lane, Burscough',
        NULL, 'admin@explorerboats.co.uk'),
    (3, 'The Northwich Boat Company', '01270160160', 'Unit 1 Kings Lock Boatyard Booth Lane, Middlewich',
        NULL, 'admin@northwichboats.co.uk'),
    (4, 'Collingwood Boat Builders', '01513742985', '29 Townsend Street',
        NULL, 'admin@collingwoodboats.co.uk'),
    (5, 'Elton Moss Boat Builders', '01270760160', 'Unit 4 Kings Lock Boatyard Booth Lane, Middlewich',
        NULL, 'admin@eltonmossboats.co.uk'),
    (6, 'Aintree Boat Company Ltd', '01515239000', 'Brookfield Drive, Liverpool',
        NULL, 'admin@aintreeboats.co.uk'),
    (7, 'Braidbar Boats Ltd', '01625873471', 'Lord Vernons Wharf Lyme Road Higher, Poynton',
        NULL, 'admin@braidbarboats.co.uk'),
    (8, 'Bourne Boat Builders Ltd', '01785714692', 'Teddesley Road, Penkridge',
        NULL, 'admin@bourneboats.co.uk'),
    (9, 'Stoke on Trent Boat Building Co Ltd', '01782813831',
        'Longport Wharf Station Street, Stoke-on-Trent', NULL, 'admin@stokeboats.co.uk'),
    (10, 'MGM Boats Narrowboat Builders', '01162640009', '27 Mill Lane, Leicester',
        NULL, 'admin@mgmboats.co.uk'),
    (101, 'Test Supplier 101', NULL, NULL, NULL, 'supplier-101@example.invalid'),
    (102, 'Test Supplier 102', NULL, NULL, NULL, 'supplier-102@example.invalid'),
    (103, 'Test Supplier 103', NULL, NULL, NULL, 'supplier-103@example.invalid'),
    (104, 'Test Supplier 104', NULL, NULL, NULL, 'supplier-104@example.invalid'),
    (105, 'Test Supplier 105', NULL, NULL, NULL, 'supplier-105@example.invalid');
INSERT INTO Customer (custID, custFirstName, custLastName, custTel, custAddress, custPostcode,
        custEmail) VALUES
    (1, 'Dion', 'Brodnecke', '07174826351', '9 Oak Street, Liverpool',
        NULL, 'dbroes1d@who.int'),
    (2, 'Scarlett', 'Galley', '03260476982', '886 Northport Parkway, Liverpool',
        NULL, 'scargr1c@imgur.com'),
    (3, 'Sissy', 'Gadson', '04924556740', '95 Putney Road, Liverpool',
        NULL, 'sgadson1b@ucoz.com'),
    (4, 'Tabby', 'Minichi', '07795213673', '6 Amoth Court, Warrington',
        NULL, 'minitabc@imgur.com'),
    (5, 'Nellie', 'Greenmon', '03816078215', '40 Graceland Crossing, Liverpool',
        NULL, 'nelliegreen12@patch.com'),
    (6, 'Hanny', 'Marsters', '07075576685', '2 Almo Trail, Liverpool',
        NULL, 'hmarsters@netlog.com'),
    (7, 'Oswell', 'Aspinell', '09931348133', '64 Jackson Road, Liverpool',
        NULL, 'OsAspinell@digg.com'),
    (8, 'Florance', 'Baston', '07315082134', '40 Magdeline Lane, Warrington',
        NULL, 'FloBar@dirtg.com'),
    (9, 'Candice', 'Tumilson', '016398246574', '1 Farragut Parkway, Liverpool',
        NULL, 'canditum15@bloomberg.com'),
    (10, 'Clair', 'Bavin', '06245985897', '87 Toban Drive, Liverpool',
        NULL, 'clairBav@sprog.it'),
    (11, 'John', 'Terry', '020177222', '54 Posh Row, Chelsea',
        'SE10 1NH', 'customer-11@example.invalid'),
    (12, 'Justin', 'Bieber', '016775641', '21 Grimshaw Lane, LA',
        'LABC564', 'customer-12@example.invalid'),
    (13, 'David', 'Hockney', '015432641', '21 Boss Street, Newcastle',
        'N1 1XY', 'customer-13@example.invalid'),
    (14, 'David', 'Blaine', '015432641', '21 Boss Street, Newcastle',
        'N1 1XY', 'customer-14@example.invalid'),
    (101, 'Test', 'Customer 101', NULL, NULL, NULL, 'test-customer-101@example.invalid'),
    (102, 'Test', 'Customer 102', NULL, NULL, NULL, 'test-customer-102@example.invalid'),
    (103, 'Test', 'Customer 103', NULL, NULL, NULL, 'test-customer-103@example.invalid'),
    (104, 'Test', 'Customer 104', NULL, NULL, NULL, 'test-customer-104@example.invalid'),
    (105, 'Test', 'Customer 105', NULL, NULL, NULL, 'test-customer-105@example.invalid');
INSERT INTO BoatClassSize (classSizeID, boatClass, boatSize, fullDayPrice, halfDayPrice) VALUES
    (1, 'Sail', 'VLrg', 240.00, 170.00),
    (2, 'Motor', 'VLrg', 280.00, 175.00),
    (3, 'Row', 'VLrg', 160.00, 100.00),
    (4, 'Sail', 'Lrg', 180.00, 120.00),
    (5, 'Motor', 'Lrg', 240.00, 150.00),
    (6, 'Row', 'Lrg', 140.00, 90.00),
    (7, 'Sail', 'Std', 160.00, 100.00),
    (8, 'Motor', 'Std', 200.00, 125.00),
    (9, 'Row', 'Std', 120.00, 80.00),
    (10, 'Sail', 'Sml', 140.00, 90.00),
    (11, 'Motor', 'Sml', 170.00, 110.00),
    (12, 'Row', 'Sml', 110.00, 70.00);
INSERT INTO Boat (boatID, classSizeID, manufactID, dealerID, boatModel, purchaseDate,
        purchasePrice, lastServiceDate, saleDate, salePrice) VALUES
    (1, 8, 1, 2, 'Explorer', '2010-11-22', 3910.00, '2020-10-22', '2020-01-02', 1500.00),
    (2, 1, 2, 2, 'TurboSail', '2009-10-12', 3840.00, '2019-10-08', '2019-10-10', 1600.00),
    (3, 4, 2, NULL, 'MasterSail', '2015-10-12', 3240.00, '2020-10-12', NULL, NULL),
    (4, 10, 3, NULL, 'SmallSailor', '2015-11-12', 2040.00, '2020-10-14', NULL, NULL),
    (5, 10, 3, NULL, 'SmallSailor', '2015-11-12', 2040.00, '2020-10-13', NULL, NULL),
    (6, 5, 5, NULL, 'Grande', '2015-01-14', 5440.00, '2020-10-15', NULL, NULL),
    (7, 5, 5, NULL, 'Grande', '2015-01-14', 5440.00, '2020-09-13', NULL, NULL),
    (8, 8, 2, NULL, 'Turbo Mid', '2015-01-14', 5440.00, '2020-09-13', NULL, NULL),
    (9, 6, 3, NULL, 'RowStream', '2015-01-12', 440.00, '2020-08-10', NULL, NULL),
    (10, 9, 4, NULL, 'RowerX', '2015-01-12', 320.00, '2020-09-22', NULL, NULL),
    (11, 4, 1, NULL, 'Explorer', '2016-01-10', 3320.00, '2020-03-03', NULL, NULL),
    (12, 7, 1, NULL, 'Navigator', '2016-01-10', 3320.00, '2020-04-03', NULL, NULL),
    (13, 8, 2, NULL, 'Turbo Mid', '2018-02-14', 4440.00, '2020-09-14', NULL, NULL),
    (14, 8, 2, NULL, 'Turbo Mid', '2018-02-14', 4440.00, '2020-09-13', NULL, NULL),
    (15, 5, 7, NULL, 'MasterBlaster', '2018-01-14', 5440.00, '2019-10-14', NULL, NULL),
    (16, 12, 8, NULL, 'HappyRower', '2018-01-10', 340.00, '2020-10-02', NULL, NULL),
    (17, 12, 8, NULL, 'HappyRower', '2018-01-10', 340.00, '2020-10-02', NULL, NULL),
    (18, 3, 3, NULL, 'Streamer', '2017-01-09', 640.00, '2020-10-07', NULL, NULL),
    (19, 3, 4, NULL, 'Great Row', '2019-01-19', 650.00, '2020-09-12', NULL, NULL),
    (20, 2, 7, NULL, 'SuperBlaster', '2018-01-14', 7440.00, '2020-08-07', NULL, NULL),
    (21, 9, 6, NULL, 'Lizard', '2017-01-09', 340.00, '2020-10-04', NULL, NULL),
    (22, 5, 5, NULL, 'Grande', '2018-02-14', 5440.00, '2020-09-13', NULL, NULL),
    (23, 4, 2, NULL, 'MasterSail', '2015-10-12', 3240.00, '2020-01-27', NULL, NULL),
    (101, 8, 101, NULL, 'Test Motorboat 101', '2021-01-01', 3000.00, NULL, NULL, NULL),
    (102, 8, 102, NULL, 'Test Motorboat 102', '2021-01-01', 3000.00, NULL, NULL, NULL),
    (103, 8, 103, NULL, 'Test Motorboat 103', '2021-01-01', 3000.00, NULL, NULL, NULL),
    (104, 8, 104, NULL, 'Test Motorboat 104', '2021-01-01', 3000.00, NULL, NULL, NULL),
    (105, 8, 105, 105, 'Test Motorboat 105', '2021-01-01', 3000.00,
        NULL, '2021-06-30', 2500.00);
INSERT INTO ReservationRental (resID, custID, classSizeID, boatID, rentDate, rentPeriod,
        dueDateBack, actualDateBack, hirePrice, paid) VALUES
    (4734, 11, 8, 1, '2019-05-02', 0.50, '2019-05-02', '2019-05-02', 180.00, 1),
    (4745, 12, 8, 1, '2019-05-03', 0.50, '2019-05-03', '2019-05-03', 170.00, 1),
    (4812, 13, 8, 1, '2019-05-04', 2.00, '2019-05-05', '2019-05-06', 240.00, 1),
    (4875, 14, 8, 1, '2019-05-06', 1.00, '2019-05-06', '2019-05-06', 240.00, 1),
    (5341, 4, 5, 6, '2019-10-20', 1.00, NULL, NULL, 240.00, NULL),
    (5342, 1, 4, 16, '2020-04-27', 1.00, NULL, NULL, 180.00, 1),
    (5343, 2, 5, 6, '2019-12-09', 1.00, NULL, NULL, 240.00, 1),
    (5344, 1, 6, 9, '2020-10-20', 1.00, NULL, NULL, 280.00, 1),
    (5345, 2, 12, 16, '2020-10-20', 1.00, NULL, NULL, 220.00, 1),
    (5346, 4, 5, 6, '2020-10-20', 1.00, NULL, NULL, 240.00, 1),
    (5347, 9, 5, 7, '2020-10-20', 1.00, NULL, NULL, 240.00, 1),
    (5348, 6, 5, 15, '2020-10-20', 1.00, NULL, NULL, 240.00, 1),
    (5349, 7, 6, 9, '2020-10-20', 1.00, NULL, NULL, 140.00, 1),
    (5350, 2, 4, 9, '2020-10-20', 1.00, NULL, NULL, 180.00, 1),
    (5351, 2, 4, 11, '2020-10-20', 1.00, NULL, NULL, 180.00, NULL),
    (5352, 5, 12, 16, '2020-10-20', 1.00, NULL, NULL, 110.00, 1),
    (5353, 5, 12, 17, '2020-10-20', 1.00, NULL, NULL, 110.00, 1),
    (5354, 9, 8, 14, '2020-10-20', 2.00, NULL, NULL, 400.00, 1),
    (5355, 9, 8, 13, '2020-10-20', 2.00, NULL, NULL, 400.00, 1),
    (5356, 1, 8, 8, '2020-10-20', 1.00, NULL, NULL, 200.00, 1),
    (5357, 6, 8, 1, '2020-10-20', 1.00, NULL, NULL, 200.00, 1),
    (5358, 7, 9, 10, '2020-10-20', 1.00, NULL, NULL, 120.00, 1),
    (5359, 10, 7, NULL, '2020-10-20', 1.00, NULL, NULL, 160.00, NULL),
    (5360, 4, 2, 20, '2020-10-20', 1.00, NULL, NULL, 280.00, 1),
    (5361, 8, 1, 2, '2020-10-20', 1.00, NULL, NULL, 240.00, 1),
    (5362, 3, 3, NULL, '2020-10-20', 1.00, NULL, NULL, 100.00, NULL),
    (5363, 3, 3, NULL, '2020-10-20', 1.00, NULL, NULL, 100.00, NULL),
    (5364, 8, 10, 4, '2020-10-20', 1.00, NULL, NULL, 110.00, 1),
    (5365, 3, 9, NULL, '2020-10-20', 1.00, NULL, NULL, 120.00, NULL),
    (5366, 10, 9, 21, '2020-10-20', 0.50, NULL, NULL, 80.00, 1),
    (6101, 101, 8, 101, '2021-03-01', 1.00, '2021-03-01', '2021-03-01', 200.00, 1),
    (6102, 102, 8, 102, '2021-03-01', 1.00, '2021-03-01', '2021-03-01', 200.00, 1),
    (6103, 103, 8, 103, '2021-03-01', 1.00, '2021-03-01', '2021-03-01', 200.00, 1),
    (6104, 104, 8, 104, '2021-03-01', 1.00, '2021-03-01', '2021-03-01', 200.00, 1),
    (6105, 105, 8, NULL, '2021-03-01', 1.00, '2021-03-01', NULL, 200.00, 0);
INSERT INTO Maintenance (maintID, boatID, refNo, faultDetails, faultDate, actionTaken,
        actionDate, priority) VALUES
    (1, 1, 1, 'Chipped propeller', '2015-02-15', 'Replace Propeller', '2015-02-27', 2),
    (2, 1, 2, 'Bilge pumps gone', '2015-07-10', 'New bilge pumps', '2015-08-27', 2),
    (3, 1, 3, NULL, NULL, 'New head pumps', '2015-08-15', 2),
    (4, 1, 4, NULL, NULL, 'Normal Service', '2016-03-20', 2),
    (5, 1, 5, 'Cutless bearing worn through', '2016-12-02', 'Fit new bearing', '2017-01-27', 2),
    (101, 101, 1, 'Test inspection finding', '2021-02-10', 'Replaced worn part', '2021-02-12', 2),
    (102, 102, 1, 'Test inspection finding', '2021-02-10', 'Replaced worn part', '2021-02-12', 2),
    (103, 103, 1, 'Test inspection finding', '2021-02-10', 'Replaced worn part', '2021-02-12', 2),
    (104, 104, 1, 'Test inspection finding', '2021-02-10', 'Replaced worn part', '2021-02-12', 2),
    (105, 105, 1, 'Test inspection finding', '2021-02-10', 'Replaced worn part', '2021-02-12', 2);
INSERT INTO Part (partID, manufactID, altSupplierID, partName, stockQty) VALUES
    (101, 101, 102, 'Propeller', 20),
    (102, 102, NULL, 'Bilge Pump', 20),
    (103, 103, NULL, 'Bearing', 20),
    (104, 104, NULL, 'Gasket', 20),
    (105, 105, NULL, 'Impeller', 20);
INSERT INTO MaintenancePart (maintID, partID, qtyUsed) VALUES
    (101, 101, 1),
    (102, 102, 1),
    (103, 103, 1),
    (104, 104, 1),
    (105, 105, 1);
INSERT INTO PartOrder (orderID, manufactID, orderDate) VALUES
    (101, 101, '2021-02-01'),
    (102, 102, '2021-02-01'),
    (103, 103, '2021-02-01'),
    (104, 104, '2021-02-01'),
    (105, 105, '2021-02-01');
INSERT INTO OrderLine (orderID, partID, qtyOrdered) VALUES
    (101, 101, 10),
    (102, 102, 10),
    (103, 103, 10),
    (104, 104, 10),
    (105, 105, 10);
INSERT INTO Delivery (deliveryID, orderID, deliveryDate) VALUES
    (101, 101, '2021-02-03'),
    (102, 101, '2021-02-05'),
    (103, 102, '2021-02-03'),
    (104, 103, '2021-02-03'),
    (105, 104, '2021-02-03');
INSERT INTO DeliveryLine (deliveryID, orderID, partID, qtyDelivered) VALUES
    (101, 101, 101, 4),
    (102, 101, 101, 6),
    (103, 102, 102, 10),
    (104, 103, 103, 10),
    (105, 104, 104, 10);
COMMIT;
-- All rows from each of the 13 tables
SELECT * FROM Dealer;
SELECT * FROM ManufacturerSupplier;
SELECT * FROM Customer;
SELECT * FROM BoatClassSize;
SELECT * FROM Boat;
SELECT * FROM ReservationRental;
SELECT * FROM Maintenance;
SELECT * FROM Part;
SELECT * FROM MaintenancePart;
SELECT * FROM PartOrder;
SELECT * FROM OrderLine;
SELECT * FROM Delivery;
SELECT * FROM DeliveryLine;
-- D.2  Section 3d query implementations (48 queries)
-- ----------------------------------------------------------------------
--  Section 1 – Simple queries with WHERE clauses, ordering and aliases
-- ----------------------------------------------------------------------
-- Query 1a)   He Yuze   MMU ID 21909444
SELECT resID    AS `Reservation No`,
       custID   AS `Customer No`,
       rentDate AS `Rental Date`,
       boatClass AS Class,
       boatSize  AS Size
FROM ReservationRental
     JOIN BoatClassSize USING (classSizeID)
WHERE rentDate BETWEEN '2020-10-20' AND '2020-10-21'
ORDER BY custID;
-- Query 1c)   Shao Zhengqi   MMU ID 21909451
SELECT resID    AS `Reservation No`,
       custID   AS `Customer No`,
       rentDate AS `Rental Date`,
       boatClass AS Class,
       boatSize  AS Size
FROM ReservationRental
     JOIN BoatClassSize USING (classSizeID)
WHERE rentDate BETWEEN '2020-10-19' AND '2020-10-25'
  AND (paid = 0 OR paid IS NULL)
ORDER BY custID, rentDate;
-- Query 1h)   Dong Bochen   MMU ID 21909415
SELECT b.boatID AS `Boat ID`, cs.boatClass AS Class,
       cs.boatSize AS Size, b.manufactID AS `Manufacturer ID`,
       b.purchasePrice AS `Purchase Price`,
       b.purchaseDate  AS `Boat Purchase Date`
FROM Boat b JOIN BoatClassSize cs USING (classSizeID)
WHERE b.purchaseDate < '2015-11-12' AND b.saleDate IS NULL
ORDER BY b.purchaseDate ASC;
-- Query 1g)   Wu Xinting   MMU ID 21909450
SELECT b.boatID AS `Boat ID`,
       b.lastServiceDate AS `Last Service Date`,
       cs.boatClass AS Class, cs.boatSize AS Size,
       b.manufactID AS `Manufacturer ID`
FROM Boat b JOIN BoatClassSize cs USING (classSizeID)
WHERE (b.lastServiceDate < '2020-10-01'
       OR b.lastServiceDate IS NULL)
  AND b.saleDate IS NULL
ORDER BY b.lastServiceDate ASC;
-- Query 1f)   Huang Chenyang   MMU ID 21909427
SELECT maintID AS `Maint No`, refNo AS `Ref`,
       faultDate AS `Fault Date`,
       actionDate AS `Maint Date`,
       faultDetails AS `Fault Description`,
       actionTaken AS `Action Taken`,
       priority AS Priority
FROM Maintenance
WHERE boatID = 1
ORDER BY actionDate DESC;
-- Query 1d)   Feng Zitong   MMU ID 21909414
SELECT resID    AS `Reservation No`,
       custID   AS `Customer No`,
       rentDate AS `Rental Date`,
       boatClass AS Class,
       boatSize  AS Size
FROM ReservationRental
     JOIN BoatClassSize USING (classSizeID)
WHERE rentDate BETWEEN '2020-10-19' AND '2020-10-25'
  AND boatID IS NULL
ORDER BY custID, rentDate;
-- Query 1b)   Shao Zhengqi   MMU ID 21909451
SELECT boatID AS `Boat ID`,
       faultDate AS `Fault Date`,
       actionDate AS `Maintenance Date`,
       faultDetails AS `Fault Description`,
       actionTaken AS `Maintenance Action`
FROM Maintenance
WHERE actionDate BETWEEN '2016-04-28' AND '2020-10-20'
ORDER BY actionDate DESC, maintID DESC;
-- Query 1e)   Dong Bochen   MMU ID 21909415
SELECT r.custID AS `Customer Number`,
       r.resID AS `Reservation Number`,
       r.rentDate AS `Rental Date`,
       cs.boatClass AS `Class`, cs.boatSize AS `Size`
FROM ReservationRental AS r
JOIN BoatClassSize AS cs ON cs.classSizeID = r.classSizeID
WHERE r.boatID IS NOT NULL
  AND r.rentDate < '2020-01-01'
  AND (r.paid = 0 OR r.paid IS NULL)
ORDER BY r.custID, r.rentDate, r.resID;
-- ----------------------------------------------------------------------
--  Section 2 – Simple queries with WHERE clauses, pattern matching and logical operators
-- ----------------------------------------------------------------------
-- Query 2c)   He Yuze   MMU ID 21909444
SELECT CONCAT(resID, ' - ', boatClass, ' ', boatSize)
             AS `Reservation and Boat`,
       rentDate AS `Rental Date`
FROM ReservationRental
     JOIN BoatClassSize USING (classSizeID)
WHERE boatClass = 'Sail'
  AND rentDate BETWEEN '2020-10-01' AND '2020-10-31'
ORDER BY resID;
-- Query 2b)   Shao Zhengqi   MMU ID 21909451
SELECT CONCAT(boatID, ' ', boatModel) AS `Boat ID and Model`,
       purchasePrice AS Price
FROM Boat
WHERE boatModel LIKE '%Blaster%'
   OR boatModel LIKE '%Turbo%'
ORDER BY boatID;
-- Query 2e)   Dong Bochen   MMU ID 21909415
SELECT custID AS `Customer ID`,
       CONCAT(custFirstName, ' ', custLastName) AS `Customer Name`
FROM Customer
WHERE custLastName LIKE 'T%' OR custLastName LIKE 'A%'
ORDER BY custLastName;
-- Query 2d)   Wu Xinting   MMU ID 21909450
SELECT m.boatID AS `Boat ID`,
       CONCAT(m.maintID, ' ', m.actionTaken) AS `Maint ID and Action`,
       m.actionDate AS `Maint Date`
FROM Maintenance m
WHERE m.actionDate BETWEEN '2015-01-01' AND '2015-03-31'
  AND (m.actionTaken LIKE '%propeller%'
       OR m.faultDetails LIKE '%propeller%');
-- Query 2f)   Huang Chenyang   MMU ID 21909427
SELECT COUNT(DISTINCT boatID) AS `Boats Fixed on 8/7/2019`
FROM Maintenance
WHERE actionDate = '2019-07-08'
  AND faultDetails IS NOT NULL;
-- Query 2b)   Feng Zitong   MMU ID 21909414
SELECT CONCAT(boatID, ' ', boatModel) AS `Boat ID and Model`,
       purchasePrice AS Price
FROM Boat
WHERE boatModel REGEXP 'Blaster|Turbo'
ORDER BY boatID;
-- Query 2a)   Dong Bochen   MMU ID 21909415
SELECT CONCAT(maintID, ' ', actionTaken)
           AS `Maintenance ID and Action`,
       actionDate AS `Maintenance Date`
FROM Maintenance
WHERE actionTaken = 'Normal Service'
  AND actionDate >= '2020-01-01'
  AND actionDate < '2021-01-01'
ORDER BY actionDate, maintID;
-- ----------------------------------------------------------------------
--  Section 3 – Queries with arithmetic or a COUNT and sometimes a WHERE clause
-- ----------------------------------------------------------------------
-- Query 3b)   He Yuze   MMU ID 21909444
SELECT ROUND(AVG(hirePrice), 2) AS `Average Rental Price 2020`
FROM ReservationRental
WHERE rentDate BETWEEN '2020-01-01' AND '2020-12-31'
  AND boatID IS NOT NULL
  AND paid = 1;
-- Query 3a)   Shao Zhengqi   MMU ID 21909451
SELECT COUNT(*) AS `Unpaid Rentals Before 22/10/2020`
FROM ReservationRental
WHERE rentDate < '2020-10-22'
  AND (paid = 0 OR paid IS NULL);
-- Query 3c)   Dong Bochen   MMU ID 21909415
SELECT ROUND(COUNT(*) / (31 / 7), 2)
           AS `Reservations per Week (Oct 2020)`
FROM ReservationRental
WHERE rentDate BETWEEN '2020-10-01' AND '2020-10-31';
-- Query 3e)   Wu Xinting   MMU ID 21909450
SELECT COUNT(*) AS `Pump Maintenance Jobs in 2015`
FROM Maintenance
WHERE actionDate BETWEEN '2015-01-01' AND '2015-10-31'
  AND (LOWER(actionTaken) LIKE '%pump%'
       OR LOWER(faultDetails) LIKE '%pump%');
-- Query 3d)   Huang Chenyang   MMU ID 21909427
SELECT COUNT(*) AS `Motorboat Reservations in 2019`
FROM ReservationRental
WHERE rentDate BETWEEN '2019-01-01' AND '2019-12-31'
  AND classSizeID IN (SELECT classSizeID
                      FROM BoatClassSize
                      WHERE boatClass = 'Motor');
-- Query 3d)   Feng Zitong   MMU ID 21909414
SELECT COUNT(*) AS `Motorboat Reservations in 2019`
FROM ReservationRental
     JOIN BoatClassSize USING (classSizeID)
WHERE boatClass = 'Motor'
  AND rentDate BETWEEN '2019-01-01' AND '2019-12-31';
-- ----------------------------------------------------------------------
--  Section 4 – Queries that require a GROUP BY clause, and sometimes COUNTs
-- ----------------------------------------------------------------------
-- Query 4b)   He Yuze   MMU ID 21909444
SELECT boatClass AS Class,
       boatSize  AS Size,
       COUNT(*)  AS `Number of Reservations`
FROM ReservationRental
     JOIN BoatClassSize USING (classSizeID)
WHERE rentDate BETWEEN '2020-01-01' AND '2020-12-31'
GROUP BY boatClass, boatSize
ORDER BY COUNT(*) DESC, boatClass, boatSize;
-- Query 4e)   Shao Zhengqi   MMU ID 21909451
SELECT cs.boatClass AS Class, cs.boatSize AS Size,
       COUNT(b.boatID) AS `Number in Stock`
FROM BoatClassSize cs
     LEFT JOIN Boat b ON b.classSizeID = cs.classSizeID
                     AND b.saleDate IS NULL
GROUP BY cs.boatClass, cs.boatSize
HAVING COUNT(b.boatID) > 0
ORDER BY COUNT(b.boatID) DESC;
-- Query 4c)   Dong Bochen   MMU ID 21909415
SELECT rentPeriod AS `Hire Period Length`,
       COUNT(*) AS `Number of Reservations`
FROM ReservationRental
WHERE rentDate >= '2018-01-01'
GROUP BY rentPeriod
ORDER BY COUNT(*) DESC, rentPeriod;
-- Query 4d)   Wu Xinting   MMU ID 21909450
SELECT r1.hirePrice AS `Rental Price`,
       (SELECT COUNT(*) FROM ReservationRental r2
        WHERE r2.hirePrice = r1.hirePrice
          AND r2.actualDateBack IS NOT NULL)
           AS `Number of Rentals`
FROM ReservationRental r1
WHERE r1.actualDateBack IS NOT NULL
GROUP BY r1.hirePrice
ORDER BY `Number of Rentals` DESC, r1.hirePrice;
-- Query 4e)   Huang Chenyang   MMU ID 21909427
SELECT boatClass AS Class, boatSize AS Size,
       COUNT(*) AS `Number in Stock`
FROM Boat JOIN BoatClassSize USING (classSizeID)
WHERE saleDate IS NULL
GROUP BY boatClass, boatSize
ORDER BY COUNT(*) DESC, boatClass, boatSize;
-- Query 4d)   Feng Zitong   MMU ID 21909414
SELECT hirePrice AS `Rental Price`,
       COUNT(*) AS `Number of Rentals`
FROM ReservationRental
WHERE actualDateBack IS NOT NULL
GROUP BY hirePrice
ORDER BY COUNT(*) DESC, hirePrice;
-- Query 4a)   Dong Bochen   MMU ID 21909415
SELECT cs.boatClass AS `Class`, cs.boatSize AS `Size`,
       COUNT(r.resID) AS `Number of completed Boat Hires`
FROM BoatClassSize AS cs
LEFT JOIN Boat AS b ON b.classSizeID = cs.classSizeID
LEFT JOIN ReservationRental AS r ON r.boatID = b.boatID
     AND r.actualDateBack >= '2020-10-01'
     AND r.actualDateBack < '2020-11-01'
GROUP BY cs.boatClass, cs.boatSize
ORDER BY COUNT(r.resID) DESC, cs.boatClass, cs.boatSize;
-- ----------------------------------------------------------------------
--  Section 5 – Queries that use joins of two tables (or a subquery instead)
-- ----------------------------------------------------------------------
-- Query 5e)   He Yuze   MMU ID 21909444
SELECT CONCAT(cs.boatClass, ' ', cs.boatSize) AS `Class and Size`,
       r.rentPeriod AS `Reservation Period`,
       c.custID     AS `Customer ID`,
       CONCAT(c.custFirstName, ' ', c.custLastName) AS `Customer Name`
FROM ReservationRental r
     JOIN BoatClassSize cs ON cs.classSizeID = r.classSizeID
     JOIN Customer c       ON c.custID = r.custID
WHERE r.rentDate = '2020-10-20'
ORDER BY cs.boatClass, cs.boatSize;
-- Query 5b)   Shao Zhengqi   MMU ID 21909451
SELECT b.boatID AS `Boat ID`, cs.boatClass AS Class,
       cs.boatSize AS Size, b.boatModel AS Model
FROM Boat b JOIN BoatClassSize cs USING (classSizeID)
WHERE b.boatID NOT IN (SELECT boatID FROM ReservationRental
                       WHERE boatID IS NOT NULL)
ORDER BY b.boatID;
-- Query 5a)   Dong Bochen   MMU ID 21909415
SELECT r.resID AS `Res ID`, r.rentDate AS `Rental Date`,
       cs.boatClass AS Class, cs.boatSize AS Size,
       r.hirePrice AS `Rental Price`, c.custID AS `Cust ID`,
       c.custFirstName AS `First Name`,
       c.custLastName AS `Last Name`
FROM ReservationRental r
     JOIN BoatClassSize cs ON cs.classSizeID = r.classSizeID
     JOIN Customer c ON c.custID = r.custID
WHERE r.boatID IS NOT NULL AND (r.paid = 0 OR r.paid IS NULL)
ORDER BY r.resID;
-- Query 5c)   Wu Xinting   MMU ID 21909450
SELECT b.boatID AS `Boat ID`, cs.boatClass AS Class,
       cs.boatSize AS Size, b.boatModel AS Model,
       m.manufactName AS `Manufacturer`
FROM Boat b
     JOIN BoatClassSize cs ON cs.classSizeID = b.classSizeID
     JOIN ManufacturerSupplier m ON m.manufactID = b.manufactID
ORDER BY b.boatID;
-- Query 5d)   Huang Chenyang   MMU ID 21909427
SELECT b.boatID AS `Boat ID`, cs.boatClass AS Class,
       cs.boatSize AS Size, b.boatModel AS Model
FROM Boat b JOIN BoatClassSize cs USING (classSizeID)
WHERE b.boatID NOT IN (SELECT boatID FROM Maintenance)
ORDER BY b.boatID;
-- Query 5f)   Feng Zitong   MMU ID 21909414
SELECT b.boatID AS `Boat ID`, c.custID AS `Cust ID`,
       CONCAT(c.custFirstName, ' ', c.custLastName)
           AS `Customer Name`,
       c.custEmail AS Email, r.rentDate AS `Rental Date`,
       cs.boatClass AS Class, cs.boatSize AS Size
FROM ReservationRental r
     JOIN Boat b ON b.boatID = r.boatID
     JOIN Customer c ON c.custID = r.custID
     JOIN BoatClassSize cs ON cs.classSizeID = b.classSizeID
WHERE r.actualDateBack IS NULL AND r.boatID IS NOT NULL
ORDER BY r.rentDate;
-- ----------------------------------------------------------------------
--  Section 6 – Advanced queries that use joins of three tables
-- ----------------------------------------------------------------------
-- Query 6b)   He Yuze   MMU ID 21909444
SELECT r.resID       AS `Res ID`,
       c.custFirstName AS `First Name`,
       c.custLastName  AS `Last Name`,
       r.rentDate      AS `Rental Date`,
       b.boatModel     AS Model,
       cs.boatClass    AS Class,
       cs.boatSize     AS Size,
       r.rentPeriod    AS Period
FROM ReservationRental r
     JOIN Customer c       ON c.custID = r.custID
     JOIN Boat b           ON b.boatID = r.boatID
     JOIN BoatClassSize cs ON cs.classSizeID = b.classSizeID
WHERE r.rentPeriod > 1
ORDER BY r.resID;
-- Query 6a)   Shao Zhengqi   MMU ID 21909451
SELECT b.boatID AS `Boat ID`, c.custID AS `Cust ID`,
       CONCAT(c.custFirstName, ' ', c.custLastName)
           AS `Customer Name`,
       c.custEmail AS Email, r.rentDate AS `Rental Date`,
       cs.boatClass AS Class, cs.boatSize AS Size,
       b.boatModel AS Model
FROM ReservationRental r
     JOIN Boat b ON b.boatID = r.boatID
     JOIN Customer c ON c.custID = r.custID
     JOIN BoatClassSize cs ON cs.classSizeID = b.classSizeID
WHERE r.actualDateBack IS NULL AND r.boatID IS NOT NULL
ORDER BY r.rentDate;
-- Query 6c)   Dong Bochen   MMU ID 21909415
SELECT cs.boatClass AS Class, cs.boatSize AS Size,
       COUNT(*) AS `Maintenance Jobs`
FROM Maintenance m
     JOIN Boat b ON b.boatID = m.boatID
     JOIN BoatClassSize cs ON cs.classSizeID = b.classSizeID
WHERE YEAR(m.actionDate) BETWEEN 2015 AND 2020
  AND m.actionTaken <> 'Normal Service'
GROUP BY cs.boatClass, cs.boatSize
ORDER BY COUNT(*) DESC;
-- Query 6e)   Wu Xinting   MMU ID 21909450
SELECT r.resID AS `Res ID`, c.custFirstName AS `First Name`,
       c.custLastName AS `Last Name`, c.custTel AS Telephone,
       b.boatModel AS Model
FROM ReservationRental r
     JOIN Customer c ON c.custID = r.custID
     JOIN Boat b ON b.boatID = r.boatID
WHERE b.boatModel LIKE '%Blaster%'
  AND c.custFirstName LIKE 'T%';
-- Query 6c)   Huang Chenyang   MMU ID 21909427
SELECT cs.boatClass AS Class, cs.boatSize AS Size,
       COUNT(*) AS `Maintenance Jobs`
FROM Maintenance m
     JOIN Boat b USING (boatID)
     JOIN BoatClassSize cs USING (classSizeID)
WHERE m.actionDate BETWEEN '2015-01-01' AND '2020-12-31'
  AND m.actionTaken NOT LIKE '%service%'
GROUP BY cs.boatClass, cs.boatSize
ORDER BY COUNT(*) DESC;
-- Query 6e)   Feng Zitong   MMU ID 21909414
SELECT r.resID AS `Res ID`, c.custFirstName AS `First Name`,
       c.custLastName AS `Last Name`, c.custTel AS Telephone,
       b.boatModel AS Model
FROM ReservationRental r, Customer c, Boat b
WHERE r.custID = c.custID
  AND r.boatID = b.boatID
  AND b.boatModel REGEXP 'Blaster'
  AND c.custFirstName LIKE 'T%';
-- Query 6d)   Shao Zhengqi   MMU ID 21909451
SELECT cs.boatSize AS `Sailing Boat Size`,
       COUNT(m.maintID) AS `Maintenance Jobs`
FROM BoatClassSize AS cs
LEFT JOIN Boat AS b ON b.classSizeID = cs.classSizeID
LEFT JOIN Maintenance AS m ON m.boatID = b.boatID
     AND COALESCE(m.actionDate, m.faultDate) >= '2015-01-01'
WHERE cs.boatClass = 'Sail'
GROUP BY cs.boatSize
ORDER BY COUNT(m.maintID) DESC, cs.boatSize;
-- ----------------------------------------------------------------------
--  Section 7 – Advanced queries that require a subquery
-- ----------------------------------------------------------------------
-- Query 7f)   He Yuze   MMU ID 21909444
SELECT 'Stock' AS Category, COUNT(*) AS `Number of Boats`
FROM Boat b JOIN BoatClassSize cs USING (classSizeID)
WHERE cs.boatClass = 'Motor' AND cs.boatSize = 'Std'
  AND (b.saleDate IS NULL OR b.saleDate > '2020-10-20')
UNION ALL
SELECT 'Booked', COUNT(*)
FROM Boat b JOIN BoatClassSize cs USING (classSizeID)
WHERE cs.boatClass = 'Motor' AND cs.boatSize = 'Std'
  AND (b.saleDate IS NULL OR b.saleDate > '2020-10-20')
  AND b.boatID IN (SELECT boatID FROM ReservationRental
                   WHERE rentDate = '2020-10-20' AND boatID IS NOT NULL)
UNION ALL
SELECT 'Under Maintenance', COUNT(*)
FROM Boat b JOIN BoatClassSize cs USING (classSizeID)
WHERE cs.boatClass = 'Motor' AND cs.boatSize = 'Std'
  AND (b.saleDate IS NULL OR b.saleDate > '2020-10-20')
  AND b.boatID IN (SELECT boatID FROM Maintenance
                   WHERE faultDate <= '2020-10-20'
                     AND (actionDate >= '2020-10-20' OR actionDate IS NULL));
-- Query 7a)   Shao Zhengqi   MMU ID 21909451
SELECT ROUND(100 * SUM(paid = 0 OR paid IS NULL) / COUNT(*), 2)
           AS `Percentage Not Paid`
FROM ReservationRental
WHERE boatID IS NOT NULL;
-- Query 7c)   Dong Bochen   MMU ID 21909415
SELECT r.resID AS `Res ID`, r.custID AS `Cust ID`,
       r.rentDate AS `Rental Date`
FROM ReservationRental r
WHERE r.rentDate BETWEEN '2020-10-20' AND '2020-10-25'
  AND r.boatID IS NOT NULL
  AND r.custID IN (SELECT h.custID
                   FROM ReservationRental h
                   WHERE h.rentDate < '2020-01-01'
                     AND h.boatID IS NOT NULL
                     AND (h.paid = 0 OR h.paid IS NULL))
ORDER BY r.resID;
-- Query 7e)   Wu Xinting   MMU ID 21909450
SELECT r.resID AS `Res ID`, r.custID AS `Cust ID`,
       c.custFirstName AS `First Name`,
       c.custLastName AS `Last Name`,
       c.custTel AS Telephone, r.rentDate AS `Rental Date`
FROM ReservationRental r
     JOIN Customer c ON c.custID = r.custID
WHERE r.rentDate BETWEEN '2020-10-20' AND '2020-10-25'
  AND r.boatID IS NOT NULL
  AND r.custID IN (SELECT h.custID
                   FROM ReservationRental h
                   WHERE h.rentDate < '2020-10-20'
                     AND h.boatID IS NOT NULL
                     AND h.actualDateBack IS NULL)
ORDER BY r.resID;
-- Query 7g)   Huang Chenyang   MMU ID 21909427
SELECT COUNT(*) AS `Large Sailboats Available`
FROM Boat b JOIN BoatClassSize cs USING (classSizeID)
WHERE cs.boatClass = 'Sail' AND cs.boatSize = 'Lrg'
  AND b.saleDate IS NULL
  AND b.boatID NOT IN (SELECT boatID FROM ReservationRental
                       WHERE rentDate = '2020-10-20'
                         AND boatID IS NOT NULL)
  AND b.boatID NOT IN (SELECT boatID FROM Maintenance
                       WHERE faultDate <= '2020-10-20'
                         AND (actionDate >= '2020-10-20'
                              OR actionDate IS NULL));
-- Query 7d)   Feng Zitong   MMU ID 21909414
SELECT b.boatID AS `Boat ID`, cs.boatClass AS Class,
       cs.boatSize AS Size, b.boatModel AS Model
FROM Boat b JOIN BoatClassSize cs USING (classSizeID)
WHERE b.boatID NOT IN (SELECT boatID FROM Maintenance
                       WHERE actionDate >= '2018-01-01'
                         AND actionTaken LIKE '%service%')
ORDER BY b.boatID;
-- Query 7b)   Shao Zhengqi   MMU ID 21909451
SELECT ROUND(100.0 * COUNT(CASE WHEN boatID IS NULL THEN 1 END)
             / NULLIF(COUNT(*), 0), 2)
           AS `Percentage Never Picked Up`
FROM ReservationRental;
