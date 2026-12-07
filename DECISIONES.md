# Decisiones de Arquitectura (ADRs)

## ADR 1: Eliminación de duplicados y manejo de copias en 'mundo chiquito'.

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
