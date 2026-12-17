use tata1mg_db;

#total orders,deliverd orders, revenue and AOV of oct 2026

select * from orders;

select count(order_id) as total_orders from orders 
where year(order_datetime) = 2026 and month(order_datetime)=10;

select count(order_id) as total_deliverd from orders where order_status="Delivered"
and year(order_datetime) = 2026 and month(order_datetime)=10;

select sum(order_value) as total_revenue from orders where order_status="Delivered"
and year(order_datetime) = 2026 and month(order_datetime)=10;

select round(sum(order_value)/count(order_id),2) as AOV from orders
where year(order_datetime) = 2026 and month(order_datetime)=10;


select * from cities;
select * from customers;
select * from orders;

select cities.city_name,
count(orders.order_id) as total_orders,
concat(round((count(orders.order_id)/(select count(orders.order_id) from orders))*100,2),"%") as percent_of_total
from cities join customers
on cities.city_id = customers.city_id
join orders
on customers.customer_id = orders.customer_id
group by cities.city_name
order by total_orders desc limit 10;



with cte1 as (select cities.city_name,timestampdiff(minute,orders.order_datetime,orders.delivered_datetime) as minutes_taken
from cities join customers
using(city_id)
join orders
using(customer_id)
where orders.delivery_type="Express")

select city_name,concat(round((sum(minutes_taken>60)/count(minutes_taken)) * 100,2),"%") as percent_of_latedelivery from cte1
group by city_name
order by percent_of_latedelivery desc limit 10;

select * from products;
select * from orders;
select * from order_items;

with cte1 as (select cities.city_name,
orders.order_datetime,
order_items.quantity*order_items.unit_price as sales
from cities join customers
using (city_id)
join orders
using (customer_id)
join order_items
using (order_id)
join products
using (product_id)
where products.category="Fever & Cold"
and order_items.item_status="fulfilled"),

cte2025 as (select city_name,sum(sales) sales_25
from cte1 where order_datetime>="2025-09-01" and order_datetime<="2025-10-31"
group by city_name),

cte2026 as (select city_name,sum(sales) sales_26
from cte1 where order_datetime>="2026-09-01" and order_datetime<="2026-10-31"
group by city_name)

select cte2025.city_name, cte2025.sales_25, cte2026.sales_26,
concat(round(((cte2026.sales_26-cte2025.sales_25)/cte2025.sales_25)*100,2),"%") as YOY
from cte2025 join cte2026
using(city_name)
order by YOY desc




