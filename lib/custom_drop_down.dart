// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// enum ChipOverflowBehavior {
//   scroll,
//   collapse,
//   wrap,
// }

// class CustomChipDropdown<T> extends ConsumerStatefulWidget {
//   final StateNotifierProvider<DropdownNotifier<T>, DropdownState<T>> provider;
//   final String Function(T) itemLabelBuilder;
//   final Widget Function(T)? itemBuilder;
//   final Widget Function(T)? chipBuilder;
//   final Function(List<T>)? onSelectionChanged;
  
//   // Container customization
//   final double? width;
//   final double? height;
//   final EdgeInsetsGeometry padding;
//   final EdgeInsetsGeometry margin;
//   final BoxDecoration? decoration;
//   final Color backgroundColor;
//   final BorderRadius borderRadius;
//   final Border? border;
  
//   // Chip customization
//   final Color chipBackgroundColor;
//   final Color chipTextColor;
//   final TextStyle? chipTextStyle;
//   final EdgeInsetsGeometry chipPadding;
//   final BorderRadius chipBorderRadius;
//   final double chipSpacing;
//   final double chipRunSpacing;
  
//   // Dropdown customization
//   final Color dropdownBackgroundColor;
//   final double dropdownMaxHeight;
//   final BorderRadius dropdownBorderRadius;
//   final Color dropdownBorderColor;
//   final double dropdownBorderWidth;
//   final EdgeInsetsGeometry dropdownPadding;
  
//   // Icon customization
//   final IconData dropdownIcon;
//   final IconData dropdownOpenIcon;
//   final Color iconColor;
//   final double iconSize;
  
//   // Text customization
//   final String hintText;
//   final TextStyle? hintTextStyle;
//   final Color hintTextColor;
  
//   // Behavior
//   final bool allowMultipleSelection;
//   final bool closeOnSelection;
//   final int? maxSelections;
  
//   // Overflow handling
//   final ChipOverflowBehavior overflowBehavior;
//   final int? maxVisibleChips;
//   final String Function(int)? overflowChipBuilder;

//   const CustomChipDropdown({
//     Key? key,
//     required this.provider,
//     required this.itemLabelBuilder,
//     this.itemBuilder,
//     this.chipBuilder,
//     this.onSelectionChanged,
//     // Container customization
//     this.width,
//     this.height = 56.0,
//     this.padding = const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
//     this.margin = EdgeInsets.zero,
//     this.decoration,
//     this.backgroundColor = Colors.white,
//     this.borderRadius = const BorderRadius.all(Radius.circular(8.0)),
//     this.border,
//     // Chip customization
//     this.chipBackgroundColor = const Color(0xFF2196F3),
//     this.chipTextColor = Colors.white,
//     this.chipTextStyle,
//     this.chipPadding = const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
//     this.chipBorderRadius = const BorderRadius.all(Radius.circular(16.0)),
//     this.chipSpacing = 8.0,
//     this.chipRunSpacing = 4.0,
//     // Dropdown customization
//     this.dropdownBackgroundColor = Colors.white,
//     this.dropdownMaxHeight = 200.0,
//     this.dropdownBorderRadius = const BorderRadius.all(Radius.circular(8.0)),
//     this.dropdownBorderColor = const Color(0xFFE0E0E0),
//     this.dropdownBorderWidth = 1.0,
//     this.dropdownPadding = const EdgeInsets.all(8.0),
//     // Icon customization
//     this.dropdownIcon = Icons.keyboard_arrow_down,
//     this.dropdownOpenIcon = Icons.keyboard_arrow_up,
//     this.iconColor = const Color(0xFF757575),
//     this.iconSize = 24.0,
//     // Text customization
//     this.hintText = 'Select items',
//     this.hintTextStyle,
//     this.hintTextColor = const Color(0xFF9E9E9E),
//     // Behavior
//     this.allowMultipleSelection = true,
//     this.closeOnSelection = false,
//     this.maxSelections,
//     // Overflow handling
//     this.overflowBehavior = ChipOverflowBehavior.scroll,
//     this.maxVisibleChips = 3,
//     this.overflowChipBuilder,
//   }) : super(key: key);

//   @override
//   ConsumerState<CustomChipDropdown<T>> createState() => _CustomChipDropdownState<T>();
// }

// class _CustomChipDropdownState<T> extends ConsumerState<CustomChipDropdown<T>>
//     with SingleTickerProviderStateMixin, WidgetsBindingObserver {
//   OverlayEntry? _overlayEntry;
//   late AnimationController _animationController;
//   late Animation<double> _expandAnimation;
//   final GlobalKey _containerKey = GlobalKey();
  
