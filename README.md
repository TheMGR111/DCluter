# DCluter

**CS 329E - Elements of Mobile Computing | Final Project - Checkpoint 2**
*Developer: Martin Rodriguez | Spring 2026*

---

## 📱 Project Description
**DCluter** is an iOS camera-roll cleaning app inspired by Swipewipe. It groups your photos and videos by month, then lets you swipe right to keep or left to delete each item one at a time, making it fast and satisfying to reclaim storage space. The app tracks all-time deletion totals, saves megabytes freed, and reminds you monthly to clean up again.

---

## 🛠 Dependencies & Build Requirements

| Requirement | Value |
| :--- | :--- |
| **Xcode Version** | Xcode 16 or later (tested on Xcode 26.4.1) |
| **Swift Version** | Swift 5.0 language mode (compiler: Swift 6.3.1) |
| **iOS Deployment Target** | iOS 16.0+ |
| **Device Orientation** | Portrait only |
| **Firebase iOS SDK** | Added via Swift Package Manager (SPM) — Xcode resolves automatically on first open |
| **SPM Package URL** | `https://github.com/firebase/firebase-ios-sdk` |
| **SPM Products Used** | `FirebaseAuth`, `FirebaseFirestore` |
| **CocoaPods** | None (no Podfile required) |
| **Other Tools** | None |

> ℹ️ **Note:** The Firebase packages are already declared in `project.pbxproj` and will be resolved automatically when you open the project. You should not need to manually add them.

---

## 🔥 Firebase Project Setup (Required)
The included `GoogleService-Info.plist` is already populated with the project credentials. However, you must ensure the following Firebase features are enabled in your Firebase Console:

* **Authentication** → Sign-in method → Email/Password enabled
* **Firestore Database** → Create database (test mode is fine for grading)

*If you need to test with a fresh account, simply register a new one from the app's registration screen.*

---

## 🧪 Testing Instructions

| Item | Detail |
| :--- | :--- |
| **Recommended Simulator** | iPhone 17 (iOS 26) - Portrait mode only |
| **Real Device** | Strongly recommended for photo library features (simulator has no camera roll) |
| **Test Account** | Register a new account via the in-app Registration screen; enter any valid email and a password (6+ characters) |
| **Photo Library** | On a real device, grant Full Access when prompted. On a simulator, add photos manually via *Device → Photos* |
| **Notifications** | Tap *Allow* on the permission prompt at first launch to enable monthly/weekly reminders |
| **Dark Mode** | Toggle in *Settings → Dark Mode*; preference persists across launches |
| **Profile Photo** | Tap the profile icon (top-left on the Library screen), select a photo, tap *Save Changes* — the icon updates immediately and persists across log-out/log-in |
| **Multiplayer** | Not applicable — single-user app |

---

## 🔄 App Flow Overview

| Screen | How to Reach | Key Actions |
| :--- | :--- | :--- |
| **Login** | App launch | Enter email + password → Login |
| **Register** | Tap "Register" on Login | Email, password, confirm password → Create an Account |
| **Library (Home)** | After login | View months grouped by creation date; tap a month to start swiping |
| **Swipe View** | Tap any month row | Drag card left = **DELETE**, drag right = **KEEP**; or tap the buttons below |
| **Success Screen** | After all cards swiped | Session stats + all-time totals; tap *Return Home* |
| **Profile** | Profile icon (top-left) | Edit name, email, phone, Instagram; upload profile photo |
| **Settings** | Gear icon (top-right) | Toggle Dark Mode; toggle & set notification frequency; view stats; Sign Out |

---

## 📋 Required Feature Checklist

### ⚙️ Settings Screen
Two distinct behaviors are implemented:
1. **Dark Mode Toggle:** Switches the entire app between light and dark color schemes; persisted via `@AppStorage("isDarkMode")` and applied with `preferredColorScheme` at the root view.
2. **Notification Frequency Toggle:** Segmented Picker (Weekly / Monthly) that reschedules local notifications accordingly; persisted via `@AppStorage("notificationFrequency")`.

### 🎨 Custom Design System (Fonts & Colors)
* Custom `DCluterTheme` design system featuring a branded red accent (`#DD3030`).
* Adaptive background and card colors supporting both light and dark modes.
* Uses system `design: .rounded` fonts throughout the interface.
* Semantic coloring: **DELETE** is red, **KEEP** is blue, and success states are green.

