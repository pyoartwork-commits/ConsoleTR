# Graph Report - ConsoleTR  (2026-11-28)

## Corpus Check
- 49 files · ~27,784 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 7 file(s) not represented in the graph (top: (none) 3, .pbxproj 1, .plist 1)

## Summary
- 707 nodes · 1572 edges · 32 communities (25 shown, 7 thin omitted)
- Extraction: 88% EXTRACTED · 12% INFERRED · 0% AMBIGUOUS · INFERRED: 184 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `c1214a55`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- Controller
- Native
- TextRole
- Task
- LiveCapture
- TrackManager
- String
- NormRect
- Window
- ConsoleTR
- Fact
- Track
- .flowingCaptions
- Track
- .Merge
- AppKit
- ConsoleTR.Core.Tests.csproj
- RegionPicker
- Overlay
- AppFailure
- .process
- ConsoleTR.Core
- .read
- TranslationProvider
- Core.swift
- .request
- Controller.swift
- CaptureTarget
- pull_request_template.md
- CODE_OF_CONDUCT.md
- build.sh
- run.sh

## God Nodes (most connected - your core abstractions)
1. `Controller` - 62 edges
2. `TrackManager` - 43 edges
3. `NormRect` - 37 edges
4. `Window` - 35 edges
5. `Native` - 33 edges
6. `Track` - 27 edges
7. `AppFailure` - 26 edges
8. `LiveSession` - 26 edges
9. `CaptureTarget` - 25 edges
10. `Track` - 21 edges

## Surprising Connections (you probably didn't know these)
- `Controller` --calls--> `WindowPicker`  [INFERRED]
  macos/Sources/Controller.swift → macos/Sources/Capture.swift
- `Controller` --calls--> `SubtitleHistory`  [INFERRED]
  macos/Sources/Controller.swift → macos/Sources/Core.swift
- `Controller` --calls--> `SubtitleReader`  [INFERRED]
  macos/Sources/Controller.swift → macos/Sources/Core.swift
- `Controller` --calls--> `GlobalShortcut`  [INFERRED]
  macos/Sources/Controller.swift → macos/Sources/Overlay.swift
- `Controller` --calls--> `OverlayStyle`  [INFERRED]
  macos/Sources/Controller.swift → macos/Sources/Overlay.swift

## Import Cycles
- None detected.

## Communities (32 total, 7 thin omitted)

### Community 0 - "Controller"
Cohesion: 0.16
Nodes (6): .body, .body, Controller, .enabled, .provider, .shortcutEnabled

### Community 1 - "Native"
Cohesion: 0.06
Nodes (19): PixelRect, ScreenGrabber, TargetWindows, WindowItem, LiveSession, Enabled, Manager, OcrMs (+11 more)

### Community 2 - "TextRole"
Cohesion: 0.13
Nodes (14): Detection, GameTextClassifier, ProviderChoice, apple, deepl, demo, gemma, .id (+6 more)

### Community 3 - "Task"
Cohesion: 0.06
Nodes (16): GameTextClassifier, DeepLTranslator, Endpoint, MaxConcurrentRequests, ITranslationProvider, MaxConcurrentRequests, LibreTranslateProvider, OllamaTranslator (+8 more)

### Community 4 - "LiveCapture"
Cohesion: 0.07
Nodes (14): CoreImage, CapturedFrame, empty, image, LiveCapture, Outcome, cancelled, failed (+6 more)

### Community 5 - "TrackManager"
Cohesion: 0.12
Nodes (10): TrackManager, AnchorSize, Hits, LastTranslationMs, OnScreen, PendingCount, Recent, Tracks (+2 more)

### Community 6 - "String"
Cohesion: 0.22
Nodes (5): DeepLTranslator, .maxConcurrentRequests, OllamaTranslator, .maxConcurrentRequests, Translator

### Community 7 - "NormRect"
Cohesion: 0.12
Nodes (10): NormRect, Area, MaxX, MaxY, MidX, MidY, MinX, MinY (+2 more)

### Community 8 - "Window"
Cohesion: 0.05
Nodes (45): Original, Translation, AddressBox, AddressPanel, AutoRadio, BandCheck, BandSlider, FontSlider (+37 more)

