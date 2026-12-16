/** <module> Experiences sur les IA

Mesure du cout d'une partie en inferences et tournois entre strategies.
Chargement : swipl puissance4.pl experiences.pl

Strategies : aleatoire, gagnante, mm(Heuristique,Profondeur) pour minmax et
ab(Heuristique,Profondeur) pour alphabeta, avec Heuristique = simple ou tactique.
*/

%!  coupStrategie(+Strategie, +Plateau, +Joueur, -Colonne) is det.
%
%   Colonne jouee par Joueur selon Strategie. Pour mm/2 et ab/2, fixe la
%   profondeur de l'algorithme avant le calcul.
coupStrategie(aleatoire,Plateau,Joueur,Colonne) :- choisirCoup(ia_aleatoire,Plateau,Joueur,Colonne).
coupStrategie(gagnante,Plateau,Joueur,Colonne)  :- choisirCoup(ia_gagnante,Plateau,Joueur,Colonne).
coupStrategie(mm(Heuristique,P),Plateau,Joueur,Colonne) :-
    retractall(profondeurMinMax(_)), assertz(profondeurMinMax(P)),
    meilleurCoup(minmax,Heuristique,Plateau,Joueur,Colonne).
coupStrategie(ab(Heuristique,P),Plateau,Joueur,Colonne) :-
    retractall(profondeurAlphaBeta(_)), assertz(profondeurAlphaBeta(P)),
    meilleurCoup(alphabeta,Heuristique,Plateau,Joueur,Colonne).

%!  inferences(+Strategie, +Methode, -Inferences) is det.
%
%   Nombre d'inferences d'une partie complete de Strategie contre elle-meme, avec la
%   methode de victoire Methode (partout ou dernierPion). La graine aleatoire est fixe,
%   le resultat est donc reproductible. Retablit dernierPion a la fin.
inferences(Strategie,Methode,Inferences) :-
    retractall(victoire(_)), assertz(victoire(Methode)),
    set_random(seed(42)),
    statistics(inferences,Avant),
    partie(Strategie,Strategie,_),
    statistics(inferences,Apres),
    Inferences is Apres-Avant,
    retractall(victoire(_)), assertz(victoire(dernierPion)).

%!  tournoi(+S1, +S2, +N) is det.
%
%   Joue N parties entre S1 et S2, chacune commencant la moitie des parties, et affiche
%   le nombre de victoires de chaque strategie et d'egalites. La graine aleatoire est fixe.
tournoi(S1,S2,N) :-
    set_random(seed(42)),
    Moitie is N // 2,
    findall(R,(between(1,Moitie,_),partie(S1,S2,R)),A),
    findall(R,(between(1,Moitie,_),partie(S2,S1,R)),B),
    compter(x,A,XA), compter(o,A,OA),
    compter(x,B,XB), compter(o,B,OB),
    Victoires1 is XA+OB,
    Victoires2 is OA+XB,
    Nuls is 2*Moitie-Victoires1-Victoires2,
    format('~w : ~w victoires~n',[S1,Victoires1]),
    format('Egalites : ~w~n',[Nuls]),
    format('~w : ~w victoires~n',[S2,Victoires2]).

%!  partie(+StratX, +StratO, -Resultat) is det.
%
%   Partie sans affichage ou x commence. Resultat vaut x, o ou egalite.
partie(StratX,StratO,Resultat) :-
    plateauInitial(Plateau),
    boucle(Plateau,x,StratX,StratO,Resultat).

%!  boucle(+Plateau, +Joueur, +StratCourante, +StratSuivante, -Resultat) is det.
%
%   Fait jouer les strategies a tour de role jusqu'a la fin de partie, sans affichage.
boucle(Plateau,_,_,_,Resultat) :-
    gameover(Plateau,Resultat), !.
boucle(Plateau,Joueur,StratCourante,StratSuivante,Resultat) :-
    with_output_to(string(_),coupStrategie(StratCourante,Plateau,Joueur,Colonne)),
    jouerCoup(Plateau,Colonne,NouveauPlateau,Joueur),
    changer(Joueur,Adversaire),
    boucle(NouveauPlateau,Adversaire,StratSuivante,StratCourante,Resultat).

%!  compter(+X, +Liste, -Nombre) is det.
%
%   Nombre d'occurrences de X dans Liste.
compter(X,Liste,Nombre) :- include(==(X),Liste,Trouves), length(Trouves,Nombre).
