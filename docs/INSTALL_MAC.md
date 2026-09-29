# Installer Lia sur un Mac

Tout tourne dans Docker. Le Mac n'a besoin que d'**OrbStack**. Il n'y a ni Homebrew, ni Flutter, ni Xcode à installer.

## 1. Installer OrbStack (une seule fois)

1. Ouvrez https://orbstack.dev/download et téléchargez la version pour votre Mac.
2. Ouvrez le fichier téléchargé et glissez OrbStack dans « Applications ».
3. Ouvrez OrbStack. À la question « Que voulez-vous utiliser ? », choisissez **Docker**.
4. Acceptez s'il demande votre mot de passe (il installe la commande `docker`).

Pour vérifier, ouvrez l'app Terminal et tapez :

```bash
docker info
```

La réponse doit contenir `OrbStack`.

## 2. Récupérer le projet

Si le dossier est déjà sur le Mac, passez à l'étape 3. Sinon, dans le Terminal :

```bash
cd ~/Projets
```

```bash
docker run --rm -v "$PWD":/w -w /w alpine/git clone https://github.com/<compte>/lia.git
```

## 3. Première installation

Dans le Terminal, dans le dossier du projet :

```bash
cd ~/Projets/lia
```

```bash
./lia setup
```

La première fois, cela prend 10 à 15 minutes : l'image outils se construit (Flutter, Supabase, Node, Deno).

## 4. Travailler

```bash
./lia dev
```

La commande affiche deux adresses :
- **sur ce Mac** : `http://localhost:8080` (ouvrez-la dans Chrome ou Safari) ;
- **sur l'iPhone** : `http://192.168.x.x:8080`. L'iPhone doit être sur le même Wi-Fi que le Mac. Dans Safari, « Partager » puis « Sur l'écran d'accueil » permet de l'ouvrir comme une app.

Dans le Terminal, tapez `r` pour recharger après une modification, et `q` pour quitter.

La liste de toutes les commandes s'obtient avec :

```bash
./lia help
```

## Ce qui ne tourne pas dans Docker

- **iPhone (vraie app)** : l'app native est construite dans le cloud (Codemagic), puis installée via TestFlight. Il faut le compte Apple Developer (voir `docs/ACCES.md`).
- **Android** : `./lia build-android` construit l'app dans Docker. Pour l'essayer, il faut un téléphone Android : le fichier se transfère et s'installe directement.

## En cas de problème

| Message | Solution |
|---|---|
| « Docker est introuvable » | Installez OrbStack (étape 1). |
| « Docker ne répond pas » | Ouvrez l'application OrbStack et attendez quelques secondes. |
| L'iPhone n'affiche rien | Vérifiez que l'iPhone et le Mac sont sur le même Wi-Fi, et que `./lia dev` tourne toujours. |
| Une mise à jour des outils est annoncée | Lancez `./lia rebuild`. |
