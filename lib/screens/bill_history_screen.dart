import 'package:flutter/material.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:archive/archive_io.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BillHistoryScreen extends StatefulWidget {
  @override
  _BillHistoryScreenState createState() => _BillHistoryScreenState();
}

class _BillHistoryScreenState extends State<BillHistoryScreen> {
  List<FileSystemEntity> files = [];
  String? caEmail;
  DateTime? reminderDate;

  @override
  void initState() {
    super.initState();
    _loadFiles();
    _loadCAEmail();
    _loadReminder();
  }

  Future<void> _loadFiles() async {
    final dir = await getApplicationDocumentsDirectory();
    final bills = Directory('${dir.path}/bills');
    if (!bills.existsSync()) { setState(() { files = []; }); return; }
    setState(() { files = bills.listSync().reversed.toList(); });
  }

  Future<void> _loadCAEmail() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() { caEmail = prefs.getString('ca_email'); });
  }

  Future<void> _saveCAEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ca_email', email);
    setState(() { caEmail = email; });
  }

  Future<void> _loadReminder() async {
    final prefs = await SharedPreferences.getInstance();
    final r = prefs.getString('reminder_date');
    if (r != null) setState(() { reminderDate = DateTime.parse(r); });
  }

  Future<void> _pickReminder(BuildContext context) async {
    final picked = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime.now().add(Duration(days:3650)));
    if (picked != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('reminder_date', picked.toIso8601String());
      setState(() { reminderDate = picked; });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Reminder set for day ${picked.day} each month (notification scheduling requires platform setup).')));
    }
  }

  Future<File> _createMonthlyZip() async {
    final dir = await getApplicationDocumentsDirectory();
    final bills = Directory('${dir.path}/bills');
    if (!bills.existsSync()) throw 'No bills directory';
    final encoder = ZipFileEncoder();
    final zipPath = '${dir.path}/bills_${DateTime.now().year}_${DateTime.now().month}.zip';
    encoder.create(zipPath);
    for (var f in bills.listSync()) {
      if (f is File && f.path.endsWith('.pdf')) encoder.addFile(f);
    }
    encoder.close();
    return File(zipPath);
  }

  Future<void> _sendToCA() async {
    if (caEmail == null || caEmail!.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please set CA email'))); return; }
    try {
      final zip = await _createMonthlyZip();
      final Uri emailUri = Uri(scheme:'mailto', path: caEmail, query: Uri.encodeFull('subject=Monthly Bills&body=Please find the monthly bills zip at: ${zip.path}'));
      if (await canLaunchUrl(emailUri)) { await launchUrl(emailUri); }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  void _showSetEmailDialog() {
    final ctrl = TextEditingController(text: caEmail);
    showDialog(context: context, builder: (c) => AlertDialog(
      title: Text('Set CA Email'),
      content: TextField(controller: ctrl, decoration: InputDecoration(hintText:'Enter CA email')),
      actions: [
        TextButton(onPressed: ()=> Navigator.pop(context), child: Text('Cancel')),
        ElevatedButton(onPressed: () { _saveCAEmail(ctrl.text); Navigator.pop(context); }, child: Text('Save'))
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Bill History'),
        actions: [
          IconButton(icon: Icon(Icons.email), onPressed: _showSetEmailDialog),
          IconButton(icon: Icon(Icons.calendar_today), onPressed: () => _pickReminder(context)),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: Column(children: [
          ElevatedButton(onPressed: _sendToCA, child: Text('Send Monthly Bills to CA')),
          SizedBox(height:12),
          Expanded(child: files.isEmpty ? Center(child: Text('No bills yet')) : ListView.builder(itemCount: files.length, itemBuilder: (c,i) {
            final f = files[i];
            return Card(child: ListTile(title: Text(f.path.split('/').last), subtitle: Text('Saved bill'), trailing: IconButton(icon: Icon(Icons.share), onPressed: () async {
              // share not implemented; user can find file path
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('File: ${f.path}')));
            })));
          }))
        ],),
      ),
    );
  }
}
