--Project Amazon
set search_path to amazon_brazil,public;
--To simplify its financial reports, Amazon India needs to standardize payment values.
--Round the average payment values to integer (no decimal) for each 
--payment type and display the results sorted in ascending order.
--Output: payment_type, rounded_avg_payment
select * from payments;
select payment_type , round(avg(payment_value),1) as rounded_avg_payment from payments wh group by payment_type 
--To refine its payment strategy, Amazon India wants to know the distribution of orders by payment type. Calculate the percentage of total orders for each payment type, rounded to one decimal place, and display them in descending order
--Output: payment_type, percentage_orders
SELECT 
    payment_type,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 
        1
    ) AS percentage_orders
FROM payments
GROUP BY payment_type
ORDER BY percentage_orders DESC;

--Amazon India seeks to create targeted promotions for products within specific price ranges. 
--Identify all products priced between 100 and 500 BRL that contain the word 'Smart' in their name.
--Display these products, sorted by price in descending order.
--Output: product_id, price

select * from product
select * from items
SELECT 
    p.product_id,
    i.price
FROM product p join items i on p.product_id = i.product_id
WHERE i.price BETWEEN 100 AND 500
  AND p.product_category_name = 'smart'
ORDER BY i.price DESC;


--To identify seasonal sales patterns,
--Amazon India needs to focus on the most successful months.
--Determine the top 3 months with the highest total sales value, rounded to the nearest integer.
--Output: month, total_sales
select * from orders
select * from payments
select EXTRACT(MONTH FROM order_purchase_timestamp) as month ,round(sum(payment_value)) as total_sales from orders join
payments on orders.order_id=payments.order_id
group by EXTRACT(MONTH FROM order_purchase_timestamp)
order by total_sales desc limit 3

--Amazon India is interested in product categories with significant price variations.
--Find categories where the difference between the maximum and minimum product prices is greater than 500 BRL.
--Output: product_category_name, price_difference
 select * from product
 select * from items
 select product_category_name,max(price)-min(price) as price_difference from product join items on product.product_id
 =items.product_id group by product_category_name having max(price)-min(price) >500

 
--To enhance the customer experience, 
--Amazon India wants to find which payment types have the most consistent transaction amounts.
--Identify the payment types with the least variance in transaction amounts,
--sorting by the smallest standard deviation first.
--Output: payment_type, std_deviation

select * from payments
select payment_type,stddev(payment_value) as std_deviation from payments
group by payment_type 
order by std_deviation 

--Amazon India wants to identify products that may have incomplete name in order to fix it from their end.
--Retrieve the list of products where the product category name is missing or contains only a single character.
--Output: product_id, product_category_name

select * from product
select product_id , product_category_name from product where product_category_name isnull or
length(product_category_name) <= 1;


--Analysis - II

--Amazon India wants to understand which payment types are most popular
--across different order value segments (e.g., low, medium, high). 
--Segment order values into three ranges: orders less than 200 BRL, 
--between 200 and 1000 BRL, and over 1000 BRL. 
--Calculate the count of each payment type within these ranges and display the results in descending order of count
--Output: order_value_segment, payment_type, count

select * from payments
select * from  items
select case 
when price <200 then 'Low'
when price between 200 and 1000 then 'Medium'
when price >1000 then 'High'
end as order_value_segment , payment_type,count(payment_type) as count from payments join items
on payments.order_id=items.order_id group by price,payment_type

--Amazon India wants to analyse the price range and average price for each product category.
--Calculate the minimum, maximum, and average price for each category,
--and list them in descending order by the average price.
--Output: product_category_name, min_price, max_price, avg_price

select * from product
select * from items
select product_category_name, min(price) as min_price,max(price) as max_price,avg(price) as avg_price 
from product join items on product.product_id=items.product_id group by product_category_name

--Amazon India wants to identify the customers who have placed multiple orders over time.
--Find all customers with more than one order,
--and display their customer unique IDs along with the total number of orders they have placed.
--Output: customer_unique_id, total_orders
select * from customer
select * from orders
select customer_unique_id , count(order_id) as total_orders from customer join
orders on customer.customer_unique_id = orders.customer_id group by customer_unique_id having count(order_id) >1

--Amazon India wants to categorize customers into different types ('New' – order qty. = 1' ; 
--'Returning' –order qty. 2 to 4;  'Loyal' – order qty. >4)
--based on their purchase history. Use a temporary table to define these categories
--and join it with the customers table to update and display the customer types.
--Output: customer_unique_id, customer_type
select * from customer
select * from orders
select customer_unique_id, count(order_id) as actual_count,case when count(order_id)=1 then 'New'
when count(order_id) between 2 and 4 then 'Returning' 
when count(order_id)>4 then 'Loyal' 
end as customer_type from customer join orders 
on customer.customer_unique_id = orders.customer_id group by customer_unique_id order by customer_type


--Amazon India wants to know which product categories generate the most revenue.
--Use joins between the tables to calculate the total revenue for each product category. 
--Display the top 5 categories.
--Output: product_category_name, total_revenue
select * from product 
select * from items
select product_category_name, sum(price) as total_revenue from product join items on product.product_id=items.product_id
group by 
product_category_name order by total_revenue desc limit 5

--Analysis - III

--The marketing team wants to compare the total sales between different seasons.
--Use a subquery to calculate total sales for each season (Spring, Summer, Autumn, Winter) 
--based on order purchase dates, and display the results.
--Spring is in the months of March, April and May.
--Summer is from June to August and Autumn is between September and November and rest months are Winter. 
--Output: season, total_sales

