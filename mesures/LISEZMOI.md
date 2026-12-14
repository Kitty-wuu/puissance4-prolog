# Mesures (soutenance)

Données brutes des diapositives, obtenues avec `puissance4.pl` et `experiences.pl` (SWI-Prolog 11.0.2).

| Fichier | Contenu | Requête |
|---|---|---|
| `cout_recherche.csv` | Inférences d'une partie entière (la stratégie contre elle-même), selon la stratégie et la méthode de victoire | `inferences(Strategie,Methode,Inferences)` |
| `tournois.csv` | Victoires de S1, de S2 et égalités par duel (graine fixe dans `tournoi/3`) | `tournoi(S1,S2,N)` |

Lancement : `swipl puissance4.pl experiences.pl`.
Une inférence = un appel de prédicat, compté par SWI-Prolog : ce nombre ne dépend pas de la machine.
