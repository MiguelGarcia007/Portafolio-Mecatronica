# Regulador difuso para el electroaccionamiento de un robot manipulador

**Proyecto de curso:** Sistemas de Control Inteligente, UUNiT (Ufa, Rusia), 2026
**Herramientas:** MATLAB, Simulink, Fuzzy Logic Toolbox, Simulink Design Optimization (Response Optimizer)

## Objetivo
Diseñar el control de posición del accionamiento eléctrico de un robot manipulador con estas metas:
- Sobreimpulso **≤ 10 %**
- Tiempo de subida **≤ 0,3 s**
- Tiempo de establecimiento **≤ 0,7 s**

El sistema se probó con un par de carga de **0 a 100 N·m** y una referencia de **90°**.

## Qué hice
1. **Modelé en Simulink** el accionamiento electromecánico (variante 19): convertidor ángulo-tensión, amplificador de tiristores, motor eléctrico y realimentaciones.
2. **Optimicé el corrector lineal** (parámetros *k* y *T*) con *Response Optimizer*, para cumplir las restricciones de la respuesta al escalón.
3. **Sinteticé un regulador difuso tipo Mamdani** que reemplaza al corrector lineal:
   - Entradas: el error y su derivada.
   - 7 funciones de pertenencia triangulares (NB…PB) por variable.
   - **49 reglas**. El código está en [`fuzzy_controller.m`](fuzzy_controller.m).
4. **Comparé los dos reguladores** con distintas cargas.

## Resultados
| Indicador | Corrector lineal | Regulador difuso | Requisito |
|---|---|---|---|
| Sobreimpulso | 10 % | **0 %** | ≤ 10 % |
| Tiempo de subida | **0,18 s** | 0,25 s | ≤ 0,3 s |
| Tiempo de establecimiento | 0,608 s | **0,55 s** | ≤ 0,7 s |
| Error estático (0 N·m) | 0,056 | **0,02** | — |
| Error estático (100 N·m) | 0,091 | **0,02** | — |

**Conclusión:** el regulador difuso es mejor con carga variable. Tiene menos sobreimpulso, se estabiliza antes, no oscila y su error estático es menor. Su único punto más débil es un tiempo de subida 0,07 s mayor, que igual cumple el requisito.

<p align="center">
  <img src="imagenes/fig11.png" width="90%" alt="Esquema en Simulink con el regulador difuso"><br>
  <em>Esquema en Simulink con el regulador difuso</em>
</p>
<p align="center">
  <img src="imagenes/fig23.png" width="90%" alt="Respuesta de posición con el regulador difuso"><br>
  <em>Respuesta de posición a la referencia de 90° con el regulador difuso</em>
</p>

## Archivos
- [`informe.pdf`](informe.pdf): memoria completa (en ruso).
- [`informe.docx`](informe.docx): versión editable.
- [`fuzzy_controller.m`](fuzzy_controller.m): script que genera el sistema difuso (`.fis`).
- [`imagenes/`](imagenes/): todas las figuras del informe.
