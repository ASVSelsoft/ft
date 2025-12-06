import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'main.dart';

// Model class
class MarkNowiseProcess {
  final String processName;
  final String Status;
  final String Statuscode;
  final String party;
  final String partyDCNo;
  final String inwWt;
  final String clothColour;

  MarkNowiseProcess(
      {required this.processName, this.Status = "", this.Statuscode = "", required this.inwWt, required this.party, required this.partyDCNo, required this.clothColour});

  factory MarkNowiseProcess.fromJson(Map<String, dynamic> json) {
    return MarkNowiseProcess(
        processName: json['processName']?.toString() ?? 'Unknown',
        Status: json['Status']?.toString() ?? ' ',
        Statuscode: json['StatusCode']?.toString() ?? '0',
        party: json['party']?.toString() ?? '',
        partyDCNo: json['partyDCNo']?.toString() ?? '',
        inwWt: json['inwWt']?.toString() ?? '0',
        clothColour: json['clothColour']?.toString() ?? '0');
  }
}

// StatefulWidget
class MultiMarkNoProcessView extends StatefulWidget {
  final String userId;
  final String username;
  final bool isAdmin;
  final String userType;

  const MultiMarkNoProcessView({
    Key? key,
    required this.userId,
    required this.username,
    required this.isAdmin,
    required this.userType,
  }) : super(key: key);

  @override
  _MultiMarkNoProcessViewState createState() => _MultiMarkNoProcessViewState();
}

class _MultiMarkNoProcessViewState extends State<MultiMarkNoProcessView> {
  Map<String, List<MarkNowiseProcess>> markNoProcessMap = {};
  bool isLoading = true;

  // Data
  List<String> availableMarks = [];
  List<String> availableDcs = [];
  Set<String> selectedMarks = {};
  Set<String> selectedDcs = {};
  List<Map<String, dynamic>> allParties = [];

  @override
  void initState() {
    super.initState();
    fetchAvailableMarks();
    GetAvailableDC();
    fetchParties();
    fetchMarkWiseProcesses();
  }

