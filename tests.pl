:- consult(puissance4).

% Construit un plateau en jouant une suite de coups Colonne-Joueur
% a partir du plateau vide.
plateauApres(Coups,Plateau) :-
    plateauInitial(Vide),
    jouerSuite(Coups,Vide,Plateau).
jouerSuite([],Plateau,Plateau).
jouerSuite([Colonne-Joueur|Reste],Avant,Apres) :-
    once(jouerCoup(Avant,Colonne,Milieu,Joueur)),
    jouerSuite(Reste,Milieu,Apres).

% Plateau plein sans aucun alignement de quatre.
plateauPleinSansGagnant([
    [x,x,o,o,x,x,o],
    [o,o,x,x,o,o,x],
    [x,x,o,o,x,x,o],
    [o,o,x,x,o,o,x],
    [x,x,o,o,x,x,o],
    [o,o,x,x,o,o,x]
]).

% --- Plateau ---------------------------------------------------

testPlateauInitialDimensions :-
    plateauInitial(Plateau),
    length(Plateau,6),
    forall(member(Ligne,Plateau), length(Ligne,7)).

testPlateauInitialVide :-
    plateauInitial(Plateau),
    forall(member(Ligne,Plateau), forall(member(Case,Ligne), Case == e)).

testInitPoseLePlateau :-
    init, plateau(Plateau), plateauInitial(Vide),
    Plateau == Vide.

% --- Remplacer -------------------------------------------------

testRemplacerDebut :-
    remplacer(1,[a,b,c],z,L), L == [z,b,c].

testRemplacerMilieu :-
    remplacer(2,[a,b,c],z,L), L == [a,z,c].

testRemplacerFin :-
    remplacer(3,[a,b,c],z,L), L == [a,b,z].

testRemplacerHorsListe :-
    \+ remplacer(4,[a,b,c],z,_).

% --- Coups -----------------------------------------------------

testToutesColonnesAutoriseesAuDebut :-
    plateauInitial(Plateau),
    findall(C,coupAutorise(Plateau,C),Coups),
    Coups == [1,2,3,4,5,6,7].

testColonnePleineInterdite :-
    plateauApres([1-x,1-o,1-x,1-o,1-x,1-o],Plateau),
    \+ coupAutorise(Plateau,1).

testColonneHorsPlateauInterdite :-
    plateauInitial(Plateau),
    \+ coupAutorise(Plateau,8).

testPionTombeEnBas :-
    plateauApres([3-x],Plateau),
    nth1(6,Plateau,LigneDuBas),
    LigneDuBas == [e,e,x,e,e,e,e].

testPionsSEmpilent :-
    plateauApres([3-x,3-o],Plateau),
    nth1(6,Plateau,L6), nth1(3,L6,Bas),
    nth1(5,Plateau,L5), nth1(3,L5,Dessus),
    Bas == x, Dessus == o.

testJouerNeModifieQuUneCase :-
    plateauApres([5-o],Plateau),
    findall(L-C,(case(Plateau,L,C,V),V \== e),Occupees),
    Occupees == [6-5].

testJouerColonnePleineEchoue :-
    plateauApres([2-x,2-o,2-x,2-o,2-x,2-o],Plateau),
    \+ jouerCoup(Plateau,2,_,x).

testJoueurInvalideRefuse :-
    plateauInitial(Plateau),
    \+ jouerCoup(Plateau,1,_,e).

testChangerJoueur :-
    changer(x,o), changer(o,x).

% --- Victoire --------------------------------------------------

testPasDeGagnantAuDebut :-
    plateauInitial(Plateau),
    \+ gagne(Plateau,_).

testVictoireHorizontale :-
    plateauApres([1-x,2-x,3-x,4-x],Plateau),
    gagne(Plateau,x).

testVictoireVerticale :-
    plateauApres([7-o,7-o,7-o,7-o],Plateau),
    gagne(Plateau,o).

% Diagonale montante vers la droite : (6,1) (5,2) (4,3) (3,4).
testVictoireDiagonaleMontante :-
    plateauApres([1-x,
                  2-o,2-x,
                  3-o,3-o,3-x,
                  4-o,4-o,4-o,4-x],Plateau),
    gagne(Plateau,x).

% Diagonale descendante vers la droite : (3,1) (4,2) (5,3) (6,4).
testVictoireDiagonaleDescendante :-
    plateauApres([4-o,
                  3-x,3-o,
                  2-x,2-x,2-o,
                  1-x,1-x,1-x,1-o],Plateau),
    gagne(Plateau,o).

