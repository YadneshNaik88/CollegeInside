require('dotenv').config();
const express = require('express');
const cors = require('cors');
const { connect } = require('./store');
const { askLLM } = require('./groq');

const MAX_MESSAGE = 1000;
const MAX_CONTEXT = 8000;
const HISTORY_TURNS = 8;

function buildApp(store, ask = askLLM) {
  const app = express();
  app.use(cors());
  app.use(express.json({ limit: '50kb' }));

  app.get('/api/health', (req, res) =>
    res.json({ ok: true, store: store.name, model: process.env.GROQ_MODEL || 'llama-3.3-70b-versatile' })
  );

  // CREATE: ask the assistant (stores the question and the answer)
  app.post('/api/chat', async (req, res) => {
    const { userId, message, context } = req.body || {};
    if (typeof userId !== 'string' || !userId.trim())
      return res.status(400).json({ error: 'userId is required' });
    if (typeof message !== 'string' || !message.trim())
      return res.status(400).json({ error: 'message is required' });
    if (message.length > MAX_MESSAGE)
      return res.status(400).json({ error: `message too long (max ${MAX_MESSAGE})` });
    if (!process.env.GROQ_API_KEY)
      return res.status(500).json({ error: 'Server has no GROQ_API_KEY configured' });

    try {
      const history = await store.recent(userId, HISTORY_TURNS);
      const reply = await ask({
        apiKey: process.env.GROQ_API_KEY,
        model: process.env.GROQ_MODEL || 'llama-3.3-70b-versatile',
        context: typeof context === 'string' ? context.slice(0, MAX_CONTEXT) : '',
        history,
        message: message.trim(),
      });
      await store.add({ userId, role: 'user', text: message.trim() });
      const saved = await store.add({ userId, role: 'assistant', text: reply });
      res.status(201).json({ reply, message: saved });
    } catch (e) {
      console.error('chat error:', e.message);
      res.status(e.status === 429 ? 429 : 502).json({ error: e.message });
    }
  });

  // READ: full chat history for a user
  app.get('/api/chat/:userId', async (req, res) => {
    res.json(await store.list(req.params.userId));
  });

  // UPDATE: pin / unpin a message
  app.put('/api/chat/message/:id', async (req, res) => {
    if (typeof req.body?.pinned !== 'boolean')
      return res.status(400).json({ error: 'pinned (boolean) is required' });
    const updated = await store.setPinned(req.params.id, req.body.pinned);
    if (!updated) return res.status(404).json({ error: 'message not found' });
    res.json(updated);
  });

  // DELETE: one message
  app.delete('/api/chat/message/:id', async (req, res) => {
    const ok = await store.remove(req.params.id);
    if (!ok) return res.status(404).json({ error: 'message not found' });
    res.json({ deleted: true });
  });

  // DELETE: whole conversation
  app.delete('/api/chat/:userId', async (req, res) => {
    res.json({ deleted: await store.clear(req.params.userId) });
  });

  return app;
}

if (require.main === module) {
  connect(process.env.MONGODB_URI).then((store) => {
    const port = process.env.PORT || 3000;
    buildApp(store).listen(port, () =>
      console.log(`CollegeInside AI server on :${port} (storage: ${store.name})`)
    );
  });
}

module.exports = { buildApp };