  Future<void> fetchAvailableMarks({String? partyId}) async {
    try {
      // Build URL with userId and optional partyId
      String url = "${ApiService.baseUrl}/GetAvailableMarks?userId=${widget.userId}";
      if (partyId != null && partyId.isNotEmpty) {
        url += "&partyId=$partyId";
      }

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);

        // Check if API returned an error object
        if (body is Map && body['success'] == false) {
          final errorMsg = body['error'] ?? body['message'] ?? "Unknown error";
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMsg)),
          );
          print("Server error: $errorMsg");
        } else {
          // Success: parse mark list
          setState(() {
            availableMarks = List<String>.from(body);
          });
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text("Server returned status ${response.statusCode}")),
        );
      }
    } catch (e) {
      // Network or parsing error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load marks: $e")),
      );
      print("Exception: $e");
    }
  }

  // Future<void> GetAvailableDC({String? partyId}) async {
  //   final response = await http.get(Uri.parse(
  //     "${ApiService.baseUrl}/GetAvailableDC${partyId != null ? '?partyId=$partyId' : ''}",
  //   ));

  //   if (response.statusCode == 200) {
  //     setState(() {
  //       availableDcs = List<String>.from(jsonDecode(response.body));
  //     });
  //   }
  // }
  Future<void> GetAvailableDC({String? partyId}) async {
    try {
      // Build URL with userId and optional partyId
      String url = "${ApiService.baseUrl}/GetAvailableDC?userId=${widget.userId}";
      if (partyId != null && partyId.isNotEmpty) {
        url += "&partyId=$partyId";
      }

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);

        // Check if API returned an error object
        if (body is Map && body['success'] == false) {
          final errorMsg = body['error'] ?? body['message'] ?? "Unknown error";
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMsg)),
          );
          print("Server error: $errorMsg");
        } else {
          // Success: parse DC list
          setState(() {
            availableDcs = List<String>.from(body);
          });
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text("Server returned status ${response.statusCode}")),
        );
      }
    } catch (e) {
      // Network or parsing error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load DC list: $e")),
      );
      print("Exception: $e");
    }
  }

  Future<void> fetchParties() async {
    try {
      final response = await http.get(Uri.parse(ApiService.baseUrl + "/GetPartyList"));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          allParties = data
              .map((item) => {
            'party_id': item['party_id'].toString(),
            'party_name': item['party_name'].toString(),
          })
              .toList();
        });
      } else {
        // Parse error JSON from C#
        final error = json.decode(response.body);

        final errorMsg = error['error'] ?? error['message'] ?? "Unknown error";

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMsg)),
        );

        print("Server error: $errorMsg");
      }
    } catch (e) {
      // Handle network or parsing errors
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Exception: $e")),
      );
      print("Exception: $e");
    }
  }

  Future<void> fetchMarkWiseProcesses(
      {List<String>? markNo, String? partyId, List<String>? dcNo}) async {
    setState(() => isLoading = true);

    String url = "${ApiService.baseUrl}/GetMarkWiseProcesses";
    List<String> params = [];

    if (markNo != null && markNo.isNotEmpty) {
      params.add("markNo=${markNo.join(",")}");
    }
    if (partyId != null && partyId.isNotEmpty) {
      params.add("partyId=$partyId");
    }
    if (dcNo != null && dcNo.isNotEmpty) {
      params.add("dcNo=${dcNo.join(",")}");
    }
    if (widget.userId.isNotEmpty) {
      params.add("userId=${widget.userId}");
    }

    if (params.isNotEmpty) {
      url += "?" + params.join("&");
    }

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // ✅ If it's error JSON
        if (data is Map &&
            data.containsKey('success') &&
            data['success'] == false) {
          final errorMessage = data['error'] ?? "Unknown error";
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Server Error: $errorMessage")),
          );
          setState(() => isLoading = false);
          return;
        }

        // ✅ Normal success response (Dictionary<string, List<object>>)
        if (data is Map<String, dynamic>) {
          final Map<String, List<MarkNowiseProcess>> parsedData = {};
          data.forEach((markNo, processList) {
            parsedData[markNo] = (processList as List)
                .map((e) => MarkNowiseProcess.fromJson(e))
                .toList();
          });

          setState(() {
            markNoProcessMap = parsedData;
            isLoading = false;
          });
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Invalid response format")),
          );
          setState(() => isLoading = false);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("HTTP Error: ${response.statusCode}")),
        );
        setState(() => isLoading = false);
      }
    } catch (e) {
      // Exception (network, JSON parse, etc)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Exception: $e")),
      );
      setState(() => isLoading = false);
    }
  }
  final PageController _pageController = PageController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Mark No Process Tracker"),
        actions: [
          // 🔍 Search Icon
          IconButton(
            icon: Icon(Icons.search),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) {
                  return StatefulBuilder(
                    builder: (context, setDialogState) {
                      return FilterDialog(
                        availableMarks:
                        availableMarks, // 👈 always gets fresh marks
                        availableDcs: availableDcs,
                        allParties: allParties,
                        onSearch:
                            (selectedMarks, selectedPartyIds, selectedDcs) {
                          fetchMarkWiseProcesses(
                            markNo: selectedMarks,
                            partyId: selectedPartyIds.join(","),
                            dcNo: selectedDcs,
                          );
                        },
                        // 🚀 Handle party selection
                        onPartySelected: (partyIds) async {
                          await fetchAvailableMarks(partyId: partyIds);
                          await GetAvailableDC(partyId: partyIds);
                          setDialogState(
                                  () {}); // 👈 force dialog to refresh with new marks
                        },
                      );
                    },
                  );
                },
              );
            },
          ),

          // ❌ Clear Filter Icon
          IconButton(
            icon: Icon(Icons.filter_alt_off),
            tooltip: "Clear Filters",
            onPressed: () {
              // Clear all filters by calling API without any parameters
              fetchMarkWiseProcesses();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Divider(),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView(
              padding: const EdgeInsets.all(12),
              children: markNoProcessMap.entries.map((entry) {
                String markNo = entry.key;
                String party = entry.value.isNotEmpty ? entry.value[0].party : "-";
                String partyDCNo = entry.value.isNotEmpty ? entry.value[0].partyDCNo : "-";
                String inwWt = entry.value.isNotEmpty ? entry.value[0].inwWt : "-";
                String clothColour = entry.value.isNotEmpty ? entry.value[0].clothColour : "-";
                List<MarkNowiseProcess> processes = entry.value;

                return Card(
                  elevation: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Mark No: $markNo  PDC No: $partyDCNo\nParty: $party\nInw Wt: $inwWt  Colour: $clothColour",
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16)),
                        const SizedBox(height: 10),
                        HorizontalProcessView(processes: processes),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
      bottomNavigationBar: widget.userType != "MARKETING" ? BottomNavigationBar(
        currentIndex: 1, // <-- Always highlight Mark No. tab
        onTap: (index) {
          if (index == 0) {
            Navigator.pushNamed(context, '/home');
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(
              icon: Icon(Icons.list_alt), label: "Mark No. Details"),
        ],
      ) : SizedBox(width: 10),

    );
  }
}

// Horizontal process widget
class HorizontalProcessView extends StatelessWidget {
  final List<MarkNowiseProcess> processes;

  const HorizontalProcessView({Key? key, required this.processes})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: processes.length,
          itemBuilder: (context, index) {
            final step = processes[index];
            Color color;
            IconData icon;

            switch (step.Statuscode) {
              case "0":
                color = Colors.grey;
                icon = Icons.access_time;
                break;
              case "1":
                color = Colors.green;
                icon = Icons.incomplete_circle_rounded;
                break;
              case "2":
                color = Colors.blue;
                icon = Icons.account_balance_wallet_outlined;
                break;
              case "3":
                color = Colors.deepPurpleAccent;
                icon = Icons.play_circle;
                break;
              case "4":
                color = Colors.blue;
                icon = Icons.check_circle;
                break;
              case "5":
                color = Colors.green;
                icon = Icons.check_circle;
                break;
              default:
                color = Colors.red;
                icon = Icons.ad_units;
            }

            return Row(
              children: [
                Container(
                  width: 80,
                  margin: EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, color: color, size: 30),
                      SizedBox(height: 4),
                      Text(step.processName,
                          style: TextStyle(fontSize: 12),
                          textAlign: TextAlign.center),
                      SizedBox(height: 4),
                      Text(step.Status,
                          style: TextStyle(fontSize: 10, color: color),
                          textAlign: TextAlign.center),
                    ],
                  ),
                ),
                if (index != processes.length - 1)
                  Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
              ],
            );
          }),
    );
  }
}

