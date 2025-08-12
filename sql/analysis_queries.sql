-- =====================================================
-- SALES DATA ANALYSIS QUERIES
-- Demonstrating SQL Proficiency for Data Analysis
-- =====================================================

-- 1. BASIC DATA EXPLORATION
-- =====================================================

-- View all sales data
SELECT * FROM sales_data LIMIT 10;

-- Count total orders
SELECT COUNT(*) as total_orders FROM sales_data;

-- Check for missing values
SELECT 
    COUNT(*) as total_records,
    COUNT(CustomerID) as customer_id_count,
    COUNT(ProductID) as product_id_count,
    COUNT(Sales) as sales_count
FROM sales_data;

-- 2. SALES PERFORMANCE ANALYSIS
-- =====================================================

-- Total sales and profit by region
SELECT 
    Region,
    COUNT(*) as order_count,
    SUM(Sales) as total_sales,
    SUM(Profit) as total_profit,
    AVG(Sales) as avg_order_value,
    ROUND((SUM(Profit) / SUM(Sales)) * 100, 2) as profit_margin_percent
FROM sales_data
GROUP BY Region
ORDER BY total_sales DESC;

-- Sales performance by product category
SELECT 
    Category,
    SubCategory,
    COUNT(*) as order_count,
    SUM(Sales) as total_sales,
    SUM(Profit) as total_profit,
    AVG(Sales) as avg_order_value
FROM sales_data
GROUP BY Category, SubCategory
ORDER BY total_sales DESC;

-- Top 10 products by sales
SELECT 
    ProductName,
    Category,
    SubCategory,
    SUM(Sales) as total_sales,
    SUM(Quantity) as total_quantity,
    COUNT(*) as order_count
FROM sales_data
GROUP BY ProductName, Category, SubCategory
ORDER BY total_sales DESC
LIMIT 10;

-- 3. CUSTOMER ANALYSIS
-- =====================================================

-- Customer spending analysis
SELECT 
    CustomerID,
    CustomerName,
    COUNT(*) as order_count,
    SUM(Sales) as total_spent,
    AVG(Sales) as avg_order_value,
    SUM(Profit) as total_profit_generated
FROM sales_data
GROUP BY CustomerID, CustomerName
ORDER BY total_spent DESC;

-- Customer segmentation by spending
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

-- 4. TIME-BASED ANALYSIS
-- =====================================================

-- Monthly sales trends
SELECT 
    DATE_FORMAT(OrderDate, '%Y-%m') as month,
    COUNT(*) as order_count,
    SUM(Sales) as total_sales,
    SUM(Profit) as total_profit,
    AVG(Sales) as avg_order_value
FROM sales_data
GROUP BY DATE_FORMAT(OrderDate, '%Y-%m')
ORDER BY month;

-- Sales by day of week
SELECT 
    DAYNAME(OrderDate) as day_of_week,
    COUNT(*) as order_count,
    SUM(Sales) as total_sales,
    AVG(Sales) as avg_order_value
FROM sales_data
GROUP BY DAYNAME(OrderDate)
ORDER BY total_sales DESC;

-- 5. ADVANCED ANALYTICS WITH WINDOW FUNCTIONS
-- =====================================================

-- Running total sales by date
SELECT 
    OrderDate,
    Sales,
    SUM(Sales) OVER (ORDER BY OrderDate) as running_total_sales,
    SUM(Sales) OVER (ORDER BY OrderDate ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) as rolling_7day_sales
FROM sales_data
ORDER BY OrderDate;

-- Product ranking within categories
SELECT 
    ProductName,
    Category,
    SubCategory,
    Sales,
    RANK() OVER (PARTITION BY Category ORDER BY Sales DESC) as category_rank,
    DENSE_RANK() OVER (PARTITION BY SubCategory ORDER BY Sales DESC) as subcategory_rank
FROM sales_data
ORDER BY Category, Sales DESC;

-- 6. PROFITABILITY ANALYSIS
-- =====================================================

