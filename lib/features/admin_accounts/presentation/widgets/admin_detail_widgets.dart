import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:green_warrior_app/app/theme/app_colors.dart';
import 'package:green_warrior_app/app/theme/app_spacing.dart';
import 'package:green_warrior_app/core/network/access_token_holder.dart';

class AdminPhotoGallery extends ConsumerWidget {
  const AdminPhotoGallery({required this.urls, this.height = 220, super.key});

  final List<String> urls;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accessToken = ref.watch(accessTokenHolderProvider).accessToken;
    final headers = accessToken == null
        ? null
        : <String, String>{'Authorization': 'Bearer $accessToken'};
    final imageUrls = urls.where((url) => url.isNotEmpty).toList();

    if (imageUrls.isEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        child: SizedBox(height: height, child: const AdminImagePlaceholder()),
      );
    }

    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final imageUrl = imageUrls[index];
          return GestureDetector(
            onTap: () => _openPhotoPreview(
              context: context,
              url: imageUrl,
              headers: headers,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.lg),
              child: AspectRatio(
                aspectRatio: 1,
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  headers: headers,
                  errorBuilder: (context, error, stackTrace) =>
                      const AdminImagePlaceholder(),
                ),
              ),
            ),
          );
        },
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemCount: imageUrls.length,
      ),
    );
  }
}

class AdminReferencePhoto extends ConsumerWidget {
  const AdminReferencePhoto({required this.url, this.height = 220, super.key});

  final String? url;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imageUrl = _cleanImageUrl(url);
    final headers = _authHeaders(ref);
    return Semantics(
      image: true,
      label: imageUrl == null ? 'No reference photo' : 'Reference photo',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        child: Material(
          color: AppColors.success.withValues(alpha: 0.12),
          child: InkWell(
            onTap: imageUrl == null
                ? null
                : () => _openPhotoPreview(
                    context: context,
                    url: imageUrl,
                    headers: headers,
                  ),
            child: SizedBox(
              width: double.infinity,
              height: height,
              child: imageUrl == null
                  ? const AdminImagePlaceholder()
                  : Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        Image.network(
                          imageUrl,
                          key: const ValueKey('admin-reference-photo-image'),
                          fit: BoxFit.cover,
                          headers: headers,
                          errorBuilder: (context, error, stackTrace) =>
                              const AdminImagePlaceholder(),
                        ),
                        Positioned(
                          right: AppSpacing.sm,
                          bottom: AppSpacing.sm,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.46),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Padding(
                              padding: EdgeInsets.all(AppSpacing.xs),
                              child: Icon(
                                Icons.open_in_full,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class AdminPhotoThumbnail extends ConsumerWidget {
  const AdminPhotoThumbnail({
    this.url,
    this.size = 56,
    this.iconSize = 26,
    super.key,
  });

  final String? url;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imageUrl = _cleanImageUrl(url);
    final headers = _authHeaders(ref);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: SizedBox(
        width: size,
        height: size,
        child: imageUrl == null
            ? AdminImagePlaceholder(iconSize: iconSize)
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                headers: headers,
                errorBuilder: (context, error, stackTrace) =>
                    AdminImagePlaceholder(iconSize: iconSize),
              ),
      ),
    );
  }
}

Future<void> _openPhotoPreview({
  required BuildContext context,
  required String url,
  required Map<String, String>? headers,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.92),
    builder: (context) {
      return Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: SafeArea(
          child: Stack(
            children: <Widget>[
              Center(
                child: InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 4,
                  child: Image.network(
                    url,
                    headers: headers,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) =>
                        const AdminImagePlaceholder(),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: IconButton.filled(
                  tooltip: 'Close photo',
                  onPressed: () => Navigator.of(context).pop(),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.16),
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.close),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class AdminImagePlaceholder extends StatelessWidget {
  const AdminImagePlaceholder({this.iconSize = 42, super.key});

  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      color: AppColors.success.withValues(alpha: 0.12),
      child: Icon(
        Icons.local_florist,
        color: AppColors.success,
        size: iconSize,
      ),
    );
  }
}

Map<String, String>? _authHeaders(WidgetRef ref) {
  final accessToken = ref.watch(accessTokenHolderProvider).accessToken;
  return accessToken == null
      ? null
      : <String, String>{'Authorization': 'Bearer $accessToken'};
}

String? _cleanImageUrl(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}

class AdminInfoRow extends StatelessWidget {
  const AdminInfoRow({
    required this.label,
    required this.value,
    this.icon,
    super.key,
  });

  final String label;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 18, color: colorScheme.onSurfaceVariant),
            const SizedBox(width: AppSpacing.sm),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value.isEmpty ? '-' : value,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String adminFormatDate(DateTime? value) {
  if (value == null) {
    return '-';
  }
  final local = value.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  final year = local.year.toString();
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '$day/$month/$year $hour:$minute';
}
