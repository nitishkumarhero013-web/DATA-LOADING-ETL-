create database Loading;

use Loading;

CREATE TABLE SalesOrders (
    Order_ID VARCHAR(10) PRIMARY KEY,
    Customer_ID VARCHAR(10) NOT NULL,
    Sales_Amount DECIMAL(10,2) NOT NULL,
    Order_Date DATE NOT NULL);
    
    
    CREATE TABLE SalesOrders_Staging (
    Order_ID VARCHAR(10),
    Customer_ID VARCHAR(10),
    Sales_Amount VARCHAR(50),
    Order_Date VARCHAR(20));

INSERT INTO SalesOrders_Staging VALUES
('O101','C001','4500','12-01-2024'),
('O102','C002',NULL,'15-01-2024'),
('O103','C003','3200','2024/01/18'),
('O101','C001','4500','12-01-2024'),
('O104','C004','Three Thousand','20-01-2024'),
('O105','C005','5100','25-01-2024');

select * from SalesOrders_Staging;

## Q2. Primary Key Validation

SELECT Order_ID, COUNT(*) 
FROM SalesOrders_Staging
GROUP BY Order_ID
HAVING COUNT(*) > 1;

## Q3 Missing Value Analysis

SELECT * 
FROM SalesOrders_Staging
WHERE Sales_Amount IS NULL;


## Q4. Data Type Validation

SELECT * 
FROM SalesOrders_Staging
WHERE Sales_Amount AS DECIMAl IS NULL;


##  Q5. Date Format Consistency
# Answer 5: Formats present:
# - DD-MM-YYYY → 12-01-2024, 15-01-2024, 20-01-2024, 25-01-2024
# - YYYY/MM/DD → 2024/01/18
# Problem: SQL engines expect a consistent format for DATE columns. Mixed formats cause parsing errors.

## Q6. Load Readiness Decision
# Answer 6: -  ❌ No, dataset should not be loaded directly.
# - Reasons:
# - Duplicate primary key (O101).
# - Missing values (O102).
# - Non-numeric data in numeric column (O104).
# - Inconsistent date formats.

## Q7. Pre-Load Validation Checklist
# Answer 7: - Check Primary Key uniqueness.
# - Validate data types (numeric, date).
# - Handle missing values.
# - Ensure consistent date format.
# - Remove duplicates

## Q8. Cleaning Strategy

# Remove duplicates:

DELETE FROM SalesOrders_Staging
WHERE Order_ID IN (
    SELECT Order_ID
    FROM SalesOrders_Staging
    GROUP BY Order_ID
    HAVING COUNT(*) > 1
)
AND Order_Date <> '12-01-2024';


# - Fix missing values: Replace NULL with 0 or impute average.

UPDATE SalesOrders_Staging
SET Sales_Amount = 0
WHERE Sales_Amount IS NULL;

# - Convert non-numeric values:

UPDATE SalesOrders_Staging
SET Sales_Amount = 3000
WHERE Sales_Amount = 'Three Thousand';

# Standardize date format:

UPDATE SalesOrders_Staging
SET Order_Date = CONVERT(DATE, Order_Date, 105);

## Q9. Loading Strategy Selection
# Answer 9: - Incremental Load should be used (since it’s daily sales data).
# - Reason: Only new records need to be added each day, avoiding full reload overhead.

##  Q10. BI Impact Scenario
# - Incorrect KPI: Total Sales will be inflated due to duplicate O101 and fail due to NULL or text values.
# - Problematic records: O101, O102, O104.
# - Reason BI won’t detect: BI tools assume clean, structured data; they don’t validate schema or enforce constraints.
