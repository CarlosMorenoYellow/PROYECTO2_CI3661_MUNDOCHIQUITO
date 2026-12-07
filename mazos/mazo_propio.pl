% Mazo propio: Cosmos (válido, genera 9 ternas)

% Catálogo de mostros
mostro(solaris, 8, luz,       2800).
mostro(lunaria, 8, oscuridad, 2400).
mostro(ignis,   6, fuego,     2400).
mostro(aquaris, 6, agua,      2100).
mostro(aurum,   4, luz,       1800).
mostro(umbra,   4, oscuridad, 1500).
mostro(terram,  9, tierra,    3000). % Aislado: no es compatible con ningún otro

% Catálogo de conjuros
conjuro(mundo_chiquito).
conjuro(eclipse).

% Mazo
en_mazo(solaris, 2).
en_mazo(lunaria, 3).
en_mazo(ignis,   3).
en_mazo(aquaris, 2).
en_mazo(aurum,   3).
en_mazo(umbra,   2).
en_mazo(terram,  1).
en_mazo(mundo_chiquito, 3).
en_mazo(eclipse, 2).

% Mano
en_mano(solaris).
en_mano(ignis).