# StudyShelf – AIML

StudyShelf is a clean, offline-first Android application built to help AIML students access syllabus-aligned academic resources in one place.

The app is designed for a single college batch and focuses on reliability, clarity, and simplicity rather than feature overload.

---

## Overview

StudyShelf provides structured access to:
- Subject-wise notes
- Assignments
- Previous year question papers (PYQs)
- Lab materials
- Academic references

Files are downloaded once and can be accessed offline afterwards.

---

## Key Features

- 📚 Subject-wise organized study materials  
- 📂 Offline-first file access with local caching  
- 📄 In-app PDF and image viewer  
- 🔄 Centralized content updates without app redeploy  
- 🧭 Simple, distraction-free UI

---

## Tech Stack

- **Flutter** – Android app development
- **Supabase** – Metadata storage and content structure
- **Google Drive** – File storage and distribution
- **Dart** – Application logic

---

## Architecture Highlights

- Read-only design
- No authentication or user-generated content
- Content managed centrally
- Data-driven UI (tabs appear based on available content)
- Environment-based configuration for deployment

---

## Build & Configuration

The app uses environment variables for configuration.

Example build command:
```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=YOUR_SUPABASE_URL \
  --dart-define=SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY
