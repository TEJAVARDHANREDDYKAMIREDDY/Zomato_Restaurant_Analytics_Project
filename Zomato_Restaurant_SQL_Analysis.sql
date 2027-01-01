CREATE DATABASE zomato_project;

USE zomato_project;

CREATE TABLE Zomato (
    RestaurantID INT,
    RestaurantName VARCHAR(255),
    CountryCode INT,
    City VARCHAR(100),
    Address VARCHAR(500),
    Locality VARCHAR(255),
    LocalityVerbose VARCHAR(500),
    Longitude DECIMAL(10,6),
    Latitude DECIMAL(10,6),
    Cuisines VARCHAR(255),
    Currency VARCHAR(100),
    Has_Table_booking VARCHAR(10),
    Has_Online_delivery VARCHAR(10),
    Is_delivering_now VARCHAR(10),
    Switch_to_order_menu VARCHAR(10),
    Price_range INT,
    Votes INT,
    Average_Cost_for_two INT,
    Rating DECIMAL(3,1),
    Datekey_Opening DATE
);

SHOW TABLES;

DESC zomato;

-- ENABLE LOCAL INFILE

SHOW VARIABLES LIKE 'local_infile';
SET GLOBAL local_infile = 1;

-- IMPORT CSV DATA

LOAD DATA LOCAL INFILE 'C:/Users/K TEJA VARDHAN REDDY/Desktop/EXCELR PROJECTS/EXCELR PROJECT 3/DATA/Zomata.csv'
INTO TABLE zomato
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

-- ------------------
-- 1. DATA CLEANING
-- ------------------


-- 1. SHOW ALL DATA
SELECT * FROM ZOMATO;

-- 2. CHECK ROWS
SELECT COUNT(*) AS TOTAL_ROWS
FROM zomato;

-- 3. CHECK NULL VALUES
SELECT
    SUM(RestaurantID IS NULL) AS RestaurantID_Null,
    SUM(RestaurantName IS NULL) AS RestaurantName_Null,
    SUM(CountryCode IS NULL) AS CountryCode_Null,
    SUM(City IS NULL) AS City_Null,
    SUM(Address IS NULL) AS Address_Null,
    SUM(Locality IS NULL) AS Locality_Null,
    SUM(LocalityVerbose IS NULL) AS LocalityVerbose_Null,
    SUM(Longitude IS NULL) AS Longitude_Null,
    SUM(Latitude IS NULL) AS Latitude_Null,
    SUM(Cuisines IS NULL) AS Cuisines_Null,
    SUM(Currency IS NULL) AS Currency_Null,
    SUM(Has_Table_booking IS NULL) AS Has_Table_booking_Null,
    SUM(Has_Online_delivery IS NULL) AS Has_Online_delivery_Null,
    SUM(Is_delivering_now IS NULL) AS Is_delivering_now_Null,
    SUM(Switch_to_order_menu IS NULL) AS Switch_to_order_menu_Null,
    SUM(Price_range IS NULL) AS Price_range_Null,
    SUM(Votes IS NULL) AS Votes_Null,
    SUM(Average_Cost_for_two IS NULL) AS Average_Cost_for_two_Null,
    SUM(Rating IS NULL) AS Rating_Null,
    SUM(Datekey_Opening IS NULL) AS Datekey_Opening_Null
FROM zomato;

-- 4. UNIQUE ROWS COUNT PARTICULAR COLUMN
SELECT COUNT(DISTINCT RestaurantID) AS Unique_RestaurantID
FROM zomato;

-- 5. CHECK DUPLICATE ROWS
SELECT RestaurantID, COUNT(*) AS Count
FROM zomato
GROUP BY RestaurantID
HAVING COUNT(*) > 1;

-- 6. REMOVE UNWANTED SPACES
SET SQL_SAFE_UPDATES = 0;
UPDATE zomato
SET RestaurantName = TRIM(RestaurantName);

-- 7. SHOW ALL COLUMNS
SHOW COLUMNS FROM zomato;


-- -------------------------
-- 2. CREATE COUNTRY MAP TABLE
-- -------------------------

