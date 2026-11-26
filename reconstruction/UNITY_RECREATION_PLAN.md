# Slay the Spire 2: Unity recreation plan

Prepared 2026-11-27 from the installed build. Target: an editable Unity project and Windows player matching this specific build's gameplay, presentation, content, and multiplayer behavior. This is a feasibility analysis and implementation plan, not a completed port.

Updated for Codex execution on 2026-11-27: the technical phases below now have an explicit task workflow, dependency-ordered backlog, tool/skill recommendations, and evidence requirements. These are implementation instructions for future work; updating this plan has not installed plugins, connected Unity, started a persistent goal, or created the Unity project.

Updated after inspecting the existing `D:\ForgetfulRocky` Unity project on 2026-11-27: use it as a donor for presentation, imported images, and prototype flows. The recreation project remains to be created. The reuse findings below are based on source and serialized assets, not a successful Editor run or a comparison against the original game.

## Conclusion

A high-fidelity Unity recreation appears technically feasible, but it is a substantial engine migration and behavioral reconstruction project. There is no direct Godot-to-Unity conversion. The separate managed game assembly, preserved resource paths, readable scenes, and unencrypted pack directory are favorable. Exact parity remains unproven until recovered logic and assets pass runtime comparison tests.

The existing ForgetfulRocky project provides a useful head start, especially for card interaction, HUD/popup prefabs, and a large imported Spire image collection. Selectively adapt these into the isolated recreation project. Its combat rules, save schema, RNG, and unfinished state-machine rewrite are not a verified Slay the Spire 2 core.

Assume authorized access to any original code, artwork, fonts, music, and middleware used in the resulting project; this inventory does not establish redistribution rights. Replacement artwork would change the visual-parity target.

## Verified baseline

- `release_info.json`: v0.111.1, commit `cc1f9462`, build date 2026-11-13. Freeze this version rather than tracking future Steam updates.
- `sts2.runtimeconfig.json`: .NET 9, included runtime 9.0.7.
- `sts2.deps.json`: GodotSharp and Godot.SourceGenerators 4.5.1; Steamworks.NET, SmartFormat, Harmony, and Sentry dependencies.
- PCK header independently reports Godot 4.5.1, pack format 3, flags 2. Directory parsing found 15,891 entries and zero entries flagged as encrypted. Every listed offset and length is within the pack. This does not verify every payload checksum.
- `sts2.dll`: 9,757,184 bytes. Readable assembly strings expose combat, commands, hooks, models, RNG, saves, multiplayer, replay, and presentation namespaces. Method bodies and dependency boundaries have not yet been decompiled or audited.
- `SlayTheSpire2.pck`: 1,990,739,928 bytes. It contains 1,037 `.tscn`, one `.scn`, 2,296 `.tres`, 3,555 `.ctex`, 741 `.json`, 164 `.spskel`, 170 `.spatlas`, 100 `.gdshader`, seven shader includes, and 12 `.bank` entries. Counts include support/development content and do not equal unique gameplay objects.
- All 3,441 `.cs` entries are one byte; a sampled CombatManager entry is a newline. These are source-path placeholders, not recovered source code.
- Direct model-folder placeholder counts: 596 Cards, 300 Relics, 268 Powers, 121 Monsters, 91 Encounters, 68 Events, 65 Potions, 23 Enchantments. Excludes nested folders; may include inactive or helper implementations. Confirm active registry membership before estimating final content coverage.
- Character paths include Ironclad, Silent, Defect, Necrobinder, Regent, plus DeprecatedCharacter, Deprived, and RandomCharacter. Do not infer eight playable characters from this list.
- Localization folders cover 16 language codes. Sampled English card JSON contains dynamic formatting expressions and custom rich-text tags, so importing literal strings alone will not reproduce tooltips.
- Sampled combat scene is readable Godot text, references radial blur, combat UI, a shared font, and `MegaLabel`. A 960x540 pivot suggests a 1920x1080 layout reference, but project configuration and runtime capture must confirm that.
- Sampled character-select Ironclad skeleton header identifies Spine 4.2.40. Check all skeleton versions before choosing the runtime.
- FMOD and FMOD Studio DLL file versions report 2.3.6 (build 149358).
- A Unity 2022.3.62f3 Editor directory exists locally. Editor launch and license status were not tested. `dotnet --list-sdks` returned no installed SDK entries; `ilspycmd` was not found on PATH.

Reproducible evidence: `pack-inventory.csv`, `pack-summary.json`, `model-path-counts.json`, `assembly-symbols.txt`, and `baseline-hashes.json` in this directory. Assembly strings are discovery hints, not a reliable type metadata dump. Hashes cover release metadata, the game assembly, and the PCK; extend to the executable and native dependencies during baseline capture.

No gameplay session, visual comparison, full extraction, assembly decompilation, Unity import, or network test was performed in this analysis. Original installation files were opened read-only; generated files are isolated in `reconstruction/`.

## Existing Unity project: verified reuse assessment

### Inspection scope and project baseline

Inspected the donor at `D:\ForgetfulRocky`, Git revision `48c68ba`, with no tracked changes reported at inspection time (`reconstruction/` was untracked). Reviewed gameplay/presentation source, package and project settings, representative data assets, and scene/prefab YAML. Paths in this section are relative to that donor root. This was a static inspection; no Editor launch, compile, player build, automated gameplay test, or visual-parity check was performed.

- `ProjectSettings/ProjectVersion.txt` pins Unity **2022.3.62f3**. The project uses the built-in render pipeline (`m_CustomRenderPipeline: 0`) and legacy input (`activeInputHandler: 0`). The product name is `Memory Dungeon`.
- `Packages/manifest.json` declares uGUI 1.0.0, TextMeshPro 3.0.7, Recorder 4.0.3, and Test Framework 1.1.33. DOTween is vendored under `Assets/Plugins/Demigiant/DOTween/`. These are available dependencies, not proof of a passing build. No project-owned test suite or `.asmdef` files were found under `Assets`.
- There are **184 C# files under `Assets/Scripts`**, including **34 under `StateMachine`**, **11 scenes under `Assets/Scenes`**, and **30 prefabs directly under `Assets/Prefabs`**. Build settings enable 10 scenes, beginning with `LoadingScene`; `SampleScene` is disabled. Vendor/example assets are excluded from these counts.
- The implemented combat path is `Battle/BattleManager.cs` → `BattleLogic.cs` → `CardManager.cs` → `BattleExecutor.cs` and `CardEffects/`. `BattleScene.unity` serializes references to the battle manager, hand manager, and card controller. A script-GUID scan found no references to `StateMachine` scripts in `Assets/Scenes` or `Assets/Prefabs`; this does not exclude code-created instances.
- `Assets/Data/Cards/CardList/` contains 19 card assets, while `CardDatabase.asset` lists 12 references. There are 11 enemy configuration assets, one `Rocky` player configuration, and three relic definitions plus their library. These include custom/test content; similarly named cards such as Strike and Bash are not evidence of target-build parity.

### Reuse decisions

