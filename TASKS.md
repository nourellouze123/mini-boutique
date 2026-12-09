# TP Git : 10 tâches, 10 branches

Projet : **Mini Boutique** (HTML/CSS/JS, aucune installation nécessaire, `npm test` pour tester).
Rôles : **A** (propriétaire du dépôt) et **B** (collaborateur/collaboratrice).

## Règle d'or

> **Personne ne commit directement sur `main`.** Une tâche = une branche. `main` ne reçoit que des fusions.

## Préparation (une seule fois)

1. **A** crée le dépôt GitHub, y pousse ce projet (`git init -b main`, `git add .`, `git commit -m "Projet initial"`, `git remote add origin ...`, `git push -u origin main`) et invite **B**.
2. **B** clone le dépôt. Les deux configurent `user.name` et `user.email`, puis lancent `npm test` (tout doit passer).
3. **Très important :** créer les 10 branches **depuis le même commit initial, avant de fusionner quoi que ce soit**. C'est ce qui rend les conflits possibles.

## Déroulement d'une tâche

```bash
git switch main && git pull          # partir d'un main à jour
git switch -c <nom-de-la-branche>    # créer la branche
# ... modifier les fichiers ...
npm test                             # vérifier
git add . && git commit -m "<message>"
git push -u origin <nom-de-la-branche>
```

## Les 10 tâches

| # | Qui | Branche | Fichier | Travail à faire |
|---|-----|---------|---------|-----------------|
| T1 | A | `docs/readme-install` | `README.md` | Ajouter une section `## Installation` à la fin |
| T2 | B | `feature/add-product` | `js/products.js` | Ajouter `{ id: 4, name: 'Gourde', price: 12.5 }` après le produit 3 |
| T3 | A | `style/header` | `css/style.css` | Dans `.site-header` : fond `#0f766e` et ajouter `box-shadow: 0 2px 6px rgba(0,0,0,.3);` |
| T4 | B | `style/buttons` | `css/style.css` | Dans `.btn` : fond `#16a34a` et `border-radius: 999px` |
| T5 | A | `refactor/format-currency` | `js/utils.js`, `js/app.js`, `tests/test.js` | Renommer `formatPrice` en `formatCurrency` partout |
| T6 | B | `feature/cart-total` | `js/app.js`, `tests/test.js` | Ajouter `getCartTotal()` (somme des prix du panier, renvoyée avec `utils.formatPrice`), l'exporter, et ajouter un test |
| T7 | A | `content/title-welcome` | `index.html` | Changer le `<h1>` en « Bienvenue sur notre boutique en ligne » |
| T8 | B | `content/title-promo` | `index.html` | Changer le `<h1>` en « Soldes d'hiver : -30 % sur tout ! » |
| T9 | A | `cleanup/remove-legacy` | `js/legacy.js` | Supprimer le fichier (`git rm js/legacy.js`) |
| T10 | B | `fix/legacy-typo` | `js/legacy.js` | Corriger la faute « remmise » en « remise » |

> Pour T6, le code attendu :
> ```js
> function getCartTotal() {
>   const total = cart.reduce((sum, p) => sum + p.price, 0);
>   return utils.formatPrice(total);
> }
> ```
> et dans `tests/test.js`, avant la dernière ligne :
> ```js
> const { getCartTotal } = require('../js/app.js');
> assert.strictEqual(getCartTotal(), '3,50 €');
> ```

## Les 5 scénarios de fusion

Les tâches fonctionnent **par paires**. Pour chaque paire, **A fusionne sa branche dans `main` en premier**, puis **B met à jour sa branche** avec `main` et fusionne à son tour :

```bash
# A (en premier)
git switch main && git pull
git merge --no-ff <branche-de-A>
git push

# B (ensuite)
git switch <branche-de-B>
git fetch && git merge origin/main     # <- c'est ici que le conflit apparaît
# ... résoudre si besoin, npm test ...
git switch main && git pull
git merge --no-ff <branche-de-B>
git push
```

(Variante réaliste : faire les fusions via des **Pull Requests** GitHub. GitHub affichera « This branch has conflicts that must be resolved ».)

| Scénario | Paire | Résultat attendu | Ce que vous devez montrer |
|----------|-------|------------------|---------------------------|
| **1. Fichiers différents** | T1 + T2 | Fusion automatique | `git log --oneline --graph` avec le commit de fusion |
| **2. Même fichier, zones différentes** | T3 + T4 | Fusion automatique (`Auto-merging css/style.css`) | `style.css` contient les deux changements |
| **3. Fusion propre mais projet cassé** | T5 + T6 | Aucun conflit Git, mais `npm test` échoue : `utils.formatPrice is not a function` | L'erreur, puis la correction (`formatPrice` → `formatCurrency` dans `getCartTotal`) |
| **4. Conflit sur la même ligne** | T7 + T8 | `CONFLICT (content)` dans `index.html` | Les marqueurs `<<<<<<<`, `=======`, `>>>>>>>`, puis la résolution |
| **5. Supprimé contre modifié** | T9 + T10 | `CONFLICT (modify/delete)` sur `js/legacy.js` | `git status` (`deleted by us/them`), puis votre décision (`git rm` ou `git add`) |

Commandes utiles pour les conflits : `git status`, `git diff`, `git grep "<<<<<<<"` (vérifier qu'il ne reste aucun marqueur), `git add`, `git commit --no-edit`, `git merge --abort` (annuler et recommencer).

## Pour aller plus loin (bonus)

- **Add/add** : A et B créent chacun un fichier `CONTRIBUTING.md` différent dans deux branches.
- **Rebase** : refaire un scénario avec `git rebase main` au lieu de `git merge`, et comparer les graphes.
- **Trois branches** sur la même ligne (`content/title-*` + une troisième).
- **Revert** : annuler une fusion qui a cassé le projet avec `git revert -m 1 <commit>`.
- **Stash** : changer de branche avec un travail non commité.

## Vérification (optionnel)

`bash outils/demo-auto.sh` rejoue tout automatiquement dans un dossier temporaire (sans toucher à votre dépôt) pour voir le résultat attendu de chaque scénario.
