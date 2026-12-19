const mongoose = require('mongoose');

const captainSchema = new mongoose.Schema(
  {
    phone: {
      type: String,
      required: [true, 'Phone number is required'],
      unique: true,
      index: true,
    },
    name: {
      type: String,
    },
    role: {
      type: String,
      enum: ['captain'],
      default: 'captain',
    },
    vehicleType: {
      type: String,
      enum: ['Bike', 'Auto', 'Car', 'E-Rickshaw'],
    },
    isAvailable: {
      type: Boolean,
      default: false,
    },
    location: {
      type: {
        type: String,
        enum: ['Point'],
        default: 'Point',
      },
      coordinates: {
        type: [Number],
        default: [0, 0],
      },
    },
  },
  { timestamps: true }
);

captainSchema.index({ location: '2dsphere' });

module.exports = mongoose.model('Captain', captainSchema);
