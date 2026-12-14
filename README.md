# Puissance 4 en Prolog

Projet ALIA – 4IF, INSA Lyon.

## Fonctionnalités actuelles

- Plateau de 6 lignes et 7 colonnes, affiché en mode texte.
- Deux joueurs : `x` et `o` ; `-` représente une case vide.
- Plateau stocké dans un terme `p(C1,...,C42,DernierCoup)` : les 42 cases rangées ligne par ligne (la case ligne L, colonne C est l'argument `(L-1)*7+C`, lue directement avec `arg/3`), plus la colonne du dernier coup joué (0 au début).
- Détection de victoire autour du dernier coup : une partie s'arrête dès qu'un joueur aligne 4 pions, donc seul le dernier pion posé peut créer un alignement. `gagne/2` compte les pions alignés avec lui dans les 4 directions au lieu de parcourir tout le plateau.
- Vérification des colonnes disponibles et gestion de la gravité.
- Détection des victoires horizontales, verticales et diagonales, ainsi que des matchs nuls.
- Menu interactif au lancement (`go.`) permettant de choisir pour chaque joueur (`x` et `o`) :
  1. `Humain` (saisie de la colonne au clavier, suivie d'un point `.`, ex: `4.`)
  2. `IA aleatoire` (coup aléatoire parmi les colonnes autorisées)
  3. `IA aleatoire avec coup gagnant` (joue un coup gagnant s'il en existe un, sinon joue aléatoirement)
  4. `IA minmax, heuristique simple` (profondeur 5)
  5. `IA minmax, heuristique tactique` (profondeur 5)
  6. `IA alphabeta, heuristique simple` (profondeur 7)
  7. `IA alphabeta, heuristique tactique` (profondeur 7)
- Saisies protégées par `throw/catch` : `lireEntier/1` lève l'exception `saisie_invalide` si on ne tape pas un entier ; elle est rattrapée par `catch`, un message s'affiche et la saisie est redemandée (de même pour une colonne pleine ou un numéro de menu inconnu).
- Lancement direct possible sans menu via `go(StratX, StratO).` (ex: `go(humain, ia_alphabeta_tactique).`).

## IA minmax

- **Évaluation** (`evaluation/4`) : +10000 si le joueur a gagné, -10000 s'il a perdu, 0 en cas d'égalité, sinon l'heuristique choisie (`simple` ou `tactique`). Les deux heuristiques restent dans le programme pour pouvoir les comparer.
- **Heuristique simple** (`heuristique(simple,...)`, première version) : chaque case a un poids égal au nombre d'alignements de 4 qui la traversent (13 au centre, 3 dans les coins). Le score est la somme des poids des pions du joueur moins celle de l'adversaire.
- **Heuristique tactique** (`heuristique(tactique,...)`, deuxième version) : les 69 alignements de quatre cases possibles sont évalués du point de vue du joueur. Un alignement qui contient des pions des deux joueurs vaut 0. Un alignement qui ne contient que ses pions et des cases vides vaut 1, 10 ou 100 selon qu'il contient un, deux ou trois pions. Pour trois pions, la valeur est réduite à 25 si la case manquante ne peut pas encore être jouée (gravité). Les alignements adverses comptent avec le signe opposé. L'heuristique vaut donc au plus 69 × 100 = 6900, moins qu'une victoire.
- **Recherche** : l'IA explore 5 demi-coups (`profondeurMinMax(5)`) et joue le coup de meilleure valeur, au hasard parmi les ex æquo. Une victoire proche vaut un peu plus qu'une victoire lointaine, et une défaite lointaine un peu moins grave qu'une défaite proche.

## IA alphabeta

- Même évaluation que minmax : à profondeur égale, **même valeur trouvée** (vérifié par le test `alphaBetaMemeValeurQueMinMax`).
- On transporte deux bornes : `Alpha` (ce que l'IA est déjà sûre d'obtenir) et `Beta` (ce que l'adversaire est déjà sûr d'obtenir). Dès que `Alpha >= Beta` dans un nœud, les coups restants de ce nœud ne peuvent plus changer la décision : on les coupe.
- Les colonnes sont essayées du centre vers les bords (`[4,3,5,2,6,1,7]`) pour que les bons coups arrivent tôt et provoquent plus de coupures.
- Grâce aux coupures, alphabeta explore 7 demi-coups (`profondeurAlphaBeta(7)`) au lieu de 5, pour un temps de calcul comparable.

## Utilisation

Sur [SWISH](https://swish.swi-prolog.org/), copier `puissance4.pl` dans Program, puis exécuter `go.`. Pour une partie directe : `go(humain,ia_minmax).` ou `go(ia_aleatoire,ia_alphabeta).`

En local : `swipl -s puissance4.pl`, puis `go.`.

## Tests

Les tests utilisent `plunit` (bibliothèque de tests unitaires de SWI-Prolog) :

```bash
swipl -g run_tests -t halt tests.pl
```

5 tests : gravité, victoire dans les 4 directions, égalité, coup gagnant et blocage des IA, même valeur pour minmax et alphabeta.

## Expériences

`swipl puissance4.pl experiences.pl`, puis par exemple `inferences(alphabeta,simple,5,Valeur,Inferences).` (nombre d'appels de prédicats d'une recherche) ou `tournoi(ab(tactique,4),ab(simple,4),20,V1,V2,Nuls).` (stratégies : `aleatoire`, `gagnante`, `mm(Heuristique,Profondeur)`, `ab(Heuristique,Profondeur)`).

Le fichier autonome `experiments/comparaison_heuristiques.pl` conserve les trois heuristiques essayées : H1 (poids des cases), H2 (alignements) et H3 (alignements et gravité, celle retenue). Le charger seul, sans le programme principal. Les commandes suivantes équilibrent les premiers joueurs (2*N parties) :

```prolog
tournoi(position,alignement,5,2,H1,H2,Eg).
tournoi(alignement,tactique,5,2,H2,H3,Eg).
```

Premiers résultats obtenus sur SWISH : H1 contre H2, profondeur 2 : 3 victoires H1 et 9 H2 sur 12 parties ; profondeur 3 : 6 victoires chacun sur 12 parties. H2 contre H3, profondeur 2 : 0 victoire H2, 1 victoire H3 et 1 nul sur 2 parties. Ces échantillons sont trop petits pour conclure à une supériorité générale de H3.
