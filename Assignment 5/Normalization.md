# Set 1 – Retail Inventory Management
## Task 1: Normalize the spreadsheet to Third Normal Form (3NF)

### Original spreadsheet

The retailer currently stores all inventory information in one spreadsheet with these columns:

`SKU, ProductName, Category, SupplierName, SupplierPhone, Warehouse, Quantity, ReorderLevel`

Example:

| SKU | ProductName | Category | SupplierName | SupplierPhone | Warehouse | Quantity | ReorderLevel |
|---|---|---|---|---|---|---:|---:|
| SKU001 | Wireless Mouse | Electronics | Alpha Traders | 9000000001 | Central Warehouse | 45 | 10 |
| SKU002 | Rice 5kg | Grocery | Bright Supplies | 9000000002 | Central Warehouse | 80 | 20 |
| SKU001 | Wireless Mouse | Electronics | Alpha Traders | 9000000001 | North Warehouse | 20 | 5 |

The same product, supplier and category details may be repeated when a product is stored in more than one warehouse. This causes data redundancy and anomalies.

### Normalization

#### First Normal Form (1NF)

A table is in 1NF when:
- Each column contains only one value (atomic value).
- There are no repeating groups or multiple values in a cell.
- Each row can be uniquely identified.

For this inventory spreadsheet, each row should represent one product in one warehouse. If SKU001 is stored in two warehouses, it should have two separate rows.

#### Second Normal Form (2NF)

A table is in 2NF when:
- It is already in 1NF.
- Every non-key attribute depends on the whole candidate key, not just part of it.

In the original spreadsheet, the natural key for a stock record is `(SKU, Warehouse)`.
- `Quantity` and `ReorderLevel` depend on both SKU and Warehouse.
- `ProductName`, `Category` and supplier details depend only on SKU.
- Warehouse details depend only on Warehouse.

Therefore, product and warehouse information should be separated from stock information.

#### Third Normal Form (3NF)

A table is in 3NF when:
- It is already in 2NF.
- No non-key attribute depends on another non-key attribute (no transitive dependency).

For example, supplier phone number depends on the supplier, not directly on the product SKU. Therefore, supplier details should be stored in a separate Supplier table.


#### 1. Category

| Column | Description |
|---|---|
| CategoryID | Unique ID for each category |
| CategoryName | Name of the category |

#### 2. Supplier

| Column | Description |
|---|---|
| SupplierID | Unique ID for each supplier |
| SupplierName | Name of the supplier |
| SupplierPhone | Supplier contact number |

#### 3. Warehouse

| Column | Description |
|---|---|
| WarehouseID | Unique ID for each warehouse |
| WarehouseName | Name of the warehouse |
| WarehouseLocation | Location of the warehouse |

#### 4. Product

| Column | Description |
|---|---|
| ProductID | Unique ID for each product |
| SKU | Unique product code |
| ProductName | Name of the product |
| CategoryID | Identifies the product category |
| SupplierID | Identifies the product's primary supplier |

#### 5. Stock

| Column | Description |
|---|---|
| StockID | Unique ID for each stock record |
| ProductID | Identifies the product |
| WarehouseID | Identifies the warehouse |
| Quantity | Available stock quantity |
| ReorderLevel | Minimum quantity before reordering |


