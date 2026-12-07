-- ===========================================================
-- 03 · CONSULTAS DE EJEMPLO
-- ===========================================================
USE proyecto_estructurado;

-- 1. Dataset completo para entrenar un modelo (exportable a CSV)
SELECT * FROM dataset_frutas;

-- 2. Cuántas observaciones hay de cada estado (balance de clases)
SELECT e.etiqueta, COUNT(*) AS observaciones
FROM observacion o
JOIN estado_maduracion e ON o.id_estado_fk = e.id_estado
GROUP BY e.etiqueta
ORDER BY observaciones DESC;

-- 3. Porcentaje de producto podrido según la condición ambiental
SELECT c.observaciones AS condicion,
       ROUND(100 * AVG(e.etiqueta = 'Podrida'), 1) AS pct_podrido,
       COUNT(*) AS observaciones
FROM observacion o
JOIN condicion_ambiental c ON o.id_condicion_fk = c.id_condicion
JOIN estado_maduracion e   ON o.id_estado_fk    = e.id_estado
GROUP BY c.id_condicion, c.observaciones;

-- 4. Vida útil estimada de cada producto por método de conservación
SELECT p.nombre, m.nombre_metodo, cs.vida_util_predicha_days, cs.fecha_fin
FROM conservacion cs
JOIN producto p            ON cs.id_producto_fk = p.id_producto
JOIN metodo_conservacion m ON cs.id_metodo_fk   = m.id_metodo
ORDER BY p.nombre, cs.vida_util_predicha_days DESC;
