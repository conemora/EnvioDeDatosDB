-- Kilogramos por material de retiros validados
SELECT
    material,
    SUM(kg) AS kg_total,
    COUNT(*) AS retiros
FROM public.retiros
WHERE estado = 'validado'
GROUP BY material
ORDER BY kg_total DESC;

-- Kilogramos por comuna
SELECT
    p.comuna,
    SUM(r.kg) AS kg_total,
    COUNT(*) AS retiros
FROM public.retiros AS r
INNER JOIN public.puntos_limpios AS p
    ON r.punto_id = p.punto_id
GROUP BY p.comuna
ORDER BY kg_total DESC;

-- Consultar retiros observados
SELECT
    retiro_id,
    punto_id,
    kg
FROM public.retiros
WHERE estado = 'observado';

-- Cantidad de retiros observados
SELECT COUNT(*) AS total_observados
FROM public.retiros
WHERE estado = 'observado';

-- Últimos cinco retiros
SELECT
    retiro_id,
    punto_id,
    fecha_retiro,
    material,
    kg,
    estado
FROM public.retiros
ORDER BY fecha_retiro DESC, retiro_id ASC
LIMIT 5;

-- Resumen general PostgreSQL
SELECT
    COUNT(*) AS total_retiros,
    SUM(kg) AS total_kg,
    COUNT(*) FILTER (
        WHERE estado = 'validado'
    ) AS validados,
    COUNT(*) FILTER (
        WHERE estado = 'observado'
    ) AS observados,
    COUNT(*) FILTER (
        WHERE estado = 'recibido'
    ) AS recibidos
FROM public.retiros;

-- Verificar restricciones de PostgreSQL
SELECT
    conrelid::regclass AS tabla,
    conname AS restriccion,
    pg_get_constraintdef(oid) AS definicion
FROM pg_constraint
WHERE conrelid IN (
    'public.puntos_limpios'::regclass,
    'public.retiros'::regclass
)
ORDER BY tabla, restriccion;