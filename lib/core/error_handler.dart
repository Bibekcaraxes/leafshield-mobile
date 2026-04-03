import 'dart:io';
import 'package:flutter/material.dart';
import 'package:leafshield_tomato_ai/l10n/app_localizations.dart';

class ErrorHandler {
  static String getMessage(dynamic error, BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final msg = error.toString().toLowerCase();

    if (msg.contains('socketexception') ||
        msg.contains('network') ||
        msg.contains('no address') ||
        msg.contains('connection refused') ||
        msg.contains('clientexception')) {
      return l.errorNoInternet;
    }

    if (msg.contains('timeout') || msg.contains('timed out')) {
      return l.errorTimeout;
    }

    if (msg.contains('500') || msg.contains('502') || msg.contains('503')) {
      return l.errorServerDown;
    }

    if (msg.contains('401') || msg.contains('unauthorized')) {
      return l.errorSessionExpired;
    }

    if (msg.contains('invalid credentials') || msg.contains('invalid')) {
      return l.errorInvalidCredentials;
    }

    if (msg.contains('already registered') || msg.contains('409')) {
      return l.errorEmailExists;
    }

    return l.errorUnknown;
  }

  static String getHttpMessage(int statusCode, String body, BuildContext context) {
    final l = AppLocalizations.of(context)!;

    switch (statusCode) {
      case 400:
        return l.errorUnknown;
      case 401:
        return l.errorSessionExpired;
      case 409:
        return l.errorEmailExists;
      case 500:
      case 502:
      case 503:
        return l.errorServerDown;
      default:
        return l.errorUnknown;
    }
  }
}