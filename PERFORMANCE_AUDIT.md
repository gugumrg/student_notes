# Student Notes — Technical & Performance Audit

Audit scope: source-code review and GitHub Actions validation for the modernization branch. This is not a physical-device benchmark. Startup time, frame timing, memory, APK size, battery use, and real notification delivery still require measurements on Android devices.

## Improvements completed in this branch

- Material 3 app shell with bottom navigation and a refreshed dashboard.
- Lazy/sliver-based home and list rendering where appropriate.
- Notes support create, edit, validation, search, delete, and undo while retaining the legacy `notes` data format.
- Checklist completion state persists separately from the legacy `checklistItems` title list.
- Class schedules now support create, edit, delete, and persistent storage. Legacy plain-text schedule entries remain readable.
- Search uses typed result categories for notes, checklist entries, tasks, and schedules; it has a refresh action and opens a detail view for the selected result.
- Calendar now displays saved task deadlines and recurring class schedules for the selected date.
- Task reminders use a stable per-task notification ID, initialize timezone data, resolve the device timezone, request Android notification permission, and declare reboot rescheduling receivers.
- Android build configuration migrated to the declarative Flutter Gradle plugin and aligned with Flutter 3.50 minimum toolchain requirements.
- Unused dependencies were removed; timezone support uses the maintained `flutter_timezone` package.
- Widget and unit tests cover navigation, search, checklist state visibility, schedule persistence, and legacy schedule reading.
- CI checks dependency resolution, analysis, tests, debug APK build, release APK build, and artifact upload.

## Remaining findings and priorities

| Priority | Area | Current status / remaining work |
|---|---|---|
| High | Task reminders | Notification IDs no longer collide and timezone/notification permission setup is present. Still verify exact-alarm access on Android 14+, delivery after reboot, battery-optimization behavior, and edit/delete lifecycle on physical devices. |
| High | Data safety | Data is local-only. Add export/import backup and restore before relying on the app as the sole copy of important study data. |
| Medium | Calendar and schedule | Tasks and recurring class schedules appear on the calendar. A full event editor, one-off calendar events, and recurrence exceptions are not implemented. |
| Medium | Persistence scale | SharedPreferences is appropriate for small personal datasets. Move to SQLite/Drift or Isar if the app grows to large datasets, relational records, advanced filtering, or robust backup requirements. |
| Medium | Search | Results are typed and category-aware. Filtering is local and immediate; debounce or a database index is unnecessary for current small datasets but may help at larger scale. |
| Medium | Dependencies | Unused dependencies were removed and timezone lookup was moved to a maintained plugin. Continue reviewing dependency updates in small batches and keep the lockfile synchronized after dependency resolution. |
| Low | UI performance | Keep lazy list rendering and stable keys. Profile scrolling and screen transitions with Flutter DevTools before adding caching or complex state management. |

## Performance measurement plan

Collect a baseline on a real Android device and a representative lower-memory device:

1. **Startup:** cold and warm launch time (p50/p95 over at least 10 launches).
2. **Rendering:** janky frames and frame build/raster time while scrolling long notes and task lists.
3. **Memory:** peak and steady-state memory after opening each feature and returning home.
4. **Storage:** load/save latency with 100, 1,000, and 5,000 notes/tasks.
5. **Package:** release APK size and installed size.
6. **Battery/background:** reminder delivery while the app is backgrounded, under battery optimization, and after device restart.

Use Flutter DevTools Performance and Memory views; use profile/release builds rather than debug mode for measurements. Do not claim performance gains until these measurements are recorded.

## Release readiness checklist

- [x] Replace shared notification ID with stable per-task IDs.
- [x] Initialize timezone database and resolve device timezone.
- [x] Declare Android notification and reboot receiver requirements.
- [x] Add tests for schedule persistence, search, and navigation.
- [x] Migrate Android Gradle configuration to supported Flutter 3.50 toolchain.
- [ ] Verify exact-alarm access and notification delivery on Android 13/14+ physical devices.
- [ ] Verify behavior on small screens and Android accessibility font scaling.
- [ ] Build and install the release APK on a physical Android device.
- [ ] Measure startup, frame timing, memory, and APK size.
- [ ] Add backup/export and restore.

## CI interpretation

A successful CI run proves dependency resolution, analyzer, tests, and APK compilation succeeded in the GitHub runner. It does not prove notification delivery, device compatibility, physical-device performance, or Play Store production signing.
