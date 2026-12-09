// Mini Boutique - logique principale
const utils = typeof require !== 'undefined' ? require('./utils.js') : window;
const productList = typeof require !== 'undefined' ? require('./products.js') : products;

const cart = [];

function addToCart(product) {
  cart.push(product);
}
function getCartTotal() {
  const total = cart.reduce((sum, p) => sum + p.price, 0);
  return utils.formatCurrency(total);
}

function renderProducts(list) {
  const container = document.getElementById('products');
  container.innerHTML = list
    .map(
      (p) => `
    <article class="product-card">
      <h3>${p.name}</h3>
      <p>${utils.formatCurrency (p.price)}</p>
      <button class="btn" data-id="${p.id}">Ajouter</button>
    </article>`
    )
    .join('');
  container.querySelectorAll('button').forEach((btn) => {
    btn.addEventListener('click', () => {
      addToCart(list.find((p) => p.id === Number(btn.dataset.id)));
    });
  });
}

// ---- Initialisation ----
if (typeof document !== 'undefined') {
  renderProducts(productList);
}

if (typeof module !== 'undefined') {
  module.exports = { cart, addToCart, getCartTotal };
}