select * from items 
select case when extract(month from shipping_limit_date) in (1,2,3) then 'Spring'
when extract(month from shipping_limit_date) in (6,7,8) then 'Summer' 
when extract(month from shipping_limit_date) in (9,10,11) then 'Autumn'
else 'Winter'
end as season , sum(price) as total_sales from items
group by season 

--The inventory team is interested in identifying products that have sales volumes above the overall average.
--Write a query that uses a subquery to filter products with a total quantity sold above the average quantity.
--Output: product_id, total_quantity_sold

select * from items
SELECT 
    product_id,
    count(*) AS total_quantity_sold
FROM items
GROUP BY product_id
HAVING count(*) > (
    SELECT AVG(product_count)
    FROM (
        SELECT count(*) AS product_count
        FROM items
        GROUP BY product_id
    ) sub
);


--To understand seasonal sales patterns, 
--the finance team is analysing the monthly revenue trends over the past year (year 2018). 
--Run a query to calculate total revenue generated each month and identify periods of peak and low sales.
--Export the data to Excel and create a graph to visually represent revenue changes across the months. 
--Output: month, total_revenue

SELECT
    TO_CHAR(shipping_limit_date, 'YYYY-MM') AS month,
    ROUND(SUM(price + freight_value), 2) AS total_revenue
FROM items
WHERE EXTRACT(YEAR FROM shipping_limit_date) = 2018
GROUP BY TO_CHAR(shipping_limit_date, 'YYYY-MM')
ORDER BY month;



--A loyalty program is being designed  for Amazon India. 
--Create a segmentation based on purchase frequency: ‘Occasional’ 
--for customers with 1-2 orders, ‘Regular’ for 3-5 orders, and ‘Loyal’ for 
--more than 5 orders. Use a CTE to classify customers and their count and 
--generate a chart in Excel to show the proportion of each segment.
--Output: customer_type, count

select * from customer
select * from orders
with segmentation as( select case when count(order_id) between 1 and 2 then 'Occasional'
when count(order_id) between 3 and 5 then 'Regular'
when count(order_id) >5 then 'Loyal' end as customer_type, count(order_id) as counts from customer 
join orders on customer.customer_unique_id = orders.customer_id group by customer_unique_id
)
select * from segmentation  group by customer_type,counts

--Amazon wants to identify high-value customers to target for an exclusive rewards program.
--You are required to rank customers based on their average order value (avg_order_value) to find the top 20 customers.
--Output: customer_id, avg_order_value, and customer_rank

select * from orders
select * from items
with high_value_customers as ( select customer_id,round(avg(price)) as avg_order_value, 
Rank()over( order by avg(price)desc) as customer_rank from orders join items 
on orders.order_id =items.order_id group by customer_id,price)
select * from high_value_customers  order by avg_order_value desc limit 20

--Amazon wants to analyze sales growth trends for its key products over their lifecycle. 
--Calculate monthly cumulative sales for each product from the date of its first sale. 
--Use a recursive CTE to compute the cumulative sales (total_sales) for each product month by month.
--Output: product_id, sale_month, and total_sales

WITH RECURSIVE monthly_sales AS (
    SELECT
        product_id,
        DATE_TRUNC('month', shipping_limit_date) AS sale_month,
        COUNT(*) AS monthly_sales
    FROM items
    GROUP BY product_id, DATE_TRUNC('month', shipping_limit_date)
),
recursive_cumulative_sales AS (
    -- Base case
    SELECT
        product_id,
        sale_month,
        monthly_sales AS total_sales
    FROM monthly_sales ms
    WHERE sale_month = (
        SELECT MIN(sale_month)
        FROM monthly_sales
        WHERE product_id = ms.product_id
    )

    UNION ALL

    -- Recursive step
    SELECT
        ms.product_id,
        ms.sale_month,
        rcs.total_sales + ms.monthly_sales AS total_sales
    FROM recursive_cumulative_sales rcs
    JOIN monthly_sales ms
        ON ms.product_id = rcs.product_id
       AND ms.sale_month = rcs.sale_month + INTERVAL '1 month'
)
SELECT
    product_id,
    sale_month,
    total_sales
FROM recursive_cumulative_sales
ORDER BY product_id, sale_month;

--To understand how different payment methods affect monthly sales growth,
--Amazon wants to compute the total sales for each payment method and 
--calculate the month-over-month growth rate for the past year (year 2018). 
--Write query to first calculate total monthly sales for each payment method, 
--then compute the percentage change from the previous month.
--Output: payment_type, sale_month, monthly_total, monthly_change.

WITH monthly_sales AS (
    SELECT
        p.payment_type,
        TO_CHAR(i.shipping_limit_date, 'YYYY-MM') AS sale_month,
        SUM(p.payment_value) AS monthly_total
    FROM payments p
    JOIN items i
        ON p.order_id = i.order_id
    WHERE EXTRACT(YEAR FROM i.shipping_limit_date) = 2018
    GROUP BY
        p.payment_type,
        TO_CHAR(i.shipping_limit_date, 'YYYY-MM')
)
SELECT
    payment_type,
    sale_month,
    monthly_total,
    ROUND(
        (monthly_total - LAG(monthly_total) OVER (
            PARTITION BY payment_type
            ORDER BY sale_month
        )) * 100.0
        / LAG(monthly_total) OVER (
            PARTITION BY payment_type
            ORDER BY sale_month
        ),
        2
    ) AS monthly_change
FROM monthly_sales
ORDER BY payment_type, sale_month;


