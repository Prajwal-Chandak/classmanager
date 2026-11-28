# 🎓 Class Tracker – Native Android Mobile Application

A professional, local-first Android mobile application engineered with **Flutter**, **Dart**, and **SQLite**, designed specifically for **III Semester Section D, Computer Science & Engineering, New Horizon College of Engineering (NHCE)**.

---

## 🏛️ Application Identity & Institutional Context

| Parameter | Value |
| :--- | :--- |
| **Application Name** | Class Tracker |
| **Institution** | New Horizon College of Engineering (NHCE) |
| **Department** | Computer Science and Engineering (CSE) |
| **Class & Section** | III Semester – Section D |
| **Building Block** | NSCB |
| **Room Number** | Room A101 |
| **Database Architecture** | Local-First SQLite (`class_tracker.db`) |
| **Offline Capability** | 100% Fully Offline (Zero cloud/Firebase dependency) |

---

## 🚀 Key Features & Architectural Highlights

### 1. 📊 Main Dashboard
- **Institutional Branding**: Displays Class name, Department, College, Block & Room.
- **Horizontal Task Switcher**: Seamless 1-tap chip selector to switch between active tasks or create new ones.
- **Live Visual Metrics**: Circular progress indicator, linear completion bar, and dynamic status counts (Total, Present/Submitted, Absent/Pending, Remarks count).
- **Interactive Student Tiles**:
  - Color-coded left status accent.
  - Tactile checkbox for 2-state tasks (Present/Absent).
  - Elegant dropdown picker for multi-state tasks (Submitted/Late/Not submitted).
  - Quick remark preview indicator (💬 *Late*, *On duty*, *Sick leave*).
- **Fast Filter & Search Bar**: Search dynamically by Student Name, USN, or Remarks. Sort by Original Order, USN, or Name.

### 2. 👥 Complete Student Roster (All 62 Students Preserved)
- Preloaded with all 62 original students from `III Sem D Sec – Class Tracker (2).html`.
- Full CRUD: Add new students, edit names & USNs, delete with safety confirmation.
- Student Profile Sheet: Tap any student to view their complete performance and attendance history across all tasks.

### 3. 📝 Comprehensive Task Management
- Support for multiple independent tasks with independent records.
- **Predefined Templates**:
  - **Attendance**: Present / Absent (Checkbox mode, default: Present)
  - **Assignment**: Submitted / Not submitted (Checkbox mode, default: Not submitted)
  - **Fees**: Paid / Pending (Checkbox mode, default: Pending)
  - **Submission**: Submitted / Late / Not submitted (Dropdown mode, default: Not submitted)
  - **Form / Permission**: Received / Pending (Checkbox mode, default: Pending)
- **Custom Tasks**: Create tasks with custom names, dates, and comma-separated options.
- **Data Protection**: Prevent deleting the last remaining task; reset task statuses only after confirmation.

### 4. 🖨️ PDF Generation, Native Print & Sharing
- **1-Page (2 Halves / 2 Columns) Compact Layout**: Splits all 62 students neatly across two side-by-side columns to fit the entire class onto a single A4 page.
- **Consolidated All-Tasks Report**: Generates multi-column tables showing all tasks in a single document.
- **Pending Only Filter**: Export only the students who have not yet submitted or are absent.
- **Android Print Spooler Integration**: Print directly to Wi-Fi/Bluetooth printers.
- **Native Android Sharing**: Share the generated PDF directly via WhatsApp, Gmail, Drive, Bluetooth, or Telegram along with a formatted WhatsApp text summary.

### 5. 🎯 Advanced Smart Groups & Projects Management System
A complete, institutional-grade Project & Group Management suite embedded right inside Class Tracker:
- **12 Built-in Activity Templates**: Mini Project, Major Project, Community Project, Lab Groups, Seminar, Presentation, Assignment, Hackathon, Competition, Classroom Activity, Industrial Visit, Custom Activity.
- **5 Smart Grouping Algorithms**:
  1. *Manual Grouping*: Multi-select students with live search, assign leaders, swap members, split/merge groups.
  2. *Automatic Random Grouping*: Distribute by group count or preferred size with lock/pin, keep-together, and separate-student constraints.
  3. *Sequential Grouping*: Partition by original roster order, alphabetical name order, or USN order.
  4. *Balanced Grouping*: Snake-draft allocation based on student scores or skill metrics entered by the user.
  5. *Group Reuse*: Clone allocations, names, or custom columns from any existing activity into a new one.
- **5 Dynamic Workspace Views**:
  - **Group Cards View**: Expandable cards showing team members, leader stars, status tags, progress bars, and project titles.
  - **Spreadsheet / Matrix View**: Notion-style horizontal scrolling table with a sticky Group column and editable custom columns.
  - **Student Allocation View**: Complete class roster filtered by All, Assigned, or Unassigned with 1-tap quick assignment.
  - **Kanban Board View**: Drag-and-drop style stage tracking (*Not Started* → *In Progress* → *Review* → *Submitted* → *Evaluated*).
  - **Compact List View**: Dense view for high-volume activities.
