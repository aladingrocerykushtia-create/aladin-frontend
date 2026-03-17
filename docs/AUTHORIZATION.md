# Role-Based Authorization

This API uses role-based authorization with two roles: **admin** and **user**.

## Middlewares

### 1. `verifyToken`
- Verifies the Firebase ID token from the Authorization header
- Fetches the user's role from Firestore (`users` collection)
- Adds `req.user` object with user data and role

### 2. `requireRole(...allowedRoles)`
- Checks if the authenticated user has one of the allowed roles
- Returns 403 error if the user doesn't have sufficient permissions

## Roles

- **admin**: Can perform all CRUD operations on goods
- **user**: Can read goods data only

## API Endpoints Protection

### Goods Routes

| Method | Endpoint | Allowed Roles | Description |
|--------|----------|---------------|-------------|
| GET | `/api/goods` | user, admin | Get all goods |
| GET | `/api/goods/:id` | user, admin | Get specific good |
| GET | `/api/goods/category/:category` | user, admin | Get goods by category |
| POST | `/api/goods` | admin | Create new good |
| PUT | `/api/goods/:id` | admin | Update good |
| DELETE | `/api/goods/:id` | admin | Delete good |

## Setting Up User Roles

### Firestore Structure

Users' roles are stored in Firestore in the `users` collection:

```
users (collection)
  └── {userId} (document)
       └── role: "admin" or "user"
```

### Creating a User with a Role

```javascript
// After creating a Firebase Auth user
const userId = 'user-uid-here';
await db.collection('users').doc(userId).set({
  role: 'admin', // or 'user'
  email: 'user@example.com',
  createdAt: new Date()
});
```

### Default Role

If a user document doesn't exist in Firestore or doesn't have a role field, the default role is `user`.

## Usage Example

### Making Authenticated Requests

Include the Firebase ID token in the Authorization header:

```javascript
fetch('http://localhost:3000/api/goods', {
  headers: {
    'Authorization': 'Bearer <firebase-id-token>',
    'Content-Type': 'application/json'
  }
})
```

### Error Responses

- **401 Unauthorized**: No token or invalid token
  ```json
  {
    "success": false,
    "error": "No token provided"
  }
  ```

- **403 Forbidden**: Insufficient permissions
  ```json
  {
    "success": false,
    "error": "Insufficient permissions. Required role: admin"
  }
  ```
