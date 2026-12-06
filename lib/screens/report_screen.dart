import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../widgets/data_loader.dart';

class ReportScreen extends StatelessWidget {
const ReportScreen({super.key});

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(title: const Text('Daily Report')),
body: DataLoader<Map<String, int>>(
load: () => DbService.instance.report(),
builder: (context, report, reload) => RefreshIndicator(
onRefresh: reload,
child: GridView.count(
physics: const AlwaysScrollableScrollPhysics(),
padding: const EdgeInsets.all(16),
crossAxisCount: 2,
mainAxisSpacing: 12,
crossAxisSpacing: 12,
children: report.entries
.map((e) => Card(
elevation: 3,
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
Text('${e.value}',
style: const TextStyle(
fontSize: 36,
fontWeight: FontWeight.bold,
color: Colors.teal)),
const SizedBox(height: 6),
Text(e.key),
],
),
))
.toList(),
),
),
),
);
}
}

