# Diccionario de datos

Describe las tablas del esquema `control_documental` (datos de análisis) y la tabla `verdad.verdad_errores` (clave de respuestas), tal como se crean en `sql/01_esquema.sql`, y las tablas y vistas derivadas de `sql/04` a `sql/06`.

Todos los datos son **sintéticos**. Los campos de negocio no tienen claves foráneas ni restricciones, a propósito: los errores (metadatos vacíos, códigos mal formados, referencias rotas...) tienen que poder cargarse para detectarlos después con las reglas SQL.

## Esquemas

| Esquema | Contenido |
|---|---|
| `control_documental` | Los datos que se analizan, con errores incluidos. |
| `verdad` | La tabla de verdad con los errores inyectados. Está separada para que las reglas no la usen al detectar; solo se emplea para evaluarlas. |

## Resumen de tablas

| Tabla | Qué representa | Filas |
|---|---|---|
| `proyectos` | Parques solares y eólicos | 6 |
| `organizaciones` | Promotor, ingeniería, EPC y subcontratas | 9 |
| `usuarios` | Personas que trabajan con la documentación | 46 |
| `disciplinas`, `tipos_documento`, `zonas`, `estados` | Catálogos de códigos | pequeñas |
| `documentos` | Un registro por documento | 20.176 |
| `revisiones` | Cada revisión emitida de un documento | 17.426 |
| `transmittals` | Envíos formales de documentos entre organizaciones | 2.073 |
| `transmittal_documentos` | Qué revisiones viajan en cada transmittal | 16.436 |
| `accesos` | Permisos de usuarios sobre proyectos y disciplinas | 949 |
| `verdad.verdad_errores` | Errores inyectados al generar los datos | 6.033 |

## Catálogos

Cada catálogo tiene dos columnas: el código y su nombre.

**`disciplinas`** (`cod_disciplina`, `nombre`)

| Código | Nombre |
|---|---|
| A | Medio ambiente |
| C | Civil |
| E | Eléctrica |
| G | General / Gestión de proyecto |
| I | Instrumentación y control |
| M | Mecánica |
| S | Seguridad y salud |

**`tipos_documento`** (`cod_tipo`, `nombre`)

| Código | Nombre |
|---|---|
| CA | Cálculo |
| CE | Certificado |
| DR | Plano |
| MD | Memoria descriptiva |
| MI | Acta |
| PR | Procedimiento |
| RP | Informe |
| SH | Listado |
| SP | Especificación técnica |

**`zonas`** (`cod_zona`, `nombre`)

| Código | Nombre |
|---|---|
| GEN | General |
| LAT | Línea de evacuación |
| PRQ | Parque (campo solar / aerogeneradores) |
| SES | Subestación |

**`estados`** (`cod_estado`, `nombre`)

| Código | Nombre |
|---|---|
| ASB | As-built |
| IFA | Emitido para aprobación |
| IFC | Emitido para construcción |
| IFR | Emitido para revisión |

## `proyectos`

| Columna | Tipo | Significado |
|---|---|---|
| `id_proyecto` | texto (PK) | Código del proyecto: `PSF01`–`PSF03` (solares) y `PEO01`–`PEO03` (eólicos). |
| `nombre` | texto | Nombre del proyecto. |
| `tecnologia` | texto | Tecnología de generación (solar o eólica). |
| `mw` | entero | Potencia del proyecto, en MW. |
| `fecha_inicio` | fecha | Inicio del proyecto. |
| `fecha_fin_prevista` | fecha | Fin previsto del proyecto. |

## `organizaciones`

| Columna | Tipo | Significado |
|---|---|---|
| `id_org` | texto (PK) | Código de la organización: `PRO` (promotor), `ING` (ingeniería), `EPC1`, `EPC2` y `SUB1`–`SUB5` (subcontratas). Es el valor que aparece como originador en el código del documento. |
| `nombre` | texto | Nombre de la organización (ficticio). |
| `rol` | texto | Tipo de organización: `Promotor`, `Ingeniería`, `EPC` o `Subcontrata`. |

