# Authentication API

This document describes the authentication endpoints for user registration, login, and email verification.

## Endpoints

### 1. Register User
**POST** `/auth/register`

Create a new user account and send email verification code.

**Request Body:**
```json
{
  "email": "user@example.com",
  "password": "securePassword123",
  "displayName": "John Doe" // optional
}
```

**Success Response (201):**
```json
{
  "success": true,
  "message": "User created successfully. Verification code sent to email.",
  "userId": "firebase-user-id",
  "requiresVerification": true
}
```

**Error Responses:**
- 400: Email already exists, password too short, or missing fields
- 500: Server error

**Notes:**
- Password must be at least 6 characters
- Verification code expires in 15 minutes
- User is created with default role "user"
- Email must be verified before login

---

### 2. Verify Email
**POST** `/auth/verify-email`

Verify user's email address with the code sent to their email.

**Request Body:**
```json
{
  "email": "user@example.com",
  "code": "123456"
}
```

**Success Response (200):**
```json
{
  "success": true,
  "message": "Email verified successfully. You can now login."
}
```

**Error Responses:**
- 400: Invalid or expired code, missing fields
- 404: User not found
- 500: Server error

---

### 3. Resend Verification Code
**POST** `/auth/resend-verification`

Request a new verification code if the previous one expired.

**Request Body:**
```json
{
  "email": "user@example.com"
}
```

**Success Response (200):**
```json
{
  "success": true,
  "message": "New verification code sent to email"
}
```

**Error Responses:**
- 400: Email already verified
- 404: User not found
- 500: Server error

---

### 4. Login
**POST** `/auth/login`

Authenticate user and receive access token.

**Request Body:**
```json
{
  "email": "user@example.com",
  "password": "securePassword123"
}
```

**Success Response (200):**
```json
{
  "success": true,
  "message": "Login successful",
  "token": "firebase-custom-token",
  "user": {
    "uid": "firebase-user-id",
    "email": "user@example.com",
    "displayName": "John Doe",
    "role": "user"
  }
}
```

**Error Responses:**
- 400: Missing email or password
- 401: Invalid credentials
- 403: Email not verified
- 500: Server error

**Notes:**
- Returns a Firebase custom token
- User must verify email before login
- Token should be exchanged for ID token on client side

---

## Email Configuration

Create a `.env` file in the root directory (copy from `.env.example`):

```env
EMAIL_HOST=smtp.gmail.com
EMAIL_PORT=587
EMAIL_USER=your-email@gmail.com
EMAIL_PASS=your-app-password
EMAIL_FROM="Aladin App <noreply@aladin.com>"
NODE_ENV=development
```

### Gmail Setup
1. Enable 2-factor authentication on your Google account
2. Generate an App Password: https://support.google.com/accounts/answer/185833
3. Use the app password in `EMAIL_PASS`

### Alternative Email Services
- **Mailtrap.io** - For testing emails in development
- **SendGrid** - Production email service
- **Mailgun** - Production email service

---

## Authentication Flow

### Registration Flow
1. User submits email and password to `/auth/register`
2. Server creates Firebase Auth user
3. Server generates 6-digit verification code
4. Code is stored in Firestore with 15-minute expiration
5. Code is sent to user's email
6. User document created in Firestore with role "user"
7. User receives response with success message

### Email Verification Flow
1. User receives email with 6-digit code
2. User submits code to `/auth/verify-email`
3. Server validates code and expiration
4. Server marks user as verified in Firebase Auth and Firestore
5. Verification code is deleted from Firestore
6. User can now login

### Login Flow
1. User submits email and password to `/auth/login`
2. Server verifies user exists and email is verified
3. Server creates custom token
4. Token and user data returned to client
5. Client exchanges custom token for ID token using Firebase SDK
6. ID token used for authenticated API requests

---

## Client-Side Token Exchange

After receiving the custom token from `/auth/login`, exchange it for an ID token:

```javascript
import { getAuth, signInWithCustomToken } from 'firebase/auth';

async function loginUser(email, password) {
  // Call your backend login endpoint
  const response = await fetch('http://localhost:3000/auth/login', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email, password })
  });
  
  const data = await response.json();
  
  if (data.success) {
    // Exchange custom token for ID token
    const auth = getAuth();
    const userCredential = await signInWithCustomToken(auth, data.token);
    
    // Get ID token
    const idToken = await userCredential.user.getIdToken();
    
    // Use this ID token for API requests
    return idToken;
  }
}

// Use ID token in API requests
fetch('http://localhost:3000/api/goods', {
  headers: {
    'Authorization': `Bearer ${idToken}`,
    'Content-Type': 'application/json'
  }
});
```

---

## Security Notes

- Passwords are managed by Firebase Auth (hashed automatically)
- Verification codes expire after 15 minutes
- Email must be verified before login
- Custom tokens should be exchanged for ID tokens on the client
- ID tokens are validated on each protected API request
- Default role is "user" for all new registrations
- Admin role must be manually assigned in Firestore
