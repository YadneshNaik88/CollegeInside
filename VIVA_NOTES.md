# Viva notes – CollegeInside (AI-Enabled Full Stack)

## Mapping to the syllabus (2312362L)
| Syllabus item | Where it is in the project |
|---|---|
| CO1 responsive front end | Flutter UI that runs on web and mobile |
| CO2 Node/Express REST API + DB | `/server`: 6 routes, Mongoose + MongoDB |
| CO3 usability, security, testing, deployment | Key kept server-side, input validation, `npm test`, hosted |
| CO4 AI feature (chatbot) | CampusBot using Groq LLM with grounded prompts |
| Practical 05 four CRUD APIs | POST / GET / PUT / DELETE on `/api/chat` |
| Practical 07 deployment | Firebase Hosting + Render |
| Practical 02 version control | GitHub repo with commit history |

## 60-second explanation
"CollegeInside is a campus community app. I added an AI chatbot, CampusBot. When a student asks a
question, the Flutter app collects live campus data from Firestore and sends it with the question
to my Express API. The API calls the Groq LLM with a prompt that says answer only from this data,
saves the conversation in MongoDB, and returns the answer. The API key stays on the server."

## Demo order (5 minutes)
1. Login, show home screen and an existing feature briefly (mess finder or community chat).
2. Open **Ask CampusBot**, tap "What's for lunch today?" and show it matches the Mess Finder data.
3. Ask something not in the data (e.g. "Who is the principal?") and show it says it doesn't know.
4. Long-press a reply: pin it, delete one, then reopen the screen to show history persisted.
5. Show the Express code (`server.js`) and run `npm test`.
6. Show the deployed link.

## Likely questions, with honest answers
- **Why Flutter, not React?** Already built and working; the same concepts apply (components,
  state, routing, REST calls). I can map them: widgets = components, `setState` = React state.
- **Why Firebase for part of the data?** Realtime sync and auth were quickest for chat features.
  The AI layer uses my own Express + MongoDB backend.
- **Why send data from the client instead of the server reading Firestore?** Simplicity within time.
  Better design: server fetches via Firebase Admin SDK so clients can't tamper with context.
- **How do you stop hallucination?** Grounded prompt plus "say you don't know" rule, low temperature.
- **What is a system prompt / prompt engineering?** Instructions that fix the bot's role and rules.
- **What would you improve?** Server-side Firestore reads, auth-token verification on the API,
  rate limiting, semantic search over longer documents.
