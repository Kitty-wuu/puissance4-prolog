/** <module> Puissance 4

Jeu de Puissance 4 avec menu, joueur humain, IA aleatoire, IA avec coup gagnant,
IA minmax et IA alphabeta, chacune avec l'heuristique simple ou tactique.
*/
:- use_module(library(random)).
:- dynamic plateau/1.
:- dynamic profondeurMinMax/1.
:- dynamic profondeurAlphaBeta/1.
:- dynamic victoire/1.
:- discontiguous choisirCoup/4.
:- discontiguous heuristique/4.

%!  plateauInitial(-Plateau) is det.
%
%   Plateau vide de 6 lignes x 7 colonnes, sous la forme p(C1,...,C42,DernierCoup).
%   Les 42 cases sont rangees ligne par ligne, du haut vers le bas, et valent
%   - (vide), x ou o. Le 43e argument est la colonne du dernier coup joue (0 au depart).
plateauInitial(Plateau) :- length(Cases,42),
                           maplist(=(-),Cases),
                           append(Cases,[0],Arguments),
                           Plateau =.. [p|Arguments].

%!  dernierCoup(+Plateau, -Colonne) is det.
%
%   Colonne du dernier coup joue sur Plateau.
dernierCoup(Plateau,Colonne) :- arg(43,Plateau,Colonne).

%!  case(+Plateau, ?NumLigne, ?Colonne, ?Contenu) is nondet.
%
%   Contenu de la case (NumLigne,Colonne), stockee dans l'argument (NumLigne-1)*7+Colonne.
case(Plateau,NumLigne,Colonne,Contenu) :-
    between(1,6,NumLigne),
    between(1,7,Colonne),
    Indice is (NumLigne-1)*7+Colonne,
    arg(Indice,Plateau,Contenu).

%!  init is det.
%
%   Remplace le plateau courant de la base par un plateau vide.
init :- plateauInitial(Plateau),
        retractall(plateau(_)),
        assertz(plateau(Plateau)).

%!  afficher(+Plateau) is det.
%
%   Affiche Plateau ligne par ligne, avec les numeros de colonnes.
afficher(Plateau) :-
    writeln('  1 2 3 4 5 6 7'),
    forall(between(1,6,NumLigne),
           ( write('| '),
             forall(case(Plateau,NumLigne,_,Case),
                    format('~w ',[Case])),
             writeln('|') )),
    nl.

%!  coupAutorise(+Plateau, ?Colonne) is nondet.
%
%   Vrai si Colonne est comprise entre 1 et 7 et que sa case du haut est vide.
coupAutorise(Plateau,Colonne) :-
    between(1,7,Colonne),
    arg(Colonne,Plateau,-).

%!  changer(+Joueur, -Adversaire) is det.
%
%   Adversaire de Joueur.
changer(x,o).
changer(o,x).

%!  remplacer(+Position, +Liste, +Valeur, -NouvelleListe) is det.
%
%   NouvelleListe est Liste dont l'element numero Position (a partir de 1) vaut Valeur.
remplacer(1,[_|Reste],Valeur,[Valeur|Reste]) :- !.
remplacer(Position,[Tete|Reste],Valeur,[Tete|NouveauReste]) :-
    Position > 1,
    PositionSuivante is Position-1,
    remplacer(PositionSuivante,Reste,Valeur,NouveauReste).

%!  jouerCoup(+Plateau, +Colonne, -NouveauPlateau, +Joueur) is semidet.
%
%   NouveauPlateau est Plateau avec un pion de Joueur dans la case vide la plus basse
%   de Colonne, et Colonne comme dernier coup. Echoue si Colonne n'est pas jouable.
jouerCoup(Plateau,Colonne,NouveauPlateau,Joueur) :-
    coupAutorise(Plateau,Colonne),
    member(NumLigne,[6,5,4,3,2,1]),
    case(Plateau,NumLigne,Colonne,-), !,
    Indice is (NumLigne-1)*7+Colonne,
    Plateau =.. [p|Arguments],
    remplacer(Indice,Arguments,Joueur,Arguments1),
    remplacer(43,Arguments1,Colonne,Arguments2),
    NouveauPlateau =.. [p|Arguments2].

