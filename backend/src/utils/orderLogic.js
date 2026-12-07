function validateOrderInput({ customer_name, pickup_time, items }) {
  if (!customer_name || typeof customer_name !== 'string' || !customer_name.trim()) {
    return { valid: false, error: 'Customer name is required.' };
  }

  // Format masa pickup HH:MM (contoh 10:30)
  const timeRegex = /^([01]\d|2[0-3]):([0-5]\d)$/;
  if (!pickup_time || !timeRegex.test(pickup_time)) {
    return { valid: false, error: 'Valid pickup_time in HH:MM format is required.' };
  }

  if (!Array.isArray(items) || items.length === 0) {
    return { valid: false, error: 'At least one order item is required.' };
  }

  for (const item of items) {
    if (!item.product_id || !Number.isInteger(item.quantity) || item.quantity <= 0) {
      return { valid: false, error: 'Each item must have a valid product_id and positive integer quantity.' };
    }
  }

  return { valid: true };
}

function checkItemAvailability(product, requestedQty) {
  if (!product) {
    return { ok: false, reason: 'Product not found.' };
  }
  if (!product.is_available || product.stock <= 0) {
    return { ok: false, reason: `${product.name} is sold out.` };
  }
  if (product.stock < requestedQty) {
    return { ok: false, reason: `Insufficient stock for ${product.name}. Remaining: ${product.stock}.` };
  }
  return { ok: true };
}

function calculateOrderTotal(pricedItems) {
  const total = pricedItems.reduce((sum, item) => {
    return sum + Number(item.unit_price) * Number(item.quantity);
  }, 0);
  return Number(total.toFixed(2));
}

module.exports = {
  validateOrderInput,
  checkItemAvailability,
  calculateOrderTotal,
};