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
    forall(member(Ligne,Plateau), forall(member(Case,Ligne), Case == -)).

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
    LigneDuBas == [-,-,x,-,-,-,-].

testPionsSEmpilent :-
    plateauApres([3-x,3-o],Plateau),
    nth1(6,Plateau,L6), nth1(3,L6,Bas),
    nth1(5,Plateau,L5), nth1(3,L5,Dessus),
    Bas == x, Dessus == o.

testJouerNeModifieQuUneCase :-
    plateauApres([5-o],Plateau),
    findall(L-C,(case(Plateau,L,C,V),V \== -),Occupees),
    Occupees == [6-5].

testJouerColonnePleineEchoue :-
    plateauApres([2-x,2-o,2-x,2-o,2-x,2-o],Plateau),
    \+ jouerCoup(Plateau,2,_,x).

testJoueurInvalideRefuse :-
    plateauInitial(Plateau),
    \+ jouerCoup(Plateau,1,_,-).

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

% --- Heuristique tactique --------------------------------------

testNombreAlignements :-
    findall([L,C,DL,DC],alignementPossible(L,C,DL,DC),A),
    length(A,69), sort(A,U), length(U,69).

testScoresAlignements :-
    scoreAlignement([x,-,-,-],x,1),
    scoreAlignement([x,x,-,-],x,10),
    scoreAlignement([x,x,x,-],x,100),
    scoreAlignement([o,o,o,-],x,-100),
    scoreAlignement([x,x,o,-],x,0),
    scoreAlignement([-,-,-,-],x,0).

testHeuristiquePlateauVide :-
    plateauInitial(P), heuristique(P,x,0).

testHeuristiqueCentreAvantage :-
    plateauApres([4-x,1-o],P),
    heuristique(P,x,V), V > 0.

testHeuristiqueAntisymetrique :-
    plateauApres([4-x,1-o,4-x,3-o,5-x],P),
    heuristique(P,x,X), heuristique(P,o,O), X =:= -O.

testGraviteH3 :-
    plateauInitial(P), caseJouable(P,6,4),
    \+ caseJouable(P,5,4),
    plateauApres([4-x],Q),
    caseJouable(Q,5,4), \+ caseJouable(Q,6,4).

testMenacesH3 :-
    plateauApres([1-x,2-x,3-x],P),
    scoreAlignementTactique(P,6,1,0,1,x,100),
    scoreAlignementTactique(P,6,1,0,1,o,-100),
    plateauApres([1-o,1-x,2-o,2-x,3-o,3-x],Q),
    scoreAlignementTactique(Q,5,1,0,1,x,25),
    scoreAlignementTactique(Q,5,1,0,1,o,-25),
    once(jouerCoup(Q,4,R,o)),
    scoreAlignementTactique(R,5,1,0,1,x,100).

% --- Evaluation ------------------------------------------------
testScoreVictoireDepasseHeuristique :-
    scoreVictoire(V), V > 69*100.

testEvaluationVictoire :-
    plateauApres([1-x,2-x,3-x,4-x],P),
    evaluation(P,x,V), scoreVictoire(V).

testEvaluationDefaite :-
    plateauApres([1-x,2-x,3-x,4-x],P),
    evaluation(P,o,V), scoreVictoire(S), V =:= -S.

testEvaluationVictoirePrimeSurPosition :-
    plateauApres([1-x,4-o,1-x,4-o,1-x,3-o,1-x],P),
    evaluation(P,x,V), scoreVictoire(V).

testEvaluationEgaliteVautZero :-
    plateauPleinSansGagnant(P), evaluation(P,x,0), evaluation(P,o,0).

testEvaluationVictoireSurPlateauPlein :-
    plateauPleinSansGagnant([L1,L2,L3,L4,L5,_]),
    evaluation([L1,L2,L3,L4,L5,[x,x,x,x,o,o,x]],x,V),
    scoreVictoire(V).

testEvaluationSansGagnantEgaleHeuristique :-
    plateauApres([4-x,1-o],P), evaluation(P,x,V), heuristique(P,x,H), V =:= H.

% --- IA minmax -------------------------------------------------
testIAMinMaxJoueAutorise :-
    plateauInitial(P), choisirCoup(ia_minmax,P,x,C), coupAutorise(P,C).

testIAMinMaxJoueCoupGagnant :-
    plateauApres([1-x,2-x,3-x],P), choisirCoup(ia_minmax,P,x,C), C == 4.

testIAMinMaxBloqueAdversaire :-
    plateauApres([1-o,2-o,3-o,7-x],P), choisirCoup(ia_minmax,P,x,C), C == 4.

testMinMaxPrefereVictoireRapide :-
    plateauApres([1-x,2-x,3-x,4-x],P), scoreVictoire(V),
    minmax(P,x,o,2,A), minmax(P,x,o,0,B), A =:= V+2, B =:= V.

testMinMaxDefaiteTardiveMoinsGrave :-
    plateauApres([1-o,2-o,3-o,4-o],P), scoreVictoire(V),
    minmax(P,x,x,2,A), minmax(P,x,x,0,B), A =:= -V-2, B =:= -V.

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
testChoixJoueurMinMax :- choixJoueur(4,ia_minmax).

% Tests rapides de recherche, sans imposer la profondeur 5.
testMinMaxH3 :-
    plateauApres([1-x,7-o,2-x,7-o,3-x,6-o],P),
    once(jouerCoup(P,4,V,x)), minmax(V,x,o,0,S), scoreVictoire(S),
    plateauApres([7-x,1-o,7-x,2-o,6-x,3-o],Q),
    once(jouerCoup(Q,4,B,x)), minmax(B,x,o,1,Bon),
    once(jouerCoup(Q,5,M,x)), minmax(M,x,o,1,Mauvais), Bon > Mauvais.

