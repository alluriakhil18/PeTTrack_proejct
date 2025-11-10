# Material Design 3 (M3) Quick Reference Guide

## 🎯 Most Significant Changes

### 1. **Migration to NavigationBar**
**Before (Material 2):**
```dart
BottomNavigationBar(
  type: BottomNavigationBarType.fixed,
  currentIndex: _selectedIndex,
  onTap: _onNavigationTap,
  items: [
    BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
    // ...
  ],
)
```

**After (Material 3):**
```dart
NavigationBar(
  selectedIndex: _selectedIndex,
  onDestinationSelected: _onNavigationTap,
  destinations: [
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: 'Home',
    ),
    // ...
  ],
)
```

**Benefits:**
- ✅ Filled indicators instead of just color changes
- ✅ Separate icons for selected/unselected states
- ✅ Better animations and transitions
- ✅ More accessible with larger touch targets

---

### 2. **Introduction of ColorScheme.fromSeed**
**Before:**
```dart
ThemeData(
  primaryColor: Color(0xFFFF5722),
  // Manual color definitions
)
```

**After:**
```dart
ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: Color(0xFFFF5722),
    brightness: Brightness.light,
  ),
)
```

**Benefits:**
- ✅ Automatically generates harmonious color palette
- ✅ Ensures proper contrast ratios
- ✅ Provides semantic color roles (primary, secondary, tertiary, error, etc.)
- ✅ Surface tint for depth perception

---

### 3. **SearchBar Widget**
**Before:**
```dart
Container(
  decoration: BoxDecoration(color: Colors.grey[200]),
  child: TextField(
    decoration: InputDecoration(
      hintText: 'Search...',
      prefixIcon: Icon(Icons.search),
    ),
  ),
)
```

**After:**
```dart
SearchBar(
  controller: _searchController,
  hintText: 'Search for pets by name...',
  leading: Icon(Icons.search),
  trailing: [IconButton(...)],
  onChanged: (value) => setState(() {}),
)
```

**Benefits:**
- ✅ Built-in M3 styling
- ✅ Proper elevation and shape
- ✅ Consistent with system search patterns
- ✅ Better accessibility

---

### 4. **FilledButton for Primary Actions**
**Before:**
```dart
ElevatedButton(
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.orange,
    padding: EdgeInsets.all(16),
  ),
  onPressed: () {},
  child: Text('Get Started'),
)
```

**After:**
```dart
FilledButton.icon(
  onPressed: () {},
  icon: Icon(Icons.arrow_forward),
  label: Text('Get Started'),
)
```

**Benefits:**
- ✅ Automatically uses theme primary color
- ✅ Proper M3 shape and elevation
- ✅ Built-in icon support
- ✅ Better visual prominence

---

### 5. **Card with Surface Tint**
**Before:**
```dart
Container(
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    boxShadow: [BoxShadow(...)],
  ),
  child: content,
)
```

**After:**
```dart
Card(
  child: InkWell(
    onTap: () {},
    borderRadius: BorderRadius.circular(16),
    child: Padding(
      padding: EdgeInsets.all(16),
      child: content,
    ),
  ),
)
```

**Benefits:**
- ✅ Surface tint creates depth perception
- ✅ InkWell provides ripple effects
- ✅ Theme-aware colors
- ✅ Consistent elevation system

---

### 6. **FilterChip for Categories**
**Before:**
```dart
GestureDetector(
  onTap: () {},
  child: Container(
    decoration: BoxDecoration(
      color: isSelected ? Colors.orange : Colors.grey,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(category),
  ),
)
```

**After:**
```dart
FilterChip(
  label: Text(category),
  selected: isSelected,
  onSelected: (selected) {},
  showCheckmark: true,
)
```

**Benefits:**
- ✅ Built-in selected state
- ✅ Automatic checkmark
- ✅ Theme-aware colors
- ✅ Better accessibility

---

## 🎨 Theme Structure

