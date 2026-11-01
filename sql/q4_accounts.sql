-- Q4 — Default rate por perfil de cuentas bancarias
-- ¿Qué perfil de cuenta de ahorros y cuenta corriente caracteriza a los clientes de mayor riesgo?

SELECT
    savings_status,
    checking_status,
    COUNT(*) as total,
    SUM(risk_binary) as defaults,
    ROUND(SUM(risk_binary) * 100.0 / COUNT(*), 2) as default_rate_pct
FROM credit
GROUP BY savings_status, checking_status
ORDER BY default_rate_pct DESC;
