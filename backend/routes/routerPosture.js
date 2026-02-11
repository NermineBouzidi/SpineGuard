import express from 'express';
import { 
  receiveESP32Data, 
  getLatestPostureData, 
  getPostureHistory 
} from '../controllers/postureController.js';
import userAuth from '../middleware/userAuth.js';

const routerPosture = express.Router();

// Test endpoint to check if server is working (GET)
routerPosture.get('/test', (req, res) => {
  res.json({
    success: true,
    message: 'Server is working!',
    endpoint: 'POST /api/posture/receive-data',
    timestamp: new Date().toISOString()
  });
});

// Health check endpoint (GET)
routerPosture.get('/health', (req, res) => {
  res.json({
    success: true,
    status: 'healthy',
    message: 'Posture API server is running',
    timestamp: new Date().toISOString()
  });
});

// Main endpoint for ESP32 - accepts both GET and POST for testing
routerPosture.route('/receive-data')
  .get((req, res) => {
    // GET request for testing
    res.json({
      success: true,
      message: 'ESP32 Data Endpoint',
      note: 'Send POST request with JSON data from ESP32',
      method: 'POST',
      example: {
        deviceId: 'esp32-stm32-001',
        packetId: 1,
        angle: 10.5,
        posture: 'GOOD',
        temperature: 25.0
      }
    });
  })
  .post(receiveESP32Data)  // ESP32 sends POST requests here
  .options((req, res) => {
    // Handle CORS preflight
    res.header('Access-Control-Allow-Origin', '*');
    res.header('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
    res.header('Access-Control-Allow-Headers', 'Content-Type');
    res.sendStatus(200);
  });

// Protected endpoints
routerPosture.get('/latest', userAuth, getLatestPostureData);
routerPosture.get('/history', userAuth, getPostureHistory);

export default routerPosture;