import bcrypt from "bcrypt";
import jwt from "jsonwebtoken";
import userModel from "../models/userModel.js";
import transporter from "../config/nodemailer.js";
import dotenv from "dotenv";

dotenv.config();

//------------------- REGISTER -------------------
export const register = async (req, res) => {
  const { name, email, password } = req.body;

  if (!name || !email || !password) {
    return res
      .status(400)
      .json({ success: false, message: "All fields are required" });
  }

  try {
    const existingUser = await userModel.findOne({ email });
    if (existingUser) {
      return res
        .status(400)
        .json({ success: false, message: "User already exists" });
    }

    // Hash password
    const hashedPassword = await bcrypt.hash(password, 10);

    // Generate OTP
    const otp = Math.floor(100000 + Math.random() * 900000).toString();
    const otpExpires = Date.now() + 10 * 60 * 1000; // 10 minutes

    const user = new userModel({
      name,
      email,
      password: hashedPassword,
      verifyOtp: otp,
      verifyOtpExpiresAt: otpExpires,
      isAccountVerified: false,
      role: "user",
    });

    await user.save();

    // Generate preAuth token for verification
    const preAuthToken = jwt.sign(
      { id: user._id, type: "pre-verification" },
      process.env.JWT_SECRET,
      { expiresIn: "30m" }
    );

    // Send OTP email
    const mailOptions = {
      from: process.env.SENDER_EMAIL,
      to: email,
      subject: "🔐 Verify your Account",
      html: `
        <div style="font-family: Arial; padding: 30px; background: #f8f8f8;">
          <h2>🔐 Account Verification</h2>
          <p>Hello <strong>${name}</strong>,</p>
          <p>Your OTP code is:</p>
          <h3>${otp}</h3>
          <p>It is valid for 10 minutes.</p>
        </div>
      `,
    };

    await transporter.sendMail(mailOptions);

    return res.status(201).json({
      success: true,
      message: "User registered successfully. OTP sent to email.",
      userId: user._id,
      preAuthToken,
    });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ success: false, message: error.message });
  }
};

//------------------- VERIFY EMAIL -------------------


