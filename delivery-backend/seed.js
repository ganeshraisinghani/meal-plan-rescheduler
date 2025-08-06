// seed.js
const mongoose = require('mongoose');
const Slot = require('./models/Slot');

mongoose.connect('mongodb://localhost:27017/mealplan', {
  useNewUrlParser: true,
  useUnifiedTopology: true
}).then(async () => {
  console.log('Connected to MongoDB');

  await Slot.deleteMany(); // Clear old data

  await Slot.insertMany([
    {
      date: '2025-08-06',
      time: '10:00 AM',
      items: [
        { foodItem: 'Pasta', address: 'Home', timeSlot: '10:00' },
        { foodItem: 'Salad', address: 'Work', timeSlot: '14:00' }
      ]
    },
    {
      date: '2025-08-07',
      time: '01:00 PM',
      items: [
        { foodItem: 'Burger', address: 'Home', timeSlot: '13:00' },
        { foodItem: 'Fries', address: 'Work', timeSlot: '15:00' }
      ]
    }
  ]);

  console.log('Database seeded!');
  mongoose.disconnect();
});