%!  direction(?DeltaLigne, ?DeltaColonne) is nondet.
%
%   Les quatre directions d'alignement : horizontale, verticale et les deux diagonales.
direction(0,1).
direction(1,0).
direction(1,1).
direction(1,-1).

%!  victoire(?Methode) is det.
%
%   Methode de detection de victoire utilisee par gagne/2 : partout ou dernierPion.
victoire(dernierPion).

%!  gagne(+Plateau, ?Joueur) is semidet.
%
%   Vrai si Joueur a aligne 4 pions sur Plateau, selon la methode de victoire/1.
gagne(Plateau,Joueur) :-
    victoire(Methode),
    gagne(Methode,Plateau,Joueur).

%!  gagne(+Methode, +Plateau, ?Joueur) is semidet.
%
%   Detection de victoire selon Methode :
%   - partout : cherche un alignement de 4 a partir de chaque pion du plateau ;
%   - dernierPion : cherche un alignement passant par le dernier pion joue.
%   Les deux methodes donnent le meme resultat.
gagne(partout,Plateau,Joueur) :-
    member(Joueur,[x,o]),
    case(Plateau,NumLigne,Colonne,Joueur),
    direction(DeltaLigne,DeltaColonne),
    forall(between(1,3,Pas),
           ( LigneSuivante is NumLigne+Pas*DeltaLigne,
             ColonneSuivante is Colonne+Pas*DeltaColonne,
             case(Plateau,LigneSuivante,ColonneSuivante,Joueur) )),
    !.
gagne(dernierPion,Plateau,Joueur) :-
    dernierCoup(Plateau,Colonne),
    member(NumLigne,[1,2,3,4,5,6]),
    case(Plateau,NumLigne,Colonne,Pion), Pion \== (-), !,     % Pion le plus haut de la colonne : le dernier pose.
    Joueur = Pion,
    direction(DeltaLigne,DeltaColonne),
    pionsAlignes(Plateau,NumLigne,Colonne,DeltaLigne,DeltaColonne,Joueur,Avant),
    MoinsDeltaLigne is -DeltaLigne, MoinsDeltaColonne is -DeltaColonne,
    pionsAlignes(Plateau,NumLigne,Colonne,MoinsDeltaLigne,MoinsDeltaColonne,Joueur,Apres),
    Avant+Apres >= 3, !.

%!  pionsAlignes(+Plateau, +NumLigne, +Colonne, +DeltaLigne, +DeltaColonne, +Joueur, -Nombre) is det.
%
%   Nombre de pions consecutifs de Joueur apres la case (NumLigne,Colonne)
%   dans la direction (DeltaLigne,DeltaColonne).
pionsAlignes(Plateau,NumLigne,Colonne,DeltaLigne,DeltaColonne,Joueur,Nombre) :-
    LigneSuivante is NumLigne+DeltaLigne,
    ColonneSuivante is Colonne+DeltaColonne,
    ( case(Plateau,LigneSuivante,ColonneSuivante,Joueur) ->
        pionsAlignes(Plateau,LigneSuivante,ColonneSuivante,DeltaLigne,DeltaColonne,Joueur,Reste),
        Nombre is Reste+1
    ; Nombre = 0 ).

%!  gameover(+Plateau, -Resultat) is semidet.
%
%   Resultat vaut le gagnant (x ou o), ou egalite si le plateau est plein.
%   La victoire est prioritaire sur l'egalite. Echoue si la partie continue.
gameover(Plateau,Resultat) :- gagne(Plateau,Gagnant), !, Resultat = Gagnant.
gameover(Plateau,egalite) :- \+ coupAutorise(Plateau,_).

%!  matricePoids(-Matrice) is det.
%
%   Poids de chaque case : nombre d'alignements de 4 qui la traversent.
matricePoids([[3,4, 5, 7, 5,4,3],
              [4,6, 8,10, 8,6,4],
              [5,8,11,13,11,8,5],
              [5,8,11,13,11,8,5],
              [4,6, 8,10, 8,6,4],
              [3,4, 5, 7, 5,4,3]]).

