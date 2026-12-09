% Puissance 4 - V0.3 + comparaison des heuristiques H1, H2 et H3.
:- use_module(library(random)).                               % Charge random_member/2 pour les choix aleatoires.
:- dynamic plateau/1.                                         % Autorise la modification dynamique du plateau courant.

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

% --- Heuristique : matrice de poids des cases ---
% Le poids d'une case est le nombre d'alignements de 4 qui la traversent :
% une case centrale participe a plus d'alignements qu'une case du bord.
matricePoids([[3,4, 5, 7, 5,4,3],                             % Ligne 1 (haut du plateau).
              [4,6, 8,10, 8,6,4],                             % Ligne 2.
              [5,8,11,13,11,8,5],                             % Ligne 3.
              [5,8,11,13,11,8,5],                             % Ligne 4.
              [4,6, 8,10, 8,6,4],                             % Ligne 5.
              [3,4, 5, 7, 5,4,3]]).                           % Ligne 6 (bas du plateau).

poids(NumLigne,Colonne,Poids) :-
    matricePoids(Matrice),                                    % Recupere la matrice des poids.
    nth1(NumLigne,Matrice,Ligne),                             % Recupere la ligne NumLigne de la matrice.
    nth1(Colonne,Ligne,Poids).                                % Recupere le poids de la case Colonne.

% Somme des poids des cases occupees par Joueur.
scorePoids(Plateau,Joueur,Score) :-
    findall(Poids,(case(Plateau,NumLigne,Colonne,Joueur),     % Parcourt les cases du joueur
                   poids(NumLigne,Colonne,Poids)),ListePoids),% et collecte le poids de chacune.
    sum_list(ListePoids,Score).                               % Additionne tous ces poids.

% Heuristique : score de Joueur moins score de son adversaire (> 0 = avantage Joueur).
heuristique(Plateau,Joueur,Valeur) :-
    changer(Joueur,Adversaire),                               % Determine l'adversaire de Joueur.
    scorePoids(Plateau,Joueur,ScoreJoueur),                   % Score des pions de Joueur.
    scorePoids(Plateau,Adversaire,ScoreAdversaire),           % Score des pions de l'adversaire.
    Valeur is ScoreJoueur-ScoreAdversaire.                    % Difference des deux scores.

% Score d'une partie gagnee : bien au-dessus de toute valeur de l'heuristique.
scoreVictoire(10000).                                         % La somme de la matrice ne vaut que 276.

% --- H2 : evaluation par alignements ---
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
poidsAlignement(4,0). % Les victoires sont traitees par evaluation/4.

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

heuristiqueAlignement(Plateau,Joueur,Valeur) :-
    findall(Score,
        (alignementPossible(L,C,DL,DC),
         contenuAlignement(Plateau,L,C,DL,DC,Contenu),
         scoreAlignement(Contenu,Joueur,Score)), Scores),
    sum_list(Scores,Valeur).

% --- H3 : alignements et gravite ---
% Une case vide est jouable si elle est en bas ou soutenue.
caseJouable(Plateau,L,C) :-
    case(Plateau,L,C,-),
    ( L =:= 6 -> true
    ; Dessous is L+1,
      case(Plateau,Dessous,C,Pion), Pion \== - ).

