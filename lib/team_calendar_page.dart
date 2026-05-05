import 'package:flutter/material.dart';

class LeaveEvent {
  final String type;
  final DateTime startDate;
  final DateTime endDate;

  LeaveEvent({
    required this.type,
    required this.startDate,
    required this.endDate,
  });
}

class Employee {
  final String name;
  final String initials;
  final List<LeaveEvent> leaves;

  Employee({
    required this.name,
    required this.initials,
    required this.leaves,
  });
}

class TeamCalendarPage extends StatefulWidget {
  const TeamCalendarPage({super.key});

  @override
  State<TeamCalendarPage> createState() => _TeamCalendarPageState();
}

class _TeamCalendarPageState extends State<TeamCalendarPage> {
  // Navigation State
  DateTime currentDate = DateTime.now();

  // Sizing constants for perfect alignment
  static const double rowHeight = 60.0;
  static const double cellWidth = 50.0;
  static const double leftPanelWidth = 140.0;
  
  // Design System Colors
  static const Color primaryColor = Color(0xFF112D4E);
  static const Color accentColor = Color(0xFF3F72AF);
  static final Color borderColor = Colors.grey.shade200;
  static final Color headerBorderColor = Colors.grey.shade400;

  late List<Employee> employees;

  @override
  void initState() {
    super.initState();
    _initializeMockData();
  }

  void _initializeMockData() {
    final now = DateTime.now();
    // Some leaves are in the current month, some might cross over or be in other months
    employees = [
      Employee(
        name: 'Alice Smith',
        initials: 'AS',
        leaves: [
          LeaveEvent(type: 'AL', startDate: DateTime(now.year, now.month, 2), endDate: DateTime(now.year, now.month, 4)),
          LeaveEvent(type: 'SL', startDate: DateTime(now.year, now.month, 15), endDate: DateTime(now.year, now.month, 15)),
        ],
      ),
      Employee(
        name: 'Bob Jones',
        initials: 'BJ',
        leaves: [
          LeaveEvent(type: 'AL', startDate: DateTime(now.year, now.month, 10), endDate: DateTime(now.year, now.month, 14)),
        ],
      ),
      Employee(
        name: 'Charlie Davis',
        initials: 'CD',
        leaves: [
          LeaveEvent(type: 'SL', startDate: DateTime(now.year, now.month, 5), endDate: DateTime(now.year, now.month, 6)),
          LeaveEvent(type: 'AL', startDate: DateTime(now.year, now.month, 28), endDate: DateTime(now.year, now.month + 1, 3)), // Crosses month boundary
        ],
      ),
      Employee(
        name: 'Diana Prince',
        initials: 'DP',
        leaves: [],
      ),
      Employee(
        name: 'Evan Wright',
        initials: 'EW',
        leaves: [
          LeaveEvent(type: 'AL', startDate: DateTime(now.year, now.month - 1, 25), endDate: DateTime(now.year, now.month, 2)), // Crosses from last month
        ],
      ),
      Employee(
        name: 'Fiona Gallagher',
        initials: 'FG',
        leaves: [
          LeaveEvent(type: 'AL', startDate: DateTime(now.year, now.month, 1), endDate: DateTime(now.year, now.month, 5)),
        ],
      ),
    ];
  }

  int get daysInMonth {
    // The 0th day of the next month is the last day of the current month
    return DateTime(currentDate.year, currentDate.month + 1, 0).day;
  }

