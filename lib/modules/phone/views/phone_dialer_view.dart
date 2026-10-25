import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';

import '../../../core/theme/cockpit_theme.dart';

/// Clean In-Vehicle Hands-Free Phone & Dialer Screen.
class PhoneDialerView extends StatefulWidget {
  const PhoneDialerView({super.key});

  @override
  State<PhoneDialerView> createState() => _PhoneDialerViewState();
}

class _PhoneDialerViewState extends State<PhoneDialerView> {
  String _enteredNumber = '';
  bool _isInCall = false;

  final List<Map<String, String>> _recentCalls = const [
    {'name': 'Sarah (Mobile)', 'time': '10:14 AM', 'type': 'incoming'},
    {'name': 'Office Main', 'time': 'Yesterday', 'type': 'outgoing'},
    {'name': 'Alex (Service Center)', 'time': 'Friday', 'type': 'missed'},
    {'name': 'Home', 'time': 'Thursday', 'type': 'incoming'},
  ];

  void _onKeyPressed(String key) {
    if (_enteredNumber.length < 15) {
      setState(() => _enteredNumber += key);
    }
  }

  void _onBackspace() {
    if (_enteredNumber.isNotEmpty) {
      setState(
        () => _enteredNumber = _enteredNumber.substring(
          0,
          _enteredNumber.length - 1,
        ),
      );
    }
  }

  void _startCall(String number) {
    if (number.isNotEmpty) {
      setState(() {
        _enteredNumber = number;
        _isInCall = true;
      });
    }
  }

  void _endCall() {
    setState(() {
      _isInCall = false;
      _enteredNumber = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          // ==========================================
          // 1. LEFT: Recent Calls List
          // ==========================================
          Expanded(
            flex: 4,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: App.isDark
                    ? CockpitTheme.darkCard
                    : CockpitTheme.lightCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: App.isDark
                      ? CockpitTheme.darkBorder
                      : CockpitTheme.lightBorder,
                  width: 1.2,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.history_rounded,
                        size: 20,
                        color: CockpitTheme.cyanGlow,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Recent Calls',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: App.isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: ListView.separated(
                      itemCount: _recentCalls.length,
                      separatorBuilder: (_, index) => const Divider(height: 12),
                      itemBuilder: (context, index) {
                        final call = _recentCalls[index];
                        final isMissed = call['type'] == 'missed';

                        return InkWell(
                          onTap: () => _startCall(call['name']!),
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 8,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  call['type'] == 'incoming'
                                      ? Icons.call_received_rounded
                                      : call['type'] == 'outgoing'
                                      ? Icons.call_made_rounded
                                      : Icons.call_missed_rounded,
                                  size: 18,
                                  color: isMissed
                                      ? CockpitTheme.alertRed
                                      : Colors.white54,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        call['name']!,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.bold,
                                          color: isMissed
                                              ? CockpitTheme.alertRed
                                              : (App.isDark
                                                    ? Colors.white
                                                    : Colors.black87),
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        call['time']!,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: App.isDark
                                              ? Colors.white38
                                              : Colors.black38,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.call_rounded,
                                  size: 18,
                                  color: CockpitTheme.statusGreen,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 16),

          // ==========================================
          // 2. RIGHT: Dial Keypad & Call Status
          // ==========================================
          Expanded(
            flex: 6,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: App.isDark
                    ? CockpitTheme.darkCard
                    : CockpitTheme.lightCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: App.isDark
                      ? CockpitTheme.darkBorder
                      : CockpitTheme.lightBorder,
                  width: 1.2,
                ),
              ),
              child: _isInCall ? _buildActiveCallView() : _buildKeypadView(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeypadView() {
    final keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['*', '0', '#'],
    ];

    return Column(
      children: [
        // Phone Number Input Display
        Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: App.isDark ? const Color(0xFF10141E) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _enteredNumber.isEmpty ? 'Enter Phone Number' : _enteredNumber,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  color: _enteredNumber.isEmpty ? Colors.white38 : Colors.white,
                ),
              ),
              if (_enteredNumber.isNotEmpty) ...[
                const SizedBox(width: 12),
                IconButton(
                  icon: const Icon(
                    Icons.backspace_outlined,
                    size: 20,
                    color: Colors.white54,
                  ),
                  onPressed: _onBackspace,
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Keypad Grid
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: keys.map((row) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: row.map((k) {
                  return InkWell(
                    onTap: () => _onKeyPressed(k),
                    borderRadius: BorderRadius.circular(28),
                    child: Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: App.isDark
                            ? const Color(0xFF1B2230)
                            : const Color(0xFFE2E7F0),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          k,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: App.isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 10),

        // Call Action Button
        InkWell(
          onTap: () => _startCall(_enteredNumber),
          borderRadius: BorderRadius.circular(32),
          child: Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: CockpitTheme.statusGreen,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black38,
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.call_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActiveCallView() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CircleAvatar(
          radius: 46,
          backgroundColor: CockpitTheme.cyanGlow,
          child: Icon(Icons.person_rounded, size: 48, color: Colors.black),
        ),
        const SizedBox(height: 16),
        Text(
          _enteredNumber,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 6),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bluetooth_audio_rounded,
              size: 16,
              color: CockpitTheme.statusGreen,
            ),
            SizedBox(width: 6),
            Text(
              'Call in progress (Hands-Free)',
              style: TextStyle(
                fontSize: 13,
                color: CockpitTheme.statusGreen,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 36),
        InkWell(
          onTap: _endCall,
          borderRadius: BorderRadius.circular(36),
          child: Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: CockpitTheme.alertRed,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black45,
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.call_end_rounded,
              color: Colors.white,
              size: 36,
            ),
          ),
        ),
      ],
    );
  }
}
