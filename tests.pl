:- use_module(library(plunit)).
:- consult(puissance4).

% Lancement : swipl -g run_tests -t halt tests.pl

% Construit un plateau en jouant une suite de coups Colonne-Joueur depuis le plateau vide.
plateauApres(Coups,Plateau) :-
    plateauInitial(Vide),
    foldl(jouerUnCoup,Coups,Vide,Plateau).
jouerUnCoup(Colonne-Joueur,Avant,Apres) :-
    jouerCoup(Avant,Colonne,Apres,Joueur).

:- begin_tests(puissance4).

% 1. Gravite : les pions tombent en bas et s'empilent ; une colonne pleine est refusee.
test(gravite) :-
    plateauApres([3-x,3-o],Plateau),
    case(Plateau,6,3,x),                                      % Le premier pion est tout en bas,
    case(Plateau,5,3,o),                                      % le second juste au-dessus.
    plateauApres([1-x,1-o,1-x,1-o,1-x,1-o],Plein),
    \+ coupAutorise(Plein,1).                                 % 6 pions : la colonne 1 est pleine.

% 2. Victoire dans les 4 directions, et pas de victoire avec seulement 3 pions,
% avec les deux methodes de detection (premiere version et version actuelle).
test(victoire) :-
    forall(member(Methode,[partout,dernierPion]),
           ( retractall(victoire(_)), assertz(victoire(Methode)),
             plateauApres([1-x,2-x,3-x,4-x],Horizontale),      gagne(Horizontale,x),
             plateauApres([5-o,5-o,5-o,5-o],Verticale),        gagne(Verticale,o),
             plateauApres([1-x,2-o,2-x,3-o,3-o,3-x,4-o,4-o,4-o,4-x],Diagonale), gagne(Diagonale,x),
             plateauApres([7-x,6-o,6-x,5-o,5-o,5-x,4-o,4-o,4-o,4-x],Diagonale2), gagne(Diagonale2,x),
             plateauApres([1-x,2-x,3-x],Trois),                \+ gagne(Trois,_) )),
    retractall(victoire(_)), assertz(victoire(dernierPion)). % Remet la methode par defaut.

% 3. Plateau plein sans alignement : egalite.
test(egalite) :-
    Lignes = [[x,x,o,o,x,x,o],
              [o,o,x,x,o,o,x],
              [x,x,o,o,x,x,o],
              [o,o,x,x,o,o,x],
              [x,x,o,o,x,x,o],
              [o,o,x,x,o,o,x]],
    findall(Colonne-Pion,                                     % Remplit chaque colonne de bas en haut.
            ( between(1,7,Colonne), member(NumLigne,[6,5,4,3,2,1]),
              nth1(NumLigne,Lignes,Ligne), nth1(Colonne,Ligne,Pion) ),
            Coups),
    plateauApres(Coups,Plateau),
    gameover(Plateau,egalite).

% 4. Les IA jouent le coup gagnant quand il existe, et minmax/alphabeta bloquent l'adversaire.
test(iaCoupGagnantEtBlocage) :-
    plateauApres([1-x,1-o,2-x,2-o,3-x,3-o],Plateau),          % x (puis o) menace en colonne 4.
    forall(member(IA,[ia_gagnante,ia_minmax_simple,ia_alphabeta_simple,ia_alphabeta_tactique]),
           ( with_output_to(string(_),choisirCoup(IA,Plateau,x,Colonne)), Colonne == 4 )),
    plateauApres([1-o,7-x,2-o,7-x,3-o],Menace),               % o menace en colonne 4, x doit bloquer.
    forall(member(IA,[ia_minmax_simple,ia_alphabeta_simple,ia_alphabeta_tactique]),
           ( with_output_to(string(_),choisirCoup(IA,Menace,x,Colonne)), Colonne == 4 )).

% 5. AlphaBeta trouve exactement la meme valeur que minmax (elle coupe seulement des branches inutiles),
% avec les deux heuristiques.
test(alphaBetaMemeValeurQueMinMax) :-
    forall(( member(Heuristique,[simple,tactique]),
             member(Coups,[[],[4-x],[4-x,4-o,3-x],[4-x,3-o,5-x,2-o]]) ),
           ( plateauApres(Coups,Plateau),
             minmax(Heuristique,Plateau,x,o,4,ValeurMinMax),
             alphabeta(Heuristique,Plateau,x,o,4,-1000000,1000000,ValeurAlphaBeta),
             ValeurMinMax == ValeurAlphaBeta )).

:- end_tests(puissance4).