testTroisAlignesNeSuffisentPas :-
    plateauApres([1-x,2-x,3-x],Plateau),
    \+ gagne(Plateau,x).

testAlignementCoupeNeGagnePas :-
    plateauApres([1-x,2-x,3-o,4-x,5-x],Plateau),
    \+ gagne(Plateau,x).

testSeulLeBonJoueurGagne :-
    plateauApres([1-x,2-x,3-x,4-x],Plateau),
    \+ gagne(Plateau,o).

% --- Fin de partie ---------------------------------------------

testPartieEnCours :-
    plateauApres([1-x,2-o],Plateau),
    \+ gameover(Plateau,_).

testFinParVictoire :-
    plateauApres([1-o,1-o,1-o,1-o],Plateau),
    gameover(Plateau,Resultat),
    Resultat == o.

testPlateauPleinSansGagnant :-
    plateauPleinSansGagnant(Plateau),
    \+ gagne(Plateau,_),
    gameover(Plateau,Resultat),
    Resultat == egalite.

testVictoirePrioritaireSurEgalite :-
    plateauPleinSansGagnant(Plein),
    % On force un alignement de x sur la ligne du bas.
    Plein = [L1,L2,L3,L4,L5,_],
    Plateau = [L1,L2,L3,L4,L5,[x,x,x,x,o,o,x]],
    gameover(Plateau,Resultat),
    Resultat == x.

% --- IA et coups gagnants --------------------------------------

testCoupGagnantHorizontal :-
    plateauApres([1-x,2-x,3-x],Plateau),
    coupGagnant(Plateau,x,Colonne),
    Colonne == 4.

testIAGagnanteJoueCoupGagnant :-
    plateauApres([1-x,2-x,3-x],Plateau),
    choisirCoup(ia_gagnante,Plateau,x,Colonne),
    Colonne == 4.

testIAGagnanteSansCoupGagnantJoueAutorise :-
    plateauApres([1-x,2-o],Plateau),
    choisirCoup(ia_gagnante,Plateau,x,Colonne),
    coupAutorise(Plateau,Colonne).

testIAAleatoireJoueAutorise :-
    plateauInitial(Plateau),
    choisirCoup(ia_aleatoire,Plateau,x,Colonne),
    coupAutorise(Plateau,Colonne).

% --- Heuristique -----------------------------------------------

% Nombre d'alignements de 4 cases (dans le plateau) qui passent par la case.
nombreAlignements(NumLigne,Colonne,Nombre) :-
    findall(Debut,
            ( direction(DL,DC), between(0,3,Decalage),
              L0 is NumLigne-Decalage*DL, C0 is Colonne-Decalage*DC,
              L3 is L0+3*DL, C3 is C0+3*DC,
              between(1,6,L0), between(1,7,C0),
              between(1,6,L3), between(1,7,C3),
              Debut = L0-C0-DL-DC ),
            Alignements),
    length(Alignements,Nombre).

testMatricePoidsDimensions :-
    matricePoids(Matrice),
    length(Matrice,6),
    forall(member(Ligne,Matrice), length(Ligne,7)).

testPoidsEgalNombreAlignements :-
    forall(( between(1,6,L), between(1,7,C) ),
           ( poids(L,C,Poids), nombreAlignements(L,C,Poids) )).

testHeuristiquePlateauVide :-
    plateauInitial(Plateau),
    heuristique(Plateau,x,Valeur),
    Valeur =:= 0.

% x au centre du bas (poids 7), o dans le coin du bas (poids 3).
testHeuristiqueCentreAvantage :-
    plateauApres([4-x,1-o],Plateau),
    heuristique(Plateau,x,Valeur),
    Valeur =:= 4.

testHeuristiqueAntisymetrique :-
    plateauApres([4-x,1-o,4-x,3-o,5-x],Plateau),
    heuristique(Plateau,x,ValeurX),
    heuristique(Plateau,o,ValeurO),
    ValeurX =:= -ValeurO.

% --- Evaluation ------------------------------------------------

testScoreVictoireDepasseHeuristique :-
    matricePoids(Matrice),
    flatten(Matrice,Poids),
    sum_list(Poids,Total),
    scoreVictoire(Victoire),
    Victoire > Total.

testEvaluationVictoire :-
    plateauApres([1-x,2-x,3-x,4-x],Plateau),
    evaluation(Plateau,x,Valeur),
    scoreVictoire(Victoire),
    Valeur =:= Victoire.

