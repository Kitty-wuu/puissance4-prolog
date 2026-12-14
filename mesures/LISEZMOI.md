# Mesures (soutenance)

Donnees brutes des graphiques de la presentation, obtenues avec la version actuelle
du programme (heuristiques simple et tactique) et `experiences.pl` (SWI-Prolog 11.0.2).

| Fichier | Contenu | Requete |
|---|---|---|
| `cout_recherche.csv` | Plateau vide : valeur trouvee et nombre d'inferences, MinMax (1 a 6) et AlphaBeta (1 a 8), avec chaque heuristique | `inferences(Algo,Heuristique,Profondeur,Valeur,Inferences)` |
| `tournois.csv` | Victoires et nuls par duel ; graine aleatoire fixe : `set_random(seed(42))` avant chaque duel ; `ab(H,P)` = AlphaBeta heuristique H profondeur P, `mm(H,P)` = MinMax | `tournoi(S1,S2,N,V1,V2,Nuls)` |

Lancement : `swipl puissance4.pl experiences.pl`.
Une inference = un appel de predicat, compte par SWI-Prolog : ce nombre ne depend pas de la machine.
