// Fonctions utilitaires

function formatPrice(price) {
  return price.toFixed(2).replace('.', ',') + ' €';
}

if (typeof module !== 'undefined') {
  module.exports = { formatCurrency};
}
