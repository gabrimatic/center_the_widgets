import 'package:material_ui/material_ui.dart';

import 'package:center_the_widgets/center_the_widgets.dart';

void main() {
  runApp(
    MaterialApp(
      // Wrapping in the builder keeps routes and dialogs centered too.
      builder: (context, child) => CenterTheWidgets(
        color: Colors.blueGrey,
        resizeMediaQuery: true,
        child: child!,
      ),
      home: const Example(),
    ),
  );
}

class Example extends StatelessWidget {
  const Example({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CenterTheWidgets example')),
      body: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 32),
          width: 200000,
          height: 300,
          color: Colors.orange,
          alignment: Alignment.center,
          child: const Text('Some widgets...'),
        ),
      ),
      bottomSheet: Container(
        color: Colors.green,
        width: MediaQuery.sizeOf(context).width,
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: const Text(
          'Bottom sheets stay inside the centered surface too.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
