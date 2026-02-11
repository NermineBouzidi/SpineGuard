import postureDataModel from "../models/postureDataModel.js";

// Add these missing variables at the top
let packetCount = 0;
let esp32Data = null;
let dataHistory = [];

// Optional: Store recent data in memory for quick access
let recentDataCache = null;
const MAX_CACHE_ITEMS = 100;

export const receiveESP32Data = async (req, res) => {
  try {
    packetCount++;
    
    console.log(`📥 Received POST request #${packetCount}`);
    
    // Log the received body
    console.log('Request body:', req.body);
    
    if (!req.body || Object.keys(req.body).length === 0) {
      return res.status(400).json({
        success: false,
        error: 'No data received'
      });
    }
    
    const data = {
      ...req.body,
      packetId: packetCount,
      receivedAt: new Date().toISOString(),
      serverTime: Date.now()
    };
    
    console.log(`📊 Processing packet #${packetCount}:`, {
      angle: data.angle || 0,
      posture: data.posture || 'UNKNOWN',
      temperature: data.temperature || 0,
      deviceId: data.deviceId || 'unknown'
    });
    
    // Save to MongoDB
    const postureData = new postureDataModel({
      userId: req.body.userId || null,
      deviceId: req.body.deviceId || 'esp32-stm32-001',
      angle: data.angle || 0,
      posture: data.posture || 'NORMAL',
      temperature: data.temperature || 0,
      accelerometer: req.body.accelerometer || [],
      gyroscope: req.body.gyroscope || [],
      pitch: req.body.pitch || 0,
      roll: req.body.roll || 0,
      createdAt: new Date()
    });
    
    await postureData.save();
    
    // Keep in-memory data
    esp32Data = data;
    dataHistory.push(data);
    
    // Keep only last 100 entries
    if (dataHistory.length > 100) {
      dataHistory.shift();
    }
    
    console.log(`✅ Packet #${packetCount} saved to database. ID: ${postureData._id}`);
    
    res.json({
      success: true,
      message: 'Data received and saved successfully',
      packetId: packetCount,
      timestamp: Date.now(),
      dbId: postureData._id,
      data: {
        angle: data.angle,
        posture: data.posture,
        temperature: data.temperature
      }
    });
    
  } catch (error) {
    console.error('❌ Error processing ESP32 data:', error);
    res.status(500).json({
      success: false,
      error: error.message || 'Error saving data to database'
    });
  }
};

// Optional: Add a separate endpoint to get recent data without DB query
export const getLatestPostureData = async (req, res) => {
  try {
    if (recentDataCache) {
      return res.json({
        success: true,
        data: recentDataCache
      });
    }

    // If no cache, get latest from database
    const latestData = await postureDataModel.findOne().sort({ createdAt: -1 });
    
    if (!latestData) {
      return res.status(404).json({
        success: false,
        error: "No posture data found"
      });
    }

    res.json({
      success: true,
      data: latestData
    });
  } catch (error) {
    console.error('❌ Error fetching latest data:', error);
    res.status(500).json({
      success: false,
      error: "Internal server error"
    });
  }
};

// Optional: Get historical data with pagination
export const getPostureHistory = async (req, res) => {
  try {
    const { userId, limit = 50, page = 1 } = req.query;
    const skip = (parseInt(page) - 1) * parseInt(limit);

    const query = userId ? { userId } : {};

    const data = await postureDataModel.find(query)
      .sort({ createdAt: -1 })
      .skip(skip)
      .limit(parseInt(limit))
      .lean(); // Returns plain JavaScript objects

    const total = await postureDataModel.countDocuments(query);

    res.json({
      success: true,
      data,
      pagination: {
        total,
        page: parseInt(page),
        limit: parseInt(limit),
        pages: Math.ceil(total / parseInt(limit))
      }
    });
  } catch (error) {
    console.error('❌ Error fetching history:', error);
    res.status(500).json({
      success: false,
      error: "Internal server error"
    });
  }
};