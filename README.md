# Proyecto 2: Mundo Chiquito en Prolog

Herramienta en SWI-Prolog 9 para el juego de cartas *Duelo de Mostros* (CI-3661 — Laboratorio de Lenguajes de Programación I, Sep–Dic 2026, Universidad Simón Bolívar). Permite cargar y guardar mazos, validar reglas del catálogo/mazo/mano, encontrar jugadas válidas del conjuro *Mundo Chiquito*, hallar cadenas mínimas de compatibilidad mediante búsqueda en anchura y traducir consultas en español con una gramática DCG.

## Integrantes

* **Integrante 1:** Carlos Moreno — Carnet: [21-10409]
* **Integrante 2:** Ricardo Garcia — Carnet: [20-10274]

## Requisitos

* **SWI-Prolog 9** (o compatible) en el `PATH` (`swipl`).

## Estructura del repositorio

```text
.
├── mundo_chiquito.pl          # Punto de entrada: hechos dinámicos, op/3 e include/1
├── src/
│   ├── archivo.pl             # cargar_mazo/1, guardar_mazo/1
│   ├── nucleo.pl              # compatibles/2, terna/3, mundo_chiquito/0, puentes/3
│   ├── busqueda.pl            # cadena_minima/3 (BFS)
│   ├── validacion.pl          # errores_mazo/1, mazo_valido/0
│   └── consultas.pl           # cartas/2 y DCG leer_consulta/2
├── mazos/
│   ├── mitakihara.pl          # Mazo de ejemplo válido (material del curso)
│   ├── invalido_validacion.pl # Mazo con 9 errores (material del curso)
│   └── mazo_propio.pl              # Mazo propio válido (genera 9 ternas)
├── pruebas_proyecto2.pl       # Pruebas públicas del curso
├── pruebas.pl                 # Pruebas propias en plunit
├── DECISIONES.md              # Decisiones de arquitectura (ADRs)
├── IA.md                      # Registro de uso de herramientas de IA
└── README.md
```

## Uso rápido

Iniciar el intérprete con el proyecto cargado:

```bash
swipl mundo_chiquito.pl
```

Ejemplos de consultas dentro de SWI-Prolog:

```prolog
% Cargar un mazo y verificar que sea válido
?- cargar_mazo('mazos/mitakihara.pl').
?- mazo_valido.

% Imprimir todas las ternas válidas de Mundo Chiquito
?- mundo_chiquito.

% Buscar puentes y cadena mínima
?- puentes(madoka, homura, Ps).
?- cadena_minima(kyubey, walpurgis, C).

% Filtrar cartas con operadores y traducir consultas en español
?- cartas(nivel > 5 y no atributo = oscuridad, L).
?- leer_consulta("cartas con nivel mayor que 5 y no atributo oscuridad", Q).

% Guardar el mazo actual en un archivo
?- guardar_mazo('mazos/respaldo.pl').
```

## Ejecución de pruebas

Pruebas públicas del curso:

```bash
swipl -g run_tests -t halt pruebas_proyecto2.pl
```

Pruebas propias del equipo:

```bash
swipl -g run_tests -t halt pruebas.pl
```

## Consultas en español

`leer_consulta/2` traduce consultas reconocidas a términos Prolog; no ejecuta
texto libre. Algunos ejemplos:

```prolog
?- leer_consulta("ternas con kyubey", Q).
Q = ternas(kyubey).

?- leer_consulta("puentes de madoka a homura", Q).
Q = puentes(madoka, homura).

?- leer_consulta("cadena de kyubey a walpurgis", Q).
Q = cadena(kyubey, walpurgis).

?- leer_consulta("cartas con nivel mayor que 5 y no atributo oscuridad", Q).
Q = cartas(nivel > 5 y no atributo = oscuridad).

?- leer_consulta("cuántas cartas con atributo luz", Q).
Q = cuantas(atributo = luz).
```

Las condiciones admiten `no`, `y` y `o` (en ese orden de precedencia), además
de comparaciones de igualdad/desigualdad para atributos y comparaciones
numéricas para nivel y poder. `cartas/2` devuelve los nombres ordenados y sin
repeticiones; `errores_mazo/1` lista los problemas detectados y `mazo_valido/0`
solo tiene éxito si no hay ninguno.