-- Q2 — Monto y duración del crédito por nivel de riesgo
-- ¿Cómo varía el monto y la duración del crédito entre clientes de riesgo bueno y malo?

SELECT
    risk,
    ROUND(AVG(credit_amount), 2) as avg_credit,
    ROUND(MEDIAN(credit_amount), 2) as median_credit,
    ROUND(AVG(duration), 2) as avg_duration,
    ROUND(MEDIAN(duration), 2) as median_duration,
    COUNT(*) as total
FROM credit
GROUP BY risk;

-- Q2b — Tasa de default por banda de plazo
-- Se usan bandas fijas y no NTILE(4): duration tiene 179 créditos de exactamente 12 meses,
-- 113 de 18 y 184 de 24, así que NTILE parte esos empates entre dos cuartiles para forzar
-- 250 filas por grupo. Eso produce rangos que se solapan y cifras que cambian de una
-- corrida a otra. Las bandas fijas son reproducibles y el umbral de 24 meses es defendible
-- ante un comité de crédito.

SELECT
    CASE
        WHEN duration <= 12 THEN '01 Hasta 12 meses'
        WHEN duration <= 24 THEN '02 De 13 a 24 meses'
        ELSE '03 Mas de 24 meses'
    END as duration_band,
    MIN(duration) as min_duration,
    MAX(duration) as max_duration,
    COUNT(*) as total,
    SUM(risk_binary) as defaults,
    ROUND(SUM(risk_binary) * 100.0 / COUNT(*), 2) as default_rate_pct
FROM credit
GROUP BY duration_band
ORDER BY duration_band;
