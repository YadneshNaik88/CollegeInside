// Prints the Groq models your API key can use.
require('dotenv').config();
(async () => {
  const key = process.env.GROQ_API_KEY;
  if (!key) return console.error('Set GROQ_API_KEY in .env first');
  const res = await fetch('https://api.groq.com/openai/v1/models', {
    headers: { Authorization: `Bearer ${key}` },
  });
  const data = await res.json();
  if (!res.ok) return console.error(data?.error?.message || res.status);
  (data.data || []).forEach((m) => console.log(m.id));
  console.log('\nPut one of these in GROQ_MODEL in .env (llama-3.3-70b-versatile is a good default)');
})();
