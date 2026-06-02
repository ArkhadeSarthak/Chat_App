const User = require('../models/User');

/**
 * @desc    Get current user profile
 * @route   GET /api/v1/users/profile
 * @access  Private
 */
const getUserProfile = async (req, res, next) => {
  try {
    const user = await User.findById(req.user._id);
    if (!user) {
      res.status(404);
      throw new Error('User not found');
    }
    res.status(200).json(user); // Unwrapped root object
  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Update user profile
 * @route   PUT /api/v1/users/update
 * @access  Private
 */
const updateProfile = async (req, res, next) => {
  const { name, phone, about, status, profilePicture } = req.body;

  try {
    const user = await User.findById(req.user._id);
    if (!user) {
      res.status(404);
      throw new Error('User not found');
    }

    if (name) user.name = name;
    if (phone !== undefined) user.phone = phone;
    if (about !== undefined) user.about = about;
    if (status !== undefined) user.status = status;
    if (profilePicture !== undefined) user.profilePicture = profilePicture;

    const updatedUser = await user.save();
    res.status(200).json(updatedUser); // Unwrapped root object
  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Search users by name or email
 * @route   GET /api/v1/users/search
 * @access  Private
 */
const searchUsers = async (req, res, next) => {
  const query = req.query.query || '';
  const limit = parseInt(req.query.limit, 10) || 20;

  try {
    // Find matching users excluding current user
    const users = await User.find({
      _id: { $ne: req.user._id },
      $or: [
        { name: { $regex: query, $options: 'i' } },
        { email: { $regex: query, $options: 'i' } },
      ],
    })
      .select('-password')
      .limit(limit);

    res.status(200).json(users); // Unwrapped array
  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Get user by ID
 * @route   GET /api/v1/users/:userId
 * @access  Private
 */
const getUserById = async (req, res, next) => {
  try {
    const user = await User.findById(req.params.userId).select('-password');
    if (!user) {
      res.status(404);
      throw new Error('User not found');
    }
    res.status(200).json(user); // Unwrapped root object
  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Delete user account
 * @route   DELETE /api/v1/users/account
 * @access  Private
 */
const deleteAccount = async (req, res, next) => {
  try {
    await User.findByIdAndDelete(req.user._id);
    res.status(200).json({ success: true, message: 'Account deleted successfully' });
  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Block user
 * @route   POST /api/v1/users/:userId/block
 * @access  Private
 */
const blockUser = async (req, res, next) => {
  try {
    const userToBlock = await User.findById(req.params.userId);
    if (!userToBlock) {
      res.status(404);
      throw new Error('User not found');
    }

    await User.findByIdAndUpdate(req.user._id, {
      $addToSet: { blockedUsers: req.params.userId },
    });

    res.status(200).json({ success: true, message: 'User blocked successfully' });
  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Unblock user
 * @route   POST /api/v1/users/:userId/unblock
 * @access  Private
 */
const unblockUser = async (req, res, next) => {
  try {
    await User.findByIdAndUpdate(req.user._id, {
      $pull: { blockedUsers: req.params.userId },
    });

    res.status(200).json({ success: true, message: 'User unblocked successfully' });
  } catch (error) {
    next(error);
  }
};

/**
 * @desc    Get blocked users list
 * @route   GET /api/v1/users/blocked
 * @access  Private
 */
const getBlockedUsers = async (req, res, next) => {
  try {
    const user = await User.findById(req.user._id).populate('blockedUsers', '-password');
    if (!user) {
      res.status(404);
      throw new Error('User not found');
    }
    res.status(200).json(user.blockedUsers || []); // Unwrapped array
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getUserProfile,
  updateProfile,
  searchUsers,
  getUserById,
  deleteAccount,
  blockUser,
  unblockUser,
  getBlockedUsers,
};
