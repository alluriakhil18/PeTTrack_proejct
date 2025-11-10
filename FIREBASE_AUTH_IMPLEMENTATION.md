# Firebase Email/Password Authentication Implementation

## Overview
This document describes the implementation of Firebase Email/Password authentication in the PetTrack application, which now supports both Google Sign-In and Email/Password authentication methods.

## Changes Made

### 1. Flutter Frontend (lib/services/auth_service.dart)

#### Updated `signInWithEmail()` Method
- **Before**: Only authenticated with MongoDB backend
- **After**: 
  - First authenticates with Firebase using `signInWithEmailAndPassword()`
  - Then authenticates with MongoDB backend
  - Stores both Firebase user and backend session
  - Provides detailed error handling for Firebase authentication errors

**Key Features:**
- Firebase authentication errors are properly handled and mapped to user-friendly messages
- If Firebase auth succeeds but backend auth fails, Firebase user is signed out to maintain consistency
- Returns Firebase user object along with backend user data

#### Updated `signUpWithEmail()` Method
- **Before**: Only registered user in MongoDB backend
- **After**:
  - First creates user in Firebase using `createUserWithEmailAndPassword()`
  - Updates Firebase user profile with display name
  - Registers user in MongoDB with Firebase UID
  - Sends email verification
  - If backend registration fails, Firebase user is deleted to maintain consistency

**Key Features:**
- Comprehensive error handling for Firebase registration errors
- Automatic cleanup if registration fails at any step
- Email verification sent automatically after successful registration
- Firebase UID stored in MongoDB for future reference

### 2. Backend API (backend/routes/userRoutes.js)

#### Updated `/api/users/register` Endpoint
**New Fields:**
- `firebaseUid`: Firebase user ID (optional)
- `authProvider`: Authentication provider ('email', 'phone', 'google')

**Key Changes:**
- Accepts Firebase UID during registration
- Checks for existing users by email, phone, or Firebase UID
- Sets `isEmailVerified` to false for new email registrations
- Prevents duplicate users across all authentication methods

#### Updated `/api/users/login` Endpoint
**Key Changes:**
- Prevents Google users from logging in with email/password
- Validates that password exists for email/phone users
- Enhanced logging for debugging
- Better error messages for different scenarios

### 3. Database Model (backend/models/User.js)

#### New Field Added
- `isEmailVerified`: Tracks email verification status separately from account verification

**Existing Fields Used:**
- `firebaseUid`: Firebase user ID (unique, sparse)
- `authProvider`: Type of authentication used
- `password`: Required only for email/phone auth (not for Google)

## Authentication Flow

### Sign Up Flow (Email/Password)
1. User enters: name, email, phone, password, confirm password
2. Frontend validates input
3. **Firebase**: User created with `createUserWithEmailAndPassword()`
4. **Firebase**: Display name updated
5. **Backend**: User registered with Firebase UID
6. **Firebase**: Verification email sent
7. Backend session saved locally
8. User redirected to home screen

### Login Flow (Email/Password)
1. User enters email and password
2. **Firebase**: Authenticate with `signInWithEmailAndPassword()`
3. **Backend**: Authenticate with MongoDB
4. Backend session saved locally
5. User redirected to home screen

### Sign In with Google Flow (Unchanged)
1. User clicks "Continue with Google"
2. Google Sign-In dialog appears
3. **Firebase**: Authenticate with Google credential
4. **Backend**: Authenticate/create user with Google info
5. Backend session saved locally
6. User redirected to home screen

## Error Handling

### Firebase Authentication Errors
- `user-not-found`: "No user found with this email"
- `wrong-password`: "Invalid email or password"
- `invalid-email`: "Invalid email address"
- `user-disabled`: "This account has been disabled"
- `too-many-requests`: "Too many attempts. Please try again later"
- `email-already-in-use`: "An account with this email already exists"
- `weak-password`: "Password is too weak. Use at least 6 characters"

### Backend Errors
- Duplicate user detection (email, phone, Firebase UID)
- Google users trying to login with password
- Missing password for email/phone users
- Network errors

## Data Consistency

