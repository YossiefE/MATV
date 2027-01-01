import 'package:flutter/material.dart';
import 'package:matv_app/app/constants/colors.constant.dart';
import 'package:matv_app/app/constants/demention.constant.dart';
import 'package:matv_app/app/state/app_state_provider.dart';
import 'package:matv_app/modules/home/viewModel/home_viewmodel.dart';
import 'package:matv_app/modules/home/widgets/tv_announcement_banner_widget.dart';
import 'package:matv_app/modules/home/widgets/tv_header_widget.dart';
import 'package:matv_app/modules/home/widgets/tv_menu_tile_widget.dart';
import 'package:matv_app/modules/home/widgets/tv_remote_hint_bar.dart';
import 'package:matv_app/modules/home/widgets/tv_welcome_hero_widget.dart';
import 'package:provider/provider.dart';
import 'package:stacked/stacked.dart';

/// Main Guest TV Home View implementing Slide 11 of Presentation Round 1.pptx.
/// Built with Stacked MVVM matching `R:\Red\colab\cndroidPOS`.
class HomeView extends StackedView<HomeViewModel> {
  const HomeView({super.key});

  @override
  void onViewModelReady(HomeViewModel viewModel) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      viewModel.setUp();
    });
    super.onViewModelReady(viewModel);
  }

  @override
  void onDispose(HomeViewModel viewModel) {
    viewModel.onDispose();
    super.onDispose(viewModel);
  }

  @override
  Widget builder(
    BuildContext context,
    HomeViewModel viewModel,
    Widget? child,
  ) {
    final appState = context.watch<AppStateProvider>();
    final scale = kdTvScale(context);
    final focusedAccent = viewModel.focusedTile?.baseColor ?? kcBrandGold;
    final screenWidth = kdScreenWidth(context);
    final useSingleRow = screenWidth >= 760;

    return Focus(
      focusNode: viewModel.keyboardFocusNode,
      autofocus: true,
      onKeyEvent: (_, event) => viewModel.handleKeyEvent(event),
      child: Scaffold(
        backgroundColor: kcTvBgDeep,
        body: AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(-0.75, -0.85),
              radius: 1.55,
              colors: [
                focusedAccent.withValues(alpha: 0.14),
                kcTvBgCanvas,
                kcTvBgDeep,
              ],
              stops: const [0.0, 0.45, 1.0],
            ),
          ),
          child: Stack(
            children: [
              // Subtle secondary ambient teal glow on bottom right
              Positioned(
                right: -120 * scale,
                bottom: -140 * scale,
                child: IgnorePointer(
                  child: Container(
                    width: 480 * scale,
                    height: 480 * scale,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          kcBrandTeal.withValues(alpha: 0.10),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Safe TV Overscan Area
              SafeArea(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: kdTvSafeHorizontal * scale,
                    vertical: kdTvSafeVertical * scale,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Top Header Bar
                      TvHeaderWidget(
                        roomLabel: appState.room.roomLabel,
                        timeLabel: viewModel.clockLabel,
                        isGatewayOnline: appState.isGatewayConnected,
                        languageCode: appState.selectedLanguage,
                        scale: scale,
                        onToggleClock: viewModel.toggleClockMode,
                        onCycleLanguage: viewModel.onCycleLanguage,
                      ),

                      const Spacer(flex: 2),

                      // 2. Hero Welcome Section
                      TvWelcomeHeroWidget(
                        greetingTitle: appState.guest.greetingTitle,
                        subtitle: appState.guest.welcomeSubtitle,
                        scale: scale,
                      ),

                      const Spacer(flex: 2),

                      // 3. Primary 6-Tile Navigation Row (Slide 11)
                      if (useSingleRow)
                        SizedBox(
                          height: 222 * scale,
                          child: Row(
                            children: List.generate(
                              viewModel.tiles.length,
                              (index) {
                                final tile = viewModel.tiles[index];
                                final isLast =
                                    index == viewModel.tiles.length - 1;
                                return Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                      right: isLast ? 0 : 18 * scale,
                                    ),
                                    child: TvMenuTileWidget(
                                      tile: tile,
                                      isFocused:
                                          viewModel.focusedIndex == index,
                                      scale: scale,
                                      onTap: () =>
                                          viewModel.onTilePressed(tile, index),
                                      onHover: () =>
                                          viewModel.setFocusedIndex(index),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        )
                      else
                        // Compact fallback grid for narrow portrait previews
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: viewModel.tiles.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 14 * scale,
                            mainAxisSpacing: 14 * scale,
                            childAspectRatio: 1.28,
                          ),
                          itemBuilder: (context, index) {
                            final tile = viewModel.tiles[index];
                            return TvMenuTileWidget(
                              tile: tile,
                              isFocused: viewModel.focusedIndex == index,
                              scale: scale,
                              onTap: () => viewModel.onTilePressed(tile, index),
                              onHover: () => viewModel.setFocusedIndex(index),
                            );
                          },
                        ),

                      const Spacer(flex: 2),

                      // 4. Bottom Announcements Banner
                      if (viewModel.currentAnnouncement != null)
                        TvAnnouncementBannerWidget(
                          message: viewModel.currentAnnouncement!.message,
                          scale: scale,
                        ),

                      (18 * scale).height,

                      // 5. Subtle TV Remote Hint Footer
                      TvRemoteHintBar(
                        scale: scale,
                        focusedTileTitle:
                            viewModel.focusedTile?.title ?? 'Live TV',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  HomeViewModel viewModelBuilder(BuildContext context) =>
      HomeViewModel(context: context);
}