### 🚀 Major Elements Used
- [x] **Login/Register Path with Firebase:** Uses FirebaseAuth `Auth.auth().signIn()` and `createUser()` with a live auth-state listener in `AuthViewModel.swift`. Features frontend password-match validation before invoking the API. User profile metadata is stored in FirebaseFirestore.
- [x] **SwiftUI Architecture:** The entire UI is built natively in SwiftUI utilizing `NavigationStack`, `ScrollView`, `LazyVStack`, `ZStack`, a `DragGesture`-based card stack, alongside `@StateObject`, `@EnvironmentObject`, and `@AppStorage` property wrappers.
- [x] **User Profile Media Path:** The Profile screen (`ProfileView.swift`) leverages the native `PhotosPicker` (`PhotosUI`) to select a profile image. Includes interactive text fields for updating name, email, phone, and Instagram handle. Data is saved securely to Firestore, and the profile photo is cached locally at `Documents/profile_<uid>.jpg` to ensure quick reloading on app launch.

### 🛠️ Minor Elements Used
- [x] **Two Additional View Types:**
  1. `Toggle` (Switch) for Dark Mode and Notifications toggles in `SettingsView.swift`.
  2. `Picker` (Segmented style) for the notification frequency selector (Weekly/Monthly) in `SettingsView.swift`.
- [x] **Scroll View (SwiftUI equivalent of Table/Collection View):** `LibraryView.swift` implements a `ScrollView` housing a `LazyVStack` that dynamically renders one `NavigationLink` row per chronological month group — functionally equivalent to a `UITableView` utilizing lazy cell loading.
- [x] **Alerts & Popovers:** Includes native alerts for *Sign-out confirmation* and *Discard Changes confirmation*.
- [x] **Haptics:** Integrates `UIImpactFeedbackGenerator` which fires physical feedback cues on every **DELETE** or **KEEP** button tap inside `SwipeView.swift`.
- [x] **User Defaults / `@AppStorage`:** Persists dark mode preferences, notification frequencies, all-time deletion totals, and cumulative megabytes/bytes saved.
- [x] **Stack Views:** Extensively uses nested `VStack` and `HStack` layouts across every view.
- [x] **Local Notifications Framework:** `NotificationManager.swift` handles `UNUserNotificationCenter` authorization requests at launch. Schedules either a calendar-based trigger (`UNCalendarNotificationTrigger` for the 1st of each month at 10 AM) or a time-interval trigger (`UNTimeIntervalNotificationTrigger` every 7 days) adhering to the user's settings profile.
- [x] **Gesture Recognition:** Employs a native SwiftUI `DragGesture` on the card stack inside `SwipeView.swift`. Real-time drag distance explicitly drives card rotation, structural coordinate offset, and the dynamic opacity overlays of the **DELETE** / **KEEP** labels. A threshold-based snap mechanic smoothly animates the card off-screen upon touch release.
- [x] **Animations:** Incorporates responsive spring animations on interactive card swipes, graceful fade-in transitions on the Success screen, an animated data progress bar, and custom confetti decorations upon cleaning session completion.
- [x] **Multithreading & Concurrency:** `MediaViewModel.swift` safely fetches asset metadata (`PHAssets`) using background threads on `DispatchQueue.global(qos: .userInitiated)` before publishing grouped data structures back to the main queue. Heavy file-size calculations run concurrently on `DispatchQueue.global(qos: .utility)` integrated with a `DispatchGroup`.

---

## 📁 Key Source Files

| File | Responsibility |
| :--- | :--- |
| `DCluter_App.swift` | App entry point — configures Firebase instance, requests notification permissions, and applies the global color scheme. |
| `Views/AuthView.swift` | Combined Login/Register user interface container; establishes the foundational `DCluterTheme` layout rules. |
| `Views/LibraryView.swift` | Primary home interface containing the month-grouped `ScrollView`, profile configuration portal, and real-time statistics bar. |
| `Views/SwipeView.swift` | Interactive card stack interface driving the native `DragGesture`, manual **DELETE** / **KEEP** utility triggers, and session states. |
| `Views/ProfileView.swift` | Detailed user profile metadata form utilizing native `PhotosPicker` frameworks. |
| `Views/SettingsView.swift` | Central control panel for the Dark Mode switch, notification frequency `Picker`, cumulative utility metrics, and session terminations. |
| `Views/SuccessView.swift` | Specialized post-session review summary screen loaded with rewarding data visualizations and UI animations. |
| `ViewModels/AuthViewModel.swift` | Manages global Firebase Auth session states, login tasks, account creation routines, and logout sequences. |
| `ViewModels/MediaViewModel.swift` | Coordinates `PhotoKit` fetch actions, month-grouping filters, file system deletions, size math, and dynamic change observers. |
| `ViewModels/ProfileViewModel.swift` | Handles read/write actions on Firestore profiles alongside disk-based local caching operations for profile images. |
| `Utilities/NotificationManager.swift` | Interacts with `UNUserNotificationCenter` to manage permission requests and automate calendar/interval push schedules. |
