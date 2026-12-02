% Puissance 4 - V0.2 : menu de selection, joueur humain et IA avec coup gagnant.
:- use_module(library(random)).
:- dynamic plateau/1.

% Plateau : six lignes de sept cases, du haut vers le bas.
% e = vide, x et o = joueurs.
plateauInitial(Plateau) :- length(Plateau,6), maplist(ligneVide,Plateau).
ligneVide(Ligne) :- length(Ligne,7), maplist(=(e),Ligne).
init :- plateauInitial(Plateau), retractall(plateau(_)), assertz(plateau(Plateau)).

% Affichage du plateau.
affichePlateau :- plateau(Plateau), afficher(Plateau).
afficher(Plateau) :- writeln('  1 2 3 4 5 6 7'), maplist(afficherLigne,Plateau), nl.
afficherLigne(Ligne) :-
    write('| '), forall(member(Case,Ligne),format('~w ',[Case])), writeln('|').

% Un coup est une colonne dont la case superieure est vide.
coupAutorise([LigneDuHaut|_],Colonne) :- nth1(Colonne,LigneDuHaut,e).
changer(x,o).
changer(o,x).

% Remplacement fonctionnel : ne modifie pas la base de connaissances.
% remplacer(Position, Liste, Valeur, NouvelleListe)
remplacer(1,[_|Reste],Valeur,[Valeur|Reste]).
remplacer(Position,[Tete|Reste],Valeur,[Tete|NouveauReste]) :-
    Position > 1, PositionSuivante is Position-1,
    remplacer(PositionSuivante,Reste,Valeur,NouveauReste).

% Chercher la case vide la plus basse dans la colonne.
jouerCoup(Plateau,Colonne,NouveauPlateau,Joueur) :-
    memberchk(Joueur,[x,o]), coupAutorise(Plateau,Colonne),
    findall(Num,(nth1(Num,Plateau,LigneTestee),nth1(Colonne,LigneTestee,e)),LignesLibres),
    last(LignesLibres,NumLigne), nth1(NumLigne,Plateau,Ligne),
    remplacer(Colonne,Ligne,Joueur,NouvelleLigne),
    remplacer(NumLigne,Plateau,NouvelleLigne,NouveauPlateau).

% Quatre directions : horizontale, verticale, deux diagonales.
direction(0,1).
direction(1,0).
direction(1,1).
direction(1,-1).
case(Plateau,NumLigne,Colonne,Contenu) :-
    between(1,6,NumLigne), between(1,7,Colonne),
    nth1(NumLigne,Plateau,Ligne), nth1(Colonne,Ligne,Contenu).
gagne(Plateau,Joueur) :-
    member(Joueur,[x,o]), case(Plateau,NumLigne,Colonne,Joueur),
    direction(DeltaLigne,DeltaColonne),
    forall(between(1,3,Pas),
           ( LigneSuivante is NumLigne+Pas*DeltaLigne,
             ColonneSuivante is Colonne+Pas*DeltaColonne,
             case(Plateau,LigneSuivante,ColonneSuivante,Joueur) )), !.

% Priorite a la victoire, y compris au dernier coup.
gameover(Plateau,Resultat) :- gagne(Plateau,Gagnant), !, Resultat = Gagnant.
gameover(Plateau,egalite) :- \+ coupAutorise(Plateau,_).
egalite :- plateau(Plateau), gameover(Plateau,egalite).

% Catalogue des strategies disponibles : optionStrategie(Numero, Identifiant, Libelle).
optionStrategie(1, humain, 'Humain').
optionStrategie(2, ia_aleatoire, 'IA aleatoire').
optionStrategie(3, ia_gagnante, 'IA aleatoire avec coup gagnant').

% Lecture securisee d'un terme Prolog (compatible SWI-Prolog et SWISH).
lireTerme(Terme) :-
    flush_output,
    catch(read(Lu), _, (Lu = erreur_syntaxe)),
    ( Lu == end_of_file ->
        writeln('Saisie interrompue.'),
        fail
    ; Terme = Lu
    ).

