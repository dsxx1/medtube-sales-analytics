SELECT
    DATE_TRUNC('month', date_of_sale)::date AS month,
    SUM(total_sale_amount) AS total_revenue,
    COUNT(*) AS sales_count,
    AVG(total_sale_amount) AS avg_check
FROM medtube_sales
WHERE date_of_sale >= DATE '2024-01-01'
  AND date_of_sale < DATE '2024-04-01'
GROUP BY DATE_TRUNC('month', date_of_sale)::date
ORDER BY month;
