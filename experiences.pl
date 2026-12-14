% Experiences sur les IA : cout de la recherche et tournois entre IA.
% Lancement : swipl puissance4.pl experiences.pl
%
% Exemples de requetes :
%   ?- inferences(minmax,simple,5,Valeur,Inferences).
%   ?- inferences(alphabeta,tactique,5,Valeur,Inferences).
%   ?- tournoi(ab(tactique,4),ab(simple,4),20,Victoires1,Victoires2,Nuls).

% --- 1. Cout d'une recherche : minmax contre alphabeta ---
% Une inference = un appel de predicat. SWI-Prolog les compte : on lit le compteur
% avant et apres la recherche. Ce nombre ne depend pas de la vitesse de la machine.
% Recherche depuis le plateau vide, pour x ; les deux algorithmes doivent trouver la meme Valeur.
% Heuristique = simple ou tactique.
inferences(Algo,Heuristique,Profondeur,Valeur,Inferences) :-
    plateauInitial(Plateau),
    statistics(inferences,Avant),
    valeur(Algo,Heuristique,Plateau,x,x,Profondeur,Valeur),   % valeur/7 est defini dans puissance4.pl.
    statistics(inferences,Apres),
    Inferences is Apres-Avant.

% --- 2. Partie sans affichage entre deux strategies ---
% Strategies : aleatoire, gagnante, mm(H,P) (minmax, heuristique H, profondeur P),
% ab(H,P) (alphabeta, heuristique H, profondeur P), avec H = simple ou tactique.
coupStrategie(aleatoire,Plateau,Joueur,Colonne) :- choisirCoup(ia_aleatoire,Plateau,Joueur,Colonne).
coupStrategie(gagnante,Plateau,Joueur,Colonne)  :- choisirCoup(ia_gagnante,Plateau,Joueur,Colonne).
coupStrategie(mm(Heuristique,P),Plateau,Joueur,Colonne) :-
    retractall(profondeurMinMax(_)), assertz(profondeurMinMax(P)), % Regle la profondeur de cette IA.
    with_output_to(string(_),meilleurCoup(minmax,Heuristique,Plateau,Joueur,Colonne)).
coupStrategie(ab(Heuristique,P),Plateau,Joueur,Colonne) :-
    retractall(profondeurAlphaBeta(_)), assertz(profondeurAlphaBeta(P)),
    with_output_to(string(_),meilleurCoup(alphabeta,Heuristique,Plateau,Joueur,Colonne)).

% partie(StratX,StratO,Resultat) : x commence ; Resultat = x, o ou egalite.
partie(StratX,StratO,Resultat) :-
    plateauInitial(Plateau),
    boucle(Plateau,x,StratX,StratO,Resultat).

boucle(Plateau,_,_,_,Resultat) :-
    gameover(Plateau,Resultat), !.
boucle(Plateau,Joueur,StratCourante,StratSuivante,Resultat) :-
    with_output_to(string(_),coupStrategie(StratCourante,Plateau,Joueur,Colonne)), % Sans affichage.
    jouerCoup(Plateau,Colonne,NouveauPlateau,Joueur),
    changer(Joueur,Adversaire),
    boucle(NouveauPlateau,Adversaire,StratSuivante,StratCourante,Resultat).

% --- 3. Tournoi : N parties, chaque strategie commence la moitie des parties ---
tournoi(S1,S2,N,Victoires1,Victoires2,Nuls) :-
    Moitie is N // 2,
    findall(R,(between(1,Moitie,_),partie(S1,S2,R)),A),       % S1 joue x (commence).
    findall(R,(between(1,Moitie,_),partie(S2,S1,R)),B),       % S1 joue o.
    compter(x,A,XA), compter(o,A,OA),
    compter(x,B,XB), compter(o,B,OB),
    Victoires1 is XA+OB,                                      % S1 gagne avec x ou avec o.
    Victoires2 is OA+XB,
    Nuls is 2*Moitie-Victoires1-Victoires2.

compter(X,Liste,Nombre) :- include(==(X),Liste,Trouves), length(Trouves,Nombre).