testsRapides :-
    once(testPlateauInitialDimensions), writeln('OK : testPlateauInitialDimensions'),
    once(testPlateauInitialVide), writeln('OK : testPlateauInitialVide'),
    once(testInitPoseLePlateau), writeln('OK : testInitPoseLePlateau'),
    once(testRemplacerDebut), writeln('OK : testRemplacerDebut'),
    once(testRemplacerMilieu), writeln('OK : testRemplacerMilieu'),
    once(testRemplacerFin), writeln('OK : testRemplacerFin'),
    once(testRemplacerHorsListe), writeln('OK : testRemplacerHorsListe'),
    once(testToutesColonnesAutoriseesAuDebut), writeln('OK : testToutesColonnesAutoriseesAuDebut'),
    once(testColonnePleineInterdite), writeln('OK : testColonnePleineInterdite'),
    once(testColonneHorsPlateauInterdite), writeln('OK : testColonneHorsPlateauInterdite'),
    once(testPionTombeEnBas), writeln('OK : testPionTombeEnBas'),
    once(testPionsSEmpilent), writeln('OK : testPionsSEmpilent'),
    once(testJouerNeModifieQuUneCase), writeln('OK : testJouerNeModifieQuUneCase'),
    once(testJouerColonnePleineEchoue), writeln('OK : testJouerColonnePleineEchoue'),
    once(testJoueurInvalideRefuse), writeln('OK : testJoueurInvalideRefuse'),
    once(testChangerJoueur), writeln('OK : testChangerJoueur'),
    once(testPasDeGagnantAuDebut), writeln('OK : testPasDeGagnantAuDebut'),
    once(testVictoireHorizontale), writeln('OK : testVictoireHorizontale'),
    once(testVictoireVerticale), writeln('OK : testVictoireVerticale'),
    once(testVictoireDiagonaleMontante), writeln('OK : testVictoireDiagonaleMontante'),
    once(testVictoireDiagonaleDescendante), writeln('OK : testVictoireDiagonaleDescendante'),
    once(testTroisAlignesNeSuffisentPas), writeln('OK : testTroisAlignesNeSuffisentPas'),
    once(testAlignementCoupeNeGagnePas), writeln('OK : testAlignementCoupeNeGagnePas'),
    once(testSeulLeBonJoueurGagne), writeln('OK : testSeulLeBonJoueurGagne'),
    once(testPartieEnCours), writeln('OK : testPartieEnCours'),
    once(testFinParVictoire), writeln('OK : testFinParVictoire'),
    once(testPlateauPleinSansGagnant), writeln('OK : testPlateauPleinSansGagnant'),
    once(testVictoirePrioritaireSurEgalite), writeln('OK : testVictoirePrioritaireSurEgalite'),
    once(testCoupGagnantHorizontal), writeln('OK : testCoupGagnantHorizontal'),
    once(testIAGagnanteJoueCoupGagnant), writeln('OK : testIAGagnanteJoueCoupGagnant'),
    once(testIAGagnanteSansCoupGagnantJoueAutorise), writeln('OK : testIAGagnanteSansCoupGagnantJoueAutorise'),
    once(testIAAleatoireJoueAutorise), writeln('OK : testIAAleatoireJoueAutorise'),
    once(testNombreAlignements), writeln('OK : testNombreAlignements'),
    once(testScoresAlignements), writeln('OK : testScoresAlignements'),
    once(testHeuristiquePlateauVide), writeln('OK : testHeuristiquePlateauVide'),
    once(testHeuristiqueCentreAvantage), writeln('OK : testHeuristiqueCentreAvantage'),
    once(testHeuristiqueAntisymetrique), writeln('OK : testHeuristiqueAntisymetrique'),
    once(testGraviteH3), writeln('OK : testGraviteH3'),
    once(testMenacesH3), writeln('OK : testMenacesH3'),
    once(testScoreVictoireDepasseHeuristique), writeln('OK : testScoreVictoireDepasseHeuristique'),
    once(testEvaluationVictoire), writeln('OK : testEvaluationVictoire'),
    once(testEvaluationDefaite), writeln('OK : testEvaluationDefaite'),
    once(testEvaluationVictoirePrimeSurPosition), writeln('OK : testEvaluationVictoirePrimeSurPosition'),
    once(testEvaluationEgaliteVautZero), writeln('OK : testEvaluationEgaliteVautZero'),
    once(testEvaluationVictoireSurPlateauPlein), writeln('OK : testEvaluationVictoireSurPlateauPlein'),
    once(testEvaluationSansGagnantEgaleHeuristique), writeln('OK : testEvaluationSansGagnantEgaleHeuristique'),
    once(testMinMaxPrefereVictoireRapide), writeln('OK : testMinMaxPrefereVictoireRapide'),
    once(testMinMaxDefaiteTardiveMoinsGrave), writeln('OK : testMinMaxDefaiteTardiveMoinsGrave'),
    once(testChoixJoueurMinMax), writeln('OK : testChoixJoueurMinMax'),
    once(testMinMaxH3), writeln('OK : testMinMaxH3').

testsComplets :-
    once(testsRapides), writeln('OK : testsRapides'),
    once(testIAMinMaxJoueAutorise), writeln('OK : testIAMinMaxJoueAutorise'),
    once(testIAMinMaxJoueCoupGagnant), writeln('OK : testIAMinMaxJoueCoupGagnant'),
    once(testIAMinMaxBloqueAdversaire), writeln('OK : testIAMinMaxBloqueAdversaire').
