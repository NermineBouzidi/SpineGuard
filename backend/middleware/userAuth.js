import jwt from "jsonwebtoken";
import dotenv from 'dotenv';


dotenv.config();

const userAuth = (req, res, next) => {
  let token;

  // Check Authorization header
  if (req.headers.authorization && req.headers.authorization.startsWith("Bearer ")) {
    token = req.headers.authorization.split(" ")[1]; // get token after 'Bearer'
  }

  // Fallback: x-token header
  if (!token && req.headers["x-token"]) {
    token = req.headers["x-token"];
  }

  // Fallback: cookies
  if (!token && req.cookies?.token) {
    token = req.cookies.token;
  }

  if (!token) {
    return res.status(401).json({ success: false, message: "Authentication required: token missing" });
  }

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    req.userId = decoded.id;
    req.user = decoded;
    next();
  } catch (error) {
    return res.status(401).json({ success: false, message: "Invalid or expired token" });
  }
};


export default userAuth;