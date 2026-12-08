% cartas(+Condicion, -Nombres):
% Retorna los mostros del catalogo que satisfacen Condicion, en orden
% lexicografico y sin nombres repetidos.
cartas(Condicion, Nombres) :-
    findall(Nombre,
        ( mostro(Nombre, Nivel, Atributo, Poder),
          satisface(Condicion, Nivel, Atributo, Poder)
        ),
        Nombres0),
    sort(Nombres0, Nombres).

satisface(no Condicion, Nivel, Atributo, Poder) :-
    \+ satisface(Condicion, Nivel, Atributo, Poder).
satisface(Condicion1 y Condicion2, Nivel, Atributo, Poder) :-
    satisface(Condicion1, Nivel, Atributo, Poder),
    satisface(Condicion2, Nivel, Atributo, Poder).
satisface(Condicion1 o Condicion2, Nivel, Atributo, Poder) :-
    (   satisface(Condicion1, Nivel, Atributo, Poder)
    ;   satisface(Condicion2, Nivel, Atributo, Poder)
    ).
satisface(Caracteristica = Valor, Nivel, Atributo, Poder) :-
    valor_caracteristica(Caracteristica, Nivel, Atributo, Poder, Actual),
    Actual == Valor.
satisface(Caracteristica \= Valor, Nivel, Atributo, Poder) :-
    valor_caracteristica(Caracteristica, Nivel, Atributo, Poder, Actual),
    Actual \== Valor.
satisface(Caracteristica > Valor, Nivel, Atributo, Poder) :-
    valor_numerico(Caracteristica, Nivel, Atributo, Poder, Actual),
    integer(Actual),
    integer(Valor),
    Actual > Valor.
satisface(Caracteristica < Valor, Nivel, Atributo, Poder) :-
    valor_numerico(Caracteristica, Nivel, Atributo, Poder, Actual),
    integer(Actual),
    integer(Valor),
    Actual < Valor.
satisface(Caracteristica =< Valor, Nivel, Atributo, Poder) :-
    valor_numerico(Caracteristica, Nivel, Atributo, Poder, Actual),
    integer(Actual),
    integer(Valor),
    Actual =< Valor.
satisface(Caracteristica >= Valor, Nivel, Atributo, Poder) :-
    valor_numerico(Caracteristica, Nivel, Atributo, Poder, Actual),
    integer(Actual),
    integer(Valor),
    Actual >= Valor.

valor_caracteristica(nivel, Nivel, _, _, Nivel).
valor_caracteristica(atributo, _, Atributo, _, Atributo).
valor_caracteristica(poder, _, _, Poder, Poder).

valor_numerico(nivel, Nivel, _, _, Nivel).
valor_numerico(poder, _, _, Poder, Poder).

% leer_consulta(+Texto, -Consulta):
% Normaliza mayusculas, tildes y espacios antes de aplicar la DCG.
leer_consulta(Texto, Consulta) :-
    string(Texto),
    string_lower(Texto, Minusculas),
    string_codes(Minusculas, Codigos),
    maplist(normalizar_codigo, Codigos, CodigosNormalizados),
    string_codes(Normalizado, CodigosNormalizados),
    split_string(Normalizado, " \t\n\r", " \t\n\r", Palabras),
    maplist(atom_string, Tokens, Palabras),
    once(phrase(consulta(Consulta), Tokens)).

normalizar_codigo(Codigo, Normalizado) :-
    (   memberchk(Codigo-Normalizado,
            [225-97, 233-101, 237-105, 243-111, 250-117, 252-117])
    ->  true
    ;   Normalizado = Codigo
    ).

consulta(ternas(Nombre)) --> [ternas, con], nombre(Nombre).
consulta(puentes(Mano, Buscado)) -->
    [puentes, de], nombre(Mano), [a], nombre(Buscado).
consulta(cadena(Inicio, Fin)) -->
    [cadena, de], nombre(Inicio), [a], nombre(Fin).
consulta(cartas(Condicion)) --> [cartas, con], condicion(Condicion).
consulta(cuantas(Condicion)) -->
    [cuantas, cartas, con], condicion(Condicion).

condicion(Condicion) -->
    condicion_y(Izquierda),
    condicion_o_resto(Izquierda, Condicion).

condicion_o_resto(Izquierda, Condicion) -->
    [o],
    condicion(Derecha),
    { Condicion = (Izquierda o Derecha) }.
condicion_o_resto(Condicion, Condicion) --> [].

condicion_y(Condicion) -->
    negacion(Izquierda),
    condicion_y_resto(Izquierda, Condicion).

condicion_y_resto(Izquierda, Condicion) -->
    [y],
    condicion_y(Derecha),
    { Condicion = (Izquierda y Derecha) }.
condicion_y_resto(Condicion, Condicion) --> [].

negacion(no Condicion) --> [no], negacion(Condicion).
negacion(Condicion) --> condicion_atomica(Condicion).

condicion_atomica(Condicion) -->
    caracteristica(Caracteristica),
    operador(Operador),
    valor(Caracteristica, Valor),
    { Condicion =.. [Operador, Caracteristica, Valor] }.
condicion_atomica(Caracteristica = Valor) -->
    caracteristica(Caracteristica),
    valor(Caracteristica, Valor).

caracteristica(nivel) --> [nivel].
caracteristica(atributo) --> [atributo].
caracteristica(poder) --> [poder].

operador(=) --> ['='].
operador(\=) --> ['\\='].
operador(<) --> ['<'].
operador(>) --> ['>'].
operador(=<) --> ['=<'].
operador(>=) --> ['>='].
operador(>) --> [mayor, que].
operador(<) --> [menor, que].
operador(>=) --> [mayor, o, igual, que].
operador(=<) --> [menor, o, igual, que].
operador(=) --> [igual, a].

valor(nivel, Numero) --> numero(Numero).
valor(poder, Numero) --> numero(Numero).
valor(atributo, Atributo) --> [Atributo], { atom(Atributo), \+ digitos(Atributo) }.

numero(Numero) -->
    [Token],
    { atom_codes(Token, Codigos),
      Codigos = [_|_],
      maplist(digito, Codigos),
      number_codes(Numero, Codigos)
    }.

nombre(Nombre) --> [Nombre], { atom(Nombre), \+ digitos(Nombre) }.

digitos(Atom) :-
    atom_codes(Atom, Codigos),
    Codigos = [_|_],
    maplist(digito, Codigos).

digito(Codigo) :-
    Codigo >= 0'0,
    Codigo =< 0'9.