| Candidate and source evidence | Useful contribution | Required adaptation / boundary |
| --- | --- | --- |
| `Battle/CardDisplay.cs`, `HandManager.cs`, `CardDragHandler.cs`, `CardClickHandler.cs`, `CardConfirmHandler.cs`; `Prefabs/CardDefault.prefab` | Highest-priority code reuse: TMP card text/images, hover/selection/drag feedback, centered hand spacing, and DOTween draw/discard movement. | Move input through validated Core commands; remove `RunManager`/`BattleManager` singleton dependence from the view layer. Add target selection, controller/focus behavior, dynamic localized text, and reference-matched hand layout. The existing hand is a straight row, not a verified target layout. |
| `Character/PlayerView.cs`, `EnemyView.cs`, `EnemyIntention.cs`; `Battle/HPBar.cs`, `GuardCount.cs`, `DamageText.cs`; `Status/StatusUI*`, `Relic/RelicUI*` | Reusable HUD binding and feedback patterns; corresponding player/enemy, HP, status, relic, and damage-text prefabs already exist. | Drive views from state-change events and clean up subscriptions when rebinding/destroying views. Replace static-avatar tweens with recovered animation integration where needed. Intent text currently concatenates effect descriptions rather than calculating reference-game previews. |
| `Battle/Card.cs`, `CardDB.cs`, `CardEffects/RequestEffect/`, `CardEffects/ExecuteEffect/`, `Character/Player.cs` | Authored card/effect examples, ID lookup, and simple draw/discard/energy operations can accelerate a disposable prototype. The `CreateEffect` split is useful design input. | Keep immutable definitions, but implement unique runtime card instances, upgrades, exhaust/retain and choices against recovered rules. Current piles contain shared `Card` ScriptableObject references; the effect list and self/opponent targeting do not cover the planned Core. |
| `Status/StatusManager.cs`, `WeakStatus.cs`, `VulnerableStatus.cs`, `StrengthStatus.cs`; `Relic/RelicManager.cs`, `RelicEffect/` | Examples of stacking, modifiers, phase hooks, and UI integration. | Reimplement hook ordering and rounding from reference evidence. Fix the concrete defects below before using these even as prototype scaffolding. Three hardcoded custom relic IDs are not a scalable target-content registry. |
| `Room/Story/`, `Room/StoryManager.cs`, `Room/SpecialRooms/Shop/`, `GameSystem/RewardPopup.cs`, `RewardGenerator.cs`, `Room/RestButton.cs` | Story-option, purchase, reward, card-removal, and rest UI flows; reusable popup and slot prefabs for C07. | Retain interaction/layout patterns, replace outcomes, inventory selection, prices, probabilities, and rest rules. Existing story outcomes are a small enum with string values. Map/run generation still needs implementation. |
| `SaveGame/SaveManager.cs`, `RunSaveData.cs`, `GameSaveData.cs`; `GameSystem/RunManager.cs` | JSON persistence and content-ID lookup examples; room-boundary resume wiring. | Replace the schema and storage implementation for versioned, validated, atomic saves. No saved RNG state, combat snapshot, per-card state, or relic counters are present; the seed field is commented out. Resume re-adds relics via equip hooks, so state restoration must avoid replaying gameplay effects. |
| `Loading/`, `GameSystem/Settings/`, `GameSystem/AudioManager.cs`; settings/loading scenes and prefabs | Loading-screen, menu, settings-control, and music-volume scaffolding. | Isolate scene lifecycle and persistent services. `AudioManager` controls an `AudioSource` and PlayerPrefs volume; it does not implement FMOD event/bank behavior. Use original fonts, text and audio for parity. |
| `StateMachine/ActionSystem/BattleActionQueue.cs`, `IBattleAction.cs` | A small sequential coroutine queue with lifecycle notifications, potentially useful for presentation playback. | Do not adopt as the deterministic rules scheduler. `CombatManager` contains fields/comments, `CardData` has empty Start/Update methods, `DamageAction` and turn states are placeholders, and `CardView` animations only wait. `PlayCardAction` disables raycasts and waits for a view; it does not resolve gameplay. |

### Imported art can accelerate the presentation spike

`Assets/Assets/SlaytheSpire/` already contains **1,352 PNG files** with Unity metadata. Folder counts: cards 613, relics 321, monsters 145, characters 47, intents 16, backgrounds 15, combat UI 6, compendium UI 124, energy UI 7, map-room UI 22, reward UI 7, top-bar UI 13, and `cityScene` 16. These are file counts, not unique or verified target-content counts. The sampled `top_bar_gold.png.meta` already configures a single sprite with transparency and no mipmaps.

Use these files before repeating conversion work **when a match to the frozen v0.111.1 reference can be established**. Build an inventory recording local path/GUID, dimensions, hash, source-resource mapping, and verification state. Compare decoded pixels/dimensions against recovered reference textures, then compare their Unity rendering. Folder names such as `spire-codex-*` alone do not establish provenance, target version, completeness, or redistribution rights. Static character/monster PNGs do not replace Spine skeletons, attachments, or animation data; `cityScene/scene.atlas` alone is not a working Spine integration.

The 300Mind/SharpUI packs, Rocky-themed assets, generic music, and existing fonts may support temporary prototypes but are not validated replacements for the original presentation. Preserve selected assets' `.meta` GUIDs and include their transitive sprite/material/font/script dependencies when migrating prefabs. Do not copy all vendor demos or the donor's Library/Temp caches into the new project.

### Concrete blockers to adopting the donor unchanged

These are source-level findings, not runtime-tested failures or claims about the original game's rules:

1. **Presentation affects gameplay randomness.** `Extensions.Shuffle` uses global `UnityEngine.Random.Range`; `Battle/DamageText.cs` and `Room/PreviewEnemy.cs` use the same generator for visual variation. Replace with reference-compatible serialized gameplay RNG streams and a separate cosmetic RNG before seed/replay/multiplayer work.
2. **Status callbacks run twice.** `StatusManager.TriggerPhase` calls `Trigger`, which invokes the phase callback, then `TriggerStatus`, which invokes it again. Weak/Vulnerable decrement their stacks in those callbacks. Replace this with one deterministic hook dispatch plus a separate presentation notification.
3. **Relic coroutine bodies are not executed.** `RelicManager.TriggerRelic` calls `relic.OnTrigger(ctx)` without yielding or enumerating its `IEnumerator`. For example, `RelicAirBlade.OnTrigger` therefore never reaches its status application through that call. Correct the execution contract and test ordering before reuse.
4. **Action completion depends on animation/timers.** `AttackExecute.Resolve` waits for `Character.Attack`, whose subscribers include view tweens, before applying damage. `BattleManager.EnemyActionCoroutine` starts enemy resolution without awaiting it and waits a fixed second instead. `CardController.CardBattleConfirm` launches card resolution without locking all input through completion. Replace with serialized Core commands and independent presentation playback.
5. **The rejected-card path loses its UI reference.** `CardController.CardBattleConfirm` calls `ClearSelection()` and then passes the now-null `selectedCardUI` into `CardInputRouter.CardDeselect`, which calls `ReturnToHand()`. Repair this before the card interaction smoke test.
6. **The gameplay scope is deliberately small.** `BattleManager` holds one enemy; `BattleLogic` refills to six cards and cycles a fixed enemy move list. `RunManager.RoomComplete` hardcodes special floors; `RoomManager` samples up to three next-room options. `LobbyManager` is a local room-choice screen, not a multiplayer lobby. Implement the reference encounter/map/enemy behavior separately.
7. **Editor success would not prove a standalone build.** `Character/Character.cs` and `GameSystem/GameManager.cs` contain unguarded `using UnityEditor;` in runtime source. Remove unused Editor imports or isolate actual Editor code during migration, then verify a Windows build. No existing test suite closes this gate.
8. **Existing layouts are not reference captures.** `BattleScene` uses constant-pixel-size Canvas scaling (`m_UiScaleMode: 0`; stored reference resolution 800×600). Do not interpret that unused reference-resolution field as proof of the actual game size. Rework anchors/scaling and capture against the target build's measured layout.

