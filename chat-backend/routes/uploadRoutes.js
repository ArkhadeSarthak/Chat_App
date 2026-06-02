const express = require('express');
const router = express.Router();
const { upload, uploadResponse, deleteFile } = require('../controllers/uploadController');
const { protect } = require('../middleware/authMiddleware');

// Protect all routes
router.use(protect);

router.post('/image', upload.single('file'), uploadResponse);
router.post('/file', upload.single('file'), uploadResponse);
router.post('/voice', upload.single('file'), uploadResponse);
router.delete('/', deleteFile);

module.exports = router;
