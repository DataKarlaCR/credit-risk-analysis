-- Q1 — Default rate por propósito de crédito
-- ¿Qué propósitos de crédito concentran la mayor tasa de incumplimiento (bad risk)?

SELECT
    purpose,
    COUNT(*) as total,
    SUM(risk_binary) as defaults,
    ROUND(SUM(risk_binary) * 100.0 / COUNT(*), 2) as default_rate_pct
FROM credit
GROUP BY purpose
ORDER BY default_rate_pct DESC;
