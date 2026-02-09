import dotenv from 'dotenv';
import jwt from 'jsonwebtoken';

dotenv.config(); // <-- Load .env variables here!

export const preAuth = (req, res, next) => {
  // 1️⃣ Try Authorization header first
  let token;
  const authHeader = req.headers['authorization'] || req.headers['Authorization'];
  if (authHeader && authHeader.startsWith('Bearer ')) {
    token = authHeader.split(' ')[1]; // remove "Bearer " prefix
  } else if (req.cookies && req.cookies.preAuthToken) {
    token = req.cookies.preAuthToken; // fallback to cookie
  }

  if (!token) {
    return res.status(401).json({ success: false, message: "Token missing" });
  }

  console.log("🔐 Token received:", token);

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    console.log("✅ Token decoded:", decoded);

    if (decoded.type !== "pre-verification") {
      return res.status(401).json({ success: false, message: "Invalid token type" });
    }

    req.userId = decoded.id; // Attach userId to request object
    next();
  } catch (error) {
    console.error("❌ Token error:", error.message);
    return res.status(401).json({ success: false, message: "Invalid or expired token" });
  }
};
