# Student Notes — Technical & Performance Audit

Audit scope: source-code review of the Flutter application on the modernization branch. This is a static review, not a device benchmark. Frame rate, startup time, memory use, APK size, and battery impact have not yet been measured on physical devices.

## Current improvements in this branch

- Material 3 app shell with persistent bottom navigation.
- Lazy/sliver-based home and list rendering where appropriate.
- Searchable notes with form validation, edit flow, and undo for deletion.
- Checklist completion state is now persisted separately from the legacy title list, so existing checklist entries remain readable after upgrade.
- Progress indicator and clearer empty/loading states for checklist.
- GitHub Actions runs dependency resolution, static analysis, and widget tests.

## Findings and priorities

| Priority | Area | Finding | Recommended action |
|---|---|---|---|
| High | Task reminders | The current task reminder implementation schedules every reminder with notification ID `0`. Notifications can replace one another; editing/deleting can cancel the wrong reminder. | Introduce a stable per-task ID, initialize timezone data explicitly, request Android notification permission where required, and test schedule/edit/delete/reboot flows. |
| High | Search | Search currently loads several SharedPreferences keys sequentially and mixes different record types into loosely structured maps. This can cause unnecessary startup work and ambiguous results. | Load preferences once, normalize records into typed search models, debounce input, and make each result navigate to its correct feature. |
| Medium | Persistence | SharedPreferences is suitable for small preferences and lightweight lists, but serializing whole lists on every change will become inefficient as notes/tasks grow. | Keep it for small personal datasets; migrate to SQLite/Drift or Isar when data size, filtering, relations, or offline backup needs increase. |
| Medium | Checklist | Completion state was previously reconstructed as unchecked after every app restart. This branch stores completion flags separately while preserving the old title key. | Add regression tests for migration, duplicate titles, completion, deletion, and undo. |
| Medium | Calendar and schedule | Calendar selection currently behaves as a date picker, while schedule data is stored separately. | Unify event models and show saved events on the calendar; add recurring events only with a clear data model. |
| Medium | Dependencies | The project includes several older dependencies and both calendar packages. Some packages may be unused or overlap. | Review `flutter pub outdated`, remove unused packages, and upgrade in small batches with CI after each batch. |
| Low | UI performance | Long lists should remain lazily built; avoid rebuilding whole screens for keystrokes or unrelated state changes. | Keep `ListView.builder` / slivers, use stable keys, and profile with Flutter DevTools before adding caching or complex state management. |

## Performance measurement plan

Collect a baseline on a real Android device and a representative low-memory device:

1. **Startup:** cold and warm launch time (p50/p95 over at least 10 launches).
2. **Rendering:** janky frames and frame build/raster time while scrolling long notes and task lists.
3. **Memory:** peak and steady-state memory after opening each feature and returning home.
4. **Storage:** load/save latency with 100, 1,000, and 5,000 notes/tasks.
5. **Package:** release APK size and install size.
6. **Battery/background:** notification scheduling and delivery while app is backgrounded or device restarts.

Use Flutter DevTools Performance and Memory views; use profile/release builds rather than debug mode for measurements. Do not claim performance gains until these measurements are recorded.

## Release readiness checklist

- [ ] Fix notification ID collisions and timezone initialization.
- [ ] Verify Android 13+ notification permission and exact-alarm behavior on supported OS versions.
- [ ] Add tests for persistence, search, and reminder lifecycle.
- [ ] Verify app behavior on small screens and Android accessibility font scaling.
- [ ] Build and install a release APK on a physical Android device.
- [ ] Measure startup, frame timing, memory, and APK size before/after changes.
- [ ] Add backup/export and restore before relying on the app for important study data.

## CI status

GitHub Actions currently validates dependency resolution, analyzer execution, and widget tests. A successful CI run proves those automated checks pass; it does not prove notification delivery, real-device performance, or production readiness.
