import express from 'express';
import cors from 'cors';
import authRouter from './routes/routerAuth.js';
import dotenv from 'dotenv';
import connectDB from './config/mongodb.js';
//import postureRouter from './routes/routerPosture.js';

dotenv.config();
connectDB();

const app = express();
const PORT = process.env.PORT || 5000;

// Middleware
app.use(cors());
app.use(express.json());


// Test route
app.get('/', (req, res) => {
  res.json({ message: "Hello from backend!" });
});
app.use('/api/auth', authRouter);
//app.use('/api/posture', postureRouter);



// Start server
app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
