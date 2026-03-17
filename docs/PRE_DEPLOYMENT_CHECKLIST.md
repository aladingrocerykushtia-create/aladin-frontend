# Pre-Deployment Checklist

Use this checklist before deploying to production.

## ✅ Code Quality

- [ ] All routes tested locally with test.html
- [ ] Error handling implemented for all endpoints
- [ ] Input validation working (Zod schemas)
- [ ] No console.log statements (or replaced with proper logging)
- [ ] No hardcoded credentials in code

## ✅ Security

- [ ] `.env` file is NOT committed to git
- [ ] `serviceAccountKey.json` is NOT committed to git
- [ ] `.gitignore` includes sensitive files
- [ ] CORS configured for production frontend domain
- [ ] Environment variables ready for deployment platform
- [ ] Gmail App Password created (not regular password)
- [ ] Firebase service account has minimum required permissions

## ✅ Configuration Files

- [ ] `package.json` has correct start script
- [ ] `.env.example` is up to date
- [ ] `README.md` is complete
- [ ] Deployment platform config file created (vercel.json/render.yaml/Dockerfile)

## ✅ Firebase Setup

- [ ] Firebase project created
- [ ] Firestore database enabled
- [ ] Authentication enabled (Email/Password provider)
- [ ] Service account key downloaded
- [ ] Firebase Web API Key obtained
- [ ] Firestore security rules configured (optional but recommended)

## ✅ Email Service

- [ ] Gmail account created or existing account ready
- [ ] 2-Step Verification enabled on Gmail
- [ ] App Password generated (16 characters)
- [ ] Test email sent successfully (registration/verification)
- [ ] Email sending limits understood (500/day free tier)

## ✅ Environment Variables

Required environment variables for production:

```bash
NODE_ENV=production
PORT=3000
EMAIL_HOST=smtp.gmail.com
EMAIL_PORT=587
EMAIL_USER=your-email@gmail.com
EMAIL_PASS=your-app-password
EMAIL_FROM="Aladin Grocery <noreply@yourdomain.com>"
FIREBASE_API_KEY=your-firebase-web-api-key
```

## ✅ Testing

- [ ] Can register new user
- [ ] Verification email received
- [ ] Can verify email with code
- [ ] Can login after verification
- [ ] Cannot login without verification
- [ ] Token works for authenticated routes
- [ ] Admin can create/update/delete goods
- [ ] User cannot modify goods
- [ ] User can browse goods
- [ ] User can create orders
- [ ] User sees only their own orders
- [ ] Admin sees all orders
- [ ] Password reset flow works
- [ ] Logout invalidates token

## ✅ Admin Setup

- [ ] Admin account created (using createAdmin.js)
- [ ] Admin login tested
- [ ] Admin can access admin-only endpoints

## ✅ Sample Data

- [ ] Sample goods created (using createSampleGoods.js) - Optional but recommended
- [ ] Sample data includes various categories
- [ ] Some items marked as unavailable for testing

## ✅ Git Repository

- [ ] Git repository initialized
- [ ] All files added and committed
- [ ] Pushed to GitHub/GitLab/Bitbucket
- [ ] Repository is private (if using real credentials) or public (if using example credentials)

## ✅ Platform-Specific (Choose One)

### Render
- [ ] Render account created
- [ ] GitHub connected to Render
- [ ] Web service created
- [ ] Environment variables added
- [ ] serviceAccountKey.json uploaded as secret file
- [ ] Build command: `npm install`
- [ ] Start command: `npm start`

### Railway
- [ ] Railway account created
- [ ] Project created from GitHub repo
- [ ] Environment variables configured
- [ ] Service account JSON added as env variable
- [ ] Domain generated

### Vercel
- [ ] Vercel account created
- [ ] `vercel.json` configured
- [ ] Vercel CLI installed
- [ ] Environment variables added via CLI or dashboard

### Heroku
- [ ] Heroku account created
- [ ] Heroku CLI installed
- [ ] App created
- [ ] Environment variables set
- [ ] Buildpack configured

### Google Cloud Run
- [ ] Google Cloud project created
- [ ] Cloud SDK installed
- [ ] Docker image built
- [ ] Service deployed
- [ ] Environment variables configured

## ✅ Post-Deployment

- [ ] Backend URL obtained
- [ ] Health check endpoint working (`/api/`)
- [ ] Can register and login through production URL
- [ ] Emails are being sent successfully
- [ ] Logs reviewed for errors
- [ ] Frontend updated with production backend URL
- [ ] CORS configured to allow frontend domain
- [ ] Custom domain configured (optional)

## ✅ Monitoring

- [ ] Uptime monitoring set up (UptimeRobot, etc.)
- [ ] Error tracking configured (Sentry, LogRocket, etc.)
- [ ] Log aggregation reviewed
- [ ] Firebase usage monitoring enabled
- [ ] Billing alerts set up (if using paid tier)

## ✅ Documentation

- [ ] API documentation accessible
- [ ] Environment variables documented
- [ ] Deployment process documented
- [ ] Admin credentials stored securely (password manager)
- [ ] Firebase project details documented
- [ ] Email service details documented

## ✅ Backup & Recovery

- [ ] Firestore export scheduled or manual backup taken
- [ ] Service account key backed up securely
- [ ] Environment variables backed up securely
- [ ] Git repository has all latest changes

---

## Common Issues & Solutions

### Issue: Emails not sending
**Solution**: Verify Gmail App Password is correct, 2FA is enabled, and EMAIL_USER/EMAIL_PASS are set correctly

### Issue: Firebase authentication errors
**Solution**: Check serviceAccountKey.json is properly uploaded and FIREBASE_API_KEY is correct

### Issue: CORS errors
**Solution**: Add your frontend domain to CORS configuration in server.js

### Issue: Server crashes on startup
**Solution**: Check logs for missing environment variables or Firebase initialization errors

### Issue: Cannot create admin
**Solution**: Ensure Firestore is enabled and service account has write permissions

---

## Quick Deployment Commands

### Render (via Git)
```bash
git push origin main
# Then create web service in Render dashboard
```

### Railway
```bash
railway login
railway link
railway up
```

### Vercel
```bash
vercel
# For production:
vercel --prod
```

### Heroku
```bash
git push heroku main
```

### Google Cloud Run
```bash
gcloud run deploy aladin-grocery --source . --platform managed --region us-central1
```

---

**After completing this checklist, your backend is ready for production! 🚀**
