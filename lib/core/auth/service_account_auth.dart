import 'package:flutter/services.dart';
import 'package:googleapis_auth/auth_io.dart';
import 'package:googleapis/sheets/v4.dart';

const _scopes = [SheetsApi.spreadsheetsScope];

Future<SheetsApi> getServiceAccountSheetsApi() async {
  final jsonString = await rootBundle.loadString('assets/service_account.json');
  final credentials = ServiceAccountCredentials.fromJson(jsonString);
  final authClient = await clientViaServiceAccount(credentials, _scopes);
  return SheetsApi(authClient);
}
