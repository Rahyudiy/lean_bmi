# PROJECT CONTEXT & MCP — LEAN BMI CALCULATOR (FULL CRUD & PERSISTENCE)

## 1. System Overview, Environment & Core Principles
- **Application Name:** Lean — Kalkulator BMI dengan Riwayat
- **Target Platform & Path:** Android (tested on Samsung SM A546E) at `D:\code-2026\flutter\lean_bmi_calc`
- **Tech Stack:** Flutter 3.47.4, Dart 3.13.3, `shared_preferences` (local JSON persistence), `google_fonts` (`Plus Jakarta Sans`).
- **Architectural Pattern (Layer-First Separation of Concerns):**
  - Strictly separate data models (`models/`), business calculations & validators (`core/utils/`), local storage persistence (`services/`), reusable UI components (`widgets/`), and screen views (`screens/`).
  - **Zero Business Logic in Views:** UI screens must never contain raw BMI math formulas, inline JSON encoding/decoding, or direct `SharedPreferences.getInstance()` calls. All persistence must route through `BmiStorageService`, and all math/validation must route through `BmiCalculator` and `Validators`.
  - **Preserve Existing "Lean" UI Aesthetic:** Keep the established airy whitespace (`#F7F9FC`), top sky-blue ambient gradient (`#CFE2FF` -> `#E6F0FF`), glassmorphism containers (`GlassContainer`), charcoal (`#16181D`) typography/CTAs, and floating glass dock. Replace all `Map<String, dynamic>` dummy data with strongly typed `List<BmiRecord>`.

---

## 2. Directory & Module Structure
Ensure the `lib/` directory conforms strictly to this modular layout:

```text
lib/
├── core/
│   ├── constants/
│   │   └── app_colors.dart           # Color tokens & semantic BMI category colors
│   └── utils/
│       ├── bmi_calculator.dart       # BMI math formula, rounding, and 4-tier classification
│       └── validators.dart           # Form TextFormField validation rules
├── models/
│   └── bmi_record.dart               # BmiRecord data class with toJson() & fromJson()
├── services/
│   └── bmi_storage_service.dart      # SharedPreferences CRUD operations (JSON serialization)
├── widgets/
│   ├── glass_container.dart          # Reusable frosted-glass card wrapper
│   ├── bmi_history_card.dart         # History item card consuming BmiRecord
│   └── delete_confirm_dialog.dart    # Reusable AlertDialog confirmation for deletion
├── screens/
│   ├── splash_screen.dart            # Branded entry screen -> HistoryListScreen
│   ├── history_list_screen.dart      # Main list screen (ListView.builder + filter chips + empty state)
│   ├── bmi_form_screen.dart          # Dual-mode Create & Update form screen
│   └── bmi_detail_screen.dart        # Full detail screen with Edit & Delete actions
└── main.dart                         # App entry point & global ThemeData