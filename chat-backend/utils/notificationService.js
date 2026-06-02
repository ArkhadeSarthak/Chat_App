/**
 * Notification Service
 * 
 * Simulated service for triggering push notifications to mobile devices.
 * In a real production system, you would integrate Firebase Cloud Messaging (FCM).
 * 
 * HOW TO INTEGRATE FIREBASE CLOUD MESSAGING (FCM) LATER:
 * 
 * 1. Install firebase-admin SDK:
 *    npm install firebase-admin
 * 
 * 2. Download your Service Account JSON credentials from the Firebase Console:
 *    Project Settings -> Service Accounts -> Generate New Private Key
 * 
 * 3. Initialize the SDK in your backend:
 *    ```javascript
 *    const admin = require('firebase-admin');
 *    const serviceAccount = require('../config/firebase-service-account.json');
 *    
 *    admin.initializeApp({
 *      credential: admin.credential.cert(serviceAccount)
 *    });
 *    ```
 * 
 * 4. Store user device registration tokens (FCM tokens) in the User model in MongoDB.
 * 
 * 5. Send message notifications:
 *    ```javascript
 *    const message = {
 *      notification: {
 *        title: 'New Message from ' + senderName,
 *        body: textContent || 'Sent a media file',
 *      },
 *      data: {
 *        senderId: senderId,
 *        type: 'chat'
 *      },
 *      token: recipientFcmToken
 *    };
 *    
 *    admin.messaging().send(message)
 *      .then((response) => console.log('Successfully sent message:', response))
 *      .catch((error) => console.log('Error sending message:', error));
 *    ```
 */

/**
 * Simulates sending a push notification to a receiver
 * @param {Object} sender - Sender user object
 * @param {Object} receiver - Receiver user object
 * @param {Object} messageObj - Message model instance containing text/media info
 */
const sendPushNotification = async (sender, receiver, messageObj) => {
  try {
    // In production, fetch the receiver's FCM token from DB (e.g. receiver.fcmToken)
    // Here we simulate the process
    console.log(`[PushNotification] Dispatching notification...`);
    console.log(`- From: ${sender.username} (ID: ${sender._id})`);
    console.log(`- To: ${receiver.username} (ID: ${receiver._id})`);
    console.log(`- Title: New Message from ${sender.username}`);
    
    let body = '';
    if (messageObj.messageType === 'text') {
      body = messageObj.message.length > 50 
        ? messageObj.message.substring(0, 50) + '...' 
        : messageObj.message;
    } else {
      body = `Sent a ${messageObj.messageType}`;
    }
    
    console.log(`- Body: ${body}`);
    console.log(`[PushNotification] Successfully simulated send to ${receiver.username}`);
    
    return true;
  } catch (error) {
    console.error(`Failed to send push notification: ${error.message}`);
    return false;
  }
};

module.exports = { sendPushNotification };