No Spine, FMOD, Steam/network integration, or localization implementation was identified in the inspected project scripts/package manifest. The donor does not remove those work items, the recovered-logic investigation, or the original parity gates. Estimated savings are concentrated in early UI prototyping and asset preparation; do not reduce the full-project estimate until a migrated example passes its checks.

### Selective migration and acceptance

Add **C00R — Validate the donor and prepare a reusable UI slice**, after C00 and before adopting donor components in C04. This task is pending; only its static inventory is complete.

1. Create a disposable donor copy beneath `reconstruction/work/`, excluding `reconstruction/` itself, `.git`, Library, Temp, Logs, obj, and recordings to avoid recursive copies and stale caches. Preserve Assets/Packages/ProjectSettings and `.meta` files. Use an isolated save location/profile. Open it with the pinned candidate Editor and capture compile/console output and a Windows build result; repair selected blockers only in the copy.
2. Inspect the actual prefab dependency graph. Migrate `CardDefault`, the required card UI scripts, TMP/DOTween dependencies, and selected HUD assets into the new project's Presentation layer. Adapt them to a small state/command interface; do not bring over the entire singleton manager graph merely to make a prefab compile. Add assembly boundaries and explicit runtime instance IDs.
3. Use a dedicated scene to verify draw/hover/drag/cancel, unaffordable-card rejection, successful play/discard, input blocking during resolution, duplicate copies of one card definition, and view teardown/rebind. Capture the real result. These tests establish donor integration only, not Slay the Spire 2 parity.
4. Reconcile one imported card image, background, and HUD icon with the frozen reference; record verified and unmatched assets in the content ledger. Follow C02 extraction for anything absent or unverifiable. C04 must still demonstrate dynamic text, original animation/audio integration, and reference captures.

Gate: a compiling isolated UI slice, working interaction smoke tests, dependency/asset mappings, a standalone build result, and explicit exclusions. If adapting a component costs more than rewriting it against the Core interface, retain only its design/reference value. Leave the original ForgetfulRocky project unchanged during this migration.

## What “identical” must mean

Define parity against v0.111.1 on Windows first. Include all reachable content and modes, unlock progression, controller and mouse behavior, settings, localization, saves, audio, animation, and multiplayer. Identify developer-only and obsolete resources separately.

Functional parity means identical canonical game state after the same initial state, seed, and ordered inputs: HP, block, energy, deck/pile order, statuses, relic counters, targets, rewards, map, and RNG stream state. Stable IDs and integer arithmetic rules must match. Matching a seed without matching RNG call order is insufficient.

Presentation parity means the same composition, text metrics, colors, effects, animation transitions, audio parameters, and input response at specified resolutions. Pixel-perfect equality across different renderers cannot be promised. Establish measured tolerances after a rendering spike and explicitly record any accepted differences.

Distinguish multiplayer feature parity within the recreated game from compatibility with original Steam lobbies, servers, saves, achievements, and mods. Treat original-client network interoperability as a separate feasibility investigation; it is not implied by recreating multiplayer behavior.

## Recommended Unity architecture

Use a pinned, supported Unity Editor whose target platform and middleware combinations pass the initial import spike. The installed 2022.3 Editor can serve as a local prototype candidate; do not lock the entire project to it merely because it is present. For a Unity 6 candidate, verify the selected release's runtime support explicitly: the documented Unity 6.3 API profiles include .NET Standard 2.1 and .NET Framework, so a .NET 9 Godot assembly is not a drop-in Unity plugin. [Unity API compatibility](https://docs.unity.com/en-us/engine/6000.3/manual/programming-environment/overview-of-dot-net-in-unity/dotnet-profile-support).

Proposed project structure:

```text
UnityRecreation/
  Assets/Game/Core/             # engine-independent rules and state
  Assets/Game/Content/          # immutable definitions and stable identifiers
  Assets/Game/Presentation/     # UI, actors, animation, VFX
  Assets/Game/Infrastructure/   # storage, input, audio, network/platform adapters
  Assets/Game/Editor/           # asset import and migration tools
  Assets/Game/Tests/            # parity, integration, and regression suites
  Assets/Scenes/                # Bootstrap, Frontend, Run
  Packages/manifest.json
  ProjectSettings/
Reference/                     # frozen evidence, outside Unity Assets
Tools/                         # inspection, conversion, trace comparison
```

Use assembly definitions to enforce dependencies. Core must not depend on Godot, UnityEngine, FMOD, or Steam. The compiled game will require selected methods to be rewritten or adapted to remove those dependencies; simply recompiling decompiler output is not the design.

Core owns command ordering, hooks, target validation, choices, enemy state machines, all RNG streams, and saveable state. Presentation consumes ordered state-change events and cannot silently advance simulation through animation callbacks. Explicit choice requests pause resolution until deterministic responses arrive.

Keep runtime card/relic/power instances separate from immutable definitions. ScriptableObjects may hold presentation references and authored definitions; mutable combat state belongs in ordinary C# objects. Preserve complex effects as explicit behavior implementations rather than forcing every card into a simplistic data-only effect list.

Start the UI spike with uGUI RectTransforms and TextMeshPro, testing compatibility with Spine UI components. Translate Godot anchors, margins, containers, draw order, input focus, clipping, and mouse filtering. Reimplement MegaLabel formatting, inline icons, pluralization, and numeric previews. This choice remains provisional until the card-hand prototype passes.

## Codex execution workflow

Use Codex as the implementation and verification agent, with the original build as the behavioral reference. Prefer scripts for repetitive extraction/import operations and Unity tooling for live Editor operations. A large prompt to recreate the entire game is not a sufficiently testable unit of work.

### Workspace and durable context