### Color Roles
```dart
// Access theme colors properly
final colorScheme = Theme.of(context).colorScheme;

// Use semantic colors
colorScheme.primary          // Main brand color
colorScheme.secondary        // Supporting color
colorScheme.tertiary         // Accent color
colorScheme.error            // Error states
colorScheme.surface          // Component backgrounds
colorScheme.surfaceVariant   // Subtle differentiation
colorScheme.onPrimary        // Text on primary color
colorScheme.onSurface        // Text on surfaces
colorScheme.onSurfaceVariant // Secondary text
```

### Typography
```dart
final theme = Theme.of(context);

// Use M3 text styles
theme.textTheme.headlineLarge    // 32sp
theme.textTheme.headlineMedium   // 28sp
theme.textTheme.titleLarge       // 22sp
theme.textTheme.titleMedium      // 16sp
theme.textTheme.bodyLarge        // 16sp
theme.textTheme.bodyMedium       // 14sp
theme.textTheme.bodySmall        // 12sp
```

---

## 🔧 Common Patterns

### Button Usage
```dart
// Primary action (filled)
FilledButton(
  onPressed: () {},
  child: Text('Primary'),
)

// Secondary action (outlined)
OutlinedButton(
  onPressed: () {},
  child: Text('Secondary'),
)

// Tertiary action (text)
TextButton(
  onPressed: () {},
  child: Text('Tertiary'),
)

// Deprecated action (elevated)
ElevatedButton(
  onPressed: () {},
  child: Text('Elevated'),
)
```

### Input Fields
```dart
// M3 text field (uses theme automatically)
TextField(
  decoration: InputDecoration(
    labelText: 'Label',
    hintText: 'Hint',
    prefixIcon: Icon(Icons.person),
    suffixIcon: Icon(Icons.visibility),
  ),
)
```

### Icons
```dart
// Use outlined variants for unselected state
Icons.home_outlined
Icons.person_outline
Icons.favorite_border

// Use filled variants for selected state
Icons.home
Icons.person
Icons.favorite
```

---

## 📱 Screen Adaptations

### Responsive Layouts
```dart
// Use LayoutBuilder for adaptive UI
LayoutBuilder(
  builder: (context, constraints) {
    if (constraints.maxWidth > 600) {
      return TabletLayout();
    }
    return MobileLayout();
  },
)
```

### Safe Areas
```dart
// Always wrap in SafeArea
Scaffold(
  body: SafeArea(
    child: content,
  ),
)
```

---

## ⚡ Performance Tips

### Const Constructors
```dart
// Use const whenever possible
const Text('Hello')
const Icon(Icons.home)
const SizedBox(height: 16)
const EdgeInsets.all(16)
```

### List Performance
```dart
// Use ListView.builder for dynamic lists
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) {
    return ListTile(title: Text(items[index]));
  },
)
```

---

## 🎨 Design Tokens Quick Reference

| Component | Border Radius | Elevation | Padding |
|-----------|--------------|-----------|---------|
| Button | 20px | 1dp | 14v × 24h |
| Card | 16px | 1dp | 16 |
| Input Field | 12px | 0dp | 16 |
| Chip | 12px | 0dp | 12h × 8v |
| Dialog | 28px | 3dp | 24 |
| SearchBar | 28px | 0dp | - |

---

## 🚀 Quick Start Checklist

- [ ] Ensure `useMaterial3: true` in MaterialApp theme
- [ ] Use `ColorScheme.fromSeed()` for consistent colors
- [ ] Replace BottomNavigationBar with NavigationBar
- [ ] Use FilledButton for primary CTAs
- [ ] Use Card widget instead of Container for content blocks
- [ ] Reference theme colors instead of hardcoding
- [ ] Use M3 typography scales (textTheme)
- [ ] Add const constructors where possible
- [ ] Use outlined icons for unselected states
- [ ] Test both light and dark themes

---

## 📚 Resources

- [M3 Flutter Docs](https://docs.flutter.dev/ui/design/material)
- [M3 Guidelines](https://m3.material.io/)
- [M3 Color Tool](https://m3.material.io/theme-builder)
- [Flutter Widget Catalog](https://docs.flutter.dev/ui/widgets/material)

---

**Last Updated**: November 2, 2025