//   // **NEW: Track container dimensions**
//   Size? _lastContainerSize;
//   Offset? _lastContainerPosition;

//   @override
//   void initState() {
//     super.initState();
//     // **NEW: Add observer for screen changes**
//     WidgetsBinding.instance.addObserver(this);
    
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 200),
//       vsync: this,
//     );
//     _expandAnimation = CurvedAnimation(
//       parent: _animationController,
//       curve: Curves.easeInOut,
//     );
//   }

//   @override
//   void dispose() {
//     _closeDropdown();
//     _animationController.dispose();
//     // **NEW: Remove observer**
//     WidgetsBinding.instance.removeObserver(this);
//     super.dispose();
//   }

//   // **NEW: Listen to screen size changes**
//   @override
//   void didChangeMetrics() {
//     super.didChangeMetrics();
//     if (_overlayEntry != null) {
//       // Update overlay position and size when screen metrics change
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         _updateOverlayPosition();
//       });
//     }
//   }

//   // **NEW: Update overlay position and size**
//   void _updateOverlayPosition() {
//     if (_overlayEntry == null) return;
    
//     final renderBox = _containerKey.currentContext?.findRenderObject() as RenderBox?;
//     if (renderBox == null) return;
    
//     final newSize = renderBox.size;
//     final newPosition = renderBox.localToGlobal(Offset.zero);
    
//     // Only update if size or position changed significantly
//     if (_lastContainerSize != newSize || _lastContainerPosition != newPosition) {
//       _lastContainerSize = newSize;
//       _lastContainerPosition = newPosition;
      
//       // Remove old overlay and create new one with updated dimensions
//       _overlayEntry?.remove();
//       _createOverlayEntry(newSize, newPosition);
      
//       final overlay = Overlay.of(context);
//       overlay.insert(_overlayEntry!);
//     }
//   }

//   void _toggleDropdown() {
//     final notifier = ref.read(widget.provider.notifier);
//     final state = ref.read(widget.provider);
//     if (state.isOpen) {
//       _closeDropdown();
//     } else {
//       _openDropdown();
//     }
//     notifier.toggleDropdown();
//   }

//   void _openDropdown() {
//     final renderBox = _containerKey.currentContext?.findRenderObject() as RenderBox?;
//     if (renderBox == null) return;
    
//     final overlay = Overlay.of(context);
//     final size = renderBox.size;
//     final position = renderBox.localToGlobal(Offset.zero);
    
//     // **NEW: Store initial dimensions**
//     _lastContainerSize = size;
//     _lastContainerPosition = position;
    
//     _createOverlayEntry(size, position);
//     overlay.insert(_overlayEntry!);
//     _animationController.forward();
//   }

