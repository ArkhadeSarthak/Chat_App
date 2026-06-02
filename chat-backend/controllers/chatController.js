const Chat = require('../models/Chat');
const Message = require('../models/Message');
const User = require('../models/User');

// Helper to format a Chat document matching Flutter Model expectations
const formatChat = (chat, currentUserId) => {
  const chatObj = chat.toObject ? chat.toObject() : chat;
  
  // Format id
  chatObj.id = chatObj._id.toString();

  // Populate unreadCount for current user
  const unreadCountMap = chatObj.unreadCounts || {};
  chatObj.unreadCount = unreadCountMap[currentUserId.toString()] || 0;

  // Pin & Mute status
  const pinnedBy = chatObj.pinnedBy || [];
  chatObj.isPinned = pinnedBy.some(id => id.toString() === currentUserId.toString());
  
  const mutedBy = chatObj.mutedBy || [];
  chatObj.isMuted = mutedBy.some(id => id.toString() === currentUserId.toString());

  // Populate otherUser for direct chat
  if (chatObj.type === 'direct') {
    const otherParticipant = chatObj.participants.find(
      (p) => (p._id || p).toString() !== currentUserId.toString()
    );
    if (otherParticipant && typeof otherParticipant === 'object') {
      chatObj.otherUser = {
        id: otherParticipant._id ? otherParticipant._id.toString() : otherParticipant.id,
        name: otherParticipant.name,
        email: otherParticipant.email,
        phone: otherParticipant.phone,
        profilePicture: otherParticipant.profilePicture,
        status: otherParticipant.status,
        about: otherParticipant.about,
        isOnline: otherParticipant.isOnline,
        lastSeen: otherParticipant.lastSeen,
        createdAt: otherParticipant.createdAt,
        updatedAt: otherParticipant.updatedAt,
      };
    }
  }

  // Format lastMessage id
  if (chatObj.lastMessage) {
    chatObj.lastMessage.id = chatObj.lastMessage._id.toString();
  }

  // Map participant IDs array
  chatObj.participants = chatObj.participants.map((p) => (p._id || p).toString());

  return chatObj;
};

// Helper to format a Message document matching Flutter Model expectations
const formatMessage = (msg) => {
  const msgObj = msg.toObject ? msg.toObject() : msg;
  msgObj.id = msgObj._id.toString();
  return msgObj;
};

/**
 * @desc    Get all chats for the current user
 * @route   GET /api/v1/chats/list
 * @access  Private
 */