- **Spreadsheet-Grade Custom Columns**: Text, Number, Decimal, Date, Checkbox, Dropdown, Rating, Marks, URL, and Formula.
- **Milestone Checklist & Auto-Progress**: Dynamic percentage calculation as milestones are toggled.
- **Weighted Evaluation & Rubric Scoring**: Configurable criteria with max marks and auto-calculated totals.
- **RFC-4180 CSV Engine & Multi-Format PDF Export**:
  - Import allocations from CSV with intelligent USN validation, unknown student flags, and duplicate detection.
  - Export beautiful NHCE-branded PDF group rosters, marks sheets, and unassigned student reports.

### 6. 💾 Database Safety, Backup & Restore
- Full SQLite database with relational foreign keys and cascading deletes (Schema v2 with 10 dedicated activity tables).
- **JSON Backup**: Export the entire database (students, tasks, records, activities, groups, custom columns, milestones, evaluations) into a JSON backup file.
- **JSON Restore**: Pick any backup file to restore the entire database instantly.
- **CSV Export & Import**: Export clean rosters or group allocations for spreadsheets.
- **Factory Reset**: Revert back to the original 62 students and default attendance task with confirmation.

---

## 📁 Project Directory Structure

```text
Class tracker/
├── android/                             # Android native configuration
│   ├── app/
│   │   ├── src/main/
│   │   │   ├── AndroidManifest.xml      # App permissions, name, launcher activity
│   │   │   ├── kotlin/.../MainActivity.kt
│   │   │   └── res/                     # App launcher icons, splash themes & colors
│   │   │       ├── mipmap-*/ic_launcher.png
│   │   │       ├── values/styles.xml, colors.xml
│   │   │       └── values-night/styles.xml
│   │   └── build.gradle                 # compileSdk 34, minSdk 21
│   ├── build.gradle
│   ├── settings.gradle
│   └── gradle/wrapper/gradle-wrapper.properties
├── assets/
│   ├── initial_students.json            # Seed data for all 62 students
│   └── icon/app_icon.png                # High-res application icon
├── lib/
│   ├── main.dart                        # App entry point, MultiProvider setup
│   ├── database/
│   │   ├── app_database.dart            # SQLite database helper (Schema v2 with 10 group tables)
│   │   └── initial_seed.dart            # 62 students & default attendance task
│   ├── models/
│   │   ├── student.dart                 # Student entity
│   │   ├── task_model.dart              # Task entity, presets, quick comments
│   │   ├── task_record.dart             # Status & remark record entity
│   │   ├── class_info.dart              # College, dept, room, block metadata
│   │   ├── report_data.dart             # Analytics & stats data transfer objects
│   │   ├── activity_model.dart          # Activity entity & 12 predefined templates
│   │   ├── group_model.dart             # Group entity with title, guide, links, status
│   │   ├── group_member.dart            # Group membership with leader designation
│   │   ├── custom_column_model.dart     # Dynamic Notion/Spreadsheet custom columns
│   │   ├── milestone_model.dart         # Milestones & completion tracking
│   │   ├── evaluation_model.dart        # Weighted evaluation rubric & scoring
│   │   └── activity_history_model.dart  # Audit event history logging
│   ├── providers/
│   │   ├── class_tracker_provider.dart  # Central tasks & attendance state
│   │   ├── groups_provider.dart         # Groups & Projects management reactive state
│   │   └── theme_provider.dart          # Theme switcher (Light/Dark/System)
│   ├── screens/
│   │   ├── main_navigation_screen.dart  # 6-tab Material 3 navigation container
│   │   ├── dashboard_screen.dart        # Primary tracking dashboard
│   │   ├── tasks_screen.dart            # Task management & creation
│   │   ├── students_screen.dart         # Student roster & individual profiles
│   │   ├── history_screen.dart          # Task history & student breakdown
│   │   ├── reports_screen.dart          # Visual charts & completion analytics
│   │   ├── settings_screen.dart         # Themes, class info, backup/restore
│   │   └── groups/                      # Groups & Projects management screens
│   │       ├── groups_dashboard_screen.dart # Activities hub, metrics & search
│   │       ├── activity_detail_screen.dart  # 5-view workspace (Cards, Sheet, Kanban, Roster, Compact)
│   │       ├── activity_form_screen.dart    # Activity creation & template selector
│   │       ├── group_detail_screen.dart     # Individual team editing & evaluation
│   │       └── group_generator_screen.dart  # 5-algorithm smart group generator
│   ├── services/
│   │   ├── preferences_service.dart     # SharedPreferences storage
│   │   ├── pdf_service.dart             # High-quality attendance & task PDF generator
│   │   ├── groups_pdf_service.dart      # Multi-format NHCE branded groups PDF generator
│   │   ├── csv_service.dart             # RFC-4180 CSV parser & export/import engine
│   │   ├── print_share_service.dart     # Native Android print & share dispatcher
│   │   └── backup_restore_service.dart  # Full SQLite JSON backup/restore & CSV export
│   ├── theme/
│   │   ├── app_colors.dart              # Notion/Linear palette, status colors
│   │   └── app_theme.dart               # Material 3 light & dark themes
│   └── widgets/
│       ├── student_tile.dart            # Tactile student row with checkbox/dropdown
│       ├── stats_card.dart              # Dashboard circular progress card
│       ├── comment_dialog.dart          # Quick preset comment modal
│       ├── task_dialog.dart             # Task creation/editing modal
│       ├── student_dialog.dart          # Student creation/editing modal
│       ├── pdf_options_sheet.dart       # Print/Download/Share bottom sheet
│       ├── status_badge.dart            # Pill badge for statuses
│       └── groups/                      # Groups UI components
│           ├── group_card.dart          # Expandable group card with leader & chips
│           ├── spreadsheet_view.dart    # Sticky-column interactive spreadsheet table
│           ├── kanban_view.dart         # Multi-column Kanban board by stage
│           ├── student_allocation_view.dart # Class allocation roster with quick assign
│           ├── compact_groups_view.dart # Dense group listing
│           ├── custom_column_dialog.dart# Custom column creator/editor
│           ├── milestones_dialog.dart   # Milestone checklist & progress dialog
│           ├── evaluation_dialog.dart   # Rubric scoring & marks dialog
│           ├── csv_import_dialog.dart   # CSV preview & student matcher modal
│           └── groups_pdf_sheet.dart    # Groups PDF report selector
├── test/
│   ├── unit_test.dart                   # Roster integrity & task logic tests
│   └── groups_test.dart                 # Group generation, CSV & template tests
├── .github/workflows/
│   └── build-apk.yml                    # Automated GitHub Actions APK/AAB builder
├── build_apk.bat                        # 1-click Windows batch build script
├── build_apk.ps1                        # 1-click PowerShell build script
├── pubspec.yaml                         # Flutter dependencies configuration
└── README.md                            # Comprehensive documentation
```

