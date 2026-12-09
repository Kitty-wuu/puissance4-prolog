% Puissance 4 - V0.3 : menu de selection, joueur humain, IA avec coup gagnant, IA minmax et IA alpha-beta.
% Puissance 4 - V0.4 : IA minmax avec heuristique tactique.
:- use_module(library(random)).                               % Charge random_member/2 pour les choix aleatoires.
:- dynamic plateau/1.                                         % Autorise la modification dynamique du plateau courant.
:- discontiguous choisirCoup/4.                               % Les strategies sont definies pres de leurs predicats.

% --- Initialisation du plateau (6 lignes x 7 colonnes, du haut vers le bas) ---
% - = case vide, x et o = pions des deux joueurs.
plateauInitial(Plateau) :- length(Plateau,6),                 % Cree une liste de 6 lignes.
                           maplist(ligneVide,Plateau).        % Remplit chaque ligne avec une ligne vide.
ligneVide(Ligne) :- length(Ligne,7),                          % Cree une ligne de 7 cases.
                    maplist(=(-),Ligne).                      % Remplit chaque case avec le symbole - (vide).
init :- plateauInitial(Plateau),                              % Construit un plateau initial vide.
        retractall(plateau(_)),                               % Supprime l'ancien plateau eventuel en memoire.
        assertz(plateau(Plateau)).                            % Enregistre le nouveau plateau courant.

% --- Affichage du plateau ---
affichePlateau :- plateau(Plateau), afficher(Plateau).        % Lit le plateau courant et l'affiche.
afficher(Plateau) :- writeln('  1 2 3 4 5 6 7'),              % Affiche les numeros des 7 colonnes.
                     maplist(afficherLigne,Plateau),          % Affiche chaque ligne du plateau une par une.
                     nl.                                      % Saute une ligne apres l'affichage du plateau.
afficherLigne(Ligne) :-
    write('| '),                                              % Affiche la bordure gauche de la ligne.
    forall(member(Case,Ligne),format('~w ',[Case])),          % Affiche chaque case de la ligne suivie d'un espace.
    writeln('|').                                             % Affiche la bordure droite et passe a la ligne.

% --- Regles de base des coups ---
coupAutorise([LigneDuHaut|_],Colonne) :-                      % Un coup est autorise si la colonne existe
    nth1(Colonne,LigneDuHaut,-).                              % et si sa case superieure est encore vide (-).
changer(x,o).                                                 % Alterne du joueur x vers le joueur o.
changer(o,x).                                                 % Alterne du joueur o vers le joueur x.

% Remplacement fonctionnel : ne modifie pas la base de connaissances.
remplacer(1,[_|Reste],Valeur,[Valeur|Reste]).                 % Cas de base : remplace le 1er element par Valeur.
remplacer(Position,[Tete|Reste],Valeur,[Tete|NouveauReste]) :-
    Position > 1,                                             % Continue tant que la position cible > 1.
    PositionSuivante is Position-1,                           % Decremente l'indice de position restant.
    remplacer(PositionSuivante,Reste,Valeur,NouveauReste).    % Remplace recursivement dans le reste de la liste.

% Joue un pion dans la case vide la plus basse de la colonne choisie.
jouerCoup(Plateau,Colonne,NouveauPlateau,Joueur) :-
    memberchk(Joueur,[x,o]),                                  % Verifie que Joueur est bien x ou o.
    coupAutorise(Plateau,Colonne),                            % Verifie que la colonne choisie est jouable.
    findall(Num,(nth1(Num,Plateau,LigneTestee),                % Parcourt les lignes (1 a 6)
                 nth1(Colonne,LigneTestee,-)),LignesLibres),  % et collecte les indices libres dans Colonne.
    last(LignesLibres,NumLigne),                              % Prend la derniere ligne libre (la plus basse).
    nth1(NumLigne,Plateau,Ligne),                             % Recupere cette ligne sur le plateau.
    remplacer(Colonne,Ligne,Joueur,NouvelleLigne),            % Place le pion du joueur dans cette ligne.
    remplacer(NumLigne,Plateau,NouvelleLigne,NouveauPlateau). % Met a jour la ligne dans le nouveau plateau.

