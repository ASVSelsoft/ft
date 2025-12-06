import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'main.dart';
import 'dart:math' as math;

class DcDetail {
  final String batchCardNo;
   String machine;
   String machineId;
  final String markNo;
  final String markNoId;
  final String JobHeaderId;
  final String party;
  final String partyDCNo;
  final double inwardWt;
  final double outwardWt;
  final String status;
  final String isPartial;
  final String isStarted;
  final String isCompleted;
  final String rowId;
  final String previousProcessCompletedTime;
  final String prevProcessIsPartial;
  final String process;
  final String duration;
  final String Color;

  DcDetail({
    required this.batchCardNo,
    required this.machine,
    required this.machineId,
    required this.markNo,
    required this.markNoId,
    required this.JobHeaderId,
    required this.party,
    required this.partyDCNo,
    required this.inwardWt,
    required this.outwardWt,
    required this.status,
    required this.isStarted,
    required this.isCompleted,
    required this.isPartial,
    required this.rowId,
    required this.previousProcessCompletedTime,
    required this.prevProcessIsPartial,
    required this.process,
    required this.duration,
    required this.Color,
  });

  factory DcDetail.fromJson(Map<String, dynamic> json) {
    return DcDetail(
      batchCardNo: json['BatchCardNo'] ?? '',
      machine: json['Machine'] ?? '',
      machineId: json['MachineId'] ?? '',
      markNo: json['MarkNo'] ?? '',
      markNoId: json['MarkNo_Id'] ?? '',
      JobHeaderId: json['JobHeaderId'] ?? '',
      party: json['Party'] ?? '',
      partyDCNo: json['PartyDCNo'] ?? '',
      inwardWt: (json['InwardWt'] as num?)?.toDouble() ?? 0.0,
      outwardWt: (json['OutwardWt'] as num?)?.toDouble() ?? 0.0,
      status: json['Status'] ?? 'Pending',
      isPartial: json['isPartial'] ?? '0',
      isStarted: json['isStarted'] ?? '0',
      isCompleted: json['isCompleted'] ?? '0',
      rowId: json['rowId'] ?? '0',
      previousProcessCompletedTime: json['previousProcessCompletedTime'] ?? '0',
      prevProcessIsPartial: json['prevProcessIsPartial'] ?? '0',
      process: json['process'] ?? '0',
      duration: json['duration'] ?? '0',
      Color: json['Color']??'',
    );
  }
}

class MarkNowiseProcess {
  final String processName;
  final String Status;
  final String Statuscode;
  final String party;
  final String partyDCNo;
  final String inwWt;
  final String clothColour;

  MarkNowiseProcess({
    required this.processName,
    required this.Status,
    required this.Statuscode,
    required this.party,
    required this.partyDCNo,
    required this.inwWt, required this.clothColour,
  });

  factory MarkNowiseProcess.fromJson(Map<String, dynamic> json) {
    return MarkNowiseProcess(
        processName: json['processName'] ?? '',
        Status: json['Status'] ?? '',
        Statuscode: json['StatusCode'] ?? '',
        party: json['party'] ?? '',
        partyDCNo: json['partyDCNo'] ?? '',
        inwWt: json['inwWt']?.toString() ?? '0',
        clothColour: json['clothColour']?.toString() ?? '0');

  }
}

class DcDetailsCard extends StatefulWidget {
  final String process;
  final String processId;
  final String isStarted;
  final String isCompleted;
  // final String duration;
  final String isAdmin;
  final String userId;
  final String username;
  final String userType;
  const DcDetailsCard(
      {Key? key,
        required this.process,
        required this.processId,
        required this.isStarted,
        required this.isCompleted,
        // required this.duration,
        required this.isAdmin,
        required this.userId,
        required this.username,
        required this.userType})
      : super(key: key);
  @override
  _DcDetailsCardState createState() => _DcDetailsCardState();
}

Map<String, List<DcDetail>> groupByBatch(List<DcDetail> details) {
  final Map<String, List<DcDetail>> grouped = {};
  for (var dc in details) {
    if (!grouped.containsKey(dc.batchCardNo)) {
      grouped[dc.batchCardNo] = [];
    }
    grouped[dc.batchCardNo]!.add(dc);
  }
  return grouped;
}

Map<String, List<DcDetail>> groupByMachine(List<DcDetail> details) {
  final Map<String, List<DcDetail>> grouped = {};

  for (var dc in details) {
    if (dc.isStarted != "0") {
      final key = dc.machine; 

      grouped.putIfAbsent(key, () => []);
      grouped[key]!.add(dc);
    }
  }

  return grouped;
}



class _DcDetailsCardState extends State<DcDetailsCard> {
  Map<String, List<dynamic>> checkedMBN = {};
  String currentTime = DateTime.now().toString();
  Map<DcDetail, bool> checkedMarkNo = {};
  List<Map<String, dynamic>> machines = [];
  String? selectedMachine;
  String? selectedMachineName;
bool isShowSelected = false; 
int selectedCount = 0;
  late List<DcDetail> selectedDetails = [];
  late Future<List<DcDetail>> futureDcDetails;
  Map<String, List<MarkNowiseProcess>> markNoProcessMap = {};
  Map<String, String> _selectedStatusMap = {};
  final TextEditingController _searchController = TextEditingController();
  String _searchText = "";
  bool isLoading = true;
  
