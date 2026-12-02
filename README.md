# Puissance 4 en Prolog

Projet ALIA – 4IF, INSA Lyon.

Première version du jeu Puissance 4, inspirée de la structure du corrigé du morpion.

## Fonctionnalités actuelles (V0.2)

- Plateau de 6 lignes et 7 colonnes, affiché en mode texte.
- Deux joueurs : `x` et `o` ; `e` représente une case vide.
- Vérification des colonnes disponibles et gestion de la gravité.
- Détection des victoires horizontales, verticales et diagonales, ainsi que des matchs nuls.
- Menu interactif au lancement (`go.`) permettant de choisir pour chaque joueur (`x` et `o`) :
  1. `Humain` (saisie de la colonne au clavier, suivie d'un point `.`, ex: `4.`)
  2. `IA aleatoire` (coup aléatoire parmi les colonnes autorisées)
  3. `IA aleatoire avec coup gagnant` (joue un coup gagnant s'il en existe un, sinon joue aléatoirement)
- Lancement direct possible sans menu via `go(StratX, StratO).` (ex: `go(humain, ia_gagnante).`).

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

Avec SWI-Prolog, charger `tests.pl` puis lancer les prédicats de test (ex. `testVictoireHorizontale.`, `testIAGagnanteJoueCoupGagnant.`).
