# Prompts to use in Antigravity

Open the `CollegeInside` folder as the workspace. Paste these one at a time.

## 1. Compile check (Flutter wasn't available when this code was written)
> Run `flutter pub get` and `flutter analyze`. Fix any compile errors in
> `lib/screens/ai_assistant_screen.dart`, `lib/services/ai_service.dart` and the new card in
> `lib/screens/home_screen.dart` without changing behaviour. Then run `flutter test`.

## 2. Run the server
> In `/server`, copy `.env.example` to `.env`. I will paste my GROQ_API_KEY myself. Run `npm install`,
> `npm test`, then `npm start` and confirm GET http://localhost:3000/api/health returns ok.

## 3. End-to-end check
> Run the Flutter app in Chrome with `--dart-define=AI_SERVER_URL=http://localhost:3000`.
> Open CampusBot, ask "What's for lunch today?" and report any console or network errors.

## 4. Deploy
> Help me deploy `/server` to Render (root directory `server`) and the web build to Firebase Hosting
> following the Deploy section in README.md. Do not print my secret keys.
