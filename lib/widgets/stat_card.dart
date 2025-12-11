import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final bool isPrimary;
  final VoidCallback? onTap;

  const StatCard({
    Key? key,
    required this.title,
    required this.value,
    required this.icon,
    this.color = Colors.blue,
    this.isPrimary = false,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      elevation: isPrimary ? AppTheme.elevationL : AppTheme.elevationM,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusL),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusL),
        child: Container(
          padding: const EdgeInsets.all(AppTheme.paddingL),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.borderRadiusL),
            color: isPrimary ? color : theme.colorScheme.surface,
            boxShadow: [
              if (isPrimary)
                BoxShadow(
                  color: color.withOpacity(0.2),
                  blurRadius: AppTheme.elevationL,
                  offset: const Offset(0, 4),
                  spreadRadius: 1,
                ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête avec icône
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppTheme.paddingM),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: color, size: 24),
                  ),
                  if (onTap != null)
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: isPrimary 
                          ? Colors.white.withOpacity(0.8) 
                          : theme.colorScheme.onSurface.withOpacity(0.5),
                    ),
                ],
              ),
              
              const SizedBox(height: AppTheme.paddingM),
              
              // Valeur
              Text(
                value,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: isPrimary ? Colors.white : theme.colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                ),
              ),
              
              const SizedBox(height: 4),
              
              // Titre
              Text(
                title.toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isPrimary 
                      ? Colors.white.withOpacity(0.9)
                      : theme.colorScheme.onSurface.withOpacity(0.7),
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Widget pour afficher une grille de statistiques
class StatsGrid extends StatelessWidget {
  final List<StatCard> children;
  final int crossAxisCount;
  final double childAspectRatio;
  final double spacing;

  const StatsGrid({
    Key? key,
    required this.children,
    this.crossAxisCount = 2,
    this.childAspectRatio = 1.2,
    this.spacing = 16.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: crossAxisCount,
      padding: const EdgeInsets.all(AppTheme.paddingL),
      crossAxisSpacing: AppTheme.paddingL,
      mainAxisSpacing: AppTheme.paddingL,
      childAspectRatio: 1.5,
      children: children,
    );
  }
}