The current writable workspace is the existing Unity donor project at `D:\ForgetfulRocky`, not the Steam installation. During implementation setup, create an isolated project root under `D:\ForgetfulRocky\reconstruction\work\`, with `UnityRecreation/`, `Reference/`, and `Tools/` beneath it. Keep new project files outside the donor's `Assets/` and preserve the donor. Exclude recovered reference binaries, Unity Library/Temp/Logs, and generated caches from source control. Preserve Unity `.meta` files and package locks.

The copied `baseline-hashes.json` records original files under `E:\SteamLibrary\steamapps\common\Slay the Spire 2`; those paths and hashes were not revalidated during the donor inspection. `inspect-install.ps1` currently assumes its parent directory is the game installation, which is false at its current location. As part of C00, give it explicit source-root/output-root parameters before rerunning it; keep outputs in this workspace and original files read-only. Do not run it unchanged against `D:\ForgetfulRocky` or replace reference evidence with donor data.

Create project guidance in the new project's `AGENTS.md` through the available `create-rule` workflow when implementation begins. Record the pinned build, actual setup/build/test commands, source-preservation rule, Core's engine-independence, stable-ID/RNG requirements, asset naming conventions, and evidence needed for completion. Keep feature state in task records rather than expanding instructions indefinitely. Codex supports repository instructions through [AGENTS.md](https://developers.openai.com/codex/guides/agents-md).

Proposed records to create during implementation, not files already present:

- `docs/STATUS.md`: last verified task, unresolved findings, next dependency-ready task, and exact commands to resume.
- `docs/tasks/`: one small work item per file, with prerequisites, allowed edit scope, reference evidence, outputs, acceptance conditions, and result links.
- `docs/decisions/`: version choices, schema decisions, and accepted deviations with reasons.
- `evidence/<task-id>/`: command logs, test results, canonical traces, and actual screenshots; include tool versions and the code revision or file hashes tested.
- `content-index.json`: original path/model ID, active/inactive/unknown classification, Unity asset ID, behavior specification, and verification status. This is a content ledger, not a generated list assumed to be correct.

At the start of a resumed session, read project instructions, STATUS, and the active task; inspect the actual files and latest test evidence before continuing. Keep large decompiled trees and binary inventories on disk and query bounded subsets using `rg`; do not repeatedly paste the whole assembly into context.

### Execution loop and completion contract

1. Select the next task whose prerequisites are proven. Recheck tool availability and the active Unity project before depending on them.
2. Inspect the smallest relevant reference slice. Record whether each rule comes from decompiled code, asset data, observed execution, or an unverified hypothesis.
3. Implement one coherent change using scripts/importers for repetitive work. Keep converters rerunnable, with explicit inputs, stable output mappings, and failure reports.
4. Run the appropriate checks: pure C# tests for rules, EditMode tests for import/data invariants, PlayMode tests for interactions, and actual captures for visual changes. A successful compile alone does not prove fidelity.
5. Diagnose the first divergence and repair its cause. Do not weaken expected values or broaden screenshot tolerances merely to get a pass.
6. Record outputs, exact checks, limitations, and the next task. Report incomplete or unverified work honestly; never mark a phase complete based on file creation alone.

Use a single implementation agent by default. Parallel agents are an optional later acceleration only when explicitly requested or authorized by applicable instructions. If enabled, divide independent investigations or content families after common interfaces stabilize, give each agent disjoint file ownership, and use a single integration owner. Only one agent should mutate a given live Unity Editor/project at a time; separate branches do not isolate shared Editor state.

### First executable backlog

All tasks below are pending except the initial reference inventory and the static donor assessment above. C00R adds donor validation/migration after C00 and before C04 uses donor components; it does not replace C02–C03. The earlier phase estimates remain engineering estimates, not Codex session-duration promises.

1. **C00 — Establish the workspace and toolchain.** Check the existing hashes; extend the baseline to the executable/native libraries; create the isolated workspace and records. Verify the Unity Editor can open a disposable project and that a usable SDK/decompiler exists. Gate: saved version inventory and successful minimal compile. Do not use the large original installation as the Unity Assets directory.
2. **C01 — Connect Editor automation.** After C00, configure and validate one Unity MCP connection. Read project identity, inspect a temporary scene, create/save/reopen a harmless test prefab, run one real test, and read console output. Gate: demonstrated tools against the intended project. If connection is unavailable, implement a documented Unity command-line/Editor-script fallback and mark live MCP features unavailable.
3. **C02 — Recover a bounded reference slice.** After C00, export the relevant managed types and recover one card, character, enemy, and scene asset set. Inspect all warnings. Gate: recoverable files, exact source mappings, and clear unsupported-format findings. Asset-only and assembly-only investigation can proceed without C01.
4. **C03 — Specify rules and trace format.** After C02, trace RNG, one card resolution, one enemy turn, hook ordering, and save state. Define canonical serialization and collect real reference fixtures. Gate: input/actions/expected-state evidence with no invented expected values; explicitly identify unavailable runtime traces.
5. **C04 — Prove presentation.** After C01 or its working fallback, plus C02 and C00R for adopted donor components, import one combat composition, dynamic card text, Spine animation, and FMOD event. Start from the validated donor card/HUD slice and matched imported images where useful. Gate: actual Unity screenshots and observed animation/audio behavior; label any placeholder as provisional, never parity-complete.
6. **C05 — Build the deterministic core.** After C03, implement the minimum state/action/RNG pipeline and trace comparator. Gate: matching action-by-action reference fixtures and save/load continuation. If fixtures are unavailable, unit tests may prove internal consistency but cannot close the parity gate.
7. **C06 — Integrate one complete combat.** After C04 and C05, wire input, choices, presentation events, enemy turns, death, and rewards. Gate: a playable reference scenario with both state evidence and a real visual demonstration.
8. **C07 — Expand to the vertical slice.** After C06, implement the phase 4 scope in small behavior families. Adapt donor shop/reward/story/rest popup patterns where useful, while replacing their rules, RNG, and persistence with reference-derived implementations. Gate: one full short run, save/resume, verified content ledger, and regression evidence.
9. **C08 — Scale content, progression, and multiplayer.** After C07, use the phase 5–6 scope; split work by shared behavior rather than alphabetically by card name. Start each family with a verified example, then batch conversion and tests. Gate: registry coverage plus interaction and multi-client evidence.
10. **C09 — Package and audit parity.** After C08, execute phase 7, including a clean standalone build. Gate: reproducible project/build, complete required coverage, and an explicit remaining-differences report.

Suggested task prompt when implementation is authorized:

> Execute C00 in reconstruction/UNITY_RECREATION_PLAN.md. Inspect the existing evidence first, preserve the original installation, and use reconstruction/work for new project files. Establish the pinned toolchain and project records, run the stated verification, then update STATUS with results and the next task. Do not report a Unity launch or compile as successful without captured output. If setup is blocked, finish independent inspection and record the specific missing prerequisite.

For later tasks, replace C00 with the next ready ID. A separately invoked `goal` skill can track a concrete milestone, such as C06 with its evidence, but no goal is started by this planning document. Tool availability, licensing, network access, and workspace permissions still apply.

## Responsibility split: user, agent, and model

This is the execution breakdown for the plan, added 2026-11-27. It does not start implementation, install dependencies, change the selected model, or launch parallel agents. Use the stage IDs below to choose the next milestone; retain C00–C09/C00R as the technical task references.

### What the user needs to do

Most coding, importing, configuration preparation, and verification should be agent work. The user handles account/license interactions, any required operating-system approval, unavailable desktop interactions, and playtesting/acceptance. Installing every dependency manually is not a prerequisite for starting.

| When | User responsibility | Agent responsibility / completion evidence |
| --- | --- | --- |
| S0: Unity access | Complete Unity Hub sign-in/license activation if required; handle an installer/admin prompt if the environment requires it. | Check the existing 2022.3.62f3 installation first, select a tested Editor/build-module combination, prepare the isolated project, and verify a minimal compile. Do not ask for a second Editor installation unless a concrete compatibility issue requires it. |
| S0: tools | Approve a specific download or out-of-workspace installation only if requested by the environment; account for any required licensed downloads. | Verify/install a usable .NET SDK, pinned ILSpy/GDRETools, Python and `uv` as needed. Prefer project-local tools and prepare exact commands. Git and `uv` should not be reinstalled if already usable. |
| S0: first Unity/MCP connection | If desktop control is unavailable, open the prepared recreation project, complete any Unity dialogs, and start/connect MCP through its Unity window. Enable the client connection if the app requires a user action. | Prepare the pinned Unity MCP package and client configuration, validate the actual endpoint and intended project, then run C01. A skill file or a green status indicator alone is not proof that this session can operate the Editor. |
| During Editor work | Keep the intended Unity project and MCP connection available. Avoid editing the same scene/assets while the agent operates them. Reopen/reconnect only when necessary. | Handle routine compilation waits, reconnect checks, scene/prefab edits, test runs and captures through verified tooling. Pure code/data tasks can continue while the Editor is closed. |
| S1 and later reference gaps | Launch/play the original game or reproduce a requested scenario when desktop/reference automation is unavailable; provide a capture or observations if needed. | First inspect accessible assets/code/traces. Give a precise capture recipe: build, seed/state, actions, resolution and expected observation points. Do not ask the user to manually inventory hundreds of cards. |
| S3–S9 milestones | Play the build and judge controls, readability, animation/audio feel, and any proposed scope deviations. Supply a second client/account/device only if a particular multiplayer/platform test requires it. | Supply a runnable build, short test route, automated results and known differences. Investigate failures rather than making the user debug the implementation. |

**Setup observations, checked 2026-11-27:** no running process named `Unity` was found, and no Unity MCP tools are exposed to this session. `uv --version` returned 0.12.3; Git and `dotnet` resolve on PATH, but `dotnet --list-sdks` returned no SDK entries. `python --version` failed to launch the WindowsApps executable in this session, so a usable Python runtime remains unverified. This does not prove Python is absent. No installation or license activation was attempted.

For the first connection, the agent should prepare the project before the user opens it. The documented MCP route is Unity's Package Manager Git-package installation, followed by the setup wizard or **Window → MCP for Unity**, where the server/connection is managed. Pin the selected package revision instead of leaving a moving branch. Follow the actual client's configuration format and endpoint. [MCP for Unity installation](https://coplaydev.github.io/unity-mcp/getting-started/install), [Codex MCP configuration](https://learn.chatgpt.com/docs/extend/mcp?surface=cli).

Required capabilities are a usable Unity Editor, build tooling, reference recovery tools, and either verified MCP access or the documented Editor-script/command-line fallback. Spine and FMOD integration become necessary at the presentation portability gate. No additional generic design/browser plugins are required. The existing Unity orchestrator skill is already present; installing the runtime bridge is a separate step.

### Work the agent can do before Unity/MCP is ready

- Create the isolated workspace, task records, project scaffolding and dependency inventory.
- Correct the inspection script's source/output paths, validate reference hashes, inventory/map images and content IDs, and prepare bounded recovery scripts.
- Inspect recovered code, write evidence-backed rule specifications, and define commands, snapshots and test fixtures.
- Implement and run the pure C# Core and comparison tools once the .NET test toolchain works. Prepare Unity adapters/importers on disk; label them unverified until Unity compiles and exercises them.

Do not stop all work at a missing MCP connection. Conversely, file creation and pure C# tests cannot close Unity import, visual, audio, or player-build gates.

### Model allocation without weakening quality

**Default implementation model: GPT-6.2 Sol. Reserve GPT-6.2 Astra for ambiguity, shared-system design, difficult debugging, and critical reviews.** Official guidance positions Sol for complex work at lower cost and Astra for the most demanding tasks. The allocations below are project-specific recommendations, not a guarantee that either model will produce correct code. Actual account availability and charging must be checked in the user's client; no savings percentage is assumed. [OpenAI model guidance](https://developers.openai.com/api/docs/guides/latest-model).

| Work | Suggested model | Conditions for using it |
| --- | --- | --- |
| File inventories, hashes, path/GUID mapping, manifests, repetitive import/data generation | Sol for writing/repairing scripts; deterministic scripts for repeated execution | Validate counts, mappings, schemas, and idempotence. Do not spend model calls manually reproducing a converter's output. |
| Workspace setup, package wiring, build wrappers, small Editor utilities | Sol | Exact version/command requirements, bounded edits, and real compile/test evidence. Escalate an unclear toolchain/API conflict rather than guessing. |
| Donor UI adaptation, menus, popup bindings, HUD, settings, ordinary scene wiring | Sol | Stable Core/presentation interface, reference layout/capture, and input/lifecycle checks. Escalate unresolved rendering or middleware behavior. |
| Straightforward damage/block/draw cards and relics using an existing verified hook | Sol | Reference rule, proven implementation example, stable IDs, and interaction fixtures. A familiar card name is insufficient. |
| Tests, regression execution, content coverage and documentation | Sol | Expected results come from reference evidence or reviewed contracts; do not derive all expected values from the implementation being tested. |
| RNG algorithm/call order, command/hook ordering, runtime identity, save/replay contracts | Astra leads design and reviews; Sol can implement bounded pieces afterward | Establish fixtures and interfaces first. Shared-contract changes return to Astra review. |
| Novel relic/special-card interactions, recursive triggers, cancellation, death timing, character-specific systems | Astra for the first mechanism and ambiguous cases; Sol for proven variants | One verified mechanism before batching a family; interaction tests must include existing content. |
| First Spine/FMOD/shader portability investigation, network authority and desync diagnosis | Astra | Cross-system uncertainty and reference fidelity dominate; Sol can do repetitive wiring once the approach is proven. |

Use Sol at moderate reasoning effort for ordinary bounded work; increase effort for a difficult but well-specified task. These are starting settings to evaluate, not measured quality guarantees. An even smaller available model may maintain task records or transcribe validated data, but should not own new gameplay semantics or acceptance decisions. Sol is the recommended lower-cost coding tier for this project.

**Handoff contract:** every task includes prerequisites, allowed files, relevant source evidence, a stable interface, one proven example where applicable, exact validation commands, and expected evidence. At completion, record changed files, tests actually run, unresolved differences and the next task in STATUS. This keeps a model switch from depending on unstated conversation context.

**Quality gate:** evaluate Sol on a small representative batch before assigning an entire content family. Require the same build, trace, interaction and visual checks regardless of model. Review every new shared mechanism and contract change with Astra; after a family is proven, review variants according to risk and run all applicable automated checks. A passing compile or model review alone is never parity evidence. Escalate immediately for conflicting reference evidence or an interface change, and after two unsuccessful focused fixes for the same unexplained divergence. Do not loosen tests to keep work on a cheaper model.

## Delivery stages: core, mechanics, content, and progression

Here, **combat mechanics** means powers, relic triggers, potions, unusual card behavior and character-specific resources. **Meta progression** means persistent unlocks, collection/history, difficulty progression and settings between runs. Unity `.meta` files are asset identity/import metadata and must be preserved; they are unrelated to either gameplay category.

Build the extension points for advanced mechanics early, but defer the bulk of advanced content until ordinary combat is proven. A few representative status/relic interactions belong in the early proof so the Core is not designed only for basic attacks.

| Stage | Deliverable and boundaries | Ownership | Dependencies / exit gate | Existing task mapping |
| --- | --- | --- | --- | --- |
| **S0 — Workspace and tools** | Isolated recreation project, pinned toolchain, records, verified Editor access, MCP or working fallback, disposable donor copy. | Sol executes; user handles access/dialogs as above. | No prerequisites. Minimal compile, one actual Editor test, correct project identity and build/tool logs. | C00, C01, start C00R |
| **S1 — Reference and contracts** | Recover a small reference slice; specify IDs, RNG, commands, snapshots, hook order and trace format. Map a sample of donor images. | Astra leads semantics; Sol handles recovery/indexing scripts. User supplies unavailable observations. | After S0 toolchain. Evidence for one card, enemy turn and representative status/relic behavior. Record unknowns explicitly. | C02, C03 |
| **S2 — Core game logic** | Engine-independent entities/card instances, draw/discard/exhaust zones, energy, block/damage, targets, turns, enemy moves, death, ordered actions and choices, RNG streams, serializable combat state and headless runner. | Astra owns contracts/review; Sol implements bounded, specified modules. | After S1. Action-by-action reference matches; rejected actions do not mutate state; save/restore continues the same RNG and outcomes. No animation-driven state changes. | C05 |
| **S3 — One playable combat** | Migrate the donor card/HUD slice, connect input to Core, render one encounter, prove original dynamic text, animation and audio. Include representative basic status/relic behavior already specified in S1. | Sol handles ordinary UI/adapters; Astra handles first middleware integration and hard divergences. User playtests. | S2 plus C04 portability proof and C00R. A complete encounter with valid/invalid targeting, turn changes, death and rewards; trace and actual capture evidence. | C00R, C04, C06 |
| **S4 — Relics and special-card mechanics** | Expand hooks, persistent combat/run counters, choices, modifiers, special card lifecycles, potions and character mechanics found in the active reference registry. Implement examples by behavior family. | Astra develops/reviews each novel mechanism; Sol ports verified variants. | After S3; basic hook contracts already exist in S2. Interaction and save/replay fixtures pass, including trigger order, nested actions and cleanup. | Extended C05/C06, preparation for C07/C08 |
| **S5 — Complete run / vertical slice** | Map/encounters, rewards, shop/removal, rest, event choices, boss flow and resumable run saves. Target one character and the phase 4 representative content set. | Sol implements established flows; Astra reviews map RNG, cross-room state and save semantics. User plays the short run. | After S4 mechanisms needed by selected content. Complete a short run, resume at supported checkpoints, preserve map/RNG/relic state and compare reference behavior. | C07 |
| **S6 — Content and character expansion** | Port active cards/relics/powers/potions/enemies/events, remaining character systems and other reachable modes in verified families. Reconcile asset/localization mappings. | Sol owns routine family batches; Astra owns new mechanisms and ambiguous rules. | After S5. Any new mechanism repeats the S4 process. Active-registry coverage plus interaction tests; unverified entries remain visibly pending. | Content portion of C08 |
| **S7 — Meta progression** | Persistent unlocks, collection/history, difficulty/progression, profile/settings and migrations as found in the frozen build. Separate profile state from current-run state. | Sol implements specified screens/data flows; Astra reviews progression rules and migrations. User checks representative unlock routes. | After S5 and S1 progression evidence; can overlap S6 once IDs are stable. Verified unlock/locked-content behavior and restart/migration fixtures without duplicate rewards. | Progression portion of C08 |
| **S8 — Multiplayer and platform** | Lobbies, authority/ordered actions, synchronized choices, state checksums, reconnect/disconnect and cooperative rules; platform integration where in scope. | Astra leads protocol/desync work; Sol handles specified UI/transport adapters and harnesses. User helps with client/account access if needed. | Investigate protocol in S1; begin integration after S5 deterministic runs, using S6 content as available. Multi-client traces agree under failure scenarios. Original-client interoperability remains separate. | Multiplayer portion of C08 |
| **S9 — Fidelity and release** | Full visual/audio/input/localization pass, supported resolutions, performance, clean Windows player, reproducible packaging and remaining-differences audit. | Sol handles routine fixes/builds; Astra reviews unresolved systemic differences. User performs final play/feel checks. | Required S6–S8 scope complete. Original phase 7 gates, content coverage and standalone regression pass; no hidden required deviations. | C09 |

Presentation work for S3 can proceed after S1 while S2 is being implemented, provided the event/command interfaces are agreed. User access issues in S0 block only dependent work. This overlap describes scheduling, not an instruction to launch simultaneous agents; a single agent may alternate tasks. Only one agent/operator should mutate a shared live Unity project at a time.

### S4 breakdown: relics and special cards

Order these by dependency; examples are categories to confirm in recovered code, not assertions that every mechanic exists in the frozen build.

1. **S4a — Hook and modifier contract.** Establish exactly when hooks run, their ordering, stacking/rounding, scope, cancellation, queued/nested actions, and cleanup. Cover combat start/end, turn boundaries, card play/draw/discard/exhaust, damage/death, and run events where the reference uses them. Astra leads; Sol can implement a specified dispatcher and fixtures.
2. **S4b — Simple powers and relics.** Implement one example for additive modifiers, timed stacks, start-of-combat/turn effects, and once-per-turn/once-per-combat counters. Persist owner/counters correctly. Sol can batch others only after these examples pass; do not treat the donor's double-dispatch or unexecuted coroutine as reference behavior.
3. **S4c — Card lifecycle and choices.** Add retained/exhausted/temporary/generated/copied/upgraded cards, variable costs, target/pile selection and multi-hit behavior where verified. Preserve instance IDs and distinguish playing, copying, creating and moving a card. Astra specifies new semantics; Sol implements variants.
4. **S4d — Interactions and character systems.** Add reactive effects, prevention/replacement, chained triggers and character-specific resources/entities. Test relic–card, power–card and death-trigger interactions, including choices that interrupt resolution. Astra owns novel interactions; use reference traces to avoid imposing invented universal ordering.
5. **S4e — Content production.** For each family, define stable ID, localized text keys, art references, behavior implementation, state schema, upgrade/unlock data where applicable, and verification status. Sol produces batches using the proven contract; validators detect duplicate IDs, missing assets and untested registrations.

Acceptance examples: a newly added relic does not change unrelated RNG streams; save/load preserves its counter without retriggering equip effects; copied cards have appropriate independent runtime state; queued effects on a dead/removed target follow the reference rule; changing animation speed does not change a combat trace. Expected outcomes must come from reference evidence.

### Suggested task sizes and model-switch prompts

Use one system contract, one UI interaction, or a small behavior-family batch per task. Start content production with one example and then roughly 5–10 similar items; reduce the batch for novel effects. Do not give a lower-cost model an instruction such as "finish all relics" before the hooks, fixtures and ledger exist.

For a Sol implementation task:

> Execute the next dependency-ready task in stage Sx of reconstruction/UNITY_RECREATION_PLAN.md. Read STATUS, its task record, reference evidence and the established interfaces first. Change only the allowed files. Preserve the donor and original reference files. Run the stated checks, record actual results and unresolved differences, and update STATUS. Escalate ambiguous rules or shared-contract changes rather than inventing behavior. Do not mark parity complete without the required reference evidence.

For an Astra design/review task:

> Specify or review the named mechanism against recovered code and runtime fixtures. Check action/hook order, RNG consumption, identity, persistence and interactions. Resolve the first unexplained divergence; do not broaden tolerances or rewrite expected fixtures to match the implementation. Produce a bounded implementation contract and acceptance cases that Sol can execute.

**First practical assignment:** run S0/C00 with Sol, asking the user only for actual access/install/dialog steps that cannot be automated. Then use Astra for S1/C03 contracts while Sol-sized recovery and donor preparation tasks remain independently available. No need to keep Astra on routine inventories, package wiring or every ordinary card.

## Plugins, skills, and tools that can accelerate Codex

Availability checked in this session on 2026-11-27. A skill supplies a workflow; an MCP integration supplies callable Editor capabilities; Unity packages supply runtime functionality. They are separate dependencies.

### Highest priority: Unity Editor automation

The [unity-mcp-orchestrator skill](C:/Users/ADMIN/.codex/skills/unity-mcp-skill/SKILL.md) is available locally. No Unity-named tools are exposed in this session, so a working Editor connection is not yet verified. The plugin-directory search for Unity returned no relevant Unity integration; that search is not exhaustive. More options may exist in the [plugin directory](https://chatgpt.com/plugins).

Use [CoplayDev MCP for Unity](https://github.com/CoplayDev/unity-mcp) as a candidate matching the local skill. Its upstream setup documents a Unity package plus an MCP server, with Unity 2021.3 LTS or newer and Python 3.10+ with `uv`; verify requirements for the version actually selected. Pin a tested release/commit rather than leaving the dependency on a moving branch. [Installation instructions](https://coplaydev.github.io/unity-mcp/getting-started/install).

Setup task: verify Git/Python/uv, install the selected Editor package in the new project, configure its local server through the supported Codex MCP configuration, and perform C01. Follow the server's actual endpoint/schema, not an invented URL or tool signature. [Codex MCP documentation](https://developers.openai.com/codex/mcp). No package installation or global configuration changes were performed for this plan update.

Once connected, apply the local orchestrator skill: inspect Editor/project state, batch independent scene/prefab operations, wait for compilation/domain reload, check the console, and run Editor tests before capturing screenshots. Avoid a redundant refresh when a tool already triggers compilation. Save assets and verify them after reopening. Discover actual tool schemas; skill examples can differ across server versions. Use reduced-resolution captures for iteration and full reference-resolution captures for parity decisions.

Expected benefit: fewer manual scene, prefab, import, console, and test operations. It does not recover Godot assets or infer gameplay rules. When unavailable, Codex can still edit C# and run deterministic Unity Editor scripts/command-line tests, subject to a working Editor/license; screenshots and interactive testing need a separately verified capture path.

### Available skills worth using at specific milestones

- **`create-rule`** — Available in this session; use during C00 to create scoped project instructions and verification commands. Keep it separate from permission changes. Local [skill](C:/Users/ADMIN/.agents/skills/create-rule/SKILL.md).
- **`skill-creator`** — Available; use after a conversion or parity workflow succeeds repeatedly, to package that proven workflow with scripts and examples. Good candidates are `recover-reference-slice`, `port-content-family`, and `compare-combat-traces`. These custom skills do not exist yet. Avoid encoding guessed formats or untested commands. Local [skill](C:/Users/ADMIN/.codex/skills/.system/skill-creator/SKILL.md); [Codex skill documentation](https://developers.openai.com/codex/skills).
- **`goal`** — Available for an explicitly requested sustained milestone. Pair the objective with the same evidence gates as the task record; do not substitute a shorter demo for the requested milestone. Local [skill](C:/Users/ADMIN/.agents/skills/goal/SKILL.md).
- **`review-bugbot` / `review-security`** — Available as explicit review workflows. Use bug review for core ordering, RNG, persistence, and content integration; use security review selectively for extractors, save parsers, and network input. Their reviews use subagents and do not replace reference parity tests. Invoke the specific review when requested instead of automatically starting delegated work. Local [bug review](C:/Users/ADMIN/.agents/skills/review-bugbot/SKILL.md) and [security review](C:/Users/ADMIN/.agents/skills/review-security/SKILL.md).
- **`walkthrough-artifacts`** — Listed, but the inspected workflow targets a cloud capture environment with recording/upload tools not verified here. Treat it as conditional, not a ready local recorder. For this Windows project, first use verified Unity captures and local evidence files; use that skill only if its required capture tools become available. Local [skill](C:/Users/ADMIN/.agents/skills/walkthrough-artifacts/SKILL.md).

These recommendations identify when to apply each skill; they do not install or invoke those future workflows. For this planning update, plugin-management and the Unity orchestrator instructions were consulted.

### External tools and runtime packages

- **ILSpy/ilspycmd and GDRETools:** highest value for reference recovery in C02. These are external tools, not Codex plugins. Check their pinned versions against .NET 9 and Godot 4.5.1/PCK v3. Record warnings and keep a reproducible command wrapper.
- **Unity Test Framework and small custom Editor importers:** central to C01 and C04–C09. Import scripts should convert manifests to assets/prefabs in bulk and emit failures, rather than depending on thousands of individual AI-driven UI operations.
- **Compatible Spine runtime and FMOD Unity integration:** required portability investigations in C04; see phase 2 for version caveats. They reduce the amount of animation/audio infrastructure to rebuild but do not automatically port Godot scene bindings.
- **Existing PowerShell inspection script:** its parser produced the original inventory, but its current parent-directory assumption is invalid in this donor workspace. Parameterize source/output roots in C00 before rerunning; then extend cautiously with checksum validation and bounded extraction rather than rebuilding the inventory manually each session.

Figma, Sites, image generation, scheduling, and generic browser plugins are not prerequisites for this native Unity port. Generated replacement art would not establish identical visuals. Browser tools may help with web documentation but are not evidence of control over the desktop game or Unity Editor.

### Where the time savings should come from

Prioritize deterministic converters, bulk imports, cached reference indexes, targeted decompilation, reusable parity fixtures, and automatic regression reports. Avoid repeated whole-project decompilation, repeated asset conversion without changed inputs, or excessive fine-grained Editor calls.

Do not apply an assumed Codex speed multiplier to the estimates below. Measure time to produce a verified content family, average repair work, import failure rates, and unresolved trace divergences during C02–C07. Re-estimate the remaining work from those results. Faster code generation does not remove runtime, content-coverage, or fidelity verification.

## Implementation phases and exit gates

### 0. Preserve and specify — 3–5 working days

Capture hashes, runtime versions, project settings, launch arguments, and a complete file manifest in a separate reference workspace. Keep Steam updates from silently changing the reference by using a frozen copy. Inventory active modes and screens through runtime observation. Work with disposable profiles and copied saves.

Produce a parity checklist, a source-to-target identifier map, and fixed capture scenarios. Gate: a repeatable reference build and agreed scope, including whether old save imports and original-client networking are required.

### 1. Recover and map — 1–3 weeks

Use a compatible ILSpy build to export `sts2.dll`, resolving references from `data_sts2_windows_x86_64`. Pin the decompiler version; preserve warnings and identify generated async state machines. The documented project export command is `ilspycmd -p -o <output> <assembly>`; add reference-directory options supported by that pinned version. [ILSpy command documentation](https://github.com/icsharpcode/ILSpy/blob/master/ICSharpCode.ILSpyCmd/README.md).

Recover a reference Godot project with a tool verified against PCK v3/Godot 4.5.1. GDRETools is a candidate, not a tested dependency in this workspace. Inspect its recovery report for unsupported custom resources. [GDRETools](https://github.com/GDRETools/gdsdecomp).

Follow import/remap files to recover textures, fonts, skeletons, atlases, audio banks, and resource relationships. Use sanitized paths and reject traversal when extracting; validate sizes and hashes. Do not treat `.ctex` as PNG or assume all `.spskel`/`.spatlas` data can be renamed without inspection.

Trace CombatManager, RunManager, Commands, Hooks, GameActions, MonsterMoves, MegaRandom, Rng, PlayerRngSet, save serialization/migrations, and model registries. Investigate AutoSlay and replay/checksum code as possible reference-test tools; their presence does not prove they can run independently.

Deliver a dependency graph, active content registry, rules specification, and an asset conversion report. Gate: one card's complete resolution path and one enemy turn are understood, including random draws and hook ordering.

### 2. Prove asset and UI portability — 1–2 weeks, overlapping phase 1

Import one character, enemy, background, card, tooltip, font, and sound event into Unity. Resolve texture filtering, atlas trimming, alpha blending, premultiplied alpha, color space, sorting, clipping, and animation event timing.

For the sampled skeleton, investigate Spine 4.2-compatible runtime support first. Pin compatible versions after checking every skeleton header; current Spine documentation warns that 4.2-or-earlier skeleton data is not readable by the 4.3 runtime. [Spine Unity installation](https://us.esotericsoftware.com/spine-unity-installation).

Try original FMOD banks with a compatible Unity integration, validating event GUIDs, parameters, buses, snapshots, and bank loading. Do not assume banks reconstruct the original editable audio project. [FMOD Unity bank integration](https://www.fmod.com/docs/unity/user-guide.html).

Rebuild representative Godot shaders in Unity shader code or Shader Graph and compare captured results. Gate: the representative combat composition works with correct animation, text, transparency, and audio. Stop expanding art conversion if this spike reveals incompatible data.

### 3. Establish deterministic combat — 3–6 weeks

Implement state models, ordered actions, hook dispatch, RNG streams, draw/discard/exhaust, energy, block, damage, targeting, turn boundaries, enemy intentions, death, and rewards. Preserve rounding, cancellation, recursive triggers, simultaneous events, and object lifetime rules from observed/decompiled behavior.

Build a reference trace recorder through available mod/debug/replay facilities, or a controlled instrumented copy where needed. First prove instrumentation does not change timing-dependent choices or random draws. Compare canonical snapshots at every logical action boundary, not just final outcomes.

Start with attack, defense, draw, status, upgrade, relic trigger, potion, and death interactions. Gate: zero unexplained state divergence across the initial deterministic scenario corpus. Coroutine timing cannot substitute for correct resolution order.

### 4. Deliver one playable vertical slice — 3–5 weeks

One character, about 20 representative cards, 10 relics, five enemies, a boss, map navigation, rewards, shop, rest site, one event, and save/load. Counts are proposed milestone scope, not claims about the original game.

Include drag targeting, keyboard/controller navigation, hand layout, tooltips, intents, damage feedback, pause/settings, and one complete short run. Gate: the run can be completed, saved, resumed, and replayed against the reference traces without divergence, with approved visual comparisons.

### 5. Expand content and progression — 8–16+ weeks

Port active content in behavior families; reconcile each definition with its registry, assets, localization, unlock conditions, and upgrades. Cover character-specific systems, powers, enchantments, events, map generation, encounter pools, economy, difficulty, custom/daily modes where present, and timeline/progression.

Track every item as discovered, specified, implemented, and verified. Each complex implementation needs representative behavior fixtures, including interactions with earlier families. Gate: every active registry item is accounted for and every included mode completes end-to-end. The path counts above determine investigation workload, not automatic acceptance.

### 6. Multiplayer and platform behavior — 4–8+ weeks

Investigate protocol and authority decisions in phase 1; integrate full multiplayer after deterministic solo behavior works. Implement ordered choices/actions, lobbies, synchronization, checksums, reconnects, disconnections, save/resume, and any cooperative effect scaling found in the reference.

Keep transport behind an interface. Verify actual replay/lockstep behavior before choosing a network model. Test with controlled delay, dropped connections, duplicate messages, and reordered delivery where the transport permits it. Gate: no unexplained divergent state across repeatable multi-client runs. Steam backend behavior and cross-client compatibility require separate evidence and appropriate application configuration.

### 7. Full parity and packaging — 4–8+ weeks

Finish shaders, animation transitions, audio mixing, all supported languages and glyphs, accessibility/settings, screen scaling, controller focus, progression, achievements, and save migrations within scope. Profile allocation, load times, frame pacing, and memory on a fixed machine. Include a standalone build smoke test rather than relying only on Editor play mode.

Deliver a version-pinned Unity project with Assets, Packages, ProjectSettings, deterministic tests, conversion tools, build instructions, content coverage report, and a documented list of remaining differences. Gate: every required parity item is verified or explicitly accepted as a deviation; unresolved required differences mean the game is not yet identical.

## Validation strategy

- Rules: trace-based tests covering stack order, rounding, multi-hit attacks, draw exhaustion, card creation/copy/upgrade, damage prevention, targeting, death triggers, and chained choices.
- Randomness: exact output sequences for each RNG stream, seed hashing, shuffle algorithm, call counts, and serialized/restored state.
- Saves: controlled old/new fixtures, interrupted writes, invalid files, and deterministic continuation after load. Never test migrations against the only copy of a real profile.
- Content: verify registry coverage and referenced assets; do not equate successful import with working behavior.
- Visuals: matched screenshots at confirmed reference dimensions and additional aspect ratios, with deterministic animation timestamps. Separate moving effects from stable UI comparisons.
- Audio: verify event/parameter traces and transitions before relying on waveform comparison, which can vary with mixer timing.
- Multiplayer: compare canonical state hashes at each agreed boundary and retain the first divergent action for debugging.
- Performance: establish measured baseline values first; set concrete budgets after profiling rather than inventing them from file sizes.

## Effort and largest risks

These are planning estimates, not measured implementation rates. A capable developer might produce a faithful limited combat prototype in 4–8 weeks; a playable vertical slice is more plausibly 8–16 weeks. A complete high-fidelity recreation is a multi-person project: budget roughly 30–60+ person-months, potentially 9–18+ calendar months with 3–5 experienced contributors. A solo effort could take multiple years. Re-estimate after phases 1–4; the phase ranges overlap and do not constitute a fixed delivery promise.

The largest uncertainties are the actual Godot coupling in game logic, recoverability of imported assets, behavioral details hidden in async/event ordering, complete content interaction coverage, and multiplayer/platform compatibility. Recovering C# text reduces discovery effort but does not eliminate porting or verification work. Original editable art, audio projects, build tools, and tests may not be recoverable from a shipped build.

## Immediate next milestone

Start with a two-week feasibility sprint: revalidate the reference location/baseline; set up a pinned decompiler; validate an isolated donor copy and migrate one card/HUD slice (C00R); map core dependencies; reconcile existing images and recover missing assets; build a Unity card/character rendering scene; record and reproduce one combat trace. End with demonstrated asset fidelity, measured donor-adaptation and logic-porting samples, and revised estimates. Do not schedule the full content migration until these results are available.