-- 1. SHOW DISTINCT CODES
SELECT distinct countrycode
FROM ZOMATO
ORDER BY COUNTRYCODE;

-- 2. CREATE TABLE
CREATE TABLE CountryMap(
	CountryCode int,
    CountryName varchar(255)
);

INSERT INTO CountryMap VALUES 
(1,'India'),
(14,'Australia'),
(30,'Brazil'),
(37,'Canada'),
(94,'Indonesia'),
(148,'New Zealand'),
(162,'Philippines'),
(166,'Qatar'),
(184,'Singapore'),
(189,'South Africa'),
(191,'Sri Lanka'),
(208,'Turkey'),
(214,'UAE'),
(215,'United Kingdom'),
(216,'United States');

SELECT * FROM CountryMap;


-- -------------------------
-- 3. CREATE CALENDER TABLE
-- -------------------------

-- 1. SHOW MIN AND MAX DATE
SELECT 
	MIN(Datekey_Opening) as Start_Date,
    MAX(Datekey_opening) as End_Date
FROM Zomato;

-- 2. CREATE CALENDER TABLE
CREATE TABLE calendar (
    Datekey DATE,
    `Year` INT,
    Monthno INT,
    Monthfullname VARCHAR(20),
    `Quarter` VARCHAR(2),
    YearMonth VARCHAR(10),
    Weekdayno INT,
    Weekdayname VARCHAR(20),
    FinancialMonth VARCHAR(5),
    FinancialQuarter VARCHAR(5)
);

SELECT * FROM calendar;

SET SESSION cte_max_recursion_depth = 10000;

INSERT INTO calendar
WITH RECURSIVE dates AS
(
    SELECT MIN(Datekey_Opening) AS Datekey
    FROM zomato

    UNION ALL

    SELECT DATE_ADD(Datekey, INTERVAL 1 DAY)
    FROM dates
    WHERE Datekey < (
        SELECT MAX(Datekey_Opening)
        FROM zomato
    )
)

SELECT
    Datekey,
    YEAR(Datekey),
    MONTH(Datekey),
    MONTHNAME(Datekey),
    CONCAT('Q', QUARTER(Datekey)),
    DATE_FORMAT(Datekey, '%Y-%b'),
    WEEKDAY(Datekey) + 1,
    DAYNAME(Datekey),
    CONCAT('FM', MOD(MONTH(Datekey) + 8, 12) + 1),
    CONCAT('FQ', CEIL((MOD(MONTH(Datekey) + 8, 12) + 1) / 3))

FROM dates;

SELECT * FROM calendar;
SELECT COUNT(*) AS Total_Dates
FROM calendar;

-- ---------------
-- 4. CREATE VIEW
-- ---------------
CREATE VIEW Zomato_View as

SELECT z.*,
	cm.CountryName,
    c.`Year`,
    c.Monthno,
    c.Monthfullname,
    c.`Quarter`,
    c.YearMonth,
    c.Weekdayno,
    c.Weekdayname,
    c.FinancialMonth,
    c.FinancialQuarter
FROM zomato as z 

LEFT JOIN countrymap as cm
	ON Z.CountryCode = cm.CountryCode
    
LEFT JOIN Calendar as c
	ON Z.Datekey_Opening = c.Datekey;
    
SELECT * FROM Zomato_View;


-- -------------------------
-- SQL ANALYSIS PROJECT 
-- -------------------------

SELECT * FROM ZOMATO;


-- KPI'S
-- 1. TOTAL RESTAURANTS
SELECT COUNT(DISTINCT RestaurantID) AS Total_Restaurants
FROM zomato_View;

-- 2. TOTAL COUNTRIES
SELECT COUNT(DISTINCT CountryCode) as Total_Countries
FROM zomato_View;

-- 3. TOTAL CITIES
SELECT COUNT(DISTINCT city) as Total_Cities
FROM zomato_View;

-- 4. AVG RATING
SELECT AVG(Rating) as Average_Rating
FROM zomato_view;

-- 5. TOTAL VOTES
SELECT SUM(votes) as TOTAL_VOTES
FROM zomato_view;