export const verifyEmail = async (req, res) => {
  const { userId, otp } = req.body;

  if (!userId || !otp) {
    return res.status(400).json({ success: false, message: "User ID and OTP required" });
  }

  try {
    const user = await userModel.findById(userId);
    if (!user) return res.status(404).json({ success: false, message: "User not found" });

    if (user.isAccountVerified)
      return res.status(400).json({ success: false, message: "Account already verified" });

    if (user.verifyOtp !== otp)
      return res.status(400).json({ success: false, message: "Invalid OTP" });

    if (Date.now() > user.verifyOtpExpiresAt)
      return res.status(400).json({ success: false, message: "OTP expired" });

    // ✅ Mark account as verified
    user.isAccountVerified = true;
    user.verifyOtp = "";
    user.verifyOtpExpiresAt = 0;
    await user.save();

    // ✅ Generate login JWT for further authenticated requests
    const token = jwt.sign(
      { id: user._id, email: user.email, role: user.role },
      process.env.JWT_SECRET,
      { expiresIn: "1d" } // You can adjust token duration as needed
    );

    return res.status(200).json({
      success: true,
      message: "Account verified successfully",
      token, // 🔑 This is the JWT your frontend will use for profile setup
      user: {
        id: user._id,
        name: user.name,
        email: user.email,
        role: user.role,
      },
    });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};


//------------------- LOGIN -------------------
export const login = async (req, res) => {
  const { email, password } = req.body;
  if (!email || !password)
    return res.status(400).json({ success: false, message: "All fields are required" });

  try {
    const user = await userModel.findOne({ email });
    if (!user) return res.status(400).json({ success: false, message: "Invalid email" });

    if (!user.isAccountVerified)
      return res.status(403).json({ success: false, message: "Account not verified", userId: user._id });

    const isMatch = await bcrypt.compare(password, user.password);
    if (!isMatch) return res.status(400).json({ success: false, message: "Invalid password" });

    const token = jwt.sign(
      { id: user._id.toString(), email: user.email, role: user.role },
      process.env.JWT_SECRET,
      { expiresIn: "1d" }
    );

    return res.status(200).json({
      success: true,
      message: "Login successful",
      token,
      user: { id: user._id, firstName: user.firstName, lastName: user.lastName, email: user.email, role: user.role },
    });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};

//------------------- LOGOUT -------------------
export const logout = async (req, res) => {
  // For mobile apps, logout is handled client-side by deleting token
  return res.status(200).json({ success: true, message: "Logout successful" });
};

//------------------- SEND RESET OTP -------------------
export const sendResetOtp = async (req, res) => {
  const { email } = req.body;
  if (!email) return res.status(400).json({ success: false, message: "Email is required" });

  try {
    const user = await userModel.findOne({ email });
    if (!user) return res.status(404).json({ success: false, message: "User not found" });

    const otp = Math.floor(100000 + Math.random() * 900000).toString();
    const expiresAt = Date.now() + 15 * 60 * 1000; // 15 minutes

    user.resetOtp = otp;
    user.resetOtpExpiresAt = expiresAt;
    await user.save();

    const mailOptions = {
      from: process.env.SENDER_EMAIL,
      to: email,
      subject: "🔑 Password Reset OTP",
      html: `<h3>Your password reset OTP is ${otp}</h3><p>Valid for 15 minutes.</p>`,
    };

    await transporter.sendMail(mailOptions);

    return res.status(200).json({ success: true, message: "Reset OTP sent successfully" });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};

//------------------- RESET PASSWORD -------------------
export const resetPassword = async (req, res) => {
  const { email, otp, newPassword } = req.body;
  if (!email || !otp || !newPassword)
    return res.status(400).json({ success: false, message: "All fields are required" });

  try {
    const user = await userModel.findOne({ email });
    if (!user) return res.status(404).json({ success: false, message: "User not found" });

    if (user.resetOtp !== otp) return res.status(400).json({ success: false, message: "Invalid OTP" });
    if (Date.now() > user.resetOtpExpiresAt) return res.status(400).json({ success: false, message: "OTP expired" });

    user.password = await bcrypt.hash(newPassword, 10);
    user.resetOtp = "";
    user.resetOtpExpiresAt = 0;
    await user.save();

    return res.status(200).json({ success: true, message: "Password reset successfully" });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};

//------------------- UPDATE PROFILE -------------------
export const updateProfile = async (req, res) => {
  const { gender, dateOfBirth, height, weight } = req.body;
  const userId = req.userId; // from userAuth middleware (JWT)

  if (!userId) return res.status(401).json({ success: false, message: "Unauthorized" });

  try {
    const user = await userModel.findById(userId);
    if (!user) return res.status(404).json({ success: false, message: "User not found" });

    // Update fields
    user.gender = gender || user.gender;
    user.dateOfBirth = dateOfBirth || user.dateOfBirth;
    user.height = height || user.height;
    user.weight = weight || user.weight;

    await user.save();

    return res.status(200).json({
      success: true,
      message: "Profile updated successfully",
      user: {
        id: user._id,
        gender: user.gender,
        dateOfBirth: user.dateOfBirth,
        height: user.height,
        weight: user.weight,
      },
    });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};
//------------------- GET USER PROFILE -------------------
export const getUserProfile = async (req, res) => {
  const userId = req.userId; // from userAuth middleware (JWT)

  if (!userId) return res.status(401).json({ success: false, message: "Unauthorized" });

  try {
    const user = await userModel.findById(userId);
    if (!user) return res.status(404).json({ success: false, message: "User not found" });

    return res.status(200).json({
      success: true,
      user: {
        id: user._id,
        name: user.name,
        email: user.email,
        gender: user.gender,
        dateOfBirth: user.dateOfBirth,
        height: user.height,
        weight: user.weight,
      },
    });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });  
  }
}