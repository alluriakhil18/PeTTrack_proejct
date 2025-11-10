/**
 * Notification System Diagnostic Script
 * 
 * This script helps diagnose notification system issues by:
 * 1. Checking database connection
 * 2. Checking if notifications exist
 * 3. Checking user FCM tokens
 * 4. Creating test notification data
 * 
 * Usage: node test-notifications.js
 */

const mongoose = require('mongoose');
require('dotenv').config({ path: './config.env' });

// Import models
const Notification = require('./models/Notification');
const User = require('./models/User');
const Pet = require('./models/Pet');

console.log('🔍 Starting Notification System Diagnostics...\n');

async function runDiagnostics() {
  try {
    // 1. Connect to MongoDB
    console.log('1️⃣ Connecting to MongoDB...');
    await mongoose.connect(process.env.MONGODB_URI);
    console.log('   ✅ Connected to MongoDB successfully\n');

    // 2. Check for users
    console.log('2️⃣ Checking Users...');
    const users = await User.find({}).select('name email fcmToken').limit(10);
    console.log(`   Found ${users.length} users`);
    
    if (users.length > 0) {
      console.log('   Sample users:');
      users.forEach((user, index) => {
        console.log(`   ${index + 1}. ${user.name} (${user.email})`);
        console.log(`      ID: ${user._id}`);
        console.log(`      FCM Token: ${user.fcmToken ? '✅ Yes' : '❌ No'}`);
      });
    } else {
      console.log('   ⚠️  No users found in database');
    }
    console.log('');

    // 3. Check for pets
    console.log('3️⃣ Checking Pets...');
    const pets = await Pet.find({}).select('petName ownerId isLost').limit(10);
    console.log(`   Found ${pets.length} pets`);
    
    if (pets.length > 0) {
      console.log('   Sample pets:');
      for (let i = 0; i < Math.min(5, pets.length); i++) {
        const pet = pets[i];
        console.log(`   ${i + 1}. ${pet.petName}`);
        console.log(`      ID: ${pet._id}`);
        console.log(`      Owner ID: ${pet.ownerId}`);
        console.log(`      Status: ${pet.isLost ? '❌ Lost' : '✅ Not Lost'}`);
      }
    } else {
      console.log('   ⚠️  No pets found in database');
    }
    console.log('');

    // 4. Check for notifications
    console.log('4️⃣ Checking Notifications...');
    const notifications = await Notification.find({}).sort({ createdAt: -1 }).limit(10);
    console.log(`   Found ${notifications.length} notifications`);
    
    if (notifications.length > 0) {
      console.log('   Recent notifications:');
      notifications.forEach((notif, index) => {
        console.log(`   ${index + 1}. ${notif.title}`);
        console.log(`      Type: ${notif.type}`);
        console.log(`      User ID: ${notif.userId}`);
        console.log(`      Read: ${notif.isRead ? '✅' : '❌'}`);
        console.log(`      Sent: ${notif.sentSuccessfully ? '✅' : '❌'}`);
        console.log(`      Created: ${notif.createdAt.toLocaleString()}`);
        if (notif.triggeredBy && notif.triggeredBy.userName) {
          console.log(`      From: ${notif.triggeredBy.userName} (${notif.triggeredBy.userEmail})`);
        }
        console.log('');
      });
    } else {
      console.log('   ⚠️  No notifications found in database');
      console.log('   💡 This is why the notifications screen is empty!\n');
    }

    // 5. Check notification counts by user
    console.log('5️⃣ Notification Statistics by User...');
    const notificationStats = await Notification.aggregate([
      {
        $group: {
          _id: '$userId',
          total: { $sum: 1 },
          unread: { 
            $sum: { $cond: [{ $eq: ['$isRead', false] }, 1, 0] }
          }
        }
      },
      { $sort: { total: -1 } },
      { $limit: 10 }
    ]);

    if (notificationStats.length > 0) {
      console.log('   Notifications per user:');
      for (const stat of notificationStats) {
        const user = await User.findById(stat._id).select('name email');
        if (user) {
          console.log(`   • ${user.name}: ${stat.total} total, ${stat.unread} unread`);
        }
      }
    } else {
      console.log('   No notification statistics available');
    }
    console.log('');

    // 6. Check found pet reports
    console.log('6️⃣ Checking Found Pet Reports...');
    const FoundPetReport = mongoose.model('FoundPetReport');
    const reports = await FoundPetReport.find({}).sort({ createdAt: -1 }).limit(5);
    console.log(`   Found ${reports.length} found pet reports`);
    
    if (reports.length > 0) {
      console.log('   Recent reports:');
      reports.forEach((report, index) => {
        console.log(`   ${index + 1}. Pet ID: ${report.petId}`);
        console.log(`      Reporter ID: ${report.reporterId}`);
        console.log(`      Location: ${report.foundLocation}`);
        console.log(`      Status: ${report.status}`);
        console.log(`      Date: ${report.createdAt.toLocaleString()}`);
      });
    } else {
      console.log('   ⚠️  No found pet reports in database');
      console.log('   💡 You need to submit a found pet report to generate notifications!\n');
    }
    console.log('');

    // 7. Summary and Recommendations
    console.log('📊 DIAGNOSTIC SUMMARY\n');
    console.log('═══════════════════════════════════════════════════════════');
    
    if (users.length === 0) {
      console.log('❌ ISSUE: No users in database');
      console.log('   ACTION: Create user accounts in the app\n');
    } else {
      console.log(`✅ Found ${users.length} users`);
      const usersWithFCM = users.filter(u => u.fcmToken).length;
      console.log(`   • ${usersWithFCM} users have FCM tokens`);
      if (usersWithFCM === 0) {
        console.log('   ⚠️  WARNING: No users have FCM tokens (push notifications won\'t work)');
        console.log('   ACTION: Users need to login to the app to generate FCM tokens\n');
      }
    }

    if (pets.length === 0) {
      console.log('❌ ISSUE: No pets in database');
      console.log('   ACTION: Add pets through the app\n');
    } else {
      console.log(`✅ Found ${pets.length} pets`);
      const lostPets = pets.filter(p => p.isLost).length;
      console.log(`   • ${lostPets} pets marked as lost\n`);
    }

    if (reports.length === 0) {
      console.log('❌ ISSUE: No found pet reports');
      console.log('   ACTION: Submit a found pet report to trigger notifications');
      console.log('   Steps:');
      console.log('   1. User A: Mark a pet as lost');
      console.log('   2. User B: Report that pet as found');
      console.log('   3. User A: Will receive notification\n');
    } else {
      console.log(`✅ Found ${reports.length} found pet reports\n`);
    }

    if (notifications.length === 0) {
      console.log('❌ ISSUE: No notifications in database');
      console.log('   This is why the notifications screen is empty!');
      console.log('   ACTION: Follow the steps above to generate notifications\n');
    } else {
      console.log(`✅ Found ${notifications.length} notifications`);
      console.log(`   • ${notifications.filter(n => !n.isRead).length} unread`);
      console.log(`   • ${notifications.filter(n => n.sentSuccessfully).length} successfully sent\n`);
    }

    console.log('═══════════════════════════════════════════════════════════\n');

    // 8. Offer to create test data
    console.log('💡 NEXT STEPS:\n');
    console.log('To test the notification system:');
    console.log('1. Ensure backend server is running: node server.js');
    console.log('2. Run the Flutter app: flutter run');
    console.log('3. Create two user accounts (User A and User B)');
    console.log('4. User A: Add a pet and mark it as lost');
    console.log('5. User B: Report the pet as found');
    console.log('6. User A: Check notifications in Profile screen\n');

    console.log('📱 To check notifications API:');
    if (users.length > 0) {
      console.log(`   curl http://localhost:3000/api/notifications/user/${users[0]._id}`);
    } else {
      console.log('   curl http://localhost:3000/api/notifications/user/USER_ID');
    }
    console.log('');

  } catch (error) {
    console.error('❌ Error running diagnostics:', error);
  } finally {
    await mongoose.connection.close();
    console.log('🔌 Database connection closed');
  }
}

// Run diagnostics
runDiagnostics();
