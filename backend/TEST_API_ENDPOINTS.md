# 🧪 Test Notification API Endpoints

Use these commands to test if your notification API is working correctly.

## Prerequisites

- Backend server running on port 3000
- MongoDB connected
- Have user IDs ready (get from diagnostic script: `node test-notifications.js`)

---

## 1. Health Check (Test Backend is Running)

```bash
curl http://localhost:3000/health
```

**Expected Response:**
```json
{
  "status": "OK",
  "message": "PetTrack Backend is running",
  "timestamp": "2025-11-01T..."
}
```

---

## 2. Get All Notifications for a User

```bash
# Replace USER_ID with actual user ID from database
curl http://localhost:3000/api/notifications/user/USER_ID
```

**Example:**
```bash
curl http://localhost:3000/api/notifications/user/507f1f77bcf86cd799439011
```

**Expected Response (No Notifications):**
```json
{
  "success": true,
  "data": [],
  "unreadCount": 0,
  "total": 0
}
```

**Expected Response (With Notifications):**
```json
{
  "success": true,
  "data": [
    {
      "_id": "507f191e810c19729de860ea",
      "type": "pet_found",
      "title": "🐾 Your Pet May Have Been Found!",
      "body": "Great news! John Doe reported finding Max near Central Park...",
      "data": {
        "type": "pet_found",
        "petName": "Max",
        "foundLocation": "Central Park"
      },
      "triggeredBy": {
        "userName": "John Doe",
        "userEmail": "john@example.com",
        "userPhone": "+1234567890"
      },
      "isRead": false,
      "createdAt": "2025-11-01T12:00:00.000Z"
    }
  ],
  "unreadCount": 1,
  "total": 1
}
```

---

## 3. Get Unread Count

```bash
curl http://localhost:3000/api/notifications/unread-count/USER_ID
```

**Expected Response:**
```json
{
  "success": true,
  "unreadCount": 3
}
```

---

## 4. Mark Notification as Read

```bash
curl -X PUT http://localhost:3000/api/notifications/NOTIFICATION_ID/mark-read
```

**Expected Response:**
```json
{
  "success": true,
  "message": "Notification marked as read",
  "data": {
    "_id": "507f191e810c19729de860ea",
    "isRead": true,
    "readAt": "2025-11-01T12:05:00.000Z"
  }
}
```

---

## 5. Mark All as Read

```bash
curl -X PUT http://localhost:3000/api/notifications/user/USER_ID/mark-all-read
```

**Expected Response:**
```json
{
  "success": true,
  "message": "All notifications marked as read",
  "modifiedCount": 5
}
```

---

## 6. Delete Single Notification

```bash
curl -X DELETE http://localhost:3000/api/notifications/NOTIFICATION_ID
```

**Expected Response:**
```json
{
  "success": true,
  "message": "Notification deleted successfully"
}
```

---

## 7. Clear All Notifications

```bash
curl -X DELETE http://localhost:3000/api/notifications/user/USER_ID/clear-all
```

**Expected Response:**
```json
{
  "success": true,
  "message": "All notifications cleared",
  "deletedCount": 5
}
```

---

## 8. Submit Found Pet Report (Creates Notification)

```bash
curl -X POST http://localhost:3000/api/found-pets/report \
  -H "Content-Type: application/json" \
  -d '{
    "petId": "PUT_PET_ID_HERE",
    "reporterId": "PUT_REPORTER_USER_ID_HERE",
    "foundLocation": "Central Park, New York",
    "contactInfo": "john@example.com, 555-1234",
    "additionalNotes": "Found near the fountain, very friendly"
  }'
```

**Expected Response:**
```json
{
  "success": true,
  "message": "Found pet report submitted successfully",
  "data": {
    "_id": "507f191e810c19729de860ea",
    "petId": "507f1f77bcf86cd799439011",
    "reporterId": "507f1f77bcf86cd799439012",
    "foundLocation": "Central Park, New York",
    "status": "pending"
  }
}
```

**Backend Console Should Show:**
```
✅ Notification sent to owner successfully
✅ Notification saved to database: 507f191e810c19729de860ea
```

---

## Common Errors & Solutions

### Error: "Cannot GET /api/notifications/user/..."

**Cause:** Route not found
**Solutions:**
1. Check backend server is running: `node server.js`
2. Verify `server.js` has: `app.use('/api/notifications', notificationRoutes)`
3. Restart backend server

### Error: "Invalid user ID format"

**Cause:** User ID is not a valid MongoDB ObjectId
**Solution:** Use a valid ObjectId from database (24 hex characters)

