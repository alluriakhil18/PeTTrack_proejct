const admin = require('firebase-admin');
const Notification = require('../models/Notification');

class NotificationService {
  /**
   * Send push notification to a specific user
   * @param {String} fcmToken - User's FCM device token
   * @param {Object} notification - Notification data
   * @param {String} notification.title - Notification title
   * @param {String} notification.body - Notification body
   * @param {Object} data - Additional data to send with notification
   * @returns {Promise<String>} - Message ID
   */
  async sendPushNotification(fcmToken, notification, data = {}) {
    try {
      if (!fcmToken) {
        throw new Error('FCM token is required');
      }

      const message = {
        token: fcmToken,
        notification: {
          title: notification.title,
          body: notification.body,
        },
        data: data,
        android: {
          priority: 'high',
          notification: {
            sound: 'default',
            channelId: 'pettrack_notifications',
            priority: 'high',
          }
        },
        apns: {
          payload: {
            aps: {
              sound: 'default',
              badge: 1,
            }
          }
        }
      };

      const response = await admin.messaging().send(message);
      console.log('✅ Notification sent successfully:', response);
      return response;
    } catch (error) {
      console.error('❌ Error sending notification:', error);
      throw error;
    }
  }

  /**
   * Send notification to multiple users
   * @param {Array<String>} fcmTokens - Array of FCM tokens
   * @param {Object} notification - Notification data
   * @param {Object} data - Additional data
   * @returns {Promise<Object>} - Batch response
   */
  async sendMulticastNotification(fcmTokens, notification, data = {}) {
    try {
      if (!fcmTokens || fcmTokens.length === 0) {
        throw new Error('At least one FCM token is required');
      }

      // Filter out invalid tokens
      const validTokens = fcmTokens.filter(token => token && token.length > 0);

      if (validTokens.length === 0) {
        throw new Error('No valid FCM tokens provided');
      }

      const message = {
        tokens: validTokens,
        notification: {
          title: notification.title,
          body: notification.body,
        },
        data: data,
        android: {
          priority: 'high',
          notification: {
            sound: 'default',
            channelId: 'pettrack_notifications',
            priority: 'high',
          }
        },
        apns: {
          payload: {
            aps: {
              sound: 'default',
              badge: 1,
            }
          }
        }
      };

      const response = await admin.messaging().sendEachForMulticast(message);
      console.log('✅ Multicast notification sent:', {
        successCount: response.successCount,
        failureCount: response.failureCount,
      });
      
      return response;
    } catch (error) {
      console.error('❌ Error sending multicast notification:', error);
      throw error;
    }
  }

  /**
   * Notify pet owner that their lost pet may have been found
   * @param {Object} ownerData - Owner information
   * @param {String} ownerData.userId - Owner's user ID
   * @param {String} ownerData.fcmToken - Owner's FCM token
   * @param {String} ownerData.name - Owner's name
   * @param {Object} petData - Pet information
   * @param {String} petData.petId - Pet's ID
   * @param {String} petData.petName - Pet's name
   * @param {String} petData.petType - Pet's type
   * @param {Object} reportData - Report information
   * @param {String} reportData.reportId - Report ID
   * @param {String} reportData.foundLocation - Location where pet was found
   * @param {Object} reporterData - Reporter information
   * @param {String} reporterData.userId - Reporter's user ID
   * @param {String} reporterData.name - Reporter's name
   * @param {String} reporterData.email - Reporter's email
   * @param {String} reporterData.phone - Reporter's phone
   * @param {String} reporterData.profileImage - Reporter's profile image
   * @returns {Promise<String>} - Message ID
   */
  async notifyPetFound(ownerData, petData, reportData, reporterData = {}) {
    let fcmMessageId = null;
    let sentSuccessfully = false;
    let errorMessage = null;

    try {
      // Prepare notification content
      const notification = {
        title: '🐾 Your Pet May Have Been Found!',
        body: `Great news! ${reporterData.name || 'Someone'} reported finding ${petData.petName} near ${reportData.foundLocation}. Tap to view details and contact information.`
      };

      const data = {
        type: 'pet_found',
        reportId: reportData.reportId,
        petId: petData.petId || '',
        petName: petData.petName,
        petType: petData.petType,
        foundLocation: reportData.foundLocation,
        reporterName: reporterData.name || 'Someone',
        reporterEmail: reporterData.email || '',
        reporterPhone: reporterData.phone || '',
        timestamp: new Date().toISOString()
      };

      // Send push notification if FCM token exists
      if (ownerData.fcmToken) {
        try {
          fcmMessageId = await this.sendPushNotification(ownerData.fcmToken, notification, data);
          sentSuccessfully = true;
          console.log('✅ Push notification sent successfully');
        } catch (pushError) {
          errorMessage = pushError.message;
          console.error('❌ Error sending push notification:', pushError);
        }
      } else {
        console.log('⚠️ Owner does not have FCM token, skipping push notification');
      }

      // Save notification to database (regardless of push notification success)
      const notificationDoc = new Notification({
        userId: ownerData.userId,
        type: 'pet_found',
        title: notification.title,
        body: notification.body,
        data: data,
        reportId: reportData.reportId,
        petId: petData.petId,
        triggeredBy: {
          userId: reporterData.userId,
          userName: reporterData.name,
          userEmail: reporterData.email,
          userPhone: reporterData.phone,
          userProfileImage: reporterData.profileImage
        },
        sentSuccessfully: sentSuccessfully,
        fcmMessageId: fcmMessageId,
        errorMessage: errorMessage
      });

      await notificationDoc.save();
      console.log('✅ Notification saved to database:', notificationDoc._id);

      return fcmMessageId;
    } catch (error) {
      console.error('❌ Error in notifyPetFound:', error);
      throw error;
    }
  }

  /**
   * Notify reporter that their report was received
   * @param {String} fcmToken - Reporter's FCM token
   * @param {String} petName - Pet name
   * @returns {Promise<String>} - Message ID
   */
  async notifyReportReceived(fcmToken, petName) {
    try {
      if (!fcmToken) {
        console.log('⚠️ Reporter does not have FCM token, skipping notification');
        return null;
      }

      const notification = {
        title: '✅ Report Submitted',
        body: `Thank you for reporting ${petName}! The owner has been notified.`
      };

      const data = {
        type: 'report_received',
        petName: petName,
        timestamp: new Date().toISOString()
      };

      return await this.sendPushNotification(fcmToken, notification, data);
    } catch (error) {
      console.error('❌ Error notifying reporter:', error);
      throw error;
    }
  }

  /**
   * Notify owner when report status is updated
   * @param {String} fcmToken - Owner's FCM token
   * @param {String} petName - Pet name
   * @param {String} status - New status
   * @returns {Promise<String>} - Message ID
   */
  async notifyReportStatusUpdate(fcmToken, petName, status) {
    try {
      if (!fcmToken) {
        console.log('⚠️ User does not have FCM token, skipping notification');
        return null;
      }

      let statusMessage;
      switch (status) {
        case 'contacted':
          statusMessage = 'The reporter has been contacted';
          break;
        case 'resolved':
          statusMessage = 'The case has been resolved';
          break;
        default:
          statusMessage = `Status updated to ${status}`;
      }

      const notification = {
        title: `📋 Report Update - ${petName}`,
        body: statusMessage
      };

      const data = {
        type: 'report_status_update',
        petName: petName,
        status: status,
        timestamp: new Date().toISOString()
      };

      return await this.sendPushNotification(fcmToken, notification, data);
    } catch (error) {
      console.error('❌ Error notifying status update:', error);
      throw error;
    }
  }
}

module.exports = new NotificationService();
