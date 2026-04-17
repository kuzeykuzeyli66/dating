/// DatingTP - Yetersiz Kredi Dialog
/// Kredi yetersiz olduğunda gösterilen "Reklam izle veya satın al" popup'ı
library;

import 'package:flutter/material.dart';
import '../../services/credit_service.dart';
import '../../services/translation_service.dart';
import '../market/market_screen.dart';

/// Yetersiz kredi popup'ı göster
Future<InsufficientCreditResult?> showInsufficientCreditDialog({
  required BuildContext context,
  required int requiredCredits,
  required int currentCredits,
  required String actionName,
  int? adReward,
}) async {
  return showModalBottomSheet<InsufficientCreditResult>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => InsufficientCreditDialog(
      requiredCredits: requiredCredits,
      currentCredits: currentCredits,
      actionName: actionName,
      adReward: adReward ?? 5,
    ),
  );
}

/// Dialog sonucu
enum InsufficientCreditResult {
  adWatched,
  purchased,
  cancelled,
}

class InsufficientCreditDialog extends StatefulWidget {
  final int requiredCredits;
  final int currentCredits;
  final String actionName;
  final int adReward;

  const InsufficientCreditDialog({
    super.key,
    required this.requiredCredits,
    required this.currentCredits,
    required this.actionName,
    this.adReward = 5,
  });

  @override
  State<InsufficientCreditDialog> createState() => _InsufficientCreditDialogState();
}

class _InsufficientCreditDialogState extends State<InsufficientCreditDialog> {
  final CreditService _creditService = CreditService();
  bool _isLoadingAd = false;
  String? _errorMessage;

  int get creditDeficit => widget.requiredCredits - widget.currentCredits;
  int get adsNeeded => (creditDeficit / widget.adReward).ceil();

  Future<void> _watchAd() async {
    setState(() {
      _isLoadingAd = true;
      _errorMessage = null;
    });

    try {
      final result = await _creditService.watchAd();
      
      if (!mounted) return;
      
      if (result.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('+${result.creditsEarned} ${tr('common.credits')} ${tr('common.earned')}!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        
        // Yeterli kredi olduysa kapat
        if (widget.currentCredits + result.creditsEarned >= widget.requiredCredits) {
          Navigator.of(context).pop(InsufficientCreditResult.adWatched);
        } else {
          // Güncel durumu göster
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${tr('credit.still_need')} ${creditDeficit - result.creditsEarned} ${tr('common.credits')}'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } else {
        setState(() {
          _errorMessage = result.error ?? tr('error.ad_failed');
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingAd = false;
        });
      }
    }
  }

  void _goToMarket() {
    Navigator.of(context).pop();
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const MarketScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Tutamaç
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          
          // Emoji ve başlık
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.orange.shade300, Colors.red.shade400],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.account_balance_wallet_outlined,
              size: 40,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          
          Text(
            tr('credit.insufficient'),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          
          Text(
            '${tr('credit.required_for')} ${widget.actionName}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          
          // Kredi bilgisi kartları
          Row(
            children: [
              Expanded(
                child: _CreditInfoCard(
                  label: tr('credit.required'),
                  value: widget.requiredCredits.toString(),
                  color: Colors.red.shade400,
                  icon: Icons.remove_circle_outline,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CreditInfoCard(
                  label: tr('credit.current'),
                  value: widget.currentCredits.toString(),
                  color: Colors.blue.shade400,
                  icon: Icons.account_balance_wallet,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CreditInfoCard(
                  label: tr('credit.deficit'),
                  value: creditDeficit.toString(),
                  color: Colors.orange.shade400,
                  icon: Icons.trending_down,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // Hata mesajı
          if (_errorMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: Colors.red.shade400, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: TextStyle(color: Colors.red.shade700, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          
          // Reklam izle butonu
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isLoadingAd ? null : _watchAd,
              icon: _isLoadingAd
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.play_circle_outline),
              label: Text(
                _isLoadingAd
                    ? tr('common.loading')
                    : '${tr('credit.watch_ad')} (+${widget.adReward} ${tr('common.credits')})',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade600,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Kaç reklam gerekli
          Text(
            '≈ $adsNeeded ${tr('credit.ads_needed')}',
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 12,
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Satın al butonu
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _goToMarket,
              icon: const Icon(Icons.shopping_bag_outlined),
              label: Text(tr('credit.buy_credits')),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                side: BorderSide(color: theme.primaryColor),
              ),
            ),
          ),
          
          const SizedBox(height: 12),
          
          // İptal
          TextButton(
            onPressed: () => Navigator.of(context).pop(InsufficientCreditResult.cancelled),
            child: Text(
              tr('common.cancel'),
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
          
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }
}

class _CreditInfoCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _CreditInfoCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: color.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }
}