%!  poids(+NumLigne, +Colonne, -Poids) is det.
%
%   Poids de la case (NumLigne,Colonne) dans matricePoids/1.
poids(NumLigne,Colonne,Poids) :-
    matricePoids(Matrice),
    nth1(NumLigne,Matrice,Ligne),
    nth1(Colonne,Ligne,Poids).

%!  scorePoids(+Plateau, +Joueur, -Score) is det.
%
%   Somme des poids des cases occupees par Joueur.
scorePoids(Plateau,Joueur,Score) :-
    findall(Poids,(case(Plateau,NumLigne,Colonne,Joueur),
                   poids(NumLigne,Colonne,Poids)),ListePoids),
    sum_list(ListePoids,Score).

%!  heuristique(+Nom, +Plateau, +Joueur, -Valeur) is det.
%
%   Valeur de Plateau pour Joueur selon l'heuristique Nom (simple ou tactique).
%   Une valeur positive indique un avantage pour Joueur.
%   - simple : difference des scorePoids/3 de Joueur et de son adversaire ;
%   - tactique : somme des scores des 69 alignements de 4 cases du plateau.
heuristique(simple,Plateau,Joueur,Valeur) :-
    changer(Joueur,Adversaire),
    scorePoids(Plateau,Joueur,ScoreJoueur),
    scorePoids(Plateau,Adversaire,ScoreAdversaire),
    Valeur is ScoreJoueur-ScoreAdversaire.

%!  alignementPossible(?L, ?C, ?DL, ?DC) is nondet.
%
%   Alignement de 4 cases contenu dans le plateau, partant de (L,C) dans la direction (DL,DC).
alignementPossible(L,C,DL,DC) :-
    between(1,6,L), between(1,7,C), direction(DL,DC),
    LF is L+3*DL, CF is C+3*DC,
    between(1,6,LF), between(1,7,CF).

%!  contenuAlignement(+Plateau, +L, +C, +DL, +DC, -Contenu) is det.
%
%   Liste des 4 cases de l'alignement partant de (L,C) dans la direction (DL,DC).
contenuAlignement(Plateau,L,C,DL,DC,Contenu) :-
    findall(Pion,
        (between(0,3,I), LI is L+I*DL, CI is C+I*DC,
         case(Plateau,LI,CI,Pion)), Contenu).

%!  poidsAlignement(+NombrePions, -Poids) is det.
%
%   Poids d'un alignement contenant NombrePions pions d'un seul joueur.
poidsAlignement(0,0).
poidsAlignement(1,1).
poidsAlignement(2,10).
poidsAlignement(3,100).
poidsAlignement(4,0).                                         % Victoire traitee par evaluation/4.

%!  compterPions(+Contenu, +Joueur, -Nombre) is det.
%
%   Nombre de pions de Joueur dans la liste Contenu.
compterPions(Contenu,Joueur,Nombre) :-
    findall(Joueur,member(Joueur,Contenu),Pions),
    length(Pions,Nombre).

%!  scoreAlignement(+Contenu, +Joueur, -Score) is det.
%
%   Score d'un alignement pour Joueur : positif s'il ne contient que des pions de Joueur,
%   negatif s'il ne contient que des pions de l'adversaire, 0 s'il contient les deux.
scoreAlignement(Contenu,Joueur,Score) :-
    changer(Joueur,Adversaire),
    compterPions(Contenu,Joueur,N1),
    compterPions(Contenu,Adversaire,N2),
    ( N1 =:= 0 -> poidsAlignement(N2,Poids), Score is -Poids
    ; N2 =:= 0 -> poidsAlignement(N1,Score)
    ; Score = 0 ).

