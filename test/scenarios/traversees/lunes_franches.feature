# language: fr
# Story 4 : l'éclat de lune est un entier de 1 à 20. Une pleine lune (20) fait toujours passer
# la traversée, une lune noire (1) la fait toujours rompre, quel que soit le total (règle 2).
# Valeurs PROVISOIRES (bonus 5, péril) : à confirmer dans docs/monde.md. Données fictives uniquement.
Fonctionnalité: Les lunes franches décident de l'issue d'une traversée

  Contexte:
    Étant donné que le comptoir est prêt

  Scénario: une pleine lune fait passer la traversée, même sous le péril
    Étant donné que je suis connecté en tant que {'greffier'}
    Et le passeur {'Ondine'} est de rang {1} sur la voie {'Veneur'}
    Et la route est de nature {'bete'} de péril {100}
    Quand je juge la traversée avec un éclat de {20}
    Alors le total vaut {26}
    Et le passage est {'tenue_pleine_lune'}

  Scénario: une lune noire rompt la traversée, même au-dessus du péril
    Étant donné que je suis connecté en tant que {'greffier'}
    Et le passeur {'Ondine'} est de rang {1} sur la voie {'Veneur'}
    Et la route est de nature {'bete'} de péril {1}
    Quand je juge la traversée avec un éclat de {1}
    Alors le total vaut {7}
    Et le passage est {'rompue_lune_noire'}

  Scénario: un éclat hors de 1 à 20 est refusé
    Étant donné que je suis connecté en tant que {'greffier'}
    Et le passeur {'Ondine'} est de rang {1} sur la voie {'Veneur'}
    Et la route est de nature {'bete'} de péril {17}
    Quand je juge la traversée avec un éclat de {21}
    Alors la traversée est refusée avec le motif {'de 1 à 20'}
