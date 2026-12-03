# Indicadores de mantenimiento de una línea de embotellado (Python)

**Herramientas:** Python, pandas, NumPy, matplotlib

> La versión mantenida, con pruebas automáticas (pytest) e integración continua, está en su propio repositorio: **[MiguelGarcia007/indicadores-mantenimiento-python](https://github.com/MiguelGarcia007/indicadores-mantenimiento-python)**.

Herramienta que calcula los indicadores que usa un área de mantenimiento y producción para decidir **dónde actuar primero**:
- **OEE** con sus tres factores: disponibilidad, rendimiento y calidad.
- **MTBF y MTTR** por equipo.
- **Pareto de fallas.**

Se inspira en la línea de embotellado donde hice mis prácticas: llenadora, tapadora, etiquetadora, transportador y paletizadora.

> ⚠️ **Los datos son simulados.** `generar_datos.py` crea 30 días de operación ficticia (3 turnos al día) con frecuencias de falla y tiempos de reparación supuestos. No son datos de ninguna empresa. El análisis funciona igual con datos reales en el mismo formato CSV.

## Cómo funciona
```
generar_datos.py  ->  datos/paradas.csv, datos/produccion.csv
indicadores.py    ->  resultados/*.png, resumen.md, mtbf_mttr.csv, pareto_fallas.csv
```

**Simulación:**
- Los 5 equipos trabajan **en serie**: si uno falla, se detiene toda la línea.
- Las fallas siguen un **proceso de Poisson** según la tasa de cada equipo.
- Las reparaciones tienen una **distribución lognormal**: muchas cortas y pocas largas.
- Las paradas planificadas son limpieza CIP, cambio de formato y mantenimiento preventivo. Se descuentan del tiempo planificado.
- Las microparadas, la menor velocidad y el rechazo de botellas afectan al rendimiento y a la calidad.

**Fórmulas:**
| Indicador | Fórmula |
|---|---|
| Disponibilidad | tiempo en marcha / tiempo planificado |
| Rendimiento | botellas producidas / (tiempo en marcha × velocidad ideal) |
| Calidad | botellas buenas / botellas producidas |
| **OEE** | Disponibilidad × Rendimiento × Calidad |
| **MTBF** | horas de operación / número de fallas |
| **MTTR** | minutos de reparación / número de fallas |

## Resultados (datos simulados)
| | Disponibilidad | Rendimiento | Calidad | **OEE** |
|---|---|---|---|---|
| Línea, 30 días | 94,3 % | 84,9 % | 98,2 % | **78,6 %** |

![OEE diario](resultados/oee_diario.png)

![Pareto de fallas](resultados/pareto_fallas.png)

![MTBF y MTTR](resultados/mtbf_mttr.png)

![Factores por turno](resultados/factores_por_turno.png)

### Lectura de los resultados
- El OEE (78,6 %) está debajo del 85 % de "clase mundial". **La mayor pérdida está en el rendimiento** (microparadas y velocidad reducida), no en las averías. Mejorar la velocidad da más que reducir fallas.
- La **etiquetadora** es el equipo que más falla (MTBF de 20 h), aunque sus reparaciones son rápidas. Conviene un preventivo enfocado: limpieza de sensores y revisión de la tensión del rollo.
- La **paletizadora** falla poco, pero cada parada dura más (MTTR de 37 min) y su sensor de presencia es la causa n.º 1 del Pareto. Ayudarían repuestos a mano y un procedimiento de diagnóstico.
- El **turno C** (nocturno) tiene el menor OEE por su menor rendimiento.

El detalle completo está en [`resultados/resumen.md`](resultados/resumen.md).

## Cómo ejecutarlo
```bash
pip install -r requirements.txt
python generar_datos.py     # crea los CSV de la carpeta datos/
python indicadores.py       # calcula indicadores, gráficas y resumen
```
Para analizar datos reales, reemplaza los CSV de `datos/` con las mismas columnas y ejecuta solo `indicadores.py`.

## Qué practiqué
- Indicadores de mantenimiento (OEE, MTBF, MTTR) y análisis de Pareto.
- Simulación con distribuciones de probabilidad (Poisson y lognormal) en NumPy.
- Análisis de datos con pandas (agrupaciones por día, turno, equipo y causa) y gráficas con matplotlib.