  String getDayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }
  
  String getMonthName(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June', 
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }

  Color _getLeaveColor(String type) {
    switch (type.toUpperCase()) {
      case 'AL':
      case 'ANNUAL':
        return Colors.green;
      case 'SL':
      case 'SICK':
        return Colors.redAccent;
      case 'PL':
      case 'PERSONAL':
        return Colors.orange;
      default:
        return accentColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Team Leave Calendar',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Sticky Navigation Header
            _buildMonthNavigation(),
            
            // Calendar Body
            Expanded(
              child: SingleChildScrollView(
                // Master vertical scroll view
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left Panel (Frozen Column)
                    _buildFrozenColumn(),
                    
                    // Right Panel (Scrollable Timeline)
                    Expanded(
                      child: _buildScrollableTimeline(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthNavigation() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      decoration: const BoxDecoration(
        color: primaryColor,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Month/Year Dropdown Button
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () async {
                final DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: currentDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                  initialDatePickerMode: DatePickerMode.year,
                );
                if (picked != null) {
                  setState(() {
                    currentDate = DateTime(picked.year, picked.month, 1);
                  });
                }
              },
              borderRadius: BorderRadius.circular(24),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${getMonthName(currentDate.month)} ${currentDate.year}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // "Hari ini" Button
          ElevatedButton(
            onPressed: () {
              setState(() {
                currentDate = DateTime.now();
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: primaryColor,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'Hari ini',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFrozenColumn() {
    return Container(
      width: leftPanelWidth,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          right: BorderSide(color: headerBorderColor, width: 1),
        ),
      ),
      child: Column(
        children: [
          // Left Panel Header
          Container(
            height: rowHeight,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: primaryColor,
              border: Border(
                bottom: BorderSide(color: headerBorderColor),
              ),
            ),
            child: const Text(
              'Employees',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          // Employee List Rows
          ...employees.map((emp) {
            return Container(
              height: rowHeight,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: borderColor),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: accentColor.withOpacity(0.15),
                    child: Text(
                      emp.initials,
                      style: const TextStyle(
                        fontSize: 12,
                        color: primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      emp.name,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildScrollableTimeline() {
    final int currentDaysInMonth = daysInMonth;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Days Header Row
          Row(
            children: List.generate(currentDaysInMonth, (index) {
              final date = DateTime(currentDate.year, currentDate.month, index + 1);
              final dayName = getDayName(date.weekday);
              final isWeekend = date.weekday == 6 || date.weekday == 7;

              return Container(
                width: cellWidth,
                height: rowHeight,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isWeekend ? primaryColor.withOpacity(0.85) : primaryColor,
                  border: Border(
                    right: BorderSide(color: headerBorderColor),
                    bottom: BorderSide(color: headerBorderColor),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      dayName,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
          // Grid & Leave Blocks Rows
          ...employees.map((emp) {
            return SizedBox(
              height: rowHeight,
              child: Stack(
                children: [
                  // Background Grid Cells
                  Row(
                    children: List.generate(currentDaysInMonth, (index) {
                      final date = DateTime(currentDate.year, currentDate.month, index + 1);
                      final isWeekend = date.weekday == 6 || date.weekday == 7;

                      return Container(
                        width: cellWidth,
                        decoration: BoxDecoration(
                          color: isWeekend ? Colors.grey.shade50 : Colors.white,
                          border: Border(
                            right: BorderSide(color: borderColor),
                            bottom: BorderSide(color: borderColor),
                          ),
                        ),
                      );
                    }),
                  ),
                  // Render Leave Events Over Grid
                  ...emp.leaves.where((leave) {
                    // Filter events to only show those that overlap with the currently viewed month
                    final monthStart = DateTime(currentDate.year, currentDate.month, 1);
                    final monthEnd = DateTime(currentDate.year, currentDate.month + 1, 0);
                    // Standard overlap check: StartA <= EndB AND EndA >= StartB
                    return leave.startDate.isBefore(monthEnd.add(const Duration(days: 1))) && 
                           leave.endDate.isAfter(monthStart.subtract(const Duration(days: 1)));
                  }).map((leave) {
                    // Clamp start day to the current month if it starts earlier
                    int startDay = 1;
                    if (leave.startDate.year == currentDate.year && leave.startDate.month == currentDate.month) {
                      startDay = leave.startDate.day;
                    }
                    
                    // Clamp end day to the current month if it ends later
                    int endDay = currentDaysInMonth;
                    if (leave.endDate.year == currentDate.year && leave.endDate.month == currentDate.month) {
                      endDay = leave.endDate.day;
                    }

                    final double leftOffset = (startDay - 1) * cellWidth;
                    final double eventWidth = ((endDay - startDay) + 1) * cellWidth;
                    final Color leaveColor = _getLeaveColor(leave.type);
                    
                    return Positioned(
                      left: leftOffset,
                      top: 12, // Vertical padding
                      child: Container(
                        // Add slight horizontal margin so blocks don't touch visually
                        width: eventWidth - 4, 
                        height: rowHeight - 24,
                        margin: const EdgeInsets.only(left: 2),
                        decoration: BoxDecoration(
                          color: leaveColor,
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [
                            BoxShadow(
                              color: leaveColor.withOpacity(0.3),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          leave.type,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}