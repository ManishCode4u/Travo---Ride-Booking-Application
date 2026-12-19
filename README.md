# Travo - Ride & Parcel Delivery App

This project is a comprehensive ride and parcel delivery mobile application similar to Rapido or Uber. 
Users can book rides or send parcels, track drivers live on the map, and communicate seamlessly with their assigned driver.

The application is structured as a **Monorepo**, containing both the Flutter-based frontend mobile application and the Express/Node.js backend service. The frontend development is largely completed, and the backend development process is actively underway.

---

## 🏗️ Project Structure

The repository is strictly divided into frontend and backend ecosystems, allowing developers to work on either stack independently without confusion.

```text
Travo/
├── frontend/                 # Flutter Mobile Application
│   ├── android/
│   ├── ios/
│   ├── config/               # Frontend Environment Variables (.env)
│   ├── lib/
│   │   ├── screens/          # UI pages (Ride tracking, Profile, etc.)
│   │   ├── widgets/          # Reusable UI elements
│   │   ├── components/       # Complex UI components
│   │   ├── services/         # API and external integration logic
│   │   ├── models/           # Data structures
│   │   ├── utils/            # Helper functions
│   │   ├── main_app/         # App initialization and routing
│   │   └── main.dart         # Entry point for Flutter
│   └── assets/               # Images, fonts, and icons
│
├── backend/                  # Node.js Server Environment
│   ├── config/               # Backend Environment Variables (.env)
│   ├── controllers/          # Request handlers
│   ├── routes/               # API endpoint definitions
│   ├── services/             # Core business logic (matching, payments)
│   ├── models/               # Database schemas (e.g., Mongoose)
│   ├── middleware/           # Auth and validation interceptors
│   ├── database/             # DB configurations
│   │   ├── schema/
│   │   ├── migrations/
│   │   └── connection/
│   ├── server/               # Express app setup (app.js)
│   └── package.json
│
└── README.md
```

---

## 🛠️ Tech Stack & Prerequisites

Before starting development on either the frontend or backend, ensure you have the required tools installed on your machine.

### Requirements:
*   **Flutter SDK**: For mobile app development (Frontend).
*   **Dart**: Bundled with Flutter.
*   **Android Studio / VS Code**: Recommended IDEs.
*   **Google Maps API Key**: Required for map rendering and routing.
*   **Node.js & npm**: For API and server development (Backend).
*   **MongoDB** (or preferred DB): For database management.

---

## 🔐 Environment Configuration

API keys and sensitive configurations are managed using `.env` files. **Do not hardcode secrets into the source code.**

### 1. Frontend Configuration
Create a file at `frontend/config/.env` and add your Google Maps API key (the Android/iOS builds are configured to read from here automatically):
```env
# frontend/config/.env
GOOGLE_MAPS_API_KEY=your_actual_api_key_here
API_BASE_URL=http://localhost:3000/api
```

### 2. Backend Configuration
Create a file at `backend/config/.env` with your desired server settings:
```env
# backend/config/.env
PORT=3000
DATABASE_URL=mongodb://localhost:27017/travo
JWT_SECRET=your_jwt_secret
GOOGLE_MAPS_API_KEY=your_actual_api_key_here
```

---

## 🚀 Setup & Running Guidelines

### Running the Frontend (Mobile App)
The frontend is a standard Flutter app.

1. Navigate to the frontend directory:
   ```bash
   cd frontend
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Ensure your `frontend/config/.env` is fully populated.
4. Run the app on an emulator or physical device:
   ```bash
   flutter run
   ```

### Running the Backend (Server)
The backend is a Node.js Express application.

1. Navigate to the backend directory:
   ```bash
   cd backend
   ```
2. Install dependencies:
   ```bash
   npm install
   ```
3. Start the development server (uses `nodemon` for auto-reloading):
   ```bash
   npm run dev
   ```
The server will default to `http://localhost:3000` or whatever `PORT` you defined in your configuration.
