SELECT current_database();

SELECT COUNT(*) FROM public.puntos_limpios;

SELECT COUNT(*) FROM public.retiros;

SELECT *
FROM public.retiros
WHERE retiro_id = 'RET-0001';

-- Modificar un retiro existente
UPDATE public.retiros
SET kg = 99.50
WHERE retiro_id = 'RET-0001';
-- Verificar la modificacion
SELECT retiro_id, kg
FROM public.retiros
WHERE retiro_id = 'RET-0001';

-- Prueba de insercion de un nuevo retiro
INSERT INTO public.retiros (
    retiro_id,
    punto_id,
    fecha_retiro,
    material,
    kg,
    transportista,
    estado
)
VALUES (
    'RET-1001',
    'PL-001',
    '2026-10-15 10:00:00+00',
    'vidrio',
    48.50,
    'Ruta Verde',
    'validado'
);

-- Verificar nuevo retiro
SELECT *
FROM public.retiros
WHERE retiro_id = 'RET-1001';

-- Verificar cantidad de retiros
SELECT COUNT(*) AS total_retiros
FROM public.retiros;
-- Verificar cantidad final de registros
SELECT COUNT(*) AS total_puntos
FROM public.puntos_limpios;

SELECT COUNT(*) AS total_retiros
FROM public.retiros;

-- Verificar identificadores duplicados
SELECT retiro_id, COUNT(*) AS cantidad
FROM public.retiros
GROUP BY retiro_id
HAVING COUNT(*) > 1;

-- Verificar total de kilogramos
SELECT SUM(kg) AS total_kg
FROM public.retiros;