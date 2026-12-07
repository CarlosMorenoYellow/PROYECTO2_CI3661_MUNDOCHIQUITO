:- encoding(utf8).
:- consult(mundo_chiquito).
:- use_module(library(plunit)).

cargar_cosmos     :- cargar_mazo('mazos/mazo_propio.pl').
cargar_mitakihara :- cargar_mazo('mazos/mitakihara.pl').

% -----------------------------------------------------------------------------
% Suites de Persona 1: archivo, nucleo y busqueda
% -----------------------------------------------------------------------------

:- begin_tests(p1_nucleo_cosmos, [setup(cargar_cosmos)]).

% Verifica que el mazo propio genere exactamente 9 ternas ordenadas y sin duplicados.
test(cosmos_nueve_ternas) :-
    with_output_to(string(S), mundo_chiquito),
    split_string(S, "\n", "", Ls0),
    exclude(==(""), Ls0, Ls),
    sort(Ls, Unicas),
    Ls == Unicas,
    length(Ls, 9).

% M y B tienen el mismo nombre y es valido porque solaris tambien esta en el mazo.
test(terna_con_copia_en_mazo, [nondet]) :-
    terna(solaris, lunaria, solaris).

% Ningun conjuro puede actuar como puente ni como carta buscada.
test(conjuro_excluido_de_terna, fail) :-
    terna(_, mundo_chiquito, _).

% Multiples puentes devueltos en orden lexicografico.
test(puentes_multiples_ordenados) :-
    puentes(solaris, umbra, Ps),
    Ps == [aurum, lunaria].

% Sin puente posible devuelve lista vacia.
test(puentes_vacio) :-
    puentes(solaris, terram, Ps),
    Ps == [].

:- end_tests(p1_nucleo_cosmos).

:- begin_tests(p1_copias_mitakihara, [setup(cargar_mitakihara)]).

% En mitakihara, madoka esta en la mano pero NO en el mazo, por lo que no puede buscarse a si misma.
test(sin_copia_en_mazo_falla, fail) :-
    terna(madoka, _, madoka).

:- end_tests(p1_copias_mitakihara).

:- begin_tests(p1_busqueda_y_archivo, [setup(cargar_cosmos)]).

% Camino minimo entre aquaris y aurum tiene longitud 5.
test(cadena_minima_longitud_5, [nondet]) :-
    cadena_minima(aquaris, aurum, C),
    C = [aquaris | _],
    last(C, aurum),
    length(C, 5).

% Si no existe camino (terram esta aislado), el predicado debe fallar y terminar.
test(cadena_sin_camino_falla, fail) :-
    cadena_minima(solaris, terram, _).

% Ida y vuelta completa (catalogo, conjuros, mazo y mano), incluyendo atomos con tilde.
test(ida_y_vuelta_completa) :-
    cargar_mitakihara,
    findall(mostro(N, Ni, A, P), mostro(N, Ni, A, P), M1),
    findall(conjuro(N),          conjuro(N),          C1),
    findall(en_mazo(N, K),       en_mazo(N, K),       Z1),
    findall(en_mano(N),          en_mano(N),          H1),
    tmp_file(mazo_test, F),
    guardar_mazo(F),
    cargar_mazo(F),
    findall(mostro(N, Ni, A, P), mostro(N, Ni, A, P), M2),
    findall(conjuro(N),          conjuro(N),          C2),
    findall(en_mazo(N, K),       en_mazo(N, K),       Z2),
    findall(en_mano(N),          en_mano(N),          H2),
    M1 == M2, C1 == C2, Z1 == Z2, H1 == H2.

:- end_tests(p1_busqueda_y_archivo).

% -----------------------------------------------------------------------------
% Suites de Persona 2: validacion y consultas (agregar aqui)
% -----------------------------------------------------------------------------