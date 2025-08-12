-- =====================================================
-- DATABASE SETUP SCRIPT
-- Creating the sales analysis database
-- =====================================================

-- Create the database
CREATE DATABASE IF NOT EXISTS sales_analysis;
USE sales_analysis;

-- Create the sales_data table
CREATE TABLE sales_data (
    OrderID VARCHAR(10) PRIMARY KEY,
    CustomerID VARCHAR(10) NOT NULL,
    CustomerName VARCHAR(100) NOT NULL,
    ProductID VARCHAR(10) NOT NULL,
    ProductName VARCHAR(200) NOT NULL,
    Category VARCHAR(50) NOT NULL,
    SubCategory VARCHAR(50) NOT NULL,
    OrderDate DATE NOT NULL,
    ShipDate DATE NOT NULL,
    Sales DECIMAL(10,2) NOT NULL,
    Quantity INT NOT NULL,
    Discount DECIMAL(3,2) NOT NULL,
    Profit DECIMAL(10,2) NOT NULL,
    Region VARCHAR(20) NOT NULL,
    Country VARCHAR(20) NOT NULL,
    City VARCHAR(50) NOT NULL,
    State VARCHAR(10) NOT NULL
);

-- Create indexes for better query performance
CREATE INDEX idx_customer_id ON sales_data(CustomerID);
CREATE INDEX idx_product_id ON sales_data(ProductID);
CREATE INDEX idx_order_date ON sales_data(OrderDate);
CREATE INDEX idx_region ON sales_data(Region);
CREATE INDEX idx_category ON sales_data(Category);

-- Insert sample data (first 10 records as example)
INSERT INTO sales_data VALUES
('1001', 'C001', 'John Smith', 'P001', 'Laptop', 'Electronics', 'Computers', '2023-01-15', '2023-01-18', 1299.99, 1, 0.05, 194.99, 'North', 'USA', 'New York', 'NY'),
('1002', 'C002', 'Sarah Johnson', 'P002', 'Smartphone', 'Electronics', 'Mobile', '2023-01-16', '2023-01-19', 899.99, 1, 0.00, 179.99, 'North', 'USA', 'Boston', 'MA'),
('1003', 'C003', 'Michael Brown', 'P003', 'Desk Chair', 'Furniture', 'Office', '2023-01-17', '2023-01-20', 299.99, 2, 0.10, 44.99, 'North', 'USA', 'Chicago', 'IL'),
('1004', 'C004', 'Emily Davis', 'P004', 'Bluetooth Speaker', 'Electronics', 'Audio', '2023-01-18', '2023-01-21', 149.99, 1, 0.00, 29.99, 'North', 'USA', 'Seattle', 'WA'),
('1005', 'C005', 'David Wilson', 'P005', 'Office Desk', 'Furniture', 'Office', '2023-01-19', '2023-01-22', 599.99, 1, 0.15, 89.99, 'North', 'USA', 'Denver', 'CO'),
('1006', 'C006', 'Lisa Anderson', 'P006', 'Tablet', 'Electronics', 'Computers', '2023-01-20', '2023-01-23', 499.99, 1, 0.00, 99.99, 'South', 'USA', 'Atlanta', 'GA'),
('1007', 'C007', 'Robert Taylor', 'P007', 'Wireless Mouse', 'Electronics', 'Computers', '2023-01-21', '2023-01-24', 49.99, 3, 0.05, 7.49, 'South', 'USA', 'Miami', 'FL'),
('1008', 'C008', 'Jennifer Martinez', 'P008', 'Office Chair', 'Furniture', 'Office', '2023-01-22', '2023-01-25', 199.99, 1, 0.00, 39.99, 'South', 'USA', 'Dallas', 'TX'),
('1009', 'C009', 'Christopher Lee', 'P009', 'Headphones', 'Electronics', 'Audio', '2023-01-23', '2023-01-26', 199.99, 1, 0.10, 29.99, 'South', 'USA', 'Houston', 'TX'),
('1010', 'C010', 'Amanda Garcia', 'P010', 'Monitor Stand', 'Furniture', 'Office', '2023-01-24', '2023-01-27', 89.99, 2, 0.00, 17.99, 'South', 'USA', 'Orlando', 'FL');

-- Create additional tables for enhanced analysis

-- Customer dimension table
CREATE TABLE customers (
    CustomerID VARCHAR(10) PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL,
    Region VARCHAR(20) NOT NULL,
    Country VARCHAR(20) NOT NULL,
    City VARCHAR(50) NOT NULL,
    State VARCHAR(10) NOT NULL,
    FirstOrderDate DATE,
    LastOrderDate DATE,
    TotalOrders INT DEFAULT 0,
    TotalSpent DECIMAL(10,2) DEFAULT 0.00
);

-- Product dimension table
CREATE TABLE products (
    ProductID VARCHAR(10) PRIMARY KEY,
    ProductName VARCHAR(200) NOT NULL,
    Category VARCHAR(50) NOT NULL,
    SubCategory VARCHAR(50) NOT NULL,
    BasePrice DECIMAL(10,2) NOT NULL,
    Cost DECIMAL(10,2) NOT NULL,
    ProfitMargin DECIMAL(5,2) NOT NULL
);

