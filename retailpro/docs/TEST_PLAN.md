# Manual test plan

1. `GET /api/health` returns `status=ok` and `database=connected`.
2. Login with an active employee and valid password returns a JWT; invalid credentials return 401.
3. Dashboard summary requires a token and returns KPIs for the token's store only.
4. Product search supports search, page and limit; limit is capped at 100.
5. Cashier role cannot create products; manager/admin can.
6. Valid order creation inserts an order, order items, payment and stock movement; inventory decreases by ordered quantities.
7. Attempt to order more than available stock returns 409 and leaves no partial order/payment/stock update.
8. Invalid quantity (zero, negative, decimal) returns 400.
9. Unknown customer/product returns an error and transaction rollback.
10. `sp_adjust_inventory` refuses a change that would result in negative stock.
11. Verify `v_product_inventory` correctly flags stock at or below reorder level.
12. Reconcile completed order totals against successful payment totals.

## Concurrency test idea
Send two simultaneous orders for the last units of the same product. Row-level locking should allow only the order(s) whose total requested quantity is within available stock; inventory must never become negative.
