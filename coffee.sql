-- monday coffee analysis
-- finding good cities for opening new stores


-- q1 city wise revenue and orders

select
    city.city_name,
    count(sales.sale_id) as total_orders,
    sum(sales.total) as total_revenue,
    round(cast(avg(sales.total) as decimal(10,2)), 1) as avg_order_value
from sales
join customers on sales.customer_id = customers.customer_id
join city on customers.city_id = city.city_id
group by city.city_name
order by total_revenue desc;

s
-- q2 customers per million population

select
    city.city_name,
    city.population,
    count(distinct customers.customer_id) as current_customers,
    round(
        cast(
            count(distinct customers.customer_id) * 1000000.0 / city.population
            as decimal(10,2)
        ),
        2
    ) as customers_per_million
from city
left join customers
on city.city_id = customers.city_id
group by city.city_name, city.population
order by customers_per_million desc;



-- q3 revenue per customer and rent ratio

select
    city.city_name,
    city.estimated_rent,
    count(distinct customers.customer_id) as customers,
    sum(sales.total) as total_revenue,
    round(
        cast(
            sum(sales.total) / count(distinct customers.customer_id)
            as decimal(10,2)
        ),
        1
    ) as revenue_per_customer,
    round(
        cast(
            city.estimated_rent / sum(sales.total)
            as decimal(10,4)
        ),
        4
    ) as rent_to_revenue_ratio
from city
join customers
on city.city_id = customers.city_id
join sales
on customers.customer_id = sales.customer_id
group by city.city_name, city.estimated_rent
order by revenue_per_customer desc;



-- q4 top 3 products in every city

with product_city as (

    select
        city.city_name,
        products.product_name,
        sum(sales.total) as revenue,
        rank() over(
            partition by city.city_name
            order by sum(sales.total) desc
        ) as rnk

    from sales
    join customers
    on sales.customer_id = customers.customer_id
    join city
    on customers.city_id = city.city_id
    join products
    on sales.product_id = products.product_id

    group by city.city_name, products.product_name

)

select
    city_name,
    product_name,
    revenue
from product_city
where rnk <= 3
order by city_name, rnk;



-- q5 average rating by city

select
    city.city_name,
    count(sales.sale_id) as total_orders,
    round(cast(avg(sales.rating) as decimal(10,2)), 2) as avg_rating
from sales
join customers
on sales.customer_id = customers.customer_id
join city
on customers.city_id = city.city_id
group by city.city_name
order by avg_rating desc;



-- q6 market opportunity score

with city_metrics as (

    select
        city.city_id,
        city.city_name,
        city.population,
        city.estimated_rent,
        count(distinct customers.customer_id) as customers,
        sum(sales.total) as total_revenue,
        sum(sales.total) / count(distinct customers.customer_id) as revenue_per_customer,
        count(distinct customers.customer_id) * 1000000.0 / city.population as penetration_per_million,
        city.estimated_rent / sum(sales.total) as rent_to_revenue

    from city
    join customers
    on city.city_id = customers.city_id
    join sales
    on customers.customer_id = sales.customer_id

    group by
        city.city_id,
        city.city_name,
        city.population,
        city.estimated_rent

),

scored as (

    select *,
        rank() over(order by revenue_per_customer desc) as r_rev_per_cust,
        rank() over(order by population desc) as r_population,
        rank() over(order by rent_to_revenue asc) as r_affordability,
        rank() over(order by penetration_per_million asc) as r_whitespace
    from city_metrics

)

select
    city_name,
    population,
    round(cast(revenue_per_customer as decimal(10,2)), 0) as revenue_per_customer,
    round(cast(rent_to_revenue as decimal(10,4)), 3) as rent_to_revenue_ratio,
    round(cast(penetration_per_million as decimal(10,2)), 2) as customers_per_million,
    (
        r_rev_per_cust +
        r_population +
        r_affordability +
        r_whitespace
    ) as opportunity_score

from scored
order by opportunity_score;



-- q7 top 5 recommended cities

with city_metrics as (

    select
        city.city_name,
        city.population,
        city.estimated_rent,
        count(distinct customers.customer_id) as customers,
        sum(sales.total) as total_revenue,
        sum(sales.total) / count(distinct customers.customer_id) as revenue_per_customer,
        count(distinct customers.customer_id) * 1000000.0 / city.population as penetration_per_million,
        city.estimated_rent / sum(sales.total) as rent_to_revenue

    from city
    join customers
    on city.city_id = customers.city_id
    join sales
    on customers.customer_id = sales.customer_id

    group by
        city.city_name,
        city.population,
        city.estimated_rent

),

scored as (

    select *,
        rank() over(order by revenue_per_customer desc) as r_rev_per_cust,
        rank() over(order by population desc) as r_population,
        rank() over(order by rent_to_revenue asc) as r_affordability,
        rank() over(order by penetration_per_million asc) as r_whitespace
    from city_metrics

)

select
    city_name,
    (
        r_rev_per_cust +
        r_population +
        r_affordability +
        r_whitespace
    ) as opportunity_score

from scored
order by opportunity_score
limit 5;
