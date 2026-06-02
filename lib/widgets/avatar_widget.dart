import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../constants/app_colors.dart';
import '../models/user.dart';

/// Avatar Widget
/// 
/// Displays user avatar with fallback to initials when no image is available
/// Supports different sizes and online status indicator.

class AvatarWidget extends StatelessWidget {
  final User? user;
  final String? imageUrl;
  final String? name;
  final double size;
  final bool showOnlineStatus;
  final VoidCallback? onTap;

  const AvatarWidget({
    super.key,
    this.user,
    this.imageUrl,
    this.name,
    this.size = 48,
    this.showOnlineStatus = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final displayName = user?.name ?? name ?? 'User';
    final displayImage = user?.profilePicture ?? imageUrl;
    final isOnline = user?.isOnline ?? false;

    Widget avatar;

    if (displayImage != null && displayImage.isNotEmpty) {
      avatar = CachedNetworkImage(
        imageUrl: displayImage,
        imageBuilder: (context, imageProvider) => Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            image: DecorationImage(
              image: imageProvider,
              fit: BoxFit.cover,
            ),
          ),
        ),
        placeholder: (context, url) => _buildPlaceholder(displayName),
        errorWidget: (context, url, error) => _buildPlaceholder(displayName),
      );
    } else {
      avatar = _buildPlaceholder(displayName);
    }

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          children: [
            avatar,
            if (showOnlineStatus)
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: size * 0.25,
                  height: size * 0.25,
                  decoration: BoxDecoration(
                    color: isOnline ? AppColors.online : AppColors.offline,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      width: 2,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder(String displayName) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          _getInitials(displayName),
          style: TextStyle(
            color: AppColors.onPrimary,
            fontSize: size * 0.4,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '';
  }
}
