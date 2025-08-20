
import 'dart:io';

enum MscReceiveCommands {
  AUTHENTICATION_REQUEST;

  static MscReceiveCommands fromHexValue(String value) {
    switch (value) {
      case "01":
        return MscReceiveCommands.AUTHENTICATION_REQUEST;
      default:
        throw "Not found MscReceiveCommand";
    }
  }

  String toHexValue() {
    switch (this) {
      case MscReceiveCommands.AUTHENTICATION_REQUEST:
        return "01";
    }
  }
}