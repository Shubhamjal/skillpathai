# SkillPathAI

**AI-Powered Student Career Guidance, Learning Roadmap, and Study Management Platform**  
*Built for **SIC 2026** with a **local-first** Flutter architecture and **LM Studio** local LLM inference.*

![Framework](https://img.shields.io/badge/Framework-Flutter-02569B?logo=flutter&logoColor=white)
![Language](https://img.shields.io/badge/Language-Dart%20%5E3.13.4-0175C2?logo=dart&logoColor=white)
![UI](https://img.shields.io/badge/UI-Material%203-6558E8)
![State](https://img.shields.io/badge/State-Provider-blue)
![Storage](https://img.shields.io/badge/Storage-SharedPreferences-informational)
![AI%20Runtime](https://img.shields.io/badge/AI%20Runtime-LM%20Studio-purple)
![Model](https://img.shields.io/badge/Model-Qwen3--VL--4B-green)

---

## Table of Contents

1. [Project Overview](#1-project-overview)
2. [Technology Stack](#2-technology-stack)
3. [System Architecture](#3-system-architecture)
4. [Complete Application Workflow](#4-complete-application-workflow)
5. [Local AI Integration — LM Studio](#5-local-ai-integration--lm-studio)
6. [Data Flow and Diagrams](#6-data-flow-and-diagrams)
7. [Data Models & Storage Schema](#7-data-models--storage-schema)
8. [Project Directory Structure](#8-project-directory-structure)
9. [Installation & Development Requirements](#9-installation--development-requirements)
10. [LM Studio Configuration Guide](#10-lm-studio-configuration-guide)
11. [Security and Privacy](#11-security-and-privacy)
12. [Error Handling and Troubleshooting](#12-error-handling-and-troubleshooting)
13. [Testing](#13-testing)
14. [Current Development Status](#14-current-development-status)
15. [Limitations](#15-limitations)
16. [Future Development Roadmap](#16-future-development-roadmap)
17. [Project Information](#17-project-information)

---

## 1. Project Overview

### What is SkillPathAI?

**SkillPathAI** is a cross-platform Flutter application designed to help students bridge the gap between academic learning and career readiness. Using a locally hosted large language model served by **LM Studio**, it turns a student's profile, current skills, career goals, and daily study availability into personalized:

- Career guidance and project recommendations
- Technical skill-gap analyses
- Structured, multi-phase learning roadmaps
- Actionable daily study tasks
- 7-day study schedules mapped onto an interactive calendar
- Progress metrics computed directly from persisted local data

### Why Is This Project Needed?

Students commonly struggle with:

- **Information overload**: Thousands of tutorials exist without a clear, ordered learning sequence.
- **Disconnected tools**: Notes, to-do lists, calendars, skill trackers, and AI chatbots rarely share context.
- **Generic AI advice**: Standalone chatbots do not automatically know a student's semester, skill proficiency, active roadmap, or daily available hours.
- **Cloud API costs & privacy concerns**: Paid LLM APIs introduce recurring cost and require sending personal academic data to third-party cloud servers.

### How SkillPathAI Addresses These Problems

- **Context-aware local AI**: Every chat message and structured generation request automatically injects the student's live profile, skills, roadmap completion, and pending tasks.
- **Human-in-the-loop workflow engine**: AI never writes directly to application state or storage. Generated roadmaps, tasks, study plans, and skill recommendations are validated against strict schemas and shown in editable preview screens before the user approves saving them.
- **Local-first persistence**: Student data, skills, roadmaps, tasks, study plans, AI configuration, theme preference, and recent chat history are stored locally using `SharedPreferences` and JSON serialization—no Firebase, no login wall, and no cloud database dependency.

### Target Users

- University and college students preparing for software, mobile, backend, data, or AI/ML careers
- Self-taught learners structuring a study routine around limited daily hours
- Students seeking private, zero-API-cost AI mentorship powered by a laptop-hosted model

### Main Objectives & Expected Outcomes

- Guide students from onboarding through career-aligned roadmap execution inside one unified workspace
- Reduce repetitive prompting by maintaining centralized student context
- Enforce reliable, validated AI output so malformed LLM responses do not corrupt app data
- Run seamlessly across desktop (Windows) and mobile (Android) form factors with responsive navigation

### Why Local AI?

- **Zero per-token API cost** for students and evaluators
- **Data locality**: Student profiles, roadmaps, and chat messages stay between the user's Flutter device and their own LM Studio host
- **Configurable model runtime**: Users can swap models or server URLs directly in the app without rebuilding
- **Educational transparency**: Evaluators and students can inspect live OpenAI-compatible HTTP calls and LM Studio server logs

---

## 2. Technology Stack

All versions below are verified against [`pubspec.yaml`](pubspec.yaml) and [`pubspec.lock`](pubspec.lock).

### Core Stack

| Layer | Technology | Details |
|-------|------------|---------|
| **Frontend Framework** | Flutter (Material Design 3) | Responsive desktop, tablet, and mobile layouts |
| **Language** | Dart (`^3.13.4`) | Null-safe strongly typed application code |
| **State Management** | `provider` + `ChangeNotifier` | Centralized `AppProvider`, `TaskProvider`, `StudyPlanProvider`, `AIConnectionManager` |
| **Local Persistence** | `shared_preferences` | JSON-encoded key-value storage via `LocalStorageService` |
| **Local AI Runtime** | LM Studio | OpenAI-compatible HTTP inference server |
| **Default AI Model** | `qwen/qwen3-vl-4b` | Configurable at runtime via AI Settings |
| **Target Platforms** | Android & Windows (primary) | Flutter platform scaffolding also present for iOS, macOS, Linux, and Web |

### Verified Dependencies (`pubspec.yaml`)

| Package | Version Constraint | Purpose in SkillPathAI |
|---------|--------------------|------------------------|
| `provider` | `^6.1.6` | Registers and distributes `AppProvider`, `TaskProvider`, `StudyPlanProvider`, `AIConnectionManager`, and `AIService` |
| `shared_preferences` | `^2.5.6` | Persists profile, skills, roadmap, roadmap metadata, tasks, study plans, AI config, AI conversations, and theme mode |
| `http` | `^1.7.0` | Communicates with LM Studio OpenAI-compatible endpoints (`/models`, `/chat/completions`) |
| `intl` | `^0.20.3` | Formats dates, deadlines, timestamps, and connection check logs |
| `table_calendar` | `^3.3.0` | Powers the interactive monthly/weekly calendar in `CalendarScreen` |
| `cupertino_icons` | `^1.0.8` | Default Flutter icon package dependency |
| `flutter_lints` *(dev)* | `^6.0.0` | Static analysis rules enabled in `analysis_options.yaml` |
| `flutter_test` *(dev)* | Flutter SDK | Unit testing framework used in `test/widget_test.dart` |

> **Note on unused technologies**: This repository does **not** use Firebase, SQLite, Drift, Hive, Dio, Riverpod, or paid cloud AI SDKs. All persistence uses `SharedPreferences`, and all AI networking uses the `http` package.

### Local AI API Configuration

| Setting | Default / Pattern | Notes |
|---------|-------------------|-------|
| **Base URL** | `http://YOUR_LOCAL_IP:1234/v1` | Configurable in **Settings → Local AI Configuration**; auto-appends `/v1` if omitted |
| **Chat Completions Endpoint** | `{baseUrl}/chat/completions` | OpenAI-compatible `POST` endpoint |
| **Models Endpoint** | `{baseUrl}/models` | `GET` endpoint used for reachability and loaded model checks |
| **Model Identifier** | `qwen/qwen3-vl-4b` | Editable and selectable from detected server models |
| **Connection Timeout** | `15 seconds` | Used for `/models` reachability checks |
| **Receive Timeout** | `180 seconds` | Allows slower local CPU/quantized model inference |

---

## 3. System Architecture

SkillPathAI follows a **layered, modular, local-first architecture** that separates presentation, state, AI orchestration, validation workflows, and persistence.

```text
USER INTERFACE (Material 3 Responsive Shell)
       |
       v
FLUTTER SCREENS & WIDGETS
(Dashboard, Roadmap, Tasks, Planner, AI Assistant, Skills, Progress, Settings)
       |
       +----------------------------------+
       |                                  |
       v                                  v
STATE MANAGEMENT (Provider)        WORKFLOW ENGINE (lib/workflows/)
- AppProvider                      - RoadmapWorkflow + RoadmapValidator
- TaskProvider                     - TaskWorkflow + TaskValidator
- StudyPlanProvider                - StudyPlanWorkflow + StudyPlanValidator
- AIConnectionManager                     |
       |                                  v
       v                           AI SERVICE LAYER (lib/core/ai/)
LOCAL SERVICES                     - AIService
- LocalStorageService              - AIContextManager
- LMStudioSettingsService          - AIPromptManager
       |                           - AIClient
       v                                  |
SHARED PREFERENCES (JSON)                 v
(Profile, Skills, Roadmap,         LM STUDIO LOCAL SERVER
 Tasks, Study Plans, AI Config,    (OpenAI-compatible /v1 API)
 Conversations, Theme Mode)               |
                                          v
                                   LOCAL AI MODEL (qwen/qwen3-vl-4b)
                                          |
                                          v
                                   JSON EXTRACTION & SCHEMA VALIDATION
                                          |
                                          v
                                   USER PREVIEW & EXPLICIT APPROVAL
                                          |
                                          v
                                   PROVIDER -> LOCAL STORAGE -> UPDATED UI
```

### Layer Responsibilities

| Layer | Location | Responsibility |
|-------|----------|----------------|
| **Entry & Theme** | `lib/main.dart`, `lib/app.dart`, `lib/core/theme/` | Initializes `LocalStorageService`, hydrates all providers in parallel via `Future.wait`, creates `AIService.withStorage`, configures `MultiProvider`, and persists Material 3 Light/Dark theme preference |
| **Navigation Shell** | `lib/navigation/app_shell.dart`, `lib/widgets/app_*.dart` | Adaptive layout: `AppSidebar` (≥1000 px), `NavigationRail` (650–999 px), and 5-item `AppBottomNavigation` (<650 px) plus `AppTopBar` |
| **Models** | `lib/models/` | Immutable Dart data classes with defensive `fromJson`, `toJson`, and `copyWith` methods |
| **State Management** | `lib/providers/` | Holds live in-memory state, computes statistics, enforces duplicate checks, syncs changes to `LocalStorageService`, and calls `notifyListeners()` |
| **Services** | `lib/services/` | Abstracts `SharedPreferences` JSON persistence (`LocalStorageService`) and LM Studio settings/diagnostics (`LMStudioSettingsService`) |
| **Local AI Core** | `lib/core/ai/` | URL normalization, HTTP transport, `<think>` tag stripping, `response_format` fallback, connection state tracking, context compilation, centralized prompts/schemas, and JSON extraction |
| **Workflow Engine** | `lib/workflows/` | Orchestrates structured AI generation, validates JSON bounds/types, discards untrusted AI IDs, generates local unique IDs, and returns drafts for preview |
| **Presentation** | `lib/screens/`, `lib/widgets/` | Responsive screens, dialogs, filters, calendar UI, chat UI, editable preview screens, and reusable cards/headers |

### Why Modular Architecture?

- **Testability**: Validators, `AIConfig`, models, and JSON extraction can be unit-tested independently without spinning up UI or a live LLM server.
- **Safety**: Putting validation inside `lib/workflows/` guarantees malformed LLM output never mutates `AppProvider`, `TaskProvider`, or `StudyPlanProvider`.
- **Replaceability**: Switching from LM Studio to another OpenAI-compatible runtime or upgrading `LocalStorageService` to a database requires changing only the service layer.

---

## 4. Complete Application Workflow

### A. Application Initialization

1. `main()` calls `WidgetsFlutterBinding.ensureInitialized()`.
2. `LocalStorageService.initialize()` obtains the `SharedPreferences` instance.
3. `AppProvider`, `TaskProvider`, and `StudyPlanProvider` initialize concurrently via `Future.wait(...)`:
   - `AppProvider` loads the saved student profile, skills (seeding starter defaults if none exist), roadmap phases (seeding starter defaults if none exist), and roadmap title/description metadata.
   - `TaskProvider` loads persisted standalone tasks.
   - `StudyPlanProvider` loads persisted study plans and sessions.
4. `AIService.withStorage(storage)` loads saved `AIConfig` (or defaults) and binds a single shared `AIClient` to `AIConnectionManager`.
5. `SkillPathApp` restores the saved theme mode (`light`, `dark`, or system default) and renders `SplashScreen`.
6. After a 2-second fade animation, `SplashScreen` routes to:
   - `AppShell` if `AppProvider.hasStudentProfile` is `true`
   - `OnboardingScreen` if no profile exists yet

### B. Student Onboarding & Profile Editing

`OnboardingScreen` is used both for first-time onboarding and later editing (`isEditing: true` launched from **Settings → Student Profile**). It collects:

| Category | Fields Actually Implemented |
|----------|-----------------------------|
| **Personal Information** | Full Name *(required)*, Age *(validated 10–100)*, Date of Birth *(date picker, auto-fills age if empty)*, Location |
| **Education** | College / University, Degree, Branch / Specialization, Current Semester, Graduation Year *(validated 2000–2045)* |
| **Career Information** | Career Goal, Preferred Job Role, Preferred Technology / Domain *(with quick chips)*, Target Companies *(comma-separated)* |
| **Technical Skills** | Programming Languages, Frameworks & Libraries, Tools & Technologies *(multi-select filter chips + custom add)*, Current Skill Levels *(`Beginner` / `Intermediate` / `Advanced` segmented buttons per selected skill)* |
| **Learning Preferences** | Daily Available Study Hours *(validated >0 and ≤18)*, Preferred Learning Style, Preferred Language (`English`, `Hindi`, `Punjabi`), AI Response Style |
| **Goals** | Short-Term Goals *(comma-separated)*, Long-Term Goals *(comma-separated)* |

On submission, the form validates inputs, constructs a `StudentProfileModel`, persists it via `LocalStorageService.saveStudentProfile()`, updates `AppProvider`, and navigates to `AppShell` (or pops back when editing).

### C. AI Assistant & Career Guidance

1. `AIAssistantScreen` restores saved conversations from `LocalStorageService` (or creates a fresh conversation with a welcome message) and triggers a background connection check.
2. Users can select a task focus chip: **General**, **Career**, **Skill Gap**, **Roadmap Help**, **Study Plan**, **Progress**, or **Projects**.
3. `AIContextManager.buildContextMap(...)` packages the student profile, skills with proficiency, active roadmap summary & pending items, and standalone task statistics/previews.
4. `AIPromptManager.getSystemPrompt(...)` combines the base SkillPathAI instructions, mode-specific guidance, and formatted student context.
5. `AIService.sendMessage(...)` sends the system prompt + up to 16 recent conversation messages + the new user prompt to LM Studio.
6. Responses strip any `<think>...</think>` reasoning blocks, display with timestamps, and persist up to 25 conversations locally.

### D. Personalized Roadmap Generation

1. Users open **Roadmap → Generate with AI** (`AIRoadmapScreen`).
2. Users select a preset goal (e.g., Android Developer, Flutter Development, Campus Placements, Kotlin, Backend Developer, DSA Interviews, AI & ML) or enter a custom goal and optional focus notes.
3. `RoadmapWorkflow.generateRoadmap(...)` requests structured JSON matching `AIPromptManager.roadmapJsonSchema`.
4. `AIService.generateJSON(...)` attempts `response_format: { "type": "json_object" }`, retries automatically without it if the server rejects it with HTTP 400, extracts the JSON object (stripping markdown fences/prose), and parses it.
5. `RoadmapValidator.validateAndBuild(...)` enforces:
   - Non-empty `phases` array (capped at 10 phases, 12 tasks per phase)
   - Non-empty phase and task titles
   - Clamped positive `estimatedHours` (0.5–80.0)
   - Normalized `priority` (`low`, `medium`, `high`)
   - Locally generated unique IDs (AI-supplied IDs are discarded)
6. The draft opens in an editable preview where users can edit the roadmap title, edit phase titles, remove phases, edit task titles, remove tasks, add manual tasks, or regenerate.
7. Only after explicit confirmation does `AppProvider.replaceRoadmap(...)` persist the roadmap and metadata locally.

### E. Task Management & AI Task Generation

- **Manual CRUD (`TasksScreen`)**: Create, edit, inspect details, delete, and toggle completion. Filter by status (**All**, **Today**, **Upcoming**, **Pending**, **Overdue**, **Completed**), priority (**Low**, **Medium**, **High**), and specific due date.
- **AI Task Generation (`AITaskGeneratorScreen`)**: Accepts natural-language requests (e.g., *"Generate my study tasks for tomorrow"*, *"I have 3 hours available today"*), target date, available hours, and optional roadmap phase context (including **Break into Daily Tasks** directly from any phase in `RoadmapScreen`).
- `TaskValidator.validateAndBuild(...)` deduplicates titles within the draft, clamps hours (`0.25–16.0`), assigns local IDs, and computes due dates using `dayOffset`.
- Users check/uncheck which draft tasks to save; `TaskProvider.addTasks(...)` skips duplicates matching title + due date.

### F. Study Planner & Calendar Integration

- `CalendarScreen` uses `table_calendar` to display both scheduled `StudySessionModel` items and `TaskModel` due dates on the calendar with day markers.
- Users can manually add study sessions (title, topic, start time, duration, priority) or trigger **AI Weekly Plan**.
- `StudyPlanWorkflow.generateWeeklyPlan(...)` generates a 7-day session plan respecting the student's daily available study hours.
- `StudyPlanValidator.validateAndBuild(...)` validates up to 21 sessions, normalizes `HH:MM` start times, clamps duration (`0.5–6.0h`), assigns local IDs, and sorts chronologically.
- Plans appear in a draggable preview sheet (`Approve & Save Plan` / `Discard`) before saving to `StudyPlanProvider`.

### G. Skills Management & Skill-Gap Analysis

- `SkillsScreen` reads directly from `AppProvider.skills` (single source of truth).
- Supports category filtering, Add/Edit/Delete dialogs, and interactive proficiency sliders (automatically deriving `Beginner` <50%, `Intermediate` 50–79%, `Advanced` ≥80%).
- **AI Skill-Gap Analysis** calls `AIService.generateJSON` with `AIPromptManager.skillGapJsonSchema`, displays a summary, recommended skills, reasons, and suggested projects in a separate review card, and only adds a skill to `AppProvider` when the user taps **Add**.

### H. Progress Tracking & Dashboard

- **Dashboard (`DashboardScreen`)**: Displays greeting, live AI connection button, career goal banner with combined roadmap + task completion percentage, 4 live stat cards (Tracked Skills + average %, Roadmap Phases done, Tasks Completed + due today, Planned/Completed Hours), today's tasks checklist, upcoming/overdue deadlines, active roadmap progress bars, top skills, and profile summary.
- **Progress (`ProgressScreen`)**: Computes combined completion percentage (`roadmap completed + tasks completed` ÷ `total roadmap + total tasks`), skill progress bars, achievements calculated from real counts (*First Steps*, *Consistent Learner*, *Phase Finisher*, *Study Planner Pro*), and recent completed activity.

---

## 5. Local AI Integration — LM Studio

### Components (`lib/core/ai/`)

| Component | Responsibility |
|-----------|----------------|
| `AIConfig` | Holds `baseUrl`, `model`, `temperature`, `maxTokens`; normalizes pasted URLs to end with `/v1`; detects VirtualBox Host-Only adapter usage; exposes `chatEndpoint` and `modelsEndpoint` |
| `AIClient` | Executes `GET /models` and `POST /chat/completions`; retries without `response_format` if HTTP 400 indicates unsupported JSON mode; strips `<think>...</think>` blocks; maps socket/HTTP/timeout errors to actionable messages |
| `AIConnectionManager` | `ChangeNotifier` tracking `disconnected`, `connecting`, `connected`, `modelUnavailable`, `generationFailed`, `responseTimeMs`, `lastChecked`, `availableModels`, and `errorMessage` |
| `AIContextManager` | Compiles concise live student context and maintains a bounded sliding window (`maxConversationMessages = 16`) |
| `AIPromptManager` | Centralizes system prompts for all 8 `AITaskType` modes and all 4 JSON schemas (`roadmap`, `tasks`, `studyPlan`, `skillGap`) |
| `AIService` | Coordinates client, connection manager, context manager, and conversation persistence; implements multi-stage `extractJsonObject` for resilient JSON parsing |

### Example OpenAI-Compatible API Request

```http
POST http://YOUR_LOCAL_IP:1234/v1/chat/completions
Content-Type: application/json
Accept: application/json
```

```json
{
  "model": "qwen/qwen3-vl-4b",
  "messages": [
    {
      "role": "system",
      "content": "You are SkillPathAI, an intelligent personal career and academic assistant..."
    },
    {
      "role": "user",
      "content": "Analyze my current skills and suggest practical next steps."
    }
  ],
  "temperature": 0.7,
  "max_tokens": 2048,
  "stream": false
}
```

For structured workflows (`roadmap`, `tasks`, `studyPlan`, `skillGap`), `AIService.generateJSON` uses `temperature: 0.25` and sends `"response_format": { "type": "json_object" }` (with automatic retry without `response_format` if the LM Studio model rejects it).

### Note: LM Studio Native API vs. OpenAI-Compatible API

LM Studio logs expose both:
- Native API: `POST /api/v1/chat`, `GET /api/v1/models`
- OpenAI-compatible API: `POST /v1/chat/completions`, `GET /v1/models`

SkillPathAI uses the **OpenAI-compatible `/v1` API**. If a user pastes a bare host URL (`http://YOUR_LOCAL_IP:1234`) or an endpoint suffix (`/v1/chat/completions`, `/api/v1/chat`), `AIConfig.normalizedBaseUrl` automatically normalizes it to `http://YOUR_LOCAL_IP:1234/v1`.

### Connection States

- `Connected` — `/models` reached and configured model found, or generation succeeded
- `Connecting...` — diagnostic request in flight
- `Model unavailable` — server responded, but configured model ID is not loaded
- `Generation failed` — server reachable, but text generation request returned an error/timeout
- `Disconnected` — server unreachable, refused, or timed out

---

## 6. Data Flow and Diagrams

### A. System Architecture & End-to-End Flow

```mermaid
flowchart TD
    A["Student"] --> B["Onboarding / Edit Profile Form"]
    B --> C["StudentProfileModel"]
    C --> D["AppProvider"]
    D --> E["LocalStorageService (SharedPreferences)"]
    D --> F["AIContextManager"]
    T["TaskProvider"] --> F
    F --> G["AIPromptManager"]
    G --> H["AIService / AIClient"]
    H --> I["LM Studio Server (/v1 API)"]
    I --> J["Local Qwen3-VL-4B Model"]
    J --> K["JSON Extraction & Schema Validation"]
    K --> L["Editable Preview Screen"]
    L -->|"User Approves"| M["AppProvider / TaskProvider / StudyPlanProvider"]
    M --> E
    M --> N["Dashboard, Roadmap, Tasks, Calendar, Progress"]
```

### B. AI Request Lifecycle

```mermaid
sequenceDiagram
    participant UI as Screen (Chat / Workflow)
    participant CTX as AIContextManager
    participant SVC as AIService
    participant CLI as AIClient
    participant LMS as LM Studio (/v1)
    participant VAL as Workflow Validator
    participant PRV as Provider & Storage

    UI->>CTX: buildContextMap(profile, skills, roadmap, tasks)
    UI->>SVC: sendMessage() or generateJSON()
    SVC->>CLI: POST /v1/chat/completions
    CLI->>LMS: OpenAI-compatible JSON payload
    alt Model rejects response_format (HTTP 400)
        CLI->>LMS: Retry without response_format
    end
    LMS-->>CLI: JSON completion response
    CLI-->>SVC: Content (thinking tags stripped)
    SVC-->>UI: Text reply or extracted Map
    opt Structured Workflow
        UI->>VAL: validateAndBuild(json)
        VAL-->>UI: Validated draft with local IDs
        UI->>UI: Preview & user editing
        UI->>PRV: Save only after user approval
    end
```

### C. Roadmap Generation & Approval Flow

```mermaid
flowchart TD
    A["User enters goal or selects preset"] --> B["RoadmapWorkflow.generateRoadmap()"]
    B --> C["AIService.generateJSON() with roadmapJsonSchema"]
    C --> D["extractJsonObject()"]
    D --> E["RoadmapValidator.validateAndBuild()"]
    E -->|"Empty/invalid phases"| F["Show error message (app data unchanged)"]
    E -->|"Valid draft + local IDs"| G["AIRoadmapScreen Preview"]
    G --> H["Edit titles / add or remove tasks / remove phases"]
    H --> I{"User Decision"}
    I -->|"Regenerate"| B
    I -->|"Back / Cancel"| J["Discard Draft"]
    I -->|"Approve & Save"| K["AppProvider.replaceRoadmap()"]
    K --> L["Save roadmap & metadata to SharedPreferences"]
    L --> M["RoadmapScreen & Dashboard refresh"]
```

### D. Task Completion, Calendar & Progress Tracking

```mermaid
flowchart TD
    A["Roadmap Phase"] -->|"Break into Daily Tasks"| B["AITaskGeneratorScreen"]
    B --> C["TaskValidator (dedupe + clamp hours + due dates)"]
    C --> D["Preview & Select Tasks"]
    D -->|"Save Selected"| E["TaskProvider.addTasks()"]
    F["Manual Task / Study Session"] --> E
    E --> G["SharedPreferences JSON"]
    E --> H["TasksScreen (filters & CRUD)"]
    E --> I["CalendarScreen (table_calendar markers)"]
    G --> J["ProgressScreen & DashboardScreen"]
    H -->|"Toggle Complete"| E
    I -->|"Toggle Complete"| E
```

---

## 7. Data Models & Storage Schema

All models live in `lib/models/` and implement `toJson()`, `fromJson()`, and `copyWith()` with defensive type checks.

### Models Overview

| Model | File | Key Fields | Used By |
|-------|------|------------|---------|
| `StudentProfileModel` | `lib/models/student_profile_model.dart` | `name`, `age`, `dateOfBirth`, `location`, `college`, `degree`, `branch`, `semester`, `graduationYear`, `careerGoal`, `preferredJobRole`, `preferredDomain`, `targetCompanies`, `programmingLanguages`, `frameworks`, `tools`, `skillLevels`, `dailyAvailableHours`, `learningPreference`, `shortTermGoals`, `longTermGoals`, `preferredLanguage`, `aiResponseStyle` | `AppProvider`, `OnboardingScreen`, `ProfileSettingsSection`, `AIContextManager`, `DashboardScreen` |
| `SkillModel` | `lib/models/skill_model.dart` | `id`, `name`, `category`, `level`, `progress` (`0.0–1.0`), `iconName` | `AppProvider`, `SkillsScreen`, `DashboardScreen`, `ProgressScreen` |
| `RoadmapTaskModel` | `lib/models/roadmap_model.dart` | `id`, `title`, `description`, `estimatedHours`, `priority` (`low`/`medium`/`high`), `completed` | `RoadmapPhaseModel`, `RoadmapScreen`, `AIRoadmapScreen` |
| `RoadmapPhaseModel` | `lib/models/roadmap_model.dart` | `id`, `title`, `subtitle`, `duration`, `tasks`, computed `progress` & `totalEstimatedHours` | `AppProvider`, `RoadmapModel`, `RoadmapScreen`, `TaskWorkflow` |
| `RoadmapModel` | `lib/models/roadmap_model.dart` | `title`, `description`, `phases`, `createdAt`, computed `totalTasks` & `totalEstimatedHours` | `RoadmapValidator`, `RoadmapWorkflow`, `AIRoadmapScreen` |
| `TaskModel` + `TaskPriority` | `lib/models/task_model.dart` | `id`, `title`, `description`, `relatedPhaseId`, `relatedPhaseTitle`, `estimatedHours`, `priority`, `dueDate`, `isCompleted`, `completedAt`, `createdAt`, computed `isOverdue`/`isDueToday`/`isUpcoming` | `TaskProvider`, `TasksScreen`, `AITaskGeneratorScreen`, `CalendarScreen`, `DashboardScreen`, `ProgressScreen` |
| `StudySessionModel` | `lib/models/study_plan_model.dart` | `id`, `title`, `topic`, `date`, `startTime` (`HH:MM`), `durationHours`, `priority`, `relatedPhaseTitle`, `notes`, `isCompleted` | `StudyPlanModel`, `StudyPlanProvider`, `CalendarScreen` |
| `StudyPlanModel` | `lib/models/study_plan_model.dart` | `id`, `title`, `description`, `startDate`, `endDate`, `dailyHours`, `sessions`, `createdAt`, computed `totalPlannedHours`/`totalCompletedHours`/`progress` | `StudyPlanProvider`, `StudyPlanValidator`, `StudyPlanWorkflow`, `CalendarScreen` |
| `AIMessageModel` | `lib/models/ai_message_model.dart` | `id`, `content`, `role` (`user`/`assistant`/`system`), `timestamp`, `status` (`sending`/`sent`/`failed`) | `AIConversationModel`, `AIAssistantScreen`, `AIService` |
| `AIConversationModel` | `lib/models/ai_conversation_model.dart` | `id`, `title`, `messages`, `createdAt`, `updatedAt`, computed `messageCount`/`lastMessage`/`preview` | `AIAssistantScreen`, `AIService`, `LocalStorageService` |

### Sample Serialized JSON Structures

<details>
<summary><strong>StudentProfileModel JSON</strong></summary>

```json
{
  "name": "Student Name",
  "age": 20,
  "dateOfBirth": "2006-05-15T00:00:00.000",
  "location": "City, State",
  "college": "Example University",
  "degree": "B.Tech",
  "branch": "Computer Science",
  "semester": "5th Semester",
  "graduationYear": 2028,
  "careerGoal": "Become a Mobile Developer",
  "preferredJobRole": "Flutter Developer",
  "targetCompanies": ["Company A", "Company B"],
  "preferredDomain": "Mobile Development",
  "programmingLanguages": ["Dart", "Python"],
  "frameworks": ["Flutter"],
  "tools": ["Git", "VS Code"],
  "skillLevels": { "Dart": "Intermediate", "Flutter": "Beginner" },
  "dailyAvailableHours": 2.5,
  "learningPreference": "Practical Projects",
  "shortTermGoals": ["Build 2 Flutter apps"],
  "longTermGoals": ["Land a software engineering internship"],
  "preferredLanguage": "English",
  "aiResponseStyle": "Step-by-Step Explanations"
}
```
</details>

<details>
<summary><strong>TaskModel JSON</strong></summary>

```json
{
  "id": "tk_1735560000000000_0",
  "title": "Practice Dart collections",
  "description": "Solve 5 exercises with List, Set, and Map",
  "relatedPhaseId": "rp_1735560000000000_0",
  "relatedPhaseTitle": "Programming Fundamentals",
  "estimatedHours": 1.5,
  "priority": "high",
  "dueDate": "2026-12-31T00:00:00.000",
  "isCompleted": false,
  "completedAt": null,
  "createdAt": "2026-12-30T15:00:00.000"
}
```
</details>

### `SharedPreferences` Storage Keys (`LocalStorageService`)

| Key | Contents | Notes |
|-----|----------|-------|
| `skillpath_student_profile_v1` | Single JSON object (`StudentProfileModel`) | Nullable; deleted on profile reset |
| `skillpath_skills_v1` | JSON array of `SkillModel` | Seeds 8 starter skills on first launch |
| `skillpath_roadmap_v1` | JSON array of `RoadmapPhaseModel` | Seeds 5 starter phases on first launch |
| `skillpath_roadmap_meta_v1` | JSON object (`title`, `description`) | Stores active roadmap metadata |
| `skillpath_tasks_v1` | JSON array of `TaskModel` | Deduplicated by title + due date |
| `skillpath_study_plans_v1` | JSON array of `StudyPlanModel` | Contains nested `sessions` |
| `skillpath_ai_config_v1` | JSON object (`AIConfig`) | Normalized `baseUrl`, `model`, `temperature`, `maxTokens` |
| `skillpath_ai_conversations_v1` | JSON array of `AIConversationModel` | Capped at 25 most recent conversations |
| `skillpath_theme_mode_v1` | String (`"light"` / `"dark"`) | Restored in `SkillPathApp.initState` |

---

## 8. Project Directory Structure

Actual repository layout (51 Dart files in `lib/`, 1 test file in `test/`):

```text
skillpathai/
├── android/
│   └── app/
│       ├── build.gradle.kts
│       └── src/main/
│           ├── AndroidManifest.xml          # INTERNET + usesCleartextTraffic + networkSecurityConfig
│           └── res/xml/
│               └── network_security_config.xml
├── windows/                                 # Windows desktop runner configuration
├── lib/
│   ├── main.dart                            # App bootstrap & MultiProvider registration
│   ├── app.dart                             # SkillPathApp MaterialApp & persisted theme mode
│   │
│   ├── core/
│   │   ├── ai/
│   │   │   ├── ai_config.dart               # Configurable URL/model, /v1 normalization, defaults
│   │   │   ├── ai_client.dart               # HTTP client, retries, <think> cleanup, error mapping
│   │   │   ├── ai_connection_manager.dart   # Live connection state & diagnostics ChangeNotifier
│   │   │   ├── ai_context_manager.dart      # Student context builder & bounded chat window
│   │   │   ├── ai_prompt_manager.dart       # Centralized system prompts & JSON schemas
│   │   │   └── ai_service.dart              # High-level chat, generateJSON, conversation storage
│   │   └── theme/
│   │       └── app_theme.dart               # Material 3 light & dark themes
│   │
│   ├── models/
│   │   ├── ai_conversation_model.dart
│   │   ├── ai_message_model.dart
│   │   ├── roadmap_model.dart               # RoadmapModel, RoadmapPhaseModel, RoadmapTaskModel
│   │   ├── skill_model.dart
│   │   ├── student_profile_model.dart
│   │   ├── study_plan_model.dart            # StudyPlanModel, StudySessionModel
│   │   └── task_model.dart                  # TaskModel, TaskPriority
│   │
│   ├── navigation/
│   │   └── app_shell.dart                   # Adaptive Desktop/Tablet/Mobile shell (8 screens)
│   │
│   ├── providers/
│   │   ├── app_provider.dart                # Profile, skills, roadmap state & statistics
│   │   ├── study_plan_provider.dart         # Study plans & sessions CRUD + hour totals
│   │   └── task_provider.dart               # Tasks CRUD, filtering, sorting & deduplication
│   │
│   ├── services/
│   │   ├── lm_studio_settings_service.dart  # Persisted AI config & diagnostic test facade
│   │   └── local_storage_service.dart       # SharedPreferences JSON storage wrapper
│   │
│   ├── workflows/
│   │   ├── roadmap/
│   │   │   ├── roadmap_validator.dart       # Schema validation & local ID generation
│   │   │   └── roadmap_workflow.dart        # AI roadmap draft generation
│   │   ├── study_plans/
│   │   │   ├── study_plan_validator.dart    # Session bounds, HH:MM & dayOffset validation
│   │   │   └── study_plan_workflow.dart     # 7-day AI study plan generation
│   │   └── tasks/
│   │       ├── task_validator.dart          # Deduplication, priority & due date validation
│   │       └── task_workflow.dart           # AI study task generation & phase breakdown
│   │
│   ├── screens/
│   │   ├── ai/
│   │   │   └── ai_assistant_screen.dart     # Conversational AI, history sheet & mode chips
│   │   ├── calendar/
│   │   │   └── calendar_screen.dart         # table_calendar, sessions, due tasks, AI weekly plan
│   │   ├── dashboard/
│   │   │   └── dashboard_screen.dart        # Live overview, metrics, today's tasks, deadlines
│   │   ├── onboarding/
│   │   │   └── onboarding_screen.dart       # Complete onboarding & edit-profile form
│   │   ├── progress/
│   │   │   └── progress_screen.dart         # Combined progress, skill bars, achievements
│   │   ├── roadmap/
│   │   │   ├── ai_roadmap_screen.dart       # AI roadmap request + editable draft preview
│   │   │   └── roadmap_screen.dart          # Active roadmap phases, checkboxes & breakdown trigger
│   │   ├── settings/
│   │   │   ├── settings_screen.dart         # Settings hub & dark mode toggle
│   │   │   └── sections/
│   │   │       ├── ai_settings_section.dart       # URL/model editor, 3-step tests & 3-case guide
│   │   │       ├── data_settings_section.dart     # Granular clear/restore & factory reset
│   │   │       ├── profile_settings_section.dart  # Full profile summary & edit launcher
│   │   │       └── roadmap_settings_section.dart  # Reset progress, restore default, delete
│   │   ├── skills/
│   │   │   └── skills_screen.dart           # Skills CRUD, slider & AI skill-gap suggestions
│   │   ├── splash/
│   │   │   └── splash_screen.dart           # Animated splash & profile-aware routing
│   │   └── tasks/
│   │       ├── ai_task_generator_screen.dart # AI task generator & selective approval preview
│   │       └── tasks_screen.dart            # Filters, detail sheet & task CRUD
│   │
│   └── widgets/
│       ├── ai/
│       │   ├── ai_chat_input.dart
│       │   └── ai_message_bubble.dart
│       ├── app_bottom_navigation.dart       # 5-item mobile nav (Home, Roadmap, Tasks, AI, Skills)
│       ├── app_sidebar.dart                 # 8-item desktop sidebar
│       ├── app_top_bar.dart                 # Title, quick actions, theme toggle, user initial
│       ├── section_header.dart
│       └── stat_card.dart
│
├── test/
│   └── widget_test.dart                     # Unit tests for config, models, JSON & validators
├── analysis_options.yaml                    # flutter_lints configuration
├── pubspec.yaml
└── pubspec.lock
```

> Note: There is currently no `assets/` directory configured in `pubspec.yaml`.

---

## 9. Installation & Development Requirements

### Prerequisites

- Operating System: Windows 10/11 (primary tested target for desktop + LM Studio), macOS, or Linux
- Flutter SDK (compatible with Dart SDK `^3.13.4`)
- Git
- Android Studio with Android SDK (for Android builds/emulator)
- Visual Studio with *Desktop development with C++* workload (for Windows desktop builds)
- VS Code or Android Studio with Flutter/Dart plugins
- **LM Studio** installed on the computer that will host the local AI model

### Hardware Requirements (LM Studio Host)

> The **Flutter client device** (phone or secondary laptop) does **not** run the AI model locally—only the **LM Studio host computer** needs the resources below.

| Component | Minimum (4B Quantized Model, CPU/Low VRAM) | Recommended |
|-----------|--------------------------------------------|-------------|
| **CPU** | Modern 4-core x86_64 or ARM64 processor | 6–8+ cores |
| **RAM** | 8 GB (tight with OS + IDE) | 16 GB or higher |
| **Storage** | ~6 GB free for model + app files | 15+ GB SSD free |
| **GPU** | Optional (CPU inference supported, slower) | 4–8+ GB VRAM NVIDIA/AMD/Apple Silicon for faster responses |
| **Network** | Local Wi-Fi / hotspot or loopback | Stable 5 GHz Wi-Fi / LAN between host and client |
| **Display** | 1280×720 | 1920×1080 |

### Project Installation Commands

```bash
git clone https://github.com/Shubhamjal/skillpathai.git
cd skillpathai
flutter doctor
flutter pub get
flutter analyze
```

Run on **Windows desktop**:

```bash
flutter run -d windows
```

Run on **Android device or emulator**:

```bash
flutter run -d android
```

Run unit tests:

```bash
flutter test
```

---

## 10. LM Studio Configuration Guide

Follow these steps to connect SkillPathAI to your local LM Studio server. The app also includes an interactive **Step-by-Step Connection Help Guide** with copyable commands inside **Settings → Local AI Configuration**.

### Step-by-Step Setup

1. Download and install **LM Studio** on your host computer.
2. Open LM Studio and download **`qwen/qwen3-vl-4b`** (or another OpenAI-compatible instruction model).
3. Load the model in the **Developer / Local Server** tab.
4. Set the server port to `1234`.
5. If connecting from another laptop or a physical phone, enable **Serve on Local Network**.
6. Click **Start Server**.
7. Determine the right Base URL for your setup:

| Scenario | Server Base URL | Notes |
|----------|-----------------|-------|
| **Case 1: Same Laptop** (Flutter Windows + LM Studio on same PC) | `http://127.0.0.1:1234/v1` | Loopback address; no firewall rule needed |
| **Case 2: Two Laptops** (Flutter on Laptop A, LM Studio on Laptop B) | `http://YOUR_LOCAL_IP:1234/v1` | Use Laptop B's **Wi-Fi IPv4** from `ipconfig` (not virtual adapters) |
| **Case 3a: Android Emulator** | `http://10.0.2.2:1234/v1` | Special Android emulator alias to the host PC |
| **Case 3b: Physical Android Phone** | `http://YOUR_LOCAL_IP:1234/v1` | Both phone and LM Studio laptop must share the same private Wi-Fi/hotspot |

8. On the **LM Studio host laptop** (Windows), allow inbound TCP port `1234` in Windows Firewall when connecting from another device (**PowerShell as Administrator**):

```powershell
New-NetFirewallRule -DisplayName "LM Studio Port 1234" -Direction Inbound -LocalPort 1234 -Protocol TCP -Action Allow
```

9. Verify reachability from the client machine or phone browser **before** testing in the app:

```bash
curl http://YOUR_LOCAL_IP:1234/v1/models
```

10. Open SkillPathAI → **Settings → Local AI Configuration**, enter `http://YOUR_LOCAL_IP:1234/v1` and model `qwen/qwen3-vl-4b`, click **Save Configuration**, and run:
    - **1. Test Connection** (checks `/v1/models` reachability and response time)
    - **2. Check Model** (verifies the configured model ID is loaded)
    - **3. Test Text Generation** (sends a generic non-personal test prompt to `/v1/chat/completions`)

> **Important**: Never enter personal/private LAN IP addresses into public commits or screenshots. Avoid Guest Wi-Fi networks that enable AP/client isolation (which block phone-to-laptop traffic).

---

## 11. Security and Privacy

### What the App Does

- **Local-first storage**: All student profiles, skills, roadmaps, tasks, study plans, AI settings, and saved chat conversations are stored locally via `SharedPreferences`.
- **Local AI inference**: Prompts are sent directly to your configured LM Studio server—no mandatory third-party cloud LLM API key or external backend is required.
- **No authentication backend**: There is no Firebase, cloud database, or account system.
- **Privacy-preserving diagnostics**: The connection test buttons send generic prompts only, without attaching student profile or roadmap data.
- **User-controlled reset**: Users can selectively delete profile, skills, tasks, study plans, roadmap, AI conversations, or run a full Factory Reset in **Settings → Data Management**.

### Honest Privacy & Security Limitations

- **Not strictly offline for AI features**: Communicating with LM Studio on another laptop or phone requires local Wi-Fi/LAN network connectivity.
- **Unencrypted local storage**: `SharedPreferences` stores JSON in plain text on the device OS; security depends on device lock and OS-level sandboxing.
- **Cleartext HTTP on Android**: To reach local LM Studio HTTP servers during development, `android/app/src/main/AndroidManifest.xml` enables `android:usesCleartextTraffic="true"` and `network_security_config.xml` allows cleartext traffic broadly (`<base-config cleartextTrafficPermitted="true">`). For production or remote HTTPS deployments, cleartext should be restricted to local subnets or replaced with HTTPS.
- **Local server exposure**: Never expose LM Studio port `1234` directly to the public internet (no port forwarding on your router).

---

## 12. Error Handling and Troubleshooting

| Problem | Possible Cause | Solution |
|---------|----------------|----------|
| AI not connecting / timeout (`errno = 121`) | Wrong IP (e.g., VirtualBox Host-Only adapter IP instead of Wi-Fi IPv4), firewall, or different Wi-Fi | Run `ipconfig` on the LM Studio host and use the **Wireless LAN adapter Wi-Fi** IPv4 address; ensure both devices share the same Wi-Fi/hotspot |
| Connection refused | LM Studio server stopped or bound to localhost only | Start the Local Server on port `1234` and enable **Serve on Local Network** |
| HTTP 404 / endpoint not found | Missing `/v1` suffix or wrong model path | Ensure Base URL ends with `/v1` (SkillPathAI auto-appends `/v1` on save) and verify the model ID |
| Model not found / `Model unavailable` | Configured model ID does not match loaded model | Load `qwen/qwen3-vl-4b` in LM Studio or tap a detected model chip in AI Settings |
| Request timeout (180s) | Model still loading or CPU inference very slow | Wait for model warm-up, reduce context/max tokens, or use a smaller quantized model |
| HTTP 400 rejecting `response_format` | Model build does not support `json_object` mode | Handled automatically: `AIClient` retries once without `response_format` |
| Invalid JSON error | Small local model returned extra prose or truncated JSON | Retry generation; `AIService.extractJsonObject` strips markdown fences and slices `{...}` automatically |
| Android network error | Missing `INTERNET` permission or Guest Wi-Fi AP isolation | `INTERNET` + cleartext HTTP are configured in `AndroidManifest.xml`; switch off Guest Wi-Fi or VPN during testing |
| Windows connection blocked | Windows Defender Firewall blocking inbound TCP `1234` | Run the `New-NetFirewallRule` PowerShell command as Administrator on the LM Studio host |
| Corrupted local storage | Malformed saved JSON | `LocalStorageService` catches decode exceptions, logs in debug mode, and falls back safely to defaults/empty lists |

---

## 13. Testing

### Existing Automated Tests

Automated tests are located in [`test/widget_test.dart`](test/widget_test.dart) and cover:

1. `AIConfig` URL normalization, trailing slash stripping, endpoint generation, and `toJson`/`fromJson` round-trip
2. `AIConfig` auto-appending `/v1`, stripping pasted suffixes (`/v1/chat/completions`, `/api/v1/chat`), and detecting VirtualBox adapter IPs
3. `StudentProfileModel` full serialization round-trip
4. `AIService.extractJsonObject` extraction from markdown-fenced JSON surrounded by prose
5. `RoadmapValidator` replacing untrusted AI IDs and skipping blank tasks
6. `RoadmapValidator` rejecting empty `phases`
7. `TaskValidator` deduplicating titles and preserving priority/dates
8. `StudyPlanValidator` validating scheduled study sessions and total hours

### Commands

```bash
flutter analyze
flutter test
```

### Verification Scope

- Static analysis (`flutter analyze`) and the 8 unit tests in `test/widget_test.dart` have been run and verified in the local development environment.
- **Not yet covered by automated tests**: Widget rendering tests for screens, `LocalStorageService` / `Provider` integration tests with mocked `SharedPreferences`, and mocked HTTP client tests for `AIClient`.
- **Live AI testing**: Live HTTP calls against a running LM Studio server depend on the user's host hardware and LAN configuration and should be verified manually using the 3-step diagnostics inside **Settings → Local AI Configuration**.

---

## 14. Current Development Status

Statuses below reflect what actually exists in the repository:

| Feature | Status | Notes |
|---------|--------|-------|
| Flutter foundation & Material 3 theming | **Completed** | Light/dark theme toggle persisted in `SharedPreferences` |
| Responsive navigation shell | **Completed** | Desktop sidebar, tablet rail, 5-item mobile bottom bar, top bar |
| Splash screen & routing | **Completed** | Routes to Onboarding or AppShell based on saved profile |
| Student onboarding & profile editing | **Completed** | Full form with chips, skill levels, validation, and `isEditing` mode |
| Local storage (`SharedPreferences`) | **Completed** | Safe JSON persistence for all 9 storage keys + granular reset |
| LM Studio settings & connection diagnostics | **Completed** | Editable URL/model, auto-`/v1`, 3-step tests, 3-case interactive guide |
| AI Assistant chat & conversation history | **Completed** | Live context injection, 7 task modes, persisted history (up to 25 chats) |
| AI Roadmap generation & editable preview | **Completed** | Presets + custom goal, validator, edit/add/remove, approve-before-save |
| Roadmap tracking | **Completed** | Phase expansion, item checkboxes, hours/priority display, breakdown button |
| Task management & AI task generator | **Completed** | CRUD, status/priority/date filters, detail sheet, deduped AI drafts |
| Study planner & calendar (`table_calendar`) | **Completed** | Manual sessions, due tasks on calendar, AI 7-day plan preview & approval |
| Skills management & AI skill-gap analysis | **Completed** | Connected to `AppProvider`, CRUD, slider, separate approval cards for AI suggestions |
| Dashboard & Progress analytics | **Completed** | Live metrics from real providers, combined completion %, achievements |
| Automated unit tests | **Partially Completed** | 8 unit tests for config/models/JSON/validators; widget & provider tests pending |
| Android release signing & app ID | **Partially Completed** | Still uses placeholder `com.example.skillpathai` and debug release signing |
| Scoped production Android network security | **Partially Completed** | `network_security_config.xml` currently permits cleartext globally for dev |
| Data export / backup & import | **Planned** | Not implemented yet |
| Multi-provider / multi-model profiles | **Planned** | Currently stores one active LM Studio config |
| Study reminders / local notifications | **Planned** | Not implemented yet |

---

## 15. Limitations

- **Hardware & inference speed**: Generating large JSON roadmaps or weekly plans on a 4B local model over CPU can take tens of seconds to over a minute.
- **Model output variability**: Smaller quantized models occasionally omit fields, repeat tasks, or wrap JSON in prose; strict validation prevents crashes but users may occasionally need to click **Regenerate**.
- **LAN dependency for cross-device AI**: Phones and secondary laptops require shared Wi-Fi connectivity and open Windows Firewall port `1234` to reach the LM Studio host.
- **`SharedPreferences` scale**: Suitable for lightweight single-student usage, but very large task/chat histories would eventually benefit from a structured local database (e.g., SQLite/Drift or Hive).
- **No automated timer/session logging**: Study hours reflect completed planned `StudySessionModel` durations rather than a live stopwatch/Pomodoro tracker.
- **Global cleartext HTTP config on Android**: Convenient for local LAN development, not hardened for production remote endpoints.
- **No widget/end-to-end automated tests yet**: Current automated coverage focuses on unit tests.
- **No bundled custom assets/app icons**: Uses default Flutter launcher icon assets.

---

## 16. Future Development Roadmap

Planned enhancements *(not yet implemented)*:

- **Widget, provider, and mocked-HTTP test suite** for higher regression confidence
- **Export / import local backup** (JSON backup and restore for profile, roadmap, tasks, and study plans)
- **Live study timer (Pomodoro / focus mode)** to record actual study time automatically
- **Local notifications & deadline reminders** for overdue and upcoming tasks
- **Multiple saved AI profiles** (e.g., switch between fast local chat model and stronger planning model)
- **Streaming token responses** inside `AIAssistantScreen` for lower perceived latency
- **Richer analytics & charts** (weekly streak, hours studied per category, phase velocity)
- **Optional SQLite/Drift migration** if task/history volume grows significantly
- **Hardened production Android configuration** (unique `applicationId`, release signing, restricted cleartext domains)
- **Accessibility improvements** (keyboard shortcuts on desktop, enhanced semantics/contrast audits)

---

## 17. Project Information

| Field | Value |
|-------|-------|
| **Project Name** | SkillPathAI |
| **Event / Context** | SIC 2026 |
| **Category** | AI / Education / Student Productivity |
| **Primary Framework** | Flutter (Material Design 3) |
| **Programming Language** | Dart (`^3.13.4`) |
| **AI Runtime** | LM Studio (OpenAI-compatible local server) |
| **Default AI Model** | Qwen3-VL-4B (`qwen/qwen3-vl-4b`) |
| **Architecture** | Local-first modular architecture (`Provider` + `SharedPreferences`) |
| **Repository** | <https://github.com/Shubhamjal/skillpathai> |
| **Team Members** | `[Add team member names]` |
| **Institution / College** | `[Add college/university name]` |
| **License** | `[Specify license, e.g., MIT]` |
| **Contact / Maintainers** | `[Add contact details]` |
