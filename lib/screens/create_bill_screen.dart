import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'package:signature/signature.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';

class CreateBillScreen extends StatefulWidget {
  final String? product;
  final double? rate;
  CreateBillScreen({this.product, this.rate});

  @override
  _CreateBillScreenState createState() => _CreateBillScreenState();
}

class _CreateBillScreenState extends State<CreateBillScreen> {
  final TextEditingController companyController = TextEditingController();
  final TextEditingController rateController = TextEditingController();
  final TextEditingController qtyController = TextEditingController();

  double total = 0, cgst = 0, sgst = 0, totalAfter = 0;

  final SignatureController _sigController = SignatureController(penStrokeWidth: 3, penColor: Colors.black, exportBackgroundColor: Colors.white);

  @override
  void initState() {
    super.initState();
    if (widget.rate != null) rateController.text = widget.rate!.toStringAsFixed(2);
  }

  void calculate() {
    final r = double.tryParse(rateController.text) ?? 0;
    final q = double.tryParse(qtyController.text) ?? 0;
    setState(() {
      total = r * q;
      cgst = total * 0.09;
      sgst = total * 0.09;
      totalAfter = total + cgst + sgst;
    });
  }

  Future<void> savePdf() async {
    final dir = await getApplicationDocumentsDirectory();
    final billsDir = Directory('${dir.path}/bills');
    if (!billsDir.existsSync()) billsDir.createSync();

    Uint8List? sig = await _sigController.toPngBytes();
    final pdf = pw.Document();
    final now = DateTime.now();

    pw.Widget sigW = pw.Container();
    if (sig != null) {
      sigW = pw.Image(pw.MemoryImage(sig), width: 200, height: 80);
    }

    pdf.addPage(pw.Page(build: (pw.Context ctx) {
      return pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Text('SteelGo Invoice', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height:8),
        pw.Text('Company: ${companyController.text}'),
        pw.Text('Product: ${widget.product ?? ""}'),
        pw.Text('Rate: ₹${rateController.text}'),
        pw.Text('Quantity: ${qtyController.text}'),
        pw.Text('Total: ₹${total.toStringAsFixed(2)}'),
        pw.Text('CGST: ₹${cgst.toStringAsFixed(2)}'),
        pw.Text('SGST: ₹${sgst.toStringAsFixed(2)}'),
        pw.Text('Final: ₹${totalAfter.toStringAsFixed(2)}'),
        pw.SizedBox(height:12),
        pw.Text('Signature:'),
        sigW,
        pw.SizedBox(height:12),
        pw.Text('Date: ${now.toIso8601String()}'),
      ]);
    }));

    final file = File('${billsDir.path}/bill_${now.millisecondsSinceEpoch}.pdf');
    await file.writeAsBytes(await pdf.save());
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Saved PDF: ${file.path}')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Create Bill')),
      body: SingleChildScrollView(padding: EdgeInsets.all(16), child: Column(children: [
        TextField(controller: companyController, decoration: InputDecoration(labelText:'Company Name')),
        SizedBox(height:8),
        TextField(controller: rateController, decoration: InputDecoration(labelText:'Rate'), keyboardType: TextInputType.number, onChanged: (_) => calculate()),
        SizedBox(height:8),
        TextField(controller: qtyController, decoration: InputDecoration(labelText:'Quantity'), keyboardType: TextInputType.number, onChanged: (_) => calculate()),
        SizedBox(height:12),
        Align(alignment: Alignment.centerLeft, child: Text('Total: ₹${total.toStringAsFixed(2)}')),
        Align(alignment: Alignment.centerLeft, child: Text('CGST: ₹${cgst.toStringAsFixed(2)}')),
        Align(alignment: Alignment.centerLeft, child: Text('SGST: ₹${sgst.toStringAsFixed(2)}')),
        Align(alignment: Alignment.centerLeft, child: Text('Final: ₹${totalAfter.toStringAsFixed(2)}', style: TextStyle(fontWeight: FontWeight.bold))),
        SizedBox(height:12),
        Text('Digital Signature:'),
        Container(height:150, decoration: BoxDecoration(border: Border.all(color: Colors.grey)), child: Signature(controller: _sigController, backgroundColor: Colors.white)),
        Row(children: [TextButton(onPressed: () => _sigController.clear(), child: Text('Clear')),
        Spacer(),
        ElevatedButton(onPressed: savePdf, child: Text('Save PDF'))]),
      ],)),
    );
  }
}
