import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'custom_drop_down.dart';

void main() {
  runApp( MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp(
        home: MyHomePage(),
      ),
    );
  }
}

final programmingLanguagesProvider = dropdownProvider<String>(
  'programming_languages',
  ['Flutter', 'Dart', 'Go', 'Node.js', 'Python', 'Java', 'JavaScript'],
  // (item) => item,
);

final frameworksProvider = dropdownProvider<String>(
  'frameworks',
  ['React', 'Vue', 'Angular', 'Svelte', 'Express', 'Gin'],
  // (item) => item,
);

class MyHomePage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text('Riverpod Chip Dropdown')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Programming Languages:', 
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 12),
            
            SmartChipDropdown<String>(
              provider: programmingLanguagesProvider,
              itemLabelBuilder: (item) => item,
              onSelectionChanged: (selection) {
                print('Programming Languages Selected: $selection');
              },
            ),
            
            SizedBox(height: 32),
            
            Text('Frameworks:', 
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 12),
            
            SmartChipDropdown<String>(
              provider: frameworksProvider,
              itemLabelBuilder: (item) => item,
              onSelectionChanged: (selection) {
                print('Frameworks Selected: $selection');
              },
              // Custom styling
              chipBackgroundColor: Color(0xFF4CAF50),
              overflowBehavior: ChipOverflowBehavior.collapse,
              maxVisibleChips: 2,
            ),
            
            SizedBox(height: 32),
            
            // Access state directly for display
            Consumer(
              builder: (context, ref, child) {
                final languagesState = ref.watch(programmingLanguagesProvider);
                final frameworksState = ref.watch(frameworksProvider);
                
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Selected Languages: ${languagesState.selectedItems.join(', ')}'),
                    Text('Selected Frameworks: ${frameworksState.selectedItems.join(', ')}'),
                    
                    SizedBox(height: 16),
                    
                    ElevatedButton(
                      onPressed: () {
                        ref.read(programmingLanguagesProvider.notifier).clearSelection();
                        ref.read(frameworksProvider.notifier).clearSelection();
                      },
                      child: Text('Clear All'),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
