import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../constants/app_colors.dart';
import '../constants/app_constants.dart';

/// Loading Widget
/// 
/// Displays various loading states including circular progress,
/// shimmer effects, and skeleton loaders.

class LoadingWidget extends StatelessWidget {
  final String? message;
  final bool isFullScreen;

  const LoadingWidget({
    super.key,
    this.message,
    this.isFullScreen = false,
  });

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator(),
        if (message != null) ...[
          const SizedBox(height: AppConstants.defaultPadding),
          Text(
            message!,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ],
    );

    if (isFullScreen) {
      return Scaffold(
        body: Center(child: content),
      );
    }

    return Center(child: content);
  }
}

/// Shimmer Loading Widget
/// 
/// Displays a shimmer effect for skeleton loading states.

class ShimmerLoadingWidget extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;

  const ShimmerLoadingWidget({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Shimmer.fromColors(
      baseColor: isDark ? AppColors.surfaceVariantDark : AppColors.surfaceVariant,
      highlightColor: isDark 
          ? AppColors.surfaceVariantDark.withOpacity(0.5)
          : AppColors.surfaceVariant.withOpacity(0.5),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surface,
          borderRadius: borderRadius ?? BorderRadius.circular(AppConstants.borderRadius),
        ),
      ),
    );
  }
}

/// Chat List Shimmer Widget
/// 
/// Displays shimmer effect for chat list items.

class ChatListShimmer extends StatelessWidget {
  const ChatListShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 5,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Row(
            children: [
              ShimmerLoadingWidget(
                width: 56,
                height: 56,
                borderRadius: BorderRadius.circular(28),
              ),
              const SizedBox(width: AppConstants.defaultPadding),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerLoadingWidget(
                      width: double.infinity,
                      height: 16,
                    ),
                    const SizedBox(height: AppConstants.smallPadding),
                    ShimmerLoadingWidget(
                      width: 200,
                      height: 14,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Message Shimmer Widget
/// 
/// Displays shimmer effect for message bubbles.

class MessageShimmer extends StatelessWidget {
  const MessageShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            ShimmerLoadingWidget(
              width: 200,
              height: 50,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppConstants.messageBorderRadius),
                topRight: Radius.circular(AppConstants.messageBorderRadius),
                bottomLeft: Radius.circular(AppConstants.messageBorderRadius),
                bottomRight: Radius.circular(AppConstants.smallBorderRadius),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.defaultPadding),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            ShimmerLoadingWidget(
              width: 180,
              height: 50,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppConstants.messageBorderRadius),
                topRight: Radius.circular(AppConstants.messageBorderRadius),
                bottomLeft: Radius.circular(AppConstants.smallBorderRadius),
                bottomRight: Radius.circular(AppConstants.messageBorderRadius),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
