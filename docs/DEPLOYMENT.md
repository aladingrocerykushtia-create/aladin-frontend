# Deployment Guide - Aladin Grocery Backend

This guide covers deploying your backend to popular cloud platforms.

---

## Option 1: Render (Recommended - Free Tier Available)

### Free Tier:
- 750 hours/month
- Automatic deploys from Git
- HTTPS included
- Custom domain support

### Steps:

1. **Push to GitHub**
   ```bash
   git init
   git add .
   git commit -m "Initial commit"
   git remote add origin YOUR_GITHUB_REPO_URL
   git push -u origin main
   ```

2. **Create Render Account**
   - Go to https://render.com
   - Sign up with GitHub

3. **Create New Web Service**
   - Click "New +" → "Web Service"
   - Connect your GitHub repository
   - Configure:
     - **Name**: aladin-grocery-backend
     - **Environment**: Node
     - **Build Command**: `npm install`
     - **Start Command**: `npm start`
     - **Plan**: Free

4. **Add Environment Variables**
   In Render dashboard, add these environment variables:
   ```
   NODE_ENV=production
   PORT=3000
   EMAIL_HOST=smtp.gmail.com
   EMAIL_PORT=587
   EMAIL_USER=your-email@gmail.com
   EMAIL_PASS=your-app-password
   EMAIL_FROM="Aladin Grocery <noreply@yourdomain.com>"
   FIREBASE_API_KEY=your-firebase-web-api-key
   ```

5. **Upload Firebase Service Account**
   - In Render dashboard, go to "Environment" tab
   - Click "Add Secret File"
   - Filename: `serviceAccountKey.json`
   - Paste your Firebase service account JSON content

6. **Deploy**
   - Click "Create Web Service"
   - Wait for deployment (3-5 minutes)
   - Your API will be live at: `https://your-app-name.onrender.com`

7. **Update CORS (Optional)**
   If you have a frontend, update CORS in `server.js`:
   ```javascript
   app.use(cors({
     origin: 'https://your-frontend-domain.com'
   }))
   ```

---

## Option 2: Railway (Very Easy - Free $5 Credit)

### Free Tier:
- $5 credit/month
- Simple Git integration
- Automatic HTTPS

### Steps:

1. **Create Railway Account**
   - Go to https://railway.app
   - Sign up with GitHub

2. **Deploy from GitHub**
   - Click "New Project"
   - Select "Deploy from GitHub repo"
   - Choose your repository

3. **Add Environment Variables**
   Click "Variables" tab and add:
   ```
   NODE_ENV=production
   EMAIL_HOST=smtp.gmail.com
   EMAIL_PORT=587
   EMAIL_USER=your-email@gmail.com
   EMAIL_PASS=your-app-password
   EMAIL_FROM="Aladin Grocery <noreply@yourdomain.com>"
   FIREBASE_API_KEY=your-firebase-web-api-key
   ```

4. **Upload Service Account**
   - Create a new variable
   - Name: `SERVICE_ACCOUNT`
   - Paste entire serviceAccountKey.json content as string
   
   Then modify `lib/firebase.js`:
   ```javascript
   const serviceAccount = process.env.SERVICE_ACCOUNT 
     ? JSON.parse(process.env.SERVICE_ACCOUNT)
     : require('../serviceAccountKey.json')
   ```

5. **Generate Domain**
   - Click "Settings" → "Generate Domain"
   - Railway will provide a public URL

---

## Option 3: Vercel (Serverless)

### Free Tier:
- Generous free tier
- Automatic HTTPS
- Global CDN

### Setup:

1. **Install Vercel CLI**
   ```bash
   npm install -g vercel
   ```

2. **Create `vercel.json`** (already included)

3. **Deploy**
   ```bash
   vercel
   ```

4. **Configure Environment Variables**
   ```bash
   vercel env add EMAIL_USER
   vercel env add EMAIL_PASS
   # ... add all other env variables
   ```

5. **Deploy to Production**
   ```bash
   vercel --prod
   ```

**Note**: Upload serviceAccountKey.json content as environment variable.

---

## Option 4: Google Cloud Run

### Pricing:
- 2 million requests/month free
- Always free tier includes compute/storage

### Steps:

1. **Install Google Cloud SDK**
   - Download from https://cloud.google.com/sdk/docs/install

2. **Create Dockerfile** (already included)

3. **Authenticate**
   ```bash
   gcloud auth login
   gcloud config set project YOUR_PROJECT_ID
   ```

