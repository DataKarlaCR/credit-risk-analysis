-- Q5 — Perfil completo del cliente de mayor riesgo
-- ¿Qué combinación de factores describe al cliente de mayor riesgo para la institución?

SELECT
    age_group,
    job,
    purpose,
    savings_status,
    COUNT(*) as total,
    ROUND(SUM(risk_binary) * 100.0 / COUNT(*), 2) as default_rate_pct
FROM credit
GROUP BY age_group, job, purpose, savings_status
HAVING COUNT(*) >= 5
ORDER BY default_rate_pct DESC
LIMIT 10;
