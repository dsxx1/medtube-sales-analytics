COPY (
    WITH monthly_data AS (
        SELECT
            DATE_TRUNC('month', s.date_of_sale)::date AS month,
            r.id AS region_id,
            r.region_name,
            r.type AS region_type,
            c.latitude,
            c.longitude,
            p.category,
            sup.id AS supplier_id,
            sup.supplier_name,
            SUM(s.total_sale_amount) AS revenue,
            COUNT(*) AS sales_count,
            AVG(s.total_sale_amount) AS avg_check
        FROM medtube_sales AS s
        JOIN medtube_products AS p
          ON p.id = s.product_id
        JOIN medtube_suppliers AS sup
          ON sup.id = s.supplier_id
        JOIN geobi_region_name AS r
          ON r.id = s.region_id
        JOIN geobi_region_coord AS c
          ON c.id = r.id
        WHERE s.date_of_sale >= DATE '2023-12-01'
          AND s.date_of_sale < DATE '2024-04-01'
        GROUP BY
            DATE_TRUNC('month', s.date_of_sale)::date,
            r.id,
            r.region_name,
            r.type,
            c.latitude,
            c.longitude,
            p.category,
            sup.id,
            sup.supplier_name
    )
    SELECT
        m.month,
        m.region_id,
        m.region_name,
        m.region_type,
        m.latitude,
        m.longitude,
        m.category,
        m.supplier_id,
        m.supplier_name,
        m.revenue,
        m.sales_count,
        m.avg_check,
        COALESCE(prev.revenue, 0) AS revenue_prev_month,
        m.revenue - COALESCE(prev.revenue, 0) AS revenue_delta
    FROM monthly_data AS m
    LEFT JOIN monthly_data AS prev
      ON prev.month = m.month - INTERVAL '1 month'
     AND prev.region_id = m.region_id
     AND prev.category = m.category
     AND prev.supplier_id = m.supplier_id
    WHERE m.month >= DATE '2024-01-01'
      AND m.month < DATE '2024-04-01'
    ORDER BY
        m.month,
        m.region_name,
        m.category,
        m.supplier_name
) TO '/tmp/medtube_sales_mart.csv'
WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');
