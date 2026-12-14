% Experiences sur les IA : cout d'une partie (inferences) et tournois entre IA.
% Lancement : swipl puissance4.pl experiences.pl
%
% Strategies : aleatoire, gagnante, mm(Heuristique,Profondeur) (minmax),
%              ab(Heuristique,Profondeur) (alphabeta), avec Heuristique = simple ou tactique.
% Methode de victoire : partout (premiere version) ou dernierPion (version actuelle).
%
% Exemples de requetes :
%   ?- inferences(mm(simple,5),dernierPion,Inferences).
%   ?- inferences(mm(simple,5),partout,Inferences).
%   ?- tournoi(ab(tactique,4),ab(simple,4),20).

% --- Jouer un coup avec une strategie ---
coupStrategie(aleatoire,Plateau,Joueur,Colonne) :- choisirCoup(ia_aleatoire,Plateau,Joueur,Colonne).
coupStrategie(gagnante,Plateau,Joueur,Colonne)  :- choisirCoup(ia_gagnante,Plateau,Joueur,Colonne).
coupStrategie(mm(Heuristique,P),Plateau,Joueur,Colonne) :-
    retractall(profondeurMinMax(_)), assertz(profondeurMinMax(P)), % Regle la profondeur de cette IA.
    meilleurCoup(minmax,Heuristique,Plateau,Joueur,Colonne).
coupStrategie(ab(Heuristique,P),Plateau,Joueur,Colonne) :-
    retractall(profondeurAlphaBeta(_)), assertz(profondeurAlphaBeta(P)),
    meilleurCoup(alphabeta,Heuristique,Plateau,Joueur,Colonne).

% --- 1. Cout d'une partie ---
% Nombre d'inferences (appels de predicats, comptes par SWI-Prolog) d'une partie entiere
% ou Strategie joue contre elle-meme, avec la methode de victoire Methode.
% Graine aleatoire fixe : la meme mesure donne toujours le meme resultat.
% Ce nombre ne depend pas de la vitesse de la machine.
inferences(Strategie,Methode,Inferences) :-
    retractall(victoire(_)), assertz(victoire(Methode)),      % Choisit la methode de victoire.
    set_random(seed(42)),
    statistics(inferences,Avant),
    partie(Strategie,Strategie,_),                            % Une partie complete, sans affichage.
    statistics(inferences,Apres),
    Inferences is Apres-Avant,
    retractall(victoire(_)), assertz(victoire(dernierPion)).  % Remet la methode par defaut.

% --- 2. Tournoi : N parties entre deux strategies ---
% S1 commence la moitie des parties, S2 l'autre moitie. Graine aleatoire fixe :
% le meme tournoi donne toujours le meme resultat.
tournoi(S1,S2,N) :-
    set_random(seed(42)),
    Moitie is N // 2,
    findall(R,(between(1,Moitie,_),partie(S1,S2,R)),A),       % S1 joue x (commence).
    findall(R,(between(1,Moitie,_),partie(S2,S1,R)),B),       % S1 joue o.
    compter(x,A,XA), compter(o,A,OA),
    compter(x,B,XB), compter(o,B,OB),
    Victoires1 is XA+OB,                                      % S1 gagne avec x ou avec o.
    Victoires2 is OA+XB,
    Nuls is 2*Moitie-Victoires1-Victoires2,
    format('~w : ~w victoires~n',[S1,Victoires1]),
    format('Egalites : ~w~n',[Nuls]),
    format('~w : ~w victoires~n',[S2,Victoires2]).

% partie(StratX,StratO,Resultat) : une partie sans affichage, x commence ;
% Resultat = x, o ou egalite.
partie(StratX,StratO,Resultat) :-
    plateauInitial(Plateau),
    boucle(Plateau,x,StratX,StratO,Resultat).

boucle(Plateau,_,_,_,Resultat) :-
    gameover(Plateau,Resultat), !.
boucle(Plateau,Joueur,StratCourante,StratSuivante,Resultat) :-
    with_output_to(string(_),coupStrategie(StratCourante,Plateau,Joueur,Colonne)),
    jouerCoup(Plateau,Colonne,NouveauPlateau,Joueur),
    changer(Joueur,Adversaire),
    boucle(NouveauPlateau,Adversaire,StratSuivante,StratCourante,Resultat).

compter(X,Liste,Nombre) :- include(==(X),Liste,Trouves), length(Trouves,Nombre).
