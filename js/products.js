// Catalogue des produits

const products = [
  { id: 1, name: 'Cahier', price: 3.5 },
  { id: 2, name: 'Stylo', price: 1.2 },
  { id: 3, name: 'Sac à dos', price: 24.9 },
  { id: 4, name: 'Gourde', price: 12.5 },
];

if (typeof module !== 'undefined') {
  module.exports = products;
}
