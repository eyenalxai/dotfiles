# When to mock

Mock at **system boundaries** only:
- External APIs (payment, email)
- Databases, only when no local stand-in (such as PGLite) exists
- Time and randomness
- The file system, only when the behavior depends on real files

Never mock your own modules, internal collaborators, or anything you control: mocking an internal boundary tests the mock, not the code.

## Designing mockable boundaries

**1. Inject external dependencies** instead of instantiating them inside:

```typescript
// GOOD: Easy to substitute
function processPayment(order, paymentClient) {
  return paymentClient.charge(order.total);
}

// BAD: Hard-wired inside
function processPayment(order) {
  const client = new StripeClient(process.env.STRIPE_KEY);
  return client.charge(order.total);
}
```

**2. Prefer one typed method per operation** over one generic fetcher (avoids conditional logic inside mocks and shows exactly which endpoints a test exercises):

```typescript
// GOOD: Independently mockable, typed per endpoint
const api = {
  getUser: (id) => fetch(`/users/${id}`),
  getOrders: (userId) => fetch(`/users/${userId}/orders`),
  createOrder: (data) => fetch("/orders", { method: "POST", body: data }),
};

// BAD: Forces conditional branching inside test mocks
const api = {
  fetch: (endpoint, options) => fetch(endpoint, options),
};
```
