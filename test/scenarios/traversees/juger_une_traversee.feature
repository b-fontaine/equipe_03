# language: fr
# Story 3 : juger une traversée avec son total et son passage (règle 3 de l'énoncé).
# Sans usure, sans renom, sans changement de rang. Valeurs PROVISOIRES : la formule du total
# est à confirmer dans docs/monde.md quand l'équipe l'aura fixée. Données fictives uniquement.
Fonctionnalité: Juger une traversée au total de la lune

  Contexte:
    Étant donné que le comptoir est prêt

  Scénario: un total égal au péril fait passer la traversée
    Étant donné que je suis connecté en tant que {'greffier'}
    Et le passeur {'Ondine'} est de rang {1} sur la voie {'Veneur'}
    Et la route est de nature {'bete'} de péril {17}
    Quand je juge la traversée avec un éclat de {11}
    Alors le total vaut {17}
    Et le passage est {'tenue'}

  Scénario: un total inférieur au péril rompt la traversée
    Étant donné que je suis connecté en tant que {'greffier'}
    Et le passeur {'Ondine'} est de rang {1} sur la voie {'Veneur'}
    Et la route est de nature {'bete'} de péril {17}
    Quand je juge la traversée avec un éclat de {10}
    Alors le total vaut {16}
    Et le passage est {'rompue'}

  Scénario: un héraut de rang 1 sur une route de faction passe avec un total de 16
    Étant donné que je suis connecté en tant que {'greffier'}
    Et le passeur {'Ondine'} est de rang {1} sur la voie {'Héraut'}
    Et la route est de nature {'faction'} de péril {10}
    Quand je juge la traversée avec un éclat de {10}
    Alors le total vaut {16}
    Et le passage est {'tenue'}

  Scénario: un passeur ne peut pas juger une traversée
    Étant donné que je suis connecté en tant que {'passeur'}
    Et le passeur {'Ondine'} est de rang {1} sur la voie {'Veneur'}
    Et la route est de nature {'bete'} de péril {17}
    Quand je juge la traversée avec un éclat de {11}
    Alors la traversée n'est pas jugée
