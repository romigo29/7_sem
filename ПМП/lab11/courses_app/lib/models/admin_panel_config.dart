import 'package:equatable/equatable.dart';

class AdminPanelConfig extends Equatable {
  const AdminPanelConfig({
    this.deleteEnabled = true,
    this.panelColor = defaultColor,
  });

  static const deleteEnabledKey = 'admin_delete_enabled';
  static const panelColorKey = 'admin_panel_color';
  static const defaultColor = 0xFFEDE7F6;
  static const defaults = <String, dynamic>{
    deleteEnabledKey: true,
    panelColorKey: '#EDE7F6',
  };

  factory AdminPanelConfig.fromValues({
    required bool deleteEnabled,
    required String panelColor,
  }) {
    final hex = panelColor.trim().replaceFirst(RegExp(r'^#'), '');
    final valid = RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(hex);
    return AdminPanelConfig(
      deleteEnabled: deleteEnabled,
      panelColor: valid ? 0xFF000000 | int.parse(hex, radix: 16) : defaultColor,
    );
  }

  final bool deleteEnabled;
  final int panelColor;

  @override
  List<Object?> get props => [deleteEnabled, panelColor];
}
