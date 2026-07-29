SELECT
    DATE_TRUNC('month', s.date_of_sale)::date AS month,
    sup.supplier_name,
    SUM(s.total_sale_amount) AS revenue,
    COUNT(*) AS sales_count
FROM medtube_sales AS s
JOIN medtube_suppliers AS sup
  ON sup.id = s.supplier_id
WHERE s.supplier_id = 780564
  AND s.date_of_sale >= DATE '2024-01-01'
  AND s.date_of_sale < DATE '2025-01-01'
GROUP BY
    DATE_TRUNC('month', s.date_of_sale)::date,
    sup.supplier_name
ORDER BY month;
