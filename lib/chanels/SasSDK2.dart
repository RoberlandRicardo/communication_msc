import 'package:des_engine/des_engine.dart';
import 'package:get/get.dart';
import 'package:msc_communication/consts/msc_receive_commands.dart';
import 'package:msc_communication/consts/msc_send_commands.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:wifi_iot/wifi_iot.dart';
import 'package:flutter/material.dart';

class SasSdkController extends GetxController {
  static const String ipAddress = "192.168.4.1";
  static const int port = 11830;
  static const int timeout = 1000;
  static const int maxErrors = 5;
  static final Uint8List encryptionKey =
      Uint8List.fromList([0x5F, 0x53, 0x41, 0x53, 0x43, 0x41, 0x52, 0x5F]);

  final RxBool isConnected = false.obs;
  final RxBool isWifiConnect = false.obs;
  final RxBool showDialog = false.obs;
  final RxInt errorCount = 0.obs;
  late DESEngine cipherCript;
  late DESEngine cipherDeCript;
  RawDatagramSocket? _socket;
  List<String>? MDTid;
  List<String> pin = [
    '31',
    '32',
    '33',
    '34',
    '35',
    '36',
  ];

  @override
  void onInit() {
    super.onInit();
    startCrypt();
    connect();
  }

  void startCrypt() {
    cipherCript = DESEngine();
    cipherDeCript = DESEngine();
    cipherCript.init(true, encryptionKey);
    cipherDeCript.init(false, encryptionKey);
  }

  void connect() async {
    if (isConnected.value) {
      print("Já conectado ao MSC830.");
      return;
    }
    try {
      _socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, port);
      _socket!.listen((RawSocketEvent event) {
        if (event == RawSocketEvent.read) {
          Datagram? datagram = _socket!.receive();
          if (datagram != null) {
            List<int> responseBytes = datagram.data;
            print(responseBytes);
            String hexResponse = responseBytes
                .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
                .join(' ');
            List<String> listHex = hexResponse.split(' ');

            print("Resposta do MSC830 (Hex): ${listHex.toString()}");

            isConnected.value = true;
            
            switch (MscReceiveCommands.fromHexValue(listHex[0])) {
              case MscReceiveCommands.AUTHENTICATION_REQUEST:
                MDTid = listHex.sublist(2);
                sendAuthentication();
              break;
            }
          }
        }
      });

      print("Conexão estabelecida com MSC830");
    } catch (e) {
      errorCount.value++;
      if (errorCount.value >= maxErrors) {
        print("Erro máximo atingido. Não foi possível conectar ao MSC830.");
      }
    }
  }

  void disconnect() {
    _socket?.close();
    isConnected.value = false;
    print("Desconectado do MSC830.");
  }

  void sendCommand(List<String> hexCommand) {
    if (!isConnected.value) {
      print("Não conectado ao MSC830. Comando não enviado.");
      return;
    }

    print("Enviando comando (Hex): ${hexCommand.toString()} para MSC830");

    List<int> command = hexCommand.map((e) => int.parse(e, radix: 16)).toList();
    _socket!.send(command, InternetAddress(ipAddress), port);

  }

  void sendAuthentication() {
    if (!isConnected.value) {
      print("Não conectado ao MSC830. Não é possível enviar autenticação.");
      return;
    }

    if (MDTid == null) {
      print("O id do MDT ainda não foi definido");
      return;
    }
  
    final List<String> bytesPayload = [
      MscSendCommands.AUTHENTICATION.toHexValue(),
      ...pin,
      ...MDTid!,
    ];

    sendCommand(bytesPayload);
  }

  // List<int> encryptPin(List<int> pinBytes) {
    

  //   final encrypted = Uint8List(8);
  //   encrypted.setAll(0, [cipher.processBlock(Uint8List.fromList(pinBytes), 0)]);

  //   return encrypted.toList();
  // }

  String decript(List<int> pinBytes) {
    final decrypted = Uint8List(8);
    decrypted.setAll(0, [cipherDeCript.processBlock(pinBytes, 0)]);
    final decryptedText = String.fromCharCodes(decrypted);
    return decryptedText;
  }

  @override
  void onClose() {
    disconnect();
    super.onClose();
  }
  
  void disconnectWifi() async {
    try {
      final response = await WiFiForIoTPlugin.disconnect();

    if (response) {
      isWifiConnect.value = false;
      print("Desconectado com sucesso");
      Get.snackbar("Sucesso", "Desconecção bem-sucedida");
    } else {
      print("Falha ao desconectar");
      Get.snackbar("Erro", "Falha ao desconectar");
    }
    } catch (e) {
      print("Falha ao desconectar");
      Get.snackbar("Erro", "Falha ao desconectar: $e");
    }
  }

  void showWifiOptions() async {
    final senha = "MSC830W1F1";
    try {
      List<WifiNetwork> networks = await WiFiForIoTPlugin.loadWifiList();

      if (networks.isEmpty) {
        Get.snackbar(
            "Nenhuma rede encontrada", "Nenhuma rede Wi-Fi disponível.");
        return;
      }

      if (showDialog.value) {
        return;
      }
      showDialog.value = true;
      Get.dialog(
        AlertDialog(
          title: Text("Redes Wi-Fi Disponíveis"),
          content: SizedBox(
            width: double.maxFinite,
            height: 300,
            child: ListView.builder(
              itemCount: networks.length,
              itemBuilder: (context, index) {
                final network = networks[index];
                return ListTile(
                  title: Text(network.ssid ?? "Rede desconhecida"),
                  subtitle: Text("Segurança: ${network.capabilities}"),
                  onTap: () async {
                    Get.back();
                    print("Conectando a: ${network.ssid}");
                    bool success = await WiFiForIoTPlugin.connect(
                      network.ssid ?? "",
                      password: senha,
                      security: NetworkSecurity.WPA,
                    );

                    if (success) {
                      print("Conectado com sucesso a: ${network.ssid}");
                      Get.snackbar("Conexão bem-sucedida",
                          "Conectado a ${network.ssid}");
                    } else {
                      print("Falha ao conectar em: ${network.ssid}");
                      Get.snackbar(
                          "Erro", "Falha ao conectar em ${network.ssid}");
                    }
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: Text("Fechar"),
            ),
          ],
        ),
      );
    } catch (e) {
      print("Erro ao buscar redes Wi-Fi: $e");
      Get.snackbar("Erro", "Não foi possível obter as redes Wi-Fi.");
    } finally {
      showDialog.value = false;
    }
  }
}
