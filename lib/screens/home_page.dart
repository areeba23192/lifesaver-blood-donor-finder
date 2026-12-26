import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/donor.dart';
import '../database_helper.dart';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  final String name;
  final String role;
  const HomePage({super.key, required this.name, required this.role});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String blood = 'All';
  String city = 'All';
  bool myAvailable = true;
  List<Donor> allDonors = [];
  List<Map<String, Object?>> allRequests = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await DatabaseHelper.getDonors();
    final reqs = await DatabaseHelper.getRequests();
    setState(() {
      allDonors = data;
      allRequests = reqs;
      loading = false;
      final me = _me();
      if (me != null) myAvailable = me.available;
    });
  }

  Donor? _me() {
    for (final d in allDonors) {
      if (d.name.toLowerCase() == widget.name.toLowerCase()) return d;
    }
    return null;
  }

  String? _donorPhone(String donorName) {
    for (final d in allDonors) {
      if (d.name.toLowerCase() == donorName.toLowerCase()) return d.phone;
    }
    return null;
  }

  Future<void> _call(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      _msg('Could not make the call: $phone');
    }
  }

  void _deleteDonor(Donor d) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Remove Donor'),
        content: Text('Do you want to remove ${d.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              await DatabaseHelper.deleteDonor(d.name, d.phone);
              Navigator.pop(context);
              _load();
              _msg('${d.name} has been removed');
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = allDonors.where((d) {
      final bloodOk = blood == 'All' || d.blood == blood;
      final cityOk = city == 'All' || d.city == city;
      return bloodOk && cityOk;
    }).toList();
    final me = _me();
    final isDonor = widget.role == 'Donor';
    final isAdmin = widget.role == 'Admin';
    final mySent = allRequests
        .where((r) => r['patientName'] == widget.name)
        .toList();
    final forMe = allRequests
        .where(
          (r) =>
              (r['donorName'] as String).toLowerCase() ==
              widget.name.toLowerCase(),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('LifeSaver'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
              );
            },
          ),
        ],
      ),
      floatingActionButton: widget.role == 'Patient'
          ? null
          : FloatingActionButton.extended(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              onPressed: _addDonor,
              icon: const Icon(Icons.add),
              label: const Text('Add Donor'),
            ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: Colors.red))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Welcome, ${widget.name}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Logged in as ${widget.role}',
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 16),
                if (isAdmin) ...[
                  Row(
                    children: [
                      _stat('Total Donors', '${allDonors.length}'),
                      _stat(
                        'Available',
                        '${allDonors.where((d) => d.available).length}',
                      ),
                      _stat('Requests', '${allRequests.length}'),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'All Blood Requests',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  if (allRequests.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'No request yet.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ...allRequests.map(
                    (r) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.bloodtype, color: Colors.red),
                        title: Text(
                          '${r['patientName']} → ${r['donorName']} (${r['blood']})',
                        ),
                        subtitle: Text('Status: ${r['status']}'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Manage Donors',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                ],
                if (isDonor) ...[
                  Card(
                    child: SwitchListTile(
                      title: const Text('I am Available to Donate'),
                      subtitle: const Text(
                        'Patients can see you when this is ON',
                      ),
                      value: myAvailable,
                      onChanged: (v) async {
                        setState(() => myAvailable = v);
                        await DatabaseHelper.updateAvailability(widget.name, v);
                      },
                    ),
                  ),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.history, color: Colors.red),
                      title: const Text('Donation History'),
                      subtitle: Text(
                        me == null
                            ? 'Last donated: Never\nYou have not donated yet'
                            : 'Blood Group: ${me.blood} • ${me.city}\nLast donated: ${me.lastDonation}',
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Blood Requests For You',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  if (forMe.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'No request yet.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ...forMe.map(
                    (r) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.bloodtype, color: Colors.red),
                        title: Text(
                          '${r['patientName']} needs ${r['blood']} blood',
                        ),
                        subtitle: Text('Status: ${r['status']}'),
                        trailing: r['status'] == 'Pending'
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.check_circle,
                                      color: Colors.green,
                                    ),
                                    onPressed: () async {
                                      await DatabaseHelper.updateRequestStatus(
                                        r['id'] as int,
                                        'Accepted',
                                      );
                                      _load();
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.cancel,
                                      color: Colors.red,
                                    ),
                                    onPressed: () async {
                                      await DatabaseHelper.updateRequestStatus(
                                        r['id'] as int,
                                        'Rejected',
                                      );
                                      _load();
                                    },
                                  ),
                                ],
                              )
                            : null,
                      ),
                    ),
                  ),
                ],
                if (!isDonor) ...[
                  if (widget.role == 'Patient') ...[
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(14),
                      ),
                      icon: const Icon(Icons.emergency),
                      label: const Text('EMERGENCY REQUEST'),
                      onPressed: () async {
                        for (final d in allDonors.where((d) => d.available)) {
                          await DatabaseHelper.sendRequest(
                            widget.name,
                            d.name,
                            d.blood,
                          );
                        }
                        _load();
                        _msg('Emergency request sent to all available donors!');
                      },
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Search Donor',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: blood,
                          decoration: const InputDecoration(
                            labelText: 'Blood Group',
                            border: OutlineInputBorder(),
                          ),
                          items:
                              [
                                    'All',
                                    'A+',
                                    'A-',
                                    'B+',
                                    'B-',
                                    'O+',
                                    'O-',
                                    'AB+',
                                    'AB-',
                                  ]
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(e),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (v) => setState(() => blood = v!),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: city,
                          decoration: const InputDecoration(
                            labelText: 'City',
                            border: OutlineInputBorder(),
                          ),
                          items:
                              [
                                    'All',
                                    'Faisalabad',
                                    'Sialkot',
                                    'Lahore',
                                    'Islamabad',
                                    'Karachi',
                                    'Peshawar',
                                  ]
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(e),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (v) => setState(() => city = v!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (list.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No donor found for this search.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ...list.map(
                    (d) => Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.red,
                          child: Text(
                            d.blood,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        title: Text(d.name),
                        subtitle: Text(
                          '${d.city}${isAdmin ? " • ${d.phone}" : ""}\n${d.available ? "Available" : "Not Available"}',
                        ),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.circle,
                              size: 14,
                              color: d.available ? Colors.green : Colors.grey,
                            ),
                            if (isAdmin)
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () => _deleteDonor(d),
                              ),
                          ],
                        ),
                        onTap: isAdmin ? null : () => _profile(d),
                      ),
                    ),
                  ),
                ],
                if (widget.role == 'Patient' && mySent.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  const Text(
                    'My Requests',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  ...mySent.map((r) {
                    final accepted = r['status'] == 'Accepted';
                    final phone = _donorPhone(r['donorName'] as String);
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.bloodtype, color: Colors.red),
                        title: Text(
                          'Request sent to ${r['donorName']} (${r['blood']})',
                        ),
                        subtitle: Text(
                          accepted && phone != null
                              ? 'Status: Accepted\nPhone: $phone'
                              : 'Status: ${r['status']}',
                        ),
                        isThreeLine: accepted && phone != null,
                        trailing: accepted && phone != null
                            ? ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () => _call(phone),
                                icon: const Icon(Icons.call, size: 16),
                                label: const Text('Call'),
                              )
                            : null,
                      ),
                    );
                  }),
                ],
                const SizedBox(height: 80),
              ],
            ),
    );
  }

  void _addDonor() {
    final nameC = TextEditingController();
    final phoneC = TextEditingController();
    String bloodG = 'A+';
    String cityG = 'Faisalabad';
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setS) => AlertDialog(
          title: const Text('Add Donor'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameC,
                  decoration: const InputDecoration(labelText: 'Name'),
                ),
                TextField(
                  controller: phoneC,
                  decoration: const InputDecoration(labelText: 'Phone'),
                ),
                DropdownButtonFormField<String>(
                  value: bloodG,
                  decoration: const InputDecoration(labelText: 'Blood Group'),
                  items: ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => setS(() => bloodG = v!),
                ),
                DropdownButtonFormField<String>(
                  value: cityG,
                  decoration: const InputDecoration(labelText: 'City'),
                  items:
                      [
                            'Faisalabad',
                            'Sialkot',
                            'Lahore',
                            'Islamabad',
                            'Karachi',
                            'Peshawar',
                          ]
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                  onChanged: (v) => setS(() => cityG = v!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                if (nameC.text.isEmpty || phoneC.text.isEmpty) return;
                await DatabaseHelper.insertDonor(
                  Donor(nameC.text, bloodG, cityG, phoneC.text, true, 'Never'),
                );
                Navigator.pop(context);
                _load();
                _msg('Donor saved in database');
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _msg(String m) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  void _profile(Donor d) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(d.name),
        content: Text(
          'Blood Group: ${d.blood}\n'
          'City: ${d.city}\n'
          'Status: ${d.available ? "Available" : "Not Available"}\n'
          'Last Donation: ${d.lastDonation}\n\n'
          'Phone number will be shown after the donor accepts your request.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: d.available
                ? () async {
                    await DatabaseHelper.sendRequest(
                      widget.name,
                      d.name,
                      d.blood,
                    );
                    Navigator.pop(context);
                    _load();
                    _msg('Blood request sent to ${d.name}');
                  }
                : null,
            child: const Text('Send Request'),
          ),
        ],
      ),
    );
  }
}
