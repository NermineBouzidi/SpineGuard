import express from 'express';
import { register,login , logout ,  verifyEmail  ,sendResetOtp ,resetPassword, updateProfile,getUserProfile} from '../controllers/authController.js';
import userAuth from '../middleware/userAuth.js';
import { preAuth } from '../middleware/preAuthMiddleware.js';

const authRouter = express.Router();

authRouter.post('/signup' ,register);
authRouter.post('/login', login);
authRouter.get('/logout',logout);
//authRouter.post('/send-verify-otp', userAuth, sendVerifyOtp);
authRouter.post('/verify-account',preAuth,verifyEmail);
authRouter.post('/send-reset-otp', sendResetOtp);
authRouter.post('/reset-password', resetPassword);
authRouter.post('/update-profile', userAuth, updateProfile);
authRouter.post('/get-profile', userAuth,getUserProfile); 





export default authRouter;