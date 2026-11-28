# Graph Report - ConsoleTR  (2026-11-28)

## Corpus Check
- 47 files · ~25,458 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 7 file(s) not represented in the graph (top: (none) 3, .pbxproj 1, .plist 1)

## Summary
- 664 nodes · 1451 edges · 37 communities (26 shown, 11 thin omitted)
- Extraction: 88% EXTRACTED · 12% INFERRED · 0% AMBIGUOUS · INFERRED: 168 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `85aec573`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- Controller
- Native
- String
- OllamaTranslator
- LiveCapture
- TrackManager
- .Classify
- NormRect
- Window
- ConsoleTR
- Fact
- Track
- .stop
- MainWindow
- .Merge
- AppKit
- ConsoleTR.Core.Tests.csproj
- LiveSession
- Overlay
- .start
- AppFailure
- ConsoleTR.Core
- .main
- .main
- GlobalShortcut
- AutoDetect.swift
- .ProviderCombo_SelectionChanged
- CaptureTarget
- WindowsOcr
- .Style_Changed
- pull_request_template.md
- .ScanMode_Changed
- BandCheck
- RefreshButton
- CODE_OF_CONDUCT.md
- build.sh
- run.sh

## God Nodes (most connected - your core abstractions)
1. `Controller` - 59 edges
2. `TrackManager` - 43 edges
3. `NormRect` - 37 edges
4. `Window` - 33 edges
5. `Native` - 33 edges
6. `Track` - 27 edges
7. `LiveSession` - 26 edges
8. `CaptureTarget` - 25 edges
9. `AppFailure` - 24 edges
10. `Track` - 21 edges

## Surprising Connections (you probably didn't know these)
- `Controller` --calls--> `WindowPicker`  [INFERRED]
  macos/Sources/Controller.swift → macos/Sources/Capture.swift
- `Controller` --calls--> `SubtitleReader`  [INFERRED]
  macos/Sources/Controller.swift → macos/Sources/Core.swift
- `Controller` --calls--> `GlobalShortcut`  [INFERRED]
  macos/Sources/Controller.swift → macos/Sources/Overlay.swift
- `DelayedAppleProvider` --calls--> `Translator`  [INFERRED]
  macos/Tests/MovingOverlay.swift → macos/Sources/Core.swift
- `Controller` --references--> `CaptureTarget`  [EXTRACTED]
  macos/Sources/Controller.swift → macos/Sources/Capture.swift

## Import Cycles
- None detected.

## Communities (37 total, 11 thin omitted)

### Community 0 - "Controller"
Cohesion: 0.05
Nodes (22): AVFoundation, Combine, ConsoleTRApp, .body, Controls, .body, RegionPicker, .body (+14 more)

### Community 1 - "Native"
Cohesion: 0.06
Nodes (14): ConsoleTR.App, Application, App, PixelRect, ScreenGrabber, TargetWindows, WindowItem, BITMAPINFO (+6 more)

### Community 2 - "String"
Cohesion: 0.06
Nodes (28): CoreText, Foundation, SourceKind, game, obsMain, other, Detection, GameTextClassifier (+20 more)

### Community 3 - "OllamaTranslator"
Cohesion: 0.10
Nodes (8): LibreTranslateProvider, OllamaTranslator, MaxConcurrentRequests, Model, SpeakerLabel, TranslationException, OllamaTests, StubHandler

### Community 4 - "LiveCapture"
Cohesion: 0.08
Nodes (9): CapturedFrame, empty, image, LiveCapture, Outcome, cancelled, failed, selected (+1 more)

### Community 5 - "TrackManager"
Cohesion: 0.13
Nodes (10): TrackManager, AnchorSize, Hits, LastTranslationMs, OnScreen, PendingCount, Recent, Tracks (+2 more)

### Community 6 - ".Classify"
Cohesion: 0.12
Nodes (6): GameTextClassifier, TextRole, Objective, Subtitle, TextRoleExtensions, ClassifierTests

### Community 7 - "NormRect"
Cohesion: 0.14
Nodes (11): NormRect, Area, MaxX, MaxY, MidX, MidY, MinX, MinY (+3 more)

### Community 8 - "Window"
Cohesion: 0.12
Nodes (24): Original, Translation, AddressBox, AddressPanel, HeightBox, LeftBox, ManualPanel, MetricsText (+16 more)

