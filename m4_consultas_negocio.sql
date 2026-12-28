-- ============================================================================
-- Proyecto: RetailPro
-- Archivo: m4_consultas_negocio.sql
-- Base de datos: Ventas_Tech_BD (SQL Server / T-SQL)
-- Tabla base: ventas (id_cliente, id_producto, cantidad, precio_unitario, fecha_venta)
-- ============================================================================

USE Ventas_Tech_BD;

-- ----------------------------------------------------------------------------
-- Consulta 1 — Resumen ejecutivo mensual
-- Total facturado, cantidad de pedidos y ticket promedio agrupados por mes.
-- ----------------------------------------------------------------------------
SELECT
    MONTH(fecha_ventas) AS mes,
    SUM(cantidad * precio_unitario) AS total_facturado,
    COUNT(*) AS cantidad_pedidos,
    AVG(cantidad * precio_unitario) AS ticket_promedio
FROM ventas
GROUP BY MONTH(fecha_ventas)
ORDER BY mes;

-- Consulta 2 — Ranking de productos (Top 5)
-- Unidades vendidas y total facturado por id_producto.

SELECT TOP 5
    id_producto,
    SUM(cantidad) AS unidades_vendidas,
    SUM(cantidad * precio_unitario) AS total_facturado
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC;

-- Consulta 3 — Clientes recurrentes
-- Clientes con más de un pedido, cantidad de pedidos y total gastado.

SELECT
    id_cliente,
    COUNT(*) AS cantidad_pedidos,
    SUM(cantidad * precio_unitario) AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY total_gastado DESC;

-- Consulta 4 — Productos por encima / por debajo del promedio
-- Compara el total facturado de cada producto contra el promedio de los
-- totales por producto (usando CTE WITH + subconsulta).

WITH totales_por_producto AS (
    SELECT
        id_producto,
        SUM(cantidad * precio_unitario) AS total_facturado
    FROM ventas
    GROUP BY id_producto
)
SELECT
    id_producto,
    total_facturado,
    CASE
        WHEN total_facturado >= (
            SELECT AVG(total_facturado)
            FROM totales_por_producto
        ) THEN 'Por encima'
        ELSE 'Por debajo'
    END AS comparacion_promedio
FROM totales_por_producto
ORDER BY total_facturado DESC;

-- Bloque de cierre — Hallazgos clave (marzo 2024)
-- -- 1. Toda la facturación del período ($6444.00 en 10 pedidos, ticket promedio
-- --    de $644.40) se concentra en el mes 3 (marzo), por lo que conviene
-- --    validar si existen datos de otros meses antes de analizar tendencias.
-- -- 2. El producto 1 lidera la facturación con $3600.00 (55.9% del total del
-- --    mes) con solo 3 unidades vendidas, mientras que el producto 2 es el más
-- --    vendido en volumen (13 unidades) pero apenas genera $364.00 (5.6%).
-- -- 3. Solo 2 productos (id 1 y id 3) superan el promedio de facturación por
-- --    producto; además, los 5 clientes son recurrentes (2 pedidos cada uno), y
-- --    los clientes 1 ($2640.00) y 5 ($2100.00) concentran el 73.6% del ingreso.