# Quick Start Guide - Aladin Grocery Backend

## Setup Steps

### 1. Configure Gmail for Emails

1. Go to https://myaccount.google.com/security
2. Enable **2-Step Verification**
3. Go to https://myaccount.google.com/apppasswords
4. Select "Mail" and generate an App Password
5. Copy the 16-character password

### 2. Create .env File

Create a new file named `.env` in the root directory:

```env
EMAIL_HOST=smtp.gmail.com
EMAIL_PORT=587
EMAIL_USER=your-email@gmail.com
EMAIL_PASS=your-16-character-app-password
EMAIL_FROM="Aladin Grocery <noreply@yourdomain.com>"

NODE_ENV=development
PORT=3000
```

Replace `your-email@gmail.com` and `your-16-character-app-password` with your actual Gmail credentials.

### 3. Start the Server

```bash
node server.js
```

You should see: `Server running on port 3000`

---

## Testing the Backend

### Test 1: Health Check
```bash
curl http://localhost:3000/api/
```
Expected: `API is up`

### Test 2: Register a User (PowerShell)
```powershell
$body = @{
    email = "test@example.com"
    password = "test123456"
    displayName = "Test User"
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:3000/auth/register" `
  -Method Post `
  -ContentType "application/json" `
  -Body $body
```

**Check your email for the 6-digit verification code!**

### Test 3: Verify Email (PowerShell)
```powershell
$body = @{
    email = "test@example.com"
    code = "123456"  # Use the code from your email
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:3000/auth/verify-email" `
  -Method Post `
  -ContentType "application/json" `
  -Body $body
```

### Test 4: Login (PowerShell)
```powershell
$body = @{
    email = "test@example.com"
    password = "test123456"
} | ConvertTo-Json

$response = Invoke-RestMethod -Uri "http://localhost:3000/auth/login" `
  -Method Post `
  -ContentType "application/json" `
  -Body $body

# Save the token
$token = $response.token
Write-Host "Token: $token"
```

**Important:** The token you receive is a custom token. In a real app, you'd exchange this for an ID token using Firebase Client SDK. For now, you can use this token directly in the Authorization header.

### Test 5: Create a Good (Admin only - PowerShell)

First, you need to make yourself an admin in Firestore:
1. Open Firebase Console
2. Go to Firestore Database
3. Find the `users` collection
4. Find your user document (by email)
5. Edit the `role` field to `admin`

```powershell
$headers = @{
    Authorization = "Bearer $token"
}

$body = @{
    name = "Fresh Apples"
    category = "fruits"
    price = 2.99
    unit = "lb"
    description = "Crispy red apples"
    inStock = $true
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:3000/api/goods" `
  -Method Post `
  -Headers $headers `
  -ContentType "application/json" `
  -Body $body
```

### Test 6: Get All Goods (PowerShell)
```powershell
$headers = @{
    Authorization = "Bearer $token"
}

Invoke-RestMethod -Uri "http://localhost:3000/api/goods" `
  -Method Get `
  -Headers $headers
```

### Test 7: Create an Order (PowerShell)
```powershell
$headers = @{
    Authorization = "Bearer $token"
}

$body = @{
    items = @(
        @{
            goodId = "GOOD_ID_HERE"  # Use ID from previous step
            name = "Fresh Apples"
            quantity = 3
            price = 2.99
        }
    )
    deliveryAddress = "123 Main Street, Anytown, ST 12345"
    phone = "+1234567890"
    notes = "Please call before delivery"
} | ConvertTo-Json -Depth 3

Invoke-RestMethod -Uri "http://localhost:3000/api/orders" `
  -Method Post `
  -Headers $headers `
  -ContentType "application/json" `
  -Body $body
```

### Test 8: Get My Orders (PowerShell)
```powershell
$headers = @{
    Authorization = "Bearer $token"
}

Invoke-RestMethod -Uri "http://localhost:3000/api/orders" `
  -Method Get `
  -Headers $headers
```

---

## Complete API Reference

See these files for detailed documentation:
- [README.md](README.md) - Overview and setup
- [AUTH_API.md](AUTH_API.md) - All authentication endpoints
- [GOODS_API.md](GOODS_API.md) - Goods/products management
- [ORDERS_API.md](ORDERS_API.md) - Order management
- [AUTHORIZATION.md](AUTHORIZATION.md) - Role-based permissions
- [API_TESTING.md](API_TESTING.md) - More testing examples

---

## Available Endpoints Summary

### Authentication (No auth required)
- POST `/auth/register` - Create account
- POST `/auth/verify-email` - Verify email with code
- POST `/auth/resend-verification` - Get new code
- POST `/auth/login` - Get authentication token
- POST `/auth/forgot-password` - Request password reset
- POST `/auth/reset-password` - Reset password with code

### Authentication (Auth required)
- POST `/auth/refresh-token` - Get new token
- POST `/auth/logout` - Logout and invalidate token

### Goods (Auth required)
- GET `/api/goods` - List all goods (user/admin)
- GET `/api/goods/:id` - Get specific good (user/admin)
- GET `/api/goods/category/:category` - Get by category (user/admin)
- POST `/api/goods` - Create good (admin only)
- PUT `/api/goods/:id` - Update good (admin only)
- DELETE `/api/goods/:id` - Delete good (admin only)

### Orders (Auth required)
- POST `/api/orders` - Create order (user/admin)
- GET `/api/orders` - Get orders (user: own, admin: all)
- GET `/api/orders/status/:status` - Filter by status
- GET `/api/orders/:id` - Get specific order
- PUT `/api/orders/:id` - Update order (admin only)
- DELETE `/api/orders/:id` - Delete order (admin only)

---

## Troubleshooting

### Email not sending?
- Check your Gmail App Password is correct
- Verify 2-Step Verification is enabled
- Check `.env` file is in the root directory
- Look at server console for email errors

### "Token has been revoked" error?
- You've logged out - login again to get a new token

### "Insufficient permissions" error?
- Check your role in Firestore
- Make sure you set `role: "admin"` for admin operations

### Can't create order?
- Make sure the `goodId` exists in the goods collection
- All required fields must be provided (items, deliveryAddress, phone)

---

## Next Steps

1. ✅ Test all endpoints
2. ✅ Create some sample goods
3. ✅ Test ordering flow
4. ✅ Set up admin user
5. 🚀 Build your frontend app!

---

## Need Help?

Check the documentation files:
- Authentication issues → [AUTH_API.md](AUTH_API.md)
- Permission issues → [AUTHORIZATION.md](AUTHORIZATION.md)
- Goods endpoints → [GOODS_API.md](GOODS_API.md)
- Orders endpoints → [ORDERS_API.md](ORDERS_API.md)
