-- ============================================================
-- Assignment 1 — Electric Vehicle Database (MySQL)
-- Database: EVChargingDB
-- ============================================================


-- ============================================================
-- TASK 0 — Create and select the database
-- ============================================================
CREATE DATABASE IF NOT EXISTS EVChargingDB;
USE EVChargingDB;


-- ============================================================
-- TASK 1 — Create table EVDetails
-- ============================================================
CREATE TABLE EVDetails (
    EV_ID          INT          AUTO_INCREMENT PRIMARY KEY NOT NULL,
    VIN            VARCHAR(20)  NOT NULL,
    Make           VARCHAR(50)  NOT NULL,
    Model          VARCHAR(50)  NOT NULL,
    Year           INT          NOT NULL,
    ElectricRange  INT          NOT NULL
);


-- ============================================================
-- TASK 2 — Create table ChargingStation
-- ============================================================
CREATE TABLE ChargingStation (
    StationID       INT          AUTO_INCREMENT PRIMARY KEY NOT NULL,
    StationName     VARCHAR(100) NOT NULL,
    City            VARCHAR(50)  NOT NULL,
    State           CHAR(2)      NOT NULL,
    ZIP             VARCHAR(10)  NOT NULL,
    Level1Num       INT          NOT NULL DEFAULT 0,
    Level2Num       INT          NOT NULL DEFAULT 0,
    DCFastNum       INT          NOT NULL DEFAULT 0,
    EVConnectorType VARCHAR(50)  NOT NULL,
    EV_ID           INT,
    CONSTRAINT fk_ev FOREIGN KEY (EV_ID) REFERENCES EVDetails(EV_ID)
);


-- ============================================================
-- IMPORT — Load CSV data using LOAD DATA INFILE (extra credit)
-- NOTE: Run these after placing the CSV files in MySQL's
--       secure_file_priv directory (check with:
--       SHOW VARIABLES LIKE 'secure_file_priv';)
--       Remove the header row from each CSV before importing,
--       or use IGNORE 1 ROWS as shown below.
-- ============================================================

-- Import EVDetails.csv FIRST (parent table)
LOAD DATA INFILE '/var/lib/mysql-files/EVDetails.csv'
INTO TABLE EVDetails
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(EV_ID, VIN, Make, Model, Year, ElectricRange);

-- Import ChargingStation.csv SECOND (child table — FK depends on EVDetails)
LOAD DATA INFILE '/var/lib/mysql-files/ChargingStation.csv'
INTO TABLE ChargingStation
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(StationID, StationName, City, State, ZIP,
 Level1Num, Level2Num, DCFastNum, EVConnectorType, EV_ID);


-- ============================================================
-- TASK 3 — Concatenate Make + Model
-- Return one column named MakeModel (e.g. "Tesla Model 3")
-- ============================================================
SELECT CONCAT(Make, ' ', Model) AS MakeModel
FROM EVDetails
LIMIT 5;


-- ============================================================
-- TASK 4 — Half of ElectricRange (rounded to whole number)
-- Return VIN and HalfRange
-- ============================================================
SELECT VIN,
       ROUND(ElectricRange / 2) AS HalfRange
FROM EVDetails
LIMIT 5;


-- ============================================================
-- TASK 5 — INNER JOIN EVs and Stations
-- Only rows where a FK link exists
-- ============================================================
SELECT e.EV_ID,
       e.Make,
       e.Model,
       cs.StationName,
       cs.City,
       cs.State
FROM EVDetails AS e
INNER JOIN ChargingStation AS cs ON e.EV_ID = cs.EV_ID
LIMIT 5;


-- ============================================================
-- TASK 6 — LEFT JOIN (all EVs; station fields NULL when no link)
-- ============================================================
SELECT e.EV_ID,
       e.Make,
       e.Model,
       cs.StationName,
       cs.City,
       cs.State
FROM EVDetails AS e
LEFT JOIN ChargingStation AS cs ON e.EV_ID = cs.EV_ID
LIMIT 5;


-- ============================================================
-- TASK 7 — RIGHT JOIN (all Stations; EV fields NULL when no link)
-- ============================================================
SELECT e.EV_ID,
       e.Make,
       e.Model,
       cs.StationID,
       cs.StationName,
       cs.City,
       cs.State
FROM EVDetails AS e
RIGHT JOIN ChargingStation AS cs ON e.EV_ID = cs.EV_ID
LIMIT 5;


-- ============================================================
-- TASK 8 — Latest 5 EVs by EV_ID (highest IDs = most recent)
-- ============================================================
SELECT *
FROM EVDetails
ORDER BY EV_ID DESC
LIMIT 5;


-- ============================================================
-- TASK 9 — Filter by Make using IN (Tesla, BMW, Nissan only)
-- ============================================================
SELECT *
FROM EVDetails
WHERE Make IN ('Tesla', 'BMW', 'Nissan')
LIMIT 5;


-- ============================================================
-- TASK 10 — Compare VIN prefix vs suffix (lexicographic)
-- Return rows where LEFT(VIN, 2) > RIGHT(VIN, 2)
-- ============================================================
SELECT *
FROM EVDetails
WHERE LEFT(VIN, 2) > RIGHT(VIN, 2)
LIMIT 5;


-- ============================================================
-- TASK 11 — Year > 2018, ElectricRange > 200,
--           connector type IN ('Tesla','CCS','CHAdeMO')
--           Show Make, Model, Year, HalfRange, EVConnectorType
--           Sort by Year DESC
-- ============================================================
SELECT e.Make,
       e.Model,
       e.Year,
       ROUND(e.ElectricRange / 2) AS HalfRange,
       cs.EVConnectorType
FROM EVDetails AS e
INNER JOIN ChargingStation AS cs ON e.EV_ID = cs.EV_ID
WHERE e.Year > 2018
  AND e.ElectricRange > 200
  AND cs.EVConnectorType IN ('Tesla', 'CCS', 'CHAdeMO')
ORDER BY e.Year DESC
LIMIT 5;


-- ============================================================
-- TASK 12 — Stations where Level1Num + Level2Num + DCFastNum > 10
--           Include TotalConnectors; sort descending
-- ============================================================
SELECT StationID,
       StationName,
       City,
       State,
       Level1Num,
       Level2Num,
       DCFastNum,
       (Level1Num + Level2Num + DCFastNum) AS TotalConnectors
FROM ChargingStation
WHERE (Level1Num + Level2Num + DCFastNum) > 10
ORDER BY TotalConnectors DESC
LIMIT 5;
