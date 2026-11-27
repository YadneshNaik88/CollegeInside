// Thin wrapper around the Groq API (OpenAI-compatible). The API key stays on the server.
const SYSTEM_PROMPT = `You are CampusBot, the assistant inside CollegeInside, a college community app.
Answer questions about campus life: buildings, faculty cabins, mess menu, events, announcements.
Rules:
- Use ONLY the CAMPUS DATA provided below for factual campus questions (locations, menus, events, faculty).
- If the answer is not in the data, say you don't have that information and suggest asking the admin or a senior.
- Be short, friendly and practical (max ~120 words). Never invent names, rooms, times or menu items.
- If asked for medical, legal or crisis help, give brief general support and suggest contacting a counselor or trusted person.`;

const GROQ_URL = 'https://api.groq.com/openai/v1/chat/completions';

async function askLLM({ apiKey, model, context, history, message }) {
  const messages = [
    { role: 'system', content: `${SYSTEM_PROMPT}\n\nCAMPUS DATA:\n${context || '(none provided)'}` },
    ...history.map((m) => ({ role: m.role, content: m.text })),
    { role: 'user', content: message },
  ];
  const res = await fetch(GROQ_URL, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${apiKey}` },
    body: JSON.stringify({ model, messages, temperature: 0.3, max_tokens: 400 }),
  });
  const data = await res.json().catch(() => ({}));
  if (!res.ok) {
    const err = new Error(data?.error?.message || `Groq error ${res.status}`);
    err.status = res.status;
    throw err;
  }
  const text = data?.choices?.[0]?.message?.content;
  if (!text) throw new Error('Groq returned no text.');
  return text.trim();
}

module.exports = { askLLM };
