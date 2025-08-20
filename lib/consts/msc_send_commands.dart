
import 'dart:io';

enum MscSendCommands {
  NO_DATA,
  ACK,
  AUTHENTICATION,
  LOGIN;

  String toHexValue() {
    switch (this) {
      case MscSendCommands.NO_DATA:
        return "80";
      case MscSendCommands.ACK:
        return "FF";
      case MscSendCommands.AUTHENTICATION:
        return "81";
      case MscSendCommands.LOGIN:
        return "83";
    }
  }
}