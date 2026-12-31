# Kawaii
Changemant date 31/12/2026

Lexer
- J'ai modifier la negation : passer de "not" à "!" comme dans l'exemple du prof
- Ajout de mots clés 

Parser
- Ajout de la regle ( e ) dans le parser
- Suppression de U_MINUS et mise sous le meme nom UNAIRE
- Suppression de NEWC
- Ajout de token lié aux variables
- Modification de la règle 'program' pour rajouter la liste de variables globales
  

Interpreteur
- Message erreur pour la division par 0
- Ajout de la fonction equal pour les egalites == et !=
- Interprétation d l'écriture et lecture de variables (Set et Get)
- Interprétation du IF et du WHILE

Type Checker
- Entamement pour le type expr, je suis pas sur de ce que ja fait la, c'est fait un peu beaucoup à l'aveugle
- Vérification des type de variables avec Set et Set + IF et WHILE

kawai.ml
- decommenter type checker 
- ajout d'un match en plus pour le type checker comme pour le reste