-- Date dimension table for time analysis
CREATE TABLE date_dimension (
    DateKey DATE PRIMARY KEY,
    Year INT NOT NULL,
    Quarter INT NOT NULL,
    Month INT NOT NULL,
    MonthName VARCHAR(20) NOT NULL,
    DayOfWeek INT NOT NULL,
    DayName VARCHAR(20) NOT NULL,
    IsWeekend BOOLEAN NOT NULL,
    IsHoliday BOOLEAN DEFAULT FALSE
);

-- Populate date dimension for 2023
INSERT INTO date_dimension (DateKey, Year, Quarter, Month, MonthName, DayOfWeek, DayName, IsWeekend)
SELECT 
    date_value,
    YEAR(date_value) as Year,
    QUARTER(date_value) as Quarter,
    MONTH(date_value) as Month,
    MONTHNAME(date_value) as MonthName,
    DAYOFWEEK(date_value) as DayOfWeek,
    DAYNAME(date_value) as DayName,
    DAYOFWEEK(date_value) IN (1, 7) as IsWeekend
FROM (
    SELECT DATE('2023-01-01') + INTERVAL (a.N + b.N * 10 + c.N * 100) DAY as date_value
    FROM (SELECT 0 AS N UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5 UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 UNION SELECT 9) a
    CROSS JOIN (SELECT 0 AS N UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5 UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 UNION SELECT 9) b
    CROSS JOIN (SELECT 0 AS N UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5 UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 UNION SELECT 9) c
    WHERE DATE('2023-01-01') + INTERVAL (a.N + b.N * 10 + c.N * 100) DAY <= '2023-12-31'
) date_series;

-- Create views for common analysis

-- Sales summary view
CREATE VIEW sales_summary AS
SELECT 
    Region,
    Category,
    COUNT(*) as order_count,
    SUM(Sales) as total_sales,
    SUM(Profit) as total_profit,
    AVG(Sales) as avg_order_value,
    ROUND((SUM(Profit) / SUM(Sales)) * 100, 2) as profit_margin_percent
FROM sales_data
GROUP BY Region, Category;

-- Customer performance view
CREATE VIEW customer_performance AS
SELECT 
    CustomerID,
    CustomerName,
    Region,
    COUNT(*) as order_count,
    SUM(Sales) as total_spent,
    AVG(Sales) as avg_order_value,
    SUM(Profit) as total_profit_generated,
    MIN(OrderDate) as first_order,
    MAX(OrderDate) as last_order
FROM sales_data
GROUP BY CustomerID, CustomerName, Region;

-- Product performance view
CREATE VIEW product_performance AS
SELECT 
    ProductID,
    ProductName,
    Category,
    SubCategory,
    COUNT(*) as order_count,
    SUM(Sales) as total_sales,
    SUM(Quantity) as total_quantity,
    AVG(Sales) as avg_price,
    SUM(Profit) as total_profit
FROM sales_data
GROUP BY ProductID, ProductName, Category, SubCategory;

-- Create stored procedures for common analysis

DELIMITER //

-- Procedure to get regional performance
CREATE PROCEDURE GetRegionalPerformance()
BEGIN
    SELECT 
        Region,
        COUNT(*) as order_count,
        SUM(Sales) as total_sales,
        SUM(Profit) as total_profit,
        ROUND((SUM(Profit) / SUM(Sales)) * 100, 2) as profit_margin_percent
    FROM sales_data
    GROUP BY Region
    ORDER BY total_sales DESC;
END //

-- Procedure to get customer segmentation
CREATE PROCEDURE GetCustomerSegmentation()
BEGIN
    SELECT 
        CASE 
            WHEN total_spent >= 2000 THEN 'High Value'
            WHEN total_spent >= 1000 THEN 'Medium Value'
            ELSE 'Low Value'
        END as customer_segment,
        COUNT(*) as customer_count,
        AVG(total_spent) as avg_spending
    FROM (
        SELECT CustomerID, SUM(Sales) as total_spent
        FROM sales_data
        GROUP BY CustomerID
    ) customer_totals
    GROUP BY customer_segment
    ORDER BY avg_spending DESC;
END //

-- Procedure to get monthly trends
CREATE PROCEDURE GetMonthlyTrends()
BEGIN
    SELECT 
        DATE_FORMAT(OrderDate, '%Y-%m') as month,
        COUNT(*) as order_count,
        SUM(Sales) as total_sales,
        SUM(Profit) as total_profit,
        AVG(Sales) as avg_order_value
    FROM sales_data
    GROUP BY DATE_FORMAT(OrderDate, '%Y-%m')
    ORDER BY month;
END //

DELIMITER ;

-- Grant permissions (adjust as needed for your environment)
-- GRANT SELECT, INSERT, UPDATE, DELETE ON sales_analysis.* TO 'your_username'@'localhost';

-- Verify the setup
SELECT 'Database setup completed successfully!' as status;
SELECT COUNT(*) as total_records FROM sales_data;
SELECT COUNT(*) as total_customers FROM customers;
SELECT COUNT(*) as total_products FROM products;
SELECT COUNT(*) as total_dates FROM date_dimension;

-- =====================================================
-- END OF DATABASE SETUP
-- =====================================================
