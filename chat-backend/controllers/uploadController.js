const multer = require('multer');
const path = require('path');
const fs = require('fs');

// Ensure uploads folder exists automatically
const uploadDir = path.join(__dirname, '../uploads');
if (!fs.existsSync(uploadDir)) {
  fs.mkdirSync(uploadDir, { recursive: true });
  console.log('Uploads directory created successfully.');
}

// Multer storage engine configuration
const storage = multer.diskStorage({
  destination: function (req, file, cb) {
    cb(null, uploadDir);
  },
  filename: function (req, file, cb) {
    // Generates unique name: user_id + timestamp + random_number + ext
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1e9);
    const userId = req.user ? req.user._id : 'anonymous';
    cb(null, `file-${userId}-${uniqueSuffix}${path.extname(file.originalname)}`);
  },
});

// File validation filter based on type
const fileFilter = (req, file, cb) => {
  const allowedExtensions = /jpeg|jpg|png|gif|mp3|wav|m4a|ogg|3gp|pdf|doc|docx|xls|xlsx|txt|aac/;
  const allowedMimeTypes = [
    'image/jpeg', 'image/png', 'image/gif',
    'audio/mpeg', 'audio/mp3', 'audio/wav', 'audio/x-wav', 'audio/x-m4a', 'audio/ogg', 'audio/3gpp', 'audio/aac',
    'application/pdf', 'application/msword', 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'application/vnd.ms-excel', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'text/plain'
  ];

  const extName = allowedExtensions.test(path.extname(file.originalname).toLowerCase());
  const mimeType = allowedMimeTypes.includes(file.mimetype);

  if (extName && mimeType) {
    return cb(null, true);
  } else {
    cb(new Error('Unsupported file format! Only images, audio, and documents are allowed.'), false);
  }
};

// Multer instance
const upload = multer({
  storage: storage,
  fileFilter: fileFilter,
  limits: {
    fileSize: 20 * 1024 * 1024, // 20 MB max file size limit
  },
});

/**
 * Controller to handle file upload endpoint response
 * @route   POST /api/v1/upload/image
 * @route   POST /api/v1/upload/file
 * @route   POST /api/v1/upload/voice
 * @access  Private
 */
const uploadResponse = (req, res) => {
  if (!req.file) {
    return res.status(400).json({ success: false, error: 'No file uploaded' });
  }

  // Determine file type category
  let fileType = 'file';
  const mimetype = req.file.mimetype;
  if (mimetype.startsWith('image/')) {
    fileType = 'image';
  } else if (mimetype.startsWith('audio/') || mimetype === 'audio/3gpp' || mimetype === 'audio/aac') {
    fileType = 'voice';
  }

  // Construct accessible URL
  const serverUrl = `${req.protocol}://${req.get('host')}`;
  const fileUrl = `${serverUrl}/uploads/${req.file.filename}`;

  // Return flat object matching upload_service.dart expectations
  res.status(200).json({
    url: fileUrl,
    fileUrl: fileUrl,
    originalName: req.file.originalname,
    fileName: req.file.filename,
    mimetype: req.file.mimetype,
    fileSize: req.file.size,
    fileType: fileType, // image/voice/file
  });
};

/**
 * Controller to delete file
 * @route   DELETE /api/v1/upload
 * @access  Private
 */
const deleteFile = (req, res, next) => {
  const { fileUrl } = req.body;

  if (!fileUrl) {
    res.status(400);
    return next(new Error('fileUrl is required'));
  }

  try {
    const parts = fileUrl.split('/uploads/');
    if (parts.length < 2) {
      res.status(400);
      return next(new Error('Invalid fileUrl format'));
    }

    const fileName = parts[1];
    const filePath = path.join(uploadDir, fileName);

    if (fs.existsSync(filePath)) {
      fs.unlinkSync(filePath);
      res.status(200).json({ success: true, message: 'File deleted successfully' });
    } else {
      res.status(404).json({ success: false, message: 'File not found on disk' });
    }
  } catch (error) {
    next(error);
  }
};

module.exports = {
  upload,
  uploadResponse,
  deleteFile,
};