% H2 conserve ses poids; H3 reduit les menaces non jouables.
scoreAlignementTactique(Plateau,L,C,DL,DC,Joueur,Score) :-
    contenuAlignement(Plateau,L,C,DL,DC,Contenu),
    scoreAlignement(Contenu,Joueur,Base),
    ( abs(Base) =:= 100 ->
        nth0(I,Contenu,-),
        LV is L+I*DL, CV is C+I*DC,
        ( caseJouable(Plateau,LV,CV) -> Score = Base
        ; Score is Base // 4 )
    ; Score = Base ).

heuristiqueTactique(Plateau,Joueur,Valeur) :-
    findall(Score,
        (alignementPossible(L,C,DL,DC),
         scoreAlignementTactique(Plateau,L,C,DL,DC,Joueur,Score)),
        Scores),
    sum_list(Scores,Valeur).

% Interface commune; l'ancienne interface reste compatible.
heuristique(position,Plateau,Joueur,Valeur) :-
    heuristique(Plateau,Joueur,Valeur).
heuristique(alignement,Plateau,Joueur,Valeur) :-
    heuristiqueAlignement(Plateau,Joueur,Valeur).
heuristique(tactique,Plateau,Joueur,Valeur) :-
    heuristiqueTactique(Plateau,Joueur,Valeur).

evaluation(Plateau,Joueur,Valeur) :-
    evaluation(position,Plateau,Joueur,Valeur).

evaluation(Type,Plateau,Joueur,Valeur) :-
    changer(Joueur,Adversaire), scoreVictoire(Victoire),
    ( gagne(Plateau,Joueur) -> Valeur = Victoire
    ; gagne(Plateau,Adversaire) -> Valeur is -Victoire
    ; \+ coupAutorise(Plateau,_) -> Valeur = 0
    ; heuristique(Type,Plateau,Joueur,Valeur) ).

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

% --- MinMax : meme recherche, deux heuristiques ---
choisirCoup(ia_minmax,Plateau,Joueur,Colonne) :-
    choisirCoupMinMax(position,Plateau,Joueur,Colonne).
choisirCoup(ia_minmax_alignement,Plateau,Joueur,Colonne) :-
    choisirCoupMinMax(alignement,Plateau,Joueur,Colonne).
choisirCoup(ia_minmax_tactique,Plateau,Joueur,Colonne) :-
    choisirCoupMinMax(tactique,Plateau,Joueur,Colonne).

profondeurMinMax(3). % Profondeur commune; mettre 5 pour une autre experience.

choisirCoupMinMax(Type,Plateau,Joueur,Colonne) :-
    profondeurMinMax(Profondeur),
    choisirCoupMinMax(Type,Plateau,Joueur,Profondeur,Colonne).

choisirCoupMinMax(Type,Plateau,Joueur,Profondeur,Colonne) :-
    integer(Profondeur), Profondeur >= 1,
    ProfondeurRestante is Profondeur-1,
    changer(Joueur,Adversaire),
    findall(Valeur-Coup,
        (coupAutorise(Plateau,Coup),
         jouerCoup(Plateau,Coup,NouveauPlateau,Joueur),
         minmax(Type,NouveauPlateau,Joueur,Adversaire,
                ProfondeurRestante,Valeur)), CoupsEvalues),
    max_member(Meilleure-_,CoupsEvalues),
    findall(Coup,member(Meilleure-Coup,CoupsEvalues),MeilleursCoups),
    random_member(Colonne,MeilleursCoups).

% Interface historique.
minmax(Plateau,Joueur,Courant,Profondeur,Valeur) :-
    minmax(position,Plateau,Joueur,Courant,Profondeur,Valeur).

minmax(Type,Plateau,Joueur,_,Profondeur,Valeur) :-
    gameover(Plateau,_), !,
    evaluation(Type,Plateau,Joueur,Evaluation),
    Valeur is Evaluation+sign(Evaluation)*Profondeur.
minmax(Type,Plateau,Joueur,_,0,Valeur) :- !,
    evaluation(Type,Plateau,Joueur,Valeur).
minmax(Type,Plateau,Joueur,Courant,Profondeur,Valeur) :-
    ProfondeurRestante is Profondeur-1,
    changer(Courant,Suivant),
    findall(ValeurCoup,
        (coupAutorise(Plateau,Coup),
         jouerCoup(Plateau,Coup,NouveauPlateau,Courant),
         minmax(Type,NouveauPlateau,Joueur,Suivant,
                ProfondeurRestante,ValeurCoup)), Valeurs),
    ( Courant == Joueur -> max_list(Valeurs,Valeur)
    ; min_list(Valeurs,Valeur) ).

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
choixJoueur(4,ia_minmax).                                     % MinMax H1.
choixJoueur(5,ia_minmax_alignement).                          % MinMax H2.
choixJoueur(6,ia_minmax_tactique).                            % MinMax H3.

demanderJoueur(Joueur,Strategie) :-
    write('Joueur '), write(Joueur),                          % Indique le joueur a configurer (x ou o).
    write(' (1=Humain, 2=IA aleatoire, 3=IA gagnante, 4=MinMax H1, 5=MinMax H2, 6=MinMax H3, ex: 1.) : '), % Affiche les choix disponibles.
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
    writeln('4. IA minmax - position (H1)'),
    writeln('5. IA minmax - alignements (H2)'),
    writeln('6. IA minmax - tactique (H3)'),
    profondeurMinMax(D), format('Profondeur : ~w~n',[D]),
    nl,                                                       % Saute une ligne pour la lisibilite.
    demanderJoueur(x,StratX),                                 % Demande le type du joueur x (qui commence).
    demanderJoueur(o,StratO),                                 % Demande le type du joueur o.
    go(StratX,StratO).                                        % Demarre la partie avec ces deux choix.

go(StratX,StratO) :-
    choixJoueur(_,StratX), choixJoueur(_,StratO), !,          % Verifie que les deux strategies sont reconnues.
    init,                                                     % Initialise un plateau vide.
    jouer(x,StratX,StratO).                                   % Lance la partie en commencant par le joueur x.

% --- Tournoi sans affichage des plateaux ---
% Etat local : pas de modification de plateau/1.
partieHeuristiques(HX,HO,Profondeur,Resultat) :-
    plateauInitial(P),
    partieHeuristiques(P,x,HX,HO,Profondeur,Resultat).

partieHeuristiques(P,_,_,_,_,Resultat) :-
    gameover(P,Resultat), !.
partieHeuristiques(P,J,HX,HO,D,Resultat) :-
    ( J == x -> H = HX ; H = HO ),
    once(choisirCoupMinMax(H,P,J,D,C)),
    once(jouerCoup(P,C,N,J)),
    changer(J,A),
    partieHeuristiques(N,A,HX,HO,D,Resultat).

% N parties par ordre de depart (2*N au total).
% Resultats exprimes en noms d'heuristiques, pas en couleurs.
resultatHeuristique(x,HX,_,HX).
resultatHeuristique(o,_,HO,HO).
resultatHeuristique(egalite,_,_,egalite).

tournoi(N,D,H1,H2,Eg) :-
    integer(N), N > 0, integer(D), D >= 1,
    findall(Gagnant,
        (between(1,N,_),
         member(HX-HO,[position-alignement,alignement-position]),
         partieHeuristiques(HX,HO,D,R),
         resultatHeuristique(R,HX,HO,Gagnant)), Resultats),
    compterPions(Resultats,position,H1),
    compterPions(Resultats,alignement,H2),
    compterPions(Resultats,egalite,Eg),
    Total is 2*N,
    H1+H2+Eg =:= Total,
    format('Profondeur ~w : ~w parties, H1=~w, H2=~w, egalites=~w~n',
           [D,Total,H1,H2,Eg]).


% Comparaison generique : N parties dans chaque ordre de depart.
typeHeuristique(position).
typeHeuristique(alignement).
typeHeuristique(tactique).

tournoi(A,B,N,D,VA,VB,Eg) :-
    typeHeuristique(A), typeHeuristique(B), A \== B,
    integer(N), N > 0, integer(D), D >= 1,
    findall(Gagnant,
        (between(1,N,_), member(HX-HO,[A-B,B-A]),
         partieHeuristiques(HX,HO,D,R),
         resultatHeuristique(R,HX,HO,Gagnant)), Resultats),
    compterPions(Resultats,A,VA), compterPions(Resultats,B,VB),
    compterPions(Resultats,egalite,Eg),
    Total is 2*N, VA+VB+Eg =:= Total,
    format('Profondeur ~w : ~w parties, ~w=~w, ~w=~w, egalites=~w~n',
           [D,Total,A,VA,B,VB,Eg]).

% --- Tests H1/H2 et integration MinMax (SWISH) ---
% Copier a la fin du programme. Ne pas ajouter consult/1 dans SWISH.

plateauTestHeuristique(Coups,P) :-
    plateauInitial(V), suiteTestHeuristique(Coups,V,P).
suiteTestHeuristique([],P,P).
suiteTestHeuristique([C-J|R],P,F) :-
    once(jouerCoup(P,C,N,J)), suiteTestHeuristique(R,N,F).

testNombreAlignements :-
    findall([L,C,DL,DC],alignementPossible(L,C,DL,DC),A),
    length(A,69), sort(A,U), length(U,69).

testScoresAlignements :-
    scoreAlignement([-,-,-,-],x,0),
    scoreAlignement([x,-,-,-],x,1),
    scoreAlignement([x,x,-,-],x,10),
    scoreAlignement([x,-,x,x],x,100),
    scoreAlignement([x,x,o,-],x,0),
    scoreAlignement([o,o,o,-],x,-100).

testHeuristiquesVide :-
    plateauInitial(P), evaluation(position,P,x,0),
    evaluation(alignement,P,x,0).

testHeuristiquesCentre :-
    plateauTestHeuristique([4-x],P),
    evaluation(position,P,x,7), evaluation(alignement,P,x,7),
    evaluation(alignement,P,o,-7).

testComparaisonHeuristiques :-
    plateauTestHeuristique([1-x,2-x,3-x],P),
    evaluation(position,P,x,12), evaluation(alignement,P,x,117).

testSymetrieHeuristiques :-
    plateauTestHeuristique([4-x,3-o,4-x,3-o,2-x,5-o],P),
    forall(member(T,[position,alignement]),
        (evaluation(T,P,x,A), evaluation(T,P,o,B), A =:= -B)).

testEvaluationVictoire :-
    plateauTestHeuristique([1-x,7-o,2-x,7-o,3-x,6-o,4-x],P),
    forall(member(T,[position,alignement]),
        (evaluation(T,P,x,10000), evaluation(T,P,o,-10000))).

testEvaluationEgalite :-
    P = [[x,x,o,o,x,x,o],[o,o,x,x,o,o,x],
         [x,x,o,o,x,x,o],[o,o,x,x,o,o,x],
         [x,x,o,o,x,x,o],[o,o,x,x,o,o,x]],
    gameover(P,egalite),
    forall(member(T,[position,alignement]),evaluation(T,P,x,0)).

testMinMaxVictoire :-
    plateauTestHeuristique([1-x,7-o,2-x,7-o,3-x,6-o],P),
    forall(member(T,[position,alignement]),
        (once(choisirCoupMinMax(T,P,x,1,C)), C == 4)).

testMinMaxDefense :-
    plateauTestHeuristique([7-x,1-o,7-x,2-o,6-x,3-o],P),
    forall(member(T,[position,alignement]),
        (once(choisirCoupMinMax(T,P,x,2,C)), C == 4)).

testsHeuristiques :-
    once(testNombreAlignements), writeln('OK : testNombreAlignements'),
    once(testScoresAlignements), writeln('OK : testScoresAlignements'),
    once(testHeuristiquesVide), writeln('OK : testHeuristiquesVide'),
    once(testHeuristiquesCentre), writeln('OK : testHeuristiquesCentre'),
    once(testComparaisonHeuristiques), writeln('OK : testComparaisonHeuristiques'),
    once(testSymetrieHeuristiques), writeln('OK : testSymetrieHeuristiques'),
    once(testEvaluationVictoire), writeln('OK : testEvaluationVictoire'),
    once(testEvaluationEgalite), writeln('OK : testEvaluationEgalite'),
    once(testMinMaxVictoire), writeln('OK : testMinMaxVictoire'),
    once(testMinMaxDefense), writeln('OK : testMinMaxDefense').

% Test d'integration plus long : deux parties completes a profondeur 1.
testTournoi :-
    tournoi(1,1,H1,H2,Eg), H1+H2+Eg =:= 2.

% --- Tests supplementaires H3 ---
testGraviteH3 :-
    plateauInitial(P), caseJouable(P,6,4),
    \+ caseJouable(P,5,4),
    plateauTestHeuristique([4-x],Q),
    caseJouable(Q,5,4), \+ caseJouable(Q,6,4).

testMenacesH3 :-
    plateauTestHeuristique([1-x,2-x,3-x],P),
    scoreAlignementTactique(P,6,1,0,1,x,100),
    scoreAlignementTactique(P,6,1,0,1,o,-100),
    plateauTestHeuristique([1-o,1-x,2-o,2-x,3-o,3-x],Q),
    scoreAlignementTactique(Q,5,1,0,1,x,25),
    scoreAlignementTactique(Q,5,1,0,1,o,-25),
    once(jouerCoup(Q,4,R,o)),
    scoreAlignementTactique(R,5,1,0,1,x,100).

testEvaluationH3 :-
    plateauInitial(P), evaluation(tactique,P,x,0),
    plateauTestHeuristique([4-x],Q), evaluation(tactique,Q,x,7),
    plateauTestHeuristique([1-o,1-x,2-o,2-x,3-o,3-x],R),
    evaluation(tactique,R,x,A), evaluation(tactique,R,o,B), A =:= -B,
    plateauTestHeuristique([1-x,7-o,2-x,7-o,3-x,6-o,4-x],V),
    evaluation(tactique,V,x,10000), evaluation(tactique,V,o,-10000).

testMinMaxH3 :-
    plateauTestHeuristique([1-x,7-o,2-x,7-o,3-x,6-o],P),
    once(choisirCoupMinMax(tactique,P,x,1,C1)), C1 == 4,
    plateauTestHeuristique([7-x,1-o,7-x,2-o,6-x,3-o],Q),
    once(choisirCoupMinMax(tactique,Q,x,2,C)), C == 4.

testsH3 :-
    once(testGraviteH3), writeln('OK : testGraviteH3'),
    once(testMenacesH3), writeln('OK : testMenacesH3'),
    once(testEvaluationH3), writeln('OK : testEvaluationH3'),
    once(testMinMaxH3), writeln('OK : testMinMaxH3').
