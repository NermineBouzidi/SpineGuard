import mongoose from "mongoose";

const userSchema = new mongoose.Schema({
    firstName: {type: String, required: true},
    lastName: {type: String, required: true},
    email: {type: String, required: true, unique: true},
    phoneNumber: {type: String, default: ''},
    password: {type: String, required: true},
    gender: {type: String,enum: ["male", "female", "other", "prefer_not_to_say"],default: "prefer_not_to_say",},
    dateOfBirth: {type: Date},
    height: {type: Number},
    weight: {type: Number},
    role: {type: String, default: "user"},
    verifyOtp: {type: String, default: ''},
    verifyOtpExpiresAt: {type: Number, default: 0},
    isAccountVerified: {type: Boolean, default: false},
    resetOtp: {type: String, default: ''},
    resetOtpExpiresAt: {type: Number, default: 0}
})
const userModel = mongoose.models.user || mongoose.model("User", userSchema);
export default userModel;