### Community 9 - "ConsoleTR"
Cohesion: 0.08
Nodes (21): Geliştirme ortamı, Güvenlik kuralları (PR'lar bu yüzden ayrıntılı incelenir), Katkı rehberi, Kurallar, Nereden başlamalı?, Pull request süreci, Bilinen sınırlamalar, ConsoleTR (+13 more)

### Community 10 - "Fact"
Cohesion: 0.21
Nodes (6): Detection, DemoProvider, ManualEngine, MaxConcurrentRequests, Open, TrackManagerTests

### Community 11 - "Track"
Cohesion: 0.11
Nodes (11): Track, Id, Line, NeedsTranslation, RequestedKey, ShownAt, Since, TranslationKey (+3 more)

### Community 12 - ".flowingCaptions"
Cohesion: 0.17
Nodes (5): AutoDetect, Scene, SceneText, SerialDemo, SlowDemo

### Community 13 - "Track"
Cohesion: 0.25
Nodes (4): Reading, Track, .needsTranslation, .translationKey

### Community 14 - ".Merge"
Cohesion: 0.14
Nodes (10): LineMerger, OcrLine, RecentTranslation, ScanZone, Whole, TextRole, Objective, Subtitle (+2 more)

### Community 15 - "AppKit"
Cohesion: 0.06
Nodes (15): AppKit, Carbon, CaptureAccessTest, DeepLTest, FakeDeepL, Request, Integration, MovingOverlay (+7 more)

### Community 16 - "ConsoleTR.Core.Tests.csproj"
Cohesion: 0.18
Nodes (9): net10.0-windows10.0.19041.0, Microsoft.NET.Test.Sdk (18.12.0), xunit (2.9.3), xunit.runner.visualstudio (3.1.5), Microsoft.NET.Sdk, net10.0, Microsoft.NET.Sdk, net10.0 (+1 more)

### Community 17 - "RegionPicker"
Cohesion: 0.16
Nodes (4): ConsoleTRApp, Controls, RegionPicker, SwiftUI

### Community 18 - "Overlay"
Cohesion: 0.14
Nodes (4): GlobalShortcut, Overlay, .style, OverlayStyle

### Community 21 - "ConsoleTR.Core"
Cohesion: 0.11
Nodes (4): ConsoleTR.Core, ConsoleTR.App, Application, App

### Community 22 - ".read"
Cohesion: 0.18
Nodes (3): movieFrames(), Snapshot, SubtitleReader

### Community 23 - "TranslationProvider"
Cohesion: 0.25
Nodes (4): DemoProvider, TranslationProvider, .maxConcurrentRequests, DelayedAppleProvider

### Community 24 - "Core.swift"
Cohesion: 0.18
Nodes (8): CoreText, Foundation, DeepLKeyStore, .query, NaturalLanguage, Synchronization, Translation, Vision

### Community 26 - "Controller.swift"
Cohesion: 0.33
Nodes (4): AVFoundation, Combine, RecentTranslation, UniformTypeIdentifiers

### Community 30 - "pull_request_template.md"
Cohesion: 0.50
Nodes (3): Güvenlik kontrol listesi, Nasıl test edildi?, Ne değişti?

## Knowledge Gaps
- **89 isolated node(s):** `CoreImage`, `game`, `obsMain`, `other`, `image` (+84 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 215 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **7 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Controller` connect `Controller` to `LiveCapture`, `.flowingCaptions`, `Track`, `RegionPicker`, `Overlay`, `AppFailure`, `.process`, `.read`, `TranslationProvider`, `.request`, `Controller.swift`, `CaptureTarget`?**
  _High betweenness centrality (0.098) - this node is a cross-community bridge._
- **Are the 17 inferred relationships involving `Controller` (e.g. with `.body` and `.body`) actually correct?**
  _`Controller` has 17 INFERRED edges - model-reasoned connections that need verification._
- **What connects `CoreImage`, `game`, `obsMain` to the rest of the system?**
  _89 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Native` be split into smaller, more focused modules?**
  _Cohesion score 0.06315789473684211 - nodes in this community are weakly interconnected._
- **Why does `LiveSession` connect `Native` to `Task`, `TrackManager`, `NormRect`, `Window`, `.Merge`, `ConsoleTR.Core`?**
  _High betweenness centrality (0.057) - this node is a cross-community bridge._
- **Are the 10 inferred relationships involving `TrackManager` (e.g. with `.ClippedReadingsDoNotMoveTheOverlay()` and `.EngineFailureIsReported()`) actually correct?**
  _`TrackManager` has 10 INFERRED edges - model-reasoned connections that need verification._
- **Should `TextRole` be split into smaller, more focused modules?**
  _Cohesion score 0.12631578947368421 - nodes in this community are weakly interconnected._