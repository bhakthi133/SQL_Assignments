/*

Topic: JSON Queries: JSON_AGG, JSON_EXTRACT & jsonb Operations 

Products table has a jsonb column 'attributes' storing: {"color":"red","weight":1.2,"tags":["sale","new"]} 

(a) Use ->> to extract 'color' as text and -> to extract 'tags' as JSON. Filter to only products where color='red'. 

(b) Use JSON_AGG to return each customer_id with a JSON array of all their order IDs and amounts. 

(c) Use jsonb_set to update the 'weight' attribute of product id=1 from 1.2 to 1.5 without replacing the entire column. 

(d) Create a GIN index on attributes. Write a query using @> to find all products tagged with 'sale'. Explain why GIN is right for jsonb containment queries. 

(e) Predict the result set: -- products: (id=1, attributes='{"color":"red","weight":1.2,"tags":["sale"]}') SELECT id,   attributes->>'color' AS color,   (attributes->>'weight')::float + 0.3 AS new_weight,   attributes->'tags' AS tags FROM products WHERE id=1; 

*/

--a
SELECT
    attributes->>'$.color' AS color,
    attributes->'$.tags' AS tags
FROM products
WHERE attributes->>'$.color' = 'red';

--b (in mysql)
SELECT
    customer_id,
    JSON_ARRAYAGG(
        JSON_OBJECT(
            'order_id', order_id,
            'amount', amount
        )
    ) AS orders
FROM orders
GROUP BY customer_id;

--c
UPDATE products
SET attributes = JSON_SET(attributes, '$.weight', 1.5)
WHERE id = 1;

--d  (in mysql '@>' is not supported so used 'JSON_CONTAINS')
SELECT *
FROM products
WHERE JSON_CONTAINS(attributes, '"sale"', '$.tags');

--e
/*
-- products: (id=1, attributes='{"color":"red","weight":1.2,"tags":["sale"]}') 
SELECT id,   attributes->>'color' AS color,   (attributes->>'weight')::float + 0.3 AS new_weight,   
attributes->'tags' AS tags FROM products WHERE id=1; 

id  color   new_weight  tags
1    red       1.2     ["sale"]

*/