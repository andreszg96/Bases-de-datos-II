CREATE DATABASE dm_ventas_jardineria;
USE dm_ventas_jardineria;

describe dim_tiempo;
-- 1. Creación de tablas de dimensiones

CREATE TABLE dim_tiempo (
    sk_tiempo INT PRIMARY KEY,
    fecha DATE,
    anio INT, 
    mes VARCHAR(15)
);

CREATE TABLE dim_producto (
    sk_producto INT AUTO_INCREMENT PRIMARY KEY,
    id_producto INT,
    nombre VARCHAR(70),
    ID_categoria INT,
    Desc_Categoria VARCHAR(50)
);

CREATE TABLE dim_pedido (
    sk_pedido INT AUTO_INCREMENT PRIMARY KEY,
    ID_pedido INT,
    fecha_pedido DATE,
    estado VARCHAR(15)
);

CREATE TABLE dim_cliente (
    sk_cliente INT AUTO_INCREMENT PRIMARY KEY,
    ID_cliente INT,
    nombre_cliente VARCHAR(50),
    ciudad VARCHAR(50)
);

-- 2. Creación de tabla de hechos (con sus llaves foráneas)

CREATE TABLE detalle_ventas (
    sk_tiempo INT NOT NULL,
    sk_producto INT NOT NULL,
    sk_pedido INT NOT NULL,
    sk_cliente INT NOT NULL,
    Id_detalle_pedido INT NOT NULL,
    ID_pedido INT NOT NULL,
    ID_producto INT NOT NULL,
    cantidad INT NOT NULL,
    precio_unidad DECIMAL(15,2),
    Total DECIMAL(15,2),
    
    -- Definición de restricciones de llave foránea (FK)
    CONSTRAINT fk_ventas_tiempo FOREIGN KEY (sk_tiempo) REFERENCES dim_tiempo(sk_tiempo),
    CONSTRAINT fk_ventas_producto FOREIGN KEY (sk_producto) REFERENCES dim_producto(sk_producto),
    CONSTRAINT fk_ventas_pedido FOREIGN KEY (sk_pedido) REFERENCES dim_pedido(sk_pedido),
    CONSTRAINT fk_ventas_cliente FOREIGN KEY (sk_cliente) REFERENCES dim_cliente(sk_cliente)
);