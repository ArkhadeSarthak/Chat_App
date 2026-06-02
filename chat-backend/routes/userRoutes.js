const express = require('express');
const router = express.Router();
const {
  getUserProfile,
  updateProfile,
  searchUsers,
  getUserById,
  deleteAccount,
  blockUser,
  unblockUser,
  getBlockedUsers,
} = require('../controllers/userController');
const { protect } = require('../middleware/authMiddleware');

// Secure all user routes
router.use(protect);

router.get('/profile', getUserProfile);
router.put('/update', updateProfile);
router.get('/search', searchUsers);
router.delete('/account', deleteAccount);
router.get('/blocked', getBlockedUsers);

router.get('/:userId', getUserById);
router.post('/:userId/block', blockUser);
router.post('/:userId/unblock', unblockUser);

module.exports = router;
