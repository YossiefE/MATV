import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:matv_app/app/constants/colors.constant.dart';
import 'package:matv_app/app/constants/demention.constant.dart';
import 'package:matv_app/modules/_common/extensions/string_tr_ext.dart';
import 'package:matv_app/modules/auth/viewModel/server_config_viewmodel.dart';
import 'package:stacked/stacked.dart';

/// Modern Server Configuration & Company Auth screen.
/// Styled after the provided Server Parameters layout (clean card, underline
/// inputs, IMEI copy row, crimson `Start >` pill button) while adapting
/// cleanly to both Light (default) and Dark themes and TV landscape layouts.
class ServerConfigView extends StackedView<ServerConfigViewModel> {
  final bool openedFromSettings;

  const ServerConfigView({
    super.key,
    this.openedFromSettings = false,
  });

  static const Color _crimson = Color(0xFFBE1221);
  static const Color _crimsonDark = Color(0xFF991B1B);

  @override
  void onViewModelReady(ServerConfigViewModel viewModel) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      viewModel.setUp();
    });
    super.onViewModelReady(viewModel);
  }

  @override
  void onDispose(ServerConfigViewModel viewModel) {
    viewModel.onDispose();
    super.onDispose(viewModel);
  }

  @override
  Widget builder(
    BuildContext context,
    ServerConfigViewModel viewModel,
    Widget? child,
  ) {
    final dark = isDarkTheme(context);
    final bgColor = dark ? kcTvBgDeep : const Color(0xFFFCFCFD);
    final cardColor = dark ? kcTvBgSurface : Colors.white;
    final borderColor =
        dark ? kcWhite.withValues(alpha: 0.14) : const Color(0xFFE5E7EB);
    final primaryText = dark ? kcTextPrimary : const Color(0xFF111827);
    final secondaryText = dark ? kcTextSecondary : const Color(0xFF4B5563);
    final mutedText = dark ? kcTextMuted : const Color(0xFF6B7280);

    return GestureDetector(
      onTap: viewModel.dismissKeyboard,
      child: Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: cardColor,
          elevation: 0,
          scrolledUnderElevation: 0,
          automaticallyImplyLeading: false,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: borderColor),
          ),
          leading: viewModel.canGoBack
              ? IconButton(
                  icon: Icon(
                    Icons.chevron_left_rounded,
                    size: 30,
                    color: primaryText,
                  ),
                  onPressed: viewModel.onBackPressed,
                )
              : Padding(
                  padding: const EdgeInsets.only(left: 14),
                  child: Icon(
                    Icons.dns_rounded,
                    color: _crimson,
                    size: 24,
                  ),
                ),
          title: Text(
            'server_config_title'.tr(),
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: primaryText,
            ),
          ),
          centerTitle: true,
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 680;
              final contentWidth = isWide ? 560.0 : constraints.maxWidth;

              return Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: isWide ? 32 : 20,
                        vertical: isWide ? 24 : 18,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: contentWidth),
                          child: Form(
                            key: viewModel.formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Status subtitle (matching screenshot message)
                                Text(
                                  viewModel.hasExistingConfig
                                      ? 'server_config_subtitle_edit'.tr()
                                      : 'server_config_missing_title'.tr(),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: primaryText,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'server_config_missing_body'.tr(),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    color: secondaryText,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 20),

                                // Elevated "Server Parameters" Card
                                Container(
                                  padding: EdgeInsets.all(isWide ? 26 : 20),
                                  decoration: BoxDecoration(
                                    color: cardColor,
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(color: borderColor),
                                    boxShadow: dark
                                        ? null
                                        : [
                                            BoxShadow(
                                              color: Colors.black
                                                  .withValues(alpha: 0.04),
                                              blurRadius: 18,
                                              offset: const Offset(0, 6),
                                            ),
                                          ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            'server_parameters_heading'.tr(),
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w700,
                                              color: primaryText,
                                            ),
                                          ),
                                          const Spacer(),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: _crimson
                                                  .withValues(alpha: 0.08),
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      kdPillRadius),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons.shield_outlined,
                                                  size: 13,
                                                  color: _crimson,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  'API KEY AUTH',
                                                  style: GoogleFonts
                                                      .plusJakartaSans(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w700,
                                                    letterSpacing: 0.6,
                                                    color: _crimson,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 22),

                                      // Server IP underline field
                                      TextFormField(
                                        key: const Key('serverIpField'),
                                        controller:
                                            viewModel.serverIpController,
                                        focusNode: viewModel.serverIpFocus,
                                        validator: viewModel.validateServerIp,
                                        keyboardType: TextInputType.url,
                                        textInputAction: TextInputAction.next,
                                        onFieldSubmitted: (_) => viewModel
                                            .serverPortFocus
                                            .requestFocus(),
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w500,
                                          color: primaryText,
                                        ),
                                        decoration: InputDecoration(
                                          labelText: 'server_ip_label'.tr(),
                                          hintText: 'Enter Server IP or Hostname',
                                          labelStyle:
                                              GoogleFonts.plusJakartaSans(
                                            color: secondaryText,
                                            fontSize: 14.5,
                                          ),
                                          hintStyle:
                                              GoogleFonts.jetBrainsMono(
                                            color: mutedText.withValues(
                                                alpha: 0.65),
                                            fontSize: 13.5,
                                          ),
                                          enabledBorder: UnderlineInputBorder(
                                            borderSide: BorderSide(
                                              color: dark
                                                  ? kcWhite.withValues(
                                                      alpha: 0.35)
                                                  : const Color(0xFF1F2937),
                                              width: 1.2,
                                            ),
                                          ),
                                          focusedBorder:
                                              const UnderlineInputBorder(
                                            borderSide: BorderSide(
                                              color: _crimson,
                                              width: 2.0,
                                            ),
                                          ),
                                          errorBorder:
                                              const UnderlineInputBorder(
                                            borderSide: BorderSide(
                                              color: kcAlertRed,
                                              width: 1.5,
                                            ),
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                            vertical: 12,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 22),

                                      // Server Port underline field
                                      TextFormField(
                                        key: const Key('serverPortField'),
                                        controller:
                                            viewModel.serverPortController,
                                        focusNode: viewModel.serverPortFocus,
                                        validator: viewModel.validateServerPort,
                                        keyboardType: TextInputType.number,
                                        textInputAction: TextInputAction.done,
                                        onFieldSubmitted: (_) =>
                                            viewModel.onStart(),
                                        inputFormatters: [
                                          FilteringTextInputFormatter
                                              .digitsOnly,
                                          LengthLimitingTextInputFormatter(5),
                                        ],
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w500,
                                          color: primaryText,
                                        ),
                                        decoration: InputDecoration(
                                          labelText: 'server_port_label'.tr(),
                                          hintText: 'e.g. Enter Server Port',
                                          labelStyle:
                                              GoogleFonts.plusJakartaSans(
                                            color: secondaryText,
                                            fontSize: 14.5,
                                          ),
                                          hintStyle:
                                              GoogleFonts.jetBrainsMono(
                                            color: mutedText.withValues(
                                                alpha: 0.65),
                                            fontSize: 13.5,
                                          ),
                                          enabledBorder: UnderlineInputBorder(
                                            borderSide: BorderSide(
                                              color: dark
                                                  ? kcWhite.withValues(
                                                      alpha: 0.35)
                                                  : const Color(0xFF1F2937),
                                              width: 1.2,
                                            ),
                                          ),
                                          focusedBorder:
                                              const UnderlineInputBorder(
                                            borderSide: BorderSide(
                                              color: _crimson,
                                              width: 2.0,
                                            ),
                                          ),
                                          errorBorder:
                                              const UnderlineInputBorder(
                                            borderSide: BorderSide(
                                              color: kcAlertRed,
                                              width: 1.5,
                                            ),
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                            vertical: 12,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 18),

                                      // Subtle live URL preview chip
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 9,
                                        ),
                                        decoration: BoxDecoration(
                                          color: dark
                                              ? kcTvBgDeep
                                              : const Color(0xFFF3F4F6),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          border: Border.all(color: borderColor),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.link_rounded,
                                              size: 16,
                                              color: mutedText,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                viewModel.previewUrl,
                                                overflow: TextOverflow.ellipsis,
                                                style:
                                                    GoogleFonts.jetBrainsMono(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w500,
                                                  color: secondaryText,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 18),

                                // IMEI Row with Copy Button (matches screenshot)
                                Row(
                                  children: [
                                    Text(
                                      'IMEI:',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w500,
                                        color: secondaryText,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Flexible(
                                      child: SelectableText(
                                        viewModel.imei.isEmpty
                                            ? 'loading...'
                                            : viewModel.imei,
                                        style: GoogleFonts.jetBrainsMono(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: primaryText,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    IconButton(
                                      key: const Key('copyImeiButton'),
                                      onPressed: viewModel.imei.isEmpty
                                          ? null
                                          : viewModel.copyImei,
                                      tooltip: 'Copy IMEI',
                                      icon: Icon(
                                        viewModel.imeiCopied
                                            ? Icons.check_rounded
                                            : Icons.copy_rounded,
                                        size: 20,
                                        color: viewModel.imeiCopied
                                            ? kcOnlineGreen
                                            : primaryText,
                                      ),
                                    ),
                                  ],
                                ),

                                // Animated inline status / error feedback
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 220),
                                  child: viewModel.statusMessage == null
                                      ? const SizedBox.shrink()
                                      : Padding(
                                          key: ValueKey(viewModel.statusMessage),
                                          padding:
                                              const EdgeInsets.only(top: 12),
                                          child: _StatusBanner(
                                            message: viewModel.statusMessage!,
                                            success: viewModel.lastProbeSuccess,
                                          ),
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Bottom action bar (Test button left, crimson "Start >" pill right)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: isWide ? 40 : 20,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: bgColor,
                      border: Border(top: BorderSide(color: borderColor)),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: contentWidth),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextButton.icon(
                              key: const Key('testConnectionButton'),
                              onPressed: viewModel.isWorking
                                  ? null
                                  : viewModel.testConnection,
                              icon: viewModel.isTesting
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: _crimson,
                                      ),
                                    )
                                  : Icon(
                                      Icons.wifi_tethering_rounded,
                                      color: secondaryText,
                                      size: 20,
                                    ),
                              label: Text(
                                viewModel.isTesting
                                    ? 'server_testing'.tr()
                                    : 'server_test_connection'.tr(),
                                style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13.5,
                                  color: secondaryText,
                                ),
                              ),
                            ),

                            // Primary Crimson Pill Button ("Start >")
                            SizedBox(
                              height: 48,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(26),
                                  gradient: const LinearGradient(
                                    colors: [_crimson, _crimsonDark],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: _crimson.withValues(alpha: 0.28),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ElevatedButton(
                                  key: const Key('serverStartButton'),
                                  onPressed: viewModel.isWorking
                                      ? null
                                      : viewModel.onStart,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    disabledBackgroundColor: Colors.transparent,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 28,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(26),
                                    ),
                                  ),
                                  child: viewModel.isAuthenticating
                                      ? const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.2,
                                                color: Colors.white,
                                              ),
                                            ),
                                            SizedBox(width: 10),
                                            Text(
                                              'Connecting...',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        )
                                      : Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              'server_start_button'.tr(),
                                              style: GoogleFonts.plusJakartaSans(
                                                color: Colors.white,
                                                fontSize: 15.5,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            const Icon(
                                              Icons.chevron_right_rounded,
                                              color: Colors.white,
                                              size: 22,
                                            ),
                                          ],
                                        ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  ServerConfigViewModel viewModelBuilder(BuildContext context) =>
      ServerConfigViewModel(
        context: context,
        openedFromSettings: openedFromSettings,
      );
}

class _StatusBanner extends StatelessWidget {
  final String message;
  final bool? success;

  const _StatusBanner({
    required this.message,
    required this.success,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = success == true
        ? kcOnlineGreen
        : success == false
            ? kcAlertRed
            : kcBrandGoldDark;

    final IconData icon = success == true
        ? Icons.check_circle_rounded
        : success == false
            ? Icons.error_outline_rounded
            : Icons.sync_rounded;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: kcFgPrimary(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
