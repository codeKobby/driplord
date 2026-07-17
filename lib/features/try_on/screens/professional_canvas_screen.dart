import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/components/common/fixed_app_bar.dart';
import '../components/professional_toolbar.dart';
import '../components/professional_layer_panel.dart';
import '../components/professional_closet_panel.dart';
import '../components/professional_selection_system.dart';
import '../models/outfit_item.dart';
import '../../home/providers/style_calendar_provider.dart';
import '../../home/providers/recommendation_provider.dart';
import '../providers/canvas_provider.dart';

/// Mode for the Style Composer
enum ComposerMode {
  tryOn, // Single item preview
  view, // Complete outfit display
  manual, // Drag-drop composition
  ai, // AI-generated with suggestions
  edit, // Modify existing outfit
}

/// Professional Canvas Screen - Canva/Photoshop-style design
/// Refactored to use Riverpod for proper state management
class ProfessionalCanvasScreen extends ConsumerStatefulWidget {
  const ProfessionalCanvasScreen({
    super.key,
    this.mode = ComposerMode.manual,
    this.initialItemId,
    this.outfitId,
    this.vibe,
    this.initialItems,
    this.scheduledDate,
    this.eventTitle,
  });

  final ComposerMode mode;
  final String? initialItemId;
  final String? outfitId;
  final String? vibe;
  final List<OutfitStackItem>? initialItems;
  final DateTime? scheduledDate;
  final String? eventTitle;

  @override
  ConsumerState<ProfessionalCanvasScreen> createState() =>
      _ProfessionalCanvasScreenState();
}

