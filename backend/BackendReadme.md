# PetTrack Backend - Developer's Guide

## 📋 Table of Contents
- [Overview](#overview)
- [Architecture](#architecture)
- [Core Models](#core-models)
- [API Routes & Endpoints](#api-routes--endpoints)
- [File Upload & Storage](#file-upload--storage)
- [Authentication System](#authentication-system)
- [Database Schema](#database-schema)
- [Workflow Diagrams](#workflow-diagrams)
- [Dependencies](#dependencies)
- [Environment Setup](#environment-setup)

## 🎯 Overview

PetTrack is a comprehensive pet management system built with Node.js, Express, MongoDB, and Firebase Storage. The backend provides RESTful APIs for pet registration, lost/found pet tracking, user management, and image storage capabilities.

### Key Features
- **Pet Profile Management**: Register, update, and manage pet profiles
- **Lost & Found System**: Mark pets as lost/found with tracking capabilities
- **Multi-Authentication**: Support for email, phone, and Google OAuth
- **Image Storage**: Firebase Storage integration for pet and user photos
- **Reporting System**: Both registered pets and reported sightings
- **Real-time Data**: MongoDB with pagination and filtering

## 🏗️ Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Client Apps   │    │   Firebase      │    │   MongoDB       │
│   (Mobile/Web)  │    │   Storage       │    │   Database      │
└─────────┬───────┘    └─────────┬───────┘    └─────────┬───────┘
          │                      │                      │
          │                      │                      │
          └──────────────────────┼──────────────────────┘
                                 |
                    ┌─────────────┴───────────┐
                    │    Express.js Server    │
                    │                         │
                    │  ┌─────────────────┐    │
                    │  │   API Routes    │    │
                    │  │                 │    │
                    │  │ • Users         │    │
                    │  │ • Pets          │    │
                    │  │ • Auth          │    │
                    │  └─────────────────┘    │
                    │                         │
                    │  ┌─────────────────┐    │
                    │  │   Middleware    │    │
                    │  │                 │    │
                    │  │ • File Upload   │    │
                    │  │ • Validation    │    │
                    │  │ • Error Handle  │    │
                    │  └─────────────────┘    │
                    └─────────────────────────┘
```

## 🗂️ Core Models

### User Model (`models/User.js`)
**Purpose**: Manages user accounts with multiple authentication methods

**Key Fields**:
- `name`: User's full name (required, 2-100 chars)
- `email`: Unique email address (required, validated)
- `phone`: Phone number (required for email/phone auth, optional for Google)
- `password`: Hashed password (required for email/phone auth, not for Google)
- `firebaseUid`: Firebase Authentication UID (for Google auth)
- `authProvider`: Authentication method (`'email' | 'phone' | 'google'`)
- `profileImage`: Firebase Storage URL for profile picture
- `address`: Structured address object (street, city, state, etc.)
- `isActive`: Soft delete flag
- `isVerified`: Account verification status
- `notifications`: Preference object (email, push, SMS)

**Methods**:
- `correctPassword(candidatePassword, userPassword)`: Bcrypt comparison
- `updateLastLogin()`: Updates last login timestamp
- `findByEmail(email)`: Static method to find active user by email
- `findByPhone(phone)`: Static method to find active user by phone

**Middleware**:
- Pre-save password hashing with bcrypt (cost: 12)
- Auto-update `updatedAt` timestamp
- Sparse indexing for `phone` and `firebaseUid` (allows nulls)

### Pet Model (`models/Pet.js`)
**Purpose**: Comprehensive pet profile management with lost/found tracking

**Key Fields**:
- `petName`: Pet's name (required, 1-50 chars)
- `petType`: Pet category (Dog, Cat, Rabbit, Hamster, Guinea Pig, Bird, Other)
- `breed`: Pet breed (required, 1-100 chars)
- `gender`: Pet gender (Male, Female)
- `color`: Pet color (predefined enum values)
- `homeLocation`: Pet's home location (required, 1-200 chars)
- `profileImage`: Firebase Storage URL for main pet photo
- `additionalPhotos`: Array of Firebase Storage URLs
- `ownerId`: Reference to User model
- `registrationType`: `'registered'` (owner's pet) or `'reported'` (sighting)
- `isActive`: Soft delete flag
- `isLost`: Lost status flag
- `isFound`: Found status flag

**Methods**:
- `markAsLost()`: Sets isLost=true, isFound=false
- `markAsFound()`: Sets isFound=true, isLost=false
- `deactivate()`: Sets isActive=false
- `findByOwner(ownerId)`: Static method to get owner's registered pets
- `findLostPets()`: Static method to get all lost pets
- `findFoundPets()`: Static method to get all found pets

**Indexes**:
- `{ ownerId: 1, isActive: 1 }`: Owner queries
- `{ petType: 1, breed: 1 }`: Search filtering
- `{ isLost: 1, isFound: 1 }`: Lost/found queries

## 🛣️ API Routes & Endpoints

### User Routes (`routes/userRoutes.js`)

#### Authentication Endpoints
```http
POST /api/users/register
Content-Type: multipart/form-data

Body:
- name: string (required, 2-100 chars)
- email: string (required, valid email)
- phone: string (required, 10-15 chars)
- password: string (required, min 6 chars)
- profileImage: file (optional, image only)
- address: JSON string (optional)

Response: User object (password excluded)
```

```http
POST /api/users/login
Content-Type: application/json

Body:
{
  "email": "user@example.com",
  "password": "password123"
}

Response: User object with success flag
```

```http
POST /api/users/login-phone
Content-Type: application/json

Body:
{
  "phone": "1234567890",
  "password": "password123"
}

Response: User object with success flag
```

```http
POST /api/users/google-auth
Content-Type: application/json

Body:
{
  "firebaseUid": "firebase_uid_here",
  "email": "user@gmail.com",
  "name": "John Doe",
  "profileImage": "https://lh3.googleusercontent.com/..."
}

Response: User object (creates or updates existing user)
```

#### User Management Endpoints
```http
GET /api/users?limit=20&page=1
Response: Paginated list of users

GET /api/users/:id
Response: Single user object

PUT /api/users/:id
Content-Type: multipart/form-data
Body: Updated user fields + optional profileImage file

DELETE /api/users/:id (Soft delete)
POST /api/users/:id/verify (Mark as verified)
POST /api/users/:id/update-notifications (Update preferences)
```

### Pet Routes (`routes/petRoutes.js`)

#### Pet Management Endpoints
```http
POST /api/pets
Content-Type: multipart/form-data

Body:
- petName: string (required, 1-50 chars)
- petType: enum (required)
- breed: string (required, 1-100 chars)  
- gender: enum (required, Male/Female)
- color: enum (required)
- homeLocation: string (required, 1-200 chars)
- ownerId: ObjectId (required)
- registrationType: string (default: 'registered')
- profileImage: file (optional, image only)

Response: Pet object with uploaded image URLs
```

```http
GET /api/pets?ownerId=123&petType=Dog&isLost=true&limit=20&page=1
Query Parameters:
- ownerId: Filter by owner (optional)
- petType: Filter by pet type (optional)
- isLost: Filter lost pets (optional, boolean)
- isFound: Filter found pets (optional, boolean)
- registrationType: Filter by registration type (optional)
- limit: Page size (default: 20)
- page: Page number (default: 1)

Response: Paginated pet list with owner details populated
```

```http
GET /api/pets/:id
Response: Single pet with owner details

PUT /api/pets/:id
Content-Type: multipart/form-data
Body: Updated pet fields + optional profileImage file

DELETE /api/pets/:id (Soft delete with image cleanup)
```

#### Pet Photo Management
```http
POST /api/pets/:id/upload-photos
Content-Type: multipart/form-data

Body:
- photos: file[] (max 2 files, images only)

Response: Array of uploaded Firebase URLs
```

#### Pet Status Management
```http
POST /api/pets/:id/mark-lost
Response: Updated pet object with isLost=true

POST /api/pets/:id/mark-found  
Response: Updated pet object with isFound=true
```

#### Owner-specific Endpoints
```http
GET /api/pets/owner/:ownerId
Response: All registered pets for specific owner
```

## 🔄 File Upload & Storage

### Firebase Storage Integration (`config/firebase.js`)

**Configuration**:
- Service account authentication via environment variables
- Storage bucket configuration
- Comprehensive error handling and logging

**Upload Functions**:

#### Single File Upload
```javascript
firebaseStorage.uploadFile(file, folder = 'general')
```
- Generates unique filename: `folder/timestamp-random-originalname`
- Creates resumable=false write stream
- Makes file publicly accessible
- Returns public URL: `https://storage.googleapis.com/bucket/filename`

#### Multiple File Upload
```javascript
firebaseStorage.uploadMultipleFiles(files, folder = 'general')
```
- Parallel upload using Promise.all
- Returns array of public URLs
- Comprehensive error handling

#### File Deletion
```javascript
firebaseStorage.deleteFile(fileUrl)
firebaseStorage.deleteMultipleFiles(fileUrls)
```
- Extracts filename from public URL
- Deletes from Firebase Storage
- Used during profile updates and soft deletes

### Multer Configuration (`utils/middleware.js`)

**Settings**:
- Memory storage for direct Firebase upload
- File size limit: 10MB (configurable via MAX_FILE_SIZE env var)
- Image-only filtering (MIME type + extension validation)
- Detailed logging for debugging

**File Filter Logic**:
```javascript
const isImageMimeType = file.mimetype.startsWith('image/');
const hasImageExtension = /\.(jpg|jpeg|png|gif|webp)$/i.test(file.originalname);
```

## 🔐 Authentication System

### Multi-Provider Authentication

**1. Email/Password Authentication**:
- Traditional registration with email + password
- Password hashing with bcryptjs (cost: 12)
- Login via POST /api/users/