testEvaluationDefaite :-
    plateauApres([1-x,2-x,3-x,4-x],Plateau),
    evaluation(Plateau,o,Valeur),
    scoreVictoire(Victoire),
    Valeur =:= -Victoire.

% Victoire de x sur les bords (colonne 1) alors que o tient le centre :
% la victoire l'emporte quand meme sur l'heuristique.
testEvaluationVictoirePrimeSurPosition :-
    plateauApres([1-x,4-o,1-x,4-o,1-x,3-o,1-x],Plateau),
    heuristique(Plateau,x,Heuristique), Heuristique < 0,
    evaluation(Plateau,x,Valeur),
    scoreVictoire(Victoire),
    Valeur =:= Victoire.

testEvaluationEgaliteVautZero :-
    plateauPleinSansGagnant(Plateau),
    evaluation(Plateau,x,ValeurX),
    evaluation(Plateau,o,ValeurO),
    ValeurX =:= 0, ValeurO =:= 0.

% Plateau plein mais gagne par x : la victoire prime sur l'egalite.
testEvaluationVictoireSurPlateauPlein :-
    plateauPleinSansGagnant(Plein),
    Plein = [L1,L2,L3,L4,L5,_],
    Plateau = [L1,L2,L3,L4,L5,[x,x,x,x,o,o,x]],
    evaluation(Plateau,x,Valeur),
    scoreVictoire(Victoire),
    Valeur =:= Victoire.

testEvaluationSansGagnantEgaleHeuristique :-
    plateauApres([4-x,1-o],Plateau),
    evaluation(Plateau,x,Valeur),
    heuristique(Plateau,x,Heuristique),
    Valeur =:= Heuristique.

% --- IA minmax -------------------------------------------------

testIAMinMaxJoueAutorise :-
    plateauInitial(Plateau),
    choisirCoup(ia_minmax,Plateau,x,Colonne),
    coupAutorise(Plateau,Colonne).

testIAMinMaxJoueCoupGagnant :-
    plateauApres([1-x,2-x,3-x],Plateau),
    choisirCoup(ia_minmax,Plateau,x,Colonne),
    Colonne == 4.

% o menace de gagner en colonne 4 : x doit bloquer.
testIAMinMaxBloqueAdversaire :-
    plateauApres([1-o,2-o,3-o,7-x],Plateau),
    choisirCoup(ia_minmax,Plateau,x,Colonne),
    Colonne == 4.

% Une victoire trouvee plus tot (plus de profondeur restante) vaut plus.
testMinMaxPrefereVictoireRapide :-
    plateauApres([1-x,2-x,3-x,4-x],Plateau),
    scoreVictoire(Victoire),
    minmax(Plateau,x,o,2,ValeurTot),
    minmax(Plateau,x,o,0,ValeurTard),
    ValeurTot =:= Victoire+2,
    ValeurTard =:= Victoire.

testMinMaxDefaiteTardiveMoinsGrave :-
    plateauApres([1-o,2-o,3-o,4-o],Plateau),
    scoreVictoire(Victoire),
    minmax(Plateau,x,x,2,ValeurTot),
    minmax(Plateau,x,x,0,ValeurTard),
    ValeurTot =:= -Victoire-2,
    ValeurTard =:= -Victoire.

testChoixJoueurMinMax :-
    choixJoueur(4,Strategie),
    Strategie == ia_minmax.

% --- IA alpha-beta ---------------------------------------------

% Positions de test variees : debut de partie, menaces, partie avancee.
positionTest([]).
positionTest([4-x,1-o]).
positionTest([1-x,2-x,3-x]).
positionTest([1-o,2-o,3-o,7-x]).
positionTest([4-x,4-o,3-x,5-o,3-x,3-o,2-x]).
positionTest([4-x,4-o,4-x,4-o,3-x,5-o,5-x,3-o,2-x,6-o,6-x]).

