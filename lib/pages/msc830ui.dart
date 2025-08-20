import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:msc_communication/chanels/SasSDK2.dart';

class MainPage extends StatelessWidget {
  // ValueNotifier para armazenar e atualizar os logs
  final ValueNotifier<String> _logNotifier = ValueNotifier<String>('');

  MainPage({super.key});

  @override
  Widget build(BuildContext context) {

    final SasSdkController controller = Get.put(SasSdkController());
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log Page'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Bem-vindo à Log Page!',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                onPressed: () async {
                  // Atualiza o log quando o botão é pressionado
                  _logNotifier.value = '${DateTime.now()} - Botão pressionado!';
                  //controller.connectToSocket("192.168.4.1", 11830);
                  controller.showWifiOptions();
                },
                child: const Text('Pressione aqui'),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Logs:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: ValueListenableBuilder<String>(
                  valueListenable: _logNotifier,
                  builder: (context, log, child) {
                    return SingleChildScrollView(
                      child: Text(
                        log,
                        style: const TextStyle(fontSize: 14),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
