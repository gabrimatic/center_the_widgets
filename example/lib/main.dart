import 'package:center_the_widgets/center_the_widgets.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  bool _centered = true;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      // In the builder, routes and dialogs are centered too.
      builder: (context, child) => CenterTheWidgets(
        enabled: _centered,
        maxWidthToResize: 430,
        resizeMediaQuery: true,
        color: const Color(0xffdfe3f0),
        child: child!,
      ),
      home: InboxScreen(
        centered: _centered,
        onCenteredChanged: (value) => setState(() => _centered = value),
      ),
    );
  }
}

class InboxScreen extends StatelessWidget {
  const InboxScreen({
    super.key,
    required this.centered,
    required this.onCenteredChanged,
  });

  final bool centered;
  final ValueChanged<bool> onCenteredChanged;

  static const _senders = [
    'Sara',
    'Mina',
    'Jonas',
    'Emma',
    'Arash',
    'Lena',
    'Omid',
    'Paul',
    'Nora',
    'Kian',
    'Ella',
    'Tom',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: [
          const Text('Centered'),
          const SizedBox(width: 8),
          Switch(value: centered, onChanged: onCenteredChanged),
          const SizedBox(width: 16),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: _senders.length,
        itemBuilder: (context, index) {
          final sender = _senders[index];
          return Card(
            child: ListTile(
              leading: CircleAvatar(child: Text(sender[0])),
              title: Text(sender),
              subtitle: const Text('See you tomorrow at the office?'),
              trailing: Text('${9 + index}:15'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => MessageScreen(sender: sender),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class MessageScreen extends StatelessWidget {
  const MessageScreen({super.key, required this.sender});

  final String sender;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(sender)),
      body: const Padding(
        padding: EdgeInsets.all(24),
        child: Text('See you tomorrow at the office?'),
      ),
    );
  }
}
