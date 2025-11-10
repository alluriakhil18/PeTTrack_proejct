const express = require('express');
const router = express.Router();
const mongoose = require('mongoose');
const multer = require('multer');
const { firebaseStorage } = require('../config/firebase');
const { upload } = require('../utils/middleware');
const notificationService = require('../services/notificationService');

// Create a schema for found pet reports
const foundPetReportSchema = new mongoose.Schema({
  petId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Pet',
    required: true
  },
  reporterId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  foundLocation: {
    type: String,
    required: true,
    trim: true
  },
  contactInfo: {
    type: String,
    required: true,
    trim: true
  },
  additionalNotes: {
    type: String,
    trim: true
  },
  photoUrls: [{
    type: String
  }],
  reportDate: {
    type: Date,
    default: Date.now
  },
  status: {
    type: String,
    enum: ['pending', 'contacted', 'resolved'],
    default: 'pending'
  }
}, {
  timestamps: true
});

// Create model if it doesn't exist
const FoundPetReport = mongoose.models.FoundPetReport || mongoose.model('FoundPetReport', foundPetReportSchema);

// @route   POST /api/found-pets/upload-photos
// @desc    Upload photos for found pet reports
// @access  Public
router.post('/upload-photos', upload.single('photos'), (err, req, res, next) => {
  if (err instanceof multer.MulterError) {
    console.error('Multer error:', err);
    return res.status(400).json({
      success: false,
      message: 'File upload error',
      error: err.message
    });
  } else if (err) {
    console.error('Upload error:', err);
    return res.status(400).json({
      success: false,
      message: err.message,
      error: 'Only image files are allowed!'
    });
  }
  next();
}, async (req, res) => {
  try {
    console.log('Upload found pet photo request received');
    console.log('File received:', req.file ? 'Yes' : 'No');
    
    if (!req.file) {
      return res.status(400).json({
        success: false,
        message: 'No photo uploaded'
      });
    }

    try {
      console.log('Uploading found pet photo to Firebase Storage...');
      // Upload photo to Firebase
      const imageUrl = await firebaseStorage.uploadFile(req.file, 'found-pets');
      
      console.log('Found pet photo uploaded successfully:', imageUrl);
      
      res.json({
        success: true,
        message: 'Photo uploaded successfully to Firebase Storage',
        photoUrl: imageUrl
      });
    } catch (uploadError) {
      console.error('Firebase upload error:', uploadError);
      return res.status(500).json({
        success: false,
        message: 'Error uploading photo to Firebase Storage',
        error: uploadError.message
      });
    }

  } catch (error) {
    console.error('Error uploading found pet photo:', error);
    res.status(500).json({
      success: false,
      message: 'Error uploading photo',
      error: error.message
    });
  }
});

