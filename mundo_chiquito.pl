:- encoding(utf8).

# Hechos dinamicos de la base de conocimiento

:- dynamic mostro/4.
:- dynamic conjuro/1.
:- dynamic en_mazo/2.
:- dynamic en_mano/1.

# Operadores para las condiciones de consulta 

:- op(900, fy, no).
:- op(950, xfy, y).
:- op(960, xfy, o).

# Inclusion de los submodulos en el espacio de nombres principal.

:- include('src/archivo.pl').
:- include('src/nucleo.pl').
:- include('src/busqueda.pl').
:- include('src/validacion.pl').
:- include('src/consultas.pl').