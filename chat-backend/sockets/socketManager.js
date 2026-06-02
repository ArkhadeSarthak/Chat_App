const jwt = require('jsonwebtoken');
const User = require('../models/User');
const Chat = require('../models/Chat');
const Message = require('../models/Message');
const { sendPushNotification } = require('../utils/notificationService');

// Map to track active user socket connections: userId -> Set of socketIds
const activeConnections = new Map();

/**
 * Initializes and manages Socket.IO connections and events
 * @param {Object} io - Socket.io Server instance
 */
const socketManager = (io) => {
  // Middleware: Authenticate incoming socket connections using JWT
  io.use(async (socket, next) => {
    try {
      // Token can be passed in auth object or query params
      const token = socket.handshake.auth.token || socket.handshake.query.token;

      if (!token) {
        return next(new Error('Authentication failed: Token not provided'));
      }

      // Verify token
      const decoded = jwt.verify(token, process.env.JWT_SECRET || 'mysupersecretkey12345!@#');

      // Fetch user from DB
      const user = await User.findById(decoded.id).select('-password');
      if (!user) {
        return next(new Error('Authentication failed: User not found'));
      }

      // Attach user details to socket object
      socket.user = user;
      next();
    } catch (error) {
      console.error(`Socket authentication error: ${error.message}`);
      next(new Error('Authentication failed: Invalid or expired token'));
    }
  });

  // Connection Handler
  io.on('connection', async (socket) => {
    const user = socket.user;
    const userId = user._id.toString();

    console.log(`[Socket] User Connected: ${user.name} (Socket ID: ${socket.id})`);

    // 1. Add connection to active mapping
    if (!activeConnections.has(userId)) {
      activeConnections.set(userId, new Set());
    }
    activeConnections.get(userId).add(socket.id);

    // 2. Join a personal room named after the User ID
    socket.join(userId);

    // 3. Mark user online, broadcast to all
    if (activeConnections.get(userId).size === 1) {
      try {
        await User.findByIdAndUpdate(userId, {
          isOnline: true,
          lastSeen: new Date(),
        });
        
        // Broadcast user_online event (expected by Flutter Client)
        socket.broadcast.emit('user_online', {
          userId: userId,
        });

        // Also broadcast legacy/generic status
        socket.broadcast.emit('user_status', {
          userId: userId,
          isOnline: true,
        });

        console.log(`[Socket] User ${user.name} is now ONLINE.`);
      } catch (error) {
        console.error(`Error updating online status for ${userId}: ${error.message}`);
      }
    }

    // --- EVENT LISTENERS ---

    // 4. Join a chat room
    socket.on('join_room', (data) => {
      const { chatId } = data;
      if (chatId) {
        socket.join(chatId);
        console.log(`[Socket] Socket ${socket.id} joined chat room: ${chatId}`);
      }
    });

    // 5. Leave a chat room
    socket.on('leave_room', (data) => {
      const { chatId } = data;
      if (chatId) {
        socket.leave(chatId);
        console.log(`[Socket] Socket ${socket.id} left chat room: ${chatId}`);
      }
    });

    // 6. Typing started indicator
    socket.on('typing_start', (data) => {
      const { chatId } = data;
      if (chatId) {
        socket.to(chatId).emit('typing_start', {
          chatId,
          userId: userId,
          userName: user.name,
          isTyping: true,
          timestamp: new Date().toISOString(),
        });
      }
    });

    // 7. Typing stopped indicator
    socket.on('typing_stop', (data) => {
      const { chatId } = data;
      if (chatId) {
        socket.to(chatId).emit('typing_stop', {
          chatId,
          userId: userId,
          userName: user.name,
          isTyping: false,
          timestamp: new Date().toISOString(),
        });
      }
    });

    // 8. Message read event
    socket.on('message_read', async (data) => {
      const { chatId, messageId } = data;
      if (!chatId) return;

      try {
        // Reset unread count for current user
        const chat = await Chat.findOne({ _id: chatId, participants: userId });
        if (chat) {
          chat.unreadCounts.set(userId, 0);
          await chat.save();
        }

        // Mark messages as read in database
        const query = { chatId, senderId: { $ne: userId }, isRead: false };
        if (messageId) {
          query._id = messageId;
        }
        await Message.updateMany(query, { $set: { isRead: true } });

        // Broadcast to chat room
        socket.to(chatId).emit('message_read', {
          chatId,
          readerId: userId,
          messageId,
        });
      } catch (error) {
        console.error(`Socket message_read error: ${error.message}`);
      }
    });

    // 9. Send message event (processes and broadcast message)
    socket.on('send_message', async (messageData, callback) => {
      try {
        const { chatId, content, type, mediaUrl, fileName, fileSize, duration } = messageData;

        if (!chatId) {
          if (callback) callback({ success: false, error: 'chatId is required' });
          return;
        }

        const chat = await Chat.findOne({ _id: chatId, participants: userId });
        if (!chat) {
          if (callback) callback({ success: false, error: 'Chat not found or access denied' });
          return;
        }

        const receiverId = chat.type === 'direct' 
          ? chat.participants.find(p => p.toString() !== userId) 
          : undefined;

        // Create message in database
        const newMessage = await Message.create({
          chatId,
          senderId: userId,
          receiverId,
          type: type || 'text',
          content: content || '',
          mediaUrl: mediaUrl || '',
          fileName: fileName || '',
          fileSize: fileSize || 0,
          duration: duration || 0,
        });

        // Update Chat metadata
        chat.lastMessage = newMessage._id;
        chat.participants.forEach((pId) => {
          const pIdStr = pId.toString();
          if (pIdStr !== userId) {
            const count = chat.unreadCounts.get(pIdStr) || 0;
            chat.unreadCounts.set(pIdStr, count + 1);
          }
        });
        await chat.save();

        const formattedMessage = {
          id: newMessage._id.toString(),
          chatId: newMessage.chatId.toString(),
          senderId: newMessage.senderId.toString(),
          receiverId: newMessage.receiverId ? newMessage.receiverId.toString() : '',
          type: newMessage.type,
          content: newMessage.content,
          mediaUrl: newMessage.mediaUrl,
          fileName: newMessage.fileName,
          fileSize: newMessage.fileSize,
          duration: newMessage.duration,
          isRead: newMessage.isRead,
          isDelivered: newMessage.isDelivered,
          createdAt: newMessage.createdAt.toISOString(),
          updatedAt: newMessage.updatedAt ? newMessage.updatedAt.toISOString() : null,
          status: 'sent',
        };

        // Broadcast to the chat room (handles readers in focus)
        io.to(chatId).emit('receive_message', formattedMessage);

        // Also broadcast directly to participants' individual user rooms
        // This ensures they receive notifications/syncs if on dashboard or in other chats
        chat.participants.forEach((pId) => {
          const pIdStr = pId.toString();
          if (pIdStr !== userId) {
            io.to(pIdStr).emit('receive_message', formattedMessage);
          }
        });

        // Trigger push notification (mock)
        if (receiverId) {
          const receiverUser = await User.findById(receiverId);
          if (receiverUser) {
            sendPushNotification(user, receiverUser, formattedMessage);
          }
        }

        if (callback) {
          callback({
            success: true,
            data: formattedMessage,
          });
        }
      } catch (error) {
        console.error(`Socket send_message error: ${error.message}`);
        if (callback) callback({ success: false, error: error.message });
      }
    });

    // 10. Connection disconnection handler
    socket.on('disconnect', async () => {
      console.log(`[Socket] Socket Disconnected: ${socket.id} (User: ${user.name})`);

      // Remove from active connection mappings
      if (activeConnections.has(userId)) {
        const userConnections = activeConnections.get(userId);
        userConnections.delete(socket.id);

        // Update to offline in DB if no socket connections remain
        if (userConnections.size === 0) {
          activeConnections.delete(userId);
          const offlineTime = new Date();

          try {
            await User.findByIdAndUpdate(userId, {
              isOnline: false,
              lastSeen: offlineTime,
            });

            // Broadcast user_offline event (expected by Flutter Client)
            socket.broadcast.emit('user_offline', {
              userId: userId,
              lastSeen: offlineTime.toISOString(),
            });

            // Also emit legacy user status updates
            socket.broadcast.emit('user_status', {
              userId: userId,
              isOnline: false,
              lastSeen: offlineTime,
            });

            console.log(`[Socket] User ${user.name} is now OFFLINE.`);
          } catch (error) {
            console.error(`Error updating offline status for ${userId}: ${error.message}`);
          }
        }
      }
    });
  });
};

module.exports = socketManager;
