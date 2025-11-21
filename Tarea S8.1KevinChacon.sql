-- PARTE 1: CREAR BASE DE DATOS Y TABLAS
CREATE DATABASE IF NOT EXISTS llantas_db;
USE llantas_db;

CREATE TABLE clientes (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50),
    apellido VARCHAR(50),
    telefono VARCHAR(20),
    correo VARCHAR(100)
) ENGINE=InnoDB;

CREATE TABLE productos (
    id_producto INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(80),
    marca VARCHAR(40),
    tipo VARCHAR(40),
    precio DECIMAL(8,2),
    stock INT
) ENGINE=InnoDB;

CREATE TABLE ventas (
    id_venta INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT,
    fecha_venta DATE,
    total DECIMAL(10,2),
    FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente)
) ENGINE=InnoDB;

CREATE TABLE detalle_venta (
    id_detalle INT AUTO_INCREMENT PRIMARY KEY,
    id_venta INT,
    id_producto INT,
    cantidad INT,
    subtotal DECIMAL(10,2),
    FOREIGN KEY(id_venta) REFERENCES ventas(id_venta),
    FOREIGN KEY(id_producto) REFERENCES productos(id_producto)
) ENGINE=InnoDB;

-- PARTE 1: INSERTAR DATOS (80–150 REGISTROS)

DELIMITER $$

CREATE PROCEDURE llenar_clientes_llantas()
BEGIN
    DECLARE i INT DEFAULT 1;
    WHILE i <= 100 DO
        INSERT INTO clientes(nombre, apellido, telefono, correo)
        VALUES(
            CONCAT('Cliente', i),
            CONCAT('Apellido', i),
            CONCAT('09', LPAD(i, 8, '0')),
            CONCAT('cliente', i, '@correo.com')
        );
        SET i = i + 1;
    END WHILE;
END$$

CREATE PROCEDURE llenar_productos_llantas()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE m VARCHAR(40);
    DECLARE t VARCHAR(40);

    WHILE i <= 20 DO
        IF (i % 3)=0 THEN SET m='Michelin'; ELSEIF (i%3)=1 THEN SET m='Goodyear'; ELSE SET m='Pirelli'; END IF;
        IF (i % 3)=0 THEN SET t='Auto'; ELSEIF (i%3)=1 THEN SET t='Camioneta'; ELSE SET t='Moto'; END IF;

        INSERT INTO productos(nombre, marca, tipo, precio, stock)
        VALUES(CONCAT('Llanta Rin ', 12+(i%6)), m, t, 80+(i*3), 40+(i*2));

        SET i = i + 1;
    END WHILE;
END$$

CREATE PROCEDURE llenar_ventas_llantas()
BEGIN
    DECLARE v INT DEFAULT 1;
    WHILE v <= 120 DO
        INSERT INTO ventas(id_cliente, fecha_venta, total)
        VALUES((v MOD 100)+1, DATE_ADD('2025-01-01', INTERVAL v DAY), 0);
        SET v = v + 1;
    END WHILE;
END$$

CREATE PROCEDURE llenar_detalle_llantas()
BEGIN
    DECLARE d INT DEFAULT 1;
    DECLARE p DECIMAL(8,2);

    WHILE d <= 200 DO
        SELECT precio INTO p FROM productos WHERE id_producto = ((d MOD 20)+1);

        INSERT INTO detalle_venta(id_venta, id_producto, cantidad, subtotal)
        VALUES((d MOD 120)+1, (d MOD 20)+1, (d MOD 5)+1, p*((d MOD 5)+1));

        SET d = d + 1;
    END WHILE;
END$$

DELIMITER ;

CALL llenar_clientes_llantas();
CALL llenar_productos_llantas();
CALL llenar_ventas_llantas();
CALL llenar_detalle_llantas();

UPDATE ventas v
JOIN (
    SELECT id_venta, SUM(subtotal) AS total_calc
    FROM detalle_venta
    GROUP BY id_venta
) t ON v.id_venta=t.id_venta
SET v.total = t.total_calc;

-- PARTE 2: CONSULTAS BÁSICAS
SELECT * FROM productos WHERE marca='Michelin';
SELECT * FROM clientes WHERE apellido LIKE 'Apellido1%';
SELECT * FROM ventas ORDER BY fecha_venta DESC;
SELECT marca, COUNT(*) FROM productos GROUP BY marca;
SELECT SUM(total) FROM ventas;

-- PARTE 3: SUBCONSULTAS
SELECT * FROM productos
WHERE precio > (SELECT AVG(precio) FROM productos);

