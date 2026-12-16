%   swipl -g "LACOMMANDE,halt" puissance4.pl experiences.pl ou lancer le terminal interactif : swipl puissance4.pl experiences.pl

% Preuve victoire : 6 requêtes (chacune joue une partie entière de l’IA contre elle-même).

inferences(mm(simple,4),partout,I).      inferences(mm(simple,4),dernierPion,I).
inferences(mm(simple,5),partout,I).      inferences(mm(simple,5),dernierPion,I).
inferences(ab(simple,7),partout,I).      inferences(ab(simple,7),dernierPion,I).


% Preuve IA simples : 3 tournois.

tournoi(aleatoire,aleatoire,1000).
tournoi(gagnante,aleatoire,200).
tournoi(ab(simple,5),gagnante,50).


% Preuve heuristiques : 3 tournois et 2 mesures. Celui à profondeur 5 est long.

tournoi(ab(tactique,3),ab(simple,3),20).
tournoi(ab(tactique,4),ab(simple,4),20).
tournoi(ab(tactique,5),ab(simple,5),20).
inferences(ab(simple,5),dernierPion,I).
inferences(ab(tactique,5),dernierPion,I).


% Coût d’une partie (la courbe) : 14 points. Deux forall les affichent d’un coup ; MinMax 6 est long.

forall(between(1,6,P), (inferences(mm(simple,P),dernierPion,I), writeln(P-I))).
forall(between(1,8,P), (inferences(ab(simple,P),dernierPion,I), writeln(P-I))).