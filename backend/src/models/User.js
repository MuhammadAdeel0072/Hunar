import mongoose from 'mongoose';
import bcrypt from 'bcryptjs';
import { ROLES, AUTH_PROVIDERS } from '../config/constants.js';


const userSchema = new mongoose.Schema(
  {
    name: {
      type: String,
      required: true,
      trim: true,
    },
    email: {
      type: String,
      required: true,
      unique: true,
      lowercase: true,
      trim: true,
    },
    phone: {
      type: String,
      trim: true,
    },
    avatar: {
      type: String,
      default: null,
    },
    password: {
      type: String,
      // Not required
    },
    role: {
      type: String,
      enum: Object.values(ROLES),
      required: true,
    },
    city: {
      type: String,
      trim: true,
    },
    walletBalance: {
      type: Number,
      default: 0,
      min: 0,
    },
    rating: {
      type: Number,
      default: 0,
      min: 0,
      max: 5,
    },
    totalReviews: {
      type: Number,
      default: 0,
    },
    verified: {
      type: Boolean,
      default: false,
    },
    speciality: {
      // Provider only
      type: String,
      trim: true,
    },
    bio: {
      // Provider only — short public description
      type: String,
      trim: true,
      maxlength: 1000,
    },
    googleId: {
      type: String,
      sparse: true, // Allow null for non-OAuth users
    },
    authProvider: {
      type: String,
      enum: Object.values(AUTH_PROVIDERS),
      default: AUTH_PROVIDERS.LOCAL,
    },
    isSuspended: {
      type: Boolean,
      default: false,
    },
  },
  { timestamps: true }
);

// Pre-save hook to hash password with bcryptjs.
// Any changed, non-empty password is hashed regardless of auth provider, so a
// Google-linked account can never store a plain-text password. Skipped when the
// password is unchanged (no double hashing) or empty (e.g. Google-only accounts).
userSchema.pre('save', async function () {
  if (!this.isModified('password') || !this.password) {
    return;
  }

  // Errors from bcrypt reject this promise, which aborts the save
  const salt = await bcrypt.genSalt(10);
  this.password = await bcrypt.hash(this.password, salt);
});

// Method: comparePassword(candidatePassword)
userSchema.methods.comparePassword = async function (candidatePassword) {
  if (!this.password) return false;
  return bcrypt.compare(candidatePassword, this.password);
};

const User = mongoose.model('User', userSchema);

export default User;

