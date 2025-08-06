const express = require('express');
const mongoose = require('mongoose');
const Slot = require('./models/Slot');
const cors = require('cors');

const app = express();
const port = 3000;

// Middleware
app.use(cors());
app.use(express.json());

// Connect to MongoDB
mongoose.connect('mongodb://localhost:27017/mealplan', {
  useNewUrlParser: true,
  useUnifiedTopology: true
}).then(() => {
  console.log('Connected to MongoDB');
}).catch((err) => {
  console.error('MongoDB connection error:', err);
});

// GET: Fetch all slots
app.get('/api/delivery-slots', async (req, res) => {
  try {
    const slots = await Slot.find();
    res.json(slots);
  } catch (err) {
    res.status(500).json({ error: 'Failed to fetch slots' });
  }
});

// PUT: Reschedule an entire slot
app.put('/api/delivery-slots/:id/reschedule', async (req, res) => {
  const slotId = req.params.id;
  const { newDate, newTime } = req.body;

  try {
    const slot = await Slot.findById(slotId);
    if (!slot) return res.status(404).json({ error: 'Slot not found' });

    const now = new Date();
    const currentDate = now.toISOString().split('T')[0];
    const currentHourMin = now.getHours() + ':' + String(now.getMinutes()).padStart(2, '0');

    let finalTime = newTime;
    if (newDate === currentDate && newTime < currentHourMin) {
      const availableTimeSlots = ['10:00', '12:00', '14:00', '16:00'];
      finalTime = availableTimeSlots.find(t => t > currentHourMin) || availableTimeSlots[0];
    }

    slot.date = newDate;
    slot.time = finalTime;

    slot.items = slot.items.map(item => ({
      ...item.toObject(),
      timeSlot: finalTime,
    }));

    await slot.save();
    res.json({ message: 'Slot rescheduled successfully', updatedSlot: slot });

  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Failed to reschedule slot' });
  }
});

// PUT: Update individual item (address, timeSlot, skip, swap, move)
app.put('/api/delivery-slots/:slotId/items/:itemId', async (req, res) => {
  const { slotId, itemId } = req.params;
  const { address, timeSlot, skipped, movedDate, swappedWith } = req.body;

  try {
    const slot = await Slot.findById(slotId);
    if (!slot) return res.status(404).json({ error: 'Slot not found' });

    const item = slot.items.id(itemId);
    if (!item) return res.status(404).json({ error: 'Item not found' });

    // Update allowed fields
    if (address !== undefined) item.address = address;
    if (timeSlot !== undefined) item.timeSlot = timeSlot;
    if (skipped !== undefined) item.skipped = skipped;
    if (movedDate !== undefined) item.movedDate = movedDate;
    if (swappedWith !== undefined) {
      item.swappedWith = swappedWith;
      item.originalFoodItemId = item._id;
    }

    await slot.save();
    res.json({ message: 'Item updated successfully', updatedItem: item });

  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Failed to update item' });
  }
});

// Start server
app.listen(port, () => {
  console.log(`🚀 Server is running at http://localhost:${port}`);
});
