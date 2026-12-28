-- ============================================================================
-- Proyecto: RetailPro
-- Archivo: m5_consultas_joins.sql
-- Base de datos: Ventas_Tech_BD (SQL Server / T-SQL)
-- ============================================================================

USE Ventas_Tech_BD;

INSERT INTO clientes (id_cliente, nombre, email, ciudad, fecha_registro) VALUES
  (6, 'Julián Ortiz', 'julian@mail.com', 'Salta',   '2024-03-20'),
  (7, 'Sofía Paz',    'sofia@mail.com',  'Neuquén', '2024-03-22');

INSERT INTO productos (id_producto, nombre_producto, id_categoria, precio, stock, activo) VALUES
  (7, 'Webcam HD', 2, 65.00, 25, 1);

  -- Consulta 1: Vista base del proyecto (INNER JOIN)
-- Propósito: construir la vista enriquecida de ventas con datos de cliente, producto y categoría como base para Power BI.

SELECT
    v.fecha_ventas,
    c.id_cliente,
    c.nombre AS cliente,
    c.ciudad,
    p.id_producto,
    p.nombre_producto,
    cat.nombre_categoria AS categoria,
    v.cantidad,
    v.precio_unitario,
    (v.cantidad * v.precio_unitario) AS total_venta
FROM ventas AS v
INNER JOIN clientes AS c
    ON v.id_cliente = c.id_cliente
INNER JOIN productos AS p
    ON v.id_producto = p.id_producto
LEFT JOIN categorias AS cat
    ON p.id_categoria = cat.id_categoria;
-- Hallazgo: Consolida las 10 ventas de marzo de 2024 con cliente, ciudad, producto y categoría listas para filtrar y agrupar en Power BI.

-- Consulta 2: Clientes sin ventas (LEFT JOIN)
-- Propósito: detectar clientes registrados que nunca compraron, para que CRM los contacte.
SELECT
    c.nombre,
    c.email,
    c.fecha_registro
FROM clientes AS c
LEFT JOIN ventas AS v
    ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL;
-- Hallazgo: Aparecieron 2 clientes sin compras (Julián Ortiz y Sofía Paz), ambos registrados en la segunda mitad de marzo de 2024; CRM debería activar una campaña de bienvenida o primer pedido.

-- Consulta 3: Productos sin ventas (LEFT JOIN)
-- Propósito: identificar artículos del catálogo sin rotación para que Producto evalúe precio, stock o promoción.
SELECT
    p.nombre_producto,
    cat.nombre_categoria AS categoria,
    p.precio
FROM productos AS p
LEFT JOIN ventas AS v
    ON p.id_producto = v.id_producto
LEFT JOIN categorias AS cat
    ON p.id_categoria = cat.id_categoria
WHERE v.id_venta IS NULL;
-- Hallazgo: Apareció 1 producto sin ventas (Webcam HD, categoría Accesorios); Producto debe revisar su visibilidad, precio o inclusión en combos.

-- Consulta 4: Consolidado por canal (UNION ALL)
-- Propósito: comparar dos cortes de ventas etiquetados con un origen literal sin duplicar filas.
SELECT
    canal,
    SUM(total) AS total_canal
FROM (
    SELECT
        fecha_ventas,
        cantidad * precio_unitario AS total,
        'Tramo 1 (hasta 10/03)' AS canal
    FROM ventas
    WHERE fecha_ventas <= '2024-03-10'

    UNION ALL

    SELECT
        fecha_ventas,
        cantidad * precio_unitario AS total,
        'Tramo 2 (desde 11/03)' AS canal
    FROM ventas
    WHERE fecha_ventas > '2024-03-10'
) AS consolidado
GROUP BY canal;
-- Hallazgo: El Tramo 1 (hasta 10/03) concentró $3.620,00 (56,2% del total de $6.444,00) frente a $2.824,00 del Tramo 2; conviene revisar si hubo mayor volumen de pedidos o tickets altos en la primera decena.