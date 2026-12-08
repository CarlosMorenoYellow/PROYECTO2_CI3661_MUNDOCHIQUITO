# Declaracion de uso de asistentes de inteligencia artificial.

## Herramienta utilizada

Se utilizo un asistente de inteligencia artificial dentro de un entorno de desarrollo para apoyar tareas de edicion y revision del proyecto.

## Propositos:

- Revisar los módulos existentes y resumir sus decisiones reales de implementación.
- Redactar borradores de [DECISIONES.md](DECISIONES.md).
- Revisar y corregir la estructura de [README.md](README.md).
- Identificar inconsistencias entre el código, el enunciado y los documentos entregados.
- Proponer casos de prueba y revisar errores de compilación en el momento de construir el proyecto.
- Apoyo para la creacion y revision de algunas funciones en varios archivos del motor.
- Apoyo para desarrollar y probar la validacion del mazo y la traduccion de consultas en espanol, incluyendo la DCG, sus pruebas y decisiones de arquitectura. 

El codigo Prolog fue desarrollado y revisado por los integrantes del equipo con apoyo de la inteligencia artificial Las propuestas del asistente se contrastaron con el proyecto, se compilaron y se modificaron cuando no coincidían con el comportamiento requerido.

## Ejemplo de una sugerencia rechazada o corregida

Durante el desarrollo de 'nucleo.pl' el asistente sugirio utilizar setof/3 para ordenar en orden lexicografico las jugadas validas ademas de eliminar las jugadas duplicadas de la lista, sin embargo esto se vio rechazado debido a que fallaria si en algun momento no hay ternas. Trabajar con esto requeriria hacer uso de existenciales por lo que rechazo y se opto por usar un findall/3 y un sort/2 para lograr el orden deseado y la eliminacion de duplicados.

