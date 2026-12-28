# Control documental: calidad del dato en proyectos de energía

[Read in English](README.md) · **Español**

Proyecto de portfolio con **datos sintéticos**: 20.176 documentos de 6 proyectos (solares y eólicos) en los que se inyectaron errores documentales conocidos, 19 reglas SQL para detectarlos y un dashboard en Power BI que mide cuánto acierta cada regla y dónde se concentran los errores.

**Versión web:** [Presentación del proyecto](https://dataaistrategy.github.io/document-control-analytics/) · [Diccionario de datos](https://dataaistrategy.github.io/document-control-analytics/diccionario.html) (ambas en español e inglés)

<img src="powerbi/dashboard_01_resumen.png" alt="Resumen del dashboard" width="100%">

## Por qué este proyecto

En un proyecto de ingeniería y construcción de plantas de energía, el control documental suele fallar por motivos recurrentes: metadatos vacíos o fuera de catálogo, códigos que no siguen la convención, revisiones mal gestionadas, correspondencia registrada como documento y listas de distribución desactualizadas. Cada fallo se traduce en búsquedas inútiles, retrabajo y problemas en auditorías.

Parto de más de diez años de experiencia en gestión documental y quería comprobar, con datos, dos preguntas:

1. ¿Se pueden detectar estos errores con reglas simples en SQL, y con qué fiabilidad?
2. ¿Dónde se concentran: en un proyecto, en una disciplina, o en la organización que emite el documento?

Como no se deben publicar datos reales de proyectos, generé un dataset sintético en el que **conozco la respuesta correcta** de antemano. Eso permite medir las reglas con precisión y exhaustividad, algo imposible con datos reales sin etiquetar.

## Los datos

El dataset lo genera un notebook de Python (semilla fija, reproducible) y simula 6 proyectos: 3 solares (PSF01–03) y 3 eólicos (PEO01–03). Fecha de corte: 10/12/2026.

| Tabla | Filas |
|---|---:|
| Proyectos | 6 |
| Organizaciones | 9 |
| Usuarios | 46 |
| Documentos | 20.176 |
| Revisiones | 17.426 |
| Transmittals | 2.073 |
| Documentos incluidos en transmittals | 16.436 |
| Accesos | 949 |
| Errores inyectados (tabla de verdad) | 6.033 |

Las organizaciones son un promotor (PRO), una ingeniería (ING), dos EPC (EPC1, EPC2) y cinco subcontratas (SUB1–SUB5). Todos los nombres de empresa son ficticios.

### Convención de nomenclatura

Código híbrido, **inspirado en ISO 19650 y adaptado a proyectos de energía** (no se declara conforme a la norma):

```
PROYECTO-ORIGINADOR-ZONA-DISCIPLINA-TIPO-NÚMERO
Ejemplo: PSF01-ING-SES-E-DR-0012
```

Expresión regular de validación:

```
^(PSF|PEO)\d{2}-(PRO|ING|EPC\d|SUB\d)-(GEN|PRQ|SES|LAT)-[CEMIASG]-(DR|MD|SP|CA|RP|PR|SH|MI|CE)-\d{4}$
```

Siete disciplinas: C (civil), E (eléctrica), M (mecánica), I (instrumentación y control), A (medio ambiente), S (seguridad y salud) y G (general / gestión de proyecto). El estado de emisión (IFR, IFA, IFC, ASB) y la revisión **no** forman parte del código: son metadatos aparte. Detalle completo en [`docs/convencion_nomenclatura.md`](docs/convencion_nomenclatura.md).

## Los 7 tipos de error

| # | Tipo de error | Errores inyectados |
|---|---|---:|
| 1 | Metadatos incompletos o inconsistentes | 1.585 |
| 2 | Incumplimiento de la convención de nomenclatura | 1.632 |
| 3 | Control de revisiones deficiente | 833 |
| 4 | Confusión entre registro y correspondencia | 486 |
| 5 | Flujos de revisión mal configurados | 1.340 |
| 6 | Permisos y listas de distribución incorrectos | 157 |
| 7 | Falta de gobierno y formación | *no se inyecta* |

El tipo 7 no es un error aparte: **emerge** de que cada organización tiene una tasa de error base distinta (parámetro de la simulación, oculto al análisis). La subcontrata SUB5 es la peor, y así se observa en el dashboard.

Cada error inyectado queda registrado en una **tabla de verdad** (`verdad.verdad_errores`). Las reglas no la consultan al detectar; solo se usa después, para evaluarlas.

## Cómo funciona

```
Notebook Python  →  CSV (data/)  →  PostgreSQL  →  Reglas SQL R01–R19  →  Power BI
 (generador)                      (control_documental / verdad)        (cuatro páginas)
```

- **Python** (pandas, numpy, faker): genera primero un dataset limpio y después inyecta los errores, registrándolos en la tabla de verdad.
- **PostgreSQL**: dos esquemas, `control_documental` (los datos) y `verdad` (los errores reales). Todas las tablas y columnas están descritas en el diccionario de datos: [versión web](https://dataaistrategy.github.io/document-control-analytics/diccionario.html) (español e inglés) y [archivo Markdown](docs/diccionario_datos.md).
- **SQL**: perfilado, 19 reglas de calidad (R01–R19), una vista con una fila por documento y una tabla con la evaluación de cada regla.
- **Power BI**: modelo en modo importación, tema propio y cuatro páginas.

### Estructura del repositorio

```
document-control-analytics/
├── README.md
├── README.es.md
├── LICENSE
├── requirements.txt
├── docs/
│   ├── convencion_nomenclatura.md
│   ├── diccionario_datos.md
│   ├── index.html             # web del proyecto (GitHub Pages)
│   └── diccionario.html       # web del diccionario de datos (GitHub Pages)
├── notebooks/
│   └── 01_generador_dataset.ipynb
├── data/                      # solo se versionan los sample_*.csv
├── sql/
│   ├── 01_esquema.sql
│   ├── 02_perfilado.sql
│   ├── 03_reglas_calidad.sql
│   ├── 04_resumen_calidad.sql
│   ├── 05_vista_documento_calidad.sql
│   └── 06_vista_originador.sql
└── powerbi/
    ├── calidad_documental.pbix
    ├── tema_calidad.json
    └── dashboard_0X_*.png
```

## Resultados

### Las reglas frente a la tabla de verdad

**Precisión**: de lo que marca la regla, qué parte es error real. **Exhaustividad**: de los errores reales, qué parte encuentra la regla.

- **16 de las 19 reglas** alcanzan 100 % de precisión y 100 % de exhaustividad. Media por regla: 99 % de precisión y 96 % de exhaustividad.
- **R04** (disciplina del código incoherente con los metadatos): 100 % de precisión y 96 % de exhaustividad (321 de 333 casos). No puede evaluar los 12 casos en que la disciplina de los metadatos está vacía o fuera de catálogo, que sí detectan R01 y R02.
- **R10** (respuesta fuera de plazo, más de 30 días): 83 % de precisión y 96 % de exhaustividad (284 aciertos, 57 falsos positivos y 12 errores no detectados). El umbral es un compromiso entre ambas métricas:

| Umbral (días) | Aciertos | Falsos positivos | Precisión | Exhaustividad |
|---:|---:|---:|---:|---:|
| 25 | 296 | 230 | 56 % | 100 % |
| 30 | 284 | 57 | 83 % | 96 % |
| 35 | 226 | 14 | 94 % | 76 % |
| 40 | 176 | 2 | 99 % | 59 % |
| 45 | 130 | 0 | 100 % | 44 % |

- **R19** (acceso ausente): 100 % de precisión, pero solo **35 % de exhaustividad** (7 de 20): únicamente detecta el caso de las subcontratas.
- **R07** (salto en la secuencia de revisiones) detecta 62 de los 126 casos; junto con R07b detecta los 126.

### Dónde se concentran los errores

Un documento cuenta como "con error" si incumple al menos una de las reglas R01, R02, R03, R04, R12 o R13: **3.458 de 20.176 (17 %)**.

| Corte | Rango de documentos con error |
|---|---|
| Por organización | 5 % (PRO) a **50 % (SUB5)** |
| Por proyecto | 14 % a 18 % |
| Por disciplina (códigos válidos) | 7 % a 20 % |

El resto de subcontratas están entre el 16 % y el 22 %; las EPC, entre el 10 % y el 12 %; la ingeniería, en el 8 %. **La organización explica los errores mucho más que el proyecto o la disciplina.**

Además, la columna `disciplina` tiene más de diez grafías distintas (civ, CIVIL, ELEC, electrica, gestion, SYS…) para solo siete códigos válidos: un ejemplo claro de normalización de catálogo pendiente.

### Revisiones y plazos

- 17.426 revisiones, con un ciclo medio de **10,9 días**. El **17 %** de las revisiones respondidas supera el plazo de 15 días.
- El porcentaje fuera de plazo varía poco entre organizaciones (15 % a 21 %, con Montajes Rápidos Levante a la cabeza) y entre estados de emisión (14 % a 17 %): los retrasos no dependen tanto de quién emite como los errores de calidad.

### El dashboard

El informe de Power BI tiene cuatro páginas. Cada una responde a una pregunta distinta.

**1. Resumen.** ¿Cómo está la calidad documental en conjunto? Muestra los totales (documentos, revisiones, pendientes, % fuera de plazo), qué organizaciones tienen más documentos con error y qué reglas no llegan al 100 %.

<img src="powerbi/dashboard_01_resumen.png" alt="Resumen" width="100%">

**2. Calidad por organización y proyecto.** ¿Dónde se concentran los errores? Permite filtrar por proyecto, organización, disciplina y tecnología, y ver cuántos documentos incumplen cada regla.

<img src="powerbi/dashboard_02_calidad.png" alt="Calidad por organización y proyecto" width="100%">

**3. Revisiones y plazos.** ¿Se responde a tiempo? Muestra la distribución de días de ciclo de revisión, el porcentaje fuera de plazo (más de 15 días) por organización, su evolución mensual y el cumplimiento según el estado de emisión.

<img src="powerbi/dashboard_03_revisiones.png" alt="Revisiones y plazos" width="100%">

**4. Reglas y metodología.** ¿Qué tan bien detecta cada regla los errores? Compara lo que detecta cada regla SQL con la tabla de verdad, mediante precisión (de lo que marca, cuánto es error real) y exhaustividad (de los errores reales, cuántos encuentra), y recoge los límites conocidos.

<img src="powerbi/dashboard_04_reglas.png" alt="Reglas y metodología" width="100%">

## Limitaciones

- **Los datos son sintéticos.** Las tasas de error por organización son parámetros de la simulación; no son conclusiones sobre ninguna empresa real. La precisión y la exhaustividad medidas valen para este dataset y no se pueden extrapolar sin más a datos reales.
- **R10**: el umbral de 30 días es una decisión de compromiso (ver tabla).
- **R19** solo cubre accesos ausentes de subcontratas, y la tabla de accesos es pequeña (949 registros), por lo que sus métricas son poco estables.
- **348 revisiones no tienen plazo definido** (regla R08) y se miden contra el umbral fijo de 15 días. El porcentaje fuera de plazo se calcula solo sobre las revisiones respondidas (unas 900 siguen sin respuesta).
- Los últimos meses del gráfico mensual están incompletos por la fecha de corte, y los primeros tienen muy pocas revisiones.
- El indicador de calidad por documento (3.458) cuenta cada documento una vez, aunque incumpla varias reglas; las tablas por regla cuentan casos, por lo que no se pueden sumar.

### Lo que aprendí

- **Validar siempre contra una verdad conocida.** Evaluar cada regla con precisión y exhaustividad deja ver dónde fallan (R04, R10 y R19), cosa que un simple recuento de errores no muestra.
- **Cuidado con los NULL en SQL.** Una de las reglas devolvía NULL cuando faltaba la disciplina, y al sumar los indicadores de la vista se descartaban filas: 3.287 documentos con error en SQL frente a los 3.458 correctos en Power BI. Se resolvió con `COALESCE`.
- **Los umbrales son decisiones**, no detalles: conviene mostrarlos con su curva de compromiso.

### Siguientes pasos

1. **Ejemplos por regla.** Para cada regla de R01 a R19, un documento de ejemplo que la incumple y la explicación de por qué, apoyándose en el diccionario de datos.
2. **Escalar a 100.000 documentos.** Con el modelo y las reglas ya documentados, regenerar el dataset con un tamaño cinco veces mayor, crear índices en PostgreSQL y comparar los tiempos de consulta antes y después.

## Cómo reproducirlo

**Requisitos:** Python 3 (Anaconda sirve), PostgreSQL con pgAdmin (probado con la versión 18) y Power BI Desktop (Windows).

1. Clona el repositorio e instala las dependencias: `pip install -r requirements.txt`.
2. En PostgreSQL, crea la base de datos `document_control` y un usuario `docontrol` con tu propia contraseña. **La contraseña no se guarda en el repositorio.**
3. Ejecuta `sql/01_esquema.sql` para crear los esquemas `control_documental` y `verdad` y sus tablas.
4. Abre `notebooks/01_generador_dataset.ipynb` y ejecútalo entero. Genera los CSV en `data/` y los carga en PostgreSQL (pide la contraseña con `getpass`). La semilla es fija (`SEED = 42`), así que el resultado es reproducible.
5. Ejecuta en orden los scripts `sql/02_…` a `sql/06_…`.
6. Abre `powerbi/calidad_documental.pbix`, ajusta el origen de datos (servidor `localhost`, base `document_control`, usuario `docontrol`, autenticación básica, sin cifrado en local) y actualiza.

En `data/` solo se versionan unos archivos `sample_*.csv`; los CSV completos se regeneran con el notebook.

## Licencia

MIT. Consulta el archivo [`LICENSE`](LICENSE).

---

**Autora:** Lina Manjarrés Usaquén · [www.linkedin.com/in/dataaistrategy](https://www.linkedin.com/in/dataaistrategy) · [lmanjaus@outlook.es](mailto:lmanjaus@outlook.es)
