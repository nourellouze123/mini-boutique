const assert = require('assert');
const { formatCurrency } = require('../js/utils.js');
const { cart, addToCart } = require('../js/app.js');

// --- Test 1 : formatage des prix ---
assert.strictEqual(formatCurrency(12.5), '12,50 €');
console.log('✔ formatCurrency');

// --- Test 2 : panier ---
addToCart({ id: 1, name: 'Cahier', price: 3.5 });
assert.strictEqual(cart.length, 1);
console.log('✔ addToCart');

// --- Test 3 : total du panier ---
const { getCartTotal } = require('../js/app.js');
assert.strictEqual(getCartTotal(), '3,50 €');
console.log('✔ getCartTotal');


console.log('Tous les tests passent.');
