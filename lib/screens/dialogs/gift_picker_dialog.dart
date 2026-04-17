import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../core/theme/app_theme.dart';
import '../../services/gift_service.dart';
import '../../services/translation_service.dart';

/// Hediye seçim dialog'u
class GiftPickerDialog extends StatefulWidget {
  final int receiverId;
  final int? conversationId;
  final GiftService giftService;
  final int userCredits;
  final Function(Map<String, dynamic> result)? onGiftSent;

  const GiftPickerDialog({
    super.key,
    required this.receiverId,
    this.conversationId,
    required this.giftService,
    required this.userCredits,
    this.onGiftSent,
  });

  @override
  State<GiftPickerDialog> createState() => _GiftPickerDialogState();
}

class _GiftPickerDialogState extends State<GiftPickerDialog> {
  List<GiftCategory> _categories = [];
  List<GiftItem> _gifts = [];
  String _selectedCategory = 'all';
  bool _isLoading = true;
  bool _isSending = false;
  GiftItem? _selectedGift;

  @override
  void initState() {
    super.initState();
    _loadCatalog();
  }

  Future<void> _loadCatalog() async {
    try {
      final result = await widget.giftService.getCatalog();
      setState(() {
        _categories = result['categories'] as List<GiftCategory>;
        _gifts = result['gifts'] as List<GiftItem>;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<GiftItem> get _filteredGifts {
    if (_selectedCategory == 'all') return _gifts;
    return _gifts.where((g) => g.category == _selectedCategory).toList();
  }

  Future<void> _sendGift() async {
    if (_selectedGift == null) return;

    if (widget.userCredits < _selectedGift!.creditsCost) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('error.insufficient_credit')),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSending = true);

    try {
      final result = await widget.giftService.sendGift(
        receiverId: widget.receiverId,
        giftItemId: _selectedGift!.id,
        conversationId: widget.conversationId,
      );

      widget.onGiftSent?.call(result);
      if (mounted) {
        Navigator.of(context).pop(result);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.7,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  tr('gift.send_gift'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.grey),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Credits display
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.accentGold.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.monetization_on, color: AppTheme.accentGold, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    '${widget.userCredits} Kredi',
                    style: const TextStyle(
                      color: AppTheme.accentGold,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Category filter
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildCategoryChip('all', tr('gift.all')),
                  ..._categories.map((c) => _buildCategoryChip(c.key, c.name)),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Gift grid
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _filteredGifts.isEmpty
                      ? Center(child: Text(tr('gift.no_gifts'), style: TextStyle(color: Colors.grey)))
                      : GridView.builder(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            childAspectRatio: 0.8,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                          ),
                          itemCount: _filteredGifts.length,
                          itemBuilder: (context, index) {
                            final gift = _filteredGifts[index];
                            final isSelected = _selectedGift?.id == gift.id;
                            final canAfford = widget.userCredits >= gift.creditsCost;

                            return GestureDetector(
                              onTap: canAfford ? () => setState(() => _selectedGift = gift) : null,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppTheme.primaryColor.withOpacity(0.2)
                                      : Colors.grey[100],
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected ? AppTheme.primaryColor : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                                child: Opacity(
                                  opacity: canAfford ? 1.0 : 0.4,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      // Gift visual
                                      SizedBox(
                                        width: 48,
                                        height: 48,
                                        child: _buildGiftVisual(gift),
                                      ),
                                      const SizedBox(height: 4),
                                      // Name
                                      Text(
                                        gift.name,
                                        style: const TextStyle(
                                          color: Colors.black87,
                                          fontSize: 12,
                                        ),
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      // Cost
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          const Icon(Icons.monetization_on, size: 12, color: AppTheme.accentGold),
                                          const SizedBox(width: 2),
                                          Text(
                                            '${gift.creditsCost}',
                                            style: const TextStyle(
                                              color: AppTheme.accentGold,
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
            ),

            // Send button
            if (_selectedGift != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSending ? null : _sendGift,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(_selectedGift!.emoji, style: const TextStyle(fontSize: 18)),
                              const SizedBox(width: 8),
                              Text(
                                '${tr('gift.send')} ${_selectedGift!.name}',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '${_selectedGift!.creditsCost} kredi',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String key, String label) {
    final isSelected = _selectedCategory == key;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => setState(() => _selectedCategory = key),
        selectedColor: AppTheme.primaryColor,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
          fontSize: 12,
        ),
        backgroundColor: Colors.grey[100],
      ),
    );
  }

  Widget _buildGiftVisual(GiftItem gift) {
    if (gift.animationUrl == null) {
      return Text(gift.emoji, style: const TextStyle(fontSize: 32));
    }

    switch (gift.animationType) {
      case 'lottie':
        return Lottie.network(
          gift.animationUrl!,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Text(gift.emoji, style: const TextStyle(fontSize: 32));
          },
        );
      case 'gif':
      case 'png':
      default:
        return Image.network(
          gift.animationUrl!,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Text(gift.emoji, style: const TextStyle(fontSize: 32));
          },
        );
    }
  }
}
