#!/usr/bin/env bash
# Démonstration automatique (OPTIONNELLE) : rejoue les 10 tâches dans un dossier
# temporaire pour voir ce que Git devrait produire. Ne touche pas à votre dépôt.
# Usage : bash outils/demo-auto.sh
set -u
SRC="$(cd "$(dirname "$0")/.." && pwd)"
DEMO="$(mktemp -d)/demo"
mkdir -p "$DEMO" && cd "$DEMO"
cp -r "$SRC"/. . && rm -rf outils .git
git init -q -b main
git config user.name "Demo" && git config user.email "demo@example.com"
git add -A && git commit -qm "Projet initial"

mk() { git switch -q main && git switch -q -c "$1"; }
done_() { git add -A && git commit -qm "$1"; }

# ----- Les 10 branches, toutes créées depuis le même commit initial -----
mk docs/readme-install
  printf '\n## Installation\n\nAucune dépendance : cloner le dépôt puis ouvrir `index.html`.\n' >> README.md
  done_ "docs: ajoute la section Installation"
mk feature/add-product
  perl -0pi -e "s/(  \{ id: 3, .*?\},\n)/\$1  { id: 4, name: 'Gourde', price: 12.5 },\n/" js/products.js
  done_ "feat: ajoute le produit Gourde"
mk style/header
  perl -0pi -e 's/(\.site-header \{\n)  background: #1f2937;/$1  background: #0f766e;\n  box-shadow: 0 2px 6px rgba(0,0,0,.3);/' css/style.css
  done_ "style: nouvelle couleur et ombre pour l'en-tête"
mk style/buttons
  perl -0pi -e 's/(\.btn \{\n)  background: #2563eb;/$1  background: #16a34a;/; s/border-radius: 4px;\n  cursor/border-radius: 999px;\n  cursor/' css/style.css
  done_ "style: boutons verts et arrondis"
mk refactor/format-currency
  perl -pi -e 's/formatPrice/formatCurrency/g' js/utils.js js/app.js tests/test.js
  done_ "refactor: renomme formatPrice en formatCurrency"
mk feature/cart-total
  perl -0pi -e 's/(function addToCart\(product\) \{\n  cart.push\(product\);\n\}\n)/$1\nfunction getCartTotal() {\n  const total = cart.reduce((sum, p) => sum + p.price, 0);\n  return utils.formatPrice(total);\n}\n/; s/\{ cart, addToCart \}/{ cart, addToCart, getCartTotal }/' js/app.js
  perl -0pi -e "s/(\nconsole.log\('Tous)/\n\/\/ --- Test 3 : total du panier ---\nconst { getCartTotal } = require('..\/js\/app.js');\nassert.strictEqual(getCartTotal(), '3,50 €');\nconsole.log('✔ getCartTotal');\n\$1/" tests/test.js
  done_ "feat: ajoute le calcul du total du panier"
mk content/title-welcome
  perl -pi -e 's|<h1>.*</h1>|<h1>Bienvenue sur notre boutique en ligne</h1>|' index.html
  done_ "content: nouveau titre d'accueil"
mk content/title-promo
  perl -pi -e "s|<h1>.*</h1>|<h1>Soldes d'hiver : -30 % sur tout !</h1>|" index.html
  done_ "content: titre promotionnel"
mk cleanup/remove-legacy
  git rm -q js/legacy.js && git commit -qm "chore: supprime legacy.js inutilisé"
mk fix/legacy-typo
  perl -pi -e 's/remmise/remise/' js/legacy.js
  done_ "fix: corrige la faute dans legacy.js"
git switch -q main

title() { printf '\n\033[1m=== %s ===\033[0m\n' "$1"; }

title "Scénario A : fichiers différents (docs/readme-install + feature/add-product)"
git merge -q --no-ff -m "Merge docs/readme-install" docs/readme-install
git merge -q --no-ff -m "Merge feature/add-product" feature/add-product && echo "-> fusion automatique, aucun conflit"

title "Scénario B : même fichier, zones différentes (style/header + style/buttons)"
git merge -q --no-ff -m "Merge style/header" style/header
git merge -q --no-ff -m "Merge style/buttons" style/buttons && echo "-> fusion automatique, aucun conflit (style.css contient les 2 changements)"

title "Scénario C : fusion propre mais projet cassé (refactor/format-currency + feature/cart-total)"
git merge -q --no-ff -m "Merge refactor/format-currency" refactor/format-currency
git merge -q --no-ff -m "Merge feature/cart-total" feature/cart-total && echo "-> aucun conflit Git... mais :"
npm test 2>&1 | grep -E "Error|✔|passent" | head -5

title "Scénario D : même ligne (content/title-welcome + content/title-promo)"
git merge -q --no-ff -m "Merge content/title-welcome" content/title-welcome
git merge --no-ff content/title-promo 2>&1 | grep -E "CONFLICT" 
git status --short | grep -E "^(UU|AA)"
git checkout -q --theirs index.html && git add index.html && git commit -qm "Merge content/title-promo (conflit résolu)"

title "Scénario E : supprimé contre modifié (cleanup/remove-legacy + fix/legacy-typo)"
git merge -q --no-ff -m "Merge cleanup/remove-legacy" cleanup/remove-legacy
git merge --no-ff fix/legacy-typo 2>&1 | grep -E "CONFLICT"
git status --short | grep -E "^(DU|UD)"
git rm -q js/legacy.js && git commit -qm "Merge fix/legacy-typo (suppression conservée)"

title "Graphe final"
git log --oneline --graph --all | head -40
echo; echo "Dossier de démo : $DEMO"