-- 6. AVG COST FOR TWO
SELECT AVG(Average_Cost_for_two) as Avg_Cost_for_two
FROM zomato_view;


-- CHARTS

-- 1. RESTAURANTS BY COUNTRY
SELECT CountryName, COUNT(DISTINCT RestaurantID) as Total_Restaurants
FROM zomato_view
GROUP BY CountryName;

-- 2. RESTAURANTS BY YEAR
SELECT `Year`, COUNT(DISTINCT RestaurantID) AS Total_restaurants
FROM zomato_view
GROUP BY Year;

-- 3. RESTAURANTS BY RATING

SELECT 
	CASE
		WHEN Rating is null THEN 'Not Rated'
        WHEN Rating < 2 THEN "Poor"
        WHEN Rating < 3 THEN "Average"
        WHEN Rating < 4 THEN "Good"
        ELSE "Excellent"
	END AS Rating_Category,
    
    COUNT(DISTINCT RestaurantID) Total_restaurants
FROM zomato_view
GROUP BY Rating_Category;

-- 4. RESTAURANTS BY HAS TABLE BOOKING
SELECT
    Has_Table_booking,
    COUNT(DISTINCT RestaurantID) AS Total_Restaurants,
    CONCAT(
    ROUND(
        COUNT(DISTINCT RestaurantID) * 100.0 /
        (SELECT COUNT(DISTINCT RestaurantID) FROM zomato),
        2
    ),"%") AS Percentage
FROM zomato
GROUP BY Has_Table_booking;

-- 5. RESTAURANTS BY FINANCIAL MONTH AND QUARTER
SELECT
    FinancialMonth,
    FinancialQuarter,
    COUNT(DISTINCT RestaurantID) AS Total_Restaurants
FROM zomato_view
GROUP BY
    FinancialMonth,
    FinancialQuarter
ORDER BY
    Total_Restaurants ASC;
    
-- 6. PERCENTAGE OF RESTAURANTS HAS ONLINE DELIVERY
SELECT 
	Has_Online_delivery,
    COUNT(distinct RestaurantID) as Total_Restaurants,
    CONCAT(
    ROUND(
    COUNT(DISTINCT RestaurantID) * 100.0/
    (SELECT COUNT(RestaurantID) FROM zomato_view)
    ,2),"%") AS Percentage
FROM zomato_view
GROUP BY Has_Online_delivery;

-- 7. RESTAURANTS OPENINGS BY DAY OF THE WEEK 
SELECT 
	Weekdayname,
    COUNT(RestaurantID) as Total_Restaurants
FROM zomato_view
GROUP BY Weekdayname;

-- 8. RESTAURNATS BY AVG COST BUCKET
SELECT 
	CASE 
		WHEN Average_Cost_for_Two <= 500 THEN 'Low (0-500)'
        WHEN Average_Cost_for_Two <= 1000 THEN 'Medium (501-1000)'
        WHEN Average_Cost_for_Two <= 2000 THEN 'High (1001-2000)'
        ELSE 'Premium (2000+)'
	END AS Price_Bucket,
    COUNT(RestaurantID) as Total_Restaurants
FROM zomato_view
GROUP BY Price_Bucket;

-- 9. TOP CUSINESS BY RESTAURANTS COUNT
SELECT 
	Cuisines,
    COUNT(RestaurantID) as Total_Restaurants
FROM zomato_view
GROUP BY Cuisines
ORDER BY Total_Restaurants DESC
LIMIT 10;

-- 10. RESTAURANTS BY CITY
SELECT 
	City,
    COUNT(RestaurantID) as Total_Restaurants
FROM zomato_view
GROUP BY City
ORDER BY Total_Restaurants DESC
LIMIT 10;

-- 11. RESTAURANTS BY IS DELIVERING NOW
SELECT 
	Is_Delivering_now,
    COUNT(RestaurantID) as Total_Restaurants,
    CONCAT(
    ROUND(
    COUNT(RestaurantID) * 100.0 /
    (SELECT COUNT(RestaurantID) FROM zomato_view)
    ,2),'%') AS Percentage
FROM zomato_view
GROUP BY Is_Delivering_now;

    

    
