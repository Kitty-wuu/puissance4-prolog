# Puissance 4 en Prolog

Projet ALIA – 4IF, INSA Lyon.

## Fonctionnalités (V0.4)

- Plateau de 6 lignes et 7 colonnes ; `x` et `o` représentent les joueurs, `-` une case vide.
- Gestion de la gravité, des coups autorisés, des victoires et des matchs nuls.
- Quatre stratégies : humain, IA aléatoire, IA avec coup gagnant, IA MinMax.
- MinMax de profondeur 5 (modifiable via `profondeurMinMax/1`). Les victoires rapides et les défaites tardives sont privilégiées.

## Heuristique tactique (H3)

Les 69 fenêtres de quatre cases sont évaluées du point de vue du joueur. Une fenêtre mixte vaut 0. Une fenêtre contenant uniquement ses pions et des cases vides vaut 1, 10 ou 100 selon qu'elle contient un, deux ou trois pions. Pour trois pions, la valeur est réduite à 25 si la dernière case ne peut pas être jouée immédiatement. Les fenêtres adverses ont le signe opposé. Les états terminaux sont traités séparément par `evaluation/3` : +10000, -10000 ou 0.

H3 est la version retenue pour cette intégration, sans preuve qu'elle soit systématiquement supérieure aux autres heuristiques. Les interfaces `heuristique/3`, `evaluation/3` et `minmax/5` restent inchangées.

## Utilisation

Sur [SWISH](https://swish.swi-prolog.org/), copier `puissance4.pl` dans Program, puis exécuter `go.`. Pour une partie directe : `go(humain,ia_minmax).` ou `go(ia_aleatoire,ia_minmax).`

En local : `swipl -s puissance4.pl`, puis `go.`.

## Tests

En local : `swipl -s tests.pl`, puis `testsRapides.` ou `testsComplets.`. Les tests complets incluent trois recherches à profondeur 5. Les tests individuels restent disponibles.

Sur SWISH : copier `puissance4.pl`, puis ajouter le contenu de `tests.pl` **sans** la directive `:- consult(puissance4).`. Exécuter `testsRapides.`. La profondeur 5 peut dépasser les limites de SWISH.

## Expériences comparatives

Le fichier autonome `experiments/comparaison_heuristiques.pl` conserve H1 (position), H2 (alignements) et H3 (gravité). Le charger seul, sans le programme principal. Les commandes suivantes équilibrent les premiers joueurs (2*N parties) :

```prolog
tournoi(position,alignement,5,2,H1,H2,Eg).
tournoi(alignement,tactique,5,2,H2,H3,Eg).
```

Premiers résultats obtenus sur SWISH : H1 contre H2, profondeur 2 : 3 victoires H1 et 9 H2 sur 12 parties ; profondeur 3 : 6 victoires chacun sur 12 parties. H2 contre H3, profondeur 2 : 0 victoire H2, 1 victoire H3 et 1 nul sur 2 parties. Ces échantillons sont trop petits pour conclure à une supériorité générale de H3.
