# API Testing Examples

## Using cURL

### 1. Register a new user
```bash
curl -X POST http://localhost:3000/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "password123",
    "displayName": "Test User"
  }'
```

### 2. Verify email
```bash
curl -X POST http://localhost:3000/auth/verify-email \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "code": "123456"
  }'
```

### 3. Resend verification code
```bash
curl -X POST http://localhost:3000/auth/resend-verification \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com"
  }'
```

### 4. Login
```bash
curl -X POST http://localhost:3000/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "password123"
  }'
```

### 5. Access protected endpoint (Get all goods)
```bash
curl -X GET http://localhost:3000/api/goods \
  -H "Authorization: Bearer YOUR_ID_TOKEN_HERE"
```

### 6. Create a good (Admin only)
```bash
curl -X POST http://localhost:3000/api/goods \
  -H "Authorization: Bearer YOUR_ID_TOKEN_HERE" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test Product",
    "category": "electronics",
    "price": 99.99
  }'
```

---

## Using PowerShell (Windows)

### 1. Register
```powershell
$body = @{
    email = "test@example.com"
    password = "password123"
    displayName = "Test User"
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:3000/auth/register" `
  -Method Post `
  -ContentType "application/json" `
  -Body $body
```

### 2. Verify Email
```powershell
$body = @{
    email = "test@example.com"
    code = "123456"
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:3000/auth/verify-email" `
  -Method Post `
  -ContentType "application/json" `
  -Body $body
```

### 3. Login
```powershell
$body = @{
    email = "test@example.com"
    password = "password123"
} | ConvertTo-Json

$response = Invoke-RestMethod -Uri "http://localhost:3000/auth/login" `
  -Method Post `
  -ContentType "application/json" `
  -Body $body

# Save token for later use
$token = $response.token
```

### 4. Access Protected Endpoint
```powershell
$headers = @{
    Authorization = "Bearer $token"
}

Invoke-RestMethod -Uri "http://localhost:3000/api/goods" `
  -Method Get `
  -Headers $headers
```

---

## Testing Workflow

### Complete Registration & Login Flow

1. **Start the server**
   ```bash
   node server.js
   ```

2. **Configure email settings**
   - Copy `.env.example` to `.env`
   - Add your email credentials
   
   For testing without real emails, use [Mailtrap.io](https://mailtrap.io/):
   ```env
   EMAIL_HOST=smtp.mailtrap.io
   EMAIL_PORT=2525
   EMAIL_USER=your_mailtrap_user
   EMAIL_PASS=your_mailtrap_pass
   ```

3. **Register a user**
   - Send POST to `/auth/register`
   - Check your email (or Mailtrap inbox) for verification code

4. **Verify email**
   - Send POST to `/auth/verify-email` with the code from email

5. **Login**
   - Send POST to `/auth/login`
   - Save the returned custom token

6. **Exchange token (client-side)**
   - Use Firebase SDK to exchange custom token for ID token
   - See AUTH_API.md for client-side code

7. **Make authenticated requests**
   - Use ID token in Authorization header
   - Access protected endpoints

---

## Setting Admin Role

To make a user an admin, update Firestore directly:

```javascript
// Using Firebase Admin SDK
const admin = require('firebase-admin');
const db = admin.firestore();

await db.collection('users').doc('USER_ID_HERE').update({
  role: 'admin'
});
```

Or using Firebase Console:
1. Go to Firestore Database
2. Navigate to `users` collection
3. Find the user document
4. Edit the `role` field to "admin"

---

## Expected Responses

### Successful Registration
```json
{
  "success": true,
  "message": "User created successfully. Verification code sent to email.",
  "userId": "AbCdEf123456",
  "requiresVerification": true
}
```

### Successful Verification
```json
{
  "success": true,
  "message": "Email verified successfully. You can now login."
}
```

### Successful Login
```json
{
  "success": true,
  "message": "Login successful",
  "token": "eyJhbGc...",
  "user": {
    "uid": "AbCdEf123456",
    "email": "test@example.com",
    "displayName": "Test User",
    "role": "user"
  }
}
```

### Error Examples

**Email not verified:**
```json
{
  "success": false,
  "error": "Email not verified. Please verify your email first.",
  "requiresVerification": true
}
```

**Invalid verification code:**
```json
{
  "success": false,
  "error": "Invalid verification code"
}
```

**Insufficient permissions:**
```json
{
  "success": false,
  "error": "Insufficient permissions. Required role: admin"
}
```
