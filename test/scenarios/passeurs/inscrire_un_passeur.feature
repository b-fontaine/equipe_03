# language: fr
# Story 1 : inscrire un passeur d'une voie donnée, avec le souffle du rang 1 de cette voie.
# Valeurs PROVISOIRES (voie 'Brume', souffle 12) : à remplacer par celles de docs/monde.md
# quand l'équipe les aura fixées. Données fictives uniquement.
Fonctionnalité: Inscrire un passeur au registre du comptoir

  Contexte:
    Étant donné que la voie {'Brume'} a un souffle de rang 1 de {12}

  Scénario: le greffier inscrit un passeur et son souffle est celui du rang 1 de la voie
    Étant donné que je suis connecté en tant que {'greffier'}
    Quand j'inscris le passeur {'Ondine'} sur la voie {'Brume'}
    Alors le passeur {'Ondine'} est au registre
    Et son souffle vaut {12}
    Et son rang vaut {1}

  Scénario: un passeur ne peut pas inscrire un passeur
    Étant donné que je suis connecté en tant que {'passeur'}
    Quand j'inscris le passeur {'Ondine'} sur la voie {'Brume'}
    Alors l'accès est refusé
    Et le passeur {'Ondine'} n'est pas au registre

  Scénario: une voie inconnue est refusée
    Étant donné que je suis connecté en tant que {'greffier'}
    Quand j'inscris le passeur {'Ondine'} sur la voie {'Inconnue'}
    Alors l'inscription est refusée avec le motif {'Voie inconnue'}
    Et le passeur {'Ondine'} n'est pas au registre
