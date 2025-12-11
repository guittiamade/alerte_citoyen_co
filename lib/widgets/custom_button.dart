import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum ButtonType { primary, secondary, danger, outline }

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final ButtonType type;
  final bool isLoading;
  final IconData? icon;
  final double? width;
  final double height;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;

  const CustomButton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.type = ButtonType.primary,
    this.isLoading = false,
    this.icon,
    this.width,
    this.height = 50,
    this.borderRadius = 12,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDisabled = isLoading;
    
    Color backgroundColor;
    Color textColor;
    Color borderColor;
    double borderWidth = 1.5;
    double elevation = 0;
    
    // Déterminer les couleurs en fonction du type de bouton
    switch (type) {
      case ButtonType.primary:
        backgroundColor = isDisabled 
            ? theme.primaryColor.withOpacity(0.5) 
            : theme.primaryColor;
        textColor = Colors.white;
        borderColor = Colors.transparent;
        elevation = isDisabled ? 0 : 2;
        break;
        
      case ButtonType.secondary:
        backgroundColor = isDisabled 
            ? theme.colorScheme.secondaryContainer.withOpacity(0.5)
            : theme.colorScheme.secondaryContainer;
        textColor = isDisabled
            ? theme.colorScheme.onSecondaryContainer.withOpacity(0.5)
            : theme.colorScheme.onSecondaryContainer;
        borderColor = Colors.transparent;
        break;
        
      case ButtonType.danger:
        backgroundColor = isDisabled 
            ? theme.colorScheme.errorContainer
            : theme.colorScheme.error;
        textColor = isDisabled
            ? theme.colorScheme.onErrorContainer
            : theme.colorScheme.onError;
        borderColor = Colors.transparent;
        elevation = isDisabled ? 0 : 1;
        break;
        
      case ButtonType.outline:
        backgroundColor = Colors.transparent;
        textColor = isDisabled 
            ? theme.disabledColor 
            : theme.primaryColor;
        borderColor = isDisabled ? theme.disabledColor : theme.primaryColor;
        break;
    }

    final buttonChild = isLoading
        ? SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(
                type == ButtonType.primary || type == ButtonType.danger
                    ? Colors.white
                    : theme.primaryColor,
              ),
            ),
          )
        : icon != null
            ? Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 20,
                    color: textColor,
                  ),
                  const SizedBox(width: AppTheme.paddingS),
                  Text(
                    text,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              )
            : Text(
                text,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              );

    final button = type == ButtonType.outline
        ? OutlinedButton(
            onPressed: isDisabled ? null : onPressed,
            style: OutlinedButton.styleFrom(
              backgroundColor: backgroundColor,
              foregroundColor: textColor,
              side: BorderSide(
                color: borderColor,
                width: borderWidth,
              ),
              padding: padding ?? const EdgeInsets.symmetric(
                horizontal: AppTheme.paddingXL,
                vertical: AppTheme.paddingM,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
              elevation: 0,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: buttonChild,
          )
        : ElevatedButton(
            onPressed: isDisabled ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: backgroundColor,
              foregroundColor: textColor,
              elevation: 0,
              padding: padding ?? const EdgeInsets.symmetric(
                horizontal: AppTheme.paddingXL,
                vertical: AppTheme.paddingM,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
                side: BorderSide(
                  color: borderColor,
                  width: borderWidth,
                ),
              ),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: buttonChild,
          );

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          if (elevation > 0)
            BoxShadow(
              color: theme.shadowColor.withOpacity(0.15),
              blurRadius: elevation * 2,
              offset: const Offset(0, 2),
              spreadRadius: 0.5,
            ),
        ],
      ),
      child: button,
    );
  }
}
