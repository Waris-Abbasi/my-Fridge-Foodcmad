import 'package:flutter/material.dart';
import 'api_service.dart';

class RequestScreen extends StatefulWidget {
  final int fridgeId;

  const RequestScreen({super.key, required this.fridgeId});

  @override
  State<RequestScreen> createState() => _RequestScreenState();
}

class _RequestScreenState extends State<RequestScreen> {
  List requests = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchRequests();
  }

  Future<void> fetchRequests() async {
    setState(() => loading = true);

    try {
      requests = await ApiService.getRequests(widget.fridgeId);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }

    setState(() => loading = false);
  }

  Future<void> handleRequest(int id, String action) async {
    await ApiService.handleRequest(id, action);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Request $action")));

    fetchRequests();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Join Requests")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : requests.isEmpty
          ? const Center(child: Text("No Requests"))
          : ListView.builder(
              itemCount: requests.length,
              itemBuilder: (context, index) {
                var r = requests[index];

                return Card(
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
                    title: Text("User ID: ${r['u_Id']}"),
                    subtitle: Text(r['status']),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.check, color: Colors.green),
                          onPressed: () =>
                              handleRequest(r['request_Id'], "accept"),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.red),
                          onPressed: () =>
                              handleRequest(r['request_Id'], "reject"),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
