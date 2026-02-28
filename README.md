# 📋 OrgFlow: Flutter Org-mode Todo App

A powerful, cross-platform Todo application inspired by **Emacs Org-mode**, built with Flutter. OrgFlow helps you manage tasks hierarchically, track your time, visualize your schedule, and boost productivity through multiple perspectives.

![Flutter Version](https://img.shields.io/badge/Flutter-3.10+-blue.svg)
![License](https://img.shields.io/badge/License-MIT-green.svg)

---

## 🌟 Features Overview

### Core Features

| Feature | Description |
|---------|-------------|
| 🌳 **Hierarchical Tasks** | Create tasks with infinite nesting levels |
| 📅 **Multiple Views** | Agenda, Timeline, Kanban, and Tree views |
| ⏱️ **Time Tracking** | Built-in clocking and time logging |
| 🤖 **AI Task Generation** | Generate tasks using Google Gemini AI |
| 🏷️ **Tags & Properties** | Rich metadata for task organization |
| 💾 **Markdown Export** | Portable data format |
| 🎨 **Customizable States** | Define your own workflow states |
| 🌓 **Dark/Light Mode** | Full theme support |

---

## 🚀 Getting Started

### Prerequisites

- **Flutter SDK** (3.10 or higher): [Installation Guide](https://docs.flutter.dev/get-started/install)
- **Dart SDK** (included with Flutter)

### Verify Setup

```bash
flutter doctor
```

### Running the App

```bash
cd flutter_application_1
flutter pub get
flutter run
```

---

## 📁 Project Structure

```
flutter_application_1/
├── lib/
│   ├── main.dart                 # App entry point & theme
│   ├── org_node.dart             # Core data models
│   ├── node_manager.dart         # State management
│   ├── org_node_widget.dart      # Tree view widgets
│   ├── task_detail_view.dart     # Task focus view
│   ├── agenda_view.dart          # Agenda dashboard
│   ├── timeline_view.dart        # Timeline visualization
│   ├── kanban_view.dart          # Kanban board
│   ├── options_view.dart         # Settings & preferences
│   ├── ai_service.dart           # Gemini AI integration
│   ├── persistence_manager.dart  # Data persistence
│   ├── agenda_models.dart        # Agenda configuration
│   ├── property_models.dart      # Custom property types
│   └── glass_card.dart           # UI components
├── test/                         # Unit tests
├── android/                      # Android platform files
├── ios/                          # iOS platform files
├── web/                          # Web platform files
├── windows/                      # Windows platform files
├── macos/                        # macOS platform files
└── linux/                        # Linux platform files
```

---

## 🛠️ Building for Production

### Windows (Desktop)
```bash
flutter build windows
```
Output: `build\windows\x64\runner\Release`

### Web
```bash
flutter build web
```
Output: `build\web` (host on any static server)

### Android
```bash
flutter build apk
```
Output: `build\app\outputs\flutter-apk\app-release.apk`

### iOS / macOS (Requires Mac with Xcode)
```bash
# iOS
flutter build ios

# macOS
flutter build macos
```

---

## 📱 Feature Details

### 1. Hierarchical Task Management
- **Infinite Nesting**: Create sub-tasks within sub-tasks
- **Tree View**: Visualize task hierarchy with indentation
- **Expand/Collapse**: Keep your workspace organized
- **Drag & Drop**: Reorganize tasks easily

### 2. Multi-Perspective Views
- **📅 Agenda**: Dashboard with customizable sections (Overdue, Today, Upcoming)
- **⏳ Timeline**: Chronological view of scheduled tasks and deadlines
- **📋 Kanban**: Board view with drag-and-drop between columns
- **🌳 Tree**: Classic hierarchical task list

### 3. Rich Task Properties
Each task supports:
- **Title & Description**: Detailed task information
- **TODO States**: Customizable workflow states (TODO, WAITING, DONE, etc.)
- **Tags**: Categorize with multiple tags
- **Scheduled Date**: When to start working
- **Deadline Date**: When task is due
- **Custom Properties**: Typed metadata (Text, Number, Boolean, Options)

### 4. Time Tracking
- **Clock In/Out**: Track time spent on tasks
- **Automatic Logging**: All state changes are recorded
- **Total Time Calculation**: View cumulative time per task
- **History Log**: Complete activity audit trail

### 5. AI Task Generation
- **Gemini Integration**: Generate tasks from natural language
- **Hierarchical Creation**: AI creates sub-tasks automatically
- **API Key Configuration**: Secure key storage in preferences

### 6. Data Persistence
- **Markdown Format**: Human-readable, portable data
- **Auto-Save**: Automatic persistence to local storage
- **Import/Export**: Backup and restore your tasks
- **Cross-Platform**: Works on all supported platforms

---

## 🧪 Testing

```bash
flutter test
```

---

## 📝 Dependencies

Key packages used:

| Package | Purpose |
|---------|---------|
| `provider` | State management |
| `uuid` | Unique identifiers |
| `intl` | Date/time formatting |
| `path_provider` | File system access |
| `file_picker` | File import/export |
| `google_generative_ai` | Gemini AI integration |
| `flutter_colorpicker` | Color selection |
| `google_fonts` | Typography |
| `animations` | UI transitions |

---

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

---

## 📄 License

This project is licensed under the MIT License.

---

## 🙏 Acknowledgments

- Inspired by [Emacs Org-mode](https://orgmode.org/)
- Built with [Flutter](https://flutter.dev/)
- AI powered by [Google Gemini](https://deepmind.google/technologies/gemini/)

---

Enjoy your productivity journey with **OrgFlow**! 🚀
