USE dm_ventas_jardineria;

-- A. Llenar dim_tiempo
INSERT INTO dim_tiempo (sk_tiempo, fecha, anio, mes)
SELECT DISTINCT 
    CAST(DATE_FORMAT(fecha_pedido, '%Y%m%d') AS UNSIGNED),
    fecha_pedido,
    YEAR(fecha_pedido),
    MONTHNAME(fecha_pedido)
FROM staging_jardineria.stg_pedido_detalle;

-- B. Llenar dim_producto
INSERT INTO dim_producto (id_producto, nombre, ID_categoria, Desc_Categoria)
SELECT DISTINCT 
    ID_producto,
    LEFT(nombre, 70),
    Id_categoria,
    LEFT(Desc_Categoria, 50)
FROM staging_jardineria.stg_producto;

-- C. Llenar dim_pedido
INSERT INTO dim_pedido (ID_pedido, fecha_pedido, estado)
SELECT DISTINCT 
    ID_pedido,
    fecha_pedido,
    estado
FROM staging_jardineria.stg_pedido_detalle;

-- D. Llenar dim_cliente
INSERT INTO dim_cliente (ID_cliente, nombre_cliente, ciudad)
SELECT DISTINCT 
    ID_cliente,
    nombre_cliente,
    ciudad
FROM staging_jardineria.stg_cliente;



-- 2. LLENAR LA TABLA DE HECHOS

INSERT INTO detalle_ventas
SELECT 
    t.sk_tiempo,
    dp.sk_producto,
    dped.sk_pedido,
    dc.sk_cliente,
    d.stg_id,
    d.ID_pedido,
    d.ID_producto,
    d.cantidad,
    d.precio_unidad,
    d.cantidad * d.precio_unidad
FROM staging_jardineria.stg_pedido_detalle d
JOIN dim_tiempo t     ON t.fecha = d.fecha_pedido
JOIN dim_producto dp  ON dp.id_producto = d.ID_producto
JOIN dim_pedido dped  ON dped.ID_pedido = d.ID_pedido
JOIN dim_cliente dc   ON dc.ID_cliente = d.ID_cliente;




-- 2. CONCIDENCIA DE DATOS ENTRE STAGING Y DATA MART FINAL
SELECT 
    'Productos' AS Tabla,
    (SELECT COUNT(*) FROM staging_jardineria.stg_producto) AS Total_Staging,
    (SELECT COUNT(*) FROM dm_ventas_jardineria.dim_producto) AS Total_DataMart,
    (SELECT COUNT(*) FROM staging_jardineria.stg_producto) - (SELECT COUNT(*) FROM dm_ventas_jardineria.dim_producto) AS Diferencia

UNION ALL

SELECT 
    'Clientes',
    (SELECT COUNT(*) FROM staging_jardineria.stg_cliente),
    (SELECT COUNT(*) FROM dm_ventas_jardineria.dim_cliente),
    (SELECT COUNT(*) FROM staging_jardineria.stg_cliente) - (SELECT COUNT(*) FROM dm_ventas_jardineria.dim_cliente)

UNION ALL

SELECT 
    'Pedidos',
    (SELECT COUNT(DISTINCT ID_pedido) FROM staging_jardineria.stg_pedido_detalle),
    (SELECT COUNT(*) FROM dm_ventas_jardineria.dim_pedido),
    (SELECT COUNT(DISTINCT ID_pedido) FROM staging_jardineria.stg_pedido_detalle) - (SELECT COUNT(*) FROM dm_ventas_jardineria.dim_pedido)

UNION ALL

SELECT 
    'Fechas (Tiempo)',
    (SELECT COUNT(DISTINCT fecha_pedido) FROM staging_jardineria.stg_pedido_detalle),
    (SELECT COUNT(*) FROM dm_ventas_jardineria.dim_tiempo),
    (SELECT COUNT(DISTINCT fecha_pedido) FROM staging_jardineria.stg_pedido_detalle) - (SELECT COUNT(*) FROM dm_ventas_jardineria.dim_tiempo)

UNION ALL

SELECT 
    'Detalle Ventas (Hechos)',
    (SELECT COUNT(*) FROM staging_jardineria.stg_pedido_detalle),
    (SELECT COUNT(*) FROM dm_ventas_jardineria.detalle_ventas),
    (SELECT COUNT(*) FROM staging_jardineria.stg_pedido_detalle) - (SELECT COUNT(*) FROM dm_ventas_jardineria.detalle_ventas);