% IA purement aleatoire parmi les colonnes autorisees.
iaAleatoire(Plateau,Colonne) :-
    findall(Coup,coupAutorise(Plateau,Coup),CoupsPossibles),
    random_member(Colonne,CoupsPossibles).

% Un coup gagnant est une colonne autorisee qui donne immediatement la victoire au joueur.
coupGagnant(Plateau,Joueur,Colonne) :-
    coupAutorise(Plateau,Colonne),
    jouerCoup(Plateau,Colonne,NouveauPlateau,Joueur),
    gagne(NouveauPlateau,Joueur).

% Saisie et validation du coup d'un joueur humain.
demanderCoupHumain(Plateau,Joueur,Colonne) :-
    findall(C,coupAutorise(Plateau,C),CoupsPossibles),
    format('Joueur ~w (humain), choisissez une colonne ~w (ex: 4.) : ',[Joueur,CoupsPossibles]),
    lireTerme(Entree),
    ( integer(Entree), memberchk(Entree,CoupsPossibles) ->
        Colonne = Entree
    ; writeln('Coup invalide. Veuillez entrer un numero de colonne disponible suivi d''un point.'),
      demanderCoupHumain(Plateau,Joueur,Colonne)
    ).

% Interface de strategie : choisirCoup(Strategie, Plateau, Joueur, Colonne).
choisirCoup(humain,Plateau,Joueur,Colonne) :-
    demanderCoupHumain(Plateau,Joueur,Colonne).
choisirCoup(ia_aleatoire,Plateau,_Joueur,Colonne) :-
    iaAleatoire(Plateau,Colonne).
choisirCoup(ia_gagnante,Plateau,Joueur,Colonne) :-
    ( findall(C,coupGagnant(Plateau,Joueur,C),CoupsGagnants),
      CoupsGagnants \= [] ->
        random_member(Colonne,CoupsGagnants)
    ; iaAleatoire(Plateau,Colonne)
    ).

% Seul le moteur de partie modifie le plateau courant.
appliquer(AncienPlateau,NouveauPlateau) :-
    retract(plateau(AncienPlateau)), assertz(plateau(NouveauPlateau)).

% Selection de la strategie associee au joueur courant.
strategieCourante(x,StratX,_StratO,StratX).
strategieCourante(o,_StratX,StratO,StratO).

% Boucle : verifier la fin avant de demander un nouveau coup.
jouer(Joueur,StratX,StratO) :-
    plateau(Plateau), afficher(Plateau),
    ( gameover(Plateau,Resultat) -> format('Fin de partie : ~w~n',[Resultat])
    ; strategieCourante(Joueur,StratX,StratO,Strategie),
      choisirCoup(Strategie,Plateau,Joueur,Colonne),
      format('Joueur ~w : colonne ~w~n',[Joueur,Colonne]),
      jouerCoup(Plateau,Colonne,NouveauPlateau,Joueur),
      appliquer(Plateau,NouveauPlateau),
      changer(Joueur,Adversaire), jouer(Adversaire,StratX,StratO)
    ).

% Menu de selection des joueurs.
afficherOptions :-
    forall(optionStrategie(Num,_,Libelle),
           format('  ~w. ~w~n',[Num,Libelle])).

demanderStrategie(Joueur,Strategie) :-
    format('Choix pour le joueur ~w (1-3, ex: 1.) : ',[Joueur]),
    lireTerme(Entree),
    ( integer(Entree), optionStrategie(Entree,Strategie,_) ->
        true
    ; writeln('Choix invalide. Veuillez entrer 1, 2 ou 3 suivi d''un point.'),
      demanderStrategie(Joueur,Strategie)
    ).

menu :-
    writeln('=== PUISSANCE 4 ==='),
    writeln('Types de joueurs disponibles :'),
    afficherOptions, nl,
    demanderStrategie(x,StratX),
    demanderStrategie(o,StratO),
    go(StratX,StratO).

go(StratX,StratO) :-
    optionStrategie(_,StratX,LibX),
    optionStrategie(_,StratO,LibO),
    format('~nPartie : x (~w) vs o (~w)~n~n',[LibX,LibO]),
    init, jouer(x,StratX,StratO).

go :- menu.
