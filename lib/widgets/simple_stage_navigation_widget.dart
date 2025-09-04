// lib/widgets/simple_stage_navigation_widget.dart
import 'package:flutter/material.dart';
import '../models/client_lead_model.dart';
import '../blocs/stage_navigation/stage_navigation_state.dart';
import '../services/stage_navigation_service.dart';

/// Simple Stage Navigation Widget without complex dependencies
class SimpleStageNavigationWidget extends StatelessWidget {
  final ClientLead lead;
  final Function(KYCStage)? onStageSelected;
  final bool showAllStages;
  final bool allowNavigation;

  const SimpleStageNavigationWidget({
    Key? key,
    required this.lead,
    this.onStageSelected,
    this.showAllStages = true,
    this.allowNavigation = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final stages = StageNavigationService.getStageInfoList(lead);
    final completionPercentage = StageNavigationService.getCompletionPercentage(lead);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Progress Header
        _buildProgressHeader(context, completionPercentage),
        const SizedBox(height: 16),
        
        // Stage List
        if (showAllStages)
          _buildAllStagesList(context, stages)
        else
          _buildCompactStagesList(context, stages),
      ],
    );
  }

  Widget _buildProgressHeader(BuildContext context, double percentage) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Application Progress',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${percentage.toStringAsFixed(0)}%',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.blue.shade700,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Progress Bar
          Container(
            height: 8,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(4),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: percentage / 100,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blue.shade600, Colors.green.shade500],
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          
          Text(
            lead.stageDescription,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllStagesList(BuildContext context, List<StageInfo> stages) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: stages.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final stage = stages[index];
        return _buildStageCard(context, stage, index);
      },
    );
  }

  Widget _buildCompactStagesList(BuildContext context, List<StageInfo> stages) {
    final visibleStages = stages.where((stage) => 
      stage.isCompleted || stage.isCurrent || stage.isAccessible
    ).toList();

    return Column(
      children: visibleStages.map((stage) {
        final index = stages.indexOf(stage);
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _buildStageCard(context, stage, index),
        );
      }).toList(),
    );
  }

  Widget _buildStageCard(BuildContext context, StageInfo stage, int index) {
    final canNavigate = allowNavigation && 
                       stage.isAccessible && 
                       onStageSelected != null;

    return GestureDetector(
      onTap: canNavigate ? () => onStageSelected!(stage.stage) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _getStageBackgroundColor(stage),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _getStageBorderColor(stage),
            width: stage.isCurrent ? 2 : 1,
          ),
          boxShadow: stage.isCurrent
              ? [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            // Stage Number/Status Icon
            _buildStageIcon(stage, index),
            const SizedBox(width: 16),
            
            // Stage Information
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          stage.title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: _getStageTextColor(stage),
                          ),
                        ),
                      ),
                      if (stage.isOptional)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Optional',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.orange.shade800,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  
                  Text(
                    stage.description,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  
                  if (stage.statusText != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: _getStatusColor(stage.statusColorName),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          stage.statusText!,
                          style: TextStyle(
                            fontSize: 12,
                            color: _getStatusColor(stage.statusColorName),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (stage.completedAt != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            '• ${StageNavigationService.getFormattedCompletionTime(stage.completedAt)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
            
            // Navigation Arrow
            if (canNavigate) ...[
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.grey.shade500,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStageIcon(StageInfo stage, int index) {
    Widget iconWidget;
    Color backgroundColor;

    if (stage.isCompleted) {
      iconWidget = const Icon(Icons.check, size: 16, color: Colors.white);
      backgroundColor = Colors.green.shade500;
    } else if (stage.isCurrent) {
      iconWidget = Icon(_getIconData(stage.iconName), size: 16, color: Colors.white);
      backgroundColor = Colors.blue.shade600;
    } else if (stage.isAccessible) {
      iconWidget = Text(
        '${index + 1}',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      );
      backgroundColor = Colors.grey.shade500;
    } else {
      iconWidget = Icon(Icons.lock, size: 16, color: Colors.grey.shade600);
      backgroundColor = Colors.grey.shade300;
    }

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
        border: stage.isCurrent
            ? Border.all(color: Colors.white, width: 2)
            : null,
      ),
      child: Center(child: iconWidget),
    );
  }

  Color _getStageBackgroundColor(StageInfo stage) {
    if (stage.isCompleted) {
      return Colors.green.shade50;
    } else if (stage.isCurrent) {
      return Colors.blue.shade50;
    } else if (stage.isAccessible) {
      return Colors.white;
    } else {
      return Colors.grey.shade50;
    }
  }

  Color _getStageBorderColor(StageInfo stage) {
    if (stage.isCompleted) {
      return Colors.green.shade300;
    } else if (stage.isCurrent) {
      return Colors.blue.shade600;
    } else if (stage.isAccessible) {
      return Colors.grey.shade300;
    } else {
      return Colors.grey.shade300;
    }
  }

  Color _getStageTextColor(StageInfo stage) {
    if (stage.isCompleted || stage.isCurrent || stage.isAccessible) {
      return Colors.black87;
    } else {
      return Colors.grey.shade600;
    }
  }

  Color _getStatusColor(String? colorName) {
    switch (colorName) {
      case 'completed':
        return Colors.green.shade600;
      case 'current':
        return Colors.blue.shade600;
      case 'pending':
        return Colors.orange.shade600;
      case 'inaccessible':
        return Colors.grey.shade500;
      default:
        return Colors.grey.shade500;
    }
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'phone_android':
        return Icons.phone_android;
      case 'email':
        return Icons.email;
      case 'credit_card':
        return Icons.credit_card;
      case 'account_balance':
        return Icons.account_balance;
      case 'person':
        return Icons.person;
      case 'people':
        return Icons.people;
      case 'how_to_reg':
        return Icons.how_to_reg;
      case 'analytics':
        return Icons.analytics;
      case 'preview':
        return Icons.preview;
      case 'upload_file':
        return Icons.upload_file;
      case 'draw':
        return Icons.draw;
      case 'check_circle':
        return Icons.check_circle;
      case 'account_box':
        return Icons.account_box;
      default:
        return Icons.circle;
    }
  }
}

/// Simple Progress Bar Widget
class SimpleStageProgressBar extends StatelessWidget {
  final ClientLead lead;
  final Function(KYCStage)? onStageSelected;

  const SimpleStageProgressBar({
    Key? key,
    required this.lead,
    this.onStageSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final stages = StageNavigationService.getStageInfoList(lead);
    final completionPercentage = StageNavigationService.getCompletionPercentage(lead);
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          // Progress Dots
          Row(
            children: stages.asMap().entries.map((entry) {
              final index = entry.key;
              final stage = entry.value;
              final isLast = index == stages.length - 1;
              
              return Expanded(
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: stage.isAccessible && onStageSelected != null
                          ? () => onStageSelected!(stage.stage)
                          : null,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: _getDotColor(stage),
                          shape: BoxShape.circle,
                          border: stage.isCurrent
                              ? Border.all(color: Colors.white, width: 2)
                              : null,
                          boxShadow: stage.isCurrent
                              ? [
                                  BoxShadow(
                                    color: Colors.blue.withOpacity(0.3),
                                    blurRadius: 4,
                                    spreadRadius: 1,
                                  ),
                                ]
                              : null,
                        ),
                        child: Center(
                          child: stage.isCompleted
                              ? const Icon(
                                  Icons.check,
                                  size: 12,
                                  color: Colors.white,
                                )
                              : stage.isCurrent
                                  ? Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                    )
                                  : null,
                        ),
                      ),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          height: 2,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: stage.isCompleted
                                ? Colors.green.shade500
                                : Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(1),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }).toList(),
          ),
          
          const SizedBox(height: 12),
          
          // Progress Text
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progress: ${completionPercentage.toStringAsFixed(0)}%',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade700,
                ),
              ),
              Text(
                lead.stageDescription,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.blue.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getDotColor(StageInfo stage) {
    if (stage.isCompleted) {
      return Colors.green.shade500;
    } else if (stage.isCurrent) {
      return Colors.blue.shade600;
    } else if (stage.isAccessible) {
      return Colors.grey.shade500;
    } else {
      return Colors.grey.shade300;
    }
  }
}