class _ProfessionalCanvasScreenState
    extends ConsumerState<ProfessionalCanvasScreen> {
  // UI State (Panel visibility) - Kept local as it's UI transient state
  bool _isClosetPanelVisible = false;
  bool _isLayerPanelVisible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Clear previous state or init with items
      // TODO: Proper init logic based on mode
      if (widget.initialItems != null) {
        // _initializeCanvasWithItems(widget.initialItems!);
      }
    });
  }

  void _toggleClosetPanel() {
    setState(() {
      _isClosetPanelVisible = !_isClosetPanelVisible;
      if (_isClosetPanelVisible) {
        _isLayerPanelVisible = false;
      }
    });
  }

  void _toggleLayerPanel() {
    setState(() {
      _isLayerPanelVisible = !_isLayerPanelVisible;
      if (_isLayerPanelVisible) {
        _isClosetPanelVisible = false;
      }
    });
  }

  void _addItemFromCloset(OutfitStackItem item) {
    ref
        .read(canvasProvider.notifier)
        .addItem(item, MediaQuery.of(context).size);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added ${item.name} to canvas'),
        backgroundColor: AppColors.success,
        duration: const Duration(milliseconds: 1000),
      ),
    );
  }

  void _saveOutfit() {
    final canvasState = ref.read(canvasProvider);

    if (canvasState.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add some items to your canvas first'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // 1. Create a Recommendation object from canvas items
    final mainItem = canvasState.items.first.data;
    final composedRecommendation = Recommendation(
      id: "outfit_${DateTime.now().millisecondsSinceEpoch}",
      title: widget.eventTitle ?? "Composed Outfit",
      imageUrl:
          mainItem.imageUrl, // In real app, we'd render the canvas to image
      personalImageUrl: mainItem.imageUrl,
      tags: canvasState.items.map((e) => e.data.category).toSet().toList(),
      confidenceScore: 0.95,
      reasoning: "Manually composed on style canvas",
      source: "Manual",
    );

    // 2. If we came from calendar, schedule it
    if (widget.scheduledDate != null) {
      ref
          .read(styleCalendarProvider.notifier)
          .scheduleOutfit(
            date: widget.scheduledDate!,
            outfit: composedRecommendation,
            notes: widget.eventTitle != null
                ? "For: ${widget.eventTitle}"
                : null,
          );
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.scheduledDate != null
              ? 'Outfit scheduled for ${_formatDate(widget.scheduledDate!)}!'
              : 'Outfit saved successfully!',
        ),
        backgroundColor: AppColors.success,
      ),
    );

    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        if (widget.scheduledDate != null) {
          context.go('/home/calendar');
        } else {
          context.go('/home');
        }
      }
    });
  }

  String _formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}";
  }

  // --- Actions ---

  void _showTryOn() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Virtual try-on coming soon!')),
    );
  }

  void _onArrangeAuto() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('AI Auto-arrange coming soon!')),
    );
  }

  void _onShare() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Share feature coming soon!')));
  }

  void _onBackgroundChange(Color color) {
    ref.read(canvasProvider.notifier).setBackgroundColor(color);
  }

  void _onUndo() {
    ref.read(canvasProvider.notifier).undo();
  }

  void _onRedo() {
    ref.read(canvasProvider.notifier).redo();
  }

  // --- Contextual Toolbar ---

  Widget _buildContextualToolbar(String selectedItemId) {
    // We can get the item details from provider if needed
    // For now simple actions
    final notifier = ref.read(canvasProvider.notifier);
    final canvasState = ref.read(canvasProvider);
    final item = canvasState.items.firstWhere(
      (i) => i.id == selectedItemId,
      orElse: () => canvasState.items.first,
    );
    final rotationDeg = (item.rotation * 180 / 3.14159).toInt();

    return Container(
      height: 60,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Delete
          _buildContextualButton(
            icon: LucideIcons.trash2,
            label: 'Delete',
            onPressed: () => notifier.removeItem(selectedItemId),
            color: AppColors.error,
          ),

          // Layer Controls
          _buildContextualButton(
            icon: LucideIcons.arrowUp,
            label: 'Front',
            onPressed: () => notifier.bringToFront(selectedItemId),
          ),

          _buildContextualButton(
            icon: LucideIcons.arrowDown,
            label: 'Back',
            onPressed: () => notifier.sendToBack(selectedItemId),
          ),

          // Rotate Left
          _buildContextualButton(
            icon: LucideIcons.rotateCcw,
            label: 'Rotate',
            onPressed: () => notifier.updateItem(
              selectedItemId,
              rotation: (item.rotation - 3.14159 / 4), // -45 degrees
            ),
          ),

          // Rotate Right
          _buildContextualButton(
            icon: LucideIcons.rotateCw,
            label: '$rotationDeg°',
            onPressed: () => notifier.updateItem(
              selectedItemId,
              rotation: (item.rotation + 3.14159 / 4), // +45 degrees
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContextualButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    Color? color,
  }) {
    final buttonColor = color ?? AppColors.primary;

    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: buttonColor),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: buttonColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canvasState = ref.watch(canvasProvider);
    final selectedItemId = canvasState.selectedIds.isNotEmpty
        ? canvasState.selectedIds.first
        : null;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: FixedAppBar(
        title: 'Style Canvas',
        actions: [
          IconButton(
            icon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons.sparkles, color: AppColors.primary, size: 18),
                const SizedBox(width: 4),
                Icon(LucideIcons.star, color: AppColors.primary, size: 12),
              ],
            ),
            onPressed: _showTryOn,
            tooltip: 'AI Try On',
          ),
          IconButton(
            icon: Icon(LucideIcons.save, color: AppColors.textPrimary),
            onPressed: _saveOutfit,
            tooltip: 'Save Outfit',
          ),
        ],
      ),
      body: Column(
        children: [
          // Professional Toolbar (Top)
          Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Theme.of(
                    context,
                  ).colorScheme.shadow.withValues(alpha: 0.05),
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: ProfessionalToolbar(
              onUndo: _onUndo,
              onRedo: _onRedo,
              onArrangeAuto: _onArrangeAuto,
              onBackgroundChange: _onBackgroundChange,
              onTryOn: _showTryOn,
              onShare: _onShare,
              onClosetToggle: _toggleClosetPanel,
              onLayersToggle: _toggleLayerPanel,
              isClosetPanelVisible: _isClosetPanelVisible,
              isLayerPanelVisible: _isLayerPanelVisible,
              canUndo: canvasState.canUndo,
              canRedo: canvasState.canRedo,
            ),
          ),

          // Main Canvas Area
          Expanded(
            child: Row(
              children: [
                // Left Panel (Closet or Layers)
                if (_isClosetPanelVisible)
                  ProfessionalClosetPanel(
                    onAddItem: _addItemFromCloset,
                    onClose: _toggleClosetPanel,
                    canvasItems:
                        canvasState.items, // Pass items for checking duplicates
                  )
                else if (_isLayerPanelVisible)
                  ProfessionalLayerPanel(
                    items: canvasState.items,
                    selectedItemId: selectedItemId,
                    onItemSelect: (itemId) {
                      ref.read(canvasProvider.notifier).selectItem(itemId);
                    },
                    onItemReorder: (oldIndex, newIndex) {
                      ref
                          .read(canvasProvider.notifier)
                          .reorderItem(oldIndex, newIndex);
                    },
                    onItemToggleVisibility: (id) {
                      ref
                          .read(canvasProvider.notifier)
                          .toggleItemVisibility(id);
                    },
                    onItemToggleLock: (id) {
                      ref.read(canvasProvider.notifier).toggleItemLock(id);
                    },
                    onItemRemove: (id) =>
                        ref.read(canvasProvider.notifier).removeItem(id),
                    onItemOpacityChange: (map) {
                      map.forEach((id, opacity) {
                        ref
                            .read(canvasProvider.notifier)
                            .updateItemOpacity(id, opacity);
                      });
                    },
                    onClose: _toggleLayerPanel,
                  ),

                // Canvas Area
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: canvasState.backgroundColor,
                      boxShadow: [
                        BoxShadow(
                          color: Theme.of(
                            context,
                          ).colorScheme.shadow.withValues(alpha: 0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    // InteractiveViewer allows user to pan/zoom the WHOLE canvas board
                    child: InteractiveViewer(
                      boundaryMargin: const EdgeInsets.all(400),
                      minScale: 0.1,
                      maxScale: 4.0,
                      child: const SizedBox(
                        width: 2000,
                        height: 2000,
                        child: Center(child: ProfessionalCanvasArea()),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Contextual Toolbar
          if (selectedItemId != null) _buildContextualToolbar(selectedItemId),

          // Bottom Bar
          SafeArea(
            top: false,
            bottom: true,
            child: Container(
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.glassBorder)),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  Icon(
                    LucideIcons.palette,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${canvasState.items.length} items',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Canvas',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
