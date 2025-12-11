import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';

enum AlertStatus { pending, inProgress, resolved, rejected }

class AlertCard extends StatelessWidget {
  final String id;
  final String title;
  final String description;
  final String location;
  final DateTime date;
  final AlertStatus status;
  final String? imageUrl;
  final VoidCallback? onTap;
  final bool showStatus;

  const AlertCard({
    Key? key,
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.date,
    required this.status,
    this.imageUrl,
    this.onTap,
    this.showStatus = true,
  }) : super(key: key);

  Color _getStatusColor() {
    switch (status) {
      case AlertStatus.pending:
        return AppTheme.statusColors['pending']!;
      case AlertStatus.inProgress:
        return AppTheme.statusColors['inProgress']!;
      case AlertStatus.resolved:
        return AppTheme.statusColors['resolved']!;
      case AlertStatus.rejected:
        return AppTheme.statusColors['rejected']!;
      default:
        return AppTheme.primaryColor;
    }
  }

  IconData _getStatusIcon() {
    switch (status) {
      case AlertStatus.pending:
        return AppTheme.statusIcons['pending']!;
      case AlertStatus.inProgress:
        return AppTheme.statusIcons['inProgress']!;
      case AlertStatus.resolved:
        return AppTheme.statusIcons['resolved']!;
      case AlertStatus.rejected:
        return AppTheme.statusIcons['rejected']!;
      default:
        return Icons.info_outline;
    }
  }

  String _getStatusText() {
    switch (status) {
      case AlertStatus.pending:
        return 'En attente';
      case AlertStatus.inProgress:
        return 'En cours';
      case AlertStatus.resolved:
        return 'Résolu';
      case AlertStatus.rejected:
        return 'Rejeté';
      default:
        return 'Inconnu';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFormat = DateFormat('dd/MM/yyyy à HH:mm');
    final statusColor = _getStatusColor();

    return Card(
      elevation: AppTheme.elevationS,
      margin: const EdgeInsets.only(bottom: AppTheme.paddingL),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusM),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image de l'alerte
            if (imageUrl != null) ...[
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: Image.network(
                  imageUrl!,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 160,
                    color: theme.colorScheme.surfaceVariant,
                    child: const Center(
                      child: Icon(Icons.image_not_supported, size: 48, color: Colors.grey),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Contenu de la carte
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // En-tête avec titre et statut
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (showStatus)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.paddingM,
                            vertical: AppTheme.paddingXS,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(AppTheme.borderRadiusL),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _getStatusIcon(),
                                size: 14,
                                color: statusColor,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _getStatusText(),
                                style: TextStyle(
                                  color: statusColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: AppTheme.paddingS),

                  // Description
                  Text(
                    description,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.hintColor,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 12),

                  // Localisation et date
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          location,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.6),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.access_time,
                        size: 16,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        dateFormat.format(date),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