Organizaciones del dataset (todos los nombres son ficticios):

| `id_org` | Nombre | `rol` |
|---|---|---|
| PRO | Energías Atlántica | Promotor |
| ING | Ingeniería Aurora | Ingeniería |
| EPC1 | Construcciones Meridiano | EPC |
| EPC2 | Obras y Montajes Cierzo | EPC |
| SUB1 | Montajes Eléctricos Ribera | Subcontrata |
| SUB2 | Cimentaciones del Norte | Subcontrata |
| SUB3 | Estructuras Solares Iberia | Subcontrata |
| SUB4 | Servicios Ambientales Sotavento | Subcontrata |
| SUB5 | Montajes Rápidos Levante | Subcontrata |

## `usuarios`

| Columna | Tipo | Significado |
|---|---|---|
| `id_usuario` | texto (PK) | Identificador del usuario. |
| `nombre` | texto | Nombre del usuario (ficticio). |
| `id_org` | texto | Organización a la que pertenece. Referencia a `organizaciones.id_org`. |
| `rol` | texto | Puesto del usuario: `Document Controller`, `Ingeniero`, `Project Manager`, `Revisor técnico` o `Técnico de obra`. |
| `fecha_alta` | fecha | Fecha en que se dio de alta. |
| `fecha_baja` | fecha | Fecha de baja. Vacía si sigue activo. |

## `documentos`

| Columna | Tipo | Significado |
|---|---|---|
| `id_documento` | texto (PK) | Identificador interno del documento. |
| `codigo` | texto | Código según la convención de nomenclatura: `PROYECTO-ORIGINADOR-ZONA-DISCIPLINA-TIPO-NÚMERO`, por ejemplo `PSF01-ING-SES-E-DR-0012`. Puede venir mal formado. |
| `titulo` | texto | Título del documento. |
| `id_proyecto` | texto | Proyecto al que pertenece. Referencia a `proyectos.id_proyecto`. |
| `originador` | texto | Organización que emite el documento. Referencia a `organizaciones.id_org`. |
| `zona` | texto | Zona de la instalación, según el catálogo `zonas`. |
| `disciplina` | texto | Disciplina. Valores válidos en `disciplinas`; la columna contiene además variantes sucias que las reglas detectan. |
| `tipo` | texto | Tipo de documento, según `tipos_documento`. |
| `responsable` | texto | Persona responsable del documento. |
| `fecha_prevista` | fecha | Fecha prevista de emisión. |
| `canal_registro` | texto | Canal por el que llegó el documento: `Sistema documental` (el previsto) o `Correspondencia` (llegó por correspondencia, fuera del sistema; lo comprueba la regla R13). |

## `revisiones`

| Columna | Tipo | Significado |
|---|---|---|
| `id_revision` | texto (PK) | Identificador de la revisión. |
| `id_documento` | texto | Documento al que pertenece. Referencia a `documentos.id_documento`. |
| `num_orden` | entero | Orden de la revisión dentro del documento (1, 2, 3...). |
| `revision` | texto | Etiqueta de la revisión (A, B, 0, 1...). |
| `estado` | texto | Estado de emisión: IFR, IFA, IFC o ASB. |
| `fecha_emision` | fecha | Fecha en que se emitió. |
| `fecha_respuesta` | fecha | Fecha en que se respondió. Vacía si sigue sin respuesta. |
| `ciclo_dias` | numérico | Días entre emisión y respuesta. Vacío si no hay respuesta. |
| `plazo_dias` | numérico | Plazo de respuesta acordado, en días. Puede venir vacío. |
| `resultado` | texto | Resultado de la revisión: `Aprobado`, `Aprobado con comentarios`, `Rechazado` o `Pendiente` (sin resultado todavía). |
| `es_vigente` | booleano | Indica si es la revisión vigente del documento. |
| `revisor` | texto | Persona que revisó. |

## `transmittals`

