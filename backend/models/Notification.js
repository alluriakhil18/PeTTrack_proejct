const mongoose = require('mongoose');

const notificationSchema = new mongoose.Schema({
  // User who receives the notification
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true,
    index: true
  },
  
  // Notification type
  type: {
    type: String,
    enum: ['pet_found', 'report_received', 'report_status_update', 'general'],
    required: true
  },
  
  // Notification content
  title: {
    type: String,
    required: true,
    trim: true
  },
  
  body: {
    type: String,
    required: true,
    trim: true
  },
  
  // Additional data
  data: {
    type: mongoose.Schema.Types.Mixed,
    default: {}
  },
  
  // Related entities
  reportId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'FoundPetReport'
  },
  
  petId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Pet'
  },
  
  // Information about who triggered the notification (e.g., reporter)
  triggeredBy: {
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User'
    },
    userName: String,
    userEmail: String,
    userPhone: String,
    userProfileImage: String
  },
  
  // Status
  isRead: {
    type: Boolean,
    default: false
  },
  
  // Whether the push notification was sent successfully
  sentSuccessfully: {
    type: Boolean,
    default: false
  },
  
  // FCM message ID
  fcmMessageId: String,
  
  // Error message if sending failed
  errorMessage: String,
  
  // Timestamps
  createdAt: {
    type: Date,
    default: Date.now,
    index: true
  },
  
  readAt: {
    type: Date
  }
}, {
  timestamps: true
});

// Compound index for efficient queries
notificationSchema.index({ userId: 1, createdAt: -1 });
notificationSchema.index({ userId: 1, isRead: 1, createdAt: -1 });

// Static method to get unread count for a user
notificationSchema.statics.getUnreadCount = function(userId) {
  return this.countDocuments({ userId, isRead: false });
};

// Static method to get recent notifications for a user
notificationSchema.statics.getRecentNotifications = function(userId, limit = 50) {
  return this.find({ userId })
    .populate('triggeredBy.userId', 'name email phone profileImage')
    .populate('petId', 'petName petType profileImage')
    .populate('reportId', 'foundLocation contactInfo status')
    .sort({ createdAt: -1 })
    .limit(limit);
};

// Static method to mark all as read
notificationSchema.statics.markAllAsRead = function(userId) {
  return this.updateMany(
    { userId, isRead: false },
    { isRead: true, readAt: new Date() }
  );
};

// Instance method to mark as read
notificationSchema.methods.markAsRead = function() {
  this.isRead = true;
  this.readAt = new Date();
  return this.save();
};

// Instance method to format for API response
notificationSchema.methods.toAPIResponse = function() {
  return {
    _id: this._id,
    type: this.type,
    title: this.title,
    body: this.body,
    data: this.data,
    reportId: this.reportId,
    petId: this.petId,
    triggeredBy: this.triggeredBy,
    isRead: this.isRead,
    sentSuccessfully: this.sentSuccessfully,
    createdAt: this.createdAt,
    readAt: this.readAt
  };
};

module.exports = mongoose.model('Notification', notificationSchema);
