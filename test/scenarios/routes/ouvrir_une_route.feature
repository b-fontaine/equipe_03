# language: fr
# Story 2 : ouvrir une route (nature du péril, péril, usure, renom promis).
Fonctionnalité: Ouvrir une route du comptoir

  Contexte:
    Étant donné que le comptoir des routes est prêt

  Scénario: le greffier ouvre une route et elle apparaît au registre
    Étant donné que je suis connecté en tant que {'greffier'}
    Et l'écran des routes est ouvert
    Quand j'ouvre la route de nature {'Bête'}, de péril {17}, d'usure {2} et de renom promis {5}
    Alors je vois le texte {'Bête · Péril 17'}
    Et je vois le texte {'Usure 2 · Renom promis 5'}

  Scénario: un passeur ne peut pas ouvrir une route
    Étant donné que je suis connecté en tant que {'passeur'}
    Et l'écran des routes est ouvert
    Quand j'ouvre la route de nature {'Faction'}, de péril {10}, d'usure {1} et de renom promis {3}
    Alors je vois le texte {'Accès refusé : action réservée au rôle Greffier.'}
    Et je vois le texte {'Aucune route ouverte.'}

  Scénario: un péril nul est refusé
    Étant donné que je suis connecté en tant que {'greffier'}
    Et l'écran des routes est ouvert
    Quand j'ouvre la route de nature {'Bête'}, de péril {0}, d'usure {1} et de renom promis {2}
    Alors je vois le texte {'Le péril doit être supérieur ou égal à 1.'}
    Et je vois le texte {'Aucune route ouverte.'}