% --- Detection de victoire et de fin de partie ---
direction(0,1).                                               % Direction horizontale (vers la droite).
direction(1,0).                                               % Direction verticale (vers le bas).
direction(1,1).                                               % Diagonale descendante vers la droite.
direction(1,-1).                                              % Diagonale descendante vers la gauche.

case(Plateau,NumLigne,Colonne,Contenu) :-
    between(1,6,NumLigne),                                    % Verifie que NumLigne est entre 1 et 6.
    between(1,7,Colonne),                                     % Verifie que Colonne est entre 1 et 7.
    nth1(NumLigne,Plateau,Ligne),                             % Recupere la ligne NumLigne du plateau.
    nth1(Colonne,Ligne,Contenu).                              % Recupere la case Colonne de cette ligne.

gagne(Plateau,Joueur) :-
    member(Joueur,[x,o]),                                     % Teste pour un joueur valide (x ou o).
    case(Plateau,NumLigne,Colonne,Joueur),                    % Trouve une case contenant le pion du joueur.
    direction(DeltaLigne,DeltaColonne),                       % Essaie une des quatre directions.
    forall(between(1,3,Pas),                                  % Verifie les 3 cases suivantes dans cette direction :
           ( LigneSuivante is NumLigne+Pas*DeltaLigne,        % calcule l'indice de la ligne suivante,
             ColonneSuivante is Colonne+Pas*DeltaColonne,     % calcule l'indice de la colonne suivante,
             case(Plateau,LigneSuivante,ColonneSuivante,Joueur) )), % verifie que cette case contient aussi Joueur.
    !.                                                        % Coupe des qu'un alignement de 4 est trouve.

% Priorite a la victoire sur l'egalite, y compris au dernier coup.
gameover(Plateau,Resultat) :- gagne(Plateau,Gagnant), !, Resultat = Gagnant. % Si un joueur gagne, renvoie ce joueur.
gameover(Plateau,egalite) :- \+ coupAutorise(Plateau,_).      % Sinon, si aucune colonne n'est libre, egalite.
egalite :- plateau(Plateau), gameover(Plateau,egalite).       % Verifie si le plateau courant est a egalite.

% --- Heuristique tactique : alignements et gravite ---
% Les extremites suffisent pour verifier les limites du plateau.
alignementPossible(L,C,DL,DC) :-
    between(1,6,L), between(1,7,C), direction(DL,DC),
    LF is L+3*DL, CF is C+3*DC,
    between(1,6,LF), between(1,7,CF).

contenuAlignement(Plateau,L,C,DL,DC,Contenu) :-
    findall(Pion,
        (between(0,3,I), LI is L+I*DL, CI is C+I*DC,
         case(Plateau,LI,CI,Pion)), Contenu).

poidsAlignement(0,0).
poidsAlignement(1,1).
poidsAlignement(2,10).
poidsAlignement(3,100).
poidsAlignement(4,0). % Les victoires sont traitees par evaluation/3.

compterPions(Contenu,Joueur,Nombre) :-
    findall(Joueur,member(Joueur,Contenu),Pions),
    length(Pions,Nombre).

scoreAlignement(Contenu,Joueur,Score) :-
    changer(Joueur,Adversaire),
    compterPions(Contenu,Joueur,N1),
    compterPions(Contenu,Adversaire,N2),
    ( N1 =:= 0 -> poidsAlignement(N2,Poids), Score is -Poids
    ; N2 =:= 0 -> poidsAlignement(N1,Score)
    ; Score = 0 ).

% Prise en compte de la gravite.
% Une case vide est jouable si elle est en bas ou soutenue.
caseJouable(Plateau,L,C) :-
    case(Plateau,L,C,-),
    ( L =:= 6 -> true
    ; Dessous is L+1,
      case(Plateau,Dessous,C,Pion), Pion \== - ).

