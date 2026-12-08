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

:- begin_tests(p2_validacion).

test(mazo_de_ejemplo_valido) :-
    cargar_mitakihara,
    mazo_valido,
    errores_mazo([]).

test(todos_los_errores_del_material) :-
    cargar_mazo('mazos/invalido_validacion.pl'),
    errores_mazo(Errores),
    length(Errores, 9),
    memberchk(copias_invalidas(kyubey, 4), Errores),
    memberchk(copias_invalidas(homura, 0), Errores),
    memberchk(repetida_en_mazo(mami), Errores),
    memberchk(desconocida(sayaka), Errores),
    memberchk(mano_no_mostro(contrato), Errores),
    memberchk(duplicada(madoka), Errores),
    memberchk(nivel_invalido(walpurgis, 13), Errores),
    memberchk(poder_invalido(kyubey, 75), Errores),
    memberchk(atributo_invalido(homura, tiempo), Errores),
    \+ mazo_valido.

:- end_tests(p2_validacion).

:- begin_tests(p2_consultas, [setup(cargar_mitakihara)]).

test(comparadores_numericos) :-
    cartas(nivel =< 1, Niveles),
    Niveles == [kyubey],
    cartas(poder >= 4000, Poderes),
    Poderes == [walpurgis].

test(igualdad_desigualdad_y_orden) :-
    cartas(nivel = 1, Igualdad),
    Igualdad == [kyubey],
    cartas(nivel \= 1, Desigualdad),
    length(Desigualdad, 14),
    \+ memberchk(kyubey, Desigualdad),
    cartas(nivel < 2, Menores),
    Menores == [kyubey],
    cartas(nivel > 11, Mayores),
    Mayores == [walpurgis].

test(comparador_invalido_para_atributo) :-
    cartas(atributo > luz, Cartas),
    Cartas == [].

test(precedencia_no_y_o) :-
    cartas(nivel = 1 o nivel = 2 y atributo = luz, Nombres),
    Nombres == [kyubey].

test(dcgs_de_nucleo) :-
    leer_consulta("puentes de madoka a homura", Puentes),
    Puentes == puentes(madoka, homura),
    leer_consulta("cadena de kyubey a walpurgis", Cadena),
    Cadena == cadena(kyubey, walpurgis),
    leer_consulta("ternas con kyubey", Ternas),
    Ternas == ternas(kyubey).

test(normaliza_tildes_mayusculas_y_espacios) :-
    leer_consulta("  CUÁNTAS   cartas con atributo luz  ", Consulta),
    Consulta == cuantas(atributo = luz),
    leer_consulta("cuantas cartas con atributo luz", SinTilde),
    SinTilde == Consulta.

test(condicion_con_operadores_en_espanol) :-
    leer_consulta(
        "cartas con nivel mayor que 5 y no atributo oscuridad",
        Consulta),
    Consulta == cartas(nivel > 5 y no atributo = oscuridad).

test(rechaza_entrada_no_reconocida, [fail]) :-
    leer_consulta("dame todas las cartas", _).

test(rechaza_texto_no_string, [fail]) :-
    leer_consulta('ternas con kyubey', _).

:- end_tests(p2_consultas).