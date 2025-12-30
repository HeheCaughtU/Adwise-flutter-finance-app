library default_connector;

import 'package:firebase_data_connect/firebase_data_connect.dart';
import 'dart:convert';

class DefaultConnector {
  // Static final field for ConnectorConfig to ensure immutability.
  static final ConnectorConfig connectorConfig = ConnectorConfig(
    'us-central1',
    'default',
    'ads',
  );

  // Static field to store the singleton instance.
  static DefaultConnector? _instance;

  // Final field to store the FirebaseDataConnect instance.
  final FirebaseDataConnect dataConnect;

  // Private constructor for singleton initialization.
  DefaultConnector._internal(this.dataConnect);

  // Factory method to get the singleton instance.
  factory DefaultConnector.instance() {
    // Lazily initialize the singleton instance if it doesn't exist.
    _instance ??= DefaultConnector._internal(
      FirebaseDataConnect.instanceFor(
        connectorConfig: connectorConfig,
        sdkType: CallerSDKType.generated,
      ),
    );
    return _instance!;
  }
}