/// ✅ FILTER DIALOG
class FilterDialog extends StatefulWidget {
  final List<String> availableMarks;
  final List<String> availableDcs;
  final List<Map<String, dynamic>> allParties;
  final void Function(
      List<String> markNo,
      List<String> partyIds,
      List<String> dcNo,
      ) onSearch;

  final void Function(String partyId)? onPartySelected;
  const FilterDialog({
    Key? key,
    required this.availableMarks,
    required this.availableDcs,
    required this.allParties,
    required this.onSearch,
    this.onPartySelected,
  }) : super(key: key);

  @override
  _FilterDialogState createState() => _FilterDialogState();
}

class _FilterDialogState extends State<FilterDialog> {
  List<String> selectedMarks = [];
  List<String> selectedPartyIds = [];
  List<String> selectedDcs = [];
  final TextEditingController dcController = TextEditingController();
  String markNoSearch = "";
  String partySearch = "";
  String DcSearch = "";

  // Toggle filters
  bool showMarkFilter = false;
  bool showPartyFilter = false;
  bool showDCFilter = false;

  @override
  Widget build(BuildContext context) {
    // Filtered lists based on search
    List<String> filteredMarks = widget.availableMarks
        .where(
            (mark) => mark.toLowerCase().contains(markNoSearch.toLowerCase()))
        .toList();

    List<String> filteredDcs = widget.availableDcs
        .where((dcNo) => dcNo.toLowerCase().contains(DcSearch.toLowerCase()))
        .toList();

    List<Map<String, dynamic>> filteredParties = widget.allParties
        .where((party) => party['party_name']
        .toLowerCase()
        .contains(partySearch.toLowerCase()))
        .toList();

    return AlertDialog(
      title: Text("Apply Filters"),
      content: SizedBox(
        width: double.maxFinite,
        height: 500,
        child: SingleChildScrollView(
          child: Column(
            children: [
              // PARTY FILTER
              ListTile(
                title: Text("Party",
                    style: TextStyle(fontWeight: FontWeight.bold)),
                trailing: Icon(
                    showPartyFilter ? Icons.expand_less : Icons.expand_more),
                onTap: () {
                  setState(() {
                    showPartyFilter = !showPartyFilter;
                    showMarkFilter = false;
                    showDCFilter = false;
                  });
                },
              ),
              if (showPartyFilter)
                Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: TextField(
                        decoration: InputDecoration(
                          labelText: "Search Party",
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (val) {
                          setState(() {
                            partySearch = val;
                          });
                        },
                      ),
                    ),
                    SizedBox(
                      height: 150,
                      child: ListView.builder(
                        itemCount: filteredParties.length,
                        itemBuilder: (context, index) {
                          final party = filteredParties[index];
                          return Card(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                            elevation: 2,
                            margin: EdgeInsets.symmetric(
                                vertical: 4, horizontal: 8),
                            child: Container(
                              decoration: BoxDecoration(
                                color:
                                selectedPartyIds.contains(party['party_id'])
                                    ? Colors.blue.shade50
                                    : null,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Theme(
                                data: Theme.of(context).copyWith(
                                    unselectedWidgetColor: Colors.grey),
                                child: CheckboxListTile(
                                  dense: true,
                                  controlAffinity:
                                  ListTileControlAffinity.leading,
                                  activeColor: Colors.blue,
                                  value: selectedPartyIds
                                      .contains(party['party_id']),
                                  title: Text(
                                    party['party_name'],
                                    style:
                                    TextStyle(fontWeight: FontWeight.w500),
                                  ),
                                  onChanged: (val) {
                                    setState(() {
                                      if (val == true) {
                                        selectedPartyIds.add(party['party_id']);
                                      } else {
                                        selectedPartyIds
                                            .remove(party['party_id']);
                                      }

                                      // 🚀 Pass ALL selected partyIds back at once
                                      if (widget.onPartySelected != null) {
                                        widget.onPartySelected!(
                                            selectedPartyIds.join(","));
                                      }
                                    });
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              // MARK NO FILTER
              ListTile(
                title: Text("Mark No",
                    style: TextStyle(fontWeight: FontWeight.bold)),
                trailing: Icon(
                    showMarkFilter ? Icons.expand_less : Icons.expand_more),
                onTap: () {
                  setState(() {
                    showMarkFilter = !showMarkFilter;
                    showPartyFilter = false;
                    showDCFilter = false;
                  });
                },
              ),
              if (showMarkFilter)
                Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: TextField(
                        decoration: InputDecoration(
                          labelText: "Search Mark No",
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (val) {
                          setState(() {
                            markNoSearch = val;
                          });
                        },
                      ),
                    ),
                    SizedBox(
                      height: 150,
                      child: ListView.builder(
                        itemCount: filteredMarks.length,
                        itemBuilder: (context, index) {
                          String mark = filteredMarks[index];
                          return Card(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                            elevation: 2,
                            margin: EdgeInsets.symmetric(
                                vertical: 4, horizontal: 8),
                            child: Container(
                              decoration: BoxDecoration(
                                color: selectedMarks.contains(mark)
                                    ? Colors.blue.shade50
                                    : null,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Theme(
                                data: Theme.of(context).copyWith(
                                    unselectedWidgetColor: Colors.grey),
                                child: CheckboxListTile(
                                  dense: true,
                                  controlAffinity:
                                  ListTileControlAffinity.leading,
                                  activeColor: Colors.blue,
                                  value: selectedMarks.contains(mark),
                                  title: Text(
                                    mark,
                                    style:
                                    TextStyle(fontWeight: FontWeight.w500),
                                  ),
                                  onChanged: (val) {
                                    setState(() {
                                      if (val == true)
                                        selectedMarks.add(mark);
                                      else
                                        selectedMarks.remove(mark);
                                    });
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),

              //DC FILTER NEW

              ListTile(
                title: Text("DC No",
                    style: TextStyle(fontWeight: FontWeight.bold)),
                trailing:
                Icon(showDCFilter ? Icons.expand_less : Icons.expand_more),
                onTap: () {
                  setState(() {
                    showDCFilter = !showDCFilter;
                    showPartyFilter = false;
                    showMarkFilter = false;
                  });
                },
              ),
              if (showDCFilter)
                Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: TextField(
                        decoration: InputDecoration(
                          labelText: "Search DC No",
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (val) {
                          setState(() {
                            DcSearch = val;
                          });
                        },
                      ),
                    ),
                    SizedBox(
                      height: 150,
                      child: ListView.builder(
                        itemCount: filteredDcs.length,
                        itemBuilder: (context, index) {
                          String dcno = filteredDcs[index];
                          return Card(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                            elevation: 2,
                            margin: EdgeInsets.symmetric(
                                vertical: 4, horizontal: 8),
                            child: Container(
                              decoration: BoxDecoration(
                                color: selectedDcs.contains(dcno)
                                    ? Colors.blue.shade50
                                    : null,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Theme(
                                data: Theme.of(context).copyWith(
                                    unselectedWidgetColor: Colors.grey),
                                child: CheckboxListTile(
                                  dense: true,
                                  controlAffinity:
                                  ListTileControlAffinity.leading,
                                  activeColor: Colors.blue,
                                  value: selectedDcs.contains(dcno),
                                  title: Text(
                                    dcno,
                                    style:
                                    TextStyle(fontWeight: FontWeight.w500),
                                  ),
                                  onChanged: (val) {
                                    setState(() {
                                      if (val == true)
                                        selectedDcs.add(dcno);
                                      else
                                        selectedDcs.remove(dcno);
                                    });
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),

              // DC FILTER
              // ListTile(
              //   title: Text("Party DC No",
              //       style: TextStyle(fontWeight: FontWeight.bold)),
              //   trailing:
              //       Icon(showDCFilter ? Icons.expand_less : Icons.expand_more),
              //   onTap: () {
              //     setState(() {
              //       showDCFilter = !showDCFilter;
              //       showMarkFilter = false;
              //       showPartyFilter = false;
              //     });
              //   },
              // ),
              // if (showDCFilter)
              //   Padding(
              //     padding: EdgeInsets.symmetric(horizontal: 8),
              //     child: TextField(
              //       controller: dcController,
              //       decoration: InputDecoration(
              //         labelText: "Enter Party DC No",
              //         border: OutlineInputBorder(),
              //       ),
              //     ),
              //   ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          child: Text("Cancel"),
          onPressed: () => Navigator.pop(context),
        ),
        ElevatedButton(
          child: Text("Search"),
          onPressed: () {
            widget.onSearch(selectedMarks, selectedPartyIds, selectedDcs);
            Navigator.pop(context);
          },
        ),
      ],
    );
  }
}