4. **Build & Deploy**
   ```bash
   gcloud run deploy aladin-grocery \\
     --source . \\
     --platform managed \\
     --region us-central1 \\
     --allow-unauthenticated
   ```

5. **Set Environment Variables**
   ```bash
   gcloud run services update aladin-grocery \\
     --set-env-vars NODE_ENV=production,EMAIL_USER=...,EMAIL_PASS=...
   ```

---

## Option 5: Heroku

### Free Tier:
- 550-1000 dyno hours/month
- Sleeps after 30 min inactivity

### Steps:

1. **Install Heroku CLI**
   ```bash
   npm install -g heroku
   ```

2. **Login & Create App**
   ```bash
   heroku login
   heroku create aladin-grocery-backend
   ```

3. **Add Buildpack**
   ```bash
   heroku buildpacks:set heroku/nodejs
   ```

4. **Set Environment Variables**
   ```bash
   heroku config:set NODE_ENV=production
   heroku config:set EMAIL_USER=your-email@gmail.com
   heroku config:set EMAIL_PASS=your-app-password
   # ... set all other variables
   ```

5. **Upload Firebase Credentials**
   ```bash
   heroku config:set FIREBASE_SERVICE_ACCOUNT="$(cat serviceAccountKey.json)"
   ```
   
   Update `lib/firebase.js` to read from env var.

6. **Deploy**
   ```bash
   git push heroku main
   ```

---

## Post-Deployment Checklist

### 1. Update Frontend API URL
Update your frontend to use the deployed backend URL:
```javascript
const API_URL = 'https://your-backend.onrender.com'
```

### 2. Test All Endpoints
```bash
# Health check
curl https://your-backend.onrender.com/api/

# Register
curl -X POST https://your-backend.onrender.com/auth/register \\
  -H "Content-Type: application/json" \\
  -d '{"email":"test@example.com","password":"test123","displayName":"Test User"}'
```

### 3. Create Admin Account
```bash
# SSH into your server or use their console
node createAdmin.js
```

### 4. Seed Sample Data
```bash
node createSampleGoods.js
```

### 5. Configure CORS
Update `server.js` with your frontend domain:
```javascript
app.use(cors({
  origin: process.env.FRONTEND_URL || 'http://localhost:3000',
  credentials: true
}))
```

Add to environment variables:
```
FRONTEND_URL=https://your-frontend.vercel.app
```

### 6. Monitor Logs
- **Render**: Dashboard → Logs tab
- **Railway**: Click on your service → Logs
- **Vercel**: Dashboard → Deployments → View logs
- **Heroku**: `heroku logs --tail`

### 7. Set Up Custom Domain (Optional)
Most platforms support custom domains in their settings.

---

## Security Recommendations

### Production Environment Variables
```bash
NODE_ENV=production
```

### Keep Secrets Secure
- ✅ Never commit `.env` or `serviceAccountKey.json`
- ✅ Use platform's secret management
- ✅ Rotate Gmail app password regularly
- ✅ Use different Firebase projects for dev/prod

### Enable HTTPS
All platforms automatically provide HTTPS.

### Rate Limiting (Optional)
Install and configure express-rate-limit:
```bash
npm install express-rate-limit
```

```javascript
const rateLimit = require('express-rate-limit')

const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100 // limit each IP to 100 requests per windowMs
})

app.use('/auth/', limiter)
```

---

## Troubleshooting

### Server Won't Start
- Check logs for error messages
- Verify all environment variables are set
- Ensure `serviceAccountKey.json` is uploaded

### Email Not Sending
- Verify Gmail app password is correct
- Check EMAIL_USER and EMAIL_PASS are set
- Ensure 2FA is enabled on Gmail account

### Database Errors
- Verify Firebase project has Firestore enabled
- Check service account has proper permissions
- Review Firestore security rules

### CORS Errors
- Add frontend domain to CORS config
- Use `credentials: true` if sending cookies

---

## Monitoring & Maintenance

### Free Monitoring Tools
- **Uptime Robot**: Monitor uptime
- **LogRocket**: Error tracking
- **Sentry**: Application monitoring

### Database Backups
Use Firebase Console:
1. Go to Firestore Database
2. Click "Export"
3. Schedule regular exports to Cloud Storage

### Cost Monitoring
- Monitor Firebase usage in Firebase Console
- Set up billing alerts in Google Cloud Console
- Track email sending limits (500/day for Gmail)

---

## Support

For issues or questions:
- Check API documentation in `/docs` folder
- Review error logs
- Test with `test.html` interface locally first

