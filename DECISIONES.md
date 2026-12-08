# Decisiones de Arquitectura (ADRs)

## ADR 1: Eliminación de duplicados y manejo de copias en 'mundo chiquito'.

**Autor:** Carlos Moreno.
**Cambios relacionados:** implementó la carga y guardado de mazos en `src/archivo.pl`, el núcleo de jugadas (`compatibles/2`, `terna/3`, `mundo_chiquito/0` y `puentes/3`) en `src/nucleo.pl`, la búsqueda BFS en `src/busqueda.pl`, además del mazo propio y sus pruebas iniciales. Este ADR documenta en particular las decisiones de copias y deduplicación de `src/nucleo.pl`.

### Contexto
El predicado `mundo_chiquito/0` debe imprimir todas las jugadas válidas `(M, P, B)` en orden lexicográfico y sin repetidos, permitiendo que la carta buscada `B` tenga el mismo nombre que la carta de la mano `M` únicamente si esa carta también se encuentra en el mazo.

Si no se toma ninguna medida adicional, pueden aparecer ternas duplicadas por dos causas:
1. **Hechos repetidos en la base de conocimiento:** si un mazo (por ejemplo, uno aún no validado) contiene dos hechos `en_mazo(N, _)` o dos definiciones `mostro(N, ...)` para la misma carta, el *backtracking* de Prolog genera la misma combinación `(M, P, B)` una vez por cada hecho duplicado.
2. **Múltiples hechos `en_mano/1`:** si el archivo repite `en_mano(M)`, `terna/3` vuelve a producir todas las jugadas asociadas a `M`.

### Opciones consideradas
1. **Imprimir directamente con un ciclo `forall(terna(M, P, B), ...)`:** simple, pero no garantiza orden lexicográfico ni elimina duplicados cuando hay hechos repetidos en la base.
2. **Usar `setof/3` directamente sobre `terna(M, P, B)`:** ordena y elimina repetidos, pero falla si no existen ternas (habría que envolverlo con una disyunción `; Lineas = []`) y exige cuidado con las variables existenciales.
3. **Recolectar las ternas formateadas con `findall/3` y ordenar/deduplicar con `sort/2`:** devuelve lista vacía limpiamente si no hay jugadas, elimina duplicados y ordena lexicográficamente las líneas en un solo paso.

### Decisión
* Para las **copias**, `terna(M, P, B)` exige `en_mano(M)`, `en_mazo(P, KP)` con `KP > 0` y `en_mazo(B, KB)` con `KB > 0`. Como `en_mazo/2` representa las copias disponibles en el mazo (aparte de la copia ya presente en la mano), `B` solo puede coincidir con `M` si existe un hecho `en_mazo(M, K)` con `K > 0`.
* Para evitar **duplicados y garantizar el orden**, `mundo_chiquito/0` usa `findall/3` para construir el string `'~w ~w ~w'` de cada terna y aplica `sort/2` antes de imprimir con `forall/2`.

### Consecuencias
* `mundo_chiquito/0` es determinista, siempre tiene éxito (incluso si no hay ternas, imprimiendo nada) y produce salida ordenada y sin repetidos aunque la base tenga entradas duplicadas.
* `terna/3` permanece como un predicado relacional puro que puede consultarse en cualquier modo y usarse desde `plunit`.

## ADR 2: Recolección y evaluación de errores del mazo

**Autor:** Ricardo Garcia .
**Cambios relacionados:** implementación de `errores_mazo/1` y `mazo_valido/0` en `src/validacion.pl`, con sus pruebas en `pruebas.pl`.

### Contexto
La validación debe detectar ocho clases de errores en el catálogo, el mazo y la mano, devolver los términos exactos del enunciado en orden y no impedir que se carguen datos inválidos.

### Opciones consideradas
1. Rechazar los hechos inválidos durante `cargar_mazo/1`: esto impediría inspeccionar el mazo y reportar todos sus problemas en una sola consulta.
2. Devolver errores directamente desde cada comprobación: la misma anomalía puede aparecer varias veces por hechos repetidos y el orden dependería del orden de las cláusulas.
3. Generar candidatos con `findall/3` y normalizar la lista con `sort/2`, validando cada campo con predicados que primero comprueban su tipo.

### Decisión
La carga conserva su comportamiento y acepta los hechos; `errores_mazo/1` detecta después copias fuera de 1..3, nombres repetidos en el mazo, nombres desconocidos, conjuros en la mano, nombres duplicados en el catálogo, niveles fuera de 1..12, poderes negativos/no múltiplos de 50 y atributos ajenos a los siete permitidos. Se recopilan los términos y `sort/2` los ordena y deduplica. Las verificaciones de enteros preceden a las operaciones aritméticas para que datos de tipo incorrecto también se reporten sin excepciones. `mazo_valido/0` se define como la ausencia de errores.

### Consecuencias
Se puede cargar y diagnosticar un mazo inválido sin perder información ni detenerse en el primer problema. Cada término de error aparece una sola vez en una lista ordenada; la validación exitosa produce `[]`.

## ADR 3: Evaluación y traducción de consultas en español

**Autor:** Ricardo Garcia (Persona 2).
**Cambios relacionados:** implementación de `cartas/2` y `leer_consulta/2` con la DCG en `src/consultas.pl`, y pruebas de condiciones, precedencia y traducción en `pruebas.pl`.

### Contexto
Las condiciones se representan como términos Prolog, deben respetar la precedencia `no`, `y`, `o`, y las consultas escritas por el usuario deben traducirse sin convertir texto arbitrario en código Prolog.

### Opciones consideradas
1. Usar `term_to_atom/2` o el lector de términos para interpretar la entrada: permitiría aceptar sintaxis Prolog, pero incumple las restricciones del proyecto y no limita lo que reconoce el traductor.
2. Analizar los caracteres a mano y construir la evaluación junto con el reconocimiento: mezclaría la gramática con la consulta al catálogo y dificultaría verificar la precedencia.
3. Normalizar el texto, tokenizarlo y usar una DCG que produzca términos; evaluar esos términos en un predicado separado.

### Decisión
`leer_consulta/2` convierte el texto a minúsculas, normaliza vocales acentuadas y divide por espacios. Una DCG reconoce las formas requeridas y construye términos para `ternas/1`, `puentes/2`, `cadena/2`, `cartas/1` y `cuantas/1`. La gramática implementa `no` como prefijo, luego `y` y finalmente `o`, de forma que `y` tiene mayor precedencia que `o` y ambas admiten asociación a la derecha, como los operadores declarados. `cartas/2` evalúa los términos resultantes y devuelve nombres ordenados y sin duplicados. Las comparaciones ordenadas se aplican solo a nivel y poder; una comparación de orden sobre un atributo no produce coincidencias.

### Consecuencias
La DCG solo acepta el vocabulario definido y falla ante texto no reconocido. Las variantes con mayúsculas, vocales acentuadas y espacios extra se normalizan antes del análisis. La gramática no requiere paréntesis, conforme a la sugerencia del enunciado, y no utiliza `term_to_atom/2` ni `dcg/basics`.
