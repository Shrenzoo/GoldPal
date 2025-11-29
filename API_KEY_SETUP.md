# API Key Setup Guide

## ⚠️ Important: Get Your Own API Keys

The API keys in the code are either invalid or may hit rate limits. You need to get your own FREE API keys.

---

## 🔑 Google Gemini API Key (For Chat)

### Get Your Free API Key:

1. **Visit**: https://aistudio.google.com/app/apikey
2. **Sign in** with your Google account
3. **Click** "Create API Key" button
4. **Copy** the generated key

### Add to Your App:

#### Method 1: Through Settings (Recommended)
1. Open your ElderEase app
2. Tap the **Settings** tab (⚙️ gear icon at bottom)
3. Scroll to "API Configuration" section
4. Paste your key in the **"Gemini API Key"** field
5. Tap **"Save Gemini Key"**
6. You'll see "Gemini API Key Saved!" confirmation

#### Method 2: In Code
1. Open `APIConfig.swift`
2. Find line ~80: `return ""`
3. Replace with: `return "YOUR_API_KEY_HERE"`
4. Save and rebuild

---

## 👁️ Google Cloud Vision API Key (For Scan)

### Get Your API Key:

1. **Visit**: https://console.cloud.google.com/
2. **Create a new project** (or select existing)
3. Go to **"APIs & Services" → "Credentials"**
4. Click **"Create Credentials" → "API Key"**
5. **Enable** the "Cloud Vision API" for your project:
   - Go to "APIs & Services" → "Library"
   - Search for "Cloud Vision API"
   - Click "Enable"
6. **Copy** your API key

### Add to Your App:

#### Method 1: Through Settings (Recommended)
1. Open your ElderEase app
2. Tap the **Settings** tab
3. Scroll to "API Configuration"
4. Paste your key in the **"Vision API Key"** field
5. Tap **"Save Vision Key"**

#### Method 2: In Code
1. Open `APIConfig.swift`
2. Find line ~96 in the `initialize()` function
3. Replace `"AIzaSyCaRH3-gyIacnlOlNTLt3SuNfq8--MB9gQ"` with your key
4. Save and rebuild

---

## ✅ Verify It's Working

### Test Chat:
1. Open the **Chat** tab
2. Type a message like "Hi! How are you?"
3. Should get a response (not an error)

### Test Scan:
1. Go to **Home** tab
2. Tap **"SCAN ANYTHING YOU DON'T UNDERSTAND"**
3. Take a photo or select one
4. Tap the checkmark ✓
5. Should see analysis results (not an error)

---

## 🆓 Both APIs Are FREE!

- **Gemini API**: Free tier includes 60 requests per minute
- **Vision API**: Free tier includes 1,000 requests per month

Perfect for development and personal use!

---

## 🔍 Troubleshooting

### "Invalid response from Gemini"
- ❌ API key is missing or invalid
- ✅ Get a new key from https://aistudio.google.com/app/apikey

### "Missing Gemini API key"
- ❌ No key configured
- ✅ Add your key in Settings or APIConfig.swift

### "Network error"
- ❌ No internet connection
- ✅ Check your Wi-Fi/cellular connection

### Check Xcode Console
After adding better error logging, you can see the exact error:
1. Open Xcode
2. Run your app
3. Look for 🔍 or ❌ emoji in the console
4. See the actual API error message

---

## 📝 Current Status

After this update:
- ✅ Better error messages show the actual problem
- ✅ Console logs show API responses for debugging
- ⚠️ You need to add your own API keys to use the app

---

## 🚀 Quick Start

**Fastest way to get working:**

1. Get Gemini key: https://aistudio.google.com/app/apikey
2. Open app → Settings → Paste key → Save
3. Test in Chat tab
4. Done! 🎉

(Vision API key is optional if you only want to use chat)

---

*Updated: December 16, 2025*











