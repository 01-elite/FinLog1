import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'main_screen.dart';

class PinLockScreen extends StatefulWidget {
  final bool isSettingPin;
  final bool requireOnly; 
  final Widget? nextScreen;

  const PinLockScreen({
    super.key, 
    this.isSettingPin = false,
    this.requireOnly = false,
    this.nextScreen,
  });

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  final String _correctPin = "1234";
  final TextEditingController _pinController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Changed to White
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 80),
            // "PornHub Style" Logo
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Fin',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD60A),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Log',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -1,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Enter Secure PIN',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            // Classic Clean Dots
            Pinput(
              controller: _pinController,
              length: 4,
              obscureText: true,
              obscuringCharacter: '●',
              autofocus: true,
              useNativeKeyboard: false,
              defaultPinTheme: PinTheme(
                width: 60,
                height: 60,
                textStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              focusedPinTheme: PinTheme(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFFFD60A), width: 2),
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onCompleted: (pin) {
                if (pin == _correctPin) {
                  if (widget.requireOnly) {
                    if (widget.nextScreen != null) {
                      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => widget.nextScreen!));
                    } else {
                      Navigator.of(context).pop(true);
                    }
                  } else {
                    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const MainScreen()));
                  }
                } else {
                  _pinController.clear();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Incorrect PIN'), backgroundColor: Colors.redAccent),
                  );
                }
              },
            ),
            const Spacer(),
            _buildNumPad(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildNumPad() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [_numButton('1'), _numButton('2'), _numButton('3')],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [_numButton('4'), _numButton('5'), _numButton('6')],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [_numButton('7'), _numButton('8'), _numButton('9')],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(width: 80), 
              _numButton('0'),
              _actionButton(Icons.backspace_outlined, () {
                if (_pinController.text.isNotEmpty) {
                  _pinController.text = _pinController.text.substring(0, _pinController.text.length - 1);
                }
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _numButton(String text) {
    return GestureDetector(
      onTap: () {
        if (_pinController.text.length < 4) {
          _pinController.text += text;
        }
      },
      child: Container(
        width: 80,
        height: 80,
        color: Colors.transparent,
        child: Center(
          child: Text(
            text,
            style: const TextStyle(color: Colors.black, fontSize: 30, fontWeight: FontWeight.w400),
          ),
        ),
      ),
    );
  }

  Widget _actionButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        height: 80,
        color: Colors.transparent,
        child: Center(
          child: Icon(icon, color: Colors.black, size: 28),
        ),
      ),
    );
  }
}
