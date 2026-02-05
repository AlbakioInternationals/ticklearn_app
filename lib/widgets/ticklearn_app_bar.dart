import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ticklearn_app/app/constants/colors.dart';

class TickLearnAppBar extends StatelessWidget implements PreferredSizeWidget {
  // LEADING ACTION (back / menu / close)
  final IconData? leadingActionIcon;
  final Widget? leading;
  final VoidCallback? onLeadingActionTap;

  // LEADING COLUMN CONTENT (optional)
  final IconData? leadingTitleIcon; // icon OR null
  final String? title; // text OR null
  final String? subtitle; // text OR null

  // Font size (optional)
  final double? titleFontSize;
  final double? subtitleFontSize;

  // COLORS (optional)
  final Color? leadingActionIconColor;
  final Color? titleColor;
  final Color? subtitleColor;
  final Color? leadingIconColor;

  // RIGHT ACTION
  final String? actionAsset;
  final double? actionAssetHeight;
  final VoidCallback? onActionTap;

  // Bar height CONTROL
  final double height;

  // Bckground Color
  final Color? background;

  const TickLearnAppBar({
    super.key,

    // leading action
    this.leadingActionIcon,
    this.leading,
    this.onLeadingActionTap,

    // optional leading column
    this.leadingTitleIcon,
    this.title,
    this.subtitle,

    // colors
    this.leadingActionIconColor,
    this.titleColor,
    this.subtitleColor,
    this.leadingIconColor,

    // Size
    this.titleFontSize,
    this.subtitleFontSize,

    // action
    this.actionAsset,
    this.actionAssetHeight,
    this.onActionTap,

    // ui
    this.height = 86,
    // Bckground Color
    this.background,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final Color resolvedTitleColor = titleColor ?? AppColors.textPrimary;

    final Color resolvedSubtitleColor =
        subtitleColor ?? AppColors.textSecondary;

    final Color resolvedleadingActionIconColor =
        leadingActionIconColor ?? AppColors.textPrimary;

    final Color resolvedLeadingIconColor =
        leadingIconColor ?? AppColors.primary;

    final Color resolvedbackgroundColor =
        background ?? theme.appBarTheme.backgroundColor!;

    return AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: height,
      leadingWidth: 280.w,
      backgroundColor: resolvedbackgroundColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,

      leading: Padding(
        padding: EdgeInsets.only(left: 16.w, top: 6.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          spacing: 2.0,
          children: [
            // Action icon (back / drawer / close)
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon:
                  leading ??
                  Icon(
                    leadingActionIcon,
                    size: 36,
                    color: resolvedleadingActionIconColor,
                  ),
              onPressed: onLeadingActionTap,
            ),

            // Icon OR Title (optional)
            if (leadingTitleIcon != null)
              Icon(leadingTitleIcon, size: 40, color: resolvedLeadingIconColor)
            else if (title != null)
              Text(
                title!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: titleFontSize,
                  fontWeight: FontWeight.bold,
                  color: resolvedTitleColor,
                ),
              ),

            // Subtitle (optional)
            if (subtitle != null)
              Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: subtitleFontSize,
                  fontWeight: FontWeight.bold,
                  color: resolvedSubtitleColor,
                ),
              ),
          ],
        ),
      ),

      actions: [
        if (actionAsset != null)
          Padding(
            padding: EdgeInsets.only(right: 20.w),
            child: InkWell(
              borderRadius: BorderRadius.circular(24.r),
              onTap: onActionTap,
              child: Image.asset(
                actionAsset!,
                height: actionAssetHeight,
                fit: BoxFit.cover,
              ),
            ),
          ),
      ],
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(height);
}
