# cargar_mazo(+Archivo).
# Limpia por completo la base de conocimiento actual y carga
# todos los hechos del archivo suministrado en el parametro.
cargar_mazo(Archivo) :-
    retractall(mostro(_, _, _, _)),
    retractall(conjuro(_)),
    retractall(en_mazo(_, _)),
    retractall(en_mano(_)),
    setup_call_cleanup(
        open(Archivo, read, Flujo, [encoding(utf8)]),
        cargar_terminos(Flujo),
        close(Flujo)
    ).

# cargar_terminos(+Flujo).
# Lee terminos Prolog secuencialmente hasta alcanzar EOF y los
# inserta al final de la base de conocimiento con assertz/1 para
# preservar el orden.
cargar_terminos(Flujo) :-
    read(Flujo, Termino),
    (   Termino == end_of_file
    ->  true
    ;   assertz(Termino),
        cargar_terminos(Flujo)
    ).

# guardar_mazo(+Archivo).
# Escribe el catalogo, el mazo y la mano actuales en Archivo como
# hechos Prolog validos (un por linea)m de modo que cargar_mazo/1
# reproduce exactamente el mismo estado.
guardar_mazo(Archivo) :-
    setup_call_cleanup(
        open(Archivo, write, Flujo, [encoding(utf8)]),
        escribir_base(Flujo),
        close(Flujo)
    ).

# escribir_base(+Flujo).
# Recorre cada tipo de hecho dinamico y lo escribe en el flujo de salida
escribir_base(Flujo) :-
    forall(mostro(N, Niv, Atr, Pod), escribir_hecho(Flujo, mostro(N, Niv, Atr, Pod))),
    forall(conjuro(N),               escribir_hecho(Flujo, conjuro(N))),
    forall(en_mazo(N, K),            escribir_hecho(Flujo, en_mazo(N, K))),
    forall(en_mano(N),               escribir_hecho(Flujo, en_mano(N))).

# escribir_hecho(+Flujo, +Hecho).
# Usa writeq/2 para entrecomillar atomos con caracteres especiales o tildes
# y asegurar que read/2 puede volver a leerlos sin errores de sintaxis.
escribir_hecho(Flujo, Hecho) :-
    writeq(Flujo, Hecho),
    write(Flujo, '.\n').