  set value(bool value) {}
  bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 600; // threshold for mobile
  }

  Future<void> fetchMachines() async {
    try {
      final fetchedMachines = await ApiService.getMachines(widget.processId);
      setState(() {
        machines = fetchedMachines;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("$e")),
      );
    }
  }

  Future<void> fetchMarkWiseProcesses({required String markNo}) async {
    setState(() => isLoading = true);

    String url = ApiService.baseUrl + "/GetMarkWiseProcesses";
    List<String> params = [];

    if (markNo != null && markNo.isNotEmpty) {
      params.add("markNo=$markNo");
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
        SnackBar(content: Text("$e")),
      );
      setState(() => isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    futureDcDetails = ApiService.getDcDetails(widget.processId,
        widget.isStarted, widget.isCompleted, widget.isAdmin, widget.username);
    _searchController.addListener(() {
      setState(() {
        _searchText = _searchController.text;
      });
    });
    fetchMachines();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String getStatus(DcDetail dc) {
    if ( dc.process != "PROCESS" && dc.isPartial == '1') return "Partial";
    if ( dc.process != "PROCESS" && dc.isPartial == '0') return "Full";
    if (dc.process == "PROCESS" && dc.outwardWt == 0 || dc.outwardWt < dc.inwardWt) return "Partial";
    return "Full";
  }

  Color getStatusColor(String status) {
    switch (status) {
      case "Full":
        return Colors.blue.shade600;
      case "Partial":
        return Colors.blueGrey.shade500;
      default:
        return Colors.red.shade600;
    }
  }

  List<Widget> _buildButtons(dynamic batchDetails) {
String JobHeaderId = batchDetails[0].JobHeaderId.toString();
  checkedMBN.putIfAbsent(JobHeaderId, () => [batchDetails, false]);

    return [
      LayoutBuilder(
        builder: (context, constraints) {
          double buttonSize = constraints.maxWidth < 600 ? 32 : 40;
          double spacing = constraints.maxWidth < 600 ? 6 : 10;
          return Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (widget.isStarted == '1' &&
                  HomePage.homePageKey.currentState?.isAdminFlag() == true)
                SizedBox(
                  width: buttonSize,
                  height: buttonSize,
                  child: Tooltip(
                    message: "Move back to Start Process",
                    child:
                    ElevatedButton(
                      onPressed: () => _unstartProcessBatch(batchDetails),
                      style: ElevatedButton.styleFrom(
                        shape: CircleBorder(
                          side: BorderSide(color: Colors.black, width: 0.5),
                        ),
                        padding: EdgeInsets.zero,
                        backgroundColor: Colors.redAccent,
                      ),
                      child: Icon(Icons.u_turn_left_rounded,
                          color: Colors.white, size: buttonSize * 0.5),
                    ),
                  ),
                ),
              SizedBox(width: spacing),
              if (widget.isCompleted == '0')
                SizedBox(
                    width: buttonSize,
                    height: buttonSize,
                    child: Tooltip(
                      message: widget.isStarted == '0' ? "Select for Start Process" : "Complete Process",
                      // child: ElevatedButton(
                      //   onPressed: () => _startProcessBatch(batchDetails),
                      //   style: ElevatedButton.styleFrom(
                      //     shape: CircleBorder(
                      //       side: BorderSide(color: Colors.black, width: 0.5),
                      //     ),
                      //     padding: EdgeInsets.zero,
                      //     backgroundColor: widget.isStarted == "0"
                      //         ? Colors.blue.shade100
                      //         : Colors.green,
                      //   ),
                      //   // child: Icon(
                      //   //   widget.isStarted == '0' ? Icons.rocket_launch : Icons.check,
                      //   //   color:
                      //   //   widget.isStarted == "0" ? Colors.black : Colors.white,
                      //   //   size: buttonSize * 0.5,
                      //   // ),
                      // ),
                        child: widget.isStarted == '0' ? Checkbox(value: checkedMBN[JobHeaderId]?[1], onChanged: (val){ 
                                
                          setState((){
                            checkedMBN = {};
                            checkedMarkNo = {};

                            checkedMBN[JobHeaderId] = [batchDetails,val!];

                            final selectedMarkNos = [];
                                                            final selectedBatchCards = [];
                                                            checkedMarkNo.forEach((mno, isChecked) {
                                                              if (isChecked) selectedMarkNos.add(mno);
                                                            });

                                                            checkedMBN.forEach((mbn, MbnWithStatus) {
                                                              if (MbnWithStatus[1]) selectedBatchCards.addAll(MbnWithStatus[0]);
                                                            });
                             selectedCount = selectedMarkNos.length +
                                    selectedBatchCards.length;
                          });},) 
                        :  ElevatedButton(
                        onPressed: () => _startProcessBatch(batchDetails, DateTime.now().toString()),
                        style: ElevatedButton.styleFrom(
                          shape: CircleBorder(
                            side: BorderSide(color: Colors.black, width: 0.5),
                          ),
                          padding: EdgeInsets.zero,
                          backgroundColor: widget.isStarted == "0"
                              ? Colors.blue.shade100
                              : Colors.green,
                        ),
                        child: Icon(
                          widget.isStarted == '0' ? Icons.rocket_launch : Icons.check,
                          color:
                          widget.isStarted == "0" ? Colors.black : Colors.white,
                          size: buttonSize * 0.5,
                        ),
                      ),
                    ),
                ),
              if (widget.isCompleted == '1' &&
                  HomePage.homePageKey.currentState?.isAdminFlag() == true)
                SizedBox(
                  width: 40,
                  height: 40,
                  child: Tooltip(
                    message: "Move back to Running",
                    child: ElevatedButton(
                      onPressed: () => _inCompleteProcessBatch(batchDetails),
                      style: ElevatedButton.styleFrom(  
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.redAccent,
                        shape: const CircleBorder(
                          side: BorderSide(color: Colors.black, width: 0.5),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      child: const Icon(
                        Icons.undo_rounded,
                      ),
                    ),
                  ),
                ),
            ],
          );

        },
      ),
    ];
  }

  void _startProcessDetail(DcDetail dc, String  LoadedDateTime) async {
    try {

  if (dc.isStarted=="0" && (selectedMachine == null || selectedMachine!.isEmpty)) {
       if (ModalRoute.of(context)?.isCurrent ?? true) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
         title: const Text("Process Start Error"),
         content: Text(
          'Please select a machine before starting the process'),
         actions: [
           TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text("OK"),
           ),
         ],
          );
        },
      );
       }
       return;
     }

      final selectedStatus = _selectedStatusMap[dc.rowId] ?? getStatus(dc);

      await ApiService.startProcess(
        dc.JobHeaderId,
        dc.markNoId,
        selectedStatus,
        dc.isStarted,
        dc.isCompleted,
        widget.processId,
        widget.username,
        dc.rowId,
        dc.process == "PROCESS" ?  dc.machineId : (dc.process != "PROCESS" && dc.isStarted == "0" ) ? selectedMachine ?? '' : ( dc.machineId),
        dc.process == "PROCESS" ?  dc.machineId : (dc.process != "PROCESS" && dc.isStarted == "0" ) ? selectedMachineName ?? '' :  ( dc.machine),
       LoadedDateTime
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
          Text('Process for Mark No ${dc.markNo} ${dc.isStarted == "0" ? "started" : "completed"} successfully!'),
          duration: const Duration(seconds: 3),
        ),
      );

      setState(() {
        fetchMachines();

        futureDcDetails = ApiService.getDcDetails(
            widget.processId,
            widget.isStarted,
            widget.isCompleted,
            widget.isAdmin,
            widget.userId);
        _selectedStatusMap.clear();
        HomePage.homePageKey.currentState?.refreshTasks();
    checkedMBN = {};
                                                        checkedMarkNo = {};
              selectedCount =0;
              isShowSelected = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e for Mark No (${dc.markNo})')),
      );
      print(e);
    }
  }

  void _startProcessBatch(List<DcDetail> batchDetails, String LoadedDateTime) async {
    try {

    // if (selectedMachine == null || selectedMachine!.isEmpty) {
    //    if (ModalRoute.of(context)?.isCurrent ?? true) {
    //   showDialog(
    //     context: context,
    //     builder: (BuildContext context) {
    //       return AlertDialog(
    //      title: const Text("Process Start Error"),
    //      content: Text(
    //       'Please select a machine before starting the process'),
    //      actions: [
    //        TextButton(
    //       onPressed: () {
    //         Navigator.of(context).pop();
    //       },
    //       child: const Text("OK"),
    //        ),
    //      ],
    //       );
    //     },
    //   );
    //    }
    //    return;
    //  }


      for (var dc in batchDetails) {
        final selectedStatus = _selectedStatusMap[dc.rowId] ?? getStatus(dc);
        await ApiService.startProcess(
            dc.JobHeaderId,
            dc.markNoId,
            selectedStatus,
            dc.isStarted,
            dc.isCompleted,
            widget.processId,
            widget.username,
            dc.rowId,
            dc.machineId,
            dc.machine,
            LoadedDateTime
            );
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'All processes for batch ${batchDetails.first.batchCardNo} ${batchDetails[0].isStarted == "0" ? "started" : "completed"} successfully!'),
          duration: const Duration(seconds: 3),
        ),
      );

      setState(() {
        fetchMachines();
        futureDcDetails = ApiService.getDcDetails(
            widget.processId,
            widget.isStarted,
            widget.isCompleted,
            widget.isAdmin,
            widget.userId);
        _selectedStatusMap.clear();
        HomePage.homePageKey?.currentState?.refreshTasks();
            checkedMBN = {};
            checkedMarkNo = {};
              selectedCount =0;
              isShowSelected = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to start batch process: $e')),
      );
      print(e);
    }
  }

  void _unstartProcessDetail(DcDetail dc) async {
    try {
      final selectedStatus = _selectedStatusMap[dc.rowId] ?? getStatus(dc);

      await ApiService.unstartProcess(
        dc.JobHeaderId,
        dc.markNoId,
        selectedStatus,
        dc.isStarted,
        widget.processId,
        dc.rowId,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Process for Mark No ${dc.markNo} unstarted successfully!'),
          duration: const Duration(seconds: 3),
        ),
      );

      setState(() {
        futureDcDetails = ApiService.getDcDetails(
            widget.processId,
            widget.isStarted,
            widget.isCompleted,
            widget.isAdmin,
            widget.userId);
        _selectedStatusMap.clear();
        HomePage.homePageKey.currentState?.refreshTasks();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to unstart process: $e')),
      );
      print(e);
    }
  }

  void _unstartProcessBatch(List<DcDetail> batchDetails) async {
    try {
      for (var dc in batchDetails) {
        final selectedStatus = _selectedStatusMap[dc.rowId] ?? getStatus(dc);
        await ApiService.unstartProcess(dc.JobHeaderId, dc.markNoId,
            selectedStatus, dc.isStarted, widget.processId, dc.rowId);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'All processes for batch ${batchDetails[0].batchCardNo} unstarted successfully!'),
          duration: const Duration(seconds: 3),
        ),
      );

      setState(() {
        futureDcDetails = ApiService.getDcDetails(
            widget.processId,
            widget.isStarted,
            widget.isCompleted,
            widget.isAdmin,
            widget.userId);
        _selectedStatusMap.clear();
        HomePage.homePageKey.currentState?.refreshTasks();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to unstart batch process: $e')),
      );
      print(e);
    }
  }

  void _inCompleteProcessBatch(List<DcDetail> batchDetails) async {
    try {
      for (var dc in batchDetails) {
        final selectedStatus = _selectedStatusMap[dc.rowId] ?? getStatus(dc);
        await ApiService.incompleteProcess(
            dc.JobHeaderId,
            dc.markNoId,
            selectedStatus,
            dc.isStarted,
            dc.isCompleted,
            widget.processId,
            widget.username,
            dc.rowId);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'All processes for batch ${batchDetails[0].batchCardNo} incompleted successfully!'),
          duration: const Duration(seconds: 3),
        ),
      );

      setState(() {
        futureDcDetails = ApiService.getDcDetails(
            widget.processId,
            widget.isStarted,
            widget.isCompleted,
            widget.isAdmin,
            widget.userId);
        _selectedStatusMap.clear();
        HomePage.homePageKey.currentState?.refreshTasks();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to unstart batch process: $e')),
      );
      print(e);
    }
  }

  void _inCompleteProcess(DcDetail dc) async {
    try {
      final selectedStatus = _selectedStatusMap[dc.rowId] ?? getStatus(dc);
      await ApiService.incompleteProcess(
          dc.JobHeaderId,
          dc.markNoId,
          selectedStatus,
          dc.isStarted,
          dc.isCompleted,
          widget.processId,
          widget.username,
          dc.rowId);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Process for Mark No ${dc.markNo} incompleted successfully!'),
          duration: const Duration(seconds: 3),
        ),
      );

      setState(() {
        futureDcDetails = ApiService.getDcDetails(
            widget.processId,
            widget.isStarted,
            widget.isCompleted,
            widget.isAdmin,
            widget.userId);
        _selectedStatusMap.clear();
        HomePage.homePageKey.currentState?.refreshTasks();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e')),
      );  
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {

    return FutureBuilder<List<DcDetail>>(
      future: futureDcDetails,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}"));
        } else if ((!snapshot.hasData || snapshot.data!.isEmpty) && isShowSelected== false) {
          return const Center(
              child: Text("No Mark No. details found for this process."));
        }

        final details = snapshot.data!;
        final groupedData = groupByBatch(details);
        final groupedDataMachineWise = groupByMachine(details);
// groupedData.forEach((batchKey, batchDetails) {
//   // for (var dc in batchDetails) {
//   //   checkedMarkNo.putIfAbsent(dc.markNo, () => false);
//   // }
// });

        // final filteredKeys = groupedData.keys.where((batchKey) {
        //  final batchDetails = groupedData[batchKey]!;
        //  final searchTextLower = _searchText.toLowerCase();
        //  if (batchKey.toLowerCase().contains(searchTextLower)) {
        //   return true;
        //  }
        //  return batchDetails.any((dc) => dc.markNo.toLowerCase().contains(searchTextLower));
        //  }).toList();

        Map<String, List<DcDetail>> filteredData = {};
        final statuses = ["Partial", "Full"];
        groupedData.forEach((batchKey, batchDetails) {
          final searchTextLower = _searchText.toLowerCase();
          final hasBatchCardNo = batchKey.isNotEmpty;

            for (var dc in batchDetails) {
    checkedMarkNo.putIfAbsent(dc, () => false);
  }

          if (hasBatchCardNo) {
            if (batchKey.toLowerCase().contains(searchTextLower) ||
                batchDetails.any((dc) =>
                    dc.markNo.toLowerCase().contains(searchTextLower))) {
              filteredData[batchKey] = batchDetails;
            }
          } else {
            final matchedDetails = batchDetails
                .where(
                    (dc) => dc.markNo.toLowerCase().contains(searchTextLower))
                .toList();

            if (matchedDetails.isNotEmpty) {
              filteredData[batchKey] = matchedDetails;
            }
          }
        });

Map<String, List<DcDetail>> filteredDataMachineWise = {};

groupedDataMachineWise.forEach((batchKey, batchDetails) {
  final searchTextLower = _searchText.toLowerCase();
  final hasBatchCardNo = batchKey.isNotEmpty;


  if (hasBatchCardNo) {
    if (batchKey.toLowerCase().contains(searchTextLower) ||
        batchDetails.any((dc) =>
            dc.markNo.toLowerCase().contains(searchTextLower))) {

      filteredDataMachineWise[batchKey] = List.from(batchDetails); 
    }
  } else {
    final matchedDetails = batchDetails
        .where((dc) => dc.markNo.toLowerCase().contains(searchTextLower))
        .toList();

    if (matchedDetails.isNotEmpty) {
      filteredDataMachineWise[batchKey] = matchedDetails;
    }
  }
});

if(widget.isStarted != "0" && widget.process != "PROCESS")
filteredData = filteredDataMachineWise;


        if (filteredData.isEmpty && _searchText.isNotEmpty) {
          return Column(
            children: [
              // Padding(
              //   padding: const EdgeInsets.all(12.0),
              //   child: DropdownButtonFormField<String>(
              //   items: ['Steam Boiler', 'Oil Boiler', 'Balloon Padding', 'IR Machine']
              //     .map((String value) {
              //     return DropdownMenuItem<String>(
              //     value: value,
              //     child: Text(value),
              //     );
              //   }).toList(),
              //   onChanged: (String? newValue) {
              //     // Handle the selected value
              //   },
              //   decoration: InputDecoration(
              //     labelText: 'Select Machine',
              //     border: OutlineInputBorder(
              //     borderRadius: BorderRadius.circular(20),
              //     ),
              //   ),
              //   ),
              //   ),
                Padding(
                padding: const EdgeInsets.all(12.0),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: 'Search MBN No or Mark No',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: const BorderSide(color: Colors.grey),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: const BorderSide(color: Colors.blue, width: 2),
                    ),
                  ),
                ),
                ),
              const Expanded(
                child: Center(
                  child: Text("No matching Mark Nos / MBN found."),
                ),
              ),
            ],
          );
        }


        return Column(
          children: [ 
         if (widget.isStarted == '0')
  Padding(
    padding: const EdgeInsets.only(left:12.0),
    child: Row(
       mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if(widget.process.toUpperCase() != "PROCESS")
        Expanded(
          child: DropdownButtonFormField<String>(
            initialValue: null,
            items: machines
                .map((m) => DropdownMenuItem(
                      value: m['MachineId'] as String, 
                      child: Text(m['MachineName'] as String), 
                    ))
                .toList(),
            onChanged: (v) {selectedMachine = v; selectedMachineName = machines.firstWhere((m) => m['MachineId'] == v)['MachineName'] as String;},
            decoration: InputDecoration(
              labelText: 'Select Machine',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ),
                    Padding(
                      
                      padding: const EdgeInsets.only(left: 4.0),
                      child: SizedBox(
                        width: 40,
                        height: 40,
                        child: Tooltip(
                          message: "Show Selected Mark Nos",
                          child:
ElevatedButton(
  onPressed: () {
    final selectedMarkNos = [];
    final selectedBatchCards = [];

    checkedMarkNo.forEach((mno, isChecked) {
      if (isChecked) selectedMarkNos.add(mno);
    });

    checkedMBN.forEach((mbn, MbnWithStatus) {
      if (MbnWithStatus[1]) selectedBatchCards.addAll(MbnWithStatus[0]);
    });

    setState(() {
                                                   
      selectedCount = selectedMarkNos.length + selectedBatchCards.length;
      isShowSelected = !isShowSelected;

      if (isShowSelected) {
       
         selectedDetails = [
          ...selectedMarkNos.map((markNo) {
            if (markNo is DcDetail) {
              return markNo;
            } else {
              return null;
            }
          }).whereType<DcDetail>(),
          ...selectedBatchCards.whereType<DcDetail>()
        ];

        futureDcDetails = Future.value(selectedDetails);
      } else {

        final uniqueDetails = {
          ...checkedMarkNo.keys,
          ...checkedMBN.keys.expand((key) => checkedMBN[key]?[0] ?? []),
        };

        futureDcDetails = Future.value(uniqueDetails.toList().cast<DcDetail>());
      }

    });
  },
  style: ElevatedButton.styleFrom(
    foregroundColor: isShowSelected ? Colors.white : Colors.black,
    backgroundColor: isShowSelected ? Colors.green : Colors.white,
    shape: const CircleBorder(
      side: BorderSide(color: Colors.black, width: 0.5),
    ),
    padding: EdgeInsets.zero,
  ),
  child: Stack(
    clipBehavior: Clip.none,
    children: [
      const Icon(Icons.checklist),

      //  
        Positioned(
          right: -16,
          top: -20,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
            ),
            constraints: const BoxConstraints(
              minWidth: 20,
              minHeight: 20,
            ),
            child: Text(
              "$selectedCount",
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
    ],
  ),
),

                        ),
                      ),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(left: 8.0),
                      child: SizedBox(
                        width: 40,
                        height: 40,
                        child: Tooltip(
                          message: widget.isStarted == "0"
                              ? "Start Process"
                              : "Complete Process",
                          child: ElevatedButton(
                            onPressed: () => {
                              if ( checkedMarkNo.values
                                      .where((isChecked) => isChecked)
                                      .isEmpty &&
                                  checkedMBN.values
                                      .where(
                                          (LdcWithStatus) => LdcWithStatus[1])
                                      .isEmpty)
                                {
                                  showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        title:
                                            const Text("Process Start Error"),
                                        content: const Text(
                                            "Please select at least one Mark No to start the process."),
                                        actions: [
                                          TextButton(
                                            onPressed: () {
                                              Navigator.of(context).pop();
                                            },
                                            child: const Text("OK"),
                                          ),
                                        ],
                                      );
                                    },
                                  )
                                }
                              else
                                {
                               currentTime = DateTime.now().toString(),
                           
                                  checkedMarkNo.forEach((dc, isChecked) {
                                    if (isChecked) _startProcessDetail(dc, currentTime);
                                  }),
                                  checkedMBN.forEach((Ldc, LdcWithStatus) {
                                    if (LdcWithStatus[1])
                                      _startProcessBatch(LdcWithStatus[0], currentTime);
                                  })
                                }
                            },
                            style: ElevatedButton.styleFrom(
                              foregroundColor: widget.isStarted == "0"
                                  ? Colors.black
                                  : Colors.white,
                              backgroundColor: widget.isStarted == "0"
                                  ? Colors.blue.shade100
                                  : Colors.green,
                              shape: const CircleBorder(
                                side:
                                    BorderSide(color: Colors.black, width: 0.5),
                              ),
                              padding: EdgeInsets.zero,
                            ),
                            child:
                                //button//Text(widget.isStarted == '0' ? "Start" : "Complete"),
                                //button//const SizedBox(width: 7),
                                widget.isStarted == '0'
                                    ? const Icon(
                                        Icons.rocket_launch,
                                      )
                                    : const Icon(
                                        Icons.check,
                                      ),
                          ),
                        ),
                      ),
                    ),
      ],
    ),
  ),

            Padding(
              padding: const EdgeInsets.all(12.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  labelText: 'Search MBN No or Mark No',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(color: Colors.grey.shade400),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(color: Colors.blue, width: 2),
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: filteredData.length,
                itemBuilder: (context, index) {
                  //  final batchKey = filteredData[index];
                  //  final batchDetails = groupedData[batchKey]!;
                  final batchKey = filteredData.keys.elementAt(index);
                  final batchDetails = filteredData[batchKey]!;
                  final batch = batchDetails.first;
                  final totalInward = batchDetails.fold<double>(
                      0, (sum, dc) => sum + dc.inwardWt);

                  return Card(
                    margin: const EdgeInsets.symmetric(
                        vertical: 8.0, horizontal: 1.0),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    elevation: 6,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (batch.batchCardNo != "" || batch.isStarted != "0") ...[
                            LayoutBuilder(
                              builder: (context, constraints) {
                                bool isMobile = constraints.maxWidth < 600;

                                if (isMobile) {
                                  return Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      if(batch.batchCardNo != "" )
                                      Text(
                                        "MBN No: ${batch.batchCardNo} (${totalInward.toStringAsFixed(2)} Kgs)",
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                   (widget.isStarted == "0" && widget.process == "PROCESS")
    ? DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: batch.machineId,
          isDense: true,
          icon: const Icon(Icons.arrow_drop_down, size: 20),
          style: batch.batchCardNo == ""
              ? const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                )
              : const TextStyle(color: Colors.black),
          onChanged: (String? newValue) {
            if (newValue != null) {
              setState(() {
                for (var dc in batchDetails) {
                  dc.machineId = newValue;
                  dc.machine = machines
                          .firstWhere((m) => m['MachineId'] == newValue)['MachineName']
                      as String;
                }
              });
            }
          },
          items: machines
              .map<DropdownMenuItem<String>>(
                (Map<String, dynamic> machine) => DropdownMenuItem<String>(
                  value: machine['MachineId'],
                  child: Text(machine['MachineName']),
                ),
              )
              .toList(),
        ),
      )
    : Text(
        "Machine Name : ${batch.machine}",
        style: batch.batchCardNo == ""
            ? const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              )
            : const TextStyle(
                color: Colors.black,
              ),
      ),

                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.end,
                                        children: _buildButtons(batchDetails),
                                      ),
                                    ],
                                  );
                                } else {
                                    return Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  crossAxisAlignment: CrossAxisAlignment.center,
  children: [
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (batch.batchCardNo != "")
          Text(
            "MBN No: ${batch.batchCardNo} (${totalInward.toStringAsFixed(2)} Kgs)",
            style: const TextStyle(
                fontWeight: FontWeight.bold, fontSize: 16),
          ),
        const SizedBox(height: 4),
        
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Machine Name : ",
              style: batch.batchCardNo == ""
                  ? const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    )
                  : const TextStyle(color: Colors.black),
            ),
            
            if(widget.isStarted == "0" && widget.process == "PROCESS")
            DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: batch.machineId, 
                isDense: true, 
                icon: const Icon(Icons.arrow_drop_down, size: 20),
                style: batch.batchCardNo == ""
                  ? const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    )
                  : const TextStyle(color: Colors.black),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      batchDetails.forEach((dc) {
                        dc.machineId = newValue;
                        dc.machine = machines.firstWhere((m) => m['MachineId'] == newValue)['MachineName'] as String;
                      });
                    });
                  } 
                },
                items: machines.map<DropdownMenuItem<String>>((Map<String, dynamic> machine) {
                  return DropdownMenuItem<String>(
                    value: machine['MachineId'], 
                    child: Text(machine['MachineName']),
                  );
                }).toList(),
              ),
            )
            // const SizedBox( height: 24,
            //   child: VerticalDivider(
            //     color: Colors.grey,
            //     thickness: 1,
            //   ),
            // )
            else 
              Text(
                    "${batch.machine}",
                    style: batch.batchCardNo == ""
                        ? const TextStyle(
                            color: Colors.black,
                            fontWeight:
                                FontWeight.bold,
                            fontSize: 16,
                          )
                        : const TextStyle(
                            color: Colors.black,
                          ),
                  )
              ],
               ),
      ],
    ),
    Row(
      children: _buildButtons(batchDetails),
    )
  ],
);
                                }
                              },
                            ),
                          ],
                          const SizedBox(height: 12),
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: batchDetails.length,
                            itemBuilder: (context, markNoIndex) {
                              final dc = batchDetails[markNoIndex];
                              final initialStatus = getStatus(dc);
                              final progress =
                              (dc.outwardWt / dc.inwardWt).clamp(0.0, 1.0);
                              // final isLocked = initialStatus == "Full";
                              final isLocked = (dc.outwardWt == dc.inwardWt || dc.prevProcessIsPartial == "1");

                              if (!_selectedStatusMap
                                  .containsKey(dc.rowId)) {
                                _selectedStatusMap[dc.rowId] = initialStatus;
                              }

                              //_selectedStatusMap.putIfAbsent(dc.rowId, () => getStatus(dc));


                              return Container(
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      getStatusColor(initialStatus)
                                          .withOpacity(0.1),
                                      Colors.white
                                    ],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                      color: getStatusColor(initialStatus)
                                          .withOpacity(0.5)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                        children: [
                                          Flexible(
                                              child: GestureDetector(
                                                onLongPress: () async {
                                                  // 1. Fetch processes for the selected markNo
                                                  await fetchMarkWiseProcesses(
                                                      markNo: dc.markNo);

                                                  // 2. Extract the processes for this markNo
                                                  // final processes =markNoProcessMap[dc.markNo] ?? [];
                                                  final processes =
                                                      markNoProcessMap.entries
                                                          .firstWhere(
                                                            (entry) =>
                                                        entry.key
                                                            .split("-")
                                                            .first ==
                                                            dc.markNo,
                                                        orElse: () => MapEntry("",
                                                            <MarkNowiseProcess>[]),
                                                      )
                                                          .value;

                                                  // 3. Show the dialog
                                                  if (processes.isNotEmpty) {
                                                    showDialog(
                                                      context: context,
                                                      builder: (context) {
                                                        final screenWidth =
                                                            MediaQuery.of(context)
                                                                .size
                                                                .width;
                                                        final isMobile =
                                                            screenWidth < 600;

                                                        return AlertDialog(
                                                          title: isMobile
                                                              ? Center(
                                                              child: Text("Mark No - ${dc.markNo}\nParty - ${markNoProcessMap.values.first.first.party}\nPDC No - ${markNoProcessMap.values.first.first.partyDCNo}\nInw Wt - ${markNoProcessMap.values.first.first.inwWt}\nColour - ${markNoProcessMap.values.first.first.clothColour}" )) // centered on mobile
                                                              : Text(
                                                              "Mark No - ${dc.markNo}     Party - ${markNoProcessMap.values.first.first.party}     PDC No - ${markNoProcessMap.values.first.first.partyDCNo}     Inw Wt - ${markNoProcessMap.values.first.first.inwWt}     Colour - ${markNoProcessMap.values.first.first.clothColour}" ), // default on desktop
                                                          content: SizedBox(
                                                            width: double.maxFinite,
                                                            height:
                                                            MediaQuery.of(context)
                                                                .size
                                                                .height * (isMobile ? 0.7 : 0.135)
                                                            ,
                                                            child:
                                                            HorizontalProcessView(
                                                                processes:
                                                                processes),
                                                          ),
                                                          actions: [
                                                            TextButton(
                                                              onPressed: () =>
                                                                  Navigator.of(
                                                                      context)
                                                                      .pop(),
                                                              child:
                                                              const Text("Close"),
                                                            ),
                                                          ],
                                                        );
                                                      },
                                                    );
                                                  } else {
                                                    // Optional: show a message if no processes found
                                                    ScaffoldMessenger.of(context)
                                                        .showSnackBar(
                                                      SnackBar(
                                                          content: Text(
                                                              "No processes found for ${dc.markNo}")),
                                                    );
                                                  }
                                                },
                                                child: RichText(
                                                  text: TextSpan(
                                                    style: const TextStyle(
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.bold,
                                                      color: Colors.black,
                                                    ),
                                                    children: [
                                                      TextSpan(text: "Mark No - ${dc.markNo} "),
                                                      WidgetSpan(
                                                        alignment: PlaceholderAlignment.middle, // aligns with text baseline
                                                        child: IconButton(
                                                          padding: EdgeInsets.zero,
                                                          constraints: const BoxConstraints(),
                                                          icon: const Icon(Icons.search_sharp, size: 20, color: Colors.black),
                                                          onPressed: () async {
                                                            await fetchMarkWiseProcesses(markNo: dc.markNo);

                                                            final processes = markNoProcessMap.entries
                                                                .firstWhere(
                                                                  (entry) => entry.key.split("-").first == dc.markNo,
                                                              orElse: () => MapEntry("", <MarkNowiseProcess>[]),
                                                            )
                                                                .value;

                                                            if (processes.isNotEmpty) {
                                                              showDialog(
                                                                context: context,
                                                                builder: (context) {
                                                                  final screenWidth = MediaQuery.of(context).size.width;
                                                                  final isMobile = screenWidth < 600;

                                                                  return AlertDialog(
                                                                    title: isMobile
                                                                        ? Center(child: Text("Mark No - ${dc.markNo}\nParty - ${markNoProcessMap.values.first.first.party}\nPDC No - ${markNoProcessMap.values.first.first.partyDCNo}\nInw Wt - ${markNoProcessMap.values.first.first.inwWt}\nCloth Colour - ${markNoProcessMap.values.first.first.clothColour}" ))
                                                                        : Text("Mark No - ${dc.markNo}     Party - ${markNoProcessMap.values.first.first.party}     PDC No - ${markNoProcessMap.values.first.first.partyDCNo}     Inw Wt - ${markNoProcessMap.values.first.first.inwWt}     Cloth Colour - ${markNoProcessMap.values.first.first.clothColour}") ,
                                                                    content: SizedBox(
                                                                      width: double.maxFinite,
                                                                      height: MediaQuery.of(context).size.height *
                                                                          (isMobile ? 0.7 : 0.135),
                                                                      child: HorizontalProcessView(processes: processes),
                                                                    ),
                                                                    actions: [
                                                                      TextButton(
                                                                        onPressed: () => Navigator.of(context).pop(),
                                                                        child: const Text("Close"),
                                                                      ),
                                                                    ],
                                                                  );
                                                                },
                                                              );
                                                            } else {
                                                              ScaffoldMessenger.of(context).showSnackBar(
                                                                SnackBar(content: Text("No processes found for ${dc.markNo}")),
                                                              );
                                                            }
                                                          },
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),



                                              )),

                                          if (isLocked)
                                            Chip(
                                              label:  Text(initialStatus,
                                                  style: TextStyle(
                                                      color: Colors.white)),
                                              backgroundColor:
                                              getStatusColor(initialStatus),
                                            )
                                          else

                                            DropdownButton<String>(
                                              value: _selectedStatusMap[dc.rowId],
                                              items: statuses.map((String status) {
                                                return DropdownMenuItem<String>(
                                                  value: status,
                                                  child: Chip(
                                                    label: Text(
                                                      status,
                                                      style: const TextStyle(color: Colors.white),
                                                    ),
                                                    backgroundColor: getStatusColor(status),
                                                    padding: const EdgeInsets.symmetric(horizontal: 8),
                                                  ),
                                                );
                                              }).toList(),

                                              selectedItemBuilder: (BuildContext context) {
                                                return statuses.map((String status) {
                                                  final chip = Chip(
                                                    label: Text(
                                                      status,
                                                      style: const TextStyle(color: Colors.white),
                                                    ),
                                                    backgroundColor: getStatusColor(status),
                                                    padding: const EdgeInsets.symmetric(horizontal: 8),
                                                  );

                                                  if (widget.isStarted != "0") return chip;

                                                  return Align(
                                                    alignment: Alignment.centerRight, // 👈 force flush to the edge
                                                    child: Row(
                                                      mainAxisSize: MainAxisSize.min, // 👈 shrink-wrap to chip + caret
                                                      children: [
                                                        chip,
                                                        const Icon(Icons.arrow_drop_down,
                                                            size: 24, color: Colors.black),
                                                      ],
                                                    ),
                                                  );
                                                }).toList();
                                              },

                                              icon: const SizedBox.shrink(),
                                              underline: const SizedBox(),
                                              isDense: false,
                                              isExpanded: false,

                                              onChanged: widget.isStarted != "0"
                                                  ? null
                                                  : (String? newValue) {
                                                if (newValue != null) {
                                                  setState(() {
                                                    _selectedStatusMap[dc.rowId] = newValue;
                                                  });
                                                }
                                              },
                                            )



                                        ]),
                                    const SizedBox(height: 4),
                                    if (batch.batchCardNo != "") ...[
                                      dc.isStarted!="0" ? Text("Machine: ${dc.machine}") : SizedBox.shrink(),
                                      Text("PPCT: ${dc.previousProcessCompletedTime}"),
                                      Text('${dc.isStarted == "0" && dc.isCompleted == "0" ? "Duration" : (dc.isStarted == "1" && dc.isCompleted == "0" ? "Start Duration" : "Process Duration")} : ${dc.duration ?? "-"}'),
                                      Text(
                                          "Weight: ${dc.outwardWt}/${dc.inwardWt} Kgs"),
                                      Text("Party: ${dc.party}"),
                                      Text("Party DCNo: ${dc.partyDCNo}"),
                                      Text("Color: ${dc.Color}")
                                    ],
                                    if (batch.batchCardNo == "") ...[
                                      Row(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          // Left side: texts
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                              children: [
                                                dc.isStarted!="0" ? Text("Machine: ${dc.machine}") : SizedBox.shrink(),
                                                Text("PPCT: ${dc.previousProcessCompletedTime}"),
                                                Text('${dc.isStarted == "0" && dc.isCompleted == "0" ? "Duration" : (dc.isStarted == "1" && dc.isCompleted == "0" ? "Start Duration" : "Process Duration")} : ${dc.duration ?? "-"}'),
                                                Text("Party: ${dc.party}"),
                                                Text("Party DCNo: ${dc.partyDCNo}"),
                                                Text("Color: ${dc.Color}"),
                                              ],
                                            ),
                                          ),

                                          // Right side: buttons
                                          Row(
                                            children: [

                                              if (widget.isStarted == '1' &&
                                                  HomePage.homePageKey
                                                      .currentState
                                                      ?.isAdminFlag() ==
                                                      true) ...[
                                                SizedBox(
                                                  width: 40,
                                                  height: 40,
                                                  child: ElevatedButton(
                                                    onPressed: () =>
                                                        _unstartProcessDetail(
                                                            dc),
                                                    style: ElevatedButton
                                                        .styleFrom(
                                                      foregroundColor:
                                                      Colors.white,
                                                      backgroundColor:
                                                      Colors.redAccent,
                                                      shape: CircleBorder(
                                                        side: BorderSide(
                                                            color: Colors.black,
                                                            width: 0.5),
                                                      ),
                                                      padding: EdgeInsets.zero,
                                                    ),
                                                    child: const Icon(
                                                      //button//Text(""),
                                                      //button//SizedBox(width: 4),
                                                        Icons
                                                            .u_turn_left_rounded,
                                                        color: Colors.white,
                                                        size: 16),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                              ],
                                              if (widget.isStarted == '0')
                                                SizedBox(
                                                  width: 40,
                                                  height: 40,
                                                  child: Tooltip(
                                                    message: widget.isStarted ==
                                                        "0"
                                                        ? "Select for Start Process"
                                                        : "Complete Process",
                                                    child: 
                                                      //button//Text(widget.isStarted == '0' ? "Start" : "Complete"),
                                                      //button//const SizedBox(width: 7),
                                                      widget.isStarted == '0'
                                                      //     ? const Icon(
                                                      //   Icons.rocket_launch,
                                                      // )
                                                      ? Checkbox(value: checkedMarkNo[dc], onChanged: (val){
                                                     
                                                      setState(() {
                                                        
                                                         checkedMarkNo[dc] = val!;
                                                       final selectedMarkNos = [];
                                                            final selectedBatchCards = [];
                                                            checkedMarkNo.forEach((mno, isChecked) {
                                                              if (isChecked) selectedMarkNos.add(mno);
                                                            });

                                                            checkedMBN.forEach((mbn, MbnWithStatus) {
                                                              if (MbnWithStatus[1]) selectedBatchCards.addAll(MbnWithStatus[0]);
                                                            });
                                                              selectedCount = selectedMarkNos.length + selectedBatchCards.length;
                                                       });
                                                        })
                                                          : ElevatedButton(
                                                      onPressed: () =>
                                                          _startProcessDetail(dc, DateTime.now().toString()),  
                                                      style: ElevatedButton
                                                          .styleFrom(
                                                        foregroundColor:
                                                        widget.isStarted ==
                                                            "0"
                                                            ? Colors.black
                                                            : Colors.white,
                                                        backgroundColor: widget
                                                            .isStarted ==
                                                            "0"
                                                            ?  Colors.blue.shade100
                                                            : Colors.green,
                                                        shape: const CircleBorder(
                                                          side: BorderSide(
                                                              color: Colors.black,
                                                              width: 0.5),
                                                        ),
                                                        padding: EdgeInsets.zero,
                                                      ),
                                                      child:const Icon(
                                                        Icons.check,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              if (widget.isCompleted == '1' &&
                                                  HomePage.homePageKey
                                                      .currentState
                                                      ?.isAdminFlag() ==
                                                      true)
                                                SizedBox(
                                                  width: 40,
                                                  height: 40,
                                                  child: ElevatedButton(
                                                    onPressed: () =>
                                                        _inCompleteProcess(dc),
                                                    style: ElevatedButton
                                                        .styleFrom(
                                                      foregroundColor:
                                                      Colors.white,
                                                      backgroundColor:
                                                      Colors.redAccent,
                                                      shape: const CircleBorder(
                                                        side: BorderSide(
                                                            color: Colors.black,
                                                            width: 0.5),
                                                      ),
                                                      padding: EdgeInsets.zero,
                                                    ),
                                                    child:
                                                    //button//Text(widget.isStarted == '0' ? "Start" : "Complete"),
                                                    //button//const SizedBox(width: 7),

                                                    const Icon(
                                                      Icons.undo_rounded,
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                    const SizedBox(height: 8),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(5),
                                      child: LinearProgressIndicator(
                                        value: progress,
                                        backgroundColor: Colors.grey.shade300,
                                        color: getStatusColor(initialStatus),
                                        minHeight: 6,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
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
    final screenWidth = MediaQuery.of(context).size.width;

    // breakpoint: <600px = mobile, >=600px = desktop/tablet
    final isMobile = screenWidth < 600;

    if (isMobile) {
      // ✅ Mobile View (Vertical with downward arrows)
      return ListView.builder(
        shrinkWrap: true,
        scrollDirection: Axis.vertical,
        itemCount: processes.length,
        itemBuilder: (context, index) {
          final step = processes[index];
          final (color, icon) = _mapStatus(step.Statuscode);

          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: color, size: 30),
                    const SizedBox(height: 4),
                    Text(step.processName,
                        style: const TextStyle(fontSize: 12),
                        textAlign: TextAlign.center),
                    const SizedBox(height: 4),
                    Text(step.Status,
                        style: TextStyle(fontSize: 10, color: color),
                        textAlign: TextAlign.center),
                  ],
                ),
              ),
              if (index != processes.length - 1)
                Transform.rotate(
                  angle: math.pi / 2, // rotate right arrow to point down
                  child: const Icon(Icons.arrow_forward_ios,
                      size: 16, color: Colors.grey),
                ),
            ],
          );
        },
      );
    } else {
      // ✅ Desktop View (Horizontal with forward arrows)
      return SizedBox(
        height: 120,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: processes.length,
          itemBuilder: (context, index) {
            final step = processes[index];
            final (color, icon) = _mapStatus(step.Statuscode);

            return Row(
              children: [
                Container(
                  width: 80,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, color: color, size: 30),
                      const SizedBox(height: 4),
                      Text(step.processName,
                          style: const TextStyle(fontSize: 12),
                          textAlign: TextAlign.center),
                      const SizedBox(height: 4),
                      Text(step.Status,
                          style: TextStyle(fontSize: 10, color: color),
                          textAlign: TextAlign.center),
                    ],
                  ),
                ),
                if (index != processes.length - 1)
                  const Icon(Icons.arrow_forward_ios,
                      size: 16, color: Colors.grey),
              ],
            );
          },
        ),
      );
    }
  }

  /// helper: map status code to color & icon
  (Color, IconData) _mapStatus(String code) {
    switch (code) {
      case "0":
        return (Colors.grey, Icons.access_time);
      case "1":
        return (Colors.green, Icons.incomplete_circle_rounded);
      case "2":
        return (Colors.blue, Icons.account_balance_wallet_outlined);
      case "3":
        return (Colors.deepPurpleAccent, Icons.play_circle);
      case "4":
        return (Colors.blue, Icons.check_circle);
      case "5":
        return (Colors.green, Icons.check_circle);
      default:
        return (Colors.red, Icons.ad_units);
    }
  }
}