---

## 🛠️ How to Build the APK & AAB

You have two convenient options to build the installable `.apk` file:

### Option A: 1-Click Cloud Build via GitHub Actions (Zero Local Setup)
1. Initialize a git repository in this folder and push to GitHub:
   ```bash
   git init
   git add .
   git commit -m "Initial commit of Class Tracker Flutter app"
   git branch -M main
   git remote add origin https://github.com/<your-username>/class-tracker.git
   git push -u origin main
   ```
2. Navigate to your repository on GitHub and click the **Actions** tab.
3. The **Build Android APK and AAB** workflow will run automatically on GitHub's Ubuntu runners.
4. When finished (~3 minutes), download the artifacts:
   - `class-tracker-release-apk` (`app-release.apk`)
   - `class-tracker-release-aab` (`app-release.aab`)

### Option B: Local Build on Windows
If Flutter SDK and Android Studio/SDK are installed on your machine:
1. Double-click `build_apk.bat` or run:
   ```powershell
   flutter pub get
   flutter build apk --release
   flutter build appbundle --release
   ```
2. Output locations:
   - **Release APK**: `build/app/outputs/flutter-apk/app-release.apk`
   - **Debug APK**: `build/app/outputs/flutter-apk/app-debug.apk`
   - **App Bundle**: `build/app/outputs/bundle/release/app-release.aab`

---

## 📱 How to Install the APK on Your Samsung / Android Smartphone

1. **Transfer the APK to your phone**:
   - Send `app-release.apk` to yourself on **WhatsApp**, **Google Drive**, **Telegram**, or connect via USB cable and copy it to the **Downloads** folder on your Samsung device.
2. **Open the APK on your phone**:
   - Open the **My Files** app (or Files by Google) on your Samsung phone.
   - Go to **Downloads** or **Installation Files (APK)**.
   - Tap `app-release.apk`.
3. **Allow Installation from Unknown Sources**:
   - Android will display a security prompt: *"For your security, your phone is not allowed to install unknown apps from this source"*.
   - Tap **Settings**.
   - Toggle **Allow from this source** to **ON**.
   - Tap the Back button.
4. **Complete Installation**:
   - Tap **Install**.
   - Once installed, tap **Open**.
5. **Ready to Use**:
   - The application launches with the custom **Class Tracker** icon, displaying **III Sem D Sec** with all 62 students and the **Attendance** task ready for tracking!
