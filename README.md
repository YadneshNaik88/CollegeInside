# CollegeInside – AI-Enabled Full Stack Campus App

A campus community app (students, communities, chat, buy/sell, mess finder, campus guide, events)
extended with **CampusBot**, an AI assistant that answers questions from live campus data.

## Architecture

```
Flutter app (web + Android)  ──►  Node.js / Express REST API  ──►  Groq LLM (Llama 3.3 70B)
   │  Firebase Auth, Firestore          │  Mongoose
   │  (users, events, mess, faculty)    └──►  MongoDB (chat history)  [in-memory fallback]
   └── sends current campus data as context with each question
```

| Layer | Technology |
|---|---|
| Frontend | Flutter (Dart), Material UI, responsive web + mobile |
| Auth + campus data | Firebase Authentication, Cloud Firestore (realtime) |
| Backend | Node.js + Express REST API (`/server`) |
| Database (API) | MongoDB via Mongoose |
| AI | Groq API (OpenAI-compatible), Llama 3.3 70B, grounded prompting |
| Deployment | Firebase Hosting (frontend), Render (API) |

## AI feature: CampusBot (chatbot with retrieval-style grounding)
The app fetches live mess menu, events, announcements, faculty and building data from Firestore
and sends it with the user's question. The system prompt tells the model to answer **only** from
that data and to say "I don't know" otherwise, which reduces hallucination. The API key lives only
on the server.

## REST API (`/server`)
| Method | Route | Purpose |
|---|---|---|
| POST | `/api/chat` | Ask a question; stores question + answer (Create) |
| GET | `/api/chat/:userId` | Chat history (Read) |
| PUT | `/api/chat/message/:id` | Pin / unpin a message (Update) |
| DELETE | `/api/chat/message/:id` | Delete a message (Delete) |
| DELETE | `/api/chat/:userId` | Clear conversation |
| GET | `/api/health` | Health check |

Input validation, length limits, and error handling (400/404/429/502) are included.

## Run locally
```bash
# 1. API server
cd server
cp .env.example .env        # add GROQ_API_KEY (free at console.groq.com/keys)
npm install
npm test                    # automated API tests (no key needed)
npm start                   # http://localhost:3000

# 2. Flutter app
cd ..
flutter pub get
flutter run -d chrome --dart-define=AI_SERVER_URL=http://localhost:3000
# Android emulator: use http://10.0.2.2:3000
```

## Deploy
- **API:** push the repo to GitHub, create a Render *Web Service* with root directory `server`,
  build `npm install`, start `npm start`, and set env vars `GROQ_API_KEY`, `GROQ_MODEL`, `MONGODB_URI`.
- **Frontend:**
  `flutter build web --dart-define=AI_SERVER_URL=https://<your-service>.onrender.com && firebase deploy --only hosting`

## Security notes
- LLM key is server-side only (never shipped in the app).
- `.env` is git-ignored. Rotate any key that was ever committed.
