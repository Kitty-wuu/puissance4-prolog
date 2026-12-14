% Puissance 4 - menu, joueur humain, IA aleatoire, IA avec coup gagnant,
% IA minmax et IA alphabeta, chacune avec l'heuristique simple ou tactique.
:- use_module(library(random)).                               % Charge random_member/2 pour les choix aleatoires.
:- dynamic plateau/1.                                         % Autorise la modification dynamique du plateau courant.
:- dynamic profondeurMinMax/1.                                % Profondeurs modifiables (utile pour les experiences).
:- dynamic profondeurAlphaBeta/1.
:- dynamic victoire/1.                                        % Methode de detection de victoire (modifiable).
:- discontiguous choisirCoup/4.                               % Les clauses de choisirCoup/4 sont reparties dans le fichier.
:- discontiguous heuristique/4.                               % Chaque heuristique est definie pres de ses predicats.

% --- Plateau (6 lignes x 7 colonnes, du haut vers le bas) ---
% - = case vide, x et o = pions des deux joueurs.
% Le plateau est un terme p(C1,...,C42,DernierCoup) :
%   - les 42 cases, rangees ligne par ligne : la case (Ligne,Colonne) est
%     l'argument numero (Ligne-1)*7+Colonne, lu directement avec arg/3 ;
%   - le 43e argument est la colonne du dernier coup joue (0 au debut).
plateauInitial(Plateau) :- length(Cases,42),                  % Cree une liste de 42 cases.
                           maplist(=(-),Cases),               % Remplit chaque case avec le symbole - (vide).
                           append(Cases,[0],Arguments),       % Ajoute le dernier coup : 0 (aucun coup joue).
                           Plateau =.. [p|Arguments].         % Transforme la liste en terme p(-,-,...,-,0).
dernierCoup(Plateau,Colonne) :- arg(43,Plateau,Colonne).      % Colonne du dernier coup joue.

case(Plateau,NumLigne,Colonne,Contenu) :-
    between(1,6,NumLigne),                                    % Verifie que NumLigne est entre 1 et 6.
    between(1,7,Colonne),                                     % Verifie que Colonne est entre 1 et 7.
    Indice is (NumLigne-1)*7+Colonne,                         % Calcule le numero de la case
    arg(Indice,Plateau,Contenu).                              % et la lit directement dans le terme.

init :- plateauInitial(Plateau),                              % Construit un plateau initial vide.
        retractall(plateau(_)),                               % Supprime l'ancien plateau eventuel en memoire.
        assertz(plateau(Plateau)).                            % Enregistre le nouveau plateau courant.

% --- Affichage du plateau ---
afficher(Plateau) :-
    writeln('  1 2 3 4 5 6 7'),                               % Affiche les numeros des 7 colonnes.
    forall(between(1,6,NumLigne),                             % Pour chacune des 6 lignes :
           ( write('| '),                                     % affiche la bordure gauche,
             forall(case(Plateau,NumLigne,_,Case),            % chaque case de la ligne
                    format('~w ',[Case])),                    % suivie d'un espace,
             writeln('|') )),                                 % puis la bordure droite.
    nl.                                                       % Saute une ligne apres le plateau.

% --- Regles de base des coups ---
coupAutorise(Plateau,Colonne) :-                              % Un coup est autorise si la colonne existe (1 a 7)
    between(1,7,Colonne),                                     % et si sa case du haut (ligne 1)
    arg(Colonne,Plateau,-).                                   % est encore vide (-).
changer(x,o).                                                 % Alterne du joueur x vers le joueur o.
changer(o,x).                                                 % Alterne du joueur o vers le joueur x.

% Remplacement fonctionnel : ne modifie pas la base de connaissances.
remplacer(1,[_|Reste],Valeur,[Valeur|Reste]) :- !.            % Cas de base ; coupure verte (la clause 2 exige Position > 1).
remplacer(Position,[Tete|Reste],Valeur,[Tete|NouveauReste]) :-
    Position > 1,                                             % Continue tant que la position cible > 1.
    PositionSuivante is Position-1,                           % Decremente l'indice de position restant.
    remplacer(PositionSuivante,Reste,Valeur,NouveauReste).    % Remplace recursivement dans le reste de la liste.

