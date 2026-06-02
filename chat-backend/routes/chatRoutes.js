const express = require('express');
const router = express.Router();
const {
  getChats,
  getChatById,
  createChat,
  getMessages,
  sendMessage,
  markAsRead,
  deleteMessage,
  createGroupChat,
  addParticipants,
  removeParticipants,
  leaveGroup,
  updateGroupInfo,
  pinChat,
  unpinChat,
  muteChat,
  unmuteChat,
} = require('../controllers/chatController');
const { protect } = require('../middleware/authMiddleware');

// Protect all chat endpoints
router.use(protect);

router.get('/list', getChats);
router.post('/', createChat);
router.post('/group', createGroupChat);
router.get('/messages', getMessages);
router.post('/send', sendMessage);
router.post('/read', markAsRead);
router.delete('/messages/:messageId', deleteMessage);

router.get('/:chatId', getChatById);
router.put('/:chatId', updateGroupInfo);
router.post('/:chatId/participants', addParticipants);
router.delete('/:chatId/participants', removeParticipants);
router.post('/:chatId/leave', leaveGroup);

router.post('/:chatId/pin', pinChat);
router.post('/:chatId/unpin', unpinChat);
router.post('/:chatId/mute', muteChat);
router.post('/:chatId/unmute', unmuteChat);

module.exports = router;
