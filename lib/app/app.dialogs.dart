import 'package:matv_app/app/app.locator.dart';
import 'package:matv_app/modules/_common/dialogs/tv_feature_dialog.dart';
import 'package:stacked_services/stacked_services.dart';

enum DialogType {
  tvFeature,
}

void setupDialogUi() {
  final dialogService = locator<DialogService>();

  final builders = {
    DialogType.tvFeature: (context, sheetRequest, completer) => TvFeatureDialog(
          request: sheetRequest,
          completer: completer,
        ),
  };

  dialogService.registerCustomDialogBuilders(builders);
}