% Reduit les menaces non jouables a un quart de leur valeur.
scoreAlignementTactique(Plateau,L,C,DL,DC,Joueur,Score) :-
    contenuAlignement(Plateau,L,C,DL,DC,Contenu),
    scoreAlignement(Contenu,Joueur,Base),
    ( abs(Base) =:= 100 ->
        nth0(I,Contenu,-),
        LV is L+I*DL, CV is C+I*DC,
        ( caseJouable(Plateau,LV,CV) -> Score = Base
        ; Score is Base // 4 )
    ; Score = Base ).

heuristique(Plateau,Joueur,Valeur) :-
    findall(Score,
        (alignementPossible(L,C,DL,DC),
         scoreAlignementTactique(Plateau,L,C,DL,DC,Joueur,Score)),
        Scores),
    sum_list(Scores,Valeur).

% Score d'une partie gagnee : bien au-dessus de toute valeur de l'heuristique.
scoreVictoire(10000).                                         % 69 alignements, au plus 100 points chacun (6900).

% Evaluation : +scoreVictoire si Joueur a gagne, -scoreVictoire s'il a perdu,
% 0 en cas d'egalite (plateau plein), sinon heuristique.
evaluation(Plateau,Joueur,Valeur) :-
    changer(Joueur,Adversaire),                               % Determine l'adversaire de Joueur.
    scoreVictoire(Victoire),                                  % Recupere le score d'une victoire.
    ( gagne(Plateau,Joueur) -> Valeur = Victoire              % Joueur a gagne : score enorme positif.
    ; gagne(Plateau,Adversaire) -> Valeur is -Victoire        % Joueur a perdu : score enorme negatif.
    ; \+ coupAutorise(Plateau,_) -> Valeur = 0                % Plateau plein sans gagnant : egalite.
    ; heuristique(Plateau,Joueur,Valeur)                      % Sinon : evaluation tactique.
    ).

% --- Strategies des joueurs (humain et IA) ---
% Un coup gagnant est une colonne jouable qui donne la victoire immediatement.
coupGagnant(Plateau,Joueur,Colonne) :-
    coupAutorise(Plateau,Colonne),                            % Genere une colonne encore disponible.
    jouerCoup(Plateau,Colonne,NouveauPlateau,Joueur),         % Simule le coup sur une copie du plateau.
    gagne(NouveauPlateau,Joueur).                             % Reussit si ce coup donne un alignement gagnant.

% Humain : saisie simple avec write et read jusqu'a obtenir une colonne valide.
choisirCoup(humain,Plateau,Joueur,Colonne) :-
    write('Joueur '), write(Joueur),                          % Affiche quel joueur doit jouer.
    write(' - colonne (1-7, suivi d''un point, ex: 4.) : '),  % Demande le numero de colonne a l'utilisateur.
    read(Choix),                                              % Lit le terme saisi au clavier.
    ( Choix == end_of_file -> fail                            % Arrete proprement si l'entree est fermee.
    ; integer(Choix), coupAutorise(Plateau,Choix) ->          % Verifie que c'est un entier et une colonne libre.
        Colonne = Choix                                       % Retient la colonne choisie.
    ; writeln('Coup invalide.'),                              % Signale une saisie incorrecte ou colonne pleine
      choisirCoup(humain,Plateau,Joueur,Colonne)              % et redemande une colonne valide.
    ).

% IA aleatoire : tire un coup au hasard parmi les colonnes disponibles.
choisirCoup(ia_aleatoire,Plateau,_Joueur,Colonne) :-
    findall(Coup,coupAutorise(Plateau,Coup),CoupsPossibles),  % Liste toutes les colonnes jouables.
    random_member(Colonne,CoupsPossibles).                    % Choisit une colonne aleatoirement dans la liste.

% IA gagnante : joue un coup gagnant s'il en existe un, sinon joue au hasard.
choisirCoup(ia_gagnante,Plateau,Joueur,Colonne) :-
    coupGagnant(Plateau,Joueur,Colonne), !.                   % Joue le premier coup gagnant trouve s'il existe.
choisirCoup(ia_gagnante,Plateau,Joueur,Colonne) :-
    choisirCoup(ia_aleatoire,Plateau,Joueur,Colonne).         % Sinon, delegue a l'IA aleatoire.

% IA minmax : explore les coups sur profondeurMinMax demi-coups et joue celui
% qui maximise l'evaluation (au hasard parmi les meilleurs en cas d'egalite).
choisirCoup(ia_minmax,Plateau,Joueur,Colonne) :-
    profondeurMinMax(Profondeur),                             % Nombre de demi-coups a explorer.
    ProfondeurRestante is Profondeur-1,                       % Le coup de l'IA compte pour un demi-coup.
    changer(Joueur,Adversaire),                               % Apres le coup de l'IA, l'adversaire joue.
    findall(Valeur-Coup,                                      % Pour chaque coup possible de l'IA :
            ( coupAutorise(Plateau,Coup),                     % genere une colonne jouable,
              jouerCoup(Plateau,Coup,NouveauPlateau,Joueur),  % simule le coup,
              minmax(NouveauPlateau,Joueur,Adversaire,
                     ProfondeurRestante,Valeur) ),            % et evalue la suite de la partie.
            CoupsEvalues),
    max_member(Meilleure-_,CoupsEvalues),                     % Trouve la meilleure valeur.
    findall(Coup,member(Meilleure-Coup,CoupsEvalues),
            MeilleursCoups),                                  % Garde les coups qui l'atteignent
    random_member(Colonne,MeilleursCoups),                    % et en choisit un au hasard.
    format('Score minmax du coup joue : ~w~n',[Meilleure]).   % Affiche le score minmax du coup choisi.

