-- Q3 — Default rate por grupo de edad y nivel de empleo (cruce combinado)
-- ¿Qué grupos de edad y nivel de empleo presentan mayor proporción de bad risk?

SELECT
    age_group,
    job,
    COUNT(*) as total,
    SUM(risk_binary) as defaults,
    ROUND(SUM(risk_binary) * 100.0 / COUNT(*), 2) as default_rate_pct
FROM credit
GROUP BY age_group, job
ORDER BY default_rate_pct DESC;
