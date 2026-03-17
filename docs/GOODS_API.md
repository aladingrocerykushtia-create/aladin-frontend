# Goods API Documentation

This document describes the CRUD operations available for managing goods in your Firebase backend.

## Data Model

Each good has the following structure:

```javascript
{
  name: string,           // Required: Name of the good
  category: string,       // Required: Category (e.g., "Electronics", "Food")
  unit: string,          // Required: Unit of measurement (e.g., "piece", "kg", "liter")
  perUnitPrice: number,  // Required: Price per unit (must be positive)
  description: string,   // Optional: Description of the good
  stock: number,         // Optional: Current stock quantity (default: 0)
  isActive: boolean,     // Optional: Whether the good is active (default: true)
  createdAt: Date,       // Auto-generated: Creation timestamp
  updatedAt: Date        // Auto-generated: Last update timestamp
}
```

## API Endpoints

### Create a Good
```
POST /api/goods
```

**Request Body:**
```json
{
  "name": "Laptop Computer",
  "category": "Electronics",
  "unit": "piece",
  "perUnitPrice": 999.99,
  "description": "High-performance laptop for business use",
  "stock": 10
}
```

**Response:**
```json
{
  "success": true,
  "id": "generated-firestore-id",
  "message": "Good created successfully"
}
```

### Get All Goods
```
GET /api/goods
GET /api/goods?limit=50&activeOnly=true&category=Electronics
```

**Query Parameters:**
- `limit` (number): Maximum number of goods to return (default: 100)
- `activeOnly` (boolean): Return only active goods (default: true)
- `category` (string): Filter by category

**Response:**
```json
{
  "success": true,
  "count": 2,
  "goods": [
    {
      "id": "good-id-1",
      "data": {
        "name": "Laptop Computer",
        "category": "Electronics",
        "unit": "piece",
        "perUnitPrice": 999.99,
        "stock": 10,
        "isActive": true,
        "createdAt": "2026-02-20T10:00:00Z",
        "updatedAt": "2026-02-20T10:00:00Z"
      }
    }
  ]
}
```

### Search Goods
```
GET /api/goods/search?q=laptop&activeOnly=true
```

**Query Parameters:**
- `q` (string): Search term (searches in good names)
- `activeOnly` (boolean): Return only active goods (default: true)
- `category` (string): Filter by category

### Get Goods by Category
```
GET /api/goods/category/Electronics
GET /api/goods/category/Electronics?limit=20&activeOnly=true
```

### Get a Specific Good
```
GET /api/goods/:id
```

**Response:**
```json
{
  "success": true,
  "good": {
    "id": "good-id-1",
    "name": "Laptop Computer",
    "category": "Electronics",
    "unit": "piece",
    "perUnitPrice": 999.99,
    "stock": 10,
    "isActive": true,
    "createdAt": "2026-02-20T10:00:00Z",
    "updatedAt": "2026-02-20T10:00:00Z"
  }
}
```

### Update a Good
```
PUT /api/goods/:id
```

**Request Body (partial update):**
```json
{
  "perUnitPrice": 899.99,
  "description": "Updated description"
}
```

**Response:**
```json
{
  "success": true,
  "message": "Good updated successfully"
}
```

### Delete a Good
```
DELETE /api/goods/:id
DELETE /api/goods/:id?hardDelete=true
```

**Query Parameters:**
- `hardDelete` (boolean): Permanently delete the good (default: false - soft delete)

**Response:**
```json
{
  "success": true,
  "message": "Good deactivated" // or "Good permanently deleted"
}
```

## Stock Management

### Update Stock
```
PUT /api/goods/:id/stock
```

**Request Body:**
```json
{
  "stock": 25
}
```

### Add Stock
```
POST /api/goods/:id/stock/add
```

**Request Body:**
```json
{
  "quantity": 5
}
```

### Remove Stock
```
POST /api/goods/:id/stock/remove
```

**Request Body:**
```json
{
  "quantity": 3
}
```

## Error Responses

All endpoints return errors in this format:

```json
{
  "success": false,
  "error": "Error message description"
}
```

Common HTTP status codes:
- `400` - Bad Request (validation errors, missing data)
- `404` - Not Found (good doesn't exist)
- `500` - Internal Server Error

## Usage Examples

### JavaScript/Node.js
```javascript
// Create a good
const response = await fetch('/api/goods', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
  },
  body: JSON.stringify({
    name: 'Coffee Beans',
    category: 'Food',
    unit: 'kg',
    perUnitPrice: 15.99,
    stock: 50
  })
});

const result = await response.json();
console.log('Created good with ID:', result.id);

// Get all goods
const goodsResponse = await fetch('/api/goods');
const goodsData = await goodsResponse.json();
console.log('Total goods:', goodsData.count);

// Search for goods
const searchResponse = await fetch('/api/goods/search?q=coffee');
const searchData = await searchResponse.json();
console.log('Found goods:', searchData.goods);

// Update stock
await fetch(`/api/goods/${goodId}/stock/add`, {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
  },
  body: JSON.stringify({
    quantity: 10
  })
});
```

### cURL Examples
```bash
# Create a good
curl -X POST http://localhost:3000/api/goods \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Wireless Mouse",
    "category": "Electronics",
    "unit": "piece",
    "perUnitPrice": 29.99,
    "stock": 15
  }'

# Get all goods
curl http://localhost:3000/api/goods

# Search goods
curl "http://localhost:3000/api/goods/search?q=mouse&activeOnly=true"

# Update a good
curl -X PUT http://localhost:3000/api/goods/GOOD_ID \
  -H "Content-Type: application/json" \
  -d '{
    "perUnitPrice": 24.99,
    "stock": 20
  }'

# Add stock
curl -X POST http://localhost:3000/api/goods/GOOD_ID/stock/add \
  -H "Content-Type: application/json" \
  -d '{"quantity": 5}'
```

## Notes

- All goods are stored in the `goods` collection in Firestore
- Soft deletion is the default (sets `isActive: false`)
- Use hard deletion (`?hardDelete=true`) with caution
- Stock quantities cannot go below 0
- All timestamps are automatically managed
- Validation is performed on all inputs using Zod schemas