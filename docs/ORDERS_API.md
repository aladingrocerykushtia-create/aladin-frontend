# Orders API Documentation

## Overview
The Orders API allows users to place grocery orders and administrators to manage them.

## Authentication
All order endpoints require authentication. Include the Firebase ID token in the Authorization header:
```
Authorization: Bearer <your-id-token>
```

## Order Object Structure

```json
{
  "id": "order-id",
  "userId": "user-firebase-uid",
  "userEmail": "user@example.com",
  "items": [
    {
      "goodId": "good-id",
      "name": "Product Name",
      "quantity": 2,
      "price": 5.99,
      "total": 11.98
    }
  ],
  "totalAmount": 11.98,
  "deliveryAddress": "123 Main St, City, State 12345",
  "phone": "+1234567890",
  "notes": "Please call before delivery",
  "status": "pending",
  "createdAt": "2026-02-20T10:30:00Z",
  "updatedAt": "2026-02-20T10:30:00Z"
}
```

## Order Status Values
- `pending` - Order placed, waiting confirmation
- `confirmed` - Order confirmed by admin
- `processing` - Order being prepared
- `delivered` - Order delivered to customer
- `cancelled` - Order cancelled

---

## Endpoints

### 1. Create Order
**POST** `/api/orders`

Create a new grocery order.

**Authorization:** User or Admin  
**Who can use:** Any authenticated user

**Request Body:**
```json
{
  "items": [
    {
      "goodId": "good-id-1",
      "name": "Apples",
      "quantity": 3,
      "price": 2.99
    },
    {
      "goodId": "good-id-2",
      "name": "Milk",
      "quantity": 2,
      "price": 4.50
    }
  ],
  "deliveryAddress": "123 Main Street, Anytown, ST 12345",
  "phone": "+1234567890",
  "notes": "Leave at front door"
}
```

**Success Response (201):**
```json
{
  "success": true,
  "id": "new-order-id",
  "message": "Order created successfully"
}
```

**Error Responses:**
- 400: Missing required fields, invalid items, or good not found
- 401: Not authenticated
- 403: Insufficient permissions

**Notes:**
- Each item must include `goodId`, `quantity`, and `price`
- The service verifies that each `goodId` exists in the goods collection
- Total amount is calculated automatically
- Order status is set to "pending" by default
- User information is attached automatically from the authenticated user

---

### 2. Get All Orders
**GET** `/api/orders`

Retrieve orders. Admin sees all orders, users see only their own.

**Authorization:** User or Admin

**Success Response (200):**
```json
{
  "success": true,
  "count": 2,
  "orders": [
    {
      "id": "order-id-1",
      "userId": "user-uid",
      "userEmail": "user@example.com",
      "items": [...],
      "totalAmount": 25.50,
      "deliveryAddress": "123 Main St",
      "phone": "+1234567890",
      "status": "pending",
      "createdAt": "2026-02-20T10:30:00Z",
      "updatedAt": "2026-02-20T10:30:00Z"
    }
  ]
}
```

**Behavior:**
- **Admin:** Returns all orders from all users, sorted by creation date (newest first)
- **User:** Returns only orders created by that user

---

### 3. Get Orders by Status
**GET** `/api/orders/status/:status`

Filter orders by status.

**Authorization:** User or Admin

**URL Parameters:**
- `status` - Order status (pending, confirmed, processing, delivered, cancelled)

**Example:** `GET /api/orders/status/pending`

**Success Response (200):**
```json
{
  "success": true,
  "status": "pending",
  "count": 5,
  "orders": [...]
}
```

**Behavior:**
- **Admin:** Returns all orders with specified status
- **User:** Returns only their own orders with specified status

---

### 4. Get Specific Order
**GET** `/api/orders/:id`

Retrieve a specific order by ID.

**Authorization:** User or Admin

**URL Parameters:**
- `id` - Order ID

**Success Response (200):**
```json
{
  "success": true,
  "order": {
    "id": "order-id",
    "userId": "user-uid",
    "items": [...],
    "totalAmount": 25.50,
    "status": "pending",
    ...
  }
}
```