| Columna | Tipo | Significado |
|---|---|---|
| `id_transmittal` | texto (PK) | Identificador del envío. |
| `id_proyecto` | texto | Proyecto del envío. Referencia a `proyectos.id_proyecto`. |
| `remitente` | texto | Quién envía. |
| `destinatario` | texto | Quién recibe. |
| `fecha_envio` | fecha | Fecha de envío. |
| `fecha_respuesta` | fecha | Fecha de respuesta. |
| `n_revisiones` | entero | Número de revisiones que declara contener el envío. |
| `tipo_envio` | texto | Tipo de envío: `Formal` o `Correspondencia`. |

## `transmittal_documentos`

Tabla puente entre transmittals y revisiones. No tiene clave primaria.

| Columna | Tipo | Significado |
|---|---|---|
| `id_transmittal` | texto | Transmittal. Referencia a `transmittals.id_transmittal`. |
| `id_revision` | texto | Revisión incluida. Referencia a `revisiones.id_revision`. |

## `accesos`

| Columna | Tipo | Significado |
|---|---|---|
| `id_acceso` | texto (PK) | Identificador del acceso. |
| `id_usuario` | texto | Usuario con el permiso. Referencia a `usuarios.id_usuario`. |
| `id_proyecto` | texto | Proyecto al que da acceso. Referencia a `proyectos.id_proyecto`. |
| `disciplina` | texto | Disciplina a la que da acceso. |
| `tipo_acceso` | texto | Nivel de permiso: `Lectura` o `Edición`. |
| `recibe_distribucion` | booleano | Si el usuario figura en la lista de distribución. |
| `fecha_concesion` | fecha | Fecha en que se concedió. |
| `fecha_retirada` | fecha | Fecha en que se retiró. Vacía si sigue activo. |

## `verdad.verdad_errores`

Clave de respuestas del generador. Cada fila es un error inyectado. Solo se usa para evaluar las reglas.

| Columna | Tipo | Significado |
|---|---|---|
| `tabla` | texto | Tabla donde se inyectó el error. |
| `id` | texto | Identificador del registro afectado dentro de esa tabla. |
| `error` | entero | Tipo de error: 1 metadatos, 2 nomenclatura, 3 revisiones, 4 registro frente a correspondencia, 5 flujos, 6 permisos y distribución. El tipo 7 (falta de gobierno y formación) no se inyecta: emerge de las tasas de error por organización. |
| `subtipo` | texto | Variante concreta dentro del tipo de error (ver tabla siguiente). |
| `detalle` | texto | Descripción del caso. Según el subtipo recoge el valor original antes de inyectar el error, el documento relacionado o el usuario y el proyecto afectados. Puede estar vacío. |

Subtipos por tipo de error. La columna "Casos" es el número de filas de `verdad_errores`.

