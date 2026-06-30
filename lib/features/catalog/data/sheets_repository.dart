import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_sheets_cms/core/connectivity/connectivity_service.dart';
import 'package:flutter_sheets_cms/core/result.dart';
import 'package:flutter_sheets_cms/core/retry.dart';
import 'package:googleapis/sheets/v4.dart';
import '../../../core/auth/service_account_auth.dart';
import '../domain/product.dart';

const _spreadsheetId = 'YOUR_SPREADSHEETS_ID';
const _range = 'Sheet1!A2:E';

class SheetsRepository {
  SheetsRepository(this._connectivity);

  final ConnectivityService _connectivity;
  SheetsApi? _api;

  Future<SheetsApi> get _sheetsApi async {
    _api ??= await getServiceAccountSheetsApi();
    return _api!;
  }

  Future<Result<List<Product>>> fetchProducts() async {
    if (await _connectivity.isConnected() == false) {
      return const Failure(SheetsError.offline);
    }
    return withRetry(() async {
      try {
        final api = await _sheetsApi;

        final response = await api.spreadsheets.values.get(
          _spreadsheetId,
          _range,
          valueRenderOption: 'UNFORMATTED_VALUE',
        );

        final rows = response.values;
        if (rows == null || rows.isEmpty) return const Success([]);

        final products = rows
            .where((row) => row.length >= 5)
            .map((row) => Product.fromSheetRow(row))
            .toList();

        return Success(products);
      } on DetailedApiRequestError catch (e) {
        return switch (e.status) {
          401 || 403 => const Failure(SheetsError.authFailed),
          404 => const Failure(SheetsError.notFound),
          429 => const Failure(SheetsError.quotaExceeded),
          _ => const Failure(SheetsError.unknown),
        };
      } on SocketException {
        return const Failure(SheetsError.offline);
      } catch (_) {
        return const Failure(SheetsError.unknown);
      }
    });
  }

  Future<Result<Map<String, List<List<dynamic>>>>> fetchAllData() async {
    if (await _connectivity.isConnected() == false) {
      return const Failure(SheetsError.offline);
    }
    return withRetry(() async {
      try {
        final api = await _sheetsApi;

        final response = await api.spreadsheets.values.batchGet(
          _spreadsheetId,
          ranges: [
            'Sheet1!A2:E',
            'Categories!A2:B',
            'Config!A1:B10',
          ],
          valueRenderOption: 'UNFORMATTED_VALUE',
        );

        final valueRanges = response.valueRanges ?? [];

        return Success({
          'products': valueRanges[0].values ?? [],
          'categories': valueRanges[1].values ?? [],
          'config': valueRanges[2].values ?? [],
        });
      } on DetailedApiRequestError catch (e) {
        return switch (e.status) {
          401 || 403 => const Failure(SheetsError.authFailed),
          404 => const Failure(SheetsError.notFound),
          429 => const Failure(SheetsError.quotaExceeded),
          _ => const Failure(SheetsError.unknown),
        };
      } on SocketException {
        return const Failure(SheetsError.offline);
      } catch (_) {
        return const Failure(SheetsError.unknown);
      }
    });
  }

  Future<Result<void>> addProduct(Product product) async {
    if (await _connectivity.isConnected() == false) {
      return const Failure(SheetsError.offline);
    }
    return withRetry(() async {
      try {
        final api = await _sheetsApi;
        final valueRange = ValueRange(values: [product.toSheetRow()]);
        await api.spreadsheets.values.append(
          valueRange,
          _spreadsheetId,
          _range,
          valueInputOption: 'USER_ENTERED',
        );
        return const Success(null);
      } on DetailedApiRequestError catch (e) {
        return switch (e.status) {
          401 || 403 => const Failure(SheetsError.authFailed),
          404 => const Failure(SheetsError.notFound),
          429 => const Failure(SheetsError.quotaExceeded),
          _ => const Failure(SheetsError.unknown),
        };
      } on SocketException {
        return const Failure(SheetsError.offline);
      } catch (_) {
        return const Failure(SheetsError.unknown);
      }
    });
  }