% Joue un pion dans la case vide la plus basse de la colonne choisie.
jouerCoup(Plateau,Colonne,NouveauPlateau,Joueur) :-
    coupAutorise(Plateau,Colonne),                            % Verifie que la colonne choisie est jouable.
    member(NumLigne,[6,5,4,3,2,1]),                           % Parcourt les lignes du bas vers le haut
    case(Plateau,NumLigne,Colonne,-), !,                      % et s'arrete a la premiere case vide (la plus basse).
    Indice is (NumLigne-1)*7+Colonne,                         % Numero de cette case dans le terme.
    Plateau =.. [p|Arguments],                                % Liste des 42 cases + dernier coup.
    remplacer(Indice,Arguments,Joueur,Arguments1),            % Place le pion du joueur dans cette case
    remplacer(43,Arguments1,Colonne,Arguments2),              % et retient la colonne jouee.
    NouveauPlateau =.. [p|Arguments2].                        % Reconstruit un nouveau terme (l'ancien est intact).

% --- Detection de victoire et de fin de partie ---
direction(0,1).                                               % Direction horizontale.
direction(1,0).                                               % Direction verticale.
direction(1,1).                                               % Diagonale descendante vers la droite.
direction(1,-1).                                              % Diagonale descendante vers la gauche.

% Deux versions de la detection de victoire, choisies par victoire/1 :
%   partout     : premiere version, on cherche un alignement en partant de chaque pion ;
%   dernierPion : version actuelle, on ne regarde qu'autour du dernier pion joue.
% Les deux donnent le meme resultat ; seule la quantite de calcul change.
victoire(dernierPion).                                        % Methode utilisee par defaut.

gagne(Plateau,Joueur) :-
    victoire(Methode),                                        % Methode choisie,
    gagne(Methode,Plateau,Joueur).                            % puis la version correspondante.

% Premiere version : pour chaque pion du plateau et chaque direction,
% on verifie si les 3 cases suivantes sont aussi au joueur.
gagne(partout,Plateau,Joueur) :-
    member(Joueur,[x,o]),                                     % Teste pour x puis pour o.
    case(Plateau,NumLigne,Colonne,Joueur),                    % Trouve une case contenant le pion du joueur.
    direction(DeltaLigne,DeltaColonne),                       % Essaie une des quatre directions.
    forall(between(1,3,Pas),                                  % Verifie les 3 cases suivantes dans cette direction :
           ( LigneSuivante is NumLigne+Pas*DeltaLigne,
             ColonneSuivante is Colonne+Pas*DeltaColonne,
             case(Plateau,LigneSuivante,ColonneSuivante,Joueur) )),
    !.                                                        % Coupe des qu'un alignement de 4 est trouve.

% Version actuelle : une partie s'arrete des qu'un joueur aligne 4 pions, un alignement
% ne peut donc venir que du dernier pion joue. On ne regarde que les cases autour de lui.
gagne(dernierPion,Plateau,Joueur) :-
    dernierCoup(Plateau,Colonne),                             % Colonne du dernier coup.
    member(NumLigne,[1,2,3,4,5,6]),                           % Cherche du haut vers le bas
    case(Plateau,NumLigne,Colonne,Pion), Pion \== (-), !,     % le pion le plus haut de la colonne (le dernier pose).
    Joueur = Pion,                                            % Seul ce joueur peut avoir gagne.
    direction(DeltaLigne,DeltaColonne),                       % Pour une des quatre directions,
    pionsAlignes(Plateau,NumLigne,Colonne,DeltaLigne,DeltaColonne,Joueur,Avant), % compte ses pions d'un cote
    MoinsDeltaLigne is -DeltaLigne, MoinsDeltaColonne is -DeltaColonne,
    pionsAlignes(Plateau,NumLigne,Colonne,MoinsDeltaLigne,MoinsDeltaColonne,Joueur,Apres), % et de l'autre.
    Avant+Apres >= 3, !.                                      % 3 pions en plus du dernier = 4 alignes.

% Nombre de pions de Joueur a la suite de la case (NumLigne,Colonne) dans une direction.
pionsAlignes(Plateau,NumLigne,Colonne,DeltaLigne,DeltaColonne,Joueur,Nombre) :-
    LigneSuivante is NumLigne+DeltaLigne,
    ColonneSuivante is Colonne+DeltaColonne,
    ( case(Plateau,LigneSuivante,ColonneSuivante,Joueur) ->   % La case suivante est a Joueur :
        pionsAlignes(Plateau,LigneSuivante,ColonneSuivante,DeltaLigne,DeltaColonne,Joueur,Reste),
        Nombre is Reste+1                                     % on la compte et on continue.
    ; Nombre = 0 ).                                           % Sinon l'alignement s'arrete.

% Priorite a la victoire sur l'egalite, y compris au dernier coup.
gameover(Plateau,Resultat) :- gagne(Plateau,Gagnant), !, Resultat = Gagnant. % Si un joueur gagne, renvoie ce joueur.
gameover(Plateau,egalite) :- \+ coupAutorise(Plateau,_).      % Sinon, si aucune colonne n'est libre, egalite.

% --- Heuristique simple : matrice de poids des cases (premiere version) ---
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

% Heuristique simple : score de Joueur moins score de son adversaire (> 0 = avantage Joueur).
heuristique(simple,Plateau,Joueur,Valeur) :-
    changer(Joueur,Adversaire),                               % Determine l'adversaire de Joueur.
    scorePoids(Plateau,Joueur,ScoreJoueur),                   % Score des pions de Joueur.
    scorePoids(Plateau,Adversaire,ScoreAdversaire),           % Score des pions de l'adversaire.
    Valeur is ScoreJoueur-ScoreAdversaire.                    % Difference des deux scores.

% --- Heuristique tactique : alignements et gravite (deuxieme version) ---
% On regarde les 69 alignements de 4 cases possibles sur le plateau.
% Un alignement compte s'il ne contient que les pions d'un seul joueur :
% 1, 10 ou 100 points pour 1, 2 ou 3 pions (positif pour Joueur, negatif pour l'adversaire).
% Les extremites suffisent pour verifier qu'un alignement tient dans le plateau.
alignementPossible(L,C,DL,DC) :-
    between(1,6,L), between(1,7,C), direction(DL,DC),        % Case de depart et direction,
    LF is L+3*DL, CF is C+3*DC,                               % case d'arrivee (3 pas plus loin)
    between(1,6,LF), between(1,7,CF).                         % qui doit etre dans le plateau.

% Liste des 4 cases de l'alignement.
contenuAlignement(Plateau,L,C,DL,DC,Contenu) :-
    findall(Pion,
        (between(0,3,I), LI is L+I*DL, CI is C+I*DC,
         case(Plateau,LI,CI,Pion)), Contenu).

poidsAlignement(0,0).
poidsAlignement(1,1).
poidsAlignement(2,10).
poidsAlignement(3,100).
poidsAlignement(4,0).                                         % Les victoires sont traitees par evaluation/4.

compterPions(Contenu,Joueur,Nombre) :-
    findall(Joueur,member(Joueur,Contenu),Pions),
    length(Pions,Nombre).

% Score d'un alignement pour Joueur : 0 s'il contient des pions des deux joueurs.
scoreAlignement(Contenu,Joueur,Score) :-
    changer(Joueur,Adversaire),
    compterPions(Contenu,Joueur,N1),
    compterPions(Contenu,Adversaire,N2),
    ( N1 =:= 0 -> poidsAlignement(N2,Poids), Score is -Poids  % Seulement l'adversaire : negatif.
    ; N2 =:= 0 -> poidsAlignement(N1,Score)                   % Seulement Joueur : positif.
    ; Score = 0 ).                                            % Les deux : alignement bloque.

% Prise en compte de la gravite : une case vide est jouable si elle est en bas ou soutenue.
caseJouable(Plateau,L,C) :-
    case(Plateau,L,C,-),
    ( L =:= 6 -> true
    ; Dessous is L+1,
      case(Plateau,Dessous,C,Pion), Pion \== (-) ).

% Une menace de 3 pions dont la case manquante n'est pas encore jouable vaut un quart.
scoreAlignementTactique(Plateau,L,C,DL,DC,Joueur,Score) :-
    contenuAlignement(Plateau,L,C,DL,DC,Contenu),
    scoreAlignement(Contenu,Joueur,Base),
    ( abs(Base) =:= 100 ->
        nth0(I,Contenu,-),                                    % Position de la case manquante.
        LV is L+I*DL, CV is C+I*DC,
        ( caseJouable(Plateau,LV,CV) -> Score = Base
        ; Score is Base // 4 )
    ; Score = Base ).

% Heuristique tactique : somme des scores des 69 alignements (> 0 = avantage Joueur).
heuristique(tactique,Plateau,Joueur,Valeur) :-
    findall(Score,
        (alignementPossible(L,C,DL,DC),
         scoreAlignementTactique(Plateau,L,C,DL,DC,Joueur,Score)),
        Scores),
    sum_list(Scores,Valeur).

% Evaluation : 10000 si Joueur a gagne, -10000 s'il a perdu (l'heuristique simple vaut au plus
% 276, la tactique 69 x 100 = 6900), 0 en cas d'egalite (plateau plein), sinon l'heuristique
% choisie : Heuristique = simple ou tactique.
evaluation(Heuristique,Plateau,Joueur,Valeur) :-
    changer(Joueur,Adversaire),                               % Determine l'adversaire de Joueur.
    ( gagne(Plateau,Joueur) -> Valeur = 10000                 % Joueur a gagne : score enorme positif.
    ; gagne(Plateau,Adversaire) -> Valeur = -10000            % Joueur a perdu : score enorme negatif.
    ; \+ coupAutorise(Plateau,_) -> Valeur = 0                % Plateau plein sans gagnant : egalite.
    ; heuristique(Heuristique,Plateau,Joueur,Valeur)          % Sinon : heuristique choisie.
    ).

% --- Joueur humain : saisie protegee par throw/catch ---
% lireEntier(N) : lit un entier au clavier, leve l'exception saisie_invalide sinon.
lireEntier(N) :-
    catch(read(N),_,throw(saisie_invalide)),                  % Erreur de syntaxe (ex: "4" sans point).
    ( N == end_of_file -> halt                                % Entree fermee : on quitte le programme.
    ; integer(N) -> true                                      % C'est bien un entier.
    ; throw(saisie_invalide) ).                               % Sinon (atome, flottant...) : exception.

choisirCoup(humain,Plateau,Joueur,Colonne) :-
    format('Joueur ~w - colonne (1-7, suivi d''un point, ex: 4.) : ',[Joueur]),
    catch(lireEntier(Choix),saisie_invalide,Choix = 0),       % Saisie invalide : Choix = 0, colonne refusee.
    ( coupAutorise(Plateau,Choix) -> Colonne = Choix          % Colonne libre : on la retient.
    ; writeln('Colonne invalide ou pleine, recommencez.'),    % Sinon message
      choisirCoup(humain,Plateau,Joueur,Colonne) ).           % et nouvelle saisie.

% --- IA simples ---
% IA aleatoire : tire un coup au hasard parmi les colonnes disponibles.
choisirCoup(ia_aleatoire,Plateau,_Joueur,Colonne) :-
    findall(Coup,coupAutorise(Plateau,Coup),CoupsPossibles),  % Liste toutes les colonnes jouables.
    random_member(Colonne,CoupsPossibles).                    % Choisit une colonne au hasard dans la liste.

% IA gagnante : joue un coup gagnant s'il en existe un, sinon joue au hasard.
choisirCoup(ia_gagnante,Plateau,Joueur,Colonne) :-
    coupAutorise(Plateau,Colonne),                            % Essaie chaque colonne jouable :
    jouerCoup(Plateau,Colonne,NouveauPlateau,Joueur),         % simule le coup,
    gagne(NouveauPlateau,Joueur), !.                          % et le garde s'il fait gagner.
choisirCoup(ia_gagnante,Plateau,Joueur,Colonne) :-
    choisirCoup(ia_aleatoire,Plateau,Joueur,Colonne).         % Sinon, delegue a l'IA aleatoire.

% --- IA minmax et alphabeta ---
profondeurMinMax(5).                                          % MinMax regarde 5 demi-coups devant lui.
profondeurAlphaBeta(7).                                       % AlphaBeta coupe des branches : il peut regarder 7 demi-coups
                                                              % pour un temps de calcul comparable.
profondeur(minmax,Profondeur) :- profondeurMinMax(Profondeur).
profondeur(alphabeta,Profondeur) :- profondeurAlphaBeta(Profondeur).

% Ces IA choisissent leur coup de la meme facon : elles evaluent chaque coup possible
% avec leur algorithme et leur heuristique, et jouent le meilleur (au hasard parmi les ex aequo).
% Chaque algorithme existe avec les deux heuristiques, pour pouvoir les comparer.
choisirCoup(ia_minmax_simple,Plateau,Joueur,Colonne) :-
    meilleurCoup(minmax,simple,Plateau,Joueur,Colonne).
choisirCoup(ia_minmax_tactique,Plateau,Joueur,Colonne) :-
    meilleurCoup(minmax,tactique,Plateau,Joueur,Colonne).
choisirCoup(ia_alphabeta_simple,Plateau,Joueur,Colonne) :-
    meilleurCoup(alphabeta,simple,Plateau,Joueur,Colonne).
choisirCoup(ia_alphabeta_tactique,Plateau,Joueur,Colonne) :-
    meilleurCoup(alphabeta,tactique,Plateau,Joueur,Colonne).

meilleurCoup(Algo,Heuristique,Plateau,Joueur,Colonne) :-
    profondeur(Algo,Profondeur),                              % Nombre de demi-coups a explorer.
    ProfondeurRestante is Profondeur-1,                       % Le coup de l'IA compte pour un demi-coup.
    changer(Joueur,Adversaire),                               % Apres le coup de l'IA, l'adversaire joue.
    findall(Valeur-Coup,                                      % Pour chaque coup possible de l'IA :
            ( coupAutorise(Plateau,Coup),                     % genere une colonne jouable,
              jouerCoup(Plateau,Coup,NouveauPlateau,Joueur),  % simule le coup,
              valeur(Algo,Heuristique,NouveauPlateau,Joueur,Adversaire,
                     ProfondeurRestante,Valeur) ),            % et evalue la suite de la partie.
            CoupsEvalues),
    max_member(Meilleure-_,CoupsEvalues),                     % Trouve la meilleure valeur.
    findall(Coup,member(Meilleure-Coup,CoupsEvalues),
            MeilleursCoups),                                  % Garde les coups qui l'atteignent
    random_member(Colonne,MeilleursCoups),                    % et en choisit un au hasard.
    format('Score ~w du coup joue : ~w~n',[Algo,Meilleure]).  % Affiche le score du coup choisi.

valeur(minmax,Heuristique,Plateau,Joueur,Courant,Profondeur,Valeur) :-
    minmax(Heuristique,Plateau,Joueur,Courant,Profondeur,Valeur).
valeur(alphabeta,Heuristique,Plateau,Joueur,Courant,Profondeur,Valeur) :-
    alphabeta(Heuristique,Plateau,Joueur,Courant,Profondeur,-1000000,1000000,Valeur). % Fenetre de depart : -infini a +infini.

% minmax(Heuristique,Plateau,Joueur,Courant,Profondeur,Valeur) : Valeur de Plateau pour Joueur (l'IA),
% sachant que Courant doit jouer et qu'il reste Profondeur demi-coups a explorer.
minmax(Heuristique,Plateau,Joueur,_,Profondeur,Valeur) :-
    gameover(Plateau,_), !,                                   % Partie finie (victoire, defaite, egalite) :
    evaluation(Heuristique,Plateau,Joueur,Evaluation),        % evalue la position finale,
    Valeur is Evaluation+sign(Evaluation)*Profondeur.         % gagner tot et perdre tard valent mieux.
minmax(Heuristique,Plateau,Joueur,_,0,Valeur) :- !,           % Profondeur maximale atteinte :
    evaluation(Heuristique,Plateau,Joueur,Valeur).            % evalue la position avec l'heuristique.
minmax(Heuristique,Plateau,Joueur,Courant,Profondeur,Valeur) :-
    ProfondeurRestante is Profondeur-1,                       % Descend d'un demi-coup.
    changer(Courant,Suivant),                                 % Determine qui jouera ensuite.
    findall(ValeurCoup,                                       % Evalue chaque coup possible de Courant :
            ( coupAutorise(Plateau,Coup),                     % genere une colonne jouable,
              jouerCoup(Plateau,Coup,NouveauPlateau,Courant), % simule le coup,
              minmax(Heuristique,NouveauPlateau,Joueur,Suivant,
                     ProfondeurRestante,ValeurCoup) ),        % et evalue recursivement la suite.
            Valeurs),
    ( Courant == Joueur -> max_list(Valeurs,Valeur)           % Tour de l'IA : elle maximise.
    ; min_list(Valeurs,Valeur)                                % Tour de l'adversaire : il minimise.
    ).

% alphabeta : meme resultat que minmax, mais on arrete d'explorer les coups d'un noeud
% des qu'on sait qu'il ne pourra pas changer la decision prise plus haut.
%   Alpha = meilleure valeur que l'IA (MAX) est deja sure d'obtenir.
%   Beta  = meilleure valeur que l'adversaire (MIN) est deja sur d'obtenir.
%   Si Alpha >= Beta, la suite des coups de ce noeud est inutile : on coupe.
alphabeta(Heuristique,Plateau,Joueur,_,Profondeur,_,_,Valeur) :-
    gameover(Plateau,_), !,                                   % Partie finie : meme calcul que minmax.
    evaluation(Heuristique,Plateau,Joueur,Evaluation),
    Valeur is Evaluation+sign(Evaluation)*Profondeur.
alphabeta(Heuristique,Plateau,Joueur,_,0,_,_,Valeur) :- !,    % Profondeur maximale atteinte :
    evaluation(Heuristique,Plateau,Joueur,Valeur).            % evaluation heuristique.
alphabeta(Heuristique,Plateau,Joueur,Courant,Profondeur,Alpha,Beta,Valeur) :-
    ProfondeurRestante is Profondeur-1,
    findall(Coup,(member(Coup,[4,3,5,2,6,1,7]),               % Colonnes du centre d'abord : les bons coups
                  coupAutorise(Plateau,Coup)),Coups),         % arrivent tot, donc les coupures aussi.
    ( Courant == Joueur ->                                    % Noeud MAX (tour de l'IA) : part de -infini.
        parcourirMax(Heuristique,Coups,Plateau,Joueur,ProfondeurRestante,Alpha,Beta,-1000000,Valeur)
    ; parcourirMin(Heuristique,Coups,Plateau,Joueur,ProfondeurRestante,Alpha,Beta,1000000,Valeur) % Noeud MIN : part de +infini.
    ).

% Noeud MAX : l'IA (Joueur) joue et garde le maximum.
% Coupure beta si Meilleure >= Beta : l'adversaire, plus haut, ne laissera jamais
% la partie arriver ici, inutile de regarder les autres coups.
parcourirMax(_,[],_,_,_,_,_,Meilleure,Meilleure).
parcourirMax(Heuristique,[Coup|Reste],Plateau,Joueur,Profondeur,Alpha,Beta,Meilleure,Valeur) :-
    changer(Joueur,Adversaire),
    jouerCoup(Plateau,Coup,NouveauPlateau,Joueur),            % L'IA joue Coup,
    alphabeta(Heuristique,NouveauPlateau,Joueur,Adversaire,Profondeur,Alpha,Beta,ValeurCoup), % puis c'est a l'adversaire.
    NouvelleMeilleure is max(Meilleure,ValeurCoup),
    ( NouvelleMeilleure >= Beta -> Valeur = NouvelleMeilleure % Coupure beta : on ignore les coups restants.
    ; NouvelAlpha is max(Alpha,NouvelleMeilleure),            % Sinon on remonte Alpha et on continue.
      parcourirMax(Heuristique,Reste,Plateau,Joueur,Profondeur,NouvelAlpha,Beta,NouvelleMeilleure,Valeur)
    ).

% Noeud MIN : l'adversaire joue et garde le minimum.
% Coupure alpha si Meilleure =< Alpha : l'IA, plus haut, a deja un coup au moins
% aussi bon ailleurs, inutile de regarder les autres coups.
parcourirMin(_,[],_,_,_,_,_,Meilleure,Meilleure).
parcourirMin(Heuristique,[Coup|Reste],Plateau,Joueur,Profondeur,Alpha,Beta,Meilleure,Valeur) :-
    changer(Joueur,Adversaire),
    jouerCoup(Plateau,Coup,NouveauPlateau,Adversaire),        % L'adversaire joue Coup,
    alphabeta(Heuristique,NouveauPlateau,Joueur,Joueur,Profondeur,Alpha,Beta,ValeurCoup), % puis c'est a l'IA.
    NouvelleMeilleure is min(Meilleure,ValeurCoup),
    ( NouvelleMeilleure =< Alpha -> Valeur = NouvelleMeilleure % Coupure alpha : on ignore les coups restants.
    ; NouveauBeta is min(Beta,NouvelleMeilleure),             % Sinon on descend Beta et on continue.
      parcourirMin(Heuristique,Reste,Plateau,Joueur,Profondeur,Alpha,NouveauBeta,NouvelleMeilleure,Valeur)
    ).

% --- Moteur de partie ---
% Boucle de jeu : verifie la fin de partie puis alterne joueurs et strategies.
jouer(Joueur,StratCourante,StratSuivante) :-
    plateau(Plateau), afficher(Plateau),                      % Recupere et affiche le plateau courant.
    ( gameover(Plateau,Resultat) ->                           % Teste si la partie est terminee.
        format('Fin de partie : ~w~n',[Resultat])             % Affiche le gagnant (x/o) ou egalite.
    ; choisirCoup(StratCourante,Plateau,Joueur,Colonne),      % Obtient le coup selon la strategie du joueur.
      format('Joueur ~w : colonne ~w~n',[Joueur,Colonne]),     % Affiche la colonne jouee.
      jouerCoup(Plateau,Colonne,NouveauPlateau,Joueur),       % Calcule le plateau resultant du coup.
      retract(plateau(Plateau)),                              % Remplace l'ancien plateau
      assertz(plateau(NouveauPlateau)),                       % par le nouveau dans la base.
      changer(Joueur,Adversaire),                             % Passe a l'autre joueur (x <-> o).
      jouer(Adversaire,StratSuivante,StratCourante)           % Continue en inversant l'ordre des strategies.
    ).

% --- Menu et lancement ---
choixJoueur(1,humain).                                        % Option 1 du menu : joueur humain.
choixJoueur(2,ia_aleatoire).                                  % Option 2 du menu : IA aleatoire.
choixJoueur(3,ia_gagnante).                                   % Option 3 du menu : IA aleatoire avec coup gagnant.
choixJoueur(4,ia_minmax_simple).                              % Options 4 a 7 : IA minmax et alphabeta,
choixJoueur(5,ia_minmax_tactique).                            % chacune avec l'heuristique simple
choixJoueur(6,ia_alphabeta_simple).                           % (matrice de poids) ou tactique
choixJoueur(7,ia_alphabeta_tactique).                         % (alignements et gravite).

demanderJoueur(Joueur,Strategie) :-
    format('Joueur ~w (1 a 7, ex: 1.) : ',[Joueur]),          % Demande la strategie du joueur x ou o.
    catch(lireEntier(Choix),saisie_invalide,Choix = 0),       % Saisie invalide : Choix = 0, hors menu.
    ( choixJoueur(Choix,Strategie) -> true                    % Numero connu : on retient la strategie.
    ; writeln('Choix invalide, recommencez.'),                % Sinon message
      demanderJoueur(Joueur,Strategie) ).                     % et nouvelle saisie.

go :-
    writeln('=== PUISSANCE 4 ==='),                           % Affiche le titre du menu.
    writeln('1. Humain'),
    writeln('2. IA aleatoire'),
    writeln('3. IA aleatoire avec coup gagnant'),
    profondeurMinMax(ProfondeurMinMax),
    profondeurAlphaBeta(ProfondeurAlphaBeta),
    format('4. IA minmax, heuristique simple (profondeur ~w)~n',[ProfondeurMinMax]),   % Affiche les vraies profondeurs.
    format('5. IA minmax, heuristique tactique (profondeur ~w)~n',[ProfondeurMinMax]),
    format('6. IA alphabeta, heuristique simple (profondeur ~w)~n',[ProfondeurAlphaBeta]),
    format('7. IA alphabeta, heuristique tactique (profondeur ~w)~n~n',[ProfondeurAlphaBeta]),
    demanderJoueur(x,StratX),                                 % Demande le type du joueur x (qui commence).
    demanderJoueur(o,StratO),                                 % Demande le type du joueur o.
    go(StratX,StratO).                                        % Demarre la partie avec ces deux choix.

go(StratX,StratO) :-
    init,                                                     % Initialise un plateau vide.
    jouer(x,StratX,StratO).                                   % Lance la partie en commencant par le joueur x.
