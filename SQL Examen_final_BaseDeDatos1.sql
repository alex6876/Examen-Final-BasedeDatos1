-- ============================================================
-- 1. CREACION DE BASE DE DATOS, TABLAS, RESTRICCIONES E INDICES
-- ============================================================
CREATE DATABASE IF NOT EXISTS sistema_comercial_3fn;
USE sistema_comercial_3fn;

CREATE TABLE Categoria (
    id_categoria INT PRIMARY KEY,
    nombre VARCHAR(80) NOT NULL UNIQUE,
    descripcion VARCHAR(200),
    fecha_creacion DATE NOT NULL,
    estado VARCHAR(20) NOT NULL DEFAULT 'Activa',
    CONSTRAINT chk_categoria_estado CHECK (estado IN ('Activa', 'Inactiva'))
);

CREATE TABLE Producto (
    id_producto INT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    descripcion VARCHAR(200),
    precio_venta DECIMAL(12, 2) NOT NULL,
    unidad_medida VARCHAR(30) NOT NULL DEFAULT 'unidad',
    id_categoria INT NOT NULL,
    CONSTRAINT chk_producto_precio CHECK (precio_venta >= 0),
    CONSTRAINT fk_producto_categoria
        FOREIGN KEY (id_categoria) REFERENCES Categoria(id_categoria)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

CREATE TABLE Proveedor (
    id_proveedor INT PRIMARY KEY,
    razon_social VARCHAR(120) NOT NULL,
    cuit VARCHAR(20) NOT NULL UNIQUE,
    telefono VARCHAR(30),
    email VARCHAR(120) NOT NULL UNIQUE,
    domicilio VARCHAR(160) NOT NULL
);

CREATE TABLE Producto_Proveedor (
    id_producto INT NOT NULL,
    id_proveedor INT NOT NULL,
    precio_compra_referencial DECIMAL(12, 2) NOT NULL,
    fecha_ultima_actualizacion DATE NOT NULL,
    estado VARCHAR(20) NOT NULL DEFAULT 'Activo',
    PRIMARY KEY (id_producto, id_proveedor),
    CONSTRAINT chk_prod_prov_precio CHECK (precio_compra_referencial >= 0),
    CONSTRAINT chk_prod_prov_estado CHECK (estado IN ('Activo', 'Suspendido')),
    CONSTRAINT fk_pp_producto
        FOREIGN KEY (id_producto) REFERENCES Producto(id_producto)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_pp_proveedor
        FOREIGN KEY (id_proveedor) REFERENCES Proveedor(id_proveedor)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

CREATE TABLE Compra (
    id_compra INT PRIMARY KEY,
    fecha_compra DATE NOT NULL,
    numero_comprobante VARCHAR(40) NOT NULL UNIQUE,
    observaciones VARCHAR(200),
    id_proveedor INT NOT NULL,
    CONSTRAINT fk_compra_proveedor
        FOREIGN KEY (id_proveedor) REFERENCES Proveedor(id_proveedor)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

CREATE TABLE Detalle_Compra (
    id_detalle_compra INT PRIMARY KEY,
    id_compra INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad DECIMAL(10, 2) NOT NULL,
    precio_unitario_compra DECIMAL(12, 2) NOT NULL,
    CONSTRAINT chk_det_compra_cant CHECK (cantidad > 0),
    CONSTRAINT chk_det_compra_precio CHECK (precio_unitario_compra >= 0),
    CONSTRAINT fk_dc_compra
        FOREIGN KEY (id_compra) REFERENCES Compra(id_compra)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_dc_producto
        FOREIGN KEY (id_producto) REFERENCES Producto(id_producto)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

CREATE TABLE Cliente (
    id_cliente INT PRIMARY KEY,
    nombre VARCHAR(80) NOT NULL,
    apellido VARCHAR(80) NOT NULL,
    dni VARCHAR(20) NOT NULL UNIQUE,
    telefono VARCHAR(30),
    email VARCHAR(120) NOT NULL UNIQUE,
    domicilio VARCHAR(160) NOT NULL
);

CREATE TABLE Venta (
    id_venta INT PRIMARY KEY,
    fecha_venta DATE NOT NULL,
    metodo_pago VARCHAR(40) NOT NULL DEFAULT 'Efectivo',
    numero_comprobante VARCHAR(40) NOT NULL UNIQUE,
    id_cliente INT NOT NULL,
    CONSTRAINT chk_venta_metodo CHECK (metodo_pago IN ('Efectivo', 'Transferencia', 'Tarjeta Debito', 'Tarjeta Credito')),
    CONSTRAINT fk_venta_cliente
        FOREIGN KEY (id_cliente) REFERENCES Cliente(id_cliente)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

CREATE TABLE Detalle_Venta (
    id_detalle_venta INT PRIMARY KEY,
    id_venta INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad DECIMAL(10, 2) NOT NULL,
    precio_unitario_venta DECIMAL(12, 2) NOT NULL,
    CONSTRAINT chk_det_venta_cant CHECK (cantidad > 0),
    CONSTRAINT chk_det_venta_precio CHECK (precio_unitario_venta >= 0),
    CONSTRAINT fk_dv_venta
        FOREIGN KEY (id_venta) REFERENCES Venta(id_venta)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_dv_producto
        FOREIGN KEY (id_producto) REFERENCES Producto(id_producto)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

CREATE INDEX idx_venta_cliente_fecha ON Venta(id_cliente, fecha_venta);
CREATE INDEX idx_compra_proveedor_fecha ON Compra(id_proveedor, fecha_compra);
CREATE INDEX idx_producto_nombre_categoria ON Producto(id_categoria, nombre);

-- ============================================================
-- 2. CARGA DE DATOS INICIALES (5 FILAS POR TABLA)
-- ============================================================
INSERT INTO Categoria (id_categoria, nombre, descripcion, fecha_creacion, estado) VALUES
    (1, 'Informatica', 'Equipos, perifericos y accesorios de computo', '2026-01-10', 'Activa'),
    (2, 'Libreria', 'Insumos de oficina, papeleria y archivo', '2026-01-12', 'Activa'),
    (3, 'Mobiliario', 'Sillas, escritorios y organizadores', '2026-01-15', 'Activa'),
    (4, 'Conectividad', 'Cables, adaptadores y dispositivos de red', '2026-01-20', 'Activa'),
    (5, 'Limpieza', 'Insumos de higiene y mantenimiento', '2026-02-01', 'Inactiva');

INSERT INTO Producto (id_producto, nombre, descripcion, precio_venta, unidad_medida, id_categoria) VALUES
    (10, 'Mouse Inalambrico', 'Mouse optico 2.4 GHz ergonomico', 18500.00, 'unidad', 1),
    (20, 'Teclado Mecanico', 'Teclado compacto retroiluminado', 64000.00, 'unidad', 1),
    (30, 'Resma A4 75g', 'Paquete de 500 hojas obra blanco', 9800.00, 'paquete', 2),
    (40, 'Silla Operativa', 'Silla giratoria con apoyo lumbar', 145000.00, 'unidad', 3),
    (50, 'Cable HDMI 2.0', 'Cable mallado de 2 metros alta velocidad', 12000.00, 'unidad', 4);

INSERT INTO Proveedor (id_proveedor, razon_social, cuit, telefono, email, domicilio) VALUES
    (1, 'TechMayorista SA', '30-71100111-4', '2614901001', 'ventas@techmayorista.com', 'Av. Espana 450, Mendoza'),
    (2, 'Papelera del Sur SRL', '30-71100222-8', '2614901002', 'pedidos@papelerasur.com', 'San Martin 1280, Mendoza'),
    (3, 'Muebles Andinos SA', '30-71100333-1', '2614901003', 'comercial@mueblesandinos.com', 'Carril Rodriguez Pena 920, Godoy Cruz'),
    (4, 'Redes y Cables SA', '30-71100444-5', '2614901004', 'contacto@redesyCables.com', 'Belgrano 610, Mendoza'),
    (5, 'Suministros Cuyo SRL', '30-71100555-9', '2614901005', 'info@suministroscuyo.com', 'Mitre 330, San Martin');

INSERT INTO Producto_Proveedor (id_producto, id_proveedor, precio_compra_referencial, fecha_ultima_actualizacion, estado) VALUES
    (10, 1, 12000.00, '2026-03-01', 'Activo'),
    (20, 1, 42000.00, '2026-03-02', 'Activo'),
    (30, 2, 6500.00, '2026-03-05', 'Activo'),
    (40, 3, 98000.00, '2026-03-10', 'Activo'),
    (50, 4, 7500.00, '2026-03-12', 'Activo');

INSERT INTO Compra (id_compra, fecha_compra, numero_comprobante, observaciones, id_proveedor) VALUES
    (100, '2026-03-05', 'FC-A-0001-00000100', 'Reposicion inicial perifericos', 1),
    (101, '2026-03-10', 'FC-A-0002-00000101', 'Compra resmas oficina', 2),
    (102, '2026-03-15', 'FC-A-0003-00000102', 'Mobiliario sala operativa', 3),
    (103, '2026-03-20', 'FC-A-0004-00000103', 'Cables de video', 4),
    (104, '2026-04-02', 'FC-A-0001-00000104', 'Reposicion teclados', 1);

INSERT INTO Detalle_Compra (id_detalle_compra, id_compra, id_producto, cantidad, precio_unitario_compra) VALUES
    (1001, 100, 10, 15.00, 12000.00),
    (1002, 100, 20, 8.00, 42000.00),
    (1003, 101, 30, 30.00, 6500.00),
    (1004, 102, 40, 5.00, 98000.00),
    (1005, 103, 50, 20.00, 7500.00);

INSERT INTO Cliente (id_cliente, nombre, apellido, dni, telefono, email, domicilio) VALUES
    (1, 'Martin', 'Lopez', '28450111', '2615102001', 'martin.lopez@correo.com', 'Lavalle 210, Mendoza'),
    (2, 'Sofia', 'Mendoza', '31890222', '2615102002', 'sofia.mendoza@correo.com', 'Aristides Villanueva 540, Mendoza'),
    (3, 'Federico', 'Rojas', '29740333', '2615102003', 'federico.rojas@correo.com', 'Perito Moreno 88, Godoy Cruz'),
    (4, 'Luciana', 'Silva', '33910444', '2615102004', 'luciana.silva@correo.com', '9 de Julio 1120, Guaymallen'),
    (5, 'Diego', 'Herrera', '27630555', '2615102005', 'diego.herrera@correo.com', 'Sarmiento 740, Maipu');

INSERT INTO Venta (id_venta, fecha_venta, metodo_pago, numero_comprobante, id_cliente) VALUES
    (500, '2026-03-18', 'Transferencia', 'NV-0001-00000500', 1),
    (501, '2026-03-22', 'Tarjeta Credito', 'NV-0001-00000501', 2),
    (502, '2026-03-28', 'Efectivo', 'NV-0001-00000502', 3),
    (503, '2026-04-05', 'Tarjeta Debito', 'NV-0001-00000503', 1),
    (504, '2026-04-10', 'Transferencia', 'NV-0001-00000504', 4);

INSERT INTO Detalle_Venta (id_detalle_venta, id_venta, id_producto, cantidad, precio_unitario_venta) VALUES
    (5001, 500, 10, 2.00, 18500.00),
    (5002, 500, 30, 5.00, 9800.00),
    (5003, 501, 20, 1.00, 64000.00),
    (5004, 502, 50, 3.00, 12000.00),
    (5005, 503, 40, 1.00, 145000.00);

-- ============================================================
-- 3. MANIPULACION DE DATOS (TRANSACCION, UPDATE Y DELETE)
-- ============================================================
START TRANSACTION;

UPDATE Producto
SET precio_venta = 21000.00
WHERE id_producto = 10;

UPDATE Producto_Proveedor
SET precio_compra_referencial = 13200.00,
    fecha_ultima_actualizacion = '2026-12-06'
WHERE id_producto = 10 AND id_proveedor = 1;

COMMIT;

UPDATE Venta
SET metodo_pago = 'Transferencia'
WHERE id_venta = 502;

UPDATE Cliente
SET telefono = '2615109999'
WHERE id_cliente = 2;

DELETE FROM Detalle_Venta
WHERE id_detalle_venta = 5004;

DELETE FROM Venta
WHERE id_venta = 504;

DELETE FROM Detalle_Compra
WHERE id_detalle_compra = 1005;

-- ============================================================
-- 4. CONSULTAS SQL (10 ESENCIALES + 5 COMPLEJAS)
-- ============================================================

-- Esencial 1: Ventas de marzo de 2026 ordenadas por fecha
SELECT id_venta, fecha_venta, metodo_pago, numero_comprobante, id_cliente
FROM Venta
WHERE fecha_venta BETWEEN '2026-03-01' AND '2026-03-31'
ORDER BY fecha_venta ASC, id_venta ASC;

-- Esencial 2: Productos con precio de venta >= 20000
SELECT id_producto, nombre, precio_venta, id_categoria
FROM Producto
WHERE precio_venta >= 20000.00
ORDER BY precio_venta DESC;

-- Esencial 3: Ventas por Transferencia, Tarjeta Credito o Efectivo
SELECT id_venta, fecha_venta, metodo_pago, numero_comprobante
FROM Venta
WHERE metodo_pago IN ('Transferencia', 'Tarjeta Credito') OR metodo_pago = 'Efectivo'
ORDER BY id_venta ASC;

-- Esencial 4: Clientes con correo @correo.com y apellido con 'o'
SELECT id_cliente, apellido, nombre, email
FROM Cliente
WHERE email LIKE '%@correo.com' AND apellido LIKE '%o%'
ORDER BY apellido ASC;

-- Esencial 5: Compras entre el 5 y el 20 de marzo de 2026
SELECT id_compra, fecha_compra, numero_comprobante, id_proveedor
FROM Compra
WHERE fecha_compra BETWEEN '2026-03-05' AND '2026-03-20'
ORDER BY fecha_compra ASC;

-- Esencial 6: Categorias con id 1, 2 o 4
SELECT id_categoria, nombre, estado
FROM Categoria
WHERE id_categoria IN (1, 2, 4)
ORDER BY nombre ASC;

-- Esencial 7: Proveedores con email no nulo
SELECT id_proveedor, razon_social, cuit, email
FROM Proveedor
WHERE email IS NOT NULL
ORDER BY razon_social ASC;

-- Esencial 8: Productos con precio < 15000 o categoria 3
SELECT id_producto, nombre, precio_venta, id_categoria
FROM Producto
WHERE precio_venta < 15000.00 OR id_categoria = 3
ORDER BY precio_venta DESC;

-- Esencial 9: Compras con comprobante iniciado en FC-A-0001
SELECT id_compra, fecha_compra, numero_comprobante, id_proveedor
FROM Compra
WHERE numero_comprobante LIKE 'FC-A-0001%'
ORDER BY fecha_compra ASC;

-- Esencial 10: Productos ordenados por precio de venta ascendente
SELECT id_producto, nombre, unidad_medida, precio_venta
FROM Producto
WHERE precio_venta > 0
ORDER BY precio_venta ASC, nombre ASC;

-- Compleja 1: Detalle de ventas con cliente, producto y subtotal (JOIN 4 tablas)
SELECT
    v.id_venta,
    v.fecha_venta,
    c.apellido,
    c.nombre AS cliente,
    p.nombre AS producto,
    dv.cantidad,
    dv.precio_unitario_venta,
    (dv.cantidad * dv.precio_unitario_venta) AS subtotal
FROM Detalle_Venta dv
JOIN Venta v ON dv.id_venta = v.id_venta
JOIN Cliente c ON v.id_cliente = c.id_cliente
JOIN Producto p ON dv.id_producto = p.id_producto
ORDER BY v.id_venta ASC, dv.id_detalle_venta ASC;

-- Compleja 2: Compras por proveedor y producto adquirido (JOIN 3+ tablas)
SELECT
    pr.razon_social,
    co.id_compra,
    co.fecha_compra,
    p.nombre AS producto,
    dc.cantidad
FROM Compra co
JOIN Proveedor pr ON co.id_proveedor = pr.id_proveedor
JOIN Detalle_Compra dc ON co.id_compra = dc.id_compra
JOIN Producto p ON dc.id_producto = p.id_producto
ORDER BY co.fecha_compra ASC, co.id_compra ASC;

-- Compleja 3: Cantidad total comprada por producto (SUM + GROUP BY)
SELECT
    p.nombre AS producto,
    SUM(dc.cantidad) AS cantidad_total_comprada
FROM Producto p
JOIN Detalle_Compra dc ON p.id_producto = dc.id_producto
GROUP BY p.id_producto, p.nombre
ORDER BY cantidad_total_comprada DESC;

-- Compleja 4: Productos con mas de 10 unidades acumuladas en compras (SUM + GROUP BY + HAVING)
SELECT
    p.nombre AS producto,
    SUM(dc.cantidad) AS total_unidades
FROM Producto p
JOIN Detalle_Compra dc ON p.id_producto = dc.id_producto
GROUP BY p.id_producto, p.nombre
HAVING SUM(dc.cantidad) > 10
ORDER BY total_unidades DESC;

-- Compleja 5: Clientes con al menos una venta en marzo de 2026 (Subconsulta IN)
SELECT id_cliente, apellido, nombre, email
FROM Cliente
WHERE id_cliente IN (
    SELECT DISTINCT id_cliente
    FROM Venta
    WHERE fecha_venta BETWEEN '2026-03-01' AND '2026-03-31'
)
ORDER BY apellido ASC;

-- ============================================================
-- 5. PRUEBAS DE INTEGRIDAD (SENTENCIAS QUE FALLAN A PROPOSITO)
-- ============================================================
INSERT INTO Categoria (id_categoria, nombre, descripcion, fecha_creacion, estado)
VALUES (1, 'Duplicada', 'Prueba PK duplicada', '2026-05-01', 'Activa');

INSERT INTO Producto (id_producto, nombre, descripcion, precio_venta, unidad_medida, id_categoria)
VALUES (99, 'Producto Huerfano', 'FK inexistente', 15000.00, 'unidad', 999);

INSERT INTO Producto (id_producto, nombre, descripcion, precio_venta, unidad_medida, id_categoria)
VALUES (98, 'Precio Negativo', 'Viola CHECK', -500.00, 'unidad', 1);

INSERT INTO Cliente (id_cliente, nombre, apellido, dni, telefono, email, domicilio)
VALUES (99, NULL, 'Perez', '40111222', '2615100000', 'nulo@correo.com', 'Centro 100');

DELETE FROM Categoria
WHERE id_categoria = 1;