  Future<Result<void>> updateProduct(Product updatedProduct) async {
    if (await _connectivity.isConnected() == false) {
      return const Failure(SheetsError.offline);
    }
    return withRetry(() async {
      try {
        final api = await _sheetsApi;

        final response = await api.spreadsheets.values.get(
          _spreadsheetId,
          _range,
          valueRenderOption: 'UNFORMATTED_VALUE',
        );

        final rows = response.values ?? [];
        final rowIndex = rows.indexWhere(
          (row) => row.isNotEmpty && row[0].toString() == updatedProduct.id,
        );

        if (rowIndex == -1) return const Success(null);

        final sheetRowNumber = rowIndex + 2;
        final updateRange = 'Sheet1!A$sheetRowNumber:E$sheetRowNumber';
        final valueRange = ValueRange(values: [updatedProduct.toSheetRow()]);

        await api.spreadsheets.values.update(
          valueRange,
          _spreadsheetId,
          updateRange,
          valueInputOption: 'USER_ENTERED',
        );
        return const Success(null);
      } on DetailedApiRequestError catch (e) {
        return switch (e.status) {
          401 || 403 => const Failure(SheetsError.authFailed),
          404 => const Failure(SheetsError.notFound),
          429 => const Failure(SheetsError.quotaExceeded),
          _ => const Failure(SheetsError.unknown),
        };
      } on SocketException {
        return const Failure(SheetsError.offline);
      } catch (_) {
        return const Failure(SheetsError.unknown);
      }
    });
  }

  Future<Result<void>> deleteProduct(String productId) async {
    if (await _connectivity.isConnected() == false) {
      return const Failure(SheetsError.offline);
    }
    return withRetry(() async {
      try {
        final api = await _sheetsApi;

        final response = await api.spreadsheets.values.get(
          _spreadsheetId,
          _range,
          valueRenderOption: 'UNFORMATTED_VALUE',
        );

        final rows = response.values ?? [];
        final rowIndex = rows.indexWhere(
          (row) => row.isNotEmpty && row[0].toString() == productId,
        );
        if (rowIndex == -1) return const Success(null);

        final apiIndex = rowIndex + 1;

        await api.spreadsheets.batchUpdate(
          BatchUpdateSpreadsheetRequest(
            requests: [
              Request(
                deleteDimension: DeleteDimensionRequest(
                  range: DimensionRange(
                    sheetId: 0,
                    dimension: 'ROWS',
                    startIndex: apiIndex,
                    endIndex: apiIndex + 1,
                  ),
                ),
              ),
            ],
          ),
          _spreadsheetId,
        );
        return const Success(null);
      } on DetailedApiRequestError catch (e) {
        return switch (e.status) {
          401 || 403 => const Failure(SheetsError.authFailed),
          404 => const Failure(SheetsError.notFound),
          429 => const Failure(SheetsError.quotaExceeded),
          _ => const Failure(SheetsError.unknown),
        };
      } on SocketException {
        return const Failure(SheetsError.offline);
      } catch (_) {
        return const Failure(SheetsError.unknown);
      }
    });
  }

  Future<Result<void>> deleteProducts(List<String> productIds) async {
    if (await _connectivity.isConnected() == false) {
      return const Failure(SheetsError.offline);
    }
    return withRetry(() async {
      try {
        final api = await _sheetsApi;

        final response = await api.spreadsheets.values.get(
          _spreadsheetId,
          _range,
          valueRenderOption: 'UNFORMATTED_VALUE',
        );
        final rows = response.values ?? [];

        final indicesToDelete = productIds
            .map((id) => rows.indexWhere((row) => row[0].toString() == id))
            .where((i) => i != -1)
            .map((rowIndex) => rowIndex + 1)
            .toList()
          ..sort((a, b) => b.compareTo(a));

        final requests = indicesToDelete
            .map(
              (apiIndex) => Request(
                deleteDimension: DeleteDimensionRequest(
                  range: DimensionRange(
                    sheetId: 0,
                    dimension: 'ROWS',
                    startIndex: apiIndex,
                    endIndex: apiIndex + 1,
                  ),
                ),
              ),
            )
            .toList();

        await api.spreadsheets.batchUpdate(
          BatchUpdateSpreadsheetRequest(requests: requests),
          _spreadsheetId,
        );
        return const Success(null);
      } on DetailedApiRequestError catch (e) {
        return switch (e.status) {
          401 || 403 => const Failure(SheetsError.authFailed),
          404 => const Failure(SheetsError.notFound),
          429 => const Failure(SheetsError.quotaExceeded),
          _ => const Failure(SheetsError.unknown),
        };
      } on SocketException {
        return const Failure(SheetsError.offline);
      } catch (_) {
        return const Failure(SheetsError.unknown);
      }
    });
  }
}

final sheetsRepositoryProvider = Provider<SheetsRepository>(
  (ref) => SheetsRepository(ConnectivityService()),
);
