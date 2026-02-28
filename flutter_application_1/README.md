# 📋 OrgFlow: Flutter Org-mode Todo App

Welcome! This is a powerful, Flutter-based Todo application inspired by the **Emacs Org-mode**. It helps you manage tasks hierarchically, track your time, and visualize your schedule through multiple lenses like Agenda, Timeline, and Kanban.

---

## 🚀 Getting Started

If you are new to Flutter, follow these steps to get the app running on your machine.

### Prerequisites
1.  **Install Flutter**: Follow the [Official Flutter Install Guide](https://docs.flutter.dev/get-started/install).
2.  **Verify Setup**: Run `flutter doctor` in your terminal to ensure everything is configured correctly.

### 🏃 How to Run (Development Mode)
To see the app in action while you develop:
1.  Connect a device (or start an emulator/simulator).
2.  Open your terminal in the project folder.
3.  Run:
    ```bash
    flutter run
    ```
    *   **Tip**: Press `r` in the terminal for "Hot Reload" to see changes instantly without restarting!

---

## 🛠️ How to Build (Production)

When you're ready to share your app, you need to "build" it for specific platforms.

### 🪟 Windows (Desktop)
```bash
flutter build windows
```
The executable will be located in `build\windows\x64\runner\Release`.

### 🌐 Web
```bash
flutter build web
```
The files in `build\web` can be hosted on any web server (like GitHub Pages or Netlify).

### 🤖 Android
```bash
flutter build apk
```
The installer (.apk) will be in `build\app\outputs\flutter-apk\app-release.apk`.

### 🍎 iOS / macOS
*Note: Requires a Mac with Xcode installed.*
```bash
# For iOS
flutter build ios
# For macOS
flutter build macos
```

---

## ✨ Features

### 1. Hierarchical Task Management
Organize your thoughts! Create main tasks and add infinite sub-tasks.
- **Tree View**: View your tasks in a structured hierarchy.
- **Collapse/Expand**: Keep your workspace clean by nesting sub-tasks.
- **Deep Focus**: Tap any task to enter the **Task Focus** view for detailed management.
- **Drag & Drop**: Easily reorganize tasks by dragging and dropping.

### 2. Multi-Perspective Visualization
Switch between different views to understand your workload:
- **📅 Agenda**: See today's scheduled tasks and a global list of unfinished TODOs.
  - Configurable sections (Overdue, Due Today, Coming Up)
  - Filter by tags and states
  - View scheduled and deadline tasks
- **⏳ Timeline**: A chronological view of your tasks based on scheduled dates and deadlines.
  - Customizable date range
  - Visual timeline of events
  - Quick access to task details
- **📋 Kanban**: Move tasks through columns based on their state (TODO, WAITING, DONE).
  - Drag-and-drop between columns
  - Customizable column configuration
  - Visual state progression

### 3. Rich Task Metadata
Each task can store more than just a title:
- **Descriptions**: Add detailed notes to any task.
- **Tags**: Categorize tasks with custom tags for easy filtering.
- **Status Cycling**: Quickly cycle through states like `TODO`, `WAITING`, and `DONE`.
- **Dates**: Set **Scheduled** and **Deadline** timestamps with integrated date/time pickers.
- **Closed Date**: Automatically tracks when a task is marked as done.

### 4. ⚙️ Typed Custom Properties
Go beyond basic text! Define global property types in the **Options** tab:
- **Text**: Standard string values.
- **Number**: Numeric values (e.g., Cost, Effort).
- **Boolean**: Yes/No toggles.
- **Options**: Select from a predefined list of values.

Once defined, these properties appear as structured inputs in the Task Detail view.

### 5. 🕒 Time Tracking & Logging
Track exactly how much time you spend on a task:
- **Clocking**: Start/stop a timer on any task to log effort.
- **Activity Log**: Every state change, time log, and comment is automatically recorded in the task's history.
- **Comments**: Add manual notes and comments to track progress.
- **Total Time**: Automatically calculates cumulative time spent on tasks and their subtasks.

### 6. 🤖 AI Task Generation
Harness the power of Google Gemini AI:
- **Natural Language Input**: Describe what you need, and AI generates tasks.
- **Hierarchical Creation**: AI creates parent tasks with appropriate subtasks.
- **API Key Management**: Securely store your Gemini API key in preferences.
- **JSON Output**: Tasks are structured and ready to use.

### 7. 💾 Data Persistence & Portability
Your data is always safe and portable:
- **Markdown Format**: All tasks are saved in human-readable Markdown.
- **Auto-Save**: Changes are automatically persisted to local storage.
- **Export/Import**: Backup or share your tasks via Markdown files.
- **Cross-Platform**: Data works across all supported platforms.

### 8. 🎨 Customization & Preferences
Make OrgFlow work your way:
- **Custom TODO States**: Define your own workflow states beyond TODO/DONE.
- **State Colors**: Assign unique colors to each state for visual recognition.
- **Done States**: Configure which states represent completion.
- **Kanban Columns**: Customize which states appear on the Kanban board.
- **Agenda Sections**: Create custom agenda views with date ranges and filters.
- **Global Tags**: Define commonly used tags for quick assignment.
- **Property Definitions**: Set up typed properties for consistent metadata.

### 9. 🌓 Modern UI & Themes
- **Material 3**: Clean, modern interface using the latest Flutter design standards.
- **Dark Mode**: Fully supports system dark/light modes.
- **Custom Fonts**: Uses Google Fonts (Outfit) for excellent readability.
- **Glass Morphism**: Beautiful translucent card designs.
- **Smooth Animations**: Polished transitions and micro-interactions.

---

## 📱 Navigation Guide

### Main Views

| Tab | Description |
|-----|-------------|
| 🌳 **Tree** | The main hierarchical task list. Add, edit, and organize tasks. |
| 📅 **Agenda** | Dashboard view of upcoming and current tasks. |
| ⏳ **Timeline** | Chronological overview of scheduled items. |
| 📋 **Kanban** | Board view for visual task state management. |
| ⚙️ **Options** | Configure preferences, states, tags, and AI settings. |

### Task Actions

| Action | How To |
|--------|--------|
| Add Task | Tap the + button or use "Add Child" on any task |
| Edit Task | Tap the task content or pencil icon |
| Delete Task | Swipe left or use delete button in Task Detail view |
| Change State | Tap the state badge to cycle through states |
| Clock In/Out | Use the play/stop button on a task |
| Add Subtask | Use "Add Child" option on parent task |
| Move Task | Drag and drop in Kanban view |

---

## 🧪 Running Tests
To ensure the logic is working correctly:
```bash
flutter test
```

---

## 📦 Dependencies

OrgFlow uses the following key packages:

| Package | Version | Purpose |
|---------|---------|---------|
| flutter | sdk | Core framework |
| provider | ^6.1.2 | State management |
| uuid | ^4.5.2 | Unique ID generation |
| intl | ^0.20.2 | Internationalization |
| flutter_colorpicker | ^1.1.0 | Color selection UI |
| google_fonts | ^6.3.3 | Custom typography |
| path_provider | ^2.1.5 | File system access |
| path | ^1.9.1 | Path manipulation |
| file_picker | ^10.3.8 | File import/export |
| animations | ^2.0.11 | UI transitions |
| google_generative_ai | ^0.4.7 | Gemini AI integration |
| cupertino_icons | ^1.0.8 | iOS-style icons |

---

## 🏗️ Architecture Overview

### Data Models
- **[`OrgNode`](lib/org_node.dart)**: Core task entity with hierarchy, timestamps, and metadata
- **[`TimeLog`](lib/org_node.dart)**: Clock in/out time tracking
- **[`LogEntry`](lib/org_node.dart)**: Activity history entries
- **[`AgendaSection`](lib/agenda_models.dart)**: Configurable agenda view sections
- **[`PropertyDefinition`](lib/property_models.dart)**: Typed custom property schema

### State Management
- **[`NodeManager`](lib/node_manager.dart)**: Central state manager using Provider pattern
- Handles all CRUD operations, persistence, and business logic

### Views
- **[`OrgNodeWidget`](lib/org_node_widget.dart)**: Tree view task rendering
- **[`TaskDetailView`](lib/task_detail_view.dart)**: Detailed task editing
- **[`AgendaView`](lib/agenda_view.dart)**: Agenda dashboard
- **[`TimelineView`](lib/timeline_view.dart)**: Timeline visualization
- **[`KanbanView`](lib/kanban_view.dart)**: Kanban board
- **[`OptionsView`](lib/options_view.dart)**: Preferences and settings

### Services
- **[`AIService`](lib/ai_service.dart)**: Google Gemini AI integration
- **[`PersistenceManager`](lib/persistence_manager.dart)**: Markdown file I/O

---

## 🐛 Troubleshooting

### Common Issues

**App won't start**
- Ensure Flutter is properly installed: `flutter doctor`
- Run `flutter pub get` to install dependencies

**Data not saving**
- Check app has storage permissions
- On web, data persistence is limited (storage disabled)

**AI not working**
- Verify your Gemini API key is entered in Options
- Check internet connection

---

Enjoy your productivity journey with Flutter and OrgFlow! 🚀
