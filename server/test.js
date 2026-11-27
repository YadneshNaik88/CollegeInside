// Self-contained API test: in-memory store + fake Gemini, no network or keys needed.
const assert = require('assert');
const http = require('http');
process.env.GROQ_API_KEY = 'test-key';
const { buildApp } = require('./server');
const { memoryStore } = require('./store');

const fakeAsk = async ({ message, context, history }) =>
  `echo:${message}|ctx:${context}|hist:${history.length}`;

const server = http.createServer(buildApp(memoryStore, fakeAsk)).listen(0, async () => {
  const base = `http://127.0.0.1:${server.address().port}`;
  const call = async (method, path, body) => {
    const r = await fetch(base + path, {
      method,
      headers: { 'Content-Type': 'application/json' },
      body: body ? JSON.stringify(body) : undefined,
    });
    return { status: r.status, body: await r.json() };
  };
  try {
    assert.strictEqual((await call('GET', '/api/health')).body.ok, true);
    assert.strictEqual((await call('POST', '/api/chat', { userId: 'u1' })).status, 400);
    let r = await call('POST', '/api/chat', { userId: 'u1', message: 'where is A wing?', context: 'A Wing: classrooms' });
    assert.strictEqual(r.status, 201);
    assert.ok(r.body.reply.includes('ctx:A Wing: classrooms'));
    r = await call('POST', '/api/chat', { userId: 'u1', message: 'and D wing?' });
    assert.ok(r.body.reply.includes('hist:2'), 'history should be passed to the model');
    const msgId = r.body.message._id;
    let list = (await call('GET', '/api/chat/u1')).body;
    assert.strictEqual(list.length, 4);
    assert.strictEqual((await call('GET', '/api/chat/someone-else')).body.length, 0);
    r = await call('PUT', `/api/chat/message/${msgId}`, { pinned: true });
    assert.strictEqual(r.body.pinned, true);
    assert.strictEqual((await call('PUT', `/api/chat/message/${msgId}`, { pinned: 'yes' })).status, 400);
    assert.strictEqual((await call('DELETE', `/api/chat/message/${msgId}`)).body.deleted, true);
    assert.strictEqual((await call('DELETE', `/api/chat/message/${msgId}`)).status, 404);
    assert.strictEqual((await call('DELETE', '/api/chat/u1')).body.deleted, 3);
    console.log('All API tests passed');
  } catch (e) {
    console.error('TEST FAILED:', e.message);
    process.exitCode = 1;
  } finally {
    server.close();
  }
});
