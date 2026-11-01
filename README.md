# Análisis de Riesgo Crediticio — Portfolio Data Analyst Jr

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
| **Q2** | ¿Cómo varían monto y duración del crédito por nivel de riesgo? | La duración es el predictor más fuerte y lineal (21.17% → 29.68% → 44.35% por banda); el monto tiene un patrón en U, no lineal | t-test + Mann-Whitney U (robustez ante outliers) |
| **Q3** | ¿Qué grupos de edad y empleo presentan mayor riesgo? | La edad es el único eje demográfico con poder predictivo real (p=0.0002); el empleo no mostró asociación significativa (p=0.5966) | Chi-cuadrado |
| **Q4** | ¿Qué perfil de cuentas bancarias caracteriza al cliente de mayor riesgo? | Poco ahorro (`< 100 DM`) + cuenta corriente en negativo = 52.05% de default (n=219) | Chi-cuadrado (univariado y combinado) |
| **Q5** | ¿Qué combinación de factores describe al cliente de mayor riesgo? | 26-35 años, empleado calificado, crédito para auto nuevo, ahorro < 100 DM → 50% de default (n=28) | Prueba binomial exacta contra el baseline del portafolio |

## Por qué este proyecto no usa Machine Learning

La ausencia de modelos predictivos (Random Forest, Gradient Boosting, etc.) es una decisión de alcance, no una limitación de tiempo o de skill. Este proyecto está diseñado para demostrar las competencias que un **Data Analyst Jr** aporta en un equipo de riesgo crediticio — SQL analítico, segmentación, pruebas de significancia y comunicación ejecutiva — no las de un Data Scientist.

Un gerente de riesgo de crédito en un banco no necesita que un analista Jr le entregue un modelo de ML sin supervisión; necesita SQL confiable, KPIs correctos y un dashboard que no induzca a error. Ese es el problema real que este proyecto resuelve, y es también la razón detrás de cada corrección documentada en este repo (medidas DAX recalculadas sobre la tabla base en vez de sobre agregados, validación de nulos silenciosos tras `pd.cut`, umbral de `HAVING` ajustado para evitar resultados vacíos): cada una existe porque un número incorrecto en un dashboard de riesgo es un error costoso, no un detalle cosmético.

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

## Dashboard (Fase 07)

Tres páginas en Power BI, construidas sobre el dataset Silver y validadas contra las tablas Gold. El proyecto está en formato PBIP (TMDL + PBIR), así que el modelo y el reporte viven como archivos de texto versionables.

![Executive Overview](images/dashboard_page1_executive_overview.png)

![Risk Factor Analysis](images/dashboard_page2_risk_factor_analysis.png)

![High Risk Client Profiles](images/dashboard_page3_high_risk_profiles.png)

## Próximos pasos

- **Fase 08-09** — Comunicación de insights y publicación final en GitHub/LinkedIn.