//   // **NEW: Separate method to create overlay entry**
//   void _createOverlayEntry(Size size, Offset position) {
//     _overlayEntry = OverlayEntry(
//       builder: (context) {
//         return GestureDetector(
//           onTap: _closeDropdown,
//           child: Container(
//             width: double.infinity,
//             height: double.infinity,
//             color: Colors.transparent,
//             child: Stack(
//               children: [
//                 Positioned(
//                   left: position.dx,
//                   top: position.dy + size.height + 4.0,
//                   width: size.width, // **FIXED: Dynamic width**
//                   child: _ResponsiveDropdownWidget<T>(
//                     widget: widget,
//                     onItemTap: _onItemTap,
//                     animation: _expandAnimation,
//                     containerKey: _containerKey, // **NEW: Pass container key**
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   void _closeDropdown() {
//     if (_overlayEntry != null) {
//       _animationController.reverse().then((_) {
//         _overlayEntry?.remove();
//         _overlayEntry = null;
//         _lastContainerSize = null;
//         _lastContainerPosition = null;
//         if (mounted) {
//           final notifier = ref.read(widget.provider.notifier);
//           notifier.closeDropdown();
//         }
//       });
//     }
//   }

//   void _onItemTap(T item) {
//     final notifier = ref.read(widget.provider.notifier);
//     notifier.selectItem(
//       item,
//       allowMultiple: widget.allowMultipleSelection,
//       maxSelections: widget.maxSelections,
//     );
    
//     if (widget.onSelectionChanged != null) {
//       final state = ref.read(widget.provider);
//       widget.onSelectionChanged!(state.selectedItems);
//     }

//     if (widget.closeOnSelection && !widget.allowMultipleSelection) {
//       _closeDropdown();
//     }
//   }

//   Widget _buildChip(T item, {bool isOverflowChip = false, int? overflowCount}) {
//     if (isOverflowChip && overflowCount != null) {
//       return Container(
//         padding: widget.chipPadding,
//         decoration: BoxDecoration(
//           color: widget.chipBackgroundColor.withOpacity(0.8),
//           borderRadius: widget.chipBorderRadius,
//         ),
//         child: Text(
//           widget.overflowChipBuilder?.call(overflowCount) ?? '+$overflowCount',
//           style: widget.chipTextStyle ??
//               TextStyle(
//                 color: widget.chipTextColor,
//                 fontSize: 14.0,
//               ),
//         ),
//       );
//     }

//     if (widget.chipBuilder != null) {
//       return widget.chipBuilder!(item);
//     }

//     return Container(
//       padding: widget.chipPadding,
//       decoration: BoxDecoration(
//         color: widget.chipBackgroundColor,
//         borderRadius: widget.chipBorderRadius,
//       ),
//       child: IntrinsicWidth(
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Flexible(
//               child: Text(
//                 widget.itemLabelBuilder(item),
//                 style: widget.chipTextStyle ??
//                     TextStyle(
//                       color: widget.chipTextColor,
//                       fontSize: 14.0,
//                     ),
//                 overflow: TextOverflow.ellipsis,
//                 maxLines: 1,
//               ),
//             ),
//             const SizedBox(width: 8.0),
//             GestureDetector(
//               onTap: () {
//                 final notifier = ref.read(widget.provider.notifier);
//                 notifier.removeItem(item);
//                 if (widget.onSelectionChanged != null) {
//                   final state = ref.read(widget.provider);
//                   widget.onSelectionChanged!(state.selectedItems);
//                 }
//               },
//               child: Icon(
//                 Icons.close,
//                 size: 16.0,
//                 color: widget.chipTextColor,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildChipsContent(DropdownState<T> state) {
//     if (state.selectedItems.isEmpty) {
//       return Text(
//         widget.hintText,
//         style: widget.hintTextStyle ??
//             TextStyle(
//               color: widget.hintTextColor,
//               fontSize: 16.0,
//             ),
//       );
//     }

//     switch (widget.overflowBehavior) {
//       case ChipOverflowBehavior.scroll:
//         return SingleChildScrollView(
//           scrollDirection: Axis.horizontal,
//           child: Row(
//             mainAxisSize: MainAxisSize.min,
//             children: state.selectedItems.asMap().entries.map((entry) {
//               return Padding(
//                 padding: EdgeInsets.only(
//                   right: entry.key < state.selectedItems.length - 1
//                       ? widget.chipSpacing
//                       : 0,
//                 ),
//                 child: _buildChip(entry.value),
//               );
//             }).toList(),
//           ),
//         );
//       case ChipOverflowBehavior.collapse:
//         final maxVisible = widget.maxVisibleChips ?? 3;
//         final visibleItems = state.selectedItems.take(maxVisible).toList();
//         final remainingCount = state.selectedItems.length - maxVisible;
//         return Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             ...visibleItems.asMap().entries.map((entry) {
//               return Padding(
//                 padding: EdgeInsets.only(right: widget.chipSpacing),
//                 child: _buildChip(entry.value),
//               );
//             }),
//             if (remainingCount > 0)
//               _buildChip(
//                 state.selectedItems.first,
//                 isOverflowChip: true,
//                 overflowCount: remainingCount,
//               ),
//           ],
//         );
//       case ChipOverflowBehavior.wrap:
//         return Wrap(
//           spacing: widget.chipSpacing,
//           runSpacing: widget.chipRunSpacing,
//           children: state.selectedItems
//               .map((item) => _buildChip(item))
//               .toList(),
//         );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final state = ref.watch(widget.provider);

//     // **NEW: Wrap in LayoutBuilder to detect size changes**
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         // Update overlay if container is open and size changed
//         WidgetsBinding.instance.addPostFrameCallback((_) {
//           if (state.isOpen && _overlayEntry != null) {
//             _updateOverlayPosition();
//           }
//         });

//         return Container(
//           key: _containerKey,
//           width: widget.width,
//           height: widget.overflowBehavior == ChipOverflowBehavior.wrap
//               ? null
//               : widget.height,
//           constraints: widget.overflowBehavior == ChipOverflowBehavior.wrap
//               ? BoxConstraints(minHeight: widget.height!)
//               : null,
//           margin: widget.margin,
//           decoration: widget.decoration ??
//               BoxDecoration(
//                 color: widget.backgroundColor,
//                 borderRadius: widget.borderRadius,
//                 border: widget.border ??
//                     Border.all(
//                       color: widget.dropdownBorderColor,
//                       width: 1.0,
//                     ),
//               ),
//           child: Material(
//             color: Colors.transparent,
//             child: InkWell(
//               onTap: _toggleDropdown,
//               borderRadius: widget.borderRadius,
//               child: Padding(
//                 padding: widget.padding,
//                 child: Row(
//                   children: [
//                     Expanded(child: _buildChipsContent(state)),
//                     Icon(
//                       state.isOpen ? widget.dropdownOpenIcon : widget.dropdownIcon,
//                       color: widget.iconColor,
//                       size: widget.iconSize,
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

// // **NEW: Responsive dropdown widget that tracks container size**
// class _ResponsiveDropdownWidget<T> extends ConsumerWidget {
//   final CustomChipDropdown<T> widget;
//   final Function(T) onItemTap;
//   final Animation<double> animation;
//   final GlobalKey containerKey;

//   const _ResponsiveDropdownWidget({
//     Key? key,
//     required this.widget,
//     required this.onItemTap,
//     required this.animation,
//     required this.containerKey,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final state = ref.watch(widget.provider);

//     return AnimatedBuilder(
//       animation: animation,
//       builder: (context, child) {
//         // **NEW: Get current container width dynamically**
//         double currentWidth = widget.width ?? MediaQuery.of(context).size.width;
//         final renderBox = containerKey.currentContext?.findRenderObject() as RenderBox?;
//         if (renderBox != null) {
//           currentWidth = renderBox.size.width;
//         }

//         return Transform.scale(
//           scaleY: animation.value,
//           alignment: Alignment.topCenter,
//           child: Opacity(
//             opacity: animation.value,
//             child: Material(
//               elevation: 4.0,
//               borderRadius: widget.dropdownBorderRadius,
//               child: Container(
//                 width: currentWidth, // **FIXED: Use current container width**
//                 constraints: BoxConstraints(
//                   maxHeight: widget.dropdownMaxHeight,
//                 ),
//                 decoration: BoxDecoration(
//                   color: widget.dropdownBackgroundColor,
//                   borderRadius: widget.dropdownBorderRadius,
//                   border: Border.all(
//                     color: widget.dropdownBorderColor,
//                     width: widget.dropdownBorderWidth,
//                   ),
//                 ),
//                 child: ListView.builder(
//                   padding: widget.dropdownPadding,
//                   shrinkWrap: true,
//                   itemCount: state.availableItems.length,
//                   itemBuilder: (context, index) {
//                     final item = state.availableItems[index];
//                     final isSelected = state.selectedItems.contains(item);

//                     return Material(
//                       color: Colors.transparent,
//                       child: InkWell(
//                         onTap: () => onItemTap(item),
//                         child: Container(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 16.0,
//                             vertical: 12.0,
//                           ),
//                           child: Row(
//                             children: [
//                               Icon(
//                                 widget.allowMultipleSelection
//                                     ? (isSelected ? Icons.check_box : Icons.check_box_outline_blank)
//                                     : (isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked),
//                                 color: isSelected
//                                     ? widget.chipBackgroundColor
//                                     : widget.iconColor,
//                                 size: 20.0,
//                               ),
//                               const SizedBox(width: 12.0),
//                               Expanded(
//                                 child: widget.itemBuilder?.call(item) ??
//                                     Text(
//                                       widget.itemLabelBuilder(item),
//                                       style: TextStyle(
//                                         color: isSelected
//                                             ? widget.chipBackgroundColor
//                                             : null,
//                                         fontWeight: isSelected
//                                             ? FontWeight.w500
//                                             : FontWeight.normal,
//                                       ),
//                                     ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

// // Keep your existing provider classes unchanged...
// class DropdownState<T> {
//   final List<T> selectedItems;
//   final bool isOpen;
//   final List<T> availableItems;

//   const DropdownState({
//     required this.selectedItems,
//     required this.isOpen,
//     required this.availableItems,
//   });

//   DropdownState<T> copyWith({
//     List<T>? selectedItems,
//     bool? isOpen,
//     List<T>? availableItems,
//   }) {
//     return DropdownState<T>(
//       selectedItems: selectedItems ?? this.selectedItems,
//       isOpen: isOpen ?? this.isOpen,
//       availableItems: availableItems ?? this.availableItems,
//     );
//   }
// }

// class DropdownNotifier<T> extends StateNotifier<DropdownState<T>> {
//   DropdownNotifier(List<T> items)
//       : super(DropdownState<T>(
//           selectedItems: [],
//           isOpen: false,
//           availableItems: items,
//         ));

//   void toggleDropdown() {
//     state = state.copyWith(isOpen: !state.isOpen);
//   }

//   void openDropdown() {
//     state = state.copyWith(isOpen: true);
//   }

//   void closeDropdown() {
//     state = state.copyWith(isOpen: false);
//   }

//   void selectItem(T item, {bool allowMultiple = true, int? maxSelections}) {
//     List<T> newSelection = List.from(state.selectedItems);
//     if (allowMultiple) {
//       if (newSelection.contains(item)) {
//         newSelection.remove(item);
//       } else {
//         if (maxSelections == null || newSelection.length < maxSelections) {
//           newSelection.add(item);
//         }
//       }
//     } else {
//       newSelection = [item];
//     }
//     state = state.copyWith(selectedItems: newSelection);
//   }

//   void removeItem(T item) {
//     List<T> newSelection = List.from(state.selectedItems);
//     newSelection.remove(item);
//     state = state.copyWith(selectedItems: newSelection);
//   }

//   void clearSelection() {
//     state = state.copyWith(selectedItems: []);
//   }

//   void setItems(List<T> items) {
//     state = state.copyWith(availableItems: items);
//   }
// }

// StateNotifierProvider<DropdownNotifier<T>, DropdownState<T>> dropdownProvider<T>(String id, List<T> items) {
//   return StateNotifierProvider<DropdownNotifier<T>, DropdownState<T>>((ref) {
//     return DropdownNotifier<T>(items);
//   });
// }


import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ChipOverflowBehavior {
  scroll,
  collapse,
  wrap,
}

class SmartChipDropdown<T> extends ConsumerStatefulWidget {
  final StateNotifierProvider<DropdownNotifier<T>, DropdownState<T>> provider;
  final String Function(T) itemLabelBuilder;
  final Widget Function(T)? itemBuilder;
  final Widget Function(T)? chipBuilder;
  final Function(List<T>)? onSelectionChanged;
  
  // Container customization
  final double? width;
  final double? height;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final BoxDecoration? decoration;
  final Color backgroundColor;
  final BorderRadius borderRadius;
  final Border? border;
  
  // Chip customization
  final Color chipBackgroundColor;
  final Color chipTextColor;
  final TextStyle? chipTextStyle;
  final EdgeInsetsGeometry chipPadding;
  final BorderRadius chipBorderRadius;
  final double chipSpacing;
  final double chipRunSpacing;
  
  // Dropdown customization
  final Color dropdownBackgroundColor;
  final double dropdownMaxHeight;
  final BorderRadius dropdownBorderRadius;
  final Color dropdownBorderColor;
  final double dropdownBorderWidth;
  final EdgeInsetsGeometry dropdownPadding;
  
  // Icon customization
  final IconData dropdownIcon;
  final IconData dropdownOpenIcon;
  final Color iconColor;
  final double iconSize;
  
  // Text customization
  final String hintText;
  final TextStyle? hintTextStyle;
  final Color hintTextColor;
  
  // Behavior
  final bool allowMultipleSelection;
  final bool closeOnSelection;
  final int? maxSelections;
  
  // Overflow handling
  final ChipOverflowBehavior overflowBehavior;
  final int? maxVisibleChips;
  final String Function(int)? overflowChipBuilder;

  const SmartChipDropdown({
    Key? key,
    required this.provider,
    required this.itemLabelBuilder,
    this.itemBuilder,
    this.chipBuilder,
    this.onSelectionChanged,
    // Container customization
    this.width,
    this.height = 56.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
    this.margin = EdgeInsets.zero,
    this.decoration,
    this.backgroundColor = Colors.white,
    this.borderRadius = const BorderRadius.all(Radius.circular(8.0)),
    this.border,
    // Chip customization
    this.chipBackgroundColor = const Color(0xFF2196F3),
    this.chipTextColor = Colors.white,
    this.chipTextStyle,
    this.chipPadding = const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
    this.chipBorderRadius = const BorderRadius.all(Radius.circular(16.0)),
    this.chipSpacing = 8.0,
    this.chipRunSpacing = 4.0,
    // Dropdown customization
    this.dropdownBackgroundColor = Colors.white,
    this.dropdownMaxHeight = 200.0,
    this.dropdownBorderRadius = const BorderRadius.all(Radius.circular(8.0)),
    this.dropdownBorderColor = const Color(0xFFE0E0E0),
    this.dropdownBorderWidth = 1.0,
    this.dropdownPadding = const EdgeInsets.all(8.0),
    // Icon customization
    this.dropdownIcon = Icons.keyboard_arrow_down,
    this.dropdownOpenIcon = Icons.keyboard_arrow_up,
    this.iconColor = const Color(0xFF757575),
    this.iconSize = 24.0,
    // Text customization
    this.hintText = 'Select items',
    this.hintTextStyle,
    this.hintTextColor = const Color(0xFF9E9E9E),
    // Behavior
    this.allowMultipleSelection = true,
    this.closeOnSelection = false,
    this.maxSelections,
    // Overflow handling
    this.overflowBehavior = ChipOverflowBehavior.scroll,
    this.maxVisibleChips = 3,
    this.overflowChipBuilder,
  }) : super(key: key);

  @override
  ConsumerState<SmartChipDropdown<T>> createState() => _SmartChipDropdownState<T>();
}

class _SmartChipDropdownState<T> extends ConsumerState<SmartChipDropdown<T>>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  OverlayEntry? _overlayEntry;
  late AnimationController _animationController;
  late Animation<double> _expandAnimation;
  final GlobalKey _containerKey = GlobalKey();
  
  // **NEW: Track container dimensions**
  Size? _lastContainerSize;
  Offset? _lastContainerPosition;

  @override
  void initState() {
    super.initState();
    // **NEW: Add observer for screen changes**
    WidgetsBinding.instance.addObserver(this);
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _expandAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _closeDropdown();
    _animationController.dispose();
    // **NEW: Remove observer**
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // **NEW: Listen to screen size changes**
  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    if (_overlayEntry != null) {
      // Update overlay position and size when screen metrics change
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _updateOverlayPosition();
      });
    }
  }

  // **NEW: Update overlay position and size**
  void _updateOverlayPosition() {
    if (_overlayEntry == null) return;
    
    final renderBox = _containerKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    
    final newSize = renderBox.size;
    final newPosition = renderBox.localToGlobal(Offset.zero);
    
    // Only update if size or position changed significantly
    if (_lastContainerSize != newSize || _lastContainerPosition != newPosition) {
      _lastContainerSize = newSize;
      _lastContainerPosition = newPosition;
      
      // Remove old overlay and create new one with updated dimensions
      _overlayEntry?.remove();
      _createOverlayEntry(newSize, newPosition);
      
      final overlay = Overlay.of(context);
      overlay.insert(_overlayEntry!);
    }
  }

  void _toggleDropdown() {
    final notifier = ref.read(widget.provider.notifier);
    final state = ref.read(widget.provider);
    if (state.isOpen) {
      _closeDropdown();
    } else {
      _openDropdown();
    }
    notifier.toggleDropdown();
  }

  void _openDropdown() {
    final renderBox = _containerKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    
    final overlay = Overlay.of(context);
    final size = renderBox.size;
    final position = renderBox.localToGlobal(Offset.zero);
    
    // **NEW: Store initial dimensions**
    _lastContainerSize = size;
    _lastContainerPosition = position;
    
    _createOverlayEntry(size, position);
    overlay.insert(_overlayEntry!);
    _animationController.forward();
  }

  // **NEW: Separate method to create overlay entry**
  void _createOverlayEntry(Size size, Offset position) {
    _overlayEntry = OverlayEntry(
      builder: (context) {
        return GestureDetector(
          onTap: _closeDropdown,
          child: Container(
            width: double.infinity,
            height: double.infinity,
            color: Colors.transparent,
            child: Stack(
              children: [
                Positioned(
                  left: position.dx,
                  top: position.dy + size.height + 4.0,
                  width: size.width, // **FIXED: Dynamic width**
                  child: _ResponsiveDropdownWidget<T>(
                    widget: widget,
                    onItemTap: _onItemTap,
                    animation: _expandAnimation,
                    containerKey: _containerKey, // **NEW: Pass container key**
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _closeDropdown() {
    if (_overlayEntry != null) {
      _animationController.reverse().then((_) {
        _overlayEntry?.remove();
        _overlayEntry = null;
        _lastContainerSize = null;
        _lastContainerPosition = null;
        if (mounted) {
          final notifier = ref.read(widget.provider.notifier);
          notifier.closeDropdown();
        }
      });
    }
  }

  void _onItemTap(T item) {
    final notifier = ref.read(widget.provider.notifier);
    notifier.selectItem(
      item,
      allowMultiple: widget.allowMultipleSelection,
      maxSelections: widget.maxSelections,
    );
    
    if (widget.onSelectionChanged != null) {
      final state = ref.read(widget.provider);
      widget.onSelectionChanged!(state.selectedItems);
    }

    if (widget.closeOnSelection && !widget.allowMultipleSelection) {
      _closeDropdown();
    }
  }

  Widget _buildChip(T item, {bool isOverflowChip = false, int? overflowCount}) {
    if (isOverflowChip && overflowCount != null) {
      return Container(
        padding: widget.chipPadding,
        decoration: BoxDecoration(
          color: widget.chipBackgroundColor.withOpacity(0.8),
          borderRadius: widget.chipBorderRadius,
        ),
        child: Text(
          widget.overflowChipBuilder?.call(overflowCount) ?? '+$overflowCount',
          style: widget.chipTextStyle ??
              TextStyle(
                color: widget.chipTextColor,
                fontSize: 14.0,
              ),
        ),
      );
    }

    if (widget.chipBuilder != null) {
      return widget.chipBuilder!(item);
    }

    return Container(
      padding: widget.chipPadding,
      decoration: BoxDecoration(
        color: widget.chipBackgroundColor,
        borderRadius: widget.chipBorderRadius,
      ),
      child: IntrinsicWidth(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                widget.itemLabelBuilder(item),
                style: widget.chipTextStyle ??
                    TextStyle(
                      color: widget.chipTextColor,
                      fontSize: 14.0,
                    ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
            const SizedBox(width: 8.0),
            GestureDetector(
              onTap: () {
                final notifier = ref.read(widget.provider.notifier);
                notifier.removeItem(item);
                if (widget.onSelectionChanged != null) {
                  final state = ref.read(widget.provider);
                  widget.onSelectionChanged!(state.selectedItems);
                }
              },
              child: Icon(
                Icons.close,
                size: 16.0,
                color: widget.chipTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChipsContent(DropdownState<T> state) {
    if (state.selectedItems.isEmpty) {
      return Text(
        widget.hintText,
        style: widget.hintTextStyle ??
            TextStyle(
              color: widget.hintTextColor,
              fontSize: 16.0,
            ),
      );
    }

    switch (widget.overflowBehavior) {
      case ChipOverflowBehavior.scroll:
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: state.selectedItems.asMap().entries.map((entry) {
              return Padding(
                padding: EdgeInsets.only(
                  right: entry.key < state.selectedItems.length - 1
                      ? widget.chipSpacing
                      : 0,
                ),
                child: _buildChip(entry.value),
              );
            }).toList(),
          ),
        );
      case ChipOverflowBehavior.collapse:
        final maxVisible = widget.maxVisibleChips ?? 3;
        final visibleItems = state.selectedItems.take(maxVisible).toList();
        final remainingCount = state.selectedItems.length - maxVisible;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ...visibleItems.asMap().entries.map((entry) {
              return Padding(
                padding: EdgeInsets.only(right: widget.chipSpacing),
                child: _buildChip(entry.value),
              );
            }),
            if (remainingCount > 0)
              _buildChip(
                state.selectedItems.first,
                isOverflowChip: true,
                overflowCount: remainingCount,
              ),
          ],
        );
      case ChipOverflowBehavior.wrap:
        return Wrap(
          spacing: widget.chipSpacing,
          runSpacing: widget.chipRunSpacing,
          children: state.selectedItems
              .map((item) => _buildChip(item))
              .toList(),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(widget.provider);

    // **NEW: Wrap in LayoutBuilder to detect size changes**
    return LayoutBuilder(
      builder: (context, constraints) {
        // Update overlay if container is open and size changed
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (state.isOpen && _overlayEntry != null) {
            _updateOverlayPosition();
          }
        });

        return Container(
          key: _containerKey,
          width: widget.width,
          height: widget.overflowBehavior == ChipOverflowBehavior.wrap
              ? null
              : widget.height,
          constraints: widget.overflowBehavior == ChipOverflowBehavior.wrap
              ? BoxConstraints(minHeight: widget.height!)
              : null,
          margin: widget.margin,
          decoration: widget.decoration ??
              BoxDecoration(
                color: widget.backgroundColor,
                borderRadius: widget.borderRadius,
                border: widget.border ??
                    Border.all(
                      color: widget.dropdownBorderColor,
                      width: 1.0,
                    ),
              ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _toggleDropdown,
              borderRadius: widget.borderRadius,
              child: Padding(
                padding: widget.padding,
                child: Row(
                  children: [
                    Expanded(child: _buildChipsContent(state)),
                    Icon(
                      state.isOpen ? widget.dropdownOpenIcon : widget.dropdownIcon,
                      color: widget.iconColor,
                      size: widget.iconSize,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// **NEW: Responsive dropdown widget that tracks container size**
class _ResponsiveDropdownWidget<T> extends ConsumerWidget {
  final SmartChipDropdown<T> widget;
  final Function(T) onItemTap;
  final Animation<double> animation;
  final GlobalKey containerKey;

  const _ResponsiveDropdownWidget({
    Key? key,
    required this.widget,
    required this.onItemTap,
    required this.animation,
    required this.containerKey,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(widget.provider);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        // **NEW: Get current container width dynamically**
        double currentWidth = widget.width ?? MediaQuery.of(context).size.width;
        final renderBox = containerKey.currentContext?.findRenderObject() as RenderBox?;
        if (renderBox != null) {
          currentWidth = renderBox.size.width;
        }

        return Transform.scale(
          scaleY: animation.value,
          alignment: Alignment.topCenter,
          child: Opacity(
            opacity: animation.value,
            child: Material(
              elevation: 4.0,
              borderRadius: widget.dropdownBorderRadius,
              child: Container(
                width: currentWidth, // **FIXED: Use current container width**
                constraints: BoxConstraints(
                  maxHeight: widget.dropdownMaxHeight,
                ),
                decoration: BoxDecoration(
                  color: widget.dropdownBackgroundColor,
                  borderRadius: widget.dropdownBorderRadius,
                  border: Border.all(
                    color: widget.dropdownBorderColor,
                    width: widget.dropdownBorderWidth,
                  ),
                ),
                child: ListView.builder(
                  padding: widget.dropdownPadding,
                  shrinkWrap: true,
                  itemCount: state.availableItems.length,
                  itemBuilder: (context, index) {
                    final item = state.availableItems[index];
                    final isSelected = state.selectedItems.contains(item);

                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => onItemTap(item),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16.0,
                            vertical: 12.0,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                widget.allowMultipleSelection
                                    ? (isSelected ? Icons.check_box : Icons.check_box_outline_blank)
                                    : (isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked),
                                color: isSelected
                                    ? widget.chipBackgroundColor
                                    : widget.iconColor,
                                size: 20.0,
                              ),
                              const SizedBox(width: 12.0),
                              Expanded(
                                child: widget.itemBuilder?.call(item) ??
                                    Text(
                                      widget.itemLabelBuilder(item),
                                      style: TextStyle(
                                        color: isSelected
                                            ? widget.chipBackgroundColor
                                            : null,
                                        fontWeight: isSelected
                                            ? FontWeight.w500
                                            : FontWeight.normal,
                                      ),
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// Keep your existing provider classes unchanged...
class DropdownState<T> {
  final List<T> selectedItems;
  final bool isOpen;
  final List<T> availableItems;

  const DropdownState({
    required this.selectedItems,
    required this.isOpen,
    required this.availableItems,
  });

  DropdownState<T> copyWith({
    List<T>? selectedItems,
    bool? isOpen,
    List<T>? availableItems,
  }) {
    return DropdownState<T>(
      selectedItems: selectedItems ?? this.selectedItems,
      isOpen: isOpen ?? this.isOpen,
      availableItems: availableItems ?? this.availableItems,
    );
  }
}

class DropdownNotifier<T> extends StateNotifier<DropdownState<T>> {
  DropdownNotifier(List<T> items)
      : super(DropdownState<T>(
          selectedItems: [],
          isOpen: false,
          availableItems: items,
        ));

  void toggleDropdown() {
    state = state.copyWith(isOpen: !state.isOpen);
  }

  void openDropdown() {
    state = state.copyWith(isOpen: true);
  }

  void closeDropdown() {
    state = state.copyWith(isOpen: false);
  }

  void selectItem(T item, {bool allowMultiple = true, int? maxSelections}) {
    List<T> newSelection = List.from(state.selectedItems);
    if (allowMultiple) {
      if (newSelection.contains(item)) {
        newSelection.remove(item);
      } else {
        if (maxSelections == null || newSelection.length < maxSelections) {
          newSelection.add(item);
        }
      }
    } else {
      newSelection = [item];
    }
    state = state.copyWith(selectedItems: newSelection);
  }

  void removeItem(T item) {
    List<T> newSelection = List.from(state.selectedItems);
    newSelection.remove(item);
    state = state.copyWith(selectedItems: newSelection);
  }

  void clearSelection() {
    state = state.copyWith(selectedItems: []);
  }

  void setItems(List<T> items) {
    state = state.copyWith(availableItems: items);
  }
}

StateNotifierProvider<DropdownNotifier<T>, DropdownState<T>> dropdownProvider<T>(String id, List<T> items) {
  return StateNotifierProvider<DropdownNotifier<T>, DropdownState<T>>((ref) {
    return DropdownNotifier<T>(items);
  });
}
