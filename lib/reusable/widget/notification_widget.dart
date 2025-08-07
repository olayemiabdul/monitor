import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:monitor/core/network/network_model/sensor_model.dart';

class InAppNotificationWidget extends StatefulWidget {
  final String title;
  final String message;
  final AlertPriority priority;
  final VoidCallback? onTap;
  final VoidCallback onDismiss;

  const InAppNotificationWidget({
    super.key,
    required this.title,
    required this.message,
    required this.priority,
    this.onTap,
    required this.onDismiss,
  });

  @override
  State<InAppNotificationWidget> createState() => _InAppNotificationWidgetState();
}

class _InAppNotificationWidgetState extends State<InAppNotificationWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _offsetAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 8,
      left: 16,
      right: 16,
      child: SlideTransition(
        position: _offsetAnimation,
        child: Material(
          elevation: 8,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              color: _getColorForPriority(widget.priority),
              borderRadius: BorderRadius.circular(12),
            ),
            child: InkWell(
              onTap: () {
                widget.onTap?.call();
                _dismiss();
              },
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      _getIconForPriority(widget.priority),
                      color: Colors.white,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.message,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _dismiss,
                      icon: const Icon(
                        Icons.close,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _dismiss() async {
    await _controller.reverse();
    widget.onDismiss();
  }

  Color _getColorForPriority(AlertPriority priority) {
    switch (priority) {
      case AlertPriority.emergency:
        return Colors.red.shade800;
      case AlertPriority.critical:
        return Colors.red.shade600;
      case AlertPriority.high:
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }

  IconData _getIconForPriority(AlertPriority priority) {
    switch (priority) {
      case AlertPriority.emergency:
        return Icons.emergency;
      case AlertPriority.critical:
        return Icons.warning;
      case AlertPriority.high:
        return Icons.priority_high;
      default:
        return Icons.info;
    }
  }
}