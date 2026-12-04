# Análisis de Riesgo Crediticio — Portfolio Data Analyst Jr

🇬🇧 [Read in English](README.md)

Proyecto de portfolio para transición de carrera a Data Analyst. Analiza el dataset UCI Statlog German Credit Data (1,000 clientes, 20 variables) para identificar los factores que más se asocian con el incumplimiento de crédito (*default risk*), aplicando una arquitectura de datos **Bronze → Silver → Gold** y pruebas de significancia estadística en cada hallazgo.

**Autora:** Karla Acuña Arias — [LinkedIn](https://linkedin.com/in/karlaacunaarias)
**Stack:** Python (pandas, numpy, scipy) · SQL (DuckDB) · Jupyter · Power BI (PBIP / TMDL)
**Dataset:** [UCI Statlog (German Credit Data)](https://archive.ics.uci.edu/dataset/144/statlog+german+credit+data) — 1,000 registros, variable objetivo `class` (1=Good / 2=Bad)

---

## Arquitectura del proyecto

| Capa | Notebook | Qué hace |
|---|---|---|
| **Bronze** | `notebooks/01_bronze_ingestion.ipynb` | Carga el dataset crudo sin modificarlo. Audita dimensiones, tipos, nulos y duplicados antes de limpiar nada. |
| **Silver** | `notebooks/02_silver.ipynb` | Decodifica los 13 códigos categóricos del UCI (A11, A34, etc.) a valores legibles, crea variables derivadas (`risk`, `risk_binary`, `age_group`), valida que no queden nulos. |
| **Gold** | `notebooks/03_gold_analysis.ipynb` | Responde 5 business questions con SQL puro (DuckDB) sobre el dataset limpio, cada una validada con una prueba de significancia estadística. |

```
data/
├── bronze/   → dataset crudo + snapshot sin modificar
├── silver/   → dataset limpio y decodificado (1000 × 23)
└── gold/     → 7 CSVs, uno por pregunta de negocio — input para el dashboard de Power BI
```

## Las 5 business questions (Fase Gold)

| # | Pregunta | Hallazgo principal | Prueba estadística |
|---|---|---|---|
| **Q1** | ¿Qué propósitos de crédito concentran la mayor tasa de incumplimiento? | `education` tiene la tasa más alta (44.0%) | Chi-cuadrado, p=0.0001 |
| **Q2** | ¿Cómo varían monto y duración del crédito por nivel de riesgo? | La duración es el predictor más fuerte, con un patrón monótono creciente pero escalonado, no lineal (21.17% hasta 12 meses → 29.68% de 13 a 24 meses → 44.35% más de 24 meses); 24 meses es el umbral accionable donde el riesgo se dispara. El monto tiene un patrón en U, tampoco lineal | t-test + Mann-Whitney U (robustez ante outliers) |
| **Q3** | ¿Qué grupos de edad y empleo presentan mayor riesgo? | La edad es el único eje demográfico con poder predictivo real (p=0.0002); el empleo no mostró asociación significativa (p=0.5966) | Chi-cuadrado |
| **Q4** | ¿Qué perfil de cuentas bancarias caracteriza al cliente de mayor riesgo? | Poco ahorro (`< 100 DM`) + cuenta corriente en negativo = 52.05% de default (n=219) | Chi-cuadrado (univariado y combinado) |
| **Q5** | ¿Qué combinación de factores describe al cliente de mayor riesgo? | 26-35 años, empleado calificado, crédito para auto nuevo, ahorro < 100 DM → 50% de default (n=28) | Prueba binomial exacta contra el baseline del portafolio |

## Hallazgos clave

- El 44.0% de los créditos con propósito "educación" resultaron en default (chi-cuadrado, p=0.0001). Es la categoría con mayor tasa de incumplimiento del dataset y amerita un criterio de aprobación más estricto que el resto de propósitos.
- La tasa de default aumenta de forma monótona con la duración del crédito: 21.17% hasta 12 meses, 29.68% entre 13 y 24 meses, 44.35% por encima de 24 meses. Los 24 meses funcionan como umbral de corte para ajustar condiciones o exigir garantías adicionales.
- La edad es la única variable demográfica con asociación estadísticamente significativa al riesgo (p=0.0002); el empleo no la tiene (p=0.5966). Los modelos de segmentación deberían ponderar edad y descartar empleo como variable predictiva.
- La combinación de ahorro inferior a 100 DM y cuenta corriente en negativo eleva el default a 52.05% (n=219). Es el patrón de cuentas con mayor señal de riesgo identificado en el análisis y debería activar revisión manual obligatoria.
- El segmento de mayor riesgo compuesto (26-35 años, empleado calificado, crédito para auto nuevo, ahorro <100 DM) registra 50% de default (n=28). El tamaño de muestra es reducido, por lo que se reporta como hallazgo exploratorio, no como resultado estadísticamente robusto.

## Recomendaciones de negocio

- Los créditos con propósito "educación" concentran la tasa de default más alta del portafolio (44.0%). Se recomienda aplicar un criterio de aprobación más riguroso (verificación de ingresos, codeudor o respaldo adicional) específico para este propósito, en lugar del mismo umbral que al resto.
- Los créditos a más de 24 meses de duración, sumados al perfil compuesto de mayor riesgo (26-35 años, empleado calificado, auto nuevo, ahorro <100 DM), deberían exigir garantías adicionales o condiciones de aprobación más estrictas: son los dos factores con la asociación más fuerte al default detectados en el análisis.
- La edad es la única variable demográfica con poder predictivo significativo (p=0.0002). El grupo 18-25 es el único que se distingue estadísticamente, con 42.1% de default frente a 29.6% (26-35), 23.7% (36-50) y 27.4% (51+). Se recomienda aplicar un criterio de aprobación más conservador para el segmento 18-25, mientras que el grupo 36-50, con la menor tasa de default del portafolio, puede acceder a condiciones preferenciales.
- La combinación de ahorro inferior a 100 DM y cuenta corriente en negativo es la señal de perfil de cuentas con mayor asociación al default (52.05%, n=219). Se recomienda que esta combinación dispare una alerta automática en el proceso de scoring para revisión manual obligatoria antes de aprobar.

## Limitaciones del análisis

- El dataset corresponde a un contexto crediticio alemán de los años 90 (UCI Statlog German Credit Data). Los patrones de riesgo identificados reflejan ese mercado y esa época, por lo que no deben extrapolarse directamente al mercado crediticio costarricense actual sin validación contra datos locales.
- El análisis es descriptivo y de asociación estadística (chi-cuadrado, t-test, Mann-Whitney, prueba binomial), no causal. Que una variable muestre asociación significativa con el default (propósito, duración, edad, perfil de cuentas) no implica que modificarla reduzca el riesgo; solo indica correlación dentro del dataset histórico.
- El dataset no incluye ingreso del solicitante, historial de pagos detallado ni score crediticio externo (bureau score). Son variables típicamente centrales en un modelo de riesgo real, y su ausencia limita la capacidad del análisis para capturar la verdadera capacidad de pago del cliente.
- El proyecto es una segmentación descriptiva basada en pruebas de significancia estadística, no un modelo predictivo entrenado y validado (sin train/test split, sin métricas como AUC o precision/recall). No debería usarse para decisiones automatizadas de aprobación o rechazo sin un modelo predictivo formal.

## Disciplina metodológica aplicada

- **Verificación de tamaño de muestra** antes de interpretar cualquier tasa — se descartan o marcan como orientativas las combinaciones con n insuficiente (n<30 como estándar del proyecto; n<15 explícitamente señalado como no confiable en Q5).
- **Pruebas de significancia** antes de convertir cualquier patrón descriptivo en recomendación de negocio (chi-cuadrado, t-test, Mann-Whitney U, prueba binomial exacta según el tipo de variable).
- **Separación explícita** entre lo que pide cada tarea y el análisis adicional que la enriquece (ej. exposición monetaria en Q1, bandas de duración en Q2).

### Limitaciones conocidas

- No se aplicó corrección de comparaciones múltiples (Bonferroni) a los chi-cuadrados corridos sobre el mismo dataset en Q1/Q3/Q4 — con solo 3 pruebas por bloque y p-values muy por debajo de 0.05, esto no cambia ninguna conclusión, pero correspondería en un contexto con más variables.
- El hallazgo principal de Q5 (p=0.0208) es el resultado de buscar el máximo entre 53 combinaciones posibles; bajo una corrección de Bonferroni estricta (0.05/53 ≈ 0.00094) no sobrevive. Se presenta como el perfil más prometedor para investigar, respaldado por evidencia convergente de Q1 y Q4 — no como una conclusión confirmada al 95% de confianza sin matices.

## Cómo correr el proyecto

```bash
pip install -r requirements.txt
jupyter notebook
```

Correr los notebooks en orden: `01_bronze_ingestion.ipynb` → `02_silver.ipynb` → `03_gold_analysis.ipynb`.

## Dashboard

Tres páginas en Power BI.

![Executive Overview](images/dashboard_page1_executive_overview.png)

![Risk Factor Analysis](images/dashboard_page2_risk_factor_analysis.png)

![High Risk Client Profiles](images/dashboard_page3_high_risk_profiles.png)

## Posibles siguientes pasos

- Validar estos patrones contra datos crediticios costarricenses reales antes de usarlos para decisiones de negocio.
- Entrenar un modelo predictivo supervisado (ej. un scorecard de crédito con regresión logística) con train/test split y métricas de performance como AUC o KS, en vez de depender solo de pruebas de significancia.
- Sumar ingreso, historial de pagos y score crediticio externo (buró) para capturar mejor la capacidad de pago real del cliente.
