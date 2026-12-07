% compatibles(?A, ?B):
% Verdadero si A y B son dos mostros distintos del
% catalogo que comparten exactamente una caracteristica
% (nivel, atributo, o poder). Un mostro nunca es
% compatible consigo mismo y los conjuros quedan excluidos
compatibles(A, B) :-
    mostro(A, NivA, AtrA, PodA),
    mostro(B, NivB, AtrB, PodB),
    A \= B,
    coincidencia(NivA, NivB, C1),
    coincidencia(AtrA, AtrB, C2),
    coincidencia(PodA, PodB, C3),
    1 =:= C1 + C2 + C3.

% coincidencia(+X, +Y, -C):
% Unifica C con 1 si los valores X e Y son identicos, o con
% 0 en caso contrario.
coincidencia(X, Y, C) :-
    (   X == Y
    ->  C = 1
    ;   C = 0
    ).

% terna(?M, ?P, ?B):
% Representa una jugada valida de Mundo Chiquito:
%   - M: mostro en la mano.
%   - P: mostro puente en el mazo (con al menos 1 copia),
%        compatible en M.
%   - B: mostro buscando en el mazo (con al menos 1 copia),
% Nota sobre copias: B puede tener el mismo nombre que M solo si
% M tambien figura en el mazo (en_mazo(B, KB) com KB > O). 
terna(M, P, B) :-
    en_mano(M),
    en_mazo(P, KP), KP > 0,
    compatibles(M, P),
    en_mazo(B, KB), KB > 0,
    compatibles(P, B).

% mundo_chiquito():
% Imprime todas las ternas validas ("M P B"), una por linea, sin 
% repetidos y en orden lexicografico. sort/2 elimina duplicados y
% ordena las cadenas resultantes.
mundo_chiquito :-
    findall(Linea,
        ( terna(M, P, B),
          format(string(Linea), '~w ~w ~w', [M, P, B])
        ),
        Lineas0),
    sort(Lineas0, Lineas),
    forall(member(L, Lineas), writeln(L)).

% puentes(+M, +B, -Ps):
% Unifica Ps con la lista ordenada y sin repetidos de todos los
% mostros del mazo que sirven como puente entre M y B. Si no hay
% ninguno retorna una lista vacia.
puentes(M, B, Ps) :-
    findall(P,
        ( en_mazo(P, K), K > 0,
          compatibles(M, P),
          compatibles(P, B)
        ),
        Ps0),
    sort(Ps0, Ps).