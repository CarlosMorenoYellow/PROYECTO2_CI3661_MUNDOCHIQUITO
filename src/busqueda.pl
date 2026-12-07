# cadena_minima(+X, +Y, -Cadena):
# Halla el camino mas corto de mostros del catalogo desde X hasta Y donde cada
# par consecutivo cumple compatibles/2. Falla si X o Y no son mostro o si no 
# existe camino.
cadena_minima(X, X, [X]) :-
    mostro(X, _, _, _),
    !.  # Corte rojo: evita que el backtracking busque caminos mas largos que regresen a X.
cadena_minima(X, Y, Cadena) :-
    mostro(X, _, _, _),
    mostro(Y, _, _, _),
    bfs([[X]], [X], Y, CadenaInv),
    reverse(CadenaInv, Cadena).

# bfs(+Frontera, +Visitados, +Meta, -SolucionInvertida):
# Recorre el grafo por niveles (anchura). Al registrar los vecinos
# en Visitados en cuanto se encolan, cada mostro entra a la cola
# a lo sumo una vez, lo que evita ciclos y garantiza la terminacion.
bfs([[Y | Resto] | _], _, Y, [Y | Resto]) :-
    !.  # Corte rojo: en BFS el primer camino que alcanza Y es minimo; corta para no explorar caminos mas largos.
bfs([[Actual | Resto] | Cola], Visitados, Y, Solucion) :-
    findall(Vecino,
        ( compatibles(Actual, Vecino),
          \+ memberchk(Vecino, Visitados)
        ),
        Vecinos0),
    sort(Vecinos0, Vecinos),
    expandir_caminos(Vecinos, [Actual | Resto], NuevosCaminos),
    append(Cola, NuevosCaminos, NuevaCola),
    append(Vecinos, Visitados, NuevosVisitados),
    bfs(NuevaCola, NuevosVisitados, Y, Solucion).

# expandir_caminos(+Vecinos, +CaminoActual, -NuevosCaminos):
# Genera un nuevo camino invertido por cada vecino no visitado
# del nodo actual.
expandir_caminos([], _, []).
expandir_caminos([V | Vs], Camino, [[V | Camino] | Resto]) :-
    expandir_caminos(Vs, Camino, Resto).