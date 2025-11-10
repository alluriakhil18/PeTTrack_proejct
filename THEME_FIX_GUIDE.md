# Theme Consistency Fix Guide

## Issue Identified
Several screens have hardcoded colors that bypass the Material 3 theme system, causing the theme not to apply consistently when switching between screens.

## Fixed Screens ✅
The following screens now properly use Material 3 theme:
- `home_screen.dart` - NavigationBar, SearchBar, FilterChips, Cards
- `welcome_screen.dart` - FilledButton, theme-aware components
- `auth_screen.dart` - FilledButton for actions
- `profile_screen.dart` - Removed hardcoded backgroundColor
- `pets_screen.dart` - Removed hardcoded backgroundColor  and colors
- `pet_details_screen.dart` - Removed hardcoded backgroundColor
- `pet_photos_screen.dart` - Removed hardcoded backgroundColor
- `notifications_screen.dart` - Removed hardcoded backgroundColor and AppBar colors

## Screens Requiring Manual Review 🔄

### Report Screens (High Priority)
These screens have extensive hardcoded color constants that need systematic refactoring:

1. **report_summary_screen.dart** - 46 instances of hardcoded colors
2. **report_found_pet_screen.dart** - Needs investigation
3. **report_found_pet_with_ai_screen.dart** - Needs investigation

### Pattern to Fix

**OLD CODE (Hardcoded):**
```dart
static const Color bgColor = Color(0xFFFCFAF8);
static const Color primaryTextColor = Color(0xFF1C150D);
static const Color secondaryTextColor = Color(0xFF9C7649);
static const Color primaryButtonColor = Color(0xFFF2870C);
static const Color cardBgColor = Color(0xFFF4EEE7);

@override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: bgColor,
    appBar: AppBar(
      backgroundColor: bgColor,
      // ... uses primaryTextColor, etc.
    ),
  );
}
```

**NEW CODE (Theme-aware):**
```dart
@override
Widget build(BuildContext context) {
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;
  
  return Scaffold(
    // Let Scaffold use theme's default surface color
    appBar: AppBar(
      // Let AppBar use theme's default colors
      title: const Text('Title'),
    ),
    body: Container(
      // Use theme colors
      color: colorScheme.primary,
      child: Text(
        'Text',
        style: theme.textTheme.bodyLarge?.copyWith(
          color: colorScheme.onSurface,
        ),
      ),
    ),
  );
}
```

## Color Mapping Reference

Map hardcoded colors to Material 3 ColorScheme:

| Hardcoded Color | Purpose | M3 Equivalent |
|-----------------|---------|---------------|
| `Color(0xFFFCFAF8)` | Light background | `colorScheme.surface` or remove backgroundColor |
| `Color(0xFF1C150D)` | Dark text/accent | `colorScheme.onSurface` |
| `Color(0xFF9C7649)` | Secondary text/brown | `colorScheme.secondary` or `colorScheme.tertiary` |
| `Color(0xFFF2870C)` | Primary button/orange | `colorScheme.primary` |
| `Color(0xFFF4EEE7)` | Card background | `colorScheme.surfaceContainerHighest` |
| `Color(0xFF4CAF50)` | Success green | `colorScheme.tertiary` or keep for semantic meaning |

## How to Fix Report Screens

### Step 1: Remove Static Color Constants
Delete these lines from the top of the State class:
```dart
static const Color bgColor = Color(0xFFFCFAF8);
static const Color primaryTextColor = Color(0xFF1C150D);
// etc...
```

### Step 2: Add Theme Variables
At the start of the `build` method:
```dart
@override
Widget build(BuildContext context) {
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;
  // ... rest of build method
}
```

### Step 3: Replace Color References

**For backgrounds:**
- `backgroundColor: bgColor` → Remove or use `backgroundColor: colorScheme.surface`

**For text colors:**
- `color: primaryTextColor` → `color: colorScheme.onSurface`
- `color: secondaryTextColor` → `color: colorScheme.secondary`

**For buttons:**
- Use `FilledButton` instead of `ElevatedButton` with custom colors
- `FilledButton` automatically uses `colorScheme.primary`

**For cards:**
- Remove `color: cardBgColor` to use theme default
- Or use `color: colorScheme.surfaceContainerHighest`

### Step 4: Update AppBar
```dart
appBar: AppBar(
  title: const Text('Title'),
  centerTitle: true,
  // Remove backgroundColor, elevation, foregroundColor
  // AppBar will use theme defaults
),
```

## Testing Theme Consistency

After fixes, test:
1. ✅ Switch from light to dark theme using profile toggle
2. ✅ Navigate between all screens
3. ✅ Verify theme persists across navigation
4. ✅ Check all text is readable in both themes
5. ✅ Verify buttons use consistent colors from theme

## Current Status

### Working Correctly ✅
- Main navigation screens (Home, Profile, Pets)
- Welcome and Auth screens
- Pet details and photo screens
- Notifications screen
- Theme switching via ThemeProvider

### Needs Manual Fix ⚠️
- Report screens (partially fixed, needs complete refactoring)
- Any other screens not listed in "Fixed Screens" section

## Quick Fix Commands

To find remaining hardcoded colors in any file:
```
Search pattern: Color\(0x[A-F0-9]{8}\)
```

To find backgroundColor overrides:
```
Search pattern: backgroundColor.*Color\(0x
```

## Notes

- **DO NOT** remove theme variables (`theme`, `colorScheme`) even if IDE shows them as unused in partially migrated screens
- Keep semantic colors like success green `Color(0xFF4CAF50)` if they have specific meaning
- Test in BOTH light and dark modes
- The M3 theme is defined in `lib/theme/app_theme.dart` with seedColor `#FF5722`

## References

- See `M3_MIGRATION_SUMMARY.md` for complete M3 component usage
- See `M3_QUICK_REFERENCE.md` for quick color scheme reference
- Material 3 Color System: https://m3.material.io/styles/color/the-color-system