const getChats = async (req, res, next) => {
  try {
    const chats = await Chat.find({ participants: req.user._id })
      .populate('participants', '-password')
      .populate({
        path: 'lastMessage',
        populate: { path: 'senderId', select: 'name profilePicture' }
      })
      .sort({ updatedAt: -1 });

    const formattedChats = chats.map((chat) => formatChat(chat, req.user._id));
    res.status(200).json(formattedChats); // Unwrapped list of chats
  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Get chat by ID
 * @route   GET /api/v1/chats/:chatId
 * @access  Private
 */
const getChatById = async (req, res, next) => {
  try {
    const chat = await Chat.findOne({
      _id: req.params.chatId,
      participants: req.user._id,
    })
      .populate('participants', '-password')
      .populate('lastMessage');

    if (!chat) {
      res.status(404);
      throw new Error('Chat not found or access denied');
    }

    res.status(200).json(formatChat(chat, req.user._id));
  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Create a new direct or group chat
 * @route   POST /api/v1/chats
 * @access  Private
 */
const createChat = async (req, res, next) => {
  const { receiverId, type, name, participants } = req.body;
  const isGroup = type === 'group';

  try {
    if (!isGroup) {
      // Direct chat validation
      if (!receiverId) {
        res.status(400);
        throw new Error('Receiver ID is required for direct chats');
      }

      // Check if direct chat already exists
      const existingChat = await Chat.findOne({
        type: 'direct',
        participants: { $all: [req.user._id, receiverId] },
      })
        .populate('participants', '-password')
        .populate('lastMessage');

      if (existingChat) {
        return res.status(200).json(formatChat(existingChat, req.user._id));
      }

      // Create new direct chat
      const newChat = await Chat.create({
        type: 'direct',
        participants: [req.user._id, receiverId],
        unreadCounts: { [req.user._id.toString()]: 0, [receiverId.toString()]: 0 },
      });

      const populatedChat = await Chat.findById(newChat._id).populate('participants', '-password');
      return res.status(201).json(formatChat(populatedChat, req.user._id));
    } else {
      // Group chat validation
      if (!name) {
        res.status(400);
        throw new Error('Group name is required');
      }

      const allParticipants = participants || [];
      // Ensure current user is in participants
      if (!allParticipants.includes(req.user._id.toString())) {
        allParticipants.push(req.user._id.toString());
      }

      const unreadMap = {};
      allParticipants.forEach((p) => {
        unreadMap[p] = 0;
      });

      const newGroupChat = await Chat.create({
        type: 'group',
        name,
        participants: allParticipants,
        adminId: req.user._id,
        unreadCounts: unreadMap,
      });

      const populatedGroup = await Chat.findById(newGroupChat._id).populate('participants', '-password');
      return res.status(201).json(formatChat(populatedGroup, req.user._id));
    }
  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Get messages for a specific chat with pagination
 * @route   GET /api/v1/chats/messages
 * @access  Private
 */
const getMessages = async (req, res, next) => {
  const { chatId } = req.query;
  const page = parseInt(req.query.page, 10) || 1;
  const limit = parseInt(req.query.limit, 10) || 20;
  const skip = (page - 1) * limit;

  try {
    if (!chatId) {
      res.status(400);
      throw new Error('Chat ID is required');
    }

    // Verify user is participant
    const chat = await Chat.findOne({ _id: chatId, participants: req.user._id });
    if (!chat) {
      res.status(403);
      throw new Error('Not authorized to access this conversation');
    }

    const messages = await Message.find({ chatId })
      .sort({ createdAt: -1 })
      .skip(skip)
      .limit(limit);

    // Return messages chronologically (client expects oldest to newest)
    const reversedMessages = messages.reverse().map(formatMessage);
    res.status(200).json(reversedMessages); // Unwrapped list directly
  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Send a message in a chat
 * @route   POST /api/v1/chats/send
 * @access  Private
 */
const sendMessage = async (req, res, next) => {
  const { chatId, content, type, mediaUrl, fileName, fileSize, duration } = req.body;
  const senderId = req.user._id;

  try {
    if (!chatId) {
      res.status(400);
      throw new Error('Chat ID is required');
    }

    const chat = await Chat.findOne({ _id: chatId, participants: senderId });
    if (!chat) {
      res.status(403);
      throw new Error('Access denied to this chat');
    }

    // Create message in DB
    const newMessage = await Message.create({
      chatId,
      senderId,
      receiverId: chat.type === 'direct' ? chat.participants.find(p => p.toString() !== senderId.toString()) : undefined,
      type: type || 'text',
      content: content || '',
      mediaUrl: mediaUrl || '',
      fileName: fileName || '',
      fileSize: fileSize || 0,
      duration: duration || 0,
    });

    // Update lastMessage in Chat and increment unread counts for others
    chat.lastMessage = newMessage._id;
    
    // Increment unread count for every other participant
    chat.participants.forEach((pId) => {
      const pIdStr = pId.toString();
      if (pIdStr !== senderId.toString()) {
        const count = chat.unreadCounts.get(pIdStr) || 0;
        chat.unreadCounts.set(pIdStr, count + 1);
      }
    });

    await chat.save();

    const formattedMessage = formatMessage(newMessage);

    // Emit via Socket.io to all participant rooms
    if (req.io) {
      chat.participants.forEach((pId) => {
        req.io.to(pId.toString()).emit('receive_message', formattedMessage);
      });
    }

    res.status(201).json(formattedMessage);
  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Mark all messages in a chat as read
 * @route   POST /api/v1/chats/read
 * @access  Private
 */
const markAsRead = async (req, res, next) => {
  const { chatId, messageId } = req.body;
  const userId = req.user._id;

  try {
    if (!chatId) {
      res.status(400);
      throw new Error('Chat ID is required');
    }

    // Reset unread count for current user
    const chat = await Chat.findOne({ _id: chatId, participants: userId });
    if (!chat) {
      res.status(403);
      throw new Error('Access denied');
    }

    chat.unreadCounts.set(userId.toString(), 0);
    await chat.save();

    // Mark messages as read in DB
    const query = { chatId, senderId: { $ne: userId }, isRead: false };
    if (messageId) {
      query._id = messageId;
    }

    await Message.updateMany(query, { $set: { isRead: true } });

    // Emit read receipt through socket
    if (req.io) {
      chat.participants.forEach((pId) => {
        if (pId.toString() !== userId.toString()) {
          req.io.to(pId.toString()).emit('message_read', {
            chatId,
            readerId: userId,
            messageId,
          });
        }
      });
    }

    res.status(200).json({ success: true });
  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Delete message (soft delete)
 * @route   DELETE /api/v1/chats/messages/:messageId
 * @access  Private
 */
const deleteMessage = async (req, res, next) => {
  const messageId = req.params.messageId;
  const userId = req.user._id;

  try {
    const message = await Message.findById(messageId);
    if (!message) {
      res.status(404);
      throw new Error('Message not found');
    }

    if (message.senderId.toString() !== userId.toString()) {
      res.status(403);
      throw new Error('Unauthorized to delete this message');
    }

    message.content = 'This message was deleted';
    message.mediaUrl = '';
    message.fileName = '';
    message.fileSize = 0;
    message.duration = 0;
    await message.save();

    // Emit delete through socket
    const chat = await Chat.findById(message.chatId);
    if (chat && req.io) {
      chat.participants.forEach((pId) => {
        req.io.to(pId.toString()).emit('message_deleted', {
          id: messageId,
          chatId: message.chatId.toString(),
          deleted: true,
        });
      });
    }

    res.status(200).json({ success: true });
  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Create group chat helper
 * @route   POST /api/v1/chats/group
 * @access  Private
 */
const createGroupChat = async (req, res, next) => {
  req.body.type = 'group';
  return createChat(req, res, next);
};

/**
 * @desc    Add participants to group chat
 * @route   POST /api/v1/chats/:chatId/participants
 * @access  Private
 */
const addParticipants = async (req, res, next) => {
  const { participants } = req.body;
  const chatId = req.params.chatId;

  try {
    const chat = await Chat.findOne({ _id: chatId, participants: req.user._id, type: 'group' });
    if (!chat) {
      res.status(404);
      throw new Error('Group chat not found or access denied');
    }

    if (chat.adminId.toString() !== req.user._id.toString()) {
      res.status(403);
      throw new Error('Only the group admin can add participants');
    }

    participants.forEach((pId) => {
      if (!chat.participants.includes(pId)) {
        chat.participants.push(pId);
        chat.unreadCounts.set(pId.toString(), 0);
      }
    });

    await chat.save();
    const updated = await Chat.findById(chatId).populate('participants', '-password');
    res.status(200).json(formatChat(updated, req.user._id));
  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Remove participants from group chat
 * @route   DELETE /api/v1/chats/:chatId/participants
 * @access  Private
 */
const removeParticipants = async (req, res, next) => {
  const { participants } = req.body;
  const chatId = req.params.chatId;

  try {
    const chat = await Chat.findOne({ _id: chatId, participants: req.user._id, type: 'group' });
    if (!chat) {
      res.status(404);
      throw new Error('Group chat not found or access denied');
    }

    if (chat.adminId.toString() !== req.user._id.toString()) {
      res.status(403);
      throw new Error('Only the group admin can remove participants');
    }

    participants.forEach((pId) => {
      chat.participants = chat.participants.filter((p) => p.toString() !== pId.toString());
      chat.unreadCounts.delete(pId.toString());
    });

    await chat.save();
    const updated = await Chat.findById(chatId).populate('participants', '-password');
    res.status(200).json(formatChat(updated, req.user._id));
  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Leave group chat
 * @route   POST /api/v1/chats/:chatId/leave
 * @access  Private
 */
const leaveGroup = async (req, res, next) => {
  const chatId = req.params.chatId;
  const userId = req.user._id;

  try {
    const chat = await Chat.findOne({ _id: chatId, participants: userId, type: 'group' });
    if (!chat) {
      res.status(404);
      throw new Error('Group chat not found');
    }

    chat.participants = chat.participants.filter((p) => p.toString() !== userId.toString());
    chat.unreadCounts.delete(userId.toString());

    // If no participants left, delete chat
    if (chat.participants.length === 0) {
      await Chat.findByIdAndDelete(chatId);
      return res.status(200).json({ success: true, message: 'Group deleted since no members remain' });
    }

    // Reassign admin if admin is leaving
    if (chat.adminId.toString() === userId.toString()) {
      chat.adminId = chat.participants[0];
    }

    await chat.save();
    res.status(200).json({ success: true, message: 'Left group successfully' });
  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Update group information
 * @route   PUT /api/v1/chats/:chatId
 * @access  Private
 */
const updateGroupInfo = async (req, res, next) => {
  const chatId = req.params.chatId;
  const { name, profilePicture } = req.body;

  try {
    const chat = await Chat.findOne({ _id: chatId, participants: req.user._id, type: 'group' });
    if (!chat) {
      res.status(404);
      throw new Error('Group chat not found');
    }

    if (name) chat.name = name;
    if (profilePicture !== undefined) chat.profilePicture = profilePicture;

    await chat.save();
    const updated = await Chat.findById(chatId).populate('participants', '-password');
    res.status(200).json(formatChat(updated, req.user._id));
  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Pin chat
 * @route   POST /api/v1/chats/:chatId/pin
 * @access  Private
 */
const pinChat = async (req, res, next) => {
  try {
    await Chat.findByIdAndUpdate(req.params.chatId, {
      $addToSet: { pinnedBy: req.user._id },
    });
    res.status(200).json({ success: true });
  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Unpin chat
 * @route   POST /api/v1/chats/:chatId/unpin
 * @access  Private
 */
const unpinChat = async (req, res, next) => {
  try {
    await Chat.findByIdAndUpdate(req.params.chatId, {
      $pull: { pinnedBy: req.user._id },
    });
    res.status(200).json({ success: true });
  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Mute chat
 * @route   POST /api/v1/chats/:chatId/mute
 * @access  Private
 */
const muteChat = async (req, res, next) => {
  try {
    await Chat.findByIdAndUpdate(req.params.chatId, {
      $addToSet: { mutedBy: req.user._id },
    });
    res.status(200).json({ success: true });
  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Unmute chat
 * @route   POST /api/v1/chats/:chatId/unmute
 * @access  Private
 */
const unmuteChat = async (req, res, next) => {
  try {
    await Chat.findByIdAndUpdate(req.params.chatId, {
      $pull: { mutedBy: req.user._id },
    });
    res.status(200).json({ success: true });
  } catch (error) {
    next(error);
  }
};

module.exports = {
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
};