### Community 9 - "ConsoleTR"
Cohesion: 0.08
Nodes (21): Geliştirme ortamı, Güvenlik kuralları (PR'lar bu yüzden ayrıntılı incelenir), Katkı rehberi, Kurallar, Nereden başlamalı?, Pull request süreci, Bilinen sınırlamalar, ConsoleTR (+13 more)

### Community 10 - "Fact"
Cohesion: 0.22
Nodes (7): DemoProvider, ITranslationProvider, MaxConcurrentRequests, ManualEngine, MaxConcurrentRequests, Open, TrackManagerTests

### Community 11 - "Track"
Cohesion: 0.12
Nodes (11): Track, Id, Line, NeedsTranslation, RequestedKey, ShownAt, Since, TranslationKey (+3 more)

### Community 12 - ".stop"
Cohesion: 0.25
Nodes (3): AutoDetect, Scene, SceneText

### Community 14 - ".Merge"
Cohesion: 0.23
Nodes (5): OcrLine, RecentTranslation, ScanZone, Whole, MergerTests

### Community 15 - "AppKit"
Cohesion: 0.18
Nodes (7): AppKit, Carbon, CoreImage, CaptureAccessTest, Integration, OllamaTest, ScreenCaptureKit

### Community 16 - "ConsoleTR.Core.Tests.csproj"
Cohesion: 0.18
Nodes (9): net10.0-windows10.0.19041.0, Microsoft.NET.Test.Sdk (18.12.0), xunit (2.9.3), xunit.runner.visualstudio (3.1.5), Microsoft.NET.Sdk, net10.0, Microsoft.NET.Sdk, net10.0 (+1 more)

### Community 17 - "LiveSession"
Cohesion: 0.17
Nodes (6): LiveSession, Enabled, Manager, OcrMs, Running, Style

### Community 19 - ".start"
Cohesion: 0.27
Nodes (4): DemoProvider, SubtitleReader, TranslationProvider, .maxConcurrentRequests

### Community 20 - "AppFailure"
Cohesion: 0.27
Nodes (3): AppFailure, .errorDescription, WindowCaptureTest

### Community 22 - ".main"
Cohesion: 0.28
Nodes (3): Pacing, SingleSlot, .maxConcurrentRequests

### Community 26 - ".ProviderCombo_SelectionChanged"
Cohesion: 0.29
Nodes (4): ObjectiveCombo, ProviderCombo, WindowCombo, ComboBox

### Community 29 - ".Style_Changed"
Cohesion: 0.47
Nodes (4): BandSlider, FontSlider, OpacitySlider, Slider

### Community 30 - "pull_request_template.md"
Cohesion: 0.50
Nodes (3): Güvenlik kontrol listesi, Nasıl test edildi?, Ne değişti?

### Community 31 - ".ScanMode_Changed"
Cohesion: 0.67
Nodes (3): AutoRadio, ManualRadio, RadioButton

### Community 32 - "BandCheck"
Cohesion: 0.67
Nodes (3): BandCheck, ShowCheck, CheckBox

### Community 33 - "RefreshButton"
Cohesion: 0.67
Nodes (3): RefreshButton, StartButton, Button

## Knowledge Gaps
- **81 isolated node(s):** `CoreImage`, `game`, `obsMain`, `other`, `image` (+76 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 201 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **11 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Controller` connect `Controller` to `LiveCapture`, `.stop`, `Overlay`, `.start`, `AppFailure`, `.main`, `.main`, `GlobalShortcut`, `CaptureTarget`?**
  _High betweenness centrality (0.086) - this node is a cross-community bridge._
- **Are the 16 inferred relationships involving `Controller` (e.g. with `.body` and `.body`) actually correct?**
  _`Controller` has 16 INFERRED edges - model-reasoned connections that need verification._
- **What connects `CoreImage`, `game`, `obsMain` to the rest of the system?**
  _81 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Controller` be split into smaller, more focused modules?**
  _Cohesion score 0.05030834144758196 - nodes in this community are weakly interconnected._
- **Why does `LiveSession` connect `LiveSession` to `Native`, `TrackManager`, `Fact`, `MainWindow`, `.Merge`, `WindowsOcr`?**
  _High betweenness centrality (0.063) - this node is a cross-community bridge._
- **Are the 10 inferred relationships involving `TrackManager` (e.g. with `.ClippedReadingsDoNotMoveTheOverlay()` and `.EngineFailureIsReported()`) actually correct?**
  _`TrackManager` has 10 INFERRED edges - model-reasoned connections that need verification._
- **Should `Native` be split into smaller, more focused modules?**
  _Cohesion score 0.06385964912280702 - nodes in this community are weakly interconnected._