# Google Cloud Project Setup

Follow these steps to create the OAuth credentials needed for Meeting Reminder.

## 1. Create a Google Cloud Project

1. Go to [Google Cloud Console](https://console.cloud.google.com)
2. Click "Create Project"
3. Name: "Meeting Reminder"
4. Click "Create"

## 2. Enable Google Calendar API

1. In the project, go to **APIs & Services → Library**
2. Search for "Google Calendar API"
3. Click **Enable**

## 3. Configure OAuth Consent Screen

1. Go to **APIs & Services → OAuth consent screen**
2. Choose **External** (or **Internal** if using Google Workspace)
3. App name: "Meeting Reminder"
4. User support email: your email
5. Scopes: add `https://www.googleapis.com/auth/calendar.readonly`
6. Test users: add your Google account email
7. Save

## 4. Create OAuth Client ID

1. Go to **APIs & Services → Credentials**
2. Click **Create Credentials → OAuth client ID**
3. Application type: **Desktop app** (or **macOS**)
4. Name: "Meeting Reminder macOS"
5. Click **Create**
6. Copy the **Client ID**

## 5. Update the App

1. Open `MeetingReminder/Auth/GoogleAuthConfig.swift`
2. Replace `YOUR_CLIENT_ID.apps.googleusercontent.com` with your actual Client ID

## 6. Register URL Scheme

The app uses `com.chrisgmsl22.meetingreminder` as the OAuth callback scheme.
This is already configured in the project. No additional setup needed.
