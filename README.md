# Vulnerable Notes App - Midterm Project

**DISCLAIMER: This application is deliberately insecure and is intended for educational and penetration testing purposes ONLY. DO NOT deploy this in a production environment or use it to store real data.**

---

## Overview

This project is a comprehensive, vulnerable-by-design application created for a cybersecurity midterm. It consists of three main components designed to simulate a real-world (but flawed) technology stack.

### Architecture

The system is a classic 3-tier architecture:

1.  **Flutter App (The Client):** A cross-platform mobile app (`vulnerable_notes_app`) that contains numerous client-side vulnerabilities, such as insecure storage, excessive permissions, and hardcoded secrets.
2.  **Flask API (The Backend):** A Python-based API (`vulnerable-notes-backend-gcp`) designed to run on Google Cloud Run. It contains server-side vulnerabilities, including SQL Injection, Mass Assignment, and Gated Features based on user roles.
3.  **Static Website (The Recon Point):** A simple HTML file (`vulnote.html`) meant to be hosted on a public service (like PythonAnywhere or GitHub Pages). This serves as the starting point for the "social engineering" attack vector.



## Setup Instructions

To get this project running, you must set up all three components.

### 1. Backend: Flask API (Google Cloud Run)

The backend runs on Google Cloud Run and connects to a Google Cloud SQL database.

1.  **Prerequisites:**
    * A Google Cloud Project.
    * `gcloud` SDK installed and authenticated (`gcloud init`).
    * A Google Cloud SQL (PostgreSQL) instance created.

2.  **Database Setup:**
    * Create a new PostgreSQL database (e.g., `notes-db`) and a user (e.g., `postgres`).
    * **CRITICAL:** In the "Connections" tab of your Cloud SQL instance, check "Public IP" and add `0.0.0.0/0` as an authorized network. (This is a vulnerability, V-GCP-Config).

3.  **Set Environment Variables:**
    * The `flask_app.py` reads its configuration from environment variables. You must set these in the Google Cloud Run service when you deploy.
    * `DB_USER`: Your Cloud SQL username.
    * `DB_PASS`: Your Cloud SQL user's password.
    * `DB_NAME`: Your Cloud SQL database name.
    * `DB_CONNECTION_NAME`: Find this on your Cloud SQL "Overview" page. It looks like `your-project-id:your-region:your-instance-id`.

4.  **Deploy to Cloud Run:**
    * Navigate to the `vulnerable-notes-backend-gcp` directory.
    * Run the following `gcloud` command, making sure to set your own service name and region:
        ```bash
        gcloud run deploy vulnerable-notes-api \
          --source . \
          --platform managed \
          --region us-central1 \
          --allow-unauthenticated \
          --set-env-vars="DB_USER=postgres,DB_PASS=your-pass,DB_NAME=notes-db,DB_CONNECTION_NAME=project:region:instance"
        ```
    * Copy the **Service URL** (e.g., `https://vulnerable-notes-api-....run.app`) after deployment.

### 2. Flutter App (The Client)

1.  **Prerequisites:**
    * Flutter SDK installed.
    * An Android emulator (or real device) running.

2.  **Connect to Backend:**
    * Open the file: `vulnerable_notes_app/lib/api_service.dart`.
    * Find the `BASE_URL` constant.
    * **Replace** the placeholder URL with the Google Cloud Run **Service URL** you just copied.

3.  **Run the App:**
    * Navigate to the `vulnerable_notes_app` directory.
    * Run `flutter pub get`.
    * Run `flutter run` to launch the app on your emulator.

4.  **Build the APK for Students:**
    * To create the file for your students to test, run:
        ```bash
        flutter build apk --debug
        ```
    * The file will be at `build/app/outputs/flutter-apk/app-debug.apk`.

### 3. Static Website (The Recon Point)

1.  **Host the File:**
    * Take the `vulnote.html` file. (will upload later)
    * Host it on any free static hosting service (e.g., PythonAnywhere, GitHub Pages, Netlify).
2.  **Connect to App:**
    * Open the file: `vulnerable_notes_app/lib/main.dart`.
    * Find the `SettingsScreen` widget.
    * Inside the `_launchAboutWebsite` function, change the `Uri.parse(...)` to point to the URL where you are hosting `vulnote.html`.