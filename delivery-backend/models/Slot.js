// models/Slot.js
const mongoose = require('mongoose');

const itemSchema = new mongoose.Schema({
  foodItem: String,            // The food item scheduled for delivery
  address: String,             // Delivery address
  timeSlot: String,            // Time of delivery
  skipped: {                   // Whether the item is skipped
    type: Boolean,
    default: false,
  },
  movedDate: {                 // If item is moved to another date
    type: String,
    default: null,
  },
  originalFoodItemId: {        // Used if the item was swapped
    type: mongoose.Schema.Types.ObjectId,
    default: null,
  },
  swappedWith: {               // Description or ID of the new item it's swapped with
    type: String,
    default: null,
  }
});

const slotSchema = new mongoose.Schema({
  date: String,                // Date of the slot (e.g. "2025-08-10")
  time: String,                // General slot time (can be overridden per item)
  items: [itemSchema]          // Array of individual food delivery items
});

module.exports = mongoose.model('Slot', slotSchema);
