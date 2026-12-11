import 'package:flutter/material.dart';
import 'package:our_memoirs_codebase/core/constants/app_colors.dart';
import 'package:our_memoirs_codebase/core/constants/app_typo.dart';

enum AppSwitchLabelPosition { left, right }

/// Switch custom dengan:
/// - value bool (default) atau int 1/0 lewat `AppSwitch.fromInt`
/// - teks di dalam track saat aktif (`activeText`), opsional saat mati (`inactiveText`)
/// - keterangan (label + deskripsi) di kiri atau kanan switch
class AppSwitch extends StatelessWidget {
  /// Mode bool: true = aktif, false = mati.
  const AppSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeText = 'ON',
    this.inactiveText,
    this.label,
    this.description,
    this.labelColor,
    this.descriptionColor,
    this.labelPosition = AppSwitchLabelPosition.right,
    this.width = 72,
    this.height = 32,
    this.gap = 12,
    this.duration = const Duration(milliseconds: 220),
  });

  /// Mode int: 1 = aktif, 0 = mati. `onChanged` mengembalikan 1 atau 0.
  AppSwitch.fromInt({
    super.key,
    required int value,
    required ValueChanged<int>? onChanged,
    this.activeText = 'ON',
    this.inactiveText,
    this.label,
    this.description,
    this.labelColor,
    this.descriptionColor,
    this.labelPosition = AppSwitchLabelPosition.right,
    this.width = 72,
    this.height = 32,
    this.gap = 12,
    this.duration = const Duration(milliseconds: 220),
  }) : value = value == 1,
       onChanged = onChanged == null
           ? null
           : ((bool v) => onChanged(v ? 1 : 0));

  final bool value;

  /// Isi null untuk menonaktifkan (disabled) switch.
  final ValueChanged<bool>? onChanged;

  /// Teks di dalam track saat aktif.
  final String activeText;

  /// Teks di dalam track saat mati (opsional).
  final String? inactiveText;

  /// Judul keterangan di samping switch.
  final String? label;

  /// Deskripsi kecil di bawah label.
  final String? description;

  /// Warna label. Default: AppColors.textPrimary (cocok untuk background gelap).
  final Color? labelColor;

  /// Warna deskripsi. Default: AppColors.textSecondary.
  final Color? descriptionColor;

  /// Posisi keterangan: kiri atau kanan switch.
  final AppSwitchLabelPosition labelPosition;

  final double width;
  final double height;

  /// Jarak antara switch dan keterangan.
  final double gap;
  final Duration duration;

  bool get _enabled => onChanged != null;

  @override
  Widget build(BuildContext context) {
    final toggle = _buildTrack();
    final info = _buildInfo();

    final Widget content = info == null
        ? toggle
        : Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: labelPosition == AppSwitchLabelPosition.left
                ? [Flexible(child: info), SizedBox(width: gap), toggle]
                : [toggle, SizedBox(width: gap), Flexible(child: info)],
          );

    return Semantics(
      toggled: value,
      enabled: _enabled,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _enabled ? () => onChanged!(!value) : null,
        child: Opacity(opacity: _enabled ? 1 : 0.5, child: content),
      ),
    );
  }

  Widget _buildTrack() {
    final thumbSize = height - 8;

    final activeStyle = AppTypography.bodyMedium.copyWith(
      fontSize: AppTypography.sizeXs,
      fontWeight: AppTypography.weightBold,
      letterSpacing: AppTypography.trackingNormal,
      color: AppColors.primary900,
    );
    final inactiveStyle = activeStyle.copyWith(color: AppColors.neutral300);

    return AnimatedContainer(
      duration: duration,
      curve: Curves.easeOut,
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: value ? AppColors.accentGold : AppColors.primary600,
        borderRadius: BorderRadius.circular(height / 2),
        border: Border.all(
          color: value ? AppColors.accentGold : AppColors.primary500,
          width: 1.5,
        ),
      ),
      child: Stack(
        children: [
          // Teks saat aktif (di kiri, thumb ada di kanan)
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 12),
              child: AnimatedOpacity(
                duration: duration,
                opacity: value ? 1 : 0,
                child: Text(activeText, style: activeStyle),
              ),
            ),
          ),
          // Teks saat mati (di kanan, thumb ada di kiri), opsional
          if (inactiveText != null)
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: AnimatedOpacity(
                  duration: duration,
                  opacity: value ? 0 : 1,
                  child: Text(inactiveText!, style: inactiveStyle),
                ),
              ),
            ),
          // Thumb
          AnimatedAlign(
            duration: duration,
            curve: Curves.easeOut,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2.5),
              child: AnimatedContainer(
                duration: duration,
                width: thumbSize,
                height: thumbSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: value ? AppColors.primary900 : AppColors.neutral200,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget? _buildInfo() {
    if (label == null && description == null) return null;

    final alignEnd = labelPosition == AppSwitchLabelPosition.left;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        if (label != null)
          Text(
            label!,
            textAlign: alignEnd ? TextAlign.end : TextAlign.start,
            style: AppTypography.bodyMedium.copyWith(
              fontWeight: AppTypography.weightMedium,
              letterSpacing: AppTypography.trackingBtn,
              height: AppTypography.leadingNormal,
              fontSize: AppTypography.sizeSm,
              color: labelColor ?? AppColors.textPrimary,
            ),
          ),
        if (description != null) ...[
          Text(
            description!,
            textAlign: alignEnd ? TextAlign.end : TextAlign.start,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: AppTypography.sizeXs,
              letterSpacing: AppTypography.trackingBody,
              height: AppTypography.leadingTight,
              color: descriptionColor ?? AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
