# ChatNest 💬

A student-focused communication app built with Flutter and Firebase, created for the ZenvyroLabs App Development Internship — Final Task ("Communication").

## Overview
ChatNest lets students create subject-wise study groups, chat in real time, and share notes/files. Its standout feature is the **Doubt Board**: any chat message can be marked as a doubt, which is instantly answered by an AI assistant while classmates and teachers can also jump in with their own replies. A dedicated **StudyBot** AI chat contact is always available for one-on-one help.

## Features
- Real-time 1-on-1 and group messaging (Cloud Firestore)
- Email/password and Google sign-in (Firebase Auth)
- User profiles with name, class/subject, and bio
- Image and file sharing in chats (Firebase Storage)
- **Unique Feature — Doubt Board:** long-press any message to mark it as a doubt; an AI-generated suggested answer appears instantly, and classmates/teachers can add their own replies until it's marked solved
- **StudyBot:** a dedicated AI chat assistant for instant, one-on-one study help
- Clean, modern blue-themed UI

## Tech Stack
- **Frontend:** Flutter (Dart)
- **Backend:** Firebase (Auth, Cloud Firestore, Storage)
- **AI:** Google Gemini API (`google_generative_ai`)
- **State management:** Provider

## Packages Used
- firebase_core, firebase_auth, cloud_firestore, firebase_storage, firebase_messaging
- google_generative_ai — Doubt Board AI answers + StudyBot
- flutter_dotenv — loads the Gemini API key from `.env`
- provider — app-wide state management
- google_sign_in — Google authentication
- image_picker, file_picker — media/file sharing in chats
- cached_network_image, intl, uuid

## Project Structure
```
lib/
  models/        # UserModel, MessageModel, GroupModel, DoubtModel
  services/       # AuthService, FirestoreService, StorageService, AIService
  providers/      # AppAuthProvider, ChatProvider (state management)
  screens/
    auth/          # Login, Signup
    chat/          # Chat screen, Create Group
    doubt_board/   # Doubt Board (AI + peer answers)
    studybot/       # StudyBot AI assistant
    profile/        # Profile screen
    home_screen.dart
    splash_screen.dart
  widgets/        # ChatBubble, CustomTextField, GroupTile
  utils/          # AppTheme / AppColors
```

## Setup Instructions

1. **Clone the repo**
   ```
   git clone <your-repo-url>
   cd chatnest
   ```

2. **Install dependencies**
   ```
   flutter pub get
   ```

3. **Firebase config**
   This project is already wired to a Firebase project (`firebase_options.dart` + `android/app/google-services.json` are included). If you want to use your own Firebase project instead, run:
   ```
   flutterfire configure
   ```

4. **Add your Gemini API key**
   - Copy `.env.example` to `.env`
   - Get a free key from [Google AI Studio](https://aistudio.google.com)
   - Add it to `.env`:
     ```
     GEMINI_API_KEY=your_key_here
     ```
   - Without this step, the app still runs — only the AI-powered Doubt Board answers and StudyBot won't respond.

5. **Run the app**
   ```
   flutter run
   ```

6. **Build a release APK**
   ```
   flutter build apk --release
   ```
   The APK will be generated at `build/app/outputs/flutter-apk/app-release.apk`.

## Screenshots
_Add at least 5 screenshots here before submission (Login, Home/Chat list, Chat screen, Doubt Board, Profile)._

## Submission Checklist
- [ ] APK file (max 50 MB)
- [ ] Complete source code ZIP
- [ ] GitHub repository link
- [ ] 5+ screenshots
- [ ] This README.md