### Dual Authentication System
The app maintains consistency between Firebase and MongoDB:
- **On Registration**: If backend fails, Firebase user is deleted
- **On Login**: If backend fails, user is signed out from Firebase
- **On Error**: Both systems are rolled back to previous state

### User Data Storage
- **Firebase**: Authentication state, email verification
- **MongoDB**: User profile, pets, notifications, preferences
- **Local Storage**: Backend session for API calls

## Security Features

1. **Password Requirements**: Minimum 6 characters
2. **Email Verification**: Sent automatically after registration
3. **Authentication Separation**: Google users cannot login with password
4. **Firebase UID**: Unique identifier prevents account duplication
5. **Password Hashing**: bcrypt with cost factor of 12 in MongoDB

## Testing Checklist

### Email/Password Sign Up
- [ ] Can create new account with valid email
- [ ] Cannot create account with existing email
- [ ] Password validation works (minimum 6 characters)
- [ ] Passwords must match
- [ ] Phone number validation works
- [ ] Verification email is sent
- [ ] User is redirected to home screen
- [ ] Backend session is saved

### Email/Password Login
- [ ] Can login with correct credentials
- [ ] Cannot login with incorrect password
- [ ] Cannot login with non-existent email
- [ ] Error messages are user-friendly
- [ ] User is redirected to home screen
- [ ] Backend session is saved

### Google Sign In (Existing)
- [ ] Google sign-in still works
- [ ] User profile is updated correctly
- [ ] Cannot login with email/password for Google accounts
- [ ] Backend session is saved

### Edge Cases
- [ ] Network errors are handled gracefully
- [ ] Firebase errors show user-friendly messages
- [ ] Account cleanup works on registration failure
- [ ] Logout clears both Firebase and backend sessions

## Firebase Console Configuration

### Required Settings
1. **Authentication > Sign-in method**
   - ✅ Email/Password: Enabled
   - ✅ Google: Enabled

2. **Authentication > Templates**
   - Verify email template configured
   - Password reset template configured (for future use)

3. **Authentication > Settings**
   - Authorized domains configured for web
   - User account management settings reviewed

## Environment Variables

### Frontend (No changes needed)
- Firebase configuration already in place from Google Sign-In

### Backend (No changes needed)
- Firebase Admin SDK already configured
- MongoDB connection already established

## Future Enhancements

1. **Password Reset**: Add forgot password functionality
2. **Email Verification Required**: Prevent login until email is verified
3. **Phone Authentication**: Add SMS-based phone verification
4. **Two-Factor Authentication**: Add 2FA for enhanced security
5. **Account Linking**: Allow linking multiple auth methods to one account

## Troubleshooting

### Common Issues

#### "Email already in use" error
- User already exists in Firebase
- Check Firebase Console > Authentication > Users

#### Backend registration fails but Firebase succeeds
- Check backend logs for errors
- Ensure MongoDB is running
- Verify network connectivity
- Firebase user will be automatically deleted

#### Google users cannot login with password
- This is expected behavior
- Users must use the same method they registered with
- Show appropriate error message

#### Email verification not received
- Check spam folder
- Verify Firebase email template configuration
- Check Firebase Console > Authentication > Templates

## API Endpoints Summary

### POST /api/users/register
**Request Body:**
```json
{
  "name": "John Doe",
  "email": "john@example.com",
  "phone": "+919876543210",
  "password": "securepassword",
  "firebaseUid": "firebase-user-id",
  "authProvider": "email"
}
```

### POST /api/users/login
**Request Body:**
```json
{
  "email": "john@example.com",
  "password": "securepassword"
}
```

### POST /api/users/google-auth
**Request Body:**
```json
{
  "firebaseUid": "firebase-user-id",
  "email": "john@example.com",
  "name": "John Doe",
  "profileImage": "https://..."
}
```

## Monitoring and Logging

### Frontend Logs
- Firebase authentication attempts
- Backend API calls
- Session management
- Error details

### Backend Logs
- Registration attempts
- Login attempts
- Firebase UID conflicts
- Password verification results

## Conclusion

The PetTrack application now supports both Google Sign-In and Email/Password authentication through Firebase, providing users with flexible login options while maintaining a consistent and secure authentication system across both Firebase and MongoDB backends.