-- Discount impact on profitability
SELECT 
    CASE 
        WHEN Discount = 0 THEN 'No Discount'
        WHEN Discount <= 0.05 THEN 'Low Discount (≤5%)'
        WHEN Discount <= 0.10 THEN 'Medium Discount (6-10%)'
        ELSE 'High Discount (>10%)'
    END as discount_category,
    COUNT(*) as order_count,
    AVG(Sales) as avg_sales,
    AVG(Profit) as avg_profit,
    ROUND((AVG(Profit) / AVG(Sales)) * 100, 2) as avg_profit_margin
FROM sales_data
GROUP BY discount_category
ORDER BY avg_profit_margin DESC;

-- Regional profitability comparison
SELECT 
    Region,
    COUNT(*) as order_count,
    SUM(Sales) as total_sales,
    SUM(Profit) as total_profit,
    ROUND((SUM(Profit) / SUM(Sales)) * 100, 2) as profit_margin_percent,
    ROUND(AVG(Profit), 2) as avg_profit_per_order
FROM sales_data
GROUP BY Region
ORDER BY profit_margin_percent DESC;

-- 7. COMPLEX ANALYSIS WITH SUBQUERIES
-- =====================================================

-- Products with above-average sales in their category
SELECT 
    ProductName,
    Category,
    Sales,
    (SELECT AVG(Sales) FROM sales_data s2 WHERE s2.Category = s1.Category) as category_avg_sales
FROM sales_data s1
WHERE Sales > (SELECT AVG(Sales) FROM sales_data s2 WHERE s2.Category = s1.Category)
ORDER BY Category, Sales DESC;

-- Customers who made purchases in multiple months
SELECT 
    CustomerID,
    CustomerName,
    COUNT(DISTINCT DATE_FORMAT(OrderDate, '%Y-%m')) as months_active,
    SUM(Sales) as total_spent
FROM sales_data
GROUP BY CustomerID, CustomerName
HAVING COUNT(DISTINCT DATE_FORMAT(OrderDate, '%Y-%m')) > 1
ORDER BY months_active DESC, total_spent DESC;

-- 8. PERFORMANCE METRICS
-- =====================================================

-- Overall business metrics
SELECT 
    COUNT(*) as total_orders,
    COUNT(DISTINCT CustomerID) as unique_customers,
    COUNT(DISTINCT ProductID) as unique_products,
    SUM(Sales) as total_revenue,
    SUM(Profit) as total_profit,
    ROUND((SUM(Profit) / SUM(Sales)) * 100, 2) as overall_profit_margin,
    ROUND(AVG(Sales), 2) as avg_order_value,
    ROUND(SUM(Sales) / COUNT(DISTINCT CustomerID), 2) as revenue_per_customer
FROM sales_data;

-- 9. DATA QUALITY CHECKS
-- =====================================================

-- Check for data consistency
SELECT 
    'Sales vs Profit Check' as check_type,
    COUNT(*) as records_with_issues
FROM sales_data
WHERE Sales <= 0 OR Profit > Sales;

-- Validate date ranges
SELECT 
    MIN(OrderDate) as earliest_order,
    MAX(OrderDate) as latest_order,
    DATEDIFF(MAX(OrderDate), MIN(OrderDate)) as days_span
FROM sales_data;

-- 10. BUSINESS INTELLIGENCE INSIGHTS
-- =====================================================

-- Best performing product categories by region
WITH category_performance AS (
    SELECT 
        Region,
        Category,
        SUM(Sales) as total_sales,
        RANK() OVER (PARTITION BY Region ORDER BY SUM(Sales) DESC) as rank_in_region
    FROM sales_data
    GROUP BY Region, Category
)
SELECT 
    Region,
    Category,
    total_sales
FROM category_performance
WHERE rank_in_region = 1
ORDER BY total_sales DESC;

-- Customer retention analysis (customers with multiple orders)
SELECT 
    'Repeat Customers' as customer_type,
    COUNT(*) as customer_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(DISTINCT CustomerID) FROM sales_data), 2) as percentage_of_total
FROM (
    SELECT CustomerID
    FROM sales_data
    GROUP BY CustomerID
    HAVING COUNT(*) > 1
) repeat_customers;

-- =====================================================
-- END OF ANALYSIS QUERIES
-- =====================================================
