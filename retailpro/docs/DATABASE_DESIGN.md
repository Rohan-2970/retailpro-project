# Database design notes

## Normalization
- Store, employee, customer, supplier and category facts live in separate entities to reduce update anomalies.
- Products reference category and supplier using foreign keys.
- Inventory is a junction entity between stores and products; its composite primary key ensures one stock balance per store/product.
- Orders and products have a many-to-many relationship resolved by `order_items`.
- Payments are separate from orders to support multiple payment attempts or split tenders.
- `order_items.unit_price` and `unit_cost` are transaction-time snapshots. Product price changes therefore do not rewrite historical sales or margin.

## Transaction boundary
Order creation uses one InnoDB transaction. It locks each relevant inventory row with `SELECT ... FOR UPDATE`, validates stock, creates the order and lines, decrements inventory, records inventory movements and inserts a payment. Any failure rolls back the entire operation.

## Index strategy
- Unique indexes protect natural identifiers such as SKU, email and order number.
- `orders(ordered_at, order_status)` supports date/status reporting.
- `orders(customer_id, ordered_at)` supports customer history.
- `inventory(quantity_on_hand)` supports stock filtering.
- `order_items(product_id)` supports product-level aggregation.
- Full-text product search is available for future search endpoints.

Validate indexes against actual query plans; indexes have write and storage costs.
