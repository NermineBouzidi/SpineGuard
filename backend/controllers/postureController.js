import PostureData from "../models/postureData.js"; // Adjust path as needed

// Optional: Store recent data in memory for quick access
let recentDataCache = null;
const MAX_CACHE_ITEMS = 100;

export const receiveESP32Data = async (req, res) => {
  try {
    // Extract data from request body
    const { angle, posture, userId } = req.body;

    // Validate required fields
    if (angle === undefined || posture === undefined) {
      return res.status(400).json({
        success: false,
        error: "Missing required fields: angle and posture are required"
      });
    }

    // Validate posture value
    const validPostures = ["EXCELLENT", "GOOD", "NORMAL", "BAD"];
    if (!validPostures.includes(posture.toUpperCase())) {
      return res.status(400).json({
        success: false,
        error: `Invalid posture value. Must be one of: ${validPostures.join(", ")}`
      });
    }

    // Create new posture data record
    const postureData = new PostureData({
      userId: userId || null, // Optional: associate with user
      angle: parseFloat(angle),
      posture: posture.toUpperCase(), // Ensure uppercase
      createdAt: new Date()
    });

    // Save to database
    await postureData.save();

    // Update cache with latest data
    recentDataCache = {
      ...postureData.toObject(),
      packetId: (recentDataCache?.packetId || 0) + 1,
      receivedAt: new Date().toISOString(),
      serverTime: Date.now()
    };

    // Optional: Log for debugging
    console.log(`📥 [${new Date().toLocaleTimeString()}] Paquet #${recentDataCache.packetId}:`, {
      angle: postureData.angle,
      posture: postureData.posture,
      userId: postureData.userId || "anonymous",
      recordId: postureData._id
    });

    // Send success response
    res.status(201).json({
      success: true,
      message: "Posture data saved successfully",
      data: {
        id: postureData._id,
        angle: postureData.angle,
        posture: postureData.posture,
        createdAt: postureData.createdAt,
        packetId: recentDataCache.packetId,
        timestamp: Date.now()
      }
    });

  } catch (error) {
    console.error('❌ Database/Server Error:', error);
    
    // Handle different types of errors
    if (error.name === 'ValidationError') {
      return res.status(400).json({
        success: false,
        error: "Validation Error",
        details: error.errors
      });
    }

    if (error.name === 'CastError') {
      return res.status(400).json({
        success: false,
        error: "Invalid data format"
      });
    }

    res.status(500).json({
      success: false,
      error: "Internal server error",
      message: process.env.NODE_ENV === 'development' ? error.message : undefined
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
    const latestData = await PostureData.findOne().sort({ createdAt: -1 });
    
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

    const data = await PostureData.find(query)
      .sort({ createdAt: -1 })
      .skip(skip)
      .limit(parseInt(limit))
      .lean(); // Returns plain JavaScript objects

    const total = await PostureData.countDocuments(query);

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