% Avec la fenetre complete ]-infini,+infini[, alpha-beta donne exactement la valeur
% du minmax, quel que soit le joueur qui doit jouer et la profondeur.
testAlphaBetaEgalMinMax :-
    infini(Infini), MoinsInfini is -Infini,
    forall(( positionTest(Coups), plateauApres(Coups,Plateau),
             member(Joueur,[x,o]), member(Courant,[x,o]),
             between(0,4,Profondeur) ),
           ( minmax(Plateau,Joueur,Courant,Profondeur,ValeurMinMax),
             alphabeta(Plateau,Joueur,Courant,Profondeur,
                       MoinsInfini,Infini,ValeurAlphaBeta),
             ValeurAlphaBeta =:= ValeurMinMax )).

% Si la vraie valeur est hors de la fenetre, alpha-beta renvoie une borne du bon cote.
testAlphaBetaRespecteLaFenetre :-
    infini(Infini), MoinsInfini is -Infini,
    forall(( positionTest(Coups), plateauApres(Coups,Plateau),
             member(Courant,[x,o]) ),
           ( minmax(Plateau,x,Courant,3,V),
             VMoins is V-1, VPlus is V+1,
             alphabeta(Plateau,x,Courant,3,V,Infini,R1), R1 =< V,          % V =< Alpha
             alphabeta(Plateau,x,Courant,3,MoinsInfini,V,R2), R2 >= V,     % V >= Beta
             alphabeta(Plateau,x,Courant,3,VMoins,VPlus,R3), R3 =:= V )).  % V dans la fenetre

testOrdreColonnesCentreDAbord :-
    plateauInitial(Plateau),
    coupsOrdonnes(Plateau,Coups),
    Coups == [4,3,5,2,6,1,7].

testOrdreColonnesSansColonnePleine :-
    plateauApres([4-x,4-o,4-x,4-o,4-x,4-o],Plateau),
    coupsOrdonnes(Plateau,Coups),
    Coups == [3,5,2,6,1,7].

testIAAlphaBetaJoueAutorise :-
    plateauInitial(Plateau),
    choisirCoup(ia_alphabeta,Plateau,x,Colonne),
    coupAutorise(Plateau,Colonne).

testIAAlphaBetaJoueCoupGagnant :-
    plateauApres([1-x,2-x,3-x],Plateau),
    choisirCoup(ia_alphabeta,Plateau,x,Colonne),
    Colonne == 4.

% o menace de gagner en colonne 4 : x doit bloquer.
testIAAlphaBetaBloqueAdversaire :-
    plateauApres([1-o,2-o,3-o,7-x],Plateau),
    choisirCoup(ia_alphabeta,Plateau,x,Colonne),
    Colonne == 4.

% A profondeur egale, le coup choisi par alpha-beta fait toujours partie des
% meilleurs coups du minmax, avec la meme valeur. (La comparaison se fait a
% profondeur 4 : un minmax a la profondeur de l'IA alpha-beta serait trop lent.)
testCoupAlphaBetaEstUnMeilleurCoupMinMax :-
    Profondeur = 4, ProfondeurRestante is Profondeur-1,
    forall(( positionTest(Coups), plateauApres(Coups,Plateau),
             \+ gameover(Plateau,_), member(Joueur,[x,o]) ),
           ( changer(Joueur,Adversaire),
             findall(Valeur-Coup,
                     ( coupAutorise(Plateau,Coup),
                       jouerCoup(Plateau,Coup,NouveauPlateau,Joueur),
                       minmax(NouveauPlateau,Joueur,Adversaire,
                              ProfondeurRestante,Valeur) ),
                     CoupsEvalues),
             max_member(Meilleure-_,CoupsEvalues),
             coupAlphaBeta(Plateau,Joueur,Profondeur,Colonne,ValeurAlphaBeta),
             ValeurAlphaBeta =:= Meilleure,
             memberchk(Meilleure-Colonne,CoupsEvalues) )).

% Les ex aequo sont departages au hasard : sur le plateau vide a profondeur 5,
% les colonnes 2, 4 et 6 ont la meme valeur minmax et doivent toutes sortir.
testCoupAlphaBetaDepartageAuHasard :-
    plateauInitial(Plateau),
    findall(Colonne,( between(1,30,_),
                      coupAlphaBeta(Plateau,x,5,Colonne,_) ),Colonnes),
    sort(Colonnes,ColonnesDistinctes),
    ColonnesDistinctes == [2,4,6].

% L'elagage permet a l'IA alpha-beta de regarder plus loin que l'IA minmax.
testProfondeurAlphaBetaSuperieureMinMax :-
    profondeurAlphaBeta(ProfondeurAlphaBeta),
    profondeurMinMax(ProfondeurMinMax),
    ProfondeurAlphaBeta > ProfondeurMinMax.

testChoixJoueurAlphaBeta :-
    choixJoueur(5,Strategie),
    Strategie == ia_alphabeta.
