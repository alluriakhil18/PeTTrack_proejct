# Google Maps API Setup Guide

This guide will help you set up Google Maps API for your Flutter PetTrack app to enable location services and map functionality.

## Prerequisites

- A Google Cloud Platform (GCP) account
- A valid Google account
- Access to the Google Cloud Console

## Step 1: Create a Google Cloud Project

1. Go to the [Google Cloud Console](https://console.cloud.google.com/)
2. Click on the project dropdown at the top of the page
3. Click "New Project"
4. Enter a project name (e.g., "PetTrack App")
5. Click "Create"

## Step 2: Enable Required APIs

1. In the Google Cloud Console, go to "APIs & Services" > "Library"
2. Search for and enable the following APIs:
   - **Maps SDK for Android**
   - **Maps SDK for iOS**
   - **Geocoding API**
   - **Places API** (optional, for enhanced location features)

## Step 3: Create API Keys

1. Go to "APIs & Services" > "Credentials"
2. Click "Create Credentials" > "API Key"
3. Copy the generated API key
4. Click "Restrict Key" to configure restrictions (recommended for production)

### API Key Restrictions (Recommended)

1. **Application restrictions:**
   - For Android: Add your app's package name and SHA-1 certificate fingerprint
   - For iOS: Add your app's bundle identifier

2. **API restrictions:**
   - Select "Restrict key"
   - Choose the APIs you enabled in Step 2

## Step 4: Configure Your Flutter App

### Android Configuration

1. Open `android/app/src/main/AndroidManifest.xml`
2. Replace `YOUR_GOOGLE_MAPS_API_KEY` with your actual API key:

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_ACTUAL_API_KEY_HERE" />
```

### iOS Configuration

1. Open `ios/Runner/AppDelegate.swift`
2. Replace `YOUR_GOOGLE_MAPS_API_KEY` with your actual API key:

```swift
GMSServices.provideAPIKey("YOUR_ACTUAL_API_KEY_HERE")
```

## Step 5: Get Your Android SHA-1 Fingerprint

To properly restrict your API key for Android, you need your app's SHA-1 fingerprint:

### For Debug Builds:
```bash
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
```

### For Release Builds:
```bash
keytool -list -v -keystore path/to/your/release.keystore -alias your-key-alias
```

## Step 6: Test Your Setup

1. Run your Flutter app: `flutter run`
2. Navigate to the "Post Lost" or "Post Found" screens
3. Tap the map icon next to the location field
4. Verify that the map loads and you can select locations

## Troubleshooting

### Common Issues:

1. **"This page can't load Google Maps correctly"**
   - Check that your API key is correctly set in both Android and iOS configurations
   - Verify that the Maps SDK APIs are enabled in Google Cloud Console
   - Check that your API key restrictions allow your app

2. **Location permission denied**
   - Ensure location permissions are properly configured in AndroidManifest.xml and Info.plist
   - Test on a physical device (location services don't work in simulators)

3. **Map not showing**
   - Verify your API key has the correct restrictions
   - Check that billing is enabled for your Google Cloud project
   - Ensure the Maps SDK for your platform is enabled

### Billing Setup

Google Maps requires a billing account:
1. Go to "Billing" in Google Cloud Console
2. Link a billing account to your project
3. Google provides $200 in free credits per month for Maps usage

## Security Best Practices

1. **Restrict your API keys** to specific apps and APIs
2. **Monitor usage** in the Google Cloud Console
3. **Set up billing alerts** to avoid unexpected charges
4. **Never commit API keys** to version control
5. **Use different API keys** for development and production

## Features Implemented

With this setup, your PetTrack app now includes:

- ✅ Location permission handling for Android and iOS
- ✅ Current location detection
- ✅ Interactive map for location selection
- ✅ Address geocoding (coordinates to address)
- ✅ Reverse geocoding (address to coordinates)
- ✅ Location tagging in lost/found pet reports
- ✅ Map integration in both post screens

## Next Steps

1. Replace the placeholder API keys with your actual keys
2. Test the location functionality on physical devices
3. Consider implementing additional features like:
   - Location-based pet search
   - Distance calculations
   - Map clustering for multiple pets
   - Offline map support

## Support

If you encounter issues:
1. Check the [Google Maps Flutter Plugin documentation](https://pub.dev/packages/google_maps_flutter)
2. Review the [Google Maps Platform documentation](https://developers.google.com/maps/documentation)
3. Check the [Geolocator plugin documentation](https://pub.dev/packages/geolocator)
