import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/credit_service.dart';

/// Uygulama genelinde kredi maliyetlerini sağlayan provider.
/// API'den yüklenir, yüklenemezse default değerler kullanılır.
final creditCostsProvider =
    StateNotifierProvider<CreditCostsNotifier, CreditCosts>((ref) {
  return CreditCostsNotifier();
});

class CreditCostsNotifier extends StateNotifier<CreditCosts> {
  final CreditService _service = CreditService();
  bool _loaded = false;

  CreditCostsNotifier()
      : super(CreditCosts(
          messageSend: MessageSendCosts(),
          messageRead: MessageReadCosts(),
          call: CallCosts(),
          profile: ProfileCosts(),
          social: SocialCosts(),
          gift: GiftSettings(),
          ad: AdSettings(),
          general: GeneralSettings(),
        ));

  bool get isLoaded => _loaded;

  /// API'den maliyetleri yükle
  Future<void> loadCosts() async {
    if (_loaded) return;
    try {
      final result = await _service.getCosts();
      if (result.success && result.costs != null) {
        state = result.costs!;
        _loaded = true;
      }
    } catch (_) {
      // Hata durumunda default değerler kullanılır
    }
  }

  /// Maliyetleri yeniden yükle (ayar değişikliğinden sonra)
  Future<void> refresh() async {
    _loaded = false;
    await loadCosts();
  }
}
