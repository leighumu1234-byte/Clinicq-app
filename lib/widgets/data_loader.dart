import 'package:flutter/material.dart';
import '../services/db_service.dart';

class DataLoader<T> extends StatefulWidget {
final Future<T> Function() load;
final Widget Function(BuildContext context, T data, Future<void> Function() reload)
builder;

const DataLoader({super.key, required this.load, required this.builder});

@override
State<DataLoader<T>> createState() => _DataLoaderState<T>();
}

class _DataLoaderState<T> extends State<DataLoader<T>> {
T? _data;
bool _hasData = false;
bool _loading = true;
String? _error;

@override
void initState() {
super.initState();
reload();
}

Future<void> reload() async {
if (!_hasData) {
setState(() {
_loading = true;
_error = null;
});
}
try {
final d = await widget.load();
if (!mounted) return;
setState(() {
_data = d;
_hasData = true;
_loading = false;
_error = null;
});
} catch (e) {
if (!mounted) return;
if (_hasData) {
ScaffoldMessenger.of(context)
.showSnackBar(SnackBar(content: Text(friendlyError(e))));
} else {
setState(() {
_error = friendlyError(e);
_loading = false;
});
}
}
}

@override
Widget build(BuildContext context) {
if (_error != null) {
return Center(
child: Padding(
padding: const EdgeInsets.all(24),
child: Column(
mainAxisSize: MainAxisSize.min,
children: [
const Icon(Icons.error_outline, size: 48, color: Colors.red),
const SizedBox(height: 12),
Text(_error!, textAlign: TextAlign.center),
const SizedBox(height: 12),
ElevatedButton(onPressed: reload, child: const Text('Retry')),
],
),
),
);
}
if (_loading || !_hasData) {
return const Center(child: CircularProgressIndicator());
}
return widget.builder(context, _data as T, reload);
}
}