%!  caseJouable(+Plateau, +L, +C) is semidet.
%
%   Vrai si la case (L,C) est vide et situee en bas du plateau ou au-dessus d'un pion.
caseJouable(Plateau,L,C) :-
    case(Plateau,L,C,-),
    ( L =:= 6 -> true
    ; Dessous is L+1,
      case(Plateau,Dessous,C,Pion), Pion \== (-) ).

%!  scoreAlignementTactique(+Plateau, +L, +C, +DL, +DC, +Joueur, -Score) is det.
%
%   Score de l'alignement pour Joueur, divise par 4 pour une menace de 3 pions
%   dont la case manquante n'est pas encore jouable.
scoreAlignementTactique(Plateau,L,C,DL,DC,Joueur,Score) :-
    contenuAlignement(Plateau,L,C,DL,DC,Contenu),
    scoreAlignement(Contenu,Joueur,Base),
    ( abs(Base) =:= 100 ->
        nth0(I,Contenu,-),
        LV is L+I*DL, CV is C+I*DC,
        ( caseJouable(Plateau,LV,CV) -> Score = Base
        ; Score is Base // 4 )
    ; Score = Base ).

heuristique(tactique,Plateau,Joueur,Valeur) :-
    findall(Score,
        (alignementPossible(L,C,DL,DC),
         scoreAlignementTactique(Plateau,L,C,DL,DC,Joueur,Score)),
        Scores),
    sum_list(Scores,Valeur).

%!  evaluation(+Heuristique, +Plateau, +Joueur, -Valeur) is det.
%
%   Valeur de Plateau pour Joueur : 10000 en cas de victoire, -10000 en cas de defaite,
%   0 en cas d'egalite, sinon la valeur de l'heuristique. 10000 depasse la valeur
%   maximale des heuristiques (276 pour simple, 6900 pour tactique).
evaluation(Heuristique,Plateau,Joueur,Valeur) :-
    changer(Joueur,Adversaire),
    ( gagne(Plateau,Joueur) -> Valeur = 10000
    ; gagne(Plateau,Adversaire) -> Valeur = -10000
    ; \+ coupAutorise(Plateau,_) -> Valeur = 0
    ; heuristique(Heuristique,Plateau,Joueur,Valeur)
    ).

%!  lireEntier(-N) is det.
%
%   Lit un entier au clavier. Termine le programme en fin d'entree.
%
%   @throws saisie_invalide si la saisie n'est pas un entier.
lireEntier(N) :-
    catch(read(N),_,throw(saisie_invalide)),
    ( N == end_of_file -> halt
    ; integer(N) -> true
    ; throw(saisie_invalide) ).

%!  choisirCoup(+Strategie, +Plateau, +Joueur, -Colonne) is det.
%
%   Colonne jouee par Joueur selon Strategie :
%   - humain : saisie au clavier, redemandee tant qu'elle est invalide ;
%   - ia_aleatoire : colonne jouable tiree au hasard ;
%   - ia_gagnante : coup gagnant s'il existe, sinon coup aleatoire ;
%   - ia_minmax_simple, ia_minmax_tactique, ia_alphabeta_simple, ia_alphabeta_tactique :
%     meilleur coup selon meilleurCoup/5.
choisirCoup(humain,Plateau,Joueur,Colonne) :-
    format('Joueur ~w - colonne (1-7, suivi d''un point, ex: 4.) : ',[Joueur]),
    catch(lireEntier(Choix),saisie_invalide,Choix = 0),
    ( coupAutorise(Plateau,Choix) -> Colonne = Choix
    ; writeln('Colonne invalide ou pleine, recommencez.'),
      choisirCoup(humain,Plateau,Joueur,Colonne) ).

choisirCoup(ia_aleatoire,Plateau,_Joueur,Colonne) :-
    findall(Coup,coupAutorise(Plateau,Coup),CoupsPossibles),
    random_member(Colonne,CoupsPossibles).

choisirCoup(ia_gagnante,Plateau,Joueur,Colonne) :-
    coupAutorise(Plateau,Colonne),
    jouerCoup(Plateau,Colonne,NouveauPlateau,Joueur),
    gagne(NouveauPlateau,Joueur), !.
choisirCoup(ia_gagnante,Plateau,Joueur,Colonne) :-
    choisirCoup(ia_aleatoire,Plateau,Joueur,Colonne).

%!  profondeurMinMax(?Profondeur) is det.
%
%   Nombre de demi-coups explores par minmax.
profondeurMinMax(5).

%!  profondeurAlphaBeta(?Profondeur) is det.
%
%   Nombre de demi-coups explores par alphabeta.
profondeurAlphaBeta(7).

%!  profondeur(+Algo, -Profondeur) is det.
%
%   Profondeur d'exploration de l'algorithme Algo (minmax ou alphabeta).
profondeur(minmax,Profondeur) :- profondeurMinMax(Profondeur).
profondeur(alphabeta,Profondeur) :- profondeurAlphaBeta(Profondeur).

choisirCoup(ia_minmax_simple,Plateau,Joueur,Colonne) :-
    meilleurCoup(minmax,simple,Plateau,Joueur,Colonne).
choisirCoup(ia_minmax_tactique,Plateau,Joueur,Colonne) :-
    meilleurCoup(minmax,tactique,Plateau,Joueur,Colonne).
choisirCoup(ia_alphabeta_simple,Plateau,Joueur,Colonne) :-
    meilleurCoup(alphabeta,simple,Plateau,Joueur,Colonne).
choisirCoup(ia_alphabeta_tactique,Plateau,Joueur,Colonne) :-
    meilleurCoup(alphabeta,tactique,Plateau,Joueur,Colonne).

%!  meilleurCoup(+Algo, +Heuristique, +Plateau, +Joueur, -Colonne) is det.
%
%   Colonne de valeur maximale pour Joueur selon Algo et Heuristique, tiree au hasard
%   parmi les coups ex aequo. Affiche la valeur du coup choisi.
meilleurCoup(Algo,Heuristique,Plateau,Joueur,Colonne) :-
    profondeur(Algo,Profondeur),
    ProfondeurRestante is Profondeur-1,
    changer(Joueur,Adversaire),
    findall(Valeur-Coup,
            ( coupAutorise(Plateau,Coup),
              jouerCoup(Plateau,Coup,NouveauPlateau,Joueur),
              valeur(Algo,Heuristique,NouveauPlateau,Joueur,Adversaire,
                     ProfondeurRestante,Valeur) ),
            CoupsEvalues),
    max_member(Meilleure-_,CoupsEvalues),
    findall(Coup,member(Meilleure-Coup,CoupsEvalues),
            MeilleursCoups),
    random_member(Colonne,MeilleursCoups),
    format('Score ~w du coup joue : ~w~n',[Algo,Meilleure]).

%!  valeur(+Algo, +Heuristique, +Plateau, +Joueur, +Courant, +Profondeur, -Valeur) is det.
%
%   Valeur de Plateau pour Joueur calculee par minmax/6 ou alphabeta/8.
valeur(minmax,Heuristique,Plateau,Joueur,Courant,Profondeur,Valeur) :-
    minmax(Heuristique,Plateau,Joueur,Courant,Profondeur,Valeur).
valeur(alphabeta,Heuristique,Plateau,Joueur,Courant,Profondeur,Valeur) :-
    alphabeta(Heuristique,Plateau,Joueur,Courant,Profondeur,-1000000,1000000,Valeur).

%!  minmax(+Heuristique, +Plateau, +Joueur, +Courant, +Profondeur, -Valeur) is det.
%
%   Valeur minmax de Plateau pour Joueur, Courant ayant le trait et Profondeur
%   demi-coups restant a explorer. Les positions finales sont ajustees par la profondeur
%   restante pour favoriser les victoires rapides et les defaites tardives.
minmax(Heuristique,Plateau,Joueur,_,Profondeur,Valeur) :-
    gameover(Plateau,_), !,
    evaluation(Heuristique,Plateau,Joueur,Evaluation),
    Valeur is Evaluation+sign(Evaluation)*Profondeur.
minmax(Heuristique,Plateau,Joueur,_,0,Valeur) :- !,
    evaluation(Heuristique,Plateau,Joueur,Valeur).
minmax(Heuristique,Plateau,Joueur,Courant,Profondeur,Valeur) :-
    ProfondeurRestante is Profondeur-1,
    changer(Courant,Suivant),
    findall(ValeurCoup,
            ( coupAutorise(Plateau,Coup),
              jouerCoup(Plateau,Coup,NouveauPlateau,Courant),
              minmax(Heuristique,NouveauPlateau,Joueur,Suivant,
                     ProfondeurRestante,ValeurCoup) ),
            Valeurs),
    ( Courant == Joueur -> max_list(Valeurs,Valeur)
    ; min_list(Valeurs,Valeur)
    ).

%!  alphabeta(+Heuristique, +Plateau, +Joueur, +Courant, +Profondeur, +Alpha, +Beta, -Valeur) is det.
%
%   Meme valeur que minmax/6, avec elagage des branches qui ne peuvent pas modifier
%   la decision. Alpha est la valeur minimale deja garantie a Joueur, Beta la valeur
%   maximale deja garantie a l'adversaire.
alphabeta(Heuristique,Plateau,Joueur,_,Profondeur,_,_,Valeur) :-
    gameover(Plateau,_), !,
    evaluation(Heuristique,Plateau,Joueur,Evaluation),
    Valeur is Evaluation+sign(Evaluation)*Profondeur.
alphabeta(Heuristique,Plateau,Joueur,_,0,_,_,Valeur) :- !,
    evaluation(Heuristique,Plateau,Joueur,Valeur).
alphabeta(Heuristique,Plateau,Joueur,Courant,Profondeur,Alpha,Beta,Valeur) :-
    ProfondeurRestante is Profondeur-1,
    findall(Coup,(member(Coup,[4,3,5,2,6,1,7]),               % Colonnes centrales d'abord pour anticiper les coupures.
                  coupAutorise(Plateau,Coup)),Coups),
    ( Courant == Joueur ->
        parcourirMax(Heuristique,Coups,Plateau,Joueur,ProfondeurRestante,Alpha,Beta,-1000000,Valeur)
    ; parcourirMin(Heuristique,Coups,Plateau,Joueur,ProfondeurRestante,Alpha,Beta,1000000,Valeur)
    ).

%!  parcourirMax(+Heuristique, +Coups, +Plateau, +Joueur, +Profondeur, +Alpha, +Beta, +Meilleure, -Valeur) is det.
%
%   Valeur d'un noeud MAX ou Joueur a le trait : maximum de Meilleure et des valeurs
%   des Coups. Les coups restants sont ignores des que la valeur atteint Beta.
parcourirMax(_,[],_,_,_,_,_,Meilleure,Meilleure).
parcourirMax(Heuristique,[Coup|Reste],Plateau,Joueur,Profondeur,Alpha,Beta,Meilleure,Valeur) :-
    changer(Joueur,Adversaire),
    jouerCoup(Plateau,Coup,NouveauPlateau,Joueur),
    alphabeta(Heuristique,NouveauPlateau,Joueur,Adversaire,Profondeur,Alpha,Beta,ValeurCoup),
    NouvelleMeilleure is max(Meilleure,ValeurCoup),
    ( NouvelleMeilleure >= Beta -> Valeur = NouvelleMeilleure
    ; NouvelAlpha is max(Alpha,NouvelleMeilleure),
      parcourirMax(Heuristique,Reste,Plateau,Joueur,Profondeur,NouvelAlpha,Beta,NouvelleMeilleure,Valeur)
    ).

%!  parcourirMin(+Heuristique, +Coups, +Plateau, +Joueur, +Profondeur, +Alpha, +Beta, +Meilleure, -Valeur) is det.
%
%   Valeur d'un noeud MIN ou l'adversaire de Joueur a le trait : minimum de Meilleure
%   et des valeurs des Coups. Les coups restants sont ignores des que la valeur atteint Alpha.
parcourirMin(_,[],_,_,_,_,_,Meilleure,Meilleure).
parcourirMin(Heuristique,[Coup|Reste],Plateau,Joueur,Profondeur,Alpha,Beta,Meilleure,Valeur) :-
    changer(Joueur,Adversaire),
    jouerCoup(Plateau,Coup,NouveauPlateau,Adversaire),
    alphabeta(Heuristique,NouveauPlateau,Joueur,Joueur,Profondeur,Alpha,Beta,ValeurCoup),
    NouvelleMeilleure is min(Meilleure,ValeurCoup),
    ( NouvelleMeilleure =< Alpha -> Valeur = NouvelleMeilleure
    ; NouveauBeta is min(Beta,NouvelleMeilleure),
      parcourirMin(Heuristique,Reste,Plateau,Joueur,Profondeur,Alpha,NouveauBeta,NouvelleMeilleure,Valeur)
    ).

%!  jouer(+Joueur, +StratCourante, +StratSuivante) is det.
%
%   Boucle de jeu sur le plateau courant : affiche le plateau, fait jouer Joueur
%   selon StratCourante, puis passe la main a l'adversaire jusqu'a la fin de partie.
jouer(Joueur,StratCourante,StratSuivante) :-
    plateau(Plateau), afficher(Plateau),
    ( gameover(Plateau,Resultat) ->
        format('Fin de partie : ~w~n',[Resultat])
    ; choisirCoup(StratCourante,Plateau,Joueur,Colonne),
      format('Joueur ~w : colonne ~w~n',[Joueur,Colonne]),
      jouerCoup(Plateau,Colonne,NouveauPlateau,Joueur),
      retract(plateau(Plateau)),
      assertz(plateau(NouveauPlateau)),
      changer(Joueur,Adversaire),
      jouer(Adversaire,StratSuivante,StratCourante)
    ).

%!  choixJoueur(?Numero, ?Strategie) is semidet.
%
%   Strategie associee au Numero du menu.
choixJoueur(1,humain).
choixJoueur(2,ia_aleatoire).
choixJoueur(3,ia_gagnante).
choixJoueur(4,ia_minmax_simple).
choixJoueur(5,ia_minmax_tactique).
choixJoueur(6,ia_alphabeta_simple).
choixJoueur(7,ia_alphabeta_tactique).

%!  demanderJoueur(+Joueur, -Strategie) is det.
%
%   Strategie de Joueur saisie au clavier, redemandee tant que le choix est invalide.
demanderJoueur(Joueur,Strategie) :-
    format('Joueur ~w (1 a 7, ex: 1.) : ',[Joueur]),
    catch(lireEntier(Choix),saisie_invalide,Choix = 0),
    ( choixJoueur(Choix,Strategie) -> true
    ; writeln('Choix invalide, recommencez.'),
      demanderJoueur(Joueur,Strategie) ).

%!  go is det.
%
%   Affiche le menu, demande la strategie de chaque joueur et lance la partie.
go :-
    writeln('=== PUISSANCE 4 ==='),
    writeln('1. Humain'),
    writeln('2. IA aleatoire'),
    writeln('3. IA aleatoire avec coup gagnant'),
    profondeurMinMax(ProfondeurMinMax),
    profondeurAlphaBeta(ProfondeurAlphaBeta),
    format('4. IA minmax, heuristique simple (profondeur ~w)~n',[ProfondeurMinMax]),
    format('5. IA minmax, heuristique tactique (profondeur ~w)~n',[ProfondeurMinMax]),
    format('6. IA alphabeta, heuristique simple (profondeur ~w)~n',[ProfondeurAlphaBeta]),
    format('7. IA alphabeta, heuristique tactique (profondeur ~w)~n~n',[ProfondeurAlphaBeta]),
    demanderJoueur(x,StratX),
    demanderJoueur(o,StratO),
    go(StratX,StratO).

%!  go(+StratX, +StratO) is det.
%
%   Lance une partie sur un plateau vide, x commencant avec StratX et o jouant StratO.
go(StratX,StratO) :-
    init,
    jouer(x,StratX,StratO).
