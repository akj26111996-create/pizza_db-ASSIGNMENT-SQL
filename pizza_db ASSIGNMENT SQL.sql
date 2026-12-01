use pizz_db;
show tables;
#........1. Retrieve the total number of orders placed.
SELECT COUNT(DISTINCT order_id) AS total_orders
FROM orders;
#....2. Calculate the total revenue generated from pizza sales.
SELECT 
    SUM(quantity * price) AS total_revenue
FROM 
    order_details
JOIN 
    pizzas 
ON 
    order_details.pizza_id = pizzas.pizza_id;
    #....3. Identify the highest-priced pizza.
    SELECT pizza_id, MAX(price) AS highest_price FROM pizzas GROUP BY pizza_id ORDER BY highest_price DESC LIMIT 1;
   #... 4. Identify the most common pizza size ordered.
    SELECT size,COUNT(order_details_id) AS total_orders FROM order_details JOIN pizzas ON order_details.pizza_id = pizzas.pizza_id GROUP BY size
ORDER BY total_orders DESC LIMIT 1;
#....5. List the top 5 most ordered pizza types along with their quantities.
SELECT pizza_types.name, SUM(order_details.quantity) AS total_quantity FROM order_details JOIN pizzas ON order_details.pizza_id = pizzas.pizza_id
JOIN pizza_types ON pizzas.pizza_type_id = pizza_types.pizza_type_id GROUP BY pizza_types.name ORDER BY total_quantity DESC LIMIT 5;
#.....6. Join the necessary tables to find the total quantity of each pizza category ordered.
SELECT pizza_types.category, SUM(order_details.quantity) AS total_quantity FROM order_details JOIN pizzas ON order_details.pizza_id = pizzas.pizza_id
JOIN pizza_types ON pizzas.pizza_type_id = pizza_types.pizza_type_id GROUP BY pizza_types.category ORDER BY total_quantity DESC;
#....7. Determine the distribution of orders by hour of the day.
SELECT HOUR(time) AS order_hour, COUNT(DISTINCT order_id) AS total_orders FROM orders GROUP BY HOUR(time) ORDER BY order_hour;
#.....8.Join relevant tables to find the category-wise distribution of pizzas.
SELECT pizza_types.category, COUNT(pizzas.pizza_id) AS total_pizzas FROM pizzas JOIN pizza_types ON pizzas.pizza_type_id = pizza_types.pizza_type_id
GROUP BY pizza_types.category ORDER BY total_pizzas DESC;
#...9.Group the orders by date and calculate the average number of pizzas ordered per day.
SELECT orders.date, SUM(order_details.quantity) AS total_pizzas FROM orders JOIN order_details ON orders.order_id = order_details.order_id
GROUP BY orders.date ORDER BY orders.date;
SELECT ROUND(AVG(daily_quantity), 0) AS avg_pizzas_per_day FROM(SELECT orders.date, SUM(order_details.quantity) AS daily_quantity
FROM orders JOIN order_details ON orders.order_id = order_details.order_id GROUP BY orders.date ) AS daily_sales;
#....10. Determine the top 3 most ordered pizza types based on revenue.
SELECT pizza_types.name, SUM(order_details.quantity * pizzas.price) AS total_revenue FROM order_details JOIN pizzas
ON order_details.pizza_id = pizzas.pizza_id JOIN pizza_types ON pizzas.pizza_type_id = pizza_types.pizza_type_id
GROUP BY pizza_types.name ORDER BY total_revenue DESC LIMIT 3;
#...11. Calculate the percentage contribution of each pizza type to total revenue.
SELECT pizza_types.name,SUM(order_details.quantity * pizzas.price) AS total_revenue,
ROUND(
SUM(order_details.quantity * pizzas.price) * 100 / (SELECT SUM(order_details.quantity * pizzas.price) FROM order_details JOIN pizzas
ON order_details.pizza_id = pizzas.pizza_id),2
 ) AS revenue_percentage FROM order_details JOIN pizzas ON order_details.pizza_id = pizzas.pizza_id JOIN pizza_types
ON pizzas.pizza_type_id = pizza_types.pizza_type_id GROUP BY pizza_types.name ORDER BY revenue_percentage DESC;
#...12.Analyze the cumulative revenue generated over time.
SELECT
    order_date,
    daily_revenue,
    SUM(daily_revenue) OVER (
        ORDER BY order_date
    ) AS cumulative_revenue
FROM
(
    SELECT
        orders.date AS order_date,
        SUM(order_details.quantity * pizzas.price) AS daily_revenue
    FROM
        orders
    JOIN
        order_details
    ON
        orders.order_id = order_details.order_id
    JOIN
        pizzas
    ON
        order_details.pizza_id = pizzas.pizza_id
    GROUP BY
        orders.date
) AS daily_sales
ORDER BY
    order_date;
#......13.Determine the top 3 most ordered pizza types based on revenue for each pizza category.
SELECT
    category,
    pizza_name,
    total_revenue,
    pizza_rank
FROM
(
    SELECT
        pizza_types.category,
        pizza_types.name AS pizza_name,
        SUM(order_details.quantity * pizzas.price) AS total_revenue,

        RANK() OVER (
            PARTITION BY pizza_types.category
            ORDER BY SUM(order_details.quantity * pizzas.price) DESC
        ) AS pizza_rank

    FROM
        order_details

    JOIN
        pizzas
    ON
        order_details.pizza_id = pizzas.pizza_id

    JOIN
        pizza_types
    ON
        pizzas.pizza_type_id = pizza_types.pizza_type_id

    GROUP BY
        pizza_types.category,
        pizza_types.name

) AS ranked_pizzas

WHERE
    pizza_rank <= 3

ORDER BY
    category,
    pizza_rank;