Example valid ObjectId: `507f1f77bcf86cd799439011`
Example invalid: `12345` or `abc`

### Error: Connection refused / ECONNREFUSED

**Cause:** Backend not running
**Solution:** Start backend: `node server.js`

### Error: 500 Internal Server Error

**Cause:** Backend error (check logs)
**Solution:** 
1. Check backend console for error details
2. Verify MongoDB is connected
3. Check if Notification model exists

---

## Getting User and Pet IDs

### Option 1: Use Diagnostic Script
```bash
cd backend
node test-notifications.js
```

### Option 2: MongoDB Shell
```javascript
// Get users
db.users.find({}, { _id: 1, name: 1, email: 1 })

// Get pets
db.pets.find({}, { _id: 1, petName: 1, ownerId: 1, isLost: 1 })

// Get notifications
db.notifications.find({}, { _id: 1, userId: 1, title: 1 })
```

### Option 3: MongoDB Compass
1. Open MongoDB Compass
2. Connect to your database
3. Browse `users`, `pets`, and `notifications` collections
4. Copy the `_id` values

---

## Complete Test Workflow

### Step 1: Get User IDs
```bash
cd backend
node test-notifications.js
```

Copy two user IDs from the output. Let's call them:
- `USER_A_ID` (pet owner)
- `USER_B_ID` (reporter)

### Step 2: Get Pet ID

From diagnostic output or MongoDB, get a pet ID owned by User A:
- `PET_ID`

### Step 3: Submit Found Pet Report
```bash
curl -X POST http://localhost:3000/api/found-pets/report \
  -H "Content-Type: application/json" \
  -d '{
    "petId": "PET_ID",
    "reporterId": "USER_B_ID",
    "foundLocation": "Test Location - Main Street",
    "contactInfo": "test@example.com, 555-1234"
  }'
```

### Step 4: Check Notification Created
```bash
curl http://localhost:3000/api/notifications/user/USER_A_ID
```

Should now show 1 notification!

### Step 5: Test in Flutter App
1. Open app
2. Login as User A
3. Go to Profile screen
4. Should see unread badge (red circle)
5. Tap "Notifications"
6. Should see the notification with User B's info

---

## Verification Checklist

After submitting a found pet report:

- [ ] Backend console shows: `✅ Notification sent to owner successfully`
- [ ] Backend console shows: `✅ Notification saved to database`
- [ ] API call returns notification: `curl http://localhost:3000/api/notifications/user/USER_A_ID`
- [ ] Unread count is > 0: `curl http://localhost:3000/api/notifications/unread-count/USER_A_ID`
- [ ] Flutter app shows unread badge on Profile screen
- [ ] Notifications screen displays the notification
- [ ] Notification shows reporter's name, email, phone
- [ ] Tapping notification marks it as read
- [ ] Swiping notification deletes it

---

## Windows CMD Note

If using Windows CMD instead of bash, replace `\` with `^` for line continuation:

```cmd
curl -X POST http://localhost:3000/api/found-pets/report ^
  -H "Content-Type: application/json" ^
  -d "{\"petId\": \"PET_ID\", \"reporterId\": \"USER_B_ID\", \"foundLocation\": \"Main Street\", \"contactInfo\": \"test@example.com\"}"
```

Or put everything on one line:
```cmd
curl -X POST http://localhost:3000/api/found-pets/report -H "Content-Type: application/json" -d "{\"petId\": \"PET_ID\", \"reporterId\": \"USER_B_ID\", \"foundLocation\": \"Main Street\", \"contactInfo\": \"test@example.com\"}"
```

---

## Postman Alternative

If curl doesn't work, use Postman:

1. **Create New Request**
   - Method: POST
   - URL: `http://localhost:3000/api/found-pets/report`

2. **Headers**
   - Key: `Content-Type`
   - Value: `application/json`

3. **Body** (select "raw" and "JSON")
   ```json
   {
     "petId": "507f1f77bcf86cd799439011",
     "reporterId": "507f1f77bcf86cd799439012",
     "foundLocation": "Central Park, New York",
     "contactInfo": "john@example.com, 555-1234",
     "additionalNotes": "Found near fountain"
   }
   ```

4. **Send** and check response

---

## Success Indicators

You'll know everything is working when:

✅ All curl commands return valid JSON responses
✅ Backend console shows notification success messages
✅ MongoDB has documents in `notifications` collection
✅ Flutter app displays notifications list
✅ Unread badge appears and updates correctly
✅ Swipe-to-delete works
✅ Mark-as-read works
✅ Reporter information displays correctly

If any of these fail, check the specific endpoint with curl to isolate the issue!