**Error Responses:**
- 403: User trying to access another user's order
- 404: Order not found

**Notes:**
- Users can only view their own orders
- Admins can view any order

---

### 5. Update Order
**PUT** `/api/orders/:id`

Update order details (typically status).

**Authorization:** Admin only

**URL Parameters:**
- `id` - Order ID

**Request Body:**
```json
{
  "status": "confirmed",
  "notes": "Updated delivery instructions"
}
```

**Allowed Fields:**
- `status` - Order status
- `notes` - Order notes
- `deliveryAddress` - Delivery address
- `phone` - Phone number

**Success Response (200):**
```json
{
  "success": true,
  "message": "Order updated successfully"
}
```

**Error Responses:**
- 400: No valid fields to update
- 401: Not authenticated
- 403: Not admin

**Notes:**
- Cannot update `items` or `totalAmount` after order is created
- `updatedAt` timestamp is automatically updated

---

### 6. Delete Order
**DELETE** `/api/orders/:id`

Delete an order.

**Authorization:** Admin only

**URL Parameters:**
- `id` - Order ID

**Success Response (200):**
```json
{
  "success": true,
  "message": "Order deleted successfully"
}
```

**Error Responses:**
- 401: Not authenticated
- 403: Not admin

---

## Usage Examples

### Create an Order
```bash
curl -X POST http://localhost:3000/api/orders \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "items": [
      {
        "goodId": "apple-123",
        "name": "Red Apples",
        "quantity": 5,
        "price": 1.99
      }
    ],
    "deliveryAddress": "123 Main St, City, ST 12345",
    "phone": "+1234567890",
    "notes": "Call before delivery"
  }'
```

### Get My Orders (as User)
```bash
curl -X GET http://localhost:3000/api/orders \
  -H "Authorization: Bearer YOUR_TOKEN"
```

### Get All Pending Orders (as Admin)
```bash
curl -X GET http://localhost:3000/api/orders/status/pending \
  -H "Authorization: Bearer ADMIN_TOKEN"
```

### Update Order Status (as Admin)
```bash
curl -X PUT http://localhost:3000/api/orders/ORDER_ID \
  -H "Authorization: Bearer ADMIN_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "status": "confirmed"
  }'
```

---

## Typical Order Workflow

1. **Customer places order**
   - POST `/api/orders` with items and delivery info
   - Order created with status "pending"

2. **Admin confirms order**
   - PUT `/api/orders/:id` with `{"status": "confirmed"}`

3. **Admin processes order**
   - PUT `/api/orders/:id` with `{"status": "processing"}`

4. **Order delivered**
   - PUT `/api/orders/:id` with `{"status": "delivered"}`

**Alternative: Cancellation**
- PUT `/api/orders/:id` with `{"status": "cancelled"}`

---

## Permissions Summary

| Endpoint | User | Admin |
|----------|------|-------|
| POST /orders | ✅ Create own | ✅ Create any |
| GET /orders | ✅ View own | ✅ View all |
| GET /orders/status/:status | ✅ View own | ✅ View all |
| GET /orders/:id | ✅ View own | ✅ View any |
| PUT /orders/:id | ❌ | ✅ Update any |
| DELETE /orders/:id | ❌ | ✅ Delete any |

---

## Validation Rules

1. **Items Array:**
   - Must not be empty
   - Each item requires: `goodId`, `quantity`, `price`
   - Quantity must be > 0
   - Each `goodId` must exist in goods collection

2. **Delivery Address:** Required, non-empty string

3. **Phone:** Required, non-empty string

4. **Notes:** Optional string

5. **Status Updates:** Must be valid status value

---

## Error Handling

All errors return with this structure:
```json
{
  "success": false,
  "error": "Error message description"
}
```

Common error scenarios:
- Missing authentication token → 401
- Invalid token → 401
- User trying to access admin endpoint → 403
- User trying to view another user's order → 403
- Good ID doesn't exist → 400
- Invalid request data → 400
- Order not found → 404
