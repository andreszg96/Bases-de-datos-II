CREATE DATABASE IF NOT EXISTS staging_jardineria;
USE staging_jardineria;


-- [OFICINA] Se eliminó la columna 'telefono'
CREATE TABLE IF NOT EXISTS stg_oficina (
    ID_oficina INT NOT NULL PRIMARY KEY,
    Descripcion VARCHAR(10) NOT NULL,
    ciudad VARCHAR(30) NOT NULL,
    pais VARCHAR(50) NOT NULL,
    region VARCHAR(50) NULL,
    codigo_postal VARCHAR(10) NOT NULL,
    linea_direccion1 VARCHAR(50) NOT NULL,
    linea_direccion2 VARCHAR(50) NULL,
    stg_fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- [PRODUCTO] ¡AQUÍ SE UNIÓ CATEGORÍA_PRODUCTO! Se eliminó 'dimensiones' del producto 
-- y se agregaron   Id_categoria, 'Desc_Categoria' y 'descripcion_texto' directamente aquí.
CREATE TABLE IF NOT EXISTS stg_producto (
    ID_producto INT NOT NULL PRIMARY KEY,
    CodigoProducto VARCHAR(15) NOT NULL,
    nombre VARCHAR(150) NOT NULL,
    Id_categoria INT NOT NULL, -- Trasladado desde categoria_producto
    Desc_Categoria VARCHAR(100) NOT NULL, -- Trasladado desde categoria_producto
    descripcion_texto TEXT NULL, -- Trasladado desde categoria_producto
    proveedor VARCHAR(50) NULL,
    descripcion TEXT NULL,
    cantidad_en_stock SMALLINT NOT NULL,
    precio_venta DECIMAL(15,2) NOT NULL,
    precio_proveedor DECIMAL(15,2) NULL,
    stg_fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



-- [EMPLEADO] Se eliminaron 'extension' y 'email'
CREATE TABLE IF NOT EXISTS stg_empleado (
    ID_empleado INT NOT NULL PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    apellido1 VARCHAR(50) NOT NULL,
    apellido2 VARCHAR(50) NULL,
    ID_oficina INT NOT NULL,
    ID_jefe INT NULL,
    puesto VARCHAR(50) NULL,
    stg_fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- [CLIENTE] Se eliminaron 'telefono' y 'fax'
CREATE TABLE IF NOT EXISTS stg_cliente (
    ID_cliente INT NOT NULL PRIMARY KEY,
    nombre_cliente VARCHAR(50) NOT NULL,
    nombre_contacto VARCHAR(30) NULL,
    apellido_contacto VARCHAR(30) NULL,
    linea_direccion1 VARCHAR(50) NOT NULL,
    linea_direccion2 VARCHAR(50) NULL,
    ciudad VARCHAR(50) NOT NULL,
    region VARCHAR(50) NULL,
    pais VARCHAR(50) NULL,
    codigo_postal VARCHAR(10) NULL,
    ID_empleado_rep_ventas INT NULL,
    limite_credito DECIMAL(15,2) NULL,
    stg_fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- [VENTAS DETALLE] ¡AQUÍ SE UNIERON PEDIDO Y DETALLE_PEDIDO!
-- Cada fila representa un artículo vendido dentro de una orden, con sus fechas y cliente listos.
-- Se eliminó la columna 'comentarios'.
-- stg_id combinación unificada de pedidos y detalles

CREATE TABLE IF NOT EXISTS stg_pedido_detalle (
    stg_id INT AUTO_INCREMENT PRIMARY KEY,
    ID_pedido INT NOT NULL,
    ID_producto INT NOT NULL,
    cantidad INT NOT NULL,
    precio_unidad DECIMAL(15,2) NOT NULL,
    numero_linea SMALLINT NOT NULL,
    fecha_pedido DATE NOT NULL,     -- Trasladado desde pedido
    fecha_esperada DATE NOT NULL,   -- Trasladado desde pedido
    fecha_entrega DATE NULL,    -- Trasladado desde pedido
    estado VARCHAR(15) NOT NULL,    -- Trasladado desde pedido
    ID_cliente INT NOT NULL,        -- Trasladado desde pedido
    stg_fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- [PAGO] Tabla financiera de auditoría (Se mantiene íntegra)
CREATE TABLE IF NOT EXISTS stg_pago (
    ID_pago INT NOT NULL PRIMARY KEY,
    ID_cliente INT NOT NULL,
    forma_pago VARCHAR(40) NOT NULL,
    id_transaccion VARCHAR(50) NOT NULL,
    fecha_pago DATE NOT NULL,
    total DECIMAL(15,2) NOT NULL,
    stg_fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



-- ============================================================
-- 1. POBLAR TABLAS MAESTRAS (DIMENSIONES)
-- ============================================================

-- A. Carga de Oficina (Limpia sin teléfono)
TRUNCATE TABLE stg_oficina;
INSERT INTO stg_oficina (ID_oficina, Descripcion, ciudad, pais, region, codigo_postal, linea_direccion1, linea_direccion2)
SELECT ID_oficina, Descripcion, ciudad, pais, region, codigo_postal, linea_direccion1, linea_direccion2 
FROM jardineria.oficina;

-- B. Carga de Producto (¡AQUÍ SE UNE CON CATEGORÍA!)
-- Consolida los datos del producto y su categoría correspondiente en una sola fila.
TRUNCATE TABLE stg_producto;
INSERT INTO stg_producto (ID_producto, CodigoProducto, nombre, Id_categoria, Desc_Categoria, descripcion_texto, proveedor, descripcion, cantidad_en_stock, precio_venta, precio_proveedor)
SELECT p.ID_producto, p.CodigoProducto, p.nombre, p.Categoria, c.Desc_Categoria, c.descripcion_texto, p.proveedor, p.descripcion, p.cantidad_en_stock, p.precio_venta, p.precio_proveedor
FROM jardineria.producto p
LEFT JOIN jardineria.categoria_producto c ON p.Categoria = c.Id_Categoria;

-- ============================================================
-- 2. POBLAR TABLAS DE ENTIDADES (DIMENSIONES INTERMEDIAS)
-- ============================================================

-- A. Carga de Empleado (Limpia sin extensión ni email)
TRUNCATE TABLE stg_empleado;
INSERT INTO stg_empleado (ID_empleado, nombre, apellido1, apellido2, ID_oficina, ID_jefe, puesto)
SELECT ID_empleado, nombre, apellido1, apellido2, ID_oficina, ID_jefe, puesto 
FROM jardineria.empleado;

-- B. Carga de Cliente (Limpia sin teléfono ni fax)
TRUNCATE TABLE stg_cliente;
INSERT INTO stg_cliente (ID_cliente, nombre_cliente, nombre_contacto, apellido_contacto, linea_direccion1, linea_direccion2, ciudad, region, pais, codigo_postal, ID_empleado_rep_ventas, limite_credito)
SELECT ID_cliente, nombre_cliente, nombre_contacto, apellido_contacto, linea_direccion1, linea_direccion2, ciudad, region, pais, codigo_postal, ID_empleado_rep_ventas, limite_credito 
FROM jardineria.cliente;


-- ============================================================
-- 3. POBLAR TABLAS TRANSACCIONALES (HECHOS CONSOLIDADOS)
-- ============================================================

-- Carga de Ventas Detalle (¡AQUÍ SE UNEN PEDIDO Y DETALLE_PEDIDO!)
-- Combina cada línea de venta con la cabecera de su orden para asociar fechas y clientes.
TRUNCATE TABLE stg_pedido_detalle;
INSERT INTO stg_pedido_detalle (ID_pedido, ID_producto, cantidad, precio_unidad, numero_linea, fecha_pedido, fecha_esperada, fecha_entrega, estado, ID_cliente)
SELECT d.ID_pedido, d.ID_producto, d.cantidad, d.precio_unidad, d.numero_linea, p.fecha_pedido, p.fecha_esperada, p.fecha_entrega, p.estado, p.ID_cliente
FROM jardineria.detalle_pedido d
INNER JOIN jardineria.pedido p ON d.ID_pedido = p.ID_pedido;

-- Carga de Pago (Limpia e íntegra para control financiero)
TRUNCATE TABLE stg_pago;
INSERT INTO stg_pago (ID_pago, ID_cliente, forma_pago, id_transaccion, fecha_pago, total)
SELECT ID_pago, ID_cliente, forma_pago, id_transaccion, fecha_pago, total 
FROM jardineria.pago;


-- Validación de datos entre ambas bases de datos
SELECT 'Oficinas' AS Tabla, (SELECT COUNT(*) FROM jardineria.oficina) AS Total_Origen, COUNT(*) AS Total_Staging FROM stg_oficina
UNION ALL
SELECT 'Productos', (SELECT COUNT(*) FROM jardineria.producto), COUNT(*) FROM stg_producto
UNION ALL
SELECT 'Empleados', (SELECT COUNT(*) FROM jardineria.empleado), COUNT(*) FROM stg_empleado
UNION ALL
SELECT 'Clientes', (SELECT COUNT(*) FROM jardineria.cliente), COUNT(*) FROM stg_cliente
UNION ALL
SELECT 'Pagos', (SELECT COUNT(*) FROM jardineria.pago), COUNT(*) FROM stg_pago
UNION ALL
SELECT 'Ventas Detalle (Unificada)', (SELECT COUNT(*) FROM jardineria.detalle_pedido), COUNT(*) FROM stg_pedido_detalle;