import 'package:center_the_widgets/center_the_widgets.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const ExampleApp());

enum Look { stretched, centered, card }

class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  Look _look = Look.centered;

  @override
  Widget build(BuildContext context) {
    final card = _look == Look.card;

    return MaterialApp(
      title: 'CenterTheWidgets',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      // In the builder, routes and dialogs are centered too.
      builder: (context, child) => CenterTheWidgets(
        enabled: _look != Look.stretched,
        maxWidthToResize: 430,
        maxHeightToResize: card ? 640 : null,
        resizeMediaQuery: true,
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        childDecoration: card
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 40,
                    offset: Offset(0, 12),
                  ),
                ],
              )
            : null,
        child: child!,
      ),
      home: InboxScreen(
        look: _look,
        onLookChanged: (look) => setState(() => _look = look),
      ),
    );
  }
}

class Message {
  const Message(this.sender, this.text, this.time, this.color);

  final String sender;
  final String text;
  final String time;
  final Color color;
}

const _messages = [
  Message(
    'Sara',
    'The tickets are booked, window seats!',
    '09:41',
    Colors.teal,
  ),
  Message('Jonas', 'Can you look at the new icons?', '09:12', Colors.indigo),
  Message('Mina', 'Dinner at seven on Friday?', '08:55', Colors.deepOrange),
  Message('Emma', 'I moved our call to Thursday.', '08:30', Colors.purple),
  Message('Arash', 'Photos from the weekend are up.', '08:02', Colors.green),
  Message('Lena', 'Thanks, that fixed it.', 'Tue', Colors.pink),
  Message('Omid', 'The parcel is at the front desk.', 'Tue', Colors.brown),
  Message('Paul', 'Here is the first draft.', 'Tue', Colors.blue),
  Message('Nora', 'See you at the station.', 'Mon', Colors.cyan),
  Message('Kian', 'Happy birthday!', 'Mon', Colors.amber),
  Message('Ella', 'Which size did you order?', 'Mon', Colors.lime),
  Message('Tom', 'The train is ten minutes late.', 'Sun', Colors.blueGrey),
  Message('Yara', 'Great talk today.', 'Sun', Colors.red),
  Message('Felix', 'I left the keys with Anna.', 'Sun', Colors.deepPurple),
];

class InboxScreen extends StatelessWidget {
  const InboxScreen({
    super.key,
    required this.look,
    required this.onLookChanged,
  });

  final Look look;
  final ValueChanged<Look> onLookChanged;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SizedBox(
              width: 398,
              child: SegmentedButton<Look>(
                segments: const [
                  ButtonSegment(
                    value: Look.stretched,
                    label: Text('Stretched'),
                  ),
                  ButtonSegment(value: Look.centered, label: Text('Centered')),
                  ButtonSegment(value: Look.card, label: Text('Card')),
                ],
                selected: {look},
                showSelectedIcon: false,
                onSelectionChanged: (looks) => onLookChanged(looks.single),
              ),
            ),
          ),
        ),
      ),
      body: ListView.builder(
        itemCount: _messages.length,
        itemBuilder: (context, index) {
          final message = _messages[index];
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: message.color,
              foregroundColor: Colors.white,
              child: Text(message.sender[0]),
            ),
            title: Text(message.sender),
            subtitle: Text(message.text, overflow: TextOverflow.ellipsis),
            trailing: Text(message.time),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => MessageScreen(message: message),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'New message',
        onPressed: () => showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('New message'),
            content: const TextField(
              autofocus: true,
              decoration: InputDecoration(labelText: 'To'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
        child: const Icon(Icons.edit_outlined),
      ),
    );
  }
}

class MessageScreen extends StatelessWidget {
  const MessageScreen({super.key, required this.message});

  final Message message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(message.sender)),
      body: Align(
        alignment: AlignmentDirectional.topStart,
        child: Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(message.text),
        ),
      ),
    );
  }
}
