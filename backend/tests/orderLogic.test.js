const {
  validateOrderInput,
  checkItemAvailability,
  calculateOrderTotal,
} = require('../src/utils/orderLogic');

describe('SmartMart F&B Business Logic', () => {
  test('calculates order total accurately', () => {
    const total = calculateOrderTotal([
      { unit_price: 8.5, quantity: 2 },
      { unit_price: 4.5, quantity: 1 },
    ]);
    expect(total).toBe(21.5);
  });

  test('rejects sold-out item cleanly', () => {
    const product = { id: 1, name: 'Nasi Lemak Ayam', stock: 0, is_available: false };
    const result = checkItemAvailability(product, 1);
    expect(result.ok).toBe(false);
    expect(result.reason).toContain('sold out');
  });

  test('rejects order when requested quantity exceeds remaining stock', () => {
    const product = { id: 1, name: 'Nasi Lemak Ayam', stock: 1, is_available: true };
    const result = checkItemAvailability(product, 2);
    expect(result.ok).toBe(false);
    expect(result.reason).toContain('Insufficient stock');
  });

  test('rejects invalid pickup time and non-positive quantity', () => {
    const badTime = validateOrderInput({
      customer_name: 'Ali',
      pickup_time: '25:99',
      items: [{ product_id: 1, quantity: 1 }],
    });
    expect(badTime.valid).toBe(false);

    const badQty = validateOrderInput({
      customer_name: 'Ali',
      pickup_time: '10:30',
      items: [{ product_id: 1, quantity: 0 }],
    });
    expect(badQty.valid).toBe(false);
  });
});