# MASTER PRODUCT, EDITORIAL DESIGN, MEMORY ARCHITECTURE & AUTONOMOUS ENGINEERING SPEC (`spec.md`)

## Product Identity
- **Official Product Name:** `ROC Type`
- **Parent Ecosystem:** `ROC` (`ROC News`, `ROC Rise`, `ROC Venue`, `ROC Type`)
- **Flutter Project Name:** `roc_type`
- **Platform Identifiers:**
  - Android `applicationId`: `com.roc.type`
  - iOS Bundle ID: `com.roc.type`
  - iOS Custom Keyboard Extension: `com.roc.type.keyboard`
  - iOS Shared App Group: `group.com.roc.type`
- **Core Stack:** Flutter (Latest Stable, Impeller) + Native Kotlin (Android `InputMethodService` IME, PCM Audio, LiteRT/ONNX bridge) + Native Swift (iOS `UIInputViewController`, Host-App Audio Handoff, `FoundationModels`, `SFSpeechRecognizer`)
- **Primary Promise:** Speak freely in **90% broken/mistake English** (heavy regional accents, wrong grammar/tense, stutters, self-corrections, or regional Malayalam/Hindi code-mixing) and receive **100% grammatically flawless, executive-grade written English** inside WhatsApp, Gmail, Slack, LinkedIn, or any app—with a private, adaptive on-device memory.

See `docs/RESEARCH_AUDIT.md` and `docs/RELEASE_CHECKLIST.md` for full verification logs and architecture audits.
