# Puissance 4 en Prolog

Projet ALIA – 4IF, INSA Lyon.

Première version du jeu Puissance 4, inspirée de la structure du corrigé du morpion.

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
  4. `IA minmax` (minmax de profondeur 5, voir ci-dessous)
  5. `IA alphabeta` (même résultat que minmax, mais avec élagage alpha-bêta : plus rapide)
- Saisies protégées par `throw/catch` : `lireEntier/1` lève l'exception `saisie_invalide` si on ne tape pas un entier ; elle est rattrapée par `catch`, un message s'affiche et la saisie est redemandée (de même pour une colonne pleine ou un numéro de menu inconnu).
- Lancement direct possible sans menu via `go(StratX, StratO).` (ex: `go(humain, ia_minmax).`).

## IA minmax

- **Évaluation** (`evaluation/3`) : +10000 si le joueur a gagné, -10000 s'il a perdu, 0 en cas d'égalité, sinon une heuristique.
- **Heuristique** (`heuristique/3`) : chaque case a un poids égal au nombre d'alignements de 4 qui la traversent (13 au centre, 3 dans les coins). Le score est la somme des poids des pions du joueur moins celle de l'adversaire.
- **Recherche** : l'IA explore 5 demi-coups (`profondeurMinMax(5)`) et joue le coup de meilleure valeur, au hasard parmi les ex æquo. Une victoire proche vaut un peu plus qu'une victoire lointaine, et une défaite lointaine un peu moins grave qu'une défaite proche.

## IA alphabeta

- Même évaluation et même profondeur que minmax, donc **même valeur trouvée** (vérifié par le test `alphaBetaMemeValeurQueMinMax`).
- On transporte deux bornes : `Alpha` (ce que l'IA est déjà sûre d'obtenir) et `Beta` (ce que l'adversaire est déjà sûr d'obtenir). Dès que `Alpha >= Beta` dans un nœud, les coups restants de ce nœud ne peuvent plus changer la décision : on les coupe.
- Les colonnes sont essayées du centre vers les bords (`[4,3,5,2,6,1,7]`) pour que les bons coups arrivent tôt et provoquent plus de coupures.

## Exécution avec SWISH

1. Ouvrir [SWISH](https://swish.swi-prolog.org/).
2. Copier le contenu de `puissance4.pl` dans la zone Program.
3. Saisir la requête suivante dans la zone Query, puis cliquer sur Run :

```prolog
go.
```

Le programme affiche le plateau à chaque tour et le résultat à la fin de la partie.

## Exécution en local

Avec SWI-Prolog installé, ouvrir un terminal dans le dossier du projet :

```bash
swipl -s puissance4.pl
```

Puis saisir `go.` dans la console Prolog.

## Tests

Les tests utilisent `plunit` (bibliothèque de tests unitaires de SWI-Prolog) :

```bash
swipl -g run_tests -t halt tests.pl
```

5 tests : gravité, victoire dans les 4 directions, égalité, coup gagnant et blocage des IA, même valeur pour minmax et alphabeta.

## Expériences

`swipl puissance4.pl experiences.pl`, puis par exemple `inferences(alphabeta,5,Valeur,Inferences).` (nombre d'appels de prédicats d'une recherche) ou `tournoi(ab(5),aleatoire,20,V1,V2,Nuls).`
