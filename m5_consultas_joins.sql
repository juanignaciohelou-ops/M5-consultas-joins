-- ══════════════════════════════════════════
-- RetailPro — Consultas con JOINs (M5)
-- Autor: Juani
-- Fecha: 2026-08-07
-- ══════════════════════════════════════════

-- ── Consulta 1: Vista base del proyecto (INNER JOIN) ─────
-- Cruza ventas con clientes, productos y territorios para obtener
-- una fila enriquecida por venta. Como las cuatro tablas siempre
-- están relacionadas (toda venta tiene cliente, producto y
-- territorio válidos), INNER JOIN es correcto acá: no se pierde
-- ninguna fila relevante. Esta es la fuente de datos principal
-- que se va a conectar a Power BI en M6.
SELECT
    v.fecha_venta,
    c.nombre       AS nombre_cliente,
    c.segmento,
    t.region,
    p.nombre_producto,
    p.categoria,
    v.cantidad,
    p.precio       AS precio_unitario,
    v.total_venta,
    v.canal
FROM ventas v
INNER JOIN clientes c    ON v.id_cliente = c.id_cliente
INNER JOIN productos p   ON v.id_producto = p.id_producto
INNER JOIN territorios t ON v.id_territorio = t.id_territorio;

-- ── Consulta 2: Clientes sin ventas (LEFT JOIN) ──────────
-- LEFT JOIN parte de clientes (tabla izquierda) y trae TODOS los
-- clientes, tengan o no ventas asociadas. Cuando un cliente no
-- tiene ninguna venta, las columnas de "ventas" quedan en NULL;
-- filtrando por v.id_cliente IS NULL nos quedamos solo con esos
-- casos: clientes registrados que nunca compraron.
SELECT
    c.nombre,
    c.email,
    c.fecha_registro
FROM clientes c
LEFT JOIN ventas v ON c.id_cliente = v.id_cliente
WHERE v.id_cliente IS NULL;

-- ── Consulta 3: Productos sin ventas (LEFT JOIN) ─────────
-- Mismo patrón que la Consulta 2, pero partiendo de productos:
-- trae todo el catálogo y aísla, con WHERE ... IS NULL, los
-- productos que nunca tuvieron una venta registrada.
SELECT
    p.nombre_producto,
    p.categoria,
    p.precio
FROM productos p
LEFT JOIN ventas v ON p.id_producto = v.id_producto
WHERE v.id_producto IS NULL;

-- ── Consulta 4: Consolidado por canal (UNION ALL) ────────
-- Se arman dos SELECT (uno por canal), cada uno con una columna
-- "canal" fija que identifica el origen de esas filas, y se
-- combinan verticalmente con UNION ALL (no UNION, porque acá no
-- buscamos eliminar duplicados: cada venta es una fila legítima
-- y perder alguna alteraría el total). La consulta externa agrupa
-- ese resultado combinado y calcula el total recaudado por canal.
SELECT
    canal,
    SUM(total_venta) AS total_por_canal
FROM (
    SELECT 'Online' AS canal, total_venta FROM ventas WHERE canal = 'Online'
    UNION ALL
    SELECT 'Presencial' AS canal, total_venta FROM ventas WHERE canal = 'Presencial'
) AS ventas_consolidadas
GROUP BY canal;
