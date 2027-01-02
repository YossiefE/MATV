import 'package:flutter/material.dart';
import 'package:matv_app/app/constants/colors.constant.dart';
import 'package:matv_app/app/constants/demention.constant.dart';
import 'package:matv_app/app/constants/font_style.constant.dart';
import 'package:matv_app/modules/_common/extensions/string_tr_ext.dart';
import 'package:matv_app/modules/startup/viewModel/startup_viewmodel.dart';
import 'package:stacked/stacked.dart';

/// Branded launch gate that checks for stored server IP & port before routing.
class StartupView extends StackedView<StartupViewModel> {
  const StartupView({super.key});

  @override
  void onViewModelReady(StartupViewModel viewModel) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      viewModel.runStartupLogic();
    });
    super.onViewModelReady(viewModel);
  }

  @override
  Widget builder(
    BuildContext context,
    StartupViewModel viewModel,
    Widget? child,
  ) {
    final scale = kdTvScale(context);

    return Scaffold(
      backgroundColor: kcBgDeep(context),
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(-0.4, -0.6),
            radius: 1.4,
            colors: [
              kcBrandGold.withValues(alpha: isDarkTheme(context) ? 0.14 : 0.10),
              kcBgCanvas(context),
              kcBgDeep(context),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68 * scale,
                height: 68 * scale,
                decoration: BoxDecoration(
                  color: kcBrandGold.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20 * scale),
                  border: Border.all(
                    color: kcBrandGold.withValues(alpha: 0.45),
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  Icons.dns_rounded,
                  size: 32 * scale,
                  color: kcBrandHeaderColor(context),
                ),
              ),
              (20 * scale).height,
              Text(
                'hotel_brand_header'.tr(),
                style: kfTvBrandHeader(
                  context,
                  scale: scale * 1.25,
                  color: kcBrandHeaderColor(context),
                ),
              ),
              (10 * scale).height,
              Text(
                'startup_checking_server'.tr(),
                style: kfTvCaption(
                  context,
                  scale: scale,
                  color: kcFgSecondary(context),
                ),
              ),
              (24 * scale).height,
              SizedBox(
                width: 28 * scale,
                height: 28 * scale,
                child: CircularProgressIndicator(
                  strokeWidth: 2.6,
                  color: kcBrandHeaderColor(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  StartupViewModel viewModelBuilder(BuildContext context) =>
      StartupViewModel(context: context);
}
