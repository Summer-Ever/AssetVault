import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import 'package:assetvault_m4/app/status_bar.dart';
import 'package:assetvault_m4/app/title_bar.dart';
import 'package:assetvault_m4/design/tokens/app_tokens.dart';
import 'package:assetvault_m4/features/browser/asset_browser.dart';
import 'package:assetvault_m4/features/inspector/inspector_panel.dart';
import 'package:assetvault_m4/features/sidebar/project_sidebar.dart';

/// 主界面：标题栏 + 三栏可调整布局 + 状态栏。
class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);

    return FScaffold(
      childPad: false,
      header: const AppTitleBar(),
      footer: const StatusBar(),
      child: FResizable(
        axis: Axis.horizontal,
        children: <FResizableRegion>[
          FResizableRegion.fixed(
            extent: tokens.sidebarWidth,
            minExtent: tokens.sidebarMinWidth,
            builder: (context, data, child) => const ProjectSidebar(),
          ),
          FResizableRegion.flex(
            builder: (context, data, child) => const AssetBrowser(),
          ),
          FResizableRegion.fixed(
            extent: tokens.inspectorWidth,
            minExtent: tokens.inspectorMinWidth,
            builder: (context, data, child) => const InspectorPanel(),
          ),
        ],
      ),
    );
  }
}
