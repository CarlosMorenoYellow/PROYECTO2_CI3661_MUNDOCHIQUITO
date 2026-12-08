% errores_mazo(-Errores):
% Devuelve, ordenados y sin repeticiones, todos los errores del estado actual.
errores_mazo(Errores) :-
    findall(Error, error_mazo(Error), Errores0),
    sort(Errores0, Errores).

% mazo_valido:
% Tiene exito unicamente cuando no hay errores en el catalogo, mazo o mano.
mazo_valido :-
    errores_mazo([]).

error_mazo(copias_invalidas(Nombre, Copias)) :-
    en_mazo(Nombre, Copias),
    \+ copias_validas(Copias).
error_mazo(repetida_en_mazo(Nombre)) :-
    en_mazo(Nombre, _),
    findall(Copias, en_mazo(Nombre, Copias), Hechos),
    length(Hechos, Cantidad),
    Cantidad > 1.
error_mazo(desconocida(Nombre)) :-
    ( en_mazo(Nombre, _)
    ; en_mano(Nombre)
    ),
    \+ nombre_catalogo(Nombre).
error_mazo(mano_no_mostro(Nombre)) :-
    en_mano(Nombre),
    conjuro(Nombre).
error_mazo(duplicada(Nombre)) :-
    nombre_catalogo(Nombre),
    findall(definicion, nombre_catalogo(Nombre), Definiciones),
    length(Definiciones, Cantidad),
    Cantidad > 1.
error_mazo(nivel_invalido(Nombre, Nivel)) :-
    mostro(Nombre, Nivel, _, _),
    \+ nivel_valido(Nivel).
error_mazo(poder_invalido(Nombre, Poder)) :-
    mostro(Nombre, _, _, Poder),
    \+ poder_valido(Poder).
error_mazo(atributo_invalido(Nombre, Atributo)) :-
    mostro(Nombre, _, Atributo, _),
    \+ memberchk(Atributo,
        [agua, fuego, viento, tierra, luz, oscuridad, divino]).

nombre_catalogo(Nombre) :- mostro(Nombre, _, _, _).
nombre_catalogo(Nombre) :- conjuro(Nombre).

copias_validas(Copias) :-
    integer(Copias),
    Copias >= 1,
    Copias =< 3.

nivel_valido(Nivel) :-
    integer(Nivel),
    Nivel >= 1,
    Nivel =< 12.

poder_valido(Poder) :-
    integer(Poder),
    Poder >= 0,
    Poder mod 50 =:= 0.