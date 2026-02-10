import express from 'express';
import { 
  receiveESP32Data, 
  getLatestPostureData, 
  getPostureHistory 
} from '../controllers/postureController.js';
import userAuth from '../middleware/userAuth.js';

const routerPosture = express.Router();

// Public endpoint - ESP32 can send data without authentication
routerPosture.post('/receive-data', receiveESP32Data);

// Protected endpoints - require user authentication
routerPosture.get('/latest', userAuth, getLatestPostureData);
routerPosture.get('/history', userAuth, getPostureHistory);
export default routerPosture;