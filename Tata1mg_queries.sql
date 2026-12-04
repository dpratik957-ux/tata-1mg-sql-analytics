use tata1mg_db;

-- Q1: Oct 2026 total orders, delivered orders, revenue and AOV
select count(*) as total_orders,
       sum(order_status = 'Delivered') as delivered_orders,
       sum(case when order_status = 'Delivered' then order_value end) as revenue,
       round(avg(case when order_status = 'Delivered' then order_value end), 2) as aov
from orders
where order_datetime >= '2026-10-01' and order_datetime < '2026-11-01';

-- Q2: Top 10 cities by total orders and % share of all orders
select cities.city_name,
       count(orders.order_id) as total_orders,
       concat(round(count(orders.order_id) * 100.0
                    / (select count(order_id) from orders), 2), '%') as percent_of_total
from cities
join customers on cities.city_id = customers.city_id
join orders on customers.customer_id = orders.customer_id
group by cities.city_name
order by total_orders desc
limit 10;

-- Q3: % of express orders delivered after 60 minutes, by city
with cte1 as (
    select cities.city_name,
           timestampdiff(minute, orders.order_datetime, orders.delivered_datetime) as minutes_taken
    from cities
    join customers using(city_id)
    join orders using(customer_id)
    where orders.delivery_type = 'Express'
)
select city_name,
       round(sum(minutes_taken > 60) * 100.0 / count(minutes_taken), 2) as percent_of_late_express
from cte1
group by city_name
order by percent_of_late_express desc;

-- Q4: Fever & Cold sales, Sep-Oct 2026 vs Sep-Oct 2025, YoY growth by region
with cte1 as (
    select cities.region,
           orders.order_datetime,
           order_items.quantity * order_items.unit_price as sales
    from cities
    join customers using(city_id)
    join orders using(customer_id)
    join order_items using(order_id)
    join products using(product_id)
    where products.category = 'Fever & Cold'
      and order_items.item_status = 'Fulfilled'
      and orders.order_status = 'Delivered'
),
cte2025 as (
    select region, sum(sales) as sales_25
    from cte1
    where order_datetime >= '2025-09-01' and order_datetime < '2025-11-01'
    group by region
),
cte2026 as (
    select region, sum(sales) as sales_26
    from cte1
    where order_datetime >= '2026-09-01' and order_datetime < '2026-11-01'
    group by region
)
select cte2025.region, cte2025.sales_25, cte2026.sales_26,
       round((cte2026.sales_26 - cte2025.sales_25) * 100.0 / cte2025.sales_25, 2) as yoy_growth_pct
from cte2025
join cte2026 using(region)
order by yoy_growth_pct desc;

