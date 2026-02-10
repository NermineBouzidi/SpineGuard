import mongoose from "mongoose";

const postureDataSchema = new mongoose.Schema({
  userId: { type: mongoose.Schema.Types.ObjectId, ref: "User", index: true },
  angle: Number,
  posture: {
    type: String,
    enum: ["EXCELLENT", "GOOD", "NORMAL", "BAD"]
  },
  createdAt: { type: Date, default: Date.now }
});

const postureDataModel = mongoose.models.postureData || mongoose.model("PostureData", postureDataSchema);
export default postureDataModel;