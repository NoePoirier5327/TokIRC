<img src="./Images/Logo.png" alt="TokIRC's logo" width="40%" height="5%">

TokIRC est un client IRC open-source visant à être le plus minimaliste possible.
Il est entièrement codé en assembleur x86_64, ce qui lui permet d'être extrêmement compacte et léger sans
abstraction de librairie ni de framework en arrière plan.
Il vous permet ainsi de voir ce qu'il se passe réellement derrière les processus système de manière simple et concise.

## Fonctionnalitées

>[!IMPORTANT]
>TokIRC est encore en phase de début de développement, ainsi, beacoup de fonctionnalitées décrites ci-après ne sont pas encore disponibles. Les fonctionnalitées ont donc deux labels: WIP (`Work In Progress`) soit qu'elle n'est pas encore totalement implémentée et NIY (`Not Implemented Yet`) soit qu'elle n'est pas encore implémentée.

De plus, TokIRC n'a pas vocation à être un client IRC complet comme [weechat](https://weechat.org/) ou [senpai](https://sr.ht/~taiite/senpai/);
mais plutôt un outil d'apprentissage et de debug des serveurs IRC.
Ainsi, en l'utilisant, vous communiquez directement avec le serveur sans aucune étape intermédiaire d'aucune sorte.

Ses fonctionnalitées sont les suivantes:

- se connecter facilement à un serveur (WIP).
- accès à un mode de debug (NIY).
- gérer des commandes sous forme de macros comme /quit, /list (WIP).
- une automatisation des commandes (NIY).

## installation (WIP)

>[!IMPORTANT]
>Pour compiler vous aurez besoin d'une copie de gcc !

Pour l'instant, il n'y a pas vraiment de manière d'installer TokIRC, cependant, vous pouvze directement le compiler via sa source en utilisant les commandes suivantes:

```
git clone https://github.com/felsnerfelipe/IRCletto.git
make 
```

Sauf erreur de compilation, l'exécutable sera alors accessible via le répertoire TokIRC/bin .

## Pourquoi ?

Ce projet a été créé dans le but de rendre accessible la technologie IRC autant aux débutants qu'aux personnes habituées à la manipuler.
En plus de ça, à force de développer cet outil, j'ai découvert à quel point avoir un programme pouvant communiquer à l'aide de commandes avec un serveur était intéressant et pratique.

## Et dans le futur ?

Mon objectif dans le futur est de porter ce projet sur autant de plateformes que possible.

En effet, pour l'instant, TokIRC ne fonctionne que sur Linux x86_64; un port vers d'autres architectures est inévitable, aussi bien sur des architectures processeur que logiciel (systèmes d'exploitations).

Enfin, au fil des mises-à-jours, la qualitée de vie de cette application sera améliorée.
