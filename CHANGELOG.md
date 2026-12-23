# Changelog

All notable public changes to OMONI will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Fixed
- Prevent repeated taps on Save from submitting an expense or list twice. A failed save can be retried, and a new form still accepts an identical purchase. (OM-04)
- Save a single expense and its list atomically, without leaving partial records on failure; preserve intentionally empty lists. ([OM-02, PR #40](https://github.com/omopockettool/omoni/pull/40))
- Reject categories and payment methods from another group when creating an expense or list, while preserving optional references. ([OM-03, PR #47](https://github.com/omopockettool/omoni/pull/47))

### Changed
- Improve creation and persistence diagnostics without logging personal expense data. ([OM-16, PR #42](https://github.com/omopockettool/omoni/pull/42))

## [1.0.0] - 2026-07-04

### Added
- **A local-first personal spending app with a calm, native iPhone experience** (`README.md`, `AboutOMOView`) — OMONI helps you track everyday expenses on device with a focused SwiftUI + SwiftData workflow.
- **Flexible organization around your real financial life** (`AboutOMOView`, `Localizable.strings`) — you can manage everything in a single group or separate contexts only when it genuinely helps, while still organizing entries by category and spending source.
- **Two entry styles for different kinds of spending** (`AddItemListView`, `Localizable.strings`) — use simple entries for one-off or recurring payments you do not want to break down, or list entries when you want to detail multiple items inside the same purchase.
- **A category-focused dashboard with day drill-down** (`DashboardView`, `DashboardComponents`, `DashboardDateRowsComponents`) — see what you spent today or this month, browse spending by category, and open specific days for more detail.
- **Paid and pending tracking for day-to-day control** (`ItemListDetailView`, `ExpenseRowView`) — mark entries as settled or still pending so it stays clear what has already been paid and what still needs attention.

### Notes
- **This file starts OMONI's public release history at `1.0.0`**.
- **Earlier internal iteration history lives in `docs/CHANGELOG-prerelease.md`**.
