# 📱 Service Finder – Full Stack App

A full-stack service finder application that allows users to discover services through a smart chat interface based on their selected city. The app is built with **Flutter** (for the frontend) and **Laravel** (for the backend), featuring user authentication, dynamic text-based results, and a modern UI.

---

## 🧱 Project Structure

```
service-finder-fullstack-app/
├── frontend/      # Flutter frontend
└── backend/       # Laravel backend
```

---

## 🚀 Features

### ✅ Frontend (Flutter)
- Beautiful and responsive UI
- City selection and chat-based service search
- User authentication (Login / Sign-up)
- Handles dynamic responses from backend

### 🛠 Backend (Laravel)
- REST API for frontend communication
- Dynamic text-based responses based on chat prompt and city
- User authentication and management
- App settings and configuration management

---

## 🛠️ Getting Started

### 🔧 Prerequisites

#### For Frontend:
- [Flutter SDK](https://flutter.dev/docs/get-started/install)
- Android Studio or VS Code
- A connected device or emulator

#### For Backend:
- [PHP >= 8.1](https://www.php.net/)
- [Composer](https://getcomposer.org/)
- [MySQL](https://www.mysql.com/) or any supported database
- [Laravel](https://laravel.com/)

---

## ⚙️ Installation

### 1. Clone the Repository

```bash
git clone https://github.com/Hafeez2200/service-finder-fullstack-app.git
cd service-finder-fullstack-app
```

---

### 2. Setup Backend (Laravel)

```bash
cd backend
cp .env.example .env
composer install
php artisan key:generate

# Configure your database in the .env file

php artisan migrate
php artisan serve
```

> Laravel will typically run at: `http://127.0.0.1:8000`

---

### 3. Setup Frontend (Flutter)

```bash
cd ../frontend
flutter pub get
flutter run
```

> ⚠️ Make sure to configure the API base URL in your Flutter app to match your Laravel server address.

---

## 🧪 Notes

- The app currently provides general or placeholder service suggestions based on user input — can be extended to fetch real service data.
- Authentication and chat logic are basic and can be expanded further.
- Ensure both the frontend and backend servers are running for full functionality.

---

## 📂 Environment Files

- The Laravel backend uses a `.env` file to store sensitive environment variables.
- If your Flutter frontend uses environment configurations, you can create a file like `lib/config.dart`.

---


## 🧑‍💻 Author

**Hafeez Ahmed**  
[GitHub: Hafeez2200](https://github.com/Hafeez2200)


