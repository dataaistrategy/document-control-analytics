# Convención de nomenclatura de documentos

Convención propia de proyecto, **inspirada en ISO 19650** (campos separados y controlados por listas de valores, con estado y revisión como metadatos) y adaptada a proyectos de energía renovable. No es una implementación literal del anexo nacional británico de ISO 19650.

## Estructura del código

`PROYECTO-ORIGINADOR-ZONA-DISCIPLINA-TIPO-NÚMERO`

Ejemplo: `PSF01-ING-SES-E-DR-0012` (plano eléctrico de la subestación del proyecto PSF01, emitido por la ingeniería, nº 12).

| Campo | Formato | Valores | Descripción |
|---|---|---|---|
| Proyecto | `PSF##` / `PEO##` | PSF01…PSF03, PEO01…PEO03 | Proyecto solar (PSF) o eólico (PEO) |
| Originador | Texto | `PRO`, `ING`, `EPC1`, `EPC2`, `SUB1`…`SUB5` | Organización que emite el documento |
| Zona | 3 letras | `GEN`, `PRQ`, `SES`, `LAT` | General, parque, subestación, línea de evacuación |
| Disciplina | 1 letra | `C`, `E`, `M`, `I`, `A`, `S`, `G` | Civil, eléctrica, mecánica, instrumentación y control, medio ambiente, seguridad y salud, general |
| Tipo | 2 letras | `DR`, `MD`, `SP`, `CA`, `RP`, `PR`, `SH`, `MI`, `CE` | Plano, memoria descriptiva, especificación, cálculo, informe, procedimiento, listado, acta, certificado |
| Número | 4 dígitos | `0001`…`9999` | Secuencial dentro de la combinación de los cinco campos anteriores |

Los campos se separan con guion (`-`), en mayúsculas y sin espacios.

## Metadatos que no forman parte del código

- **Estado:** `IFR` (emitido para revisión), `IFA` (para aprobación), `IFC` (para construcción), `ASB` (as-built).
- **Revisión:** letra (A, B, C…) o número, registrada en la tabla de revisiones.

## Regla de validación

Expresión regular usada en el proyecto:

`^(PSF|PEO)\d{2}-(PRO|ING|EPC\d|SUB\d)-(GEN|PRQ|SES|LAT)-[CEMIASG]-(DR|MD|SP|CA|RP|PR|SH|MI|CE)-\d{4}$`

## Errores de nomenclatura considerados

- Número sin ceros a la izquierda.
- Separadores distintos del guion.
- Disciplina, tipo o zona fuera del catálogo.
- Campos de más o de menos.