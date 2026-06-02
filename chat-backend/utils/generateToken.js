const jwt = require('jsonwebtoken');

/**
 * Generates a signed JSON Web Token (JWT) for a specific user ID
 * @param {string} id - The MongoDB User ID
 * @returns {string} - The signed JWT token
 */
const generateToken = (id) => {
  return jwt.sign(
    { id }, 
    process.env.JWT_SECRET || 'mysupersecretkey12345!@#', 
    { expiresIn: process.env.JWT_EXPIRE || '30d' }
  );
};

module.exports = generateToken;
