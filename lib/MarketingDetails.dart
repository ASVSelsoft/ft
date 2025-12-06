import 'package:flutter/material.dart';

class MarkNowiseProcess {
  final String processName;
  bool isCompleted;

  MarkNowiseProcess({
    required this.processName,
    this.isCompleted = false,
  });
}

class MarkNowiseProcessScreen extends StatefulWidget {
  @override
  _MarkNowiseProcessScreenState createState() => _MarkNowiseProcessScreenState();
}

class _MarkNowiseProcessScreenState extends State<MarkNowiseProcessScreen> {
  Map<String, List<MarkNowiseProcess>> markNoProcessMap = {
    'PSK101': [
      MarkNowiseProcess(processName: 'Dyeing'),
      MarkNowiseProcess(processName: 'Stenter'),
      MarkNowiseProcess(processName: 'Compacting'),
    ],
    'SK15': [
      MarkNowiseProcess(processName: 'Stenter', isCompleted: true),
      MarkNowiseProcess(processName: 'Comacting', isCompleted: false),

    ],
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Mark No Progress')),
      body: ListView(
        children: markNoProcessMap.entries.map((entry) {
          String markNo = entry.key;
          List<MarkNowiseProcess> steps = entry.value;

          int completed = steps.where((s) => s.isCompleted).length;
          double progress = steps.isEmpty ? 0 : completed / steps.length;

          return Card(
            margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            elevation: 4,
            child: ExpansionTile(
              title: Text("Mark No: $markNo", style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 6),
                  LinearProgressIndicator(value: progress),
                  SizedBox(height: 6),
                  Text("$completed of ${steps.length} steps completed"),
                ],
              ),
              children: _buildStepListWithStatus(steps),
            ),
          );
        }).toList(),
      ),
    );
  }

  List<Widget> _buildStepListWithStatus(List<MarkNowiseProcess> steps) {
    bool runningAssigned = false;

    return steps.map((step) {
      String status;
      Color color;

      if (step.isCompleted) {
        status = 'Completed';
        color = Colors.green;
      } else if (!runningAssigned) {
        status = 'Running';
        color = Colors.blue;
        runningAssigned = true;
      } else {
        status = 'Upcoming';
        color = Colors.grey;
      }

      return ListTile(
        title: Text(step.processName),
        trailing: Chip(
          label: Text(status),
          backgroundColor: color.withOpacity(0.2),
          labelStyle: TextStyle(color: color),
        ),
        onTap: () {
          /*setState(() {
            step.isCompleted = !step.isCompleted;
          }); */
        },
      );
    }).toList();
  }
}
