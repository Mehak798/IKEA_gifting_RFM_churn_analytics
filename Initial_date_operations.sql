USE EcommerceCustomerAnalytics;

-- Check row counts after import 

SELECT COUNT(*) AS Rows_2009_2010 FROM dbo.[Year 2009-2010];
SELECT COUNT(*) AS Rows_2010_2011 FROM dbo.[Year 2010-2011];

-- combine both years table and convert types safely
SELECT
	Invoice, StockCode, Description, Quantity,

	COALESCE(
		TRY_CONVERT(datetime2, InvoiceDate, 120),
		TRY_CONVERT(datetime2, InvoiceDate, 105)
	) AS InvoiceDate,

	TRY_CONVERT(decimal(10, 2), Price) AS Price,
	Customer_ID, Country, '2009-2010' AS SourceSheet
INTO dbo.RetailCombined
FROM dbo.[Year 2009-2010]

UNION ALL

SELECT
	Invoice, StockCode, Description, Quantity,

	COALESCE(
		TRY_CONVERT(datetime2, InvoiceDate, 120),
		TRY_CONVERT(datetime2, InvoiceDate, 105)
	) AS InvoiceDate,

	TRY_CONVERT(decimal(10,2), Price) AS Price,
	Customer_ID, Country, '2010-2011' AS SourceSheet
FROM dbo.[Year 2010-2011];

-- Confirm the conversion worked properly, also checking any null values in new table

SELECT COUNT(*) AS Total_Rows FROM dbo.RetailCombined;
SELECT COUNT(*) AS Failed_Dates FROM dbo.RetailCombined WHERE InvoiceDate IS NULL;
SELECT COUNT(*) AS Failed_Prices FROM dbo.RetailCombined WHERE Price IS NULL;

-- DATA EXPLORATION, finding null values, redundancy, -ve values or 0, 

-- 1. CHECK 1 - MISSING CUSTOMER ID
SELECT COUNT(*) AS Missing_customerID 
FROM dbo.RetailCombined WHERE Customer_ID IS NULL;

-- 2. CHECK2 - NEGATIVE OR ZERO QUANTITY
SELECT COUNT(*) AS Negative_Qyt
FROM dbo.RetailCombined WHERE Quantity <= 0;

-- 3. CHECK3 - MISSING DESCRIPTION
SELECT COUNT(*) AS Missing_Description
FROM dbo.RetailCombined WHERE Description IS NULL;

-- 4. CHECK4 - EXACT DUPLICATE ROWS
SELECT Invoice,	StockCode, Description,	Quantity, InvoiceDate,	Price, Customer_ID, Country,
	COUNT(*) AS ExactDupCount
FROM dbo.RetailCombined
GROUP BY  Invoice,	StockCode, Description,	Quantity, InvoiceDate,	Price, Customer_ID, Country
HAVING COUNT(*) > 1;


-- REMOVING DUPLICATES OR DEPUPLICATE/ NON-REDUNDANT ROWS AND PRODUCED THE FINAL CLEANED TABLE
-- moving cleaned data into other table using CTE

WITH Remove_dup AS (
	SELECT *,
	ROW_NUMBER() OVER (
	PARTITION BY Invoice,	StockCode, Description,	Quantity, InvoiceDate,	Price, Customer_ID, Country
	ORDER BY(SELECT NULL)
	) AS RowNum
	FROM dbo.RetailCombined
)
SELECT Invoice,	StockCode, Description,	Quantity, InvoiceDate,	Price, Customer_ID, Country, SourceSheet
INTO Retail_Cleaned
FROM Remove_dup
WHERE RowNum = 1;

-- DROP TABLE dbo.RetailCleaned;

-- FINALLY EXPORTING DATA IN CSV FORMAT 
SELECT * FROM dbo.Retail_Cleaned;