SELECT c.id_cliente, c.nombre, c.apellido, r.promedio_total
FROM (
    SELECT id_cliente, AVG(total) AS promedio_total
    FROM ventas
    GROUP BY id_cliente
) 
JOIN clientes c ON c.id_cliente = r.id_cliente;

SELECT c.id_cliente, c.nombre, c.apellido
FROM clientes c
WHERE c.id_cliente IN (
    SELECT id_cliente
    FROM ventas
    WHERE total = (SELECT MAX(total) FROM ventas)
);


-- PARTE 4: ÍNDICES
CREATE INDEX idx_clientes_correo ON clientes(correo);
CREATE INDEX idx_productos_marca ON productos(marca);
CREATE INDEX idx_ventas_fecha ON ventas(fecha_venta);

EXPLAIN SELECT * FROM ventas WHERE fecha_venta BETWEEN '2025-02-01' AND '2025-03-31';
EXPLAIN SELECT * FROM detalle_venta WHERE id_venta = 50;

-- PARTE 5: EVALUACIÓN DE RENDIMIENTO
SELECT * FROM ventas WHERE fecha_venta < '2025-02-15';
SELECT * FROM detalle_venta WHERE cantidad >= 3;

-- Índices aplicados
CREATE INDEX idx_detalle_cantidad ON detalle_venta(cantidad);
CREATE INDEX idx_ventas_fecha2 ON ventas(fecha_venta);

EXPLAIN SELECT * FROM ventas WHERE fecha_venta < '2025-02-15';
EXPLAIN SELECT * FROM detalle_venta WHERE cantidad >= 3;

-- PARTE 6: VISTAS
CREATE VIEW vista_ventas_clientes AS
SELECT v.id_venta, v.fecha_venta, v.total, c.nombre, c.apellido
FROM ventas v
JOIN clientes c ON v.id_cliente=c.id_cliente;

CREATE VIEW vista_detalle_completo AS
SELECT v.id_venta, c.nombre, p.nombre AS producto, d.cantidad, d.subtotal
FROM detalle_venta d
JOIN ventas v ON d.id_venta=v.id_venta
JOIN clientes c ON v.id_cliente=c.id_cliente
JOIN productos p ON d.id_producto=p.id_producto;

CREATE VIEW vista_stock_marca AS
SELECT marca, COUNT(*) AS total_productos, SUM(stock) AS total_stock
FROM productos
GROUP BY marca;

SELECT * FROM vista_ventas_clientes;
SELECT * FROM vista_detalle_completo;
SELECT * FROM vista_stock_marca;

-- PARTE 7: TRANSACCIONES

START TRANSACTION;
INSERT INTO ventas(id_cliente, fecha_venta, total) VALUES (1, CURDATE(), 0);
SAVEPOINT sp1;
UPDATE productos SET stock = stock - 2 WHERE id_producto = 1;
ROLLBACK TO sp1;
COMMIT;

START TRANSACTION;
UPDATE productos SET stock = stock - 1 WHERE id_producto=2;
SAVEPOINT sp2;
DELETE FROM detalle_venta WHERE id_detalle=1;
COMMIT;

START TRANSACTION;
UPDATE productos SET precio = precio + 5 WHERE marca='Pirelli';
SAVEPOINT sp3;
UPDATE productos SET precio = precio + 10 WHERE marca='Goodyear';
ROLLBACK;
COMMIT;

-- PARTE 8: PROCEDIMIENTOS ALMACENADOS

DELIMITER $$

CREATE PROCEDURE insertarCliente(
    IN p_nombre VARCHAR(50),
    IN p_apellido VARCHAR(50),
    IN p_telefono VARCHAR(20),
    IN p_correo VARCHAR(100)
)
BEGIN
    INSERT INTO clientes(nombre, apellido, telefono, correo)
    VALUES(p_nombre, p_apellido, p_telefono, p_correo);
END$$

CREATE PROCEDURE actualizarStockProducto(
    IN p_id_producto INT,
    IN p_cantidad INT
)
BEGIN
    UPDATE productos
    SET stock = stock + p_cantidad
    WHERE id_producto = p_id_producto;
END$$

CREATE PROCEDURE calcularTotalVenta(
    IN p_id_venta INT
)
BEGIN
    DECLARE v_total DECIMAL(10,2) DEFAULT 0;

    SELECT COALESCE(SUM(subtotal),0)
    INTO v_total
    FROM detalle_venta
    WHERE id_venta = p_id_venta;

    UPDATE ventas
    SET total = v_total
    WHERE id_venta = p_id_venta;
END$$

DELIMITER ;

CALL insertarCliente('Mario','Lopez','0991234567','mario@example.com');
CALL actualizarStockProducto(1, 15);
CALL calcularTotalVenta(1);
