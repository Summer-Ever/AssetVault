import 'package:assetvault_m4/core/models/enums.dart';
import 'package:assetvault_m4/l10n/generated/app_localizations.dart';

/// 资产类型本地化名称。
String assetTypeLabel(AppLocalizations l10n, AssetType type) => switch (type) {
  AssetType.video => l10n.assetTypeVideo,
  AssetType.image => l10n.assetTypeImage,
  AssetType.audio => l10n.assetTypeAudio,
  AssetType.document => l10n.assetTypeDocument,
  AssetType.other => l10n.assetTypeOther,
};

/// 资产角色本地化名称。
String assetRoleLabel(AppLocalizations l10n, AssetRole role) => switch (role) {
  AssetRole.material => l10n.assetRoleMaterial,
  AssetRole.output => l10n.assetRoleOutput,
  AssetRole.reference => l10n.assetRoleReference,
  AssetRole.uncategorized => l10n.assetRoleUncategorized,
};

/// 智能视图本地化名称。
String smartViewLabel(AppLocalizations l10n, SmartView view) => switch (view) {
  SmartView.all => l10n.smartViewAll,
  SmartView.uncategorized => l10n.smartViewUncategorized,
  SmartView.recent => l10n.smartViewRecent,
  SmartView.favorites => l10n.smartViewFavorites,
  SmartView.trash => l10n.smartViewTrash,
};

/// 排序字段本地化名称。
String sortFieldLabel(AppLocalizations l10n, SortField field) => switch (field) {
  SortField.fileName => l10n.sortByName,
  SortField.size => l10n.sortBySize,
  SortField.modifiedAt => l10n.sortByModifiedAt,
  SortField.addedAt => l10n.sortByAddedAt,
};