profondeurMinMax(5).                                          % L'IA minmax regarde 5 demi-coups devant elle.

% minmax(Plateau,Joueur,Courant,Profondeur,Valeur) : Valeur de Plateau pour Joueur (l'IA),
% sachant que Courant doit jouer et qu'il reste Profondeur demi-coups a explorer.
minmax(Plateau,Joueur,_,Profondeur,Valeur) :-
    gameover(Plateau,_), !,                                   % Partie finie (victoire, defaite, egalite) :
    evaluation(Plateau,Joueur,Evaluation),                    % evalue la position finale,
    Valeur is Evaluation+sign(Evaluation)*Profondeur.         % gagner tot et perdre tard valent mieux.
minmax(Plateau,Joueur,_,0,Valeur) :- !,                       % Profondeur maximale atteinte :
    evaluation(Plateau,Joueur,Valeur).                        % evalue la position avec l'heuristique.
minmax(Plateau,Joueur,Courant,Profondeur,Valeur) :-
    ProfondeurRestante is Profondeur-1,                       % Descend d'un demi-coup.
    changer(Courant,Suivant),                                 % Determine qui jouera ensuite.
    findall(ValeurCoup,                                       % Evalue chaque coup possible de Courant :
            ( coupAutorise(Plateau,Coup),                     % genere une colonne jouable,
              jouerCoup(Plateau,Coup,NouveauPlateau,Courant), % simule le coup,
              minmax(NouveauPlateau,Joueur,Suivant,
                     ProfondeurRestante,ValeurCoup) ),        % et evalue recursivement la suite.
            Valeurs),
    ( Courant == Joueur -> max_list(Valeurs,Valeur)           % Tour de l'IA : elle maximise.
    ; min_list(Valeurs,Valeur)                                % Tour de l'adversaire : il minimise.
    ).

% IA alpha-beta : meme principe que l'IA minmax, mais sans explorer les branches
% qui ne peuvent pas changer le resultat. Ce gain de temps lui permet de
% regarder plus loin : profondeurAlphaBeta demi-coups au lieu de profondeurMinMax.
choisirCoup(ia_alphabeta,Plateau,Joueur,Colonne) :-
    profondeurAlphaBeta(Profondeur),                          % Nombre de demi-coups a explorer.
    coupAlphaBeta(Plateau,Joueur,Profondeur,Colonne,Valeur),  % Cherche le meilleur coup.
    format('Score alpha-beta du coup joue : ~w~n',[Valeur]).  % Affiche le score du coup choisi.

profondeurAlphaBeta(7).                                       % L'IA alpha-beta regarde 7 demi-coups devant elle.

% coupAlphaBeta(Plateau,Joueur,Profondeur,Colonne,Valeur) : Colonne est le meilleur coup
% de Joueur en explorant Profondeur demi-coups, et Valeur sa valeur minmax.
% Les coups sont parcourus dans un ordre aleatoire : le premier coup de valeur
% maximale rencontre est garde, ce qui revient a tirer au hasard parmi les meilleurs.
coupAlphaBeta(Plateau,Joueur,Profondeur,Colonne,Valeur) :-
    ProfondeurRestante is Profondeur-1,                       % Le coup de l'IA compte pour un demi-coup.
    findall(Coup,coupAutorise(Plateau,Coup),Coups),           % Liste toutes les colonnes jouables
    random_permutation(Coups,CoupsMelanges),                  % et les melange pour departager les ex aequo.
    infini(Infini), MoinsInfini is -Infini,                   % Aucun coup evalue : alpha = -infini.
    meilleurCoupAlphaBeta(CoupsMelanges,Plateau,Joueur,ProfondeurRestante,
                          MoinsInfini-aucun,Valeur-Colonne).  % Parcourt les coups en elaguant.

infini(100000).                                               % Borne superieure a toute evaluation.

% Ordre d'exploration : le centre d'abord, car les meilleurs coups y sont souvent.
% Trouver tot un bon coup resserre la fenetre ]Alpha,Beta[ et provoque plus de coupures.
ordreColonnes([4,3,5,2,6,1,7]).
coupsOrdonnes(Plateau,Coups) :-
    ordreColonnes(Ordre),                                     % Recupere l'ordre d'exploration
    include(coupAutorise(Plateau),Ordre,Coups).               % et ne garde que les colonnes jouables.

% meilleurCoupAlphaBeta(Coups,Plateau,Joueur,Profondeur,Alpha-CoupActuel,Meilleur) :
% evalue les coups de l'IA un par un ; Alpha est la meilleure valeur trouvee jusqu'ici
% (atteinte par CoupActuel) et sert de borne pour elaguer les coups suivants.
meilleurCoupAlphaBeta([],_,_,_,Meilleur,Meilleur).            % Plus de coup : le meilleur est trouve.
meilleurCoupAlphaBeta([Coup|Reste],Plateau,Joueur,Profondeur,Alpha-CoupActuel,Meilleur) :-
    jouerCoup(Plateau,Coup,NouveauPlateau,Joueur),            % Simule le coup de l'IA.
    changer(Joueur,Adversaire),                               % Apres ce coup, l'adversaire joue.
    infini(Beta),                                             % A la racine, beta = +infini.
    alphabeta(NouveauPlateau,Joueur,Adversaire,Profondeur,
              Alpha,Beta,Valeur),                             % Evalue la suite dans la fenetre ]Alpha,Beta[.
    ( Valeur > Alpha -> NouveauMeilleur = Valeur-Coup         % Strictement meilleur : on le retient.
    ; NouveauMeilleur = Alpha-CoupActuel                      % Sinon on garde le coup precedent.
    ),
    meilleurCoupAlphaBeta(Reste,Plateau,Joueur,Profondeur,
                          NouveauMeilleur,Meilleur).          % Passe aux coups suivants.

% alphabeta(Plateau,Joueur,Courant,Profondeur,Alpha,Beta,Valeur) : comme minmax/5, mais on
% sait deja que l'IA peut obtenir au moins Alpha et l'adversaire au plus Beta ailleurs.
% Si la vraie valeur V est dans ]Alpha,Beta[, Valeur = V ; si V =< Alpha, Valeur =< Alpha ;
% si V >= Beta, Valeur >= Beta. Avec Alpha = -infini et Beta = +infini, Valeur = minmax.
alphabeta(Plateau,Joueur,_,Profondeur,_,_,Valeur) :-
    gameover(Plateau,_), !,                                   % Partie finie (victoire, defaite, egalite) :
    evaluation(Plateau,Joueur,Evaluation),                    % evalue la position finale,
    Valeur is Evaluation+sign(Evaluation)*Profondeur.         % gagner tot et perdre tard valent mieux.
alphabeta(Plateau,Joueur,_,0,_,_,Valeur) :- !,                % Profondeur maximale atteinte :
    evaluation(Plateau,Joueur,Valeur).                        % evalue la position avec l'heuristique.
alphabeta(Plateau,Joueur,Courant,Profondeur,Alpha,Beta,Valeur) :-
    ProfondeurRestante is Profondeur-1,                       % Descend d'un demi-coup.
    coupsOrdonnes(Plateau,Coups),                             % Coups possibles, du centre vers les bords.
    ( Courant == Joueur ->                                    % Tour de l'IA : elle maximise.
        noeudMax(Coups,Plateau,Joueur,ProfondeurRestante,Alpha,Beta,Valeur)
    ; noeudMin(Coups,Plateau,Joueur,Courant,ProfondeurRestante,Alpha,Beta,Valeur)
    ).                                                        % Tour de l'adversaire : il minimise.

% Noeud max : l'IA joue. Alpha monte a chaque coup meilleur que les precedents.
noeudMax([],_,_,_,Alpha,_,Alpha).                             % Tous les coups vus : la valeur est Alpha.
noeudMax([Coup|Reste],Plateau,Joueur,Profondeur,Alpha,Beta,Valeur) :-
    jouerCoup(Plateau,Coup,NouveauPlateau,Joueur),            % Simule le coup de l'IA.
    changer(Joueur,Adversaire),                               % Ensuite, c'est a l'adversaire.
    alphabeta(NouveauPlateau,Joueur,Adversaire,Profondeur,
              Alpha,Beta,ValeurCoup),                         % Evalue ce coup.
    ( ValeurCoup >= Beta -> Valeur = ValeurCoup               % Coupure beta : l'adversaire evitera ce noeud,
                                                              % inutile de regarder les autres coups.
    ; NouvelAlpha is max(Alpha,ValeurCoup),                   % Sinon, met a jour la meilleure valeur
      noeudMax(Reste,Plateau,Joueur,Profondeur,
               NouvelAlpha,Beta,Valeur)                       % et continue avec les coups suivants.
    ).

% Noeud min : l'adversaire joue. Beta descend a chaque coup pire pour l'IA.
noeudMin([],_,_,_,_,_,Beta,Beta).                             % Tous les coups vus : la valeur est Beta.
noeudMin([Coup|Reste],Plateau,Joueur,Courant,Profondeur,Alpha,Beta,Valeur) :-
    jouerCoup(Plateau,Coup,NouveauPlateau,Courant),           % Simule le coup de l'adversaire.
    alphabeta(NouveauPlateau,Joueur,Joueur,Profondeur,
              Alpha,Beta,ValeurCoup),                         % Evalue ce coup (l'IA rejoue ensuite).
    ( ValeurCoup =< Alpha -> Valeur = ValeurCoup              % Coupure alpha : l'IA evitera ce noeud,
                                                              % inutile de regarder les autres coups.
    ; NouveauBeta is min(Beta,ValeurCoup),                    % Sinon, met a jour la pire valeur pour l'IA
      noeudMin(Reste,Plateau,Joueur,Courant,Profondeur,
               Alpha,NouveauBeta,Valeur)                      % et continue avec les coups suivants.
    ).

% --- Moteur de partie ---
appliquer(AncienPlateau,NouveauPlateau) :-
    retract(plateau(AncienPlateau)),                          % Retire l'ancien plateau de la base dynamique.
    assertz(plateau(NouveauPlateau)).                         % Enregistre le nouveau plateau courant.

% Boucle de jeu : verifie la fin de partie puis alterne joueurs et strategies.
jouer(Joueur,StratCourante,StratSuivante) :-
    plateau(Plateau), afficher(Plateau),                      % Recupere et affiche le plateau courant.
    ( gameover(Plateau,Resultat) ->                           % Teste si la partie est terminee.
        format('Fin de partie : ~w~n',[Resultat])             % Affiche le gagnant (x/o) ou egalite.
    ; choisirCoup(StratCourante,Plateau,Joueur,Colonne),      % Obtient le coup selon la strategie du joueur.
      format('Joueur ~w : colonne ~w~n',[Joueur,Colonne]),     % Affiche la colonne jouee.
      jouerCoup(Plateau,Colonne,NouveauPlateau,Joueur),       % Calcule le plateau resultant du coup.
      appliquer(Plateau,NouveauPlateau),                      % Sauvegarde ce nouveau plateau en memoire.
      changer(Joueur,Adversaire),                             % Passe a l'autre joueur (x <-> o).
      jouer(Adversaire,StratSuivante,StratCourante)           % Continue en inversant l'ordre des strategies.
    ).

% --- Menu et lancement ---
choixJoueur(1,humain).                                        % Option 1 du menu : joueur humain.
choixJoueur(2,ia_aleatoire).                                  % Option 2 du menu : IA aleatoire.
choixJoueur(3,ia_gagnante).                                   % Option 3 du menu : IA aleatoire avec coup gagnant.
choixJoueur(4,ia_minmax).                                     % Option 4 du menu : IA minmax profondeur 5.
choixJoueur(5,ia_alphabeta).                                  % Option 5 du menu : IA alpha-beta profondeur 7.

demanderJoueur(Joueur,Strategie) :-
    write('Joueur '), write(Joueur),                          % Indique le joueur a configurer (x ou o).
    write(' (1=Humain, 2=IA aleatoire, 3=IA gagnante, 4=IA minmax, 5=IA alpha-beta, ex: 1.) : '), % Affiche les choix disponibles.
    read(Choix),                                              % Lit le numero saisi par l'utilisateur.
    ( Choix == end_of_file -> fail                            % Arrete proprement si l'entree est fermee.
    ; integer(Choix), choixJoueur(Choix,Strategie) -> true    % Valide que le numero correspond a une strategie.
    ; writeln('Choix invalide.'),                             % Signale une saisie incorrecte
      demanderJoueur(Joueur,Strategie)                        % et redemande le choix.
    ).

go :-
    writeln('=== PUISSANCE 4 ==='),                           % Affiche le titre du menu.
    writeln('1. Humain'),                                     % Affiche l'option 1.
    writeln('2. IA aleatoire'),                               % Affiche l'option 2.
    writeln('3. IA aleatoire avec coup gagnant'),             % Affiche l'option 3.
    writeln('4. IA minmax (profondeur 5)'),                   % Affiche l'option 4.
    writeln('5. IA minmax avec elagage alpha-beta (profondeur 7)'), % Affiche l'option 5.
    nl,                                                       % Saute une ligne pour la lisibilite.
    demanderJoueur(x,StratX),                                 % Demande le type du joueur x (qui commence).
    demanderJoueur(o,StratO),                                 % Demande le type du joueur o.
    go(StratX,StratO).                                        % Demarre la partie avec ces deux choix.

go(StratX,StratO) :-
    choixJoueur(_,StratX), choixJoueur(_,StratO), !,          % Verifie que les deux strategies sont reconnues.
    init,                                                     % Initialise un plateau vide.
    jouer(x,StratX,StratO).                                   % Lance la partie en commencant par le joueur x.
