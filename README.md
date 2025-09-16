# Smart Chip Dropdown 💙

A highly customizable Flutter dropdown widget that displays selected items as chips. Supports single and multiple selections, overflow handling, and complete UI control. Built with Riverpod for state management.

[![pub version](https://img.shields.io/pub/v/smart_chip_dropdown.svg)](https://pub.dev/packages/smart_chip_dropdown)
[![likes](https://img.shields.io/pub/likes/smart_chip_dropdown)](https://pub.dev/packages/smart_chip_dropdown/score)
[![popularity](https://img.shields.io/pub/popularity/smart_chip_dropdown)](https://pub.dev/packages/smart_chip_dropdown/score)
[![pub points](https://img.shields.io/pub/points/smart_chip_dropdown)](https://pub.dev/packages/smart_chip_dropdown/score)

<!-- --- -->

<!-- ## 📸 Screenshots

| Single Selection | Multiple Selection |
| :---: | :---: |
| **PLACEHOLDER FOR IMAGE** | **PLACEHOLDER FOR IMAGE** |
| *Scrollable Overflow* | *Wrap Overflow* |
| **PLACEHOLDER FOR IMAGE** | **PLACEHOLDER FOR IMAGE** |

--- -->

## ✨ Features

*   **Single & Multiple Selections**: Configure the dropdown to allow one or many selections.
*   **Chip Display**: Selected items are neatly displayed as chips.
*   **Overflow Handling**: Choose how to display chips when they overflow the container:
    *   `scroll`: Horizontally scrollable.
    *   `wrap`: Wrap to the next line.
    *   `collapse`: Show a limited number of chips and a "+X" overflow indicator.
*   **State Management**: Powered by `flutter_riverpod` for robust state handling.
*   **Deep Customization**: Tailor almost every part of the widget:
    *   Container, chip, and dropdown styles.
    *   Icons for open/close states.
    *   Hint text and styles.
*   **Custom Builders**: Use your own widgets for dropdown items and chips.

---

## 🚀 Getting Started

### Installation

Add `smart_chip_dropdown` and `flutter_riverpod` to your `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_riverpod: ^2.6.1 # Or latest
  smart_chip_dropdown: ^0.0.1 # Or latest
```

Then, run `flutter pub get`.

### Usage

1.  **Wrap your app with `ProviderScope`**

    ```dart
    import 'package:flutter/material.dart';
    import 'package:flutter_riverpod/flutter_riverpod.dart';

    void main() {
      runApp(
        const ProviderScope(
          child: MyApp(),
        ),
      );
    }
    ```

2.  **Create a `StateNotifierProvider`**

    Define a provider for your dropdown state. This holds the list of available items.

    ```dart
    import 'package:flutter_riverpod/flutter_riverpod.dart';
    import 'package:smart_chip_dropdown/smart_chip_dropdown.dart';

    // A simple data model
    class MyItem {
      final String id;
      final String name;

      MyItem({required this.id, required this.name});
    }

    // List of items for the dropdown
    final List<MyItem> allItems = [
      MyItem(id: '1', name: 'Flutter'),
      MyItem(id: '2', name: 'React'),
      MyItem(id: '3', name: 'Vue'),
      MyItem(id: '4', name: 'Svelte'),
      MyItem(id: '5', name: 'Angular'),
    ];

    // The provider
    final myDropdownProvider = StateNotifierProvider.autoDispose<DropdownNotifier<MyItem>, DropdownState<MyItem>>(
      (ref) => DropdownNotifier<MyItem>(allItems),
    );
    ```

3.  **Add the Widget**

    Place `SmartChipDropdown` in your widget tree and pass the provider and an `itemLabelBuilder`.

    ```dart
    import 'package:flutter/material.dart';
    import 'package:flutter_riverpod/flutter_riverpod.dart';
    import 'package:smart_chip_dropdown/smart_chip_dropdown.dart';

    class MyScreen extends StatelessWidget {
      const MyScreen({Key? key}) : super(key: key);

      @override
      Widget build(BuildContext context) {
        return Scaffold(
          appBar: AppBar(title: const Text('Smart Chip Dropdown')),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SmartChipDropdown<MyItem>(
              provider: myDropdownProvider,
              itemLabelBuilder: (item) => item.name,
              onSelectionChanged: (selectedItems) {
                print('Selected items: ${selectedItems.map((i) => i.name)}');
              },
            ),
          ),
        );
      }
    }
    ```

---

## ⚙️ Parameters

### Core

| Parameter | Type | Description |
| :--- | :--- | :--- |
| `provider` | `StateNotifierProvider` | **Required.** The Riverpod provider that manages the dropdown's state. |
| `itemLabelBuilder` | `String Function(T)` | **Required.** A function that returns the string label for a given item. |
| `itemBuilder` | `Widget Function(T)?` | A custom builder for the widgets displayed in the dropdown list. |
| `chipBuilder` | `Widget Function(T)?` | A custom builder for the selected item chips. |
| `onSelectionChanged`| `Function(List<T>)?`| A callback that fires whenever the selection changes. |

### Behavior

| Parameter | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `allowMultipleSelection`| `bool` | `true` | Whether to allow selecting multiple items. |
| `closeOnSelection` | `bool` | `false` | If `true`, the dropdown closes after an item is selected (primarily for single selection). |
| `maxSelections` | `int?` | `null` | The maximum number of items that can be selected. |

### Overflow Handling

| Parameter | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `overflowBehavior` | `ChipOverflowBehavior` | `scroll` | How to handle chips that don't fit. Options: `scroll`, `collapse`, `wrap`. |
| `maxVisibleChips` | `int?` | `3` | The number of chips to show when `overflowBehavior` is `collapse`. |
| `overflowChipBuilder`| `String Function(int)?`| A builder for the overflow chip text (e.g., "+2"). |

### Container Customization

| Parameter | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `width` | `double?` | `null` (full width) | The width of the dropdown container. |
| `height` | `double?` | `56.0` | The height of the container. Ignored if `overflowBehavior` is `wrap`. |
| `padding` | `EdgeInsetsGeometry` | `h:16, v:8` | Padding inside the container. |
| `margin` | `EdgeInsetsGeometry` | `zero` | Margin around the container. |
| `decoration` | `BoxDecoration?` | `null` | Custom decoration for the container. Overrides other style properties. |
| `backgroundColor` | `Color` | `Colors.white` | Background color of the container. |
| `borderRadius` | `BorderRadius` | `8.0` | Border radius of the container. |
| `border` | `Border?` | `1px solid E0E0E0` | Border of the container. |

### Chip Customization

| Parameter | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `chipBackgroundColor` | `Color` | `0xFF2196F3` | Background color of the chips. |
| `chipTextColor` | `Color` | `Colors.white` | Text color of the chips. |
| `chipTextStyle` | `TextStyle?` | `null` | Custom text style for the chip label. |
| `chipPadding` | `EdgeInsetsGeometry` | `h:12, v:6` | Padding inside each chip. |
| `chipBorderRadius` | `BorderRadius` | `16.0` | Border radius of the chips. |
| `chipSpacing` | `double` | `8.0` | Horizontal spacing between chips. |
| `chipRunSpacing` | `double` | `4.0` | Vertical spacing between chip rows (for `wrap` behavior). |

### Dropdown & Icon Customization

| Parameter | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `dropdownBackgroundColor`| `Color` | `Colors.white` | Background color of the dropdown list. |
| `dropdownMaxHeight` | `double` | `200.0` | Maximum height of the dropdown list. |
| `dropdownBorderRadius`| `BorderRadius` | `8.0` | Border radius of the dropdown list. |
| `dropdownIcon` | `IconData` | `keyboard_arrow_down` | The icon to display when the dropdown is closed. |
| `dropdownOpenIcon` | `IconData` | `keyboard_arrow_up` | The icon to display when the dropdown is open. |
| `iconColor` | `Color` | `0xFF757575` | Color of the dropdown icons. |
| `iconSize` | `double` | `24.0` | Size of the dropdown icons. |
| `hintText` | `String` | `'Select items'` | The text to display when no items are selected. |
| `hintTextStyle` | `TextStyle?` | `null` | Custom text style for the hint text. |

---

## 🎨 Customization Examples

### Single Selection with Custom Colors

```dart
SmartChipDropdown<MyItem>(
  provider: myDropdownProvider,
  itemLabelBuilder: (item) => item.name,
  allowMultipleSelection: false,
  closeOnSelection: true,
  backgroundColor: Colors.grey[200]!,
  chipBackgroundColor: Colors.teal,
  chipTextColor: Colors.white,
  iconColor: Colors.teal,
  hintText: 'Select a framework',
),
```

### Wrap Overflow with Custom Chip Builder

Use the `chipBuilder` to create completely custom chips.

```dart
SmartChipDropdown<MyItem>(
  provider: myDropdownProvider,
  itemLabelBuilder: (item) => item.name,
  overflowBehavior: ChipOverflowBehavior.wrap,
  chipBuilder: (item) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.purple.withOpacity(0.2),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.purple),
      ),
      child: Text(
        item.name,
        style: const TextStyle(color: Colors.purple, fontSize: 12),
      ),
    );
  },
),
```

---

## 🙌 Contributing

Contributions are welcome! If you have a feature request, bug report, or want to improve the code, please feel free to open an issue or submit a pull request.

## 📜 License

This project is licensed under the **[LICENSE NAME HERE]**. Please see the `LICENSE` file for more details.
