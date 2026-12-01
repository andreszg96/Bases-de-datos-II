USE dm_ventas_jardineria;


-- 1. PRODUCTOS MAS VENDIDO
SELECT 
    dp.id_producto,
    dp.nombre AS producto,
    dp.Desc_Categoria AS categoria,
    SUM(dv.cantidad) AS total_unidades,
    SUM(dv.Total) AS total_ingresos
FROM detalle_ventas dv
JOIN dim_producto dp ON dv.sk_producto = dp.sk_producto
GROUP BY dp.sk_producto, dp.id_producto, dp.nombre, dp.Desc_Categoria
ORDER BY total_unidades DESC
LIMIT 1;


-- 2. VENTAS POR CATEGORÍA
SELECT 
    dp.Desc_Categoria AS categoria,
    COUNT(DISTINCT dv.sk_pedido) AS total_pedidos,
    SUM(dv.cantidad) AS unidades_vendidas,
    SUM(dv.Total) AS total_ventas
FROM detalle_ventas dv
JOIN dim_producto dp ON dv.sk_producto = dp.sk_producto
GROUP BY dp.Desc_Categoria
ORDER BY total_ventas DESC;


-- 3. VENTAS POR AÑO
SELECT 
    dt.anio AS anio,
    COUNT(DISTINCT dv.sk_pedido) AS total_pedidos,
    SUM(dv.cantidad) AS unidades_vendidas,
    SUM(dv.Total) AS total_ventas
FROM detalle_ventas dv
JOIN dim_tiempo dt ON dv.sk_tiempo = dt.sk_tiempo
GROUP BY dt.anio
ORDER BY dt.anio ASC;


-- 4. CLIENTES CON MAS VENTAS
SELECT 
    dc.ID_cliente,
    dc.nombre_cliente AS cliente,
    dc.ciudad,
    COUNT(DISTINCT dv.sk_pedido) AS total_pedidos,
    SUM(dv.cantidad) AS unidades_compradas,
    SUM(dv.Total) AS total_ventas
FROM detalle_ventas dv
JOIN dim_cliente dc ON dv.sk_cliente = dc.sk_cliente
GROUP BY dc.sk_cliente, dc.ID_cliente, dc.nombre_cliente, dc.ciudad
ORDER BY total_ventas DESC;