| Error | Subtipo | Casos | Qué representa |
|---|---|---:|---|
| 1 | `metadato_vacio` | 587 | Metadato obligatorio vacío (R01). |
| 1 | `metadato_variante` | 998 | Metadato escrito con una variante fuera de catálogo (R02). |
| 2 | `campo_faltante` | 316 | Código al que le falta una parte (R03). |
| 2 | `disciplina_incoherente` | 333 | Disciplina del código distinta de la de los metadatos (R04). |
| 2 | `disciplina_inexistente` | 326 | Código de disciplina que no existe en el catálogo (R03). |
| 2 | `numero_sin_ceros` | 300 | Número sin los ceros a la izquierda, por ejemplo `12` en lugar de `0012` (R03). |
| 2 | `separador_erroneo` | 357 | Separador distinto del guion (R03). |
| 3 | `obsoleta_vigente` | 280 | Revisión obsoleta marcada como vigente (R06). |
| 3 | `revision_como_documento` | 176 | Revisión registrada como documento nuevo que duplica a otro (R12). |
| 3 | `salto_revision` | 126 | Salto en la secuencia de revisiones (R07, R07b). |
| 3 | `vigente_duplicada` | 251 | Más de una revisión vigente en el mismo documento (R05). |
| 4 | `correspondencia_sin_registro` | 356 | Documento enviado por correspondencia, sin transmittal (R13). |
| 4 | `tecnico_como_correspondencia` | 70 | Transmittal con documentos técnicos tratado como correspondencia (R15). |
| 4 | `transmittal_vacio` | 60 | Envío formal sin documentos (R14). |
| 5 | `aprobacion_por_email` | 334 | Aprobación sin respuesta registrada en el sistema (R11). |
| 5 | `plazo_vacio` | 348 | Plazo de respuesta sin definir (R08). |
| 5 | `respuesta_fuera_de_plazo` | 296 | Respuesta fuera de plazo (R10). |
| 5 | `sin_revisor` | 362 | Revisión sin revisor asignado (R09). |
| 6 | `acceso_ausente` | 20 | Usuario sin un acceso que debería tener (R19). |
| 6 | `acceso_tras_baja` | 52 | Usuario de baja con el acceso sin retirar (R16). |
| 6 | `disciplina_ajena` | 34 | Acceso a una disciplina que no corresponde a la organización (R18). |
| 6 | `distribucion_desactualizada` | 51 | Usuario de baja que sigue en la lista de distribución (R17). |

Notas sobre la correspondencia entre subtipos y reglas:

- **R06** (la revisión vigente no es la última) detecta 531 casos: los 280 de `obsoleta_vigente` y los 251 de `vigente_duplicada`. Esta última también la detecta R05 (251). En la tabla cada subtipo figura con una sola regla.
- **R03** agrupa cuatro subtipos (`campo_faltante`, `disciplina_inexistente`, `numero_sin_ceros`, `separador_erroneo`): 316 + 326 + 300 + 357 = 1.299 casos.
- **R04** detecta 321 casos frente a los 333 de `disciplina_incoherente`. La regla solo puede comparar el código con una disciplina de metadatos válida. En los 12 casos restantes la disciplina de los metadatos está vacía (los detecta R01) o escrita con una variante fuera de catálogo, como `civ` o `ELEC` (los detecta R02), así que no hay con qué compararla. Estos documentos sí cuentan como documentos con error.
- **R19** (acceso ausente) solo comprueba las subcontratas y detecta 7 de los 20 casos de `acceso_ausente`.
- **R10** usa un umbral de 30 días, que da 57 falsos positivos y 12 casos no detectados frente al plazo real de cada revisión.

## Tablas y vistas derivadas

Se crean con los scripts `sql/04` a `sql/06` sobre las tablas anteriores y alimentan el dashboard de Power BI.

| Objeto | Tipo | Script | Qué contiene |
|---|---|---|---|
| `resumen_calidad` | Tabla | `04_resumen_calidad.sql` | Una fila por regla R01–R19 con su evaluación frente a la tabla de verdad. |
| `v_documento_calidad` | Vista | `05_vista_documento_calidad.sql` | Una fila por documento, con un indicador 0/1 por regla R01–R13. |
| `v_calidad_por_originador` | Vista | `06_vista_originador.sql` | Documentos y porcentaje con error por organización originadora. |

### `resumen_calidad`

Una fila por regla de calidad (R01–R19), con su evaluación frente a la tabla de verdad.

| Columna | Tipo | Significado |
|---|---|---|
| `regla` | texto (clave) | Código de la regla (R01–R19). |
| `descripcion` | texto | Qué comprueba la regla. |
| `error_tipo` | entero | Tipo de error (1 a 6) al que corresponde la regla. |
| `detectados` | entero | Casos que marca la regla. |
| `aciertos` | entero | Casos marcados que son errores reales. |
| `falsos_positivos` | entero | Casos marcados que no son errores reales. |
| `no_detectados` | entero | Errores reales que la regla no marca. |
| `precision_pct` | numérico (5,1) | Precisión: aciertos entre detectados, en %. |
| `exhaustividad_pct` | numérico (5,1) | Exhaustividad: aciertos entre (aciertos + no detectados), en %. |

