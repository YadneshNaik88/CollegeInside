// Storage layer. Uses MongoDB (via Mongoose) when MONGODB_URI is set,
// otherwise an in-memory fallback so the demo never depends on the network.
const mongoose = require('mongoose');

const messageSchema = new mongoose.Schema(
  {
    userId: { type: String, required: true, index: true },
    role: { type: String, enum: ['user', 'assistant'], required: true },
    text: { type: String, required: true },
    pinned: { type: Boolean, default: false },
  },
  { timestamps: true }
);
const Message = mongoose.model('Message', messageSchema);

// ---------- MongoDB implementation ----------
const mongoStore = {
  name: 'mongodb',
  async add(doc) { return (await Message.create(doc)).toJSON(); },
  async list(userId) { return Message.find({ userId }).sort({ createdAt: 1 }).lean(); },
  async recent(userId, n) {
    const rows = await Message.find({ userId }).sort({ createdAt: -1 }).limit(n).lean();
    return rows.reverse();
  },
  async setPinned(id, pinned) {
    if (!mongoose.isValidObjectId(id)) return null;
    return Message.findByIdAndUpdate(id, { pinned }, { new: true }).lean();
  },
  async remove(id) {
    if (!mongoose.isValidObjectId(id)) return false;
    return !!(await Message.findByIdAndDelete(id));
  },
  async clear(userId) { return (await Message.deleteMany({ userId })).deletedCount; },
};

// ---------- In-memory implementation ----------
let rows = [];
let counter = 1;
const memoryStore = {
  name: 'memory',
  async add(doc) {
    const row = { _id: String(counter++), pinned: false, createdAt: new Date(), ...doc };
    rows.push(row);
    return row;
  },
  async list(userId) { return rows.filter((r) => r.userId === userId); },
  async recent(userId, n) { return rows.filter((r) => r.userId === userId).slice(-n); },
  async setPinned(id, pinned) {
    const r = rows.find((x) => x._id === id);
    if (!r) return null;
    r.pinned = pinned;
    return r;
  },
  async remove(id) {
    const before = rows.length;
    rows = rows.filter((x) => x._id !== id);
    return rows.length < before;
  },
  async clear(userId) {
    const before = rows.length;
    rows = rows.filter((x) => x.userId !== userId);
    return before - rows.length;
  },
};

async function connect(uri) {
  if (!uri) return memoryStore;
  try {
    await mongoose.connect(uri, { serverSelectionTimeoutMS: 8000 });
    return mongoStore;
  } catch (e) {
    console.error('MongoDB connection failed, using in-memory store:', e.message);
    return memoryStore;
  }
}

module.exports = { connect, memoryStore };