// @route   POST /api/found-pets/report
// @desc    Submit a found pet report
// @access  Public
router.post('/report', async (req, res) => {
  try {
    console.log('Found pet report submission received:', req.body);
    
    const {
      petId,
      reporterId,
      foundLocation,
      contactInfo,
      additionalNotes,
      photoUrls,
      reportDate
    } = req.body;

    // Validate required fields
    if (!petId || !reporterId || !foundLocation || !contactInfo) {
      return res.status(400).json({
        success: false,
        message: 'Missing required fields: petId, reporterId, foundLocation, and contactInfo are required'
      });
    }

    // Validate MongoDB ObjectIds
    if (!mongoose.Types.ObjectId.isValid(petId)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid pet ID format'
      });
    }

    if (!mongoose.Types.ObjectId.isValid(reporterId)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid reporter ID format'
      });
    }

    // Create found pet report
    const report = new FoundPetReport({
      petId,
      reporterId,
      foundLocation,
      contactInfo,
      additionalNotes: additionalNotes || '',
      photoUrls: photoUrls || [],
      reportDate: reportDate || new Date()
    });

    await report.save();

    console.log('Found pet report created successfully:', report._id);

    // Send notification to the pet owner
    try {
      // Get the Pet model
      const Pet = mongoose.model('Pet');
      const User = mongoose.model('User');
      
      // Find the pet and populate owner information
      const pet = await Pet.findById(petId).populate('ownerId');
      
      if (pet && pet.ownerId) {
        const owner = pet.ownerId;
        
        // Get reporter information
        const reporter = await User.findById(reporterId);
        
        // Check if owner has notifications enabled and has FCM token
        if (owner.notifications && owner.notifications.push) {
          console.log('Sending notification to pet owner:', owner.email);
          
          // Send notification with complete reporter information
          await notificationService.notifyPetFound(
            {
              userId: owner._id.toString(),
              fcmToken: owner.fcmToken,
              name: owner.name
            },
            {
              petId: pet._id.toString(),
              petName: pet.petName,
              petType: pet.petType
            },
            {
              reportId: report._id.toString(),
              foundLocation: foundLocation
            },
            reporter ? {
              userId: reporter._id.toString(),
              name: reporter.name,
              email: reporter.email,
              phone: reporter.phone,
              profileImage: reporter.profileImage
            } : {}
          );
          
          console.log('✅ Notification sent to owner successfully');
        } else {
          console.log('⚠️ Owner notifications disabled or FCM token not available');
        }
        
        // Send confirmation notification to reporter if they have FCM token
        if (reporter && reporter.fcmToken) {
          await notificationService.notifyReportReceived(
            reporter.fcmToken,
            pet.petName
          );
          console.log('✅ Confirmation sent to reporter');
        }
      } else {
        console.log('⚠️ Pet or owner not found for notification');
      }
    } catch (notificationError) {
      // Log error but don't fail the request
      console.error('❌ Error sending notification:', notificationError);
    }

    res.status(201).json({
      success: true,
      message: 'Found pet report submitted successfully',
      data: report
    });

  } catch (error) {
    console.error('Error submitting found pet report:', error);
    res.status(500).json({
      success: false,
      message: 'Error submitting found pet report',
      error: error.message
    });
  }
});

// @route   GET /api/found-pets/pet/:petId
// @desc    Get all reports for a specific pet
// @access  Public
router.get('/pet/:petId', async (req, res) => {
  try {
    const { petId } = req.params;

    if (!mongoose.Types.ObjectId.isValid(petId)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid pet ID format'
      });
    }

    const reports = await FoundPetReport.find({ petId })
      .populate('reporterId', 'name email phone')
      .populate('petId', 'petName petType breed')
      .sort({ reportDate: -1 });

    res.json({
      success: true,
      data: reports,
      count: reports.length
    });

  } catch (error) {
    console.error('Error fetching found pet reports:', error);
    res.status(500).json({
      success: false,
      message: 'Error fetching found pet reports',
      error: error.message
    });
  }
});

// @route   GET /api/found-pets/reporter/:reporterId
// @desc    Get all reports submitted by a specific reporter
// @access  Public
router.get('/reporter/:reporterId', async (req, res) => {
  try {
    const { reporterId } = req.params;

    if (!mongoose.Types.ObjectId.isValid(reporterId)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid reporter ID format'
      });
    }

    const reports = await FoundPetReport.find({ reporterId })
      .populate('petId', 'petName petType breed profileImage')
      .sort({ reportDate: -1 });

    res.json({
      success: true,
      data: reports,
      count: reports.length
    });

  } catch (error) {
    console.error('Error fetching reporter\'s reports:', error);
    res.status(500).json({
      success: false,
      message: 'Error fetching reporter\'s reports',
      error: error.message
    });
  }
});

// @route   PUT /api/found-pets/:id/status
// @desc    Update report status (pending, contacted, resolved)
// @access  Public (should be restricted to pet owner or admin)
router.put('/:id/status', async (req, res) => {
  try {
    const { id } = req.params;
    const { status } = req.body;

    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid report ID format'
      });
    }

    if (!['pending', 'contacted', 'resolved'].includes(status)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid status. Must be: pending, contacted, or resolved'
      });
    }

    const report = await FoundPetReport.findByIdAndUpdate(
      id,
      { status },
      { new: true }
    ).populate('reporterId', 'name email phone')
     .populate('petId', 'petName petType breed');

    if (!report) {
      return res.status(404).json({
        success: false,
        message: 'Report not found'
      });
    }

    res.json({
      success: true,
      message: 'Report status updated successfully',
      data: report
    });

  } catch (error) {
    console.error('Error updating report status:', error);
    res.status(500).json({
      success: false,
      message: 'Error updating report status',
      error: error.message
    });
  }
});

module.exports = router;