Los recuentos se cargaron en el script tras comparar cada regla con `verdad.verdad_errores`; los porcentajes se calculan a partir de ellos. La tabla no se recalcula sola si cambian los datos. Las reglas que no llegan al 100 % son R04 (exhaustividad 96,4 %), R10 (precisión 83,3 %, exhaustividad 95,9 %) y R19 (exhaustividad 35,0 %).

### `v_documento_calidad`

Una fila por documento (20.176), con sus datos básicos y un indicador por regla: **1** si el documento incumple la regla, **0** si no. Alimenta la página de calidad por organización y proyecto.

Las reglas de revisiones (R05–R11) se agregan por documento: un documento cuenta una sola vez aunque varias de sus revisiones incumplan la regla. Por eso R08–R11 dan algo menos aquí que en `resumen_calidad`, que cuenta por revisión. R07 no incluye R07b (primera revisión con una letra distinta de A), así que da 62 frente a los 126 de la regla completa.

| Columna | Tipo | Significado |
|---|---|---|
| `id_documento` | texto | Identificador del documento. |
| `codigo` | texto | Código del documento según la convención de nomenclatura. |
| `titulo` | texto | Título del documento. |
| `id_proyecto` | texto | Proyecto al que pertenece. |
| `proyecto` | texto | Nombre del proyecto. |
| `tecnologia` | texto | Tecnología del proyecto (solar o eólica). |
| `originador` | texto | Código de la organización que emitió el documento. |
| `organizacion` | texto | Nombre de la organización originadora. |
| `rol_organizacion` | texto | Rol de la organización (Promotor, Ingeniería, EPC, Subcontrata). |
| `disciplina` | texto | Disciplina registrada en los metadatos. |
| `tipo` | texto | Tipo de documento registrado en los metadatos. |
| `zona` | texto | Zona registrada en los metadatos. |
| `fecha_prevista` | fecha | Fecha prevista de entrega del documento. |
| `r01` | entero 0/1 | Metadato obligatorio vacío (disciplina, tipo o zona). |
| `r02` | entero 0/1 | Metadato con un valor fuera de catálogo. |
| `r03` | entero 0/1 | Código que no cumple la convención de nomenclatura. |
| `r04` | entero 0/1 | Código bien formado, pero con una disciplina distinta de la de los metadatos. |
| `r05` | entero 0/1 | Más de una revisión vigente. |
| `r06` | entero 0/1 | La revisión vigente no es la última. |
| `r07` | entero 0/1 | Salto en la secuencia de revisiones (por ejemplo, de A a C). |
| `r08` | entero 0/1 | Alguna revisión con el plazo de respuesta sin definir. |
| `r09` | entero 0/1 | Alguna revisión sin revisor asignado. |
| `r10` | entero 0/1 | Alguna revisión con un ciclo de respuesta superior a 30 días. |
| `r11` | entero 0/1 | Alguna revisión aprobada sin fecha de respuesta registrada. |
| `r12` | entero 0/1 | Documento registrado como si fuera una revisión de otro (el título termina en "rev X"). |
| `r13` | entero 0/1 | Documento enviado por correspondencia, fuera del sistema documental. |

Las reglas R14–R19 no están aquí porque no se evalúan por documento: tratan transmittals y accesos.

### `v_calidad_por_originador`

Una fila por organización originadora. Un documento cuenta como "con error" si incumple alguna de las reglas R01, R02, R03, R04, R12 o R13, es decir, errores de metadatos, nomenclatura, duplicados por registro y registro fuera del sistema. La suma de `con_error` es 3.458 sobre 20.176 documentos.

| Columna | Tipo | Significado |
|---|---|---|
| `originador` | texto | Código de la organización originadora. |
| `documentos` | entero | Número de documentos emitidos por la organización. |
| `con_error` | entero | Documentos que incumplen al menos una de las reglas indicadas. |
| `pct_error` | numérico | Porcentaje de documentos con error, con un decimal. |
