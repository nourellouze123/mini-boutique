// Fonctions utilitaires

function formatCurrency(price) {
  return price.toFixed(2).replace('.', ',') + ' €';
}

if (typeof module !== 'undefined') {
  module.exports = { formatCurrency};
}
