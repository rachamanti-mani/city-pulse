import 'dart:async';

import 'package:flutter/material.dart';

import '../../services/sos_service.dart';

class SOSButton extends StatefulWidget {
  const SOSButton({super.key});

  @override
  State<SOSButton> createState() => _SOSButtonState();
}

class _SOSButtonState extends State<SOSButton> {

  double progress = 0;

  Timer? timer;

  bool sending = false;

  void startHold() {

    progress = 0;

    timer?.cancel();

    timer = Timer.periodic(
      const Duration(milliseconds: 50),
          (t) async {

        setState(() {
          progress += 0.025;
        });

        if (progress >= 1) {

          t.cancel();

          setState(() {
            sending = true;
          });

          await SOSService.instance.sendSOS();

          if (!mounted) return;

          setState(() {
            sending = false;
            progress = 0;
          });

          showEmergencySheet();
        }
      },
    );
  }

  void cancelHold() {

    timer?.cancel();

    setState(() {
      progress = 0;
    });
  }

  void showEmergencySheet() {

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) {

        return const SizedBox(
          height: 420,
          child: Center(
            child: Text(
              "Emergency Hub\n(Next Step)",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    return GestureDetector(

      onLongPressStart: (_) => startHold(),

      onLongPressEnd: (_) => cancelHold(),

      child: Stack(
        alignment: Alignment.center,
        children: [

          SizedBox(
            width: 170,
            height: 170,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 8,
            ),
          ),

          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.red.withValues(alpha: .35),
                  blurRadius: 18,
                  spreadRadius: 6,
                ),
              ],
            ),

            child: sending
                ? const Center(
              child: CircularProgressIndicator(
                color: Colors.white,
              ),
            )
                : const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                Icon(
                  Icons.warning_rounded,
                  color: Colors.white,
                  size: 48,
                ),

                SizedBox(height: 10),

                Text(
                  "HOLD SOS",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}